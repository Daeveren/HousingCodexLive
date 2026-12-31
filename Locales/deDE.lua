--[[
    Housing Codex - deDE.lua
    German localization
]]

if GetLocale() ~= "deDE" then return end

local _, addon = ...

local L = addon.L

--------------------------------------------------------------------------------
-- General
--------------------------------------------------------------------------------
L["ADDON_NAME"] = "Housing Codex"
L["KEYBIND_HEADER"] = "|cffffd100Housing|r |cffff8000Codex|r"
L["KEYBIND_TOGGLE"] = "|cffff8000Housing Codex|r Fenster umschalten"
L["LOADING_DATA"] = "Dekordaten werden geladen..."
L["LOADED_MESSAGE"] = "|cFF88EE88%.1f%%|r Dekor gesammelt. Tippe |cFF88BBFF/hc|r zum Öffnen."
L["COMBAT_LOCKDOWN_MESSAGE"] = "Kann im Kampf nicht geöffnet werden"

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------
L["TAB_DECOR"] = "DEKOR"
L["TAB_QUESTS"] = "QUESTS"
L["TAB_ACHIEVEMENTS"] = "ERFOLGE"
L["TAB_VENDORS"] = "HÄNDLER"
L["TAB_DROPS"] = "BEUTE"
L["TAB_PROFESSIONS"] = "BERUFE"
L["TAB_DECOR_DESC"] = "Alle Dekorobjekte für Behausungen durchstöbern und durchsuchen"
L["TAB_QUESTS_DESC"] = "Quests mit Dekor als Belohnung"
L["TAB_ACHIEVEMENTS_DESC"] = "Erfolge mit Dekor als Belohnung"
L["TAB_VENDORS_DESC"] = "Standorte der Dekorhändler"
L["TAB_DROPS_DESC"] = "Beutequellen für Dekorobjekte"
L["TAB_PROFESSIONS_DESC"] = "Herstellbare Dekorobjekte"

--------------------------------------------------------------------------------
-- Search & Filters
--------------------------------------------------------------------------------
L["SEARCH_PLACEHOLDER"] = "Suchen..."
L["FILTER_COLLECTED"] = "Gesammelt"
L["FILTER_NOT_COLLECTED"] = "Nicht gesammelt"
L["FILTER_TRACKABLE"] = "Nur verfolgbare Objekte"
L["FILTER_NOT_TRACKABLE"] = "Nicht verfolgbar"
L["FILTER_TRACKABLE_HEADER"] = "Verfolgung"
L["FILTER_TRACKABLE_ALL"] = "Alle"
L["FILTER_INDOORS"] = "Im Gebäude"
L["FILTER_OUTDOORS"] = "Draußen"
L["FILTER_DYEABLE"] = "Färbbar"
L["FILTER_FIRST_ACQUISITION"] = "Sammlungsbonus"
L["FILTER_BUYABLE"] = "Weiteres Exemplar kaufbar" -- 12.2 only: hidden on earlier clients
L["FILTER_WISHLIST_ONLY"] = "Nur Wunschliste"
L["FILTER_ALL_PLACED"] = "Kein Exemplar mehr übrig"
L["FILTER_ALL_PLACED_TOOLTIP"] = "Zeigt nur Dekor, das du besitzt und von dem du bereits alle Exemplare platziert hast. Du hast also keines mehr übrig.\n\nFunktioniert nur, wenn „%s“ angehakt ist."
L["FILTER_PROMO_ONLY"] = "Nur Promo"
L["FILTER_HIDE_SHOP_ITEMS"] = "Shop-Gegenstände ausblenden"
L["FILTER_CURRENCY_HEADER"] = "Währung"
L["FILTER_ALL_CURRENCIES"] = "Alle Währungen"
L["FILTER_NO_CURRENCIES"] = "Keine Währungen gefunden"
L["FILTER_ADDED_PATCH_HEADER"] = "Hinzugefügt in Patch"
L["FILTER_NO_PATCHES"] = "Keine Patchversionen gefunden"
L["FILTERS"] = "Filter"
L["CHECK_ALL"] = "Alle auswählen"
L["UNCHECK_ALL"] = "Alle abwählen"

--------------------------------------------------------------------------------
-- Toolbar
--------------------------------------------------------------------------------
L["SIZE_LABEL"] = "Größe:"
L["SORT_BY_LABEL"] = "Sortieren"

--------------------------------------------------------------------------------
-- Sort
--------------------------------------------------------------------------------
L["SORT_NEWEST"] = "Neueste"
L["SORT_ALPHABETICAL"] = "A-Z"
L["SORT_SIZE"] = "Größe"
L["SORT_QUANTITY"] = "Im Besitz"
L["SORT_PLACED"] = "Platziert"
L["SORT_NEWEST_TIP"] = "Neu hinzugefügtes Dekor zuerst"
L["SORT_ALPHABETICAL_TIP"] = "Alphabetische Reihenfolge (A bis Z)"
L["SORT_SIZE_TIP"] = "Größtes Dekor zuerst (Riesig bis Winzig)"
L["SORT_QUANTITY_TIP"] = "Dekor mit den meisten Exemplaren in deinem Besitz zuerst"
L["SORT_PLACED_TIP"] = "Dekor mit den meisten platzierten Exemplaren in deinem Haus zuerst"
-- 12.2 only: hidden on earlier clients (addon:IsSortTypeSupported)
L["SORT_COLLECTED"] = "Gesammelt"
L["SORT_EXPANSION"] = "Erweiterung"
L["SORT_BUDGET"] = "Budget"
L["SORT_COLLECTED_TIP"] = "Nach dem Datum, an dem du das Dekor gesammelt hast"
L["SORT_EXPANSION_TIP"] = "Nach der zugehörigen Erweiterung"
L["SORT_BUDGET_TIP"] = "Nach dem benötigten Dekorbudget"

--------------------------------------------------------------------------------
-- Result Count & Empty State
--------------------------------------------------------------------------------
L["RESULT_COUNT_ALL"] = "Objekte: %d"
L["RESULT_COUNT_FILTERED"] = "Objekte: %d von %d"
L["RESULT_COUNT_TOOLTIP_UNIQUE"] = "Einzigartiges Dekor gesammelt: %d / %d (%.1f%%)"
L["RESULT_COUNT_TOOLTIP_ROOMS"] = "Räume freigeschaltet: %d / %d"
L["RESULT_COUNT_TOOLTIP_OWNED"] = "Dekorobjekte im Besitz: %d"
L["RESULT_COUNT_TOOLTIP_TOTAL"] = "Objekte insgesamt: %d (%d Dekorobjekte, %d Räume)"
L["EMPTY_STATE_MESSAGE"] = "Keine Objekte entsprechen deinen Filtern"
L["RESET_FILTERS"] = "Filter zurücksetzen"

--------------------------------------------------------------------------------
-- Category Navigation
--------------------------------------------------------------------------------
L["CATEGORY_ALL"] = "Alle"
L["CATEGORY_BACK"] = "Zurück"
L["CATEGORY_ALL_IN"] = "Alle %s"

--------------------------------------------------------------------------------
-- Details Panel
--------------------------------------------------------------------------------
L["DETAILS_NO_SELECTION"] = "Wähle ein Objekt aus"
L["DETAILS_OWNED"] = "Im Besitz: %d"
L["DETAILS_PLACED"] = "Platziert: %d"
L["DETAILS_NOT_OWNED"] = "Nicht im Besitz"
L["DETAILS_COLLECTED"] = "Gesammelt" -- 12.2 only: hidden on earlier clients
L["DETAILS_SIZE"] = "Größe:"
L["DETAILS_PLACE"] = "Platzierung:"
L["DETAILS_ADDED_PATCH"] = "Hinzugefügt in Patch:"
L["DETAILS_DYEABLE"] = "Färbbar"
L["DETAILS_NOT_DYEABLE"] = "Nicht färbbar"
L["DETAILS_SOURCE_UNKNOWN"] = "Unbekannte Quelle"
L["DETAILS_SOURCE_CATEGORY"] = "Kategorie"
L["DETAILS_SOURCE_VENDOR"] = "Händler"
L["DETAILS_SOURCE_ZONE"] = "Zone"
L["DETAILS_SOURCE_COST"] = "Kosten"
L["VENDOR_GATE_REWARD_LINE"] = "Für den Erfolg %s erhältst du dein erstes Exemplar. Danach kannst du bei diesem Händler weitere kaufen."
L["VENDOR_GATE_REQUIRED_LINE"] = "Bevor dieser Händler es verkauft, musst du den Erfolg %s erringen."
L["VENDOR_GATE_CLICK_HINT"] = "Klicken, um die Erfolgsverfolgung ein- oder auszuschalten. Umschalt-Klick fügt einen Link in den Chat ein."
L["VENDOR_ROW_GATE_REWARD"] = "Erfolg noch nicht errungen – %s\nAls Belohnung erhältst du dein erstes Exemplar."
L["VENDOR_ROW_GATE_REQUIRED"] = "Erfolg noch nicht errungen – %s\nFür den Kauf erforderlich."
L["SOURCE_PROMOTIONAL"] = "Promo"
L["TOOLTIP_PROMO_DECOR"] = "Promo-Dekorobjekt"
L["TILE_BADGE_PROMO"] = "PROMO"
L["UNKNOWN"] = "Unbekannt"
L["LABEL_SEPARATOR"] = ": "

-- Size names
L["SIZE_TINY"] = "Winzig"
L["SIZE_SMALL"] = "Klein"
L["SIZE_MEDIUM"] = "Mittel"
L["SIZE_LARGE"] = "Groß"
L["SIZE_HUGE"] = "Riesig"

-- Placement types
L["PLACEMENT_IN"] = "Innen"
L["PLACEMENT_OUT"] = "Außen"

--------------------------------------------------------------------------------
-- Wishlist
--------------------------------------------------------------------------------
L["WISHLIST_ADD"] = "Zur Wunschliste hinzufügen"
L["WISHLIST_REMOVE"] = "Von der Wunschliste entfernen"
L["WISHLIST_ADDED"] = "Zur Wunschliste hinzugefügt: %s"
L["WISHLIST_REMOVED"] = "Von der Wunschliste entfernt: %s"
L["WISHLIST_BUTTON"] = "WUNSCHL."
L["WISHLIST_BUTTON_TOOLTIP"] = "Deine Wunschliste anzeigen"
L["CODEX_BUTTON"] = "HOUSING CODEX"
L["CODEX_BUTTON_TOOLTIP"] = "Zurück zur Hauptansicht"
L["WISHLIST_TITLE"] = "Wunschliste"
L["WISHLIST_EMPTY"] = "Deine Wunschliste ist leer"
L["WISHLIST_EMPTY_DESC"] = "Klicke unter Dekor oder Quests auf den Stern in der Vorschau, um ein Objekt hinzuzufügen."
L["WISHLIST_SHIFT_CLICK"] = "Umschalt-Klick zum Entfernen von der Wunschliste"

--------------------------------------------------------------------------------
-- Actions
--------------------------------------------------------------------------------
L["ACTION_TRACK"] = "Verfolgen"
L["ACTION_UNTRACK"] = "Nicht mehr verfolgen"
L["ACTION_LINK"] = "Link"
L["ACTION_TRACK_TOOLTIP"] = "Dieses Objekt zur Zielverfolgung hinzufügen"
L["ACTION_UNTRACK_TOOLTIP"] = "Dieses Objekt nicht mehr verfolgen"
L["ACTION_TRACK_DISABLED_TOOLTIP"] = "Dieses Objekt kann nicht verfolgt werden"
L["ACTION_LINK_TOOLTIP"] = "Objektlink in den Chat einfügen"
L["ACTION_LINK_TOOLTIP_RIGHTCLICK"] = "Rechtsklick: Wowhead-URL kopieren"
L["TRACKING_ERROR_MAX"] = "Kann nicht verfolgt werden: Maximale Anzahl verfolgter Objekte erreicht"
L["TRACKING_ERROR_UNTRACKABLE"] = "Dieses Objekt kann nicht verfolgt werden"
L["TRACKING_STARTED"] = "Wird jetzt verfolgt: %s"
L["TRACKING_STOPPED"] = "Verfolgung beendet: %s"
L["TOOLTIP_SHIFT_CLICK_TRACK"] = "Umschalt-Klick zum Verfolgen"
L["TOOLTIP_SHIFT_CLICK_UNTRACK"] = "Umschalt-Klick, um die Verfolgung zu beenden"
L["TRACKING_ERROR_GENERIC"] = "Verfolgung fehlgeschlagen"
L["LINK_ERROR"] = "Objektlink konnte nicht erstellt werden"
L["LINK_INSERTED"] = "Link in den Chat eingefügt"

--------------------------------------------------------------------------------
-- Preview
--------------------------------------------------------------------------------
L["PREVIEW_NO_MODEL"] = "Kein 3D-Modell verfügbar"
L["PREVIEW_NO_SELECTION"] = "Wähle ein Objekt für die Vorschau aus"
L["PREVIEW_ERROR"] = "Fehler beim Laden des Modells"
L["PREVIEW_NOT_IN_CATALOG"] = "Noch nicht im Dekorkatalog"

--------------------------------------------------------------------------------
-- Settings (WoW Native Settings UI)
--------------------------------------------------------------------------------
L["OPTIONS_SECTION_DISPLAY"] = "Anzeige"
L["OPTIONS_SECTION_MAP_NAV"]  = "Karte & Navigation"
L["OPTIONS_SECTION_VENDOR"] = "Händler"
L["OPTIONS_SHOW_COLLECTED"] = "Mengen auf den Kacheln anzeigen"
L["OPTIONS_SHOW_COLLECTED_TOOLTIP"] = "Auf jeder Kachel anzeigen, wie viele Exemplare du besitzt und wie viele du platziert hast"
L["OPTIONS_SHOW_MINIMAP"] = "Minikarten-Button anzeigen"
L["OPTIONS_SHOW_MINIMAP_TOOLTIP"] = "Den Housing-Codex-Button auf der Minikarte anzeigen"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS"] = "Zeitlich begrenztes Dekor im Chat"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS_TOOLTIP"] = "Beim Einloggen eine Chatzeile ausgeben, wenn ein Feiertag oder eine Zeitwanderungswoche läuft und dir davon noch Dekor fehlt. Jedes Event wird einmal gemeldet."
L["OPTIONS_VENDOR_INDICATORS"] = "Dekorobjekte bei Händlern markieren"
L["OPTIONS_VENDOR_INDICATORS_TOOLTIP"] = "Dekorobjekte bei Händlern mit dem Symbol von Housing Codex markieren"
L["OPTIONS_VENDOR_OWNED_CHECKMARK"] = "Häkchen bei gesammeltem Dekor anzeigen"
L["OPTIONS_VENDOR_OWNED_CHECKMARK_TOOLTIP"] = "Bei Händlern bereits gesammeltes Dekor mit einem grünen Häkchen markieren"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER"] = "Silbermond-Berufshändler filtern"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER_TOOLTIP"] = "Nur Silbermond-Berufshändler für Berufe anzeigen, die dieser Charakter erlernt hat"
L["OPTIONS_SECTION_CONTAINERS"] = "Taschen & Bank"
L["OPTIONS_CONTAINER_INDICATORS"] = "Dekorobjekte in Taschen und Bank markieren"
L["OPTIONS_CONTAINER_INDICATORS_TOOLTIP"] = "Housing-Codex-Symbol auf Dekorobjekten in deinen Taschen und deiner Bank anzeigen"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK"] = "Häkchen bei gesammeltem Dekor anzeigen"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK_TOOLTIP"] = "In Taschen und Bank bereits gesammeltes Dekor mit einem grünen Häkchen markieren"
L["OPTIONS_VENDOR_MAP_PINS"] = "Händlerpins auf der Karte anzeigen"
L["OPTIONS_VENDOR_MAP_PINS_TOOLTIP"] = "Auf der Weltkarte Händlerpins mit deinem Sammlungsfortschritt anzeigen"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS"] = "Automatischer Wegpunkt für Schatzsuchen"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS_TOOLTIP"] = "Beim Annehmen einer Dekor-Schatzsuche in einer Nachbarschaft automatisch einen Wegpunkt setzen"
L["OPTIONS_USE_TOMTOM"] = "TomTom für Wegpunkte verwenden"
L["OPTIONS_USE_TOMTOM_TOOLTIP"] = "Wenn TomTom installiert ist, Wegpunkte damit statt mit der Kartenfunktion des Spiels setzen"
L["OPTIONS_USE_TOMTOM_NOT_INSTALLED"] = "TomTom für Wegpunkte verwenden (Nicht installiert)"
L["OPTIONS_AUTO_ROTATE_PREVIEW"] = "3D-Vorschau automatisch drehen"
L["OPTIONS_AUTO_ROTATE_PREVIEW_TOOLTIP"] = "3D-Modell im Vorschaufenster und in der Wunschliste langsam drehen"
L["OPTIONS_RESET_WINDOW"] = "Fenster zurücksetzen"
L["OPTIONS_RESET_WINDOW_TOOLTIP"] = "Fensterposition und -größe zurücksetzen"
L["OPTIONS_SHOW_WELCOME"] = "Willkommensbildschirm"
L["OPTIONS_SHOW_WELCOME_TOOLTIP"] = "Willkommensbildschirm anzeigen"
L["OPTIONS_SEE_HIDDEN_ITEMS"] = "Ausgeblendete Objekte anzeigen"
L["OPTIONS_SEE_HIDDEN_ITEMS_TOOLTIP"] = "Objekte anzeigen und wiederherstellen, die aus Housing-Codex-Listen ausgeblendet wurden"
L["OPTIONS_REPORT_ISSUE"] = "Problem melden"
L["OPTIONS_REPORT_ISSUE_TOOLTIP"] = "Link zum Housing-Codex-Issue-Tracker auf GitHub kopieren"
L["OPTIONS_COMMAND_HELP"] = "/hc help"
L["OPTIONS_COMMAND_HELP_TOOLTIP_TITLE"] = "Slash-Befehlshilfe"
L["OPTIONS_COMMAND_HELP_TOOLTIP_DESC"] = "Gibt die Slash-Befehlshilfe von Housing Codex im Chat aus. Verwende dies für Fenster- oder Fehlerbehebungsbefehle direkt aus den Einstellungen."
L["SIZE_RESET"] = "Fenstergröße auf Standard zurückgesetzt."

L["OPTIONS_SECTION_KEYBIND"] = "Tastenbelegung"
L["OPTIONS_SECTION_TROUBLESHOOTING"] = "Fehlerbehebung & Debugging"
L["OPTIONS_DISABLE_CUSTOM_FONT"] = "Benutzerdefinierte Schrift deaktivieren"
L["OPTIONS_ENABLE_CUSTOM_FONT"] = "Benutzerdefinierte Schrift aktivieren"
L["OPTIONS_DISABLE_CUSTOM_FONT_TOOLTIP"] = "Verwende dies, wenn die benutzerdefinierte Schrift fehlende Zeichen oder Lesbarkeitsprobleme verursacht. Housing Codex wird mit der mitgelieferten benutzerdefinierten Schrift entwickelt und getestet; andere Schrift-Ersetzungen werden nicht unterstützt."
L["OPTIONS_CUSTOM_FONT_CONFIRM"] = "%s?\n\n%s"
L["OPTIONS_TOGGLE_KEYBIND"] = "Fenster umschalten:"
L["OPTIONS_NOT_BOUND"] = "Nicht belegt"
L["OPTIONS_PRESS_KEY"] = "Taste drücken..."
L["OPTIONS_UNBIND_TOOLTIP"] = "Rechtsklick zum Aufheben der Tastenbelegung"
L["OPTIONS_KEYBIND_HINT"] = "Klicken, um eine Taste festzulegen. Rechtsklick zum Löschen. ESC zum Abbrechen."
L["OPTIONS_KEYBIND_CONFLICT"] = "„%s“ ist bereits mit „%s“ belegt.\n\nMöchtest du die Taste für Housing Codex verwenden?"
L["OPTIONS_KEYBIND_FAILED"] = "WoW hat die Änderung nicht angenommen. Deine Tastenbelegung bleibt wie zuvor."
L["OPTIONS_KEYBIND_RESTORE_FAILED"] = "WoW hat die Änderung nicht angenommen, und deine alte Tastenbelegung konnte nicht wiederhergestellt werden. Bitte prüfe die Tastaturbelegung."

--------------------------------------------------------------------------------
-- Slash Command Help
--------------------------------------------------------------------------------
L["HELP_TITLE"] = "Befehle für Housing Codex:"
L["HELP_ALIASES"] = "Aliase: /hcodex, /housingcodex"
L["HELP_TOGGLE"] = "/hc - Hauptfenster umschalten"
L["HELP_SETTINGS"] = "/hc settings/options - Einstellungen öffnen"
L["HELP_RESET"] = "/hc reset - Fensterposition zurücksetzen"
L["HELP_RETRY"] = "/hc retry/reload - Daten erneut laden"
L["HELP_HELP"] = "/hc help/? - Diese Hilfe anzeigen"
L["HELP_FONT"] = "/hc font - Benutzerdefinierte Housing Codex-Schrift umschalten"
L["HELP_VERSION"] = "/hc version - Addon-Version anzeigen"
L["VERSION_FORMAT"] = "Version %s"

--------------------------------------------------------------------------------
-- Slash Commands
--------------------------------------------------------------------------------
L["SETTINGS_NOT_AVAILABLE"] = "Einstellungen noch nicht verfügbar"
L["RETRYING_DATA_LOAD"] = "Daten werden erneut geladen..."
L["EVENT_TRACE_LOG_CLEARED"] = "Ereignisprotokoll gelöscht"
L["DEBUG_MODE_STATUS"] = "Debug-Modus: %s"
L["FONT_MODE_STATUS"] = "Benutzerdefinierte Schrift: %s"
L["DEBUG_ON"] = "AN"
L["DEBUG_OFF"] = "AUS"
L["DATA_NOT_LOADED"] = "Daten noch nicht geladen"
L["INSPECT_FOUND"] = "Gefunden: %s (ID: %d)"
L["INSPECT_NOT_FOUND"] = "Kein passendes Objekt gefunden für: %s"
L["MAIN_WINDOW_NOT_AVAILABLE"] = "Hauptfenster noch nicht verfügbar"
L["POSITION_RESET"] = "Fensterposition auf Mitte zurückgesetzt"

--------------------------------------------------------------------------------
-- Errors
--------------------------------------------------------------------------------
L["ERROR_API_UNAVAILABLE"] = "Behausungs-APIs nicht verfügbar"
L["ERROR_LOAD_FAILED"] = "Behausungsdaten konnten nach mehreren Versuchen nicht geladen werden. Nutze /hc retry, um es erneut zu versuchen."
L["ERROR_LOAD_FAILED_SHORT"] = "Laden fehlgeschlagen. Nutze /hc retry"
L["ERROR_LOAD_FAILED_REASON"] = "Grund: %s"
L["LOAD_DIAGNOSTICS"] = "Bitte in Fehlerberichten angeben: %s"
L["CATALOG_LOAD_NOTES"] = "Beim Laden des Katalogs wurden einige Einträge übersprungen: %s"
L["LOAD_REASON_SERVICE_DISABLED"] = "Behausungen sind für diesen Charakter gerade nicht verfügbar"
L["LOAD_REASON_SEARCHER_UNAVAILABLE"] = "Katalogsuche konnte nicht gestartet werden"
L["LOAD_REASON_SEARCH_TIMEOUT"] = "Der Dekorkatalog hat nicht rechtzeitig geantwortet"
L["LOAD_REASON_NO_ENTRIES"] = "Der Dekorkatalog hat keine Objekte zurückgegeben"
L["LOAD_REASON_BUILD_ERROR"] = "Ein Lua-Fehler hat das Laden unterbrochen"

--------------------------------------------------------------------------------
-- LDB (LibDataBroker)
--------------------------------------------------------------------------------
L["LDB_TOOLTIP_LEFT"] = "|cffffffffLinksklick|r zum Umschalten des Hauptfensters"
L["LDB_TOOLTIP_RIGHT"] = "|cffffffffRechtsklick|r zum Öffnen der Optionen"
L["LDB_TOOLTIP_ALT"] = "|cffffffffAlt-Klick|r zum Konfigurieren der Broker-Anzeige"
L["LDB_POPUP_TITLE"] = "Broker-Anzeige"
L["LDB_TOOLTIP_DECOR_HEADER"] = "Sammlungsstatistik"
L["LDB_POPUP_UNIQUE"] = "Einzigartiges Dekor"
L["LDB_POPUP_ROOMS"] = "Freigeschaltete Räume"
L["LDB_POPUP_TOTAL_OWNED"] = "Gesamt (inkl. Duplikate)"
L["LDB_POPUP_TOTAL_ITEMS"] = "Gesamtobjekte"
L["LDB_POPUP_PERCENT"] = "Sammlung %"
L["LDB_TOOLTIP_WISHLIST"] = "Wunschliste"
L["LDB_TOOLTIP_WISHLIST_COUNT"] = "%d"
L["LDB_TOOLTIP_SHIFT_RIGHT"] = "|cffffffffUmschalt-Rechtsklick|r zum Anzeigen des Sammlungsfortschritts"

--------------------------------------------------------------------------------
-- Quests Tab
--------------------------------------------------------------------------------
L["QUESTS_SEARCH_PLACEHOLDER"] = "Quests, Zonen oder Belohnungen suchen..."
L["QUESTS_FILTER_ALL"] = "Alle"
L["QUESTS_FILTER_INCOMPLETE"] = "Unvollständig"
L["QUESTS_FILTER_COMPLETE"] = "Abgeschlossen"
L["QUESTS_EMPTY_NO_SOURCES"] = "Keine Questquellen gefunden"
L["QUESTS_EMPTY_NO_SOURCES_DESC"] = "Questdaten werden von der WoW-API möglicherweise nicht bereitgestellt"
L["QUESTS_SELECT_EXPANSION"] = "Wähle eine Erweiterung"
L["QUESTS_EMPTY_NO_RESULTS"] = "Keine passenden Quests"
L["QUESTS_UNKNOWN_QUEST"] = "Quest #%d"
L["QUESTS_UNKNOWN_ZONE"] = "Unbekannte Zone"
L["QUESTS_UNKNOWN_EXPANSION"] = "Andere"

-- Quest tracking messages
L["QUESTS_TRACKING_FAILED"] = "Dieses Objekt kann nicht verfolgt werden"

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
L["ACHIEVEMENTS_SEARCH_PLACEHOLDER"] = "Erfolge, Belohnungen, Kategorien..."
L["ACHIEVEMENTS_FILTER_ALL"] = "Alle"
L["ACHIEVEMENTS_FILTER_INCOMPLETE"] = "Unvollständig"
L["ACHIEVEMENTS_FILTER_COMPLETE"] = "Abgeschlossen"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES"] = "Keine Erfolgsquellen gefunden"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES_DESC"] = "Erfolgsdaten sind möglicherweise nicht verfügbar"
L["ACHIEVEMENTS_SELECT_CATEGORY"] = "Wähle eine Kategorie"
L["ACHIEVEMENTS_EMPTY_NO_RESULTS"] = "Keine passenden Erfolge"
L["ACHIEVEMENTS_UNKNOWN"] = "Erfolg #%d"

-- Achievement tracking messages
L["ACHIEVEMENTS_TRACKING_STARTED_ACHIEVEMENT"] = "Erfolg wird jetzt verfolgt"
L["ACHIEVEMENTS_TRACKING_STOPPED"] = "Erfolgsverfolgung beendet"
L["ACHIEVEMENTS_TRACKING_MAX_REACHED"] = "Du kannst höchstens 10 Erfolge gleichzeitig verfolgen."
L["ACHIEVEMENTS_TRACKING_ALREADY"] = "Dieser Erfolg wird bereits verfolgt"
L["ACHIEVEMENTS_TRACKING_FAILED"] = "Dieser Erfolg kann nicht verfolgt werden"

--------------------------------------------------------------------------------
-- Context Menu
--------------------------------------------------------------------------------
L["CONTEXT_MENU_LINK_TO_CHAT"] = "Im Chat verlinken"
L["CONTEXT_MENU_COPY_WOWHEAD"] = "Wowhead-Link kopieren"
L["URL_POPUP_HINT"] = "Strg+C zum Kopieren, Esc oder Enter zum Schließen"
L["CONTEXT_MENU_HIDE_ITEM"] = "Dieses Objekt ausblenden"
L["CONTEXT_MENU_UNHIDE_ITEM"] = "Dieses Objekt einblenden"
L["HIDDEN_ITEMS_TITLE"] = "Ausgeblendete Objekte"
L["HIDDEN_ITEMS_EMPTY"] = "Keine ausgeblendeten Objekte"
L["HIDDEN_ITEMS_EMPTY_DESC"] = "Klicke in Housing Codex mit rechts auf ein Objekt und wähle „Dieses Objekt ausblenden“."
L["HIDDEN_ITEMS_UNHIDE"] = "Einblenden"
L["HIDDEN_ITEMS_CLEAR_ALL"] = "Alle ausgeblendeten Objekte einblenden"
L["HIDDEN_ITEMS_CLEAR_ALL_TOOLTIP"] = "Alle ausgeblendeten Objekte wieder in den Listen von Housing Codex anzeigen."
L["HIDDEN_ITEMS_CLEAR_ALL_CONFIRM"] = "Alle ausgeblendeten Objekte wieder einblenden (%d)?"
L["HIDDEN_ITEMS_HIDE_CONFIRM"] = "„%s“ ausblenden?"
L["HIDDEN_ITEMS_COUNT"] = "%d ausgeblendet"

--------------------------------------------------------------------------------
-- Vendors Tab
--------------------------------------------------------------------------------
L["VENDORS_SEARCH_PLACEHOLDER"] = "Händler, Zonen, Währungen, Objekte..."
L["VENDORS_FILTER_ALL"] = "Alle"
L["VENDORS_FILTER_INCOMPLETE"] = "Unvollständig"
L["VENDORS_FILTER_COMPLETE"] = "Abgeschlossen"
L["VENDORS_FILTER_CURRENCY"] = "Währung"
L["VENDORS_FILTER_ALL_CURRENCIES"] = "Alle Währungen"
L["VENDORS_FILTER_NO_CURRENCIES"] = "Keine Währungen gefunden"
L["VENDORS_FILTER_TIMEWALKING"] = "Zeitwanderung"
L["VENDORS_FILTER_ALL_VENDORS"] = "Alle Händler"
L["VENDORS_FILTER_ALL_TIMEWALKING"] = "Alle Zeitwanderungshändler"
L["VENDORS_CURRENT_ZONE"] = "Aktuelle Zone"
L["VENDORS_EMPTY_NO_SOURCES"] = "Keine Dekorhändler gefunden"
L["VENDORS_EMPTY_NO_SOURCES_DESC"] = "Händlerdaten sind möglicherweise nicht verfügbar"
L["VENDORS_SELECT_EXPANSION"] = "Wähle eine Erweiterung"
L["VENDORS_EMPTY_NO_RESULTS"] = "Keine Händler entsprechen deinen Filtern"
L["VENDORS_UNKNOWN_EXPANSION"] = "Andere"
L["VENDORS_UNKNOWN_ZONE"] = "Unbekannte Zone"

-- Vendor waypoint messages
L["VENDOR_SET_WAYPOINT"] = "Wegpunkt setzen"
L["VENDOR_NO_LOCATION"] = "Ort unbekannt"
L["VENDOR_WAYPOINT_SET"] = "Wegpunkt für %s gesetzt"
L["VENDOR_MAP_RESTRICTED"] = "Auf dieser Karte kann kein Wegpunkt gesetzt werden"

-- Vendor fallback names
L["VENDOR_UNKNOWN"] = "Unbekannter Händler"
L["VENDOR_FALLBACK_NAME"] = "Händler"

-- Vendor world map pins
L["VENDOR_PIN_COLLECTED"] = "Gesammelt: %d/%d"
L["VENDOR_PIN_PROMO"] = "Promo: %d/%d"
L["VENDOR_PIN_UNCOLLECTED_HEADER"] = "Nicht gesammeltes Dekor:"
L["VENDOR_PIN_ITEM_PROMO"] = "Promo"
L["VENDOR_PIN_ITEM_LOCKED"] = "gesperrt"
L["VENDOR_PIN_ITEM_ACHIEVEMENT_REWARD"] = "Erfolgsbelohnung"
L["VENDOR_PIN_MORE"] = "Weitere: %d"
L["VENDOR_PIN_CLICK_WAYPOINT"] = "Klicken, um Wegpunkt zu setzen"
L["VENDOR_PIN_FACTION_ALLIANCE"] = "Nur Allianz"
L["VENDOR_PIN_FACTION_HORDE"] = "Nur Horde"
L["VENDOR_PIN_VENDOR_COUNT"] = "Händler: %d"
L["VENDOR_PIN_VENDOR_LIST_HEADER"] = "Händlerliste:"
L["VENDOR_PIN_VENDOR_ENTRY"] = "%s (%d/%d)"
L["VENDOR_PIN_VENDOR_ENTRY_PROMO_ONLY"] = "%s (Promo: %d/%d)"
L["VENDOR_PIN_VENDORS_MORE"] = "Weitere Händler: %d"

-- Vendor tracking messages
L["VENDORS_TRACKING_STARTED"] = "Wegpunkt für %s gesetzt (%s)"
L["VENDORS_TRACKING_STOPPED"] = "Wegpunkt für %s entfernt (%s)"
L["VENDORS_ACTION_TRACK"] = "Wegpunkt"
L["VENDORS_ACTION_UNTRACK"] = "Wegpunkt entfernen"
L["VENDORS_ACTION_TRACK_TOOLTIP"] = "Wegpunkt am Standort dieses Händlers setzen"
L["VENDORS_ACTION_UNTRACK_TOOLTIP"] = "Händler-Wegpunkt entfernen"
L["VENDORS_ACTION_TRACK_DISABLED_TOOLTIP"] = "Dieser Händler hat keinen gültigen Wegpunkt"
L["VENDORS_CHOOSE_WAYPOINT_TOOLTIP"] = "Wähle, zu welchem Händler du möchtest"
L["VENDORS_BOTH_FACTIONS"] = "Sowohl in Allianz- als auch in Hordegebieten erhältlich."
L["VENDORS_TRACK_MAY_MISLEAD"] = "„Verfolgen“ führt eventuell zum falschen Ort."

-- Vendor cost display
L["CURRENCY_BOUND_SILVER"] = "Gebundenes Silber"
L["CURRENCY_GOLD"] = "Gold"
L["CURRENCY_GOLD_FORMAT"] = "%s Gold"
L["CURRENCY_ITEM_PENDING_FORMAT"] = "Gegenstand %d (wird geladen...)"
-- Vendor decor fallback
L["VENDOR_CAT_ACCENTS"] = "Akzente"
L["VENDOR_CAT_FUNCTIONAL"] = "Funktional"
L["VENDOR_CAT_FURNISHINGS"] = "Einrichtung"
L["VENDOR_CAT_LIGHTING"] = "Beleuchtung"
L["VENDOR_CAT_MISCELLANEOUS"] = "Verschiedenes"
L["VENDOR_CAT_NATURE"] = "Natur"
L["VENDOR_CAT_STRUCTURAL"] = "Bauelemente"
L["VENDOR_CAT_UNCATEGORIZED"] = "Ohne Kategorie"

-- Vendor zone annotations
L["VENDOR_CLASS_HALL_SUFFIX"] = "Ordenshalle: %s"
L["VENDOR_HOUSING_ZONE_SUFFIX"] = "Nachbarschaft: %s"
L["VENDOR_CLASS_ONLY_SUFFIX"] = "Nur %s"

-- Vendor tooltip overlay
L["OPTIONS_VENDOR_TOOLTIPS"] = "Händler-Dekor in Tooltips anzeigen"
L["OPTIONS_VENDOR_TOOLTIPS_TOOLTIP"] = "Sammlungsfortschritt anzeigen, wenn du den Mauszeiger über einen Dekorhändler bewegst"

--------------------------------------------------------------------------------
-- Drops Tab
--------------------------------------------------------------------------------
L["DROPS_SEARCH_PLACEHOLDER"] = "Quellen oder Objekte suchen..."
L["DROPS_FILTER_ALL"] = "Alle"
L["DROPS_FILTER_INCOMPLETE"] = "Unvollständig"
L["DROPS_FILTER_COMPLETE"] = "Abgeschlossen"
L["DROPS_EMPTY_NO_SOURCES"] = "Keine Beutequellen gefunden"
L["DROPS_EMPTY_NO_SOURCES_DESC"] = "Beutedaten sind möglicherweise nicht verfügbar"
L["DROPS_SELECT_CATEGORY"] = "Wähle eine Kategorie"
L["DROPS_EMPTY_NO_RESULTS"] = "Keine Beutequellen entsprechen deinen aktuellen Filtern"

-- Drop source category labels
L["DROPS_CATEGORY_DROP"] = "Beute"
L["DROPS_CATEGORY_ENCOUNTER"] = "Bosse"
L["DROPS_CATEGORY_TREASURE"] = "Schätze"
L["DROPS_CATEGORY_ENDEAVOR"] = "Unterfangen"
L["DROPS_CATEGORY_SHOP"] = "Shop"
L["DROPS_CATEGORY_TALEBOUND"] = "Ruf der Legenden"

-- Drop source display
L["DROPS_DECOR_ID"] = "Dekor #%d"

--------------------------------------------------------------------------------
-- Professions Tab
--------------------------------------------------------------------------------
L["PROFESSIONS_SEARCH_PLACEHOLDER"] = "Berufe oder Objekte suchen..."
L["PROFESSIONS_FILTER_ALL"] = "Alle"
L["PROFESSIONS_FILTER_INCOMPLETE"] = "Unvollständig"
L["PROFESSIONS_FILTER_COMPLETE"] = "Abgeschlossen"
L["PROFESSIONS_EMPTY_NO_SOURCES"] = "Keine Herstellungsquellen"
L["PROFESSIONS_EMPTY_NO_SOURCES_DESC"] = "Daten zur Herstellung sind noch nicht verfügbar."
L["PROFESSIONS_SELECT_PROFESSION"] = "Wähle einen Beruf"
L["PROFESSIONS_EMPTY_NO_RESULTS"] = "Keine Ergebnisse"
L["PROFESSIONS_RECIPE_SOURCE"] = "Rezeptquelle: %s"

--------------------------------------------------------------------------------
-- Treasure Hunt Waypoints
--------------------------------------------------------------------------------
L["TREASURE_HUNT_WAYPOINT_TITLE"] = "Dekor-Schatz"
L["TREASURE_HUNT_WAYPOINT_SET"] = "Schatz markiert bei"

--------------------------------------------------------------------------------
-- Progress Tab
--------------------------------------------------------------------------------
L["TAB_PROGRESS"] = "FORTSCHRITT"
L["TAB_PROGRESS_DESC"] = "Übersicht über den Sammlungsfortschritt"
L["PROGRESS_COLLECTED"] = "Gesammelt"
L["PROGRESS_TOTAL"] = "Gesamt"
L["PROGRESS_REMAINING"] = "Verbleibend"
L["PROGRESS_BY_SOURCE"] = "Nach Quelle"
L["PROGRESS_VENDOR_EXPANSIONS"] = "Händler nach Erweiterung"
L["PROGRESS_QUEST_EXPANSIONS"] = "Quests nach Erweiterung"
L["PROGRESS_RENOWN_EXPANSIONS"] = "Ruhm nach Erweiterung"
L["PROGRESS_PVP_CATEGORIES"] = "PvP-Kategorien"
L["PROGRESS_PROFESSIONS"] = "Berufe"
L["PROGRESS_ALMOST_THERE"] = "Am weitesten fortgeschritten"
L["PROGRESS_OVERVIEW"] = "FORTSCHRITTSÜBERSICHT"
L["PROGRESS_ALL_DECOR_COLLECTED"] = "Sichtbares Dekor"
L["PROGRESS_SOURCE_ALL"] = "Alles Dekor"
L["PROGRESS_SOURCE_VENDORS"] = "Händler"
L["PROGRESS_SOURCE_QUESTS"] = "Quests"
L["PROGRESS_SOURCE_ACHIEVEMENTS"] = "Erfolge"
L["PROGRESS_SOURCE_PROFESSIONS"] = "Berufe"
L["PROGRESS_SOURCE_PVP"] = "PvP"
L["PROGRESS_SOURCE_DROPS"] = "Beute"
L["PROGRESS_SOURCE_RENOWN"] = "Ruhm"
L["PROGRESS_SOURCE_PROMOTIONAL"] = "Promo"
L["PROGRESS_LOADING"] = "Fortschrittsdaten werden geladen..."

L["WISHLIST_SEARCH_PLACEHOLDER"] = "Wunschliste durchsuchen..."
L["WISHLIST_NO_SEARCH_RESULTS"] = "Keine Wunschlisten-Objekte passen zur Suche"
L["WISHLIST_NO_SEARCH_RESULTS_DESC"] = "Versuche einen anderen Namen oder lösche die Suche."
L["WISHLIST_GROUP_BY_SOURCE"] = "Nach Quelle gruppieren"
L["WISHLIST_GROUP_OTHER"] = "Andere"
L["WISHLIST_GROUP_HEADER_COUNT"] = "%d gesamt, %d gesammelt"
L["PROGRESS_STAT_WISHLIST"] = "Wunschliste"
L["PROGRESS_STAT_HIDDEN"] = "Ausgeblendet"
L["PROGRESS_BUDGET_HEADER"] = "BUDGET JE GRUNDSTÜCK"
L["PROGRESS_BUDGET_PLOT"] = "Grundstück"
L["PROGRESS_BUDGET_LAST_UPDATED"] = "Zuletzt aktualisiert: %s"
L["PROGRESS_BUDGET_OUTDOOR"] = "Außenbereich"
L["PROGRESS_BUDGET_EMPTY_HINT"] = "Besuche dieses Grundstück und öffne den Hauseditor draußen und drinnen, um beide Budgetwerte zu erfassen."
L["PROGRESS_BUDGET_REFRESH_BOTH_HINT"] = "Beide Budgetwerte müssen erneut bestätigt werden. Öffne bei diesem Haus draußen und drinnen den Hauseditor."
L["PROGRESS_BUDGET_REFRESH_OUTDOOR_HINT"] = "Das Außenbudget muss erneut bestätigt werden. Öffne draußen auf diesem Grundstück den Hauseditor."
L["PROGRESS_BUDGET_REFRESH_INTERIOR_HINT"] = "Das Innenbudget muss erneut bestätigt werden. Öffne in diesem Haus den Hauseditor."
L["PROGRESS_BUDGET_INDOOR"] = "Innenbereich"
L["PROGRESS_BUDGET_LEVEL"] = "Stufe %d"
L["PROGRESS_BUDGET_LEVEL_UNKNOWN"] = "Stufe --"
L["PROGRESS_BUDGET_TIME_AGO"] = "vor %s"
L["PROGRESS_TIME_MINUTE"] = "%d Minute"
L["PROGRESS_TIME_MINUTES"] = "%d Minuten"
L["PROGRESS_TIME_HOUR"] = "%d Stunde"
L["PROGRESS_TIME_HOURS"] = "%d Stunden"
L["PROGRESS_TIME_DAY"] = "%d Tag"
L["PROGRESS_TIME_DAYS"] = "%d Tagen"
L["PROGRESS_HISTORY_HEADER"] = "DEKOR: LETZTE %d TAGE"
L["PROGRESS_HISTORY_SUMMARY"] = "+%d in den letzten %d Tagen"
L["PROGRESS_HISTORY_TOOLTIP_TODAY"] = "Heute"
L["PROGRESS_HISTORY_TOOLTIP_DAY_AGO"] = "Vor %d Tag"
L["PROGRESS_HISTORY_TOOLTIP_DAYS_AGO"] = "Vor %d Tagen"
L["PROGRESS_HISTORY_TOOLTIP_GAIN"] = "Neu gesammelt: +%d"
L["PROGRESS_HISTORY_TOOLTIP_EMPTY"] = "Kein neues Dekor erfasst"
L["PROGRESS_HISTORY_TOOLTIP_START"] = "Gesamtzahl zu Tagesbeginn: %s"
L["PROGRESS_HISTORY_TOOLTIP_TOTAL"] = "Erfasste Gesamtzahl: %s"
L["PROGRESS_HISTORY_TOOLTIP_NO_SNAPSHOT"] = "Für diesen Tag wurde kein Stand gespeichert"
L["PROGRESS_HISTORY_TOOLTIP_HINT"] = "Aktualisiert sich, wenn sich deine gesammelte Dekoranzahl ändert."
L["PROGRESS_ACHIEVEMENT_CATEGORIES"] = "Erfolgskategorien"
L["PROGRESS_DROP_CATEGORIES"] = "Beutekategorien"
L["LIMITED_EVENTS_HEADER"] = "Zeitlich begrenztes Dekor"
L["LIMITED_EVENT_ENDS_TODAY"] = "endet heute"
L["LIMITED_EVENT_ENDS_TOMORROW"] = "endet morgen"
L["LIMITED_EVENT_ENDS_DAYS"] = "endet in %d Tagen"
L["LIMITED_EVENT_TIMEWALKING"] = "Zeitwanderung: %s"
L["LIMITED_EVENT_CHAT"] = "%s %s. Noch fehlend: %d von %d Stücken."
L["LIMITED_EVENT_CLICK_OPEN"] = "Linksklick, um die Quelle anzuzeigen"
L["LIMITED_EVENT_CLICK_MENU"] = "Rechtsklick für weitere Optionen"
--------------------------------------------------------------------------------
-- Zone Overlay (World Map)
--------------------------------------------------------------------------------
L["ZONE_OVERLAY_VENDORS"] = "Händler"
L["ZONE_OVERLAY_QUESTS"] = "Quests"
L["ZONE_OVERLAY_TREASURE"] = "Schatzsuchen"
L["ZONE_OVERLAY_COUNT"] = "Dekor in der Zone: %d"
L["ZONE_OVERLAY_BUTTON_TOOLTIP"] = "Housing Codex"
L["ZONE_OVERLAY_SHOW"] = "Zonenoverlay anzeigen"
L["ZONE_OVERLAY_PINS"] = "Händlerpins anzeigen"
L["ZONE_OVERLAY_POSITION"] = "Panelposition"
L["ZONE_OVERLAY_POS_TOPLEFT"] = "Oben links"
L["ZONE_OVERLAY_POS_BOTTOMRIGHT"] = "Unten rechts"
L["ZONE_OVERLAY_TRANSPARENCY"] = "Deckkraft des Hintergrunds"
L["ZONE_OVERLAY_INCLUDE_COLLECTED_VENDORS"] = "Bereits gesammeltes Händlerdekor anzeigen"
L["ZONE_OVERLAY_SOURCE_VENDOR"] = "(Händler)"
L["ZONE_OVERLAY_SOURCE_VENDOR_CITY"] = "(Händler in |cFFFF8C00%s|r)"
L["ZONE_OVERLAY_CLICK_WAYPOINT"] = "Linksklick, um einen Wegpunkt zu setzen"
L["ZONE_OVERLAY_CLICK_OPEN_HC"] = "Rechtsklick, um in Housing Codex zu öffnen"
L["ZONE_OVERLAY_PREVIEW_SIZE"] = "Vorschaugröße"
L["ZONE_OVERLAY_SECTION_HEADER"] = "Zonenoverlay"
L["ZONE_OVERLAY_COLLAPSED_TOOLTIP"] = "Klicken, um Dekorobjekte in dieser Zone anzuzeigen"
L["VENDOR_PINS_SECTION_HEADER"] = "Händlerpins"
L["VENDOR_PINS_TRANSPARENCY"] = "Deckkraft der Pins"
L["VENDOR_PINS_SCALE"] = "Größe der Pins"
L["VENDOR_PINS_SHOW_COMPLETED"] = "Vollständig gesammelte Händler anzeigen"
L["VENDOR_PINS_HIDE_OFF_WEEK_TIMEWALKING"] = "Zeitwanderungshändler außerhalb ihrer Woche ausblenden"
L["VENDOR_PINS_SHOW_OTHER_FACTION"] = "Händler der anderen Fraktion anzeigen"
L["VENDOR_PIN_OTHER_FACTION_ALLIANCE"] = "Nur Allianz: einen Allianzcharakter verwenden"
L["VENDOR_PIN_OTHER_FACTION_HORDE"] = "Nur Horde: einen Hordecharakter verwenden"
L["VENDOR_TIMEWALKING_WEEK_ONLY"] = "Nur in der Zeitwanderungswoche"
-- VENDOR_PINS_LAYER removed: custom frame levels tainted WorldMapFrame (WoWUIBugs #811)
L["OPTIONS_ZONE_OVERLAY"] = "Zonenoverlay auf der Weltkarte anzeigen"
L["OPTIONS_ZONE_OVERLAY_TOOLTIP"] = "Ein Panel auf der Weltkarte anzeigen, das verfügbares Dekor für die aktuelle Zone zeigt"

--------------------------------------------------------------------------------
-- What's New Popup
--------------------------------------------------------------------------------
L["WHATSNEW_TITLE"] = "Neu in Housing Codex"
L["WHATSNEW_DONT_SHOW"] = "Für v%s nicht erneut anzeigen"
L["WHATSNEW_EXPLORE"] = "Housing Codex entdecken"

--------------------------------------------------------------------------------
-- Welcome Popup
--------------------------------------------------------------------------------
L["WELCOME_TITLE"] = "Willkommen bei Housing Codex"
L["WELCOME_SUBTITLE"] = "Dein Begleiter beim Entdecken von Dekor und Einrichten deines Zuhauses"
L["WELCOME_START"] = "Jetzt entdecken"
L["WELCOME_QUICK_SETUP"] = "Gut zu wissen"
L["WELCOME_OPEN_INSTRUCTION"] = "Du kannst das Addon jederzeit mit %s öffnen oder in %s eine eigene Tastenbelegung festlegen."
L["WELCOME_KEYBIND_LABEL"] = "Optionen"

--------------------------------------------------------------------------------
-- What's New: v1.5.0 feature highlights
--------------------------------------------------------------------------------
L["WHATSNEW_V150_F1_TITLE"] = "Sammlungsübersicht"
L["WHATSNEW_V150_F1_DESC"] = "Sieh deinen Dekor-Sammlungsfortschritt auf einen Blick -- Gesamtstatistiken, nach Quellentyp und am weitesten fortgeschrittene Kategorien."
L["WHATSNEW_V150_F2_TITLE"] = "Berufsverfolgung"
L["WHATSNEW_V150_F2_DESC"] = "Verfolge den Herstellungsfortschritt jedes Berufs mit eigenen Fortschrittsbalken."
L["WHATSNEW_V150_F3_TITLE"] = "Intelligente Navigation"
L["WHATSNEW_V150_F3_DESC"] = "Klicke auf eine beliebige Fortschrittszeile, um direkt zum entsprechenden Quellen-Tab zu springen."
L["WHATSNEW_V150_F4_TITLE"] = "Klickbare Wunschlisten-Links"
L["WHATSNEW_V150_F4_DESC"] = "Teile Wunschlistenobjekte im Chat als klickbare Links, die andere in der Vorschau ansehen können."

--------------------------------------------------------------------------------
-- Welcome feature highlights
--------------------------------------------------------------------------------
L["WELCOME_F1_TITLE"] = "Interaktive 3D-Vorschau"
L["WELCOME_F1_DESC"] = "Sieh dir beliebiges Dekor in 3D an: drehen, zoomen und die Vorschaugröße anpassen."
L["WELCOME_F2_TITLE"] = "Dekorkatalog & Raster"
L["WELCOME_F2_DESC"] = "Durchstöbere den vollständigen Katalog in einem anpassbaren Raster mit schneller Suche und Filtern."
L["WELCOME_F3_TITLE"] = "Quellen & Entdeckung"
L["WELCOME_F3_DESC"] = "Sieh, wo du fehlendes Dekor erhältst: Quests, Erfolge, Händler, Beute, Berufe, Ruhm und PvP."
L["WELCOME_F4_TITLE"] = "Dekormarkierungen"
L["WELCOME_F4_DESC"] = "Das Symbol von Housing Codex markiert Dekor bei Händlern, in den Taschen und auf der Bank."
L["WELCOME_F5_TITLE"] = "Kartenintegration"
L["WELCOME_F5_DESC"] = "Kartenpins zeigen die Standorte von Dekor-Händlern, und ein Zonenoverlay weist auf fehlendes Dekor hin."
L["WELCOME_F6_TITLE"] = "Sammlungsfortschritt"
L["WELCOME_F6_DESC"] = "Unter Fortschritt siehst du deine Sammlung nach Quelle und Erweiterung."

--------------------------------------------------------------------------------
-- Endeavors Panel
--------------------------------------------------------------------------------
L["ENDEAVORS_TITLE"] = "Unterfangen"
L["ENDEAVORS_BAR_ABBREV"] = "U"
L["ENDEAVORS_OPTIONS"] = "Unterfangen-Optionen"
L["ENDEAVORS_OPTIONS_TOOLTIP"] = "Das Unterfangen-Panel konfigurieren"
L["ENDEAVORS_MAX_LEVEL"] = "MAX"
L["ENDEAVORS_PROGRESS_FORMAT"] = "Fortschritt: %d / %d"
L["ENDEAVORS_YOUR_CONTRIBUTION"] = "Dein Beitrag: %d"
L["ENDEAVORS_MILESTONES"] = "Meilensteine"
L["ENDEAVORS_OPT_SECTION_GENERAL"]  = "Allgemein"
L["ENDEAVORS_OPT_SECTION_HOUSE_XP"] = "Behausungs-EP"
L["ENDEAVORS_OPT_SECTION_ENDEAVOR"] = "Unterfangen-Fortschritt"
L["ENDEAVORS_OPT_SECTION_SIZE"]     = "Panelgröße"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP"] = "Behausungs-EP-Leiste anzeigen"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP_TIP"] = "Hausstufe und EP-Fortschrittsleiste anzeigen"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR"] = "Fortschrittsleiste anzeigen"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TIP"] = "Fortschrittsleiste für das Unterfangen der Nachbarschaft anzeigen"
L["ENDEAVORS_OPT_SHOW_XP_TEXT"] = "Zahlen auf der Leiste anzeigen"
L["ENDEAVORS_OPT_SHOW_XP_TEXT_TIP"] = "Zahlenwerte auf der Behausungs-EP-Leiste anzeigen"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT"] = "Zahlen auf der Leiste anzeigen"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT_TIP"] = "Zahlenwerte auf der Unterfangen-Fortschrittsleiste anzeigen"
L["ENDEAVORS_OPT_SHOW_XP_PCT"] = "Prozentwert anzeigen"
L["ENDEAVORS_OPT_SHOW_XP_PCT_TIP"] = "Prozentwert auf der Behausungs-EP-Leiste anzeigen"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT"] = "Prozentwert anzeigen"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT_TIP"] = "Prozentwert auf der Unterfangen-Fortschrittsleiste anzeigen"
L["ENDEAVORS_XP_TOOLTIP_TITLE"] = "Fortschritt der Hausstufe"
L["ENDEAVORS_XP_TOOLTIP_LEVEL"] = "Hausstufe: %d"
L["ENDEAVORS_XP_TOOLTIP_LEVEL_MAX"] = "Hausstufe: %d (Max)"
L["ENDEAVORS_XP_TOOLTIP_PROGRESS"] = "EP: %s / %s (%d%%)"
L["ENDEAVORS_XP_TOOLTIP_AVAILABLE"] = "Verfügbar: %s"
L["ENDEAVORS_XP_TOOLTIP_CLICK"] = "Klicken, um die Behausungsübersicht zu öffnen"
L["ENDEAVORS_NOT_YOUR_NEIGHBORHOOD"] = "Nicht deine Nachbarschaft"
L["ENDEAVORS_VISITING"] = "Zu Besuch"
L["ENDEAVORS_TOOLTIP_CLICK"] = "Klicken, um Unterfangen zu öffnen"
L["ENDEAVORS_PCT_DONE"] = "FERTIG"
L["OPTIONS_SECTION_ENDEAVORS"] = "Unterfangen"
L["OPTIONS_ENDEAVORS_ENABLED"] = "Unterfangen-Panel aktivieren"
L["OPTIONS_ENDEAVORS_ENABLED_TOOLTIP"] = "Das Panel in Nachbarschaften anzeigen, in denen du ein Haus besitzt oder ein Unterfangen aktiv ist."
L["ENDEAVORS_OPT_ENABLED"] = "Unterfangen-Panel aktivieren"
L["ENDEAVORS_OPT_ENABLED_TIP"] = "Das Panel in Nachbarschaften anzeigen, in denen du ein Haus besitzt oder ein Unterfangen aktiv ist."
L["ENDEAVORS_COMPLETED_TIMES"] = "%d |4Mal:Mal; abgeschlossen"
L["ENDEAVORS_TIME_DAYS_LEFT"] = "%d |4Tag:Tage; übrig"
L["ENDEAVORS_TIME_HOURS_LEFT"] = "%d |4Stunde:Stunden; übrig"
L["ENDEAVORS_COUPONS_EARNED"] = "%s: %d/%d"
L["ENDEAVORS_OPT_SCALE_TIP"] = "Die Größe des Unterfangen-Panels ändern"
L["ENDEAVORS_OPT_SCALE_SMALL"] = "Klein"
L["ENDEAVORS_OPT_SCALE_NORMAL"] = "Normal"
L["ENDEAVORS_OPT_SCALE_BIG"] = "Groß"
L["ENDEAVORS_MILESTONE_COMPLETED"] = "abgeschlossen"
L["ENDEAVORS_MILESTONE_INCOMPLETE"] = "[-]"

--------------------------------------------------------------------------------
-- PvP Tab
--------------------------------------------------------------------------------
L["TAB_PVP"] = "PVP"
L["TAB_PVP_DESC"] = "Dekor aus dem PvP"
L["PVP_SEARCH_PLACEHOLDER"] = "PvP-Quellen oder Objekte suchen..."
L["PVP_FILTER_ALL"] = "Alle"
L["PVP_FILTER_INCOMPLETE"] = "Unvollständig"
L["PVP_FILTER_COMPLETE"] = "Abgeschlossen"
L["PVP_CATEGORY_ACHIEVEMENTS"] = "Erfolge"
L["PVP_CATEGORY_VENDORS"] = "Händler"
L["PVP_CATEGORY_DROPS"] = "Beute"
L["PVP_EMPTY_NO_SOURCES"] = "Keine PvP-Quellen gefunden"
L["PVP_EMPTY_NO_SOURCES_DESC"] = "PvP-Daten sind möglicherweise nicht verfügbar"
L["PVP_SELECT_CATEGORY"] = "Wähle eine Kategorie"
L["PVP_EMPTY_NO_RESULTS"] = "Keine PvP-Quellen entsprechen deinen aktuellen Filtern"
L["SETTINGS_CATEGORY_NAME"] = "Housing |cffFB7104Codex|r"

--------------------------------------------------------------------------------
-- Renown Tab
--------------------------------------------------------------------------------
L["TAB_RENOWN"] = "RUHM"
L["TAB_RENOWN_DESC"] = "Dekor mit Rufvoraussetzungen"
L["RENOWN_SEARCH_PLACEHOLDER"] = "Fraktionen, Händler, Zonen, Objekte..."
L["RENOWN_FILTER_ALL"] = "Alle"
L["RENOWN_FILTER_INCOMPLETE"] = "Unvollständig"
L["RENOWN_FILTER_COMPLETE"] = "Abgeschlossen"
L["RENOWN_SELECT_EXPANSION"] = "Wähle eine Erweiterung"
L["RENOWN_EMPTY_NO_RESULTS"] = "Keine Fraktionen entsprechen deinen Filtern"
L["RENOWN_EMPTY_NO_DATA"] = "Rufdaten werden geladen..."
L["RENOWN_LOCKED"] = "Noch nicht freigeschaltet"
L["RENOWN_REQUIRED"] = "Benötigt %s"
L["RENOWN_REP_MET"] = "Erforderlicher Ruf erreicht"
L["RENOWN_CURRENTLY_AT"] = "aktuell: "
L["RENOWN_NEEDS_ALLIANCE"] = "Benötigt einen Allianz-Charakter"
L["RENOWN_NEEDS_HORDE"] = "Benötigt einen Horde-Charakter"
L["RENOWN_WAYPOINT_VENDOR"] = "%s (%s)"
L["RENOWN_PROGRESS_FORMAT"] = "%d/%d"
L["RENOWN_RANK_FORMAT"] = "Rang %d"
L["RENOWN_STANDING_ALLY"] = "Verbündeter"
L["RENOWN_STANDING_FRIEND"] = "Freund"
L["RENOWN_STANDING_GOOD_FRIEND"] = "Guter Freund"
L["RENOWN_FACTION_UNKNOWN_FORMAT"] = "Fraktion Nr. %d"

--------------------------------------------------------------------------------
-- Game Entity Names (drop sources, encounter names, treasure locations)
--------------------------------------------------------------------------------
local SN = addon.sourceNameLocale

-- Drops
SN["Home: Grift the Griftah"] = "Zuhause: Griftah überlisten"
SN["Knock-off Amani"] = "Amani-Nachahmungen"
SN["Arcanostorage Sphere"] = "Arkanospeichersphäre"
SN["BlizzCon 2026 Twitch / YouTube reward (4 hours; claim to unlock extra copies)"] = "BlizzCon-2026-Twitch-/YouTube-Belohnung (4 Stunden; zum Freischalten weiterer Kopien einlösen)"
SN["BlizzCon 2026 in-game goodies"] = "BlizzCon-2026-Ingame-Extras"
SN["Brewfest (seasonal event)"] = "Braufest (saisonales Event)"
SN["Hallow's End (seasonal event)"] = "Schlotternächte (saisonales Event)"
SN["Feast of Winter Veil (seasonal event)"] = "Winterhauchfest (saisonales Event)"
SN["Click Greatfeather Pepe on the cart (Ironforge or Orgrimmar)"] = "Altfeder Pepe (Winterhauchfest)\nKlicke auf Pepe auf dem Wagen in Eisenschmiede oder Orgrimmar."
SN["Hallow's End vendors"] = "Schlotternächte-Händler"
SN["Darkshore Rares"] = "Seltene Gegner an der Dunkelküste"
SN["Delve Treasure Chests"] = "Schatztruhen in Tiefen"
SN["D&D: World of Warcraft bonus"] = "D&D: World of Warcraft-Bonus"
SN["Delves"] = "Tiefen"
SN["Diablo 2 expansion bonus"] = "Diablo-2-Erweiterungsbonus"
SN["Diablo 4 pre-order"] = "Diablo-4-Vorbestellung"
SN["Fanta x Warcraft collab"] = "Fanta- und Warcraft-Kollaboration"
SN["Grimtide Decor Pack"] = "Grimmflut-Dekorationspaket"
SN["Highmountain Tauren Paragon Chest"] = "Paragontruhe der Tauren von Hochberg"
SN["In-game shop"] = "Shop im Spiel"
SN["Large Starter Decor Pack"] = "Großes Starterdekorationspaket"
SN["Login Reward (Midnight)"] = "Login-Belohnung (Midnight)"
SN["Lush Garden Decor Pack"] = "Dekorationspaket des üppigen Gartens"
SN["Lush Garden Decor Pack 2"] = "Dekorationspaket 2 des üppigen Gartens"
SN["Midnight Delves"] = "Midnight-Tiefen"
SN["Pepe (neighborhood billboard)"] = "Pepe (Werbetafel der Nachbarschaft)"
SN["Pinterest London IRL quest"] = "Pinterest-Quest in London"
SN["Ral'kala"] = "Ral'kala"
SN["Roofus charity pet (The Roofus Pack)"] = "Wohltätigkeitshaustier Bob (Das Bob-Paket)"
SN["Rotmire"] = "Rottmoor"
SN["Self-Assembling Homeware Kit (Mechagon)"] = "Selbstmontierendes Haushaltsset (Mechagon)"
SN["Shadowmoon Valley (Draenor) Missives"] = "Botschaften aus dem Schattenmondtal (Draenor)"
SN["Shop"] = "Shop"
SN["Small Starter Decor Pack"] = "Kleines Starterdekorationspaket"
SN["Spring Blossom Decor Pack"] = "Dekorationspaket der Frühlingsblüten"
SN["Spring Blossom Decor Pack 2"] = "Dekorationspaket 2 der Frühlingsblüten"
SN["Strange Recycling Requisition (Mechagon)"] = "Seltsamer Recyclingauftrag (Mechagon)"
SN["Theater Troupe event chest (Isle of Dorn)"] = "Eventtruhe der Theatertruppe (Insel von Dorn)"
SN["timewalking.blizzard.com (Dec 8, 2026 – Jan 5, 2027)"] = "timewalking.blizzard.com (08.12.2026 – 05.01.2027)"
SN["Talebound store"] = "Shop von Ruf der Legenden"
SN["Twitch Drop"] = "Twitch-Drop"
SN["Undermine Jobs"] = "Jobs in Lorenhall"
SN["Victorious Stormarion Cache"] = "Siegreiche Stormarion-Truhe"
SN["Zillow & Warcraft collab"] = "Zillow- und Warcraft-Kollaboration"
SN["Zillow for Warcraft Promotion"] = "Zillow-for-Warcraft-Aktion"

-- Encounters (bosses)
SN["Advisor Melandrus (Court of Stars)"] = "Berater Melandrus (Der Hof der Sterne)"
SN["Avatar of Sethraliss (Temple of Sethraliss)"] = "Avatar von Sethraliss (Der Tempel von Sethraliss)"
SN["Belo'ren, Child of Al'ar"] = "Belo'ren, Kind von Al'ar"
SN["Charonus (Voidscar Arena)"] = "Charonus (Arena der Leerennarbe)"
SN["Chimaerus the Undreamt God"] = "Chimaerus, der ungeträumte Gott"
SN["Cordana Felsong (Vault of the Wardens)"] = "Cordana Teufelsang (Das Verlies der Wächterinnen)"
SN["Crown of the Cosmos (The Voidspire)"] = "Krone des Kosmos (Die Leerenspitze)"
SN["Dargrul the Underking"] = "Dargrul der Unterkönig"
SN["Dazar, The First King (Kings' Rest)"] = "Dazar, der erste König (Die Königsruh)"
SN["Degentrius (Magisters' Terrace)"] = "Degentrius (Terrasse der Magister)"
SN["Echo of Doragosa (Algeth'ar Academy)"] = "Echo von Doragosa (Akademie von Algeth'ar)"
SN["Emperor Dagran Thaurissan (Blackrock Depths)"] = "Imperator Dagran Thaurissan (Schwarzfelstiefen)"
SN["Entombed Sentinels (The Venomous Abyss)"] = "Eingeschlossene Wächter (Der Giftige Abgrund)"
SN["Fallen-King Salhadaar (The Voidspire)"] = "Gefallener König Salhadaar (Die Leerenspitze)"
SN["Garrosh Hellscream (Siege of Orgrimmar)"] = "Garrosh Höllschrei (Schlacht um Orgrimmar)"
SN["Goldie Baronbottom (Cinderbrew Meadery)"] = "Goldie Barontasch (Metbrauerei Glutbräu)"
SN["Harlan Sweete (Freehold)"] = "Harlan der Schmierige (Freihafen)"
SN["High Sage Viryx (Skyreach)"] = "Oberste Weise Viryx (Himmelsnadel)"
SN["Imperator Averzian (The Voidspire)"] = "Imperator Averzian (Die Leerenspitze)"
SN["Keristrasza (The Nexus)"] = "Keristrasza (Der Nexus)"
SN["King Mechagon"] = "König Mechagon"
SN["Kyrakka and Erkhart Stormvein"] = "Kyrakka und Erkhart Sturmader"
SN["L'ura (The Seat of the Triumvirate)"] = "L'ura (Sitz des Triumvirats)"
SN["Lightblinded Vanguard"] = "Lichtblinde Vorhut"
SN["Lithiel Cinderfury (Murder Row)"] = "Lithiel Glutzorn (Mördergasse)"
SN["Lord Godfrey (Shadowfang Keep)"] = "Lord Godfrey (Burg Schattenfang)"
SN["Lothraxion (Nexus-Point Xenas)"] = "Lothraxion (Nexuspunkt Xenas)"
SN["Midnight Falls (March on Quel'Danas)"] = "Anbruch der Mitternacht (Marsch auf Quel'Danas)"
SN["Nalorakk"] = "Nalorakk"
SN["Nek'zali the Soulcoiler (The Venomous Abyss)"] = "Nek'zali die Seelenwinderin (Der Giftige Abgrund)"
SN["Nymrissa Wavecaller (The Tidebound Grotto)"] = "Nymrissa Wellenrufer (Die Gezeitengebundene Grotte)"
SN["Prioress Murrpray (Priory of the Sacred Flame)"] = "Priorin Murrbet (Priorat der Heiligen Flamme)"
SN["Rak'tul, Vessel of Souls"] = "Rak'tul, Gefäß der Seelen"
SN["Scourgelord Tyrannus (Pit of Saron)"] = "Geißelfürst Tyrannus (Grube von Saron)"
SN["Sha of Doubt (Temple of the Jade Serpent)"] = "Sha des Zweifels (Tempel der Jadeschlange)"
SN["Shade of Xavius (Darkheart Thicket)"] = "Schemen von Xavius (Das Finsterherzdickicht)"
SN["Skulloc (Iron Docks)"] = "Skulloc (Eisendocks)"
SN["Yalnu (The Everbloom)"] = "Yalnu (Der Immergrüne Flor)"
SN["Spellblade Aluriel (The Nighthold)"] = "Aluriel die Zauberklinge (Die Nachtfestung)"
SN["Sszorak (The Venomous Abyss)"] = "Sszorak (Der Giftige Abgrund)"
SN["Teron'gor"] = "Teron'gor"
SN["The Coiled Altar (The Venomous Abyss)"] = "Der Gewundene Altar (Der Giftige Abgrund)"
SN["The Darkness"] = "Die Finsternis"
SN["The Lost Explorers (The Venomous Abyss)"] = "Die verirrten Entdecker (Der Giftige Abgrund)"
SN["The Restless Cabal"] = "Die rastlose Kabale"
SN["The Restless Heart"] = "Das rastlose Herz"
SN["The Twin Fangs (The Venomous Abyss)"] = "Die Zwillingsfänge (Der Giftige Abgrund)"
SN["The Unbinding of Kith'ix"] = "Die Entfesslung von Kith'ix"
SN["The Labyrinth of Kindo'jan"] = "Das Labyrinth von Kindo'jan"
SN["Argus treasure chests (Krokuun, Eredath, Antoran Wastes)"] = "Schatztruhen auf Argus\nKrokuun (Kriegsvorräte der Eredar)\nEredath (Uralte Truhe der Eredar)\nDie Antorische Ödnis (Kriegsvorräte der Legion)"
SN["Ula'tek (Heroic, The Venomous Abyss)"] = "Ula'tek (Heroisch, Der Giftige Abgrund)"
SN["Ula'tek (Mythic, The Venomous Abyss)"] = "Ula'tek (Mythisch, Der Giftige Abgrund)"
SN["Ula'tek (Raid Finder/Normal, The Venomous Abyss)"] = "Ula'tek (Schlachtzugsbrowser/Normal, Der Giftige Abgrund)"
SN["Ula'tek (The Venomous Abyss)"] = "Ula'tek (Der Giftige Abgrund)"
SN["Vaelgor & Ezzorak"] = "Vaelgor & Ezzorak"
SN["Vanessa VanCleef"] = "Vanessa van Cleef"
SN["Vashnik the Malignant (The Venomous Abyss)"] = "Vashnik der Bösartige (Der Giftige Abgrund)"
SN["Viz'aduum the Watcher (Karazhan)"] = "Viz'aduum der Beobachter (Rückkehr nach Karazhan)"
SN["Vol'zith the Whisperer (Shrine of the Storm)"] = "Vol'zith der Flüsterer (Der Schrein des Sturms)"
SN["Vorasius (The Voidspire)"] = "Vorasius (Die Leerenspitze)"
SN["Warlord Sargha (Neltharus)"] = "Kriegsfürstin Sargha (Neltharus)"
SN["Warlord Zaela"] = "Kriegsfürstin Zaela"
SN["Ziekket (The Blinding Vale)"] = "Ziekket (Das blendende Tal)"

-- Treasures
SN["Crumbling Urn (The Coiled Isle)"] = "Bröckelnde Urne (Die Gewundene Insel)"
SN["Forgotten Treasure (The Coiled Isle)"] = "Vergessener Schatz (Die Gewundene Insel)"
SN["Glimmering Treasure Chest"] = "Glitzernde Schatztruhe"
SN["Golden Cloud Serpent Treasure Chest (Jade Forest)"] = "Schatztruhe der goldenen Wolkenschlange (Jadewald)"
SN["Malignant Chest (Voidstorm)"] = "Bösartige Truhe (Leerensturm)"
SN["Stellar Stash (Slayer's Rise)"] = "Sternenvorrat (Schlächteranhöhe)"
SN["Stinking Vessel (The Coiled Isle)"] = "Stinkendes Gefäß (Die Gewundene Insel)"
SN["Stone Vat (Eversong Woods)"] = "Steinbottich (Immersangwald)"
SN["Undermine"] = "Lorenhall"
SN["Venomjade Necklace (The Coiled Isle)"] = "Giftjadekette (Die Gewundene Insel)"
SN["Zul'jan's Strongbox (Altar of Fangs)"] = "Zul'jans Schließkassette (Der Altar der Fänge)"

-- Recipe sources (Professions tab)
SN["Construct V'anore"] = "Konstrukt V'anore"
SN["Jan'sari the Watchful"] = "Jan'sari die Wachsame"
SN["Lillistrasza"] = "Lillistrasza"
SN["Murik, Rokkutuk, Lontupit"] = "Murik, Rokkutuk, Lontupit"
SN["Navigator Otoola"] = "Navigatorin Otoola"
SN["Second Mate Sluggs"] = "Zweiter Maat Schneckler"
SN["Thalassian Recipe in a Bottle"] = "Thalassisches Rezept in der Flasche"

-- Manual quest title translations (quests without quest IDs)
local QT = addon.questTitleLocale

-- Keybinding globals (must be set per-locale since enUS sets them before locale files override L values)
BINDING_HEADER_HCODEX = L["KEYBIND_HEADER"]
BINDING_NAME_HOUSINGCODEX_TOGGLE = L["KEYBIND_TOGGLE"]

-- World of Warcraft: Forever purchase sources
SN["BlizzCon 2026 login reward"] = "BlizzCon-2026-Loginbelohnung"
SN["World of Warcraft: Forever - Skyborne packs"] = "World of Warcraft: Forever - Skyborne-Pakete"
SN["Warcraft Forever Collection / Collector's Edition"] = "Warcraft Forever Collection / Collector's Edition"
