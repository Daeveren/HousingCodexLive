--[[
    Housing Codex - frFR.lua
    French localization
]]

if GetLocale() ~= "frFR" then return end

local _, addon = ...

local L = addon.L

--------------------------------------------------------------------------------
-- General
--------------------------------------------------------------------------------
L["ADDON_NAME"] = "Housing Codex"
L["KEYBIND_HEADER"] = "|cffffd100Housing|r |cffff8000Codex|r"
L["KEYBIND_TOGGLE"] = "|cffff8000Housing Codex|r Afficher/Masquer"
L["LOADING_DATA"] = "Chargement des données de décor..."
L["LOADED_MESSAGE"] = "|cFF88EE88%.1f%%|r des décors collectés. Tapez |cFF88BBFF/hc|r pour ouvrir."
L["COMBAT_LOCKDOWN_MESSAGE"] = "Impossible d’ouvrir en combat"

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------
L["TAB_DECOR"] = "DÉCOR"
L["TAB_QUESTS"] = "QUÊTES"
L["TAB_ACHIEVEMENTS"] = "HAUTS FAITS"
L["TAB_VENDORS"] = "MARCHANDS"
L["TAB_DROPS"] = "BUTINS"
L["TAB_PROFESSIONS"] = "MÉTIERS"
L["TAB_DECOR_DESC"] = "Parcourir et rechercher tous les objets de décor"
L["TAB_QUESTS_DESC"] = "Quêtes qui offrent des décors en récompense"
L["TAB_ACHIEVEMENTS_DESC"] = "Hauts faits qui offrent des décors en récompense"
L["TAB_VENDORS_DESC"] = "Emplacements des marchands de décors"
L["TAB_DROPS_DESC"] = "Sources de butin pour les objets de décor"
L["TAB_PROFESSIONS_DESC"] = "Décors à fabriquer"

--------------------------------------------------------------------------------
-- Search & Filters
--------------------------------------------------------------------------------
L["SEARCH_PLACEHOLDER"] = "Rechercher..."
L["FILTER_COLLECTED"] = "Obtenu"
L["FILTER_NOT_COLLECTED"] = "Non obtenu"
L["FILTER_TRACKABLE"] = "Suivi possible"
L["FILTER_NOT_TRACKABLE"] = "Suivi impossible"
L["FILTER_TRACKABLE_HEADER"] = "Suivi"
L["FILTER_TRACKABLE_ALL"] = "Tous"
L["FILTER_INDOORS"] = "Intérieur"
L["FILTER_OUTDOORS"] = "Extérieur"
L["FILTER_DYEABLE"] = "Teignable"
L["FILTER_FIRST_ACQUISITION"] = "Bonus d’acquisition"
L["FILTER_BUYABLE"] = "Exemplaire supplémentaire achetable" -- 12.2 only: hidden on earlier clients
L["FILTER_WISHLIST_ONLY"] = "Liste de souhaits uniquement"
L["FILTER_ALL_PLACED"] = "Plus aucun exemplaire à placer"
L["FILTER_ALL_PLACED_TOOLTIP"] = "Affiche uniquement les décors que vous possédez et dont vous avez déjà placé tous les exemplaires : il ne vous en reste aucun à utiliser.\n\nFonctionne seulement si « %s » est coché."
L["FILTER_PROMO_ONLY"] = "Promo uniquement"
L["FILTER_HIDE_SHOP_ITEMS"] = "Masquer les objets de la boutique"
L["FILTER_CURRENCY_HEADER"] = "Monnaie"
L["FILTER_ALL_CURRENCIES"] = "Toutes les monnaies"
L["FILTER_NO_CURRENCIES"] = "Aucune monnaie trouvée"
L["FILTER_ADDED_PATCH_HEADER"] = "Ajouté au patch"
L["FILTER_NO_PATCHES"] = "Aucune version de patch trouvée"
L["FILTERS"] = "Filtres"
L["CHECK_ALL"] = "Tout cocher"
L["UNCHECK_ALL"] = "Tout décocher"

--------------------------------------------------------------------------------
-- Toolbar
--------------------------------------------------------------------------------
L["SIZE_LABEL"] = "Taille :"
L["SORT_BY_LABEL"] = "Trier"

--------------------------------------------------------------------------------
-- Sort
--------------------------------------------------------------------------------
L["SORT_NEWEST"] = "Récents"
L["SORT_ALPHABETICAL"] = "A-Z"
L["SORT_SIZE"] = "Taille"
L["SORT_QUANTITY"] = "Possédés"
L["SORT_PLACED"] = "Placés"
L["SORT_NEWEST_TIP"] = "Décors ajoutés le plus récemment en premier"
L["SORT_ALPHABETICAL_TIP"] = "Ordre alphabétique (A à Z)"
L["SORT_SIZE_TIP"] = "Plus grands décors en premier (Énorme à Minuscule)"
L["SORT_QUANTITY_TIP"] = "Décors dont vous possédez le plus d’exemplaires en premier"
L["SORT_PLACED_TIP"] = "Décors dont vous avez placé le plus d’exemplaires dans votre maison en premier"
-- 12.2 only: hidden on earlier clients (addon:IsSortTypeSupported)
L["SORT_COLLECTED"] = "Obtention"
L["SORT_EXPANSION"] = "Extension"
L["SORT_BUDGET"] = "Budget"
L["SORT_COLLECTED_TIP"] = "Par date d’obtention du décor"
L["SORT_EXPANSION_TIP"] = "Par extension d’origine du décor"
L["SORT_BUDGET_TIP"] = "Par budget de placement utilisé"

--------------------------------------------------------------------------------
-- Result Count & Empty State
--------------------------------------------------------------------------------
L["RESULT_COUNT_ALL"] = "Objets : %d"
L["RESULT_COUNT_FILTERED"] = "Objets : %d sur %d"
L["RESULT_COUNT_TOOLTIP_UNIQUE"] = "Décors uniques collectés : %d / %d (%.1f%%)"
L["RESULT_COUNT_TOOLTIP_ROOMS"] = "Pièces débloquées : %d / %d"
L["RESULT_COUNT_TOOLTIP_OWNED"] = "Total des décors possédés : %d"
L["RESULT_COUNT_TOOLTIP_TOTAL"] = "Total des objets : %d (%d décors, %d pièces)"
L["EMPTY_STATE_MESSAGE"] = "Aucun objet ne correspond à vos filtres"
L["RESET_FILTERS"] = "Réinitialiser les filtres"

--------------------------------------------------------------------------------
-- Category Navigation
--------------------------------------------------------------------------------
L["CATEGORY_ALL"] = "Tous"
L["CATEGORY_BACK"] = "Retour"
L["CATEGORY_ALL_IN"] = "%s (tout)"

--------------------------------------------------------------------------------
-- Details Panel
--------------------------------------------------------------------------------
L["DETAILS_NO_SELECTION"] = "Sélectionnez un objet"
L["DETAILS_OWNED"] = "Possédé : %d"
L["DETAILS_PLACED"] = "Placé : %d"
L["DETAILS_NOT_OWNED"] = "Non possédé"
L["DETAILS_COLLECTED"] = "Obtenu" -- 12.2 only: hidden on earlier clients
L["DETAILS_SIZE"] = "Taille :"
L["DETAILS_PLACE"] = "Emplacement :"
L["DETAILS_ADDED_PATCH"] = "Ajouté au patch :"
L["DETAILS_DYEABLE"] = "Teignable"
L["DETAILS_NOT_DYEABLE"] = "Non teignable"
L["DETAILS_SOURCE_UNKNOWN"] = "Source inconnue"
L["DETAILS_SOURCE_CATEGORY"] = "Catégorie"
L["DETAILS_SOURCE_VENDOR"] = "Marchand"
L["DETAILS_SOURCE_ZONE"] = "Zone"
L["DETAILS_SOURCE_COST"] = "Coût"
L["VENDOR_GATE_REWARD_LINE"] = "Le haut fait %s vous donne le premier exemplaire. Vous pouvez ensuite en acheter d’autres auprès de ce marchand."
L["VENDOR_GATE_REQUIRED_LINE"] = "Accomplissez le haut fait %s pour acheter cet objet auprès de ce marchand."
L["VENDOR_GATE_CLICK_HINT"] = "Cliquez pour activer ou arrêter le suivi de ce haut fait. Maj-clic pour insérer un lien dans le chat."
L["VENDOR_ROW_GATE_REWARD"] = "Haut fait à accomplir — %s\nVous recevrez votre premier exemplaire en récompense."
L["VENDOR_ROW_GATE_REQUIRED"] = "Haut fait à accomplir — %s\nRequis pour l’achat."
L["SOURCE_PROMOTIONAL"] = "Promotionnel"
L["TOOLTIP_PROMO_DECOR"] = "Objet de décor promotionnel"
L["TILE_BADGE_PROMO"] = "PROMO"
L["UNKNOWN"] = "Inconnu"
L["LABEL_SEPARATOR"] = " : "

-- Size names
L["SIZE_TINY"] = "Minuscule"
L["SIZE_SMALL"] = "Petit"
L["SIZE_MEDIUM"] = "Moyen"
L["SIZE_LARGE"] = "Grand"
L["SIZE_HUGE"] = "Énorme"

-- Placement types
L["PLACEMENT_IN"] = "Int."
L["PLACEMENT_OUT"] = "Ext."

--------------------------------------------------------------------------------
-- Wishlist
--------------------------------------------------------------------------------
L["WISHLIST_ADD"] = "Ajouter à la liste de souhaits"
L["WISHLIST_REMOVE"] = "Retirer de la liste de souhaits"
L["WISHLIST_ADDED"] = "Ajouté à la liste de souhaits : %s"
L["WISHLIST_REMOVED"] = "Retiré de la liste de souhaits : %s"
L["WISHLIST_BUTTON"] = "SOUHAITS"
L["WISHLIST_BUTTON_TOOLTIP"] = "Voir votre liste de souhaits"
L["CODEX_BUTTON"] = "HOUSING CODEX"
L["CODEX_BUTTON_TOOLTIP"] = "Retour à l’interface principale"
L["WISHLIST_TITLE"] = "Liste de souhaits"
L["WISHLIST_EMPTY"] = "Votre liste de souhaits est vide"
L["WISHLIST_EMPTY_DESC"] = "Dans Décor ou Quêtes, cliquez sur l’étoile de l’aperçu pour ajouter un objet."
L["WISHLIST_SHIFT_CLICK"] = "Maj-clic pour retirer l’objet de la liste de souhaits"

--------------------------------------------------------------------------------
-- Actions
--------------------------------------------------------------------------------
L["ACTION_TRACK"] = "Suivre"
L["ACTION_UNTRACK"] = "Ne plus suivre"
L["ACTION_LINK"] = "Lien"
L["ACTION_TRACK_TOOLTIP"] = "Ajouter cet objet au suivi des objectifs"
L["ACTION_UNTRACK_TOOLTIP"] = "Arrêter de suivre cet objet"
L["ACTION_TRACK_DISABLED_TOOLTIP"] = "Cet objet ne peut pas être suivi"
L["ACTION_LINK_TOOLTIP"] = "Insérer le lien de l’objet dans le chat"
L["ACTION_LINK_TOOLTIP_RIGHTCLICK"] = "Clic droit : Copier l’URL Wowhead"
L["TRACKING_ERROR_MAX"] = "Impossible de suivre : nombre maximum d’objets suivis atteint"
L["TRACKING_ERROR_UNTRACKABLE"] = "Cet objet ne peut pas être suivi"
L["TRACKING_STARTED"] = "Suivi activé : %s"
L["TRACKING_STOPPED"] = "Suivi arrêté : %s"
L["TOOLTIP_SHIFT_CLICK_TRACK"] = "Maj-clic pour suivre"
L["TOOLTIP_SHIFT_CLICK_UNTRACK"] = "Maj-clic pour ne plus suivre"
L["TRACKING_ERROR_GENERIC"] = "Échec du suivi"
L["LINK_ERROR"] = "Impossible de créer le lien de l’objet"
L["LINK_INSERTED"] = "Lien inséré dans le chat"

--------------------------------------------------------------------------------
-- Preview
--------------------------------------------------------------------------------
L["PREVIEW_NO_MODEL"] = "Aucun modèle 3D disponible"
L["PREVIEW_NO_SELECTION"] = "Sélectionnez un objet pour le prévisualiser"
L["PREVIEW_ERROR"] = "Erreur de chargement du modèle"
L["PREVIEW_NOT_IN_CATALOG"] = "Pas encore dans le catalogue de décors"

--------------------------------------------------------------------------------
-- Settings (WoW Native Settings UI)
--------------------------------------------------------------------------------
L["OPTIONS_SECTION_DISPLAY"] = "Affichage"
L["OPTIONS_SECTION_MAP_NAV"]  = "Carte et navigation"
L["OPTIONS_SECTION_VENDOR"] = "Marchand"
L["OPTIONS_SHOW_COLLECTED"] = "Afficher les quantités sur les vignettes"
L["OPTIONS_SHOW_COLLECTED_TOOLTIP"] = "Afficher sur chaque vignette le nombre d’exemplaires que vous possédez et le nombre que vous avez placés"
L["OPTIONS_SHOW_MINIMAP"] = "Afficher le bouton de la minicarte"
L["OPTIONS_SHOW_MINIMAP_TOOLTIP"] = "Afficher le bouton Housing Codex sur la minicarte"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS"] = "Décors à durée limitée dans le chat"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS_TOOLTIP"] = "Affiche une ligne dans le chat à la connexion lorsqu’une fête ou une semaine des Marcheurs du temps est en cours et qu’il vous manque encore des décors. Chaque événement est annoncé une seule fois."
L["OPTIONS_VENDOR_INDICATORS"] = "Marquer les décors chez les marchands"
L["OPTIONS_VENDOR_INDICATORS_TOOLTIP"] = "Afficher l’icône Housing Codex sur les objets de décor chez les marchands"
L["OPTIONS_VENDOR_OWNED_CHECKMARK"] = "Afficher une coche pour les décors possédés"
L["OPTIONS_VENDOR_OWNED_CHECKMARK_TOOLTIP"] = "Chez les marchands, cocher en vert les décors que vous possédez déjà"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER"] = "Filtrer les vendeurs de métiers de Lune-d’argent"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER_TOOLTIP"] = "Afficher uniquement les vendeurs de métiers de Lune-d’argent pour les métiers appris par ce personnage"
L["OPTIONS_SECTION_CONTAINERS"] = "Sacs et banque"
L["OPTIONS_CONTAINER_INDICATORS"] = "Marquer les décors dans les sacs et la banque"
L["OPTIONS_CONTAINER_INDICATORS_TOOLTIP"] = "Afficher l’icône Housing Codex sur les objets de décor dans vos sacs et votre banque"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK"] = "Afficher une coche pour les décors possédés"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK_TOOLTIP"] = "Dans les sacs et à la banque, cocher en vert les décors que vous possédez déjà"
L["OPTIONS_VENDOR_MAP_PINS"] = "Afficher les marqueurs de marchands sur la carte"
L["OPTIONS_VENDOR_MAP_PINS_TOOLTIP"] = "Indiquer sur la carte du monde les marchands et la progression de votre collection chez chacun d’eux"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS"] = "Repère automatique pour les chasses au trésor"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS_TOOLTIP"] = "Placer un repère dès que vous acceptez une chasse au trésor liée aux décors dans un quartier"
L["OPTIONS_USE_TOMTOM"] = "Utiliser TomTom pour les repères"
L["OPTIONS_USE_TOMTOM_TOOLTIP"] = "Si TomTom est installé, utiliser ses repères à la place de ceux du jeu"
L["OPTIONS_USE_TOMTOM_NOT_INSTALLED"] = "Utiliser TomTom pour les repères (non installé)"
L["OPTIONS_AUTO_ROTATE_PREVIEW"] = "Rotation auto de l’aperçu 3D"
L["OPTIONS_AUTO_ROTATE_PREVIEW_TOOLTIP"] = "Faire tourner lentement le modèle 3D dans le panneau d’aperçu et la liste de souhaits"
L["OPTIONS_RESET_WINDOW"] = "Réinitialiser la fenêtre"
L["OPTIONS_RESET_WINDOW_TOOLTIP"] = "Réinitialiser la position et la taille de la fenêtre"
L["OPTIONS_SHOW_WELCOME"] = "Écran d’accueil"
L["OPTIONS_SHOW_WELCOME_TOOLTIP"] = "Afficher l’écran d’accueil"
L["OPTIONS_SEE_HIDDEN_ITEMS"] = "Voir les objets masqués"
L["OPTIONS_SEE_HIDDEN_ITEMS_TOOLTIP"] = "Afficher et restaurer les objets masqués dans les listes de Housing Codex"
L["OPTIONS_REPORT_ISSUE"] = "Signaler un problème"
L["OPTIONS_REPORT_ISSUE_TOOLTIP"] = "Copier le lien vers le suivi des problèmes de Housing Codex sur GitHub"
L["OPTIONS_COMMAND_HELP"] = "/hc help"
L["OPTIONS_COMMAND_HELP_TOOLTIP_TITLE"] = "Aide des commandes"
L["OPTIONS_COMMAND_HELP_TOOLTIP_DESC"] = "Affiche l’aide des commandes slash de Housing Codex dans la fenêtre de discussion. Utilisez-la pour retrouver les commandes de fenêtre ou de dépannage depuis les options."
L["SIZE_RESET"] = "Taille de la fenêtre réinitialisée."

L["OPTIONS_SECTION_KEYBIND"] = "Raccourci"
L["OPTIONS_SECTION_TROUBLESHOOTING"] = "Dépannage et débogage"
L["OPTIONS_DISABLE_CUSTOM_FONT"] = "Désactiver la police personnalisée"
L["OPTIONS_ENABLE_CUSTOM_FONT"] = "Activer la police personnalisée"
L["OPTIONS_DISABLE_CUSTOM_FONT_TOOLTIP"] = "Utilisez cette option si la police personnalisée provoque des caractères manquants ou des problèmes de lisibilité. Housing Codex est développé et testé avec sa police personnalisée intégrée ; les autres remplacements de police ne sont pas pris en charge."
L["OPTIONS_CUSTOM_FONT_CONFIRM"] = "%s ?\n\n%s"
L["OPTIONS_TOGGLE_KEYBIND"] = "Afficher/Masquer :"
L["OPTIONS_NOT_BOUND"] = "Non assigné"
L["OPTIONS_PRESS_KEY"] = "Appuyez sur une touche..."
L["OPTIONS_UNBIND_TOOLTIP"] = "Clic droit pour supprimer le raccourci"
L["OPTIONS_KEYBIND_HINT"] = "Cliquez pour définir le raccourci. Clic droit pour effacer. Échap pour annuler."
L["OPTIONS_KEYBIND_CONFLICT"] = "« %s » est déjà assigné à « %s ».\n\nVoulez-vous le réassigner à Housing Codex ?"
L["OPTIONS_KEYBIND_FAILED"] = "WoW a refusé la modification. Votre raccourci reste inchangé."
L["OPTIONS_KEYBIND_RESTORE_FAILED"] = "WoW a refusé la modification et votre ancien raccourci n'a pas pu être rétabli. Vérifiez vos raccourcis clavier."

--------------------------------------------------------------------------------
-- Slash Command Help
--------------------------------------------------------------------------------
L["HELP_TITLE"] = "Commandes Housing Codex :"
L["HELP_ALIASES"] = "Alias : /hcodex, /housingcodex"
L["HELP_TOGGLE"] = "/hc - Afficher/masquer la fenêtre"
L["HELP_SETTINGS"] = "/hc settings/options - Ouvrir les options"
L["HELP_RESET"] = "/hc reset - Réinitialiser la position"
L["HELP_RETRY"] = "/hc retry/reload - Réessayer de charger les données"
L["HELP_HELP"] = "/hc help/? - Afficher cette aide"
L["HELP_FONT"] = "/hc font - Activer/désactiver la police personnalisée de Housing Codex"
L["HELP_VERSION"] = "/hc version - Afficher la version de l’addon"
L["VERSION_FORMAT"] = "Version %s"

--------------------------------------------------------------------------------
-- Slash Commands
--------------------------------------------------------------------------------
L["SETTINGS_NOT_AVAILABLE"] = "Options pas encore disponibles"
L["RETRYING_DATA_LOAD"] = "Nouvelle tentative de chargement des données..."
L["EVENT_TRACE_LOG_CLEARED"] = "Journal des événements effacé"
L["DEBUG_MODE_STATUS"] = "Mode débogage : %s"
L["FONT_MODE_STATUS"] = "Police personnalisée : %s"
L["DEBUG_ON"] = "ACTIVÉ"
L["DEBUG_OFF"] = "DÉSACTIVÉ"
L["DATA_NOT_LOADED"] = "Données pas encore chargées"
L["INSPECT_FOUND"] = "Trouvé : %s (ID : %d)"
L["INSPECT_NOT_FOUND"] = "Aucun objet trouvé correspondant à : %s"
L["MAIN_WINDOW_NOT_AVAILABLE"] = "Fenêtre principale pas encore disponible"
L["POSITION_RESET"] = "Position de la fenêtre réinitialisée au centre"

--------------------------------------------------------------------------------
-- Errors
--------------------------------------------------------------------------------
L["ERROR_API_UNAVAILABLE"] = "API du logis indisponibles"
L["ERROR_LOAD_FAILED"] = "Échec du chargement des données après plusieurs tentatives. Utilisez /hc retry pour réessayer."
L["ERROR_LOAD_FAILED_SHORT"] = "Échec du chargement. Utilisez /hc retry"
L["ERROR_LOAD_FAILED_REASON"] = "Raison : %s"
L["LOAD_DIAGNOSTICS"] = "À inclure dans un rapport de bug : %s"
L["CATALOG_LOAD_NOTES"] = "Certaines entrées ont été ignorées lors du chargement du catalogue : %s"
L["LOAD_REASON_SERVICE_DISABLED"] = "Le système de logis est actuellement indisponible pour ce personnage"
L["LOAD_REASON_SEARCHER_UNAVAILABLE"] = "Impossible de lancer une recherche dans le catalogue"
L["LOAD_REASON_SEARCH_TIMEOUT"] = "Le catalogue de décors n’a pas répondu à temps"
L["LOAD_REASON_NO_ENTRIES"] = "Le catalogue de décors n’a renvoyé aucun objet"
L["LOAD_REASON_BUILD_ERROR"] = "Une erreur Lua a interrompu le chargement"

--------------------------------------------------------------------------------
-- LDB (LibDataBroker)
--------------------------------------------------------------------------------
L["LDB_TOOLTIP_LEFT"] = "|cffffffffClic gauche|r pour afficher/masquer la fenêtre"
L["LDB_TOOLTIP_RIGHT"] = "|cffffffffClic droit|r pour ouvrir les options"
L["LDB_TOOLTIP_ALT"] = "|cffffffffAlt-clic|r pour configurer l’affichage du broker"
L["LDB_POPUP_TITLE"] = "Affichage du broker"
L["LDB_TOOLTIP_DECOR_HEADER"] = "Statistiques de collection"
L["LDB_POPUP_UNIQUE"] = "Décors uniques"
L["LDB_POPUP_ROOMS"] = "Pièces débloquées"
L["LDB_POPUP_TOTAL_OWNED"] = "Total possédé (doublons inclus)"
L["LDB_POPUP_TOTAL_ITEMS"] = "Total des objets"
L["LDB_POPUP_PERCENT"] = "Collection %"
L["LDB_TOOLTIP_WISHLIST"] = "Liste de souhaits"
L["LDB_TOOLTIP_WISHLIST_COUNT"] = "%d"
L["LDB_TOOLTIP_SHIFT_RIGHT"] = "|cffffffffMaj-clic droit|r pour voir la progression de votre collection"

--------------------------------------------------------------------------------
-- Quests Tab
--------------------------------------------------------------------------------
L["QUESTS_SEARCH_PLACEHOLDER"] = "Quêtes, zones, récompenses..."
L["QUESTS_FILTER_ALL"] = "Toutes"
L["QUESTS_FILTER_INCOMPLETE"] = "Incomplètes"
L["QUESTS_FILTER_COMPLETE"] = "Complètes"
L["QUESTS_EMPTY_NO_SOURCES"] = "Aucune source de quête trouvée"
L["QUESTS_EMPTY_NO_SOURCES_DESC"] = "Les données de quête peuvent ne pas être exposées par l’API WoW"
L["QUESTS_SELECT_EXPANSION"] = "Sélectionnez une extension"
L["QUESTS_EMPTY_NO_RESULTS"] = "Aucune quête correspondante"
L["QUESTS_UNKNOWN_QUEST"] = "Quête #%d"
L["QUESTS_UNKNOWN_ZONE"] = "Zone inconnue"
L["QUESTS_UNKNOWN_EXPANSION"] = "Autre"

-- Quest tracking messages
L["QUESTS_TRACKING_FAILED"] = "Impossible de suivre cet objet"

-- Expansion names (official French names from Blizzard)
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
-- Note: Blizzard keeps expansion names in English for all locales (no French equivalents)

--------------------------------------------------------------------------------
-- Achievements Tab
--------------------------------------------------------------------------------
L["ACHIEVEMENTS_SEARCH_PLACEHOLDER"] = "Hauts faits, récompenses, catégories..."
L["ACHIEVEMENTS_FILTER_ALL"] = "Tous"
L["ACHIEVEMENTS_FILTER_INCOMPLETE"] = "Incomplets"
L["ACHIEVEMENTS_FILTER_COMPLETE"] = "Complétés"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES"] = "Aucune source de haut fait trouvée"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES_DESC"] = "Les données de hauts faits peuvent ne pas être disponibles"
L["ACHIEVEMENTS_SELECT_CATEGORY"] = "Sélectionnez une catégorie"
L["ACHIEVEMENTS_EMPTY_NO_RESULTS"] = "Aucun haut fait correspondant"
L["ACHIEVEMENTS_UNKNOWN"] = "Haut fait #%d"

-- Achievement tracking messages
L["ACHIEVEMENTS_TRACKING_STARTED_ACHIEVEMENT"] = "Suivi du haut fait activé"
L["ACHIEVEMENTS_TRACKING_STOPPED"] = "Suivi du haut fait arrêté"
L["ACHIEVEMENTS_TRACKING_MAX_REACHED"] = "Vous ne pouvez suivre que 10 hauts faits à la fois."
L["ACHIEVEMENTS_TRACKING_ALREADY"] = "Ce haut fait est déjà suivi"
L["ACHIEVEMENTS_TRACKING_FAILED"] = "Impossible de suivre ce haut fait"

--------------------------------------------------------------------------------
-- Context Menu
--------------------------------------------------------------------------------
L["CONTEXT_MENU_LINK_TO_CHAT"] = "Lier dans le chat"
L["CONTEXT_MENU_COPY_WOWHEAD"] = "Copier le lien Wowhead"
L["URL_POPUP_HINT"] = "Ctrl+C pour copier, Échap ou Entrée pour fermer"
L["CONTEXT_MENU_HIDE_ITEM"] = "Masquer cet objet"
L["CONTEXT_MENU_UNHIDE_ITEM"] = "Réafficher cet objet"
L["HIDDEN_ITEMS_TITLE"] = "Objets masqués"
L["HIDDEN_ITEMS_EMPTY"] = "Aucun objet masqué"
L["HIDDEN_ITEMS_EMPTY_DESC"] = "Dans Housing Codex, faites un clic droit sur un objet et choisissez « Masquer cet objet »."
L["HIDDEN_ITEMS_UNHIDE"] = "Réafficher"
L["HIDDEN_ITEMS_CLEAR_ALL"] = "Réafficher tous les objets masqués"
L["HIDDEN_ITEMS_CLEAR_ALL_TOOLTIP"] = "Réafficher tous les objets masqués dans les listes de Housing Codex."
L["HIDDEN_ITEMS_CLEAR_ALL_CONFIRM"] = "Réafficher tous les objets masqués (%d) ?"
L["HIDDEN_ITEMS_HIDE_CONFIRM"] = "Masquer « %s » ?"
L["HIDDEN_ITEMS_COUNT"] = "Masqués : %d"

--------------------------------------------------------------------------------
-- Vendors Tab
--------------------------------------------------------------------------------
L["VENDORS_SEARCH_PLACEHOLDER"] = "Marchands, zones, monnaies, objets..."
L["VENDORS_FILTER_ALL"] = "Tous"
L["VENDORS_FILTER_INCOMPLETE"] = "Incomplets"
L["VENDORS_FILTER_COMPLETE"] = "Complétés"
L["VENDORS_FILTER_CURRENCY"] = "Monnaie"
L["VENDORS_FILTER_ALL_CURRENCIES"] = "Toutes les monnaies"
L["VENDORS_FILTER_NO_CURRENCIES"] = "Aucune monnaie trouvée"
L["VENDORS_FILTER_TIMEWALKING"] = "Marcheurs du temps"
L["VENDORS_FILTER_ALL_VENDORS"] = "Tous les marchands"
L["VENDORS_FILTER_ALL_TIMEWALKING"] = "Tous les marchands des Marcheurs du temps"
L["VENDORS_CURRENT_ZONE"] = "Zone actuelle"
L["VENDORS_EMPTY_NO_SOURCES"] = "Aucun marchand de décors trouvé"
L["VENDORS_EMPTY_NO_SOURCES_DESC"] = "Les données de marchands peuvent ne pas être disponibles"
L["VENDORS_SELECT_EXPANSION"] = "Sélectionnez une extension"
L["VENDORS_EMPTY_NO_RESULTS"] = "Aucun marchand ne correspond à vos filtres"
L["VENDORS_UNKNOWN_EXPANSION"] = "Autre"
L["VENDORS_UNKNOWN_ZONE"] = "Zone inconnue"

-- Vendor waypoint messages
L["VENDOR_SET_WAYPOINT"] = "Placer un repère"
L["VENDOR_NO_LOCATION"] = "Emplacement inconnu"
L["VENDOR_WAYPOINT_SET"] = "Repère placé pour %s"
L["VENDOR_MAP_RESTRICTED"] = "Impossible de placer un repère sur cette carte"

-- Vendor fallback names
L["VENDOR_UNKNOWN"] = "Marchand inconnu"
L["VENDOR_FALLBACK_NAME"] = "marchand"

-- Vendor world map pins
L["VENDOR_PIN_COLLECTED"] = "Collectés : %d/%d"
L["VENDOR_PIN_PROMO"] = "Promo : %d/%d"
L["VENDOR_PIN_UNCOLLECTED_HEADER"] = "Décors non collectés :"
L["VENDOR_PIN_ITEM_PROMO"] = "promo"
L["VENDOR_PIN_ITEM_LOCKED"] = "verrouillé"
L["VENDOR_PIN_ITEM_ACHIEVEMENT_REWARD"] = "récompense de haut fait"
L["VENDOR_PIN_MORE"] = "Autres décors : %d"
L["VENDOR_PIN_CLICK_WAYPOINT"] = "Cliquez pour placer un repère"
L["VENDOR_PIN_FACTION_ALLIANCE"] = "Alliance uniquement"
L["VENDOR_PIN_FACTION_HORDE"] = "Horde uniquement"
L["VENDOR_PIN_VENDOR_COUNT"] = "Marchands : %d"
L["VENDOR_PIN_VENDOR_LIST_HEADER"] = "Liste des marchands :"
L["VENDOR_PIN_VENDOR_ENTRY"] = "%s (%d/%d)"
L["VENDOR_PIN_VENDOR_ENTRY_PROMO_ONLY"] = "%s (promo : %d/%d)"
L["VENDOR_PIN_VENDORS_MORE"] = "Autres marchands : %d"

-- Vendor tracking messages
L["VENDORS_TRACKING_STARTED"] = "Repère placé pour %s (%s)"
L["VENDORS_TRACKING_STOPPED"] = "Repère retiré pour %s (%s)"
L["VENDORS_ACTION_TRACK"] = "Repère"
L["VENDORS_ACTION_UNTRACK"] = "Retirer le repère"
L["VENDORS_ACTION_TRACK_TOOLTIP"] = "Placer un repère à l’emplacement de ce marchand"
L["VENDORS_ACTION_UNTRACK_TOOLTIP"] = "Retirer le repère du marchand"
L["VENDORS_ACTION_TRACK_DISABLED_TOOLTIP"] = "Ce marchand n’a pas d’emplacement valide"
L["VENDORS_CHOOSE_WAYPOINT_TOOLTIP"] = "Choisissez le marchand à rejoindre"
L["VENDORS_BOTH_FACTIONS"] = "Vendu à la fois en zone de l’Alliance et de la Horde."
L["VENDORS_TRACK_MAY_MISLEAD"] = "« Suivre » peut mener au mauvais endroit."

-- Vendor cost display
L["CURRENCY_BOUND_SILVER"] = "Argent entrelacé"
L["CURRENCY_GOLD"] = "or"
L["CURRENCY_GOLD_FORMAT"] = "%s |4pièce d’or:pièces d’or;"
L["CURRENCY_ITEM_PENDING_FORMAT"] = "Objet %d (chargement...)"
-- Vendor decor fallback
L["VENDOR_CAT_ACCENTS"] = "Éléments décoratifs"
L["VENDOR_CAT_FUNCTIONAL"] = "Fonctionnel"
L["VENDOR_CAT_FURNISHINGS"] = "Mobilier"
L["VENDOR_CAT_LIGHTING"] = "Éclairage"
L["VENDOR_CAT_MISCELLANEOUS"] = "Divers"
L["VENDOR_CAT_NATURE"] = "Plantes"
L["VENDOR_CAT_STRUCTURAL"] = "Structures"
L["VENDOR_CAT_UNCATEGORIZED"] = "Non classé"

-- Vendor zone annotations
L["VENDOR_CLASS_HALL_SUFFIX"] = "domaine de classe : %s"
L["VENDOR_HOUSING_ZONE_SUFFIX"] = "quartier : %s"
L["VENDOR_CLASS_ONLY_SUFFIX"] = "%s uniquement"

-- Vendor tooltip overlay
L["OPTIONS_VENDOR_TOOLTIPS"] = "Afficher les décors dans les infobulles des marchands"
L["OPTIONS_VENDOR_TOOLTIPS_TOOLTIP"] = "Afficher la progression de votre collection au survol d’un marchand de décors"

--------------------------------------------------------------------------------
-- Drops Tab
--------------------------------------------------------------------------------
L["DROPS_SEARCH_PLACEHOLDER"] = "Rechercher des sources ou objets..."
L["DROPS_FILTER_ALL"] = "Tous"
L["DROPS_FILTER_INCOMPLETE"] = "Incomplets"
L["DROPS_FILTER_COMPLETE"] = "Complétés"
L["DROPS_EMPTY_NO_SOURCES"] = "Aucune source de butin trouvée"
L["DROPS_EMPTY_NO_SOURCES_DESC"] = "Les données de butin peuvent ne pas être disponibles"
L["DROPS_SELECT_CATEGORY"] = "Sélectionnez une catégorie"
L["DROPS_EMPTY_NO_RESULTS"] = "Aucune source de butin ne correspond à vos filtres actuels"

-- Drop source category labels
L["DROPS_CATEGORY_DROP"] = "Butins"
L["DROPS_CATEGORY_ENCOUNTER"] = "Boss"
L["DROPS_CATEGORY_TREASURE"] = "Trésors"
L["DROPS_CATEGORY_ENDEAVOR"] = "Initiatives"
L["DROPS_CATEGORY_SHOP"] = "Boutique"
L["DROPS_CATEGORY_TALEBOUND"] = "Entrelacs de l’histoire"

-- Drop source display
L["DROPS_DECOR_ID"] = "Décor #%d"

--------------------------------------------------------------------------------
-- Professions Tab
--------------------------------------------------------------------------------
L["PROFESSIONS_SEARCH_PLACEHOLDER"] = "Rechercher des métiers ou objets..."
L["PROFESSIONS_FILTER_ALL"] = "Tous"
L["PROFESSIONS_FILTER_INCOMPLETE"] = "Incomplets"
L["PROFESSIONS_FILTER_COMPLETE"] = "Complétés"
L["PROFESSIONS_EMPTY_NO_SOURCES"] = "Aucune source d’artisanat"
L["PROFESSIONS_EMPTY_NO_SOURCES_DESC"] = "Les données d’artisanat ne sont pas encore disponibles."
L["PROFESSIONS_SELECT_PROFESSION"] = "Sélectionnez un métier"
L["PROFESSIONS_EMPTY_NO_RESULTS"] = "Aucun résultat"
L["PROFESSIONS_RECIPE_SOURCE"] = "Source de la recette : %s"

--------------------------------------------------------------------------------
-- Treasure Hunt Waypoints
--------------------------------------------------------------------------------
L["TREASURE_HUNT_WAYPOINT_TITLE"] = "Trésor de décor"
L["TREASURE_HUNT_WAYPOINT_SET"] = "Trésor marqué à"

--------------------------------------------------------------------------------
-- Progress Tab
--------------------------------------------------------------------------------
L["TAB_PROGRESS"] = "PROGRESSION"
L["TAB_PROGRESS_DESC"] = "Aperçu de la progression de votre collection"
L["PROGRESS_COLLECTED"] = "Collectés"
L["PROGRESS_TOTAL"] = "Total"
L["PROGRESS_REMAINING"] = "Restants"
L["PROGRESS_BY_SOURCE"] = "Par source"
L["PROGRESS_VENDOR_EXPANSIONS"] = "Marchands par extension"
L["PROGRESS_QUEST_EXPANSIONS"] = "Quêtes par extension"
L["PROGRESS_RENOWN_EXPANSIONS"] = "Renom par extension"
L["PROGRESS_PVP_CATEGORIES"] = "Catégories JcJ"
L["PROGRESS_PROFESSIONS"] = "Métiers"
L["PROGRESS_ALMOST_THERE"] = "Les plus avancés"
L["PROGRESS_OVERVIEW"] = "APERÇU DE LA PROGRESSION"
L["PROGRESS_ALL_DECOR_COLLECTED"] = "Décors visibles collectés"
L["PROGRESS_SOURCE_ALL"] = "Tous les décors"
L["PROGRESS_SOURCE_VENDORS"] = "Marchands"
L["PROGRESS_SOURCE_QUESTS"] = "Quêtes"
L["PROGRESS_SOURCE_ACHIEVEMENTS"] = "Hauts faits"
L["PROGRESS_SOURCE_PROFESSIONS"] = "Métiers"
L["PROGRESS_SOURCE_PVP"] = "JcJ"
L["PROGRESS_SOURCE_DROPS"] = "Butins"
L["PROGRESS_SOURCE_RENOWN"] = "Renom"
L["PROGRESS_SOURCE_PROMOTIONAL"] = "Promotionnel"
L["PROGRESS_LOADING"] = "Chargement des données de progression..."

L["WISHLIST_SEARCH_PLACEHOLDER"] = "Rechercher dans la liste..."
L["WISHLIST_NO_SEARCH_RESULTS"] = "Aucun objet de la liste ne correspond"
L["WISHLIST_NO_SEARCH_RESULTS_DESC"] = "Essayez un autre nom ou effacez la recherche."
L["WISHLIST_GROUP_BY_SOURCE"] = "Grouper par source"
L["WISHLIST_GROUP_OTHER"] = "Autre"
L["WISHLIST_GROUP_HEADER_COUNT"] = "%d au total, %d collectés"
L["PROGRESS_STAT_WISHLIST"] = "Liste de souhaits"
L["PROGRESS_STAT_HIDDEN"] = "Masqués"
L["PROGRESS_BUDGET_HEADER"] = "BUDGET PAR PARCELLE"
L["PROGRESS_BUDGET_PLOT"] = "Parcelle"
L["PROGRESS_BUDGET_LAST_UPDATED"] = "Dernière mise à jour : %s"
L["PROGRESS_BUDGET_OUTDOOR"] = "Extérieur"
L["PROGRESS_BUDGET_EMPTY_HINT"] = "Sur cette parcelle, ouvrez l’éditeur de maison à l’extérieur et à l’intérieur pour enregistrer les deux budgets."
L["PROGRESS_BUDGET_REFRESH_BOTH_HINT"] = "Ouvrez l’éditeur de maison à l’extérieur et à l’intérieur pour vérifier à nouveau les deux budgets."
L["PROGRESS_BUDGET_REFRESH_OUTDOOR_HINT"] = "Sur cette parcelle, ouvrez l’éditeur de maison à l’extérieur pour vérifier à nouveau le budget extérieur."
L["PROGRESS_BUDGET_REFRESH_INTERIOR_HINT"] = "Ouvrez l’éditeur de maison à l’intérieur de cette maison pour vérifier à nouveau le budget intérieur."
L["PROGRESS_BUDGET_INDOOR"] = "Intérieur"
L["PROGRESS_BUDGET_LEVEL"] = "Niveau %d"
L["PROGRESS_BUDGET_LEVEL_UNKNOWN"] = "Niveau --"
L["PROGRESS_BUDGET_TIME_AGO"] = "il y a %s"
L["PROGRESS_TIME_MINUTE"] = "%d minute"
L["PROGRESS_TIME_MINUTES"] = "%d minutes"
L["PROGRESS_TIME_HOUR"] = "%d heure"
L["PROGRESS_TIME_HOURS"] = "%d heures"
L["PROGRESS_TIME_DAY"] = "%d jour"
L["PROGRESS_TIME_DAYS"] = "%d jours"
L["PROGRESS_HISTORY_HEADER"] = "DÉCORS SUR %d JOURS"
L["PROGRESS_HISTORY_SUMMARY"] = "+%d ces %d derniers jours"
L["PROGRESS_HISTORY_TOOLTIP_TODAY"] = "Aujourd’hui"
L["PROGRESS_HISTORY_TOOLTIP_DAY_AGO"] = "Il y a %d jour"
L["PROGRESS_HISTORY_TOOLTIP_DAYS_AGO"] = "Il y a %d jours"
L["PROGRESS_HISTORY_TOOLTIP_GAIN"] = "Décors collectés : +%d"
L["PROGRESS_HISTORY_TOOLTIP_EMPTY"] = "Aucun nouveau décor enregistré"
L["PROGRESS_HISTORY_TOOLTIP_START"] = "Total en début de journée : %s"
L["PROGRESS_HISTORY_TOOLTIP_TOTAL"] = "Total enregistré : %s"
L["PROGRESS_HISTORY_TOOLTIP_NO_SNAPSHOT"] = "Aucun total enregistré pour cette journée"
L["PROGRESS_HISTORY_TOOLTIP_HINT"] = "Se met à jour quand votre total de décors collectés change."
L["PROGRESS_ACHIEVEMENT_CATEGORIES"] = "Catégories de hauts faits"
L["PROGRESS_DROP_CATEGORIES"] = "Catégories de butin"
L["LIMITED_EVENTS_HEADER"] = "Décors à durée limitée"
L["LIMITED_EVENT_ENDS_TODAY"] = "se termine aujourd’hui"
L["LIMITED_EVENT_ENDS_TOMORROW"] = "se termine demain"
L["LIMITED_EVENT_ENDS_DAYS"] = "se termine dans %d jours"
L["LIMITED_EVENT_TIMEWALKING"] = "Marcheurs du temps : %s"
L["LIMITED_EVENT_CHAT"] = "%s %s. Pièces manquantes : %d sur %d."
L["LIMITED_EVENT_CLICK_OPEN"] = "Clic gauche pour voir où l’obtenir"
L["LIMITED_EVENT_CLICK_MENU"] = "Clic droit pour plus d’options"
--------------------------------------------------------------------------------
-- Zone Overlay (World Map)
--------------------------------------------------------------------------------
L["ZONE_OVERLAY_VENDORS"] = "Marchands"
L["ZONE_OVERLAY_QUESTS"] = "Quêtes"
L["ZONE_OVERLAY_TREASURE"] = "Chasses au trésor"
L["ZONE_OVERLAY_COUNT"] = "Décors de la zone : %d"
L["ZONE_OVERLAY_BUTTON_TOOLTIP"] = "Housing Codex"
L["ZONE_OVERLAY_SHOW"] = "Afficher le panneau de zone"
L["ZONE_OVERLAY_PINS"] = "Afficher les marqueurs de marchands"
L["ZONE_OVERLAY_POSITION"] = "Position du panneau"
L["ZONE_OVERLAY_POS_TOPLEFT"] = "En haut à gauche"
L["ZONE_OVERLAY_POS_BOTTOMRIGHT"] = "En bas à droite"
L["ZONE_OVERLAY_TRANSPARENCY"] = "Opacité du fond"
L["ZONE_OVERLAY_INCLUDE_COLLECTED_VENDORS"] = "Inclure les décors de marchands déjà débloqués"
L["ZONE_OVERLAY_SOURCE_VENDOR"] = "(Marchand)"
L["ZONE_OVERLAY_SOURCE_VENDOR_CITY"] = "(Marchand à |cFFFF8C00%s|r)"
L["ZONE_OVERLAY_CLICK_WAYPOINT"] = "Clic gauche pour placer un repère"
L["ZONE_OVERLAY_CLICK_OPEN_HC"] = "Clic droit pour ouvrir dans Housing Codex"
L["ZONE_OVERLAY_PREVIEW_SIZE"] = "Taille de l’aperçu"
L["ZONE_OVERLAY_SECTION_HEADER"] = "Panneau de zone"
L["ZONE_OVERLAY_COLLAPSED_TOOLTIP"] = "Cliquez pour voir les décors de cette zone"
L["VENDOR_PINS_SECTION_HEADER"] = "Marqueurs de marchands"
L["VENDOR_PINS_TRANSPARENCY"] = "Opacité des marqueurs"
L["VENDOR_PINS_SCALE"] = "Taille des marqueurs"
L["VENDOR_PINS_SHOW_COMPLETED"] = "Afficher les marchands entièrement collectés"
L["VENDOR_PINS_HIDE_OFF_WEEK_TIMEWALKING"] = "Masquer les marchands des Marcheurs du temps hors de leur semaine"
L["VENDOR_PINS_SHOW_OTHER_FACTION"] = "Afficher les marchands de l’autre faction"
L["VENDOR_PIN_OTHER_FACTION_ALLIANCE"] = "Alliance uniquement : utilisez un personnage de l’Alliance"
L["VENDOR_PIN_OTHER_FACTION_HORDE"] = "Horde uniquement : utilisez un personnage de la Horde"
L["VENDOR_TIMEWALKING_WEEK_ONLY"] = "Semaine des Marcheurs du temps uniquement"
-- VENDOR_PINS_LAYER removed: custom frame levels tainted WorldMapFrame (WoWUIBugs #811)
L["OPTIONS_ZONE_OVERLAY"] = "Afficher le panneau de zone sur la carte du monde"
L["OPTIONS_ZONE_OVERLAY_TOOLTIP"] = "Afficher sur la carte du monde les décors disponibles dans la zone actuelle"

--------------------------------------------------------------------------------
-- What's New Popup
--------------------------------------------------------------------------------
L["WHATSNEW_TITLE"] = "Nouveautés de Housing Codex"
L["WHATSNEW_DONT_SHOW"] = "Ne plus afficher pour la v%s"
L["WHATSNEW_EXPLORE"] = "Explorer Housing Codex"

--------------------------------------------------------------------------------
-- Welcome Popup
--------------------------------------------------------------------------------
L["WELCOME_TITLE"] = "Bienvenue dans Housing Codex"
L["WELCOME_SUBTITLE"] = "Votre guide pour découvrir de nouveaux décors et aménager votre logis"
L["WELCOME_START"] = "Commencer l’exploration"
L["WELCOME_QUICK_SETUP"] = "Bon à savoir"
L["WELCOME_OPEN_INSTRUCTION"] = "Vous pouvez ouvrir l’addon à tout moment avec %s ou définir votre propre raccourci dans %s."
L["WELCOME_KEYBIND_LABEL"] = "Options"

--------------------------------------------------------------------------------
-- What's New: v1.5.0 feature highlights
--------------------------------------------------------------------------------
L["WHATSNEW_V150_F1_TITLE"] = "Tableau de bord de collection"
L["WHATSNEW_V150_F1_DESC"] = "Consultez votre progression de collection en un coup d’œil -- statistiques globales, par type de source, et catégories les plus avancées."
L["WHATSNEW_V150_F2_TITLE"] = "Suivi des métiers"
L["WHATSNEW_V150_F2_DESC"] = "Suivez la progression d’artisanat pour chaque métier avec des barres de progression dédiées."
L["WHATSNEW_V150_F3_TITLE"] = "Navigation intelligente"
L["WHATSNEW_V150_F3_DESC"] = "Cliquez sur une ligne de progression pour accéder directement à l’onglet source correspondant."
L["WHATSNEW_V150_F4_TITLE"] = "Liens cliquables de liste de souhaits"
L["WHATSNEW_V150_F4_DESC"] = "Partagez les objets de votre liste de souhaits dans le chat sous forme de liens cliquables permettant aux autres d’en afficher un aperçu."

--------------------------------------------------------------------------------
-- Welcome feature highlights
--------------------------------------------------------------------------------
L["WELCOME_F1_TITLE"] = "Aperçu 3D interactif"
L["WELCOME_F1_DESC"] = "Prévisualisez n’importe quel décor en 3D : rotation, zoom, et redimensionnement."
L["WELCOME_F2_TITLE"] = "Catalogue et grille de décors"
L["WELCOME_F2_DESC"] = "Parcourez le catalogue complet dans une grille personnalisable avec recherche rapide et filtres."
L["WELCOME_F3_TITLE"] = "Sources et découverte"
L["WELCOME_F3_DESC"] = "Découvrez où obtenir les décors manquants : quêtes, hauts faits, marchands, butins, métiers, renom et JcJ."
L["WELCOME_F4_TITLE"] = "Marquage des décors"
L["WELCOME_F4_DESC"] = "L’icône Housing Codex signale les décors chez les marchands, dans vos sacs et à la banque."
L["WELCOME_F5_TITLE"] = "Intégration de la carte"
L["WELCOME_F5_DESC"] = "Les marqueurs indiquent les marchands de décors. Le panneau de zone liste les décors manquants."
L["WELCOME_F6_TITLE"] = "Suivi de la collection"
L["WELCOME_F6_DESC"] = "L’onglet Progression présente votre collection par source et par extension."

--------------------------------------------------------------------------------
-- Endeavors Panel
--------------------------------------------------------------------------------
L["ENDEAVORS_TITLE"] = "Initiatives"
L["ENDEAVORS_BAR_ABBREV"] = "I"
L["ENDEAVORS_OPTIONS"] = "Options des initiatives"
L["ENDEAVORS_OPTIONS_TOOLTIP"] = "Configurer le panneau des initiatives"
L["ENDEAVORS_MAX_LEVEL"] = "MAX"
L["ENDEAVORS_PROGRESS_FORMAT"] = "Progression : %d / %d"
L["ENDEAVORS_YOUR_CONTRIBUTION"] = "Votre contribution : %d"
L["ENDEAVORS_MILESTONES"] = "Jalons"
L["ENDEAVORS_OPT_SECTION_GENERAL"]  = "Général"
L["ENDEAVORS_OPT_SECTION_HOUSE_XP"] = "Expérience de logis"
L["ENDEAVORS_OPT_SECTION_ENDEAVOR"] = "Progression de l’initiative"
L["ENDEAVORS_OPT_SECTION_SIZE"]     = "Taille du panneau"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP"] = "Afficher la barre d’expérience"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP_TIP"] = "Afficher le niveau de la maison et sa barre d’expérience"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR"] = "Afficher la barre de progression"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TIP"] = "Afficher la barre de progression de l’initiative du quartier"
L["ENDEAVORS_OPT_SHOW_XP_TEXT"] = "Afficher les valeurs"
L["ENDEAVORS_OPT_SHOW_XP_TEXT_TIP"] = "Afficher les valeurs sur la barre d’expérience de logis"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT"] = "Afficher les valeurs"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT_TIP"] = "Afficher les valeurs numériques sur la barre de progression de l’initiative"
L["ENDEAVORS_OPT_SHOW_XP_PCT"] = "Afficher le pourcentage"
L["ENDEAVORS_OPT_SHOW_XP_PCT_TIP"] = "Afficher le pourcentage sur la barre d’expérience de logis"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT"] = "Afficher le pourcentage"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT_TIP"] = "Afficher le pourcentage sur la barre de progression de l’initiative"
L["ENDEAVORS_XP_TOOLTIP_TITLE"] = "Progression de la maison"
L["ENDEAVORS_XP_TOOLTIP_LEVEL"] = "Niveau de la maison : %d"
L["ENDEAVORS_XP_TOOLTIP_LEVEL_MAX"] = "Niveau de la maison : %d (max.)"
L["ENDEAVORS_XP_TOOLTIP_PROGRESS"] = "Expérience : %s / %s (%d%%)"
L["ENDEAVORS_XP_TOOLTIP_AVAILABLE"] = "Disponible : %s"
L["ENDEAVORS_XP_TOOLTIP_CLICK"] = "Cliquez pour ouvrir le tableau de bord des logis"
L["ENDEAVORS_NOT_YOUR_NEIGHBORHOOD"] = "Pas votre quartier"
L["ENDEAVORS_VISITING"] = "En visite"
L["ENDEAVORS_TOOLTIP_CLICK"] = "Cliquez pour ouvrir les initiatives"
L["ENDEAVORS_PCT_DONE"] = "TERMINÉ"
L["OPTIONS_SECTION_ENDEAVORS"] = "Initiatives"
L["OPTIONS_ENDEAVORS_ENABLED"] = "Activer le panneau des initiatives"
L["OPTIONS_ENDEAVORS_ENABLED_TOOLTIP"] = "Afficher le panneau si vous avez une maison dans le quartier ou si une initiative y est en cours."
L["ENDEAVORS_OPT_ENABLED"] = "Activer le panneau des initiatives"
L["ENDEAVORS_OPT_ENABLED_TIP"] = "Afficher le panneau si vous avez une maison dans le quartier ou si une initiative y est en cours."
L["ENDEAVORS_COMPLETED_TIMES"] = "Accomplie %d |4fois:fois;"
L["ENDEAVORS_TIME_DAYS_LEFT"] = "%d |4jour restant:jours restants;"
L["ENDEAVORS_TIME_HOURS_LEFT"] = "%d |4heure restante:heures restantes;"
L["ENDEAVORS_COUPONS_EARNED"] = "%s : %d/%d"
L["ENDEAVORS_OPT_SCALE_TIP"] = "Modifier la taille du panneau des initiatives"
L["ENDEAVORS_OPT_SCALE_SMALL"] = "Petit"
L["ENDEAVORS_OPT_SCALE_NORMAL"] = "Normal"
L["ENDEAVORS_OPT_SCALE_BIG"] = "Grand"
L["ENDEAVORS_MILESTONE_COMPLETED"] = "terminé"
L["ENDEAVORS_MILESTONE_INCOMPLETE"] = "[-]"

--------------------------------------------------------------------------------
-- PvP Tab
--------------------------------------------------------------------------------
L["TAB_PVP"] = "JCJ"
L["TAB_PVP_DESC"] = "Décors obtenus en JcJ"
L["PVP_SEARCH_PLACEHOLDER"] = "Rechercher des sources JcJ ou objets..."
L["PVP_FILTER_ALL"] = "Tous"
L["PVP_FILTER_INCOMPLETE"] = "Incomplets"
L["PVP_FILTER_COMPLETE"] = "Complétés"
L["PVP_CATEGORY_ACHIEVEMENTS"] = "Hauts faits"
L["PVP_CATEGORY_VENDORS"] = "Marchands"
L["PVP_CATEGORY_DROPS"] = "Butins"
L["PVP_EMPTY_NO_SOURCES"] = "Aucune source JcJ trouvée"
L["PVP_EMPTY_NO_SOURCES_DESC"] = "Les données JcJ peuvent ne pas être disponibles"
L["PVP_SELECT_CATEGORY"] = "Sélectionnez une catégorie"
L["PVP_EMPTY_NO_RESULTS"] = "Aucune source JcJ ne correspond à vos filtres actuels"
L["SETTINGS_CATEGORY_NAME"] = "Housing |cffFB7104Codex|r"

--------------------------------------------------------------------------------
-- Renown Tab
--------------------------------------------------------------------------------
L["TAB_RENOWN"] = "RENOM"
L["TAB_RENOWN_DESC"] = "Décors nécessitant un niveau de réputation"
L["RENOWN_SEARCH_PLACEHOLDER"] = "Factions, marchands, zones, objets..."
L["RENOWN_FILTER_ALL"] = "Tous"
L["RENOWN_FILTER_INCOMPLETE"] = "Incomplets"
L["RENOWN_FILTER_COMPLETE"] = "Complétés"
L["RENOWN_SELECT_EXPANSION"] = "Sélectionnez une extension"
L["RENOWN_EMPTY_NO_RESULTS"] = "Aucune faction ne correspond à vos filtres"
L["RENOWN_EMPTY_NO_DATA"] = "Les données de réputation sont en cours de chargement..."
L["RENOWN_LOCKED"] = "Pas encore débloqué"
L["RENOWN_REQUIRED"] = "Nécessite %s"
L["RENOWN_REP_MET"] = "Réputation requise atteinte"
L["RENOWN_CURRENTLY_AT"] = "actuellement : "
L["RENOWN_NEEDS_ALLIANCE"] = "Nécessite un personnage de l’Alliance"
L["RENOWN_NEEDS_HORDE"] = "Nécessite un personnage de la Horde"
L["RENOWN_WAYPOINT_VENDOR"] = "%s (%s)"
L["RENOWN_PROGRESS_FORMAT"] = "%d/%d"
L["RENOWN_RANK_FORMAT"] = "Rang %d"
L["RENOWN_STANDING_ALLY"] = "Acolyte"
L["RENOWN_STANDING_FRIEND"] = "Amitié"
L["RENOWN_STANDING_GOOD_FRIEND"] = "Bon ami"
L["RENOWN_FACTION_UNKNOWN_FORMAT"] = "Faction n°%d"

--------------------------------------------------------------------------------
-- Game Entity Names (drop sources, encounter names, treasure locations)
--------------------------------------------------------------------------------
local SN = addon.sourceNameLocale

-- Drops
SN["Home: Grift the Griftah"] = "Maison : arnaquer Griftah"
SN["Knock-off Amani"] = "Imitations amani"
SN["Arcanostorage Sphere"] = "Sphère de stockage arcanique"
SN["BlizzCon 2026 Twitch / YouTube reward (4 hours; claim to unlock extra copies)"] = "Récompense de visionnage Twitch / YouTube de la BlizzCon 2026 (4 heures ; à récupérer pour débloquer des exemplaires supplémentaires)"
SN["BlizzCon 2026 in-game goodies"] = "Bonus en jeu de la BlizzCon 2026"
SN["Brewfest (seasonal event)"] = "Fête des Brasseurs (événement saisonnier)"
SN["Hallow's End (seasonal event)"] = "Sanssaint (événement saisonnier)"
SN["Feast of Winter Veil (seasonal event)"] = "Voile d’hiver (événement saisonnier)"
SN["Click Greatfeather Pepe on the cart (Ironforge or Orgrimmar)"] = "Pépé Plume-Prodigieuse (Voile d’hiver)\nCliquez sur Pépé sur le chariot à Forgefer ou à Orgrimmar."
SN["Hallow's End vendors"] = "Marchands de la Sanssaint"
SN["Darkshore Rares"] = "Rares de Sombrivage"
SN["Delve Treasure Chests"] = "Coffres au trésor des gouffres"
SN["D&D: World of Warcraft bonus"] = "Bonus de D&D: World of Warcraft"
SN["Delves"] = "Gouffres"
SN["Diablo 2 expansion bonus"] = "Bonus d’extension Diablo 2"
SN["Diablo 4 pre-order"] = "Précommande de Diablo 4"
SN["Fanta x Warcraft collab"] = "Collaboration Fanta et Warcraft"
SN["Grimtide Decor Pack"] = "Pack de décorations sinistrondes"
SN["Highmountain Tauren Paragon Chest"] = "Coffre de parangon des Taurens de Haut-Roc"
SN["In-game shop"] = "Boutique en jeu"
SN["Large Starter Decor Pack"] = "Grand pack de décorations de départ"
SN["Login Reward (Midnight)"] = "Récompense de connexion (Midnight)"
SN["Lush Garden Decor Pack"] = "Pack de décorations de jardin luxuriant"
SN["Lush Garden Decor Pack 2"] = "Pack de décorations de jardin luxuriant 2"
SN["Midnight Delves"] = "Gouffres de Midnight"
SN["Pepe (neighborhood billboard)"] = "Pépé (panneau d’affichage du quartier)"
SN["Pinterest London IRL quest"] = "Chasse au trésor Pinterest à Londres"
SN["Ral'kala"] = "Ral’kala"
SN["Roofus charity pet (The Roofus Pack)"] = "Mascotte caritative Architoutou (le pack Architoutou)"
SN["Rotmire"] = "Embourbe-pourri"
SN["Self-Assembling Homeware Kit (Mechagon)"] = "Kit d’ameublement auto-assemblable (Mécagone)"
SN["Shadowmoon Valley (Draenor) Missives"] = "Missives de la vallée de l’Ombre-de-la-Lune (Draenor)"
SN["Shop"] = "Boutique"
SN["Small Starter Decor Pack"] = "Petit pack de décorations de départ"
SN["Spring Blossom Decor Pack"] = "Pack de décorations à floraison printanière"
SN["Spring Blossom Decor Pack 2"] = "Pack de décorations à floraison printanière 2"
SN["Strange Recycling Requisition (Mechagon)"] = "Étrange demande de recyclage (Mécagone)"
SN["Theater Troupe event chest (Isle of Dorn)"] = "Coffre de la troupe de théâtre (Île de Dorn)"
SN["timewalking.blizzard.com (Dec 8, 2026 – Jan 5, 2027)"] = "timewalking.blizzard.com (8 déc. 2026 – 5 janv. 2027)"
SN["Talebound store"] = "Boutique des Entrelacs de l’histoire"
SN["Twitch Drop"] = "Twitch Drop"
SN["Undermine Jobs"] = "Travaux de Terremine"
SN["Victorious Stormarion Cache"] = "Cache victorieuse de Stormarion"
SN["Zillow & Warcraft collab"] = "Collaboration Zillow et Warcraft"
SN["Zillow for Warcraft Promotion"] = "Promotion Zillow pour Warcraft"

-- Encounters (bosses)
SN["Advisor Melandrus (Court of Stars)"] = "Conseiller Melandrus (Cour des Étoiles)"
SN["Avatar of Sethraliss (Temple of Sethraliss)"] = "Avatar de Sephraliss (Temple de Sephraliss)"
SN["Belo'ren, Child of Al'ar"] = "Belo’ren, enfant d’Al’ar"
SN["Charonus (Voidscar Arena)"] = "Charonus (Arène de la Cicatrice du Vide)"
SN["Chimaerus the Undreamt God"] = "Chimaerus, la divinité ineffable"
SN["Cordana Felsong (Vault of the Wardens)"] = "Cordana Gangrechant (Caveau des Gardiennes)"
SN["Crown of the Cosmos (The Voidspire)"] = "Couronne du cosmos (Flèche du Vide)"
SN["Dargrul the Underking"] = "Dargrul le roi d’en bas"
SN["Dazar, The First King (Kings' Rest)"] = "Dazar, le premier roi (Repos des rois)"
SN["Degentrius (Magisters' Terrace)"] = "Dégentrius (Terrasse des Magistères)"
SN["Echo of Doragosa (Algeth'ar Academy)"] = "Écho de Doragosa (Académie d’Algeth’ar)"
SN["Emperor Dagran Thaurissan (Blackrock Depths)"] = "Empereur Dagran Thaurissan (Les profondeurs de Rochenoire)"
SN["Entombed Sentinels (The Venomous Abyss)"] = "Sentinelles inhumées (L’abîme Venimeux)"
SN["Fallen-King Salhadaar (The Voidspire)"] = "Roi déchu Salhadaar (Flèche du Vide)"
SN["Garrosh Hellscream (Siege of Orgrimmar)"] = "Garrosh Hurlenfer (Siège d’Orgrimmar)"
SN["Goldie Baronbottom (Cinderbrew Meadery)"] = "Goldie Baronnie (Hydromellerie de Brassecendre)"
SN["Harlan Sweete (Freehold)"] = "Harlan Sweete (Port-Liberté)"
SN["High Sage Viryx (Skyreach)"] = "Grand sage Viryx (Orée-du-Ciel)"
SN["Imperator Averzian (The Voidspire)"] = "Imperator Averzian (Flèche du Vide)"
SN["Keristrasza (The Nexus)"] = "Keristrasza (Le Nexus)"
SN["King Mechagon"] = "Roi Mécagone"
SN["Kyrakka and Erkhart Stormvein"] = "Kyrakka et Erkhart Foudreveine"
SN["L'ura (The Seat of the Triumvirate)"] = "L’ura (Siège du triumvirat)"
SN["Lightblinded Vanguard"] = "Avant-garde lumaveuglée"
SN["Lithiel Cinderfury (Murder Row)"] = "Lithiel Fureur-de-Cendre (L’Allée du meurtre)"
SN["Lord Godfrey (Shadowfang Keep)"] = "Seigneur Godfrey (Donjon d’Ombrecroc)"
SN["Lothraxion (Nexus-Point Xenas)"] = "Lothraxion (Point-nexus Xenas)"
SN["Midnight Falls (March on Quel'Danas)"] = "Glas de minuit (Marche sur Quel’Danas)"
SN["Nalorakk"] = "Nalorakk"
SN["Nek'zali the Soulcoiler (The Venomous Abyss)"] = "Nek’zali l’Entortillâme (L’abîme Venimeux)"
SN["Nymrissa Wavecaller (The Tidebound Grotto)"] = "Nymrissa Mande-vagues (La grotte des Marées)"
SN["Prioress Murrpray (Priory of the Sacred Flame)"] = "Prieuresse Murrpray (Prieuré de la Flamme sacrée)"
SN["Rak'tul, Vessel of Souls"] = "Rak’tul, réceptacle des âmes"
SN["Scourgelord Tyrannus (Pit of Saron)"] = "Seigneur du Fléau Tyrannus (Fosse de Saron)"
SN["Sha of Doubt (Temple of the Jade Serpent)"] = "Sha du doute (Temple du Serpent de jade)"
SN["Shade of Xavius (Darkheart Thicket)"] = "Ombre de Xavius (Fourré Sombrecœur)"
SN["Skulloc (Iron Docks)"] = "Crânoc (Quais de Fer)"
SN["Yalnu (The Everbloom)"] = "Yalnu (La Flore éternelle)"
SN["Spellblade Aluriel (The Nighthold)"] = "Sorcelame Aluriel (Palais Sacrenuit)"
SN["Sszorak (The Venomous Abyss)"] = "Sszorak (L’abîme Venimeux)"
SN["Teron'gor"] = "Teron’gor"
SN["The Coiled Altar (The Venomous Abyss)"] = "L’Autel annelé (L’abîme Venimeux)"
SN["The Darkness"] = "Les Ténèbres"
SN["The Lost Explorers (The Venomous Abyss)"] = "L’expédition perdue (L’abîme Venimeux)"
SN["The Restless Cabal"] = "La cabale insatiable"
SN["The Restless Heart"] = "Le cœur fébrile"
SN["The Twin Fangs (The Venomous Abyss)"] = "Les crochets jumeaux (L’abîme Venimeux)"
SN["The Unbinding of Kith'ix"] = "Le Déliement de Kith’ix"
SN["The Labyrinth of Kindo'jan"] = "Le labyrinthe de Kindo’jan"
SN["Argus treasure chests (Krokuun, Eredath, Antoran Wastes)"] = "Coffres au trésor d’Argus\nKrokuun (Fournitures de guerre érédars)\nÉrédath (Ancienne cache érédar)\nÉtendues Antoréennes (Fournitures de guerre de la Légion)"
SN["Ula'tek (Heroic, The Venomous Abyss)"] = "Ula’tek (Héroïque, L’abîme Venimeux)"
SN["Ula'tek (Mythic, The Venomous Abyss)"] = "Ula’tek (Mythique, L’abîme Venimeux)"
SN["Ula'tek (Raid Finder/Normal, The Venomous Abyss)"] = "Ula’tek (Outil Raids/Normal, L’abîme Venimeux)"
SN["Ula'tek (The Venomous Abyss)"] = "Ula’tek (L’abîme Venimeux)"
SN["Vaelgor & Ezzorak"] = "Vaelgor et Ezzorak"
SN["Vanessa VanCleef"] = "Vanessa VanCleef"
SN["Vashnik the Malignant (The Venomous Abyss)"] = "Vashnik le Malveillant (L’abîme Venimeux)"
SN["Viz'aduum the Watcher (Karazhan)"] = "Viz’aduum l’Observateur (Retour à Karazhan)"
SN["Vol'zith the Whisperer (Shrine of the Storm)"] = "Vol’zith l’Insidieuse (Sanctuaire des Tempêtes)"
SN["Vorasius (The Voidspire)"] = "Vorasius (Flèche du Vide)"
SN["Warlord Sargha (Neltharus)"] = "Dame de guerre Sargha (Neltharus)"
SN["Warlord Zaela"] = "Seigneur de guerre Zaela"
SN["Ziekket (The Blinding Vale)"] = "Ziekket (Le val Aveuglant)"

-- Treasures
SN["Crumbling Urn (The Coiled Isle)"] = "Urne croulante (Île Annelée)"
SN["Forgotten Treasure (The Coiled Isle)"] = "Trésor oublié (Île Annelée)"
SN["Glimmering Treasure Chest"] = "Coffre au trésor scintillant"
SN["Golden Cloud Serpent Treasure Chest (Jade Forest)"] = "Coffre au trésor du Serpent-nuage doré (Forêt de Jade)"
SN["Malignant Chest (Voidstorm)"] = "Coffre malfaisant (Tempête du Vide)"
SN["Stellar Stash (Slayer's Rise)"] = "Réserve stellaire (Colline Meurtrière)"
SN["Stinking Vessel (The Coiled Isle)"] = "Récipient nauséabond (Île Annelée)"
SN["Stone Vat (Eversong Woods)"] = "Cuve en pierre (Bois des Chants éternels)"
SN["Undermine"] = "Terremine"
SN["Venomjade Necklace (The Coiled Isle)"] = "Collier de jade-venin (Île Annelée)"
SN["Zul'jan's Strongbox (Altar of Fangs)"] = "Coffre renforcé de Zul’jan (Autel des crochets)"

-- Recipe sources (Professions tab)
SN["Construct V'anore"] = "Assemblage V’anore"
SN["Jan'sari the Watchful"] = "Jan’sari la Vigilante"
SN["Lillistrasza"] = "Lillistrasza"
SN["Murik, Rokkutuk, Lontupit"] = "Murik, Rokkutuk, Lontupit"
SN["Navigator Otoola"] = "Navigatrice Otoola"
SN["Second Mate Sluggs"] = "Quartier-maître Sluggs"
SN["Thalassian Recipe in a Bottle"] = "Recette thalassienne en bouteille"

-- Manual quest title translations (quests without quest IDs)
local QT = addon.questTitleLocale

-- Keybinding globals (must be set per-locale since enUS sets them before frFR overrides L values)
BINDING_HEADER_HCODEX = L["KEYBIND_HEADER"]
BINDING_NAME_HOUSINGCODEX_TOGGLE = L["KEYBIND_TOGGLE"]

-- World of Warcraft: Forever purchase sources
SN["BlizzCon 2026 login reward"] = "Récompense de connexion BlizzCon 2026"
SN["World of Warcraft: Forever - Skyborne packs"] = "World of Warcraft: Forever - Packs Skyborne"
SN["Warcraft Forever Collection / Collector's Edition"] = "Warcraft Forever Collection / Édition collector"
