--[[
    Housing Codex - FilterBar.lua
    Tag group filter dropdown using modern Blizzard_Menu system
]]

local _, addon = ...

local L = addon.L

addon.FilterBar = {}
local FilterBar = addon.FilterBar

FilterBar.tagGroups = nil
FilterBar.dropdownButton = nil
FilterBar.initialized = false

-- Trackable filter options (constant)
local TRACKABLE_OPTIONS = {
    { key = "all",           labelKey = "FILTER_TRACKABLE_ALL" },
    { key = "trackable",     labelKey = "FILTER_TRACKABLE" },
    { key = "not_trackable", labelKey = "FILTER_NOT_TRACKABLE" },
}

function FilterBar:Initialize()
    if self.initialized then return end

    -- Guard: API may not be available
    if not C_HousingCatalog or not C_HousingCatalog.GetAllFilterTagGroups then
        addon:Debug("FilterBar: GetAllFilterTagGroups API not available")
        return
    end

    -- Cache tag groups from API
    self.tagGroups = C_HousingCatalog.GetAllFilterTagGroups()
    self.initialized = true

    addon:Debug("FilterBar initialized with " .. (self.tagGroups and #self.tagGroups or 0) .. " tag groups")
end

function FilterBar:CreateDropdown(parent)
    if self.dropdownButton then return self.dropdownButton end

    -- Create dropdown using WowStyle1FilterDropdownTemplate
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1FilterDropdownTemplate")
    dropdown.resizeToTextPadding = 36
    dropdown:SetText(L["FILTERS"])
    if dropdown.Text then
        dropdown.Text:ClearAllPoints()
        dropdown.Text:SetPoint("TOP", -6, 0)
        dropdown.Text:SetFontObject(addon:GetFontObject("GameFontNormalSmall"))
        addon:RegisterFontString(dropdown.Text, "GameFontNormalSmall")
    end
    self.dropdownButton = dropdown

    -- Setup the menu
    dropdown:SetupMenu(function(dropdownFrame, rootDescription)
        self:SetupMenu(rootDescription)
    end)

    return dropdown
end

-- Special filter checkbox configuration
-- key: localization key
-- getter/toggler: HousingCatalogSearcher method names
-- supported: addon method that tells whether this client has the filter (nil = always)
local SPECIAL_FILTERS = {
    { key = "FILTER_DYEABLE",            getter = "IsCustomizableOnlyActive",          toggler = "ToggleCustomizableOnly" },
    { key = "FILTER_INDOORS",            getter = "IsAllowedIndoorsActive",            toggler = "ToggleAllowedIndoors" },
    { key = "FILTER_OUTDOORS",           getter = "IsAllowedOutdoorsActive",           toggler = "ToggleAllowedOutdoors" },
    { key = "FILTER_FIRST_ACQUISITION",  getter = "IsFirstAcquisitionBonusOnlyActive", toggler = "ToggleFirstAcquisitionBonusOnly" },
    { key = "FILTER_BUYABLE",            getter = "IsBuyFromUIOnlyActive",             toggler = "ToggleBuyFromUIOnly", supported = "SupportsBuyableFilter" },
}

function FilterBar:SetupMenu(rootDescription)
    local searcher = addon.catalogSearcher
    if not searcher then return end

    -- Collection filters (can be combined: both, one, or none)
    rootDescription:CreateCheckbox(
        L["FILTER_COLLECTED"],
        function() return addon.Filters.showCollected end,
        function()
            addon.Filters:SetShowCollected(not addon.Filters.showCollected)
            addon.Filters:SaveState()
        end
    )
    rootDescription:CreateCheckbox(
        L["FILTER_NOT_COLLECTED"],
        function() return addon.Filters.showUncollected end,
        function()
            addon.Filters:SetShowUncollected(not addon.Filters.showUncollected)
            addon.Filters:SaveState()
        end
    )

    rootDescription:CreateSpacer()

    -- Wishlist-only filter (post-search filter via addon.Filters)
    rootDescription:CreateCheckbox(
        L["FILTER_WISHLIST_ONLY"],
        function() return addon.Filters.showWishlistOnly end,
        function()
            addon.Filters:SetWishlistOnly(not addon.Filters.showWishlistOnly)
            addon.Filters:SaveState()
        end
    )

    -- Promo-only filter (post-search filter via addon.Filters)
    rootDescription:CreateCheckbox(
        L["FILTER_PROMO_ONLY"],
        function() return addon.Filters.showPromoOnly end,
        function()
            addon.Filters:SetPromoOnly(not addon.Filters.showPromoOnly)
            addon.Filters:SaveState()
        end
    )

    rootDescription:CreateCheckbox(
        L["FILTER_HIDE_SHOP_ITEMS"],
        function() return addon.Filters.hideShopItems end,
        function()
            addon.Filters:SetHideShopItems(not addon.Filters.hideShopItems)
            addon.Filters:SaveState()
        end
    )

    local currencySubmenu = rootDescription:CreateButton(L["FILTER_CURRENCY_HEADER"])
    currencySubmenu:CreateRadio(
        L["FILTER_ALL_CURRENCIES"],
        function()
            return not addon.Filters:HasActiveCurrencyFilter()
        end,
        function()
            addon.Filters:ClearCurrencyFilter()
            addon.Filters:SaveState()
            return MenuResponse.Refresh
        end
    )
    currencySubmenu:CreateSpacer()

    local currencyOptions = addon.Filters:GetCurrencyFilterOptions()
    if #currencyOptions == 0 then
        currencySubmenu:CreateTitle(L["FILTER_NO_CURRENCIES"])
    else
        for _, option in ipairs(currencyOptions) do
            local currencyKey = option.key
            local label = option.label
            currencySubmenu:CreateCheckbox(
                label,
                function()
                    return addon.Filters:IsCurrencyFilterSelected(currencyKey)
                end,
                function()
                    addon.Filters:SetCurrencyFilterEnabled(currencyKey, not addon.Filters:IsCurrencyFilterSelected(currencyKey))
                    addon.Filters:SaveState()
                    return MenuResponse.Refresh
                end
            )
        end
    end

    local patchSubmenu = rootDescription:CreateButton(L["FILTER_ADDED_PATCH_HEADER"])
    local patchOptions = addon.Filters:GetAddedPatchFilterOptions()
    if #patchOptions == 0 then
        patchSubmenu:CreateTitle(L["FILTER_NO_PATCHES"])
    end
    patchSubmenu:CreateButton(
        L["CHECK_ALL"],
        function()
            addon.Filters:SetAllAddedPatchesEnabled(true)
            return MenuResponse.Refresh
        end
    )
    patchSubmenu:CreateButton(
        L["UNCHECK_ALL"],
        function()
            addon.Filters:SetAllAddedPatchesEnabled(false)
            return MenuResponse.Refresh
        end
    )
    patchSubmenu:CreateSpacer()
    for _, patch in ipairs(patchOptions) do
        patchSubmenu:CreateCheckbox(
            patch,
            function()
                return addon.Filters:IsAddedPatchSelected(patch)
            end,
            function()
                addon.Filters:SetAddedPatchEnabled(patch, not addon.Filters:IsAddedPatchSelected(patch))
                return MenuResponse.Refresh
            end
        )
    end
    -- NOTE: "Placed in House" filter disabled — Blizzard API returns numPlaced=0
    -- for all items (bug in GetCatalogEntryInfo). Re-enable when Blizzard fixes.

    rootDescription:CreateSpacer()

    -- Trackable filter submenu (post-search filter via addon.Filters)
    local trackableSubmenu = rootDescription:CreateButton(L["FILTER_TRACKABLE_HEADER"])
    for _, opt in ipairs(TRACKABLE_OPTIONS) do
        local label = L[opt.labelKey]
        trackableSubmenu:CreateRadio(
            label,
            function() return addon.Filters.trackableState == opt.key end,
            function()
                addon.Filters:SetTrackableState(opt.key)
                addon.Filters:SaveState()
            end
        )
    end

    rootDescription:CreateSpacer()

    -- Create checkboxes for special filters (with save on change)
    for _, filter in ipairs(SPECIAL_FILTERS) do
        if not filter.supported or addon[filter.supported](addon, searcher) then
            local label = L[filter.key]
            local getter = function() return searcher[filter.getter](searcher) end
            local toggler = function()
                searcher[filter.toggler](searcher)
                addon.Filters:SaveState()
            end
            rootDescription:CreateCheckbox(label, getter, toggler)
        end
    end

    -- Add tag group submenus if available
    if not self.tagGroups then return end

    rootDescription:CreateSpacer()

    -- Create submenu for each tag group
    for _, tagGroup in ipairs(self.tagGroups) do
        if tagGroup.tags and next(tagGroup.tags) then
            local groupSubmenu = rootDescription:CreateButton(tagGroup.groupName)

            -- Check All / Uncheck All buttons
            groupSubmenu:CreateButton(
                L["CHECK_ALL"],
                function()
                    searcher:SetAllInFilterTagGroup(tagGroup.groupID, true)
                    addon.Filters:SaveState()
                    return MenuResponse.Refresh
                end,
                tagGroup.groupID
            )
            groupSubmenu:CreateButton(
                L["UNCHECK_ALL"],
                function()
                    searcher:SetAllInFilterTagGroup(tagGroup.groupID, false)
                    addon.Filters:SaveState()
                    return MenuResponse.Refresh
                end,
                tagGroup.groupID
            )

            -- Sort tags by orderIndex before building menu
            local sortedTags = {}
            for _, tagInfo in pairs(tagGroup.tags) do
                if tagInfo.anyAssociatedEntries then
                    table.insert(sortedTags, tagInfo)
                end
            end
            table.sort(sortedTags, function(a, b) return a.orderIndex < b.orderIndex end)

            -- Add checkbox for each tag
            for _, tagInfo in ipairs(sortedTags) do
                groupSubmenu:CreateCheckbox(
                    tagInfo.tagName,
                    function() return searcher:GetFilterTagStatus(tagGroup.groupID, tagInfo.tagID) end,
                    function()
                        searcher:ToggleFilterTag(tagGroup.groupID, tagInfo.tagID)
                        addon.Filters:SaveState()
                    end
                )
            end
        end
    end
end

function FilterBar:ResetToDefault(options)
    options = options or {}
    local searcher = addon.catalogSearcher
    if not searcher then return end

    addon:WithSearcherBatchUpdate("ResetToDefault", function()
        -- Reset collection filters (default: show both collected and uncollected)
        addon.Filters:SetCollectionDirect(true, true)

        -- Reset wishlist-only filter (post-search filter)
        addon.Filters:SetWishlistOnly(false)

        -- Reset promo-only filter (post-search filter)
        addon.Filters:SetPromoOnly(false)

        if not options.preserveGlobalVisibility then
            addon.Filters:SetHideShopItems(false)
        end

        -- Reset vendor currency filter (post-search filter)
        addon.Filters:ClearCurrencyFilter(true)

        -- Reset added patch filter (post-search filter)
        addon.Filters:SetAllAddedPatchesEnabled(true, true)

        -- Reset trackable filter (post-search filter)
        addon.Filters:SetTrackableState("all")

        -- Reset special filters to their default values
        searcher:SetCustomizableOnly(false)
        searcher:SetAllowedIndoors(true)
        searcher:SetAllowedOutdoors(true)
        searcher:SetFirstAcquisitionBonusOnly(false)
        if addon:SupportsBuyableFilter(searcher) then searcher:SetBuyFromUIOnly(false) end

        -- Reset all tag groups to enabled
        if self.tagGroups then
            for _, tagGroup in ipairs(self.tagGroups) do
                searcher:SetAllInFilterTagGroup(tagGroup.groupID, true)
            end
        end
    end)

    -- Save the reset state
    addon.Filters:SaveState()

    addon:Debug("FilterBar reset to defaults")
end

-- Initialize after data loads
addon:RegisterInternalEvent("DATA_LOADED", function()
    FilterBar:Initialize()
end)
