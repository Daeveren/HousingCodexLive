--[[
    Housing Codex - Grid.lua
    Virtualized grid display for decor items using WoW ScrollBox
]]

local _, addon = ...

local CONSTS = addon.CONSTANTS
local GRID_OUTER_PAD = CONSTS.GRID_OUTER_PAD
local GRID_CELL_GAP = CONSTS.GRID_CELL_GAP
local DEFAULT_TILE_SIZE = CONSTS.DEFAULT_TILE_SIZE
local MIN_TILE_SIZE = CONSTS.MIN_TILE_SIZE
local MAX_TILE_SIZE = CONSTS.MAX_TILE_SIZE

local TOOLBAR_HEIGHT = 32

-- Sort options for dropdown
local SORT_OPTIONS = {
    { value = CONSTS.SORT_NATIVE_NEWEST },
    { value = CONSTS.SORT_NATIVE_ALPHA },
    { value = CONSTS.SORT_NATIVE_COLLECTED },
    { value = CONSTS.SORT_NATIVE_EXPANSION },
    { value = CONSTS.SORT_NATIVE_BUDGET },
    { value = CONSTS.SORT_CLIENT_SIZE },
    { value = CONSTS.SORT_CLIENT_QUANTITY },
    { value = CONSTS.SORT_CLIENT_PLACED },
}

-- Lookup table: sort type value -> localization key
local SORT_LABELS = {
    [CONSTS.SORT_NATIVE_NEWEST] = "SORT_NEWEST",
    [CONSTS.SORT_NATIVE_ALPHA] = "SORT_ALPHABETICAL",
    [CONSTS.SORT_NATIVE_COLLECTED] = "SORT_COLLECTED",
    [CONSTS.SORT_NATIVE_EXPANSION] = "SORT_EXPANSION",
    [CONSTS.SORT_NATIVE_BUDGET] = "SORT_BUDGET",
    [CONSTS.SORT_CLIENT_SIZE] = "SORT_SIZE",
    [CONSTS.SORT_CLIENT_QUANTITY] = "SORT_QUANTITY",
    [CONSTS.SORT_CLIENT_PLACED] = "SORT_PLACED",
}

-- Tooltip localization keys for sort options
local SORT_TOOLTIPS = {
    [CONSTS.SORT_NATIVE_NEWEST] = "SORT_NEWEST_TIP",
    [CONSTS.SORT_NATIVE_ALPHA] = "SORT_ALPHABETICAL_TIP",
    [CONSTS.SORT_NATIVE_COLLECTED] = "SORT_COLLECTED_TIP",
    [CONSTS.SORT_NATIVE_EXPANSION] = "SORT_EXPANSION_TIP",
    [CONSTS.SORT_NATIVE_BUDGET] = "SORT_BUDGET_TIP",
    [CONSTS.SORT_CLIENT_SIZE] = "SORT_SIZE_TIP",
    [CONSTS.SORT_CLIENT_QUANTITY] = "SORT_QUANTITY_TIP",
    [CONSTS.SORT_CLIENT_PLACED] = "SORT_PLACED_TIP",
}

-- Client-side sort field mapping: sort type -> record field name
local CLIENT_SORT_FIELDS = {
    [CONSTS.SORT_CLIENT_SIZE] = "size",           -- Huge=69 -> None=0
    [CONSTS.SORT_CLIENT_QUANTITY] = "totalOwned", -- Most owned first
    [CONSTS.SORT_CLIENT_PLACED] = "numPlaced",   -- Most placed first
}

-- Camera modification type for tile ModelScene (MAINTAIN keeps zoom/rotation on recycle)
local CAMERA_MAINTAIN = CONSTS.CAMERA.MODIFICATION_MAINTAIN

-- Tile color values
local COLOR_BG_NORMAL = { 0.06, 0.06, 0.08, 1 }
local COLOR_BG_HOVER = { 0.1, 0.1, 0.12, 1 }
local COLOR_COLLECTED = { 0.2, 0.8, 0.2 }  -- Green for owned items

addon.Grid = {}
local Grid = addon.Grid

Grid.scrollBox = nil
Grid.scrollBar = nil
Grid.dataProvider = nil
Grid.currentRecordIDs = {}
Grid.selectedRecordID = nil
Grid.tileSize = DEFAULT_TILE_SIZE
Grid.toolbar = nil
Grid.container = nil
Grid.sortDropdown = nil
Grid.emptyState = nil

-- Responsive toolbar state
Grid.toolbarLayout = nil  -- "full", "noSlider", "noFilter", "minimal"
Grid.toolbarElements = {} -- References to toolbar elements for responsive hiding

-- Grid uses shared SetupTileFrame with simple OnLeave (just reset color and hide tooltip)
local function SetupTileFrame(tile, tileSize)
    addon:SetupTileFrame(tile, tileSize, function(t)
        t:SetBackdropColor(unpack(COLOR_BG_NORMAL))
        GameTooltip:Hide()
    end)
end

-- Named handlers for tile element initializer (avoids per-bind closure allocation)
local function TileOnMouseDown(self, button)
    if button == "RightButton" then
        addon.ContextMenu:ShowForDecor(self, self.recordID)
        return
    end
    if button == "LeftButton" and IsShiftKeyDown() then
        addon:ToggleTracking(self.recordID)
        return
    end
    Grid:SelectRecord(self.recordID)
end

local function TileOnEnter(self)
    self:SetBackdropColor(unpack(COLOR_BG_HOVER))
    addon:StartTileIconZoom(self)
    local rec = addon:GetRecord(self.recordID)
    if not rec then return end

    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(rec.name or addon.L["UNKNOWN"], 1, 1, 1)
    local sourceText = addon:WithDropPrice(rec.recordID, rec.sourceText)
    if sourceText and sourceText ~= "" then
        GameTooltip:AddLine(sourceText, 0.8, 0.8, 0.8, true)
    end
    if addon:IsPromoDecor(self.recordID) then
        GameTooltip:AddLine(addon.L["TOOLTIP_PROMO_DECOR"], 1.0, 0.6, 0.2)
    end
    if rec.totalOwned and rec.totalOwned > 0 then
        GameTooltip:AddLine(string.format(addon.L["DETAILS_OWNED"], rec.totalOwned), unpack(COLOR_COLLECTED))
    end
    if rec.numPlaced and rec.numPlaced > 0 then
        GameTooltip:AddLine(string.format(addon.L["DETAILS_PLACED"], rec.numPlaced), 0.4, 0.8, 0.4)
    end
    if rec.isTrackable then
        local isTracked = addon:IsRecordTracked(self.recordID)
        local hint = isTracked and addon.L["TOOLTIP_SHIFT_CLICK_UNTRACK"] or addon.L["TOOLTIP_SHIFT_CLICK_TRACK"]
        GameTooltip:AddLine(hint, 0.5, 0.5, 0.5)
    end
    GameTooltip:Show()
end

function Grid:CreateToolbar(parent)
    if self.toolbar then return self.toolbar end

    local toolbar = CreateFrame("Frame", nil, parent)
    toolbar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    toolbar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    toolbar:SetHeight(TOOLBAR_HEIGHT)
    self.toolbar = toolbar

    -- Background
    local bg = toolbar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.05, 0.07, 0.9)

    local L = addon.L

    -- === RIGHT SIDE: Sort dropdown + Sort label (anchored from right edge) ===

    -- Sort dropdown (rightmost element in toolbar)
    local sortDropdown = self:CreateSortDropdown(toolbar)
    sortDropdown:SetPoint("RIGHT", toolbar, "RIGHT", -GRID_OUTER_PAD, 0)
    self.sortDropdown = sortDropdown

    -- "Sort by" label (left of sort dropdown)
    local sortLabel = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormalSmall")
    sortLabel:SetPoint("RIGHT", sortDropdown, "LEFT", -6, 0)
    sortLabel:SetText(L["SORT_BY_LABEL"])
    sortLabel:SetTextColor(0.8, 0.8, 0.8, 1)

    -- === MIDDLE: Filter dropdown + Size slider (anchored from sort label leftward) ===

    -- Filter dropdown (includes collection, trackable, special filters, tags)
    local filterDropdown = addon.FilterBar:CreateDropdown(toolbar)
    filterDropdown:SetPoint("RIGHT", sortLabel, "LEFT", -8, 0)

    -- Size value display (created early so slider closure can reference it)
    local valueText = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormalSmall")
    valueText:SetTextColor(1, 0.82, 0, 1)
    valueText:SetText(tostring(self.tileSize))
    self.tileSizeValueText = valueText

    -- Size slider
    local slider = CreateFrame("Slider", nil, toolbar, "MinimalSliderTemplate")
    slider:SetPoint("RIGHT", filterDropdown, "LEFT", -8, 0)
    slider:SetSize(75, 16)
    slider:SetMinMaxValues(MIN_TILE_SIZE, MAX_TILE_SIZE)
    slider:SetValueStep(8)
    slider:SetObeyStepOnDrag(true)
    slider:SetValue(self.tileSize)
    self.tileSizeSlider = slider

    -- Anchor value text left of slider
    valueText:SetPoint("RIGHT", slider, "LEFT", -6, 0)

    -- Slider change handler with debounce
    addon:AttachTileSizeSlider(slider, valueText, Grid)

    -- Size label (left of value)
    local label = addon:CreateFontString(toolbar, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("RIGHT", valueText, "LEFT", -6, 0)
    label:SetText(L["SIZE_LABEL"])
    label:SetTextColor(0.8, 0.8, 0.8, 1)

    -- === LEFT SIDE: Search box (flexible width, fills remaining space) ===
    local searchBox = addon.SearchBox:Create(toolbar)
    searchBox:SetPoint("LEFT", toolbar, "LEFT", GRID_OUTER_PAD, 0)
    searchBox:SetPoint("RIGHT", label, "LEFT", -8, 0)

    -- Store element references for responsive hiding
    self.toolbarElements = {
        sizeLabel = label,
        sizeValue = valueText,
        sizeSlider = slider,
        filterDropdown = filterDropdown,
        searchBox = searchBox,
        sortLabel = sortLabel,
    }

    -- Setup responsive toolbar updates
    toolbar:SetScript("OnSizeChanged", function(_, width)
        self:UpdateToolbarLayout(width)
    end)

    return toolbar
end

-- Update toolbar element visibility based on available width
-- Hide order: Size slider -> Filter dropdown -> Search box -> Sort dropdown (always visible)
-- Search box is leftmost and expands as middle elements hide
-- Breakpoints (content area width):
--   >= 450px: All visible
--   350-449px: Hide size slider
--   250-349px: Hide size slider + filter dropdown
--   < 250px: Hide size slider + filter dropdown + search box
function Grid:UpdateToolbarLayout(toolbarWidth)
    local newLayout
    if toolbarWidth >= 450 then
        newLayout = "full"
    elseif toolbarWidth >= 350 then
        newLayout = "noSlider"
    elseif toolbarWidth >= 250 then
        newLayout = "noFilter"
    else
        newLayout = "minimal"
    end

    if self.toolbarLayout == newLayout then return end
    self.toolbarLayout = newLayout

    local elems = self.toolbarElements
    if not elems or not elems.sizeLabel then return end

    -- Determine visibility based on layout
    local showSlider = (newLayout == "full")
    local showFilter = (newLayout == "full" or newLayout == "noSlider")
    local showSearch = (newLayout ~= "minimal")

    -- Apply visibility
    elems.sizeLabel:SetShown(showSlider)
    elems.sizeValue:SetShown(showSlider)
    elems.sizeSlider:SetShown(showSlider)
    elems.filterDropdown:SetShown(showFilter)
    elems.searchBox:SetShown(showSearch)

    -- Search box RIGHT anchor adjusts to the first visible middle element (or sort label)
    elems.searchBox:ClearAllPoints()
    if showSearch then
        elems.searchBox:SetPoint("LEFT", self.toolbar, "LEFT", GRID_OUTER_PAD, 0)
        if showSlider then
            elems.searchBox:SetPoint("RIGHT", elems.sizeLabel, "LEFT", -8, 0)
        elseif showFilter then
            elems.searchBox:SetPoint("RIGHT", elems.filterDropdown, "LEFT", -8, 0)
        else
            elems.searchBox:SetPoint("RIGHT", elems.sortLabel, "LEFT", -8, 0)
        end
    end

    addon:Debug("Toolbar layout: " .. newLayout .. " (width: " .. math.floor(toolbarWidth) .. ")")
end

-- Get localized label for a sort type value
local function GetSortLabel(sortType)
    local key = SORT_LABELS[sortType] or "SORT_NEWEST"
    return addon.L[key]
end

-- Sort dropdown using modern Blizzard_Menu system
function Grid:CreateSortDropdown(parent)
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    dropdown:SetSize(100, 22)
    if dropdown.Text then
        dropdown.Text:ClearAllPoints()
        dropdown.Text:SetPoint("LEFT", 8, 1)
        dropdown.Text:SetPoint("RIGHT", -28, 1)
        dropdown.Text:SetFontObject(addon:GetFontObject("GameFontNormalSmall"))
        addon:RegisterFontString(dropdown.Text, "GameFontNormalSmall")
    end

    -- Setup menu generator
    dropdown:SetupMenu(function(dropdownFrame, rootDescription)
        for _, opt in ipairs(SORT_OPTIONS) do
            if addon:IsSortTypeSupported(opt.value) then
                local radio = rootDescription:CreateRadio(
                    GetSortLabel(opt.value),
                    function() return addon:GetSortType() == opt.value end,
                    function()
                        Grid:SetSortType(opt.value)
                    end,
                    opt.value
                )

                local tipKey = SORT_TOOLTIPS[opt.value]
                if tipKey then
                    radio:SetTooltip(function(tooltip, elementDescription)
                        GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription))
                        GameTooltip_AddNormalLine(tooltip, addon.L[tipKey])
                    end)
                end
            end
        end
    end)

    -- Set initial text
    self:UpdateSortDropdownText(dropdown)

    return dropdown
end

function Grid:SetSortType(sortType)
    if not addon.db or not addon.db.browser or not addon:IsSortTypeSupported(sortType) then return end

    addon.db.browser.sortType = sortType

    -- Native sorts are < 100, client-side sorts are >= 100
    local isNative = sortType < CONSTS.CUSTOM_SORT_THRESHOLD

    if isNative then
        if addon:ApplyNativeSortType(addon.catalogSearcher, sortType) then
            addon:RequestSearch()
        end
    else
        self:ReapplyFilters()
    end

    self:UpdateSortDropdownText(self.sortDropdown)
    addon:Debug("Sort type set to: " .. tostring(sortType) .. " (native: " .. tostring(isNative) .. ")")
end

function Grid:UpdateSortDropdownText(dropdown)
    if not dropdown then return end

    dropdown:SetDefaultText(GetSortLabel(addon:GetSortType()))
end

function Grid:CreateScrollBox(parent, tileSize)
    -- Create container frame below toolbar
    local container = CreateFrame("Frame", nil, parent)
    container:SetPoint("TOPLEFT", self.toolbar, "BOTTOMLEFT", GRID_OUTER_PAD, 0)
    container:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -GRID_OUTER_PAD - 20, GRID_OUTER_PAD)
    self.container = container

    -- Create ScrollBox
    local scrollBox = CreateFrame("Frame", nil, container, "WowScrollBoxList")
    scrollBox:SetPoint("TOPLEFT")
    scrollBox:SetPoint("BOTTOMRIGHT")
    self.scrollBox = scrollBox

    -- Create ScrollBar
    local scrollBar = CreateFrame("EventFrame", nil, parent, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", container, "TOPRIGHT", 4, 0)
    scrollBar:SetPoint("BOTTOMLEFT", container, "BOTTOMRIGHT", 4, 0)
    self.scrollBar = scrollBar

    -- Debounced resize handler — FullUpdate triggers GetStride() re-derivation
    addon:AttachGridResizeHandler(container, self)

    -- Create grid view
    local containerWidth = container:GetWidth()
    if containerWidth <= 0 then containerWidth = 800 end
    local columns = math.max(1, math.floor((containerWidth + GRID_CELL_GAP) / (tileSize + GRID_CELL_GAP)))
    local view = CreateScrollBoxListGridView(
        columns,
        1,  -- top padding (minimal)
        GRID_OUTER_PAD,
        GRID_OUTER_PAD,
        GRID_OUTER_PAD,
        GRID_CELL_GAP,
        GRID_CELL_GAP
    )

    -- Tell the biaxial grid view the tile size (BackdropTemplate has no defined size)
    view:SetElementSize(tileSize, tileSize)
    view:SetStrideExtent(tileSize)

    -- Element resetter for frame recycling
    view:SetElementResetter(function(tile)
        if tile.icon then
            tile.icon:SetTexture(nil)
            tile.icon:ResetTexCoord()
            tile.icon:Show()  -- Reset to default visible state
        end
        if tile.modelScene then
            local actor = tile.modelScene:GetActorByTag("decor")
            if actor then
                actor:ClearModel()
            end
            tile.modelScene:Hide()
        end
        if tile.placed then tile.placed:Hide() end
        if tile.quantity then
            tile.quantity:ClearAllPoints()
            tile.quantity:SetPoint("BOTTOMRIGHT", -4, 3)
            tile.quantity:Hide()
        end
        if tile.wishlistStar then tile.wishlistStar:Hide() end
        addon:ResetTileIconZoom(tile)
        addon:StopStarTwinkle(tile)
        addon:SetTileSelected(tile, false)
        tile:SetBackdropColor(unpack(COLOR_BG_NORMAL))
        tile:SetScript("OnMouseDown", nil)
        tile:SetScript("OnEnter", nil)
        tile.recordID = nil
    end)

    -- Element initializer
    view:SetElementInitializer("BackdropTemplate", function(tile, elementData)
        if not tile.icon then
            SetupTileFrame(tile, self.tileSize)
        else
            -- Update size if tile was recycled from different size
            tile:SetSize(self.tileSize, self.tileSize)
        end

        local recordID = elementData.recordID
        local record = addon:GetRecord(recordID)
        tile.recordID = recordID

        -- Display 3D model or 2D icon (shared utility handles lazy ModelScene creation)
        addon:SetupTileDisplay(tile, record, CAMERA_MAINTAIN)

        -- Placed + owned count indicators
        addon:UpdateTileOwnershipDisplay(tile, record)

        -- Wishlist star badge
        if tile.wishlistStar then
            tile.wishlistStar:SetShown(addon:IsWishlisted(recordID))
        end

        -- Promo badge
        if tile.promoBadge then
            tile.promoBadge:SetShown(addon:IsPromoDecor(recordID))
        end

        -- Selection state
        addon:SetTileSelected(tile, recordID ~= nil and Grid.selectedRecordID == recordID)

        tile:SetScript("OnMouseDown", TileOnMouseDown)
        tile:SetScript("OnEnter", TileOnEnter)
    end)

    -- Initialize ScrollBox
    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
    self.view = view

    -- Initialize DataProvider once (reused via Flush/InsertTable in SetData)
    self.dataProvider = CreateDataProvider()
    scrollBox:SetDataProvider(self.dataProvider)

    addon:Debug("Grid created with " .. columns .. " columns, tile size " .. tileSize)
end

-- Run the searcher (it already holds current filter state), else show all records
local function RunDecorSearch(reason)
    if addon.catalogSearcher then
        if not addon.MainFrame or not addon.MainFrame:IsShown() then
            addon.needsGridRefresh = true
            return
        end
        addon:RunSearchNow(reason)
    else
        Grid:SetData(addon:GetAllRecordIDs())
    end
end

function Grid:Create(parent)
    if self.toolbar and self.scrollBox then return end

    -- Load saved tile size from db with validation
    local savedSize = addon.db and addon.db.browser and addon.db.browser.tileSize
    local isValidSize = savedSize and savedSize >= MIN_TILE_SIZE and savedSize <= MAX_TILE_SIZE
    self.tileSize = isValidSize and savedSize or DEFAULT_TILE_SIZE

    -- Create toolbar and scrollbox
    self:CreateToolbar(parent)
    self:CreateScrollBox(parent, self.tileSize)
    self:CreateEmptyState(parent)

    -- Apply saved sort type (only native sorts go to catalogSearcher)
    addon:ApplyNativeSortType(addon.catalogSearcher, addon:GetSortType())

    addon:Debug("Grid created with tile size: " .. self.tileSize)

    -- TAB_CHANGED populates the grid after the content-area initializer returns.
end

function Grid:UpdateResultCount()
    -- Delegate to Categories module for sidebar display
    if addon.Categories then
        -- candidateCount is the searcher's results plus what SetData added to them
        addon.Categories:UpdateResultCount(#self.currentRecordIDs, self.candidateCount)
    end
end

function Grid:CreateEmptyState(parent)
    local frame = CreateFrame("Frame", nil, self.container)
    frame:SetAllPoints(self.container)
    frame:SetFrameLevel(self.container:GetFrameLevel() + 5)
    frame:Hide()
    self.emptyState = frame

    -- Semi-transparent background
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.03, 0.03, 0.05, 0.9)

    -- Message text
    local msg = addon:CreateFontString(frame, "OVERLAY", "GameFontNormalLarge")
    msg:SetPoint("CENTER", frame, "CENTER", 0, 20)
    msg:SetText(addon.L["EMPTY_STATE_MESSAGE"])
    msg:SetTextColor(0.6, 0.6, 0.6, 1)

    -- Reset filters button
    local btn = addon:CreateActionButton(frame, addon.L["RESET_FILTERS"], function()
        addon.Filters:ResetAllFilters()
    end)
    btn:SetFixedSize(120, 26)
    btn:SetPoint("TOP", msg, "BOTTOM", 0, -16)
end

function Grid:UpdateEmptyState()
    if not self.emptyState then return end

    local count = #self.currentRecordIDs
    local showEmpty = count == 0 and addon.dataLoaded
    self.emptyState:SetShown(showEmpty)

    -- Also show/hide scrollbox appropriately
    if self.scrollBox then
        self.scrollBox:SetShown(not showEmpty)
    end
    if self.scrollBar then
        self.scrollBar:SetShown(not showEmpty)
    end
end

function Grid:SetTileSize(newSize)
    newSize = math.max(MIN_TILE_SIZE, math.min(MAX_TILE_SIZE, newSize))
    if newSize == self.tileSize then return end

    self.tileSize = newSize

    -- Save to db
    if addon.db and addon.db.browser then
        addon.db.browser.tileSize = newSize
    end

    addon:ApplyTileSizeToView(self)
end

-- Store unfiltered IDs for re-filtering without new search
Grid.unfilteredRecordIDs = {}

local function PassesAllPostSearchFilters(recordID, record, currencyFilter, patchFilter, hasSelectedPatch, recordPositions)
    if not (record
        and addon:ShouldDisplayDecor(recordID, record)
        and addon.Filters:PassesTrackableFilter(record)
        and addon.Filters:PassesWishlistFilter(record)
        and addon.Filters:PassesPromoFilter(record)
        and addon.Filters:PassesCurrencyFilter(record, currencyFilter)
        and addon.Filters:PassesAddedPatchFilter(record, patchFilter, hasSelectedPatch)) then
        return false
    end
    if addon.Filters:PassesPlacedFilter(record) then return true end
    -- This record can enter the current list when it gains a placed copy or places its last spare.
    if recordPositions then recordPositions[recordID] = false end
    return false
end

-- Apply client-side filters that aren't supported by HousingCatalogSearcher
function Grid:ApplyPostSearchFilters(recordIDs, currencyFilter, patchFilter, hasSelectedPatch, recordPositions)
    local filtered = {}
    for _, recordID in ipairs(recordIDs) do
        local record = addon:GetRecord(recordID)
        if PassesAllPostSearchFilters(recordID, record, currencyFilter, patchFilter, hasSelectedPatch, recordPositions) then
            table.insert(filtered, recordID)
        end
    end
    return filtered
end

local function GetSortFieldValue(recordID, fieldName)
    local record = addon:GetRecord(recordID)
    return record and record[fieldName] or 0
end

-- Sort record IDs by a field extracted from each record (descending order)
local function SortByField(recordIDs, fieldName, previousIDs)
    local valueByID = {}
    local previousCount = previousIDs and #previousIDs or 0
    local previousPosition
    if previousIDs then
        previousPosition = {}
        for index, recordID in ipairs(previousIDs) do
            previousPosition[recordID] = index
        end
    end
    for index, recordID in ipairs(recordIDs) do
        valueByID[recordID] = GetSortFieldValue(recordID, fieldName)
        if previousPosition and not previousPosition[recordID] then
            previousPosition[recordID] = previousCount + index
        end
    end

    table.sort(recordIDs, function(a, b)
        if previousPosition and valueByID[a] == valueByID[b] then
            return previousPosition[a] < previousPosition[b]
        end
        return valueByID[a] > valueByID[b]
    end)
end

-- Apply client-side sorting: the addon's own sort types, and A-Z, whose native order does not
-- cover the IDs the addon appends
function Grid:ApplyClientSideSort(recordIDs, sortType, previousIDs)
    if not recordIDs or #recordIDs == 0 then return recordIDs end

    local fieldName = CLIENT_SORT_FIELDS[sortType]
    if fieldName then
        SortByField(recordIDs, fieldName, previousIDs)
    elseif sortType == CONSTS.SORT_NATIVE_ALPHA then
        addon:SortByName(recordIDs,
            function(recordID)
                local record = addon:GetRecord(recordID)
                return record and record.name
            end,
            function(recordID) return recordID end)
    end

    return recordIDs
end

-- Returns the candidates in their order, then every new ID from source that include accepts.
-- source is a list of IDs, or with sourceIsMap a table keyed by ID; include gets (id, value).
local function MergeCandidates(candidates, source, include, sourceIsMap)
    local seen, merged = {}, {}
    for _, id in ipairs(candidates) do
        seen[id] = true
        merged[#merged + 1] = id
    end

    local function AddUnseen(id, value)
        if not seen[id] and (not include or include(id, value)) then
            seen[id] = true
            merged[#merged + 1] = id
        end
    end

    if sourceIsMap then
        for id, value in pairs(source) do AddUnseen(id, value) end
    else
        for _, id in ipairs(source or {}) do AddUnseen(id, id) end
    end
    return merged
end

local function HasSameOrder(oldIDs, newIDs)
    if #oldIDs ~= #newIDs then return false end
    for index, recordID in ipairs(oldIDs) do
        if newIDs[index] ~= recordID then return false end
    end
    return true
end

local function IsQuantitySort(sortType)
    return sortType == CONSTS.SORT_CLIENT_QUANTITY or sortType == CONSTS.SORT_CLIENT_PLACED
end

local function GetDraftText()
    return addon:NormalizeSearchText(addon.SearchBox and addon.SearchBox:GetText() or "")
end

local function GetAppliedSearchText()
    local searcher = addon.catalogSearcher
    if not searcher or not searcher.GetSearchText then return GetDraftText() end
    -- A nil query means the search was cleared, even if a new draft is visible.
    return addon:NormalizeSearchText(searcher:GetSearchText() or "")
end

function Grid:SetData(recordIDs, preserveView, searchText)
    if not self.scrollBox or not self.dataProvider then return end

    -- Keep the query with the unfiltered IDs so a live refresh can't mix results with a draft edit.
    self.unfilteredRecordIDs = recordIDs or {}
    searchText = searchText or GetDraftText()
    self.displayedSearchText = searchText

    -- Under Promo-only with no typed search and advanced filters at default,
    -- augment the candidate set with all promotional decorIDs. The native
    -- searcher omits off-rotation promo items (catalog-hidden until their next
    -- cycle), so without this the filter returns zero whenever no promo is
    -- currently live. Items are pre-resolved into fallbackRecords by
    -- BuildVendorIndex. Augmented IDs must pass PassesSearcherFilters — they
    -- bypassed the upstream searcher's collection-state / category screen. When
    -- a search IS active, the word index already surfaces matching promo items
    -- via the upstream AddClientMatches path. When advanced filters (First
    -- Acquisition, tag filters) are non-default, skip augmentation: our local
    -- PassesSearcherFilters doesn't replicate those searcher-side rules, so
    -- augmented IDs would bypass the user's narrowed scope.
    local candidates = self.unfilteredRecordIDs
    local patchFilter = addon.Filters:HasActiveAddedPatchFilter() and addon.Filters:GetAddedPatchFilter()
    local hasSelectedPatch = patchFilter and addon.Filters:HasSelectedAddedPatch()

    -- Only supplemental candidates need native filter checks. Read the searcher once
    -- across all the supplement sources, even when more than one supplies records.
    local searcherRules, advancedAtDefault
    local function CanSupplement(ignorePatch)
        if not ignorePatch and patchFilter and addon.catalogSearcher then return false end
        if advancedAtDefault == nil then
            advancedAtDefault = addon.Filters:AreAdvancedFiltersAtDefault(true)
        end
        return advancedAtDefault
    end

    local function PassesSupplementalFilters(record)
        if not record then return false end
        if not searcherRules then searcherRules = addon.Filters:GetSearcherFilterState() end
        return addon.Filters:PassesSearcherFilters(record, searcherRules)
    end

    -- Promotional and Talebound records are already resolved when the catalog loads.
    local function PassesCachedRecordFilters(recordID)
        return PassesSupplementalFilters(addon:GetRecord(recordID))
    end

    if addon.Filters.showPromoOnly and addon.PromotionalDecorIds and searchText == ""
       and CanSupplement() then
        candidates = MergeCandidates(candidates, addon.PromotionalDecorIds, PassesCachedRecordFilters, true)
    end

    local talebound = addon.DropSourceData and addon.DropSourceData.talebound
    if searchText == "" and talebound then
        for _, source in ipairs(talebound) do
            if addon.Filters:IsCurrencyFilterSelected(source.currencyName)
               and CanSupplement() then
                candidates = MergeCandidates(candidates, source.decorIds, PassesCachedRecordFilters)
            end
        end
    end

    if patchFilter and searchText == "" and CanSupplement(true) then
        if hasSelectedPatch and addon.DecorAddedPatchByRecordID then
            candidates = MergeCandidates(candidates, addon.DecorAddedPatchByRecordID, function(patchId, patch)
                return patchFilter[patch] ~= false and PassesSupplementalFilters(addon:ResolveRecord(patchId))
            end, true)
        end
        if not hasSelectedPatch then
            candidates = MergeCandidates(candidates, addon:GetAllRecordIDs(), function(recordID)
                local record = addon:GetRecord(recordID)
                return record and (not record.addedPatch or record.addedPatch == "")
                    and PassesSupplementalFilters(record)
            end)
        end
    end
    local candidateCountChanged = self.candidateCount ~= #candidates
    self.candidateCount = #candidates

    -- Apply post-search filters and build element data
    local sortType = addon:GetSortType()
    local needsSort = sortType >= CONSTS.CUSTOM_SORT_THRESHOLD or sortType == CONSTS.SORT_NATIVE_ALPHA
    local currencyFilter = #candidates > 0 and addon.Filters:GetActiveCurrencySelection()
    local recordPositions = (addon.Filters:HasPlacedFilter() or IsQuantitySort(sortType)) and {} or nil

    local filteredIDs, elements

    if needsSort or preserveView then
        -- Compare the ordered IDs before collecting record tables for a live refresh.
        filteredIDs = self:ApplyPostSearchFilters(candidates, currencyFilter, patchFilter, hasSelectedPatch, recordPositions)
        if needsSort then
            self:ApplyClientSideSort(filteredIDs, sortType, preserveView and self.currentRecordIDs)
        end
    else
        -- Native order: filter and collect record tables in one pass.
        filteredIDs = {}
        elements = {}
        for _, recordID in ipairs(candidates) do
            local record = addon:GetRecord(recordID)
            if PassesAllPostSearchFilters(recordID, record, currencyFilter, patchFilter, hasSelectedPatch, recordPositions) then
                filteredIDs[#filteredIDs + 1] = recordID
                elements[#elements + 1] = record
            end
        end
    end

    if recordPositions then
        for index, recordID in ipairs(filteredIDs) do
            recordPositions[recordID] = index
        end
    end
    self.recordPositions = recordPositions
    if preserveView and HasSameOrder(self.currentRecordIDs, filteredIDs) then
        if candidateCountChanged then self:UpdateResultCount() end
        return false
    end

    if not elements then
        elements = {}
        for _, recordID in ipairs(filteredIDs) do
            elements[#elements + 1] = addon:GetRecord(recordID)
        end
    end

    local scrollOffset = preserveView and self.scrollBox:GetDerivedScrollOffset()
    self.currentRecordIDs = filteredIDs

    -- Flush releases visible tiles before insertion, so the reused record tables still get
    -- fresh initializers for display, ownership, badges and selection.
    self.dataProvider:Flush()
    if #elements > 0 then
        self.dataProvider:InsertTable(elements)
    end

    -- Update result count and empty state
    self:UpdateResultCount()
    self:UpdateEmptyState()

    if scrollOffset and scrollOffset > 0 then
        self.scrollBox:ScrollToOffset(scrollOffset, ScrollBoxConstants.NoScrollInterpolation)
    end
    if preserveView and self.selectedRecordID and not tContains(filteredIDs, self.selectedRecordID) then
        self:ClearSelection()
    end

    addon:Debug("Grid populated with " .. #filteredIDs .. " items (from " .. #candidates .. " candidates)")
    return true
end

function Grid:ReapplyFilters(preserveView)
    -- Runs on an empty list too: the Promo-only augmentation must work even when the
    -- searcher hasn't delivered results yet (e.g., SavedVar-restored filter toggles
    -- before first load).
    return self:SetData(self.unfilteredRecordIDs or {}, preserveView, self.displayedSearchText)
end

function Grid:SelectRecord(recordID)
    self.selectedRecordID = recordID

    -- Update selection visuals on visible frames only
    if self.scrollBox and self.view then
        self.scrollBox:ForEachFrame(function(tile)
            if not tile.recordID then return end
            addon:SetTileSelected(tile, tile.recordID == recordID)
        end)
    end

    -- Fire selection event
    addon:FireEvent("RECORD_SELECTED", recordID)
    addon:Debug("Selected record: " .. tostring(recordID))
end

function Grid:ClearSelection()
    if not self.selectedRecordID then return end

    local prevSelected = self.selectedRecordID
    self.selectedRecordID = nil

    -- Remove gold border from previously selected tile
    if self.scrollBox and self.view then
        self.scrollBox:ForEachFrame(function(tile)
            if tile.recordID == prevSelected then
                addon:SetTileSelected(tile, false)
            end
        end)
    end

    addon:FireEvent("RECORD_SELECTED", nil)
end

function Grid:Refresh()
    if self.scrollBox and self.view then
        -- Layout alone leaves the existing frames bound to their old presentation.
        self.scrollBox:ReinitializeFrames()
    end
end

function Grid:Show()
    if self.toolbar then self.toolbar:Show() end
    if self.container then self.container:Show() end
    if self.scrollBar then self.scrollBar:Show() end
    self:UpdateEmptyState()
end

function Grid:Hide()
    GameTooltip:Hide()
    if self.toolbar then self.toolbar:Hide() end
    if self.container then self.container:Hide() end
    if self.scrollBar then self.scrollBar:Hide() end
    if self.emptyState then self.emptyState:Hide() end

    -- Cancel pending timers
    self:CancelTimers()
end

function Grid:CancelTimers()
    if self.tileSizeSlider and self.tileSizeSlider.debounceTimer then
        self.tileSizeSlider.debounceTimer:Cancel()
        self.tileSizeSlider.debounceTimer = nil
    end
    if self.resizeTimer then
        self.resizeTimer:Cancel()
        self.resizeTimer = nil
    end
end

-- Event handlers
addon:RegisterInternalEvent("DATA_LOADED", function(recordCount)
    if addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        -- Trigger search refresh to respect current filter state
        -- SEARCH_RESULTS_UPDATED will populate grid with filtered results
        RunDecorSearch("DATA_LOADED")
    end
end)

-- Supplement native searcher results with client-side text search matches.
-- MergeCandidates preserves the native head order and only appends unseen client
-- hits at the tail. Under native sorts other than A-Z the appended
-- tail is unsorted relative to the head, but fallbackRecords items have no
-- valid native position anyway (Blizzard's searcher omits them), so appending
-- them is strictly additive — the alternative is invisibility.
-- A-Z and the client sorts (sortType >= CUSTOM_SORT_THRESHOLD) get a post-merge re-sort in
-- Grid:SetData.
-- An exact patch version like 12.0.7 matches Added in patch metadata; any other query is
-- looked up word by word in every text the addon knows for a decor (BuildWordIndex).
-- '|' separates alternatives, which only the native search understands.
-- A term with a leading '-' excludes a word. Only the native search can check it against
-- everything it searches, so no client match may add such a record back.
-- Added in patch does not matter here: SetData applies that filter to every candidate.
-- Returns nil when no client-side matching applies.
local function AddClientMatches(recordIDs, searchText)
    if not addon.indexesBuilt or not addon.Filters:AreAdvancedFiltersAtDefault(true) then return nil end
    if string.find(" " .. searchText, "%s%-%S") then return nil end
    if string.find(searchText, "|", 1, true) then return nil end

    local clientIDs
    if addon:IsPatchVersionQuery(searchText) then
        clientIDs = addon:SearchByText(searchText)
    else
        -- Two characters are a whole word in Chinese and Korean, whose characters take three bytes
        local minCharacters = string.find(searchText, "[\224-\244]") and 2 or 3
        if #addon.SplitUTF8Chars(searchText) < minCharacters then return nil end
        if not addon.byWordIndexBuilt then
            addon:BuildWordIndex()
        end
        clientIDs = addon:SearchByText(searchText)
        addon:RetryVendorNames()
    end
    return MergeCandidates(recordIDs, addon.Filters:FilterBySearcherRules(clientIDs))
end

-- The searcher's own results on screen and the query they answer, so new client-side
-- matches can be added without running the search again.
local shownSearch = nil

addon:RegisterInternalEvent("DATA_LOAD_STARTED", function()
    shownSearch = nil
    if Grid.dataProvider and #Grid.currentRecordIDs > 0 then
        Grid.dataProvider:Flush()
    end
    Grid.currentRecordIDs = {}
    Grid.unfilteredRecordIDs = {}
    Grid.displayedSearchText = nil
    Grid.recordPositions = nil
end)

-- A closed window defers the update. Switching back from another tab runs a fresh search.
local function CanUpdateGrid()
    if not addon.MainFrame or not addon.MainFrame:IsShown() then
        addon.needsGridRefresh = true
        return false
    end
    return addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR"
end

addon:RegisterInternalEvent("SEARCH_RESULTS_UPDATED", function(recordIDs, preserveView)
    if not CanUpdateGrid() then return end
    addon.needsGridRefresh = false

    local searchText = GetAppliedSearchText()
    preserveView = preserveView and Grid.displayedSearchText == searchText
    if not preserveView then Grid:ClearSelection() end
    shownSearch = { recordIDs = recordIDs, generation = addon.searcherGeneration }
    local changed = Grid:SetData(AddClientMatches(recordIDs, searchText) or recordIDs, preserveView, searchText)
    if changed == false then
        -- The same IDs can now have different counters or replacement fallback records.
        Grid:Refresh()
    end
end)

local function HasSameRecords(listA, listB)
    if #listA ~= #listB then return false end
    local inA = {}
    for _, recordID in ipairs(listA) do inA[recordID] = true end
    for _, recordID in ipairs(listB) do
        if not inA[recordID] then return false end
    end
    return true
end

-- A localized faction or vendor name can arrive while its search is open. The searcher does
-- not know these names, so the client-side matches are redone over the shown results. This is
-- not a new search: the selection and scroll position stay.
local function AddLateNameMatches()
    if not shownSearch then return end
    if not addon.Tabs or addon.Tabs:GetCurrentTab() ~= "DECOR" then return end
    -- A newer search or a reload brings its own results
    local searchText = Grid.displayedSearchText
    if not searchText or addon.needsGridRefresh or addon:IsSearchPending()
        or searchText ~= GetDraftText()
        or shownSearch.generation ~= addon.searcherGeneration then
        return
    end
    -- nil when no client-side matching applies: nothing to add
    local recordIDs = AddClientMatches(shownSearch.recordIDs, searchText)
    if not recordIDs or HasSameRecords(recordIDs, Grid.unfilteredRecordIDs) then return end

    Grid:SetData(recordIDs, true, searchText)
end

addon:RegisterInternalEvent(addon.Events.FACTION_STANDING_CHANGED, function(namesChanged)
    if namesChanged then AddLateNameMatches() end
end)
addon:RegisterInternalEvent(addon.Events.VENDOR_NAMES_LOADED, AddLateNameMatches)

addon:RegisterInternalEvent("TAB_CHANGED", function(tabKey)
    if tabKey == "DECOR" then
        Grid:Show()
        if addon.dataLoaded then
            -- Trigger search refresh to respect current filter state
            -- SEARCH_RESULTS_UPDATED will populate grid with filtered results
            RunDecorSearch("TAB_CHANGED")
        end
    else
        Grid:Hide()
    end
end)

-- Re-apply post-search filters when filter state changes (e.g., trackable filter)
addon:RegisterInternalEvent("FILTER_CHANGED", function()
    if addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        Grid:ClearSelection()
        Grid:ReapplyFilters()
    end
end)

addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, function(_, reason)
    if addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        -- Reset All emits FILTER_CHANGED after updating global visibility.
        if reason == "reset-hide-shop-items" then return end
        Grid:ClearSelection()
        Grid:ReapplyFilters()
    else
        addon.needsGridRefresh = true
    end
end)

addon:RegisterInternalEvent("TRACKING_CHANGED", function(recordID, _, eligibilityChanged)
    -- The login scan reports all changes together. A manual toggle alone leaves eligibility intact.
    if recordID and not eligibilityChanged then return end
    if addon.Filters.trackableState == "all" or not addon.Tabs or addon.Tabs:GetCurrentTab() ~= "DECOR" then
        return
    end
    if not addon.MainFrame or not addon.MainFrame:IsShown() then
        addon.needsGridRefresh = true
        return
    end
    Grid:ReapplyFilters(true)
end)

local function NeedsOwnershipReapply(recordID, record)
    -- A number is the visible rank, false means only placement hid it, and nil is out of scope.
    local position = Grid.recordPositions and Grid.recordPositions[recordID]
    if position == nil then return false end
    if addon.Filters:HasPlacedFilter() then
        local wasShown = position ~= false
        local matches = addon.Filters:PassesPlacedFilter(record) and true or false
        if wasShown ~= matches then
            return true
        end
    end
    local sortType = addon:GetSortType()
    if not position or not IsQuantitySort(sortType) then return false end

    -- One targeted update can only move its own row. Equal values can stay put.
    local fieldName = CLIENT_SORT_FIELDS[sortType]
    local value = record[fieldName] or 0
    local recordIDs = Grid.currentRecordIDs
    local previousID, nextID = recordIDs[position - 1], recordIDs[position + 1]
    return (previousID and value > GetSortFieldValue(previousID, fieldName))
        or (nextID and value < GetSortFieldValue(nextID, fieldName))
end

-- Refresh grid when a record's ownership data changes
addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(recordID, collectionStateChanged, updateKind)
    if not CanUpdateGrid() then return end

    -- Bulk and collection changes refresh once through SEARCH_RESULTS_UPDATED.
    if updateKind ~= "targeted" or collectionStateChanged then return end
    local record = recordID and addon:GetRecord(recordID)
    if not record then return end
    if NeedsOwnershipReapply(recordID, record) and Grid:ReapplyFilters(true) then return end

    -- Unchanged order and membership only need the matching tile's counters.
    if Grid.scrollBox and Grid.view then
        Grid.scrollBox:ForEachFrame(function(tile)
            if tile.recordID == recordID then
                addon:UpdateTileOwnershipDisplay(tile, record)
            end
        end)
    end
end)

-- Update wishlist badges when wishlist changes
addon:RegisterInternalEvent("WISHLIST_CHANGED", function(recordID, isWishlisted)
    -- Only update visible frames for performance
    if Grid.scrollBox and Grid.view then
        Grid.scrollBox:ForEachFrame(function(tile)
            if tile.recordID == recordID and tile.wishlistStar then
                tile.wishlistStar:SetShown(isWishlisted)
                if isWishlisted then
                    addon:PlayStarTwinkle(tile.wishlistStar, tile)
                end
            end
        end)
    end

    -- If wishlist-only filter is active, reapply filters to remove/add the item
    if addon.Filters and addon.Filters.showWishlistOnly and addon.Tabs and addon.Tabs:GetCurrentTab() == "DECOR" then
        Grid:ReapplyFilters()
    end
end)

addon.MainFrame:RegisterContentAreaInitializer("Grid", "DECOR", function(contentArea)
    Grid:Create(contentArea)
end)
