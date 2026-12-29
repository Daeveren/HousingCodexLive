--[[
    Housing Codex - Data.lua
    Record builder from WoW Housing APIs
    Uses: C_HousingCatalog, HousingCatalogSearcher, C_ContentTracking
]]

local _, addon = ...

-- Fallback icon for items without valid 2D icon (model-only items)
local FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
local FALLBACK_ICON_FILE_ID = GetFileIDFromPath(FALLBACK_ICON)
local ALL_CATEGORY_ATLAS = "category-icons_all_inactive"

-- Use constant from Init.lua
local TRACKING_TYPE_DECOR = addon.CONSTANTS.TRACKING_TYPE_DECOR

-- Retry configuration for data loading
local MAX_RETRIES = 5
local RETRY_DELAYS = { 0.5, 1, 2, 4, 8 }  -- Exponential backoff in seconds
local CATALOG_BUILD_BATCH_SIZE = 250
-- Catalog lookups that may raise during one initial build before it stops and retries. A few
-- bad rows are skipped so they cannot cost the whole catalog; more means the lookup itself is
-- failing, which belongs in the retry and failure path rather than a silently partial catalog.
local MAX_SKIPPED_LOOKUP_ERRORS = 25
-- The first failed catalog lookup is reported once per session; later ones are not.
local lookupErrorReported = false

-- The UI's searcher. Published only when the initial build finishes (FinishInitialLoad),
-- so UI search and filter changes cannot reach the load's search while the catalog is
-- still being read: any results it delivered then would become decorRecords for the session.
addon.catalogSearcher = nil
-- The searcher the load owns, from creation until it is retired. Private during a load;
-- after the initial build it is the same object as addon.catalogSearcher.
local activeSearcher = nil
-- The native callback has no request ID. Keep one storage search in flight and
-- fold further ownership changes into a single follow-up. User searches win.
local storageRefresh = nil
addon.loadRetryCount = 0
addon.loadAttemptReasons = {}
addon.freshSearchTried = false
addon.loadingInProgress = false
addon.initialBuildInProgress = false
addon.loadStartTime = 0
addon.searcherGeneration = 0
addon.categoryCache = {}
addon.subcategoryCache = {}
addon.fallbackRecords = {}  -- Cache for items resolved via direct API (HiddenInCatalog)

local function IsCurrentSearcher(self, searcher, generation)
    return searcher and activeSearcher == searcher and self.searcherGeneration == generation
end

local function IsValidFileID(id)
    -- File IDs must be positive numbers; 0 and negative are invalid
    return type(id) == "number" and id > 0
end

local function IsValidTexturePath(path)
    -- Texture paths should be non-empty strings
    return type(path) == "string" and path ~= ""
end

local function IsUsableDecorTexture(icon)
    if icon == FALLBACK_ICON_FILE_ID or icon == FALLBACK_ICON then return false end
    return IsValidFileID(icon) or IsValidTexturePath(icon)
end

local function IsValidAtlas(atlas)
    -- Atlas names should be non-empty strings
    return type(atlas) == "string" and atlas ~= ""
end

local function IsSecretValue(value)
    -- issecretvalue documents a non-nilable argument; comparing a secret with nil is allowed.
    return value ~= nil and type(issecretvalue) == "function" and issecretvalue(value)
end

-- GetCatalogEntryInfoByRecordID raises "bad argument #1" for an entry type it does not accept,
-- and a 12.1.5 catalog search returned one (user report, 2026-11). Blizzard's own catalog list
-- builder handles only Decor and Room, and the addon models nothing else, so accept exactly
-- those. Secret checks come first: a secret value cannot be compared or tested. The type and
-- equality checks also reject nil.
local DECOR_ENTRY_TYPE = addon.CONSTANTS.DECOR_ENTRY_TYPE
local ROOM_ENTRY_TYPE = addon.CONSTANTS.ROOM_ENTRY_TYPE

local function HasValidCatalogRecordLookupArgs(entryType, recordID)
    if IsSecretValue(entryType) or IsSecretValue(recordID) then return false end
    if type(recordID) ~= "number" then return false end
    return entryType == DECOR_ENTRY_TYPE or entryType == ROOM_ENTRY_TYPE
end

-- Why HasValidCatalogRecordLookupArgs refused a row, for the build's debug summary.
local function GetCatalogRowSkipReason(entryType, recordID)
    if IsSecretValue(entryType) or IsSecretValue(recordID) then return "secret" end
    if type(recordID) ~= "number" then return "recordID:" .. type(recordID) end
    if type(entryType) == "number" then return "entryType:" .. entryType end
    return "entryType:" .. type(entryType)
end

-- Only the first failed lookup of a session is reported
local function ReportLookupError(message)
    if lookupErrorReported then return end
    lookupErrorReported = true
    CallErrorHandler("Catalog lookup failed: " .. message)
end

-- Protected, so a record the client rejects cannot break the initial build, an ownership
-- refresh or an on-demand resolve. A raised lookup returns nil plus a message naming the
-- record; callers that must tell it from a plain miss read the second return (the build counts
-- it, ResolveRecord does not negative-cache it). The first such error in a session is reported.
local function GetCatalogEntryInfoByRecordID(entryType, recordID)
    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogEntryInfoByRecordID then
        return nil
    end
    if not HasValidCatalogRecordLookupArgs(entryType, recordID) then
        return nil
    end
    local ok, result = pcall(C_HousingCatalog.GetCatalogEntryInfoByRecordID, entryType, recordID)
    if ok then return result end
    local message = string.format("%s (entryType %d, recordID %d)", tostring(result), entryType, recordID)
    ReportLookupError(message)
    return nil, message
end
-- Shared with the /hc inspect command in Init.lua.
addon.GetCatalogEntryInfoByRecordID = GetCatalogEntryInfoByRecordID

local function GetCatalogEntryInfoByItem(itemID)
    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogEntryInfoByItem then
        return nil
    end
    if not itemID or IsSecretValue(itemID) then
        return nil
    end
    local ok, result = pcall(C_HousingCatalog.GetCatalogEntryInfoByItem, itemID)
    if ok then return result end
    local message = string.format("%s (itemID %s)", tostring(result), tostring(itemID))
    ReportLookupError(message)
    return nil, message
end

local function GetDropItemID(recordID)
    return addon.DropDecorItemIDs and addon.DropDecorItemIDs[recordID]
end

-- Some hidden drops answer only to their item
local function GetHiddenDecorInfoByItem(recordID)
    local info, lookupError = GetCatalogEntryInfoByItem(GetDropItemID(recordID))
    if info and info.recordID and info.recordID ~= recordID then
        info = nil
    end
    return info, lookupError
end

-- Calculate total owned from all sources (placed + storage + redeemable).
-- Reads native HousingCatalogEntryInfo fields.
local function CalculateTotalOwned(info)
    return (info.totalNumPlaced or 0) + (info.totalNumStored or 0) + (info.remainingRedeemable or 0)
end

local function IsInfoCollected(info)
    if type(info) ~= "table" then return false end
    return CalculateTotalOwned(info) > 0
end
addon.IsInfoCollected = IsInfoCollected

local IsRoomRecord = addon.IsRoomRecord

-- Update a record's ownership fields from API info
local function RefreshRecordOwnership(record, info)
    record.quantity = info.totalNumStored or 0
    record.numPlaced = info.totalNumPlaced or 0
    record.remainingRedeemable = info.remainingRedeemable or 0
    record.totalOwned = CalculateTotalOwned(info)
    record.isCollected = IsInfoCollected(info)
    if addon.CONSTANTS.IS_PATCH_12_2 then
        record.firstCollectedAt = nil
        if record.isCollected then record.firstCollectedAt = info.earliestAcquiredDateTime end
    end
end

local function InvalidateFallbackRecordCaches(self)
    self.cachedAllRecordIDs = nil
    self.byWordIndexBuilt = false
end

local function CacheFallbackRecord(self, recordID, record)
    self.fallbackRecords[recordID] = record
    InvalidateFallbackRecordCaches(self)
end

local function CacheFallbackMiss(self, recordID)
    if self.dataLoaded then
        self.fallbackRecords[recordID] = false
    end
end

-- Records whose ResolveRecord lookup raised. Later calls skip the raising lookup (the item
-- fallback still runs) without negative-caching the record, until the next clear below.
local raisedFallbackLookups = {}

local function ClearFallbackMisses(self)
    for recordID, cached in pairs(self.fallbackRecords) do
        if cached == false then
            self.fallbackRecords[recordID] = nil
        end
    end
    wipe(raisedFallbackLookups)
end

local function ResetFallbackRecords(self)
    wipe(self.fallbackRecords)
    wipe(raisedFallbackLookups)
    InvalidateFallbackRecordCaches(self)
end

-- Primary-catalog decor records with an ownership refresh unresolved since a lookup raised, so
-- their collected state may be stale and the decor collected count is not trusted
-- (HasIncompleteCatalog) until a later lookup returns info; a plain nil proves nothing and keeps
-- the mark. Rooms and fallback records are not in that count. Cleared by ResetRetryCycle and
-- when a new catalog is built.
local staleOwnershipRecords = {}
-- Stale records a bulk pass has read successfully. The mark clears only once that pass rebuilds
-- the collected index, so history never trusts a count the index has not caught up with.
local pendingOwnershipRecoveries = {}

local function WipeStaleOwnership()
    wipe(staleOwnershipRecords)
    wipe(pendingOwnershipRecoveries)
end

-- deferClear: a bulk pass, whose recoveries clear in FinishStorageUpdate after the index rebuild.
local function NoteOwnershipLookup(recordID, record, info, lookupError, deferClear)
    if IsRoomRecord(record) then return end
    if lookupError then
        staleOwnershipRecords[recordID] = true
        pendingOwnershipRecoveries[recordID] = nil
    elseif info and staleOwnershipRecords[recordID] then
        if deferClear then
            pendingOwnershipRecoveries[recordID] = true
        else
            staleOwnershipRecords[recordID] = nil
            pendingOwnershipRecoveries[recordID] = nil
        end
    end
end

-- Set only while a targeted RECORD_OWNERSHIP_UPDATED fires for a record that was stale, so the
-- change it reports catches up on an earlier one rather than being a new acquisition.
local resyncRecordID = nil

-- True during that event for its record. Collection history reads it so a catch-up after a
-- failed lookup is not counted as learned today; other listeners still see the change.
function addon:IsOwnershipResync(recordID)
    return recordID ~= nil and recordID == resyncRecordID
end

local function ApplyOwnershipRecoveries()
    for recordID in pairs(pendingOwnershipRecoveries) do
        staleOwnershipRecords[recordID] = nil
    end
    wipe(pendingOwnershipRecoveries)
end

local function CountStaleOwnershipRecords()
    local count = 0
    for _ in pairs(staleOwnershipRecords) do count = count + 1 end
    return count
end

local function GetEntryIcon(info)
    -- Priority 1: iconTexture (FileAsset - number fileID or string path)
    -- Must validate because invalid values render as bright green tiles
    local iconTex = info.iconTexture
    if iconTex and IsUsableDecorTexture(iconTex) then
        return iconTex, "texture"
    end

    -- Priority 2: iconAtlas
    local iconAtlas = info.iconAtlas
    if iconAtlas and IsValidAtlas(iconAtlas) then
        return iconAtlas, "atlas"
    end

    -- Priority 3: category or subcategory icon atlas (model-only items with no flat icon)
    if info.categoryIDs and addon.GetCategoryInfo then
        for _, catID in ipairs(info.categoryIDs) do
            local catInfo = addon:GetCategoryInfo(catID)
            if catInfo and catInfo.icon and IsValidAtlas(catInfo.icon) then
                return catInfo.icon, "atlas", true
            end
        end
    end
    if info.subcategoryIDs and addon.GetSubcategoryInfo then
        for _, subID in ipairs(info.subcategoryIDs) do
            local subInfo = addon:GetSubcategoryInfo(subID)
            if subInfo and subInfo.icon and IsValidAtlas(subInfo.icon) then
                return subInfo.icon, "atlas", true
            end
        end
    end

    -- Priority 4: generic "All" category atlas (Blizzard's catalog fallback)
    if IsValidAtlas(ALL_CATEGORY_ATLAS) then
        return ALL_CATEGORY_ATLAS, "atlas", true
    end

    -- Final fallback - item has no icon data at all
    return FALLBACK_ICON, "texture", true  -- third return = isModelOnly
end

-- Shared record constructor used by both ProcessBatch and ResolveRecord
-- options.resolveTracking: query C_ContentTracking for live tracking state
local function BuildRecordFields(recordID, entryType, info, options)
    local icon, iconType, isModelOnly = GetEntryIcon(info)
    local itemID = info.itemID
    local addedPatch = recordID and addon.DecorAddedPatchByRecordID and addon.DecorAddedPatchByRecordID[recordID]

    local isTrackable, isTracking = false, false
    if options and options.resolveTracking then
        local ct = C_ContentTracking
        isTrackable = ct and TRACKING_TYPE_DECOR and ct.IsTrackable and ct.IsTrackable(TRACKING_TYPE_DECOR, recordID) or false
        isTracking  = ct and TRACKING_TYPE_DECOR and ct.IsTracking  and ct.IsTracking(TRACKING_TYPE_DECOR, recordID)  or false
    end

    local record = {
        recordID = recordID,
        entryType = entryType,
        name = info.name or "",
        icon = icon,
        iconType = iconType,
        isModelOnly = isModelOnly or false,
        categoryIDs = info.categoryIDs or {},
        subcategoryIDs = info.subcategoryIDs or {},
        size = info.size or 0,
        sizeKey = addon.CONSTANTS.HOUSING_SIZE_KEYS[info.size],
        isIndoors = info.isAllowedIndoors or false,
        isOutdoors = info.isAllowedOutdoors or false,
        canCustomize = info.canCustomize or false,
        modelAsset = info.asset,
        modelSceneID = info.uiModelSceneID,
        itemID = itemID,
        addedPatch = addedPatch,
        sourceText = info.sourceText or "",
        isTrackable = isTrackable,
        isTracking = isTracking,
    }
    RefreshRecordOwnership(record, info)
    return record
end

local function ResetRetryCycle(self)
    self.loadRetryCount = 0
    self.lastLoadFailureReason = nil
    self.loadAttemptReasons = {}
    self.freshSearchTried = false
    self.firstSearchState = nil
    self.catalogBuildStats = nil
    WipeStaleOwnership()
end

-- Drop the current searcher, published or not; its late callback fails IsCurrentSearcher
-- from here on, and the UI sees no searcher until the next load publishes one.
local function RetireSearcher(self)
    self.searcherGeneration = (self.searcherGeneration or 0) + 1
    activeSearcher = nil
    storageRefresh = nil
    self.catalogSearcher = nil
end

-- Give-up diagnostics must print even if a read fails, so a failed call shows as "error".
local function ReadForDiagnostics(fn)
    local ok, value = pcall(fn)
    return ok and tostring(value) or "error"
end

local function DescribeSearcher(searcher)
    if not searcher then return "none" end
    return string.format("running=%s items=%s results=%s",
        ReadForDiagnostics(function() return searcher:IsSearchInProgress() end),
        ReadForDiagnostics(function() return searcher:GetNumSearchItems() end),
        ReadForDiagnostics(function() return #searcher:GetCatalogSearchResults() end))
end

-- "SEARCH_TIMEOUT x6, NO_ENTRIES x1": one entry per run of identical attempt reasons.
local function SummarizeAttemptReasons(reasons)
    local parts = {}
    local previous, count = nil, 0
    local function flush()
        if previous then
            parts[#parts + 1] = previous:gsub("^LOAD_REASON_", "") .. " x" .. count
        end
    end
    for _, reason in ipairs(reasons) do
        if reason == previous then
            count = count + 1
        else
            flush()
            previous, count = reason, 1
        end
    end
    flush()
    return table.concat(parts, ", ")
end

-- "entryType:3=2, recordID:string=1", sorted, so the summary reads the same every load.
local function FormatSkipReasons(skippedByReason)
    local parts = {}
    for reason, count in pairs(skippedByReason) do
        parts[#parts + 1] = string.format("%s=%d", reason, count)
    end
    table.sort(parts)
    return table.concat(parts, ", ")
end

-- "rows=900 records=880 skipped=2(entryType:3=2) lookupErrors=1 missingDecor=1" for the last
-- build this cycle; an aborted build (too many failed lookups) is marked "aborted".
local function DescribeCatalogBuild(stats)
    if not stats then return "none" end
    local skipped = tostring(stats.skippedRows)
    if stats.skippedRows > 0 then
        skipped = skipped .. "(" .. FormatSkipReasons(stats.skippedByReason) .. ")"
    end
    return string.format("rows=%d records=%d skipped=%s lookupErrors=%d missingDecor=%d%s",
        stats.rows, stats.records, skipped, stats.lookupErrors, stats.missingDecorRecords,
        stats.aborted and " aborted" or "")
end

-- Untranslated on purpose: these are codes for a bug report, not text for the player.
function addon:GetLoadDiagnosticsText()
    local staleCount = CountStaleOwnershipRecords()
    return string.format("first[%s] last[%s] service=%s timerunning=%s npe=%s attempts[%s] build[%s]%s",
        self.firstSearchState or "none",
        DescribeSearcher(activeSearcher),
        ReadForDiagnostics(function() return C_Housing.IsHousingServiceEnabled() end),
        ReadForDiagnostics(function() return PlayerIsTimerunning() end),
        ReadForDiagnostics(function() return C_PlayerInfo.IsPlayerNPERestricted() end),
        SummarizeAttemptReasons(self.loadAttemptReasons),
        DescribeCatalogBuild(self.catalogBuildStats),
        staleCount > 0 and (" staleOwnership=" .. staleCount) or "")
end

-- True when the last build skipped catalog rows or lookups; /hc version then prints diagnostics,
-- as a neutral note unless HasCatalogLookupErrors() asks for a bug report.
function addon:HasCatalogBuildSkips()
    local stats = self.catalogBuildStats
    return stats ~= nil and (stats.skippedRows > 0 or stats.lookupErrors > 0)
end

-- True when a catalog lookup raised in the last build or a decor ownership refresh is still
-- stale, so /hc version asks for a bug report rather than only noting skipped rows.
function addon:HasCatalogLookupErrors()
    local stats = self.catalogBuildStats
    return (stats ~= nil and stats.lookupErrors > 0) or next(staleOwnershipRecords) ~= nil
end

-- True when the decor collected count cannot be trusted: the published catalog lacks decor
-- records whose lookup raised, or a decor record's ownership is unresolved since a refresh
-- lookup raised, so its collected state may be stale. Rooms and unsupported rows do not count: neither is in that count.
function addon:HasIncompleteCatalog()
    if next(staleOwnershipRecords) ~= nil then return true end
    local stats = self.catalogBuildStats
    return stats ~= nil and stats.missingDecorRecords > 0
end

-- reasonKey: locale key naming why the attempt failed (LOAD_REASON_* or ERROR_API_UNAVAILABLE).
-- The last one is kept so the failed state can say why without debug mode.
function addon:ScheduleRetry(reasonKey)
    -- Several async failure paths (search timeout, empty results, build error) can
    -- each report the SAME failed attempt. The first report owns the retry; the rest
    -- return untouched, so one attempt costs exactly one retry and duplicates never push
    -- the pending timer further out. The guard must precede the loadingInProgress reset:
    -- a late ResultsUpdatedCallback sets that flag for its batch build, and clearing it
    -- here would let the pending retry start a second, cancelling load. dataLoadFailed
    -- covers the final attempt, whose give-up branch below leaves retryTimer nil and would
    -- otherwise re-fire DATA_LOAD_FAILED. ResetLoadState() clears both, so /hc retry works.
    if self.retryTimer or self.dataLoadFailed then
        self:Debug(string.format("Attempt already accounted for, ignoring duplicate: %s", reasonKey or "unknown"))
        return
    end

    self.loadingInProgress = false
    self.loadRetryCount = self.loadRetryCount + 1
    self.lastLoadFailureReason = reasonKey
    self.loadAttemptReasons[#self.loadAttemptReasons + 1] = reasonKey or "unknown"

    if self.loadRetryCount > MAX_RETRIES then
        if reasonKey ~= "LOAD_REASON_SEARCH_TIMEOUT" or self.freshSearchTried then
            self:Debug("Max retries reached, giving up: " .. (reasonKey or "unknown"))
            self.dataLoadFailed = true
            self:FireEvent(self.Events.DATA_LOAD_FAILED)
            self:Print(self.L["ERROR_LOAD_FAILED"])
            local reasonText = self:GetLoadFailureReasonText()
            if reasonText then
                self:Print(reasonText)
            end
            -- Housing being off on this character is not a bug, so don't ask for a report.
            if reasonKey ~= "LOAD_REASON_SERVICE_DISABLED" then
                self:Print(string.format(self.L["LOAD_DIAGNOSTICS"], self:GetLoadDiagnosticsText()))
            end
            return
        end

        -- Retries share one searcher, so a search that never ends gets a single RunSearch
        -- all cycle. Try one new searcher before giving up; the count stays over the limit,
        -- so its failure gives up. This drops a search that is slow rather than stuck, which
        -- then has to finish on the new searcher. A timeout has no build running (the
        -- callback and the fallback both cancel or clear this timer before building), so
        -- retiring here cannot abandon one.
        self.freshSearchTried = true
        self.firstSearchState = DescribeSearcher(activeSearcher)
        RetireSearcher(self)
    end

    local delay = RETRY_DELAYS[self.loadRetryCount] or 8
    self:Debug(string.format("Retry %d/%d in %.1fs: %s", self.loadRetryCount, MAX_RETRIES, delay, reasonKey or "unknown"))

    self.retryTimer = C_Timer.NewTimer(delay, function()
        self.retryTimer = nil
        self:LoadData()
    end)
end

-- "Reason: <text>" for the last failed attempt, or nil when none is recorded.
function addon:GetLoadFailureReasonText()
    local reasonKey = self.lastLoadFailureReason
    if not reasonKey then return nil end
    return string.format(self.L["ERROR_LOAD_FAILED_REASON"], self.L[reasonKey])
end

function addon:LoadData()
    if self.dataLoaded then
        self:Debug("Data already loaded, skipping")
        return
    end

    if self.loadingInProgress then
        self:Debug("Load already in progress, skipping")
        return
    end

    -- A retry is already scheduled. PLAYER_ENTERING_WORLD re-fires on world transitions,
    -- so without this guard a loading screen would start an extra attempt and burn the
    -- retry allowance faster than the backoff intends.
    if self.retryTimer then
        self:Debug("Retry already pending, skipping")
        return
    end

    -- A new trigger after a give-up (a loading screen, the housing service coming back)
    -- starts a fresh cycle: a full retry allowance and a new searcher, in case the old
    -- search is stuck. Retry-timer calls never see dataLoadFailed, so a cycle in progress
    -- keeps its count, and its searcher unless ScheduleRetry retired it after timeouts.
    if self.dataLoadFailed then
        ResetRetryCycle(self)
        RetireSearcher(self)
    end
    self.dataLoadFailed = false
    self:FireEvent(self.Events.DATA_LOAD_STARTED)

    self.loadStartTime = debugprofilestop()

    -- Check API availability
    if not C_HousingCatalog or not C_HousingCatalog.CreateCatalogSearcher then
        self:ScheduleRetry("ERROR_API_UNAVAILABLE")
        return
    end

    -- Check if housing service is enabled (API may not exist in all versions)
    local serviceCheck = C_Housing and C_Housing.IsHousingServiceEnabled
    if serviceCheck and not serviceCheck() then
        self:ScheduleRetry("LOAD_REASON_SERVICE_DISABLED")
        return
    end

    local searcher = activeSearcher
    local searcherGeneration = self.searcherGeneration

    if searcher then
        -- Reuse the previous attempt's searcher. The first catalog search after login can
        -- outlast the 5 s timeout; a fresh searcher would abandon it, so on a slow client
        -- no attempt ever finished. Its callback is still bound to this generation and
        -- completes the load whenever the search returns, even after a give-up, until
        -- ScheduleRetry retires this searcher. It is still unpublished, so its parameters
        -- are the ones set below at creation.
        self.loadingInProgress = true
        if searcher.IsSearchInProgress and searcher:IsSearchInProgress() then
            self:Debug("Catalog search still running, waiting for it")
        else
            self:Debug("Re-running catalog search...")
            searcher:RunSearch()
        end
    else
        self.searcherGeneration = (self.searcherGeneration or 0) + 1
        searcherGeneration = self.searcherGeneration

        -- Create searcher
        searcher = C_HousingCatalog.CreateCatalogSearcher()
        if not searcher then
            self:ScheduleRetry("LOAD_REASON_SEARCHER_UNAVAILABLE")
            return
        end

        -- Private until FinishInitialLoad publishes it as addon.catalogSearcher.
        activeSearcher = searcher
        self.loadingInProgress = true

        -- Set up callback for when search results are ready, and turn auto-update off before
        -- setting any filter (Blizzard's HousingCatalogFrameMixin order)
        searcher:SetResultsUpdatedCallback(function()
            if not IsCurrentSearcher(self, searcher, searcherGeneration) then
                return
            end
            if self.searchTimeoutTimer then
                self.searchTimeoutTimer:Cancel()
                self.searchTimeoutTimer = nil
            end
            self:ProcessSearchResults(searcher, searcherGeneration)
        end)
        searcher:SetAutoUpdateOnParamChanges(false)

        -- Configure searcher to include all base entries (collected and uncollected)
        -- Per Blizzard's HousingCatalogFrameMixin pattern
        searcher:SetStoredOnly(false)
        searcher:SetBaseVariantOnly(true)
        searcher:SetCollected(true)
        searcher:SetUncollected(true)
        -- Set the remaining result filters explicitly rather than trusting construction
        -- defaults (values from Blizzard's HousingCatalogFiltersMixin:ResetFiltersToDefault).
        searcher:SetCustomizableOnly(false)
        searcher:SetAllowedIndoors(true)
        searcher:SetAllowedOutdoors(true)
        searcher:SetFirstAcquisitionBonusOnly(false)
        if addon:SupportsBuyableFilter(searcher) then searcher:SetBuyFromUIOnly(false) end

        -- Nil context returns ALL catalog entries (decor, rooms, fixtures, expert items).
        -- BasicDecor mode silently excludes items only available in other editor modes,
        -- reducing decorRecords and breaking counts, quest/vendor/drop lookups, and LDB totals.
        -- UI tabs filter display as needed; the record set must be complete.
        searcher:SetEditorModeContext(nil)

        -- CRITICAL: Run the search to populate results (required before GetAllSearchItems)
        self:Debug("Running catalog search...")
        searcher:RunSearch()
    end

    -- Timeout: if callback doesn't fire within 5 seconds, retry. One timer per attempt: a
    -- results callback that ran inside RunSearch can schedule a retry before this line, so an
    -- earlier attempt's timer may still be pending here. Cancel it, and let a timer act only
    -- while it is still the current handle, so a stale one can neither report this attempt as
    -- timed out nor clear its handle. If that callback already settled this attempt (loaded,
    -- started the build, or scheduled a retry), there is nothing left to time out.
    if self.searchTimeoutTimer then
        self.searchTimeoutTimer:Cancel()
        self.searchTimeoutTimer = nil
    end
    if self.dataLoaded or self.initialBuildInProgress or not self.loadingInProgress then
        return
    end
    local timeoutTimer
    timeoutTimer = C_Timer.NewTimer(5, function()
        if self.searchTimeoutTimer ~= timeoutTimer
            or not IsCurrentSearcher(self, searcher, searcherGeneration)
        then
            return
        end
        self.searchTimeoutTimer = nil
        if self.loadingInProgress and not self.dataLoaded then
            self:Debug("Search callback timeout")
            -- Try to get results synchronously as fallback. Protected for the same reason
            -- as RunBatch: an error here would leave loadingInProgress stuck true.
            local ok, results = xpcall(searcher.GetCatalogSearchResults, CallErrorHandler, searcher)
            if ok and results and #results > 0 then
                self:Debug("Timeout fallback: found " .. #results .. " results")
                self:ProcessSearchResults(searcher, searcherGeneration)
            else
                self:ScheduleRetry("LOAD_REASON_SEARCH_TIMEOUT")
            end
        end
    end)
    self.searchTimeoutTimer = timeoutTimer
end

-- A shortcut can briefly reveal Decor before selecting its actual destination.
function addon:IsDecorSearchVisible()
    local window = self.MainFrame
    return window and window:IsShown() and self.Tabs and self.Tabs:GetCurrentTab() == "DECOR"
        and (not window.openingDestinationTab or window.openingDestinationTab == "DECOR")
end

function addon:ProcessSearchResults(searcher, generation)
    searcher = searcher or activeSearcher
    if generation and not IsCurrentSearcher(self, searcher, generation) then
        return
    end

    -- The 5 s timeout fallback and the searcher's own late callback can both deliver the
    -- same search. The first delivery owns the initial build; a second would run a
    -- concurrent one that fires DATA_LOADED twice and swaps decorRecords.
    if self.initialBuildInProgress then
        self:Debug("Initial build already in progress, ignoring duplicate results")
        return
    end

    self.loadingInProgress = false

    -- Post-load results serve only the Decor grid. Reopening the window or returning to
    -- Decor will search with the current parameters; the initial catalog always builds.
    if self.dataLoaded then
        local refresh = storageRefresh
        storageRefresh = nil
        if not self.MainFrame or not self.MainFrame:IsShown() then
            self.needsGridRefresh = true
        elseif self:IsDecorSearchVisible() then
            if refresh == "rerun" then
                self:RunSearchNow("storage updated", true)
            else
                self:OnSearchResultsUpdated(searcher:GetCatalogSearchResults(), refresh ~= nil)
            end
        end
        return
    end

    -- Get search results (NOT GetAllSearchItems which returns source collection)
    local entryVariantIDs = searcher:GetCatalogSearchResults()

    -- Initial load: build all records
    if not entryVariantIDs or #entryVariantIDs == 0 then
        self:ScheduleRetry("LOAD_REASON_NO_ENTRIES")
        return
    end

    -- A reused searcher can deliver results after a give-up. Treat that build as a fresh
    -- cycle so a failure in it retries normally instead of hitting ScheduleRetry's
    -- dataLoadFailed dedupe, which would leave no retry and a stale failure reason.
    if self.dataLoadFailed then
        self.dataLoadFailed = false
        ResetRetryCycle(self)
        self:FireEvent(self.Events.DATA_LOAD_STARTED)
    end

    self:Debug("Processing " .. #entryVariantIDs .. " catalog entries")

    -- Build records in small batches. Login/reload is already busy, and doing
    -- every catalog API lookup in one callback can trip WoW's insecure script
    -- execution limit before DATA_LOADED fires.
    self.loadingInProgress = true
    self.initialBuildInProgress = true
    local records = {}
    local recordCount = 0
    local index = 1
    local total = #entryVariantIDs
    -- Distinct records whose lookup raised, so one bad record counts once toward the allowance.
    -- Maps recordID to the entry type of the failing row.
    local lookupErrors = 0
    local failedLookups = {}
    local skippedRows = 0
    local skippedByReason = {}

    -- Kept for the load diagnostics and HasIncompleteCatalog() until the next cycle starts
    -- (ResetRetryCycle). Also recorded by an aborted build, so the give-up diagnostics show it.
    local function RecordBuildStats(aborted)
        -- A record can fail on one row and build from a later row of the same record.
        local missingDecorRecords = 0
        for recordID, entryType in pairs(failedLookups) do
            if entryType == DECOR_ENTRY_TYPE and not records[recordID] then
                missingDecorRecords = missingDecorRecords + 1
            end
        end
        self.catalogBuildStats = {
            rows = total,
            records = recordCount,
            skippedRows = skippedRows,
            skippedByReason = skippedByReason,
            lookupErrors = lookupErrors,
            missingDecorRecords = missingDecorRecords,
            aborted = aborted or nil,
        }
    end

    local function FinishInitialLoad()
        self.loadingInProgress = false
        self.initialBuildInProgress = false
        self.decorRecords = records
        self.cachedAllRecordIDs = nil
        -- The new records carry fresh ownership, so no earlier refresh failure applies to them.
        WipeStaleOwnership()
        -- Before DATA_LOADED: collection history reads it from its DATA_LOADED listener.
        RecordBuildStats()

        -- Mark as loaded before the optional tracking refresh. Tracking queries
        -- touch every record too, so they should not be able to leave the UI in
        -- the startup loading state if the client is already under load.
        self.dataLoaded = true
        self.dataLoadFailed = false

        -- Publish the load's searcher to the UI before any DATA_LOADED listener runs, and
        -- give it the auto-update state MainFrame:Show() could not set while it was private.
        -- After dataLoaded, so a result delivered from here on is a search update, never a
        -- second initial build.
        self.catalogSearcher = searcher
        self:SetSearcherVisible(self.MainFrame and self.MainFrame:IsShown() or false)

        local elapsedMs = math.floor(debugprofilestop() - (self.loadStartTime or 0))
        self:Debug(string.format("Loaded %d records in %d ms", recordCount, elapsedMs))
        if skippedRows > 0 then
            self:Debug(string.format("Skipped %d unsupported catalog rows: %s",
                skippedRows, FormatSkipReasons(skippedByReason)))
        end
        if lookupErrors > 0 then
            self:Debug(string.format("Skipped %d records whose catalog lookup failed", lookupErrors))
        end

        -- A listener can retire this searcher before the deferred tracking pass starts.
        local trackingGeneration = self.searcherGeneration
        self:FireEvent(self.Events.DATA_LOADED, recordCount)

        local decorTotal = self:GetVisibleDecorRecordCount()
        local decorCollected = self:GetVisibleDecorCollectedCount()
        local collectedPct = decorTotal > 0 and (decorCollected / decorTotal * 100) or 0
        self:Print(string.format(self.L["LOADED_MESSAGE"], collectedPct))

        C_Timer.After(0, function()
            if self.dataLoaded and self.searcherGeneration == trackingGeneration then
                self:UpdateAllTrackingStatus()
            end
        end)
    end

    local RunBatch

    local function ProcessBatch()
        if generation and not IsCurrentSearcher(self, searcher, generation) then
            return
        end

        local batchEnd = math.min(index + CATALOG_BUILD_BATCH_SIZE - 1, total)
        while index <= batchEnd do
            local entryVariantID = entryVariantIDs[index]
            local entryType = entryVariantID.entryType
            local recordID = entryVariantID.recordID
            if not HasValidCatalogRecordLookupArgs(entryType, recordID) then
                skippedRows = skippedRows + 1
                local reason = GetCatalogRowSkipReason(entryType, recordID)
                skippedByReason[reason] = (skippedByReason[reason] or 0) + 1
            elseif not records[recordID] then
                -- Use recordID-based query so a dedup winner still reflects aggregate ownership;
                -- native totalNumStored/totalNumPlaced/remainingRedeemable already sum across variants.
                -- Only the lookup is protected: a bug in BuildRecordFields still stops the build.
                local info, lookupError = GetCatalogEntryInfoByRecordID(entryType, recordID)
                if lookupError and not failedLookups[recordID] then
                    failedLookups[recordID] = entryType
                    lookupErrors = lookupErrors + 1
                    if lookupErrors > MAX_SKIPPED_LOOKUP_ERRORS then
                        RecordBuildStats(true)
                        error(string.format("%d catalog lookups failed; last: %s", lookupErrors, lookupError), 0)
                    end
                end
                if info and not info.isPrefab then
                    local record = BuildRecordFields(entryVariantID.recordID, entryVariantID.entryType, info)
                    if record then
                        records[recordID] = record
                        recordCount = recordCount + 1
                    end
                end
            end
            index = index + 1
        end

        if index <= total then
            C_Timer.After(0, RunBatch)
        else
            FinishInitialLoad()
        end
    end

    -- A Lua error mid-build would otherwise leave loadingInProgress stuck true with no
    -- retry pending, so every later LoadData() skips and DATA_LOADED never fires.
    RunBatch = function()
        if xpcall(ProcessBatch, CallErrorHandler) then return end
        if self.dataLoaded or (generation and not IsCurrentSearcher(self, searcher, generation)) then
            return
        end
        -- Clear the flag here, not only in ScheduleRetry: a late results callback can
        -- rebuild while a retry is already pending, and ScheduleRetry's dedupe would
        -- then return before resetting it, so the pending LoadData() would skip.
        self.loadingInProgress = false
        self.initialBuildInProgress = false
        self:ScheduleRetry("LOAD_REASON_BUILD_ERROR")
    end

    RunBatch()
end

function addon:OnSearchResultsUpdated(entryVariantIDs, preserveView)
    local recordIDs = {}
    local seen = {}
    -- Collect unique IDs from search results
    for _, entryVariantID in ipairs(entryVariantIDs or {}) do
        local recordID = entryVariantID.recordID
        local record = self.decorRecords[recordID]
        if record and not seen[recordID] then
            seen[recordID] = true
            table.insert(recordIDs, recordID)
        end
    end

    self:Debug("Search results updated: " .. #recordIDs .. " items")
    self:FireEvent("SEARCH_RESULTS_UPDATED", recordIDs, preserveView)
end

function addon:GetCategoryInfo(categoryID)
    local cached = self.categoryCache[categoryID]
    if cached then return cached end
    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogCategoryInfo then return nil end

    local info = C_HousingCatalog.GetCatalogCategoryInfo(categoryID)
    if info then
        self.categoryCache[categoryID] = info
    end
    return info
end

function addon:GetSubcategoryInfo(subcategoryID)
    local cached = self.subcategoryCache[subcategoryID]
    if cached then return cached end
    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogSubcategoryInfo then return nil end

    local info = C_HousingCatalog.GetCatalogSubcategoryInfo(subcategoryID)
    if info then
        self.subcategoryCache[subcategoryID] = info
    end
    return info
end

function addon:GetRecord(recordID)
    local record = self.decorRecords[recordID] or self.fallbackRecords[recordID]
    return record ~= false and record or nil
end

-- Back-fill empty record.sourceText from a source index's { [decorId] = sourceText } map
-- (vendor and drop indexes). Returns how many records were filled.
function addon:EnrichRecordsSourceText(sourceTextByDecorId)
    if not sourceTextByDecorId then return 0 end

    local enriched = 0
    for decorId, sourceText in pairs(sourceTextByDecorId) do
        local primary = self.decorRecords and self.decorRecords[decorId]
        if primary and (not primary.sourceText or primary.sourceText == "") then
            primary.sourceText = sourceText
            enriched = enriched + 1
        end
        local fallback = self.fallbackRecords and self.fallbackRecords[decorId]
        if fallback and fallback ~= false and (not fallback.sourceText or fallback.sourceText == "") then
            fallback.sourceText = sourceText
            enriched = enriched + 1
        end
    end

    if enriched > 0 then
        self.byWordIndexBuilt = false
    end

    return enriched
end

-- Resolve display name for a decorId with fallback chain:
-- 1. Record name (catalog or resolved)  2. C_HousingDecor API  3. VendorItemFallback  4. Scraped DropDecorNames  5. "Decor #XXXX"
function addon:ResolveDecorName(decorId, record)
    if record and record.name and record.name ~= "" then return record.name end
    if C_HousingDecor and C_HousingDecor.GetDecorName and decorId and not IsSecretValue(decorId) then
        local name = C_HousingDecor.GetDecorName(decorId)
        if name then return name end
    end
    local vendorFallback = self.VendorItemFallback and self.VendorItemFallback[decorId]
    if vendorFallback and vendorFallback.name then return vendorFallback.name end
    local scraped = self.DropDecorNames and self.DropDecorNames[decorId]
    return scraped or string.format(self.L["DROPS_DECOR_ID"], decorId)
end

-- Resolve display icon for a decorId when no catalog record exists
function addon:ResolveDecorIcon(decorId)
    if C_HousingDecor and C_HousingDecor.GetDecorIcon and decorId and not IsSecretValue(decorId) then
        local icon = C_HousingDecor.GetDecorIcon(decorId)
        if IsUsableDecorTexture(icon) then return icon, "texture" end
    end
    local itemID = self.DropDecorItemIDs and self.DropDecorItemIDs[decorId]
    if C_Item and C_Item.GetItemIconByID and itemID and not IsSecretValue(itemID) then
        local icon = C_Item.GetItemIconByID(itemID)
        if IsUsableDecorTexture(icon) then return icon, "texture" end
    end
    return ALL_CATEGORY_ATLAS, "atlas"
end

-- Resolve a record by trying direct record and item API lookups when not in catalog search results.
-- Used for items with HiddenInCatalog flag (e.g., boss drops not yet in catalog browser).
-- Successful lookups are cached in fallbackRecords; failures are negative-cached
-- only after DATA_LOADED so early API misses remain retryable.
function addon:ResolveRecord(recordID)
    if not recordID or IsSecretValue(recordID) then return nil end

    -- Check primary records first
    local record = self.decorRecords[recordID]
    if record then return record end

    -- Check fallback cache (false = negative cache, item confirmed unresolvable)
    local cached = self.fallbackRecords[recordID]
    if cached ~= nil then return cached ~= false and cached or nil end

    -- Try direct API lookup (bypasses catalog search filter)
    local entryType = DECOR_ENTRY_TYPE
    if not HasValidCatalogRecordLookupArgs(entryType, recordID)
        or not C_HousingCatalog
        or not C_HousingCatalog.GetCatalogEntryInfoByRecordID
    then
        return nil
    end

    local info, itemLookupError
    if not raisedFallbackLookups[recordID] then
        local lookupError
        info, lookupError = GetCatalogEntryInfoByRecordID(entryType, recordID)
        if lookupError then raisedFallbackLookups[recordID] = true end
    end
    if not info then
        info, itemLookupError = GetHiddenDecorInfoByItem(recordID)
    end
    if not info then
        -- A raised lookup does not prove the record unresolvable, so it is not negative-cached:
        -- the item is tried again on the next request, a raised record lookup after the next
        -- DATA_LOADED or bulk ownership refresh.
        if not raisedFallbackLookups[recordID] and not itemLookupError then
            CacheFallbackMiss(self, recordID)
        end
        return nil
    end

    -- Prefer the API's own non-nilable identity fields over the requested fallback.
    record = BuildRecordFields(
        info.recordID or recordID,
        info.entryType or entryType,
        info,
        { resolveTracking = true })
    record.itemID = record.itemID or GetDropItemID(recordID)

    if not record.sourceText or record.sourceText == "" then
        local dropSource = self:GetDropSourceText(recordID)
        if dropSource then record.sourceText = dropSource end
    end
    if not record.sourceText or record.sourceText == "" then
        local vendorSource = self.GetVendorSourceText and self:GetVendorSourceText(recordID)
        if vendorSource then record.sourceText = vendorSource end
    end

    -- Growing fallbackRecords must invalidate the GetAllRecordIDs cache and word
    -- index. Ad-hoc ResolveRecord callers (PreviewFrame, WishlistFrame) grow
    -- this map outside the BuildCraftingIndex path.
    CacheFallbackRecord(self, recordID, record)
    self:Debug("Resolved hidden catalog item: " .. (info.name or recordID))
    return record
end

-- Safety net: stale false entries from an earlier load phase should not survive
-- DATA_LOADED, so unresolved hidden items get a fresh attempt after initialization.
addon:RegisterInternalEvent("DATA_LOADED", function()
    ClearFallbackMisses(addon)
end)

-- Count cache: invalidated by BuildCollectedIndex (full rebuild) and targeted ownership handler
addon.countCache = {}

local function IterateCollected(decorRecords, collected, isRoom, fn)
    for recordID in pairs(collected) do
        local record = decorRecords[recordID]
        if record and IsRoomRecord(record) == isRoom then
            fn(record)
        end
    end
end

-- Decor-only collected count (excludes rooms)
function addon:GetDecorCollectedCount()
    if not self.indexesBuilt then return 0 end
    if self.countCache.decorCollected ~= nil then return self.countCache.decorCollected end
    local count = 0
    IterateCollected(self.decorRecords, self.indexes.collected, false, function() count = count + 1 end)
    self.countCache.decorCollected = count
    return count
end

-- Room-only collected count
function addon:GetRoomCollectedCount()
    if not self.indexesBuilt then return 0 end
    if self.countCache.roomCollected ~= nil then return self.countCache.roomCollected end
    local count = 0
    IterateCollected(self.decorRecords, self.indexes.collected, true, function() count = count + 1 end)
    self.countCache.roomCollected = count
    return count
end

local function CountRecordsByRoom(decorRecords, isRoom)
    local count = 0
    for _, record in pairs(decorRecords) do
        if IsRoomRecord(record) == isRoom then
            count = count + 1
        end
    end
    return count
end

-- Room-only record count (total rooms in catalog)
function addon:GetRoomRecordCount()
    if not self.indexesBuilt then return 0 end
    if self.countCache.roomRecordCount ~= nil then return self.countCache.roomRecordCount end
    self.countCache.roomRecordCount = CountRecordsByRoom(self.decorRecords, true)
    return self.countCache.roomRecordCount
end

function addon:GetAllRecordIDs()
    if self.cachedAllRecordIDs then return self.cachedAllRecordIDs end
    local ids = {}
    for recordID in pairs(self.decorRecords) do
        ids[#ids + 1] = recordID
    end
    -- Include hidden-catalog items resolved into fallbackRecords; skip the
    -- `false` negative-cache sentinel that marks confirmed-unresolvable IDs.
    for recordID, record in pairs(self.fallbackRecords) do
        if record ~= false and not self.decorRecords[recordID] then
            ids[#ids + 1] = recordID
        end
    end
    self.cachedAllRecordIDs = ids
    return ids
end

function addon:UpdateAllTrackingStatus()
    if not C_ContentTracking or not TRACKING_TYPE_DECOR then return end

    local IsTrackable = C_ContentTracking.IsTrackable
    local IsTracking = C_ContentTracking.IsTracking
    if not IsTrackable and not IsTracking then return end

    local trackableCount = 0
    local trackingCount = 0
    local changed = false

    local function UpdateRecordTrackingFlags(recordID, record)
        local wasTracking, wasTrackable = record.isTracking, record.isTrackable
        if IsTrackable then
            record.isTrackable = IsTrackable(TRACKING_TYPE_DECOR, recordID) or false
            if record.isTrackable then
                trackableCount = trackableCount + 1
            end
        end

        if IsTracking then
            record.isTracking = IsTracking(TRACKING_TYPE_DECOR, recordID) or false
            if record.isTracking then
                trackingCount = trackingCount + 1
            end
        end
        changed = changed or wasTracking ~= record.isTracking or wasTrackable ~= record.isTrackable
    end

    -- Snapshot IDs, not records. A bulk update may replace a fallback between batches.
    -- Newly resolved fallbacks get their tracking flags in ResolveRecord itself.
    local generation = self.searcherGeneration
    local ids = self:GetAllRecordIDs()
    local index = 1
    local function ProcessBatch()
        if generation ~= self.searcherGeneration then return end
        local last = math.min(index + CATALOG_BUILD_BATCH_SIZE - 1, #ids)
        while index <= last do
            local recordID = ids[index]
            local record = self:GetRecord(recordID)
            if record then UpdateRecordTrackingFlags(recordID, record) end
            index = index + 1
        end
        if index <= #ids then
            C_Timer.After(0, ProcessBatch)
            return
        end
        self:Debug(string.format("Tracking status: %d trackable, %d tracking", trackableCount, trackingCount))
        if changed then self:FireEvent("TRACKING_CHANGED") end
    end
    ProcessBatch()
end

function addon:UpdateRecordTrackingStatus(recordID, isTrackedHint)
    local record = self:GetRecord(recordID)
    if not record or not C_ContentTracking or not TRACKING_TYPE_DECOR then return end

    local wasTracking, wasTrackable = record.isTracking, record.isTrackable

    if C_ContentTracking.IsTrackable then
        record.isTrackable = C_ContentTracking.IsTrackable(TRACKING_TYPE_DECOR, recordID) or false
    end

    -- Use hint if provided (from CONTENT_TRACKING_UPDATE), otherwise query API
    if isTrackedHint ~= nil then
        record.isTracking = isTrackedHint
    elseif C_ContentTracking.IsTracking then
        record.isTracking = C_ContentTracking.IsTracking(TRACKING_TYPE_DECOR, recordID) or false
    end

    local eligibilityChanged = wasTrackable ~= record.isTrackable
    if wasTracking ~= record.isTracking or eligibilityChanged then
        self:FireEvent("TRACKING_CHANGED", recordID, record.isTracking, eligibilityChanged)
    end
end

-- Check if a record is currently being tracked
function addon:IsRecordTracked(recordID)
    return C_ContentTracking
        and C_ContentTracking.IsTracking
        and TRACKING_TYPE_DECOR
        and C_ContentTracking.IsTracking(TRACKING_TYPE_DECOR, recordID)
        or false
end

-- Set super tracking for map pin auto-select
local function SetSuperTracking(recordID)
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedContent and TRACKING_TYPE_DECOR then
        C_SuperTrack.SetSuperTrackedContent(TRACKING_TYPE_DECOR, recordID)
    end
end

-- Error code to locale key mapping (hoisted for reuse)
local TRACKING_ERROR_MESSAGES = {}
if addon.CONSTANTS.TRACKING_ERROR_MAX then
    TRACKING_ERROR_MESSAGES[addon.CONSTANTS.TRACKING_ERROR_MAX] = "TRACKING_ERROR_MAX"
end
if addon.CONSTANTS.TRACKING_ERROR_UNTRACKABLE then
    TRACKING_ERROR_MESSAGES[addon.CONSTANTS.TRACKING_ERROR_UNTRACKABLE] = "TRACKING_ERROR_UNTRACKABLE"
end

-- Shared tracking toggle (used by Preview track button and Grid shift-click)
function addon:ToggleTracking(recordID)
    local record = recordID and self:GetRecord(recordID)
    if not record or not record.isTrackable then return end

    if not C_ContentTracking or not TRACKING_TYPE_DECOR then
        self:Print(self.L["ERROR_API_UNAVAILABLE"])
        return
    end

    local coloredName = "|cFF82C5FF" .. record.name .. "|r"

    -- Stop tracking if already tracked
    if self:IsRecordTracked(recordID) then
        if not C_ContentTracking.StopTracking or not self.CONSTANTS.TRACKING_STOP_MANUAL then
            self:Print(self.L["ERROR_API_UNAVAILABLE"])
            return
        end
        C_ContentTracking.StopTracking(TRACKING_TYPE_DECOR, recordID, self.CONSTANTS.TRACKING_STOP_MANUAL)
        self:Print(string.format(self.L["TRACKING_STOPPED"], coloredName))
        self:FireEvent("TRACKING_CHANGED", recordID)
        return
    end

    -- Start tracking
    if not C_ContentTracking.StartTracking then
        self:Print(self.L["ERROR_API_UNAVAILABLE"])
        return
    end
    local err = C_ContentTracking.StartTracking(TRACKING_TYPE_DECOR, recordID)

    if not err or (self.CONSTANTS.TRACKING_ERROR_ALREADY_TRACKED and err == self.CONSTANTS.TRACKING_ERROR_ALREADY_TRACKED) then
        SetSuperTracking(recordID)
        if not err then
            self:Print(string.format(self.L["TRACKING_STARTED"], coloredName))
        end
    else
        local errorKey = TRACKING_ERROR_MESSAGES[err]
        self:Print(errorKey and self.L[errorKey] or self.L["TRACKING_ERROR_GENERIC"])
    end

    self:FireEvent("TRACKING_CHANGED", recordID)
end

-- Event Handlers
addon:RegisterWoWEvent("CONTENT_TRACKING_UPDATE", function(trackingType, id, isTracked)
    if trackingType == TRACKING_TYPE_DECOR then
        addon:UpdateRecordTrackingStatus(id, isTracked)
    end
end)

addon:RegisterWoWEvent("TRACKABLE_INFO_UPDATE", function(trackingType, id)
    if trackingType == TRACKING_TYPE_DECOR then
        addon:UpdateRecordTrackingStatus(id)
    end
end)

-- Central debounced search request to coalesce rapid UI interactions
local pendingSearchTimer = nil

function addon:RequestSearch()
    storageRefresh = nil
    if pendingSearchTimer then return end  -- Coalesce rapid calls
    if not self.catalogSearcher then return end

    pendingSearchTimer = C_Timer.NewTimer(0.05, function()
        pendingSearchTimer = nil
        if self.catalogSearcher then
            self:CountDebug("search", "debounced")
            self.catalogSearcher:RunSearch()
        end
    end)
end

function addon:CancelPendingSearch()
    if pendingSearchTimer then
        pendingSearchTimer:Cancel()
        pendingSearchTimer = nil
    end
end

-- True while a search is queued or running. Typed text still waiting out its delay does not
-- count: when it equals the applied text, no search follows.
function addon:IsSearchPending()
    local searcher = self.catalogSearcher
    return pendingSearchTimer ~= nil
        or (searcher and searcher:IsSearchInProgress())
        or false
end

-- Cancel any pending debounced search and run immediately
function addon:RunSearchNow(reason, preserveView)
    -- Set before RunSearch, which may deliver results synchronously.
    storageRefresh = preserveView and self.catalogSearcher and "running" or nil
    self:CancelPendingSearch()
    if self.catalogSearcher then
        self:CountDebug("search", reason or "unknown")
        self.catalogSearcher:RunSearch()
    end
end

local function RefreshDecorAfterStorage(reason)
    if not addon:IsDecorSearchVisible() then return end
    local pending = addon:IsSearchPending()
    if storageRefresh and pending then
        storageRefresh = "rerun"
        return
    end
    -- An outstanding filter, sort or query change still needs its usual reset.
    addon:RunSearchNow(reason, not pending)
end

-- Toggle searcher auto-update on parameter changes (enable while frame visible)
function addon:SetSearcherVisible(isVisible)
    if self.catalogSearcher then
        self.catalogSearcher:SetAutoUpdateOnParamChanges(isVisible)
    end
end

-- Batch wrapper: suppresses auto-update during fn, runs one search at outermost close
-- Reentrant-safe (nested calls defer to outermost); error-safe via xpcall (no search on error)
local batchDepth = 0

function addon:WithSearcherBatchUpdate(reason, fn, deferSearch)
    batchDepth = batchDepth + 1
    if batchDepth == 1 then
        self:SetSearcherVisible(false)
    end

    local ok = xpcall(fn, CallErrorHandler)

    batchDepth = math.max(0, batchDepth - 1)
    if batchDepth > 0 then return end

    self:SetSearcherVisible(self.MainFrame and self.MainFrame:IsShown() or false)
    if not ok then return end

    if deferSearch then
        -- A tab or window search in this frame consumes the queued request.
        self:RequestSearch()
    else
        self:RunSearchNow(reason)
    end
end

-- Set when a storage event lands while the initial build is reading ownership across
-- frames; the DATA_LOADED listener below replays it as one bulk refresh.
local storageUpdatePendingDuringLoad = false

-- Single-entry storage update (direct record update following Blizzard's pattern)
addon:RegisterWoWEvent("HOUSING_STORAGE_ENTRY_UPDATED", function(entryVariantID)
    if not addon.dataLoaded then
        if addon.loadingInProgress then storageUpdatePendingDuringLoad = true end
        return
    end
    if not entryVariantID then return end

    local entryType = entryVariantID.entryType
    local recordID = entryVariantID.recordID
    if not HasValidCatalogRecordLookupArgs(entryType, recordID) then return end

    local record = addon.decorRecords[recordID]
    local isFallback = false

    if not record then
        -- Check fallback records (hidden-catalog items resolved via ResolveRecord)
        record = addon.fallbackRecords[recordID]
        if not record then return end
        isFallback = true
    end

    -- Use recordID-based query so the returned info reflects the best owned stack
    -- when a recordID has multiple entryVariantIDs (e.g. dyed and base variants).
    local info, lookupError = GetCatalogEntryInfoByRecordID(entryType, recordID)
    -- Read before the lookup result can clear it: a change on a stale record is a catch-up.
    local wasStale = not isFallback and staleOwnershipRecords[recordID] == true
    -- Fallback records are outside decorRecords, so outside the decor collected count.
    -- A recovery clears at once: the index patch below brings the count up to date.
    if not isFallback then
        NoteOwnershipLookup(recordID, record, info, lookupError)
    elseif not info and not lookupError then
        info = GetHiddenDecorInfoByItem(recordID)
    end
    if not info then
        if lookupError then
            addon:Debug("Storage entry lookup failed, ownership kept: " .. tostring(recordID))
        end
        return
    end

    addon:Debug("Storage entry updated" .. (isFallback and " (fallback)" or "") .. ": " .. tostring(recordID))
    addon:CountDebug("ownership", "targeted")

    local wasCollected = record.isCollected
    RefreshRecordOwnership(record, info)
    local collectionStateChanged = (record.isCollected ~= wasCollected)

    -- Fallback items skip the collected index patch and count cache wipe (excluded by design)
    if not isFallback then
        -- O(1) index patch for the single updated record (avoids full BuildCollectedIndex rebuild)
        if addon.indexesBuilt and addon.indexes and addon.indexes.collected and collectionStateChanged then
            if record.isCollected then
                addon.indexes.collected[recordID] = true
            else
                addon.indexes.collected[recordID] = nil
            end
        end

        -- Extra copies affect quantity, not membership. Recovery remains conservative.
        if collectionStateChanged or wasStale then
            wipe(addon.countCache)
        else
            addon.countCache.visibleTotalDecorOwned = nil
        end
    end

    -- Listeners run synchronously (and under xpcall), so the resync flag covers exactly this event.
    resyncRecordID = wasStale and recordID or nil
    addon:FireEvent("RECORD_OWNERSHIP_UPDATED", recordID, collectionStateChanged, "targeted")
    resyncRecordID = nil
    if collectionStateChanged then
        RefreshDecorAfterStorage("ownership changed")
    end
end)

local storageUpdateTimer = nil
local storageUpdateGeneration = 0

-- Looks a hidden record up again with all its details. The old one stays when the game does
-- not answer: many are resolved only once, at load, and would drop out of search. A record the
-- catalog holds by now loses its hidden copy.
local function RefreshHiddenRecord(recordID)
    local known = addon.fallbackRecords[recordID]
    addon.fallbackRecords[recordID] = nil
    local record = addon:ResolveRecord(recordID)
    if not record or raisedFallbackLookups[recordID] then
        addon.fallbackRecords[recordID] = known
    else
        record.itemID = record.itemID or known.itemID
    end
end

local function ProcessStorageUpdate(generation)
    storageUpdateTimer = nil
    if not addon.dataLoaded or generation ~= storageUpdateGeneration then return end
    addon:CountDebug("ownership", "bulk")

    -- Lookups that found nothing may try again
    ClearFallbackMisses(addon)
    addon.craftingIndexBuilt = false

    local records = addon.decorRecords
    local recordID = nil
    -- A list, because the refresh changes fallbackRecords
    local hiddenIDs = {}
    for hiddenID in pairs(addon.fallbackRecords) do
        hiddenIDs[#hiddenIDs + 1] = hiddenID
    end
    local hiddenIndex = 0

    local function FinishStorageUpdate()
        if generation ~= storageUpdateGeneration or records ~= addon.decorRecords then return end

        -- ALWAYS: Lightweight collected index rebuild (needed by LDB, merchant overlay)
        addon:BuildCollectedIndex()

        -- Only now does the collected count include the records this pass recovered.
        ApplyOwnershipRecoveries()
        local staleCount = CountStaleOwnershipRecords()
        if staleCount > 0 then
            addon:Debug(string.format("Ownership lookups failed for %d decor records; collected count untrusted", staleCount))
        end

        -- ALWAYS: Rebuild the crafting index, which looks up hidden recipes that were
        -- not found before.
        addon.craftingIndexBuilt = false
        addon:BuildCraftingIndex()

        -- ALWAYS: Fire ownership event (needed by LDB, WishlistFrame, QuestsTab, AchievementsTab)
        addon:FireEvent("RECORD_OWNERSHIP_UPDATED", nil, true, "bulk")

        -- Recheck the destination after the last batch. Other tabs refresh through
        -- the ownership event above and Decor will search when selected.
        if not addon.MainFrame or not addon.MainFrame:IsShown() then
            addon.needsFullRefresh = true
        end
        RefreshDecorAfterStorage("storage updated")
    end

    local function ProcessBatch()
        if generation ~= storageUpdateGeneration or records ~= addon.decorRecords or not addon.dataLoaded then
            return
        end

        local processed = 0
        while processed < CATALOG_BUILD_BATCH_SIZE do
            local record
            if hiddenIndex == 0 then
                recordID, record = next(records, recordID)
            end
            if recordID ~= nil then
                -- Use per-record entryType so both Decor (1) and Room (2) records refresh correctly.
                local info, lookupError = GetCatalogEntryInfoByRecordID(record.entryType, record.recordID)
                NoteOwnershipLookup(recordID, record, info, lookupError, true)
                if info then
                    RefreshRecordOwnership(record, info)
                end
            else
                hiddenIndex = hiddenIndex + 1
                local hiddenID = hiddenIDs[hiddenIndex]
                if not hiddenID then
                    FinishStorageUpdate()
                    return
                end
                RefreshHiddenRecord(hiddenID)
            end
            processed = processed + 1
        end

        C_Timer.After(0, ProcessBatch)
    end

    ProcessBatch()
end

local function ScheduleStorageUpdate()
    storageUpdateGeneration = storageUpdateGeneration + 1
    local generation = storageUpdateGeneration
    if storageUpdateTimer then
        storageUpdateTimer:Cancel()
    end
    storageUpdateTimer = C_Timer.NewTimer(addon.CONSTANTS.TIMER.STORAGE_UPDATE_DEBOUNCE, function()
        ProcessStorageUpdate(generation)
    end)
end

-- Bulk storage update (refresh record data and re-run searcher)
addon:RegisterWoWEvent("HOUSING_STORAGE_UPDATED", function()
    if not addon.dataLoaded then
        if addon.loadingInProgress then storageUpdatePendingDuringLoad = true end
        return
    end
    ScheduleStorageUpdate()
end)

addon:RegisterInternalEvent("DATA_LOADED", function()
    if not storageUpdatePendingDuringLoad then return end
    storageUpdatePendingDuringLoad = false
    ScheduleStorageUpdate()
end)

-- Reset load state for /hc retry recovery (clears stuck guards and stale refs)
function addon:ResetLoadState()
    RetireSearcher(self)
    storageUpdateGeneration = storageUpdateGeneration + 1
    storageUpdatePendingDuringLoad = false
    ResetRetryCycle(self)
    self.dataLoadFailed = false
    if self.searchTimeoutTimer then
        self.searchTimeoutTimer:Cancel()
        self.searchTimeoutTimer = nil
    end
    if self.retryTimer then
        self.retryTimer:Cancel()
        self.retryTimer = nil
    end
    if storageUpdateTimer then
        storageUpdateTimer:Cancel()
        storageUpdateTimer = nil
    end
    if self.CancelPendingSearch then
        self:CancelPendingSearch()
    end
    self.loadingInProgress = false
    -- A build abandoned by the generation bump stops without clearing its flag; left set,
    -- it would make the new cycle ignore its own results.
    self.initialBuildInProgress = false
    ResetFallbackRecords(self)
    self:Debug("Load state reset for retry")
end

-- Housing availability can change at runtime (no payload; re-read the getter, as the
-- micro menu does). Restart a load that already gave up; a load still retrying picks the
-- change up on its next attempt. LoadData() treats this as a fresh cycle.
addon:RegisterWoWEvent("HOUSING_SERVICES_AVAILABILITY_UPDATED", function()
    if addon.dataLoaded or not addon.dataLoadFailed then return end
    local serviceCheck = C_Housing and C_Housing.IsHousingServiceEnabled
    if serviceCheck and not serviceCheck() then return end
    addon:Debug("Housing service available again, restarting data load")
    addon:LoadData()
end)

-- Cache invalidation for categories (fired by Init.lua from WoW events)
addon:RegisterInternalEvent("CATEGORY_CACHE_INVALIDATED", function(categoryID)
    if addon.categoryCache and categoryID then
        addon.categoryCache[categoryID] = nil
        addon:Debug("Category cache invalidated: " .. tostring(categoryID))
    end
end)

addon:RegisterInternalEvent("SUBCATEGORY_CACHE_INVALIDATED", function(subcategoryID)
    if addon.subcategoryCache and subcategoryID then
        addon.subcategoryCache[subcategoryID] = nil
        addon:Debug("Subcategory cache invalidated: " .. tostring(subcategoryID))
    end
end)
