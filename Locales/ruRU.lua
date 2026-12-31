--[[
    Housing Codex - ruRU.lua
    Russian localization by ZamestoTV (Hubbotu)
]]

if GetLocale() ~= "ruRU" then return end

local _, addon = ...

local L = addon.L

--------------------------------------------------------------------------------
-- General
--------------------------------------------------------------------------------
L["ADDON_NAME"] = "Housing Codex"
L["KEYBIND_HEADER"] = "|cffffd100Housing|r |cffff8000Codex|r"
L["KEYBIND_TOGGLE"] = "Открыть/закрыть окно |cffff8000Housing Codex|r"
L["LOADING_DATA"] = "Загрузка данных о декоре..."
L["LOADED_MESSAGE"] = "Собрано |cFF88EE88%.1f%%|r декора. Введите |cFF88BBFF/hc|r, чтобы открыть."
L["COMBAT_LOCKDOWN_MESSAGE"] = "Нельзя открыть во время боя"

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------
L["TAB_DECOR"] = "ДЕКОР"
L["TAB_QUESTS"] = "ЗАДАНИЯ"
L["TAB_ACHIEVEMENTS"] = "ДОСТИЖЕНИЯ"
L["TAB_VENDORS"] = "ТОРГОВЦЫ"
L["TAB_DROPS"] = "ДОБЫЧА"
L["TAB_PROFESSIONS"] = "ПРОФЕССИИ"
L["TAB_DECOR_DESC"] = "Просмотр и поиск всех предметов декора для дома"
L["TAB_QUESTS_DESC"] = "Задания, за которые можно получить декор"
L["TAB_ACHIEVEMENTS_DESC"] = "Достижения, за которые можно получить декор"
L["TAB_VENDORS_DESC"] = "Где найти торговцев декором"
L["TAB_DROPS_DESC"] = "Где добыть предметы декора"
L["TAB_PROFESSIONS_DESC"] = "Предметы декора, создаваемые игроками"
--------------------------------------------------------------------------------
-- Search & Filters
--------------------------------------------------------------------------------
L["SEARCH_PLACEHOLDER"] = "Поиск..."
L["FILTER_COLLECTED"] = "Получено"
L["FILTER_NOT_COLLECTED"] = "Еще не получено"
L["FILTER_TRACKABLE"] = "Только отслеживаемые"
L["FILTER_NOT_TRACKABLE"] = "Неотслеживаемые"
L["FILTER_TRACKABLE_HEADER"] = "Отслеживание"
L["FILTER_TRACKABLE_ALL"] = "Все"
L["FILTER_INDOORS"] = "В помещении"
L["FILTER_OUTDOORS"] = "Снаружи"
L["FILTER_DYEABLE"] = "Можно перекрасить"
L["FILTER_FIRST_ACQUISITION"] = "Бонус коллекции"
L["FILTER_BUYABLE"] = "Можно купить еще один экземпляр" -- 12.2 only: hidden on earlier clients
L["FILTER_WISHLIST_ONLY"] = "Только из списка желаемого"
L["FILTER_ALL_PLACED"] = "Не осталось экземпляров"
L["FILTER_ALL_PLACED_TOOLTIP"] = "Показывает только имеющийся у вас декор, все экземпляры которого уже размещены: свободных не осталось.\n\nРаботает, только если отмечен фильтр «%s»."
L["FILTER_PROMO_ONLY"] = "Только промо"
L["FILTER_HIDE_SHOP_ITEMS"] = "Скрыть предметы из магазина"
L["FILTER_CURRENCY_HEADER"] = "Валюта"
L["FILTER_ALL_CURRENCIES"] = "Все валюты"
L["FILTER_NO_CURRENCIES"] = "Валюты не найдены"
L["FILTER_ADDED_PATCH_HEADER"] = "Добавлено в обновлении"
L["FILTER_NO_PATCHES"] = "Версии обновлений не найдены"
L["FILTERS"] = "Фильтры"
L["CHECK_ALL"] = "Отметить все"
L["UNCHECK_ALL"] = "Снять все отметки"

--------------------------------------------------------------------------------
-- Toolbar
--------------------------------------------------------------------------------
L["SIZE_LABEL"] = "Размер:"
L["SORT_BY_LABEL"] = "Сортировка"

--------------------------------------------------------------------------------
-- Sort
--------------------------------------------------------------------------------
L["SORT_NEWEST"] = "Новинки"
L["SORT_ALPHABETICAL"] = "А–Я"
L["SORT_SIZE"] = "Размер"
L["SORT_QUANTITY"] = "В наличии"
L["SORT_PLACED"] = "Размещено"
L["SORT_NEWEST_TIP"] = "Сначала недавно добавленный декор"
L["SORT_ALPHABETICAL_TIP"] = "По алфавиту (А–Я)"
L["SORT_SIZE_TIP"] = "По размеру (от огромных к крошечным)"
L["SORT_QUANTITY_TIP"] = "Сначала предметы, которых у вас больше всего"
L["SORT_PLACED_TIP"] = "Сначала предметы, которых в доме размещено больше всего"
-- 12.2 only: hidden on earlier clients (addon:IsSortTypeSupported)
L["SORT_COLLECTED"] = "Получено"
L["SORT_EXPANSION"] = "Дополнение"
L["SORT_BUDGET"] = "Бюджет"
L["SORT_COLLECTED_TIP"] = "По дате получения декора"
L["SORT_EXPANSION_TIP"] = "По дополнению, к которому относится декор"
L["SORT_BUDGET_TIP"] = "По расходу бюджета на размещение"

--------------------------------------------------------------------------------
-- Result Count & Empty State
--------------------------------------------------------------------------------
L["RESULT_COUNT_ALL"] = "Показано: %d"
L["RESULT_COUNT_FILTERED"] = "Показано: %d из %d"
L["RESULT_COUNT_TOOLTIP_UNIQUE"] = "Собрано видов декора: %d / %d (%.1f%%)"
L["RESULT_COUNT_TOOLTIP_ROOMS"] = "Открыто комнат: %d / %d"
L["RESULT_COUNT_TOOLTIP_OWNED"] = "Всего предметов декора: %d"
L["RESULT_COUNT_TOOLTIP_TOTAL"] = "Всего: %d (декор: %d, комнаты: %d)"
L["EMPTY_STATE_MESSAGE"] = "Нет предметов, подходящих под фильтры"
L["RESET_FILTERS"] = "Сбросить фильтры"

--------------------------------------------------------------------------------
-- Category Navigation
--------------------------------------------------------------------------------
L["CATEGORY_ALL"] = "Все"
L["CATEGORY_BACK"] = "Назад"
L["CATEGORY_ALL_IN"] = "Все: %s"

--------------------------------------------------------------------------------
-- Details Panel
--------------------------------------------------------------------------------
L["DETAILS_NO_SELECTION"] = "Выберите предмет"
L["DETAILS_OWNED"] = "В наличии: %d"
L["DETAILS_PLACED"] = "Размещено: %d"
L["DETAILS_NOT_OWNED"] = "Нет в наличии"
L["DETAILS_COLLECTED"] = "Получено" -- 12.2 only: hidden on earlier clients
L["DETAILS_SIZE"] = "Размер:"
L["DETAILS_PLACE"] = "Размещение:"
L["DETAILS_ADDED_PATCH"] = "Добавлено в обновлении:"
L["DETAILS_DYEABLE"] = "Можно перекрасить"
L["DETAILS_NOT_DYEABLE"] = "Нельзя перекрасить"
L["DETAILS_SOURCE_UNKNOWN"] = "Источник неизвестен"
L["DETAILS_SOURCE_CATEGORY"] = "Категория"
L["DETAILS_SOURCE_VENDOR"] = "Торговец"
L["DETAILS_SOURCE_ZONE"] = "Зона"
L["DETAILS_SOURCE_COST"] = "Стоимость"
L["VENDOR_GATE_REWARD_LINE"] = "За достижение %s вы получите первый экземпляр. После этого у торговца можно купить дополнительные экземпляры."
L["VENDOR_GATE_REQUIRED_LINE"] = "Торговец начнет продавать этот предмет, когда вы получите достижение %s."
L["VENDOR_GATE_CLICK_HINT"] = "Щелчок — включить или отключить отслеживание достижения. Shift+щелчок — вставить ссылку в чат."
L["VENDOR_ROW_GATE_REWARD"] = "Достижение не выполнено — %s\nЗа выполнение вы получите первый экземпляр."
L["VENDOR_ROW_GATE_REQUIRED"] = "Достижение не выполнено — %s\nТребуется для покупки."
L["SOURCE_PROMOTIONAL"] = "Промо"
L["TOOLTIP_PROMO_DECOR"] = "Промо-предмет декора"
L["TILE_BADGE_PROMO"] = "ПРОМО"
L["UNKNOWN"] = "Неизвестно"
L["LABEL_SEPARATOR"] = ": "

-- Size names
L["SIZE_TINY"] = "Крошечный"
L["SIZE_SMALL"] = "Маленький"
L["SIZE_MEDIUM"] = "Средний"
L["SIZE_LARGE"] = "Большой"
L["SIZE_HUGE"] = "Огромный"

-- Placement types
L["PLACEMENT_IN"] = "Внутр."
L["PLACEMENT_OUT"] = "Уличн."

--------------------------------------------------------------------------------
-- Wishlist
--------------------------------------------------------------------------------
L["WISHLIST_ADD"] = "Добавить в список желаемого"
L["WISHLIST_REMOVE"] = "Удалить из списка желаемого"
L["WISHLIST_ADDED"] = "Добавлено в список желаемого: %s"
L["WISHLIST_REMOVED"] = "Удалено из списка желаемого: %s"
L["WISHLIST_BUTTON"] = "ЖЕЛАЕМОЕ"
L["WISHLIST_BUTTON_TOOLTIP"] = "Посмотреть список желаемого"
L["CODEX_BUTTON"] = "HOUSING CODEX"
L["CODEX_BUTTON_TOOLTIP"] = "Вернуться в главное окно"
L["WISHLIST_TITLE"] = "Список желаемого"
L["WISHLIST_EMPTY"] = "Ваш список желаемого пуст"
L["WISHLIST_EMPTY_DESC"] = "Нажмите на звездочку на вкладке «Декор» или «Задания», чтобы добавить предмет."
L["WISHLIST_SHIFT_CLICK"] = "Shift+щелчок — убрать из списка желаемого"

--------------------------------------------------------------------------------
-- Actions
--------------------------------------------------------------------------------
L["ACTION_TRACK"] = "Отслеживать"
L["ACTION_UNTRACK"] = "Не отслеживать"
L["ACTION_LINK"] = "Ссылка"
L["ACTION_TRACK_TOOLTIP"] = "Показывать этот предмет в списке отслеживаемых целей"
L["ACTION_UNTRACK_TOOLTIP"] = "Прекратить отслеживание предмета"
L["ACTION_TRACK_DISABLED_TOOLTIP"] = "Этот предмет нельзя отслеживать"
L["ACTION_LINK_TOOLTIP"] = "Вставить ссылку на предмет в чат"
L["ACTION_LINK_TOOLTIP_RIGHTCLICK"] = "ПКМ: Копировать ссылку на Wowhead"
L["TRACKING_ERROR_MAX"] = "Достигнут лимит отслеживаемых предметов"
L["TRACKING_ERROR_UNTRACKABLE"] = "Этот предмет нельзя отслеживать"
L["TRACKING_STARTED"] = "Отслеживается: %s"
L["TRACKING_STOPPED"] = "Отслеживание прекращено: %s"
L["TOOLTIP_SHIFT_CLICK_TRACK"] = "Shift+щелчок — отслеживать"
L["TOOLTIP_SHIFT_CLICK_UNTRACK"] = "Shift+щелчок — прекратить отслеживание"
L["TRACKING_ERROR_GENERIC"] = "Ошибка отслеживания"
L["LINK_ERROR"] = "Не удалось создать ссылку на предмет"
L["LINK_INSERTED"] = "Ссылка вставлена в чат"

--------------------------------------------------------------------------------
-- Preview
--------------------------------------------------------------------------------
L["PREVIEW_NO_MODEL"] = "3D-модель недоступна"
L["PREVIEW_NO_SELECTION"] = "Выберите предмет для просмотра"
L["PREVIEW_ERROR"] = "Ошибка загрузки модели"
L["PREVIEW_NOT_IN_CATALOG"] = "Еще не добавлено в каталог жилья"

--------------------------------------------------------------------------------
-- Settings (WoW Native Settings UI)
--------------------------------------------------------------------------------
L["OPTIONS_SECTION_DISPLAY"] = "Отображение"
L["OPTIONS_SECTION_MAP_NAV"]  = "Карта и навигация"
L["OPTIONS_SECTION_VENDOR"] = "Торговцы"
L["OPTIONS_SHOW_COLLECTED"] = "Показывать количество на значках"
L["OPTIONS_SHOW_COLLECTED_TOOLTIP"] = "Показывать на значках предметов, сколько у вас экземпляров и сколько из них размещено."
L["OPTIONS_SHOW_MINIMAP"] = "Кнопка у миникарты"
L["OPTIONS_SHOW_MINIMAP_TOOLTIP"] = "Отображать кнопку Housing Codex у миникарты"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS"] = "Временный декор в чате"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS_TOOLTIP"] = "Выводить одну строку в чат при входе в игру, если идет праздник или неделя путешествий во времени и у вас собран не весь декор. О каждом событии сообщается один раз."
L["OPTIONS_VENDOR_INDICATORS"] = "Помечать декор у торговцев"
L["OPTIONS_VENDOR_INDICATORS_TOOLTIP"] = "Отмечать значком Housing Codex предметы декора в окне торговца."
L["OPTIONS_VENDOR_OWNED_CHECKMARK"] = "Отмечать собранный декор галочкой"
L["OPTIONS_VENDOR_OWNED_CHECKMARK_TOOLTIP"] = "В окне торговца отмечать зеленой галочкой декор, который у вас уже есть."
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER"] = "Фильтр торговцев Луносвета по профессии"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER_TOOLTIP"] = "Показывать в Луносвете только тех торговцев профессиональными товарами, которые связаны с профессиями этого персонажа."
L["OPTIONS_SECTION_CONTAINERS"] = "Сумки и банк"
L["OPTIONS_CONTAINER_INDICATORS"] = "Помечать декор в сумках и банке"
L["OPTIONS_CONTAINER_INDICATORS_TOOLTIP"] = "Отмечать значком Housing Codex предметы декора в сумках и банке."
L["OPTIONS_CONTAINER_OWNED_CHECKMARK"] = "Отмечать собранный декор галочкой"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK_TOOLTIP"] = "Ставить зеленую галочку на уже собранном декоре в сумках и банке."
L["OPTIONS_VENDOR_MAP_PINS"] = "Метки торговцев на карте"
L["OPTIONS_VENDOR_MAP_PINS_TOOLTIP"] = "Отображать метки торговцев на карте мира с прогрессом коллекции"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS"] = "Ставить метки при поиске декора"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS_TOOLTIP"] = "Автоматически ставить метку на карте, когда вы берете задание на поиск декора в жилом районе."
L["OPTIONS_USE_TOMTOM"] = "Использовать TomTom для меток"
L["OPTIONS_USE_TOMTOM_TOOLTIP"] = "Использовать систему TomTom вместо стандартных меток карты (если аддон установлен)"
L["OPTIONS_USE_TOMTOM_NOT_INSTALLED"] = "Использовать TomTom для меток (не установлен)"
L["OPTIONS_AUTO_ROTATE_PREVIEW"] = "Автоповорот 3D-модели"
L["OPTIONS_AUTO_ROTATE_PREVIEW_TOOLTIP"] = "Медленно вращать 3D-модель в окне предпросмотра и списке желаемого"
L["OPTIONS_RESET_WINDOW"] = "Сбросить окно"
L["OPTIONS_RESET_WINDOW_TOOLTIP"] = "Сбросить положение и размер окна"
L["OPTIONS_SHOW_WELCOME"] = "Экран приветствия"
L["OPTIONS_SHOW_WELCOME_TOOLTIP"] = "Показывать приветственное окно"
L["OPTIONS_SEE_HIDDEN_ITEMS"] = "Показать скрытые предметы"
L["OPTIONS_SEE_HIDDEN_ITEMS_TOOLTIP"] = "Просмотреть и восстановить предметы, скрытые из списков Housing Codex"
L["OPTIONS_REPORT_ISSUE"] = "Сообщить о проблеме"
L["OPTIONS_REPORT_ISSUE_TOOLTIP"] = "Скопировать ссылку на трекер проблем Housing Codex на GitHub"
L["OPTIONS_COMMAND_HELP"] = "/hc help"
L["OPTIONS_COMMAND_HELP_TOOLTIP_TITLE"] = "Справка по командам"
L["OPTIONS_COMMAND_HELP_TOOLTIP_DESC"] = "Вывести в чат список команд Housing Codex для управления окном и устранения неполадок."
L["SIZE_RESET"] = "Размер окна сброшен до стандартного."

L["OPTIONS_SECTION_KEYBIND"] = "Горячая клавиша"
L["OPTIONS_SECTION_TROUBLESHOOTING"] = "Устранение неполадок и отладка"
L["OPTIONS_DISABLE_CUSTOM_FONT"] = "Отключить пользовательский шрифт"
L["OPTIONS_ENABLE_CUSTOM_FONT"] = "Включить пользовательский шрифт"
L["OPTIONS_DISABLE_CUSTOM_FONT_TOOLTIP"] = "Отключите встроенный шрифт, если некоторые символы не видны или текст трудно читать. Housing Codex разработан и протестирован с этим шрифтом. Сторонние шрифты не поддерживаются."
L["OPTIONS_CUSTOM_FONT_CONFIRM"] = "%s?\n\n%s"
L["OPTIONS_TOGGLE_KEYBIND"] = "Открыть/закрыть окно:"
L["OPTIONS_NOT_BOUND"] = "Не назначена"
L["OPTIONS_PRESS_KEY"] = "Нажмите клавишу..."
L["OPTIONS_UNBIND_TOOLTIP"] = "Щелкните правой кнопкой мыши, чтобы снять назначение клавиши."
L["OPTIONS_KEYBIND_HINT"] = "ЛКМ — назначить клавишу. ПКМ — снять назначение. Esc — отменить."
L["OPTIONS_KEYBIND_CONFLICT"] = "Клавиша «%s» уже назначена на «%s».\n\nХотите переназначить ее для Housing Codex?"
L["OPTIONS_KEYBIND_FAILED"] = "WoW не принял изменение. Горячая клавиша осталась прежней."
L["OPTIONS_KEYBIND_RESTORE_FAILED"] = "WoW не принял изменение, и прежнюю горячую клавишу восстановить не удалось. Проверьте назначение клавиш."

--------------------------------------------------------------------------------
-- Slash Command Help
--------------------------------------------------------------------------------
L["HELP_TITLE"] = "Команды Housing Codex:"
L["HELP_ALIASES"] = "Псевдонимы: /hcodex, /housingcodex"
L["HELP_TOGGLE"] = "/hc — открыть/закрыть главное окно"
L["HELP_SETTINGS"] = "/hc settings/options — открыть настройки"
L["HELP_RESET"] = "/hc reset — сбросить положение окна"
L["HELP_RETRY"] = "/hc retry/reload — повторить попытку загрузки данных"
L["HELP_HELP"] = "/hc help/? — показать эту справку"
L["HELP_FONT"] = "/hc font — переключить пользовательский шрифт Housing Codex"
L["HELP_VERSION"] = "/hc version — показать версию аддона"
L["VERSION_FORMAT"] = "Версия %s"

--------------------------------------------------------------------------------
-- Slash Commands
--------------------------------------------------------------------------------
L["SETTINGS_NOT_AVAILABLE"] = "Настройки пока недоступны"
L["RETRYING_DATA_LOAD"] = "Повторная попытка загрузки данных..."
L["EVENT_TRACE_LOG_CLEARED"] = "Журнал событий очищен"
L["DEBUG_MODE_STATUS"] = "Режим отладки: %s"
L["FONT_MODE_STATUS"] = "Пользовательский шрифт: %s"
L["DEBUG_ON"] = "ВКЛ"
L["DEBUG_OFF"] = "ВЫКЛ"
L["DATA_NOT_LOADED"] = "Данные еще не загружены"
L["INSPECT_FOUND"] = "Найдено: %s (ID: %d)"
L["INSPECT_NOT_FOUND"] = "По запросу «%s» ничего не найдено"
L["MAIN_WINDOW_NOT_AVAILABLE"] = "Главное окно пока недоступно"
L["POSITION_RESET"] = "Окно возвращено в центр экрана"

--------------------------------------------------------------------------------
-- Errors
--------------------------------------------------------------------------------
L["ERROR_API_UNAVAILABLE"] = "Функции API жилья недоступны"
L["ERROR_LOAD_FAILED"] = "Не удалось загрузить данные жилья после нескольких попыток. Используйте /hc retry, чтобы повторить."
L["ERROR_LOAD_FAILED_SHORT"] = "Ошибка загрузки данных. Введите /hc retry"
L["ERROR_LOAD_FAILED_REASON"] = "Причина: %s"
L["LOAD_DIAGNOSTICS"] = "Укажите это в сообщении об ошибке: %s"
L["CATALOG_LOAD_NOTES"] = "При загрузке каталога пропущены некоторые записи: %s"
L["LOAD_REASON_SERVICE_DISABLED"] = "Жилье сейчас недоступно для этого персонажа"
L["LOAD_REASON_SEARCHER_UNAVAILABLE"] = "Не удалось запустить поиск по каталогу"
L["LOAD_REASON_SEARCH_TIMEOUT"] = "Каталог жилья не ответил вовремя"
L["LOAD_REASON_NO_ENTRIES"] = "Каталог жилья не вернул ни одного предмета"
L["LOAD_REASON_BUILD_ERROR"] = "Ошибка Lua прервала загрузку"

--------------------------------------------------------------------------------
-- LDB (LibDataBroker)
--------------------------------------------------------------------------------
L["LDB_TOOLTIP_LEFT"] = "|cffffffffЛКМ|r: открыть/закрыть главное окно"
L["LDB_TOOLTIP_RIGHT"] = "|cffffffffПКМ|r: открыть настройки"
L["LDB_TOOLTIP_ALT"] = "|cffffffffAlt+щелчок|r — настроить информационную панель"
L["LDB_POPUP_TITLE"] = "Информационная панель"
L["LDB_TOOLTIP_DECOR_HEADER"] = "Статистика коллекции"
L["LDB_POPUP_UNIQUE"] = "Виды декора"
L["LDB_POPUP_ROOMS"] = "Открыто комнат"
L["LDB_POPUP_TOTAL_OWNED"] = "Всего предметов (с повторами)"
L["LDB_POPUP_TOTAL_ITEMS"] = "Всего предметов"
L["LDB_POPUP_PERCENT"] = "% коллекции"
L["LDB_TOOLTIP_WISHLIST"] = "Список желаемого"
L["LDB_TOOLTIP_WISHLIST_COUNT"] = "%d"
L["LDB_TOOLTIP_SHIFT_RIGHT"] = "|cffffffffShift+ПКМ|r: прогресс коллекции"

--------------------------------------------------------------------------------
-- Quests Tab
--------------------------------------------------------------------------------
L["QUESTS_SEARCH_PLACEHOLDER"] = "Задания, зоны или награды..."
L["QUESTS_FILTER_ALL"] = "Все"
L["QUESTS_FILTER_INCOMPLETE"] = "Незавершенные"
L["QUESTS_FILTER_COMPLETE"] = "Завершенные"
L["QUESTS_EMPTY_NO_SOURCES"] = "Нет заданий с декором в награду"
L["QUESTS_EMPTY_NO_SOURCES_DESC"] = "Данные о заданиях могут быть недоступны через WoW API"
L["QUESTS_SELECT_EXPANSION"] = "Выберите дополнение"
L["QUESTS_EMPTY_NO_RESULTS"] = "Задания не найдены"
L["QUESTS_UNKNOWN_QUEST"] = "Задание №%d"
L["QUESTS_UNKNOWN_ZONE"] = "Неизвестная зона"
L["QUESTS_UNKNOWN_EXPANSION"] = "Прочее"

-- Quest tracking messages
L["QUESTS_TRACKING_FAILED"] = "Не удалось отследить этот предмет"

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
L["ACHIEVEMENTS_SEARCH_PLACEHOLDER"] = "Достижения, награды или категории..."
L["ACHIEVEMENTS_FILTER_ALL"] = "Все"
L["ACHIEVEMENTS_FILTER_INCOMPLETE"] = "Незавершенные"
L["ACHIEVEMENTS_FILTER_COMPLETE"] = "Завершенные"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES"] = "Нет достижений с декором в награду"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES_DESC"] = "Данные о достижениях могут быть недоступны"
L["ACHIEVEMENTS_SELECT_CATEGORY"] = "Выберите категорию"
L["ACHIEVEMENTS_EMPTY_NO_RESULTS"] = "Достижения не найдены"
L["ACHIEVEMENTS_UNKNOWN"] = "Достижение №%d"

-- Achievement tracking messages
L["ACHIEVEMENTS_TRACKING_STARTED_ACHIEVEMENT"] = "Достижение отслеживается"
L["ACHIEVEMENTS_TRACKING_STOPPED"] = "Отслеживание достижения прекращено"
L["ACHIEVEMENTS_TRACKING_MAX_REACHED"] = "Одновременно можно отслеживать не более 10 достижений."
L["ACHIEVEMENTS_TRACKING_ALREADY"] = "Это достижение уже отслеживается"
L["ACHIEVEMENTS_TRACKING_FAILED"] = "Не удалось отследить это достижение"

--------------------------------------------------------------------------------
-- Context Menu
--------------------------------------------------------------------------------
L["CONTEXT_MENU_LINK_TO_CHAT"] = "Вставить ссылку в чат"
L["CONTEXT_MENU_COPY_WOWHEAD"] = "Копировать ссылку на Wowhead"
L["URL_POPUP_HINT"] = "Ctrl+C — копировать, Esc или Enter — закрыть"
L["CONTEXT_MENU_HIDE_ITEM"] = "Скрыть этот предмет"
L["CONTEXT_MENU_UNHIDE_ITEM"] = "Показать этот предмет"
L["HIDDEN_ITEMS_TITLE"] = "Скрытые предметы"
L["HIDDEN_ITEMS_EMPTY"] = "Нет скрытых предметов"
L["HIDDEN_ITEMS_EMPTY_DESC"] = "Щелкните правой кнопкой мыши по предмету в Housing Codex и выберите «Скрыть этот предмет»."
L["HIDDEN_ITEMS_UNHIDE"] = "Показать"
L["HIDDEN_ITEMS_CLEAR_ALL"] = "Показать все скрытые предметы"
L["HIDDEN_ITEMS_CLEAR_ALL_TOOLTIP"] = "Снова показывать все скрытые предметы в списках Housing Codex."
L["HIDDEN_ITEMS_CLEAR_ALL_CONFIRM"] = "Показать все скрытые предметы (%d)?"
L["HIDDEN_ITEMS_HIDE_CONFIRM"] = "Скрыть «%s»?"
L["HIDDEN_ITEMS_COUNT"] = "Скрыто: %d"

-- Note: Achievement category names come from WoW's GetCategoryInfo() API
-- which returns already-localized strings, so no L[] entries needed

--------------------------------------------------------------------------------
-- Vendors Tab
--------------------------------------------------------------------------------
L["VENDORS_SEARCH_PLACEHOLDER"] = "Торговец, зона, валюта, предмет..."
L["VENDORS_FILTER_ALL"] = "Все"
L["VENDORS_FILTER_INCOMPLETE"] = "Не все собрано"
L["VENDORS_FILTER_COMPLETE"] = "Все собрано"
L["VENDORS_FILTER_CURRENCY"] = "Валюта"
L["VENDORS_FILTER_ALL_CURRENCIES"] = "Все валюты"
L["VENDORS_FILTER_NO_CURRENCIES"] = "Валюты не найдены"
L["VENDORS_FILTER_TIMEWALKING"] = "Путешествия во времени"
L["VENDORS_FILTER_ALL_VENDORS"] = "Все торговцы"
L["VENDORS_FILTER_ALL_TIMEWALKING"] = "Все торговцы путешествий во времени"
L["VENDORS_CURRENT_ZONE"] = "Текущая зона"
L["VENDORS_EMPTY_NO_SOURCES"] = "Торговцы не найдены"
L["VENDORS_EMPTY_NO_SOURCES_DESC"] = "Данные о торговцах могут быть недоступны"
L["VENDORS_SELECT_EXPANSION"] = "Выберите дополнение"
L["VENDORS_EMPTY_NO_RESULTS"] = "Нет торговцев, подходящих под фильтры"
L["VENDORS_UNKNOWN_EXPANSION"] = "Прочее"
L["VENDORS_UNKNOWN_ZONE"] = "Неизвестная зона"

-- Vendor waypoint messages
L["VENDOR_SET_WAYPOINT"] = "Установить метку"
L["VENDOR_NO_LOCATION"] = "Местоположение неизвестно"
L["VENDOR_WAYPOINT_SET"] = "Установлена метка: %s"
L["VENDOR_MAP_RESTRICTED"] = "На этой карте нельзя установить метку"

-- Vendor fallback names
L["VENDOR_UNKNOWN"] = "Неизвестный торговец"
L["VENDOR_FALLBACK_NAME"] = "торговец"

-- Vendor world map pins
L["VENDOR_PIN_COLLECTED"] = "Собрано: %d/%d"
L["VENDOR_PIN_PROMO"] = "Промо: %d/%d"
L["VENDOR_PIN_UNCOLLECTED_HEADER"] = "Не хватает в коллекции:"
L["VENDOR_PIN_ITEM_PROMO"] = "промо"
L["VENDOR_PIN_ITEM_LOCKED"] = "недоступно"
L["VENDOR_PIN_ITEM_ACHIEVEMENT_REWARD"] = "награда за достижение"
L["VENDOR_PIN_MORE"] = "Еще %d"
L["VENDOR_PIN_CLICK_WAYPOINT"] = "ЛКМ: установить метку"
L["VENDOR_PIN_FACTION_ALLIANCE"] = "Только Альянс"
L["VENDOR_PIN_FACTION_HORDE"] = "Только Орда"
L["VENDOR_PIN_VENDOR_COUNT"] = "Торговцев: %d"
L["VENDOR_PIN_VENDOR_LIST_HEADER"] = "Список торговцев:"
L["VENDOR_PIN_VENDOR_ENTRY"] = "%s (%d/%d)"
L["VENDOR_PIN_VENDOR_ENTRY_PROMO_ONLY"] = "%s (промо: %d/%d)"
L["VENDOR_PIN_VENDORS_MORE"] = "Еще торговцев: %d"

-- Vendor tracking messages
L["VENDORS_TRACKING_STARTED"] = "Метка добавлена: %s (%s)"
L["VENDORS_TRACKING_STOPPED"] = "Метка удалена: %s (%s)"
L["VENDORS_ACTION_TRACK"] = "Метка"
L["VENDORS_ACTION_UNTRACK"] = "Удалить метку"
L["VENDORS_ACTION_TRACK_TOOLTIP"] = "Отметить местоположение торговца на карте"
L["VENDORS_ACTION_UNTRACK_TOOLTIP"] = "Удалить метку торговца с карты"
L["VENDORS_ACTION_TRACK_DISABLED_TOOLTIP"] = "Координаты торговца недоступны"
L["VENDORS_CHOOSE_WAYPOINT_TOOLTIP"] = "Выберите, к какому торговцу идти"
L["VENDORS_BOTH_FACTIONS"] = "Продаётся на территориях и Альянса, и Орды."
L["VENDORS_TRACK_MAY_MISLEAD"] = "«Отслеживать» может привести не туда."

-- Vendor cost display
L["CURRENCY_BOUND_SILVER"] = "Мифическое серебро"
L["CURRENCY_GOLD"] = "золото"
L["CURRENCY_GOLD_FORMAT"] = "%s |4золотая монета:золотые монеты:золотых монет;"
L["CURRENCY_ITEM_PENDING_FORMAT"] = "Предмет %d (загрузка...)"
-- Vendor decor fallback
L["VENDOR_CAT_ACCENTS"] = "Детали"
L["VENDOR_CAT_FUNCTIONAL"] = "Практичные"
L["VENDOR_CAT_FURNISHINGS"] = "Меблировка"
L["VENDOR_CAT_LIGHTING"] = "Освещение"
L["VENDOR_CAT_MISCELLANEOUS"] = "Разное"
L["VENDOR_CAT_NATURE"] = "Природа"
L["VENDOR_CAT_STRUCTURAL"] = "Структурные"
L["VENDOR_CAT_UNCATEGORIZED"] = "Без категории"

-- Vendor zone annotations
L["VENDOR_CLASS_HALL_SUFFIX"] = "оплот класса: %s"
L["VENDOR_HOUSING_ZONE_SUFFIX"] = "жилой район: %s"
L["VENDOR_CLASS_ONLY_SUFFIX"] = "Только для: %s"

-- Vendor tooltip overlay
L["OPTIONS_VENDOR_TOOLTIPS"] = "Декор в подсказках торговцев"
L["OPTIONS_VENDOR_TOOLTIPS_TOOLTIP"] = "При наведении на торговца декором показывать, сколько предметов из его ассортимента вы уже собрали."

--------------------------------------------------------------------------------
-- Drops Tab
--------------------------------------------------------------------------------
L["DROPS_SEARCH_PLACEHOLDER"] = "Поиск источников или предметов..."
L["DROPS_FILTER_ALL"] = "Все"
L["DROPS_FILTER_INCOMPLETE"] = "Не собрано"
L["DROPS_FILTER_COMPLETE"] = "Собрано"
L["DROPS_EMPTY_NO_SOURCES"] = "Источники добычи не найдены"
L["DROPS_EMPTY_NO_SOURCES_DESC"] = "Данные о добыче могут быть недоступны"
L["DROPS_SELECT_CATEGORY"] = "Выберите категорию"
L["DROPS_EMPTY_NO_RESULTS"] = "Нет источников добычи, соответствующих текущим фильтрам"

-- Drop source category labels
L["DROPS_CATEGORY_DROP"] = "Добыча"
L["DROPS_CATEGORY_ENCOUNTER"] = "Боссы"
L["DROPS_CATEGORY_TREASURE"] = "Сокровища"
L["DROPS_CATEGORY_ENDEAVOR"] = "Предприятия"
L["DROPS_CATEGORY_SHOP"] = "Магазин"
L["DROPS_CATEGORY_TALEBOUND"] = "Отзвуки мифов"

-- Drop source display
L["DROPS_DECOR_ID"] = "Декор №%d"

--------------------------------------------------------------------------------
-- Professions Tab
--------------------------------------------------------------------------------
L["PROFESSIONS_SEARCH_PLACEHOLDER"] = "Поиск профессий или предметов..."
L["PROFESSIONS_FILTER_ALL"] = "Все"
L["PROFESSIONS_FILTER_INCOMPLETE"] = "Не собрано"
L["PROFESSIONS_FILTER_COMPLETE"] = "Собрано"
L["PROFESSIONS_EMPTY_NO_SOURCES"] = "Нет данных об изготовлении"
L["PROFESSIONS_EMPTY_NO_SOURCES_DESC"] = "Данные об изготовлении предметов пока недоступны."
L["PROFESSIONS_SELECT_PROFESSION"] = "Выберите профессию"
L["PROFESSIONS_EMPTY_NO_RESULTS"] = "Нет результатов"
L["PROFESSIONS_RECIPE_SOURCE"] = "Источник рецепта: %s"

--------------------------------------------------------------------------------
-- Treasure Hunt Waypoints
--------------------------------------------------------------------------------
L["TREASURE_HUNT_WAYPOINT_TITLE"] = "Тайник с декором"
L["TREASURE_HUNT_WAYPOINT_SET"] = "Место тайника отмечено на карте:"

--------------------------------------------------------------------------------
-- Progress Tab
--------------------------------------------------------------------------------
L["TAB_PROGRESS"] = "ПРОГРЕСС"
L["TAB_PROGRESS_DESC"] = "Обзор прогресса коллекции"
L["PROGRESS_COLLECTED"] = "Собрано"
L["PROGRESS_TOTAL"] = "Всего"
L["PROGRESS_REMAINING"] = "Осталось"
L["PROGRESS_BY_SOURCE"] = "По источникам"
L["PROGRESS_VENDOR_EXPANSIONS"] = "Торговцы (по дополнениям)"
L["PROGRESS_QUEST_EXPANSIONS"] = "Задания (по дополнениям)"
L["PROGRESS_RENOWN_EXPANSIONS"] = "Известность (по дополнениям)"
L["PROGRESS_PVP_CATEGORIES"] = "PvP-категории"
L["PROGRESS_PROFESSIONS"] = "Профессии"
L["PROGRESS_ALMOST_THERE"] = "Наибольший прогресс"
L["PROGRESS_OVERVIEW"] = "ОБЗОР ПРОГРЕССА"
L["PROGRESS_ALL_DECOR_COLLECTED"] = "Видимый декор"
L["PROGRESS_SOURCE_ALL"] = "Весь декор"
L["PROGRESS_SOURCE_VENDORS"] = "Торговцы"
L["PROGRESS_SOURCE_QUESTS"] = "Задания"
L["PROGRESS_SOURCE_ACHIEVEMENTS"] = "Достижения"
L["PROGRESS_SOURCE_PROFESSIONS"] = "Профессии"
L["PROGRESS_SOURCE_PVP"] = "PvP"
L["PROGRESS_SOURCE_DROPS"] = "Добыча"
L["PROGRESS_SOURCE_RENOWN"] = "Известность"
L["PROGRESS_SOURCE_PROMOTIONAL"] = "Промо"
L["PROGRESS_LOADING"] = "Загрузка данных о прогрессе..."

L["WISHLIST_SEARCH_PLACEHOLDER"] = "Поиск в списке желаемого..."
L["WISHLIST_NO_SEARCH_RESULTS"] = "В списке желаемого ничего не найдено"
L["WISHLIST_NO_SEARCH_RESULTS_DESC"] = "Попробуйте другое название или очистите поиск."
L["WISHLIST_GROUP_BY_SOURCE"] = "Группировать по источнику"
L["WISHLIST_GROUP_OTHER"] = "Другое"
L["WISHLIST_GROUP_HEADER_COUNT"] = "Всего: %d, собрано: %d"
L["PROGRESS_STAT_WISHLIST"] = "Желаемое"
L["PROGRESS_STAT_HIDDEN"] = "Скрыто"
L["PROGRESS_BUDGET_HEADER"] = "БЮДЖЕТ ДЕКОРА УЧАСТКА"
L["PROGRESS_BUDGET_PLOT"] = "Участок"
L["PROGRESS_BUDGET_LAST_UPDATED"] = "Последнее обновление: %s"
L["PROGRESS_BUDGET_OUTDOOR"] = "Снаружи"
L["PROGRESS_BUDGET_EMPTY_HINT"] = "Откройте редактор дома на этом участке снаружи и внутри дома, чтобы сохранить оба значения бюджета."
L["PROGRESS_BUDGET_REFRESH_BOTH_HINT"] = "Чтобы заново проверить оба бюджета, откройте редактор дома снаружи и внутри дома."
L["PROGRESS_BUDGET_REFRESH_OUTDOOR_HINT"] = "Чтобы заново проверить бюджет участка, откройте редактор дома снаружи."
L["PROGRESS_BUDGET_REFRESH_INTERIOR_HINT"] = "Чтобы заново проверить бюджет интерьера, откройте редактор дома внутри."
L["PROGRESS_BUDGET_INDOOR"] = "Внутри"
L["PROGRESS_BUDGET_LEVEL"] = "Уровень %d"
L["PROGRESS_BUDGET_LEVEL_UNKNOWN"] = "Уровень --"
L["PROGRESS_BUDGET_TIME_AGO"] = "%s назад"
L["PROGRESS_TIME_MINUTE"] = "%d мин."
L["PROGRESS_TIME_MINUTES"] = "%d мин."
L["PROGRESS_TIME_HOUR"] = "%d ч."
L["PROGRESS_TIME_HOURS"] = "%d ч."
L["PROGRESS_TIME_DAY"] = "%d д."
L["PROGRESS_TIME_DAYS"] = "%d д."
L["PROGRESS_HISTORY_HEADER"] = "НОВЫЙ ДЕКОР ЗА %d ДН."
L["PROGRESS_HISTORY_SUMMARY"] = "+%d за последние %d дн."
L["PROGRESS_HISTORY_TOOLTIP_TODAY"] = "Сегодня"
L["PROGRESS_HISTORY_TOOLTIP_DAY_AGO"] = "%d день назад"
L["PROGRESS_HISTORY_TOOLTIP_DAYS_AGO"] = "%d дн. назад"
L["PROGRESS_HISTORY_TOOLTIP_GAIN"] = "Добавлено в коллекцию: +%d"
L["PROGRESS_HISTORY_TOOLTIP_EMPTY"] = "Новых поступлений в коллекцию нет"
L["PROGRESS_HISTORY_TOOLTIP_START"] = "Собрано к началу дня: %s"
L["PROGRESS_HISTORY_TOOLTIP_TOTAL"] = "Всего собрано: %s"
L["PROGRESS_HISTORY_TOOLTIP_NO_SNAPSHOT"] = "За этот день нет данных о коллекции"
L["PROGRESS_HISTORY_TOOLTIP_HINT"] = "Обновляется при изменении количества собранных предметов декора."
L["PROGRESS_ACHIEVEMENT_CATEGORIES"] = "Категории достижений"
L["PROGRESS_DROP_CATEGORIES"] = "Категории добычи"
L["LIMITED_EVENTS_HEADER"] = "Временный декор"
L["LIMITED_EVENT_ENDS_TODAY"] = "закончится сегодня"
L["LIMITED_EVENT_ENDS_TOMORROW"] = "закончится завтра"
L["LIMITED_EVENT_ENDS_DAYS"] = "закончится через %d |4день:дня:дней;"
L["LIMITED_EVENT_TIMEWALKING"] = "Путешествия во времени: %s"
L["LIMITED_EVENT_CHAT"] = "%s %s. Не хватает предметов: %d из %d."
L["LIMITED_EVENT_CLICK_OPEN"] = "ЛКМ: показать, где получить"
L["LIMITED_EVENT_CLICK_MENU"] = "ПКМ: другие действия"
--------------------------------------------------------------------------------
-- Zone Overlay (World Map)
--------------------------------------------------------------------------------
L["ZONE_OVERLAY_VENDORS"] = "Торговцы"
L["ZONE_OVERLAY_QUESTS"] = "Задания"
L["ZONE_OVERLAY_TREASURE"] = "Охота за предметами декора"
L["ZONE_OVERLAY_COUNT"] = "Декор в этой зоне: %d"
L["ZONE_OVERLAY_BUTTON_TOOLTIP"] = "Housing Codex"
L["ZONE_OVERLAY_SHOW"] = "Показывать панель зоны"
L["ZONE_OVERLAY_PINS"] = "Метки торговцев на карте"
L["ZONE_OVERLAY_POSITION"] = "Положение панели"
L["ZONE_OVERLAY_POS_TOPLEFT"] = "Сверху слева"
L["ZONE_OVERLAY_POS_BOTTOMRIGHT"] = "Снизу справа"
L["ZONE_OVERLAY_TRANSPARENCY"] = "Непрозрачность фона"
L["ZONE_OVERLAY_INCLUDE_COLLECTED_VENDORS"] = "Показывать собранный декор у торговцев"
L["ZONE_OVERLAY_SOURCE_VENDOR"] = "(Торговец)"
L["ZONE_OVERLAY_SOURCE_VENDOR_CITY"] = "(Торговец — |cFFFF8C00%s|r)"
L["ZONE_OVERLAY_CLICK_WAYPOINT"] = "ЛКМ: установить метку"
L["ZONE_OVERLAY_CLICK_OPEN_HC"] = "ПКМ: открыть в Housing Codex"
L["ZONE_OVERLAY_PREVIEW_SIZE"] = "Размер предпросмотра"
L["ZONE_OVERLAY_SECTION_HEADER"] = "Панель зоны"
L["ZONE_OVERLAY_COLLAPSED_TOOLTIP"] = "Нажмите, чтобы увидеть декор в этой зоне."
L["VENDOR_PINS_SECTION_HEADER"] = "Метки торговцев на карте"
L["VENDOR_PINS_TRANSPARENCY"] = "Непрозрачность меток"
L["VENDOR_PINS_SCALE"] = "Размер меток"
L["VENDOR_PINS_SHOW_COMPLETED"] = "Показывать полностью собранных торговцев"
L["VENDOR_PINS_HIDE_OFF_WEEK_TIMEWALKING"] = "Скрывать торговцев вне их недели путешествий во времени"
L["VENDOR_PINS_SHOW_OTHER_FACTION"] = "Показывать торговцев другой фракции"
L["VENDOR_PIN_OTHER_FACTION_ALLIANCE"] = "Только Альянс: используйте персонажа Альянса"
L["VENDOR_PIN_OTHER_FACTION_HORDE"] = "Только Орда: используйте персонажа Орды"
L["VENDOR_TIMEWALKING_WEEK_ONLY"] = "Только в неделю путешествий во времени"
-- VENDOR_PINS_LAYER removed: custom frame levels tainted WorldMapFrame (WoWUIBugs #811)
L["OPTIONS_ZONE_OVERLAY"] = "Показывать панель зоны на карте мира"
L["OPTIONS_ZONE_OVERLAY_TOOLTIP"] = "Отображать на карте мира панель со списком доступного декора в текущей зоне"

--------------------------------------------------------------------------------
-- What's New Popup
--------------------------------------------------------------------------------
L["WHATSNEW_TITLE"] = "Что нового в Housing Codex"
L["WHATSNEW_DONT_SHOW"] = "Не показывать снова для v%s"
L["WHATSNEW_EXPLORE"] = "Посмотреть Housing Codex"

--------------------------------------------------------------------------------
-- Welcome Popup
--------------------------------------------------------------------------------
L["WELCOME_TITLE"] = "Добро пожаловать в Housing Codex"
L["WELCOME_SUBTITLE"] = "Ваш помощник в поиске декора и обустройстве дома"
L["WELCOME_START"] = "Начать обзор"
L["WELCOME_QUICK_SETUP"] = "Полезно знать"
L["WELCOME_OPEN_INSTRUCTION"] = "Аддон можно открыть командой %s или назначить клавишу в меню %s."
L["WELCOME_KEYBIND_LABEL"] = "Настройки"

--------------------------------------------------------------------------------
-- What's New: v1.5.0 feature highlights
--------------------------------------------------------------------------------
L["WHATSNEW_V150_F1_TITLE"] = "Панель прогресса"
L["WHATSNEW_V150_F1_DESC"] = "Мгновенный обзор вашей коллекции: общая статистика, данные по типам источников и категории с наибольшим прогрессом."
L["WHATSNEW_V150_F2_TITLE"] = "Отслеживание профессий"
L["WHATSNEW_V150_F2_DESC"] = "Следите за прогрессом изготовления предметов для каждой профессии с помощью специальных индикаторов."
L["WHATSNEW_V150_F3_TITLE"] = "Умная навигация"
L["WHATSNEW_V150_F3_DESC"] = "Нажмите на любую строку прогресса, чтобы мгновенно перейти к соответствующей вкладке источника."
L["WHATSNEW_V150_F4_TITLE"] = "Ссылки из списка желаемого"
L["WHATSNEW_V150_F4_DESC"] = "Делитесь предметами из списка желаемого в чате в виде активных ссылок, которые другие игроки смогут просмотреть."

--------------------------------------------------------------------------------
-- Welcome feature highlights
--------------------------------------------------------------------------------
L["WELCOME_F1_TITLE"] = "Интерактивный 3D-просмотр"
L["WELCOME_F1_DESC"] = "Вращайте декор в 3D, меняйте масштаб и размер окна просмотра."
L["WELCOME_F2_TITLE"] = "Каталог и сетка декора"
L["WELCOME_F2_DESC"] = "Просматривайте весь каталог в настраиваемой сетке с быстрым поиском и фильтрами."
L["WELCOME_F3_TITLE"] = "Источники и поиск"
L["WELCOME_F3_DESC"] = "Узнайте, где получить недостающий декор: задания, достижения, торговцы, добыча, профессии, известность и PvP."
L["WELCOME_F4_TITLE"] = "Метки декора"
L["WELCOME_F4_DESC"] = "Значок Housing Codex отмечает декор у торговцев, в сумках и в банке."
L["WELCOME_F5_TITLE"] = "Интеграция с картой"
L["WELCOME_F5_DESC"] = "Метки показывают торговцев на карте, а панель зоны — недостающий декор."
L["WELCOME_F6_TITLE"] = "Прогресс коллекции"
L["WELCOME_F6_DESC"] = "На вкладке «Прогресс» можно посмотреть, сколько декора собрано по источникам и дополнениям."

--------------------------------------------------------------------------------
-- Endeavors Panel
--------------------------------------------------------------------------------
L["ENDEAVORS_TITLE"] = "Предприятия"
L["ENDEAVORS_BAR_ABBREV"] = "П"
L["ENDEAVORS_OPTIONS"] = "Настройки предприятий"
L["ENDEAVORS_OPTIONS_TOOLTIP"] = "Настроить панель предприятий"
L["ENDEAVORS_MAX_LEVEL"] = "МАКС"
L["ENDEAVORS_PROGRESS_FORMAT"] = "Прогресс: %d / %d"
L["ENDEAVORS_YOUR_CONTRIBUTION"] = "Ваш вклад: %d"
L["ENDEAVORS_MILESTONES"] = "Этапы"
L["ENDEAVORS_OPT_SECTION_GENERAL"]  = "Общие"
L["ENDEAVORS_OPT_SECTION_HOUSE_XP"] = "Опыт дома"
L["ENDEAVORS_OPT_SECTION_ENDEAVOR"] = "Прогресс предприятия"
L["ENDEAVORS_OPT_SECTION_SIZE"]     = "Размер панели"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP"] = "Показывать полосу опыта дома"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP_TIP"] = "Показывать уровень дома и полосу опыта."
L["ENDEAVORS_OPT_SHOW_ENDEAVOR"] = "Показывать прогресс предприятия"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TIP"] = "Показывать полосу прогресса предприятия района."
L["ENDEAVORS_OPT_SHOW_XP_TEXT"] = "Опыт в числах"
L["ENDEAVORS_OPT_SHOW_XP_TEXT_TIP"] = "Отображать числовые значения на полосе опыта дома"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT"] = "Прогресс в числах"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT_TIP"] = "Отображать числовые значения на полосе прогресса предприятия"
L["ENDEAVORS_OPT_SHOW_XP_PCT"] = "Опыт в процентах"
L["ENDEAVORS_OPT_SHOW_XP_PCT_TIP"] = "Отображать проценты на полосе опыта дома"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT"] = "Прогресс в процентах"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT_TIP"] = "Отображать проценты на полосе прогресса предприятия"
L["ENDEAVORS_XP_TOOLTIP_TITLE"] = "Прогресс уровня дома"
L["ENDEAVORS_XP_TOOLTIP_LEVEL"] = "Уровень дома: %d"
L["ENDEAVORS_XP_TOOLTIP_LEVEL_MAX"] = "Уровень дома: %d (Макс.)"
L["ENDEAVORS_XP_TOOLTIP_PROGRESS"] = "Опыт: %s / %s (%d%%)"
L["ENDEAVORS_XP_TOOLTIP_AVAILABLE"] = "Доступно опыта: %s"
L["ENDEAVORS_XP_TOOLTIP_CLICK"] = "ЛКМ: открыть панель жилья"
L["ENDEAVORS_NOT_YOUR_NEIGHBORHOOD"] = "Не ваш район"
L["ENDEAVORS_VISITING"] = "В гостях"
L["ENDEAVORS_TOOLTIP_CLICK"] = "ЛКМ: открыть меню предприятий"
L["ENDEAVORS_PCT_DONE"] = "ГОТОВО"
L["OPTIONS_SECTION_ENDEAVORS"] = "Предприятия"
L["OPTIONS_ENDEAVORS_ENABLED"] = "Включить панель предприятий"
L["OPTIONS_ENDEAVORS_ENABLED_TOOLTIP"] = "Показывать панель в районах, где у вас есть дом или действует предприятие."
L["ENDEAVORS_OPT_ENABLED"] = "Включить панель предприятий"
L["ENDEAVORS_OPT_ENABLED_TIP"] = "Показывать панель в районах, где у вас есть дом или действует предприятие."
L["ENDEAVORS_COMPLETED_TIMES"] = "Завершено %d |4раз:раза:раз;"
L["ENDEAVORS_TIME_DAYS_LEFT"] = "Осталось %d |4день:дня:дней;"
L["ENDEAVORS_TIME_HOURS_LEFT"] = "Осталось %d |4час:часа:часов;"
L["ENDEAVORS_COUPONS_EARNED"] = "%s: %d/%d"
L["ENDEAVORS_OPT_SCALE_TIP"] = "Изменить масштаб панели предприятий"
L["ENDEAVORS_OPT_SCALE_SMALL"] = "Маленький"
L["ENDEAVORS_OPT_SCALE_NORMAL"] = "Обычный"
L["ENDEAVORS_OPT_SCALE_BIG"] = "Большой"
L["ENDEAVORS_MILESTONE_COMPLETED"] = "завершено"
L["ENDEAVORS_MILESTONE_INCOMPLETE"] = "[-]"

--------------------------------------------------------------------------------
-- PvP Tab
--------------------------------------------------------------------------------
L["TAB_PVP"] = "PVP"
L["TAB_PVP_DESC"] = "PvP-источники предметов декора"
L["PVP_SEARCH_PLACEHOLDER"] = "Поиск PvP-источников или предметов..."
L["PVP_FILTER_ALL"] = "Все"
L["PVP_FILTER_INCOMPLETE"] = "Не собрано"
L["PVP_FILTER_COMPLETE"] = "Собрано"
L["PVP_CATEGORY_ACHIEVEMENTS"] = "Достижения"
L["PVP_CATEGORY_VENDORS"] = "Торговцы"
L["PVP_CATEGORY_DROPS"] = "Добыча"
L["PVP_EMPTY_NO_SOURCES"] = "PvP-источники не найдены"
L["PVP_EMPTY_NO_SOURCES_DESC"] = "Данные о PvP могут быть недоступны"
L["PVP_SELECT_CATEGORY"] = "Выберите категорию"
L["PVP_EMPTY_NO_RESULTS"] = "Нет PvP-источников, соответствующих текущим фильтрам"
L["SETTINGS_CATEGORY_NAME"] = "Housing |cffFB7104Codex|r"

--------------------------------------------------------------------------------
-- Renown Tab
--------------------------------------------------------------------------------
L["TAB_RENOWN"] = "ИЗВЕСТНОСТЬ"
L["TAB_RENOWN_DESC"] = "Источники декора за репутацию"
L["RENOWN_SEARCH_PLACEHOLDER"] = "Фракции, торговцы, зоны, предметы..."
L["RENOWN_FILTER_ALL"] = "Все"
L["RENOWN_FILTER_INCOMPLETE"] = "Не все собрано"
L["RENOWN_FILTER_COMPLETE"] = "Все собрано"
L["RENOWN_LOCKED"] = "Еще не открыто"
L["RENOWN_REQUIRED"] = "Требуется: %s"
L["RENOWN_REP_MET"] = "Требование к репутации выполнено"
L["RENOWN_CURRENTLY_AT"] = "текущий уровень: "
L["RENOWN_NEEDS_ALLIANCE"] = "Требуется персонаж Альянса"
L["RENOWN_NEEDS_HORDE"] = "Требуется персонаж Орды"
L["RENOWN_WAYPOINT_VENDOR"] = "%s (%s)"
L["RENOWN_PROGRESS_FORMAT"] = "%d/%d"
L["RENOWN_RANK_FORMAT"] = "Ранг %d"
L["RENOWN_STANDING_ALLY"] = "Союзник"
L["RENOWN_STANDING_FRIEND"] = "Друг"
L["RENOWN_STANDING_GOOD_FRIEND"] = "Почтенный друг"
L["RENOWN_FACTION_UNKNOWN_FORMAT"] = "Фракция №%d"
L["RENOWN_SELECT_EXPANSION"] = "Выберите дополнение"
L["RENOWN_EMPTY_NO_RESULTS"] = "Нет фракций, подходящих под фильтры"
L["RENOWN_EMPTY_NO_DATA"] = "Загрузка данных о репутации..."

--------------------------------------------------------------------------------
-- Game Entity Names (drop sources, encounter names, treasure locations)
-- Translators: copy this block to your locale file, change the values.
-- These names appear in the Drops tab and PvP tab source lists.
--------------------------------------------------------------------------------
local SN = addon.sourceNameLocale

-- Drops
SN["Home: Grift the Griftah"] = "Дом: перехитрить Грифта"
SN["Knock-off Amani"] = "Поддельные товары амани"
SN["Arcanostorage Sphere"] = "Сфера магического хранения"
SN["BlizzCon 2026 Twitch / YouTube reward (4 hours; claim to unlock extra copies)"] = "Награда за просмотр BlizzCon 2026 на Twitch / YouTube (4 часа; получите, чтобы открыть дополнительные копии)"
SN["BlizzCon 2026 in-game goodies"] = "Внутриигровые подарки BlizzCon 2026"
SN["Brewfest (seasonal event)"] = "Хмельной фестиваль (сезонное событие)"
SN["Hallow's End (seasonal event)"] = "Тыквовин (сезонное событие)"
SN["Feast of Winter Veil (seasonal event)"] = "Зимний Покров (сезонное событие)"
SN["Click Greatfeather Pepe on the cart (Ironforge or Orgrimmar)"] = "Пепе Большое Перо (Зимний Покров)\nНажмите на Пепе на повозке в Стальгорне или Оргриммаре."
SN["Hallow's End vendors"] = "Торговцы Тыквовина"
SN["Darkshore Rares"] = "Редкие противники: Темные берега"
SN["Delve Treasure Chests"] = "Сундуки с сокровищами из вылазок"
SN["D&D: World of Warcraft bonus"] = "Бонус D&D: World of Warcraft"
SN["Delves"] = "Вылазки"
SN["Diablo 2 expansion bonus"] = "Бонус за дополнение Diablo II"
SN["Diablo 4 pre-order"] = "Предзаказ Diablo IV"
SN["Fanta x Warcraft collab"] = "Коллаборация Fanta и Warcraft"
SN["Grimtide Decor Pack"] = "Набор декора Мрачного прилива"
SN["Highmountain Tauren Paragon Chest"] = "Сундук идеала тауренов Крутогорья"
SN["In-game shop"] = "Внутриигровой магазин"
SN["Large Starter Decor Pack"] = "Крупный стартовый набор декора"
SN["Login Reward (Midnight)"] = "Награда за вход (Midnight)"
SN["Lush Garden Decor Pack"] = "Набор декора «Роскошный сад»"
SN["Lush Garden Decor Pack 2"] = "Набор декора «Роскошный сад» 2"
SN["Midnight Delves"] = "Вылазки: Midnight"
SN["Pepe (neighborhood billboard)"] = "Пепе (доска объявлений района)"
SN["Pinterest London IRL quest"] = "Задание Pinterest в реальном мире в Лондоне"
SN["Ral'kala"] = "Рал'кала"
SN["Roofus charity pet (The Roofus Pack)"] = "Благотворительный питомец Roofus (набор Roofus)"
SN["Rotmire"] = "Гнилотоп"
SN["Self-Assembling Homeware Kit (Mechagon)"] = "Самособирающийся хозяйственный набор (Мехагон)"
SN["Shadowmoon Valley (Draenor) Missives"] = "Донесения: Долина Призрачной Луны (Дренор)"
SN["Shop"] = "Магазин"
SN["Small Starter Decor Pack"] = "Малый стартовый набор декора"
SN["Spring Blossom Decor Pack"] = "Набор декора «Весенние цветы»"
SN["Spring Blossom Decor Pack 2"] = "Набор декора «Весенние цветы» 2"
SN["Strange Recycling Requisition (Mechagon)"] = "Странное вторичное сырье (Мехагон)"
SN["Theater Troupe event chest (Isle of Dorn)"] = "Сундук события «Театральная труппа» (Остров Дорн)"
SN["timewalking.blizzard.com (Dec 8, 2026 – Jan 5, 2027)"] = "timewalking.blizzard.com (08.12.2026 – 05.01.2027)"
SN["Talebound store"] = "Магазин «Отзвуков мифов»"
SN["Twitch Drop"] = "Twitch Drop"
SN["Undermine Jobs"] = "Работа в Нижней Шахте"
SN["Victorious Stormarion Cache"] = "Тайник штормарионского победителя"
SN["Zillow & Warcraft collab"] = "Коллаборация Zillow и Warcraft"
SN["Zillow for Warcraft Promotion"] = "Промо-акция «Zillow for Warcraft»"

-- Encounters (bosses)
SN["Advisor Melandrus (Court of Stars)"] = "Советник Меландр (Квартал Звезд)"
SN["Avatar of Sethraliss (Temple of Sethraliss)"] = "Аватара Сетралисс (Храм Сетралисс)"
SN["Belo'ren, Child of Al'ar"] = "Бело'рен Дитя Ал'ара"
SN["Charonus (Voidscar Arena)"] = "Харон (Арена Шрама Бездны)"
SN["Chimaerus the Undreamt God"] = "Химерий Неприснившийся Бог"
SN["Cordana Felsong (Vault of the Wardens)"] = "Кордана Оскверненная Песнь (Казематы Стражей)"
SN["Crown of the Cosmos (The Voidspire)"] = "Корона космоса (Шпиль Бездны)"
SN["Dargrul the Underking"] = "Король подземелий Даргрул"
SN["Dazar, The First King (Kings' Rest)"] = "Дазар, первый король (Гробница королей)"
SN["Degentrius (Magisters' Terrace)"] = "Дегентрий (Терраса Магистров)"
SN["Echo of Doragosa (Algeth'ar Academy)"] = "Эхо Дорагосы (Академия Алгет'ар)"
SN["Emperor Dagran Thaurissan (Blackrock Depths)"] = "Император Дагран Тауриссан (Глубины Черной горы)"
SN["Entombed Sentinels (The Venomous Abyss)"] = "Погребенные стражи (Отравленная бездна)"
SN["Fallen-King Salhadaar (The Voidspire)"] = "Павший король Салхадаар (Шпиль Бездны)"
SN["Garrosh Hellscream (Siege of Orgrimmar)"] = "Гаррош Адский Крик (Осада Оргриммара)"
SN["Goldie Baronbottom (Cinderbrew Meadery)"] = "Голди Барондон (Искроварня)"
SN["Harlan Sweete (Freehold)"] = "Красавчик Харлан (Вольная Гавань)"
SN["High Sage Viryx (Skyreach)"] = "Высший мудрец Вирикс (Небесный Путь)"
SN["Imperator Averzian (The Voidspire)"] = "Император Аверзиан (Шпиль Бездны)"
SN["Keristrasza (The Nexus)"] = "Керистраза (Нексус)"
SN["King Mechagon"] = "Король Мехагон"
SN["Kyrakka and Erkhart Stormvein"] = "Киракка и Эркхарт Кровь Бури"
SN["L'ura (The Seat of the Triumvirate)"] = "Л'ура (Престол Триумвирата)"
SN["Lightblinded Vanguard"] = "Ослепленный авангард"
SN["Lithiel Cinderfury (Murder Row)"] = "Литиэль Пепельная Ярость (Закоулок душегубов)"
SN["Lord Godfrey (Shadowfang Keep)"] = "Лорд Годфри (Крепость Темного Клыка)"
SN["Lothraxion (Nexus-Point Xenas)"] = "Лотраксион (Узел Нексуса Зенас)"
SN["Midnight Falls (March on Quel'Danas)"] = "Торжество Полуночи (Марш на Кель'Данас)"
SN["Nalorakk"] = "Налоракк"
SN["Nek'zali the Soulcoiler (The Venomous Abyss)"] = "Нек'зали Душительница Душ (Отравленная бездна)"
SN["Nymrissa Wavecaller (The Tidebound Grotto)"] = "Нимрисса Волногон (Приливный грот)"
SN["Prioress Murrpray (Priory of the Sacred Flame)"] = "Настоятельница Муррпрэй (Приорат Священного Пламени)"
SN["Rak'tul, Vessel of Souls"] = "Рак'тул Сосуд Душ"
SN["Scourgelord Tyrannus (Pit of Saron)"] = "Повелитель Плети Тираний (Яма Сарона)"
SN["Sha of Doubt (Temple of the Jade Serpent)"] = "Ша Сомнения (Храм Нефритовой Змеи)"
SN["Shade of Xavius (Darkheart Thicket)"] = "Тень Ксавия (Чаща Темного Сердца)"
SN["Skulloc (Iron Docks)"] = "Черепон (Железные доки)"
SN["Yalnu (The Everbloom)"] = "Йалну (Вечное Цветение)"
SN["Spellblade Aluriel (The Nighthold)"] = "Заклинательница клинков Алуриэль (Цитадель Ночи)"
SN["Sszorak (The Venomous Abyss)"] = "Ссзорак (Отравленная бездна)"
SN["Teron'gor"] = "Терон'кров"
SN["The Coiled Altar (The Venomous Abyss)"] = "Спиральный алтарь (Отравленная бездна)"
SN["The Darkness"] = "Тьма"
SN["The Lost Explorers (The Venomous Abyss)"] = "Потерявшиеся исследователи (Отравленная бездна)"
SN["The Restless Cabal"] = "Неусыпный Совет"
SN["The Restless Heart"] = "Неупокоенное сердце"
SN["The Twin Fangs (The Venomous Abyss)"] = "Два Клыка (Отравленная бездна)"
SN["The Unbinding of Kith'ix"] = "Освобождение Кит'икса"
SN["The Labyrinth of Kindo'jan"] = "Лабиринт Киндо'джана"
SN["Argus treasure chests (Krokuun, Eredath, Antoran Wastes)"] = "Сундуки с сокровищами Аргуса\nКрокуун (Эредарские военные припасы)\nЭредат (Древний эредарский тайник)\nПустоши Анторуса (Военные припасы Легиона)"
SN["Ula'tek (Heroic, The Venomous Abyss)"] = "Ула'тек (героический, Отравленная бездна)"
SN["Ula'tek (Mythic, The Venomous Abyss)"] = "Ула'тек (эпохальный, Отравленная бездна)"
SN["Ula'tek (Raid Finder/Normal, The Venomous Abyss)"] = "Ула'тек (поиск рейда/обычный, Отравленная бездна)"
SN["Ula'tek (The Venomous Abyss)"] = "Ула'тек (Отравленная бездна)"
SN["Vaelgor & Ezzorak"] = "Ваэлгор и Эззорак"
SN["Vanessa VanCleef"] = "Ванесса ван Клиф"
SN["Vashnik the Malignant (The Venomous Abyss)"] = "Вашник Тлетворный (Отравленная бездна)"
SN["Viz'aduum the Watcher (Karazhan)"] = "Виз'адуум Всевидящий (Возвращение в Каражан)"
SN["Vol'zith the Whisperer (Shrine of the Storm)"] = "Вол'зит Шепчущая (Святилище Штормов)"
SN["Vorasius (The Voidspire)"] = "Ненасытникус (Шпиль Бездны)"
SN["Warlord Sargha (Neltharus)"] = "Полководец Сарга (Нелтарий)"
SN["Warlord Zaela"] = "Полководец Зела"
SN["Ziekket (The Blinding Vale)"] = "Зиккет (Слепящая долина)"

-- Treasures
SN["Crumbling Urn (The Coiled Isle)"] = "Хрупкая урна (Спиральный остров)"
SN["Forgotten Treasure (The Coiled Isle)"] = "Забытое сокровище (Спиральный остров)"
SN["Glimmering Treasure Chest"] = "Сверкающий сундук с сокровищами"
SN["Golden Cloud Serpent Treasure Chest (Jade Forest)"] = "Золотой сундук облачного змея (Нефритовый лес)"
SN["Malignant Chest (Voidstorm)"] = "Тлетворный сундук (Буря Бездны)"
SN["Stellar Stash (Slayer's Rise)"] = "Звездный тайник (Зубец убийцы)"
SN["Stinking Vessel (The Coiled Isle)"] = "Вонючий сосуд (Спиральный остров)"
SN["Stone Vat (Eversong Woods)"] = "Каменный чан (Леса Вечной Песни)"
SN["Undermine"] = "Нижняя Шахта"
SN["Venomjade Necklace (The Coiled Isle)"] = "Ожерелье из ядовитого нефрита (Спиральный остров)"
SN["Zul'jan's Strongbox (Altar of Fangs)"] = "Сейф Зул'джана (Алтарь Клыков)"

-- Recipe sources (Professions tab)
SN["Construct V'anore"] = "Голем В'аноре"
SN["Jan'sari the Watchful"] = "Джан'сари Внимательная"
SN["Lillistrasza"] = "Лиллистраза"
SN["Murik, Rokkutuk, Lontupit"] = "Мурик, Роккутук, Лонтупит"
SN["Navigator Otoola"] = "Штурман Отула"
SN["Second Mate Sluggs"] = "Вторая помощница Склизз"
SN["Thalassian Recipe in a Bottle"] = "Талассийский рецепт в бутылке"

-- Manual quest title translations (quests without quest IDs)
local QT = addon.questTitleLocale

-- Keybinding globals (deferred from Init.lua — WoW resolves these lazily when Keybindings UI opens)
BINDING_HEADER_HCODEX = L["KEYBIND_HEADER"]
BINDING_NAME_HOUSINGCODEX_TOGGLE = L["KEYBIND_TOGGLE"]

-- World of Warcraft: Forever purchase sources
SN["BlizzCon 2026 login reward"] = "Награда за вход во время BlizzCon 2026"
SN["World of Warcraft: Forever - Skyborne packs"] = "World of Warcraft: Forever - наборы Skyborne"
SN["Warcraft Forever Collection / Collector's Edition"] = "Warcraft Forever Collection / Коллекционное издание"
