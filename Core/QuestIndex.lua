--[[
    Housing Codex - QuestIndex.lua
    Quest-to-decor index building and hierarchy management
    Parses sourceText for quest IDs and organizes by Expansion > Zone
]]

local _, addon = ...

local ZONE_TO_EXPANSION = addon.ZONE_TO_EXPANSION
local EMPTY = {}  -- Shared empty table for cache misses (never mutate)

-- Shared expansion order; module-specific unknowns fall back to 0 at usage sites
local EXPANSION_ORDER = addon.CONSTANTS.EXPANSION_ORDER

-- Runtime data structures
addon.questIndex = {}           -- questKey -> { [recordID] = true, ... } (questKey = questID or questName for nil IDs)
addon.questSortedRecords = {}   -- questKey -> sorted { recordID, ... } (cached at build time)
addon.questHierarchy = {}       -- expansionKey -> { order, zones = { zoneName -> { questKeys } } }
addon.questTitleCache = {}      -- questKey -> title string
addon.questIndexBuilt = false
addon.pendingQuestLoads = {}    -- questID -> true (for async title loading)
addon.questAllZones = {}        -- questKey -> { {zoneName, expansionKey}, ... } (all zones, for multi-zone hierarchy)

-- Parse quest ID from sourceText using multiple strategies
local function ParseQuestID(sourceText)
    if not sourceText or sourceText == "" then return nil end

    -- Strategy 1: Try LinkUtil.ExtractLink for any hyperlink type
    if LinkUtil and LinkUtil.ExtractLink then
        local linkType, linkOptions = LinkUtil.ExtractLink(sourceText)
        if linkType == "quest" and linkOptions then
            local linkID = linkOptions:match("^(%d+)")
            if linkID then
                return tonumber(linkID)
            end
        end
    end

    -- Strategy 2: Regex pattern for |Hquest:ID|h and |Hquest:ID:...|h formats
    local questID = sourceText:match("|Hquest:(%d+)[:|]")
    if questID then
        return tonumber(questID)
    end

    -- Strategy 3: Look for "Quest:" followed by a number (fallback for plain text)
    questID = sourceText:match("Quest:%s*(%d+)")
    if questID then
        return tonumber(questID)
    end

    return nil
end

local indexedFaction

local function GetQuestFaction()
    local faction = UnitFactionGroup("player")
    if type(issecretvalue) == "function" and issecretvalue(faction) then return nil end
    if faction == "Alliance" or faction == "Horde" then return faction end
end

-- Use one faction snapshot for both lookups. A neutral character can browse
-- the shared title without inheriting a quest link from a name override.
local function ResolveQuestKey(entry)
    if entry.questIdsByFaction then
        return entry.questIdsByFaction[indexedFaction] or entry.questName
    end
    return entry.questId
        or (entry.questName and addon.QuestIdOverrides and addon.QuestIdOverrides[entry.questName])
        or entry.questName
end

-- A reward's first quest for this character: the one its own faction has, if the data names one
local function GetFirstQuest(entry)
    for _, other in ipairs(entry.otherQuests or EMPTY) do
        if other.faction and other.faction == indexedFaction then return other end
    end
    return entry
end

-- The quest key the Quests tab lists a reward under, or nil when the data names no quest for it.
-- A reward can have several quests: currentKey stays when it is one of them.
function addon:GetQuestKeyForRecord(recordID, currentKey)
    local current = self.questIndex[currentKey]
    if current and current[recordID] then return currentKey end
    local entry = self.DecorToQuestLookup and self.DecorToQuestLookup[recordID]
    return entry and ResolveQuestKey(GetFirstQuest(entry))
end

-- Request async loading of quest title
local function RequestQuestTitle(questID)
    if not questID or addon.questTitleCache[questID] or addon.pendingQuestLoads[questID] then
        return
    end
    if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        addon.pendingQuestLoads[questID] = true
        C_QuestLog.RequestLoadQuestByID(questID)
    end
end

-- Build quest index from scraped WowDB data and decor records
function addon:BuildQuestIndex()
    if not self.dataLoaded then
        self:Debug("Cannot build quest index: data not loaded")
        return
    end

    -- Guard: prevent QUEST_DATA_LOAD_RESULT from calling BuildQuestHierarchy
    -- while we're still building the index (step 2 hasn't populated zones yet)
    self.buildingQuestIndex = true
    indexedFaction = GetQuestFaction()

    local startTime = debugprofilestop()

    -- Clear existing data
    wipe(self.questIndex)
    wipe(self.questSortedRecords)
    wipe(self.questAllZones)
    wipe(self.questTitleCache)
    self.questTitleFallback = {}
    wipe(self.pendingQuestLoads)

    local questCount = 0
    local scrapedCount = 0

    local function IndexQuest(recordID, questData)
        local questKey = ResolveQuestKey(questData)
        if not questKey then return end
        if not self.questIndex[questKey] then
            self.questIndex[questKey] = {}
            questCount = questCount + 1
        end
        self.questIndex[questKey][recordID] = true

        -- Cache the quest name from scraped data
        -- Numeric keys: store in fallback so RequestQuestTitle can fire async localization
        -- String keys: store in questTitleCache (can't be localized via API)
        if questData.questName then
            if type(questKey) == "number" then
                self.questTitleFallback[questKey] = questData.questName
            else
                self.questTitleCache[questKey] = questData.questName
            end
        end

        -- Request title loading for numeric IDs (to get localized names)
        if type(questKey) == "number" then
            RequestQuestTitle(questKey)
        end

        scrapedCount = scrapedCount + 1
    end

    -- Primary source: Use scraped DecorToQuestLookup
    -- WowDB decorId = WoW API's HousingCatalogEntryID.recordID (decorID)
    if self.DecorToQuestLookup then
        for recordID, questData in pairs(self.DecorToQuestLookup) do
            -- Only index if the record exists in our data (ResolveRecord covers HiddenInCatalog items)
            if self:ResolveRecord(recordID) then
                IndexQuest(recordID, GetFirstQuest(questData))
                for _, other in ipairs(questData.otherQuests or EMPTY) do
                    if not other.faction then IndexQuest(recordID, other) end
                end
            end
        end
    end

    -- Build zone caches from QuestSourceData (provides zone → quest mapping)
    -- questAllZones: all zones per quest (for multi-zone hierarchy placement)
    if self.QuestSourceData then
        for zoneName, quests in pairs(self.QuestSourceData) do
            local expansionKey = ZONE_TO_EXPANSION[zoneName] or "QUESTS_UNKNOWN_EXPANSION"
            for _, questInfo in ipairs(quests) do
                local questKey = ResolveQuestKey(questInfo)
                if questKey and self.questIndex[questKey] then
                    local zoneEntry = { zoneName = zoneName, expansionKey = expansionKey }

                    -- All-zones list for multi-zone hierarchy
                    local allZones = self.questAllZones[questKey]
                    if not allZones then
                        allZones = {}
                        self.questAllZones[questKey] = allZones
                    end
                    table.insert(allZones, zoneEntry)
                end
            end
        end
    end

    -- Build set of already-indexed records to prevent sourceText fallback duplicates
    local indexedRecords = {}
    for _, records in pairs(self.questIndex) do
        for recordID in pairs(records) do
            indexedRecords[recordID] = true
        end
    end

    -- Secondary source: Parse sourceText from records (fallback for any missed)
    local parsedCount = 0
    for recordID, record in pairs(self.decorRecords) do
        if not indexedRecords[recordID] and record.sourceText and record.sourceText ~= "" then
            local questID = ParseQuestID(record.sourceText)
            if questID then
                if not self.questIndex[questID] then
                    -- Found a quest not in scraped data
                    self.questIndex[questID] = {}
                    questCount = questCount + 1
                    RequestQuestTitle(questID)
                    parsedCount = parsedCount + 1
                end
                -- Add record to quest (new or existing)
                self.questIndex[questID][recordID] = true
            end
        end
    end

    -- Pre-build sorted record lists (all call sites are read-only ipairs)
    for questKey, records in pairs(self.questIndex) do
        local sorted = {}
        for recordID in pairs(records) do
            sorted[#sorted + 1] = recordID
        end
        table.sort(sorted)
        self.questSortedRecords[questKey] = sorted
    end

    self.buildingQuestIndex = false

    -- Reset zone index so it rebuilds with the now-populated quest data
    self:ResetZoneIndex()

    local elapsedMs = math.floor(debugprofilestop() - startTime)
    self:Debug(string.format("Built quest index: %d quests (%d scraped, %d parsed) in %d ms",
        questCount, scrapedCount, parsedCount, elapsedMs))
end

-- Build quest hierarchy (expansion > zone > quests)
function addon:BuildQuestHierarchy()
    local startTime = debugprofilestop()

    -- Clear existing hierarchy
    wipe(self.questHierarchy)

    -- Helper: insert questKey into a zone within the hierarchy
    local function InsertIntoHierarchy(questKey, zoneName, expansionKey)
        if not self.questHierarchy[expansionKey] then
            self.questHierarchy[expansionKey] = {
                order = EXPANSION_ORDER[expansionKey] or 0,
                zones = {},
            }
        end
        if not self.questHierarchy[expansionKey].zones[zoneName] then
            self.questHierarchy[expansionKey].zones[zoneName] = {}
        end
        table.insert(self.questHierarchy[expansionKey].zones[zoneName], questKey)
    end

    -- Group quests by expansion and zone (multi-zone quests appear in all applicable zones)
    for questKey in pairs(self.questIndex) do
        local zones = self.questAllZones[questKey]
        if zones then
            for _, zoneEntry in ipairs(zones) do
                InsertIntoHierarchy(questKey, zoneEntry.zoneName, zoneEntry.expansionKey)
            end
        else
            -- Fallback for quests from secondary source (sourceText parsing, not in QuestSourceData)
            InsertIntoHierarchy(questKey, addon.L["QUESTS_UNKNOWN_ZONE"], "QUESTS_UNKNOWN_EXPANSION")
        end
    end

    -- Helper to get quest difficulty level (only works for numeric IDs)
    local function GetQuestLevel(questKey)
        if type(questKey) ~= "number" then return 0 end
        if not C_QuestLog or not C_QuestLog.GetQuestDifficultyLevel then return 0 end
        return C_QuestLog.GetQuestDifficultyLevel(questKey) or 0
    end

    -- Sort quests within each zone by level then title. Levels and title keys are read once
    -- per quest, not once per comparison.
    local function GetTitle(questKey) return addon:GetQuestTitle(questKey) end
    for _, expData in pairs(self.questHierarchy) do
        for _, quests in pairs(expData.zones) do
            local levels = {}
            for _, questKey in ipairs(quests) do levels[questKey] = GetQuestLevel(questKey) end
            local titleKeys = addon:GetNameSortKeys(quests, GetTitle)
            table.sort(quests, function(a, b)
                if levels[a] ~= levels[b] then return levels[a] < levels[b] end
                if titleKeys[a] ~= titleKeys[b] then return titleKeys[a] < titleKeys[b] end
                return tostring(a) < tostring(b)  -- quest IDs and scraped names share one list
            end)
        end
    end

    self.questIndexBuilt = true
    self:InvalidateProgressCache()

    local elapsedMs = math.floor(debugprofilestop() - startTime)
    self:Debug(string.format("Built quest hierarchy in %d ms", elapsedMs))
end

-- Keep the index lazy. Recover a neutral or unavailable tag on faction
-- selection or the next world entry, including cached synchronous titles.
local function RefreshFactionQuests()
    if not addon.dataLoaded or not addon.questIndexBuilt or addon.buildingQuestIndex then return end
    local faction = GetQuestFaction()
    if not faction or faction == indexedFaction then return end
    addon:BuildQuestIndex()
    addon:BuildQuestHierarchy()
    addon:FireEvent(addon.Events.QUEST_FACTION_CHANGED)
end

addon:RegisterWoWEvent("NEUTRAL_FACTION_SELECT_RESULT", function(success)
    if success then RefreshFactionQuests() end
end)
addon:RegisterWoWEvent("PLAYER_ENTERING_WORLD", RefreshFactionQuests)

-- Get sorted list of expansion keys (newest first, Unknown last)
function addon:GetSortedExpansions()
    local expansions = {}
    for expansionKey in pairs(self.questHierarchy) do
        table.insert(expansions, expansionKey)
    end

    table.sort(expansions, function(a, b)
        local orderA = EXPANSION_ORDER[a] or 0
        local orderB = EXPANSION_ORDER[b] or 0
        return orderA > orderB  -- Higher order = newer = first
    end)

    return expansions
end

-- Get sorted list of zone names within an expansion
function addon:GetSortedZones(expansionKey)
    local expData = self.questHierarchy[expansionKey]
    if not expData then return {} end

    local zones = {}
    for zoneName in pairs(expData.zones) do
        table.insert(zones, zoneName)
    end

    self:SortByName(zones,
        function(zoneName) return self:GetLocalizedZoneName(zoneName) end,
        function(zoneName) return zoneName end)
    return zones
end

-- Get quests for a specific zone
function addon:GetQuestsForZone(expansionKey, zoneName)
    local expData = self.questHierarchy[expansionKey]
    if not expData or not expData.zones[zoneName] then return {} end
    return expData.zones[zoneName]
end

-- Get record IDs for a specific quest (returns cached sorted array)
-- questKey can be a numeric questID or a string questName
function addon:GetRecordsForQuest(questKey)
    return self.questSortedRecords[questKey] or EMPTY
end

-- Get collection progress for a quest (owned/total decor items)
-- questKey can be a numeric questID or a string questName
function addon:GetQuestCollectionProgress(questKey)
    local records = self.questIndex[questKey]
    if not records then return 0, 0 end
    return self:CountOwnedInRecordSet(records)
end

-- Counts each reward once, even when several of the quests give it. Pass one `seen` table
-- to several calls to count across all of them.
local function CountOwnedInQuests(questKeys, seen)
    local owned, total = 0, 0
    for _, questKey in ipairs(questKeys) do
        local qOwned, qTotal = addon:CountOwnedInRecordSet(addon.questIndex[questKey] or EMPTY, seen)
        owned = owned + qOwned
        total = total + qTotal
    end
    return owned, total
end

-- Get collection progress for a zone
function addon:GetZoneCollectionProgress(expansionKey, zoneName)
    return CountOwnedInQuests(self:GetQuestsForZone(expansionKey, zoneName), {})
end

-- Get collection progress for an expansion (deduped: rewards of several zones or quests counted once)
function addon:GetExpansionCollectionProgress(expansionKey)
    local expData = self.questHierarchy[expansionKey]
    if not expData then return 0, 0 end

    local owned, total = 0, 0
    local seen = {}
    for _, questKeys in pairs(expData.zones) do
        local zoneOwned, zoneTotal = CountOwnedInQuests(questKeys, seen)
        owned = owned + zoneOwned
        total = total + zoneTotal
    end

    return owned, total
end

function addon:GetQuestUniqueCollectionProgress()
    return self:CountOwnedInRecordIndex(self.questIndex)
end

-- Get quest title (with placeholder fallback)
-- questKey can be a numeric questID or a string questName (for quests without IDs)
function addon:GetQuestTitle(questKey)
    if not questKey then return nil end

    -- Check cache first (includes scraped quest names)
    local cached = self.questTitleCache[questKey]
    if cached then return cached end

    -- For string keys (quests without IDs), check locale table first, then use English name
    if type(questKey) == "string" then
        local title = self.questTitleLocale[questKey] or questKey
        self.questTitleCache[questKey] = title
        return title
    end

    -- Try to get title from WoW API for numeric IDs
    if C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local title = C_QuestLog.GetTitleForQuestID(questKey)
        if title and title ~= "" then
            self.questTitleCache[questKey] = title
            return title
        end
    end

    -- Fall back to scraped English name (displays while async load is pending)
    local fallback = self.questTitleFallback and self.questTitleFallback[questKey]
    if fallback then return fallback end

    -- Return placeholder
    return string.format(self.L["QUESTS_UNKNOWN_QUEST"], questKey)
end

-- Get total quest count (matches SavedVars pattern)
function addon:GetQuestCount()
    local count = 0
    for _ in pairs(self.questIndex) do count = count + 1 end
    return count
end

-- Handle quest data load completion
addon:RegisterWoWEvent("QUEST_DATA_LOAD_RESULT", function(questID, success)
    if not addon.pendingQuestLoads[questID] then return end
    addon.pendingQuestLoads[questID] = nil

    -- Cache title on success
    if success and C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local title = C_QuestLog.GetTitleForQuestID(questID)
        if title and title ~= "" then
            addon.questTitleCache[questID] = title
        end
    end

    -- Signal when all pending title loads are resolved
    -- Guard: don't rebuild hierarchy if BuildQuestIndex is still running
    -- (RequestQuestTitle can fire synchronous QUEST_DATA_LOAD_RESULT during step 1,
    -- before step 2 has populated questAllZones), or if /hc retry has dropped the index:
    -- the hierarchy build would mark the old one as built
    if not next(addon.pendingQuestLoads) and addon.questIndexBuilt and not addon.buildingQuestIndex then
        addon:BuildQuestHierarchy()
        addon:FireEvent("QUEST_ALL_TITLES_LOADED")
    end
end)
