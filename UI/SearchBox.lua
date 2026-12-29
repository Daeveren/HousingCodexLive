--[[
    Housing Codex - SearchBox.lua
    Search input with debounce for filtering decor items
    Uses HousingCatalogSearcher:SetSearchText() for native search
]]

local _, addon = ...

local DEBOUNCE_DELAY = addon.CONSTANTS.TIMER.SEARCH_DEBOUNCE

addon.SearchBox = {}
local SearchBox = addon.SearchBox

SearchBox.frame = nil
SearchBox.debounceTimer = nil
SearchBox.lastSearchText = nil
SearchBox.pendingSearchText = nil  -- Stores unapplied text across searcher readiness or visibility changes

-- Normalize search text: trim whitespace, convert empty to nil
local function NormalizeSearchText(text)
    if not text then return nil end

    local trimmed = strtrim(text)
    if trimmed == "" then
        return nil
    end

    return trimmed
end

-- Shared search bar art: Blizzard's SearchBoxNineSliceTemplate (the newer flat
-- search bar). Its art fills the frame, while the older SearchBoxTemplate border
-- also drew 5 units left of it, so the background and contents are pulled left
-- by the same 5 to keep every caller's anchors and widths unchanged.
local SEARCH_BOX_HEIGHT = 20
local SEARCH_BOX_LEFT_BLEED = 5
local SEARCH_TEXT_INSET_LEFT = 22 - SEARCH_BOX_LEFT_BLEED  -- template inset, measured from the art's edge
local SEARCH_TEXT_INSET_RIGHT = 22

function addon:CreateSearchBox(parent, name)
    local box = CreateFrame("EditBox", name, parent, "SearchBoxNineSliceTemplate")
    box:SetHeight(SEARCH_BOX_HEIGHT)
    box:SetAutoFocus(false)

    if box.Background then
        box.Background:ClearAllPoints()
        box.Background:SetPoint("TOPLEFT", box, "TOPLEFT", -SEARCH_BOX_LEFT_BLEED, 0)
        box.Background:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 0, 0)
    end
    if box.searchIcon then
        box.searchIcon:ClearAllPoints()
        box.searchIcon:SetPoint("LEFT", box, "LEFT", 4 - SEARCH_BOX_LEFT_BLEED, -1)
    end
    if box.Instructions then
        box.Instructions:ClearAllPoints()
        box.Instructions:SetPoint("TOPLEFT", box, "TOPLEFT", SEARCH_TEXT_INSET_LEFT, 0)
        box.Instructions:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -SEARCH_TEXT_INSET_RIGHT, 0)
        box.Instructions:SetWordWrap(false)
    end
    box:SetTextInsets(SEARCH_TEXT_INSET_LEFT, SEARCH_TEXT_INSET_RIGHT, 0, 0)

    return box
end

function SearchBox:Create(parent)
    if self.frame then return self.frame end

    -- Width is determined by two-point anchoring in Grid.lua
    local frame = addon:CreateSearchBox(parent, "HousingCodexSearchBox")
    self.frame = frame

    if frame.Instructions then
        frame.Instructions:SetText(addon.L["SEARCH_PLACEHOLDER"])
    end

    -- Text changed handler with debounce (HookScript preserves default placeholder behavior)
    frame:HookScript("OnTextChanged", function(editBox, userInput)
        if userInput then
            self:OnTextChanged(editBox:GetText())
        end
    end)

    -- Clear button handler
    if frame.clearButton then
        frame.clearButton:HookScript("OnClick", function()
            self:CancelDebounce()
            self:ApplySearch(nil)
        end)
    end

    -- Enter key triggers immediate search
    frame:SetScript("OnEnterPressed", function(editBox)
        self:CancelDebounce()
        self:ApplySearch(editBox:GetText())
        editBox:ClearFocus()
    end)

    -- Escape clears and removes focus
    frame:SetScript("OnEscapePressed", function(editBox)
        self:CancelDebounce()
        editBox:SetText("")
        self:ApplySearch(nil)
        editBox:ClearFocus()
    end)

    -- Preserve a still-debounced value when the box or parent frame hides.
    frame:HookScript("OnHide", function()
        if self.debounceTimer then
            self.pendingSearchText = frame:GetText()
        end
        self:CancelDebounce()
    end)

    -- Keep pending text through an intermediate reveal on a shortcut to another tab.
    frame:HookScript("OnShow", function()
        if self.pendingSearchText == nil or not addon:IsDecorSearchVisible() then return end
        self:ApplySearch(self.pendingSearchText, true, true)
    end)

    return frame
end

function SearchBox:OnTextChanged(text)
    self:CancelDebounce()

    -- Start debounce timer
    self.debounceTimer = C_Timer.NewTimer(DEBOUNCE_DELAY, function()
        self.debounceTimer = nil
        self:ApplySearch(text)
    end)
end

function SearchBox:CancelDebounce()
    if self.debounceTimer then
        self.debounceTimer:Cancel()
        self.debounceTimer = nil
    end
end

function SearchBox:ApplySearch(text, force, deferSearch)
    local searchText = NormalizeSearchText(text)

    -- Save for later if searcher not yet available (it is nil until the catalog load
    -- finishes). Checked before the duplicate test so clearing the box also clears a
    -- queued text, and the old text never reads as applied to the next searcher.
    if not addon.catalogSearcher then
        addon:Debug("SearchBox: Searcher not available, saving pending search")
        self.pendingSearchText = searchText
        self.lastSearchText = nil
        return
    end

    -- Skip if same as last search
    if not force and searchText == self.lastSearchText then return end

    -- Apply search
    self.lastSearchText = searchText
    self.pendingSearchText = nil

    -- Opening the window or entering Decor can run this queued search immediately.
    if deferSearch then addon.needsGridRefresh = true end

    addon:Debug("SearchBox: Applying search: " .. tostring(searchText))

    -- Batch searcher mutations to avoid redundant intermediate searches
    addon:WithSearcherBatchUpdate("ApplySearch", function()
        addon.catalogSearcher:SetSearchText(searchText)

        -- Clear category focus when searching (Blizzard pattern: search and category are mutually exclusive)
        if searchText then
            if addon.Categories then
                addon.Categories:ClearFocusOnly()
            end
            addon.catalogSearcher:SetFilteredCategoryID(nil)
            addon.catalogSearcher:SetFilteredSubcategoryID(nil)
        end
    end, deferSearch)

    -- Do not save filters here: the DATA_LOADED replay below runs before Filters restores
    -- them, so a save would overwrite the player's choices. Search text is never saved.
    addon:FireEvent("SEARCH_TEXT_CHANGED", searchText)
end

function SearchBox:Clear()
    if self.frame then
        self.frame:SetText("")
    end
    self:CancelDebounce()
    self.lastSearchText = nil
    self.pendingSearchText = nil
end

function SearchBox:GetText()
    return self.frame and self.frame:GetText() or ""
end

-- Re-apply pending search when data loads
addon:RegisterInternalEvent("DATA_LOADED", function()
    if SearchBox.pendingSearchText ~= nil then
        addon:Debug("SearchBox: Re-applying pending search after data load")
        SearchBox:ApplySearch(SearchBox.pendingSearchText, true)
        return
    end

    local visibleText = SearchBox:GetText()
    if visibleText and visibleText ~= "" then
        addon:Debug("SearchBox: Re-applying visible search after data load")
        SearchBox:ApplySearch(visibleText, true)
    end
end)
