--[[
    Housing Codex - DropsTab.lua
    Drop sources tab with Category > Source hierarchy.
    Left panel: source categories (Drops, Bosses, Treasure)
    Right panel: source entries with decor items

    Shared framework lives in TabBaseMixin (TabBase.lua).
    This file provides config and the per-tab SetupSourceRow override.
]]

local _, addon = ...

local CONSTS = addon.CONSTANTS
local COLORS = CONSTS.COLORS

local SOURCE_ROW_BASE_HEIGHT = CONSTS.SOURCE_ROW_BASE_HEIGHT
local DECOR_ROW_HEIGHT = CONSTS.DECOR_ROW_HEIGHT
local REVEAL_ROWS_ABOVE = 4  -- Rows kept visible above a piece opened from the Progress tab

addon.DropsTab = {}
local DropsTab = addon.DropsTab

Mixin(DropsTab, addon.TabBaseMixin)
DropsTab.tabName = "DropsTab"

DropsTab.cfg = {
    dbKey                 = "drops",
    indexBuiltFlag        = "dropIndexBuilt",
    buildIndexFn          = "BuildDropIndex",
    countDebugLabel       = "DropsTab",
    tabDebugLabel         = "DropsTab created",
    searchPlaceholderKey  = "DROPS_SEARCH_PLACEHOLDER",
    filterPrefix          = "DROPS",

    getSortedCategories   = function() return addon:GetSortedDropCategories() end,
    getSourcesForCategory = function(cat) return addon:GetDropsForCategory(cat) end,
    getCategoryInfo       = function(cat) return addon:GetSourceCategoryInfo(cat) end,
    getCategoryProgress   = function(cat) return addon:GetDropCategoryCollectionProgress(cat) end,
    getSourceCount        = function() return addon:GetDropCount() end,
    emptyNoSourcesKey     = "DROPS_EMPTY_NO_SOURCES",
    emptyNoSourcesDescKey = "DROPS_EMPTY_NO_SOURCES_DESC",
    emptySelectCategoryKey= "DROPS_SELECT_CATEGORY",
    emptyNoResultsKey     = "DROPS_EMPTY_NO_RESULTS",
}

-- Instance state (must be per-tab, not on mixin)
DropsTab.frame = nil
DropsTab.toolbar = nil
DropsTab.categoryPanel = nil
DropsTab.categoryScrollBox = nil
DropsTab.sourcePanel = nil
DropsTab.sourceScrollBox = nil
DropsTab.sourceScrollBar = nil
DropsTab.searchBox = nil
DropsTab.filterButtons = {}
DropsTab.emptyState = nil
DropsTab.noCategoryState = nil
DropsTab.noResultsState = nil

DropsTab.selectedCategory = nil
DropsTab.selectedSourceName = nil
DropsTab.selectedDecorId = nil
DropsTab.toolbarLayout = nil
DropsTab.filterContainer = nil

--------------------------------------------------------------------------------
-- SetupSourceRow (per-tab override — simple drop source display)
--------------------------------------------------------------------------------

local function CopySourceDataWithDecorIds(sourceData, decorIds)
    local copy = {}
    for key, value in pairs(sourceData) do
        copy[key] = value
    end
    copy.decorIds = decorIds
    return copy
end

local function MatchesSearch(text, searchText)
    return text and addon:NormalizeSearchText(text):find(searchText, 1, true) ~= nil
end

local function SourceHeaderMatchesSearch(sourceData, searchText, category)
    if searchText == "" or MatchesSearch(sourceData.sourceName, searchText) then return true end
    local localizedName = addon:GetLocalizedSourceName(sourceData.sourceName)
    if localizedName ~= sourceData.sourceName and MatchesSearch(localizedName, searchText) then return true end

    local currency = sourceData.currencyName
    if currency and (MatchesSearch(currency, searchText)
        or MatchesSearch(addon:GetLocalizedCurrencyName(currency), searchText)) then
        return true
    end

    local catInfo = DropsTab.cfg.getCategoryInfo(category)
    return catInfo and addon:LabelMatchesSearch(catInfo.labelKey, searchText) or false
end

local function SetDropRowPrice(row, decorId, cost)
    -- SetupDecorRows resets the tooltip hint, but pooled rows retain their price label.
    if not cost then
        if row.dropPrice then row.dropPrice:SetText("") end
        return
    end

    if not row.dropPrice then
        row.dropPrice = addon:CreateFontString(row, "OVERLAY", "GameFontNormal")
        row.dropPrice:SetPoint("RIGHT", -4, 0)
        row.dropPrice:SetTextColor(unpack(COLORS.SOURCE_NAME_GOLD))
        addon:SetFontSize(row.dropPrice, 12, "")
    end
    row.dropPrice:SetText(tostring(cost))
    row.sourceTooltipHint = addon:WithDropPrice(decorId, row.sourceTooltipHint)
end

function DropsTab:SetupSourceRow(frame, elementData)
    local L = addon.L
    local decorIds = elementData.decorIds or {}
    local decorCount = #decorIds
    frame:SetHeight(SOURCE_ROW_BASE_HEIGHT + (decorCount * DECOR_ROW_HEIGHT))
    frame.sourceNameKey = elementData.sourceName
    frame.sourceCategoryKey = elementData.sourceCategory
    frame.decorIds = decorIds

    addon:ResetBackgroundTexture(frame.bg)
    frame.bg:SetColorTexture(unpack(COLORS.ROW_BG))

    frame.sourceContainer:Show()
    frame.decorContainer:Show()
    frame.decorContainer:SetHeight(decorCount * DECOR_ROW_HEIGHT)

    local displayName = addon:GetLocalizedSourceName(elementData.sourceName) or L["UNKNOWN"]
    -- Multiline sources keep their full searchable description in the item tooltip.
    frame.sourceTooltipHint = displayName
    if elementData.currencyName then
        displayName = displayName .. " · " .. addon:GetLocalizedCurrencyName(elementData.currencyName)
    end
    frame.sourceName:SetText(self:GroupSourceLabel(elementData.sourceCategory, displayName:match("^[^\n]+") or displayName))
    frame.sourceName:SetTextColor(unpack(COLORS.SOURCE_NAME_GOLD))
    addon:SetFontSize(frame.sourceName, 14, "")

    -- Progress
    local owned = self:GetVisibleSourceCollectionProgress(elementData)
    frame.sourceProgress:SetText(string.format("%d/%d", owned, decorCount))
    local progressComplete = owned == decorCount and decorCount > 0
    frame.sourceProgress:SetTextColor(unpack(progressComplete and COLORS.PROGRESS_COMPLETE or COLORS.TEXT_TERTIARY))
    addon:SetFontSize(frame.sourceProgress, 11, "")

    self:SetupDecorRows(frame, decorIds)
    for i, decorId in ipairs(decorIds) do
        local cost = elementData.itemCosts and elementData.itemCosts[decorId]
        SetDropRowPrice(frame.decorRows[i], decorId, cost)
    end

    local isSourceSelected = self.selectedCategory == elementData.sourceCategory
        and self.selectedSourceName == elementData.sourceName
    self:UpdateSourceSelectionVisual(frame, isSourceSelected)
end

function DropsTab:GetVisibleSourceElement(sourceData, category, filter, searchText, visCache)
    if visCache then
        return visCache[category .. "\0" .. sourceData.sourceName]
    end

    local visibleSourceData = self:GetVisibleSourceData(sourceData)
    if not visibleSourceData then return nil end

    local sourceForFilter = visibleSourceData
    if searchText ~= "" and not SourceHeaderMatchesSearch(visibleSourceData, searchText, category) then
        local matchingDecorIds = {}
        for _, decorId in ipairs(visibleSourceData.decorIds or {}) do
            local name = addon:ResolveDecorName(decorId, addon:GetRecord(decorId))
            if MatchesSearch(name, searchText) then
                matchingDecorIds[#matchingDecorIds + 1] = decorId
            end
        end

        if #matchingDecorIds == 0 then return nil end
        sourceForFilter = CopySourceDataWithDecorIds(visibleSourceData, matchingDecorIds)
    end

    if self:SourcePassesCompletionFilter(sourceForFilter, filter) then
        return sourceForFilter
    end
    return nil
end

-- Select one piece of a listed source and scroll to it. Call it once the category is showing.
function DropsTab:RevealDecor(category, sourceName, decorId)
    local function IsTarget(elementData)
        return elementData.sourceCategory == category and elementData.sourceName == sourceName
    end
    local source = self.sourceDataProvider and self.sourceDataProvider:FindElementDataByPredicate(IsTarget)
    if not source then return end

    self:HandleItemSelection({
        fromGroup = true, -- never toggles an already selected piece off
        sourceCategoryKey = category,
        sourceNameKey = sourceName,
        decorId = decorId,
    })

    -- A seasonal source is taller than the panel: aim at the piece, not at the source's top.
    -- Its header stays in view for the first rows.
    local offset = 0
    for i, id in ipairs(source.decorIds or {}) do
        if id == decorId then
            offset = math.max(0, i - REVEAL_ROWS_ABOVE) * DECOR_ROW_HEIGHT
            break
        end
    end
    -- Next frame: a tab created by this same click has no size yet.
    -- Blizzard subtracts the offset from the row's position, so further down is negative.
    C_Timer.After(0, function()
        self.sourceScrollBox:ScrollToElementDataByPredicate(IsTarget, ScrollBoxConstants.AlignBegin, -offset,
            ScrollBoxConstants.NoScrollInterpolation)
    end)
end

--------------------------------------------------------------------------------
-- Event Handlers
--------------------------------------------------------------------------------

DropsTab:RegisterTabVisibility("DROPS")

addon:RegisterInternalEvent("DATA_LOADED", function()
    if DropsTab:IsShown() and not addon.dropIndexBuilt then
        addon:BuildDropIndex()
        DropsTab:RefreshDisplay()
    end
end)

DropsTab:RegisterOwnershipRefresh(function() DropsTab:RefreshDisplay() end)

addon.MainFrame:RegisterContentAreaInitializer("DropsTab", "DROPS", function(contentArea)
    DropsTab:Create(contentArea)
end)
