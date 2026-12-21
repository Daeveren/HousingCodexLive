--[[
    Housing Codex - Categories.lua
    Sidebar category navigation with Blizzard-style drill-down
]]

local _, addon = ...

local CONSTS = addon.CONSTANTS
local COLORS = CONSTS.COLORS
local BUTTON_HEIGHT = CONSTS.CATEGORY_BUTTON_HEIGHT
local PADDING = CONSTS.CATEGORY_PADDING
local ICON_SIZE = 30  -- Override for sidebar (larger than CONSTS.CATEGORY_ICON_SIZE)

-- Button colors (darker to match sidebar)
local COLOR_BG_NORMAL = COLORS.ROW_BG_SOLID
local COLOR_BG_HOVER = { 0.12, 0.12, 0.15, 1 }
local COLOR_BG_SELECTED = { 0.10, 0.10, 0.13, 1 }
local COLOR_GOLD_BORDER = COLORS.GOLD

-- Button vertical spacing
local BUTTON_SPACING = BUTTON_HEIGHT + 2

addon.Categories = {}
local Categories = addon.Categories

Categories.container = nil
Categories.resultCountText = nil
Categories.resultOverlay = nil
Categories.buttonPool = nil
Categories.categories = {}       -- Cached category info
Categories.subcategories = {}    -- Cached subcategory info
Categories.focusedCategoryID = nil
Categories.focusedSubcategoryID = nil
Categories.selectedCategoryID = nil

function Categories:Initialize(sidebar)
    if self.container then return end

    -- Create scroll container for buttons
    local container = CreateFrame("Frame", nil, sidebar)
    container:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 0, 0)
    container:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", 0, 24)
    self.container = container

    -- Create button pool
    self.buttonPool = CreateFramePool("Button", container, nil, function(pool, button)
        button:Hide()
        button:ClearAllPoints()
        button.categoryID = nil
        button.subcategoryID = nil
        button.isSelected = false
    end)

    -- Create result count text at bottom of sidebar
    local resultText = addon:CreateFontString(sidebar, "OVERLAY", "GameFontHighlight")
    resultText:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMLEFT", PADDING, 6)
    resultText:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -PADDING, 6)
    resultText:SetTextColor(0.7, 0.7, 0.7, 1)
    resultText:SetJustifyH("LEFT")
    self.resultCountText = resultText

    -- Invisible overlay for collection stats tooltip
    local resultOverlay = CreateFrame("Frame", nil, sidebar)
    resultOverlay:SetAllPoints(resultText)
    resultOverlay:EnableMouse(true)
    resultOverlay:SetScript("OnEnter", function(frame)
        if not addon.indexesBuilt then return end
        local L = addon.L

        local decorCollected = addon:GetVisibleDecorCollectedCount()
        local decorTotal = addon:GetVisibleDecorRecordCount()
        local roomsCollected = addon:GetRoomCollectedCount()
        local roomsTotal = addon:GetRoomRecordCount()

        GameTooltip:SetOwner(frame, "ANCHOR_TOPLEFT", 0, 4)
        GameTooltip:AddLine(L["LDB_TOOLTIP_DECOR_HEADER"], 1, 0.82, 0)
        GameTooltip:AddLine(string.format(L["RESULT_COUNT_TOOLTIP_UNIQUE"], decorCollected, decorTotal, decorTotal > 0 and (decorCollected / decorTotal * 100) or 0), 0.78, 0.95, 0.78)
        GameTooltip:AddLine(string.format(L["RESULT_COUNT_TOOLTIP_ROOMS"], roomsCollected, roomsTotal), 0.78, 0.88, 1.0)
        GameTooltip:AddLine(string.format(L["RESULT_COUNT_TOOLTIP_OWNED"], addon:GetVisibleTotalDecorOwnedCount()), 1.0, 0.9, 0.72)
        GameTooltip:AddLine(string.format(L["RESULT_COUNT_TOOLTIP_TOTAL"], decorTotal + roomsTotal, decorTotal, roomsTotal), 0.75, 0.75, 0.75)
        GameTooltip:Show()
    end)
    resultOverlay:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    self.resultOverlay = resultOverlay

    -- Load categories from API (defer if data not ready)
    if addon.dataLoaded then
        self:LoadCategories()
    end
    -- Otherwise, DATA_LOADED handler will call LoadCategories

    -- Always start at "All" (no category focus) on initialization
    self.focusedCategoryID = nil
    self.focusedSubcategoryID = nil

    -- Build initial display (will show "All" selected)
    self:BuildDisplay()

    -- Check current tab visibility (TAB_CHANGED may have fired before we registered)
    local currentTab = addon.Tabs and addon.Tabs:GetCurrentTab()
    if currentTab and currentTab ~= "DECOR" then
        self:Hide()
    end

    addon:Debug("Categories initialized")
end

function Categories:LoadCategories()
    self.categories = {}
    self.subcategories = {}

    -- Guard: API may not be available yet
    if not C_HousingCatalog or not C_HousingCatalog.SearchCatalogCategories then
        return
    end

    -- Get all categories (no editor mode filter, matches searcher scope)
    local categoryIDs = C_HousingCatalog.SearchCatalogCategories({
        withStoredEntriesOnly = false,
    })
    if not categoryIDs then return end

    for _, categoryID in ipairs(categoryIDs) do
        local info = C_HousingCatalog.GetCatalogCategoryInfo(categoryID)
        if info then
            self.categories[categoryID] = info

            -- Cache subcategories for this category
            if info.subcategoryIDs then
                for _, subcatID in ipairs(info.subcategoryIDs) do
                    local subInfo = C_HousingCatalog.GetCatalogSubcategoryInfo(subcatID)
                    if subInfo then
                        self.subcategories[subcatID] = subInfo
                    end
                end
            end
        end
    end

    addon:Debug("Loaded " .. #categoryIDs .. " categories")
end

-- Clear search text (Blizzard pattern: search and category are mutually exclusive)
local function ClearSearchText()
    if addon.SearchBox and addon.SearchBox.Clear then
        addon.SearchBox:Clear()
    end
    if addon.catalogSearcher then
        addon.catalogSearcher:SetSearchText(nil)
    end
end

function Categories:SetFocus(categoryID, subcategoryID)
    self.focusedCategoryID = categoryID
    self.focusedSubcategoryID = subcategoryID
    self.selectedCategoryID = nil  -- Clear direct selection when using drill-down navigation

    -- Clear search when focusing a category
    if categoryID ~= nil then
        ClearSearchText()
    end

    self:ApplyFilter()
    self:BuildDisplay()
end

-- Clear category state and UI without triggering a search (used by SearchBox)
function Categories:ClearFocusOnly()
    if not self.focusedCategoryID and not self.focusedSubcategoryID and not self.selectedCategoryID then
        return
    end

    self.focusedCategoryID = nil
    self.focusedSubcategoryID = nil
    self.selectedCategoryID = nil

    self:BuildDisplay()
end

function Categories:ApplyFilter()
    if not addon.catalogSearcher then return end

    -- Prefer drill-down focus; fall back to single-click direct selection.
    -- The cache-invalidation handlers rely on this fallback so they can reconcile
    -- searcher state without forcibly routing through SetFocus (which clears search text).
    local effectiveCat = self.focusedCategoryID or self.selectedCategoryID
    addon.catalogSearcher:SetFilteredCategoryID(effectiveCat)
    addon.catalogSearcher:SetFilteredSubcategoryID(self.focusedSubcategoryID)
    addon:RequestSearch()
end

function Categories:BuildDisplay()
    if not self.container or not self.buttonPool then return end

    -- Land any in-flight selection-bar animation before the rows change
    addon:CancelSelectionBarStretch(self.container)
    self.buttonPool:ReleaseAll()

    if self.focusedCategoryID then
        self:BuildSubcategoryView()
    else
        self:BuildCategoryView()
    end
end

-- Position a button in the container at the given yOffset
function Categories:PositionButton(btn, yOffset)
    btn:SetPoint("TOPLEFT", self.container, "TOPLEFT", PADDING, yOffset)
    btn:SetPoint("TOPRIGHT", self.container, "TOPRIGHT", -PADDING, yOffset)
    btn.layoutTop = -yOffset  -- distance from container top (layout math for the selection-bar animation)
end

function Categories:BuildCategoryView()
    local L = addon.L
    local yOffset = -PADDING

    -- "All" button at top
    local allBtn = self:CreateCategoryButton(L["CATEGORY_ALL"], nil)
    self:PositionButton(allBtn, yOffset)
    allBtn:SetScript("OnClick", function()
        self:SetFocus(nil, nil)
    end)

    if not self.focusedCategoryID and not self.selectedCategoryID then
        self:SetButtonSelected(allBtn, true)
    end

    yOffset = yOffset - BUTTON_SPACING

    -- Get sorted category list (excluding built-in "All" category)
    local sortedCategories = {}
    local builtinAllID = CONSTS.BUILTIN_ALL_CATEGORY_ID
    for _, info in pairs(self.categories) do
        if info.ID ~= builtinAllID then
            table.insert(sortedCategories, info)
        end
    end
    table.sort(sortedCategories, function(a, b) return a.orderIndex < b.orderIndex end)

    -- Category buttons
    for _, info in ipairs(sortedCategories) do
        local btn = self:CreateCategoryButton(info.name, info.icon)
        self:PositionButton(btn, yOffset)
        btn.categoryID = info.ID

        btn:SetScript("OnClick", function()
            self:OnCategoryClick(info)
        end)

        -- Highlight if this category is directly selected (no drill-down)
        if self.selectedCategoryID == info.ID then
            self:SetButtonSelected(btn, true)
        end

        yOffset = yOffset - BUTTON_SPACING
    end
end

function Categories:BuildSubcategoryView()
    local L = addon.L
    local yOffset = -PADDING

    local categoryInfo = self.categories[self.focusedCategoryID]
    if not categoryInfo then
        self:SetFocus(nil, nil)
        return
    end

    -- Back button
    local backBtn = self:CreateCategoryButton(L["CATEGORY_BACK"], nil)
    self:ShowBackArrow(backBtn)
    self:PositionButton(backBtn, yOffset)
    backBtn:SetScript("OnClick", function()
        self:SetFocus(nil, nil)
    end)

    yOffset = yOffset - BUTTON_SPACING

    -- "All [Category]" button
    local allLabel = string.format(L["CATEGORY_ALL_IN"], categoryInfo.name or "")
    local allBtn = self:CreateCategoryButton(allLabel, categoryInfo.icon)
    self:PositionButton(allBtn, yOffset)
    allBtn.categoryID = self.focusedCategoryID
    allBtn:SetScript("OnClick", function()
        self:SetFocus(self.focusedCategoryID, nil)
    end)

    if not self.focusedSubcategoryID then
        self:SetButtonSelected(allBtn, true)
    end

    yOffset = yOffset - BUTTON_SPACING

    -- Get sorted subcategories
    local sortedSubcats = {}
    if categoryInfo.subcategoryIDs then
        for _, subcatID in ipairs(categoryInfo.subcategoryIDs) do
            local subInfo = self.subcategories[subcatID]
            if subInfo then
                table.insert(sortedSubcats, subInfo)
            end
        end
    end
    table.sort(sortedSubcats, function(a, b) return a.orderIndex < b.orderIndex end)

    -- Subcategory buttons
    for _, subInfo in ipairs(sortedSubcats) do
        local btn = self:CreateCategoryButton(subInfo.name, subInfo.icon)
        self:PositionButton(btn, yOffset)
        btn.subcategoryID = subInfo.ID

        btn:SetScript("OnClick", function()
            self:SetFocus(self.focusedCategoryID, subInfo.ID)
        end)

        if self.focusedSubcategoryID == subInfo.ID then
            self:SetButtonSelected(btn, true)
        end

        yOffset = yOffset - BUTTON_SPACING
    end
end

function Categories:OnCategoryClick(categoryInfo)
    local subcatCount = categoryInfo.subcategoryIDs and #categoryInfo.subcategoryIDs or 0
    if subcatCount > 1 then
        -- Drill down to show subcategories
        self:SetFocus(categoryInfo.ID, nil)
        return
    end

    -- Apply filter directly, stay in category view
    self.selectedCategoryID = categoryInfo.ID  -- Track for highlight
    ClearSearchText()

    if addon.catalogSearcher then
        addon.catalogSearcher:SetFilteredCategoryID(categoryInfo.ID)
        addon.catalogSearcher:SetFilteredSubcategoryID(nil)
        addon:RequestSearch()
    end
    self:BuildDisplay()  -- Refresh selection highlight
end

-- Icon tint/alpha for the selected vs unselected state. Safe on rows without an
-- icon (Back, "All") and on hidden icons: those are left untouched.
local function ApplyIconState(btn, selected)
    local icon = btn.icon
    if not icon or not icon:IsShown() then return end
    if selected then
        local tint = CONSTS.CATEGORY_ICON_SELECTED_TINT
        icon:SetVertexColor(tint[1], tint[2], tint[3])
        icon:SetAlpha(CONSTS.CATEGORY_ICON_SELECTED_ALPHA)
    else
        icon:SetVertexColor(1, 1, 1)
        icon:SetAlpha(CONSTS.CATEGORY_ICON_UNSELECTED_ALPHA)
    end
end

-- Back row: the zone-header chevron turned to point left, in the label's gray,
-- with the label moved right of it. Call after CreateCategoryButton.
function Categories:ShowBackArrow(btn)
    local chevron = CONSTS.EXPAND_CHEVRON
    if not btn.backArrow then
        local arrow = btn:CreateTexture(nil, "ARTWORK")
        arrow:SetAtlas(chevron.ATLAS_COLLAPSED, false)
        arrow:SetSize(chevron.SIZE, chevron.SIZE)
        arrow:SetPoint("LEFT", PADDING, 0)
        arrow:SetRotation(math.pi)
        arrow:SetVertexColor(0.6, 0.6, 0.6, 1)
        btn.backArrow = arrow
    end
    btn.backArrow:Show()
    btn.label:ClearAllPoints()
    btn.label:SetPoint("LEFT", PADDING + chevron.SIZE + 6, 0)
    btn.label:SetPoint("RIGHT", -PADDING, 0)
end

function Categories:CreateCategoryButton(label, iconAtlas)
    local btn = self.buttonPool:Acquire()
    btn:SetHeight(BUTTON_HEIGHT)

    -- Background
    if not btn.bg then
        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(unpack(COLOR_BG_NORMAL))
        btn.bg = bg
    else
        btn.bg:SetColorTexture(unpack(COLOR_BG_NORMAL))
    end

    -- Gold left border (for selection, hidden by default)
    if not btn.selectionBorder then
        local border = btn:CreateTexture(nil, "ARTWORK")
        border:SetWidth(CONSTS.SELECTION_BORDER_WIDTH)
        border:SetPoint("TOPLEFT", 0, 0)
        border:SetPoint("BOTTOMLEFT", 0, 0)
        border:SetColorTexture(unpack(COLOR_GOLD_BORDER))
        border:Hide()
        btn.selectionBorder = border
    else
        btn.selectionBorder:Hide()
    end

    -- Icon (use larger size for better visibility)
    local iconOffset = PADDING
    if iconAtlas then
        if not btn.icon then
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(ICON_SIZE, ICON_SIZE)
            icon:SetPoint("LEFT", PADDING, 0)
            btn.icon = icon
        else
            btn.icon:SetSize(ICON_SIZE, ICON_SIZE)
        end
        btn.icon:SetAtlas(iconAtlas)
        btn.icon:Show()
        ApplyIconState(btn, false)  -- Pooled: reset tint/alpha on every acquire
        iconOffset = PADDING + ICON_SIZE + 6
    elseif btn.icon then
        btn.icon:Hide()
    end
    -- Pooled: only the Back row shows the back arrow (ShowBackArrow)
    if btn.backArrow then btn.backArrow:Hide() end

    -- Label (default to grayed out, selected buttons get white text)
    if not btn.label then
        local text = addon:CreateFontString(btn, "OVERLAY", "GameFontNormal")
        text:SetJustifyH("LEFT")
        btn.label = text
    end
    -- Clear and reset anchors on each reuse (Blizzard pattern for pooled frames)
    btn.label:ClearAllPoints()
    btn.label:SetPoint("LEFT", iconOffset, 0)
    btn.label:SetPoint("RIGHT", -PADDING, 0)
    btn.label:SetText(label or "")
    btn.label:SetTextColor(0.6, 0.6, 0.6, 1)  -- Grayed out by default

    -- Hover handlers
    btn:SetScript("OnEnter", function(b)
        if not b.isSelected then
            b.bg:SetColorTexture(unpack(COLOR_BG_HOVER))
        end
    end)

    btn:SetScript("OnLeave", function(b)
        if not b.isSelected then
            b.bg:SetColorTexture(unpack(COLOR_BG_NORMAL))
        end
    end)

    btn:Show()
    return btn
end

function Categories:SetButtonSelected(btn, selected)
    btn.isSelected = selected
    if selected then
        btn.bg:SetColorTexture(unpack(COLOR_BG_SELECTED))
        btn.selectionBorder:Show()
        btn.label:SetTextColor(1, 1, 1, 1)  -- White for selected
        ApplyIconState(btn, true)
        self:AnimateSelectionBar(btn)
    else
        btn.bg:SetColorTexture(unpack(COLOR_BG_NORMAL))
        btn.selectionBorder:Hide()
        btn.label:SetTextColor(0.6, 0.6, 0.6, 1)  -- Grayed out for non-selected
        ApplyIconState(btn, false)
    end
end

-- Gold-bar "stretch & settle" between the previously and newly selected button.
-- Buttons are pooled and rebuilt on every BuildDisplay, so positions come from
-- the deterministic layout offsets rather than (possibly released) frames.
-- Snaps without animating when the view changed (drill-down/back).
function Categories:AnimateSelectionBar(btn)
    local newTop = btn.layoutTop
    if not newTop then return end

    local viewKey = self.focusedCategoryID or "root"
    local prev = self.lastSelectionRect
    self.lastSelectionRect = { top = newTop, height = BUTTON_HEIGHT, viewKey = viewKey }

    if not prev or prev.viewKey ~= viewKey or prev.top == newTop then return end

    -- The static gold border stays hidden while the transient bar travels
    btn.selectionBorder:Hide()
    addon:PlaySelectionBarStretch(self.container, PADDING,
        prev.top, prev.height, newTop, BUTTON_HEIGHT,
        function()
            -- Reveal whichever button is selected once the bar lands
            for activeBtn in self.buttonPool:EnumerateActive() do
                if activeBtn.isSelected then
                    activeBtn.selectionBorder:Show()
                end
            end
        end)
end

function Categories:UpdateResultCount(shown, total)
    if not self.resultCountText then return end

    local L = addon.L

    if not addon.dataLoaded then
        self.resultCountText:SetText("")
    elseif shown == total then
        self.resultCountText:SetText(string.format(L["RESULT_COUNT_ALL"], total))
    else
        self.resultCountText:SetText(string.format(L["RESULT_COUNT_FILTERED"], shown, total))
    end
end

function Categories:Show()
    if self.container then self.container:Show() end
    if self.resultCountText then self.resultCountText:Show() end
    if self.resultOverlay then self.resultOverlay:Show() end
end

function Categories:Hide()
    if self.container then self.container:Hide() end
    if self.resultCountText then self.resultCountText:Hide() end
    if self.resultOverlay then self.resultOverlay:Hide() end
end

-- Hook into tab changes - only show categories for DECOR tab
addon:RegisterInternalEvent("TAB_CHANGED", function(tabKey)
    if tabKey == "DECOR" then
        Categories:Show()
    else
        Categories:Hide()
    end
end)

-- Load categories when data becomes available (deferred initialization)
addon:RegisterInternalEvent("DATA_LOADED", function()
    if not Categories.container then return end

    if not next(Categories.categories) then
        Categories:LoadCategories()
        Categories:BuildDisplay()
    end

    local searchText = addon.SearchBox and addon.SearchBox:GetText()
    local hasSearchText = searchText and searchText:match("%S")
    if not hasSearchText then
        Categories:ApplyFilter()
    end
end)

-- Cache invalidation for categories (fired by Init.lua from WoW events).
-- Mirrors Blizzard's Blizzard_HousingCatalogCategories.lua:403-460 pattern: refresh the
-- cache, reconcile stale focus/selection, then re-apply the searcher filter and rebuild
-- the sidebar. Uses ApplyFilter + BuildDisplay directly instead of SetFocus — SetFocus
-- would call ClearSearchText() (wiping user's search) and destroy selectedCategoryID.
addon:RegisterInternalEvent("CATEGORY_CACHE_INVALIDATED", function(categoryID)
    if not Categories.categories or not categoryID then return end

    Categories.categories[categoryID] = nil
    local info = C_HousingCatalog.GetCatalogCategoryInfo(categoryID)
    if info then
        Categories.categories[categoryID] = info
        -- Refresh child subcategory cache entries (Blizzard's AddCategoryInfo pattern).
        -- Guard against transient nil returns — the subID is still a child of the
        -- refreshed category (it's in info.subcategoryIDs), so nil is transient;
        -- overwriting with nil would make it indistinguishable from a genuine deletion
        -- in the reconciliation block below, wrongly clearing focus.
        if info.subcategoryIDs then
            for _, subID in ipairs(info.subcategoryIDs) do
                local subInfo = C_HousingCatalog.GetCatalogSubcategoryInfo(subID)
                if subInfo then
                    Categories.subcategories[subID] = subInfo
                end
            end
        end
    end

    -- Reconcile stale focus/selection — drop only what's gone
    if Categories.focusedCategoryID and not Categories.categories[Categories.focusedCategoryID] then
        Categories.focusedCategoryID = nil
        Categories.focusedSubcategoryID = nil
    end
    if Categories.selectedCategoryID and not Categories.categories[Categories.selectedCategoryID] then
        Categories.selectedCategoryID = nil
    end
    -- Subcategory reconciliation — clear focusedSubcategoryID if either:
    --   (a) the subcategory cache entry is gone (global deletion), OR
    --   (b) the focused category was just invalidated AND the focused subcategory
    --       is no longer in that category's refreshed subcategoryIDs list.
    --       BuildSubcategoryView renders from info.subcategoryIDs,
    --       so a subcategory removed from the parent but still in the flat cache would
    --       render-absent but filter-active — causing empty grid state.
    if Categories.focusedSubcategoryID then
        local invalid = false
        if not Categories.subcategories[Categories.focusedSubcategoryID] then
            invalid = true
        elseif Categories.focusedCategoryID == categoryID and info and info.subcategoryIDs then
            invalid = true
            for _, subID in ipairs(info.subcategoryIDs) do
                if subID == Categories.focusedSubcategoryID then
                    invalid = false
                    break
                end
            end
        end
        if invalid then
            Categories.focusedSubcategoryID = nil
        end
    end

    Categories:ApplyFilter()
    Categories:BuildDisplay()
end)

addon:RegisterInternalEvent("SUBCATEGORY_CACHE_INVALIDATED", function(subcategoryID)
    if not Categories.subcategories or not subcategoryID then return end

    Categories.subcategories[subcategoryID] = nil
    local info = C_HousingCatalog.GetCatalogSubcategoryInfo(subcategoryID)
    if info then
        Categories.subcategories[subcategoryID] = info
    end

    -- Subcategory reconciliation:
    --   (a) cache entry gone → subcategory was globally deleted, OR
    --   (b) invalidated subcategory IS the focused one AND its parentCategoryID
    --       changed — catches cross-parent reparenting when only SUBCATEGORY_UPDATED
    --       fires (no CATEGORY_UPDATED for the old parent).
    --       parentCategoryID field: HousingCatalogUIDocumentation.lua:529
    if Categories.focusedSubcategoryID then
        if not Categories.subcategories[Categories.focusedSubcategoryID] then
            Categories.focusedSubcategoryID = nil
        elseif Categories.focusedSubcategoryID == subcategoryID
               and info
               and Categories.focusedCategoryID
               and info.parentCategoryID ~= Categories.focusedCategoryID then
            Categories.focusedSubcategoryID = nil
        end
    end

    Categories:ApplyFilter()
    Categories:BuildDisplay()
end)
