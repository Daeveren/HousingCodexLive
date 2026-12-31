--[[
    Housing Codex - PreviewFrame.lua
    Docked 3D preview panel (right side of MainFrame)
]]

local _, addon = ...

local COLORS = addon.CONSTANTS.COLORS

-- Details panel constants (1C.6)
local DETAILS_MIN_HEIGHT = 60   -- Minimum height when empty/placeholder
local PADDING = 8
local ROW_GAP = 10              -- Vertical spacing between detail rows
local SPACING_SMALL = 2
local METADATA_GAP = 4          -- Extra spacing before metadata row
local DIVIDER_OFFSET = 1        -- Inset from left edge to clear MainFrame divider

-- Camera constants (from centralized CONSTANTS)
local CONSTS = addon.CONSTANTS
local CAMERA_IMMEDIATE = CONSTS.CAMERA.TRANSITION_IMMEDIATE
local CAMERA_DISCARD = CONSTS.CAMERA.MODIFICATION_DISCARD
local ORBIT_MOUSE_YAW = CONSTS.CAMERA.ORBIT_MOUSE_YAW
local ORBIT_MOUSE_PITCH = CONSTS.CAMERA.ORBIT_MOUSE_PITCH
local ORBIT_MOUSE_ZOOM = CONSTS.CAMERA.ORBIT_MOUSE_ZOOM
local ORBIT_MOUSE_PAN_HORIZONTAL = CONSTS.CAMERA.ORBIT_MOUSE_PAN_HORIZONTAL
local ORBIT_MOUSE_PAN_VERTICAL = CONSTS.CAMERA.ORBIT_MOUSE_PAN_VERTICAL
local PREVIEW_MIN_ZOOM_SCALE = CONSTS.CAMERA.PREVIEW_MIN_ZOOM_SCALE
local ROTATION_SPEED = CONSTS.CAMERA.ROTATION_SPEED
local ZOOM_STEP = CONSTS.CAMERA.ZOOM_STEP
local SCENE_PRESETS = CONSTS.SCENE_PRESETS
local DEFAULT_SCENE_ID = CONSTS.DEFAULT_SCENE_ID

-- Width preset buttons (widths only, labels generated from index)
local WIDTH_PRESETS = { 300, 500, 700 }

-- Preset button colors
local COLOR_PRESET_INACTIVE = { 0.5, 0.5, 0.5, 0.8 }
local COLOR_PRESET_HOVER = { 0.8, 0.8, 0.8, 1 }
local COLOR_PRESET_ACTIVE = { 0.9, 0.75, 0.3, 1 }  -- Gold

-- Category text color (light purple)
local COLOR_CATEGORY = { 0.75, 0.65, 0.9 }
local SOURCE_PREFIX_COLOR = addon.CONSTANTS.SOURCE_PREFIX_COLOR
local SOURCE_ACHIEVEMENT_COLOR = "|cffffff00"  -- Blizzard's achievement link yellow
local COLOR_RESET = addon.CONSTANTS.COLOR_RESET
local COPPER_PER_GOLD = 10000
local COIN_TEXTURE_FONT_HEIGHT = 14
local CURRENCY_ICON_SIZE = 14
local SOURCE_LINE_SPACING = 2
local EARLIEST_COLLECTED_AT = 1735689600 -- 2025-01-01 UTC, before player housing existed
local NATIVE_SOURCE_ITEM_COST_BY_QUEST_ID = {
    [98204] = 274481, -- Cursed Keepsake -> Keepsake Corruption
}
local nativeSourceItemCallbacks = {}  -- itemID -> callbacks waiting for the item's name

local function IsSecretValue(value)
    return type(issecretvalue) == "function" and issecretvalue(value)
end

addon.Preview = {}
local Preview = addon.Preview

local function GetSelectedVendorDecorDetails(recordID)
    if addon.Tabs and addon.Tabs:IsSelected("VENDORS") then
        local vendorsTab = addon.VendorsTab
        if vendorsTab
            and vendorsTab.IsShown
            and vendorsTab:IsShown()
            and vendorsTab.GetSelectedVendorDecorDetails
        then
            local vendorDetails = vendorsTab:GetSelectedVendorDecorDetails(recordID)
            if vendorDetails then return vendorDetails end
        end
    end

    if addon.GetDefaultVendorDecorDetails then
        return addon:GetDefaultVendorDecorDetails(recordID)
    end

    return nil
end

local function FormatTextureMarkup(iconFileID)
    if not iconFileID
        or type(iconFileID) ~= "number"
        or IsSecretValue(iconFileID)
    then
        return nil
    end

    return string.format("|T%d:%d:%d:0:0|t", iconFileID, CURRENCY_ICON_SIZE, CURRENCY_ICON_SIZE)
end

local function ExtractHyperlinkToken(link)
    if type(link) ~= "string" or link == "" then return nil end
    return link:match("|H([^|]+)|h")
end

local function FormatHyperlinkedCostToken(link, text)
    local token = ExtractHyperlinkToken(link)
    if not token or not text or text == "" then return nil end

    local color = link:match("(|c%x%x%x%x%x%x%x%x)|H") or "|cffffffff"
    return color .. "|H" .. token .. "|h" .. text .. "|h|r"
end

local function GetCurrencyLink(currencyID, amount)
    if not currencyID
        or not C_CurrencyInfo
        or not C_CurrencyInfo.GetCurrencyLink
    then
        return nil
    end

    local ok, link = pcall(C_CurrencyInfo.GetCurrencyLink, currencyID, amount)
    if ok and link and link ~= "" then
        return link
    end
    return nil
end

local function FormatItemLinkToken(itemID, label)
    if type(itemID) ~= "number" or itemID <= 0 or IsSecretValue(itemID)
        or type(label) ~= "string" or label == ""
    then
        return nil
    end
    return string.format("|cffffffff|Hitem:%d::::::::|h%s|h|r", itemID, label)
end

local function FormatCurrencyCostToken(currencyInfo, cost, currencyLabel)
    if not currencyLabel or currencyLabel == "" then return nil end

    local currencyIcon = FormatTextureMarkup(currencyInfo and currencyInfo.iconFileID)
    local tokenText = currencyIcon and (currencyIcon .. " " .. currencyLabel) or currencyLabel

    local amount
    if cost and not IsSecretValue(cost) then
        amount = tonumber(cost)
    end

    if currencyInfo and currencyInfo.currencyID then
        local currencyLink = GetCurrencyLink(currencyInfo.currencyID, amount)
        local hyperlinked = FormatHyperlinkedCostToken(currencyLink, tokenText)
        if hyperlinked then return hyperlinked end
    elseif currencyInfo and currencyInfo.itemID then
        return FormatItemLinkToken(currencyInfo.itemID, tokenText) or tokenText
    end

    return tokenText
end

local function GetVendorsTrackingContext()
    if not addon.Tabs or not addon.Tabs:IsSelected("VENDORS") then
        return nil, nil
    end

    local vendorsTab = addon.VendorsTab
    if not vendorsTab or not vendorsTab.IsShown or not vendorsTab:IsShown() then
        return nil, nil
    end

    local npcId = vendorsTab.selectedVendorNpcId
    if not npcId then
        return nil, nil
    end

    return vendorsTab, npcId, vendorsTab.selectedVendorZoneName
end

local function FormatVendorCostComponent(cost, currencyName)
    if not cost then return nil end
    if currencyName and currencyName ~= "" then
        local currencyInfo = addon.GetCurrencyDisplayInfo and addon:GetCurrencyDisplayInfo(currencyName)
        local currencyLabel = currencyInfo and currencyInfo.name or addon:GetLocalizedCurrencyName(currencyName)
        if not currencyLabel or currencyLabel == "" then return tostring(cost) end

        local costToken = FormatCurrencyCostToken(currencyInfo, cost, currencyLabel)
        return tostring(cost) .. " " .. (costToken or currencyLabel)
    end

    local goldAmount = type(cost) == "number" and cost or tonumber(cost)
    local isSecret = goldAmount and IsSecretValue(goldAmount)
    if goldAmount and not isSecret and goldAmount > 0 then
        local coinTextureString = C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString
        if coinTextureString then
            local ok, coinText = pcall(coinTextureString, goldAmount * COPPER_PER_GOLD, COIN_TEXTURE_FONT_HEIGHT)
            if ok and coinText and coinText ~= "" then
                return coinText
            end
        end
    end

    return string.format(addon.L["CURRENCY_GOLD_FORMAT"], tostring(cost))
end

local function GetLoadedItemName(itemID)
    if C_Item and C_Item.GetItemNameByID then
        local ok, name = pcall(C_Item.GetItemNameByID, itemID)
        if ok and type(name) == "string" and name ~= "" and not IsSecretValue(name) then
            return name
        end
    end
    return nil
end

-- Runs and clears the callbacks queued by RequestNativeSourceItemCostName, once the name reads
-- back. Without that check a callback that re-renders would find the name still missing, ask
-- again, and be called again.
local function RunNativeSourceItemCallbacks(itemID)
    local callbacks = nativeSourceItemCallbacks[itemID]
    if not callbacks or not GetLoadedItemName(itemID) then return end

    nativeSourceItemCallbacks[itemID] = nil
    for _, callback in ipairs(callbacks) do
        callback(itemID)
    end
end

-- Re-render the details of whatever record is shown once an item-cost name loads.
-- GetItemCostLabel requests the name; a failed load is re-requested on the next read.
addon:RegisterInternalEvent(addon.Events.ITEM_COST_NAME_LOADED, function(itemID)
    RunNativeSourceItemCallbacks(itemID)

    local currentRecordID = Preview.currentRecordID
    local currentRecord = currentRecordID and addon:GetRecord(currentRecordID)
    if currentRecord then
        Preview:UpdateDetails(currentRecord)
    end
end)

local function FormatItemCostComponent(component)
    local itemID = component and component.itemID
    local amount = component and component.amount
    if type(itemID) ~= "number" or itemID <= 0 or IsSecretValue(itemID)
        or amount == nil or IsSecretValue(amount)
    then
        return nil
    end

    local label = addon:GetItemCostLabel(itemID)
    if not label then return nil end

    local iconFileID
    if C_Item and C_Item.GetItemIconByID then
        local ok, icon = pcall(C_Item.GetItemIconByID, itemID)
        if ok and type(icon) == "number" and icon > 0 and not IsSecretValue(icon) then
            iconFileID = icon
        end
    end

    local iconMarkup = FormatTextureMarkup(iconFileID)
    local tokenText = iconMarkup and (iconMarkup .. " " .. label) or label
    local itemToken = FormatItemLinkToken(itemID, tokenText)
    if not itemToken then return nil end
    return tostring(amount) .. " " .. itemToken
end

local function GetNativeSourceItemCostID(record)
    local questSource = record
        and addon.DecorToQuestLookup
        and addon.DecorToQuestLookup[record.recordID]
    return questSource and NATIVE_SOURCE_ITEM_COST_BY_QUEST_ID[questSource.questId] or nil
end

local function FormatSourceLine(label, value)
    if not label or label == "" or not value or value == "" then return nil end
    return SOURCE_PREFIX_COLOR .. label .. addon.L["LABEL_SEPARATOR"] .. COLOR_RESET .. value
end

-- "Collected: <date>" for owned decor, or nil. Only 12.2 fills firstCollectedAt. Blizzard
-- documents it as a bare time_t, so a value that cannot be a collection date shows nothing.
local function FormatCollectedLine(record)
    local collectedAt = record.firstCollectedAt
    if IsSecretValue(collectedAt) or type(collectedAt) ~= "number" then return nil end
    if collectedAt < EARLIEST_COLLECTED_AT or collectedAt > GetServerTime() then return nil end
    local day = date("*t", collectedAt)
    return FormatSourceLine(addon.L["DETAILS_COLLECTED"], FormatShortDate(day.day, day.month, day.year))
end

-- Multiline drop names have a short heading followed by localized location (source)
-- rows. Keep this display-only so the catalog, search index and tooltips stay intact.
local function AddDropDetails(sourceText, recordID)
    local drop = addon:GetDropSourceText(recordID)
    if not drop or drop == sourceText then return sourceText end
    local heading, details = drop:match("^([^\n]+)\n(.+)$")
    if not details or sourceText:find(details, 1, true) then return sourceText end
    details = details:gsub("([^\n]+) %(([^\n]+)%)", FormatSourceLine)
    if sourceText:find(details, 1, true) then return sourceText end

    -- Expand a plain location after Blizzard's label only when the heading includes
    -- it. Preserve richer sources (including links) and append the locations below.
    heading = heading:match("|r(.+)$") or heading
    local place = sourceText:match(":%s*([^|\n]+)$") or sourceText:match("|r%s*([^|\n]+)$")
    if place and heading:find(place, 1, true) then
        sourceText = sourceText:sub(1, -#place - 1) .. heading
    end
    return sourceText .. "\n" .. details
end

function addon:FormatNativeSourceText(record)
    local sourceText = record and self:WithDropPrice(record.recordID, record.sourceText)
    if not sourceText or sourceText == "" then return sourceText end

    sourceText = AddDropDetails(sourceText, record.recordID)
    local itemID = GetNativeSourceItemCostID(record)
    local hasTexture = sourceText:find("|T", 1, true) or sourceText:find("|A", 1, true)
    if not itemID or not hasTexture then return sourceText end

    local itemName = GetLoadedItemName(itemID)
    if not itemName then return sourceText, itemID end
    if sourceText:find(itemName, 1, true) then return sourceText end

    local itemToken = FormatItemLinkToken(itemID, itemName)
    return itemToken and (sourceText .. " " .. itemToken) or sourceText
end

-- Asks the shared item-name loader (Core/Localization.lua) for the item's name and runs each
-- distinct callback once, with the itemID, when ITEM_COST_NAME_LOADED reports it readable.
-- A failed load reports nothing: the callbacks stay queued (one of each) and the next request
-- asks again. The Preview needs no callback: its ITEM_COST_NAME_LOADED listener re-renders.
function addon:RequestNativeSourceItemCostName(itemID, onLoaded)
    if type(itemID) ~= "number" then return end

    if type(onLoaded) == "function" then
        local callbacks = nativeSourceItemCallbacks[itemID]
        if not callbacks then
            callbacks = {}
            nativeSourceItemCallbacks[itemID] = callbacks
        end
        if not tContains(callbacks, onLoaded) then
            callbacks[#callbacks + 1] = onLoaded
        end
    end

    -- Queued first: the load result can arrive inside this call when the data is cached
    local _, isResolved = addon:GetItemCostLabel(itemID)
    if isResolved then
        RunNativeSourceItemCallbacks(itemID)
    end
end

local function FormatSelectedVendorCost(vendorDetails)
    if not vendorDetails then return nil end

    local formatted = {}
    for _, component in ipairs(vendorDetails.costComponents or {}) do
        local text
        if component.kind == "item" and component.itemID then
            text = FormatItemCostComponent(component)
        else
            text = FormatVendorCostComponent(component.amount, component.currencyName)
        end
        if text then table.insert(formatted, text) end
    end
    if #formatted > 0 then
        return table.concat(formatted, " + ")
    end

    return FormatVendorCostComponent(vendorDetails.cost, vendorDetails.currencyName)
end

local function HasMultipleDefaultVendors(vendorDetails)
    return vendorDetails
        and vendorDetails.contextKind == "default"
        and vendorDetails.allVendors
        and #vendorDetails.allVendors > 1
end

-- The seller's name, with the faction icon of the place it is listed under
local function FormatVendorName(vendorDetails)
    local icon = addon:GetFactionIconMarkup(addon:GetVendorFaction(vendorDetails.npcId, vendorDetails.listedZone))
    return icon and (icon .. " " .. vendorDetails.vendorName) or vendorDetails.vendorName
end

local function FormatCompactVendorSourceLine(vendorDetails)
    local parts = { FormatVendorName(vendorDetails) }
    if vendorDetails.zoneName and vendorDetails.zoneName ~= "" then
        parts[#parts + 1] = vendorDetails.zoneName
    end

    local costText = FormatSelectedVendorCost(vendorDetails)
    if costText then parts[#parts + 1] = costText end

    return FormatSourceLine(
        addon.L["DETAILS_SOURCE_VENDOR"],
        table.concat(parts, " — ")
    )
end

-- The achievement ID of a bare "achievement:ID:..." hyperlink, or nil for any other link.
local function GetAchievementIDFromLink(link)
    if type(link) ~= "string" then return nil end
    return tonumber(link:match("^achievement:(%d+)"))
end

-- A fresh achievement hyperlink, or nil when the client has none for this ID.
local function GetAchievementLinkSafe(achievementID)
    if type(GetAchievementLink) ~= "function"
        or not C_AchievementInfo or not C_AchievementInfo.IsValidAchievement
        or not C_AchievementInfo.IsValidAchievement(achievementID)
    then
        return nil
    end
    local ok, link = pcall(GetAchievementLink, achievementID)
    if ok and type(link) == "string" and link ~= "" then return link end
    return nil
end

-- One sentence naming the achievement that gates a decor's vendor copies, with a
-- clickable link (the name when no link is available): whether earning it gives
-- the first copy, or only unlocks the vendor. Nil once the decor is collected or the
-- achievement is done: only the vendor matters then.
local function FormatVendorGateAchievement(recordID)
    local achievementID = recordID and addon.DecorToAchievementLookup and addon.DecorToAchievementLookup[recordID]
    if not achievementID or addon:IsDecorCollected(recordID) or addon:IsAchievementCompleted(achievementID) then
        return nil
    end

    local value = GetAchievementLinkSafe(achievementID)
        or (SOURCE_ACHIEVEMENT_COLOR .. addon:GetAchievementName(achievementID) .. COLOR_RESET)
    local isReward = addon.DecorVendorGateRewards and addon.DecorVendorGateRewards[recordID]
    local lineFormat = isReward and addon.L["VENDOR_GATE_REWARD_LINE"] or addon.L["VENDOR_GATE_REQUIRED_LINE"]
    return string.format(lineFormat, value)
end

local function FormatSelectedVendorSource(vendorDetails, recordID)
    if not vendorDetails or not vendorDetails.vendorName then return nil end

    local lines = {}
    local category = addon.L["PROGRESS_SOURCE_VENDORS"] or "Vendors"
    if vendorDetails.isPromotional then
        category = category .. " - " .. (addon.L["SOURCE_PROMOTIONAL"] or "Promotional")
    end

    local categoryLine = FormatSourceLine(addon.L["DETAILS_SOURCE_CATEGORY"], category)
    if categoryLine then table.insert(lines, categoryLine) end

    if HasMultipleDefaultVendors(vendorDetails) then
        for _, option in ipairs(vendorDetails.allVendors) do
            local vendorLine = FormatCompactVendorSourceLine(option)
            if vendorLine then table.insert(lines, vendorLine) end
        end
    else
        local vendorLine = FormatSourceLine(
            addon.L["DETAILS_SOURCE_VENDOR"],
            FormatVendorName(vendorDetails)
        )
        if vendorLine then table.insert(lines, vendorLine) end

        local zoneLine = FormatSourceLine(
            addon.L["DETAILS_SOURCE_ZONE"],
            vendorDetails.zoneName
        )
        if zoneLine then table.insert(lines, zoneLine) end

        local costText = FormatSelectedVendorCost(vendorDetails)
        local costLine = FormatSourceLine(addon.L["DETAILS_SOURCE_COST"], costText)
        if costLine then table.insert(lines, costLine) end
    end

    local achievementLine = FormatVendorGateAchievement(recordID)
    if achievementLine then table.insert(lines, achievementLine) end

    return #lines > 0 and table.concat(lines, "\n") or nil
end

local function ShouldUseVendorSource(vendorDetails, record, isPromo)
    if not vendorDetails then return false end
    if vendorDetails.contextKind ~= "default" then return true end
    if HasMultipleDefaultVendors(vendorDetails) then return true end

    return vendorDetails.cost ~= nil
        or not record.sourceText
        or record.sourceText == ""
        or isPromo
end

function Preview:GetSelectionContextKey(recordID)
    local vendorDetails = GetSelectedVendorDecorDetails(recordID)
    if vendorDetails then
        -- The clicked place decides what the waypoint button does
        local location = addon.VendorsTab and addon.VendorsTab.selectedVendorLocation
        return "VENDORS:"
            .. tostring(vendorDetails.contextKind or "unknown")
            .. ":"
            .. tostring(vendorDetails.npcId)
            .. ":"
            .. (vendorDetails.zoneName or "")
            .. ":"
            .. (location and table.concat({ location.uiMapId, location.x, location.y }, ",") or "")
            .. ":"
            .. tostring(recordID), vendorDetails
    end
    return "RECORD:" .. tostring(recordID)
end

-- Helper: Format category path as "Category > Subcategory"
function Preview:FormatCategoryPath(record)
    local categoryID = record.categoryIDs and record.categoryIDs[1]
    local catInfo = categoryID and addon:GetCategoryInfo(categoryID)
    if not catInfo or not catInfo.name then return "" end

    local subcategoryID = record.subcategoryIDs and record.subcategoryIDs[1]
    local subInfo = subcategoryID and addon:GetSubcategoryInfo(subcategoryID)
    if not subInfo or not subInfo.name then return catInfo.name end

    return catInfo.name .. " > " .. subInfo.name
end

function Preview:Create()
    if self.frame then return self.frame end

    -- Use MainFrame's preview region instead of creating separate frame
    local region = addon.MainFrame and addon.MainFrame.previewRegion
    if not region then
        addon:Debug("PreviewFrame: MainFrame.previewRegion not ready")
        return nil
    end

    self.frame = region  -- Reuse region for API compatibility

    -- Create content directly in region (no backdrop needed - inherits main window)
    self:CreateContentArea()

    addon:Debug("PreviewFrame created (integrated)")
    return region
end

function Preview:CreateContentArea()
    local region = self.frame

    -- Details area (top portion, dynamic height) - no background, inherits main frame
    local details = CreateFrame("Frame", nil, region)
    details:SetPoint("TOPLEFT", region, "TOPLEFT", DIVIDER_OFFSET, 0)
    details:SetPoint("TOPRIGHT", region, "TOPRIGHT", 0, 0)
    details:SetHeight(DETAILS_MIN_HEIGHT)  -- Initial minimum, recalculated on content update
    self.detailsArea = details

    -- Create identity block in details area (item name is first row)
    self:CreateIdentityBlock()

    -- Separator between details and model
    local separator = region:CreateTexture(nil, "ARTWORK")
    separator:SetHeight(1)
    separator:SetPoint("TOPLEFT", details, "BOTTOMLEFT", 0, 0)
    separator:SetPoint("TOPRIGHT", details, "BOTTOMRIGHT", 0, 0)
    separator:SetColorTexture(0.3, 0.3, 0.3, 0.8)
    self.detailsSeparator = separator

    -- Model area (below details, fills remaining space)
    local modelArea = CreateFrame("Frame", nil, region)
    modelArea:SetPoint("TOPLEFT", separator, "BOTTOMLEFT", 0, 0)
    modelArea:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", 0, 0)
    self.modelArea = modelArea

    -- Model background (solid black for 3D)
    local modelBg = modelArea:CreateTexture(nil, "BACKGROUND")
    modelBg:SetAllPoints()
    modelBg:SetColorTexture(0, 0, 0, 1)

    -- Create ModelScene in model area
    self:CreateModelScene()
    self:CreateFallbackUI()
    self:CreateWidthPresets()
    self:SetDetailsPanelShown(false)
end

function Preview:SetDetailsPanelShown(shown)
    if not self.detailsArea or not self.modelArea then return end

    self.detailsArea:SetShown(shown)
    if self.detailsSeparator then
        self.detailsSeparator:SetShown(shown)
    end

    self.modelArea:ClearAllPoints()
    if shown and self.detailsSeparator then
        self.modelArea:SetPoint("TOPLEFT", self.detailsSeparator, "BOTTOMLEFT", 0, 0)
    else
        self.modelArea:SetPoint("TOPLEFT", self.frame, "TOPLEFT", DIVIDER_OFFSET, 0)
    end
    self.modelArea:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", 0, 0)
end

function Preview:CreateModelScene()
    local modelScene = CreateFrame("ModelScene", nil, self.modelArea, "ModelSceneMixinTemplate")
    modelScene:SetAllPoints()
    modelScene:TransitionToModelSceneID(DEFAULT_SCENE_ID, CAMERA_IMMEDIATE, CAMERA_DISCARD, true)
    modelScene:Hide()  -- Prevent Blizzard OnUpdate from firing before layout resolves dimensions
    self.modelScene = modelScene
    self.currentSceneID = DEFAULT_SCENE_ID  -- Track current scene to avoid unnecessary transitions
    self.sceneCameraBaselines = self.sceneCameraBaselines or {}

    -- Enable ModelScene mouse interaction for drag rotation.
    modelScene:EnableMouse(true)

    -- Enable mouse wheel zoom
    modelScene:EnableMouseWheel(true)
    modelScene:SetScript("OnMouseWheel", function(_, delta)
        self:OnModelSceneMouseWheel(delta)
    end)

    -- Per-frame camera updates (inverted drag + auto-rotation).
    -- Uses a child frame instead of HookScript to avoid taint on SetCameraOrientationByYawPitchRoll.
    self:CreateCameraUpdateDriver(modelScene)
end

function Preview:OnModelSceneMouseWheel(delta)
    local camera = self.modelScene and self.modelScene:GetActiveCamera()
    if not camera or not camera.ZoomByPercent then return end

    camera:ZoomByPercent(delta * ZOOM_STEP)
end

function Preview:GetActiveOrbitCamera()
    local camera = self.modelScene and self.modelScene:GetActiveCamera()
    if not camera or not camera.GetCameraType then return nil end
    if camera:GetCameraType() ~= "OrbitCamera" then return nil end
    return camera
end

function Preview:ConfigureOrbitCameraControls(camera)
    if not camera then return end

    if camera.SetLeftMouseButtonXMode then
        camera:SetLeftMouseButtonXMode(ORBIT_MOUSE_YAW, true)
    end
    if camera.SetLeftMouseButtonYMode then
        camera:SetLeftMouseButtonYMode(ORBIT_MOUSE_PITCH, true)
    end
    if camera.SetRightMouseButtonXMode then
        camera:SetRightMouseButtonXMode(ORBIT_MOUSE_PAN_HORIZONTAL, true)
    end
    if camera.SetRightMouseButtonYMode then
        camera:SetRightMouseButtonYMode(ORBIT_MOUSE_PAN_VERTICAL, true)
    end
    if camera.SetMouseWheelMode then
        camera:SetMouseWheelMode(ORBIT_MOUSE_ZOOM, false)
    end
end

function Preview:CreateCameraUpdateDriver(modelScene)
    local lastPitchCamera = nil
    local lastPitchValue = nil

    local updateDriver = CreateFrame("Frame", nil, modelScene)
    updateDriver:SetScript("OnUpdate", function(_, elapsed)
        if not modelScene:IsShown() then return end
        local autoRotate = addon.db and addon.db.settings.autoRotatePreview
        local isLeftMouseDown = modelScene:IsLeftMouseButtonDown()
        if not isLeftMouseDown then
            lastPitchCamera = nil
            lastPitchValue = nil
            if not autoRotate then return end
        end

        if modelScene:GetWidth() == 0 or modelScene:GetHeight() == 0 then return end

        local camera = modelScene:GetActiveCamera()
        if not camera then return end

        -- Inverted vertical drag
        if isLeftMouseDown and camera.GetPitch and camera.SetPitch then
            local currentPitch = camera:GetPitch()
            if lastPitchCamera ~= camera or lastPitchValue == nil then
                lastPitchCamera = camera
                lastPitchValue = currentPitch
            else
                local pitchDelta = currentPitch - lastPitchValue
                if pitchDelta ~= 0 then
                    camera:SetPitch(lastPitchValue - pitchDelta)
                    if camera.SnapToTargetInterpolationPitch then
                        camera:SnapToTargetInterpolationPitch()
                    end
                end
                lastPitchValue = camera:GetPitch()
            end
        end

        -- Auto-rotation
        if not autoRotate or isLeftMouseDown or modelScene:IsRightMouseButtonDown() then return end

        local yaw = camera:GetYaw() or 0
        camera:SetYaw((yaw + elapsed * ROTATION_SPEED) % (math.pi * 2))
        if camera.SnapToTargetInterpolationYaw then
            camera:SnapToTargetInterpolationYaw()
        end
    end)

    return updateDriver
end

function Preview:CaptureSceneCameraBaseline(sceneID, camera)
    if not sceneID or not camera or not camera.GetYaw or not camera.GetPitch then return end
    if self.sceneCameraBaselines[sceneID] then return end

    local minZoomDistance = camera.GetMinZoomDistance and camera:GetMinZoomDistance() or nil
    local maxZoomDistance = camera.GetMaxZoomDistance and camera:GetMaxZoomDistance() or nil

    self.sceneCameraBaselines[sceneID] = {
        yaw = camera:GetYaw(),
        pitch = camera:GetPitch(),
        minZoomDistance = minZoomDistance,
        maxZoomDistance = maxZoomDistance,
    }
end

function Preview:ResetCameraToSceneBaseline(sceneID, camera)
    local baseline = self.sceneCameraBaselines and self.sceneCameraBaselines[sceneID]
    if not baseline or not camera then return end

    if camera.SetYaw then
        camera:SetYaw(baseline.yaw)
        if camera.SnapToTargetInterpolationYaw then
            camera:SnapToTargetInterpolationYaw()
        end
    end

    if camera.SetPitch then
        camera:SetPitch(baseline.pitch)
        if camera.SnapToTargetInterpolationPitch then
            camera:SnapToTargetInterpolationPitch()
        end
    end
end

function Preview:ApplySceneZoomRange(sceneID, camera)
    local baseline = self.sceneCameraBaselines and self.sceneCameraBaselines[sceneID]
    if not baseline or not camera then return end
    if not camera.SetMinZoomDistance or not camera.SetMaxZoomDistance then return end

    local minZoomDistance = baseline.minZoomDistance
    local maxZoomDistance = baseline.maxZoomDistance
    if not minZoomDistance or not maxZoomDistance then return end

    local extendedMinZoomDistance = math.max(0.05, minZoomDistance * PREVIEW_MIN_ZOOM_SCALE)
    if extendedMinZoomDistance > maxZoomDistance then
        extendedMinZoomDistance = maxZoomDistance
    end

    camera:SetMaxZoomDistance(maxZoomDistance)
    camera:SetMinZoomDistance(extendedMinZoomDistance)

    if camera.SnapToTargetInterpolationZoom then
        camera:SnapToTargetInterpolationZoom()
    end
end

function Preview:CreateFallbackUI()
    -- Fallback container: shown when model cannot load (displays icon + message)
    local fallback = CreateFrame("Frame", nil, self.modelArea)
    fallback:SetAllPoints()
    fallback:Hide()
    self.fallbackContainer = fallback

    local icon = fallback:CreateTexture(nil, "ARTWORK")
    icon:SetSize(64, 64)
    icon:SetPoint("CENTER", 0, 20)
    self.fallbackIcon = icon

    local message = addon:CreateFontString(fallback, "OVERLAY", "GameFontNormalLarge")
    message:SetPoint("TOP", icon, "BOTTOM", 0, -12)
    message:SetTextColor(unpack(COLORS.TEXT_TERTIARY))
    self.fallbackMessage = message

    -- Placeholder: shown when no item selected
    local placeholder = addon:CreateFontString(self.modelArea, "OVERLAY", "GameFontNormalLarge")
    placeholder:SetPoint("CENTER")
    placeholder:SetText(addon.L["PREVIEW_NO_SELECTION"])
    placeholder:SetTextColor(unpack(COLORS.TEXT_TERTIARY))
    self.placeholderText = placeholder
end

function Preview:CreateWidthPresets()
    local BUTTON_WIDTH = 18
    local BUTTON_SPACING = 2

    local container = CreateFrame("Frame", nil, self.modelArea)
    container:SetSize(#WIDTH_PRESETS * (BUTTON_WIDTH + BUTTON_SPACING), 16)
    container:SetPoint("BOTTOMRIGHT", self.modelArea, "BOTTOMRIGHT", -21, 1)
    container:SetFrameLevel(self.modelArea:GetFrameLevel() + 10)

    self.widthPresetButtons = {}

    for i, presetWidth in ipairs(WIDTH_PRESETS) do
        local btn = CreateFrame("Button", nil, container)
        btn:SetSize(BUTTON_WIDTH, 14)
        btn:SetPoint("LEFT", container, "LEFT", (i - 1) * (BUTTON_WIDTH + BUTTON_SPACING), 0)

        local label = addon:CreateFontString(btn, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER")
        label:SetText(string.rep(".", i))  -- ".", "..", "..."
        label:SetTextColor(unpack(COLOR_PRESET_INACTIVE))
        btn.label = label
        btn.width = presetWidth

        btn:SetScript("OnEnter", function()
            label:SetTextColor(unpack(COLOR_PRESET_HOVER))
        end)

        btn:SetScript("OnLeave", function()
            self:UpdateWidthPresetHighlight()
        end)

        btn:SetScript("OnClick", function()
            if addon.MainFrame then
                addon.MainFrame:SetPreviewWidth(presetWidth)
                self:UpdateWidthPresetHighlight()
                self:UpdateMetadataLayout()
                -- Reflow details after layout processes the new width
                C_Timer.After(0, function()
                    self:RecalculateDetailsHeight()
                end)
            end
        end)

        self.widthPresetButtons[i] = btn
    end

    self:UpdateWidthPresetHighlight()
end

function Preview:UpdateWidthPresetHighlight()
    local buttons = self.widthPresetButtons
    if not buttons then return end

    local currentWidth = addon.MainFrame and addon.MainFrame:GetPreviewWidth()
        or addon.CONSTANTS.PREVIEW_DEFAULT_WIDTH

    for _, btn in ipairs(buttons) do
        local isActive = btn.width == currentWidth
        btn.label:SetTextColor(unpack(isActive and COLOR_PRESET_ACTIVE or COLOR_PRESET_INACTIVE))
    end
end

-- ============================================================================
-- Details Panel (1C.6 + 1C.7)
-- ============================================================================

function Preview:CreateIdentityBlock()
    local details = self.detailsArea

    -- Item name (at top of details area, no icon)
    local name = addon:CreateFontString(details, "OVERLAY", "GameFontNormalLarge")
    name:SetPoint("TOPLEFT", details, "TOPLEFT", PADDING, -PADDING)
    name:SetPoint("RIGHT", details, "RIGHT", -PADDING, 0)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(true)
    name:SetMaxLines(2)
    name:SetTextColor(1, 1, 1)
    self.detailsName = name

    -- Owned count (below name)
    local owned = addon:CreateFontString(details, "OVERLAY", "GameFontHighlight")
    owned:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
    owned:SetTextColor(0.7, 0.7, 0.7)
    self.detailsOwned = owned

    -- Placed count (inline, right of owned)
    local placed = addon:CreateFontString(details, "OVERLAY", "GameFontHighlight")
    placed:SetPoint("LEFT", owned, "RIGHT", 8, 0)
    placed:SetTextColor(0.4, 0.8, 0.4)
    self.detailsPlaced = placed

    -- Source text container (hyperlink-enabled for currency/quest/item tooltips)
    local sourceContainer = CreateFrame("Frame", nil, details)
    sourceContainer:SetPoint("TOPLEFT", owned, "BOTTOMLEFT", 0, -ROW_GAP)
    sourceContainer:SetPoint("RIGHT", details, "RIGHT", -PADDING, 0)
    sourceContainer:SetHeight(60)  -- Resized based on content
    sourceContainer:SetHyperlinksEnabled(true)
    sourceContainer:SetScript("OnHyperlinkEnter", function(frame, link)
        GameTooltip:SetOwner(frame, "ANCHOR_CURSOR_RIGHT", 10, 0)
        local achievementID = GetAchievementIDFromLink(link)
        -- By ID, so the tooltip shows current progress rather than the link's snapshot.
        if achievementID and GameTooltip.SetAchievementByID then
            GameTooltip:SetAchievementByID(achievementID)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(addon.L["VENDOR_GATE_CLICK_HINT"], 0.5, 0.8, 1, true)
        else
            GameTooltip:SetHyperlink(link)
        end
        GameTooltip:Show()
    end)
    sourceContainer:SetScript("OnHyperlinkLeave", function()
        GameTooltip:Hide()
    end)
    -- Click tracks or untracks the achievement; shift-click links it in chat.
    sourceContainer:SetScript("OnHyperlinkClick", function(_, link, text)
        local achievementID = GetAchievementIDFromLink(link)
        if not achievementID then return end
        if IsModifiedClick("CHATLINK") then
            if ChatFrameUtil and ChatFrameUtil.InsertLink then
                ChatFrameUtil.InsertLink(GetAchievementLinkSafe(achievementID) or text)
            end
            return
        end
        addon:ToggleAchievementTracking(achievementID)
    end)
    self.sourceContainer = sourceContainer

    local source = addon:CreateFontString(sourceContainer, "OVERLAY", "GameFontHighlight")
    source:SetAllPoints()
    source:SetJustifyH("LEFT")
    source:SetJustifyV("TOP")
    source:SetWordWrap(true)
    if source.SetSpacing then
        source:SetSpacing(SOURCE_LINE_SPACING)
    end
    source:SetTextColor(0.8, 0.8, 0.8)
    self.detailsSource = source

    -- ========== Metadata Section (1C.7) ==========
    -- Row 1: Size + Place (always on first row)
    local sizeLabel = addon:CreateFontString(details, "OVERLAY", "GameFontHighlight")
    sizeLabel:SetPoint("TOPLEFT", sourceContainer, "BOTTOMLEFT", 0, -ROW_GAP - METADATA_GAP)
    sizeLabel:SetText(addon.L["DETAILS_SIZE"])
    sizeLabel:SetTextColor(0.5, 0.5, 0.5)
    self.detailsSizeLabel = sizeLabel

    local sizeValue = addon:CreateFontString(details, "OVERLAY", "GameFontHighlight")
    sizeValue:SetPoint("LEFT", sizeLabel, "RIGHT", 4, 0)
    sizeValue:SetTextColor(1, 1, 1)
    self.detailsSize = sizeValue

    local placeLabel = addon:CreateFontString(details, "OVERLAY", "GameFontHighlight")
    placeLabel:SetPoint("LEFT", sizeValue, "RIGHT", 12, 0)
    placeLabel:SetText(addon.L["DETAILS_PLACE"])
    placeLabel:SetTextColor(0.5, 0.5, 0.5)

    local placeValue = addon:CreateFontString(details, "OVERLAY", "GameFontHighlight")
    placeValue:SetPoint("LEFT", placeLabel, "RIGHT", 4, 0)
    placeValue:SetTextColor(1, 1, 1)
    self.detailsPlacement = placeValue

    -- Dyeable + Category (position set dynamically based on preview width)
    local dyeableValue = addon:CreateFontString(details, "OVERLAY", "GameFontHighlight")
    self.detailsDyeable = dyeableValue

    local categoryValue = addon:CreateFontString(details, "OVERLAY", "GameFontHighlight")
    categoryValue:SetJustifyH("LEFT")
    categoryValue:SetTextColor(unpack(COLOR_CATEGORY))
    self.detailsCategory = categoryValue

    -- ========== Actions Row (1C.9) ==========
    self:CreateActionsRow(details, sizeLabel)  -- Initial anchor, updated by UpdateMetadataLayout

    -- Set initial metadata layout based on preview width
    self:UpdateMetadataLayout()

    -- Initialize with placeholder state
    self:ClearDetails()
end


function Preview:CreateActionsRow(details, anchorElement)
    addon:CreateActionsRow(self, details, anchorElement, ROW_GAP, PADDING)

    local patchValue = addon:CreateFontString(self.actionsRow, "OVERLAY", "GameFontHighlight")
    patchValue:SetPoint("RIGHT", self.actionsRow, "RIGHT", 0, 0)
    patchValue:SetTextColor(1, 1, 1)
    patchValue:Hide()
    self.detailsAddedPatch = patchValue

    local patchLabel = addon:CreateFontString(self.actionsRow, "OVERLAY", "GameFontHighlight")
    patchLabel:SetPoint("RIGHT", patchValue, "LEFT", -4, 0)
    patchLabel:SetText(addon.L["DETAILS_ADDED_PATCH"])
    patchLabel:SetTextColor(0.5, 0.5, 0.5)
    patchLabel:Hide()
    self.detailsAddedPatchLabel = patchLabel
end

function Preview:UpdateWishlistButton()
    if not self.wishlistButton then return end
    self.wishlistButton:UpdateState(self.currentRecordID)
end

function Preview:UpdateDetails(record, vendorDetails)
    if not record then
        self:ClearDetails()
        self:SetDetailsPanelShown(false)
        return
    end

    self:SetDetailsPanelShown(true)

    -- Name
    self.detailsName:SetText(record.name or addon.L["UNKNOWN"])
    self.detailsName:SetTextColor(1, 1, 1)

    -- Owned count (use totalOwned = placed + storage + redeemable)
    if record.totalOwned and record.totalOwned > 0 then
        self.detailsOwned:SetText(string.format(addon.L["DETAILS_OWNED"], record.totalOwned))
        self.detailsOwned:SetTextColor(0.2, 0.8, 0.2)
    else
        self.detailsOwned:SetText(addon.L["DETAILS_NOT_OWNED"])
        self.detailsOwned:SetTextColor(0.6, 0.6, 0.6)
    end

    -- Placed count (inline with owned)
    if record.numPlaced and record.numPlaced > 0 then
        self.detailsPlaced:SetText(string.format(addon.L["DETAILS_PLACED"], record.numPlaced))
        self.detailsPlaced:Show()
    else
        self.detailsPlaced:SetText("")
        self.detailsPlaced:Hide()
    end

    -- Source (hyperlink-enabled container handles tooltips automatically).
    -- Vendors tab selections show selected-vendor source/cost here instead of duplicating it in rows.
    -- A fresh detail refresh resolves the current seller. ShowDecor supplies false when it already found none.
    if vendorDetails == nil then vendorDetails = GetSelectedVendorDecorDetails(record.recordID) end
    if vendorDetails and vendorDetails.contextKind == "default" and addon.GetAllVendorDecorDetails then
        vendorDetails.allVendors = addon:GetAllVendorDecorDetails(record.recordID)
    end
    local isPromo = addon:IsPromoDecor(record.recordID)
    local useVendorSource = ShouldUseVendorSource(vendorDetails, record, isPromo)
    local selectedVendorSource = useVendorSource and FormatSelectedVendorSource(vendorDetails, record.recordID) or nil
    local pendingNativeSourceItemID
    if selectedVendorSource then
        self.detailsSource:SetText(selectedVendorSource)
    else
        local sourceText, pendingItemID = addon:FormatNativeSourceText(record)
        if sourceText and sourceText ~= "" then
            pendingNativeSourceItemID = pendingItemID
            if isPromo then
                self.detailsSource:SetText(sourceText .. " — " .. addon.L["SOURCE_PROMOTIONAL"])
            else
                self.detailsSource:SetText(sourceText)
            end
        elseif isPromo then
            self.detailsSource:SetText(addon.L["SOURCE_PROMOTIONAL"])
        else
            self.detailsSource:SetText(addon.L["DETAILS_SOURCE_UNKNOWN"])
        end
    end
    local collectedLine = FormatCollectedLine(record)
    if collectedLine then
        self.detailsSource:SetText(collectedLine .. "\n" .. (self.detailsSource:GetText() or ""))
    end
    -- After the text is set: a cached item's name can arrive inside this call and re-render
    -- with the name, which the older text above must not overwrite
    if pendingNativeSourceItemID then
        local pendingItemID = pendingNativeSourceItemID
        addon:RequestNativeSourceItemCostName(pendingItemID)
    end
    self.sourceContainer:SetHeight(self.detailsSource:GetStringHeight() or 20)

    -- ========== Metadata (1C.7) ==========

    -- Size (use localized name or dash if no size)
    self.detailsSize:SetText(record.sizeKey and addon.L[record.sizeKey] or "-")

    -- Place
    local placement = {}
    if record.isIndoors then table.insert(placement, addon.L["PLACEMENT_IN"]) end
    if record.isOutdoors then table.insert(placement, addon.L["PLACEMENT_OUT"]) end
    self.detailsPlacement:SetText(#placement > 0 and table.concat(placement, "/") or "-")

    -- Dyeable
    if record.canCustomize then
        self.detailsDyeable:SetText(addon.L["DETAILS_DYEABLE"])
        self.detailsDyeable:SetTextColor(0.6, 0.8, 1)  -- Light blue
    else
        self.detailsDyeable:SetText(addon.L["DETAILS_NOT_DYEABLE"])
        self.detailsDyeable:SetTextColor(0.5, 0.5, 0.5)  -- Gray
    end

    -- Category (show "Category > Subcategory" format)
    self.detailsCategory:SetText(self:FormatCategoryPath(record))

    if record.addedPatch and record.addedPatch ~= "" then
        self.detailsAddedPatch:SetText(record.addedPatch)
        self.detailsAddedPatch:Show()
        self.detailsAddedPatchLabel:Show()
    else
        self.detailsAddedPatch:SetText("")
        self.detailsAddedPatch:Hide()
        self.detailsAddedPatchLabel:Hide()
    end

    -- ========== Actions (1C.9) ==========
    self:UpdateActionButtons(record)

    -- Recalculate height after content is set
    self:RecalculateDetailsHeight()
end

function Preview:ClearDetails()
    if not self.detailsName then return end  -- Not yet created

    self.detailsName:SetText(addon.L["PREVIEW_NO_SELECTION"])
    self.detailsName:SetTextColor(0.5, 0.5, 0.5)
    self.detailsOwned:SetText("")
    self.detailsPlaced:SetText("")
    self.detailsPlaced:Hide()
    self.detailsSource:SetText("")
    self.detailsSize:SetText("-")
    self.detailsPlacement:SetText("-")
    self.detailsDyeable:SetText("")
    self.detailsCategory:SetText("")
    if self.detailsAddedPatch then
        self.detailsAddedPatch:SetText("")
        self.detailsAddedPatch:Hide()
        self.detailsAddedPatchLabel:Hide()
    end
    -- Reset action buttons to disabled state (wishlist uses UpdateWishlistButton which handles nil recordID)
    self:UpdateWishlistButton()
    if self.trackButton then
        local isVendor = GetVendorsTrackingContext() ~= nil
        addon:ApplyTrackButtonState(self.trackButton, false, false, isVendor)
    end
    if self.linkButton then
        self.linkButton:SetEnabled(false)
    end
    if self.sellerNotice then
        self.sellerNotice:UpdateState(nil)
    end

    -- Reset to minimum height
    self.detailsArea:SetHeight(DETAILS_MIN_HEIGHT)
end

function Preview:RecalculateDetailsHeight()
    if not self.detailsArea then return end

    local height = PADDING  -- Top padding

    -- Name (up to 2 lines, word wrapped)
    height = height + self.detailsName:GetStringHeight()
    height = height + SPACING_SMALL

    -- Owned (1 line, may be empty)
    local ownedText = self.detailsOwned:GetText()
    if ownedText and ownedText ~= "" then
        height = height + self.detailsOwned:GetStringHeight()
    end
    height = height + ROW_GAP

    -- Source (FontString); the rows below hang on its container, so an empty one shrinks too
    local sourceText = self.detailsSource:GetText()
    local sourceHeight = sourceText and sourceText ~= "" and self.detailsSource:GetStringHeight() or 1
    self.sourceContainer:SetHeight(sourceHeight)
    height = height + sourceHeight + ROW_GAP + METADATA_GAP

    -- Metadata row(s) - layout depends on preview width
    height = height + self.detailsSize:GetStringHeight()
    if self.metadataTwoRows then
        -- Two-row layout: Size+Place on row 1, Dyeable+Category on row 2
        height = height + SPACING_SMALL
        height = height + self.detailsDyeable:GetStringHeight()
    end
    height = height + ROW_GAP

    -- Actions row (1C.9) - uses shared button height constant
    local AB = addon.CONSTANTS.ACTION_BUTTON
    height = height + AB.HEIGHT + 4  -- Button height + padding
    height = height + self.sellerNotice:FitHeight()
    height = height + PADDING  -- Bottom padding before divider

    -- Apply calculated height (with minimum)
    self.detailsArea:SetHeight(math.max(DETAILS_MIN_HEIGHT, height))
end

-- Small preset threshold for switching to two-row metadata layout
local SMALL_WIDTH_THRESHOLD = WIDTH_PRESETS[1]

function Preview:UpdateMetadataLayout()
    if not self.detailsDyeable or not self.detailsCategory then return end

    local currentWidth = addon.MainFrame and addon.MainFrame:GetPreviewWidth()
        or addon.CONSTANTS.PREVIEW_DEFAULT_WIDTH
    local useTwoRows = (currentWidth <= SMALL_WIDTH_THRESHOLD)

    -- Skip if layout hasn't changed
    if self.metadataTwoRows == useTwoRows then return end
    self.metadataTwoRows = useTwoRows

    -- Clear existing points before repositioning
    self.detailsDyeable:ClearAllPoints()
    self.detailsCategory:ClearAllPoints()
    self.actionsRow:ClearAllPoints()

    -- Position elements based on layout mode
    if useTwoRows then
        -- Two-row layout: Dyeable + Category on separate row below Size/Place
        self.detailsDyeable:SetPoint("TOPLEFT", self.detailsSizeLabel, "BOTTOMLEFT", 0, -SPACING_SMALL)
        self.detailsCategory:SetPoint("LEFT", self.detailsDyeable, "RIGHT", 12, 0)
        self.detailsCategory:SetPoint("RIGHT", self.detailsArea, "RIGHT", -PADDING, 0)
        self.actionsRow:SetPoint("TOPLEFT", self.detailsDyeable, "BOTTOMLEFT", 0, -ROW_GAP)
    else
        -- Single-row layout: All metadata on one line
        self.detailsDyeable:SetPoint("LEFT", self.detailsPlacement, "RIGHT", 12, 0)
        self.detailsCategory:SetPoint("LEFT", self.detailsDyeable, "RIGHT", 12, 0)
        self.actionsRow:SetPoint("TOPLEFT", self.detailsSizeLabel, "BOTTOMLEFT", 0, -ROW_GAP)
    end
    self.actionsRow:SetPoint("RIGHT", self.detailsArea, "RIGHT", -PADDING, 0)

    -- Category text truncation: only needed in two-row layout where width is constrained
    self.detailsCategory:SetWordWrap(not useTwoRows)

    -- Recalculate height for new layout
    self:RecalculateDetailsHeight()
end

-- Note: ESC handling is done by MainFrame (cascading: preview closes first, then MainFrame)

-- ============================================================================
-- Actions (1C.9)
-- ============================================================================

function Preview:UpdateActionButtons(record)
    if not self.trackButton or not self.linkButton then return end

    -- Wishlist button state
    self:UpdateWishlistButton()

    local recordID = (record and record.recordID) or self.currentRecordID
    local vendorsTab, npcId, zoneName = GetVendorsTrackingContext()

    -- Vendors tab: all items use vendor waypoint tracking
    if vendorsTab and recordID then
        local canTrack = vendorsTab:CanVendorTrackDecor(npcId, zoneName)
        addon:ApplyTrackButtonState(self.trackButton, canTrack, canTrack and vendorsTab:IsVendorDecorTracked(npcId, recordID, zoneName), true)
    else
        -- Native tracking behavior on non-Vendors tabs
        local canTrack = record and record.isTrackable
        addon:ApplyTrackButtonState(self.trackButton, canTrack, canTrack and addon:IsRecordTracked(record.recordID), false)
    end

    -- The Vendors tab names one seller, and its button is a waypoint already
    local onVendorsTab = addon.Tabs and addon.Tabs:IsSelected("VENDORS")
    self.sellerNotice:UpdateState(not onVendorsTab and recordID or nil, record and record.isTrackable)

    -- Link button is always enabled when an item is selected
    self.linkButton:SetEnabled(record ~= nil)
end

function Preview:OnTrackButtonClick()
    local recordID = self.currentRecordID
    local vendorsTab, npcId, zoneName = GetVendorsTrackingContext()
    if vendorsTab and recordID then
        vendorsTab:ToggleVendorDecorTracking(npcId, recordID, zoneName)
    else
        addon:ToggleTracking(recordID)
    end

    -- Update preview button state
    local record = recordID and addon:GetRecord(recordID)
    self:UpdateActionButtons(record)
end

function Preview:OnLinkButtonClick()
    addon:InsertItemChatLink(self.currentRecordID)
end

function Preview:OnLinkButtonRightClick()
    addon:OpenItemWowheadURL(self.currentRecordID, self.linkButton)
end

function Preview:ShowTrackButtonTooltip(btn)
    local recordID = self.currentRecordID
    local record = recordID and addon:GetRecord(recordID)
    local L = addon.L
    local vendorsTab, npcId, zoneName = GetVendorsTrackingContext()

    if vendorsTab and recordID then
        if not vendorsTab:CanVendorTrackDecor(npcId, zoneName) then
            addon:ShowTrackTooltip(btn, L["VENDORS_ACTION_TRACK"], L["VENDORS_ACTION_TRACK_DISABLED_TOOLTIP"], 1, 0.5, 0.5)
        elseif vendorsTab:IsVendorDecorTracked(npcId, recordID, zoneName) then
            addon:ShowTrackTooltip(btn, L["VENDORS_ACTION_UNTRACK"], L["VENDORS_ACTION_UNTRACK_TOOLTIP"], 1, 1, 1)
        else
            addon:ShowTrackTooltip(btn, L["VENDORS_ACTION_TRACK"], L["VENDORS_ACTION_TRACK_TOOLTIP"], 1, 1, 1)
        end
        return
    end

    if not record or not record.isTrackable then
        addon:ShowTrackTooltip(btn, L["ACTION_TRACK"], L["ACTION_TRACK_DISABLED_TOOLTIP"], 1, 0.5, 0.5)
    elseif addon:IsRecordTracked(recordID) then
        addon:ShowTrackTooltip(btn, L["ACTION_UNTRACK"], L["ACTION_UNTRACK_TOOLTIP"], 1, 1, 1)
    else
        addon:ShowTrackTooltip(btn, L["ACTION_TRACK"], L["ACTION_TRACK_TOOLTIP"], 1, 1, 1)
    end
end

function Preview:ShowLinkButtonTooltip(btn)
    addon:ShowActionLinkTooltip(btn)
end

-- ============================================================================
-- Model Display
-- ============================================================================

-- Helper to find actor in scene (scenes define actors via "decor" or "item" tags)
function Preview:GetActor()
    if not self.modelScene then return nil end
    return self.modelScene:GetActorByTag("decor") or self.modelScene:GetActorByTag("item")
end

function Preview:ShowDecor(recordID)
    local contextKey, vendorDetails = self:GetSelectionContextKey(recordID)
    if recordID == self.currentRecordID and contextKey == self.currentContextKey
        and not self.modelReloadNeeded then
        return
    end

    if not self.frame then
        self:Create()
    end

    -- A tab or a saved selection can hand back an item hidden since it was picked
    if not addon:ShouldDisplayDecor(recordID) then
        self:ClearModel()
        return
    end

    local record = addon:ResolveRecord(recordID)
    if not record then
        -- Item not in catalog (HiddenInCatalog flag) - show name via shared fallback chain
        self.placeholderText:Hide()
        self.currentRecordID = recordID
        self.currentContextKey = contextKey
        self:SetDetailsPanelShown(true)
        self:ClearDetails()
        self:UpdateActionButtons(nil)
        self.detailsName:SetText(addon:ResolveDecorName(recordID, nil))
        self.detailsName:SetTextColor(1, 1, 1)
        local sourceText = addon:WithDropPrice(recordID, addon:GetDropSourceText(recordID))
        if sourceText and sourceText ~= "" then
            self.detailsSource:SetText(sourceText)
        end
        local addedPatch = addon.DecorAddedPatchByRecordID and addon.DecorAddedPatchByRecordID[recordID]
        if addedPatch and addedPatch ~= "" then
            self.detailsAddedPatch:SetText(addedPatch)
            self.detailsAddedPatch:Show()
            self.detailsAddedPatchLabel:Show()
        end
        self:RecalculateDetailsHeight()
        local fallbackIcon, fallbackIconType = addon:ResolveDecorIcon(recordID)
        self:ShowFallback(addon.L["PREVIEW_NOT_IN_CATALOG"], fallbackIcon, fallbackIconType)
        self.modelReloadNeeded = false
        return
    end

    self.placeholderText:Hide()
    self.currentRecordID = recordID
    self.currentContextKey = contextKey

    -- Update details panel (1C.6 + 1C.7)
    if record.recordID ~= recordID then
        vendorDetails = GetSelectedVendorDecorDetails(record.recordID)
    end
    self:UpdateDetails(record, vendorDetails or false)

    -- No model asset available - show fallback with icon
    if not record.modelAsset then
        self:ShowFallback(addon.L["PREVIEW_NO_MODEL"], record.icon, record.iconType)
        self.modelReloadNeeded = false
        return
    end

    -- Transition to appropriate scene preset (only if changed to avoid flash)
    local sceneID = record.modelSceneID or SCENE_PRESETS[record.size] or DEFAULT_SCENE_ID
    if sceneID ~= self.currentSceneID then
        self.modelScene:TransitionToModelSceneID(sceneID, CAMERA_IMMEDIATE, CAMERA_DISCARD, true)
        self.currentSceneID = sceneID
    end

    local camera = self:GetActiveOrbitCamera()
    if camera then
        self:ConfigureOrbitCameraControls(camera)
        self:CaptureSceneCameraBaseline(sceneID, camera)
        self:ApplySceneZoomRange(sceneID, camera)
        self:ResetCameraToSceneBaseline(sceneID, camera)
    end

    local actor = self:GetActor()
    if not actor then
        self:ShowFallback(addon.L["PREVIEW_ERROR"], record.icon, record.iconType)
        self.modelReloadNeeded = false
        addon:Debug("Preview: no actor found in scene " .. sceneID)
        return
    end

    -- Configure and load model
    actor:SetPreferModelCollisionBounds(true)
    actor:SetModelByFileID(record.modelAsset)

    self:HideFallback()
    self.modelReloadNeeded = false
    addon:Debug("Preview showing model for: " .. record.name)
end

function Preview:ShowFallback(message, icon, iconType)
    if self.modelScene then self.modelScene:Hide() end

    -- Configure fallback icon
    if icon then
        addon:SetIcon(self.fallbackIcon, icon, iconType)
    end
    self.fallbackIcon:SetShown(icon ~= nil)
    self.fallbackMessage:SetText(message or "")
    self.fallbackContainer:Show()
    self.placeholderText:Hide()
end

function Preview:HideFallback()
    self.fallbackContainer:Hide()
    self.modelScene:Show()
end

function Preview:ClearModel()
    local actor = self:GetActor()
    if actor then actor:ClearModel() end
    if self.modelScene then self.modelScene:Hide() end

    self.currentRecordID = nil
    self.currentContextKey = nil
    self.currentSceneID = nil  -- Reset scene tracking for fresh state
    self.modelReloadNeeded = false
    self:ClearDetails()
    self:SetDetailsPanelShown(false)
    self.fallbackContainer:Hide()
    self.placeholderText:Show()
end

-- ============================================================================
-- Visibility
-- ============================================================================

function Preview:Show()
    if self:IsShown() then return true end

    if InCombatLockdown() then
        addon:Print(addon.L["COMBAT_LOCKDOWN_MESSAGE"])
        return false
    end

    if not addon.MainFrame or not addon.MainFrame.frame then
        addon:Debug("Preview:Show() - MainFrame not ready")
        return false
    end

    if not self.frame and not self:Create() then
        return false
    end

    addon.MainFrame:ExpandForPreview()
    return true
end

function Preview:IsShown()
    local region = addon.MainFrame and addon.MainFrame.previewRegion
    return region and region:IsShown()
end

function Preview:OnMainFrameHide()
    -- Explicitly hide ModelScene to free GPU resources
    -- (Frame hierarchy hides it, but explicit hide is Blizzard's pattern)
    if self.modelScene then
        self.modelScene:Hide()
    end
    if self.currentRecordID then
        self.modelReloadNeeded = true
    end
end

function Preview:OnMainFrameShow()
    if not self.currentRecordID or not self.modelReloadNeeded then return end
    if not self:IsShown() then return end

    self:ShowDecor(self.currentRecordID)
end

-- ============================================================================
-- Event Handlers
-- ============================================================================

-- Update preview when selection changes
addon:RegisterInternalEvent("RECORD_SELECTED", function(recordID)
    if not recordID then
        -- Selection cleared
        if Preview:IsShown() then
            Preview:ClearModel()
        end
        return
    end

    -- ShowDecor skips selections whose record and seller context are already displayed.
    if Preview:IsShown() then
        Preview:ShowDecor(recordID)
    end
end)

-- Clear preview when search changes (selection becomes invalid)
addon:RegisterInternalEvent("SEARCH_TEXT_CHANGED", function()
    if Preview:IsShown() then
        Preview:ClearModel()
    end
end)

-- Helper: Refresh action buttons for the current preview item
local function RefreshCurrentActionButtons()
    if not Preview:IsShown() or not Preview.currentRecordID then return end
    local record = addon:ResolveRecord(Preview.currentRecordID)
    Preview:UpdateActionButtons(record)
end

-- Update track button when tracking state changes externally (no recordID: any item)
addon:RegisterInternalEvent("TRACKING_CHANGED", function(recordID)
    if recordID == nil or Preview.currentRecordID == recordID then
        RefreshCurrentActionButtons()
    end
end)

addon:RegisterInternalEvent("VENDOR_TRACKING_CHANGED", function()
    RefreshCurrentActionButtons()
end)

addon:RegisterInternalEvent("TAB_CHANGED", function()
    if Preview:IsShown() then
        Preview:ClearModel()
    end
end)

-- Update wishlist button when wishlist changes (could be toggled from grid)
addon:RegisterInternalEvent("WISHLIST_CHANGED", function(recordID, isWishlisted)
    if Preview.currentRecordID == recordID then
        Preview:UpdateWishlistButton()
    end
end)

addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, function(recordID)
    if not Preview:IsShown() or not Preview.currentRecordID then return end
    if recordID ~= nil and recordID ~= Preview.currentRecordID then return end
    if not addon:ShouldDisplayDecor(Preview.currentRecordID) then
        Preview:ClearModel()
    end
end)

local function RefreshCurrentDetails(recordID)
    if not Preview:IsShown() or not Preview.currentRecordID then return end
    if recordID ~= nil and recordID ~= Preview.currentRecordID then return end
    -- ResolveRecord also finds decor missing from the catalog that is not cached
    local record = addon:ResolveRecord(Preview.currentRecordID)
    if record then Preview:UpdateDetails(record) end
end

-- Update preview details when ownership changes (owned/placed counts)
addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", RefreshCurrentDetails)

-- The line about a vendor's achievement goes away once it is earned
addon:RegisterInternalEvent(addon.Events.ACHIEVEMENT_COMPLETION_CHANGED, function() RefreshCurrentDetails() end)
