--[[
    Housing Codex - VendorIndex.lua
    Vendor-to-decor index building and hierarchy management
]]

local _, addon = ...
local L = addon.L

local FACTION_ICON_SIZE = 14

local ZONE_TO_EXPANSION = addon.ZONE_TO_EXPANSION

-- Shared expansion order; module-specific unknowns fall back to 0 at usage sites
local EXPANSION_ORDER = addon.CONSTANTS.EXPANSION_ORDER
local SOURCE_PREFIX_COLOR = addon.CONSTANTS.SOURCE_PREFIX_COLOR
local COLOR_RESET = addon.CONSTANTS.COLOR_RESET

-- Legion Class Hall zone annotations
local CLASS_HALL_ZONES = {
    -- Death Knight
    ["Acherus: The Ebon Hold"] = "Death Knight",
    ["Acherus: Ebon Hold"] = "Death Knight",
    -- Demon Hunter
    ["The Fel Hammer"] = "Demon Hunter",
    ["Mardum, the Shattered Abyss"] = "Demon Hunter",
    -- Druid
    ["The Dreamgrove"] = "Druid",
    -- Hunter
    ["Trueshot Lodge"] = "Hunter",
    -- Mage
    ["Hall of the Guardian"] = "Mage",
    -- Monk
    ["The Wandering Isle"] = "Monk",
    ["Mandori Village"] = "Monk",
    -- Paladin
    ["Sanctum of Light"] = "Paladin",
    -- Priest
    ["Netherlight Temple"] = "Priest",
    -- Rogue
    ["The Hall of Shadows"] = "Rogue",
    -- Shaman
    ["The Maelstrom"] = "Shaman",
    ["The Heart of Azeroth"] = "Shaman",
    -- Warlock
    ["Dreadscar Rift"] = "Warlock",
    ["Niskara"] = "Warlock",
    -- Warrior
    ["Skyhold"] = "Warrior",
}

-- Display name -> class file token for RAID_CLASS_COLORS lookup
local CLASS_FILE_TOKENS = {
    ["Death Knight"] = "DEATHKNIGHT",
    ["Demon Hunter"] = "DEMONHUNTER",
    ["Druid"] = "DRUID",
    ["Hunter"] = "HUNTER",
    ["Mage"] = "MAGE",
    ["Monk"] = "MONK",
    ["Paladin"] = "PALADIN",
    ["Priest"] = "PRIEST",
    ["Rogue"] = "ROGUE",
    ["Shaman"] = "SHAMAN",
    ["Warlock"] = "WARLOCK",
    ["Warrior"] = "WARRIOR",
}

-- Housing zones (faction-specific player housing areas)
local HOUSING_ZONES = {
    ["Founder's Point"] = "Alliance",
    ["Razorwind Shores"] = "Horde",
}

-- Second NPC ID -> main NPC ID, for sellers the game has twice in one zone with the same
-- stock and prices. Seller lists and zone totals show only the main ID; the NPC tooltip and
-- the local map pins still know both. The main ID needs every item of the second one, and is
-- the one RenownData uses (tools/tests/test_vendor_second_ids.py).
local MAIN_VENDOR_NPC_IDS = {
    [88223] = 78564,  -- Sergeant Crowler (Lunarfall)
    [97140] = 115736, -- First Arcanist Thalyssra (Suramar)
}

-- Celestine of the Harvest follows the weekly Dreamsurge and stands in one of these zones at a
-- time. VendorData has all her places under one zone, which is kept until the event is found.
local DREAMSURGE_VENDOR_NPC_ID = 210608
local DREAMSURGE_ZONES = {  -- uiMapID -> zone name as VendorData spells it
    [2022] = "The Waking Shores",
    [2023] = "Ohn'ahran Plains",
    [2024] = "The Azure Span",
    [2025] = "Thaldraszus",
}
local DREAMSURGE_ATLAS = "dreamsurge_hub-icon"  -- the event's icon on Blizzard's zone maps
local dreamsurgeMapID = nil

local PROFESSION_ENUM = Enum and Enum.Profession or {}

local SILVERMOON_PROFESSION_VENDOR_ENUMS = {
    [243359] = PROFESSION_ENUM.Alchemy,        -- Melaris
    [241451] = PROFESSION_ENUM.Blacksmithing,  -- Eriden
    [257914] = PROFESSION_ENUM.Cooking,        -- Quelis
    [243350] = PROFESSION_ENUM.Enchanting,     -- Lyna
    [241453] = PROFESSION_ENUM.Engineering,    -- Yatheon
    [256026] = PROFESSION_ENUM.Herbalism,      -- Irodalmin
    [243531] = PROFESSION_ENUM.Leatherworking, -- Zaralda
    [243555] = PROFESSION_ENUM.Inscription,    -- Lelorian
    [243353] = PROFESSION_ENUM.Tailoring,      -- Deynna
}

local silvermoonProfessionVendorSkillLines = {}
local silvermoonProfessionRequirementsReady = false
local learnedProfessionSkillLines = nil
local learnedProfessionSkillLinesReady = false

local function IsUsableNumber(value)
    return type(value) == "number"
        and not (type(issecretvalue) == "function" and issecretvalue(value))
end

local function SetsEqual(a, b)
    if a == b then return true end
    if not a or not b then return false end

    for key, value in pairs(a) do
        if b[key] ~= value then return false end
    end
    for key, value in pairs(b) do
        if a[key] ~= value then return false end
    end
    return true
end

local function ResolveProfessionSkillLine(profession)
    if profession == nil then return nil end
    if not (C_TradeSkillUI and C_TradeSkillUI.GetProfessionSkillLineID) then return nil end

    local ok, skillLineID = pcall(C_TradeSkillUI.GetProfessionSkillLineID, profession)
    if ok and IsUsableNumber(skillLineID) then
        return skillLineID
    end
    return nil
end

local function BuildSilvermoonProfessionVendorSkillLines()
    local result = {}
    for npcId, profession in pairs(SILVERMOON_PROFESSION_VENDOR_ENUMS) do
        local skillLineID = ResolveProfessionSkillLine(profession)
        if not skillLineID then
            return nil
        end
        result[npcId] = skillLineID
    end
    return result
end

local function AddProfessionSkillLine(skillLines, professionIndex)
    if professionIndex == nil then return true end
    if type(issecretvalue) == "function" and issecretvalue(professionIndex) then return false end
    if type(professionIndex) ~= "number" then return false end
    if type(GetProfessionInfo) ~= "function" then return false end

    local ok, _, _, _, _, _, _, skillLine = pcall(GetProfessionInfo, professionIndex)
    if not ok or not IsUsableNumber(skillLine) then
        return false
    end

    skillLines[skillLine] = true
    return true
end

local function BuildPlayerProfessionSkillLines()
    if type(GetProfessions) ~= "function" or type(GetProfessionInfo) ~= "function" then
        return nil
    end

    local ok, prof1, prof2, arch, fish, cook = pcall(GetProfessions)
    if not ok then return nil end

    local skillLines = {}
    if not AddProfessionSkillLine(skillLines, prof1) then return nil end
    if not AddProfessionSkillLine(skillLines, prof2) then return nil end
    if not AddProfessionSkillLine(skillLines, arch) then return nil end
    if not AddProfessionSkillLine(skillLines, fish) then return nil end
    if not AddProfessionSkillLine(skillLines, cook) then return nil end
    return skillLines
end

-- Runtime data structures
addon.vendorIndex = {}
addon.vendorHierarchy = {}
addon.vendorIndexBuilt = false
addon.vendorZoneCache = {}
addon.vendorExpansionProgressCache = {}
addon.vendorZoneProgressCache = {}
addon.vendorUniqueProgressCache = nil
addon.vendorZoneToMapId = {}  -- zoneName -> uiMapId (for localized zone name lookup)
local vendorCurrencyKeys

local function FormatVendorSourceText(vendorName)
    if not vendorName or vendorName == "" then return nil end

    local label = L["PROGRESS_SOURCE_VENDORS"]
    if label and label ~= "" then
        return SOURCE_PREFIX_COLOR .. label .. L["LABEL_SEPARATOR"] .. COLOR_RESET .. vendorName
    end

    return vendorName
end

local function GetVendorPromoSet(vendorData)
    if not vendorData or not vendorData.npcId then return nil end
    return addon.VendorPromotionalDecorIds and addon.VendorPromotionalDecorIds[vendorData.npcId]
end

local function IsVendorFriendlyToBothFactions(npcId)
    local locationData = addon.NPCLocationData and addon.NPCLocationData[npcId]
    if not locationData then return false end

    if type(locationData[1]) == "table" then
        for _, location in ipairs(locationData) do
            if not location.faction then return true end
        end
        return false
    end

    return not locationData.faction
end

local function BuildVendorDecorDetails(vendorData, zoneName, decorId)
    local cost, currencyName, hasItemCost, costComponents = addon:GetVendorDecorCostDetails(vendorData, decorId)
    local promoSet = GetVendorPromoSet(vendorData)

    return {
        contextKind = "default",
        npcId = vendorData.npcId,
        vendorName = vendorData.npcName,
        zoneName = zoneName,
        cost = cost,
        currencyName = currencyName,
        costComponents = costComponents,
        isFriendlyToBothFactions = IsVendorFriendlyToBothFactions(vendorData.npcId),
        isPromotional = promoSet ~= nil and promoSet[decorId] == true,
        hasItemCost = hasItemCost,
    }
end

local function IsBetterVendorDecorDetails(candidate, current)
    if not current then return true end

    if candidate.isFriendlyToBothFactions ~= current.isFriendlyToBothFactions then
        return candidate.isFriendlyToBothFactions
    end

    if candidate.isPromotional ~= current.isPromotional then
        return not candidate.isPromotional
    end

    local candidateHasCost = candidate.cost ~= nil
    local currentHasCost = current.cost ~= nil
    if candidateHasCost ~= currentHasCost then
        return candidateHasCost
    end

    if candidate.hasItemCost ~= current.hasItemCost then
        return candidate.hasItemCost
    end

    local candidateName = candidate.nameKey or candidate.vendorName or ""
    local currentName = current.nameKey or current.vendorName or ""
    if candidateName ~= currentName then
        return candidateName < currentName
    end

    return (candidate.zoneName or "") < (current.zoneName or "")
end

local function IsBetterVendorSource(candidateVendor, currentVendor, decorId)
    if not currentVendor then return true end

    local candidateFriendly = IsVendorFriendlyToBothFactions(candidateVendor.npcId)
    local currentFriendly = IsVendorFriendlyToBothFactions(currentVendor.npcId)
    if candidateFriendly ~= currentFriendly then
        return candidateFriendly
    end

    local candidateSet = GetVendorPromoSet(candidateVendor)
    local currentSet = GetVendorPromoSet(currentVendor)
    local candidatePromo = candidateSet ~= nil and candidateSet[decorId] == true
    local currentPromo = currentSet ~= nil and currentSet[decorId] == true
    if candidatePromo ~= currentPromo then
        return not candidatePromo
    end

    local candidateCost, _, candidateHasItemCost = addon:GetVendorDecorCostMetadata(candidateVendor, decorId)
    local currentCost, _, currentHasItemCost = addon:GetVendorDecorCostMetadata(currentVendor, decorId)
    if (candidateCost ~= nil) ~= (currentCost ~= nil) then
        return candidateCost ~= nil
    end
    if candidateHasItemCost ~= currentHasItemCost then
        return candidateHasItemCost
    end

    return (candidateVendor.npcName or "") < (currentVendor.npcName or "")
end

function addon:BuildVendorSourceLookup()
    self.decorVendorSourceText = self.decorVendorSourceText or {}
    self.decorPrimaryVendorSource = self.decorPrimaryVendorSource or {}
    self.decorPrimaryVendorZone = self.decorPrimaryVendorZone or {}
    wipe(self.decorVendorSourceText)
    wipe(self.decorPrimaryVendorSource)
    wipe(self.decorPrimaryVendorZone)

    for _, expansionData in pairs(self.vendorHierarchy) do
        for zoneName, vendors in pairs(expansionData.zones or {}) do
            for _, vendorData in ipairs(vendors) do
                local vendorName = vendorData.npcName
                if vendorData.npcId and vendorName and vendorData.decorIds then
                    for _, decorId in ipairs(vendorData.decorIds) do
                        local currentVendor = self.decorPrimaryVendorSource[decorId]
                        if IsBetterVendorSource(vendorData, currentVendor, decorId) then
                            self.decorPrimaryVendorSource[decorId] = vendorData
                            self.decorPrimaryVendorZone[decorId] = zoneName
                            self.decorVendorSourceText[decorId] = FormatVendorSourceText(vendorName)
                        end
                    end
                end
            end
        end
    end
end

function addon:GetVendorSourceText(decorId)
    return self.decorVendorSourceText and self.decorVendorSourceText[decorId]
end

local function LocalizeVendorDecorDetails(details)
    if not details then return nil end

    return {
        contextKind = details.contextKind,
        npcId = details.npcId,
        vendorName = addon:GetLocalizedNPCName(details.npcId, details.vendorName)
            or details.vendorName
            or addon.L["VENDOR_UNKNOWN"],
        zoneName = details.zoneName and addon:GetLocalizedZoneName(details.zoneName) or nil,
        listedZone = details.zoneName,  -- as VendorData spells it, for location lookups
        cost = details.cost,
        currencyName = details.currencyName,
        costComponents = details.costComponents,
        isPromotional = details.isPromotional,
    }
end

function addon:GetDefaultVendorDecorDetails(decorId)
    if not decorId then return nil end
    if not self.vendorIndexBuilt then
        self:BuildVendorIndex()
    end

    local vendorData = self.decorPrimaryVendorSource and self.decorPrimaryVendorSource[decorId]
    local zoneName = self.decorPrimaryVendorZone and self.decorPrimaryVendorZone[decorId]
    if not vendorData then return nil end

    return LocalizeVendorDecorDetails(BuildVendorDecorDetails(vendorData, zoneName, decorId))
end

-- One entry per seller and zone: a seller who stands in two cities is listed once for each
function addon:GetAllVendorDecorDetails(decorId)
    if not decorId then return {} end
    if not self.vendorIndexBuilt then
        self:BuildVendorIndex()
    end

    local detailByRow = {}
    for _, expansionData in pairs(self.vendorHierarchy) do
        for zoneName, vendors in pairs(expansionData.zones or {}) do
            for _, vendorData in ipairs(vendors) do
                for _, candidateDecorId in ipairs(vendorData.decorIds or {}) do
                    if candidateDecorId == decorId then
                        local details = BuildVendorDecorDetails(vendorData, zoneName, decorId)
                        local rowKey = vendorData.npcId .. ":" .. zoneName
                        if IsBetterVendorDecorDetails(details, detailByRow[rowKey]) then
                            detailByRow[rowKey] = details
                        end
                        break
                    end
                end
            end
        end
    end

    local details = {}
    for _, vendorDetails in pairs(detailByRow) do
        details[#details + 1] = vendorDetails
    end
    local nameKeys = self:GetNameSortKeys(details, function(vendorDetails)
        return self:GetLocalizedNPCName(vendorDetails.npcId, vendorDetails.vendorName)
    end)
    for _, vendorDetails in ipairs(details) do
        vendorDetails.nameKey = nameKeys[vendorDetails]
    end
    table.sort(details, IsBetterVendorDecorDetails)

    local localizedDetails = {}
    for _, vendorDetails in ipairs(details) do
        localizedDetails[#localizedDetails + 1] = LocalizeVendorDecorDetails(vendorDetails)
    end

    return localizedDetails
end

function addon:HasVendorSource(decorId)
    if not decorId then return false end
    if not self.vendorIndexBuilt then
        self:BuildVendorIndex()
    end
    return self.decorPrimaryVendorSource and self.decorPrimaryVendorSource[decorId] ~= nil
end

function addon:EnrichVendorSourceText()
    return self:EnrichRecordsSourceText(self.decorVendorSourceText)
end

function addon:GetClassHallAnnotation(zoneName)
    return zoneName and CLASS_HALL_ZONES[zoneName]
end

function addon:GetHousingZoneAnnotation(zoneName)
    return zoneName and HOUSING_ZONES[zoneName]
end

local function ResolveClassColor(className)
    local token = className and CLASS_FILE_TOKENS[className]
    return token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
end

-- Returns "|cffRRGGBB" escape code for the given class display name, or gray fallback
function addon:GetClassColorCode(className)
    local color = ResolveClassColor(className)
    if color then
        return string.format("|cff%02x%02x%02x", math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255))
    end
    return "|cff888888"
end

-- Returns r, g, b for the given class display name (for GameTooltip:AddLine), or gray fallback
function addon:GetClassColorRGB(className)
    local color = ResolveClassColor(className)
    if color then
        return color.r, color.g, color.b
    end
    return 0.6, 0.6, 0.6
end

-- Returns the localized class display name for a given English class name
function addon:GetLocalizedClassName(englishClassName)
    local token = englishClassName and CLASS_FILE_TOKENS[englishClassName]
    if not token then return englishClassName end
    return LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token] or englishClassName
end

-- Returns the localized faction name for a given English faction name
function addon:GetLocalizedFactionName(englishFaction)
    if englishFaction == "Alliance" then
        return FACTION_ALLIANCE or englishFaction
    elseif englishFaction == "Horde" then
        return FACTION_HORDE or englishFaction
    end
    return englishFaction
end

function addon:InvalidateVendorVisibilityCaches()
    self.vendorMapVendorsByMapID = nil
    if self.InvalidateVendorPinCache then
        self:InvalidateVendorPinCache()
    end
    if self.InvalidateZoneDecorCache then
        self:InvalidateZoneDecorCache()
        self:FireEvent(self.Events.ZONE_DECOR_CACHE_INVALIDATED)
    end
end

function addon:RefreshSilvermoonProfessionVendorRequirements()
    local skillLines = BuildSilvermoonProfessionVendorSkillLines()
    if not skillLines then
        local changed = silvermoonProfessionRequirementsReady
        wipe(silvermoonProfessionVendorSkillLines)
        silvermoonProfessionRequirementsReady = false
        return changed
    end

    local changed = not silvermoonProfessionRequirementsReady
        or not SetsEqual(silvermoonProfessionVendorSkillLines, skillLines)

    wipe(silvermoonProfessionVendorSkillLines)
    for npcId, skillLineID in pairs(skillLines) do
        silvermoonProfessionVendorSkillLines[npcId] = skillLineID
    end
    silvermoonProfessionRequirementsReady = true
    return changed
end

function addon:RefreshPlayerProfessionSkillLines()
    local skillLines = BuildPlayerProfessionSkillLines()
    if not skillLines then
        local changed = learnedProfessionSkillLinesReady
        learnedProfessionSkillLines = nil
        learnedProfessionSkillLinesReady = false
        return changed
    end

    local changed = not learnedProfessionSkillLinesReady
        or not SetsEqual(learnedProfessionSkillLines, skillLines)

    learnedProfessionSkillLines = skillLines
    learnedProfessionSkillLinesReady = true
    return changed
end

function addon:EnsurePlayerProfessionSkillLines()
    if learnedProfessionSkillLinesReady then
        return false
    end

    local changed = self:RefreshPlayerProfessionSkillLines()
    if changed then
        self:InvalidateVendorVisibilityCaches()
    end
    return changed
end

function addon:RefreshVendorProfessionVisibilityState(notify)
    local requirementsChanged = self:RefreshSilvermoonProfessionVendorRequirements()
    local professionsChanged = self:RefreshPlayerProfessionSkillLines()
    if requirementsChanged or professionsChanged then
        self:InvalidateVendorVisibilityCaches()
        if notify then
            self:FireEvent(self.Events.PLAYER_PROFESSIONS_CHANGED)
        end
    end
end

function addon:ShouldShowVendorForPlayerProfessionFilter(npcId)
    if not npcId then return true end

    local settings = self.db and self.db.settings
    if settings and settings.onlyShowLearnedSilvermoonProfessionVendors == false then
        return true
    end

    if not SILVERMOON_PROFESSION_VENDOR_ENUMS[npcId] then
        return true
    end

    if not silvermoonProfessionRequirementsReady or not learnedProfessionSkillLinesReady then
        return true
    end

    local requiredSkillLine = silvermoonProfessionVendorSkillLines[npcId]
    if not requiredSkillLine then
        return true
    end

    return learnedProfessionSkillLines[requiredSkillLine] == true
end

function addon:GetMainVendorNPCID(npcId)
    return MAIN_VENDOR_NPC_IDS[npcId] or npcId
end

local function ResolvePromoRecords()
    for decorId in pairs(addon.PromotionalDecorIds or {}) do
        addon:ResolveRecord(decorId)
    end
end

local function IsDreamsurgeOnMap(mapID)
    for _, poiID in ipairs(C_AreaPoiInfo.GetAreaPOIForMap(mapID) or {}) do
        local info = C_AreaPoiInfo.GetAreaPOIInfo(mapID, poiID)
        if info and info.atlasName == DREAMSURGE_ATLAS then return true end
    end
    return false
end

-- Returns true when the event is in another zone than the last one known. The icon can be
-- missing for a while, after login or between two weeks, so a failed look changes nothing.
local function UpdateDreamsurgeZone()
    if not C_AreaPoiInfo or dreamsurgeMapID and IsDreamsurgeOnMap(dreamsurgeMapID) then return false end
    for mapID in pairs(DREAMSURGE_ZONES) do
        if mapID ~= dreamsurgeMapID and IsDreamsurgeOnMap(mapID) then
            dreamsurgeMapID = mapID
            return true
        end
    end
    return false
end

function addon:BuildVendorIndex()
    if not self.VendorSourceData then
        self:Debug("Cannot build vendor index: VendorSourceData not loaded")
        return
    end

    local startTime = debugprofilestop()

    -- Shop classification can build this index before DATA_LOADED.
    if not self.vendorZoneCache[DREAMSURGE_VENDOR_NPC_ID] then
        UpdateDreamsurgeZone()
    end

    wipe(self.vendorIndex)
    wipe(self.vendorHierarchy)
    wipe(self.vendorZoneCache)
    wipe(self.vendorExpansionProgressCache)
    wipe(self.vendorZoneProgressCache)
    self.vendorUniqueProgressCache = nil
    wipe(self.vendorZoneToMapId)
    self.vendorMapVendorsByMapID = nil
    self:InvalidateVendorPinCache()
    vendorCurrencyKeys = nil
    if self.Filters then
        self.Filters.currencyLookupBuilt = false
        self.Filters.decorCurrencyKeys = nil
        self.Filters.currencyFilterKeys = nil
        self.Filters.currencyFilterKeySet = nil
    end

    self.PromotionalDecorIds = self.PromotionalDecorIds or {}
    wipe(self.PromotionalDecorIds)

    local vendorCount, decorCount = 0, 0
    local knownCostCount, costComponentCount = 0, 0

    for sourceExpansionKey, zones in pairs(self.VendorSourceData) do
        for zoneName, vendors in pairs(zones) do
            -- Use expansion from VendorSourceData if valid, otherwise fall back to zone mapping
            local expansionKey = EXPANSION_ORDER[sourceExpansionKey] and sourceExpansionKey
                or ZONE_TO_EXPANSION[zoneName]
                or "VENDORS_UNKNOWN_EXPANSION"

            if not self.vendorHierarchy[expansionKey] then
                self.vendorHierarchy[expansionKey] = {
                    order = EXPANSION_ORDER[expansionKey] or 0,
                    zones = {},
                }
            end

            for _, vendorData in ipairs(vendors) do
                local npcId = vendorData.npcId
                if npcId then
                    local listedZone = npcId == DREAMSURGE_VENDOR_NPC_ID and DREAMSURGE_ZONES[dreamsurgeMapID]
                        or zoneName
                    local vendorEntry = self.vendorIndex[npcId]
                    if not vendorEntry then
                        -- promotionalDecorIds: set of decorIds this vendor sells only during
                        -- rotating promo / event cycles (Diablo/Fanta/Pinterest collabs, holiday
                        -- items, etc.). Populated from addon.VendorPromotionalDecorIds when the
                        -- scraper emitted it; nil for vendors with no rotated stock. Consumed by
                        -- GetVendorPinProgress to split tooltip counts into active-vs-rotated.
                        local promoSet = GetVendorPromoSet(vendorData)
                        vendorEntry = {
                            npcId = npcId,
                            npcName = vendorData.npcName,
                            decorCostSources = {},
                            decorIds = {},
                            decorIdSet = {},
                            promotionalDecorIds = promoSet,
                        }
                        self.vendorIndex[npcId] = vendorEntry
                        vendorCount = vendorCount + 1
                    end

                    -- Merge decor IDs using set for deduplication
                    if vendorData.decorIds then
                        for _, decorId in ipairs(vendorData.decorIds) do
                            if not vendorEntry.decorCostSources[decorId] then
                                local _, _, _, componentCount = self:GetVendorDecorCostMetadata(vendorData, decorId)
                                if componentCount > 0 then
                                    vendorEntry.decorCostSources[decorId] = vendorData
                                    knownCostCount = knownCostCount + 1
                                    costComponentCount = costComponentCount + componentCount
                                end
                            end
                            if not vendorEntry.decorIdSet[decorId] then
                                vendorEntry.decorIdSet[decorId] = true
                                table.insert(vendorEntry.decorIds, decorId)
                                decorCount = decorCount + 1
                            end
                        end
                    end

                    if not self.vendorZoneCache[npcId] then
                        self.vendorZoneCache[npcId] = {
                            zoneName = listedZone,
                            expansionKey = expansionKey,
                        }
                    end

                    if self:GetMainVendorNPCID(npcId) == npcId then
                        local listedZones = self.vendorHierarchy[expansionKey].zones
                        listedZones[listedZone] = listedZones[listedZone] or {}
                        table.insert(listedZones[listedZone], vendorData)
                    end
                end
            end
        end
    end

    -- Sort vendors within each zone by name
    for _, expData in pairs(self.vendorHierarchy) do
        for _, zoneVendors in pairs(expData.zones) do
            table.sort(zoneVendors, function(a, b)
                return (a.npcName or "") < (b.npcName or "")
            end)
        end
    end

    -- Clean up temporary dedup sets
    for _, vendorEntry in pairs(self.vendorIndex) do
        vendorEntry.decorIdSet = nil
    end

    self:BuildVendorSourceLookup()
    self:BuildBothFactionsLookup()

    if self.NPCLocationData then
        -- Single-location vendors first: a two-city vendor's first location may be
        -- the other city, so its map is only a fallback for a zone nobody else names.
        for _, allowMultiLoc in ipairs({ false, true }) do
            for npcId, zoneInfo in pairs(self.vendorZoneCache) do
                if zoneInfo.zoneName and not self.vendorZoneToMapId[zoneInfo.zoneName] then
                    local locations = self:GetNPCLocations(npcId)
                    if locations then
                        local isMultiLoc = #locations > 1
                        -- Skip roaming vendors (3+ locations) — their zone names are descriptive
                        -- and the first location's mapId would misrepresent the zone for localization
                        if isMultiLoc == allowMultiLoc and #locations <= 2 and locations[1].uiMapId then
                            self.vendorZoneToMapId[zoneInfo.zoneName] = locations[1].uiMapId
                        end
                    end
                end
            end
        end
    end

    -- Flat promo-decor set: decorId -> true when any vendor sells it as promo stock.
    -- Sidecar to VendorPromotionalDecorIds[npcId][decorId]; consumers that don't care
    -- which vendor sells it (filter, tile badge, preview, progress row, search) query
    -- this set via addon:IsPromoDecor(recordID).
    for _, decorSet in pairs(addon.VendorPromotionalDecorIds or {}) do
        for decorId in pairs(decorSet) do
            self.PromotionalDecorIds[decorId] = true
        end
    end

    -- Pre-resolve promo items into fallbackRecords so the Decor tab's vendor
    -- NPC-name search, Promo-only filter augmentation, and Progress "Promotional"
    -- row all surface them even while off-rotation and hidden from the native
    -- catalog searcher. ResolveRecord hits the C_HousingCatalog API once per
    -- decorId then caches; re-entry via /hc retry is free. Invalidate the word
    -- index afterwards so the next search picks up the newly resolved name and
    -- sourceText tokens. (cachedAllRecordIDs is cleared per-resolve inside
    -- ResolveRecord itself.)
    ResolvePromoRecords()
    local enriched = self:EnrichVendorSourceText()
    self.byWordIndexBuilt = false

    self.vendorIndexBuilt = true
    self:InvalidateProgressCache()

    self:Debug(string.format(
        "Built vendor index: %d vendors, %d decor items, %d known costs/%d components (%d sourceText enriched) in %d ms",
        vendorCount, decorCount, knownCostCount, costComponentCount, enriched,
        math.floor(debugprofilestop() - startTime)))
end

function addon:IsPromoDecor(recordID)
    return recordID ~= nil
        and self.PromotionalDecorIds ~= nil
        and self.PromotionalDecorIds[recordID] == true
end

function addon:GetSortedVendorExpansions()
    local expansions = {}
    for expansionKey in pairs(self.vendorHierarchy) do
        table.insert(expansions, expansionKey)
    end
    table.sort(expansions, function(a, b)
        return (EXPANSION_ORDER[a] or 0) > (EXPANSION_ORDER[b] or 0)
    end)
    return expansions
end

function addon:GetSortedVendorZones(expansionKey)
    local expData = self.vendorHierarchy[expansionKey]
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

function addon:GetVendorsForZone(expansionKey, zoneName)
    local expData = self.vendorHierarchy[expansionKey]
    return expData and expData.zones[zoneName] or {}
end

function addon:GetVendorCurrencyKeys()
    if self.dataLoaded and not self.vendorIndexBuilt then self:BuildVendorIndex() end
    if not self.vendorIndexBuilt then return nil end
    if vendorCurrencyKeys then return vendorCurrencyKeys end

    local keys = {}
    for _, expansionData in pairs(self.vendorHierarchy) do
        for _, vendors in pairs(expansionData.zones) do
            for _, vendorData in ipairs(vendors) do
                for _, decorId in ipairs(vendorData.decorIds or {}) do
                    self:AddVendorDecorCurrencyKeys(vendorData, decorId, keys)
                end
            end
        end
    end
    vendorCurrencyKeys = keys
    -- Prefetch for the first menu open. Resolving each menu label retries any missing name.
    self:RequestItemCostKeyNames(keys)
    return keys
end

function addon:GetVendorZoneCollectionProgress(expansionKey, zoneName)
    local cacheKey = expansionKey .. ":" .. zoneName
    local cached = self.vendorZoneProgressCache[cacheKey]
    if cached then return cached.owned, cached.total end

    local owned, total = self:GetVendorScopeCollectionProgress(self:GetVendorsForZone(expansionKey, zoneName), true)

    self.vendorZoneProgressCache[cacheKey] = { owned = owned, total = total }
    return owned, total
end

function addon:GetVendorExpansionCollectionProgress(expansionKey)
    local cached = self.vendorExpansionProgressCache[expansionKey]
    if cached then return cached.owned, cached.total end

    local expData = self.vendorHierarchy[expansionKey]
    if not expData then return 0, 0 end

    local vendors = {}
    for zoneName in pairs(expData.zones) do
        for _, vendor in ipairs(self:GetVendorsForZone(expansionKey, zoneName)) do
            vendors[#vendors + 1] = vendor
        end
    end
    local owned, total = self:GetVendorScopeCollectionProgress(vendors, true)

    self.vendorExpansionProgressCache[expansionKey] = { owned = owned, total = total }
    return owned, total
end

function addon:GetVendorUniqueCollectionProgress()
    local cached = self.vendorUniqueProgressCache
    if cached then return cached.owned, cached.total end

    local vendors = {}
    for expansionKey, expData in pairs(self.vendorHierarchy) do
        for zoneName in pairs(expData.zones) do
            for _, vendor in ipairs(self:GetVendorsForZone(expansionKey, zoneName)) do
                vendors[#vendors + 1] = vendor
            end
        end
    end

    local owned, total = self:GetVendorScopeCollectionProgress(vendors, true)
    self.vendorUniqueProgressCache = { owned = owned, total = total }
    return owned, total
end

function addon:GetVendorCount()
    local count = 0
    for _ in pairs(self.vendorIndex) do
        count = count + 1
    end
    return count
end

function addon:IsDecorCollected(decorId)
    local record = self:ResolveRecord(decorId)
    return record and record.isCollected or false
end

function addon:IsVendorDecorResolvable(decorId, requireRecord)
    if self:ResolveRecord(decorId) then return true end
    if requireRecord then return false end
    local isSecret = type(issecretvalue) == "function" and issecretvalue(decorId)
    if C_HousingDecor and C_HousingDecor.GetDecorIcon and decorId and not isSecret then
        local icon = C_HousingDecor.GetDecorIcon(decorId)
        if type(icon) == "number" and icon > 0 then return true end
    end
    local fallback = self.VendorItemFallback and self.VendorItemFallback[decorId]
    return fallback and fallback.name ~= nil
end

local function AddDecorToProgressSet(progressSet, decorId)
    if decorId and addon:ShouldDisplayDecor(decorId) then
        progressSet[decorId] = true
    end
end

local function CountDecorSet(progressSet, requireRecord)
    local owned, total = 0, 0
    for decorId in pairs(progressSet) do
        if addon:IsVendorDecorResolvable(decorId, requireRecord) then
            total = total + 1
            if addon:IsDecorCollected(decorId) then owned = owned + 1 end
        end
    end
    return owned, total
end

local function CountVendorDecorIds(vendorData, requireRecord, decorIds)
    local regularOwned, regularTotal = 0, 0
    local promoOwned, promoTotal = 0, 0
    local sourcePromoSet = GetVendorPromoSet(vendorData)

    for _, decorId in ipairs(decorIds or (vendorData and vendorData.decorIds) or {}) do
        if addon:ShouldDisplayDecor(decorId) and addon:IsVendorDecorResolvable(decorId, requireRecord) then
            local isOwned = addon:IsDecorCollected(decorId)
            if sourcePromoSet and sourcePromoSet[decorId] then
                promoTotal = promoTotal + 1
                if isOwned then promoOwned = promoOwned + 1 end
            else
                regularTotal = regularTotal + 1
                if isOwned then regularOwned = regularOwned + 1 end
            end
        end
    end

    return regularOwned, regularTotal, promoOwned, promoTotal
end

function addon:GetVendorCollectionProgress(vendorData)
    return CountVendorDecorIds(vendorData)
end

function addon:GetVendorCatalogCollectionProgress(vendorData)
    local owned, total, promoOwned, promoTotal = self:GetVendorCollectionProgress(vendorData)
    return owned + promoOwned, total + promoTotal
end

function addon:GetVendorCatalogCollectionProgressForDecorIds(vendorData, decorIds)
    local owned, total, promoOwned, promoTotal = CountVendorDecorIds(vendorData, nil, decorIds)
    return owned + promoOwned, total + promoTotal
end

function addon:GetVendorScopeCollectionProgress(vendors, requireRecord)
    local regularSet = {}

    for _, vendorData in ipairs(vendors or {}) do
        local promoSet = GetVendorPromoSet(vendorData)
        for _, decorId in ipairs(vendorData and vendorData.decorIds or {}) do
            if not (promoSet and promoSet[decorId]) then
                AddDecorToProgressSet(regularSet, decorId)
            end
        end
    end

    return CountDecorSet(regularSet, requireRecord)
end

function addon:GetNPCLocations(npcId)
    local locData = self.NPCLocationData and self.NPCLocationData[npcId]
    if not locData then return nil end
    if type(locData[1]) == "table" then  -- Array format (multi-location)
        if npcId == DREAMSURGE_VENDOR_NPC_ID and dreamsurgeMapID then
            for _, loc in ipairs(locData) do
                if loc.uiMapId == dreamsurgeMapID then return { loc } end
            end
        end
        return locData
    end
    return { locData }  -- Wrap single location as array
end

function addon:GetNPCLocation(npcId)
    local locations = self:GetNPCLocations(npcId)
    if not locations then return nil end
    if #locations == 1 then return locations[1] end
    -- Multi-location: prefer player faction match, then a both-faction location, then first
    local playerFaction = UnitFactionGroup("player") or ""
    local bothFactions = nil
    for _, loc in ipairs(locations) do
        if loc.faction == playerFaction then return loc end
        if not loc.faction then bothFactions = bothFactions or loc end
    end
    return bothFactions or locations[1]
end

-- A vendor listed under several zones (one per city) has one location per zone:
-- pick the one inside zoneName's map, falling back to GetNPCLocation.
function addon:GetNPCLocationForZone(npcId, zoneName)
    local locations = zoneName and self:GetNPCLocations(npcId)
    local zoneMapId = locations and #locations > 1 and self.vendorZoneToMapId[zoneName]
    local zoneRootId = zoneMapId and self:GetZoneRootMapID(zoneMapId)
    if zoneRootId then
        for _, loc in ipairs(locations) do
            if loc.uiMapId and self:GetZoneRootMapID(loc.uiMapId) == zoneRootId then
                return loc
            end
        end
    end
    return self:GetNPCLocation(npcId)
end

function addon:GetVendorFaction(npcId, zoneName)
    local locData = self:GetNPCLocationForZone(npcId, zoneName)
    return locData and locData.faction
end

-- Inline icon for "Alliance" or "Horde", nil for anything else
function addon:GetFactionIconMarkup(faction)
    local atlas = faction and self.CONSTANTS.FACTION_ICON_ATLAS[faction]
    return atlas and CreateAtlasMarkup(atlas, FACTION_ICON_SIZE, FACTION_ICON_SIZE) or nil
end

-- decorId -> true when its sellers stand in both an Alliance and a Horde place. Built once with
-- the index, because the preview asks on every hover.
function addon:BuildBothFactionsLookup()
    local factionByDecor, both = {}, {}
    for npcId, vendorEntry in pairs(self.vendorIndex) do
        for _, location in ipairs(self:GetNPCLocations(npcId) or {}) do
            local faction = location.faction
            if faction then
                for _, decorId in ipairs(vendorEntry.decorIds) do
                    local known = factionByDecor[decorId]
                    if known and known ~= faction then both[decorId] = true end
                    factionByDecor[decorId] = faction
                end
            end
        end
    end
    self.decorInBothFactions = both
end

function addon:IsSoldByBothFactions(decorId)
    if not decorId then return false end
    if not self.vendorIndexBuilt then
        self:BuildVendorIndex()
    end
    return self.decorInBothFactions ~= nil and self.decorInBothFactions[decorId] == true
end

-- The places of every seller of an item (see GetSellerPlaces), and whether it has a seller at all
function addon:GetDecorSellerPlaces(decorId)
    local sellers = {}
    for _, details in ipairs(self:GetAllVendorDecorDetails(decorId)) do
        sellers[#sellers + 1] = { npcId = details.npcId, name = details.vendorName, listedZone = details.listedZone }
    end
    return self:GetSellerPlaces(sellers), #sellers > 0
end

-- Every place a menu can set a waypoint to: a list of { npcId, name, zoneName, location }.
-- sellers: a list of { npcId, name, listedZone }, the zone as the generated data spells it.
-- A seller with several places gets one entry each, named after the map it is on, so the zone
-- shown is always the one the waypoint goes to. The place in listedZone comes first.
function addon:GetSellerPlaces(sellers)
    local places, seen = {}, {}

    local function AddPlace(seller, location, zoneName)
        local key = seller.npcId .. ":" .. (zoneName or location.uiMapId)
        if seen[key] then return end
        seen[key] = true
        places[#places + 1] = {
            npcId = seller.npcId,
            name = seller.name or L["VENDOR_FALLBACK_NAME"],
            zoneName = zoneName or L["VENDORS_UNKNOWN_ZONE"],
            location = location,
        }
    end

    local function AddPlaceByMap(seller, location)
        local mapInfo = location.uiMapId and C_Map.GetMapInfo(location.uiMapId)
        AddPlace(seller, location, mapInfo and mapInfo.name)
    end

    for _, seller in ipairs(sellers) do
        local locations = self:GetNPCLocations(seller.npcId)
        if locations and #locations == 1 then
            AddPlace(seller, locations[1], self:GetLocalizedZoneName(seller.listedZone))
        elseif locations then
            AddPlaceByMap(seller, self:GetNPCLocationForZone(seller.npcId, seller.listedZone))
            for _, location in ipairs(locations) do
                AddPlaceByMap(seller, location)
            end
        end
    end

    return places
end

addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(_, _, updateKind)
    -- A storage refresh lets lookups that found nothing try again.
    if updateKind == "bulk" then ResolvePromoRecords() end
end)

-- Call after the index is rebuilt for the new zone
local function AnnounceDreamsurgeMove()
    addon:InvalidateVendorVisibilityCaches()
    addon:FireEvent(addon.Events.VENDOR_MOVED, DREAMSURGE_VENDOR_NPC_ID)
end

-- Eagerly build vendor index at data load so tooltip overlay and map pins
-- have data immediately (instead of waiting for UI to trigger lazy build)
addon:RegisterInternalEvent("DATA_LOADED", function()
    local moved = addon.vendorZoneCache[DREAMSURGE_VENDOR_NPC_ID] and UpdateDreamsurgeZone()
    if moved then addon.vendorIndexBuilt = false end
    if not addon.vendorIndexBuilt then
        addon:BuildVendorIndex()
    else
        addon:EnrichVendorSourceText()
    end
    addon:RefreshVendorProfessionVisibilityState(false)
    if moved then AnnounceDreamsurgeMove() end
end)

addon:RegisterWoWEvent("SKILL_LINES_CHANGED", function()
    addon:RefreshVendorProfessionVisibilityState(true)
end)

local dreamsurgeCheckPending = false
local function ScheduleDreamsurgeCheck()
    if dreamsurgeCheckPending then return end
    dreamsurgeCheckPending = true
    C_Timer.After(addon.CONSTANTS.TIMER.DREAMSURGE_CHECK_DELAY, function()
        dreamsurgeCheckPending = false
        -- Without an index the catalog is still loading, and DATA_LOADED looks for the event
        if addon.vendorIndexBuilt and UpdateDreamsurgeZone() then
            addon:BuildVendorIndex()
            AnnounceDreamsurgeMove()
        end
    end)
end

addon:RegisterWoWEvent("AREA_POIS_UPDATED", ScheduleDreamsurgeCheck)

addon:RegisterWoWEvent("PLAYER_ENTERING_WORLD", function()
    addon:RefreshVendorProfessionVisibilityState(true)
    ScheduleDreamsurgeCheck()
end)
