--[[
    Housing Codex - CollectionHistory.lua
    Daily collection snapshots for the Progress sidebar sparkline.
]]

local _, addon = ...

local SECONDS_PER_DAY = 86400
local HISTORY_METRIC = "decorCollected"
-- Pickups not yet in a saved row, kept while the count cannot be trusted: [recordID] = reset day
local pendingPickups = {}
local writtenHistory -- the table last saved here, so already clean
local chartCache -- one read-only view, never stored in SavedVariables
local lastLiveCount -- the live count as last read, kept up to date by pickups; nil when unknown
local historyChanged -- saved rows changed since listeners were last told
local IsRoomRecord = addon.IsRoomRecord

local function IsCollectedDecor(recordID)
    -- Only catalog records: the count history stores leaves out hidden decor
    local record = recordID and addon.decorRecords and addon.decorRecords[recordID]
    return record
        and record.isCollected == true
        and not IsRoomRecord(record)
end

-- nil rather than a guess: without the reset time a pickup would land on the wrong day
local function GetTodayKey()
    if not GetServerTime then return nil end
    if not (C_DateAndTime and C_DateAndTime.GetSecondsUntilDailyReset) then return nil end
    local now = GetServerTime()
    local secondsUntilReset = C_DateAndTime.GetSecondsUntilDailyReset()
    if type(now) ~= "number" or type(secondsUntilReset) ~= "number" then return nil end

    return math.floor((now + secondsUntilReset) / SECONDS_PER_DAY)
end

-- Returns a cleaned copy of the saved rows and leaves them untouched; the writer stores it
local function NormalizeHistoryDB(liveDay, liveCount, rebaseLiveDayLegacy)
    if not addon.db then return nil end
    local saved = type(addon.db.collectionHistory) == "table" and addon.db.collectionHistory or {}

    local today = GetTodayKey()
    local minDay = today and (today - addon.CONSTANTS.COLLECTION_HISTORY_RETENTION_DAYS) or nil
    local byDay = {}
    local normalizedChanged = false

    for _, entry in pairs(saved) do
        if type(entry) == "table" and type(entry.day) == "number" and type(entry.count) == "number" then
            local day = math.floor(entry.day)
            if not minDay or day >= minDay then
                local count = math.max(0, math.floor(entry.count))
                local startCount = type(entry.startCount) == "number" and math.max(0, math.floor(entry.startCount)) or nil
                local gain = type(entry.gain) == "number" and math.max(0, math.floor(entry.gain)) or nil
                local metric = entry.metric == HISTORY_METRIC and HISTORY_METRIC or nil
                local shouldRebaseLegacy = rebaseLiveDayLegacy == true
                    and day == liveDay
                    and type(liveCount) == "number"
                    and metric ~= HISTORY_METRIC
                local existing = byDay[day]
                if existing then
                    if existing.metric ~= HISTORY_METRIC and metric == HISTORY_METRIC then
                        existing.count = count
                        existing.startCount = startCount
                        existing.gain = gain
                        existing.metric = metric
                    elseif existing.metric == HISTORY_METRIC and metric ~= HISTORY_METRIC then
                        -- Ignore legacy room-inclusive duplicate rows once a decor-only row exists.
                    else
                        if shouldRebaseLegacy and existing.metric ~= HISTORY_METRIC then
                            local clampedCount = math.max(0, math.floor(liveCount))
                            existing.count = clampedCount
                            existing.startCount = clampedCount
                            existing.gain = 0
                            existing.metric = HISTORY_METRIC
                            normalizedChanged = true
                        else
                            existing.count = math.max(existing.count, count)
                            if startCount then
                                existing.startCount = existing.startCount and math.min(existing.startCount, startCount) or startCount
                            end
                            if gain then
                                existing.gain = existing.gain and math.max(existing.gain, gain) or gain
                            end
                            if metric then
                                existing.metric = metric
                            end
                        end
                    end
                else
                    if shouldRebaseLegacy then
                        local clampedCount = math.max(0, math.floor(liveCount))
                        count = clampedCount
                        startCount = clampedCount
                        gain = 0
                        metric = HISTORY_METRIC
                        normalizedChanged = true
                    end
                    byDay[day] = {
                        day = day,
                        count = count,
                        startCount = startCount,
                        gain = gain,
                        metric = metric,
                    }
                end
            end
        end
    end

    local normalized = {}
    for _, entry in pairs(byDay) do
        normalized[#normalized + 1] = entry
    end
    table.sort(normalized, function(a, b) return a.day < b.day end)

    for i, entry in ipairs(normalized) do
        local previous = normalized[i - 1]
        if type(entry.startCount) ~= "number" then
            entry.startCount = previous and previous.count or entry.count
        end
        if entry.day == liveDay and type(liveCount) == "number" then
            local clampedCount = math.max(0, math.floor(liveCount))
            if entry.count ~= clampedCount then normalizedChanged = true end
            entry.count = clampedCount
        end
        local inferredGain = math.max(0, entry.count - entry.startCount)
        if entry.day == liveDay and type(liveCount) == "number" then
            if entry.gain ~= inferredGain then normalizedChanged = true end
            entry.gain = inferredGain
        else
            entry.gain = math.max(type(entry.gain) == "number" and entry.gain or 0, inferredGain)
        end
    end

    return normalized, normalizedChanged
end

-- The live decor collected count, or nil while it cannot be trusted (HasIncompleteCatalog): a
-- catalog missing decor records whose lookup raised, or a decor record whose ownership is
-- unresolved since a refresh lookup raised, can read low, and storing or normalizing to that count
-- would let the next trusted count record the difference as a false gain.
local function GetTrustedLiveCount()
    if not addon.indexesBuilt or addon:HasIncompleteCatalog() then return nil end
    local count = addon:GetDecorCollectedCount()
    if type(count) ~= "number" then return nil end
    return count
end

local function Snapshot()
    if not addon.db then return end

    local today = GetTodayKey()
    if not today then return end

    local count = GetTrustedLiveCount()
    if not count then return end
    count = math.max(0, math.floor(count))

    local learnedDelta, earlierGains = 0, {}
    for recordID, day in pairs(pendingPickups) do
        if IsCollectedDecor(recordID) then
            if day == today then
                learnedDelta = learnedDelta + 1
            elseif day < today then
                earlierGains[day] = (earlierGains[day] or 0) + 1
            end
        end
    end
    pendingPickups = {}

    local history, normalizedChanged = NormalizeHistoryDB(today, count)
    if not history then return end
    addon.db.collectionHistory = history
    chartCache = nil
    writtenHistory = history
    lastLiveCount = count

    local changed = normalizedChanged == true
    -- A pickup that waited past the reset belongs to its own day, never to today. That day cannot
    -- have ended above what is collected now without today's pickups: an unseen loss offsets it.
    local countBeforeToday = count - learnedDelta
    for _, entry in ipairs(history) do
        local gained = math.min(earlierGains[entry.day] or 0, countBeforeToday - entry.count)
        if gained > 0 and entry.metric == HISTORY_METRIC then
            entry.count = entry.count + gained
            entry.gain = entry.gain + gained
            changed = true
        end
    end
    local last = history[#history]
    if last and last.day == today then
        if last.metric ~= HISTORY_METRIC then
            last.metric = HISTORY_METRIC
            last.count = count
            last.startCount = math.min(math.max(0, count - learnedDelta), count)
            last.gain = math.max(0, count - last.startCount)
            changed = true
        else
            if type(last.startCount) ~= "number" then
                last.startCount = math.min(last.count, count)
                changed = true
            end
            local previousCount = last.count
            local previousGain = type(last.gain) == "number" and last.gain or 0
            last.count = count
            local countGain = math.max(0, last.count - last.startCount)
            last.gain = countGain
            if last.count ~= previousCount or last.gain ~= previousGain then
                changed = true
            end
        end
    else
        local startCount = count
        if learnedDelta > 0 then
            startCount = math.max(0, count - learnedDelta)
            if last and last.metric == HISTORY_METRIC and type(last.count) == "number" and last.count <= count then
                startCount = math.max(startCount, last.count)
            end
        end
        startCount = math.min(startCount, count)
        history[#history + 1] = {
            day = today,
            count = count,
            startCount = startCount,
            gain = math.max(0, count - startCount),
            metric = HISTORY_METRIC,
        }
        changed = true
    end

    local minDay = today - addon.CONSTANTS.COLLECTION_HISTORY_RETENTION_DAYS
    while history[1] and history[1].day < minDay do
        table.remove(history, 1)
        changed = true
    end

    if changed then historyChanged = true end
end

local function AnnounceChanges()
    if not historyChanged then return end
    historyChanged = false
    addon:FireEvent(addon.Events.COLLECTION_HISTORY_UPDATED)
end

-- Saved inside the event, so neither the daily reset nor a logout can move or lose the pickup
local function RecordPickup(recordID)
    local today = GetTodayKey()
    if not today then
        lastLiveCount = nil
        return
    end

    local history = addon.db and addon.db.collectionHistory
    local row = history and history == writtenHistory and history[#history]
    if row and row.day == today and next(pendingPickups) == nil
        and addon.indexesBuilt and not addon:HasIncompleteCatalog() then
        -- Counting walks the whole collection, so add to the last reading where there is one
        local count = lastLiveCount and (lastLiveCount + 1) or GetTrustedLiveCount()
        if not count then return end
        lastLiveCount = count
        row.count = count
        row.gain = math.max(0, count - row.startCount)
        chartCache = nil
        historyChanged = true
        return
    end

    pendingPickups[recordID] = today
    Snapshot()
end

local historyTimer
local function SnapshotDebounced(recordID, collectionStateChanged)
    -- A record catching up after a failed ownership lookup was collected earlier, perhaps on a
    -- day history was paused for: counting it as learned would credit today with that gain.
    if recordID ~= nil and collectionStateChanged and IsCollectedDecor(recordID)
        and not (addon.IsOwnershipResync and addon:IsOwnershipResync(recordID)) then
        RecordPickup(recordID)
    elseif recordID == nil or collectionStateChanged then
        lastLiveCount = nil
    end
    if historyTimer then historyTimer:Cancel() end
    historyTimer = C_Timer.NewTimer(addon.CONSTANTS.TIMER.HISTORY_DEBOUNCE, function()
        historyTimer = nil
        Snapshot()
        AnnounceChanges()
    end)
end

-- The sidebar only reads the result. Snapshot replaces the rows, and RecordPickup
-- invalidates this view even when it updates today's saved row in place.
function addon:GetCollectionHistoryGains(days)
    days = days or self.CONSTANTS.COLLECTION_HISTORY_DISPLAY_DAYS
    local today = GetTodayKey()
    if not today or not self.db then return nil end

    local count = GetTrustedLiveCount()
    if chartCache and chartCache.today == today and chartCache.days == days
        and chartCache.rows == self.db.collectionHistory and chartCache.count == count then
        return chartCache.view
    end
    local history = NormalizeHistoryDB(today, count, true)
    if not history then return nil end

    local entryByDay = {}
    for _, entry in ipairs(history) do
        entryByDay[entry.day] = entry
    end

    local result = {}
    local totalGain = 0
    local maxGain = 0
    for offset = days - 1, 0, -1 do
        local day = today - offset
        local entry = entryByDay[day]
        local gain = 0
        if entry then
            gain = entry.gain or 0
        end

        result[#result + 1] = {
            dayOffset = -offset,
            gain = gain,
            count = entry and entry.count or nil,
            startCount = entry and entry.startCount or nil,
            hasData = entry ~= nil,
        }
        totalGain = totalGain + gain
        if gain > maxGain then maxGain = gain end
    end

    chartCache = {
        today = today, days = days, rows = self.db.collectionHistory, count = count,
        view = { gains = result, totalGain = totalGain, maxGain = maxGain },
    }
    return chartCache.view
end

addon:RegisterInternalEvent(addon.Events.DATA_LOADED, function()
    chartCache = nil
    lastLiveCount = nil
    Snapshot()
    AnnounceChanges()
end)
addon:RegisterInternalEvent(addon.Events.RECORD_OWNERSHIP_UPDATED, SnapshotDebounced)
