--[[
    Housing Codex - zhCN.lua
    Simplified Chinese localization
]]

if GetLocale() ~= "zhCN" then return end

local _, addon = ...
local L = addon.L

--------------------------------------------------------------------------------
-- General
--------------------------------------------------------------------------------
L["ADDON_NAME"] = "Housing Codex"
L["KEYBIND_HEADER"] = "|cffffd100Housing|r |cffff8000Codex|r"
L["KEYBIND_TOGGLE"] = "显示或隐藏 |cffff8000Housing Codex|r 窗口"
L["LOADING_DATA"] = "正在加载装饰数据..."
L["LOADED_MESSAGE"] = "已收集 |cFF88EE88%.1f%%|r 的装饰。输入 |cFF88BBFF/hc|r 打开主窗口。"
L["COMBAT_LOCKDOWN_MESSAGE"] = "战斗中无法打开界面"

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------
L["TAB_DECOR"] = "装饰"
L["TAB_QUESTS"] = "任务"
L["TAB_ACHIEVEMENTS"] = "成就"
L["TAB_VENDORS"] = "商人"
L["TAB_DROPS"] = "掉落"
L["TAB_PROFESSIONS"] = "专业"
L["TAB_DECOR_DESC"] = "浏览和搜索所有住宅装饰"
L["TAB_QUESTS_DESC"] = "查看哪些任务会奖励装饰"
L["TAB_ACHIEVEMENTS_DESC"] = "查看哪些成就会奖励装饰"
L["TAB_VENDORS_DESC"] = "查找出售装饰的商人"
L["TAB_DROPS_DESC"] = "查看装饰的掉落来源"
L["TAB_PROFESSIONS_DESC"] = "查看可通过专业技能制作的装饰"

--------------------------------------------------------------------------------
-- Search & Filters
--------------------------------------------------------------------------------
L["SEARCH_PLACEHOLDER"] = "搜索..."
L["FILTER_COLLECTED"] = "已收集"
L["FILTER_NOT_COLLECTED"] = "未收集"
L["FILTER_TRACKABLE"] = "仅显示可追踪的物品"
L["FILTER_NOT_TRACKABLE"] = "不可追踪"
L["FILTER_TRACKABLE_HEADER"] = "追踪条件"
L["FILTER_TRACKABLE_ALL"] = "全部"
L["FILTER_INDOORS"] = "室内"
L["FILTER_OUTDOORS"] = "室外"
L["FILTER_DYEABLE"] = "可染色"
L["FILTER_FIRST_ACQUISITION"] = "收集奖励"
L["FILTER_BUYABLE"] = "可再次购买" -- 12.2 only: hidden on earlier clients
L["FILTER_WISHLIST_ONLY"] = "仅显示愿望清单中的物品"
L["FILTER_ALL_PLACED"] = "没有剩余可摆放"
L["FILTER_ALL_PLACED_TOOLTIP"] = "仅显示你拥有且每一件都已摆放的装饰品，也就是没有剩余可用的装饰品。\n\n仅在勾选“%s”时有效。"
L["FILTER_PROMO_ONLY"] = "仅显示推广活动物品"
L["FILTER_HIDE_SHOP_ITEMS"] = "隐藏商城物品"
L["FILTER_CURRENCY_HEADER"] = "货币"
L["FILTER_ALL_CURRENCIES"] = "所有货币"
L["FILTER_NO_CURRENCIES"] = "未找到货币"
L["FILTER_ADDED_PATCH_HEADER"] = "加入版本"
L["FILTER_NO_PATCHES"] = "未找到可选版本"
L["FILTERS"] = "筛选"
L["CHECK_ALL"] = "全选"
L["UNCHECK_ALL"] = "取消全选"

--------------------------------------------------------------------------------
-- Toolbar
--------------------------------------------------------------------------------
L["SIZE_LABEL"] = "尺寸："
L["SORT_BY_LABEL"] = "排序方式"

--------------------------------------------------------------------------------
-- Sort
--------------------------------------------------------------------------------
L["SORT_NEWEST"] = "最新加入"
L["SORT_ALPHABETICAL"] = "字母顺序"
L["SORT_SIZE"] = "尺寸"
L["SORT_QUANTITY"] = "拥有数量"
L["SORT_PLACED"] = "放置数量"
L["SORT_NEWEST_TIP"] = "按加入时间从新到旧排列"
L["SORT_ALPHABETICAL_TIP"] = "按字母顺序排序（A 到 Z）"
L["SORT_SIZE_TIP"] = "按尺寸从大到小排列（超大到微小）"
L["SORT_QUANTITY_TIP"] = "按拥有数量从多到少排列"
L["SORT_PLACED_TIP"] = "按住宅中已放置的数量从多到少排列"
-- 12.2 only: hidden on earlier clients (addon:IsSortTypeSupported)
L["SORT_COLLECTED"] = "收集日期"
L["SORT_EXPANSION"] = "资料片"
L["SORT_BUDGET"] = "装饰预算"
L["SORT_COLLECTED_TIP"] = "按收集装饰的日期排列"
L["SORT_EXPANSION_TIP"] = "按装饰所属的资料片排列"
L["SORT_BUDGET_TIP"] = "按放置时占用的装饰预算排列"

--------------------------------------------------------------------------------
-- Result Count & Empty State
--------------------------------------------------------------------------------
L["RESULT_COUNT_ALL"] = "显示 %d 件物品"
L["RESULT_COUNT_FILTERED"] = "显示 %d/%d 件"
L["RESULT_COUNT_TOOLTIP_UNIQUE"] = "已收集的装饰种类：%d / %d（%.1f%%）"
L["RESULT_COUNT_TOOLTIP_ROOMS"] = "已解锁房间：%d / %d"
L["RESULT_COUNT_TOOLTIP_OWNED"] = "拥有的装饰总数：%d"
L["RESULT_COUNT_TOOLTIP_TOTAL"] = "物品总数：%d（装饰 %d 件，房间 %d 间）"
L["EMPTY_STATE_MESSAGE"] = "没有物品符合你的筛选条件"
L["RESET_FILTERS"] = "重置筛选"

--------------------------------------------------------------------------------
-- Category Navigation
--------------------------------------------------------------------------------
L["CATEGORY_ALL"] = "全部"
L["CATEGORY_BACK"] = "返回"
L["CATEGORY_ALL_IN"] = "所有 %s"

--------------------------------------------------------------------------------
-- Details Panel
--------------------------------------------------------------------------------
L["DETAILS_NO_SELECTION"] = "请选择一件物品"
L["DETAILS_OWNED"] = "已拥有：%d"
L["DETAILS_PLACED"] = "已放置：%d"
L["DETAILS_NOT_OWNED"] = "未拥有"
L["DETAILS_COLLECTED"] = "收集日期" -- 12.2 only: hidden on earlier clients
L["DETAILS_SIZE"] = "尺寸："
L["DETAILS_PLACE"] = "放置位置："
L["DETAILS_ADDED_PATCH"] = "加入版本："
L["DETAILS_DYEABLE"] = "可染色"
L["DETAILS_NOT_DYEABLE"] = "不可染色"
L["DETAILS_SOURCE_UNKNOWN"] = "来源未知"
L["DETAILS_SOURCE_CATEGORY"] = "类别"
L["DETAILS_SOURCE_VENDOR"] = "商人"
L["DETAILS_SOURCE_ZONE"] = "区域"
L["DETAILS_SOURCE_COST"] = "花费"
L["VENDOR_GATE_REWARD_LINE"] = "完成成就%s可获得第一件。之后可向此商人购买更多。"
L["VENDOR_GATE_REQUIRED_LINE"] = "完成成就%s后，才能向此商人购买该物品。"
L["VENDOR_GATE_CLICK_HINT"] = "点击追踪或取消追踪此成就。按住 Shift 点击可将成就链接插入聊天框。"
L["VENDOR_ROW_GATE_REWARD"] = "未完成的成就“%s”\n完成后可获得第一件。"
L["VENDOR_ROW_GATE_REQUIRED"] = "未完成的成就“%s”\n购买前需要完成此成就。"
L["SOURCE_PROMOTIONAL"] = "推广活动"
L["TOOLTIP_PROMO_DECOR"] = "推广活动装饰物品"
L["TILE_BADGE_PROMO"] = "推广"
L["UNKNOWN"] = "未知"
L["LABEL_SEPARATOR"] = "："

-- Size names
L["SIZE_TINY"] = "微小"
L["SIZE_SMALL"] = "小号"
L["SIZE_MEDIUM"] = "中号"
L["SIZE_LARGE"] = "大号"
L["SIZE_HUGE"] = "超大"

-- Placement types
L["PLACEMENT_IN"] = "室内"
L["PLACEMENT_OUT"] = "室外"

--------------------------------------------------------------------------------
-- Wishlist
--------------------------------------------------------------------------------
L["WISHLIST_ADD"] = "添加到愿望清单"
L["WISHLIST_REMOVE"] = "从愿望清单中移除"
L["WISHLIST_ADDED"] = "已添加到愿望清单：%s"
L["WISHLIST_REMOVED"] = "已从愿望清单移除：%s"
L["WISHLIST_BUTTON"] = "愿望清单"
L["WISHLIST_BUTTON_TOOLTIP"] = "查看你的愿望清单"
L["CODEX_BUTTON"] = "HOUSING CODEX"
L["CODEX_BUTTON_TOOLTIP"] = "返回主界面"
L["WISHLIST_TITLE"] = "愿望清单"
L["WISHLIST_EMPTY"] = "你的愿望清单是空的"
L["WISHLIST_EMPTY_DESC"] = "在“装饰”或“任务”标签页中点击星形图标，即可将物品加入愿望清单。"
L["WISHLIST_SHIFT_CLICK"] = "按住 Shift 点击可将此物品移出愿望清单"

--------------------------------------------------------------------------------
-- Actions
--------------------------------------------------------------------------------
L["ACTION_TRACK"] = "追踪"
L["ACTION_UNTRACK"] = "取消追踪"
L["ACTION_LINK"] = "链接"
L["ACTION_TRACK_TOOLTIP"] = "在目标追踪器中追踪此物品"
L["ACTION_UNTRACK_TOOLTIP"] = "停止追踪此物品"
L["ACTION_TRACK_DISABLED_TOOLTIP"] = "此物品无法追踪"
L["ACTION_LINK_TOOLTIP"] = "将物品链接插入聊天框"
L["ACTION_LINK_TOOLTIP_RIGHTCLICK"] = "右键点击：复制 Wowhead 链接"
L["TRACKING_ERROR_MAX"] = "已达到可追踪物品数量上限"
L["TRACKING_ERROR_UNTRACKABLE"] = "此物品无法追踪"
L["TRACKING_STARTED"] = "正在追踪：%s"
L["TRACKING_STOPPED"] = "已停止追踪：%s"
L["TOOLTIP_SHIFT_CLICK_TRACK"] = "按住 Shift 点击可追踪"
L["TOOLTIP_SHIFT_CLICK_UNTRACK"] = "按住 Shift 点击可取消追踪"
L["TRACKING_ERROR_GENERIC"] = "追踪失败"
L["LINK_ERROR"] = "无法创建物品链接"
L["LINK_INSERTED"] = "链接已插入聊天框"

--------------------------------------------------------------------------------
-- Preview
--------------------------------------------------------------------------------
L["PREVIEW_NO_MODEL"] = "没有可用的 3D 模型"
L["PREVIEW_NO_SELECTION"] = "选择一件物品进行预览"
L["PREVIEW_ERROR"] = "模型加载失败"
L["PREVIEW_NOT_IN_CATALOG"] = "尚未加入住宅目录"

--------------------------------------------------------------------------------
-- Settings (WoW Native Settings UI)
--------------------------------------------------------------------------------
L["OPTIONS_SECTION_DISPLAY"] = "显示"
L["OPTIONS_SECTION_MAP_NAV"] = "地图与导航"
L["OPTIONS_SECTION_VENDOR"] = "商人"
L["OPTIONS_SHOW_COLLECTED"] = "在物品格上显示数量"
L["OPTIONS_SHOW_COLLECTED_TOOLTIP"] = "在每个物品格上显示已拥有和已放置的数量。"
L["OPTIONS_SHOW_MINIMAP"] = "显示小地图按钮"
L["OPTIONS_SHOW_MINIMAP_TOOLTIP"] = "在小地图上显示 Housing Codex 按钮"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS"] = "在聊天中提示限时装饰"
L["OPTIONS_ANNOUNCE_LIMITED_EVENTS_TOOLTIP"] = "登录时，如果节日或时空漫游周正在进行且你尚未集齐相关装饰，则在聊天中显示一行提示。每个活动只提示一次。"
L["OPTIONS_VENDOR_INDICATORS"] = "标记商人出售的装饰"
L["OPTIONS_VENDOR_INDICATORS_TOOLTIP"] = "在商人出售的装饰上显示 Housing Codex 图标。"
L["OPTIONS_VENDOR_OWNED_CHECKMARK"] = "为已拥有的装饰打勾"
L["OPTIONS_VENDOR_OWNED_CHECKMARK_TOOLTIP"] = "在商人出售的装饰中，用绿色对勾标记你已拥有的装饰。"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER"] = "按专业筛选银月城商人"
L["OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER_TOOLTIP"] = "在银月城的专业商人中，仅显示与当前角色已学专业对应的商人。"
L["OPTIONS_SECTION_CONTAINERS"] = "背包与银行"
L["OPTIONS_CONTAINER_INDICATORS"] = "标记背包和银行中的装饰"
L["OPTIONS_CONTAINER_INDICATORS_TOOLTIP"] = "在背包和银行中的装饰上显示 Housing Codex 图标。"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK"] = "为已拥有的装饰打勾"
L["OPTIONS_CONTAINER_OWNED_CHECKMARK_TOOLTIP"] = "在背包和银行中，用绿色对勾标记你已拥有的装饰。"
L["OPTIONS_VENDOR_MAP_PINS"] = "显示商人地图标记"
L["OPTIONS_VENDOR_MAP_PINS_TOOLTIP"] = "在世界地图上显示包含收集进度的商人标记"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS"] = "寻宝时自动设置路径点"
L["OPTIONS_TREASURE_HUNT_WAYPOINTS_TOOLTIP"] = "在住宅区接取装饰寻宝任务时，自动在地图上设置路径点。"
L["OPTIONS_USE_TOMTOM"] = "使用 TomTom 设置路径点"
L["OPTIONS_USE_TOMTOM_TOOLTIP"] = "安装 TomTom 后，使用其路径点代替游戏自带的地图标记。"
L["OPTIONS_USE_TOMTOM_NOT_INSTALLED"] = "使用 TomTom 设置路径点（未安装）"
L["OPTIONS_AUTO_ROTATE_PREVIEW"] = "自动旋转 3D 预览"
L["OPTIONS_AUTO_ROTATE_PREVIEW_TOOLTIP"] = "在预览面板和愿望清单中缓慢旋转 3D 模型。"
L["OPTIONS_RESET_WINDOW"] = "重置窗口"
L["OPTIONS_RESET_WINDOW_TOOLTIP"] = "重置窗口位置和大小"
L["OPTIONS_SHOW_WELCOME"] = "欢迎屏幕"
L["OPTIONS_SHOW_WELCOME_TOOLTIP"] = "显示欢迎屏幕"
L["OPTIONS_SEE_HIDDEN_ITEMS"] = "查看隐藏物品"
L["OPTIONS_SEE_HIDDEN_ITEMS_TOOLTIP"] = "查看并恢复已从 Housing Codex 列表中隐藏的物品"
L["OPTIONS_REPORT_ISSUE"] = "报告问题"
L["OPTIONS_REPORT_ISSUE_TOOLTIP"] = "复制 GitHub 上 Housing Codex 问题跟踪页面的链接"
L["OPTIONS_COMMAND_HELP"] = "/hc help"
L["OPTIONS_COMMAND_HELP_TOOLTIP_TITLE"] = "斜杠命令帮助"
L["OPTIONS_COMMAND_HELP_TOOLTIP_DESC"] = "在聊天框中列出 Housing Codex 的窗口操作和故障排除命令。"
L["SIZE_RESET"] = "窗口大小已重置为默认值。"

L["OPTIONS_SECTION_KEYBIND"] = "按键绑定"
L["OPTIONS_SECTION_TROUBLESHOOTING"] = "故障排除与调试"
L["OPTIONS_DISABLE_CUSTOM_FONT"] = "禁用自定义字体"
L["OPTIONS_ENABLE_CUSTOM_FONT"] = "启用自定义字体"
L["OPTIONS_DISABLE_CUSTOM_FONT_TOOLTIP"] = "如果自定义字体导致字符缺失或可读性问题，请使用此选项。Housing Codex 的开发和测试均使用内置自定义字体；不支持替换为其他字体。"
L["OPTIONS_CUSTOM_FONT_CONFIRM"] = "%s？\n\n%s"
L["OPTIONS_TOGGLE_KEYBIND"] = "显示或隐藏窗口："
L["OPTIONS_NOT_BOUND"] = "未绑定"
L["OPTIONS_PRESS_KEY"] = "请按一个键..."
L["OPTIONS_UNBIND_TOOLTIP"] = "右键点击取消绑定"
L["OPTIONS_KEYBIND_HINT"] = "点击设置按键，右键点击清除绑定，按 Esc 取消。"
L["OPTIONS_KEYBIND_CONFLICT"] = "“%s”已被绑定到“%s”。\n\n是否要将其重新分配给 Housing Codex？"
L["OPTIONS_KEYBIND_FAILED"] = "游戏未接受此次更改，你的快捷键保持不变。"
L["OPTIONS_KEYBIND_RESTORE_FAILED"] = "游戏未接受此次更改，且无法恢复原来的快捷键。请检查按键绑定设置。"

--------------------------------------------------------------------------------
-- Slash Command Help
--------------------------------------------------------------------------------
L["HELP_TITLE"] = "Housing Codex 命令："
L["HELP_ALIASES"] = "别名：/hcodex、/housingcodex"
L["HELP_TOGGLE"] = "/hc - 显示或隐藏主窗口"
L["HELP_SETTINGS"] = "/hc settings/options - 打开设置"
L["HELP_RESET"] = "/hc reset - 重置窗口位置"
L["HELP_RETRY"] = "/hc retry/reload - 重试加载数据"
L["HELP_HELP"] = "/hc help/? - 显示此帮助"
L["HELP_FONT"] = "/hc font - 切换 Housing Codex 自定义字体"
L["HELP_VERSION"] = "/hc version - 显示插件版本"
L["VERSION_FORMAT"] = "版本 %s"

--------------------------------------------------------------------------------
-- Slash Commands
--------------------------------------------------------------------------------
L["SETTINGS_NOT_AVAILABLE"] = "设置暂不可用"
L["RETRYING_DATA_LOAD"] = "正在重新加载数据..."
L["EVENT_TRACE_LOG_CLEARED"] = "事件追踪日志已清除"
L["DEBUG_MODE_STATUS"] = "调试模式：%s"
L["FONT_MODE_STATUS"] = "自定义字体：%s"
L["DEBUG_ON"] = "开启"
L["DEBUG_OFF"] = "关闭"
L["DATA_NOT_LOADED"] = "数据尚未加载"
L["INSPECT_FOUND"] = "找到：%s（ID：%d）"
L["INSPECT_NOT_FOUND"] = "未找到与 %s 匹配的物品"
L["MAIN_WINDOW_NOT_AVAILABLE"] = "主窗口暂不可用"
L["POSITION_RESET"] = "窗口已移回屏幕中央"

--------------------------------------------------------------------------------
-- Errors
--------------------------------------------------------------------------------
L["ERROR_API_UNAVAILABLE"] = "住宅 API 不可用"
L["ERROR_LOAD_FAILED"] = "多次尝试后仍未能加载住宅数据。使用 /hc retry 重试。"
L["ERROR_LOAD_FAILED_SHORT"] = "加载数据失败。使用 /hc retry 重试"
L["ERROR_LOAD_FAILED_REASON"] = "原因：%s"
L["LOAD_DIAGNOSTICS"] = "报告问题时请附上：%s"
L["CATALOG_LOAD_NOTES"] = "加载目录时已跳过部分条目：%s"
L["LOAD_REASON_SERVICE_DISABLED"] = "此角色当前无法使用住宅功能"
L["LOAD_REASON_SEARCHER_UNAVAILABLE"] = "无法启动目录搜索"
L["LOAD_REASON_SEARCH_TIMEOUT"] = "住宅目录未及时响应"
L["LOAD_REASON_NO_ENTRIES"] = "住宅目录未返回任何物品"
L["LOAD_REASON_BUILD_ERROR"] = "Lua 错误导致加载中断"

--------------------------------------------------------------------------------
-- LDB (LibDataBroker)
--------------------------------------------------------------------------------
L["LDB_TOOLTIP_LEFT"] = "|cffffffff左键点击|r显示或隐藏主窗口"
L["LDB_TOOLTIP_RIGHT"] = "|cffffffff右键点击|r打开设置"
L["LDB_TOOLTIP_ALT"] = "|cffffffff按住 Alt 点击|r设置显示内容"
L["LDB_POPUP_TITLE"] = "信息显示"
L["LDB_TOOLTIP_DECOR_HEADER"] = "收集统计"
L["LDB_POPUP_UNIQUE"] = "装饰种类"
L["LDB_POPUP_ROOMS"] = "已解锁房间"
L["LDB_POPUP_TOTAL_OWNED"] = "拥有总数（含重复）"
L["LDB_POPUP_TOTAL_ITEMS"] = "物品总数"
L["LDB_POPUP_PERCENT"] = "收集进度 %"
L["LDB_TOOLTIP_WISHLIST"] = "愿望清单"
L["LDB_TOOLTIP_WISHLIST_COUNT"] = "%d"
L["LDB_TOOLTIP_SHIFT_RIGHT"] = "|cffffffff按住 Shift 右键点击|r查看收集进度"

--------------------------------------------------------------------------------
-- Quests Tab
--------------------------------------------------------------------------------
L["QUESTS_SEARCH_PLACEHOLDER"] = "搜索任务、区域或奖励..."
L["QUESTS_FILTER_ALL"] = "全部"
L["QUESTS_FILTER_INCOMPLETE"] = "未完成"
L["QUESTS_FILTER_COMPLETE"] = "已完成"
L["QUESTS_EMPTY_NO_SOURCES"] = "未找到奖励装饰的任务"
L["QUESTS_EMPTY_NO_SOURCES_DESC"] = "魔兽世界 API 可能未提供任务数据"
L["QUESTS_SELECT_EXPANSION"] = "选择一个资料片"
L["QUESTS_EMPTY_NO_RESULTS"] = "没有符合条件的任务"
L["QUESTS_UNKNOWN_QUEST"] = "任务 #%d"
L["QUESTS_UNKNOWN_ZONE"] = "未知区域"
L["QUESTS_UNKNOWN_EXPANSION"] = "其他"

-- Quest tracking messages
L["QUESTS_TRACKING_FAILED"] = "无法追踪此物品"

-- Expansion names
L["EXPANSION_CLASSIC"] = "经典旧世"
L["EXPANSION_TBC"] = "燃烧的远征"
L["EXPANSION_WRATH"] = "巫妖王之怒"
L["EXPANSION_CATA"] = "大地的裂变"
L["EXPANSION_MOP"] = "熊猫人之谜"
L["EXPANSION_WOD"] = "德拉诺之王"
L["EXPANSION_LEGION"] = "军团再临"
L["EXPANSION_BFA"] = "争霸艾泽拉斯"
L["EXPANSION_SL"] = "暗影国度"
L["EXPANSION_DF"] = "巨龙时代"
L["EXPANSION_TWW"] = "地心之战"
L["EXPANSION_MIDNIGHT"] = "至暗之夜"

--------------------------------------------------------------------------------
-- Achievements Tab
--------------------------------------------------------------------------------
L["ACHIEVEMENTS_SEARCH_PLACEHOLDER"] = "搜索成就、奖励或类别..."
L["ACHIEVEMENTS_FILTER_ALL"] = "全部"
L["ACHIEVEMENTS_FILTER_INCOMPLETE"] = "未完成"
L["ACHIEVEMENTS_FILTER_COMPLETE"] = "已完成"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES"] = "未找到奖励装饰的成就"
L["ACHIEVEMENTS_EMPTY_NO_SOURCES_DESC"] = "成就数据可能不可用"
L["ACHIEVEMENTS_SELECT_CATEGORY"] = "选择一个类别"
L["ACHIEVEMENTS_EMPTY_NO_RESULTS"] = "没有符合条件的成就"
L["ACHIEVEMENTS_UNKNOWN"] = "成就 #%d"

-- Achievement tracking messages
L["ACHIEVEMENTS_TRACKING_STARTED_ACHIEVEMENT"] = "正在追踪成就"
L["ACHIEVEMENTS_TRACKING_STOPPED"] = "已停止追踪成就"
L["ACHIEVEMENTS_TRACKING_MAX_REACHED"] = "最多可同时追踪 10 个成就。"
L["ACHIEVEMENTS_TRACKING_ALREADY"] = "已在追踪此成就"
L["ACHIEVEMENTS_TRACKING_FAILED"] = "无法追踪此成就"

--------------------------------------------------------------------------------
-- Context Menu
--------------------------------------------------------------------------------
L["CONTEXT_MENU_LINK_TO_CHAT"] = "将链接插入聊天框"
L["CONTEXT_MENU_COPY_WOWHEAD"] = "复制 Wowhead 链接"
L["URL_POPUP_HINT"] = "Ctrl+C 复制，Esc 或 Enter 关闭"
L["CONTEXT_MENU_HIDE_ITEM"] = "隐藏此物品"
L["CONTEXT_MENU_UNHIDE_ITEM"] = "取消隐藏此物品"
L["HIDDEN_ITEMS_TITLE"] = "已隐藏的物品"
L["HIDDEN_ITEMS_EMPTY"] = "没有已隐藏的物品"
L["HIDDEN_ITEMS_EMPTY_DESC"] = "在 Housing Codex 中右键点击物品，选择“隐藏此物品”即可将其添加到这里。"
L["HIDDEN_ITEMS_UNHIDE"] = "取消隐藏"
L["HIDDEN_ITEMS_CLEAR_ALL"] = "重新显示所有已隐藏的物品"
L["HIDDEN_ITEMS_CLEAR_ALL_TOOLTIP"] = "在 Housing Codex 列表中重新显示所有已隐藏的物品。"
L["HIDDEN_ITEMS_CLEAR_ALL_CONFIRM"] = "要重新显示全部 %d 件已隐藏的物品吗？"
L["HIDDEN_ITEMS_HIDE_CONFIRM"] = "要隐藏“%s”吗？"
L["HIDDEN_ITEMS_COUNT"] = "已隐藏 %d 件"

--------------------------------------------------------------------------------
-- Vendors Tab
--------------------------------------------------------------------------------
L["VENDORS_SEARCH_PLACEHOLDER"] = "搜索商人、区域、货币或物品..."
L["VENDORS_FILTER_ALL"] = "全部"
L["VENDORS_FILTER_INCOMPLETE"] = "未完成"
L["VENDORS_FILTER_COMPLETE"] = "已完成"
L["VENDORS_FILTER_CURRENCY"] = "货币"
L["VENDORS_FILTER_ALL_CURRENCIES"] = "所有货币"
L["VENDORS_FILTER_NO_CURRENCIES"] = "未找到货币"
L["VENDORS_FILTER_TIMEWALKING"] = "时空漫游"
L["VENDORS_FILTER_ALL_VENDORS"] = "所有商人"
L["VENDORS_FILTER_ALL_TIMEWALKING"] = "所有时空漫游商人"
L["VENDORS_CURRENT_ZONE"] = "当前区域"
L["VENDORS_EMPTY_NO_SOURCES"] = "未找到出售装饰的商人"
L["VENDORS_EMPTY_NO_SOURCES_DESC"] = "商人数据可能不可用"
L["VENDORS_SELECT_EXPANSION"] = "选择一个资料片"
L["VENDORS_EMPTY_NO_RESULTS"] = "没有商人符合你的筛选条件"
L["VENDORS_UNKNOWN_EXPANSION"] = "其他"
L["VENDORS_UNKNOWN_ZONE"] = "未知区域"

-- Vendor waypoint messages
L["VENDOR_SET_WAYPOINT"] = "设置路径点"
L["VENDOR_NO_LOCATION"] = "位置未知"
L["VENDOR_WAYPOINT_SET"] = "已为 %s 设置路径点"
L["VENDOR_MAP_RESTRICTED"] = "无法在此地图上设置路径点"

-- Vendor fallback names
L["VENDOR_UNKNOWN"] = "未知商人"
L["VENDOR_FALLBACK_NAME"] = "商人"

-- Vendor world map pins
L["VENDOR_PIN_COLLECTED"] = "已收集：%d/%d"
L["VENDOR_PIN_PROMO"] = "推广活动：%d/%d"
L["VENDOR_PIN_UNCOLLECTED_HEADER"] = "未收集的装饰："
L["VENDOR_PIN_ITEM_PROMO"] = "推广活动"
L["VENDOR_PIN_ITEM_LOCKED"] = "已锁定"
L["VENDOR_PIN_ITEM_ACHIEVEMENT_REWARD"] = "成就奖励"
L["VENDOR_PIN_MORE"] = "另有 %d 件"
L["VENDOR_PIN_CLICK_WAYPOINT"] = "点击设置路径点"
L["VENDOR_PIN_FACTION_ALLIANCE"] = "仅限联盟"
L["VENDOR_PIN_FACTION_HORDE"] = "仅限部落"
L["VENDOR_PIN_VENDOR_COUNT"] = "商人数量：%d"
L["VENDOR_PIN_VENDOR_LIST_HEADER"] = "商人列表："
L["VENDOR_PIN_VENDOR_ENTRY"] = "%s（%d/%d）"
L["VENDOR_PIN_VENDOR_ENTRY_PROMO_ONLY"] = "%s（推广活动：%d/%d）"
L["VENDOR_PIN_VENDORS_MORE"] = "另有 %d 位商人"

-- Vendor tracking messages
L["VENDORS_TRACKING_STARTED"] = "已设置路径点：%s（%s）"
L["VENDORS_TRACKING_STOPPED"] = "已移除路径点：%s（%s）"
L["VENDORS_ACTION_TRACK"] = "设置路径点"
L["VENDORS_ACTION_UNTRACK"] = "移除路径点"
L["VENDORS_ACTION_TRACK_TOOLTIP"] = "在地图上为此商人的位置设置路径点"
L["VENDORS_ACTION_UNTRACK_TOOLTIP"] = "移除此商人的路径点"
L["VENDORS_ACTION_TRACK_DISABLED_TOOLTIP"] = "没有此商人的有效坐标"
L["VENDORS_CHOOSE_WAYPOINT_TOOLTIP"] = "选择要前往的商人"
L["VENDORS_BOTH_FACTIONS"] = "联盟和部落区域均有出售。"
L["VENDORS_TRACK_MAY_MISLEAD"] = "“追踪”可能会指向错误的地点。"

-- Vendor cost display
L["CURRENCY_BOUND_SILVER"] = "缚银"
L["CURRENCY_GOLD"] = "金币"
L["CURRENCY_GOLD_FORMAT"] = "%s 金币"
L["CURRENCY_ITEM_PENDING_FORMAT"] = "物品 %d（加载中...）"
-- Vendor decor fallback
L["VENDOR_CAT_ACCENTS"] = "点缀"
L["VENDOR_CAT_FUNCTIONAL"] = "功能"
L["VENDOR_CAT_FURNISHINGS"] = "家具"
L["VENDOR_CAT_LIGHTING"] = "照明"
L["VENDOR_CAT_MISCELLANEOUS"] = "杂项"
L["VENDOR_CAT_NATURE"] = "自然"
L["VENDOR_CAT_STRUCTURAL"] = "构造"
L["VENDOR_CAT_UNCATEGORIZED"] = "未分类"

-- Vendor zone annotations
L["VENDOR_CLASS_HALL_SUFFIX"] = "%s 职业大厅"
L["VENDOR_HOUSING_ZONE_SUFFIX"] = "住宅区：%s"
L["VENDOR_CLASS_ONLY_SUFFIX"] = "仅 %s"

-- Vendor tooltip overlay
L["OPTIONS_VENDOR_TOOLTIPS"] = "在商人提示中显示装饰收集进度"
L["OPTIONS_VENDOR_TOOLTIPS_TOOLTIP"] = "将鼠标悬停在装饰商人身上时，显示你已收集了多少件该商人出售的装饰。"

--------------------------------------------------------------------------------
-- Drops Tab
--------------------------------------------------------------------------------
L["DROPS_SEARCH_PLACEHOLDER"] = "搜索掉落来源或物品..."
L["DROPS_FILTER_ALL"] = "全部"
L["DROPS_FILTER_INCOMPLETE"] = "未完成"
L["DROPS_FILTER_COMPLETE"] = "已完成"
L["DROPS_EMPTY_NO_SOURCES"] = "未找到掉落来源"
L["DROPS_EMPTY_NO_SOURCES_DESC"] = "掉落数据可能不可用"
L["DROPS_SELECT_CATEGORY"] = "选择一个类别"
L["DROPS_EMPTY_NO_RESULTS"] = "没有符合当前筛选条件的掉落来源"

-- Drop source category labels
L["DROPS_CATEGORY_DROP"] = "掉落"
L["DROPS_CATEGORY_ENCOUNTER"] = "首领"
L["DROPS_CATEGORY_TREASURE"] = "宝箱"
L["DROPS_CATEGORY_ENDEAVOR"] = "文化节"
L["DROPS_CATEGORY_SHOP"] = "商城"
L["DROPS_CATEGORY_TALEBOUND"] = "奇闻之境"

-- Drop source display
L["DROPS_DECOR_ID"] = "装饰 #%d"

--------------------------------------------------------------------------------
-- Professions Tab
--------------------------------------------------------------------------------
L["PROFESSIONS_SEARCH_PLACEHOLDER"] = "搜索专业或物品..."
L["PROFESSIONS_FILTER_ALL"] = "全部"
L["PROFESSIONS_FILTER_INCOMPLETE"] = "未完成"
L["PROFESSIONS_FILTER_COMPLETE"] = "已完成"
L["PROFESSIONS_EMPTY_NO_SOURCES"] = "暂无制作来源"
L["PROFESSIONS_EMPTY_NO_SOURCES_DESC"] = "制作来源数据尚不可用。"
L["PROFESSIONS_SELECT_PROFESSION"] = "选择一个专业"
L["PROFESSIONS_EMPTY_NO_RESULTS"] = "无结果"
L["PROFESSIONS_RECIPE_SOURCE"] = "配方来源：%s"

--------------------------------------------------------------------------------
-- Treasure Hunt Waypoints
--------------------------------------------------------------------------------
L["TREASURE_HUNT_WAYPOINT_TITLE"] = "装饰宝藏"
L["TREASURE_HUNT_WAYPOINT_SET"] = "已标记宝藏位置："

--------------------------------------------------------------------------------
-- Progress Tab
--------------------------------------------------------------------------------
L["TAB_PROGRESS"] = "进度"
L["TAB_PROGRESS_DESC"] = "收集进度概览"
L["PROGRESS_COLLECTED"] = "已收集"
L["PROGRESS_TOTAL"] = "总计"
L["PROGRESS_REMAINING"] = "剩余"
L["PROGRESS_BY_SOURCE"] = "按来源"
L["PROGRESS_VENDOR_EXPANSIONS"] = "商人（按资料片）"
L["PROGRESS_QUEST_EXPANSIONS"] = "任务（按资料片）"
L["PROGRESS_RENOWN_EXPANSIONS"] = "名望（按资料片）"
L["PROGRESS_PVP_CATEGORIES"] = "PvP 分类"
L["PROGRESS_PROFESSIONS"] = "专业"
L["PROGRESS_ALMOST_THERE"] = "进度最高"
L["PROGRESS_OVERVIEW"] = "进度概览"
L["PROGRESS_ALL_DECOR_COLLECTED"] = "可见装饰收集进度"
L["PROGRESS_SOURCE_ALL"] = "所有装饰"
L["PROGRESS_SOURCE_VENDORS"] = "商人"
L["PROGRESS_SOURCE_QUESTS"] = "任务"
L["PROGRESS_SOURCE_ACHIEVEMENTS"] = "成就"
L["PROGRESS_SOURCE_PROFESSIONS"] = "专业"
L["PROGRESS_SOURCE_PVP"] = "PvP"
L["PROGRESS_SOURCE_DROPS"] = "掉落"
L["PROGRESS_SOURCE_RENOWN"] = "名望"
L["PROGRESS_SOURCE_PROMOTIONAL"] = "推广活动"
L["PROGRESS_LOADING"] = "正在加载收集进度..."

L["WISHLIST_SEARCH_PLACEHOLDER"] = "搜索愿望清单..."
L["WISHLIST_NO_SEARCH_RESULTS"] = "愿望清单中没有匹配的物品"
L["WISHLIST_NO_SEARCH_RESULTS_DESC"] = "尝试其他物品名称，或清空搜索框。"
L["WISHLIST_GROUP_BY_SOURCE"] = "按来源分组"
L["WISHLIST_GROUP_OTHER"] = "其他"
L["WISHLIST_GROUP_HEADER_COUNT"] = "共 %d 件，已收集 %d 件"
L["PROGRESS_STAT_WISHLIST"] = "愿望清单"
L["PROGRESS_STAT_HIDDEN"] = "已隐藏"
L["PROGRESS_BUDGET_HEADER"] = "地块装饰预算"
L["PROGRESS_BUDGET_PLOT"] = "地块"
L["PROGRESS_BUDGET_LAST_UPDATED"] = "上次更新：%s"
L["PROGRESS_BUDGET_OUTDOOR"] = "室外"
L["PROGRESS_BUDGET_EMPTY_HINT"] = "请前往此地块，在室外和室内分别进入住宅编辑器，记录两处的装饰预算。"
L["PROGRESS_BUDGET_REFRESH_BOTH_HINT"] = "需要重新确认室外和室内的装饰预算。请在这栋房屋的室外和室内分别进入住宅编辑器。"
L["PROGRESS_BUDGET_REFRESH_OUTDOOR_HINT"] = "需要重新确认室外装饰预算。请在此地块的室外进入住宅编辑器。"
L["PROGRESS_BUDGET_REFRESH_INTERIOR_HINT"] = "需要重新确认室内装饰预算。请在这栋房屋内进入住宅编辑器。"
L["PROGRESS_BUDGET_INDOOR"] = "室内"
L["PROGRESS_BUDGET_LEVEL"] = "等级：%d"
L["PROGRESS_BUDGET_LEVEL_UNKNOWN"] = "等级：--"
L["PROGRESS_BUDGET_TIME_AGO"] = "%s前"
L["PROGRESS_TIME_MINUTE"] = "%d分钟"
L["PROGRESS_TIME_MINUTES"] = "%d分钟"
L["PROGRESS_TIME_HOUR"] = "%d小时"
L["PROGRESS_TIME_HOURS"] = "%d小时"
L["PROGRESS_TIME_DAY"] = "%d天"
L["PROGRESS_TIME_DAYS"] = "%d天"
L["PROGRESS_HISTORY_HEADER"] = "近 %d 天新增装饰"
L["PROGRESS_HISTORY_SUMMARY"] = "新增 %d 件（近 %d 天）"
L["PROGRESS_HISTORY_TOOLTIP_TODAY"] = "今天"
L["PROGRESS_HISTORY_TOOLTIP_DAY_AGO"] = "%d天前"
L["PROGRESS_HISTORY_TOOLTIP_DAYS_AGO"] = "%d天前"
L["PROGRESS_HISTORY_TOOLTIP_GAIN"] = "新收集的装饰：+%d 件"
L["PROGRESS_HISTORY_TOOLTIP_EMPTY"] = "当天未记录到新增装饰"
L["PROGRESS_HISTORY_TOOLTIP_START"] = "当天开始时已收集：%s"
L["PROGRESS_HISTORY_TOOLTIP_TOTAL"] = "记录的收集总数：%s"
L["PROGRESS_HISTORY_TOOLTIP_NO_SNAPSHOT"] = "当天没有收集记录"
L["PROGRESS_HISTORY_TOOLTIP_HINT"] = "已收集的装饰数量发生变化时自动更新。"
L["PROGRESS_ACHIEVEMENT_CATEGORIES"] = "成就类别"
L["PROGRESS_DROP_CATEGORIES"] = "掉落类别"
L["LIMITED_EVENTS_HEADER"] = "限时装饰"
L["LIMITED_EVENT_ENDS_TODAY"] = "今天结束"
L["LIMITED_EVENT_ENDS_TOMORROW"] = "明天结束"
L["LIMITED_EVENT_ENDS_DAYS"] = "还有 %d 天结束"
L["LIMITED_EVENT_TIMEWALKING"] = "时空漫游：%s"
L["LIMITED_EVENT_CHAT"] = "%s %s。尚缺 %d 件（共 %d 件）。"
L["LIMITED_EVENT_CLICK_OPEN"] = "左键点击查看获取途径"
L["LIMITED_EVENT_CLICK_MENU"] = "右键点击显示更多选项"
--------------------------------------------------------------------------------
-- Zone Overlay (World Map)
--------------------------------------------------------------------------------
L["ZONE_OVERLAY_VENDORS"] = "商人"
L["ZONE_OVERLAY_QUESTS"] = "任务"
L["ZONE_OVERLAY_TREASURE"] = "寻宝"
L["ZONE_OVERLAY_COUNT"] = "本区域装饰：%d 件"
L["ZONE_OVERLAY_BUTTON_TOOLTIP"] = "Housing Codex"
L["ZONE_OVERLAY_SHOW"] = "显示区域面板"
L["ZONE_OVERLAY_PINS"] = "显示商人地图标记"
L["ZONE_OVERLAY_POSITION"] = "面板位置"
L["ZONE_OVERLAY_POS_TOPLEFT"] = "左上"
L["ZONE_OVERLAY_POS_BOTTOMRIGHT"] = "右下"
L["ZONE_OVERLAY_TRANSPARENCY"] = "背景不透明度"
L["ZONE_OVERLAY_INCLUDE_COLLECTED_VENDORS"] = "包括商人出售的已收集装饰"
L["ZONE_OVERLAY_SOURCE_VENDOR"] = "（商人）"
L["ZONE_OVERLAY_SOURCE_VENDOR_CITY"] = "（|cFFFF8C00%s|r 的商人）"
L["ZONE_OVERLAY_CLICK_WAYPOINT"] = "左键点击设置路径点"
L["ZONE_OVERLAY_CLICK_OPEN_HC"] = "右键点击在 Housing Codex 中打开"
L["ZONE_OVERLAY_PREVIEW_SIZE"] = "预览大小"
L["ZONE_OVERLAY_SECTION_HEADER"] = "区域面板"
L["ZONE_OVERLAY_COLLAPSED_TOOLTIP"] = "点击查看此区域的装饰物品"
L["VENDOR_PINS_SECTION_HEADER"] = "商人地图标记"
L["VENDOR_PINS_TRANSPARENCY"] = "标记不透明度"
L["VENDOR_PINS_SCALE"] = "标记大小"
L["VENDOR_PINS_SHOW_COMPLETED"] = "显示已全部收集的商人"
L["VENDOR_PINS_HIDE_OFF_WEEK_TIMEWALKING"] = "仅在对应的时空漫游周显示时空漫游商人"
L["VENDOR_PINS_SHOW_OTHER_FACTION"] = "显示另一阵营的商人"
L["VENDOR_PIN_OTHER_FACTION_ALLIANCE"] = "仅限联盟：请使用联盟角色"
L["VENDOR_PIN_OTHER_FACTION_HORDE"] = "仅限部落：请使用部落角色"
L["VENDOR_TIMEWALKING_WEEK_ONLY"] = "仅限时空漫游周"
-- VENDOR_PINS_LAYER removed: custom frame levels tainted WorldMapFrame (WoWUIBugs #811)
L["OPTIONS_ZONE_OVERLAY"] = "在世界地图上显示区域面板"
L["OPTIONS_ZONE_OVERLAY_TOOLTIP"] = "在世界地图上列出当前区域可获取的装饰。"

--------------------------------------------------------------------------------
-- What's New Popup
--------------------------------------------------------------------------------
L["WHATSNEW_TITLE"] = "Housing Codex 新功能"
L["WHATSNEW_DONT_SHOW"] = "不再为此版本（v%s）显示"
L["WHATSNEW_EXPLORE"] = "探索 Housing Codex"

--------------------------------------------------------------------------------
-- Welcome Popup
--------------------------------------------------------------------------------
L["WELCOME_TITLE"] = "欢迎使用 Housing Codex"
L["WELCOME_SUBTITLE"] = "你发现装饰物品和管理住宅的好帮手"
L["WELCOME_START"] = "开始探索"
L["WELCOME_QUICK_SETUP"] = "温馨提示"
L["WELCOME_OPEN_INSTRUCTION"] = "你可以随时输入 %s，或按下你在 %s 中设置的按键来打开插件。"
L["WELCOME_KEYBIND_LABEL"] = "选项"

--------------------------------------------------------------------------------
-- What's New: v1.5.0 feature highlights
--------------------------------------------------------------------------------
L["WHATSNEW_V150_F1_TITLE"] = "收集仪表盘"
L["WHATSNEW_V150_F1_DESC"] = "一目了然地查看你的装饰收集进度——总体统计、按来源类型，以及进度最高的类别。"
L["WHATSNEW_V150_F2_TITLE"] = "专业追踪"
L["WHATSNEW_V150_F2_DESC"] = "通过专用进度条追踪每个专业的制作进度。"
L["WHATSNEW_V150_F3_TITLE"] = "智能导航"
L["WHATSNEW_V150_F3_DESC"] = "点击任意进度行直接跳转到对应来源标签页。"
L["WHATSNEW_V150_F4_TITLE"] = "可点击的愿望清单链接"
L["WHATSNEW_V150_F4_DESC"] = "在聊天中分享愿望清单物品作为可点击链接，他人可以预览。"

--------------------------------------------------------------------------------
-- Welcome feature highlights
--------------------------------------------------------------------------------
L["WELCOME_F1_TITLE"] = "交互式 3D 预览"
L["WELCOME_F1_DESC"] = "以 3D 模式预览装饰，可旋转、缩放模型或调整预览窗口大小。"
L["WELCOME_F2_TITLE"] = "装饰目录与网格"
L["WELCOME_F2_DESC"] = "在可自定义的网格中浏览完整目录，快速搜索和筛选。"
L["WELCOME_F3_TITLE"] = "来源与发现"
L["WELCOME_F3_DESC"] = "了解如何通过任务、成就、商人、掉落、专业、名望和 PvP 获取尚未收集的装饰。"
L["WELCOME_F4_TITLE"] = "装饰标记"
L["WELCOME_F4_DESC"] = "商人出售的装饰以及背包和银行中的装饰都会标有 Housing Codex 图标。"
L["WELCOME_F5_TITLE"] = "地图整合"
L["WELCOME_F5_DESC"] = "地图标记显示装饰商人的位置，区域面板列出当地尚未收集的装饰。"
L["WELCOME_F6_TITLE"] = "收集进度"
L["WELCOME_F6_DESC"] = "在“进度”标签页中，按来源和资料片查看装饰收集进度。"

--------------------------------------------------------------------------------
-- Endeavors Panel
--------------------------------------------------------------------------------
L["ENDEAVORS_TITLE"] = "文化节"
L["ENDEAVORS_BAR_ABBREV"] = "文"
L["ENDEAVORS_OPTIONS"] = "文化节选项"
L["ENDEAVORS_OPTIONS_TOOLTIP"] = "设置文化节面板"
L["ENDEAVORS_MAX_LEVEL"] = "满级"
L["ENDEAVORS_PROGRESS_FORMAT"] = "进度：%d / %d"
L["ENDEAVORS_YOUR_CONTRIBUTION"] = "你的贡献：%d"
L["ENDEAVORS_MILESTONES"] = "里程碑"
L["ENDEAVORS_OPT_SECTION_GENERAL"]  = "常规"
L["ENDEAVORS_OPT_SECTION_HOUSE_XP"] = "住宅经验值"
L["ENDEAVORS_OPT_SECTION_ENDEAVOR"] = "文化节进度"
L["ENDEAVORS_OPT_SECTION_SIZE"]     = "面板大小"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP"] = "显示住宅经验条"
L["ENDEAVORS_OPT_SHOW_HOUSE_XP_TIP"] = "显示住宅等级与经验进度条"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR"] = "显示文化节进度条"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TIP"] = "显示文化节进度条"
L["ENDEAVORS_OPT_SHOW_XP_TEXT"] = "显示经验条数值"
L["ENDEAVORS_OPT_SHOW_XP_TEXT_TIP"] = "在住宅经验条上显示具体数值"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT"] = "显示进度条数值"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_TEXT_TIP"] = "在文化节进度条上显示具体数值"
L["ENDEAVORS_OPT_SHOW_XP_PCT"] = "显示经验条百分比"
L["ENDEAVORS_OPT_SHOW_XP_PCT_TIP"] = "在住宅经验条上显示百分比"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT"] = "显示进度条百分比"
L["ENDEAVORS_OPT_SHOW_ENDEAVOR_PCT_TIP"] = "在文化节进度条上显示百分比"
L["ENDEAVORS_XP_TOOLTIP_TITLE"] = "住宅等级进度"
L["ENDEAVORS_XP_TOOLTIP_LEVEL"] = "住宅等级：%d"
L["ENDEAVORS_XP_TOOLTIP_LEVEL_MAX"] = "住宅等级：%d（满级）"
L["ENDEAVORS_XP_TOOLTIP_PROGRESS"] = "经验：%s / %s（%d%%）"
L["ENDEAVORS_XP_TOOLTIP_AVAILABLE"] = "可领取的住宅经验：%s"
L["ENDEAVORS_XP_TOOLTIP_CLICK"] = "点击打开住宅信息板"
L["ENDEAVORS_NOT_YOUR_NEIGHBORHOOD"] = "不是你的住宅区"
L["ENDEAVORS_VISITING"] = "拜访中"
L["ENDEAVORS_TOOLTIP_CLICK"] = "点击打开文化节"
L["ENDEAVORS_PCT_DONE"] = "已完成"
L["OPTIONS_SECTION_ENDEAVORS"] = "文化节"
L["OPTIONS_ENDEAVORS_ENABLED"] = "启用文化节面板"
L["OPTIONS_ENDEAVORS_ENABLED_TOOLTIP"] = "如果你在当前住宅区拥有住宅，或该住宅区正在举办文化节，则显示此面板。"
L["ENDEAVORS_OPT_ENABLED"] = "启用文化节面板"
L["ENDEAVORS_OPT_ENABLED_TIP"] = "如果你在当前住宅区拥有住宅，或该住宅区正在举办文化节，则显示此面板。"
L["ENDEAVORS_COMPLETED_TIMES"] = "已完成 %d |4次:次;"
L["ENDEAVORS_TIME_DAYS_LEFT"] = "剩余 %d |4天:天;"
L["ENDEAVORS_TIME_HOURS_LEFT"] = "剩余 %d |4小时:小时;"
L["ENDEAVORS_COUPONS_EARNED"] = "%s：%d/%d"
L["ENDEAVORS_OPT_SCALE_TIP"] = "调整文化节面板的尺寸"
L["ENDEAVORS_OPT_SCALE_SMALL"] = "小"
L["ENDEAVORS_OPT_SCALE_NORMAL"] = "中"
L["ENDEAVORS_OPT_SCALE_BIG"] = "大"
L["ENDEAVORS_MILESTONE_COMPLETED"] = "已完成"
L["ENDEAVORS_MILESTONE_INCOMPLETE"] = "[-]"

--------------------------------------------------------------------------------
-- PvP Tab
--------------------------------------------------------------------------------
L["TAB_PVP"] = "PvP"
L["TAB_PVP_DESC"] = "查看可通过 PvP 获取的住宅装饰"
L["PVP_SEARCH_PLACEHOLDER"] = "搜索 PvP 来源或物品..."
L["PVP_FILTER_ALL"] = "全部"
L["PVP_FILTER_INCOMPLETE"] = "未完成"
L["PVP_FILTER_COMPLETE"] = "已完成"
L["PVP_CATEGORY_ACHIEVEMENTS"] = "成就"
L["PVP_CATEGORY_VENDORS"] = "商人"
L["PVP_CATEGORY_DROPS"] = "掉落"
L["PVP_EMPTY_NO_SOURCES"] = "未找到 PvP 来源"
L["PVP_EMPTY_NO_SOURCES_DESC"] = "PvP 数据可能暂不可用"
L["PVP_SELECT_CATEGORY"] = "选择类别"
L["PVP_EMPTY_NO_RESULTS"] = "没有符合当前筛选条件的 PvP 来源"
L["SETTINGS_CATEGORY_NAME"] = "Housing |cffFB7104Codex|r"

--------------------------------------------------------------------------------
-- Renown Tab
--------------------------------------------------------------------------------
L["TAB_RENOWN"] = "名望"
L["TAB_RENOWN_DESC"] = "查看需要阵营声望才能获取的装饰"
L["RENOWN_SEARCH_PLACEHOLDER"] = "搜索阵营、商人、区域或物品..."
L["RENOWN_FILTER_ALL"] = "全部"
L["RENOWN_FILTER_INCOMPLETE"] = "未完成"
L["RENOWN_FILTER_COMPLETE"] = "已完成"
L["RENOWN_SELECT_EXPANSION"] = "选择一个资料片"
L["RENOWN_EMPTY_NO_RESULTS"] = "没有阵营符合你的筛选条件"
L["RENOWN_EMPTY_NO_DATA"] = "声望数据加载中..."
L["RENOWN_LOCKED"] = "尚未解锁"
L["RENOWN_REQUIRED"] = "需要 %s"
L["RENOWN_REP_MET"] = "已满足声望要求"
L["RENOWN_CURRENTLY_AT"] = "当前进度："
L["RENOWN_NEEDS_ALLIANCE"] = "需要一个联盟角色"
L["RENOWN_NEEDS_HORDE"] = "需要一个部落角色"
L["RENOWN_WAYPOINT_VENDOR"] = "%s（%s）"
L["RENOWN_PROGRESS_FORMAT"] = "%d/%d"
L["RENOWN_RANK_FORMAT"] = "等级 %d"
L["RENOWN_STANDING_ALLY"] = "盟友"
L["RENOWN_STANDING_FRIEND"] = "朋友"
L["RENOWN_STANDING_GOOD_FRIEND"] = "好朋友"
L["RENOWN_FACTION_UNKNOWN_FORMAT"] = "阵营 #%d"

--------------------------------------------------------------------------------
-- Game Entity Names (drop sources, encounter names, treasure locations)
--------------------------------------------------------------------------------
local SN = addon.sourceNameLocale

-- Drops
SN["Home: Grift the Griftah"] = "住宅：骗过格里伏塔"
SN["Knock-off Amani"] = "仿冒阿曼尼"
SN["Arcanostorage Sphere"] = "奥术秘藏光球"
SN["BlizzCon 2026 Twitch / YouTube reward (4 hours; claim to unlock extra copies)"] = "BlizzCon 2026 Twitch/YouTube 奖励（观看4小时；领取后解锁额外数量）"
SN["BlizzCon 2026 in-game goodies"] = "BlizzCon 2026游戏内福利"
SN["Brewfest (seasonal event)"] = "美酒节（节日活动）"
SN["Hallow's End (seasonal event)"] = "万圣节（节日活动）"
SN["Feast of Winter Veil (seasonal event)"] = "冬幕节（节日活动）"
SN["Click Greatfeather Pepe on the cart (Ironforge or Orgrimmar)"] = "佩佩爷爷（冬幕节）\n点击铁炉堡或奥格瑞玛货车上的佩佩爷爷。"
SN["Hallow's End vendors"] = "万圣节商人"
SN["Darkshore Rares"] = "黑海岸稀有精英"
SN["Delve Treasure Chests"] = "地下堡宝箱"
SN["D&D: World of Warcraft bonus"] = "D&D: World of Warcraft 附赠奖励"
SN["Delves"] = "地下堡"
SN["Diablo 2 expansion bonus"] = "Diablo 2 资料片附赠奖励"
SN["Diablo 4 pre-order"] = "Diablo 4 预购奖励"
SN["Fanta x Warcraft collab"] = "Fanta与魔兽世界联动"
SN["Grimtide Decor Pack"] = "幽潮装饰礼包"
SN["Highmountain Tauren Paragon Chest"] = "至高岭牛头人巅峰宝箱"
SN["In-game shop"] = "游戏内商城"
SN["Large Starter Decor Pack"] = "大型入门装饰礼包"
SN["Login Reward (Midnight)"] = "登录奖励（至暗之夜）"
SN["Lush Garden Decor Pack"] = "葱郁花园装饰礼包"
SN["Lush Garden Decor Pack 2"] = "葱郁花园装饰礼包2"
SN["Midnight Delves"] = "至暗之夜地下堡"
SN["Pepe (neighborhood billboard)"] = "佩佩（住宅区广告牌）"
SN["Pinterest London IRL quest"] = "Pinterest 伦敦线下任务"
SN["Ral'kala"] = "拉尔卡拉"
SN["Roofus charity pet (The Roofus Pack)"] = "鲁弗斯慈善宠物（鲁弗斯礼包）"
SN["Rotmire"] = "腐沼"
SN["Self-Assembling Homeware Kit (Mechagon)"] = "自组装家居套件（麦卡贡）"
SN["Shadowmoon Valley (Draenor) Missives"] = "影月谷（德拉诺）密文"
SN["Shop"] = "商城"
SN["Small Starter Decor Pack"] = "小型入门装饰礼包"
SN["Spring Blossom Decor Pack"] = "春芳花装饰礼包"
SN["Spring Blossom Decor Pack 2"] = "春芳花装饰礼包2"
SN["Strange Recycling Requisition (Mechagon)"] = "奇怪的回收申请单（麦卡贡）"
SN["Theater Troupe event chest (Isle of Dorn)"] = "剧场巡演宝箱（多恩岛）"
SN["timewalking.blizzard.com (Dec 8, 2026 – Jan 5, 2027)"] = "timewalking.blizzard.com (2026年12月8日 – 2027年1月5日，中国大陆不可用)"
SN["Talebound store"] = "奇闻之境商店"
SN["Twitch Drop"] = "Twitch掉落"
SN["Undermine Jobs"] = "安德麦任务"
SN["Victorious Stormarion Cache"] = "胜利的风暴者宝箱"
SN["Zillow & Warcraft collab"] = "Zillow与魔兽世界联动"
SN["Zillow for Warcraft Promotion"] = "魔兽版Zillow推广活动"

-- Encounters (bosses)
SN["Advisor Melandrus (Court of Stars)"] = "顾问麦兰杜斯（群星庭院）"
SN["Avatar of Sethraliss (Temple of Sethraliss)"] = "塞塔里斯的化身（塞塔里斯神庙）"
SN["Belo'ren, Child of Al'ar"] = "贝洛朗，奥的子嗣"
SN["Charonus (Voidscar Arena)"] = "煞戎努斯（虚空之痕竞技场）"
SN["Chimaerus the Undreamt God"] = "奇美鲁斯，未梦之神"
SN["Cordana Felsong (Vault of the Wardens)"] = "科达娜·邪歌（守望者地窟）"
SN["Crown of the Cosmos (The Voidspire)"] = "宇宙之冕（虚影尖塔）"
SN["Dargrul the Underking"] = "地底之王达古尔"
SN["Dazar, The First King (Kings' Rest)"] = "始皇达萨（诸王之眠）"
SN["Degentrius (Magisters' Terrace)"] = "迪詹崔乌斯（魔导师平台）"
SN["Echo of Doragosa (Algeth'ar Academy)"] = "多拉苟萨的回响（艾杰斯亚学院）"
SN["Emperor Dagran Thaurissan (Blackrock Depths)"] = "达格兰·索瑞森大帝（黑石深渊）"
SN["Entombed Sentinels (The Venomous Abyss)"] = "陵寝哨兵（烈毒之渊）"
SN["Fallen-King Salhadaar (The Voidspire)"] = "陨落之王萨哈达尔（虚影尖塔）"
SN["Garrosh Hellscream (Siege of Orgrimmar)"] = "加尔鲁什·地狱咆哮（决战奥格瑞玛）"
SN["Goldie Baronbottom (Cinderbrew Meadery)"] = "戈尔迪·底爵（燧酿酒庄）"
SN["Harlan Sweete (Freehold)"] = "哈兰·斯威提（自由镇）"
SN["High Sage Viryx (Skyreach)"] = "高阶贤者维里克斯（通天峰）"
SN["Imperator Averzian (The Voidspire)"] = "元首阿福扎恩（虚影尖塔）"
SN["Keristrasza (The Nexus)"] = "克莉斯塔萨（魔枢）"
SN["King Mechagon"] = "麦卡贡国王"
SN["Kyrakka and Erkhart Stormvein"] = "基拉卡与厄克哈特·风脉"
SN["L'ura (The Seat of the Triumvirate)"] = "鲁拉（执政团之座）"
SN["Lightblinded Vanguard"] = "光盲先锋军"
SN["Lithiel Cinderfury (Murder Row)"] = "利希尔·烬怒（密谋小径）"
SN["Lord Godfrey (Shadowfang Keep)"] = "高弗雷勋爵（影牙城堡）"
SN["Lothraxion (Nexus-Point Xenas)"] = "洛萨克森（节点希纳斯）"
SN["Midnight Falls (March on Quel'Danas)"] = "至暗之夜降临（进军奎尔丹纳斯）"
SN["Nalorakk"] = "纳洛拉克"
SN["Nek'zali the Soulcoiler (The Venomous Abyss)"] = "盘魂者内克扎莉（烈毒之渊）"
SN["Nymrissa Wavecaller (The Tidebound Grotto)"] = "尼姆瑞莎·唤波者（潮缚石窟）"
SN["Prioress Murrpray (Priory of the Sacred Flame)"] = "隐修院长穆普雷（圣焰隐修院）"
SN["Rak'tul, Vessel of Souls"] = "拉克图尔，聚魂之器"
SN["Scourgelord Tyrannus (Pit of Saron)"] = "天灾领主泰兰努斯（萨隆矿坑）"
SN["Sha of Doubt (Temple of the Jade Serpent)"] = "疑之煞（青龙寺）"
SN["Shade of Xavius (Darkheart Thicket)"] = "萨维斯之影（黑心林地）"
SN["Skulloc (Iron Docks)"] = "斯古洛克（钢铁码头）"
SN["Yalnu (The Everbloom)"] = "雅努（永茂林地）"
SN["Spellblade Aluriel (The Nighthold)"] = "魔剑士奥鲁瑞尔（暗夜要塞）"
SN["Sszorak (The Venomous Abyss)"] = "斯索拉克（烈毒之渊）"
SN["Teron'gor"] = "塔隆戈尔"
SN["The Coiled Altar (The Venomous Abyss)"] = "盘卷祭坛（烈毒之渊）"
SN["The Darkness"] = "黑暗之主"
SN["The Lost Explorers (The Venomous Abyss)"] = "迷失的探险者（烈毒之渊）"
SN["The Restless Cabal"] = "无眠秘党"
SN["The Restless Heart"] = "无眠之心"
SN["The Twin Fangs (The Venomous Abyss)"] = "双子毒牙（烈毒之渊）"
SN["The Unbinding of Kith'ix"] = "基希克斯破封"
SN["The Labyrinth of Kindo'jan"] = "金多赞的迷宫"
SN["Argus treasure chests (Krokuun, Eredath, Antoran Wastes)"] = "阿古斯宝箱\n克罗库恩 (艾瑞达战争物资)\n艾瑞达斯 (上古艾瑞达宝箱)\n安托兰废土 (军团战争物资)"
SN["Ula'tek (Heroic, The Venomous Abyss)"] = "乌拉特克（英雄难度，烈毒之渊）"
SN["Ula'tek (Mythic, The Venomous Abyss)"] = "乌拉特克（史诗难度，烈毒之渊）"
SN["Ula'tek (Raid Finder/Normal, The Venomous Abyss)"] = "乌拉特克（随机团队/普通难度，烈毒之渊）"
SN["Ula'tek (The Venomous Abyss)"] = "乌拉特克（烈毒之渊）"
SN["Vaelgor & Ezzorak"] = "威厄高尔和艾佐拉克"
SN["Vanessa VanCleef"] = "梵妮莎·范克里夫"
SN["Vashnik the Malignant (The Venomous Abyss)"] = "万毒邪祟者瓦什尼克（烈毒之渊）"
SN["Viz'aduum the Watcher (Karazhan)"] = "监视者维兹艾德姆（重返卡拉赞）"
SN["Vol'zith the Whisperer (Shrine of the Storm)"] = "低语者沃尔兹斯（风暴神殿）"
SN["Vorasius (The Voidspire)"] = "弗拉希乌斯（虚影尖塔）"
SN["Warlord Sargha (Neltharus)"] = "督军莎尔佳（奈萨鲁斯）"
SN["Warlord Zaela"] = "督军扎伊拉"
SN["Ziekket (The Blinding Vale)"] = "兹欧凯特（夺目谷）"

-- Treasures
SN["Crumbling Urn (The Coiled Isle)"] = "破碎的骨灰瓮（盘卷蛇岛）"
SN["Forgotten Treasure (The Coiled Isle)"] = "被遗忘的宝藏（盘卷蛇岛）"
SN["Glimmering Treasure Chest"] = "闪闪发光的宝箱"
SN["Golden Cloud Serpent Treasure Chest (Jade Forest)"] = "金色云端翔龙宝箱（翡翠林）"
SN["Malignant Chest (Voidstorm)"] = "怨毒宝箱（虚影风暴）"
SN["Stellar Stash (Slayer's Rise)"] = "星穹贮藏（屠戮者高地）"
SN["Stinking Vessel (The Coiled Isle)"] = "恶臭的容器（盘卷蛇岛）"
SN["Stone Vat (Eversong Woods)"] = "石缸（永歌森林）"
SN["Undermine"] = "安德麦"
SN["Venomjade Necklace (The Coiled Isle)"] = "毒翡翠项链（盘卷蛇岛）"
SN["Zul'jan's Strongbox (Altar of Fangs)"] = "祖尔加的保险箱（毒牙祭坛）"

-- Recipe sources (Professions tab)
SN["Construct V'anore"] = "构造体瓦诺雷"
SN["Jan'sari the Watchful"] = "警惕的詹萨莉"
SN["Lillistrasza"] = "莉莉斯塔萨"
SN["Murik, Rokkutuk, Lontupit"] = "穆里克、罗库图克、隆图皮特"
SN["Navigator Otoola"] = "领航员奥图拉"
SN["Second Mate Sluggs"] = "二副斯拉格斯"
SN["Thalassian Recipe in a Bottle"] = "萨拉斯瓶中配方"

-- Manual quest title translations (quests without quest IDs)
local QT = addon.questTitleLocale

-- Keybinding globals (deferred from Init.lua -- WoW resolves these lazily when Keybindings UI opens)
BINDING_HEADER_HCODEX = L["KEYBIND_HEADER"]
BINDING_NAME_HOUSINGCODEX_TOGGLE = L["KEYBIND_TOGGLE"]

-- World of Warcraft: Forever purchase sources
SN["BlizzCon 2026 login reward"] = "BlizzCon 2026登录奖励"
SN["World of Warcraft: Forever - Skyborne packs"] = "World of Warcraft: Forever - Skyborne礼包"
SN["Warcraft Forever Collection / Collector's Edition"] = "Warcraft Forever Collection / 典藏版"
