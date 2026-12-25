--[[
    Housing Codex - DropIndex.lua
    Drop-to-decor index building and hierarchy management.
    Data is flat: category → list of sources (no zone/expansion hierarchy).
    WowDB provides source names (boss names, event names) but not NPC IDs or zones.
]]

local _, addon = ...
local L = addon.L
local SOURCE_PREFIX_COLOR = addon.CONSTANTS.SOURCE_PREFIX_COLOR
local COLOR_RESET = addon.CONSTANTS.COLOR_RESET

-- Source category display info
local SOURCE_CATEGORY_INFO = {
    ["drop"] = {
        icon = "Interface\\Icons\\INV_Misc_Bag_10_Blue",
        labelKey = "DROPS_CATEGORY_DROP",
        order = 1,
    },
    ["encounter"] = {
        icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
        labelKey = "DROPS_CATEGORY_ENCOUNTER",
        order = 2,
    },
    ["treasure"] = {
        icon = "Interface\\Icons\\INV_Misc_TreasureChest04a",
        labelKey = "DROPS_CATEGORY_TREASURE",
        order = 3,
    },
    ["endeavor"] = {
        icon = "Interface\\Icons\\INV_Misc_Coin_17",
        labelKey = "DROPS_CATEGORY_ENDEAVOR",
        order = 4,
    },
    ["shop"] = {
        icon = "Interface\\Icons\\INV_Misc_Coin_17",
        labelKey = "DROPS_CATEGORY_SHOP",
        order = 5,
    },
    ["talebound"] = {
        icon = "Interface\\Icons\\INV_Misc_Coin_17",
        labelKey = "DROPS_CATEGORY_TALEBOUND",
        order = 6,
    },
}

local SOURCE_TEXT_PRIORITY = {
    ["encounter"] = 1,
    ["treasure"] = 2,
    ["endeavor"] = 3,
    ["talebound"] = 4,
    ["drop"] = 5,
    ["shop"] = 6,
}

-- Runtime data structures
-- dropHierarchy[category] = { sources = { { sourceName, sourceCategory, decorIds } } }
addon.dropHierarchy = {}
addon.dropPriceSources = {}
addon.dropIndexBuilt = false
addon.dropSourceLookupBuilt = false
addon.dropCategoryProgressCache = {}
addon.dropUniqueProgressCache = nil

function addon:GetSourceCategoryInfo(category)
    return SOURCE_CATEGORY_INFO[category]
end

local function FormatDropSourceText(category, sourceName)
    local displayName = addon:GetLocalizedSourceName(sourceName) or sourceName
    if not displayName then return nil end
    if category == "talebound" then return displayName end

    local categoryInfo = SOURCE_CATEGORY_INFO[category]
    local label = categoryInfo and categoryInfo.labelKey and L[categoryInfo.labelKey]
    if label and label ~= "" then
        return SOURCE_PREFIX_COLOR .. label .. L["LABEL_SEPARATOR"] .. COLOR_RESET .. displayName
    end

    return displayName
end

-- Build a flat decorId → localized source-name reverse lookup from DropSourceData.
-- Runs eagerly on DATA_LOADED so ResolveRecord can backfill sourceText on hidden items
-- even before the DropsTab/ProgressTab hierarchy is ever built.
function addon:BuildDropSourceLookup()
    if not self.DropSourceData then return end
    if self.dropSourceLookupBuilt then return end
    self.decorDropSourceText = self.decorDropSourceText or {}
    wipe(self.decorDropSourceText)
    wipe(self.dropPriceSources)
    local sourceTextPriority = {}
    for category, sources in pairs(self.DropSourceData) do
        for _, sourceData in ipairs(sources) do
            local sourceText = FormatDropSourceText(category, sourceData.sourceName)
            if sourceText then
                local priority = SOURCE_TEXT_PRIORITY[category] or 99
                for _, decorId in ipairs(sourceData.decorIds or {}) do
                    if sourceData.itemCosts and sourceData.itemCosts[decorId] then
                        self.dropPriceSources[decorId] = sourceData
                    end
                    if not sourceTextPriority[decorId] or priority < sourceTextPriority[decorId] then
                        self.decorDropSourceText[decorId] = sourceText
                        sourceTextPriority[decorId] = priority
                    end
                end
            end
        end
    end
    self.dropSourceLookupBuilt = true
end

function addon:GetDropSourceText(decorId)
    return self.decorDropSourceText and self.decorDropSourceText[decorId]
end

-- Resolve the currency at display time. Keep native links and the search index intact.
function addon:WithDropPrice(decorId, sourceText)
    local source = self.dropPriceSources[decorId]
    if not source then return sourceText end
    if not sourceText or sourceText == "" then
        sourceText = self:GetLocalizedSourceName(source.sourceName)
    end
    local price = source.itemCosts[decorId] .. " " .. self:GetLocalizedCurrencyName(source.currencyName)
    if sourceText:find(price, 1, true) then return sourceText end
    return sourceText .. "\n" .. price
end

local function ResolvePricedDrops()
    if not addon.dataLoaded then return end
    for decorId in pairs(addon.dropPriceSources) do
        addon:ResolveRecord(decorId)
    end
end

function addon:ResolveDropShopRecords()
    if not self.dataLoaded or not self.DropSourceData then return 0 end

    local resolved = 0
    local seen = {}
    for category, sources in pairs(self.DropSourceData) do
        if strlower(tostring(category or "")) == "shop" then
            for _, sourceData in ipairs(sources or {}) do
                for _, decorId in ipairs(sourceData.decorIds or {}) do
                    if decorId and not seen[decorId] then
                        seen[decorId] = true
                        if self:ResolveRecord(decorId) then
                            resolved = resolved + 1
                        end
                    end
                end
            end
        end
    end

    if resolved > 0 then
        self.byWordIndexBuilt = false
        self.cachedAllRecordIDs = nil
    end

    return resolved
end

function addon:EnrichDropSourceText()
    return self:EnrichRecordsSourceText(self.decorDropSourceText)
end

function addon:BuildDropIndex()
    if not self.DropSourceData then
        self:Debug("Cannot build drop index: DropSourceData not loaded")
        return
    end

    if not self.dataLoaded then
        self:Debug("Deferring BuildDropIndex: data not loaded yet")
        return
    end

    local startTime = debugprofilestop()

    self:BuildDropSourceLookup()
    wipe(self.dropHierarchy)
    wipe(self.dropCategoryProgressCache)
    self.dropUniqueProgressCache = nil

    local sourceCount, decorCount = 0, 0

    for category, sources in pairs(self.DropSourceData) do
        self.dropHierarchy[category] = { sources = {} }

        for _, sourceData in ipairs(sources) do
            local entry = {
                sourceName = sourceData.sourceName or L["UNKNOWN"],
                sourceCategory = category,
                decorIds = sourceData.decorIds or {},
                currencyName = sourceData.currencyName,
                itemCosts = sourceData.itemCosts,
            }

            table.insert(self.dropHierarchy[category].sources, entry)
            sourceCount = sourceCount + 1
            decorCount = decorCount + #entry.decorIds
        end

        -- Sort sources alphabetically within each category
        self:SortByName(self.dropHierarchy[category].sources,
            function(source) return addon:GetLocalizedSourceName(source.sourceName) end,
            function(source) return source.sourceName end)

        -- Remove empty categories after filtering
        if #self.dropHierarchy[category].sources == 0 then
            self.dropHierarchy[category] = nil
        end
    end

    local enriched = self:EnrichDropSourceText()

    self.dropIndexBuilt = true
    self:InvalidateProgressCache()

    self:Debug(string.format("Built drop index: %d sources, %d decor items (%d sourceText enriched) in %d ms",
        sourceCount, decorCount, enriched, math.floor(debugprofilestop() - startTime)))
end

function addon:GetSortedDropCategories()
    local categories = {}
    for category in pairs(self.dropHierarchy) do
        table.insert(categories, category)
    end
    table.sort(categories, function(a, b)
        local aInfo = SOURCE_CATEGORY_INFO[a]
        local bInfo = SOURCE_CATEGORY_INFO[b]
        return (aInfo and aInfo.order or 99) < (bInfo and bInfo.order or 99)
    end)
    return categories
end

function addon:GetDropsForCategory(category)
    local catData = self.dropHierarchy[category]
    return catData and catData.sources or {}
end

function addon:GetDropCategoryCollectionProgress(category)
    local cached = self.dropCategoryProgressCache[category]
    if cached then return cached.owned, cached.total end

    local owned, total = self:CountOwnedInSources(self:GetDropsForCategory(category))
    self.dropCategoryProgressCache[category] = { owned = owned, total = total }
    return owned, total
end

function addon:GetDropUniqueCollectionProgress()
    local cached = self.dropUniqueProgressCache
    if cached then return cached.owned, cached.total end

    local owned, total = 0, 0
    local seen = {}
    for _, category in ipairs(self:GetSortedDropCategories()) do
        local catOwned, catTotal = self:CountOwnedInSources(self:GetDropsForCategory(category), seen)
        owned = owned + catOwned
        total = total + catTotal
    end

    self.dropUniqueProgressCache = { owned = owned, total = total }
    return owned, total
end

function addon:GetDropCount()
    local count = 0
    for _, catData in pairs(self.dropHierarchy) do
        count = count + #catData.sources
    end
    return count
end

--------------------------------------------------------------------------------
-- Event Handlers
--------------------------------------------------------------------------------

addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(_, _, updateKind)
    wipe(addon.dropCategoryProgressCache)
    addon.dropUniqueProgressCache = nil
    -- A storage refresh lets lookups that found nothing try again.
    if updateKind == "bulk" then
        addon:ResolveDropShopRecords()
        ResolvePricedDrops()
    end
end)

-- Where boss names come from the client (Locales/GameStrings.lua), it may not know them yet when
-- this file loads. Builds the source texts again and replaces the ones records already copied.
local function RefreshJournalSourceTexts()
    local previous = addon.decorDropSourceText or {}
    addon.decorDropSourceText = {}
    addon.dropSourceLookupBuilt = false
    addon:BuildDropSourceLookup()
    for decorId, oldText in pairs(previous) do
        local newText = addon.decorDropSourceText[decorId]
        for _, record in ipairs({ addon.decorRecords[decorId] or {}, addon.fallbackRecords[decorId] or {} }) do
            if record.sourceText == oldText and newText ~= oldText then
                record.sourceText = newText
                addon.byWordIndexBuilt = false
            end
        end
    end
end

addon:RegisterInternalEvent("DATA_LOADED", function()
    if addon.GetJournalSourceName then RefreshJournalSourceTexts() end
    addon:BuildDropSourceLookup()
    addon:ResolveDropShopRecords()
    ResolvePricedDrops()
    addon:EnrichDropSourceText()
end)

-- Build reverse lookup at module parse time so ResolveRecord can backfill hidden-item
-- sourceText from the very first tab render — including races where the saved tab is
-- PvP/Vendors and the user opens /hc within the PLAYER_ENTERING_WORLD 0.5s window
-- before LoadData fires. DropSourceData is static and loaded by DropData.lua, which
-- precedes DropIndex.lua in the .toc.
if addon.DropSourceData then
    addon:BuildDropSourceLookup()
end
