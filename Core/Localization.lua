--[[
    Housing Codex - Localization.lua
    Missing-key fallback and game-data name localization (currency, zone, profession, NPC, skill line)
]]

local _, addon = ...

-- Safety net: missing L["KEY"] returns the key name itself and reports it in debug mode.
setmetatable(addon.L, {
    __index = function(_, key)
        if addon.Debug then
            addon:Debug("Missing localization key:", key)
        end
        return key
    end,
})

--------------------------------------------------------------------------------
-- Alphabetical order of displayed names
-- Plain string comparison puts accented and lowercase letters after Z and orders
-- Chinese by character code, so lists compare the client's own collation keys.
--------------------------------------------------------------------------------

-- Returns item -> comparable key. Keys of one call share one scheme: compare them only
-- with each other. getName runs once per item, so a name arriving late cannot change
-- the order halfway through a sort.
function addon:GetNameSortKeys(items, getName)
    local names = {}
    for _, item in ipairs(items) do
        names[item] = string.gsub(getName(item) or "", '"', "")
    end

    if C_Intl and C_Intl.GetSortKey then
        local keys = {}
        for item, name in pairs(names) do
            local key = name == "" and "" or C_Intl.GetSortKey(name, Enum.CollationStrength.Tertiary)
            if not key then
                keys = nil
                break
            end
            keys[item] = key
        end
        if keys then return keys end
    end

    for item, name in pairs(names) do
        names[item] = self:NormalizeSearchText(name)
    end
    return names
end

-- Sorts items in place by displayed name; getTie returns a unique value for equal names.
function addon:SortByName(items, getName, getTie)
    if #items < 2 then return end
    local keys = self:GetNameSortKeys(items, getName)
    table.sort(items, function(a, b)
        if keys[a] ~= keys[b] then return keys[a] < keys[b] end
        return getTie(a) < getTie(b)
    end)
end

-- L key -> the English label Locales/GameStrings.lua replaced with the game's own
addon.englishLabels = {}

-- Whether a label holds the normalized search text, as shown or in the English it replaced
function addon:LabelMatchesSearch(key, searchText)
    if not key then return false end
    if self:NormalizeSearchText(self.L[key]):find(searchText, 1, true) then return true end
    local english = self.englishLabels[key]
    return english ~= nil and self:NormalizeSearchText(english):find(searchText, 1, true) ~= nil
end

-- Game entity name overrides for non-English clients (drop sources, vendor names, etc.)
-- Populated by locale files (e.g., frFR.lua). English fallback is the original name.
addon.sourceNameLocale = {}

-- Manual quest title overrides for quests without quest IDs (cannot use C_QuestLog API)
-- Populated by locale files. English fallback is the original name.
addon.questTitleLocale = {}

function addon:GetLocalizedSourceName(name)
    if not name then return name end
    -- GetJournalSourceName exists only in languages without a translation file (GameStrings.lua)
    return self.GetJournalSourceName and self:GetJournalSourceName(name)
        or self.sourceNameLocale[name] or name
end

-- Vendor fallback category localization
-- Maps English category strings from VendorItemFallback to L["KEY"] entries
local VENDOR_CAT_KEYS = {
    ["Accents"] = "VENDOR_CAT_ACCENTS",
    ["Functional"] = "VENDOR_CAT_FUNCTIONAL",
    ["Furnishings"] = "VENDOR_CAT_FURNISHINGS",
    ["Lighting"] = "VENDOR_CAT_LIGHTING",
    ["Miscellaneous"] = "VENDOR_CAT_MISCELLANEOUS",
    ["Nature"] = "VENDOR_CAT_NATURE",
    ["Structural"] = "VENDOR_CAT_STRUCTURAL",
    ["Uncategorized"] = "VENDOR_CAT_UNCATEGORIZED",
}

-- The housing catalog's own categories, whose names come first
-- Source: the client's DecorCategory table, build 12.1.7.71586
local VENDOR_CATEGORY_IDS = {
    ["Accents"] = 3,
    ["Functional"] = 5,
    ["Furnishings"] = 1,
    ["Lighting"] = 4,
    ["Miscellaneous"] = 8,
    ["Nature"] = 6,
    ["Structural"] = 2,
}

function addon:GetLocalizedCategory(englishCategory)
    if not englishCategory then return englishCategory end

    local categoryID = VENDOR_CATEGORY_IDS[englishCategory]
    local info = categoryID and self:GetCategoryInfo(categoryID)
    if info and info.name and info.name ~= "" then return info.name end

    local key = VENDOR_CAT_KEYS[englishCategory]
    return key and self.L[key] or englishCategory
end

--------------------------------------------------------------------------------
-- Currency name localization
-- Uses C_CurrencyInfo.GetCurrencyInfo() with known currency IDs to resolve
-- English scraped currency names to locale-aware names.
-- Positive results cached. Negative results not cached (MayReturnNothing).
--------------------------------------------------------------------------------
local CURRENCY_NAME_TO_ID = {
    ["Ancient Mana"] = 1155,
    ["Angler Pearls"] = 3373,
    ["Apexis Crystal"] = 823,
    ["Bound Silver"] = 3361,
    ["Brimming Arcana"] = 3379,
    ["Bronze"] = 2778,
    ["Community Coupons"] = 3363,
    ["Corrosive Coin"] = 3448,
    ["Dragon Isles Supplies"] = 2003,
    ["Echoes of Ny'alotha"] = 1803,
    ["Elemental Overflow"] = 2118,
    ["Garrison Resources"] = 824,
    ["Honor"] = 1792,
    ["Illusionary Coins"] = 3393,
    ["Kej"] = 3056,
    ["Luminous Dust"] = 3385,
    ["Mysterious Fragment"] = 2657,
    ["Order Resources"] = 1220,
    ["Remnant of Anguish"] = 3392,
    ["Reservoir Anima"] = 1813,
    ["Resonance Crystals"] = 2815,
    ["Seafarer's Dubloon"] = 1710,
    ["Stygia"] = 1767,
    ["Timewarped Badge"] = 1166,
    ["Twilight's Blade Insignia"] = 3319,
    ["Unalloyed Abundance"] = 3377,
    ["Undercoin"] = 2803,
    ["Veiled Argunite"] = 1508,
    ["Voidlight Marl"] = 3316,
    ["War Resources"] = 1560,
}

-- Item-based costs that appear as currencyName in VendorData but are items, not currencies.
-- Resolved via C_Item.GetItemNameByID instead of C_CurrencyInfo.
local ITEM_CURRENCY_TO_ID = {
    ["Mark of Honor"] = 137642,
}

local ITEM_ID_TO_CURRENCY_NAME = {}
for currencyName, itemID in pairs(ITEM_CURRENCY_TO_ID) do
    ITEM_ID_TO_CURRENCY_NAME[itemID] = currencyName
end

local currencyNameCache = {}  -- englishName -> localized name (positive only)
local currencyDisplayInfoCache = {}  -- englishName -> { name, iconFileID, currencyID/itemID } (positive only)

local function IsUsableValue(value)
    return value ~= nil
        and not (type(issecretvalue) == "function" and issecretvalue(value))
end

-- Item-token cost components (Tricky Treats, Brewfest Prize Tokens, ...) have no
-- currencyName; they get "item:<itemID>" currency keys. Items already named as a
-- currency above share that name's key, so one filter option covers both encodings.
-- The raw key is an identifier only (SavedVariables keep it); it is never shown or
-- searched. Readers go through ResolveItemCostKey / GetItemCostLabel below.
local ITEM_COST_KEY_PREFIX = "item:"
local ITEM_COST_KEY_PATTERN = "^" .. ITEM_COST_KEY_PREFIX .. "(%d+)$"
local ITEM_DATA_LOAD_RESULT_EVENT = "ITEM_DATA_LOAD_RESULT"

local itemNameCache = {}           -- itemID -> client item name (positive only)
local requestedItemNameLoads = {}  -- itemID -> true while this module awaits ITEM_DATA_LOAD_RESULT
local pendingItemNameLoadCount = 0

function addon:GetItemCostCurrencyKey(itemID)
    if type(itemID) ~= "number" or itemID <= 0 then return nil end
    return ITEM_ID_TO_CURRENCY_NAME[itemID] or (ITEM_COST_KEY_PREFIX .. itemID)
end

local function GetItemCostKeyItemID(currencyKey)
    if type(currencyKey) ~= "string" then return nil end
    local digits = currencyKey:match(ITEM_COST_KEY_PATTERN)
    return digits and tonumber(digits) or nil
end

-- Reads a cached item name without requesting anything.
local function ReadItemName(itemID)
    local cached = itemNameCache[itemID]
    if cached then return cached end
    if not (C_Item and C_Item.GetItemNameByID) then return nil end

    local ok, name = pcall(C_Item.GetItemNameByID, itemID)
    if ok and IsUsableValue(name) and type(name) == "string" and name ~= "" then
        itemNameCache[itemID] = name
        return name
    end
    return nil
end

-- ITEM_DATA_LOAD_RESULT fires for every item load in the client, so it is registered
-- only while this module has a request outstanding and filtered to those item IDs.
local OnItemDataLoadResult

local function ClearItemNameRequest(itemID)
    if not requestedItemNameLoads[itemID] then return end
    requestedItemNameLoads[itemID] = nil
    pendingItemNameLoadCount = pendingItemNameLoadCount - 1
    if pendingItemNameLoadCount <= 0 then
        pendingItemNameLoadCount = 0
        addon:UnregisterWoWEvent(ITEM_DATA_LOAD_RESULT_EVENT, OnItemDataLoadResult)
    end
end

OnItemDataLoadResult = function(itemID, success)
    if type(itemID) ~= "number" or not IsUsableValue(itemID) then return end
    if not requestedItemNameLoads[itemID] then return end

    -- A failed load leaves the flag cleared so a later read asks again (no retry loop).
    ClearItemNameRequest(itemID)
    if not IsUsableValue(success) or success ~= true or not ReadItemName(itemID) then return end

    -- Display info built before the load holds the pre-load name (Mark of Honor's English name)
    for englishName, displayInfo in pairs(currencyDisplayInfoCache) do
        if displayInfo.itemID == itemID then
            currencyDisplayInfoCache[englishName] = nil
        end
    end
    addon:FireEvent(addon.Events.ITEM_COST_NAME_LOADED, itemID)
end

local function RequestItemNameLoad(itemID)
    if requestedItemNameLoads[itemID] then return end
    if not (C_Item and C_Item.RequestLoadItemDataByID) then return end
    -- An item the client does not know may never report a load result
    if C_Item.DoesItemExistByID then
        local ok, exists = pcall(C_Item.DoesItemExistByID, itemID)
        if not ok or exists ~= true then return end
    end

    requestedItemNameLoads[itemID] = true
    pendingItemNameLoadCount = pendingItemNameLoadCount + 1
    if pendingItemNameLoadCount == 1 then
        addon:RegisterWoWEvent(ITEM_DATA_LOAD_RESULT_EVENT, OnItemDataLoadResult)
    end
    if not pcall(C_Item.RequestLoadItemDataByID, itemID) then
        ClearItemNameRequest(itemID)
    end
end

-- Item name for a vendor cost, or nil while uncached (a load is requested).
local function GetItemCostName(itemID)
    local name = ReadItemName(itemID)
    if not name then
        RequestItemNameLoad(itemID)
        -- The load result can arrive inside the request call when the data is already cached
        name = ReadItemName(itemID)
    end
    return name
end

-- For an "item:<itemID>" cost key: returns the itemID and the client item name, or the
-- itemID and nil while the name is unresolved (a load is requested). Any other key
-- returns nil. Callers must never fall back to the raw key for display or search.
function addon:ResolveItemCostKey(currencyKey)
    local itemID = GetItemCostKeyItemID(currencyKey)
    if not itemID then return nil end
    return itemID, GetItemCostName(itemID)
end

-- Display label for an item used as a vendor cost, plus whether its name resolved.
-- While unresolved the label is a localized placeholder carrying the item ID (several
-- tokens can be pending at once); it is never cached as a name and never persisted.
function addon:GetItemCostLabel(itemID)
    if type(itemID) ~= "number" or itemID <= 0 then return nil, false end
    local name = GetItemCostName(itemID)
    if name then return name, true end
    return string.format(self.L["CURRENCY_ITEM_PENDING_FORMAT"], itemID), false
end

-- Requests names for every unresolved item key in a currency key set (keys -> true),
-- so labels are normally cached before a filter menu first opens.
function addon:RequestItemCostKeyNames(keySet)
    if type(keySet) ~= "table" then return end
    for currencyKey in pairs(keySet) do
        -- Items keyed by a currency name (Mark of Honor) need the same early request
        local namedItemID = ITEM_CURRENCY_TO_ID[currencyKey]
        if namedItemID then
            GetItemCostName(namedItemID)
        else
            self:ResolveItemCostKey(currencyKey)
        end
    end
end

function addon:GetLocalizedCurrencyName(englishName)
    if not englishName then return englishName end

    local cached = currencyNameCache[englishName]
    if cached then return cached end

    local itemKeyID = GetItemCostKeyItemID(englishName)
    if itemKeyID then
        return (self:GetItemCostLabel(itemKeyID))
    end

    local currencyID = CURRENCY_NAME_TO_ID[englishName]
    if currencyID and C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
        local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, currencyID)
        if ok and info and IsUsableValue(info.name) and info.name ~= "" then
            currencyNameCache[englishName] = info.name
            return info.name
        end
    end

    -- Item-based currency name (e.g., Mark of Honor)
    local itemID = ITEM_CURRENCY_TO_ID[englishName]
    if itemID then
        local name = GetItemCostName(itemID)
        if name then
            currencyNameCache[englishName] = name
            return name
        end
    end

    -- The mode currency may be unavailable on a regular Retail character.
    if englishName == "Bound Silver" then return self.L["CURRENCY_BOUND_SILVER"] end
    return englishName
end

local function GetItemCurrencyIcon(itemID)
    if not itemID or not C_Item then return nil end

    if C_Item.GetItemIconByID then
        local ok, icon = pcall(C_Item.GetItemIconByID, itemID)
        if ok and IsUsableValue(icon) and type(icon) == "number" then
            return icon
        end
    end

    if C_Item.GetItemInfoInstant then
        local ok, itemIDResult, itemType, itemSubType, itemEquipLoc, icon = pcall(C_Item.GetItemInfoInstant, itemID)
        if ok and IsUsableValue(icon) and type(icon) == "number" then
            return icon
        end
    end

    return nil
end

function addon:GetCurrencyDisplayInfo(englishName)
    if not englishName then return nil end

    local cached = currencyDisplayInfoCache[englishName]
    if cached then return cached end

    local displayInfo = {
        name = self:GetLocalizedCurrencyName(englishName) or englishName,
    }

    local currencyID = CURRENCY_NAME_TO_ID[englishName]
    if currencyID then
        displayInfo.currencyID = currencyID
        if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
            local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, currencyID)
            if ok and info then
                if IsUsableValue(info.name) and info.name ~= "" then
                    displayInfo.name = info.name
                end
                if IsUsableValue(info.iconFileID) and type(info.iconFileID) == "number" then
                    displayInfo.iconFileID = info.iconFileID
                end
            end
        end
    else
        local itemID = ITEM_CURRENCY_TO_ID[englishName]
        if itemID then
            displayInfo.itemID = itemID
            displayInfo.iconFileID = GetItemCurrencyIcon(itemID)
        end
    end

    if displayInfo.iconFileID then
        currencyDisplayInfoCache[englishName] = displayInfo
    end
    return displayInfo
end

--------------------------------------------------------------------------------
-- Zone name localization
-- Resolves English scraper zone names to locale-aware names. The name comes from, in order:
-- ZONE_AREA_ID (places without a map of their own), ZONE_NAME_MAP_ID (zones whose vendors
-- stand on another map), then GetMapIdForZone: vendorZoneToMapId (dynamic, from
-- NPCLocationData) and ZONE_TO_MAP_ID (static, for quest-only zones with no vendor NPC data).
-- Works for all tabs (quests, vendors, zone overlay).
--
-- Only positive results are cached. Negative results are NOT cached so that
-- lookups succeed after vendorZoneToMapId is populated (e.g., initial load
-- timing, /hc retry). The uncached path is two table lookups -- negligible.
--------------------------------------------------------------------------------
local zoneNameCache = {}  -- englishZoneName -> localized name (positive only)

-- Static mapIDs for zones that have no vendor NPC location data (quest-only zones)
-- Source: WoW uiMapID values from C_Map.GetMapChildrenInfo traversal
local ZONE_TO_MAP_ID = {
    ["Atal'Aman"] = 2536,
    ["Azshara"] = 76,
    ["Azj-Kahet"] = 2255,
    ["Blasted Lands"] = 17,
    ["Deadwind Pass"] = 42,     -- The Dark Riders, Wowhead decor 25402 starter
    ["Drustvar"] = 896,
    ["Dustwallow Marsh"] = 70,
    ["Elwynn Forest"] = 37,
    ["Emerald Dream"] = 2200,
    ["Eredath"] = 882,
    ["Felwood"] = 77,
    ["Frostfire Ridge"] = 525,
    ["Gilneas"] = 217,
    ["Boralus Harbor"] = 1161,
    ["Isle of Quel'Danas"] = 2424,
    ["K'aresh"] = 2371,
    ["Krokuun"] = 830,
    ["Loch Modan"] = 48,
    ["Mulgore"] = 7,
    ["Nagrand"] = 550,
    ["Northshire"] = 425,
    ["Shadowmoon Valley"] = 539,
    ["Stormheim"] = 634,
    ["The Azure Span"] = 2024,
    ["The Coiled Isle"] = 2512,
    ["Vault of Memory"] = 2367, -- Worldcore Revealed, Wowhead decor 26200 starter
    ["Vol'dun"] = 864,
    ["Westfall"] = 52,
    ["Zuldazar"] = 862,
}

-- Maps that carry the zone's own name where vendorZoneToMapId holds a neighbouring map, a
-- sub-map or none. Only the displayed name uses them: vendor and quest placement keep
-- GetMapIdForZone. Source: the client's UiMap table, build 12.1.7.71586
local ZONE_NAME_MAP_ID = {
    ["Darnassus"] = 89,
    ["Harandar"] = 2413,        -- vendors also on The Den (2576)
    ["Ironforge"] = 87,         -- vendors also on Dun Morogh (27)
    ["Jade Forest"] = 371,
    ["Ohn'ahran Plains"] = 2023,
    ["The Vindicaar"] = 831,
    ["Thunder Totem"] = 750,
}

-- areaIDs for zones without a uiMapID of their own (used with C_Map.GetAreaInfo for localization)
-- Source: the client's AreaTable, build 12.1.7.71586
local ZONE_AREA_ID = {
    ["Bizmo's Brawlpub"] = 6618,
    ["Liberation of Undermine"] = 15522,
    ["Manaforge Omega"] = 16178,
    ["Masters' Perch"] = 15958,
    ["Port of Zandalar"] = 8665,
    ["Shal'Aran"] = 7928,
    ["The Fel Hammer"] = 7749,
    ["The Great Sea"] = 9800,
    ["Uldaman"] = 16911, -- Synthesis Scrap scenario, not the dungeon
}

-- Resolve a zone name to a uiMapID from either vendor data or the static table
function addon:GetMapIdForZone(zoneName)
    return (self.vendorZoneToMapId and self.vendorZoneToMapId[zoneName])
        or ZONE_TO_MAP_ID[zoneName]
end

-- Resolve a uiMapID to a localized zone name via C_Map
local function getLocalizedNameFromMapId(mapId)
    if not mapId then return nil end
    local mapInfo = C_Map and C_Map.GetMapInfo(mapId)
    return mapInfo and mapInfo.name
end

-- The client's name for one place, or nil
local function GetPlaceName(zoneName)
    local areaID = ZONE_AREA_ID[zoneName]
    local areaName = areaID and C_Map and C_Map.GetAreaInfo and C_Map.GetAreaInfo(areaID)
    if areaName and areaName ~= "" then return areaName end
    return getLocalizedNameFromMapId(ZONE_NAME_MAP_ID[zoneName] or addon:GetMapIdForZone(zoneName))
end

function addon:GetLocalizedZoneName(englishZoneName)
    if not englishZoneName then return englishZoneName end

    local cached = zoneNameCache[englishZoneName]
    if cached then return cached end

    -- Compound names like "Port of Zandalar, Dazar'alor" name both places. A vendor there
    -- only knows the map it stands on, so the two parts come before the whole name, and
    -- nothing is cached while one of them is missing.
    local localizedName
    local prefix, parentZone = englishZoneName:match("^(.+),%s*([^,]+)$")
    if prefix then
        local prefixName, parentName = GetPlaceName(prefix), GetPlaceName(parentZone)
        if not parentName then return GetPlaceName(englishZoneName) or englishZoneName end
        if not prefixName then return prefix .. ", " .. parentName end
        localizedName = prefixName .. ", " .. parentName
    else
        localizedName = GetPlaceName(englishZoneName)
    end

    -- No localization available -- return English name without caching
    if not localizedName then return englishZoneName end
    zoneNameCache[englishZoneName] = localizedName
    return localizedName
end

--------------------------------------------------------------------------------
-- Profession name localization
-- Uses C_TradeSkillUI.GetTradeSkillDisplayName() with known base skill line IDs
-- to resolve English profession names to locale-aware names.
-- Only positive results are cached (same rationale as zone names).
--------------------------------------------------------------------------------
local PROFESSION_SKILL_LINE_IDS = {
    ["Alchemy"] = 171,
    ["Blacksmithing"] = 164,
    ["Cooking"] = 185,
    ["Enchanting"] = 333,
    ["Engineering"] = 202,
    ["Inscription"] = 773,
    ["Jewelcrafting"] = 755,
    ["Leatherworking"] = 165,
    ["Mining"] = 186,
    ["Skinning"] = 393,
    ["Tailoring"] = 197,
    ["Fishing"] = 356,
    ["Junkyard Tinkering"] = 2720,
}

local professionNameCache = {}  -- englishName -> localized name (positive only)

local function GetSkillLineDisplayName(skillLineID)
    if not (skillLineID and C_TradeSkillUI and C_TradeSkillUI.GetTradeSkillDisplayName) then return nil end
    local displayName = C_TradeSkillUI.GetTradeSkillDisplayName(skillLineID)
    return displayName ~= "" and displayName or nil
end

function addon:GetLocalizedProfessionName(englishName)
    if not englishName then return englishName end

    local cached = professionNameCache[englishName]
    if cached then return cached end

    -- Without a localized name, return the English one uncached
    local displayName = GetSkillLineDisplayName(PROFESSION_SKILL_LINE_IDS[englishName])
    professionNameCache[englishName] = displayName
    return displayName or englishName
end

--------------------------------------------------------------------------------
-- NPC name localization
-- Uses C_TooltipInfo.GetHyperlink with a synthetic unit GUID to resolve
-- English NPC names to locale-aware names. Only vendor NPCs have npcId in our
-- data; drop sources remain under the sourceNameLocale manual system.
-- Positive results cached as the name string. RETRIEVING_DATA responses are
-- not cached, allowing natural retry on next call (220 NPCs, negligible cost).
--------------------------------------------------------------------------------
local npcNameCache = {}  -- npcID -> name string (positive results only)

function addon:GetLocalizedNPCName(npcID, fallbackName)
    if not npcID or npcID <= 0 then return fallbackName end

    local cached = npcNameCache[npcID]
    if cached then return cached end

    -- AllowedWhenUntainted: safe from normal addon code, do not call from tainted context
    if not (C_TooltipInfo and C_TooltipInfo.GetHyperlink) then return fallbackName end

    local ok, tooltipData = pcall(C_TooltipInfo.GetHyperlink, ("unit:Creature-0-0-0-0-%d-0000000000"):format(npcID))
    if not ok or not (tooltipData and tooltipData.lines) then return fallbackName end

    local name = tooltipData.lines[1] and tooltipData.lines[1].leftText
    -- When called under addon taint, leftText can be a secret string; comparing it throws.
    if not name or (type(issecretvalue) == "function" and issecretvalue(name)) or name == "" or name == RETRIEVING_DATA then
        return fallbackName
    end

    npcNameCache[npcID] = name
    return name
end

--------------------------------------------------------------------------------
-- Skill-line label localization
-- Expansion-prefixed skill lines (e.g., "Khaz Algar Alchemy", "Midnight Cooking")
-- come from scraped English data. The client has a name for each of them; when it
-- gives none, the label is the expansion's name and the profession's name.
--------------------------------------------------------------------------------
local SKILL_LINE_EXPANSIONS = {
    { prefix = "Classic ",            key = "EXPANSION_CLASSIC" },
    { prefix = "Outland ",            key = "EXPANSION_TBC" },
    { prefix = "Northrend ",          key = "EXPANSION_WRATH" },
    { prefix = "Cataclysm ",          key = "EXPANSION_CATA" },
    { prefix = "Pandaria ",           key = "EXPANSION_MOP" },
    { prefix = "Draenor ",            key = "EXPANSION_WOD" },
    { prefix = "Legion ",             key = "EXPANSION_LEGION" },
    { prefix = "Battle for Azeroth ", key = "EXPANSION_BFA" },
    { prefix = "Shadowlands ",        key = "EXPANSION_SL" },
    { prefix = "Dragon Isles ",       key = "EXPANSION_DF" },
    { prefix = "Khaz Algar ",         key = "EXPANSION_TWW" },
    { prefix = "Midnight ",           key = "EXPANSION_MIDNIGHT" },
}

-- Skill line of each expansion, in the order above
-- Source: the client's SkillLine table, build 12.1.7.71586
local EXPANSION_SKILL_LINE_IDS = {
    ["Alchemy"]        = { 2485, 2484, 2483, 2482, 2481, 2480, 2479, 2478, 2750, 2823, 2871, 2906 },
    ["Blacksmithing"]  = { 2477, 2476, 2475, 2474, 2473, 2472, 2454, 2437, 2751, 2822, 2872, 2907 },
    ["Cooking"]        = { 2548, 2547, 2546, 2545, 2544, 2543, 2542, 2541, 2752, 2824, 2873, 2908 },
    ["Enchanting"]     = { 2494, 2493, 2492, 2491, 2489, 2488, 2487, 2486, 2753, 2825, 2874, 2909 },
    ["Engineering"]    = { 2506, 2505, 2504, 2503, 2502, 2501, 2500, 2499, 2755, 2827, 2875, 2910 },
    ["Inscription"]    = { 2514, 2513, 2512, 2511, 2510, 2509, 2508, 2507, 2756, 2828, 2878, 2913 },
    ["Jewelcrafting"]  = { 2524, 2523, 2522, 2521, 2520, 2519, 2518, 2517, 2757, 2829, 2879, 2914 },
    ["Leatherworking"] = { 2532, 2531, 2530, 2529, 2528, 2527, 2526, 2525, 2758, 2830, 2880, 2915 },
    ["Tailoring"]      = { 2540, 2539, 2538, 2537, 2536, 2535, 2534, 2533, 2759, 2831, 2883, 2918 },
}

local skillLineCache = {}  -- englishSkillLine -> the client's name (positive only)

-- Returns the displayed name, and the "expansion profession" form players may search for,
-- with the expansion as shown and in the English it replaced.
function addon:GetLocalizedSkillLine(englishSkillLine)
    if not englishSkillLine then return englishSkillLine end

    for index, expansion in ipairs(SKILL_LINE_EXPANSIONS) do
        local profession = englishSkillLine:sub(#expansion.prefix + 1)
        if profession ~= "" and englishSkillLine:sub(1, #expansion.prefix) == expansion.prefix then
            local professionName = self:GetLocalizedProfessionName(profession)
            local combined = self.L[expansion.key] .. " " .. professionName
            local name = skillLineCache[englishSkillLine]
            if not name then
                local skillLineIDs = EXPANSION_SKILL_LINE_IDS[profession]
                name = GetSkillLineDisplayName(skillLineIDs and skillLineIDs[index])
                -- The bare profession name would hide which expansion the recipe is from
                if name == professionName then name = nil end
                skillLineCache[englishSkillLine] = name
            end
            local english = self.englishLabels[expansion.key]
            return name or combined, english and combined .. "\n" .. english .. " " .. professionName or combined
        end
    end

    -- Unprefixed skill line (e.g., "Junkyard Tinkering")
    local name = self:GetLocalizedProfessionName(englishSkillLine)
    return name, name
end
