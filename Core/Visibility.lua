--[[
    Housing Codex - Visibility.lua
    Shared item visibility state for user-hidden decor and shop filtering.
]]

local _, addon = ...

local IsRoomRecord = addon.IsRoomRecord

addon.ShopDecorIds = addon.ShopDecorIds or {}
addon.shopDecorLookupBuilt = false

local SHOP_CURRENCY_TOKENS = {
    ["hearthsteel"] = true,
}

local function NormalizeDecorID(recordID)
    local id = tonumber(recordID)
    return id and id > 0 and id or nil
end

local function MarkDecorSet(target, decorIds)
    for _, decorId in ipairs(decorIds or {}) do
        local id = NormalizeDecorID(decorId)
        if id then target[id] = true end
    end
end

local function MarkDropShopSources(target)
    local dropData = addon.DropSourceData
    if not dropData then return end

    for category, sources in pairs(dropData) do
        local isShopCategory = strlower(tostring(category or "")) == "shop"
        for _, sourceData in ipairs(sources or {}) do
            -- Only curated Shop membership counts. Talebound uses earned currency.
            if isShopCategory then
                MarkDecorSet(target, sourceData.decorIds)
            end
        end
    end
end

-- Vendor rows carry real cost metadata, so currency-based shop classification
-- remains valid here even though the equivalent drop-source branch was removed.
local function IsShopCurrency(currencyName)
    if type(currencyName) ~= "string" then return false end
    return SHOP_CURRENCY_TOKENS[strlower(strtrim(currencyName))] == true
end

local function MarkVendorShopSources(target)
    if not addon.vendorIndexBuilt and addon.BuildVendorIndex then
        addon:BuildVendorIndex()
    end
    if not addon.vendorIndexBuilt then return end

    for _, expansionData in pairs(addon.vendorHierarchy or {}) do
        for _, vendors in pairs(expansionData.zones or {}) do
            for _, vendor in ipairs(vendors or {}) do
                for _, decorId in ipairs(vendor.decorIds or {}) do
                    if addon:VendorDecorHasCurrencyMatching(vendor, decorId, IsShopCurrency) then
                        target[decorId] = true
                    end
                end
            end
        end
    end
end

function addon:BuildShopDecorLookup()
    wipe(self.ShopDecorIds)
    MarkDropShopSources(self.ShopDecorIds)
    MarkVendorShopSources(self.ShopDecorIds)
    self.shopDecorLookupBuilt = true
end

function addon:EnsureShopDecorLookup()
    if self.shopDecorLookupBuilt then return end
    if not self.DropSourceData and not self.VendorSourceData then return end
    self:BuildShopDecorLookup()
end

function addon:IsShopDecor(recordID)
    local id = NormalizeDecorID(recordID)
    if not id then return false end
    self:EnsureShopDecorLookup()
    return self.ShopDecorIds and self.ShopDecorIds[id] == true
end

function addon:IsDecorHidden(recordID)
    local id = NormalizeDecorID(recordID)
    local hidden = self.db and self.db.hiddenDecor
    return id ~= nil and type(hidden) == "table" and hidden[id] == true
end

function addon:GetHiddenDecorIDs()
    local hidden = self.db and self.db.hiddenDecor
    local ids = {}
    if type(hidden) == "table" then
        for recordID, isHidden in pairs(hidden) do
            local id = NormalizeDecorID(recordID)
            if id and isHidden == true then
                ids[#ids + 1] = id
            end
        end
    end
    self:SortByName(ids,
        function(id) return self:ResolveDecorName(id, self:GetRecord(id)) end,
        function(id) return id end)
    return ids
end

-- These caches count distinct collected items. A second copy changes none of them.
local function InvalidateCollectionProgress(self)
    if self.InvalidateProgressCache then self:InvalidateProgressCache() end
    if self.dropCategoryProgressCache then wipe(self.dropCategoryProgressCache) end
    self.dropUniqueProgressCache = nil
    if self.craftingProgressCache then wipe(self.craftingProgressCache) end
    if self.pvpCategoryProgressCache then wipe(self.pvpCategoryProgressCache) end
    if self.renownProgressCache then wipe(self.renownProgressCache) end
    if self.renownExpansionProgressCache then wipe(self.renownExpansionProgressCache) end
    if self.vendorExpansionProgressCache then wipe(self.vendorExpansionProgressCache) end
    if self.vendorZoneProgressCache then wipe(self.vendorZoneProgressCache) end
    self.vendorUniqueProgressCache = nil
end

addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(recordID, collectionStateChanged, updateKind)
    if updateKind == "targeted" and recordID and collectionStateChanged == false
        and not addon:IsOwnershipResync(recordID) then return end
    InvalidateCollectionProgress(addon)
end)

function addon:InvalidateDecorVisibilityCaches()
    if self.countCache then wipe(self.countCache) end
    InvalidateCollectionProgress(self)
    if self.InvalidateVendorPinCache then self:InvalidateVendorPinCache() end
    if self.InvalidateZoneDecorCache then
        self:InvalidateZoneDecorCache()
        self:FireEvent(self.Events.ZONE_DECOR_CACHE_INVALIDATED)
    end
end

function addon:NotifyDecorVisibilityChanged(recordID, reason)
    self:InvalidateDecorVisibilityCaches()
    self:FireEvent(self.Events.DECOR_VISIBILITY_CHANGED, recordID, reason)
end

function addon:SetDecorHidden(recordID, hidden)
    local id = NormalizeDecorID(recordID)
    if not id or not self.db then return false end

    self.db.hiddenDecor = self.db.hiddenDecor or {}
    local wasHidden = self.db.hiddenDecor[id] == true
    local shouldHide = hidden == true
    if wasHidden == shouldHide then return false end

    self.db.hiddenDecor[id] = shouldHide or nil
    self:NotifyDecorVisibilityChanged(id, shouldHide and "hidden" or "unhidden")
    return true
end

function addon:GetHiddenDecorCount()
    local hidden = self.db and self.db.hiddenDecor
    if type(hidden) ~= "table" then return 0 end
    local count = 0
    for _, isHidden in pairs(hidden) do
        if isHidden == true then count = count + 1 end
    end
    return count
end

function addon:ClearHiddenDecor()
    if not self.db or type(self.db.hiddenDecor) ~= "table" or not next(self.db.hiddenDecor) then
        return false
    end
    wipe(self.db.hiddenDecor)
    self:NotifyDecorVisibilityChanged(nil, "hidden-cleared")
    return true
end

function addon:ShouldDisplayDecor(recordID, record)
    local id = NormalizeDecorID(recordID or (record and record.recordID))
    if not id then return false end
    if self:IsDecorHidden(id) then return false end
    if self.Filters and self.Filters.hideShopItems and self:IsShopDecor(id) then return false end
    return true
end

function addon:FilterVisibleDecorIds(decorIds)
    local visible = {}
    for _, decorId in ipairs(decorIds or {}) do
        if self:ShouldDisplayDecor(decorId) then
            visible[#visible + 1] = decorId
        end
    end
    return visible
end

-- Owned/total over one { [recordID] = ... } set, counting only displayable decor.
-- `seen` (optional) skips and marks recordIDs so several sets can be counted without duplicates.
function addon:CountOwnedInRecordSet(records, seen)
    local owned, total = 0, 0
    for recordID in pairs(records) do
        if not (seen and seen[recordID]) and self:ShouldDisplayDecor(recordID) then
            if seen then seen[recordID] = true end
            total = total + 1
            local record = self:GetRecord(recordID)
            if record and record.isCollected then
                owned = owned + 1
            end
        end
    end
    return owned, total
end

-- Owned/total over the decorIds of a list of sources, counting only displayable decor and
-- each decor once. Pass one `seen` table to several calls to count across all of them.
-- Unlike CountOwnedInRecordSet it resolves decor the catalog has not loaded yet.
function addon:CountOwnedInSources(sources, seen)
    seen = seen or {}
    local owned, total = 0, 0
    for _, source in ipairs(sources) do
        for _, decorId in ipairs(source.decorIds or {}) do
            if not seen[decorId] and self:ShouldDisplayDecor(decorId) then
                seen[decorId] = true
                total = total + 1
                if self:IsDecorCollected(decorId) then
                    owned = owned + 1
                end
            end
        end
    end
    return owned, total
end

-- Owned/total across every record set of a source index, each recordID counted once.
function addon:CountOwnedInRecordIndex(index)
    local owned, total = 0, 0
    local seen = {}
    for _, records in pairs(index) do
        local setOwned, setTotal = self:CountOwnedInRecordSet(records, seen)
        owned = owned + setOwned
        total = total + setTotal
    end
    return owned, total
end

local function CountVisibleRecords(owner, collectedOnly, decorOnly, includeQuantity)
    if not owner.indexesBuilt then return 0 end
    local count = 0
    for recordID, record in pairs(owner.decorRecords or {}) do
        if owner:ShouldDisplayDecor(recordID, record)
            and (not decorOnly or not IsRoomRecord(record))
            and (not collectedOnly or record.isCollected) then
            if includeQuantity then
                count = count + (record.totalOwned or 0)
            else
                count = count + 1
            end
        end
    end
    return count
end

local function GetCountCache(owner)
    owner.countCache = owner.countCache or {}
    return owner.countCache
end

function addon:GetVisibleRecordCount()
    if not self.indexesBuilt then return 0 end
    local cache = GetCountCache(self)
    if cache.visibleRecordCount ~= nil then return cache.visibleRecordCount end
    cache.visibleRecordCount = CountVisibleRecords(self, false, false, false)
    return cache.visibleRecordCount
end

function addon:GetVisibleDecorCollectedCount()
    if not self.indexesBuilt then return 0 end
    local cache = GetCountCache(self)
    if cache.visibleDecorCollected ~= nil then return cache.visibleDecorCollected end
    cache.visibleDecorCollected = CountVisibleRecords(self, true, true, false)
    return cache.visibleDecorCollected
end

function addon:GetVisibleDecorRecordCount()
    if not self.indexesBuilt then return 0 end
    local cache = GetCountCache(self)
    if cache.visibleDecorRecordCount ~= nil then return cache.visibleDecorRecordCount end
    cache.visibleDecorRecordCount = CountVisibleRecords(self, false, true, false)
    return cache.visibleDecorRecordCount
end

function addon:GetVisibleTotalDecorOwnedCount()
    if not self.indexesBuilt then return 0 end
    local cache = GetCountCache(self)
    if cache.visibleTotalDecorOwned ~= nil then return cache.visibleTotalDecorOwned end
    cache.visibleTotalDecorOwned = CountVisibleRecords(self, true, true, true)
    return cache.visibleTotalDecorOwned
end

addon:RegisterInternalEvent("DATA_LOADED", function()
    addon.shopDecorLookupBuilt = false
    addon:BuildShopDecorLookup()
end)
