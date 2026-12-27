--[[
    Housing Codex - Index.lua
    Search and filter indexes for fast queries
]]

local _, addon = ...

addon.indexes = {
    collected = {},
    searchText = {},  -- [recordID] = every searchable text of the decor, normalized
}

addon.indexesBuilt = false
addon.byWordIndexBuilt = false

function addon:ResetAllIndexFlags()
    self.indexesBuilt = false
    self.byWordIndexBuilt = false
    self.achievementIndexBuilt = false
    self.achievementHierarchyBuilt = false
    self.questIndexBuilt = false
    self.vendorIndexBuilt = false
    self.dropIndexBuilt = false
    self.craftingIndexBuilt = false
    self.pvpIndexBuilt = false
    self.renownIndexBuilt = false
    if self.ResetZoneIndex then
        self:ResetZoneIndex()
    end
end

-- Strip WoW escape sequences (colors, hyperlinks, textures, newlines) from sourceText
-- NOTE: tostring() required because C_StringUtil.StripHyperlinks returns stringView type
local function StripSourceMarkup(text)
    if C_StringUtil and C_StringUtil.StripHyperlinks then
        return tostring(C_StringUtil.StripHyperlinks(text, false, false, true, false, false))
    end
    return text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|n", " ")
end

function addon:BuildCollectedIndex()
    if not self.dataLoaded then
        self:Debug("Cannot build indexes: data not loaded")
        return
    end

    local startTime = debugprofilestop()

    wipe(self.indexes.collected)

    -- Build collected index from records
    for recordID, record in pairs(self.decorRecords) do
        if record.isCollected then
            self.indexes.collected[recordID] = true
        end
    end

    self.indexesBuilt = true
    wipe(self.countCache)

    local elapsedMs = math.floor(debugprofilestop() - startTime)
    self:Debug(string.format("Built collected index in %d ms", elapsedMs))
end

-- Vendors whose localized name the client did not have when it was last asked
local unnamedVendors = {}

local function AreNamesEnglish()
    local locale = GetLocale()
    return locale == "enUS" or locale == "enGB"
end

function addon:BuildWordIndex()
    if not self.dataLoaded then return end
    if self.byWordIndexBuilt then return end

    local startTime = debugprofilestop()

    local textsByRecord = {}
    local function AddText(recordID, text)
        if not text or text == "" then return end
        local texts = textsByRecord[recordID]
        if not texts then
            texts = {}
            textsByRecord[recordID] = texts
        end
        texts[#texts + 1] = text
    end

    local function IndexRecord(recordID, record)
        AddText(recordID, record.name)

        -- Scraped English names, so an English item name works on every client
        local vendorItem = self.VendorItemFallback and self.VendorItemFallback[recordID]
        AddText(recordID, vendorItem and vendorItem.name)
        AddText(recordID, self.DropDecorNames and self.DropDecorNames[recordID])

        if record.sourceText and record.sourceText ~= "" then
            AddText(recordID, StripSourceMarkup(record.sourceText))
        end

        if addon:IsPromoDecor(recordID) then
            AddText(recordID, "promotional")
        end
    end

    for recordID, record in pairs(self.decorRecords) do
        IndexRecord(recordID, record)
    end

    -- Also index hidden-catalog items resolved via ResolveRecord (fallbackRecords).
    -- Skip `false` sentinels (negative cache for confirmed-unresolvable recordIDs).
    for recordID, record in pairs(self.fallbackRecords) do
        if record ~= false then
            IndexRecord(recordID, record)
        end
    end

    -- A record's source line may not name its drop source (another source can fill it), so the
    -- label is indexed here: in English for every client, and as shown where it differs
    for _, sources in pairs(self.DropSourceData or {}) do
        for _, source in ipairs(sources) do
            local localizedName = self:GetLocalizedSourceName(source.sourceName)
            if localizedName == source.sourceName then localizedName = nil end
            for _, decorId in ipairs(source.decorIds or {}) do
                AddText(decorId, source.sourceName)
                AddText(decorId, localizedName)
            end
        end
    end

    -- Vendor NPC names: typing a vendor name in Decor search surfaces every
    -- decor they sell (not just items whose sourceText happens to name them).
    -- VendorIndex registers an eager DATA_LOADED handler that builds the vendor
    -- index and invalidates byWordIndexBuilt, so the flag is always set by the
    -- time BuildWordIndex runs — whether on first load or /hc retry.
    wipe(unnamedVendors)
    if self.vendorIndexBuilt then
        local namesAreEnglish = AreNamesEnglish()
        for npcId, vendorEntry in pairs(self.vendorIndex) do
            local localizedName
            if not namesAreEnglish then
                localizedName = self:GetLocalizedNPCName(npcId)
                if not localizedName then unnamedVendors[npcId] = true end
            end
            for _, decorId in ipairs(vendorEntry.decorIds or {}) do
                AddText(decorId, vendorEntry.npcName)
                AddText(decorId, localizedName)
            end
        end
    end

    -- Reputation/friendship faction names: Decor search should understand the
    -- gated source name as well as the merchant NPC that physically sells it.
    if self.GetRenownSourcesForDecor then
        if not self.renownIndexBuilt then self:BuildRenownIndex() end
        for decorId, sources in pairs(self.renownSourcesByDecorID or {}) do
            for _, source in ipairs(sources) do
                local faction = source.faction
                if faction then
                    AddText(decorId, faction.label)
                    if faction.localizedLabel ~= faction.label then
                        AddText(decorId, faction.localizedLabel)
                    end
                end
            end
        end
    end

    -- A search word never holds a line break, so it cannot match across two texts
    wipe(self.indexes.searchText)
    for recordID, texts in pairs(textsByRecord) do
        self.indexes.searchText[recordID] = self:NormalizeSearchText(table.concat(texts, "\n"))
    end

    self.byWordIndexBuilt = true

    local elapsedMs = math.floor(debugprofilestop() - startTime)
    self:Debug(string.format("Built word index in %d ms", elapsedMs))
end

local vendorNameAttempts = 0            -- lookups made since the latest search
local vendorNameRetryScheduled = false
local announcingVendorNames = false

local function ScheduleVendorNameRetry()
    local delay = addon.CONSTANTS.TIMER.NPC_NAME_RETRIES[vendorNameAttempts + 1]
    if vendorNameRetryScheduled or not delay or not next(unnamedVendors) then return end
    vendorNameRetryScheduled = true

    C_Timer.After(delay, function()
        vendorNameRetryScheduled = false
        vendorNameAttempts = vendorNameAttempts + 1

        local arrived = false
        for npcId in pairs(unnamedVendors) do
            if addon:GetLocalizedNPCName(npcId) then
                unnamedVendors[npcId] = nil
                arrived = true
            end
        end
        if arrived then
            addon.byWordIndexBuilt = false
            announcingVendorNames = true
            addon:FireEvent(addon.Events.VENDOR_NAMES_LOADED)
            announcingVendorNames = false
        end
        ScheduleVendorNameRetry()
    end)
end

-- Asks again, a few times after each search, for the vendor names the index lacks.
-- VENDOR_NAMES_LOADED fires when some arrive; matching again because of it is not a new search.
function addon:RetryVendorNames()
    if announcingVendorNames then return end
    vendorNameAttempts = 0
    ScheduleVendorNameRetry()
end

local askedForAllVendorNames = false

-- For a list that shows vendor names. The first call asks for every vendor's name; from then
-- on unnamedVendors holds the ones still missing.
function addon:RequestVendorNames()
    if not self.vendorIndexBuilt or AreNamesEnglish() then return end
    if not askedForAllVendorNames then
        askedForAllVendorNames = true
        for npcId in pairs(self.vendorIndex) do
            if not self:GetLocalizedNPCName(npcId) then unnamedVendors[npcId] = true end
        end
    end
    self:RetryVendorNames()
end

-- An exact patch version such as 12.0.7, answered from patch metadata instead of the word index
function addon:IsPatchVersionQuery(searchText)
    return string.match(searchText, "^%d+%.%d+$") ~= nil
        or string.match(searchText, "^%d+%.%d+%.%d+$") ~= nil
end

function addon:SearchByText(searchText)
    if not searchText or searchText == "" then
        return self:GetAllRecordIDs()
    end

    local results = {}
    local searchLower = self:NormalizeSearchText(searchText)
    if self:IsPatchVersionQuery(searchLower) then
        for recordID, patch in pairs(self.DecorAddedPatchByRecordID or {}) do
            if patch == searchLower then
                local record = self:ResolveRecord(recordID)
                if record then
                    table.insert(results, recordID)
                end
            end
        end
        return results
    end

    -- Letters outside ASCII are bytes 128-255
    local words, hasLongWord = {}, false
    for word in string.gmatch(searchLower, "[%w\128-\255]+") do
        table.insert(words, word)
        hasLongWord = hasLongWord or #word >= 2
    end

    -- Single ASCII letters narrow a search but say nothing alone, like punctuation
    if not hasLongWord then return results end

    -- Every word must appear somewhere in the record's text, also inside a longer word:
    -- Chinese has no spaces between words
    for recordID, text in pairs(self.indexes.searchText) do
        local matchesAll = true
        for _, word in ipairs(words) do
            if not string.find(text, word, 1, true) then
                matchesAll = false
                break
            end
        end
        if matchesAll then
            table.insert(results, recordID)
        end
    end

    return results
end

--------------------------------------------------------------------------------
-- Public: Source Classification
--------------------------------------------------------------------------------

local function MarkSourceSet(target, decorId)
    local id = tonumber(decorId)
    if id and id > 0 then target[id] = true end
end

local function EnsureRecordSourceSets(owner)
    if owner.recordSourceSetsBuilt then return end

    owner.achievementSourceDecorIds = owner.achievementSourceDecorIds or {}
    owner.craftingSourceDecorIds = owner.craftingSourceDecorIds or {}
    wipe(owner.achievementSourceDecorIds)
    wipe(owner.craftingSourceDecorIds)

    for _, achievementData in pairs(owner.AchievementSourceData or {}) do
        for _, decorId in ipairs(achievementData.decorIds or {}) do
            MarkSourceSet(owner.achievementSourceDecorIds, decorId)
        end
    end

    for _, crafts in pairs(owner.CraftingSourceData or {}) do
        for _, craft in ipairs(crafts or {}) do
            MarkSourceSet(owner.craftingSourceDecorIds, craft.decorId)
        end
    end

    owner.recordSourceSetsBuilt = true
end

function addon:GetRecordSourceKind(recordID)
    local id = tonumber(recordID)
    if not id then return "OTHER" end

    -- The achievement that awards a vendor-gated decor is where its first copy comes
    -- from; the vendor only sells extra copies once it is earned.
    if not self.achievementIndexBuilt and self.BuildAchievementIndex then
        self:BuildAchievementIndex()
    end
    if self.DecorVendorGateRewards and self.DecorVendorGateRewards[id] then
        return "ACHIEVEMENTS"
    end

    if self.HasVendorSource and self:HasVendorSource(id) then
        return "VENDORS"
    end

    if self.DecorToQuestLookup and self.DecorToQuestLookup[id] then
        return "QUESTS"
    end

    EnsureRecordSourceSets(self)
    if self.achievementSourceDecorIds and self.achievementSourceDecorIds[id] then
        return "ACHIEVEMENTS"
    end

    if not self.decorDropSourceText and self.BuildDropSourceLookup then
        self:BuildDropSourceLookup()
    end
    if self.GetDropSourceText and self:GetDropSourceText(id) then
        return "DROPS"
    end

    if self.craftingSourceDecorIds and self.craftingSourceDecorIds[id] then
        return "PROFESSIONS"
    end

    return "OTHER"
end

-- Event Handlers
addon:RegisterInternalEvent("DATA_LOADED", function()
    addon.recordSourceSetsBuilt = false
    addon:BuildCollectedIndex()
end)
