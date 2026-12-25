--[[
    Housing Codex - GameStrings.lua
    Labels and boss names taken from the game, for client languages without a translation file.
    The addon's own sentences stay English there. Loads after every locale file.
]]

local GAME_STRING_LOCALES = {
    esES = true, esMX = true, itIT = true, koKR = true, ptBR = true, zhTW = true,
}
if not GAME_STRING_LOCALES[GetLocale()] then return end

local _, addon = ...

local L = addon.L

--------------------------------------------------------------------------------
-- Labels: L key -> name of the game's global string with the same meaning
--------------------------------------------------------------------------------
local GAME_STRINGS = {
    -- Filters
    ["FILTERS"] = "FILTERS",
    ["RESET_FILTERS"] = "CONTEXT_ACTION_LABEL_RESET_FILTERS",
    ["CHECK_ALL"] = "CHECK_ALL",
    ["UNCHECK_ALL"] = "UNCHECK_ALL",
    ["CATEGORY_ALL"] = "ALL",
    ["CATEGORY_BACK"] = "CATALOG_SHOP_BACK",
    ["FILTER_COLLECTED"] = "HOUSING_CATALOG_FILTERS_COLLECTED",
    ["FILTER_NOT_COLLECTED"] = "HOUSING_CATALOG_FILTERS_UNCOLLECTED",
    ["FILTER_TRACKABLE_ALL"] = "ALL",
    ["FILTER_INDOORS"] = "HOUSING_CATALOG_FILTERS_INDOORS",
    ["FILTER_OUTDOORS"] = "HOUSING_CATALOG_FILTERS_OUTDOORS",
    ["FILTER_DYEABLE"] = "HOUSING_CATALOG_FILTERS_DYEABLE",
    ["FILTER_FIRST_ACQUISITION"] = "HOUSING_CATALOG_FILTERS_FIRST_ACQUISITION",
    ["FILTER_CURRENCY_HEADER"] = "HOUSING_DASHBOARD_REWARD_CURRENCY",
    ["VENDORS_FILTER_CURRENCY"] = "HOUSING_DASHBOARD_REWARD_CURRENCY",
    ["VENDORS_FILTER_TIMEWALKING"] = "PLAYER_DIFFICULTY_TIMEWALKER",

    -- Sorting
    ["SORT_BY_LABEL"] = "STABLE_FILTER_BUTTON_LABEL",
    ["SORT_NEWEST"] = "CLUB_FINDER_SORT_BY_NEWEST",
    ["SORT_SIZE"] = "HUD_EDIT_MODE_SETTING_BAGS_SIZE",
    ["SORT_COLLECTED"] = "HOUSING_CATALOG_FILTERS_COLLECTED",
    ["SORT_EXPANSION"] = "EXPANSION_FILTER_TEXT",

    -- Details
    ["DETAILS_OWNED"] = "HOUSING_BLUEPRINT_CONTENT_DECOR_OWNED_FMT",
    ["DETAILS_PLACED"] = "HOUSING_DECOR_PLACED_TOOLTIP",
    ["DETAILS_COLLECTED"] = "HOUSING_CATALOG_FILTERS_COLLECTED",
    ["DETAILS_SOURCE_CATEGORY"] = "TRADESKILL_FILTER_CATEGORY",
    ["DETAILS_SOURCE_VENDOR"] = "BATTLE_PET_SOURCE_3",
    ["DETAILS_SOURCE_ZONE"] = "ZONE",
    ["DETAILS_SOURCE_COST"] = "AUCTION_PRICE",
    ["RENOWN_REQUIRED"] = "ITEM_REQ_SKILL",

    -- Actions
    ["ACTION_TRACK"] = "CONTEXT_ACTION_LABEL_TRACK",
    ["ACTION_UNTRACK"] = "OBJECTIVES_STOP_TRACKING",
    ["ACTION_LINK"] = "COMMUNITIES_INVITE_MANAGER_COLUMN_TITLE_LINK",
    ["CONTEXT_MENU_LINK_TO_CHAT"] = "COMMUNITIES_INVITE_MANAGER_LINK_TO_CHAT",

    -- Unknown and other
    ["UNKNOWN"] = "UNKNOWN",
    ["QUESTS_UNKNOWN_ZONE"] = "UNKNOWN_ZONE",
    ["VENDORS_UNKNOWN_ZONE"] = "UNKNOWN_ZONE",
    ["QUESTS_UNKNOWN_EXPANSION"] = "AUCTION_SUBCATEGORY_OTHER",
    ["VENDORS_UNKNOWN_EXPANSION"] = "AUCTION_SUBCATEGORY_OTHER",
    ["WISHLIST_GROUP_OTHER"] = "AUCTION_SUBCATEGORY_OTHER",

    -- Factions and prices
    ["VENDOR_PIN_FACTION_ALLIANCE"] = "ITEM_REQ_ALLIANCE",
    ["VENDOR_PIN_FACTION_HORDE"] = "ITEM_REQ_HORDE",
    ["VENDOR_CLASS_ONLY_SUFFIX"] = "CURRENCY_FILTER_TYPE_CHARACTER",
    ["CURRENCY_GOLD"] = "WORLD_QUEST_REWARD_FILTERS_GOLD",
    ["CURRENCY_BOUND_SILVER"] = "WOWHACK_GM3_TALEBOUND_VIRTUAL_CURRENCY_NAME",

    -- Sources
    ["DROPS_CATEGORY_DROP"] = "LOOT_NOUN",
    ["DROPS_CATEGORY_ENCOUNTER"] = "RAID_BOSSES",
    ["DROPS_CATEGORY_ENDEAVOR"] = "HOUSING_DASHBOARD_ENDEAVOR",
    ["DROPS_CATEGORY_SHOP"] = "BLIZZARD_STORE",
    ["DROPS_CATEGORY_TALEBOUND"] = "WOW_LABS_PRESENCE_GM3",
    ["PVP_CATEGORY_ACHIEVEMENTS"] = "ACHIEVEMENTS",
    ["PVP_CATEGORY_VENDORS"] = "TUTORIAL_TITLE20",
    ["PVP_CATEGORY_DROPS"] = "LOOT_NOUN",
    ["ZONE_OVERLAY_VENDORS"] = "TUTORIAL_TITLE20",
    ["ZONE_OVERLAY_QUESTS"] = "QUESTS_LABEL",

    -- Progress
    ["PROGRESS_COLLECTED"] = "HOUSING_CATALOG_FILTERS_COLLECTED",
    ["PROGRESS_TOTAL"] = "TOTAL",
    ["PROGRESS_PROFESSIONS"] = "TRADE_SKILLS",
    ["PROGRESS_SOURCE_VENDORS"] = "TUTORIAL_TITLE20",
    ["PROGRESS_SOURCE_QUESTS"] = "QUESTS_LABEL",
    ["PROGRESS_SOURCE_ACHIEVEMENTS"] = "ACHIEVEMENTS",
    ["PROGRESS_SOURCE_PROFESSIONS"] = "TRADE_SKILLS",
    ["PROGRESS_SOURCE_PVP"] = "CALENDAR_TYPE_PVP",
    ["PROGRESS_SOURCE_DROPS"] = "LOOT_NOUN",
    ["PROGRESS_SOURCE_RENOWN"] = "COVENANT_SANCTUM_TAB_RENOWN",
    ["PROGRESS_BUDGET_PLOT"] = "NEIGHBORHOOD_ROSTER_COLUMN_TITLE_PLOT",
    ["PROGRESS_BUDGET_LEVEL"] = "UNIT_LEVEL_TEMPLATE",
    ["PROGRESS_BUDGET_TIME_AGO"] = "CURRENCY_TRANSFER_LOG_TIME_FORMAT",
    ["PROGRESS_TIME_MINUTE"] = "D_MINUTES",
    ["PROGRESS_TIME_MINUTES"] = "D_MINUTES",
    ["PROGRESS_TIME_HOUR"] = "D_HOURS",
    ["PROGRESS_TIME_HOURS"] = "D_HOURS",
    ["PROGRESS_TIME_DAY"] = "D_DAYS",
    ["PROGRESS_TIME_DAYS"] = "D_DAYS",
    ["PROGRESS_HISTORY_TOOLTIP_TODAY"] = "HONOR_TODAY",

    -- Endeavors
    ["ENDEAVORS_TITLE"] = "HOUSING_DASHBOARD_ENDEAVOR",
    ["OPTIONS_SECTION_ENDEAVORS"] = "HOUSING_DASHBOARD_ENDEAVOR",
    ["ENDEAVORS_XP_TOOLTIP_AVAILABLE"] = "ENDEAVOR_XP_TOOLTIP_AVAILABLE",
    ["ENDEAVORS_OPT_SECTION_GENERAL"] = "GENERAL_LABEL",
    ["ENDEAVORS_OPT_SECTION_HOUSE_XP"] = "HOUSING_DASHBOARD_REWARD_ESTATE_XP",

    -- Options
    ["OPTIONS_SECTION_DISPLAY"] = "DISPLAY_LABEL",
    ["OPTIONS_SECTION_VENDOR"] = "BATTLE_PET_SOURCE_3",
    ["OPTIONS_NOT_BOUND"] = "NOT_BOUND",
}

for _, tab in ipairs({ "QUESTS", "ACHIEVEMENTS", "VENDORS", "DROPS", "PROFESSIONS", "PVP", "RENOWN" }) do
    GAME_STRINGS[tab .. "_FILTER_ALL"] = "ACHIEVEMENTFRAME_FILTER_ALL"
    GAME_STRINGS[tab .. "_FILTER_INCOMPLETE"] = "ACHIEVEMENTFRAME_FILTER_INCOMPLETE"
    GAME_STRINGS[tab .. "_FILTER_COMPLETE"] = "ACHIEVEMENTFRAME_FILTER_COMPLETED"
end

-- Tab labels are written in capitals
local GAME_STRINGS_IN_CAPITALS = {
    ["TAB_DECOR"] = "HOUSING_BLUEPRINT_CONTENT_TYPE_DECOR",
    ["TAB_QUESTS"] = "QUESTS_LABEL",
    ["TAB_ACHIEVEMENTS"] = "ACHIEVEMENTS",
    ["TAB_VENDORS"] = "TUTORIAL_TITLE20",
    ["TAB_DROPS"] = "LOOT_NOUN",
    ["TAB_PROFESSIONS"] = "TRADE_SKILLS",
    ["TAB_PVP"] = "CALENDAR_TYPE_PVP",
    ["TAB_RENOWN"] = "COVENANT_SANCTUM_TAB_RENOWN",
    ["TAB_PROGRESS"] = "PVP_PROGRESS_REWARDS_HEADER",
}

local EXPANSION_KEYS = {
    "EXPANSION_CLASSIC", "EXPANSION_TBC", "EXPANSION_WRATH", "EXPANSION_CATA",
    "EXPANSION_MOP", "EXPANSION_WOD", "EXPANSION_LEGION", "EXPANSION_BFA",
    "EXPANSION_SL", "EXPANSION_DF", "EXPANSION_TWW", "EXPANSION_MIDNIGHT",
}

-- The value types a format string takes, in order: "%s: %d/%d" -> "sdd"
local function GetFormatTypes(text)
    local types = {}
    for valueType in text:gsub("%%%%", ""):gmatch("%%[%d%$%.%-%+]*(%a)") do
        types[#types + 1] = valueType
    end
    return table.concat(types)
end

local function GetGameString(name)
    local text = _G[name]
    return type(text) == "string" and text ~= "" and text or nil
end

-- A game string is used only while it takes the same values as the English label it replaces.
local function UseGameString(key, text)
    local english = rawget(L, key)
    if english and text and GetFormatTypes(text) == GetFormatTypes(english) then
        addon.englishLabels[key] = english
        L[key] = text
    end
end

for key, name in pairs(GAME_STRINGS) do
    UseGameString(key, GetGameString(name))
end

for key, name in pairs(GAME_STRINGS_IN_CAPITALS) do
    local text = GetGameString(name)
    UseGameString(key, text and C_Intl and C_Intl.ToUpper and C_Intl.ToUpper(text))
end

for index, key in ipairs(EXPANSION_KEYS) do
    local name = GetGameString("EXPANSION_NAME" .. (index - 1))
    -- Some languages call the first one "World of Warcraft: Classic" or just "World of Warcraft"
    name = name and name:gsub("^World of Warcraft:?%s*", "")
    UseGameString(key, name ~= "" and name)
end

-- Labels built from the ones above
local goldAmount = GetGameString("GOLD_AMOUNT")
UseGameString("CURRENCY_GOLD_FORMAT", goldAmount and (goldAmount:gsub("%%d", "%%s")))
L["SIZE_LABEL"] = L["SORT_SIZE"] .. ":"
L["DETAILS_SIZE"] = L["SIZE_LABEL"]
L["PROGRESS_BUDGET_LEVEL_UNKNOWN"] = L["PROGRESS_BUDGET_LEVEL"]:gsub("%%d", "--")

--------------------------------------------------------------------------------
-- Boss names: source name -> Adventure Guide encounter
-- Source: the client's JournalEncounter table, build 12.1.7.71586
--------------------------------------------------------------------------------
local JOURNAL_ENCOUNTER_IDS = {
    ["Advisor Melandrus (Court of Stars)"] = 1720,
    ["Avatar of Sethraliss (Temple of Sethraliss)"] = 2145,
    ["Belo'ren, Child of Al'ar"] = 2739,
    ["Charonus (Voidscar Arena)"] = 2793,
    ["Chimaerus the Undreamt God"] = 2795,
    ["Cordana Felsong (Vault of the Wardens)"] = 1470,
    ["Crown of the Cosmos (The Voidspire)"] = 2738,
    ["Dargrul the Underking"] = 1687,
    ["Dazar, The First King (Kings' Rest)"] = 2172,
    ["Degentrius (Magisters' Terrace)"] = 2662,
    ["Echo of Doragosa (Algeth'ar Academy)"] = 2514,
    ["Emperor Dagran Thaurissan (Blackrock Depths)"] = 2670,
    ["Entombed Sentinels (The Venomous Abyss)"] = 2874,
    ["Fallen-King Salhadaar (The Voidspire)"] = 2736,
    ["Garrosh Hellscream (Siege of Orgrimmar)"] = 869,
    ["Goldie Baronbottom (Cinderbrew Meadery)"] = 2589,
    ["Harlan Sweete (Freehold)"] = 2095,
    ["High Sage Viryx (Skyreach)"] = 968,
    ["Imperator Averzian (The Voidspire)"] = 2733,
    ["Keristrasza (The Nexus)"] = 621,
    ["King Mechagon"] = 2331,
    ["Kyrakka and Erkhart Stormvein"] = 2503,
    ["L'ura (The Seat of the Triumvirate)"] = 1982,
    ["Lightblinded Vanguard"] = 2737,
    ["Lithiel Cinderfury (Murder Row)"] = 2682,
    ["Lord Godfrey (Shadowfang Keep)"] = 100,
    ["Lothraxion (Nexus-Point Xenas)"] = 2815,
    ["Midnight Falls (March on Quel'Danas)"] = 2740,
    ["Nalorakk"] = 2778,
    ["Nek'zali the Soulcoiler (The Venomous Abyss)"] = 2888,
    ["Nymrissa Wavecaller (The Tidebound Grotto)"] = 2849,
    ["Prioress Murrpray (Priory of the Sacred Flame)"] = 2573,
    ["Rak'tul, Vessel of Souls"] = 2812,
    ["Rotmire"] = 2711,
    ["Scourgelord Tyrannus (Pit of Saron)"] = 610,
    ["Sha of Doubt (Temple of the Jade Serpent)"] = 335,
    ["Shade of Xavius (Darkheart Thicket)"] = 1657,
    ["Skulloc (Iron Docks)"] = 1238,
    ["Spellblade Aluriel (The Nighthold)"] = 1751,
    ["Sszorak (The Venomous Abyss)"] = 2871,
    ["Teron'gor"] = 1225,
    ["The Coiled Altar (The Venomous Abyss)"] = 2883,
    ["The Darkness"] = 2561,
    ["The Lost Explorers (The Venomous Abyss)"] = 2894,
    ["The Restless Cabal"] = 2328,
    ["The Restless Heart"] = 2658,
    ["The Twin Fangs (The Venomous Abyss)"] = 2887,
    ["The Unbinding of Kith'ix"] = 2896,
    ["Ula'tek (Heroic, The Venomous Abyss)"] = 2895,
    ["Ula'tek (Mythic, The Venomous Abyss)"] = 2895,
    ["Ula'tek (Raid Finder/Normal, The Venomous Abyss)"] = 2895,
    ["Ula'tek (The Venomous Abyss)"] = 2895,
    ["Vaelgor & Ezzorak"] = 2735,
    ["Vanessa VanCleef"] = 95,
    ["Vashnik the Malignant (The Venomous Abyss)"] = 2882,
    ["Viz'aduum the Watcher (Karazhan)"] = 1838,
    ["Vol'zith the Whisperer (Shrine of the Storm)"] = 2156,
    ["Vorasius (The Voidspire)"] = 2734,
    ["Warlord Sargha (Neltharus)"] = 2501,
    ["Warlord Zaela"] = 1234,
    ["Yalnu (The Everbloom)"] = 1210,
    ["Ziekket (The Blinding Vale)"] = 2772,
}

-- The source is the raid itself, not the encounter's own name
local NAMED_AFTER_INSTANCE = { ["The Unbinding of Kith'ix"] = true }

local DIFFICULTY_STRINGS = {
    ["Ula'tek (Heroic, The Venomous Abyss)"] = { "PLAYER_DIFFICULTY2" },
    ["Ula'tek (Mythic, The Venomous Abyss)"] = { "PLAYER_DIFFICULTY6" },
    ["Ula'tek (Raid Finder/Normal, The Venomous Abyss)"] = { "PLAYER_DIFFICULTY3", "PLAYER_DIFFICULTY1" },
}

local function ReadName(value)
    if type(issecretvalue) == "function" and issecretvalue(value) then return nil end
    return type(value) == "string" and value ~= "" and value or nil
end

local journalNames = {}  -- source name -> the client's name (positive only)

local function BuildJournalName(sourceName)
    local encounterID = JOURNAL_ENCOUNTER_IDS[sourceName]
    if not (encounterID and EJ_GetEncounterInfo and EJ_GetInstanceInfo) then return nil end

    local ok, encounter, _, _, _, _, instanceID = pcall(EJ_GetEncounterInfo, encounterID)
    encounter = ok and ReadName(encounter)
    if not encounter then return nil end

    local namedAfterInstance = NAMED_AFTER_INSTANCE[sourceName]
    if not namedAfterInstance and sourceName:sub(-1) ~= ")" then return encounter end

    local instance
    if instanceID then
        ok, instance = pcall(EJ_GetInstanceInfo, instanceID)
        instance = ok and ReadName(instance)
    end
    if not instance then return nil end
    if namedAfterInstance then return instance end

    local difficulties = {}
    for _, name in ipairs(DIFFICULTY_STRINGS[sourceName] or {}) do
        local difficulty = GetGameString(name)
        if not difficulty then return nil end
        difficulties[#difficulties + 1] = difficulty
    end
    if #difficulties > 0 then
        instance = table.concat(difficulties, "/") .. ", " .. instance
    end
    return encounter .. " (" .. instance .. ")"
end

function addon:GetJournalSourceName(sourceName)
    local name = journalNames[sourceName]
    if not name then
        name = BuildJournalName(sourceName)
        journalNames[sourceName] = name
    end
    return name
end
