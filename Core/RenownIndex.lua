--[[
    Housing Codex - RenownIndex.lua
    Reputation-to-decor index building. Groups factions by expansion,
    resolves live standing via WoW API.
    Cross-references vendor NPCs against VendorSourceData for real decorIds.
]]

local _, addon = ...
local L = addon.L

-- Standing name → reaction luaIndex for requirement comparison (English names from RenownSourceData)
local STANDING_REACTION = {
    ["Hated"] = 1, ["Hostile"] = 2, ["Unfriendly"] = 3, ["Neutral"] = 4,
    ["Friendly"] = 5, ["Honored"] = 6, ["Revered"] = 7, ["Exalted"] = 8,
}

-- Friendship rank names → locale key. The WoW friendship API only returns the
-- player's CURRENT rank name (repInfo.reaction); it does not expose localized
-- names for arbitrary target ranks. We ship addon-side translations for known
-- required ranks.
local FRIENDSHIP_STANDING_KEYS = {
    ["Ally"] = "RENOWN_STANDING_ALLY",
    ["Friend"] = "RENOWN_STANDING_FRIEND",
    ["Good Friend"] = "RENOWN_STANDING_GOOD_FRIEND",
}

-- C_Reputation.GetFactionDataByID returns localized .name for any factionID
-- in the shared standard/renown/friendship ID space, even for factions the
-- player has never interacted with (when the client has the faction data).
-- Returns nil if the API is unavailable or the faction ID is unknown.
local function GetFactionDataByID(factionID)
    if not factionID then return nil end
    if not C_Reputation or not C_Reputation.GetFactionDataByID then return nil end
    return C_Reputation.GetFactionDataByID(factionID)
end

local function GetMajorFactionData(factionID)
    if not factionID then return nil end
    if not C_MajorFactions or not C_MajorFactions.GetMajorFactionData then return nil end
    return C_MajorFactions.GetMajorFactionData(factionID)
end

local function HasMaximumRenown(factionID)
    if not factionID then return false end
    if not C_MajorFactions or not C_MajorFactions.HasMaximumRenown then return false end
    return C_MajorFactions.HasMaximumRenown(factionID) == true
end

local function GetFriendshipReputation(factionID)
    if not factionID then return nil end
    if not C_GossipInfo or not C_GossipInfo.GetFriendshipReputation then return nil end
    return C_GossipInfo.GetFriendshipReputation(factionID)
end

local function GetFriendshipReputationRanks(friendshipFactionID)
    if not friendshipFactionID then return nil end
    if not C_GossipInfo or not C_GossipInfo.GetFriendshipReputationRanks then return nil end
    return C_GossipInfo.GetFriendshipReputationRanks(friendshipFactionID)
end

-- Same order as the standing info, so search matches the name a card shows.
local function ResolveFactionLocalizedName(factionID)
    if not factionID then return nil end
    local data = GetMajorFactionData(factionID)
    if data and data.name then return data.name end
    data = GetFactionDataByID(factionID)
    return data and data.name
end

local function FormatRenownLevel(level)
    local value = tonumber(level) or 0
    if type(RENOWN_LEVEL_LABEL) == "string" then
        return RENOWN_LEVEL_LABEL:format(value)
    end
    return string.format(L["RENOWN_RANK_FORMAT"], value)
end

local function ClampProgress(value, maxValue)
    value = value or 0
    maxValue = maxValue or 0
    if value < 0 then return 0 end
    if maxValue > 0 and value > maxValue then return maxValue end
    return value
end

local function StandingLabel(reactionIdx)
    return GetText("FACTION_STANDING_LABEL" .. (reactionIdx or 4), UnitSex("player"))
end

-- Runtime data structures
addon.renownHierarchy = {}         -- { [expansionKey] = { factions = {...} } }
addon.renownFactionByID = {}
addon.renownIndexBuilt = false
addon.renownProgressCache = {}     -- { [factionID] = { owned, total } }
addon.renownExpansionProgressCache = {}
addon.renownStandingCache = {}     -- { [factionID] = standing info }
addon.renownSourcesByDecorID = {}  -- { [decorId] = { sourceAssociation, ... } }
addon.renownFactionsByVendorNPCID = {} -- { [npcId] = { factionEntry, ... } }
addon.renownSourcesByVendorDecorID = {} -- { [npcId] = { [decorId] = { sourceAssociation, ... } } }

-- NPC ID → decorIds lookup built from VendorSourceData
local vendorNPCDecorLookup = nil   -- { [npcId] = { decorId1, decorId2, ... } }

local function GetRequirementSortValue(kind, requiredStanding, requiredRankLevel)
    if requiredRankLevel then return tonumber(requiredRankLevel) end
    if not requiredStanding then return nil end
    if kind == "standard" then return STANDING_REACTION[requiredStanding] end
    return tonumber(requiredStanding:match("%d+"))
end

--------------------------------------------------------------------------------
-- Vendor Cross-Reference
--------------------------------------------------------------------------------

local function BuildVendorNPCLookup()
    if vendorNPCDecorLookup then return end
    vendorNPCDecorLookup = {}

    if not addon.VendorSourceData then return end

    for _, zones in pairs(addon.VendorSourceData) do
        for _, vendors in pairs(zones) do
            for _, vendorData in ipairs(vendors) do
                local npcId = vendorData.npcId
                if npcId and vendorData.decorIds then
                    local existing = vendorNPCDecorLookup[npcId]
                    if not existing then
                        existing = {}
                        vendorNPCDecorLookup[npcId] = existing
                    end
                    local seen = {}
                    for _, id in ipairs(existing) do seen[id] = true end
                    for _, decorId in ipairs(vendorData.decorIds) do
                        if not seen[decorId] then
                            existing[#existing + 1] = decorId
                            seen[decorId] = true
                        end
                    end
                end
            end
        end
    end
end

local function ResolveDecorEntriesForFaction(factionData)
    BuildVendorNPCLookup()

    local entries = {}   -- { { decorId = N, requiredStanding = "Standing" }, ... }
    local seen = {}
    local sourceOrder = 0

    local function addEntry(decorId, requiredStanding, requiredRankLevel, factionSide)
        if not decorId or seen[decorId] then return end
        sourceOrder = sourceOrder + 1
        table.insert(entries, {
            decorId = decorId,
            requiredStanding = requiredStanding,
            requiredRankLevel = requiredRankLevel,
            factionSide = factionData.factionSide or factionSide,
            sourceOrder = sourceOrder,
        })
        seen[decorId] = true
    end

    -- First: check static rewards for pre-populated decorIds with per-item standing
    if factionData.rewards then
        for _, reward in ipairs(factionData.rewards) do
            addEntry(reward.decorId, reward.requiredStanding, reward.requiredRankLevel, reward.factionSide)
        end
    end

    -- Second: cross-reference vendor NPC IDs against VendorSourceData
    -- When vendor.decorIds is present (scraper-populated, faction-scoped), use it directly.
    -- Fall back to NPC lookup only when absent (all NPC items get faction-level requiredStanding).
    local factionReq = factionData.requiredStanding
    if factionData.vendors then
        local function addDecorList(list)
            for _, decorId in ipairs(list) do
                addEntry(decorId, factionReq)
            end
        end
        for _, vendor in ipairs(factionData.vendors) do
            if vendor.decorIds then
                -- Faction-scoped vendor decor list (prevents shared NPC inventory leaking)
                addDecorList(vendor.decorIds)
            else
                -- Fallback: full NPC inventory from VendorSourceData
                local npcDecors = vendorNPCDecorLookup[vendor.npcId]
                if npcDecors then addDecorList(npcDecors) end
            end
        end
    end

    -- Show progressive reward families in unlock order while preserving the
    -- generated order for ties and for rows without a known requirement.
    table.sort(entries, function(a, b)
        local aRequirement = GetRequirementSortValue(
            factionData.kind, a.requiredStanding, a.requiredRankLevel)
        local bRequirement = GetRequirementSortValue(
            factionData.kind, b.requiredStanding, b.requiredRankLevel)
        if aRequirement ~= bRequirement then
            if aRequirement == nil then return false end
            if bRequirement == nil then return true end
            return aRequirement < bRequirement
        end
        return a.sourceOrder < b.sourceOrder
    end)

    local plainIds = {}
    for _, entry in ipairs(entries) do
        entry.sourceOrder = nil
        table.insert(plainIds, entry.decorId)
    end

    return entries, plainIds
end

local function AddToListMap(index, key, value)
    if not key then return end
    local list = index[key]
    if not list then
        list = {}
        index[key] = list
    end
    table.insert(list, value)
end

local function AddFactionToVendorIndex(index, npcId, factionEntry)
    if not npcId then return end
    local factions = index[npcId]
    if not factions then
        factions = {}
        index[npcId] = factions
    end
    for _, existing in ipairs(factions) do
        if existing.factionID == factionEntry.factionID then return end
    end
    table.insert(factions, factionEntry)
end

local function IndexFactionSources(factionEntry)
    local associationsByDecorID = {}
    for _, decorEntry in ipairs(factionEntry.resolvedDecorEntries or {}) do
        local association = {
            faction = factionEntry,
            requiredStanding = decorEntry.requiredStanding,
            requiredRankLevel = decorEntry.requiredRankLevel,
            factionSide = decorEntry.factionSide,
        }
        associationsByDecorID[decorEntry.decorId] = association
        AddToListMap(addon.renownSourcesByDecorID, decorEntry.decorId, association)
    end

    for _, vendor in ipairs(factionEntry.vendors or {}) do
        AddFactionToVendorIndex(addon.renownFactionsByVendorNPCID, vendor.npcId, factionEntry)
        local vendorDecorIDs = vendor.decorIds or factionEntry.resolvedDecorIds or {}
        for _, decorId in ipairs(vendorDecorIDs) do
            local association = associationsByDecorID[decorId]
            if association then
                -- A faction's merchants can have different stock. Keep the
                -- tooltip list in the same scope as the Vendors tab gate.
                AddToListMap(factionEntry.vendorsByDecorID, decorId, vendor)
                local vendorSources = addon.renownSourcesByVendorDecorID[vendor.npcId]
                if not vendorSources then
                    vendorSources = {}
                    addon.renownSourcesByVendorDecorID[vendor.npcId] = vendorSources
                end
                AddToListMap(vendorSources, decorId, association)
            end
        end
    end
end

local function SortSourceAssociationLists(index)
    for _, associations in pairs(index) do
        table.sort(associations, function(a, b)
            local aValue = GetRequirementSortValue(
                a.faction.kind, a.requiredStanding, a.requiredRankLevel)
            local bValue = GetRequirementSortValue(
                b.faction.kind, b.requiredStanding, b.requiredRankLevel)
            if aValue ~= bValue then
                if aValue == nil then return false end
                if bValue == nil then return true end
                return aValue < bValue
            end
            return a.faction.factionID < b.faction.factionID
        end)
    end
end

--------------------------------------------------------------------------------
-- Standing Resolution
-- Note: All rep APIs have SecretArguments=AllowedWhenUntainted.
-- Call sites (timers, event handlers) are untainted; do not call from
-- tainted click/hook contexts.
--------------------------------------------------------------------------------

local function GetStandardStanding(factionID)
    local data = GetFactionDataByID(factionID)
    if not data then return nil end

    local reaction = data.reaction  -- luaIndex 1-8
    local standingText = StandingLabel(reaction)
    local currentValue = data.currentStanding or 0
    local minValue = data.currentReactionThreshold or 0
    local maxValue = data.nextReactionThreshold or 1
    local isMaxed = reaction == (MAX_REPUTATION_REACTION or 8)  -- Exalted
    local range = maxValue - minValue
    local progressMax = isMaxed and 1 or (range > 0 and range or 1)
    local progress = isMaxed and 1 or (range > 0 and ClampProgress(currentValue - minValue, progressMax) or 0)
    local progressPct = isMaxed and 100 or math.floor(progress / progressMax * 100)

    return {
        standingText = standingText,
        reaction = reaction,
        currentValue = progress,
        maxValue = progressMax,
        progressPct = progressPct,
        isMaxed = isMaxed,
        isUnlocked = true,
        isAccountWide = data.isAccountWide or false,
        factionName = data.name,
    }
end

local function GetRenownStanding(factionID)
    local data = GetMajorFactionData(factionID)
    if not data then return nil end

    if not data.isUnlocked then
        return {
            standingText = L["RENOWN_LOCKED"],
            currentValue = 0,
            maxValue = 1,
            progressPct = 0,
            isMaxed = false,
            isUnlocked = false,
            isAccountWide = true,
            factionName = data.name,
        }
    end

    local hasMax = HasMaximumRenown(factionID)
    local earned = data.renownReputationEarned or 0
    local rawThreshold = data.renownLevelThreshold or 0
    local threshold = rawThreshold > 0 and rawThreshold or 1
    local progressPct = hasMax and 100 or math.floor(earned / threshold * 100)

    return {
        standingText = FormatRenownLevel(data.renownLevel),
        renownLevel = data.renownLevel or 0,
        currentValue = earned,
        maxValue = threshold,
        progressPct = progressPct,
        isMaxed = hasMax,
        isUnlocked = true,
        isAccountWide = true,
        factionName = data.name,
    }
end

local function GetFriendshipStanding(factionID)
    local repInfo = GetFriendshipReputation(factionID)
    if not repInfo or repInfo.friendshipFactionID == 0 then return nil end

    local rankInfo = GetFriendshipReputationRanks(repInfo.friendshipFactionID)
    local standingText = repInfo.reaction or StandingLabel(4)
    local currentValue = repInfo.standing or 0

    -- Use nextThreshold (current rank ceiling), not maxRep (lifetime faction cap)
    -- Matches Blizzard FriendshipStatusBar.lua:72
    local maxValue = repInfo.nextThreshold or 0
    local minValue = repInfo.reactionThreshold or 0

    -- Nil nextThreshold is definitive max-rank signal (Blizzard FriendshipStatusBar.lua:50)
    local isMaxed = repInfo.nextThreshold == nil
        or (rankInfo and rankInfo.currentLevel ~= nil and rankInfo.currentLevel == rankInfo.maxLevel)
    -- Match Blizzard FriendshipStatusBar.lua:50-51 bar values at max rank
    local range = isMaxed and 1 or (maxValue > 0 and (maxValue - minValue) or 1)
    local progress = isMaxed and 1 or (maxValue > 0 and ClampProgress(currentValue - minValue, range) or 0)
    local progressPct = isMaxed and 100 or math.floor(progress / range * 100)

    -- Friendship API doesn't include faction name; piggyback on GetFactionDataByID
    local factionData = GetFactionDataByID(factionID)
    local factionName = factionData and factionData.name

    return {
        standingText = standingText,
        currentValue = progress,
        maxValue = range,
        progressPct = progressPct,
        isMaxed = isMaxed,
        isUnlocked = true,
        isAccountWide = false,
        currentRankLevel = rankInfo and rankInfo.currentLevel or nil,
        factionName = factionName,
    }
end

--------------------------------------------------------------------------------
-- Public API
--------------------------------------------------------------------------------

function addon:HasMetStandingRequirement(factionID)
    local sourceData = self.RenownSourceData and self.RenownSourceData[factionID]
    if not sourceData or not sourceData.requiredStanding then return false end

    local standing = self:GetFactionStandingInfo(factionID)
    if not standing or not standing.isUnlocked then return false end

    local required = sourceData.requiredStanding
    local kind = sourceData.kind

    if kind == "standard" then
        -- Compare reaction values: Friendly=5, Honored=6, Revered=7, Exalted=8
        local reqReaction = STANDING_REACTION[required]
        local curReaction = standing.reaction
        if reqReaction and curReaction then
            return curReaction >= reqReaction
        end
        return standing.isMaxed
    elseif kind == "renown" then
        -- Use raw numeric level from standing struct (locale-independent)
        local reqLevel = tonumber(required:match("%d+"))
        local curLevel = standing.renownLevel
        if reqLevel and curLevel then
            return curLevel >= reqLevel
        end
        return standing.isMaxed
    elseif kind == "friendship" then
        local reqLevel = sourceData.requiredRankLevel or tonumber(required:match("%d+"))
        if reqLevel and standing.currentRankLevel then
            return standing.currentRankLevel >= reqLevel
        end
        return standing.isMaxed
    end

    return false
end

-- Why the current character's faction can never buy a one-faction reward or use a
-- one-faction track, or nil when its faction is fine.
function addon:GetUnmetFactionSideText(factionSide)
    if not factionSide or not self:IsOtherFactionVendor(factionSide) then return nil end
    return L[factionSide == "Horde" and "RENOWN_NEEDS_HORDE" or "RENOWN_NEEDS_ALLIANCE"]
end

-- factionSide is the side of the reward's track or, on a track both factions share, its own:
-- a shared track can hold an Alliance and a Horde version.
function addon:HasMetItemStandingRequirement(factionID, itemReqStanding, requiredRankLevel, factionSide)
    if self:GetUnmetFactionSideText(factionSide) then return false end
    if not itemReqStanding then return true end

    local standing = self:GetFactionStandingInfo(factionID)
    if not standing or not standing.isUnlocked then return false end

    local sourceData = self.RenownSourceData and self.RenownSourceData[factionID]
    if not sourceData then return false end

    local kind = sourceData.kind
    if kind == "standard" then
        local reqReaction = STANDING_REACTION[itemReqStanding]
        local curReaction = standing.reaction
        if reqReaction and curReaction then
            return curReaction >= reqReaction
        end
        return standing.isMaxed
    elseif kind == "renown" then
        -- Use raw numeric level from standing struct (locale-independent)
        local reqLevel = tonumber(itemReqStanding:match("%d+"))
        local curLevel = standing.renownLevel
        if reqLevel and curLevel then
            return curLevel >= reqLevel
        end
        return standing.isMaxed
    elseif kind == "friendship" then
        local reqLevel = requiredRankLevel or tonumber(itemReqStanding:match("%d+"))
        if reqLevel and standing.currentRankLevel then
            return standing.currentRankLevel >= reqLevel
        end
        return standing.isMaxed
    end
    return standing.isMaxed
end

function addon:LocalizeRequiredStanding(requiredStanding, kind, factionID)
    if not requiredStanding then return requiredStanding end

    if kind == "standard" then
        local idx = STANDING_REACTION[requiredStanding]
        if idx then return StandingLabel(idx) end
    elseif kind == "renown" then
        local level = tonumber(requiredStanding:match("%d+"))
        if level then return FormatRenownLevel(level) end
    elseif kind == "friendship" then
        local key = FRIENDSHIP_STANDING_KEYS[requiredStanding]
        if key and L[key] then return L[key] end
    end

    -- "Rank N" values (used by some friendship/renown factions)
    if requiredStanding:match("^Rank %d+$") then
        local rank = tonumber(requiredStanding:match("%d+"))
        if rank then return string.format(L["RENOWN_RANK_FORMAT"], rank) end
    end

    return requiredStanding
end

function addon:GetFactionStandingInfo(factionID)
    local cached = self.renownStandingCache[factionID]
    if cached then return cached end

    local sourceData = self.RenownSourceData and self.RenownSourceData[factionID]
    if not sourceData then return nil end

    local info
    if sourceData.kind == "renown" then
        info = GetRenownStanding(factionID)
    elseif sourceData.kind == "friendship" then
        info = GetFriendshipStanding(factionID)
    else
        info = GetStandardStanding(factionID)
    end

    if info then
        self.renownStandingCache[factionID] = info
    end
    return info
end

-- Alphabetical by the displayed name: the localized name, so non-English clients see
-- their own order, else the scraped English label.
local function SortFactionsByName(factions)
    table.sort(factions, function(a, b)
        return (a.localizedLabel or a.label or "") < (b.localizedLabel or b.label or "")
    end)
end

function addon:BuildRenownIndex()
    if not self.RenownSourceData then
        self:Debug("Cannot build Renown index: RenownSourceData not loaded")
        return
    end

    local startTime = debugprofilestop()

    wipe(self.renownHierarchy)
    wipe(self.renownFactionByID)
    wipe(self.renownProgressCache)
    wipe(self.renownExpansionProgressCache)
    wipe(self.renownStandingCache)
    wipe(self.renownSourcesByDecorID)
    wipe(self.renownFactionsByVendorNPCID)
    wipe(self.renownSourcesByVendorDecorID)
    vendorNPCDecorLookup = nil  -- Force rebuild on next access

    local factionCount, resolvedCount = 0, 0

    for factionID, factionData in pairs(self.RenownSourceData) do
        local expKey = factionData.expansionKey
        if expKey then
            if not self.renownHierarchy[expKey] then
                self.renownHierarchy[expKey] = { factions = {} }
            end

            local resolvedDecorEntries, resolvedDecorIds = ResolveDecorEntriesForFaction(factionData)

            local entry = {
                factionID = factionID,
                label = factionData.label,
                localizedLabel = ResolveFactionLocalizedName(factionID),
                kind = factionData.kind,
                factionSide = factionData.factionSide,
                group = factionData.group,
                rewards = factionData.rewards,
                vendors = factionData.vendors,
                vendorsByDecorID = {},
                resolvedDecorEntries = resolvedDecorEntries,
                resolvedDecorIds = resolvedDecorIds,
            }
            table.insert(self.renownHierarchy[expKey].factions, entry)
            self.renownFactionByID[factionID] = entry
            IndexFactionSources(entry)
            factionCount = factionCount + 1
            if #resolvedDecorIds > 0 then
                resolvedCount = resolvedCount + 1
            end
        end
    end

    for _, expData in pairs(self.renownHierarchy) do
        SortFactionsByName(expData.factions)
    end

    SortSourceAssociationLists(self.renownSourcesByDecorID)
    for _, vendorSources in pairs(self.renownSourcesByVendorDecorID) do
        SortSourceAssociationLists(vendorSources)
    end

    self.renownIndexBuilt = true
    self.byWordIndexBuilt = false
    self:InvalidateProgressCache()

    self:Debug(string.format("Built Renown index: %d factions (%d with resolved decor) in %d ms",
        factionCount, resolvedCount, math.floor(debugprofilestop() - startTime)))
end

local function EnsureRenownIndex()
    if not addon.renownIndexBuilt then addon:BuildRenownIndex() end
    return addon.renownIndexBuilt
end

function addon:GetRenownSourcesForDecor(decorId)
    if not EnsureRenownIndex() then return {} end
    return self.renownSourcesByDecorID[decorId] or {}
end

function addon:GetVendorDecorRenownSource(npcId, decorId)
    if not EnsureRenownIndex() then return nil end
    local vendorSources = self.renownSourcesByVendorDecorID[npcId]
    local sources = vendorSources and vendorSources[decorId]
    return sources and sources[1] or nil
end

local function FactionNameMatches(faction, searchText)
    if faction.label
        and addon:NormalizeSearchText(faction.label):find(searchText, 1, true) then
        return true
    end
    return faction.localizedLabel ~= nil and faction.localizedLabel ~= faction.label
        and addon:NormalizeSearchText(faction.localizedLabel):find(searchText, 1, true) ~= nil
end

function addon:RenownVendorMatchesSearch(npcId, searchText)
    if not npcId or not searchText or searchText == "" then return false end
    if not EnsureRenownIndex() then return false end

    for _, faction in ipairs(self.renownFactionsByVendorNPCID[npcId] or {}) do
        if FactionNameMatches(faction, searchText) then return true end
    end
    return false
end

-- Return the best available display name for a faction. Prefers the live
-- standing's localized factionName (covers the player's current rep), then the
-- cached localizedLabel from BuildRenownIndex (covers factions the player has
-- not interacted with), then the scraped English label as a final fallback.
function addon:GetRenownFactionDisplayName(factionData, standing)
    if standing and standing.factionName then return standing.factionName end
    if factionData and factionData.localizedLabel then return factionData.localizedLabel end
    if factionData and factionData.label then return factionData.label end
    return nil
end

-- Re-read localized names the client did not have when the index was built, and the
-- name of the given faction. Returns true when a name changed.
local function RefreshFactionLocalizedLabels(changedFactionID)
    local anyChanged = false
    for _, expData in pairs(addon.renownHierarchy) do
        local changed = false
        for _, entry in ipairs(expData.factions) do
            if not entry.localizedLabel or entry.factionID == changedFactionID then
                local label = ResolveFactionLocalizedName(entry.factionID)
                if label and label ~= entry.localizedLabel then
                    entry.localizedLabel = label
                    changed = true
                end
            end
        end
        if changed then
            SortFactionsByName(expData.factions)
            anyChanged = true
        end
    end
    if anyChanged then addon.byWordIndexBuilt = false end
    return anyChanged
end

function addon:GetSortedRenownExpansions()
    local expansions = {}
    local order = self.CONSTANTS.EXPANSION_ORDER

    for expKey in pairs(self.renownHierarchy) do
        table.insert(expansions, expKey)
    end

    -- Sort newest first (highest order first)
    table.sort(expansions, function(a, b)
        return (order[a] or 0) > (order[b] or 0)
    end)

    return expansions
end

function addon:GetFactionsForExpansion(expKey)
    local expData = self.renownHierarchy[expKey]
    return expData and expData.factions or {}
end

function addon:GetFactionRewardProgress(factionID)
    local cached = self.renownProgressCache[factionID]
    if cached then return cached.owned, cached.total end

    local faction = self.renownFactionByID[factionID]
    local decorIds = faction and faction.resolvedDecorIds

    if not decorIds or #decorIds == 0 then
        self.renownProgressCache[factionID] = { owned = 0, total = 0 }
        return 0, 0
    end

    local owned, total = 0, 0
    for _, decorId in ipairs(decorIds) do
        -- Only count items that the housing catalog can resolve
        if self:ShouldDisplayDecor(decorId) and self:ResolveRecord(decorId) then
            total = total + 1
            if self:IsDecorCollected(decorId) then
                owned = owned + 1
            end
        end
    end

    self.renownProgressCache[factionID] = { owned = owned, total = total }
    return owned, total
end

function addon:GetRenownExpansionProgress(expKey)
    local cached = self.renownExpansionProgressCache[expKey]
    if cached then return cached.owned, cached.total end

    local seen = {}
    local owned, total = 0, 0
    for _, faction in ipairs(self:GetFactionsForExpansion(expKey)) do
        local decorIds = faction.resolvedDecorIds
        if decorIds then
            for _, decorId in ipairs(decorIds) do
                if not seen[decorId] and self:ShouldDisplayDecor(decorId) and self:ResolveRecord(decorId) then
                    seen[decorId] = true
                    total = total + 1
                    if self:IsDecorCollected(decorId) then
                        owned = owned + 1
                    end
                end
            end
        end
    end
    self.renownExpansionProgressCache[expKey] = { owned = owned, total = total }
    return owned, total
end

function addon:GetRenownFactionCount()
    local count = 0
    for _, expData in pairs(self.renownHierarchy) do
        count = count + #expData.factions
    end
    return count
end

--------------------------------------------------------------------------------
-- Event Handlers
--------------------------------------------------------------------------------

addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function()
    wipe(addon.renownProgressCache)
    wipe(addon.renownExpansionProgressCache)
end)

-- Several tabs read the standing cache, so it is cleared here whichever tab is open.
-- Listeners get one FACTION_STANDING_CHANGED per burst.
local standingRefreshPending, namesChanged = false, false
local function OnStandingChanged(majorFactionID)
    wipe(addon.renownStandingCache)
    namesChanged = RefreshFactionLocalizedLabels(majorFactionID) or namesChanged
    if standingRefreshPending then return end
    standingRefreshPending = true
    C_Timer.After(addon.CONSTANTS.TIMER.STANDING_REFRESH_DEBOUNCE, function()
        local changed = namesChanged
        standingRefreshPending, namesChanged = false, false
        addon:FireEvent(addon.Events.FACTION_STANDING_CHANGED, changed)
    end)
end

addon:RegisterWoWEvent("UPDATE_FACTION", function() OnStandingChanged() end)
addon:RegisterWoWEvent("MAJOR_FACTION_RENOWN_LEVEL_CHANGED", OnStandingChanged)
addon:RegisterWoWEvent("MAJOR_FACTION_UNLOCKED", OnStandingChanged)
