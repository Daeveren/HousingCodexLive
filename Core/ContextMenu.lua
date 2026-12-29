--[[
    Housing Codex - ContextMenu.lua
    Centralized right-click context menu for all item lists
    Uses modern MenuUtil.CreateContextMenu API (WoW 12.0+)
]]

local _, addon = ...
local L = addon.L

addon.ContextMenu = {}

local MENU_TAG = "HOUSING_CODEX_CONTEXT_MENU"

StaticPopupDialogs["HOUSINGCODEX_HIDE_DECOR_CONFIRM"] = {
    text = "%s",
    button1 = YES,
    button2 = NO,
    OnAccept = function(_, data)
        if data and data.recordID then
            addon:SetDecorHidden(data.recordID, true)
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

--------------------------------------------------------------------------------
-- Shared Helpers
--------------------------------------------------------------------------------

-- One entry per place, with its faction's icon; returns false when there is none
local function AddSellerWaypoints(menuDescription, places)
    for _, place in ipairs(places) do
        local label = string.format(L["RENOWN_WAYPOINT_VENDOR"], place.name, place.zoneName)
        local icon = addon:GetFactionIconMarkup(place.location.faction)
        menuDescription:CreateButton(icon and (icon .. " " .. label) or label, function()
            addon.VendorsTab:SetWaypoint(place.npcId, place.name, nil, false, place.location)
        end)
    end
    return #places > 0
end

-- Track lets the game pick the seller, and it can pick the other neighborhood's while one is
-- nearby. The submenu offers each seller of the item instead.
local function AddDecorSellerWaypoints(rootDescription, recordID)
    local places, hasSeller = addon:GetDecorSellerPlaces(recordID)
    if not hasSeller then return end

    local submenu = rootDescription:CreateButton(L["VENDOR_SET_WAYPOINT"])
    if not AddSellerWaypoints(submenu, places) then
        submenu:SetEnabled(false)
    end
end

-- seller: { npcId, zoneName } of the clicked Vendors-tab row. There Track marks that very seller,
-- like Shift-click; everywhere else it is the game's own tracking.
local function AddTrackOption(rootDescription, record, recordID, seller)
    local isTracked, toggle
    if seller then
        local vendorsTab = addon.VendorsTab
        if not vendorsTab:CanVendorTrackDecor(seller.npcId, seller.zoneName) then return end
        isTracked = vendorsTab:IsVendorDecorTracked(seller.npcId, recordID, seller.zoneName)
        toggle = function() vendorsTab:ToggleVendorDecorTracking(seller.npcId, recordID, seller.zoneName) end
    else
        if not record or not record.isTrackable then return end
        isTracked = addon:IsRecordTracked(recordID)
        toggle = function() addon:ToggleTracking(recordID) end
    end
    rootDescription:CreateButton(isTracked and L["ACTION_UNTRACK"] or L["ACTION_TRACK"], toggle)
end

-- Add decor-specific menu options (wishlist, tracking, seller waypoints, link to chat)
local function AddDecorOptions(rootDescription, record, recordID, seller)
    if not record then
        -- An item the catalog doesn't know can still have a known seller
        AddTrackOption(rootDescription, record, recordID, seller)
        AddDecorSellerWaypoints(rootDescription, recordID)
        return
    end

    -- Wishlist toggle
    local isWishlisted = addon:IsWishlisted(recordID)
    local wishlistText = isWishlisted and L["WISHLIST_REMOVE"] or L["WISHLIST_ADD"]
    rootDescription:CreateButton(wishlistText, function()
        addon:ToggleWishlist(recordID)
    end)

    local isHidden = addon:IsDecorHidden(recordID)
    local hiddenText = isHidden and L["CONTEXT_MENU_UNHIDE_ITEM"] or L["CONTEXT_MENU_HIDE_ITEM"]
    rootDescription:CreateButton(hiddenText, function()
        if isHidden then
            addon:SetDecorHidden(recordID, false)
            return
        end

        local name = addon:ResolveDecorName(recordID, record) or tostring(recordID)
        StaticPopup_Show("HOUSINGCODEX_HIDE_DECOR_CONFIRM", string.format(L["HIDDEN_ITEMS_HIDE_CONFIRM"], name), nil, { recordID = recordID })
    end)

    AddTrackOption(rootDescription, record, recordID, seller)
    AddDecorSellerWaypoints(rootDescription, recordID)

    -- Link to chat (same real-hyperlink path as the Preview/Wishlist Link buttons)
    rootDescription:CreateButton(L["CONTEXT_MENU_LINK_TO_CHAT"], function()
        addon:InsertItemChatLink(recordID)
    end)
end

-- Add Wowhead link option
local function AddWowheadOption(rootDescription, owner, url)
    rootDescription:CreateButton(L["CONTEXT_MENU_COPY_WOWHEAD"], function()
        addon:ShowURLPopup(url, owner)
    end)
end

--------------------------------------------------------------------------------
-- Decor Items (Grid, WishlistFrame)
--------------------------------------------------------------------------------

-- seller: only from a Vendors-tab row, see AddTrackOption
function addon.ContextMenu:ShowForDecor(owner, recordID, seller)
    MenuUtil.CreateContextMenu(owner, function(_, rootDescription)
        rootDescription:SetTag(MENU_TAG)

        local record = addon:GetRecord(recordID)
        AddDecorOptions(rootDescription, record, recordID, seller)
        if record then
            AddWowheadOption(rootDescription, owner, addon:CreateWowheadURL(record))
        end
    end)
end

-- The sellers of an item alone, for the Set Waypoint button in the details panes
function addon.ContextMenu:ShowSellers(owner, recordID)
    MenuUtil.CreateContextMenu(owner, function(_, rootDescription)
        rootDescription:SetTag(MENU_TAG)
        AddSellerWaypoints(rootDescription, (addon:GetDecorSellerPlaces(recordID)))
    end)
end

--------------------------------------------------------------------------------
-- Quest Items (QuestsTab)
--------------------------------------------------------------------------------

function addon.ContextMenu:ShowForQuest(owner, questID, recordID)
    MenuUtil.CreateContextMenu(owner, function(_, rootDescription)
        rootDescription:SetTag(MENU_TAG)

        local record = recordID and addon:GetRecord(recordID)
        AddDecorOptions(rootDescription, record, recordID)

        -- Quest Wowhead link (always available if numeric questID)
        if type(questID) == "number" then
            AddWowheadOption(rootDescription, owner, "https://www.wowhead.com/quest=" .. questID)
        end
    end)
end

--------------------------------------------------------------------------------
-- Achievement Items (AchievementsTab)
--------------------------------------------------------------------------------

function addon.ContextMenu:ShowForAchievement(owner, achievementID, recordID)
    MenuUtil.CreateContextMenu(owner, function(_, rootDescription)
        rootDescription:SetTag(MENU_TAG)

        local record = recordID and addon:GetRecord(recordID)
        AddDecorOptions(rootDescription, record, recordID)

        -- Achievement Wowhead link (always available)
        AddWowheadOption(rootDescription, owner, "https://www.wowhead.com/achievement=" .. achievementID)
    end)
end

--------------------------------------------------------------------------------
-- Renown Faction Vendors (RenownTab)
--------------------------------------------------------------------------------

function addon.ContextMenu:ShowForRenownFaction(owner, vendors)
    if not vendors or #vendors == 0 then return end

    MenuUtil.CreateContextMenu(owner, function(_, rootDescription)
        rootDescription:SetTag(MENU_TAG)

        if not addon.vendorIndexBuilt then
            addon:BuildVendorIndex()
        end

        local sellers = {}
        for _, vendor in ipairs(vendors) do
            -- The Vendors list names the zone the seller stands in; Renown data can name the city nearby
            local zoneCache = addon.vendorZoneCache[vendor.npcId]
            sellers[#sellers + 1] = {
                npcId = vendor.npcId,
                name = addon:GetLocalizedNPCName(vendor.npcId, vendor.name),
                listedZone = zoneCache and zoneCache.zoneName or vendor.zone,
            }
        end

        if not AddSellerWaypoints(rootDescription, addon:GetSellerPlaces(sellers)) then
            local disabled = rootDescription:CreateButton(L["VENDOR_NO_LOCATION"])
            disabled:SetEnabled(false)
        end
    end)
end
