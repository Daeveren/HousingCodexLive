--[[
    Housing Codex - QuestsTab.lua
    Quest sources tab with Expansion > Zone > Quest hierarchy
]]

local _, addon = ...

local CONSTS = addon.CONSTANTS
local COLORS = CONSTS.COLORS

-- Layout constants (using centralized values where available)
local EXPANSION_PANEL_WIDTH = CONSTS.HIERARCHY_PANEL_WIDTH
local HIERARCHY_PADDING = CONSTS.HIERARCHY_PADDING
local HEADER_HEIGHT = CONSTS.HIERARCHY_HEADER_HEIGHT
local ROW_HEIGHT = CONSTS.HIERARCHY_ROW_HEIGHT
local WISHLIST_STAR_SIZE = CONSTS.WISHLIST_STAR_SIZE_HIERARCHY

-- Forward declarations for named handlers (defined after QuestsTab singleton)
local QuestExpansionOnClick, QuestExpansionOnEnter, QuestExpansionOnLeave
local QuestZoneHeaderOnClick, QuestZoneHeaderOnEnter, QuestZoneHeaderOnLeave
local QuestRowOnMouseDown, QuestRowOnEnter, QuestRowOnLeave
local QuestsTab

-- A multi-zone quest can appear under more than one expansion in a search.
local function IsSelectedQuestRow(frame)
    return QuestsTab.selectedQuestID == frame.questID
        and (not frame.recordID or QuestsTab.selectedRecordID == frame.recordID)
        and (not frame.expansionKey or QuestsTab.selectedExpansionKey == frame.expansionKey)
end

-- Helper to apply quest row visual state
local function ApplyQuestRowState(frame, isSelected)
    addon:ResetBackgroundTexture(frame.bg)
    if isSelected then
        frame.bg:SetColorTexture(unpack(COLORS.ROW_SELECTED))
        frame.selectionBorder:Show()
        frame.label:SetTextColor(unpack(COLORS.GOLD))
    else
        frame.bg:SetColorTexture(unpack(COLORS.ROW_BG))
        frame.selectionBorder:Hide()
        -- Restore text color based on completion state (stored on frame during setup)
        local textBrightness = frame.isComplete and 0.5 or 0.7
        frame.label:SetTextColor(textBrightness, textBrightness, textBrightness, 1)
    end
end

-- Helper to initialize shared zone/quest row visuals
local function InitializeZoneQuestFrame(frame)
    if frame.bg then return end

    -- Background texture for gradient effects
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    frame.bg = bg

    -- Selection border (left edge gold bar)
    local border = frame:CreateTexture(nil, "ARTWORK")
    border:SetWidth(CONSTS.SELECTION_BORDER_WIDTH)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetPoint("BOTTOMLEFT", 0, 0)
    border:SetColorTexture(unpack(COLORS.GOLD))
    border:Hide()
    frame.selectionBorder = border

    -- Collapse indicator (+/-) for zones, (o) for incomplete quests
    local indicator = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
    addon:SetFontSize(indicator, 14, "OUTLINE")
    indicator:SetPoint("LEFT", 8, 0)
    indicator:SetWidth(20)
    indicator:SetJustifyH("LEFT")
    frame.indicator = indicator

    -- Checkmark icon for completed quests
    local checkIcon = frame:CreateTexture(nil, "OVERLAY")
    checkIcon:SetSize(14, 14)
    checkIcon:SetPoint("LEFT", 20, 0)
    checkIcon:SetAtlas("common-icon-checkmark")
    checkIcon:SetVertexColor(0.4, 0.9, 0.4, 1)  -- Green tint
    checkIcon:Hide()
    frame.checkIcon = checkIcon

    -- Incomplete icon (small pip for incomplete quests)
    local incompleteIcon = frame:CreateTexture(nil, "OVERLAY")
    incompleteIcon:SetSize(8, 8)
    incompleteIcon:SetPoint("LEFT", 23, 0)
    incompleteIcon:SetTexture("Interface\\Buttons\\WHITE8x8")
    incompleteIcon:SetVertexColor(0.7, 0.5, 0.2, 0.8)  -- Muted orange
    incompleteIcon:Hide()
    frame.incompleteIcon = incompleteIcon

    -- Label
    local label = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", 28, 0)
    label:SetPoint("RIGHT", -80, 0)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    frame.label = label

    -- Progress (right side)
    local progress = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
    progress:SetPoint("RIGHT", -8, 0)
    progress:SetJustifyH("RIGHT")
    frame.progress = progress

    -- Wishlist star badge (next to quest name)
    local wishlistStar = frame:CreateTexture(nil, "OVERLAY")
    wishlistStar:SetSize(WISHLIST_STAR_SIZE, WISHLIST_STAR_SIZE)
    wishlistStar:SetPoint("LEFT", 40, 0)  -- Will be repositioned after label
    wishlistStar:SetAtlas("PetJournal-FavoritesIcon")
    wishlistStar:SetVertexColor(unpack(COLORS.GOLD))
    wishlistStar:Hide()
    frame.wishlistStar = wishlistStar

    frame:EnableMouse(true)
end

local function ResetZoneQuestFrameState(frame)
    if QuestsTab and QuestsTab.hoveredQuestFrame == frame then
        QuestsTab.hoveredQuestFrame = nil
    end
    frame.selectionBorder:Hide()
    frame.checkIcon:Hide()
    if frame.incompleteIcon then frame.incompleteIcon:Hide() end
    if frame.wishlistStar then frame.wishlistStar:Hide() end
    frame.questID = nil
    frame.recordID = nil
    frame.expansionKey = nil
    frame.zoneName = nil
    frame.isZone = nil
    frame.isComplete = nil
    frame.elementData = nil
    frame:SetScript("OnClick", nil)
    frame:SetScript("OnMouseDown", nil)
    frame:SetScript("OnEnter", nil)
    frame:SetScript("OnLeave", nil)
end

local function SetupZoneHeader(self, frame, elementData)
    frame:SetHeight(HEADER_HEIGHT)
    frame.expansionKey = elementData.expansionKey
    frame.zoneName = elementData.zoneName
    frame.isZone = true

    local searching = elementData.searchGroupKey ~= nil
    local isExpanded = searching or self:IsZoneExpanded(elementData.expansionKey, elementData.zoneName)

    -- Reset background texture state (clears gradient from recycled quest rows)
    addon:ResetBackgroundTexture(frame.bg)

    -- Solid dark background
    frame.bg:SetColorTexture(unpack(COLORS.PANEL_NORMAL_ALT))

    -- Collapse indicator
    frame.indicator:SetText(isExpanded and "-" or "+")
    frame.indicator:SetTextColor(1, 1, 1, 1)
    frame.indicator:SetPoint("LEFT", 8, 0)
    frame.indicator:SetShown(not searching)

    -- Zone name (pure white) - localize via C_Map when possible
    local label = addon:GetLocalizedZoneName(elementData.zoneName)
    if searching then
        label = self:SearchResultLabel(addon.L[elementData.expansionKey] or elementData.expansionKey, label)
    end
    frame.label:SetText(label)
    frame.label:SetTextColor(1, 1, 1, 1)
    addon:SetFontSize(frame.label, 14, "")
    frame.label:SetPoint("LEFT", 28, 0)

    -- Progress
    local owned, total = addon:GetZoneCollectionProgress(elementData.expansionKey, elementData.zoneName)
    local percent = total > 0 and math.floor((owned / total) * 100) or 0
    frame.progress:SetText(string.format("%d/%d (%d%%)", owned, total, percent))
    frame.progress:SetTextColor(unpack(addon.TabBaseMixin:GetProgressColor(percent, true)))

    -- Matching zones stay open without changing their saved collapse state.
    if not searching then
        frame:SetScript("OnClick", QuestZoneHeaderOnClick)
        frame:SetScript("OnEnter", QuestZoneHeaderOnEnter)
        frame:SetScript("OnLeave", QuestZoneHeaderOnLeave)
    end
end

local function SetupQuestRow(self, frame, elementData)
    frame:SetHeight(ROW_HEIGHT)
    frame.questID = elementData.questID
    frame.recordID = elementData.recordID
    frame.expansionKey = elementData.searchGroupKey

    -- Check if this specific reward is collected (quests without recordID default to incomplete)
    local record = elementData.recordID and addon:GetRecord(elementData.recordID)
    local isComplete = record and record.isCollected or false
    frame.isComplete = isComplete  -- Store for ApplyQuestRowState to use
    ApplyQuestRowState(frame, IsSelectedQuestRow(frame))

    -- Completion indicator: checkmark for complete, orange pip for incomplete
    frame.indicator:Hide()  -- indicator only used for zone +/-
    if isComplete then
        frame.checkIcon:Show()
        frame.incompleteIcon:Hide()
    else
        frame.checkIcon:Hide()
        frame.incompleteIcon:Show()
    end

    -- Quest name (text color handled by ApplyQuestRowState)
    -- Multi-reward quests show "Quest Name (1)", "Quest Name (2)", etc.
    local questTitle = addon:GetQuestTitle(elementData.questID)
    if elementData.totalRewards and elementData.totalRewards > 1 then
        questTitle = questTitle .. " (" .. elementData.rewardIndex .. ")"
    end
    frame.label:SetText(questTitle)
    addon:SetFontSize(frame.label, 14, "")
    frame.label:SetPoint("LEFT", 40, 0)

    -- Wishlist star (show if item is wishlisted)
    if frame.wishlistStar and elementData.recordID then
        local isWishlisted = addon:IsWishlisted(elementData.recordID)
        addon.TabBaseMixin:UpdateWishlistStar(frame, isWishlisted)
    end

    -- Progress
    local owned, total = addon:GetQuestCollectionProgress(elementData.questID)
    frame.progress:SetText(string.format("%d/%d", owned, total))
    local progressComplete = owned == total and total > 0
    frame.progress:SetTextColor(unpack(progressComplete and COLORS.PROGRESS_COMPLETE or COLORS.TEXT_TERTIARY))

    frame.elementData = elementData
    frame:SetScript("OnMouseDown", QuestRowOnMouseDown)
    frame:SetScript("OnEnter", QuestRowOnEnter)
    frame:SetScript("OnLeave", QuestRowOnLeave)
end
addon.QuestsTab = {}
QuestsTab = addon.QuestsTab
local VALID_FILTERS = { all = true, incomplete = true, complete = true }

-- Prefer Blizzard's full quest link when available, then use the client-supported
-- bare quest hyperlink for catalogue quests that GetQuestLink has not cached. If
-- neither produces tooltip data, show a useful local fallback instead of reopening
-- an empty/stale GameTooltip; QUEST_DATA_LOAD_RESULT refreshes the hovered row.
local function ShowQuestTooltip(frame)
    addon:AnchorTooltipToCursor(frame)

    if type(frame.questID) == "number" then
        local questLink = GetQuestLink and GetQuestLink(frame.questID)
        if questLink and GameTooltip:SetHyperlink(questLink) then
            return true
        end
        if GameTooltip:SetHyperlink("quest:" .. frame.questID) then
            return true
        end
    end

    local questTitle = addon:GetQuestTitle(frame.questID) or tostring(frame.questID)
    GameTooltip:SetText(questTitle, 1, 1, 1)

    if type(frame.questID) == "number" and C_QuestLog and C_QuestLog.GetQuestObjectives then
        local objectives = C_QuestLog.GetQuestObjectives(frame.questID)
        if objectives then
            for _, objective in ipairs(objectives) do
                if objective.text and objective.text ~= "" then
                    local color = objective.finished and COLORS.PROGRESS_COMPLETE or COLORS.TEXT_TERTIARY
                    GameTooltip:AddLine(objective.text, color[1], color[2], color[3], true)
                end
            end
        end
    end

    GameTooltip:Show()
    return false
end

-- Apply shared mixin for common tab functionality
Mixin(QuestsTab, addon.TabBaseMixin)
QuestsTab.tabName = "QuestsTab"

-- Named handlers for expansion buttons (bound once, read data from frame fields)
QuestExpansionOnClick = function(frame)
    QuestsTab:SelectExpansion(frame.expansionKey)
end

QuestExpansionOnEnter = function(frame)
    if QuestsTab.selectedExpansionKey ~= frame.expansionKey then
        frame.bg:SetColorTexture(unpack(COLORS.PANEL_HOVER))
    end
end

QuestExpansionOnLeave = function(frame)
    QuestsTab:ApplySelectionButtonState(frame, QuestsTab.selectedExpansionKey == frame.expansionKey)
end

-- Named handlers for zone headers (bound once, read data from frame fields)
QuestZoneHeaderOnClick = function(frame)
    QuestsTab:ToggleZone(frame.expansionKey, frame.zoneName)
end

QuestZoneHeaderOnEnter = function(frame)
    frame.bg:SetColorTexture(unpack(COLORS.PANEL_HOVER_ALT))
end

QuestZoneHeaderOnLeave = function(frame)
    frame.bg:SetColorTexture(unpack(COLORS.PANEL_NORMAL_ALT))
end

-- Explicit recordID, else the quest's first reward (nil when it has none)
local function GetPreviewRecordID(questID, recordID)
    return recordID or addon:GetRecordsForQuest(questID)[1]
end

-- Named handlers for quest rows (bound once, read data from frame fields)
QuestRowOnMouseDown = function(frame, button)
    local elementData = frame.elementData
    if button == "RightButton" then
        addon.ContextMenu:ShowForQuest(frame, elementData.questID, elementData.recordID)
        return
    end

    if IsShiftKeyDown() then
        local recordID = GetPreviewRecordID(elementData.questID, elementData.recordID)
        if not recordID then
            addon:Print(addon.L["QUESTS_TRACKING_FAILED"])
            return
        end
        addon:ToggleTracking(recordID)
    elseif IsControlKeyDown() and elementData.recordID then
        addon:ToggleTracking(elementData.recordID)
    else
        QuestsTab:SelectQuest(elementData)
    end
end

QuestRowOnEnter = function(frame)
    if not IsSelectedQuestRow(frame) then
        frame.bg:SetColorTexture(unpack(COLORS.ROW_BG_SOLID))
    end

    local recordID = GetPreviewRecordID(frame.questID, frame.recordID)
    if recordID then
        addon:FireEvent("RECORD_SELECTED", recordID)
    end

    QuestsTab.hoveredQuestFrame = frame
    local showedNativeTooltip = ShowQuestTooltip(frame)
    if not showedNativeTooltip and type(frame.questID) == "number"
        and C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        C_QuestLog.RequestLoadQuestByID(frame.questID)
    end
end

QuestRowOnLeave = function(frame)
    if QuestsTab.hoveredQuestFrame == frame then
        QuestsTab.hoveredQuestFrame = nil
    end
    GameTooltip:Hide()

    ApplyQuestRowState(frame, IsSelectedQuestRow(frame))

    if QuestsTab.selectionPreviewSuppressed then return end
    local previewID = GetPreviewRecordID(QuestsTab.selectedQuestID, QuestsTab.selectedRecordID)
    if previewID then
        addon:FireEvent("RECORD_SELECTED", previewID)
    end
end

-- Helper to get quests db state (avoids repeated nil checks)
local function GetQuestsDB()
    return addon.db and addon.db.browser and addon.db.browser.quests
end

-- Profiles written before selectedRecordID existed persist a quest with no reward ID.
-- Adopt the quest's first visible reward so the restored row highlights instead of
-- looking unselected until the first click. Does not fire RECORD_SELECTED: a restored
-- selection populates the preview on first hover/click, same as any other tab show.
-- Called on show, once the index exists, and before visibility-triggered refreshes,
-- because the tab can be restored before catalog data loads or while every reward is
-- hidden. For a shared reward, adapt only the displayed quest key to this
-- character. Keep the saved selection intact across faction changes.
local function NormalizeSavedQuestSelection(self)
    if not self.selectedQuestID then return end
    if self.selectedRecordID then
        self.selectedQuestID = addon:GetFactionQuestKey(self.selectedRecordID) or self.selectedQuestID
        return
    end
    local visibleRecords = addon:FilterVisibleDecorIds(addon:GetRecordsForQuest(self.selectedQuestID))
    self.selectedRecordID = visibleRecords[1]
    if not self.selectedRecordID then return end
    local db = GetQuestsDB()
    if db then db.selectedRecordID = self.selectedRecordID end
end

-- UI elements
QuestsTab.frame = nil
QuestsTab.toolbar = nil
QuestsTab.expansionPanel = nil
QuestsTab.expansionScrollBox = nil
QuestsTab.zoneQuestPanel = nil
QuestsTab.zoneQuestScrollBox = nil
QuestsTab.zoneQuestScrollBar = nil
QuestsTab.searchBox = nil
QuestsTab.filterButtons = {}
QuestsTab.emptyState = nil
QuestsTab.noExpansionState = nil

-- State
QuestsTab.selectedExpansionKey = nil
QuestsTab.selectedQuestID = nil
QuestsTab.selectedRecordID = nil  -- For multi-reward quests
-- Responsive toolbar state
QuestsTab.toolbarLayout = nil  -- "full", "noFilter", "minimal"
QuestsTab.filterContainer = nil  -- Reference for responsive hiding


--------------------------------------------------------------------------------
-- Main Frame
--------------------------------------------------------------------------------

function QuestsTab:Create(parent)
    if self.frame then return end

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
    frame:Hide()  -- Hidden by default, shown when tab selected
    self.frame = frame

    -- Create toolbar
    self:CreateToolbar(frame)

    -- Create expansion panel (left column)
    self:CreateExpansionPanel(frame)

    -- Create zone/quest panel (right side - fills remaining space)
    self:CreateZoneQuestPanel(frame)

    -- Create empty states
    self:CreateEmptyStates()

    addon:Debug("QuestsTab created")
end

function QuestsTab:Show()
    if not self.frame then return end

    local skipRefresh = self.ownershipRefreshedThisShow
    self.ownershipRefreshedThisShow = nil

    -- Build index if not done
    if addon.dataLoaded and not addon.questIndexBuilt then
        addon:BuildQuestIndex()
        addon:BuildQuestHierarchy()
    end

    self.frame:Show()

    -- Skip default rebuild when navigating from Progress
    if self.pendingNavigation then
        self.pendingNavigation = nil
        return
    end

    -- Restore saved state
    local saved = GetQuestsDB()
    if saved then
        self.selectedExpansionKey = saved.selectedExpansionKey
        self.selectedQuestID = saved.selectedQuestID
        self.selectedRecordID = saved.selectedRecordID
        NormalizeSavedQuestSelection(self)
    end

    self:SetCompletionFilter(saved and saved.completionFilter or "all", skipRefresh)
end

function QuestsTab:NavigateFromProgress(expansionKey, filter)
    if self.searchBox then
        self.searchBox:SetText("")
    end
    self:SetCompletionFilter(filter or "all", true)
    local activeFilter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()
    local visibilityCache = self:BuildQuestVisibilityCache(activeFilter, searchText)
    self:BuildExpansionDisplay(visibilityCache)
    if not expansionKey then
        local expansions = addon:GetSortedExpansions()
        expansionKey = expansions[1]
    end
    if expansionKey then self:SelectExpansion(expansionKey, visibilityCache) end
end

function QuestsTab:Hide()
    self.hoveredQuestFrame = nil
    if self.frame then
        self.frame:Hide()
    end
end

function QuestsTab:IsShown()
    return self.frame and self.frame:IsShown()
end

--------------------------------------------------------------------------------
-- Toolbar
--------------------------------------------------------------------------------

function QuestsTab:CreateToolbar(parent)
    self:CreateStandardToolbar(parent, {
        searchPlaceholderKey = "QUESTS_SEARCH_PLACEHOLDER",
        filterPrefix = "QUESTS",
    })
end

-- Note: UpdateToolbarLayout is provided by TabBaseMixin

-- Rebuild the expansion list and, if needed, the zone/quest list.
-- BuildExpansionDisplay returns true when it already triggered BuildZoneQuestDisplay
-- internally (via SelectExpansion or direct call), so we only call it ourselves
-- when that didn't happen.
function QuestsTab:RefreshDisplay()
    addon:CountDebug("rebuild", "QuestsTab")
    local filter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()
    local visibilityCache = self:BuildQuestVisibilityCache(filter, searchText)
    if not self:BuildExpansionDisplay(visibilityCache) then
        self:BuildZoneQuestDisplay(visibilityCache)
    end
end

function QuestsTab:SetCompletionFilter(filterKey, skipRefresh)
    if not VALID_FILTERS[filterKey] then filterKey = "all" end
    for key, btn in pairs(self.filterButtons) do
        btn:SetActive(key == filterKey)
    end
    local db = GetQuestsDB()
    if db then db.completionFilter = filterKey end
    if not skipRefresh then
        self:RefreshDisplay()
    end
end

function QuestsTab:GetCompletionFilter()
    local db = GetQuestsDB()
    return db and db.completionFilter or "all"
end

function QuestsTab:OnSearchTextChanged(text)
    self:RefreshDisplay()
end

--------------------------------------------------------------------------------
-- Expansion Panel (Left Column - narrow list of expansion names)
--------------------------------------------------------------------------------

function QuestsTab:CreateExpansionPanel(parent)
    self:CreateHierarchyPanel(parent, {
        panelKey        = "expansionPanel",
        scrollBoxKey    = "expansionScrollBox",
        dataProviderKey = "expansionDataProvider",
        elementExtent   = HEADER_HEIGHT,
        setupFn         = function(frame, elementData)
            self:SetupExpansionButton(frame, elementData)
        end,
    })
end

function QuestsTab:SetupExpansionButton(frame, elementData)
    local L = addon.L

    -- One-time frame setup
    if not frame.bg then
        local bg = frame:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        frame.bg = bg

        local border = frame:CreateTexture(nil, "ARTWORK")
        border:SetWidth(CONSTS.SELECTION_BORDER_WIDTH)
        border:SetPoint("TOPLEFT", 0, 0)
        border:SetPoint("BOTTOMLEFT", 0, 0)
        border:SetColorTexture(unpack(COLORS.GOLD))
        border:Hide()
        frame.selectionBorder = border

        local pct = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
        pct:SetPoint("RIGHT", -8, 0)
        pct:SetJustifyH("RIGHT")
        frame.percentLabel = pct

        local label = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
        label:SetPoint("LEFT", 10, 0)
        label:SetPoint("RIGHT", pct, "LEFT", -4, 0)
        label:SetJustifyH("LEFT")
        label:SetWordWrap(false)
        frame.label = label

        frame:EnableMouse(true)
        frame:SetScript("OnClick", QuestExpansionOnClick)
        frame:SetScript("OnEnter", QuestExpansionOnEnter)
        frame:SetScript("OnLeave", QuestExpansionOnLeave)
    end

    frame.expansionKey = elementData.expansionKey

    local isSelected = self.selectedExpansionKey == elementData.expansionKey
    self:ApplySelectionButtonState(frame, isSelected)

    frame.label:SetText(L[elementData.expansionKey] or elementData.expansionKey)
    addon:SetFontSize(frame.label, 13, "")

    -- Collection progress percentage (items owned / total items)
    local owned, total = addon:GetExpansionCollectionProgress(elementData.expansionKey)
    local pctValue = total > 0 and (owned / total * 100) or 0
    frame.percentLabel:SetText(string.format("%.0f%%", pctValue))
    frame.percentLabel:SetTextColor(addon:GetCompletionProgressColor(pctValue))
    addon:SetFontSize(frame.percentLabel, 11, "")

end

local function CommitExpansion(self, expansionKey)
    local prevSelected = self.selectedExpansionKey
    self.selectedExpansionKey = expansionKey

    local db = GetQuestsDB()
    if db then db.selectedExpansionKey = expansionKey end
    self:UpdateHierarchySelection(self.expansionScrollBox, "expansionKey", prevSelected, expansionKey,
        function() return self.selectedExpansionKey end)
end

function QuestsTab:SelectExpansion(expansionKey, visibilityCache)
    if self.searchGroups then
        local quest = self:JumpToSearchGroup(self.zoneQuestScrollBox, expansionKey)
        if quest then self:SelectQuest(quest) end
        return
    end

    local changed = self.selectedExpansionKey ~= expansionKey
    CommitExpansion(self, expansionKey)
    if changed then
        local db = GetQuestsDB()
        if db and db.expandedZones then
            for _, zoneName in ipairs(addon:GetSortedZones(expansionKey)) do
                local key = expansionKey .. ":" .. zoneName
                db.expandedZones[key] = nil  -- nil = default expanded
            end
        end
        self.selectedQuestID = nil
        self.selectedRecordID = nil
        if db then
            db.selectedQuestID = nil
            db.selectedRecordID = nil
        end
        addon:FireEvent("RECORD_SELECTED", nil)
    end

    -- Rebuild zone/quest panel
    self:BuildZoneQuestDisplay(visibilityCache)
end

--------------------------------------------------------------------------------
-- Zone/Quest Panel (Middle Column - zones with expandable quests)
--------------------------------------------------------------------------------

function QuestsTab:CreateZoneQuestPanel(parent)
    local panel = CreateFrame("Frame", nil, parent)
    -- Position to right of expansion panel, fill remaining space
    panel:SetPoint("TOPLEFT", self.expansionPanel, "TOPRIGHT", 0, 0)
    panel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    self.zoneQuestPanel = panel

    -- Background (darker, matches sidebar)
    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.04, 0.04, 0.06, 0.98)

    -- Create scroll container
    local scrollContainer = CreateFrame("Frame", nil, panel)
    scrollContainer:SetPoint("TOPLEFT", HIERARCHY_PADDING, -HIERARCHY_PADDING)
    scrollContainer:SetPoint("BOTTOMRIGHT", -HIERARCHY_PADDING - 16, HIERARCHY_PADDING)

    -- Create ScrollBox
    local scrollBox = CreateFrame("Frame", nil, scrollContainer, "WowScrollBoxList")
    scrollBox:SetAllPoints()
    self.zoneQuestScrollBox = scrollBox

    -- Create ScrollBar
    local scrollBar = CreateFrame("EventFrame", nil, panel, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", scrollContainer, "TOPRIGHT", 4, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollContainer, "BOTTOMRIGHT", 4, 0)
    self.zoneQuestScrollBar = scrollBar

    -- Create list view with dynamic element heights
    local view = CreateScrollBoxListLinearView()
    view:SetElementExtentCalculator(function(dataIndex, elementData)
        -- Zone headers are taller than quest rows
        if elementData.isZone then
            return HEADER_HEIGHT
        end
        return ROW_HEIGHT
    end)
    view:SetElementInitializer("Button", function(frame, elementData)
        self:SetupZoneQuestButton(frame, elementData)
    end)

    -- Initialize ScrollBox
    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)

    -- Initialize DataProvider once (reused via Flush/InsertTable)
    self.zoneQuestDataProvider = CreateDataProvider()
    scrollBox:SetDataProvider(self.zoneQuestDataProvider)
end

function QuestsTab:SetupZoneQuestButton(frame, elementData)
    InitializeZoneQuestFrame(frame)
    ResetZoneQuestFrameState(frame)

    if elementData.isZone then
        SetupZoneHeader(self, frame, elementData)
    else
        SetupQuestRow(self, frame, elementData)
    end
end

-- Filter a quest's visible rewards by search text. Quest/zone/expansion matches keep
-- the whole quest group; a reward-name-only match keeps just the matching rewards.
-- questKey can be a numeric questID or a string questName
local function FilterQuestRecordsForSearch(questKey, visibleRecords, searchText, zoneName, expansionKey)
    if #visibleRecords == 0 then return nil end
    if searchText == "" then return visibleRecords end

    -- Check quest title (API/localized)
    local title = addon:NormalizeSearchText(addon:GetQuestTitle(questKey) or "")
    if title:find(searchText, 1, true) then return visibleRecords end

    -- Also check scraped English name for numeric keys (API title may differ or be unavailable)
    if type(questKey) == "number" then
        local fallback = addon.questTitleFallback and addon.questTitleFallback[questKey]
        if fallback and addon:NormalizeSearchText(fallback):find(searchText, 1, true) then
            return visibleRecords
        end
    end

    -- Check zone name (English and localized)
    if addon:NormalizeSearchText(zoneName):find(searchText, 1, true) then return visibleRecords end
    local localizedZone = addon:GetLocalizedZoneName(zoneName)
    if localizedZone ~= zoneName
        and addon:NormalizeSearchText(localizedZone):find(searchText, 1, true) then
        return visibleRecords
    end

    -- Check expansion name
    local expName = addon:NormalizeSearchText(addon.L[expansionKey] or expansionKey)
    if expName:find(searchText, 1, true) then return visibleRecords end

    -- Reward-name-only searches narrow multi-reward quests to exact matching rows.
    local matchingRecords = {}
    for _, recordID in ipairs(visibleRecords) do
        local record = addon:GetRecord(recordID)
        if record and record.name
            and addon:NormalizeSearchText(record.name):find(searchText, 1, true) then
            matchingRecords[#matchingRecords + 1] = recordID
        end
    end

    return #matchingRecords > 0 and matchingRecords or nil
end

-- Check if quest passes completion filter (based on collection progress, not quest turn-in)
-- questKey can be a numeric questID or a string questName
local function QuestPassesCompletionFilter(questKey, filter)
    if filter == "all" then return true end
    -- Use collection progress: complete = all rewards owned
    local owned, total = addon:GetQuestCollectionProgress(questKey)
    local isComplete = total > 0 and owned == total
    if filter == "complete" then return isComplete end
    return not isComplete  -- "incomplete" or unknown defaults to showing incomplete
end

local QUEST_VISIBILITY_KEY_SEP = "\0"

local function GetQuestVisibilityKey(expansionKey, zoneName, questKey)
    return tostring(expansionKey) .. QUEST_VISIBILITY_KEY_SEP
        .. tostring(zoneName) .. QUEST_VISIBILITY_KEY_SEP
        .. type(questKey) .. QUEST_VISIBILITY_KEY_SEP
        .. tostring(questKey)
end

local function GetVisibleQuestRecords(questKey)
    return addon:FilterVisibleDecorIds(addon:GetRecordsForQuest(questKey))
end

function QuestsTab:BuildQuestVisibilityCache(filter, searchText)
    local cache = {}
    for _, expansionKey in ipairs(addon:GetSortedExpansions()) do
        for _, zoneName in ipairs(addon:GetSortedZones(expansionKey)) do
            for _, questKey in ipairs(addon:GetQuestsForZone(expansionKey, zoneName)) do
                local visibleRecords = GetVisibleQuestRecords(questKey)
                local matchingRecords = FilterQuestRecordsForSearch(
                    questKey, visibleRecords, searchText, zoneName, expansionKey)
                if matchingRecords and QuestPassesCompletionFilter(questKey, filter) then
                    cache[GetQuestVisibilityKey(expansionKey, zoneName, questKey)] = matchingRecords
                end
            end
        end
    end
    return cache
end

function QuestsTab:GetVisibleQuestRecordIDs(questKey, filter, searchText, zoneName, expansionKey, visibilityCache)
    if visibilityCache then
        return visibilityCache[GetQuestVisibilityKey(expansionKey, zoneName, questKey)]
    end
    local visibleRecords = GetVisibleQuestRecords(questKey)
    local matchingRecords = FilterQuestRecordsForSearch(
        questKey, visibleRecords, searchText, zoneName, expansionKey)
    if matchingRecords and QuestPassesCompletionFilter(questKey, filter) then
        return matchingRecords
    end
    return nil
end

function QuestsTab:IsQuestVisible(questKey, filter, searchText, zoneName, expansionKey, visibilityCache)
    return self:GetVisibleQuestRecordIDs(questKey, filter, searchText, zoneName, expansionKey, visibilityCache) ~= nil
end

function QuestsTab:BuildExpansionDisplay(visibilityCache)
    if not self.expansionScrollBox or not self.expansionDataProvider then return false end

    local elements = {}
    local filter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()

    for _, expansionKey in ipairs(addon:GetSortedExpansions()) do
        local hasVisibleContent = false
        for _, zoneName in ipairs(addon:GetSortedZones(expansionKey)) do
            for _, questKey in ipairs(addon:GetQuestsForZone(expansionKey, zoneName)) do
                if self:IsQuestVisible(questKey, filter, searchText, zoneName, expansionKey, visibilityCache) then
                    hasVisibleContent = true
                    break
                end
            end
            if hasVisibleContent then break end
        end
        if hasVisibleContent then
            table.insert(elements, { expansionKey = expansionKey })
        end
    end

    -- Reuse DataProvider: Flush and insert new elements
    self:SetSearchGroups(searchText, elements, "expansionKey")
    self.expansionDataProvider:Flush()
    if #elements > 0 then
        self.expansionDataProvider:InsertTable(elements)
    end

    if self.searchGroups then return false end

    -- Build lookup set for O(1) visibility checks
    local visibleExpansions = {}
    for _, elem in ipairs(elements) do
        visibleExpansions[elem.expansionKey] = true
    end

    -- Auto-select expansion if none selected (prefer The War Within)
    -- Returns true when this function already triggered BuildZoneQuestDisplay internally
    if not self.selectedExpansionKey and #elements > 0 then
        local defaultKey = "EXPANSION_TWW"
        self:SelectExpansion(visibleExpansions[defaultKey] and defaultKey or elements[1].expansionKey, visibilityCache)
        return true
    elseif self.selectedExpansionKey and not visibleExpansions[self.selectedExpansionKey] then
        -- Current selection no longer visible
        if #elements > 0 then
            self:SelectExpansion(elements[1].expansionKey, visibilityCache)
            return true
        else
            -- Nothing matches the current search/filter. Keep the expansion selected
            -- so clearing the search restores it: dropping it here would make the next
            -- rebuild look like an expansion switch, which discards the quest selection.
            -- BuildZoneQuestDisplay renders the empty list and blanks the preview.
            self:BuildZoneQuestDisplay(visibilityCache)
            return true
        end
    end
    return false
end

function QuestsTab:BuildZoneQuestDisplay(visibilityCache)
    if not self.zoneQuestScrollBox or not self.zoneQuestDataProvider then return end

    local elements = {}
    local filter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()

    for _, expansionKey in ipairs(self.searchGroups or { self.selectedExpansionKey }) do
        local searchGroupKey = self.searchGroups and expansionKey
        for _, zoneName in ipairs(addon:GetSortedZones(expansionKey)) do
            local zoneQuests = {}
            for _, questKey in ipairs(addon:GetQuestsForZone(expansionKey, zoneName)) do
                local recordIDs = self:GetVisibleQuestRecordIDs(questKey, filter, searchText, zoneName, expansionKey, visibilityCache)
                if recordIDs then
                    -- Multi-reward quests: show one entry per reward
                    local numRewards = #recordIDs
                    if numRewards > 1 then
                        for i, recordID in ipairs(recordIDs) do
                            table.insert(zoneQuests, {
                                questID = questKey,
                                recordID = recordID,
                                rewardIndex = i,
                                totalRewards = numRewards
                            })
                        end
                    else
                        table.insert(zoneQuests, {
                            questID = questKey,
                            recordID = recordIDs[1]
                        })
                    end
                end
            end
            if #zoneQuests > 0 then
                table.insert(elements, {
                    isZone = true, expansionKey = expansionKey, zoneName = zoneName,
                    searchGroupKey = searchGroupKey,
                })
                if searchGroupKey or self:IsZoneExpanded(expansionKey, zoneName) then
                    for _, quest in ipairs(zoneQuests) do
                        quest.searchGroupKey = searchGroupKey
                        table.insert(elements, quest)
                    end
                end
            end
        end
    end

    -- Reuse DataProvider: Flush and insert new elements
    self.zoneQuestDataProvider:Flush()
    if #elements > 0 then
        self.zoneQuestDataProvider:InsertTable(elements)
    end

    -- The selection is user state, so view changes never touch it: collapsing a zone
    -- or narrowing the search/filter only hides rows, and both the in-memory and the
    -- persisted selection survive until the user picks another quest or switches
    -- expansion. UpdateEmptyStates blanks the preview while no rows are listed; this
    -- restores it as soon as rows come back.
    self:RestoreSuppressedPreview(#elements > 0, self.selectedRecordID)

    self:UpdateEmptyStates()
end

function QuestsTab:IsZoneExpanded(expansionKey, zoneName)
    local db = GetQuestsDB()
    if not db or not db.expandedZones then return true end
    local key = expansionKey .. ":" .. zoneName
    return db.expandedZones[key] ~= false
end

function QuestsTab:ToggleZone(expansionKey, zoneName)
    local db = GetQuestsDB()
    if db and db.expandedZones then
        local key = expansionKey .. ":" .. zoneName
        db.expandedZones[key] = not self:IsZoneExpanded(expansionKey, zoneName)
    end
    self:BuildZoneQuestDisplay()
end

function QuestsTab:SelectQuest(elementData)
    if elementData.searchGroupKey then
        CommitExpansion(self, elementData.searchGroupKey)
    end
    local questID = elementData.questID
    local recordID = elementData.recordID

    local prevSelectedQuest = self.selectedQuestID
    local prevSelectedRecord = self.selectedRecordID
    self.selectedQuestID = questID
    self.selectedRecordID = recordID

    local db = GetQuestsDB()
    if db then
        db.selectedQuestID = questID
        db.selectedRecordID = recordID
    end

    -- Update zone/quest panel visuals
    if self.zoneQuestScrollBox then
        self.zoneQuestScrollBox:ForEachFrame(function(frame)
            if frame.questID then
                local wasSelected = frame.questID == prevSelectedQuest and
                    (not prevSelectedRecord or frame.recordID == prevSelectedRecord)
                local isSelected = IsSelectedQuestRow(frame)
                if wasSelected or isSelected then
                    ApplyQuestRowState(frame, isSelected)
                end
            end
        end)
    end

    -- Preview the specific reward (use stored recordID for multi-reward quests)
    local previewID = GetPreviewRecordID(questID, recordID)
    if previewID then
        addon:FireEvent("RECORD_SELECTED", previewID)
    end

    addon:Debug("Selected quest: " .. tostring(questID) .. (recordID and (" recordID: " .. recordID) or ""))
end

--------------------------------------------------------------------------------
-- Empty States
--------------------------------------------------------------------------------

function QuestsTab:CreateEmptyStates()
    -- No quest sources found state (shown in expansion panel)
    self.emptyState = addon:CreateEmptyStateFrame(
        self.expansionPanel,
        "QUESTS_EMPTY_NO_SOURCES",
        "QUESTS_EMPTY_NO_SOURCES_DESC",
        EXPANSION_PANEL_WIDTH - 16
    )

    -- "Select an expansion" state (shown in zone/quest panel when no expansion selected)
    self.noExpansionState = addon:CreateEmptyStateFrame(self.zoneQuestPanel, "QUESTS_SELECT_EXPANSION")

    -- No search/filter results state
    self.noResultsState = addon:CreateEmptyStateFrame(self.zoneQuestPanel, "QUESTS_EMPTY_NO_RESULTS")
end

function QuestsTab:UpdateEmptyStates()
    local hasQuests = addon:GetQuestCount() > 0
    local expansionResults = self.expansionDataProvider and self.expansionDataProvider:GetSize() or 0
    local hasVisibleExpansions = expansionResults > 0
    local hasExpansion = self.searchGroups ~= nil or self.selectedExpansionKey ~= nil
    local questResults = self.zoneQuestDataProvider and self.zoneQuestDataProvider:GetSize() or 0
    local showQuestList = hasQuests and hasVisibleExpansions and hasExpansion and questResults > 0
    local showNoResults = hasQuests and ((not hasVisibleExpansions) or (hasExpansion and questResults == 0))
    local showNoExpansion = hasQuests and hasVisibleExpansions and not hasExpansion and not showNoResults

    if self.emptyState then self.emptyState:SetShown(not hasQuests) end
    if self.noExpansionState then self.noExpansionState:SetShown(showNoExpansion) end
    if self.noResultsState then self.noResultsState:SetShown(showNoResults) end
    if self.expansionScrollBox then self.expansionScrollBox:SetShown(hasQuests and hasVisibleExpansions) end
    if self.zoneQuestScrollBox then self.zoneQuestScrollBox:SetShown(showQuestList) end
    if self.zoneQuestScrollBar then self.zoneQuestScrollBar:SetShown(showQuestList) end

    if showNoResults then
        -- Keep the selection but blank its preview while the panel lists nothing;
        -- BuildZoneQuestDisplay restores the preview when rows return.
        self:SuppressPreviewWhileEmpty(self.selectedRecordID ~= nil)
    end
end

--------------------------------------------------------------------------------
-- Event Handlers
--------------------------------------------------------------------------------

QuestsTab:RegisterTabVisibility("QUESTS")

addon:RegisterInternalEvent("DATA_LOADED", function()
    -- Build quest index when data is available
    if QuestsTab:IsShown() and not addon.questIndexBuilt then
        addon:BuildQuestIndex()
        addon:BuildQuestHierarchy()
        -- Retry the legacy-profile reward adoption: Show() may have run before the
        -- index existed (restored tab on a slow login), leaving it unresolved.
        NormalizeSavedQuestSelection(QuestsTab)
        QuestsTab:RefreshDisplay()
    end
end)

local function RefreshQuestSelection()
    if QuestsTab:IsShown() then
        NormalizeSavedQuestSelection(QuestsTab)
        QuestsTab:RefreshDisplay()
    end
end
addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, RefreshQuestSelection)
addon:RegisterInternalEvent(addon.Events.QUEST_FACTION_CHANGED, RefreshQuestSelection)

addon:RegisterWoWEvent("QUEST_DATA_LOAD_RESULT", function(questID, success)
    local frame = QuestsTab.hoveredQuestFrame
    if success and QuestsTab:IsShown() and frame and frame.questID == questID then
        ShowQuestTooltip(frame)
    end
end)

-- Debounced wrapper for noisy quest events (coalesces rapid-fire into single refresh)
local questRefreshTimer = nil
local function DebouncedQuestRefresh()
    if not QuestsTab:IsShown() then return end
    if questRefreshTimer then questRefreshTimer:Cancel() end
    questRefreshTimer = C_Timer.NewTimer(CONSTS.TIMER.QUEST_REFRESH_DEBOUNCE, function()
        questRefreshTimer = nil
        if QuestsTab:IsShown() then
            QuestsTab:RefreshDisplay()
        end
    end)
end

addon:RegisterInternalEvent("QUEST_ALL_TITLES_LOADED", DebouncedQuestRefresh)

QuestsTab:RegisterOwnershipRefresh(function() QuestsTab:RefreshDisplay() end)

-- Update wishlist stars when wishlist changes
addon:RegisterInternalEvent("WISHLIST_CHANGED", function(recordID, isWishlisted)
    if QuestsTab:IsShown() and QuestsTab.zoneQuestScrollBox then
        QuestsTab.zoneQuestScrollBox:ForEachFrame(function(frame)
            if frame.recordID == recordID and frame.wishlistStar then
                addon.TabBaseMixin:UpdateWishlistStar(frame, isWishlisted)
                if isWishlisted then
                    addon:PlayStarTwinkle(frame.wishlistStar, frame)
                end
            end
        end)
    end
end)

addon.MainFrame:RegisterContentAreaInitializer("QuestsTab", "QUESTS", function(contentArea)
    QuestsTab:Create(contentArea)
end)
