--[[
    Housing Codex - VendorsTab.lua
    Vendor sources tab with Expansion > Zone > Vendor hierarchy
]]

local _, addon = ...

local CONSTS = addon.CONSTANTS
local COLORS = CONSTS.COLORS

local EXPANSION_PANEL_WIDTH = CONSTS.HIERARCHY_PANEL_WIDTH
local HIERARCHY_PADDING = CONSTS.HIERARCHY_PADDING
local HEADER_HEIGHT = CONSTS.HIERARCHY_HEADER_HEIGHT

local VENDOR_ROW_BASE_HEIGHT = 32
local DECOR_ROW_HEIGHT = 24
local ZONE_HEADER_HEIGHT = 28
local DECOR_ICON_SIZE = 22
local WAYPOINT_BUTTON_SIZE = 20
local VENDOR_HEADER_INSET = 4     -- name and progress text distance from the row edges
local VENDOR_HEADER_GAP = 8       -- space before the waypoint button and the progress text
local FACTION_ICON_SIZE = 18
local FACTION_ICON_GAP = 4
local WAYPOINT_MATCH_EPSILON = CONSTS.WAYPOINT_MATCH_EPSILON
local WAYPOINT_OWNER_VENDOR_TRACKING = CONSTS.WAYPOINT_OWNER_VENDOR_TRACKING
local VENDOR_CURRENCY_GOLD_KEY = CONSTS.VENDOR_CURRENCY_GOLD_KEY

local VENDOR_SEARCH_MAX_WIDTH = 250
local VENDOR_SEARCH_MIN_WIDTH = 80
local VENDOR_TOOLBAR_LEFT_OFFSET = CONSTS.GRID_OUTER_PAD + 40
local VENDOR_TOOLBAR_FILTER_GAP = 16

addon.VendorsTab = {}
local VendorsTab = addon.VendorsTab
Mixin(VendorsTab, addon.TabBaseMixin)
VendorsTab.tabName = "VendorsTab"

local function GetVendorsDB()
    return addon.db and addon.db.browser and addon.db.browser.vendors
end
VendorsTab.GetDB = GetVendorsDB


VendorsTab.frame = nil
VendorsTab.toolbar = nil
VendorsTab.expansionPanel = nil
VendorsTab.expansionScrollBox = nil
VendorsTab.vendorPanel = nil
VendorsTab.vendorScrollBox = nil
VendorsTab.vendorScrollBar = nil
VendorsTab.searchBox = nil
VendorsTab.filterButtons = {}
VendorsTab.emptyState = nil
VendorsTab.noExpansionState = nil

VendorsTab.selectedExpansionKey = nil
VendorsTab.selectedVendorNpcId = nil
VendorsTab.selectedVendorZoneName = nil
VendorsTab.selectedVendorLocation = nil  -- where the player clicked this seller on the world map
VendorsTab.selectedDecorId = nil
VendorsTab.hoverVendorNpcId = nil
VendorsTab.hoverVendorZoneName = nil
VendorsTab.hoverDecorId = nil
VendorsTab.activeTrackedNpcId = nil
VendorsTab.activeTrackedDecorId = nil
VendorsTab.activeTrackedLocation = nil  -- the place marked, which can belong to the seller's other NPC ID
VendorsTab.waypointListenerRegistered = false
VendorsTab.onUserWaypointUpdated = nil

VendorsTab.toolbarLayout = nil
VendorsTab.filterContainer = nil
VendorsTab.currentZoneOnly = false
VendorsTab.timewalkingFilter = nil -- session only; nil includes ordinary vendors
VendorsTab.currentZoneCheckbox = nil
VendorsTab.playerZoneRootMapID = nil

--------------------------------------------------------------------------------
-- Main Frame
--------------------------------------------------------------------------------

function VendorsTab:Create(parent)
    if self.frame then return end

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
    frame:Hide()
    self.frame = frame

    self.onUserWaypointUpdated = function()
        self:ReconcileVendorTrackingWithWaypoint()
    end

    self:CreateToolbar(frame)
    self:CreateExpansionPanel(frame)
    self:CreateVendorPanel(frame)
    self:CreateEmptyStates()

    addon:Debug("VendorsTab created")
end

function VendorsTab:Show()
    if not self.frame then return end

    -- OpenToVendor rebuilds with cleared filters right after this Show
    local skipRefresh = self.ownershipRefreshedThisShow or self.navigatingToVendor
    self.ownershipRefreshedThisShow = nil

    if addon.dataLoaded and not addon.vendorIndexBuilt then
        addon:BuildVendorIndex()
    end

    self.frame:Show()

    -- Skip default rebuild when navigating from Progress
    if self.pendingNavigation then
        self.pendingNavigation = nil
        return
    end

    local saved = GetVendorsDB()
    if saved then
        self.selectedExpansionKey = saved.selectedExpansionKey
        self:SetCompletionFilter(saved.completionFilter or "all", skipRefresh)
    end

    self:UpdateEmptyStates()
end

--------------------------------------------------------------------------------
-- Toolbar
--------------------------------------------------------------------------------

function VendorsTab:CreateToolbar(parent)
    self:CreateStandardToolbar(parent, {
        searchPlaceholderKey = "VENDORS_SEARCH_PLACEHOLDER",
        filterPrefix = "VENDORS",
    })

    local xOffset = (self.filterContainer and self.filterContainer:GetWidth() or 0) + 8

    local dropdown = CreateFrame("DropdownButton", nil, self.filterContainer, "WowStyle1FilterDropdownTemplate")
    dropdown.resizeToTextPadding = 36
    dropdown:SetPoint("LEFT", self.filterContainer, "LEFT", xOffset, 0)
    dropdown:SetSize(88, 22)
    dropdown:SetText(addon.L["FILTERS"])
    if dropdown.Text then
        dropdown.Text:ClearAllPoints()
        dropdown.Text:SetPoint("TOP", -6, 0)
        dropdown.Text:SetFontObject(addon:GetFontObject("GameFontNormalSmall"))
        addon:RegisterFontString(dropdown.Text, "GameFontNormalSmall")
    end
    dropdown:SetupMenu(function(_, rootDescription)
        self:SetupCurrencyFilterMenu(rootDescription)
        self:SetupTimewalkingFilterMenu(rootDescription)
    end)
    xOffset = xOffset + dropdown:GetWidth() + 8

    local check = addon:CreateCheckbox(self.filterContainer)
    check:SetPoint("LEFT", self.filterContainer, "LEFT", xOffset, 0)
    check:SetSize(22, 22)
    check.Text:SetFontObject(addon:GetFontObject("GameFontNormalSmall"))
    addon:RegisterFontString(check.Text, "GameFontNormalSmall")
    check.Text:SetText(addon.L["VENDORS_CURRENT_ZONE"])
    check.Text:SetTextColor(1, 0.82, 0)
    check:SetChecked(false)
    check:SetScript("OnClick", function(cb)
        self.currentZoneOnly = cb:GetChecked()
        self:RefreshDisplay()
    end)
    self.currentZoneCheckbox = check

    local currentZoneWidth = 22
    if check.Text and check.Text:GetStringWidth() then
        currentZoneWidth = currentZoneWidth + check.Text:GetStringWidth() + 6
    end
    self.filterContainer:SetWidth(xOffset + currentZoneWidth)

    local toolbarWidth = self.toolbar and self.toolbar:GetWidth()
    if toolbarWidth and toolbarWidth > 0 then
        self:UpdateToolbarLayout(toolbarWidth)
    end
end

function VendorsTab:ClearCurrentZoneFilter()
    if self.currentZoneCheckbox then
        self.currentZoneCheckbox:SetChecked(false)
    end
    self.currentZoneOnly = false
end

function VendorsTab:GetCurrencyFilter()
    local db = GetVendorsDB()
    if not db then return nil end
    if type(db.currencyFilter) ~= "table" then
        db.currencyFilter = {}
    end
    return db.currencyFilter
end

function VendorsTab:GetActiveCurrencyFilterCount(skipReconcile)
    if not skipReconcile then
        self:ReconcileCurrencyFilter()
    end

    local filters = self:GetCurrencyFilter()
    if not filters then return 0 end

    local count = 0
    for _, selected in pairs(filters) do
        if selected then
            count = count + 1
        end
    end
    return count
end

function VendorsTab:HasActiveCurrencyFilter(skipReconcile)
    return self:GetActiveCurrencyFilterCount(skipReconcile) > 0
end

function VendorsTab:SetCurrencyFilterEnabled(currencyKey, enabled)
    if not currencyKey then return end

    local filters = self:GetCurrencyFilter()
    if not filters then return end

    if enabled then
        filters[currencyKey] = true
    else
        filters[currencyKey] = nil
    end

    self:RefreshDisplay()
end

function VendorsTab:ClearCurrencyFilter(skipRefresh)
    local filters = self:GetCurrencyFilter()
    if filters then
        wipe(filters)
    end

    if not skipRefresh then
        self:RefreshDisplay()
    end
end

function VendorsTab:GetCurrencyLabel(currencyKey)
    if currencyKey == VENDOR_CURRENCY_GOLD_KEY then
        return addon.L["CURRENCY_GOLD"]
    end
    return addon:GetLocalizedCurrencyName(currencyKey)
end

function VendorsTab:PruneUnknownCurrencyFilters(validKeys)
    if not validKeys or not next(validKeys) then return false end

    local filters = self:GetCurrencyFilter()
    if not filters then return false end

    local changed = false
    for currencyKey in pairs(filters) do
        if not validKeys[currencyKey] then
            filters[currencyKey] = nil
            changed = true
        end
    end
    return changed
end

function VendorsTab:ReconcileCurrencyFilter()
    return self:PruneUnknownCurrencyFilters(addon:GetVendorCurrencyKeys())
end

function VendorsTab:GetCurrencyFilterOptions()
    local validKeys = addon:GetVendorCurrencyKeys()
    self:PruneUnknownCurrencyFilters(validKeys)

    local options = {}
    for currencyKey in pairs(validKeys or {}) do
        options[#options + 1] = { key = currencyKey, label = self:GetCurrencyLabel(currencyKey) }
    end
    addon:SortByName(options,
        function(option) return option.label end,
        function(option) return option.key end)
    return options
end

-- The clicked place's own zone when it is not the one the seller is listed under, else nil
local function GetClickedZoneName(npcId, zoneName)
    local clicked = VendorsTab:GetClickedLocation(npcId, zoneName)
    local listed = clicked and addon:GetNPCLocationForZone(npcId, zoneName)
    local clickedRoot = listed and addon:GetZoneRootMapID(clicked.uiMapId)
    if not clickedRoot or clickedRoot == addon:GetZoneRootMapID(listed.uiMapId) then return nil end
    local mapInfo = C_Map.GetMapInfo(clickedRoot)
    return mapInfo and mapInfo.name
end

-- The zone to name for a seller's row: the one its waypoint goes to
local function GetVendorZoneLabel(npcId, zoneName)
    return GetClickedZoneName(npcId, zoneName) or (zoneName and addon:GetLocalizedZoneName(zoneName)) or nil
end

function VendorsTab:GetSelectedVendorDecorDetails(recordID)
    if not recordID then return nil end

    local npcId, contextKind
    local searchPreview = self.searchPreview
    if self.hoverVendorNpcId and self.hoverDecorId == recordID then
        npcId = self.hoverVendorNpcId
        if self.selectedVendorNpcId == npcId and self.selectedVendorZoneName == self.hoverVendorZoneName
            and self.selectedDecorId == recordID then
            contextKind = "selected"
        else
            contextKind = "hover"
        end
    elseif searchPreview and searchPreview.decorId == recordID then
        npcId = searchPreview.npcId
        contextKind = "search"
    elseif self.selectedVendorNpcId and self.selectedDecorId == recordID then
        npcId = self.selectedVendorNpcId
        contextKind = "selected"
    else
        return nil
    end

    local vendorData = addon.vendorIndex and addon.vendorIndex[npcId]
    if not vendorData or not vendorData.decorIds then return nil end

    local hasDecor = false
    for _, decorId in ipairs(vendorData.decorIds) do
        if decorId == recordID then
            hasDecor = true
            break
        end
    end
    if not hasDecor then return nil end

    local zoneName
    if contextKind == "hover" then
        zoneName = self.hoverVendorZoneName
    elseif contextKind == "search" then
        zoneName = searchPreview.zoneName
    else
        zoneName = self.selectedVendorZoneName
    end
    local zoneCache = addon.vendorZoneCache and addon.vendorZoneCache[npcId]
    if not zoneName and zoneCache then
        zoneName = zoneCache.zoneName
    end

    local cost, currencyName, _, costComponents = addon:GetVendorDecorCostDetails(vendorData, recordID)

    local promoSet = addon.VendorPromotionalDecorIds
        and addon.VendorPromotionalDecorIds[vendorData.npcId]

    return {
        contextKind = contextKind,
        npcId = vendorData.npcId,
        vendorName = addon:GetLocalizedNPCName(vendorData.npcId, vendorData.npcName)
            or vendorData.npcName
            or addon.L["VENDOR_UNKNOWN"],
        zoneName = GetVendorZoneLabel(npcId, zoneName),
        listedZone = zoneName,
        cost = cost,
        currencyName = currencyName,
        costComponents = costComponents,
        isPromotional = promoSet and promoSet[recordID] == true,
    }
end

function VendorsTab:SetHoverVendorDecor(npcId, zoneName, decorId)
    self.hoverVendorNpcId = npcId
    self.hoverVendorZoneName = zoneName
    self.hoverDecorId = decorId
end

function VendorsTab:ClearHoverVendorDecor(npcId, decorId)
    if (not npcId and not decorId)
        or (self.hoverVendorNpcId == npcId and self.hoverDecorId == decorId)
    then
        self.hoverVendorNpcId = nil
        self.hoverVendorZoneName = nil
        self.hoverDecorId = nil
    end
end

function VendorsTab:SetupCurrencyFilterMenu(rootDescription)
    local L = addon.L
    local options = self:GetCurrencyFilterOptions()
    local filters = self:GetCurrencyFilter()
    local currencySubmenu = rootDescription:CreateButton(L["VENDORS_FILTER_CURRENCY"])

    currencySubmenu:CreateRadio(
        L["VENDORS_FILTER_ALL_CURRENCIES"],
        function()
            return not self:HasActiveCurrencyFilter()
        end,
        function()
            self:ClearCurrencyFilter(true)
            self:RefreshDisplay()
            return MenuResponse.Refresh
        end
    )

    currencySubmenu:CreateSpacer()

    if #options == 0 then
        currencySubmenu:CreateTitle(L["VENDORS_FILTER_NO_CURRENCIES"])
        return
    end

    for _, option in ipairs(options) do
        local currencyKey = option.key
        local label = option.label
        currencySubmenu:CreateCheckbox(
            label,
            function()
                return filters and filters[currencyKey] == true
            end,
            function()
                self:SetCurrencyFilterEnabled(currencyKey, not (filters and filters[currencyKey] == true))
                return MenuResponse.Refresh
            end
        )
    end
end

function VendorsTab:SetTimewalkingFilter(value, skipRefresh)
    self.timewalkingFilter = value
    if not skipRefresh then
        self:RefreshDisplay()
    end
end

function VendorsTab:SetupTimewalkingFilterMenu(rootDescription)
    local L = addon.L
    local submenu = rootDescription:CreateButton(L["VENDORS_FILTER_TIMEWALKING"])
    local function IsSelected(value)
        return self.timewalkingFilter == value
    end
    local function Select(value)
        self:SetTimewalkingFilter(value)
        return MenuResponse.Refresh
    end
    submenu:CreateRadio(L["VENDORS_FILTER_ALL_VENDORS"], IsSelected, Select, nil)
    submenu:CreateRadio(L["VENDORS_FILTER_ALL_TIMEWALKING"], IsSelected, Select, "all")
    submenu:CreateSpacer()
    for _, expansion in ipairs(addon.TimewalkingWeek:GetVendorExpansions()) do
        submenu:CreateRadio(L["EXPANSION_" .. expansion], IsSelected, Select, expansion)
    end
end

function VendorsTab:UpdateToolbarLayout(toolbarWidth)
    if not toolbarWidth then return end

    local filterWidth = self.filterContainer and self.filterContainer:GetWidth() or 0
    local newLayout
    local searchWidth = VENDOR_SEARCH_MAX_WIDTH
    local showFilter = true

    local availableWithFilter = toolbarWidth - VENDOR_TOOLBAR_LEFT_OFFSET - VENDOR_TOOLBAR_FILTER_GAP - filterWidth
    if availableWithFilter >= VENDOR_SEARCH_MAX_WIDTH then
        newLayout = "full"
    elseif availableWithFilter >= VENDOR_SEARCH_MIN_WIDTH then
        newLayout = "full"
        searchWidth = availableWithFilter
    else
        showFilter = false
        local availableWithoutFilter = toolbarWidth - VENDOR_TOOLBAR_LEFT_OFFSET
        if availableWithoutFilter >= VENDOR_SEARCH_MAX_WIDTH then
            newLayout = "noFilter"
        elseif availableWithoutFilter >= VENDOR_SEARCH_MIN_WIDTH then
            newLayout = "noFilter"
            searchWidth = availableWithoutFilter
        else
            newLayout = "minimal"
        end
    end

    if self.searchBox then
        if newLayout == "minimal" then
            self.searchBox:Hide()
        else
            self.searchBox:SetWidth(searchWidth)
            self.searchBox:Show()
        end
    end

    if self.filterContainer then
        self.filterContainer:SetShown(showFilter)
    end

    if self.toolbarLayout == newLayout then return end
    self.toolbarLayout = newLayout
    addon:Debug((self.tabName or "VendorsTab") .. " toolbar layout: " .. newLayout .. " (width: " .. math.floor(toolbarWidth) .. ")")
end

-- Rebuild the expansion list and, if needed, the vendor list.
local searchCache, filterCache, visibleVendorDecorCache

-- Run one rebuild pass with fresh per-pass caches. xpcall reports an error and still
-- clears the caches, so a failed pass cannot leave stale results for later reads.
local function WithRebuildCaches(fn)
    searchCache = {}
    filterCache = {}
    visibleVendorDecorCache = {}
    xpcall(fn, CallErrorHandler)
    searchCache = nil
    filterCache = nil
    visibleVendorDecorCache = nil
end

-- BuildExpansionDisplay returns true when it already triggered BuildVendorDisplay
-- internally (via SelectExpansion or direct call), so we only call it ourselves
-- when that didn't happen.
function VendorsTab:RefreshDisplay()
    addon:CountDebug("rebuild", "VendorsTab")
    if self.currentZoneOnly then
        self:UpdatePlayerZone()
    end
    -- Before any row reads a name, so that every name still missing is asked for again
    addon:RequestVendorNames()
    WithRebuildCaches(function()
        self:ReconcileCurrencyFilter()
        if not self:BuildExpansionDisplay() then
            self:BuildVendorDisplay()
        end
    end)
end

--------------------------------------------------------------------------------
-- Expansion Panel (Left Column)
--------------------------------------------------------------------------------

function VendorsTab:CreateExpansionPanel(parent)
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

-- Named handlers for expansion buttons (bound once, read data from frame fields)
local function IsExpansionSelected(frame)
    return VendorsTab.selectedExpansionKey == frame.expansionKey
end

local function VendorExpansionButtonOnClick(frame, button)
    if VendorsTab.searchGroups then
        VendorsTab:SelectSearchVendor(frame.expansionKey)
        return
    end
    if button == "RightButton" and IsExpansionSelected(frame) then
        VendorsTab:ExpandAllZones(frame.expansionKey)
        return
    end
    VendorsTab:SelectExpansion(frame.expansionKey)
end

local function VendorExpansionButtonOnEnter(frame)
    if not IsExpansionSelected(frame) then
        frame.bg:SetColorTexture(unpack(COLORS.PANEL_HOVER))
    end
end

local function VendorExpansionButtonOnLeave(frame)
    VendorsTab:ApplySelectionButtonState(frame, IsExpansionSelected(frame))
end

-- Named handlers for zone header rows (bound once, read data from frame fields)
local function VendorZoneHeaderOnClick(frame)
    if frame.isForceExpanded then return end
    VendorsTab:ToggleZone(frame.expansionKey, frame.zoneName)
end

local function VendorZoneHeaderOnEnter(frame)
    frame.bg:SetColorTexture(unpack(COLORS.PANEL_HOVER_ALT))
end

local function VendorZoneHeaderOnLeave(frame)
    frame.bg:SetColorTexture(unpack(COLORS.PANEL_NORMAL_ALT))
end

-- Named handlers for vendor rows (bound once, read data from frame fields)
function VendorsTab:IsSelectedVendor(row)
    return self.selectedVendorNpcId ~= nil and self.selectedVendorNpcId == row.npcId
        and self.selectedExpansionKey == row.expansionKey and self.selectedVendorZoneName == row.zoneName
end

local function VendorRowOnClick(frame, button)
    local decorIds = frame.decorIds
    if not decorIds or #decorIds == 0 then return end
    if button == "RightButton" then
        addon.ContextMenu:ShowForDecor(frame, decorIds[1], { npcId = frame.npcId, zoneName = frame.zoneName })
        return
    end
    VendorsTab:HandleItemSelection({
        decorId = decorIds[1],
        npcId = frame.npcId,
        zoneName = frame.zoneName,
        expansionKey = frame.expansionKey,
    })
end

local function VendorRowOnEnter(frame)
    if not VendorsTab:IsSelectedVendor(frame) then
        frame.bg:SetColorTexture(0.12, 0.12, 0.14, 1)
    end
    local decorIds = frame.decorIds
    if decorIds and #decorIds > 0 then
        VendorsTab:SetHoverVendorDecor(frame.npcId, frame.zoneName, decorIds[1])
        addon:FireEvent("RECORD_SELECTED", decorIds[1])
    end
end

local function VendorRowOnLeave(frame)
    if not VendorsTab:IsSelectedVendor(frame) then
        frame.bg:SetColorTexture(unpack(COLORS.ROW_BG))
    end
    local decorIds = frame.decorIds
    if decorIds and #decorIds > 0 then
        VendorsTab:ClearHoverVendorDecor(frame.npcId, decorIds[1])
    end
    VendorsTab:RestoreSelectionOnLeave()
end

local function VendorWaypointBtnOnClick(btn)
    VendorsTab:SetWaypoint(btn.npcId, nil, btn.zoneName)
end

-- Named handlers for decor rows (bound once, read data from row fields)
local function VendorDecorRowOnClick(row, button)
    local decorId = row.decorId
    if button == "RightButton" then
        addon.ContextMenu:ShowForDecor(row, decorId, { npcId = row.npcId, zoneName = row.zoneName })
        return
    end
    if IsShiftKeyDown() then
        VendorsTab:ToggleVendorDecorTracking(row.npcId, decorId, row.zoneName)
        return
    end
    VendorsTab:HandleItemSelection({
        decorId = decorId,
        npcId = row.npcId,
        zoneName = row.zoneName,
        expansionKey = row.expansionKey,
    })
end

local function ShowVendorDecorRowHover(row)
    local decorId = row.decorId
    if not (VendorsTab:IsSelectedVendor(row) and VendorsTab.selectedDecorId == decorId) then
        row.name:SetTextColor(1, 1, 1, 1)
    end

    local L = addon.L
    addon:AnchorTooltipToCursor(row)
    local record = row.record
    local fallback = row.fallback
    if record then
        GameTooltip:SetText(record.name, 1, 1, 1)
        if row.isCollected then
            GameTooltip:AddLine(L["FILTER_COLLECTED"], 0.4, 0.9, 0.4)
        end
    else
        GameTooltip:SetText(addon:ResolveDecorName(decorId, record), 1, 1, 1)
        if fallback and fallback.category then
            GameTooltip:AddLine(addon:GetLocalizedCategory(fallback.category), 0.7, 0.7, 0.7)
        end
    end
    if row.requiredStandingText then
        local color = row.requirementMet and { 0.4, 0.9, 0.4 } or { 0.8, 0.4, 0.2 }
        GameTooltip:AddLine(
            string.format(L["RENOWN_REQUIRED"], row.requiredStandingText),
            color[1], color[2], color[3])
    end
    if row.unmetFactionText then
        GameTooltip:AddLine(row.unmetFactionText, 0.8, 0.4, 0.2)
    end
    if row.incompleteAchievementID then
        local isReward = addon.DecorVendorGateRewards and addon.DecorVendorGateRewards[decorId]
        local line = isReward and L["VENDOR_ROW_GATE_REWARD"] or L["VENDOR_ROW_GATE_REQUIRED"]
        GameTooltip:AddLine(string.format(line, addon:GetAchievementName(row.incompleteAchievementID)),
            0.8, 0.4, 0.2, true)
    end
    GameTooltip:Show()
end

local function VendorDecorRowOnEnter(row)
    VendorsTab:SetHoverVendorDecor(row.npcId, row.zoneName, row.decorId)
    addon:FireEvent("RECORD_SELECTED", row.decorId)
    ShowVendorDecorRowHover(row)
end

local function VendorDecorRowOnLeave(row)
    local decorId = row.decorId
    if not (VendorsTab:IsSelectedVendor(row) and VendorsTab.selectedDecorId == decorId) then
        row.name:SetTextColor(row.textBrightness, row.textBrightness, row.textBrightness, 1)
    end
    VendorsTab:ClearHoverVendorDecor(row.npcId, decorId)
    GameTooltip:Hide()
    VendorsTab:RestoreSelectionOnLeave()
end

function VendorsTab:SetupExpansionButton(frame, elementData)
    local L = addon.L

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
        frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        frame:SetScript("OnClick", VendorExpansionButtonOnClick)
        frame:SetScript("OnEnter", VendorExpansionButtonOnEnter)
        frame:SetScript("OnLeave", VendorExpansionButtonOnLeave)
    end

    frame.expansionKey = elementData.expansionKey
    self:ApplySelectionButtonState(frame, IsExpansionSelected(frame))

    frame.label:SetText(L[elementData.expansionKey] or elementData.expansionKey)
    addon:SetFontSize(frame.label, 13, "")

    local owned, total = addon:GetVendorExpansionCollectionProgress(elementData.expansionKey)
    local pctValue = total > 0 and (owned / total * 100) or 0
    frame.percentLabel:SetText(string.format("%.0f%%", pctValue))
    frame.percentLabel:SetTextColor(addon:GetCompletionProgressColor(pctValue))
    addon:SetFontSize(frame.percentLabel, 11, "")
end

local function SaveExpansion(expansionKey)
    VendorsTab.selectedExpansionKey = expansionKey
    local db = GetVendorsDB()
    if db then db.selectedExpansionKey = expansionKey end
end

-- skipVendorBuild: the caller rebuilds the vendor list itself after further state changes
function VendorsTab:SelectExpansion(expansionKey, skipVendorBuild)
    local prevSelected = self.selectedExpansionKey
    SaveExpansion(expansionKey)
    local db = GetVendorsDB()
    if prevSelected ~= expansionKey then
        if db and db.expandedZones then
            for _, zoneName in ipairs(addon:GetSortedVendorZones(expansionKey)) do
                db.expandedZones[expansionKey .. ":" .. zoneName] = nil
            end
        end
        self.selectedVendorNpcId = nil
        self.selectedVendorZoneName = nil
        self.selectedVendorLocation = nil
        self.selectedDecorId = nil
        self:ClearHoverVendorDecor()
        addon:FireEvent("RECORD_SELECTED", nil)
    end

    self:UpdateHierarchySelection(self.expansionScrollBox, "expansionKey", prevSelected, expansionKey,
        function() return self.selectedExpansionKey end)

    if not skipVendorBuild then
        self:BuildVendorDisplay()
    end
end

--------------------------------------------------------------------------------
-- Vendor Panel (Right Side)
--------------------------------------------------------------------------------

function VendorsTab:CreateVendorPanel(parent)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", self.expansionPanel, "TOPRIGHT", 0, 0)
    panel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    self.vendorPanel = panel

    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.04, 0.04, 0.06, 0.98)

    local scrollContainer = CreateFrame("Frame", nil, panel)
    scrollContainer:SetPoint("TOPLEFT", HIERARCHY_PADDING, -HIERARCHY_PADDING)
    scrollContainer:SetPoint("BOTTOMRIGHT", -HIERARCHY_PADDING - 16, HIERARCHY_PADDING)

    local scrollBox = CreateFrame("Frame", nil, scrollContainer, "WowScrollBoxList")
    scrollBox:SetAllPoints()
    self.vendorScrollBox = scrollBox

    local scrollBar = CreateFrame("EventFrame", nil, panel, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", scrollContainer, "TOPRIGHT", 4, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollContainer, "BOTTOMRIGHT", 4, 0)
    self.vendorScrollBar = scrollBar

    local view = CreateScrollBoxListLinearView()
    view:SetElementExtentCalculator(function(_, elementData)
        if elementData.isZoneHeader then return ZONE_HEADER_HEIGHT end
        local decorCount = elementData.decorIds and #elementData.decorIds or 0
        return VENDOR_ROW_BASE_HEIGHT + (decorCount * DECOR_ROW_HEIGHT)
    end)
    view:SetElementInitializer("Button", function(frame, elementData)
        self:SetupVendorButton(frame, elementData)
    end)

    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)

    self.vendorDataProvider = CreateDataProvider()
    scrollBox:SetDataProvider(self.vendorDataProvider)
end

-- Caps the vendor name (with its class-hall and Timewalking suffixes) so it truncates
-- before the faction icon, waypoint button and progress text instead of running under them
local function FitVendorName(frame)
    local vendorName = frame.vendorName
    vendorName:SetWidth(0)
    local reserved = VENDOR_HEADER_INSET * 2 + VENDOR_HEADER_GAP + frame.vendorProgress:GetStringWidth()
    if frame.waypointBtn:IsShown() then
        reserved = reserved + WAYPOINT_BUTTON_SIZE + VENDOR_HEADER_GAP
    end
    if frame.factionIcon:IsShown() then
        reserved = reserved + FACTION_ICON_SIZE + FACTION_ICON_GAP
    end
    local maxWidth = frame.vendorContainer:GetWidth() - reserved
    if maxWidth > 0 and vendorName:GetStringWidth() > maxWidth then
        vendorName:SetWidth(maxWidth)
    end
end

function VendorsTab:SetupVendorButton(frame, elementData)
    -- One-time frame setup
    if not frame.initialized then
        self:InitializeVendorFrame(frame)
        frame.initialized = true
    end

    -- Reset frame state
    self:ResetVendorFrame(frame)

    if elementData.isZoneHeader then
        self:SetupZoneHeader(frame, elementData)
    else
        self:SetupVendorRow(frame, elementData)
    end
end

function VendorsTab:InitializeVendorFrame(frame)
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    frame.bg = bg

    local border = frame:CreateTexture(nil, "ARTWORK")
    border:SetWidth(CONSTS.SELECTION_BORDER_WIDTH)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetPoint("BOTTOMLEFT", 0, 0)
    border:SetColorTexture(unpack(COLORS.GOLD))
    border:Hide()
    frame.selectionBorder = border

    frame.indicator = addon:CreateExpandChevron(frame)

    local zoneLabel = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
    zoneLabel:SetPoint("LEFT", 28, 0)
    zoneLabel:SetPoint("RIGHT", -80, 0)
    zoneLabel:SetJustifyH("LEFT")
    zoneLabel:SetWordWrap(false)
    frame.zoneLabel = zoneLabel

    local zoneProgress = addon:CreateFontString(frame, "OVERLAY", "GameFontNormal")
    zoneProgress:SetPoint("RIGHT", -8, 0)
    zoneProgress:SetJustifyH("RIGHT")
    frame.zoneProgress = zoneProgress

    local vendorContainer = CreateFrame("Frame", nil, frame)
    vendorContainer:SetPoint("TOPLEFT", 8, 0)
    vendorContainer:SetPoint("TOPRIGHT", -8, 0)
    vendorContainer:SetHeight(VENDOR_ROW_BASE_HEIGHT)
    frame.vendorContainer = vendorContainer

    local vendorName = addon:CreateFontString(vendorContainer, "OVERLAY", "GameFontNormal")
    vendorName:SetPoint("TOPLEFT", VENDOR_HEADER_INSET, -8)
    vendorName:SetJustifyH("LEFT")
    vendorName:SetWordWrap(false)
    frame.vendorName = vendorName

    local factionIcon = vendorContainer:CreateTexture(nil, "OVERLAY")
    factionIcon:SetSize(FACTION_ICON_SIZE, FACTION_ICON_SIZE)
    factionIcon:SetPoint("LEFT", vendorName, "RIGHT", FACTION_ICON_GAP, 0)
    factionIcon:Hide()
    frame.factionIcon = factionIcon

    local vendorProgress = addon:CreateFontString(vendorContainer, "OVERLAY", "GameFontNormal")
    vendorProgress:SetPoint("TOPRIGHT", -VENDOR_HEADER_INSET, -8)
    vendorProgress:SetJustifyH("RIGHT")
    frame.vendorProgress = vendorProgress

    vendorContainer:SetScript("OnSizeChanged", function()
        if frame.npcId then FitVendorName(frame) end
    end)

    local waypointBtn = CreateFrame("Button", nil, vendorContainer)
    waypointBtn:SetSize(WAYPOINT_BUTTON_SIZE, WAYPOINT_BUTTON_SIZE)
    waypointBtn:SetPoint("RIGHT", vendorProgress, "LEFT", -VENDOR_HEADER_GAP, 0)

    local waypointIcon = waypointBtn:CreateTexture(nil, "ARTWORK")
    waypointIcon:SetAllPoints()
    waypointIcon:SetAtlas("Waypoint-MapPin-ChatIcon")
    waypointIcon:SetAlpha(0.7)
    waypointBtn.icon = waypointIcon

    waypointBtn:SetScript("OnEnter", function(btn)
        btn.icon:SetAlpha(1)
        GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
        GameTooltip:SetText(addon.L["VENDOR_SET_WAYPOINT"], 1, 1, 1)
        GameTooltip:Show()
    end)
    waypointBtn:SetScript("OnLeave", function(btn)
        btn.icon:SetAlpha(0.7)
        GameTooltip:Hide()
    end)
    waypointBtn:SetScript("OnClick", VendorWaypointBtnOnClick)
    frame.waypointBtn = waypointBtn

    local decorContainer = CreateFrame("Frame", nil, frame)
    decorContainer:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -VENDOR_ROW_BASE_HEIGHT)
    decorContainer:SetPoint("TOPRIGHT", vendorContainer, "BOTTOMRIGHT", 0, 0)
    frame.decorContainer = decorContainer

    frame.decorRows = {}
    frame:EnableMouse(true)
    frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
end

function VendorsTab:ResetVendorFrame(frame)
    frame.selectionBorder:Hide()
    frame.indicator:Hide()
    frame.zoneLabel:Hide()
    frame.zoneProgress:Hide()
    frame.vendorContainer:Hide()
    frame.decorContainer:Hide()
    frame.waypointBtn:Hide()
    frame.factionIcon:Hide()
    frame.npcId = nil
    frame.decorIds = nil
    frame.zoneName = nil
    frame.expansionKey = nil
    frame.isZoneHeader = nil
    frame.waypointBtn.npcId = nil
    frame.waypointBtn.zoneName = nil
    frame.isForceExpanded = nil

    -- Hide all decor rows
    for _, row in ipairs(frame.decorRows) do
        row:Hide()
        row.searchMatchIndicator:Hide()
        if row.selectionHighlight then
            row.selectionHighlight:Hide()
        end
    end
end

-- Explicit group picks are idempotent. Ordinary row clicks still toggle.
function VendorsTab:HandleItemSelection(params)
    local sameVendor = self:IsSelectedVendor(params)
    local deselect = not params.fromGroup and sameVendor and self.selectedDecorId == params.decorId
    if deselect or not sameVendor then self.selectedVendorLocation = nil end
    if params.expansionKey ~= self.selectedExpansionKey then
        local previous = self.selectedExpansionKey
        SaveExpansion(params.expansionKey)
        self:UpdateHierarchySelection(self.expansionScrollBox, "expansionKey", previous, params.expansionKey,
            function() return self.selectedExpansionKey end)
    end
    self:ClearHoverVendorDecor()
    self:EndSearchPreview()
    if deselect then
        self.selectedVendorNpcId = nil
        self.selectedVendorZoneName = nil
        self.selectedDecorId = nil
    else
        self.selectedVendorNpcId = params.npcId
        self.selectedVendorZoneName = params.zoneName
        self.selectedDecorId = params.decorId
    end
    self:RefreshNestedSelection(self.vendorScrollBox, self.IsSelectedVendor, self.UpdateSourceSelectionVisual)
    addon:FireEvent("RECORD_SELECTED", self.selectedDecorId)
end

function VendorsTab:SetupZoneHeader(frame, elementData)
    local L = addon.L
    frame:SetHeight(ZONE_HEADER_HEIGHT)
    frame.isZoneHeader = true
    frame.zoneName = elementData.zoneName
    frame.expansionKey = elementData.expansionKey

    local isExpanded = self:IsZoneExpanded(elementData.expansionKey, elementData.zoneName)
    local isEffectivelyExpanded = isExpanded or elementData.isForceExpanded
    frame.isForceExpanded = elementData.isForceExpanded

    -- Reset background
    addon:ResetBackgroundTexture(frame.bg)
    frame.bg:SetColorTexture(unpack(COLORS.PANEL_NORMAL_ALT))

    -- Collapse indicator
    addon:SetExpandChevron(frame.indicator, isEffectivelyExpanded)
    frame.indicator:Show()

    -- Zone name (with class hall or housing zone annotation if applicable)
    local localizedZoneName = addon:GetLocalizedZoneName(elementData.zoneName)
    if elementData.searchGroupKey then
        localizedZoneName = self:SearchResultLabel(L[elementData.expansionKey] or elementData.expansionKey, localizedZoneName)
    end
    local classHall = addon:GetClassHallAnnotation(elementData.zoneName)
    local housingZone = addon:GetHousingZoneAnnotation(elementData.zoneName)
    if classHall then
        local colorCode = addon:GetClassColorCode(classHall)
        local localizedClass = addon:GetLocalizedClassName(classHall)
        frame.zoneLabel:SetText(localizedZoneName .. " " .. colorCode .. "(" .. string.format(L["VENDOR_CLASS_HALL_SUFFIX"], localizedClass) .. ")|r")
    elseif housingZone then
        local localizedFaction = addon:GetLocalizedFactionName(housingZone)
        frame.zoneLabel:SetText(localizedZoneName .. " |cff888888(" .. string.format(L["VENDOR_HOUSING_ZONE_SUFFIX"], localizedFaction) .. ")|r")
    else
        frame.zoneLabel:SetText(localizedZoneName)
    end
    frame.zoneLabel:SetTextColor(1, 1, 1, 1)
    addon:SetFontSize(frame.zoneLabel, 14, "")
    frame.zoneLabel:Show()

    -- Progress
    local owned, total = addon:GetVendorZoneCollectionProgress(elementData.expansionKey, elementData.zoneName)
    local percent = total > 0 and math.floor((owned / total) * 100) or 0
    frame.zoneProgress:SetText(string.format("%d/%d (%d%%)", owned, total, percent))
    frame.zoneProgress:SetTextColor(unpack(addon.TabBaseMixin:GetProgressColor(percent, true)))
    frame.zoneProgress:Show()

    frame:SetScript("OnClick", VendorZoneHeaderOnClick)
    frame:SetScript("OnEnter", VendorZoneHeaderOnEnter)
    frame:SetScript("OnLeave", VendorZoneHeaderOnLeave)
end


local function SortDecorIdsByName(decorIds)
    addon:SortByName(decorIds,
        function(decorId) return addon:ResolveDecorName(decorId, addon:ResolveRecord(decorId)) end,
        function(decorId) return decorId end)
end

local function CopyDecorIdList(decorIds)
    local copy = {}
    for i, decorId in ipairs(decorIds or {}) do
        copy[i] = decorId
    end
    return copy
end

local function GetVisibleVendorDecorIds(vendorData)
    local cacheKey = vendorData
    if visibleVendorDecorCache and cacheKey then
        local cached = visibleVendorDecorCache[cacheKey]
        if cached then return cached end
    end

    local visible = {}
    if vendorData and addon:ShouldShowVendorForPlayerProfessionFilter(vendorData.npcId) then
        for _, decorId in ipairs(vendorData.decorIds or {}) do
            if addon:IsVendorDecorResolvable(decorId) and addon:ShouldDisplayDecor(decorId) then
                visible[#visible + 1] = decorId
            end
        end
    end

    if visibleVendorDecorCache and cacheKey then
        visibleVendorDecorCache[cacheKey] = visible
    end
    return visible
end

local function VendorDecorNameMatchesSearch(decorId, searchText)
    if not searchText or searchText == "" then return false end

    local record = addon:GetRecord(decorId)
    local resolvedName = addon:ResolveDecorName(decorId, record)
    if resolvedName and addon:NormalizeSearchText(resolvedName):find(searchText, 1, true) then
        return true
    end

    local fallback = not record and addon.VendorItemFallback and addon.VendorItemFallback[decorId]
    return fallback
        and fallback.name
        and fallback.name ~= resolvedName
        and addon:NormalizeSearchText(fallback.name):find(searchText, 1, true) ~= nil
end

-- The first item with the green arrow, or the player's own pick while it has one
local function FindSearchHit(elements, searchText)
    local first
    for _, vendor in ipairs(elements) do
        for _, decorId in ipairs(vendor.decorIds or {}) do
            local isPick = VendorsTab.selectedDecorId == decorId and VendorsTab:IsSelectedVendor(vendor)
            if (isPick or not first) and VendorDecorNameMatchesSearch(decorId, searchText) then
                local hit = { decorId = decorId, npcId = vendor.npcId, zoneName = vendor.zoneName }
                if isPick then return hit end
                first = hit
            end
        end
    end
    return first
end

function VendorsTab:SelectSearchVendor(expansionKey)
    local vendor = self:JumpToSearchGroup(self.vendorScrollBox, expansionKey)
    if not vendor then return end
    self:HandleItemSelection({
        fromGroup = true,
        expansionKey = expansionKey,
        zoneName = vendor.zoneName,
        npcId = vendor.npcId,
        decorId = self:FirstSearchDecor(vendor.decorIds, VendorDecorNameMatchesSearch),
    })
end

function VendorsTab:SetupVendorRow(frame, elementData)
    local L = addon.L
    local decorIds = elementData.decorIds or {}
    local decorCount = #decorIds
    frame:SetHeight(VENDOR_ROW_BASE_HEIGHT + (decorCount * DECOR_ROW_HEIGHT))
    frame.npcId = elementData.npcId
    frame.decorIds = decorIds
    frame.zoneName = elementData.zoneName
    frame.expansionKey = elementData.expansionKey

    addon:ResetBackgroundTexture(frame.bg)
    frame.bg:SetColorTexture(unpack(COLORS.ROW_BG))

    frame.vendorContainer:Show()
    frame.decorContainer:Show()
    frame.decorContainer:SetHeight(decorCount * DECOR_ROW_HEIGHT)

    local vendorDisplayName = addon:GetLocalizedNPCName(elementData.npcId, elementData.npcName) or L["VENDOR_UNKNOWN"]
    local classHall = addon:GetClassHallAnnotation(elementData.zoneName)
    if classHall then
        local colorCode = addon:GetClassColorCode(classHall)
        local localizedClass = addon:GetLocalizedClassName(classHall)
        vendorDisplayName = vendorDisplayName .. " " .. colorCode .. "(" .. string.format(L["VENDOR_CLASS_ONLY_SUFFIX"], localizedClass) .. ")|r"
    end
    vendorDisplayName = vendorDisplayName .. addon.TimewalkingWeek:GetLabelSuffix(elementData.npcId)
    frame.vendorName:SetText(vendorDisplayName)
    addon:SetFontSize(frame.vendorName, 14, "")
    frame.vendorName:SetTextColor(unpack(COLORS.SOURCE_NAME_GOLD))

    local faction = addon:GetVendorFaction(elementData.npcId, elementData.zoneName)
    if faction then
        frame.factionIcon:Show()
        frame.factionIcon:SetAtlas(addon.CONSTANTS.FACTION_ICON_ATLAS[faction])
    end

    local owned, total = addon:GetVendorCatalogCollectionProgress(elementData)
    frame.vendorProgress:SetText(string.format("%d/%d", owned, total))
    local progressComplete = owned == total and total > 0
    frame.vendorProgress:SetTextColor(unpack(progressComplete and COLORS.PROGRESS_COMPLETE or COLORS.TEXT_TERTIARY))
    addon:SetFontSize(frame.vendorProgress, 11, "")

    if addon:GetNPCLocation(elementData.npcId) then
        frame.waypointBtn.npcId = elementData.npcId
        frame.waypointBtn.zoneName = elementData.zoneName
        frame.waypointBtn:Show()
    end
    FitVendorName(frame)

    self:SetupDecorRows(frame, decorIds, elementData.searchText)

    frame:SetScript("OnClick", VendorRowOnClick)
    frame:SetScript("OnEnter", VendorRowOnEnter)
    frame:SetScript("OnLeave", VendorRowOnLeave)

    -- Check if this vendor is currently selected
    local isVendorSelected = self:IsSelectedVendor(elementData)
    self:UpdateSourceSelectionVisual(frame, isVendorSelected)
end

-- The achievement belongs to the piece, not to this seller's stock, and a missing icon
-- promises nothing about buying.
local function GetIncompleteAchievementID(row)
    if not addon.dataLoaded or row.isCollected ~= false then return nil end
    local lookup = addon.DecorToAchievementLookup
    local achievementID = lookup and lookup[row.decorId]
    if achievementID and addon:IsAchievementCompleted(achievementID) == false then
        return achievementID
    end
    return nil
end

function VendorsTab:SetupDecorRows(frame, decorIds, searchText)
    for i, decorId in ipairs(decorIds) do
        local row = frame.decorRows[i]
        if not row then
            row = CreateFrame("Button", nil, frame.decorContainer)
            row:SetHeight(DECOR_ROW_HEIGHT)

            local icon = row:CreateTexture(nil, "ARTWORK")
            icon:SetSize(DECOR_ICON_SIZE, DECOR_ICON_SIZE)
            icon:SetPoint("LEFT", row, "LEFT", 20 + CONSTS.ITEM_SEARCH_MATCH.GUTTER, 0)
            row.icon = icon

            local checkIcon = row:CreateTexture(nil, "OVERLAY")
            checkIcon:SetSize(14, 14)
            checkIcon:SetPoint("LEFT", row, "LEFT", 4 + CONSTS.ITEM_SEARCH_MATCH.GUTTER, 0)
            checkIcon:SetAtlas("common-icon-checkmark")
            checkIcon:SetVertexColor(0.4, 0.9, 0.4, 1)
            checkIcon:Hide()
            row.checkIcon = checkIcon

            local achievementIcon = row:CreateTexture(nil, "OVERLAY")
            achievementIcon:SetAllPoints(checkIcon)
            achievementIcon:SetTexture("Interface\\Icons\\Achievement_General")
            achievementIcon:Hide()
            row.achievementIcon = achievementIcon
            self:CreateItemSearchMatchIndicator(row)

            local name = addon:CreateFontString(row, "OVERLAY", "GameFontNormal")
            name:SetPoint("LEFT", icon, "RIGHT", 6, 0)
            name:SetPoint("RIGHT", -60, 0)
            name:SetJustifyH("LEFT")
            name:SetWordWrap(false)
            row.name = name

            -- Selection highlight (subtle left border)
            local selHighlight = row:CreateTexture(nil, "BACKGROUND")
            selHighlight:SetWidth(2)
            selHighlight:SetPoint("TOPLEFT", 0, 0)
            selHighlight:SetPoint("BOTTOMLEFT", 0, 0)
            selHighlight:SetColorTexture(unpack(COLORS.GOLD))
            selHighlight:Hide()
            row.selectionHighlight = selHighlight

            row:EnableMouse(true)
            row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            row:SetScript("OnClick", VendorDecorRowOnClick)
            row:SetScript("OnEnter", VendorDecorRowOnEnter)
            row:SetScript("OnLeave", VendorDecorRowOnLeave)
            frame.decorRows[i] = row
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame.decorContainer, "TOPLEFT", 0, -((i - 1) * DECOR_ROW_HEIGHT))
        row:SetPoint("RIGHT", frame.decorContainer, "RIGHT", 0, 0)
        row:Show()

        local record = addon:ResolveRecord(decorId)
        local fallback = not record and addon.VendorItemFallback and addon.VendorItemFallback[decorId]

        -- Store per-row data for named handlers
        row.decorId = decorId
        row.record = record
        row.fallback = fallback
        row.isCollected = record and record.isCollected
        row.npcId = frame.npcId
        row.zoneName = frame.zoneName
        row.expansionKey = frame.expansionKey
        row.requiredStandingText = nil
        row.requirementMet = nil

        if record then
            if record.iconType == "atlas" then
                row.icon:SetAtlas(record.icon)
            else
                row.icon:SetTexture(record.icon)
            end
        else
            local fallbackIcon, fallbackIconType = addon:ResolveDecorIcon(decorId)
            addon:SetIcon(row.icon, fallbackIcon, fallbackIconType)
        end

        row.checkIcon:SetShown(row.isCollected)
        row.incompleteAchievementID = GetIncompleteAchievementID(row)
        row.achievementIcon:SetShown(row.incompleteAchievementID ~= nil)

        local textBrightness = row.isCollected and 0.4 or 0.7
        row.textBrightness = textBrightness
        -- Highlight the raw name before the requirement suffix is appended.
        local displayName = addon:HighlightSearchMatch(addon:ResolveDecorName(decorId, record), searchText)
        local renownSource = addon:GetVendorDecorRenownSource(frame.npcId, decorId)
        row.unmetFactionText = renownSource and not row.isCollected
            and addon:GetUnmetFactionSideText(renownSource.factionSide) or nil
        if renownSource and renownSource.requiredStanding then
            local faction = renownSource.faction
            row.requiredStandingText = addon:LocalizeRequiredStanding(
                renownSource.requiredStanding, faction.kind, faction.factionID)
            row.requirementMet = row.isCollected or addon:HasMetItemStandingRequirement(
                faction.factionID,
                renownSource.requiredStanding,
                renownSource.requiredRankLevel,
                renownSource.factionSide)
            local color = row.requirementMet and "|cFF66AA66" or "|cFFCC6630"
            displayName = displayName .. "  " .. color .. row.requiredStandingText .. "|r"
        end
        row.searchMatchIndicator:SetShown(not not VendorDecorNameMatchesSearch(decorId, searchText))
        -- Keep rows compact: selecting an item shows source/cost details in PreviewFrame.
        row.name:SetText(displayName)
        addon:SetFontSize(row.name, 13, "")

        -- Check if this item is currently selected (composite key: vendor + decor)
        local isItemSelected = self:IsSelectedVendor(frame) and self.selectedDecorId == decorId
        self:UpdateDecorSelectionVisual(row, isItemSelected, textBrightness)

        -- An open tooltip follows its row
        if GameTooltip:IsOwned(row) then ShowVendorDecorRowHover(row) end
    end
end

--------------------------------------------------------------------------------
-- Waypoint Functionality
--------------------------------------------------------------------------------

local function GetWaypointXY(point)
    if not point or not point.position then return nil, nil end
    local pos = point.position
    if pos.x and pos.y then
        return pos.x, pos.y
    end
    if pos.GetXY then
        return pos:GetXY()
    end
    return nil, nil
end

-- zoneName is the row's zone, so a vendor listed in two cities names the one tracked.
local function GetVendorTrackingChatDetails(npcId, zoneName)
    local L = addon.L

    local vendorEntry = addon.vendorIndex and addon.vendorIndex[npcId]
    local vendorName = vendorEntry and addon:GetLocalizedNPCName(npcId, vendorEntry.npcName)
    if not vendorName or vendorName == "" then
        vendorName = L["VENDOR_FALLBACK_NAME"]
    end

    local zoneCache = addon.vendorZoneCache and addon.vendorZoneCache[npcId]
    zoneName = zoneName or (zoneCache and zoneCache.zoneName)
    zoneName = GetVendorZoneLabel(npcId, zoneName)
    if not zoneName or zoneName == "" then
        zoneName = L["VENDORS_UNKNOWN_ZONE"]
    end

    return vendorName, zoneName
end

local function PrintVendorTrackingMessage(messageKey, npcId, rowZoneName)
    local L = addon.L
    local vendorName, zoneName = GetVendorTrackingChatDetails(npcId, rowZoneName)
    local vendorText = string.format("|cff80ff80%s|r", vendorName)
    local zoneText = string.format("|cff80c0ff%s|r", zoneName)
    local message = string.format(L[messageKey], vendorText, zoneText)
    if messageKey == "VENDORS_TRACKING_STARTED" then
        local hyperlink = addon.Waypoints:GetHyperlink()
        if hyperlink then
            message = message .. " " .. hyperlink
        end
    end
    addon:Print(message)
end

-- The place the player opened this seller from on the world map, or nil. A seller can stand in
-- several zones and be listed under one, so the row alone cannot tell.
function VendorsTab:GetClickedLocation(npcId, zoneName)
    if npcId ~= self.selectedVendorNpcId or zoneName ~= self.selectedVendorZoneName then return nil end
    return self.selectedVendorLocation
end

function VendorsTab:GetVendorTrackPoint(npcId, preferredZoneName, location)
    -- For multi-location vendors, take the given or clicked location, else the one matching the row's zone
    local locData = location or self:GetClickedLocation(npcId, preferredZoneName)
        or addon:GetNPCLocationForZone(npcId, preferredZoneName)

    if not locData or not addon.IsValidMapId(locData.uiMapId) or not addon.HasValidCoordinates(locData) then
        return nil, nil, "VENDOR_NO_LOCATION"
    end

    local tomtomActive = addon.Waypoints and addon.Waypoints:IsTomTomActive()
    if not tomtomActive and not C_Map.CanSetUserWaypointOnMap(locData.uiMapId) then
        return nil, nil, "VENDOR_MAP_RESTRICTED"
    end

    local normX, normY = locData.x / 100, locData.y / 100
    if normX < 0 or normX > 1 or normY < 0 or normY > 1 then
        return nil, nil, "VENDOR_NO_LOCATION"
    end

    local point = UiMapPoint.CreateFromCoordinates(locData.uiMapId, normX, normY)
    return point, locData, nil
end

function VendorsTab:CanVendorTrackDecor(npcId, preferredZoneName)
    local point = self:GetVendorTrackPoint(npcId, preferredZoneName)
    return point ~= nil
end

-- location: a map ID with coordinates in percent, as the seller data lists them
function VendorsTab:IsWaypointAt(location)
    if not location or not addon.HasValidCoordinates(location) then return false end

    local mapID, x, y
    if addon.Waypoints and addon.Waypoints:IsTomTomActive() then
        local active = addon.Waypoints:GetActive()
        if active then mapID, x, y = active.mapID, active.x, active.y end
    elseif C_Map.HasUserWaypoint() then
        local point = C_Map.GetUserWaypoint()
        if point then
            mapID = point.uiMapID
            x, y = GetWaypointXY(point)
        end
    end
    if not x or not y or mapID ~= location.uiMapId then return false end

    return math.abs(x - location.x / 100) <= WAYPOINT_MATCH_EPSILON
        and math.abs(y - location.y / 100) <= WAYPOINT_MATCH_EPSILON
end

-- True when the waypoint is at the very place tracking this row would mark
function VendorsTab:IsVendorDecorTracked(npcId, decorId, zoneName)
    if not npcId or not decorId then return false end
    if self.activeTrackedNpcId ~= npcId or self.activeTrackedDecorId ~= decorId then return false end

    local _, location = self:GetVendorTrackPoint(npcId, zoneName)
    return self:IsWaypointAt(location)
end

function VendorsTab:HasActiveVendorTracking()
    return self.activeTrackedNpcId ~= nil and self.activeTrackedDecorId ~= nil
end

function VendorsTab:OnWaypointChanged(action, owner)
    if owner == WAYPOINT_OWNER_VENDOR_TRACKING then return end
    if self:HasActiveVendorTracking() then
        self:ClearVendorTrackedState()
    end
end

function VendorsTab:EnsureWaypointListenerState()
    local shouldListen = self:HasActiveVendorTracking()

    if shouldListen and not self.waypointListenerRegistered then
        addon:RegisterWoWEvent("USER_WAYPOINT_UPDATED", self.onUserWaypointUpdated)
        self.waypointListenerRegistered = true
    elseif not shouldListen and self.waypointListenerRegistered then
        addon:UnregisterWoWEvent("USER_WAYPOINT_UPDATED", self.onUserWaypointUpdated)
        self.waypointListenerRegistered = false
    end
end

function VendorsTab:ClearVendorTrackedState()
    if not self:HasActiveVendorTracking() then
        self:EnsureWaypointListenerState()
        return
    end

    local oldNpcId = self.activeTrackedNpcId
    local oldDecorId = self.activeTrackedDecorId
    self.activeTrackedNpcId = nil
    self.activeTrackedDecorId = nil
    self.activeTrackedLocation = nil
    addon:FireEvent("VENDOR_TRACKING_CHANGED", oldNpcId, oldDecorId, false)
    self:EnsureWaypointListenerState()
end

function VendorsTab:ReconcileVendorTrackingWithWaypoint()
    if not self:HasActiveVendorTracking() then
        self:EnsureWaypointListenerState()
        return
    end

    if not self:IsWaypointAt(self.activeTrackedLocation) then
        self:ClearVendorTrackedState()
    end
end

function VendorsTab:ToggleVendorDecorTracking(npcId, decorId, zoneName)
    local L = addon.L
    if not npcId or not decorId then return end

    self:ReconcileVendorTrackingWithWaypoint()

    if self:IsVendorDecorTracked(npcId, decorId, zoneName) then
        addon.Waypoints:Clear({ owner = WAYPOINT_OWNER_VENDOR_TRACKING })
        self:ClearVendorTrackedState()
        PrintVendorTrackingMessage("VENDORS_TRACKING_STOPPED", npcId, zoneName)
        return
    end

    local point, locData, errorKey = self:GetVendorTrackPoint(npcId, zoneName)
    if not point then
        addon:Print(L[errorKey] or L["VENDOR_MAP_RESTRICTED"])
        return
    end

    local vendorEntry = addon.vendorIndex and addon.vendorIndex[npcId]
    local vendorName = vendorEntry and addon:GetLocalizedNPCName(npcId, vendorEntry.npcName) or L["VENDOR_FALLBACK_NAME"]
    if not addon.Waypoints:Set(locData.uiMapId, locData.x / 100, locData.y / 100, vendorName, {
        owner = WAYPOINT_OWNER_VENDOR_TRACKING,
    }) then
        self:ReconcileVendorTrackingWithWaypoint()
        return
    end

    self.activeTrackedNpcId = npcId
    self.activeTrackedDecorId = decorId
    self.activeTrackedLocation = locData
    addon:FireEvent("VENDOR_TRACKING_CHANGED", npcId, decorId, true)
    self:EnsureWaypointListenerState()
    PrintVendorTrackingMessage("VENDORS_TRACKING_STARTED", npcId, zoneName)
end

-- keepMapClosed: the caller is on the world map already, so don't move it to the vendor
-- location: the exact place to mark, for a caller that already knows where this seller stands
function VendorsTab:SetWaypoint(npcId, npcName, zoneName, keepMapClosed, location)
    local L = addon.L
    npcName = addon:GetLocalizedNPCName(npcId, npcName)
    local point, locData, errorKey = self:GetVendorTrackPoint(npcId, zoneName, location)
    if not point then
        addon:Print(L[errorKey] or L["VENDOR_MAP_RESTRICTED"])
        return
    end

    if not addon.Waypoints:Set(locData.uiMapId, locData.x / 100, locData.y / 100, npcName or L["VENDOR_FALLBACK_NAME"]) then
        return
    end

    addon:Print(string.format(L["VENDOR_WAYPOINT_SET"], npcName or L["VENDOR_FALLBACK_NAME"]))

    if not keepMapClosed and not InCombatLockdown() then
        if OpenWorldMap then OpenWorldMap(locData.uiMapId) end
    end
end

--------------------------------------------------------------------------------
-- Zone Expand/Collapse
--------------------------------------------------------------------------------

function VendorsTab:IsZoneExpanded(expansionKey, zoneName)
    local db = GetVendorsDB()
    if not db or not db.expandedZones then return false end
    local key = expansionKey .. ":" .. zoneName
    return db.expandedZones[key] == true
end

function VendorsTab:RebuildKeepingScroll(withExpansions)
    local scrollBox = self.vendorScrollBox
    local scrollOffset = scrollBox and scrollBox:GetDerivedScrollOffset() or 0
    if withExpansions then
        self:RefreshDisplay()
    else
        self:BuildVendorDisplay()
    end
    if scrollOffset > 0 then
        scrollBox:ScrollToOffset(scrollOffset, ScrollBoxConstants.NoScrollInterpolation)
    end
end

function VendorsTab:ExpandAllZones(expansionKey)
    if not expansionKey then return end
    local db = GetVendorsDB()
    if not db or not db.expandedZones then return end
    for _, zoneName in ipairs(addon:GetSortedVendorZones(expansionKey)) do
        db.expandedZones[expansionKey .. ":" .. zoneName] = true
    end
    self:RebuildKeepingScroll()
end

function VendorsTab:ToggleZone(expansionKey, zoneName)
    local db = GetVendorsDB()
    if db and db.expandedZones then
        local key = expansionKey .. ":" .. zoneName
        db.expandedZones[key] = not db.expandedZones[key]
    end
    self:RebuildKeepingScroll()
end

-- Returns zoneName, expansionKey for a vendor NavigateToVendor can open, or nil.
-- A seller listed under several zones opens the one whose location is in mapID's zone.
local function GetVendorNavigationTarget(npcId, mapID)
    local zoneCache = npcId and addon.vendorZoneCache and addon.vendorZoneCache[npcId]
    if not zoneCache or not zoneCache.zoneName or not zoneCache.expansionKey then return nil end

    local rootMapID = mapID and addon:GetZoneRootMapID(mapID)
    if rootMapID then
        for _, expansionKey in ipairs(addon:GetSortedVendorExpansions()) do
            for _, zoneName in ipairs(addon:GetSortedVendorZones(expansionKey)) do
                for _, vendorData in ipairs(addon:GetVendorsForZone(expansionKey, zoneName)) do
                    local location = vendorData.npcId == npcId and addon:GetNPCLocationForZone(npcId, zoneName)
                    if location and addon:GetZoneRootMapID(location.uiMapId) == rootMapID then
                        return zoneName, expansionKey
                    end
                end
            end
        end
    end
    return zoneCache.zoneName, zoneCache.expansionKey
end

function VendorsTab:ResetFiltersForNavigation(filter)
    if self.searchBox then
        self.searchBox:SetText("")
    end
    self:ClearCurrentZoneFilter()
    self:ClearCurrencyFilter(true)
    self:SetTimewalkingFilter(nil, true)
    self:SetCompletionFilter(filter or "all", true)
end

function VendorsTab:NavigateToVendor(npcId, location)
    local zoneName, expansionKey = GetVendorNavigationTarget(npcId, location and location.uiMapId)
    if not zoneName then return end

    self:ResetFiltersForNavigation()

    -- Rebuild the expansion list for the cleared filters, then select the expansion.
    -- The vendor list is built once below, after the target zone is expanded.
    -- One cache pass covers both builds: no cache key depends on zone expansion or selection.
    local firstDecorId
    WithRebuildCaches(function()
        self:BuildExpansionDisplay()
        self:SelectExpansion(expansionKey, true)

        -- Expand the target zone (after SelectExpansion, which collapses a newly selected expansion's zones)
        local db = GetVendorsDB()
        if db and db.expandedZones then
            local key = expansionKey .. ":" .. zoneName
            db.expandedZones[key] = true
        end

        -- Select the vendor's first decor item before the build so rows initialize with the new highlight
        local vendorData = addon.vendorIndex and addon.vendorIndex[npcId]
        local visibleDecorIds = vendorData and GetVisibleVendorDecorIds(vendorData)
        firstDecorId = visibleDecorIds and visibleDecorIds[1]
        if firstDecorId then
            self.selectedVendorNpcId = npcId
            self.selectedVendorZoneName = zoneName
            self.selectedVendorLocation = location
            self.selectedDecorId = firstDecorId
            self:ClearHoverVendorDecor()
        end
        self:BuildVendorDisplay()
    end)
    if firstDecorId and self.selectedDecorId == firstDecorId then
        addon:FireEvent("RECORD_SELECTED", firstDecorId)
    end

    -- Next frame: scroll to the vendor row (arguments: predicate, alignment, offset, noInterpolation).
    -- Not ScrollToNearestByPredicate: Blizzard's wrapper passes noInterpolation into the offset slot.
    C_Timer.After(0, function()
        if not self.vendorScrollBox then return end
        self.vendorScrollBox:ScrollToElementDataByPredicate(function(elementData)
            return elementData.npcId == npcId and elementData.zoneName == zoneName
        end, ScrollBoxConstants.AlignNearest, nil, ScrollBoxConstants.NoScrollInterpolation)
    end)
end

-- Open the main window on the Vendors tab at one vendor (world-map right-click).
-- location is the place that was clicked; the vendor's waypoint goes there while it stays selected.
-- While the flag is set, Show() and the ownership refresh skip their rebuild with the
-- saved filters, since NavigateToVendor rebuilds with cleared filters straight after.
-- The flag also covers MainFrame:Show(), which shows the restored tab on first open.
-- Event dispatch is synchronous, so clearing the flag right after SelectTab cannot leak it;
-- xpcall reports an error with its original stack and still clears the flag.
function VendorsTab:OpenToVendor(npcId, location)
    self.navigatingToVendor = GetVendorNavigationTarget(npcId) ~= nil
    local shown
    local ok = xpcall(function()
        shown = addon.MainFrame:Show("VENDORS")
    end, CallErrorHandler)
    self.navigatingToVendor = nil
    if ok and shown then
        self:NavigateToVendor(npcId, location)
    end
end

-- Open the Vendors tab on the sellers of one Timewalking week, every other filter cleared.
-- navigatingToVendor holds back the rebuild with the saved filters, which could replace the
-- saved expansion and collapse its zones before the filters are cleared.
function VendorsTab:OpenTimewalkingWeek(expansion)
    self.navigatingToVendor = true
    xpcall(function() addon.Tabs:SelectTab("VENDORS") end, CallErrorHandler)
    self.navigatingToVendor = nil
    if not self.frame then return end
    self:ResetFiltersForNavigation()
    self:SetTimewalkingFilter(expansion)
end

function VendorsTab:NavigateFromProgress(expansionKey, filter)
    self:ResetFiltersForNavigation(filter)
    self:BuildExpansionDisplay()
    if not expansionKey then
        local expansions = addon:GetSortedVendorExpansions()
        expansionKey = expansions[1]
    end
    if expansionKey then self:SelectExpansion(expansionKey) end
end

--------------------------------------------------------------------------------
-- Current Zone Filter
--------------------------------------------------------------------------------

function VendorsTab:UpdatePlayerZone()
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then
        self.playerZoneRootMapID = nil
        return
    end
    self.playerZoneRootMapID = addon:GetZoneRootMapID(mapID)
end

local function VendorZoneMatchesPlayerZone(zoneName)
    local playerRoot = VendorsTab.playerZoneRootMapID
    if not playerRoot then return false end

    local vendorMapID = addon.vendorZoneToMapId and addon.vendorZoneToMapId[zoneName]
    if not vendorMapID then return false end

    local vendorRoot = addon:GetZoneRootMapID(vendorMapID)
    if not vendorRoot then return false end

    -- Direct match
    if vendorRoot == playerRoot then return true end

    -- Player is in a city that belongs to the vendor's zone
    local cityChildren = addon:GetCityChildMapIDs(vendorRoot)
    if cityChildren then
        for _, cityMapID in ipairs(cityChildren) do
            if cityMapID == playerRoot then return true end
        end
    end

    -- Player is in a zone that has the vendor's city as a child
    local playerCityChildren = addon:GetCityChildMapIDs(playerRoot)
    if playerCityChildren then
        for _, cityMapID in ipairs(playerCityChildren) do
            if cityMapID == vendorRoot then return true end
        end
    end

    return false
end

--------------------------------------------------------------------------------
-- Search/Filter Logic (with per-refresh memoization)
--------------------------------------------------------------------------------

local function CurrencyKeyMatchesSearch(currencyKey, searchText)
    -- Item-token keys match on the resolved item name only, never the raw key or placeholder
    local itemID, itemName = addon:ResolveItemCostKey(currencyKey)
    if itemID then
        return itemName ~= nil and addon:NormalizeSearchText(itemName):find(searchText, 1, true) ~= nil
    end

    if currencyKey == VENDOR_CURRENCY_GOLD_KEY then
        return addon:LabelMatchesSearch("CURRENCY_GOLD", searchText)
    end

    if addon:NormalizeSearchText(currencyKey):find(searchText, 1, true) then
        return true
    end

    local localizedCurrency = VendorsTab:GetCurrencyLabel(currencyKey)
    return localizedCurrency
        and localizedCurrency ~= currencyKey
        and addon:NormalizeSearchText(localizedCurrency):find(searchText, 1, true) ~= nil
end

local function VendorCurrencyMatchesSearch(vendorData, decorIds, searchText)
    for _, decorId in ipairs(decorIds or {}) do
        if addon:VendorDecorHasCurrencyMatching(
            vendorData, decorId, CurrencyKeyMatchesSearch, searchText) then
            return true
        end
    end
    return false
end

local function VendorMatchesSearch(vendorData, decorIds, searchText, zoneName, expansionKey)
    if searchText == "" then return true end

    local cacheKey = vendorData.npcId .. ":" .. zoneName .. ":" .. expansionKey
    if searchCache and searchCache[cacheKey] ~= nil then return searchCache[cacheKey] end

    local localizedZoneName = addon:GetLocalizedZoneName(zoneName)
    local localizedNpcName = addon:GetLocalizedNPCName(vendorData.npcId, vendorData.npcName)
    local result = false

    if vendorData.npcName and addon:NormalizeSearchText(vendorData.npcName):find(searchText, 1, true) then
        result = true
    elseif localizedNpcName and localizedNpcName ~= vendorData.npcName and addon:NormalizeSearchText(localizedNpcName):find(searchText, 1, true) then
        result = true
    elseif addon:NormalizeSearchText(zoneName):find(searchText, 1, true) then
        result = true
    elseif localizedZoneName ~= zoneName and addon:NormalizeSearchText(localizedZoneName):find(searchText, 1, true) then
        result = true
    elseif addon:LabelMatchesSearch(expansionKey, searchText) then
        result = true
    elseif addon:RenownVendorMatchesSearch(vendorData.npcId, searchText) then
        result = true
    elseif VendorCurrencyMatchesSearch(vendorData, decorIds, searchText) then
        result = true
    end

    if not result then
        for _, decorId in ipairs(decorIds or {}) do
            if VendorDecorNameMatchesSearch(decorId, searchText) then
                result = true
                break
            end
        end
    end

    -- "promo" / "promotional" keyword surfaces vendors that carry rotating
    -- promo stock (Diablo/Fanta/Pinterest collabs, holiday items). Parallels
    -- the Decor-tab word-index injection at Core/Index.lua BuildWordIndex.
    if not result and (searchText == "promo" or searchText == "promotional") then
        local promoStock = addon.VendorPromotionalDecorIds
            and addon.VendorPromotionalDecorIds[vendorData.npcId]
        if promoStock and next(promoStock) then
            for decorId in pairs(promoStock) do
                if addon:ShouldDisplayDecor(decorId) then
                    result = true
                    break
                end
            end
        end
    end

    if searchCache then searchCache[cacheKey] = result end
    return result
end

local function VendorPassesCompletionFilter(vendorData, decorIds, filter, zoneName, expansionKey)
    if filter == "all" then return true end

    local cacheKey = vendorData.npcId .. ":" .. zoneName .. ":" .. expansionKey
    if filterCache and filterCache[cacheKey] ~= nil then return filterCache[cacheKey] end

    local owned, total = addon:GetVendorCatalogCollectionProgressForDecorIds(vendorData, decorIds)

    local isComplete = total > 0 and owned == total
    local result = (filter == "complete") == isComplete

    if filterCache then filterCache[cacheKey] = result end
    return result
end

local function GetCurrencyFilteredDecorIds(vendorData)
    local visibleDecorIds = GetVisibleVendorDecorIds(vendorData)
    local filters = VendorsTab:GetCurrencyFilter()
    if not filters or not VendorsTab:HasActiveCurrencyFilter(true) then
        return visibleDecorIds
    end

    local filteredDecorIds = {}
    for _, decorId in ipairs(visibleDecorIds) do
        if addon:VendorDecorMatchesCurrencyKeys(vendorData, decorId, filters) then
            filteredDecorIds[#filteredDecorIds + 1] = decorId
        end
    end
    return filteredDecorIds
end

-- Returns the vendor's filtered decor ID list, or nil when the vendor is hidden by the active filters.
local function GetVisibleVendorDecorIdsForRow(vendorData, filter, searchText, zoneName, expansionKey)
    -- Vendors in the same city can belong to different Timewalking weeks.
    local week = VendorsTab.timewalkingFilter
    if week then
        local eventExpansion = addon.TimewalkingWeek:GetVendorExpansion(vendorData.npcId)
        if not eventExpansion or (week ~= "all" and eventExpansion ~= week) then return nil end
    end
    local filteredDecorIds = GetCurrencyFilteredDecorIds(vendorData)
    if #filteredDecorIds > 0
        and VendorPassesCompletionFilter(vendorData, filteredDecorIds, filter, zoneName, expansionKey)
        and VendorMatchesSearch(vendorData, filteredDecorIds, searchText, zoneName, expansionKey) then
        return filteredDecorIds
    end
    return nil
end

--------------------------------------------------------------------------------
-- Display Building
--------------------------------------------------------------------------------

local function FindExpansionInList(elements, key)
    for _, elem in ipairs(elements) do
        if elem.expansionKey == key then return true end
    end
    return false
end

-- Map WoW expansion level (from GetMaximumExpansionLevel) to addon expansion key
local EXPANSION_LEVEL_TO_KEY = {
    [0]  = "EXPANSION_CLASSIC",
    [1]  = "EXPANSION_TBC",
    [2]  = "EXPANSION_WRATH",
    [3]  = "EXPANSION_CATA",
    [4]  = "EXPANSION_MOP",
    [5]  = "EXPANSION_WOD",
    [6]  = "EXPANSION_LEGION",
    [7]  = "EXPANSION_BFA",
    [8]  = "EXPANSION_SL",
    [9]  = "EXPANSION_DF",
    [10] = "EXPANSION_TWW",
    [11] = "EXPANSION_MIDNIGHT",
}

function VendorsTab:BuildExpansionDisplay()
    if not self.expansionScrollBox or not self.expansionDataProvider then return end
    addon:EnsurePlayerProfessionSkillLines()

    local elements = {}
    local filter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()

    local zoneFilterActive = self.currentZoneOnly

    for _, expansionKey in ipairs(addon:GetSortedVendorExpansions()) do
        local hasVisibleContent = false
        for _, zoneName in ipairs(addon:GetSortedVendorZones(expansionKey)) do
            if not zoneFilterActive or VendorZoneMatchesPlayerZone(zoneName) then
                for _, vendorData in ipairs(addon:GetVendorsForZone(expansionKey, zoneName)) do
                    if GetVisibleVendorDecorIdsForRow(vendorData, filter, searchText, zoneName, expansionKey) then
                        hasVisibleContent = true
                        break
                    end
                end
            end
            if hasVisibleContent then break end
        end
        if hasVisibleContent then
            table.insert(elements, { expansionKey = expansionKey })
        end
    end

    self:SetSearchGroups(searchText, elements, "expansionKey", self.timewalkingFilter ~= nil)
    self.expansionDataProvider:Flush()
    if #elements > 0 then
        self.expansionDataProvider:InsertTable(elements)
    end

    -- Preserve the browse selection while searching or when filters hide every expansion.
    if self.searchGroups or #elements == 0 then return false end
    if not self.selectedExpansionKey then
        local defaultKey = EXPANSION_LEVEL_TO_KEY[GetMaximumExpansionLevel()] or "EXPANSION_TWW"
        self:SelectExpansion(FindExpansionInList(elements, defaultKey) and defaultKey or elements[1].expansionKey)
        return true
    elseif not FindExpansionInList(elements, self.selectedExpansionKey) then
        self:SelectExpansion(elements[1].expansionKey)
        return true
    end
    return false
end

local function SortVendorsByName(rows)
    addon:SortByName(rows,
        function(row) return row.displayName end,
        function(row) return row.vendor.npcId end)
end

function VendorsTab:BuildVendorDisplay()
    if not self.vendorScrollBox or not self.vendorDataProvider then return end
    addon:RequestVendorNames()
    addon:EnsurePlayerProfessionSkillLines()

    local elements = {}
    local filter = self:GetCompletionFilter()
    local searchText = self:GetActiveSearchText()
    local zoneFilterActive = self.currentZoneOnly
    local isForceExpanded = zoneFilterActive or self.searchGroups ~= nil or self:HasActiveCurrencyFilter(true)
    local expansionKeys = self.searchGroups or { self.selectedExpansionKey }

    for _, expansionKey in ipairs(expansionKeys) do
        local searchGroupKey = self.searchGroups and expansionKey
        for _, zoneName in ipairs(addon:GetSortedVendorZones(expansionKey)) do
            if not zoneFilterActive or VendorZoneMatchesPlayerZone(zoneName) then
                local zoneVendors = {}
                for _, vendorData in ipairs(addon:GetVendorsForZone(expansionKey, zoneName)) do
                    local filteredDecorIds = GetVisibleVendorDecorIdsForRow(vendorData, filter, searchText, zoneName, expansionKey)
                    if filteredDecorIds then
                        zoneVendors[#zoneVendors + 1] = {
                            vendor = vendorData, decorIds = filteredDecorIds,
                            displayName = addon:GetLocalizedNPCName(vendorData.npcId, vendorData.npcName),
                        }
                    end
                end

                if #zoneVendors > 0 then
                    table.insert(elements, {
                        isZoneHeader = true, expansionKey = expansionKey, zoneName = zoneName,
                        isForceExpanded = isForceExpanded, searchGroupKey = searchGroupKey,
                    })
                    if isForceExpanded or self:IsZoneExpanded(expansionKey, zoneName) then
                        SortVendorsByName(zoneVendors)
                        for _, row in ipairs(zoneVendors) do
                            local vendor = row.vendor
                            local filteredDecorIds = CopyDecorIdList(row.decorIds)
                            SortDecorIdsByName(filteredDecorIds)
                            table.insert(elements, {
                                npcId = vendor.npcId,
                                npcName = vendor.npcName,
                                displayName = row.displayName,
                                decorIds = filteredDecorIds,
                                zoneName = zoneName,
                                expansionKey = expansionKey,
                                searchGroupKey = searchGroupKey,
                                searchText = searchText,
                            })
                        end
                    end
                end
            end
        end
    end

    self.vendorDataProvider:Flush()
    if #elements > 0 then
        self.vendorDataProvider:InsertTable(elements)
    end
    self:UpdateEmptyStates()
    self:RefreshSearchPreview(elements, searchText, FindSearchHit)
end

--------------------------------------------------------------------------------
-- Empty States
--------------------------------------------------------------------------------

function VendorsTab:CreateEmptyStates()
    self.emptyState = addon:CreateEmptyStateFrame(
        self.expansionPanel,
        "VENDORS_EMPTY_NO_SOURCES",
        "VENDORS_EMPTY_NO_SOURCES_DESC",
        EXPANSION_PANEL_WIDTH - 16
    )
    self.noExpansionState = addon:CreateEmptyStateFrame(self.vendorPanel, "VENDORS_SELECT_EXPANSION")
    self.noResultsState = addon:CreateEmptyStateFrame(self.vendorPanel, "VENDORS_EMPTY_NO_RESULTS")
end

function VendorsTab:UpdateEmptyStates()
    local hasVendors = addon:GetVendorCount() > 0
    local hasSelection = self.selectedExpansionKey ~= nil
    local hasResults = self.vendorDataProvider and self.vendorDataProvider:GetSize() > 0
    local searchText = self:GetActiveSearchText()
    local grouped = searchText ~= "" or self.timewalkingFilter ~= nil
    local hasActiveFilter = grouped
        or (self:GetCompletionFilter() ~= "all")
        or self.currentZoneOnly
        or self:HasActiveCurrencyFilter()

    if not hasResults then
        self:ClearHoverVendorDecor()
        self:SuppressPreviewWhileEmpty(self.selectedDecorId ~= nil)
    end

    if self.emptyState then self.emptyState:SetShown(not hasVendors) end
    if self.noExpansionState then self.noExpansionState:SetShown(hasVendors and not hasSelection and not hasActiveFilter) end
    if self.noResultsState then self.noResultsState:SetShown(hasVendors and not hasResults and (hasSelection or hasActiveFilter)) end
    if self.expansionScrollBox then self.expansionScrollBox:SetShown(hasVendors) end
    local showResults = hasVendors and hasResults and (hasSelection or grouped)
    if self.vendorScrollBox then self.vendorScrollBox:SetShown(showResults) end
    if self.vendorScrollBar then self.vendorScrollBar:SetShown(showResults) end
end

--------------------------------------------------------------------------------
-- Event Handlers
--------------------------------------------------------------------------------

VendorsTab:RegisterTabVisibility("VENDORS")

addon:RegisterInternalEvent("DATA_LOADED", function()
    if VendorsTab:IsShown() then
        VendorsTab:RedrawSelected()
        VendorsTab:UpdateEmptyStates()
    end
end)

VendorsTab:RegisterOwnershipRefresh(function()
    if not VendorsTab.navigatingToVendor then
        VendorsTab:RefreshDisplay()
    end
end)

addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, function()
    VendorsTab:RedrawSelected()
end)

addon:RegisterInternalEvent(addon.Events.WAYPOINT_CHANGED, function(action, owner)
    VendorsTab:OnWaypointChanged(action, owner)
end)

addon:RegisterInternalEvent(addon.Events.PLAYER_PROFESSIONS_CHANGED, function()
    VendorsTab:RedrawSelected()
end)

-- The selected seller stays selected and visible in the new zone, without the place clicked on
-- the map, and a tracked waypoint moves along
addon:RegisterInternalEvent(addon.Events.VENDOR_MOVED, function(npcId)
    local zoneName, expansionKey = addon.vendorZoneCache[npcId].zoneName, addon.vendorZoneCache[npcId].expansionKey
    local selected = VendorsTab.selectedVendorNpcId == npcId
    VendorsTab:ClearHoverVendorDecor()
    if selected then
        local db = GetVendorsDB()
        if db and db.expandedZones then db.expandedZones[expansionKey .. ":" .. zoneName] = true end
        VendorsTab.selectedVendorZoneName = zoneName
        VendorsTab.selectedVendorLocation = nil
    end
    VendorsTab:ReconcileVendorTrackingWithWaypoint()
    local trackedDecorId = VendorsTab.activeTrackedNpcId == npcId and VendorsTab.activeTrackedDecorId
    if trackedDecorId and not VendorsTab:IsVendorDecorTracked(npcId, trackedDecorId, zoneName) then
        VendorsTab:ToggleVendorDecorTracking(npcId, trackedDecorId, zoneName)
    end
    VendorsTab:RedrawSelected()
    if selected and VendorsTab:IsShown() and addon.Preview.currentRecordID == VendorsTab.selectedDecorId then
        addon:FireEvent("RECORD_SELECTED", VendorsTab.selectedDecorId)
    end
end)

-- Rebinds the decor rows without changing which are listed. The rows stay shown, because
-- hiding one would drop the player's hover.
-- IsShown(), not IsVisibleToPlayer(): the selected tab stays shown behind a closed window and
-- reopening does not rebind it. A tab that is not shown rebuilds in its own Show().
local function RedrawDecorRowsInPlace()
    if not (VendorsTab:IsShown() and VendorsTab.vendorScrollBox) then return end
    VendorsTab.vendorScrollBox:ForEachFrame(function(frame, elementData)
        if elementData.isZoneHeader then return end
        VendorsTab:SetupDecorRows(frame, elementData.decorIds, elementData.searchText)
    end)
end

-- A standing never changes which rows are listed, so redraw the visible ones in place.
-- Only a new faction name can add search matches, which needs a full rebuild.
addon:RegisterInternalEvent(addon.Events.FACTION_STANDING_CHANGED, function(namesChanged)
    if not (VendorsTab:IsShown() and VendorsTab.vendorScrollBox) then return end
    if namesChanged and not VendorsTab.navigatingToVendor and VendorsTab:GetActiveSearchText() ~= "" then
        VendorsTab:RefreshDisplay()
        return
    end
    RedrawDecorRowsInPlace()
end)

addon:RegisterInternalEvent(addon.Events.ACHIEVEMENT_COMPLETION_CHANGED, RedrawDecorRowsInPlace)

-- Rows show and sort by the vendor's localized name, which the client may load after the
-- list was built. During a search a new name can also add matches in another expansion.
addon:RegisterInternalEvent(addon.Events.VENDOR_NAMES_LOADED, function()
    if not (VendorsTab:IsShown() and VendorsTab.vendorScrollBox) or VendorsTab.navigatingToVendor then return end
    if VendorsTab:GetActiveSearchText() ~= "" then
        VendorsTab:RebuildKeepingScroll(true)
    elseif VendorsTab.vendorDataProvider:FindElementDataByPredicate(function(row)
        return row.npcId and addon:GetLocalizedNPCName(row.npcId, row.npcName) ~= row.displayName
    end) then
        VendorsTab:RebuildKeepingScroll()
    end
end)

-- An item-token name arriving can add currency search matches; coalesce a burst of loads.
-- Menu labels need nothing here: the dropdown regenerates them on every open.
local itemCostNameRefreshPending = false
addon:RegisterInternalEvent(addon.Events.ITEM_COST_NAME_LOADED, function()
    if itemCostNameRefreshPending then return end
    itemCostNameRefreshPending = true
    C_Timer.After(addon.CONSTANTS.TIMER.ITEM_COST_NAME_REFRESH_DEBOUNCE, function()
        itemCostNameRefreshPending = false
        if VendorsTab:IsShown() and not VendorsTab.navigatingToVendor
            and VendorsTab:GetActiveSearchText() ~= ""
        then
            VendorsTab:RefreshDisplay()
        end
    end)
end)

-- Collapse all zones at login (a reload keeps them); reconcile vendor tracking after any loading screen
addon:RegisterWoWEvent("PLAYER_ENTERING_WORLD", function(isInitialLogin)
    local db = isInitialLogin and GetVendorsDB()
    if db and db.expandedZones then
        wipe(db.expandedZones)
    end
    if VendorsTab.activeTrackedNpcId then
        VendorsTab:ReconcileVendorTrackingWithWaypoint()
    end
    if VendorsTab.currentZoneOnly then
        VendorsTab:RedrawSelected()
    end
end)

-- Refresh vendor list when player changes zones while current-zone filter is active
addon:RegisterWoWEvent("ZONE_CHANGED_NEW_AREA", function()
    if VendorsTab.currentZoneOnly then
        VendorsTab:RedrawSelected()
    end
end)

addon.MainFrame:RegisterContentAreaInitializer("VendorsTab", "VENDORS", function(contentArea)
    VendorsTab:Create(contentArea)
end)
