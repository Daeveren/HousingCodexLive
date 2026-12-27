--[[
    Housing Codex - Waypoints.lua
    Central waypoint dispatch: routes through TomTom or native Blizzard waypoints
]]

local _, addon = ...
local L = addon.L

local Waypoints = {}
addon.Waypoints = Waypoints

local WAYPOINT_OWNER_GENERIC = addon.CONSTANTS.WAYPOINT_OWNER_GENERIC
local _, _, _, interfaceVersion = GetBuildInfo()
local SET_USER_WAYPOINT_RETURNS_RESULT = type(interfaceVersion) == "number" and interfaceVersion >= 120100
local TOMTOM_DEFAULT_ARRIVAL = 15  -- yards, TomTom's own default, for when its setting is unreadable

-- State
local tomtomAvailable = false
local activeTomTomUid = nil
local ownsTomTomUid = false  -- false for a pin that was already there; that one is never removed
local tomtomCallbacksRegistered = false  -- never reset, like waypointEventRegistered
local activeWaypoint = nil  -- { mapID, x, y, title, owner }
local ownsNativeWaypoint = false  -- true when this addon placed the native waypoint
local isSettingWaypoint = false  -- guards against self-triggered USER_WAYPOINT_UPDATED
local isClearingWaypoint = false  -- guards against self-triggered USER_WAYPOINT_UPDATED
local waypointEventRegistered = false  -- never reset: survives DATA_LOADED re-fires on /hc retry

local function GetWaypointOwner(options)
    return type(options) == "table" and options.owner or WAYPOINT_OWNER_GENERIC
end

local function FireWaypointChanged(action, owner)
    addon:FireEvent(addon.Events.WAYPOINT_CHANGED, action, owner or WAYPOINT_OWNER_GENERIC, activeWaypoint)
end

local function ShowInvalidMapFeedback()
    local message = _G.MAP_PIN_INVALID_MAP or L["VENDOR_MAP_RESTRICTED"]
    local errorsFrame = _G.UIErrorsFrame
    if errorsFrame and type(errorsFrame.AddMessage) == "function" then
        local ok = pcall(errorsFrame.AddMessage, errorsFrame, message)
        if ok then return end
    end
    addon:Print(message)
end

local function ClearExistingWaypointState()
    local uid, owned = activeTomTomUid, ownsTomTomUid
    -- Forgotten first, so TomTom's callback for our own removal is ignored
    activeTomTomUid = nil
    ownsTomTomUid = false
    if uid and owned and TomTom and type(TomTom.RemoveWaypoint) == "function" then
        pcall(TomTom.RemoveWaypoint, TomTom, uid)
    end

    local shouldClearNative = ownsNativeWaypoint and C_Map.HasUserWaypoint()
    ownsNativeWaypoint = false
    if shouldClearNative then
        isClearingWaypoint = true
        C_Map.ClearUserWaypoint()
        isClearingWaypoint = false
        C_SuperTrack.SetSuperTrackedUserWaypoint(false)
    end

    activeWaypoint = nil
end

local function HasTomTomPin(mapID, x, y, title)
    if type(TomTom.WaypointExists) ~= "function" then return false end
    local ok, exists = pcall(TomTom.WaypointExists, TomTom, mapID, x, y, title)
    return ok and exists and true or false
end

-- AddWaypoint returns a pin that already exists before it sets the arrow
local function PointTomTomArrow(uid, title)
    if type(TomTom.SetCrazyArrow) ~= "function" then return end
    local arrow = TomTom.profile and TomTom.profile.arrow
    local arrival = arrow and arrow.arrival
    if type(arrival) ~= "number" then arrival = TOMTOM_DEFAULT_ARRIVAL end
    pcall(TomTom.SetCrazyArrow, TomTom, uid, arrival, title)
end

-- The active pin went away without us. The owner is generic, as for a native pin changed
-- from outside, because listeners ignore changes under their own owner.
local function DropTomTomPin()
    if not activeTomTomUid then return end
    activeTomTomUid = nil
    ownsTomTomUid = false
    activeWaypoint = nil
    FireWaypointChanged("clear", WAYPOINT_OWNER_GENERIC)
end

local function OnTomTomWaypointRemoved(_, uid)
    if uid == activeTomTomUid then DropTomTomPin() end
end

local function RegisterTomTomCallbacks()
    if tomtomCallbacksRegistered or type(TomTom.RegisterCallback) ~= "function" then return end
    tomtomCallbacksRegistered = true
    pcall(TomTom.RegisterCallback, Waypoints, "WaypointRemoved", OnTomTomWaypointRemoved)
    pcall(TomTom.RegisterCallback, Waypoints, "WaypointsReloaded", DropTomTomPin)
end

function Waypoints:IsTomTomAvailable()
    return tomtomAvailable
end

function Waypoints:IsTomTomActive()
    return tomtomAvailable
        and addon.db
        and addon.db.settings
        and addon.db.settings.useTomTom
end

function Waypoints:Set(mapID, normX, normY, title, options)
    local owner = GetWaypointOwner(options)

    if self:IsTomTomActive() then
        local existed = HasTomTomPin(mapID, normX, normY, title)
        local ok, uid = pcall(TomTom.AddWaypoint, TomTom, mapID, normX, normY, {
            title = title,
            persistent = false,
            minimap = true,
            world = true,
            crazy = true,
            from = "HousingCodex",
        })
        if ok and uid then
            local owned = not existed
            local samePin = uid == activeTomTomUid
            if samePin then
                owned = ownsTomTomUid
                activeTomTomUid = nil  -- so the clear below does not remove it
            end
            ClearExistingWaypointState()
            activeTomTomUid = uid
            ownsTomTomUid = owned
            if existed or samePin then PointTomTomArrow(uid, title) end
            activeWaypoint = { mapID = mapID, x = normX, y = normY, title = title, owner = owner }
            FireWaypointChanged("set", owner)
            return true
        end
        -- TomTom failed, fall through to native
        addon:Debug("Waypoints: TomTom AddWaypoint failed, falling back to native")
    end

    -- Native path: validate BEFORE clearing old waypoint
    if not C_Map.CanSetUserWaypointOnMap(mapID) then
        ShowInvalidMapFeedback()
        return false
    end

    -- Validation passed — safe to clear previous addon waypoint and place new one
    self:Clear(options)
    local point = UiMapPoint.CreateFromCoordinates(mapID, normX, normY)
    isSettingWaypoint = true
    local callSucceeded, wasSet = pcall(C_Map.SetUserWaypoint, point)
    isSettingWaypoint = false
    if not callSucceeded or wasSet == false or (SET_USER_WAYPOINT_RETURNS_RESULT and wasSet ~= true) then
        -- The previous addon waypoint was deliberately cleared before replacement.
        -- Keep that cleared state on failure rather than restoring stale ownership.
        ShowInvalidMapFeedback()
        return false
    end
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    ownsNativeWaypoint = true
    activeWaypoint = { mapID = mapID, x = normX, y = normY, title = title, owner = owner }
    FireWaypointChanged("set", owner)
    return true
end

function Waypoints:Clear(options)
    local owner = GetWaypointOwner(options)
    local hadWaypoint = activeTomTomUid ~= nil or ownsNativeWaypoint or activeWaypoint ~= nil

    ClearExistingWaypointState()

    if hadWaypoint then
        FireWaypointChanged("clear", owner)
    end
end

function Waypoints:GetActive()
    return activeWaypoint
end

function Waypoints:GetHyperlink()
    if self:IsTomTomActive() then return nil end
    return C_Map.HasUserWaypoint() and C_Map.GetUserWaypointHyperlink() or nil
end

-- Drop native ownership when external changes occur
local function ReconcileOwnership()
    if isSettingWaypoint or isClearingWaypoint or not ownsNativeWaypoint then return end

    local function DropOwnership()
        ownsNativeWaypoint = false
        activeWaypoint = nil
        FireWaypointChanged("clear", WAYPOINT_OWNER_GENERIC)
    end

    if not C_Map.HasUserWaypoint() then return DropOwnership() end

    local point = C_Map.GetUserWaypoint()
    if not point or not point.position or not activeWaypoint then return DropOwnership() end

    -- GetUserWaypoint() positions expose x/y directly. Calling the Vector2D
    -- mixin method can route through Blizzard's error handler on 12.1.
    local x, y = point.position.x, point.position.y
    local EPSILON = addon.CONSTANTS.WAYPOINT_MATCH_EPSILON
    if x == nil or y == nil
        or point.uiMapID ~= activeWaypoint.mapID
        or math.abs(x - activeWaypoint.x) > EPSILON
        or math.abs(y - activeWaypoint.y) > EPSILON then
        DropOwnership()
    end
end

-- Detection at DATA_LOADED
addon:RegisterInternalEvent("DATA_LOADED", function()
    tomtomAvailable = (TomTom ~= nil
        and type(TomTom.AddWaypoint) == "function"
        and type(TomTom.RemoveWaypoint) == "function")

    addon:Debug("Waypoints: TomTom " .. (tomtomAvailable and "available" or "not found"))
    if tomtomAvailable then RegisterTomTomCallbacks() end

    if not waypointEventRegistered then
        addon:RegisterWoWEvent("USER_WAYPOINT_UPDATED", ReconcileOwnership)
        waypointEventRegistered = true
    end
end)
