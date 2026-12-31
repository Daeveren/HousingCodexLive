--[[
    Housing Codex - enUS.lua
    English (US) localization - base language
]]

local _, addon = ...

local L = addon.L

--------------------------------------------------------------------------------
-- General
--------------------------------------------------------------------------------
L["ADDON_NAME"] = "Housing Codex"
L["KEYBIND_HEADER"] = "|cffffd100Housing|r |cffff8000Codex|r"
L["KEYBIND_TOGGLE"] = "|cffff8000Housing Codex|r Toggle Window"
L["LOADING_DATA"] = "Loading decor data..."
L["LOADED_MESSAGE"] = "|cFF88EE88%.1f%%|r decor collected. Type |cFF88BBFF/hc|r to open."
L["COMBAT_LOCKDOWN_MESSAGE"] = "Cannot open during combat"

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------
L["TAB_DECOR"] = "DECOR"
L["TAB_QUESTS"] = "QUESTS"
L["TAB_ACHIEVEMENTS"] = "ACHIEVEMENTS"
L["TAB_VENDORS"] = "VENDORS"
L["TAB_DROPS"] = "DROPS"
L["TAB_PROFESSIONS"] = "PROFESSIONS"
L["TAB_DECOR_DESC"] = "Browse and search all housing decor items"
L["TAB_QUESTS_DESC"] = "Quest sources for housing items"
L["TAB_ACHIEVEMENTS_DESC"] = "Achievement sources for housing items"
L["TAB_VENDORS_DESC"] = "Vendor locations for housing items"
L["TAB_DROPS_DESC"] = "Drop sources for housing items"
L["TAB_PROFESSIONS_DESC"] = "Crafted housing items"
--------------------------------------------------------------------------------
-- Search & Filters
--------------------------------------------------------------------------------
L["SEARCH_PLACEHOLDER"] = "Search..."
L["FILTER_COLLECTED"] = "Collected"
L["FILTER_NOT_COLLECTED"] = "Not Collected"
L["FILTER_TRACKABLE"] = "Trackable Only"
L["FILTER_NOT_TRACKABLE"] = "Not Trackable"
L["FILTER_TRACKABLE_HEADER"] = "Trackable"
L["FILTER_TRACKABLE_ALL"] = "All"
L["FILTER_INDOORS"] = "Indoors"
L["FILTER_OUTDOORS"] = "Outdoors"
L["FILTER_DYEABLE"] = "Dyeable"
L["FILTER_FIRST_ACQUISITION"] = "First Acquisition Bonus"
L["FILTER_BUYABLE"] = "Can Buy Another Copy" -- 12.2 only: hidden on earlier clients
L["FILTER_WISHLIST_ONLY"] = "Wishlist Only"
L["FILTER_ALL_PLACED"] = "No Copies Left to Place"
L["FILTER_ALL_PLACED_TOOLTIP"] = "Shows only decor you own where every copy is already placed, so you have none left to use.\n\nWorks only while \"%s\" is ticked."
L["FILTER_PROMO_ONLY"] = "Promo only"
L["FILTER_HIDE_SHOP_ITEMS"] = "Hide Shop Items"
L["FILTER_CURRENCY_HEADER"] = "Currency"
L["FILTER_ALL_CURRENCIES"] = "All currencies"
L["FILTER_NO_CURRENCIES"] = "No currencies found"
L["FILTER_ADDED_PATCH_HEADER"] = "Added in patch"
L["FILTER_NO_PATCHES"] = "No patch versions found"
L["FILTERS"] = "Filters"
L["CHECK_ALL"] = "Check All"
L["UNCHECK_ALL"] = "Uncheck All"

--------------------------------------------------------------------------------
-- Toolbar
--------------------------------------------------------------------------------
L["SIZE_LABEL"] = "Size:"
L["SORT_BY_LABEL"] = "Sort"

--------------------------------------------------------------------------------
-- Sort
--------------------------------------------------------------------------------
L["SORT_NEWEST"] = "Newest"
L["SORT_ALPHABETICAL"] = "A-Z"
L["SORT_SIZE"] = "Size"
L["SORT_QUANTITY"] = "Qty Owned"
L["SORT_PLACED"] = "Qty Placed"
L["SORT_NEWEST_TIP"] = "Most recently added decor first"
L["SORT_ALPHABETICAL_TIP"] = "Alphabetical order (A to Z)"
L["SORT_SIZE_TIP"] = "Largest decor first (Huge to Tiny)"
L["SORT_QUANTITY_TIP"] = "Most owned copies first"
L["SORT_PLACED_TIP"] = "Most placed in your house first"
-- 12.2 only: hidden on earlier clients (addon:IsSortTypeSupported)
L["SORT_COLLECTED"] = "Collected"
L["SORT_EXPANSION"] = "Expansion"
L["SORT_BUDGET"] = "Budget"
L["SORT_COLLECTED_TIP"] = "By the date you collected it"
L["SORT_EXPANSION_TIP"] = "By the expansion it belongs to"
L["SORT_BUDGET_TIP"] = "By how much placement budget it uses"

--------------------------------------------------------------------------------
-- Result Count & Empty State
--------------------------------------------------------------------------------
L["RESULT_COUNT_ALL"] = "Showing %d"
L["RESULT_COUNT_FILTERED"] = "Showing %d of %d"
L["RESULT_COUNT_TOOLTIP_UNIQUE"] = "Unique Decor Collected: %d / %d (%.1f%%)"
L["RESULT_COUNT_TOOLTIP_ROOMS"] = "Rooms Unlocked: %d / %d"
L["RESULT_COUNT_TOOLTIP_OWNED"] = "Total Decor Owned: %d"
L["RESULT_COUNT_TOOLTIP_TOTAL"] = "Total Items: %d (%d decor, %d rooms)"
L["EMPTY_STATE_MESSAGE"] = "No items match your filters"
L["RESET_FILTERS"] = "Reset Filters"

--------------------------------------------------------------------------------
-- Category Navigation
--------------------------------------------------------------------------------
L["CATEGORY_ALL"] = "All"
L["CATEGORY_BACK"] = "Back"
L["CATEGORY_ALL_IN"] = "All %s"

--------------------------------------------------------------------------------
-- Details Panel
--------------------------------------------------------------------------------
L["DETAILS_NO_SELECTION"] = "Select an item"
L["DETAILS_OWNED"] = "Owned: %d"
L["DETAILS_PLACED"] = "Placed: %d"
L["DETAILS_NOT_OWNED"] = "Not Owned"
L["DETAILS_COLLECTED"] = "Collected" -- 12.2 only: hidden on earlier clients
L["DETAILS_SIZE"] = "Size:"
L["DETAILS_PLACE"] = "Place:"
L["DETAILS_ADDED_PATCH"] = "Added in patch:"
L["DETAILS_DYEABLE"] = "Dyeable"
L["DETAILS_NOT_DYEABLE"] = "Not Dyeable"
L["DETAILS_SOURCE_UNKNOWN"] = "Unknown source"
L["DETAILS_SOURCE_CATEGORY"] = "Category"
L["DETAILS_SOURCE_VENDOR"] = "Vendor"
L["DETAILS_SOURCE_ZONE"] = "Zone"
L["DETAILS_SOURCE_COST"] = "Cost"
L["VENDOR_GATE_REWARD_LINE"] = "Earn the achievement %s for your first copy. You can then buy more from this vendor."
L["VENDOR_GATE_REQUIRED_LINE"] = "Earn the achievement %s to buy this item from this vendor."
L["VENDOR_GATE_CLICK_HINT"] = "Click to track or untrack this achievement. Shift-click to insert a link in chat."
L["VENDOR_ROW_GATE_REWARD"] = "Incomplete achievement — %s\nCompleting it awards your first copy."
L["VENDOR_ROW_GATE_REQUIRED"] = "Incomplete achievement — %s\nRequired for purchase."
L["SOURCE_PROMOTIONAL"] = "Promotional"
L["TOOLTIP_PROMO_DECOR"] = "Promotional decor item"
L["TILE_BADGE_PROMO"] = "PROMO"
L["UNKNOWN"] = "Unknown"
L["LABEL_SEPARATOR"] = ": " -- between a label and its value; French starts with a no-break space

-- Size names
L["SIZE_TINY"] = "Tiny"
L["SIZE_SMALL"] = "Small"
L["SIZE_MEDIUM"] = "Medium"
L["SIZE_LARGE"] = "Large"
L["SIZE_HUGE"] = "Huge"

-- Placement types
L["PLACEMENT_IN"] = "In"
L["PLACEMENT_OUT"] = "Out"

--------------------------------------------------------------------------------
-- Wishlist
--------------------------------------------------------------------------------
L["WISHLIST_ADD"] = "Add to Wishlist"
L["WISHLIST_REMOVE"] = "Remove from Wishlist"
L["WISHLIST_ADDED"] = "Added to wishlist: %s"
L["WISHLIST_REMOVED"] = "Removed from wishlist: %s"
L["WISHLIST_BUTTON"] = "WISHLIST"
L["WISHLIST_BUTTON_TOOLTIP"] = "View your wishlist"
L["CODEX_BUTTON"] = "HOUSING CODEX"
L["CODEX_BUTTON_TOOLTIP"] = "Back to main UI"
L["WISHLIST_TITLE"] = "Wishlist"
L["WISHLIST_EMPTY"] = "Your wishlist is empty"
L["WISHLIST_EMPTY_DESC"] = "Add items by clicking the star icon in Decor or Quests tabs"
L["WISHLIST_SHIFT_CLICK"] = "Shift-click to remove from your wishlist"

--------------------------------------------------------------------------------
-- Actions
--------------------------------------------------------------------------------
L["ACTION_TRACK"] = "Track"
L["ACTION_UNTRACK"] = "Untrack"
L["ACTION_LINK"] = "Link"
L["ACTION_TRACK_TOOLTIP"] = "Track this item in the objectives tracker"
L["ACTION_UNTRACK_TOOLTIP"] = "Stop tracking this item"
L["ACTION_TRACK_DISABLED_TOOLTIP"] = "This item cannot be tracked"
L["ACTION_LINK_TOOLTIP"] = "Insert item link into chat"
L["ACTION_LINK_TOOLTIP_RIGHTCLICK"] = "Right-click: Copy Wowhead URL"
L["TRACKING_ERROR_MAX"] = "Cannot track: Maximum tracked items reached"
L["TRACKING_ERROR_UNTRACKABLE"] = "This item cannot be tracked"
L["TRACKING_STARTED"] = "Now tracking: %s"
L["TRACKING_STOPPED"] = "Stopped tracking: %s"
L["TOOLTIP_SHIFT_CLICK_TRACK"] = "Shift-click to track"
L["TOOLTIP_SHIFT_CLICK_UNTRACK"] = "Shift-click to untrack"
L["TRACKING_ERROR_GENERIC"] = "Tracking failed"
L["LINK_ERROR"] = "Unable to create item link"
L["LINK_INSERTED"] = "Link inserted into chat"

--------------------------------------------------------------------------------
-- Preview
--------------------------------------------------------------------------------
L["PREVIEW_NO_MODEL"] = "No 3D model available"
L["PREVIEW_NO_SELECTION"] = "Select an item to preview"
L["PREVIEW_ERROR"] = "Error loading model"
L["PREVIEW_NOT_IN_CATALOG"] = "Not yet in housing catalog"

--------------------------------------------------------------------------------
-- Settings (WoW Native Settings UI)
--------------------------------------------------------------------------------
L["OPTIONS_SECTION_DISPLAY"] = "Display"
L["OPTIONS_SECTION_MAP_NAV"]  = "Map & Navigation"
L["OPTIONS_SECTION_VENDOR"] = "Vendor"
L["OPTIONS_SHOW_COLLECTED"] = "Show quantity indicators on tiles"
L["OPTIONS_SHOW_COLLECTED_TOOLTIP"] = "Display owned and placed counts on grid tiles"
L["OPTIONS_SHOW_MINIMAP"] = "Show minimap button"
L["OPTIONS_SHOW_MINIMAP_TOOLTIP"] = "Show the Housing Codex button on the minimap"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS"] = "Limited-time decor in chat"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS_TOOLTIP"] = "Print one chat line at login when a holiday or Timewalking week is running and you are still missing some of its decor. Each event is announced once."
L["OPTIONS_VENDOR_INDICATORS"] = "Mark decor items at vendors"
L["OPTIONS_VENDOR_INDICATORS_TOOLTIP"] = "Display Housing Codex icon on vendor items that are housing decor"
L["OPTIONS_VENDOR_OWNED_CHECKMARK"] = "Show checkmark for owned decor"
L["OPTIONS_VENDOR_OWNED_CHECKMARK_TOOLTIP"] = "Display a green checkmark on vendor decor items you already own"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER"] = "Filter Silvermoon profession vendors"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER_TOOLTIP"] = "Only show Silvermoon profession vendors for professions this character has learned"
L["OPTIONS_SECTION_CONTAINERS"] = "Bags & Bank"
L["OPTIONS_CONTAINER_INDICATORS"] = "Mark decor items in bags and bank"
L["OPTIONS_CONTAINER_INDICATORS_TOOLTIP"] = "Display Housing Codex icon on items in your bags and bank that are housing decor"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK"] = "Show checkmark for owned decor"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK_TOOLTIP"] = "Display a green checkmark on decor items in bags and bank that you already own"
L["OPTIONS_VENDOR_MAP_PINS"] = "Show Vendor Map Pins"
L["OPTIONS_VENDOR_MAP_PINS_TOOLTIP"] = "Display vendor pins on the world map with collection progress"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS"] = "Auto-waypoint for Treasure Hunts"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS_TOOLTIP"] = "Automatically set a map waypoint when accepting a Decor Treasure Hunt quest in housing zones"
L["OPTIONS_USE_TOMTOM"] = "Use TomTom for waypoints"
L["OPTIONS_USE_TOMTOM_TOOLTIP"] = "Use TomTom waypoints instead of the native map pin when TomTom is installed"
L["OPTIONS_USE_TOMTOM_NOT_INSTALLED"] = "Use TomTom for waypoints (Not Installed)"
L["OPTIONS_AUTO_ROTATE_PREVIEW"] = "Auto-rotate 3D preview"
L["OPTIONS_AUTO_ROTATE_PREVIEW_TOOLTIP"] = "Slowly rotate the 3D model in the preview panel and wishlist"
L["OPTIONS_RESET_WINDOW"] = "Reset window"
L["OPTIONS_RESET_WINDOW_TOOLTIP"] = "Reset the window position and size"
L["OPTIONS_SHOW_WELCOME"] = "Welcome Screen"
L["OPTIONS_SHOW_WELCOME_TOOLTIP"] = "Show the welcome screen"
L["OPTIONS_SEE_HIDDEN_ITEMS"] = "See Hidden Items"
L["OPTIONS_SEE_HIDDEN_ITEMS_TOOLTIP"] = "View and restore items hidden from Housing Codex lists"
L["OPTIONS_REPORT_ISSUE"] = "Report an Issue"
L["OPTIONS_REPORT_ISSUE_TOOLTIP"] = "Copy the link to the Housing Codex issue tracker on GitHub"
L["OPTIONS_COMMAND_HELP"] = "/hc help"
L["OPTIONS_COMMAND_HELP_TOOLTIP_TITLE"] = "Slash Command Help"
L["OPTIONS_COMMAND_HELP_TOOLTIP_DESC"] = "Prints Housing Codex slash-command help in chat. Use this when you need the window or troubleshooting commands without leaving Settings."
L["SIZE_RESET"] = "Window size reset to default."

L["OPTIONS_SECTION_KEYBIND"] = "Keybind"
L["OPTIONS_SECTION_TROUBLESHOOTING"] = "Troubleshooting & Debugging"
L["OPTIONS_DISABLE_CUSTOM_FONT"] = "Disable custom font"
L["OPTIONS_ENABLE_CUSTOM_FONT"] = "Enable custom font"
L["OPTIONS_DISABLE_CUSTOM_FONT_TOOLTIP"] = "Use this if the custom font causes missing characters or readability issues. Housing Codex is developed and tested with its bundled custom font; other font replacements are not supported."
L["OPTIONS_CUSTOM_FONT_CONFIRM"] = "%s?\n\n%s"
L["OPTIONS_TOGGLE_KEYBIND"] = "Toggle Window:"
L["OPTIONS_NOT_BOUND"] = "Not Bound"
L["OPTIONS_PRESS_KEY"] = "Press a key..."
L["OPTIONS_UNBIND_TOOLTIP"] = "Right-click to unbind"
L["OPTIONS_KEYBIND_HINT"] = "Click to set keybind. Right-click to clear. ESC to cancel."
L["OPTIONS_KEYBIND_CONFLICT"] = "\"%s\" is already bound to \"%s\".\n\nDo you want to reassign it to Housing Codex?"
L["OPTIONS_KEYBIND_FAILED"] = "WoW did not accept that change. Your shortcut stays as it was."
L["OPTIONS_KEYBIND_RESTORE_FAILED"] = "WoW did not accept that change, and your old shortcut could not be restored. Please check your key bindings."

--------------------------------------------------------------------------------
-- Slash Command Help
--------------------------------------------------------------------------------
L["HELP_TITLE"] = "Housing Codex Commands:"
L["HELP_ALIASES"] = "Aliases: /hcodex, /housingcodex"
L["HELP_TOGGLE"] = "/hc - Toggle main window"
L["HELP_SETTINGS"] = "/hc settings/options - Open settings"
L["HELP_RESET"] = "/hc reset - Reset window position"
L["HELP_RETRY"] = "/hc retry/reload - Retry loading data"
L["HELP_HELP"] = "/hc help/? - Show this help"
L["HELP_FONT"] = "/hc font - Toggle the Housing Codex custom font"
L["HELP_VERSION"] = "/hc version - Show the addon version"
L["VERSION_FORMAT"] = "Version %s"

--------------------------------------------------------------------------------
-- Slash Commands
--------------------------------------------------------------------------------
L["SETTINGS_NOT_AVAILABLE"] = "Settings not yet available"
L["RETRYING_DATA_LOAD"] = "Retrying data load..."
L["EVENT_TRACE_LOG_CLEARED"] = "Event trace log cleared"
L["DEBUG_MODE_STATUS"] = "Debug mode: %s"
L["FONT_MODE_STATUS"] = "Custom font: %s"
L["DEBUG_ON"] = "ON"
L["DEBUG_OFF"] = "OFF"
L["DATA_NOT_LOADED"] = "Data not loaded yet"
L["INSPECT_FOUND"] = "Found: %s (ID: %d)"
L["INSPECT_NOT_FOUND"] = "No item found matching: %s"
L["MAIN_WINDOW_NOT_AVAILABLE"] = "Main window not yet available"
L["POSITION_RESET"] = "Window position reset to center"

--------------------------------------------------------------------------------
-- Errors
--------------------------------------------------------------------------------
L["ERROR_API_UNAVAILABLE"] = "Housing APIs not available"
L["ERROR_LOAD_FAILED"] = "Failed to load housing data after multiple attempts. Use /hc retry to try again."
L["ERROR_LOAD_FAILED_SHORT"] = "Failed to load data. Use /hc retry"
L["ERROR_LOAD_FAILED_REASON"] = "Reason: %s"
L["LOAD_DIAGNOSTICS"] = "Please include this in a bug report: %s"
L["CATALOG_LOAD_NOTES"] = "Catalog load notes (some catalog entries were skipped): %s"
L["LOAD_REASON_SERVICE_DISABLED"] = "Housing is unavailable on this character right now"
L["LOAD_REASON_SEARCHER_UNAVAILABLE"] = "Could not start a catalog search"
L["LOAD_REASON_SEARCH_TIMEOUT"] = "The housing catalog did not respond in time"
L["LOAD_REASON_NO_ENTRIES"] = "The housing catalog returned no items"
L["LOAD_REASON_BUILD_ERROR"] = "A Lua error interrupted loading"

--------------------------------------------------------------------------------
-- LDB (LibDataBroker)
--------------------------------------------------------------------------------
L["LDB_TOOLTIP_LEFT"] = "|cffffffffLeft-click|r to toggle main window"
L["LDB_TOOLTIP_RIGHT"] = "|cffffffffRight-click|r to open options"
L["LDB_TOOLTIP_ALT"] = "|cffffffffAlt-click|r to configure broker display"
L["LDB_POPUP_TITLE"] = "Broker Display"
L["LDB_TOOLTIP_DECOR_HEADER"] = "Collection Stats"
L["LDB_POPUP_UNIQUE"] = "Unique Decor"
L["LDB_POPUP_ROOMS"] = "Rooms Unlocked"
L["LDB_POPUP_TOTAL_OWNED"] = "Total Owned (incl. dupes)"
L["LDB_POPUP_TOTAL_ITEMS"] = "Total Items"
L["LDB_POPUP_PERCENT"] = "Collection %"
L["LDB_TOOLTIP_WISHLIST"] = "Wishlist"
L["LDB_TOOLTIP_WISHLIST_COUNT"] = "%d"
L["LDB_TOOLTIP_SHIFT_RIGHT"] = "|cffffffffShift-Right|r to view collection progress"

--------------------------------------------------------------------------------
-- Quests Tab
--------------------------------------------------------------------------------
L["QUESTS_SEARCH_PLACEHOLDER"] = "Search quests, zones, or rewards..."
L["QUESTS_FILTER_ALL"] = "All"
L["QUESTS_FILTER_INCOMPLETE"] = "Incomplete"
L["QUESTS_FILTER_COMPLETE"] = "Complete"
L["QUESTS_EMPTY_NO_SOURCES"] = "No quest sources found"
L["QUESTS_EMPTY_NO_SOURCES_DESC"] = "Quest data may not be exposed by the WoW API"
L["QUESTS_SELECT_EXPANSION"] = "Select an expansion"
L["QUESTS_EMPTY_NO_RESULTS"] = "No matching quests"
L["QUESTS_UNKNOWN_QUEST"] = "Quest #%d"
L["QUESTS_UNKNOWN_ZONE"] = "Unknown Zone"
L["QUESTS_UNKNOWN_EXPANSION"] = "Other"

-- Quest tracking messages
L["QUESTS_TRACKING_FAILED"] = "Cannot track this item"

-- Expansion names
L["EXPANSION_CLASSIC"] = "Classic"
L["EXPANSION_TBC"] = "The Burning Crusade"
L["EXPANSION_WRATH"] = "Wrath of the Lich King"
L["EXPANSION_CATA"] = "Cataclysm"
L["EXPANSION_MOP"] = "Mists of Pandaria"
L["EXPANSION_WOD"] = "Warlords of Draenor"
L["EXPANSION_LEGION"] = "Legion"
L["EXPANSION_BFA"] = "Battle for Azeroth"
L["EXPANSION_SL"] = "Shadowlands"
L["EXPANSION_DF"] = "Dragonflight"
L["EXPANSION_TWW"] = "The War Within"
L["EXPANSION_MIDNIGHT"] = "Midnight"

--------------------------------------------------------------------------------
-- Achievements Tab
--------------------------------------------------------------------------------
L["ACHIEVEMENTS_SEARCH_PLACEHOLDER"] = "Achievements, rewards, or categories..."
L["ACHIEVEMENTS_FILTER_ALL"] = "All"
L["ACHIEVEMENTS_FILTER_INCOMPLETE"] = "Incomplete"
L["ACHIEVEMENTS_FILTER_COMPLETE"] = "Complete"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES"] = "No achievement sources found"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES_DESC"] = "Achievement data may not be available"
L["ACHIEVEMENTS_SELECT_CATEGORY"] = "Select a category"
L["ACHIEVEMENTS_EMPTY_NO_RESULTS"] = "No matching achievements"
L["ACHIEVEMENTS_UNKNOWN"] = "Achievement #%d"

-- Achievement tracking messages
L["ACHIEVEMENTS_TRACKING_STARTED_ACHIEVEMENT"] = "Now tracking achievement"
L["ACHIEVEMENTS_TRACKING_STOPPED"] = "Stopped tracking achievement"
L["ACHIEVEMENTS_TRACKING_MAX_REACHED"] = "You can track up to 10 achievements at a time."
L["ACHIEVEMENTS_TRACKING_ALREADY"] = "Already tracking this achievement"
L["ACHIEVEMENTS_TRACKING_FAILED"] = "Cannot track this achievement"

--------------------------------------------------------------------------------
-- Context Menu
--------------------------------------------------------------------------------
L["CONTEXT_MENU_LINK_TO_CHAT"] = "Link to Chat"
L["CONTEXT_MENU_COPY_WOWHEAD"] = "Copy Wowhead Link"
L["URL_POPUP_HINT"] = "Ctrl+C to copy, Esc or Enter to close"
L["CONTEXT_MENU_HIDE_ITEM"] = "Hide this item"
L["CONTEXT_MENU_UNHIDE_ITEM"] = "Unhide this item"
L["HIDDEN_ITEMS_TITLE"] = "Hidden Items"
L["HIDDEN_ITEMS_EMPTY"] = "No hidden items"
L["HIDDEN_ITEMS_EMPTY_DESC"] = "Right-click an item in Housing Codex and choose Hide this item to add it here."
L["HIDDEN_ITEMS_UNHIDE"] = "Unhide"
L["HIDDEN_ITEMS_CLEAR_ALL"] = "Restore All Hidden Items"
L["HIDDEN_ITEMS_CLEAR_ALL_TOOLTIP"] = "Show all hidden items in Housing Codex lists again."
L["HIDDEN_ITEMS_CLEAR_ALL_CONFIRM"] = "Restore all hidden items (%d)?"
L["HIDDEN_ITEMS_HIDE_CONFIRM"] = "Hide \"%s\"?"
L["HIDDEN_ITEMS_COUNT"] = "%d hidden"

-- Note: Achievement category names come from WoW's GetCategoryInfo() API
-- which returns already-localized strings, so no L[] entries needed

--------------------------------------------------------------------------------
-- Vendors Tab
--------------------------------------------------------------------------------
L["VENDORS_SEARCH_PLACEHOLDER"] = "Vendors, zones, currencies, or items..."
L["VENDORS_FILTER_ALL"] = "All"
L["VENDORS_FILTER_INCOMPLETE"] = "Incomplete"
L["VENDORS_FILTER_COMPLETE"] = "Complete"
L["VENDORS_FILTER_CURRENCY"] = "Currency"
L["VENDORS_FILTER_ALL_CURRENCIES"] = "All currencies"
L["VENDORS_FILTER_NO_CURRENCIES"] = "No currencies found"
L["VENDORS_FILTER_TIMEWALKING"] = "Timewalking"
L["VENDORS_FILTER_ALL_VENDORS"] = "All vendors"
L["VENDORS_FILTER_ALL_TIMEWALKING"] = "All Timewalking vendors"
L["VENDORS_CURRENT_ZONE"] = "Current Zone"
L["VENDORS_EMPTY_NO_SOURCES"] = "No vendor sources found"
L["VENDORS_EMPTY_NO_SOURCES_DESC"] = "Vendor data may not be available"
L["VENDORS_SELECT_EXPANSION"] = "Select an expansion"
L["VENDORS_EMPTY_NO_RESULTS"] = "No vendors match your filters"
L["VENDORS_UNKNOWN_EXPANSION"] = "Other"
L["VENDORS_UNKNOWN_ZONE"] = "Unknown Zone"

-- Vendor waypoint messages
L["VENDOR_SET_WAYPOINT"] = "Set Waypoint"
L["VENDOR_NO_LOCATION"] = "Location unknown"
L["VENDOR_WAYPOINT_SET"] = "Waypoint set for %s"
L["VENDOR_MAP_RESTRICTED"] = "Cannot set waypoint on this map"

-- Vendor fallback names
L["VENDOR_UNKNOWN"] = "Unknown Vendor"
L["VENDOR_FALLBACK_NAME"] = "vendor"

-- Vendor world map pins
L["VENDOR_PIN_COLLECTED"] = "Collected: %d/%d"
L["VENDOR_PIN_PROMO"] = "Promo: %d/%d"
L["VENDOR_PIN_UNCOLLECTED_HEADER"] = "Decor uncollected:"
L["VENDOR_PIN_ITEM_LOCKED"] = "locked"
L["VENDOR_PIN_ITEM_ACHIEVEMENT_REWARD"] = "achievement reward"
L["VENDOR_PIN_ITEM_PROMO"] = "promo"
L["VENDOR_PIN_MORE"] = "+%d more"
L["VENDOR_PIN_CLICK_WAYPOINT"] = "Click to set waypoint"
L["VENDOR_PIN_FACTION_ALLIANCE"] = "Alliance Only"
L["VENDOR_PIN_FACTION_HORDE"] = "Horde Only"
L["VENDOR_PIN_VENDOR_COUNT"] = "Vendors: %d"
L["VENDOR_PIN_VENDOR_LIST_HEADER"] = "Vendor list:"
L["VENDOR_PIN_VENDOR_ENTRY"] = "%s (%d/%d)"
-- Cluster tooltip entry for promo-only vendors (total == 0, only rotating stock)
L["VENDOR_PIN_VENDOR_ENTRY_PROMO_ONLY"] = "%s (promo: %d/%d)"
L["VENDOR_PIN_VENDORS_MORE"] = "Other vendors: %d"

-- Vendor tracking messages
L["VENDORS_TRACKING_STARTED"] = "Waypoint set for %s (%s)"
L["VENDORS_TRACKING_STOPPED"] = "Waypoint removed for %s (%s)"
L["VENDORS_ACTION_TRACK"] = "Waypoint"
L["VENDORS_ACTION_UNTRACK"] = "Remove Waypoint"
L["VENDORS_ACTION_TRACK_TOOLTIP"] = "Set a map waypoint to this vendor's location"
L["VENDORS_ACTION_UNTRACK_TOOLTIP"] = "Remove the vendor waypoint"
L["VENDORS_ACTION_TRACK_DISABLED_TOOLTIP"] = "This vendor has no valid waypoint location"
L["VENDORS_CHOOSE_WAYPOINT_TOOLTIP"] = "Choose which vendor to go to"
L["VENDORS_BOTH_FACTIONS"] = "Sold in both Alliance and Horde areas."
L["VENDORS_TRACK_MAY_MISLEAD"] = "Track may lead to the wrong one."

-- Vendor cost display
L["CURRENCY_BOUND_SILVER"] = "Bound Silver"
L["CURRENCY_GOLD"] = "gold"
L["CURRENCY_GOLD_FORMAT"] = "%s gold"
L["CURRENCY_ITEM_PENDING_FORMAT"] = "Item %d (loading...)"
-- Vendor decor fallback
L["VENDOR_CAT_ACCENTS"] = "Accents"
L["VENDOR_CAT_FUNCTIONAL"] = "Functional"
L["VENDOR_CAT_FURNISHINGS"] = "Furnishings"
L["VENDOR_CAT_LIGHTING"] = "Lighting"
L["VENDOR_CAT_MISCELLANEOUS"] = "Miscellaneous"
L["VENDOR_CAT_NATURE"] = "Nature"
L["VENDOR_CAT_STRUCTURAL"] = "Structural"
L["VENDOR_CAT_UNCATEGORIZED"] = "Uncategorized"

-- Vendor zone annotations
L["VENDOR_CLASS_HALL_SUFFIX"] = "%s class hall"
L["VENDOR_HOUSING_ZONE_SUFFIX"] = "%s housing zone"
L["VENDOR_CLASS_ONLY_SUFFIX"] = "%s Only"

-- Vendor tooltip overlay
L["OPTIONS_VENDOR_TOOLTIPS"] = "Show vendor decor in tooltips"
L["OPTIONS_VENDOR_TOOLTIPS_TOOLTIP"] = "Display Housing Codex collection progress when mousing over decor vendor NPCs"

--------------------------------------------------------------------------------
-- Drops Tab
--------------------------------------------------------------------------------
L["DROPS_SEARCH_PLACEHOLDER"] = "Search sources or items..."
L["DROPS_FILTER_ALL"] = "All"
L["DROPS_FILTER_INCOMPLETE"] = "Incomplete"
L["DROPS_FILTER_COMPLETE"] = "Complete"
L["DROPS_EMPTY_NO_SOURCES"] = "No drop sources found"
L["DROPS_EMPTY_NO_SOURCES_DESC"] = "Drop data may not be available"
L["DROPS_SELECT_CATEGORY"] = "Select a category"
L["DROPS_EMPTY_NO_RESULTS"] = "No drop sources match your current filters"

-- Drop source category labels
L["DROPS_CATEGORY_DROP"] = "Drops"
L["DROPS_CATEGORY_ENCOUNTER"] = "Bosses"
L["DROPS_CATEGORY_TREASURE"] = "Treasure"
L["DROPS_CATEGORY_ENDEAVOR"] = "Endeavors"
L["DROPS_CATEGORY_SHOP"] = "Shop"
L["DROPS_CATEGORY_TALEBOUND"] = "Talebound"

-- Drop source display
L["DROPS_DECOR_ID"] = "Decor #%d"

--------------------------------------------------------------------------------
-- Professions Tab
--------------------------------------------------------------------------------
L["PROFESSIONS_SEARCH_PLACEHOLDER"] = "Search professions or items..."
L["PROFESSIONS_FILTER_ALL"] = "All"
L["PROFESSIONS_FILTER_INCOMPLETE"] = "Incomplete"
L["PROFESSIONS_FILTER_COMPLETE"] = "Complete"
L["PROFESSIONS_EMPTY_NO_SOURCES"] = "No Crafting Sources"
L["PROFESSIONS_EMPTY_NO_SOURCES_DESC"] = "Crafting source data is not yet available."
L["PROFESSIONS_SELECT_PROFESSION"] = "Select a Profession"
L["PROFESSIONS_EMPTY_NO_RESULTS"] = "No Results"
L["PROFESSIONS_RECIPE_SOURCE"] = "Recipe source: %s"

--------------------------------------------------------------------------------
-- Treasure Hunt Waypoints
--------------------------------------------------------------------------------
L["TREASURE_HUNT_WAYPOINT_TITLE"] = "Decor Treasure"
L["TREASURE_HUNT_WAYPOINT_SET"] = "Marked treasure at"

--------------------------------------------------------------------------------
-- Progress Tab
--------------------------------------------------------------------------------
L["TAB_PROGRESS"] = "PROGRESS"
L["TAB_PROGRESS_DESC"] = "Collection progress overview"
L["PROGRESS_COLLECTED"] = "Collected"
L["PROGRESS_TOTAL"] = "Total"
L["PROGRESS_REMAINING"] = "Remaining"
L["PROGRESS_BY_SOURCE"] = "By Source"
L["PROGRESS_VENDOR_EXPANSIONS"] = "Vendor Expansions"
L["PROGRESS_QUEST_EXPANSIONS"] = "Quest Expansions"
L["PROGRESS_RENOWN_EXPANSIONS"] = "Renown Expansions"
L["PROGRESS_PVP_CATEGORIES"] = "PvP Categories"
L["PROGRESS_PROFESSIONS"] = "Professions"
L["PROGRESS_ALMOST_THERE"] = "Most Progressed"
L["PROGRESS_OVERVIEW"] = "PROGRESS OVERVIEW"
L["PROGRESS_ALL_DECOR_COLLECTED"] = "Visible Decor Collected"
L["PROGRESS_SOURCE_ALL"] = "All Decor"
L["PROGRESS_SOURCE_VENDORS"] = "Vendors"
L["PROGRESS_SOURCE_PROMOTIONAL"] = "Promotional"
L["PROGRESS_SOURCE_QUESTS"] = "Quests"
L["PROGRESS_SOURCE_ACHIEVEMENTS"] = "Achievements"
L["PROGRESS_SOURCE_PROFESSIONS"] = "Professions"
L["PROGRESS_SOURCE_PVP"] = "PvP"
L["PROGRESS_SOURCE_DROPS"] = "Drops"
L["PROGRESS_SOURCE_RENOWN"] = "Renown"
L["PROGRESS_LOADING"] = "Loading progress data..."

L["WISHLIST_SEARCH_PLACEHOLDER"] = "Search wishlist..."
L["WISHLIST_NO_SEARCH_RESULTS"] = "No wishlist items match your search"
L["WISHLIST_NO_SEARCH_RESULTS_DESC"] = "Try a different item name or clear the search box."
L["WISHLIST_GROUP_BY_SOURCE"] = "Group by source"
L["WISHLIST_GROUP_OTHER"] = "Other"
L["WISHLIST_GROUP_HEADER_COUNT"] = "%d total, %d collected"
L["PROGRESS_STAT_WISHLIST"] = "Wishlist"
L["PROGRESS_STAT_HIDDEN"] = "Hidden"
L["PROGRESS_BUDGET_HEADER"] = "PLOT DECOR BUDGET"
L["PROGRESS_BUDGET_PLOT"] = "Plot"
L["PROGRESS_BUDGET_LAST_UPDATED"] = "Last updated: %s"
L["PROGRESS_BUDGET_OUTDOOR"] = "Outdoor"
L["PROGRESS_BUDGET_EMPTY_HINT"] = "Visit this house plot and enter Edit House mode outdoors and indoors to capture both budget values."
L["PROGRESS_BUDGET_REFRESH_BOTH_HINT"] = "Both budget values need to be verified again. Enter Edit House mode outdoors and indoors at this house."
L["PROGRESS_BUDGET_REFRESH_OUTDOOR_HINT"] = "The outdoor budget needs to be verified again. Enter Edit House mode outdoors on this plot."
L["PROGRESS_BUDGET_REFRESH_INTERIOR_HINT"] = "The indoor budget needs to be verified again. Enter Edit House mode inside this house."
L["PROGRESS_BUDGET_INDOOR"] = "Indoor"
L["PROGRESS_BUDGET_LEVEL"] = "Level %d"
L["PROGRESS_BUDGET_LEVEL_UNKNOWN"] = "Level --"
L["PROGRESS_BUDGET_TIME_AGO"] = "%s ago"
L["PROGRESS_TIME_MINUTE"] = "%d minute"
L["PROGRESS_TIME_MINUTES"] = "%d minutes"
L["PROGRESS_TIME_HOUR"] = "%d hour"
L["PROGRESS_TIME_HOURS"] = "%d hours"
L["PROGRESS_TIME_DAY"] = "%d day"
L["PROGRESS_TIME_DAYS"] = "%d days"
L["PROGRESS_HISTORY_HEADER"] = "NEW DECOR (LAST %d DAYS)"
L["PROGRESS_HISTORY_SUMMARY"] = "+%d in the last %d days"
L["PROGRESS_HISTORY_TOOLTIP_TODAY"] = "Today"
L["PROGRESS_HISTORY_TOOLTIP_DAY_AGO"] = "%d day ago"
L["PROGRESS_HISTORY_TOOLTIP_DAYS_AGO"] = "%d days ago"
L["PROGRESS_HISTORY_TOOLTIP_GAIN"] = "New decor collected: +%d"
L["PROGRESS_HISTORY_TOOLTIP_EMPTY"] = "No new decor recorded"
L["PROGRESS_HISTORY_TOOLTIP_START"] = "Total at start of day: %s"
L["PROGRESS_HISTORY_TOOLTIP_TOTAL"] = "Recorded total: %s"
L["PROGRESS_HISTORY_TOOLTIP_NO_SNAPSHOT"] = "No collection data for this day"
L["PROGRESS_HISTORY_TOOLTIP_HINT"] = "Updates when your collected decor count changes."
L["PROGRESS_ACHIEVEMENT_CATEGORIES"] = "Achievement Categories"
L["PROGRESS_DROP_CATEGORIES"] = "Drop Categories"
L["LIMITED_EVENTS_HEADER"] = "Limited-Time Decor"
L["LIMITED_EVENT_ENDS_TODAY"] = "ends today"
L["LIMITED_EVENT_ENDS_TOMORROW"] = "ends tomorrow"
L["LIMITED_EVENT_ENDS_DAYS"] = "ends in %d days"
L["LIMITED_EVENT_TIMEWALKING"] = "Timewalking: %s"
L["LIMITED_EVENT_CHAT"] = "%s %s. Still missing: %d of %d pieces."
L["LIMITED_EVENT_CLICK_OPEN"] = "Left-click to see where to get it"
L["LIMITED_EVENT_CLICK_MENU"] = "Right-click for more options"
--------------------------------------------------------------------------------
-- Zone Overlay (World Map)
--------------------------------------------------------------------------------
L["ZONE_OVERLAY_VENDORS"] = "Vendors"
L["ZONE_OVERLAY_QUESTS"] = "Quests"
L["ZONE_OVERLAY_TREASURE"] = "Treasure Hunts"
L["ZONE_OVERLAY_COUNT"] = "%d decor in this zone"
L["ZONE_OVERLAY_BUTTON_TOOLTIP"] = "Housing Codex"
L["ZONE_OVERLAY_SHOW"] = "Show Zone Overlay"
L["ZONE_OVERLAY_PINS"] = "Show Vendor Map Pins"
L["ZONE_OVERLAY_POSITION"] = "Panel Position"
L["ZONE_OVERLAY_POS_TOPLEFT"] = "Top-Left"
L["ZONE_OVERLAY_POS_BOTTOMRIGHT"] = "Bottom-Right"
L["ZONE_OVERLAY_TRANSPARENCY"] = "Background Opacity"
L["ZONE_OVERLAY_INCLUDE_COLLECTED_VENDORS"] = "Include Collected Vendor Decor"
L["ZONE_OVERLAY_SOURCE_VENDOR"] = "(Vendor)"
L["ZONE_OVERLAY_SOURCE_VENDOR_CITY"] = "(Vendor in |cFFFF8C00%s|r)"
L["ZONE_OVERLAY_CLICK_WAYPOINT"] = "Left-click to set a waypoint"
L["ZONE_OVERLAY_CLICK_OPEN_HC"] = "Right-click to open in Housing Codex"
L["ZONE_OVERLAY_PREVIEW_SIZE"] = "Preview Size"
L["ZONE_OVERLAY_SECTION_HEADER"] = "Zone Overlay"
L["ZONE_OVERLAY_COLLAPSED_TOOLTIP"] = "Click to see decor items in this zone"
L["VENDOR_PINS_SECTION_HEADER"] = "Vendor Map Pins"
L["VENDOR_PINS_TRANSPARENCY"] = "Pin Opacity"
L["VENDOR_PINS_SCALE"] = "Pin Size"
L["VENDOR_PINS_SHOW_COMPLETED"] = "Show Fully Collected Vendors"
L["VENDOR_PINS_HIDE_OFF_WEEK_TIMEWALKING"] = "Hide Timewalking Vendors Outside Their Week"
L["VENDOR_PINS_SHOW_OTHER_FACTION"] = "Show Other Faction's Vendors"
L["VENDOR_PIN_OTHER_FACTION_ALLIANCE"] = "Alliance only: use an Alliance character"
L["VENDOR_PIN_OTHER_FACTION_HORDE"] = "Horde only: use a Horde character"
L["VENDOR_TIMEWALKING_WEEK_ONLY"] = "Timewalking Week Only"
-- VENDOR_PINS_LAYER removed: custom frame levels tainted WorldMapFrame (WoWUIBugs #811)
L["OPTIONS_ZONE_OVERLAY"] = "Show Zone Overlay on World Map"
L["OPTIONS_ZONE_OVERLAY_TOOLTIP"] = "Display a panel on the world map showing available decor items for the current zone"

--------------------------------------------------------------------------------
-- What's New Popup
--------------------------------------------------------------------------------
L["WHATSNEW_TITLE"] = "What's New in Housing Codex"
L["WHATSNEW_DONT_SHOW"] = "Don't show this again for v%s"
L["WHATSNEW_EXPLORE"] = "Explore Housing Codex"

--------------------------------------------------------------------------------
-- Welcome Popup
--------------------------------------------------------------------------------
L["WELCOME_TITLE"] = "Welcome to Housing Codex"
L["WELCOME_SUBTITLE"] = "Your companion for decor discovery and all things housing"
L["WELCOME_START"] = "Start Exploring"
L["WELCOME_QUICK_SETUP"] = "Good to Know"
L["WELCOME_OPEN_INSTRUCTION"] = "You can open the addon at any time with %s, or set your own keybind in %s."
L["WELCOME_KEYBIND_LABEL"] = "Options"

--------------------------------------------------------------------------------
-- What's New: v1.5.0 feature highlights
--------------------------------------------------------------------------------
L["WHATSNEW_V150_F1_TITLE"] = "Collection Dashboard"
L["WHATSNEW_V150_F1_DESC"] = "See your decor collection progress at a glance -- overall stats, by source type, and most progressed categories."
L["WHATSNEW_V150_F2_TITLE"] = "Profession Tracking"
L["WHATSNEW_V150_F2_DESC"] = "Track crafting progress for each profession with dedicated progress bars."
L["WHATSNEW_V150_F3_TITLE"] = "Smart Navigation"
L["WHATSNEW_V150_F3_DESC"] = "Click any progress row to jump directly to that source tab."
L["WHATSNEW_V150_F4_TITLE"] = "Clickable Wishlist Links"
L["WHATSNEW_V150_F4_DESC"] = "Share wishlisted items in chat as clickable links that others can preview."

--------------------------------------------------------------------------------
-- Welcome feature highlights
--------------------------------------------------------------------------------
L["WELCOME_F1_TITLE"] = "Interactive 3D Preview"
L["WELCOME_F1_DESC"] = "Preview any decor in 3D: rotate, zoom, and resize the viewer."
L["WELCOME_F2_TITLE"] = "Decor Catalog & Grid"
L["WELCOME_F2_DESC"] = "Browse the full catalog in a customizable grid with fast search and filters."
L["WELCOME_F3_TITLE"] = "Sources & Discovery"
L["WELCOME_F3_DESC"] = "See where to get missing decor: quests, achievements, vendors, drops, professions, renown, and PvP."
L["WELCOME_F4_TITLE"] = "Decor Markers"
L["WELCOME_F4_DESC"] = "Spot decor by the Housing Codex icon at vendors, in your bags, and in the bank."
L["WELCOME_F5_TITLE"] = "Map Integration"
L["WELCOME_F5_DESC"] = "Map pins show decor vendor locations, and a zone overlay points you to missing decor."
L["WELCOME_F6_TITLE"] = "Collection Progress"
L["WELCOME_F6_DESC"] = "See your collection by source and expansion on the Progress tab."

--------------------------------------------------------------------------------
-- Endeavors Panel
--------------------------------------------------------------------------------
L["ENDEAVORS_TITLE"] = "Endeavors"
L["ENDEAVORS_BAR_ABBREV"] = "E"
L["ENDEAVORS_OPTIONS"] = "Endeavor Options"
L["ENDEAVORS_OPTIONS_TOOLTIP"] = "Configure the Endeavors overlay panel"
L["ENDEAVORS_MAX_LEVEL"] = "MAX"
L["ENDEAVORS_PROGRESS_FORMAT"] = "Progress: %d / %d"
L["ENDEAVORS_YOUR_CONTRIBUTION"] = "Your contribution: %d"
L["ENDEAVORS_MILESTONES"] = "Milestones"
L["ENDEAVORS_OPT_SECTION_GENERAL"]  = "General"
L["ENDEAVORS_OPT_SECTION_HOUSE_XP"] = "House XP"
L["ENDEAVORS_OPT_SECTION_ENDEAVOR"] = "Endeavor Progress"
L["ENDEAVORS_OPT_SECTION_SIZE"]     = "Panel Size"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP"] = "Show House XP Bar"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP_TIP"] = "Display the house level and XP progress bar"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR"] = "Show Endeavor Progress Bar"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TIP"] = "Display the neighborhood endeavor progress bar"
L["ENDEAVORS_OPT_SHOW_XP_TEXT"] = "Show XP Bar Text"
L["ENDEAVORS_OPT_SHOW_XP_TEXT_TIP"] = "Display numeric values on the house XP bar"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT"] = "Show Endeavor Bar Text"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT_TIP"] = "Display numeric values on the endeavor progress bar"
L["ENDEAVORS_OPT_SHOW_XP_PCT"] = "Show XP Bar Percentage"
L["ENDEAVORS_OPT_SHOW_XP_PCT_TIP"] = "Display percentage on the house XP bar"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT"] = "Show Endeavor Bar Percentage"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT_TIP"] = "Display percentage on the endeavor progress bar"
L["ENDEAVORS_XP_TOOLTIP_TITLE"] = "House Level Progress"
L["ENDEAVORS_XP_TOOLTIP_LEVEL"] = "House Level: %d"
L["ENDEAVORS_XP_TOOLTIP_LEVEL_MAX"] = "House Level: %d (Max)"
L["ENDEAVORS_XP_TOOLTIP_PROGRESS"] = "XP: %s / %s (%d%%)"
L["ENDEAVORS_XP_TOOLTIP_AVAILABLE"] = "Available: %s"
L["ENDEAVORS_XP_TOOLTIP_CLICK"] = "Click to open Housing Dashboard"
L["ENDEAVORS_NOT_YOUR_NEIGHBORHOOD"] = "Not your neighborhood"
L["ENDEAVORS_VISITING"] = "Visiting"
L["ENDEAVORS_TOOLTIP_CLICK"] = "Click to open Endeavors"
L["ENDEAVORS_PCT_DONE"] = "DONE"
L["OPTIONS_SECTION_ENDEAVORS"] = "Endeavors"
L["OPTIONS_ENDEAVORS_ENABLED"] = "Enable Endeavors Panel"
L["OPTIONS_ENDEAVORS_ENABLED_TOOLTIP"] = "Show the panel in neighborhoods where you own a house or an Endeavor is active."
L["ENDEAVORS_OPT_ENABLED"] = "Enable Endeavors Panel"
L["ENDEAVORS_OPT_ENABLED_TIP"] = "Show the panel in neighborhoods where you own a house or an Endeavor is active."
L["ENDEAVORS_COMPLETED_TIMES"] = "Completed %d |4time:times;"
L["ENDEAVORS_TIME_DAYS_LEFT"] = "%d |4day:days; left"
L["ENDEAVORS_TIME_HOURS_LEFT"] = "%d |4hour:hours; left"
L["ENDEAVORS_COUPONS_EARNED"] = "%s: %d/%d"
L["ENDEAVORS_OPT_SCALE_TIP"] = "Change the size of the Endeavors panel"
L["ENDEAVORS_OPT_SCALE_SMALL"] = "Small"
L["ENDEAVORS_OPT_SCALE_NORMAL"] = "Normal"
L["ENDEAVORS_OPT_SCALE_BIG"] = "Big"
L["ENDEAVORS_MILESTONE_COMPLETED"] = "completed"
L["ENDEAVORS_MILESTONE_INCOMPLETE"] = "[-]"

--------------------------------------------------------------------------------
-- PvP Tab
--------------------------------------------------------------------------------
L["TAB_PVP"] = "PVP"
L["TAB_PVP_DESC"] = "PvP sources for housing items"
L["PVP_SEARCH_PLACEHOLDER"] = "Search PvP sources or items..."
L["PVP_FILTER_ALL"] = "All"
L["PVP_FILTER_INCOMPLETE"] = "Incomplete"
L["PVP_FILTER_COMPLETE"] = "Complete"
L["PVP_CATEGORY_ACHIEVEMENTS"] = "Achievements"
L["PVP_CATEGORY_VENDORS"] = "Vendors"
L["PVP_CATEGORY_DROPS"] = "Drops"
L["PVP_EMPTY_NO_SOURCES"] = "No PvP sources found"
L["PVP_EMPTY_NO_SOURCES_DESC"] = "PvP data may not be available"
L["PVP_SELECT_CATEGORY"] = "Select a category"
L["PVP_EMPTY_NO_RESULTS"] = "No PvP sources match your current filters"
L["SETTINGS_CATEGORY_NAME"] = "Housing |cffFB7104Codex|r"

--------------------------------------------------------------------------------
-- Renown Tab
--------------------------------------------------------------------------------
L["TAB_RENOWN"] = "RENOWN"
L["TAB_RENOWN_DESC"] = "Reputation sources for housing decor"
L["RENOWN_SEARCH_PLACEHOLDER"] = "Factions, vendors, zones, or items..."
L["RENOWN_FILTER_ALL"] = "All"
L["RENOWN_FILTER_INCOMPLETE"] = "Incomplete"
L["RENOWN_FILTER_COMPLETE"] = "Complete"
L["RENOWN_LOCKED"] = "Not yet unlocked"
L["RENOWN_REQUIRED"] = "Requires %s"
L["RENOWN_REP_MET"] = "Reputation requirement met"
L["RENOWN_CURRENTLY_AT"] = "currently at: "
L["RENOWN_NEEDS_ALLIANCE"] = "Requires an Alliance character"
L["RENOWN_NEEDS_HORDE"] = "Requires a Horde character"
L["RENOWN_WAYPOINT_VENDOR"] = "%s (%s)"
L["RENOWN_PROGRESS_FORMAT"] = "%d/%d"
L["RENOWN_RANK_FORMAT"] = "Rank %d"
L["RENOWN_STANDING_ALLY"] = "Ally"
L["RENOWN_STANDING_FRIEND"] = "Friend"
L["RENOWN_STANDING_GOOD_FRIEND"] = "Good Friend"
L["RENOWN_FACTION_UNKNOWN_FORMAT"] = "Faction #%d"
L["RENOWN_SELECT_EXPANSION"] = "Select an expansion"
L["RENOWN_EMPTY_NO_RESULTS"] = "No factions match your filters"
L["RENOWN_EMPTY_NO_DATA"] = "Reputation data is loading..."

--------------------------------------------------------------------------------
-- Game Entity Names (drop sources, encounter names, treasure locations)
-- Translators: copy this block to your locale file, change the values.
-- These names appear in the Drops tab and PvP tab source lists.
--------------------------------------------------------------------------------
local SN = addon.sourceNameLocale

-- Drops
SN["Home: Grift the Griftah"] = "Home: Grift the Griftah"
SN["Knock-off Amani"] = "Knock-off Amani"
SN["Arcanostorage Sphere"] = "Arcanostorage Sphere"
SN["BlizzCon 2026 Twitch / YouTube reward (4 hours; claim to unlock extra copies)"] = "BlizzCon 2026 Twitch / YouTube reward (4 hours; claim to unlock extra copies)"
SN["BlizzCon 2026 in-game goodies"] = "BlizzCon 2026 in-game goodies"
SN["Brewfest (seasonal event)"] = "Brewfest (seasonal event)"
SN["Hallow's End (seasonal event)"] = "Hallow's End (seasonal event)"
SN["Feast of Winter Veil (seasonal event)"] = "Feast of Winter Veil (seasonal event)"
SN["Click Greatfeather Pepe on the cart (Ironforge or Orgrimmar)"] = "Greatfeather Pepe (Winter Veil)\nClick Pepe on the cart in Ironforge or Orgrimmar."
SN["Hallow's End vendors"] = "Hallow's End vendors"
SN["Darkshore Rares"] = "Darkshore Rares"
SN["Delve Treasure Chests"] = "Delve Treasure Chests"
SN["D&D: World of Warcraft bonus"] = "D&D: World of Warcraft bonus"
SN["Delves"] = "Delves"
SN["Diablo 2 expansion bonus"] = "Diablo 2 expansion bonus"
SN["Diablo 4 pre-order"] = "Diablo 4 pre-order"
SN["Fanta x Warcraft collab"] = "Fanta x Warcraft collab"
SN["Grimtide Decor Pack"] = "Grimtide Decor Pack"
SN["Highmountain Tauren Paragon Chest"] = "Highmountain Tauren Paragon Chest"
SN["In-game shop"] = "In-game shop"
SN["Large Starter Decor Pack"] = "Large Starter Decor Pack"
SN["Login Reward (Midnight)"] = "Login Reward (Midnight)"
SN["Lush Garden Decor Pack"] = "Lush Garden Decor Pack"
SN["Lush Garden Decor Pack 2"] = "Lush Garden Decor Pack 2"
SN["Midnight Delves"] = "Midnight Delves"
SN["Pepe (neighborhood billboard)"] = "Pepe (neighborhood billboard)"
SN["Pinterest London IRL quest"] = "Pinterest London IRL quest"
SN["Ral'kala"] = "Ral'kala"
SN["Roofus charity pet (The Roofus Pack)"] = "Roofus charity pet (The Roofus Pack)"
SN["Rotmire"] = "Rotmire"
SN["Self-Assembling Homeware Kit (Mechagon)"] = "Self-Assembling Homeware Kit (Mechagon)"
SN["Shadowmoon Valley (Draenor) Missives"] = "Shadowmoon Valley (Draenor) Missives"
SN["Shop"] = "Shop"
SN["Small Starter Decor Pack"] = "Small Starter Decor Pack"
SN["Spring Blossom Decor Pack"] = "Spring Blossom Decor Pack"
SN["Spring Blossom Decor Pack 2"] = "Spring Blossom Decor Pack 2"
SN["Strange Recycling Requisition (Mechagon)"] = "Strange Recycling Requisition (Mechagon)"
SN["Theater Troupe event chest (Isle of Dorn)"] = "Theater Troupe event chest (Isle of Dorn)"
SN["timewalking.blizzard.com (Dec 8, 2026 – Jan 5, 2027)"] = "timewalking.blizzard.com (Dec 8, 2026 – Jan 5, 2027)"
SN["Talebound store"] = "Talebound store"
SN["Twitch Drop"] = "Twitch Drop"
SN["Undermine Jobs"] = "Undermine Jobs"
SN["Victorious Stormarion Cache"] = "Victorious Stormarion Cache"
SN["Zillow & Warcraft collab"] = "Zillow & Warcraft collab"
SN["Zillow for Warcraft Promotion"] = "Zillow for Warcraft Promotion"

-- Encounters (bosses)
SN["Advisor Melandrus (Court of Stars)"] = "Advisor Melandrus (Court of Stars)"
SN["Avatar of Sethraliss (Temple of Sethraliss)"] = "Avatar of Sethraliss (Temple of Sethraliss)"
SN["Belo'ren, Child of Al'ar"] = "Belo'ren, Child of Al'ar"
SN["Charonus (Voidscar Arena)"] = "Charonus (Voidscar Arena)"
SN["Chimaerus the Undreamt God"] = "Chimaerus the Undreamt God"
SN["Cordana Felsong (Vault of the Wardens)"] = "Cordana Felsong (Vault of the Wardens)"
SN["Crown of the Cosmos (The Voidspire)"] = "Crown of the Cosmos (The Voidspire)"
SN["Dargrul the Underking"] = "Dargrul the Underking"
SN["Dazar, The First King (Kings' Rest)"] = "Dazar, The First King (Kings' Rest)"
SN["Degentrius (Magisters' Terrace)"] = "Degentrius (Magisters' Terrace)"
SN["Echo of Doragosa (Algeth'ar Academy)"] = "Echo of Doragosa (Algeth'ar Academy)"
SN["Emperor Dagran Thaurissan (Blackrock Depths)"] = "Emperor Dagran Thaurissan (Blackrock Depths)"
SN["Entombed Sentinels (The Venomous Abyss)"] = "Entombed Sentinels (The Venomous Abyss)"
SN["Fallen-King Salhadaar (The Voidspire)"] = "Fallen-King Salhadaar (The Voidspire)"
SN["Garrosh Hellscream (Siege of Orgrimmar)"] = "Garrosh Hellscream (Siege of Orgrimmar)"
SN["Goldie Baronbottom (Cinderbrew Meadery)"] = "Goldie Baronbottom (Cinderbrew Meadery)"
SN["Harlan Sweete (Freehold)"] = "Harlan Sweete (Freehold)"
SN["High Sage Viryx (Skyreach)"] = "High Sage Viryx (Skyreach)"
SN["Imperator Averzian (The Voidspire)"] = "Imperator Averzian (The Voidspire)"
SN["Keristrasza (The Nexus)"] = "Keristrasza (The Nexus)"
SN["King Mechagon"] = "King Mechagon"
SN["Kyrakka and Erkhart Stormvein"] = "Kyrakka and Erkhart Stormvein"
SN["L'ura (The Seat of the Triumvirate)"] = "L'ura (The Seat of the Triumvirate)"
SN["Lightblinded Vanguard"] = "Lightblinded Vanguard"
SN["Lithiel Cinderfury (Murder Row)"] = "Lithiel Cinderfury (Murder Row)"
SN["Lord Godfrey (Shadowfang Keep)"] = "Lord Godfrey (Shadowfang Keep)"
SN["Lothraxion (Nexus-Point Xenas)"] = "Lothraxion (Nexus-Point Xenas)"
SN["Midnight Falls (March on Quel'Danas)"] = "Midnight Falls (March on Quel'Danas)"
SN["Nalorakk"] = "Nalorakk"
SN["Nek'zali the Soulcoiler (The Venomous Abyss)"] = "Nek'zali the Soulcoiler (The Venomous Abyss)"
SN["Nymrissa Wavecaller (The Tidebound Grotto)"] = "Nymrissa Wavecaller (The Tidebound Grotto)"
SN["Prioress Murrpray (Priory of the Sacred Flame)"] = "Prioress Murrpray (Priory of the Sacred Flame)"
SN["Rak'tul, Vessel of Souls"] = "Rak'tul, Vessel of Souls"
SN["Scourgelord Tyrannus (Pit of Saron)"] = "Scourgelord Tyrannus (Pit of Saron)"
SN["Sha of Doubt (Temple of the Jade Serpent)"] = "Sha of Doubt (Temple of the Jade Serpent)"
SN["Shade of Xavius (Darkheart Thicket)"] = "Shade of Xavius (Darkheart Thicket)"
SN["Skulloc (Iron Docks)"] = "Skulloc (Iron Docks)"
SN["Yalnu (The Everbloom)"] = "Yalnu (The Everbloom)"
SN["Spellblade Aluriel (The Nighthold)"] = "Spellblade Aluriel (The Nighthold)"
SN["Sszorak (The Venomous Abyss)"] = "Sszorak (The Venomous Abyss)"
SN["Teron'gor"] = "Teron'gor"
SN["The Coiled Altar (The Venomous Abyss)"] = "The Coiled Altar (The Venomous Abyss)"
SN["The Darkness"] = "The Darkness"
SN["The Lost Explorers (The Venomous Abyss)"] = "The Lost Explorers (The Venomous Abyss)"
SN["The Restless Cabal"] = "The Restless Cabal"
SN["The Restless Heart"] = "The Restless Heart"
SN["The Twin Fangs (The Venomous Abyss)"] = "The Twin Fangs (The Venomous Abyss)"
SN["The Unbinding of Kith'ix"] = "The Unbinding of Kith'ix"
SN["The Labyrinth of Kindo'jan"] = "The Labyrinth of Kindo'jan"
SN["Argus treasure chests (Krokuun, Eredath, Antoran Wastes)"] = "Argus treasure chests\nKrokuun (Eredar War Supplies)\nEredath (Ancient Eredar Cache)\nAntoran Wastes (Legion War Supplies)"
SN["Ula'tek (Heroic, The Venomous Abyss)"] = "Ula'tek (Heroic, The Venomous Abyss)"
SN["Ula'tek (Mythic, The Venomous Abyss)"] = "Ula'tek (Mythic, The Venomous Abyss)"
SN["Ula'tek (Raid Finder/Normal, The Venomous Abyss)"] = "Ula'tek (Raid Finder/Normal, The Venomous Abyss)"
SN["Ula'tek (The Venomous Abyss)"] = "Ula'tek (The Venomous Abyss)"
SN["Vaelgor & Ezzorak"] = "Vaelgor & Ezzorak"
SN["Vanessa VanCleef"] = "Vanessa VanCleef"
SN["Vashnik the Malignant (The Venomous Abyss)"] = "Vashnik the Malignant (The Venomous Abyss)"
SN["Viz'aduum the Watcher (Karazhan)"] = "Viz'aduum the Watcher (Karazhan)"
SN["Vol'zith the Whisperer (Shrine of the Storm)"] = "Vol'zith the Whisperer (Shrine of the Storm)"
SN["Vorasius (The Voidspire)"] = "Vorasius (The Voidspire)"
SN["Warlord Sargha (Neltharus)"] = "Warlord Sargha (Neltharus)"
SN["Warlord Zaela"] = "Warlord Zaela"
SN["Ziekket (The Blinding Vale)"] = "Ziekket (The Blinding Vale)"

-- Treasures
SN["Crumbling Urn (The Coiled Isle)"] = "Crumbling Urn (The Coiled Isle)"
SN["Forgotten Treasure (The Coiled Isle)"] = "Forgotten Treasure (The Coiled Isle)"
SN["Glimmering Treasure Chest"] = "Glimmering Treasure Chest"
SN["Golden Cloud Serpent Treasure Chest (Jade Forest)"] = "Golden Cloud Serpent Treasure Chest (Jade Forest)"
SN["Malignant Chest (Voidstorm)"] = "Malignant Chest (Voidstorm)"
SN["Stellar Stash (Slayer's Rise)"] = "Stellar Stash (Slayer's Rise)"
SN["Stinking Vessel (The Coiled Isle)"] = "Stinking Vessel (The Coiled Isle)"
SN["Stone Vat (Eversong Woods)"] = "Stone Vat (Eversong Woods)"
SN["Undermine"] = "Undermine"
SN["Venomjade Necklace (The Coiled Isle)"] = "Venomjade Necklace (The Coiled Isle)"
SN["Zul'jan's Strongbox (Altar of Fangs)"] = "Zul'jan's Strongbox (Altar of Fangs)"

-- Recipe sources (Professions tab)
SN["Construct V'anore"] = "Construct V'anore"
SN["Jan'sari the Watchful"] = "Jan'sari the Watchful"
SN["Lillistrasza"] = "Lillistrasza"
SN["Murik, Rokkutuk, Lontupit"] = "Murik, Rokkutuk, Lontupit"
SN["Navigator Otoola"] = "Navigator Otoola"
SN["Second Mate Sluggs"] = "Second Mate Sluggs"
SN["Thalassian Recipe in a Bottle"] = "Thalassian Recipe in a Bottle"

-- Keybinding globals (deferred from Init.lua — WoW resolves these lazily when Keybindings UI opens)
BINDING_HEADER_HCODEX = L["KEYBIND_HEADER"]
BINDING_NAME_HOUSINGCODEX_TOGGLE = L["KEYBIND_TOGGLE"]

-- World of Warcraft: Forever purchase sources
SN["BlizzCon 2026 login reward"] = "BlizzCon 2026 login reward"
SN["World of Warcraft: Forever - Skyborne packs"] = "World of Warcraft: Forever - Skyborne packs"
SN["Warcraft Forever Collection / Collector's Edition"] = "Warcraft Forever Collection / Collector's Edition"
