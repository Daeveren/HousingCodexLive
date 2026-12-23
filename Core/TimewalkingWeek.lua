--[[
    Housing Codex - TimewalkingWeek.lua
    Reads the in-game calendar to tell which expansion's Timewalking week is running,
    so world-map pins for Timewalking decor sellers can hide outside their week.

    Fails open: unless the calendar shows at least one known Timewalking week this month
    or next (proof that its holiday data is loaded and not filtered out), every seller
    counts as present. A week is treated as running when its holiday row sits on today's
    or yesterday's calendar cell: the rows end one hour before the weekly reset, and a
    day of grace never hides a seller during its own week.

    Residual risk: if Blizzard adds a new holiday ID for one expansion, that seller is
    hidden during its week until HOLIDAY_EXPANSION is updated. A today/yesterday row with
    an unknown ID but the same title as a known Timewalking row switches the module to
    "unknown" (all pins shown) to soften that case.

    ReadTodayHolidays() hands today's holiday rows to Core/LimitedEvents.lua, so all calendar
    access stays in this file. It keeps no state and never changes what the pins show.
]]

local _, addon = ...

addon.TimewalkingWeek = {}
local TimewalkingWeek = addon.TimewalkingWeek

-- Seconds between re-reads while the calendar gives no usable answer
local UNKNOWN_RETRY_SECONDS = 60
-- Blizzard's calendar only ever reads month offsets -1..1 from the month it last viewed
local MAX_MONTH_OFFSET = 1
local HOLIDAY_CALENDAR_TYPE = "HOLIDAY"
local TIME_FIELDS = { "year", "month", "monthDay", "hour", "minute" }

-- Timewalking decor seller -> expansion. Each spawns only during its expansion's week
-- (in-game check 2026-12-06: Bobadormu and Kiatke absent from Stormwind in the BfA week).
local VENDOR_EXPANSION = {
    [234555] = "CLASSIC", -- Bobadormu (Stormwind, Orgrimmar)
    [98685] = "TBC",      -- Cupri (Shattrath)
    [98690] = "WRATH",    -- Auzin (Dalaran)
    [101759] = "CATA",    -- Kiatke (Stormwind, Orgrimmar)
    [118828] = "MOP",     -- Mistweaver Xia (Timeless Isle)
    [239840] = "BFA",     -- Churbro (Boralus, Dazar'alor)
    [252687] = "SL",      -- Collector Ta'steld (Oribos)
    [255019] = "DF",      -- Xydan (Valdrakken)
}

-- "Timewalking Dungeon Event" calendar holiday ID -> expansion, one row per region
-- (US, EU, KR, TW/CN in that order on each line).
-- Source: Holidays.db2 + HolidayDescriptions.db2 (wago.tools, 2026-12-06); EU BfA 1667
-- confirmed in game 2026-12-06. Turbulent Timeways weeks reuse these rows; its own
-- 8-week row (1425/1458/1459/1460) is not a Timewalking week and is not listed.
-- WoD and Legion have no decor sellers but still count as sightings.
local HOLIDAY_EXPANSION = {
    [1508] = "CLASSIC", [1583] = "CLASSIC", [1584] = "CLASSIC", [1585] = "CLASSIC",
    [559] = "TBC", [622] = "TBC", [624] = "TBC", [623] = "TBC",
    [562] = "WRATH", [616] = "WRATH", [618] = "WRATH", [617] = "WRATH",
    [587] = "CATA", [628] = "CATA", [630] = "CATA", [629] = "CATA",
    [643] = "MOP", [652] = "MOP", [656] = "MOP", [654] = "MOP",
    [1056] = "WOD", [1063] = "WOD", [1065] = "WOD", [1068] = "WOD",
    [1263] = "LEGION", [1265] = "LEGION", [1267] = "LEGION", [1269] = "LEGION",
    [1271] = "LEGION", [1273] = "LEGION", [1275] = "LEGION", [1277] = "LEGION",
    [1669] = "BFA", [1667] = "BFA", [1668] = "BFA", [1666] = "BFA",
    [1703] = "SL", [1705] = "SL", [1709] = "SL", [1707] = "SL",
    [1722] = "DF", [1720] = "DF", [1721] = "DF", [1719] = "DF",
}

-- known = a successful read saw at least one Timewalking week; active = expansions running
local state = { dayKey = nil, known = false, active = {}, retryAt = 0 }

local function IsSecret(value)
    return type(issecretvalue) == "function" and issecretvalue(value)
end

local function CanReadTable(tbl)
    if type(tbl) ~= "table" or IsSecret(tbl) then return false end
    return type(canaccesstable) ~= "function" or canaccesstable(tbl)
end

local function IsChatLockdown()
    return C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() == true
end

-- Returns ok, eventID, title, missing, event for a holiday row; ok=false means the row is secret
-- or inaccessible, ok=true with a nil eventID means no holiday row, and missing=true means the
-- counted row came back empty (GetDayEvent may return nothing)
local function ReadHolidayRow(monthOffset, day, index)
    local event = C_Calendar.GetDayEvent(monthOffset, day, index)
    if event == nil then return true, nil, nil, true end
    if not CanReadTable(event) then return false end
    local calendarType, eventID, title = event.calendarType, event.eventID, event.title
    if IsSecret(calendarType) or IsSecret(eventID) or IsSecret(title) then return false end
    if calendarType ~= HOLIDAY_CALENDAR_TYPE then return true end
    return true, eventID, title, nil, event
end

-- Reads every holiday row of one calendar day; isRecent marks today and yesterday
local function ScanDay(monthOffset, day, isRecent, scan)
    local count = C_Calendar.GetNumDayEvents(monthOffset, day)
    if type(count) ~= "number" or IsSecret(count) then return false end
    for index = 1, count do
        local ok, eventID, title, missing = ReadHolidayRow(monthOffset, day, index)
        -- A missing row on today or yesterday could be the running week: treat as unreadable
        if not ok or (missing and isRecent) then return false end
        if eventID then
            local expansion = HOLIDAY_EXPANSION[eventID]
            if expansion then
                scan.seen = true
                if type(title) == "string" then scan.timewalkingTitles[title] = true end
                if isRecent then scan.active[expansion] = true end
            elseif isRecent and type(title) == "string" then
                scan.recentUnknownTitles[#scan.recentUnknownTitles + 1] = title
            end
        end
    end
    return true
end

local function GetMonthInfo(monthOffset)
    local info = C_Calendar.GetMonthInfo(monthOffset)
    if not CanReadTable(info) or type(info.month) ~= "number" or type(info.year) ~= "number"
        or type(info.numDays) ~= "number" then
        return nil
    end
    return info
end

-- Month offsets are relative to the month Blizzard's calendar last showed; nil when today's
-- month is out of reach from there
local function GetTodayOffset(now, viewed)
    local todayOffset = (now.year - viewed.year) * 12 + (now.month - viewed.month)
    if todayOffset < -MAX_MONTH_OFFSET or todayOffset > MAX_MONTH_OFFSET then return nil end
    return todayOffset
end

-- Returns known, active; known == nil means the calendar could not be read right now
local function ScanCalendar(now)
    if IsChatLockdown() then return nil end
    local viewed = GetMonthInfo(0)
    if not viewed then return nil end

    local todayOffset = GetTodayOffset(now, viewed)
    if not todayOffset then return nil end

    local today = now.monthDay
    local scan = { seen = false, active = {}, timewalkingTitles = {}, recentUnknownTitles = {} }

    -- Yesterday's cell when today is the 1st sits in the previous month
    if today == 1 then
        if todayOffset - 1 < -MAX_MONTH_OFFSET then return nil end
        local previous = GetMonthInfo(todayOffset - 1)
        if not previous or not ScanDay(todayOffset - 1, previous.numDays, true, scan) then return nil end
    end

    for monthOffset = todayOffset, math.min(todayOffset + 1, MAX_MONTH_OFFSET) do
        local month = GetMonthInfo(monthOffset)
        if not month then return nil end
        for day = 1, month.numDays do
            local isRecent = monthOffset == todayOffset and (day == today or day == today - 1)
            if not ScanDay(monthOffset, day, isRecent, scan) then return nil end
        end
    end

    for _, title in ipairs(scan.recentUnknownTitles) do
        if scan.timewalkingTitles[title] then
            return false, scan.active -- an unlisted Timewalking row is running: show everyone
        end
    end
    return scan.seen, scan.active
end

local function MarkUnknown()
    state.known = false
    state.active = {}
    state.dayKey = nil
    state.retryAt = GetTime() + UNKNOWN_RETRY_SECONDS
end

-- Re-reads the calendar once per calendar day after an answer; an unknown answer
-- (which shows every pin) is retried on the next pin build after UNKNOWN_RETRY_SECONDS
function TimewalkingWeek:Refresh()
    if not C_Calendar or not C_DateAndTime then return end
    local now = C_DateAndTime.GetCurrentCalendarTime()
    if not CanReadTable(now) or type(now.year) ~= "number" or type(now.month) ~= "number"
        or type(now.monthDay) ~= "number" then
        MarkUnknown()
        return
    end

    local dayKey = now.year * 10000 + now.month * 100 + now.monthDay
    if state.dayKey == dayKey then return end
    if GetTime() < state.retryAt then return end

    local known, active = ScanCalendar(now)
    if not known then
        -- Unreadable (instance lockdown, far-off calendar month) or no known week seen:
        -- an earlier day's answer could hide this week's seller, so show everyone
        MarkUnknown()
        return
    end

    state.known = true
    state.active = active
    state.dayKey = dayKey
end

-- Seconds until an unknown answer may be re-read, or nil when the last read gave an answer
-- (or no read has failed yet); lets an open map redraw once the retry window passes
function TimewalkingWeek:GetRetryDelay()
    -- Without the calendar Refresh() never re-reads, so a due retry would never move on
    if not C_Calendar or not C_DateAndTime then return nil end
    if state.dayKey ~= nil or state.retryAt == 0 then return nil end
    return math.max(0, state.retryAt - GetTime())
end

-- Copies a calendar time, or nil unless every field can be read
local function CopyTime(source)
    if not CanReadTable(source) then return nil end
    local copy = {}
    for _, field in ipairs(TIME_FIELDS) do
        local value = source[field]
        if IsSecret(value) or type(value) ~= "number" then return nil end
        copy[field] = value
    end
    return copy
end

-- The end an event's row on the day after today gives, or nil
local function ReadEndFromTomorrow(todayOffset, today, eventID)
    local month = GetMonthInfo(todayOffset)
    if not month then return nil end
    local monthOffset, day = todayOffset, today + 1
    if day > month.numDays then
        monthOffset, day = todayOffset + 1, 1
        if monthOffset > MAX_MONTH_OFFSET then return nil end
    end
    local count = C_Calendar.GetNumDayEvents(monthOffset, day)
    if type(count) ~= "number" or IsSecret(count) then return nil end
    for index = 1, count do
        local ok, rowEventID, _, _, event = ReadHolidayRow(monthOffset, day, index)
        if ok and rowEventID == eventID then return CopyTime(event.endTime) end
    end
    return nil
end

local function IsSameDate(a, b)
    return a.monthDay == b.monthDay and a.month == b.month and a.year == b.year
end

-- Today's holiday rows, read fresh on every call. Returns now, rows, partial:
--   now     = current calendar time, nil when the clock itself cannot be read
--   rows    = { { eventID, title, expansion, startTime, endTime }, ... }, nil when the calendar
--             cannot be read; expansion is set for Timewalking weeks, and a time is nil when unreadable
--   partial = true when a counted row could not be read, so a missing event proves nothing
-- An event stays on the calendar all day on its last day: compare now with its times.
function TimewalkingWeek:ReadTodayHolidays()
    if not C_Calendar or not C_DateAndTime then return nil end
    local now = CopyTime(C_DateAndTime.GetCurrentCalendarTime())
    if not now then return nil end
    if IsChatLockdown() then return now end

    local viewed = GetMonthInfo(0)
    local todayOffset = viewed and GetTodayOffset(now, viewed)
    if not todayOffset then return now end
    local count = C_Calendar.GetNumDayEvents(todayOffset, now.monthDay)
    if type(count) ~= "number" or IsSecret(count) then return now end

    local rows, partial = {}, false
    for index = 1, count do
        local ok, eventID, title, missing, event = ReadHolidayRow(todayOffset, now.monthDay, index)
        if not ok or missing then
            partial = true
        elseif eventID then
            local startTime, endTime = CopyTime(event.startTime), CopyTime(event.endTime)
            -- Blizzard never reads the end time of a first-day row, so an end on the start day may
            -- only be that row's own: a row tomorrow then has the end of the whole event
            if startTime and endTime and IsSameDate(startTime, endTime) then
                endTime = ReadEndFromTomorrow(todayOffset, now.monthDay, eventID) or endTime
            end
            rows[#rows + 1] = {
                eventID = eventID,
                title = type(title) == "string" and title or nil,
                expansion = HOLIDAY_EXPANSION[eventID],
                startTime = startTime,
                endTime = endTime,
            }
        end
    end
    return now, rows, partial
end

-- NPC IDs of one expansion's Timewalking sellers, in a fixed order
function TimewalkingWeek:GetExpansionVendors(expansion)
    local npcIds = {}
    for npcId, vendorExpansion in pairs(VENDOR_EXPANSION) do
        if vendorExpansion == expansion then npcIds[#npcIds + 1] = npcId end
    end
    table.sort(npcIds)
    return npcIds
end

-- Browsing depends on the seller's event, even when the calendar is unavailable.
function TimewalkingWeek:GetVendorExpansion(npcId)
    return VENDOR_EXPANSION[npcId]
end

function TimewalkingWeek:GetVendorExpansions()
    local seen, expansions = {}, {}
    for _, expansion in pairs(VENDOR_EXPANSION) do
        if not seen[expansion] then
            seen[expansion] = true
            expansions[#expansions + 1] = expansion
        end
    end
    local order = addon.CONSTANTS.EXPANSION_ORDER
    table.sort(expansions, function(a, b)
        return order["EXPANSION_" .. a] > order["EXPANSION_" .. b]
    end)
    return expansions
end

function TimewalkingWeek:IsTimewalkingVendor(npcId)
    return self:GetVendorExpansion(npcId) ~= nil
end

-- One colour for the "Timewalking Week Only" label on every surface. Created on first use:
-- tools/tests load this module without CreateColor or addon.CONSTANTS.
local labelColor
function TimewalkingWeek:GetLabelColor()
    labelColor = labelColor or CreateColor(unpack(addon.CONSTANTS.COLORS.TEXT_TERTIARY))
    return labelColor
end

-- " (Timewalking Week Only)" in the label colour for a Timewalking seller, "" for anyone else,
-- for appending to a vendor name
function TimewalkingWeek:GetLabelSuffix(npcId)
    if not self:IsTimewalkingVendor(npcId) then return "" end
    return " " .. self:GetLabelColor():WrapTextInColorCode("(" .. addon.L["VENDOR_TIMEWALKING_WEEK_ONLY"] .. ")")
end

-- True only when the calendar confirms this seller's week is not running
function TimewalkingWeek:IsVendorOffWeek(npcId)
    local expansion = self:GetVendorExpansion(npcId)
    if not expansion or not state.known then return false end
    return not state.active[expansion]
end
