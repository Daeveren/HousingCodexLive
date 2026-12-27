--[[
    Housing Codex - SettingsPanel.lua
    WoW native Settings UI integration (Settings > AddOns > Housing Codex)
]]

local _, addon = ...

addon.Settings = {}

-- Shared keybind helpers (defined in Init.lua)
local BINDING_ACTION = addon.BINDING_ACTION
local GetKeybindDisplayText = addon.GetKeybindDisplayText
local L = addon.L

-- True when action has exactly these keys, in this order
local function HasKeys(action, keys)
    local current = { GetBindingKey(action) }
    if #current ~= #keys then return false end
    for i, key in ipairs(keys) do
        if current[i] ~= key then return false end
    end
    return true
end

-- Gives action its former keys again, in their order; true when reading them back agrees
local function RestoreKeys(action, keys)
    if not HasKeys(action, keys) then
        for _, key in ipairs({ GetBindingKey(action) }) do SetBinding(key, nil) end
        for _, key in ipairs(keys) do SetBinding(key, action) end
    end
    return HasKeys(action, keys)
end

-- WoW can refuse a binding change, and closing the Settings window saves the bindings as they
-- stand, so a refused change is undone at once
local function UndoBindingChange(oldKeys, otherAction, otherKeys)
    local restored = RestoreKeys(BINDING_ACTION, oldKeys)
    if otherKeys then
        restored = RestoreKeys(otherAction, otherKeys) and restored
    end
    addon:Print(restored and L["OPTIONS_KEYBIND_FAILED"] or L["OPTIONS_KEYBIND_RESTORE_FAILED"])
end

-- Unbinds the given toggle keys; false when WoW kept one of them
local function UnbindToggleKeys(key1, key2)
    if key1 then SetBinding(key1, nil) end
    if key2 then SetBinding(key2, nil) end
    return not (key1 and GetBindingAction(key1) == BINDING_ACTION)
        and not (key2 and GetBindingAction(key2) == BINDING_ACTION)
end

-- Replace the toggle binding with fullKey, keeping any secondary binding
local function SetToggleBinding(fullKey)
    local oldKeys = { GetBindingKey(BINDING_ACTION) }
    local key1, key2 = oldKeys[1], oldKeys[2]
    local otherAction, otherKeys = GetBindingAction(fullKey), nil
    if otherAction and otherAction ~= "" and otherAction ~= BINDING_ACTION then
        otherKeys = { GetBindingKey(otherAction) }
    end

    local bound = UnbindToggleKeys(key1, key2) and SetBinding(fullKey, BINDING_ACTION)
    -- Preserve secondary binding (Blizzard RebindKeysInOrder pattern)
    if bound and key2 and key2 ~= fullKey then
        bound = SetBinding(key2, BINDING_ACTION)
    end

    if bound then
        SaveBindings(GetCurrentBindingSet())
    else
        UndoBindingChange(oldKeys, otherAction, otherKeys)
    end
end

-- Unbinds both the primary and the secondary toggle key
local function ClearToggleBinding()
    local oldKeys = { GetBindingKey(BINDING_ACTION) }
    local key1, key2 = oldKeys[1], oldKeys[2]
    if not key1 then return end

    if UnbindToggleKeys(key1, key2) then
        SaveBindings(GetCurrentBindingSet())
        addon:Debug("Keybind cleared via standard system")
    else
        UndoBindingChange(oldKeys)
    end
end

-- Keybind conflict confirmation dialog
StaticPopupDialogs["HOUSINGCODEX_KEYBIND_CONFLICT"] = {
    text = "%s",
    button1 = YES,
    button2 = NO,
    OnAccept = function(dialog, data)
        if InCombatLockdown() then return end
        SetToggleBinding(data.fullKey)
        if data.updateFunc then data.updateFunc() end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

StaticPopupDialogs["HOUSINGCODEX_CUSTOM_FONT_CONFIRM"] = {
    text = "%s",
    button1 = YES,
    button2 = NO,
    OnAccept = function(dialog, data)
        if not data then return end
        addon:SetCustomFontEnabled(data.enabled)
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

--------------------------------------------------------------------------------
-- Helper: Create checkbox with tooltip
--------------------------------------------------------------------------------
local checkboxRefreshers = {}
-- Settings checkboxes are drawn larger than the addon default, to suit Blizzard's Settings window
local SETTINGS_CHECKBOX_ART_SCALE = 0.75

local function CreateCheckbox(parent, label, tooltip, getValue, setValue)
    local check = addon:CreateCheckbox(parent, SETTINGS_CHECKBOX_ART_SCALE)
    checkboxRefreshers[#checkboxRefreshers + 1] = function()
        check:SetChecked(getValue())
    end
    check.Text:SetFontObject(addon:GetFontObject("GameFontNormal"))
    addon:RegisterFontString(check.Text, "GameFontNormal")
    check.Text:SetTextColor(1, 0.82, 0)
    check.Text:SetText(label)
    check:SetChecked(getValue())

    check:SetScript("OnClick", function(self)
        setValue(self:GetChecked())
    end)

    check:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(label, 1, 0.82, 0)
        GameTooltip:AddLine(tooltip, 1, 1, 1, true)
        GameTooltip:Show()
    end)

    check:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return check
end

-- A checkbox bound to one saved setting; onChanged(checked) runs after a successful save.
-- storeKey names the addon.db table that holds it (default "settings").
local function CreateSettingCheckbox(panel, labelKey, tooltipKey, settingKey, x, y, onChanged, storeKey)
    local function GetStore()
        return addon.db and addon.db[storeKey or "settings"]
    end

    local check = CreateCheckbox(panel, L[labelKey], L[tooltipKey],
        function()
            local store = GetStore()
            return store and store[settingKey]
        end,
        function(checked)
            local store = GetStore()
            if not store then return end
            store[settingKey] = checked
            if onChanged then onChanged(checked) end
        end
    )
    check:SetPoint("TOPLEFT", x, y)
    return check
end

local function RefreshVendorVisibility()
    addon:InvalidateVendorVisibilityCaches()
    addon:FireEvent(addon.Events.PLAYER_PROFESSIONS_CHANGED)
    addon:RefreshVisibleVendorMapPins()
end

-- Vendor and bag markers: every redraw reads both the icon and the checkmark setting
local function RefreshVendorMarkers()
    if addon.MerchantOverlay then
        addon.MerchantOverlay:UpdateMerchantButtons()
    end
end

local function RefreshContainerMarkers()
    if addon.ContainerOverlay then
        addon.ContainerOverlay:UpdateAllContainerFrames()
        addon.ContainerOverlay:UpdateVisibleBankPanel()
    end
end

--------------------------------------------------------------------------------
-- Helper: Create section divider line
--------------------------------------------------------------------------------
local SECTION_GAP = 20  -- vertical gap before each section header

local function CreateSectionHeader(parent, text, yOffset)
    local label = addon:CreateFontString(parent, "ARTWORK", "GameFontNormal")
    label:SetPoint("TOPLEFT", 16, yOffset)
    label:SetText(text)
    label:SetTextColor(1, 1, 1)

    local divider = parent:CreateTexture(nil, "ARTWORK")
    divider:SetHeight(1)
    divider:SetPoint("LEFT", label, "RIGHT", 8, 0)
    divider:SetPoint("RIGHT", parent, "RIGHT", -16, 0)
    divider:SetColorTexture(0.3, 0.3, 0.35, 0.6)

    return label
end

local function CreateResetButton(parent, labelKey, tooltipKey, onClick)
    local btn = CreateFrame("Button", nil, parent, "SharedButtonSmallTemplate")
    btn:SetSize(160, 24)
    btn:SetText(L[labelKey])
    addon:RegisterButtonFont(btn, "GameFontNormal")
    btn:SetScript("OnClick", onClick)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L[tooltipKey])
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return btn
end

local function CreateSettingsActionButton(parent, label, tooltipText, onClick)
    return addon:CreateActionButton(parent, label, onClick, function(btn)
        GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
        GameTooltip:SetText(label, 1, 0.82, 0)
        if tooltipText then
            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end
        GameTooltip:Show()
    end)
end

local function CreateCommandHelpButton(parent)
    return addon:CreateActionButton(parent, L["OPTIONS_COMMAND_HELP"], function()
        addon:PrintSlashCommandHelp()
    end, function(btn)
        GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["OPTIONS_COMMAND_HELP_TOOLTIP_TITLE"], 1, 0.82, 0)
        GameTooltip:AddLine(L["OPTIONS_COMMAND_HELP_TOOLTIP_DESC"], 1, 1, 1, true)
        GameTooltip:AddLine(" ", 1, 1, 1, true)
        GameTooltip:AddLine(L["HELP_ALIASES"], 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine(L["HELP_TOGGLE"], 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine(L["HELP_SETTINGS"], 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine(L["HELP_RESET"], 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine(L["HELP_RETRY"], 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine(L["HELP_FONT"], 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine(L["HELP_VERSION"], 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine(L["HELP_HELP"], 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
end

local function AnchorButtonAfter(button, previousButton)
    button:SetPoint("LEFT", previousButton, "RIGHT", addon.CONSTANTS.ACTION_BUTTON.SPACING + 6, 0)
end

--------------------------------------------------------------------------------
-- Settings Panel Initialization
--------------------------------------------------------------------------------
function addon.Settings:Initialize()
    if self.panel then return end

    -- Create the settings panel frame
    local panel = CreateFrame("Frame", "HousingCodexSettingsPanel", UIParent)
    panel.name = L["ADDON_NAME"]
    self.panel = panel

    -- Title icon
    local titleIcon = panel:CreateTexture(nil, "ARTWORK")
    titleIcon:SetSize(24, 24)
    titleIcon:SetPoint("TOPLEFT", 16, -16)
    titleIcon:SetTexture("Interface\\AddOns\\HousingCodex\\HC64")

    -- Title text
    local title = addon:CreateFontString(panel, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("LEFT", titleIcon, "RIGHT", 6, 0)
    title:SetText(L["ADDON_NAME"])
    title:SetTextColor(1, 0.82, 0)
    addon:SetFontSize(title, 16)

    local yOffset = -50
    local COL1_X = 16
    local COL2_X = 300

    --------------------------------------------------------------------------------
    -- DISPLAY SECTION
    --------------------------------------------------------------------------------
    CreateSectionHeader(panel, L["OPTIONS_SECTION_DISPLAY"], yOffset)
    yOffset = yOffset - 20

    -- Show Collected Indicator checkbox
    CreateSettingCheckbox(panel, "OPTIONS_SHOW_COLLECTED", "OPTIONS_SHOW_COLLECTED_TOOLTIP", "showCollectedIndicator", COL1_X, yOffset, function()
        if addon.Grid and addon.MainFrame and addon.MainFrame.frame and addon.MainFrame.frame:IsShown() then
            addon.Grid:Refresh()
        end
    end)

    -- Auto-rotate 3D preview checkbox
    CreateSettingCheckbox(panel, "OPTIONS_AUTO_ROTATE_PREVIEW", "OPTIONS_AUTO_ROTATE_PREVIEW_TOOLTIP", "autoRotatePreview", COL2_X, yOffset)
    yOffset = yOffset - 26

    -- Show Minimap Button checkbox
    CreateSettingCheckbox(panel, "OPTIONS_SHOW_MINIMAP", "OPTIONS_SHOW_MINIMAP_TOOLTIP", "showMinimapButton", COL1_X, yOffset, function(checked)
        if addon.LDB then
            addon.LDB:SetMinimapShown(checked)
        end
    end)

    -- Login chat line for running holidays and Timewalking weeks
    CreateSettingCheckbox(panel, "OPTIONS_ANNOUNCE_LIMITED_EVENTS", "OPTIONS_ANNOUNCE_LIMITED_EVENTS_TOOLTIP", "announceLimitedEvents", COL2_X, yOffset)
    yOffset = yOffset - 26

    --------------------------------------------------------------------------------
    -- KEYBIND SECTION
    --------------------------------------------------------------------------------
    yOffset = yOffset - SECTION_GAP
    CreateSectionHeader(panel, L["OPTIONS_SECTION_KEYBIND"], yOffset)
    yOffset = yOffset - 20

    -- Keybind label
    local keybindLabel = addon:CreateFontString(panel, "ARTWORK", "GameFontNormal")
    keybindLabel:SetPoint("TOPLEFT", 16, yOffset)
    keybindLabel:SetText(L["OPTIONS_TOGGLE_KEYBIND"])
    keybindLabel:SetTextColor(1, 0.82, 0)

    -- Keybind button
    local keybindBtn = CreateFrame("Button", nil, panel, "SharedButtonSmallTemplate")
    keybindBtn:SetPoint("LEFT", keybindLabel, "RIGHT", 10, 0)
    keybindBtn:SetSize(140, 28)
    addon:RegisterButtonFont(keybindBtn, "GameFontNormal")
    keybindBtn:RegisterForClicks("AnyUp")

    -- Hint text (inline, right of keybind button)
    local hintText = addon:CreateFontString(panel, "ARTWORK", "GameFontNormalSmall")
    hintText:SetPoint("LEFT", keybindBtn, "RIGHT", 12, 0)
    hintText:SetText(L["OPTIONS_KEYBIND_HINT"])
    hintText:SetTextColor(0.6, 0.6, 0.6)

    -- Update button text based on current keybind from standard WoW system
    local function UpdateKeybindButtonText()
        local displayText = GetKeybindDisplayText()
        keybindBtn:SetText(displayText or L["OPTIONS_NOT_BOUND"])
    end
    UpdateKeybindButtonText()

    -- Listen for binding changes from the standard Keybindings UI
    panel:RegisterEvent("UPDATE_BINDINGS")
    panel:SetScript("OnEvent", function(_, event)
        if event == "UPDATE_BINDINGS" then
            UpdateKeybindButtonText()
        end
    end)

    -- Stop listening for key input
    local function StopKeyCapture(btn)
        btn:EnableKeyboard(false)
        btn:SetScript("OnKeyDown", nil)
        UpdateKeybindButtonText()
    end

    -- Apply a keybind (no conflict check)
    local function ApplyKeybind(fullKey)
        SetToggleBinding(fullKey)
        UpdateKeybindButtonText()
        addon:Debug("Keybind change requested: " .. fullKey)
    end

    -- Handle key press during capture
    local function OnKeyCaptured(btn, key)
        if addon.MODIFIER_KEYS[key] or key == "LMETA" or key == "RMETA" then return end

        if key == "ESCAPE" or InCombatLockdown() then
            StopKeyCapture(btn)
            return
        end

        -- Blizzard's own builder, so held modifiers (Meta included) are named as the game expects
        local fullKey = CreateKeyChordStringUsingMetaKeyState(key)

        StopKeyCapture(btn)

        -- Check for conflict with existing binding
        local existingAction = GetBindingAction(fullKey)
        if existingAction and existingAction ~= "" and existingAction ~= BINDING_ACTION then
            local existingName = GetBindingName(existingAction)
            local keyDisplay = GetBindingText(fullKey)
            local msg = L["OPTIONS_KEYBIND_CONFLICT"]:format(keyDisplay, existingName)
            StaticPopup_Show("HOUSINGCODEX_KEYBIND_CONFLICT", msg, nil, { fullKey = fullKey, updateFunc = UpdateKeybindButtonText })
            return
        end

        ApplyKeybind(fullKey)
    end

    keybindBtn:SetScript("OnEnter", function(btn)
        local displayText = GetKeybindDisplayText()
        if displayText then
            GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
            GameTooltip:AddLine(L["ADDON_NAME"] .. " (" .. displayText .. ")", 1, 1, 1)
            GameTooltip:AddLine(L["OPTIONS_UNBIND_TOOLTIP"], 1, 1, 1)
            GameTooltip:Show()
        end
    end)

    keybindBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    keybindBtn:SetScript("OnClick", function(btn, button)
        if button == "RightButton" then
            if InCombatLockdown() then return end
            -- Also ends a running key capture, which would take the next key press
            StopKeyCapture(btn)
            ClearToggleBinding()
            UpdateKeybindButtonText()
            GameTooltip:Hide()
        else
            if InCombatLockdown() then return end
            btn:SetText(L["OPTIONS_PRESS_KEY"])
            btn:EnableKeyboard(true)
            btn:SetScript("OnKeyDown", OnKeyCaptured)
        end
    end)

    -- Clean up keybind capture mode when Settings panel closes
    panel:SetScript("OnHide", function()
        StopKeyCapture(keybindBtn)
    end)

    -- A fight ends the capture too, or the button would swallow the next key press
    addon:RegisterWoWEvent("PLAYER_REGEN_DISABLED", function()
        StopKeyCapture(keybindBtn)
    end)

    yOffset = yOffset - 26

    --------------------------------------------------------------------------------
    -- MAP & NAVIGATION SECTION
    --------------------------------------------------------------------------------
    yOffset = yOffset - SECTION_GAP
    CreateSectionHeader(panel, L["OPTIONS_SECTION_MAP_NAV"], yOffset)
    yOffset = yOffset - 20

    -- Show Vendor Map Pins checkbox
    CreateSettingCheckbox(panel, "OPTIONS_VENDOR_MAP_PINS", "OPTIONS_VENDOR_MAP_PINS_TOOLTIP", "showVendorMapPins", COL1_X, yOffset, function()
        addon:RefreshVisibleVendorMapPins()
    end)

    -- Show Zone Overlay checkbox
    CreateSettingCheckbox(panel, "OPTIONS_ZONE_OVERLAY", "OPTIONS_ZONE_OVERLAY_TOOLTIP", "showZoneOverlay", COL2_X, yOffset, function()
        if addon.ZoneOverlay then
            addon.ZoneOverlay:UpdateVisibility()
        end
    end)
    yOffset = yOffset - 26

    -- Treasure Hunt Waypoints checkbox
    CreateSettingCheckbox(panel, "OPTIONS_TREASURE_HUNT_WAYPOINTS", "OPTIONS_TREASURE_HUNT_WAYPOINTS_TOOLTIP", "treasureHuntWaypoints", COL1_X, yOffset, function()
        if addon.TreasureHuntWaypoints then
            addon.TreasureHuntWaypoints.UpdateListenerState()
        end
    end)

    -- TomTom Waypoints checkbox (state updates dynamically — TomTom detection runs after Settings init)
    local tomtomCheck = CreateSettingCheckbox(panel, "OPTIONS_USE_TOMTOM_NOT_INSTALLED", "OPTIONS_USE_TOMTOM_TOOLTIP", "useTomTom", COL2_X, yOffset)

    local function UpdateTomTomState()
        local available = addon.Waypoints and addon.Waypoints:IsTomTomAvailable()
        if available then
            tomtomCheck:Enable()
            tomtomCheck.Text:SetText(L["OPTIONS_USE_TOMTOM"])
            tomtomCheck.Text:SetTextColor(1, 0.82, 0)
        else
            tomtomCheck:Disable()
            tomtomCheck.Text:SetText(L["OPTIONS_USE_TOMTOM_NOT_INSTALLED"])
            tomtomCheck.Text:SetTextColor(0.5, 0.5, 0.5)
        end
    end
    UpdateTomTomState()
    yOffset = yOffset - 26

    --------------------------------------------------------------------------------
    -- VENDOR SECTION
    --------------------------------------------------------------------------------
    yOffset = yOffset - SECTION_GAP
    CreateSectionHeader(panel, L["OPTIONS_SECTION_VENDOR"], yOffset)
    yOffset = yOffset - 20

    -- Show Vendor Decor Indicators checkbox
    CreateSettingCheckbox(panel, "OPTIONS_VENDOR_INDICATORS", "OPTIONS_VENDOR_INDICATORS_TOOLTIP", "showVendorDecorIndicators", COL1_X, yOffset, RefreshVendorMarkers)

    -- Show Vendor Owned Checkmark checkbox
    CreateSettingCheckbox(panel, "OPTIONS_VENDOR_OWNED_CHECKMARK", "OPTIONS_VENDOR_OWNED_CHECKMARK_TOOLTIP", "showVendorOwnedCheckmark", COL2_X, yOffset, RefreshVendorMarkers)
    yOffset = yOffset - 26

    -- Show Vendor Tooltips checkbox
    CreateSettingCheckbox(panel, "OPTIONS_VENDOR_TOOLTIPS", "OPTIONS_VENDOR_TOOLTIPS_TOOLTIP", "showVendorTooltips", COL1_X, yOffset)

    -- Silvermoon profession vendor filter checkbox
    CreateSettingCheckbox(panel, "OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER", "OPTIONS_SILVERMOON_PROFESSION_VENDOR_FILTER_TOOLTIP", "onlyShowLearnedSilvermoonProfessionVendors", COL2_X, yOffset, RefreshVendorVisibility)
    yOffset = yOffset - 26

    --------------------------------------------------------------------------------
    -- BAGS & BANK SECTION
    --------------------------------------------------------------------------------
    yOffset = yOffset - SECTION_GAP
    CreateSectionHeader(panel, L["OPTIONS_SECTION_CONTAINERS"], yOffset)
    yOffset = yOffset - 20

    -- Show Container Decor Indicators checkbox
    CreateSettingCheckbox(panel, "OPTIONS_CONTAINER_INDICATORS", "OPTIONS_CONTAINER_INDICATORS_TOOLTIP", "showContainerDecorIndicators", COL1_X, yOffset, RefreshContainerMarkers)

    -- Show Container Owned Checkmark checkbox
    CreateSettingCheckbox(panel, "OPTIONS_CONTAINER_OWNED_CHECKMARK", "OPTIONS_CONTAINER_OWNED_CHECKMARK_TOOLTIP", "showContainerOwnedCheckmark", COL2_X, yOffset, RefreshContainerMarkers)
    yOffset = yOffset - 26

    --------------------------------------------------------------------------------
    -- ENDEAVORS SECTION
    --------------------------------------------------------------------------------
    yOffset = yOffset - SECTION_GAP
    CreateSectionHeader(panel, L["OPTIONS_SECTION_ENDEAVORS"], yOffset)
    yOffset = yOffset - 20

    local endeavorsEnabledCheck = CreateSettingCheckbox(panel, "OPTIONS_ENDEAVORS_ENABLED", "OPTIONS_ENDEAVORS_ENABLED_TOOLTIP", "enabled", COL1_X, yOffset, function(checked)
        if addon.EndeavorsPanel and addon.EndeavorsData then
            if checked then
                addon.EndeavorsData:RecheckNeighborhoodZone()
                addon.EndeavorsPanel:TryShow()
            else
                addon.EndeavorsPanel:TryHide()
            end
        end
    end, "endeavors")

    local endeavorsBtn = CreateResetButton(panel, "ENDEAVORS_OPTIONS", "ENDEAVORS_OPTIONS_TOOLTIP", function(self)
        if addon.EndeavorsPanel then
            addon.EndeavorsPanel:OpenConfigFromSettings(self)
        end
    end)
    endeavorsBtn:SetPoint("LEFT", endeavorsEnabledCheck, "RIGHT", 140, 0)
    yOffset = yOffset - 26

    --------------------------------------------------------------------------------
    -- TROUBLESHOOTING & DEBUGGING SECTION
    --------------------------------------------------------------------------------
    yOffset = yOffset - SECTION_GAP
    CreateSectionHeader(panel, L["OPTIONS_SECTION_TROUBLESHOOTING"], yOffset)
    yOffset = yOffset - 20

    -- Reset Window button
    local resetWindowBtn = CreateSettingsActionButton(panel, L["OPTIONS_RESET_WINDOW"], L["OPTIONS_RESET_WINDOW_TOOLTIP"], function()
        if addon.MainFrame then
            -- Size first: the position centers and saves the window at its new size
            addon.MainFrame:ResetSize()
            addon.MainFrame:ResetPosition()
        end
    end)
    resetWindowBtn:SetPoint("TOPLEFT", COL1_X, yOffset)

    -- Command Help button
    local commandHelpBtn = CreateCommandHelpButton(panel)
    AnchorButtonAfter(commandHelpBtn, resetWindowBtn)

    -- Welcome Screen button
    local welcomeBtn = CreateSettingsActionButton(panel, L["OPTIONS_SHOW_WELCOME"], L["OPTIONS_SHOW_WELCOME_TOOLTIP"], function()
        if addon.WhatsNew then
            addon.WhatsNew:ForceShow("welcome")
        end
    end)
    AnchorButtonAfter(welcomeBtn, commandHelpBtn)

    -- Hidden Items manager button
    local hiddenItemsBtn = CreateSettingsActionButton(panel, L["OPTIONS_SEE_HIDDEN_ITEMS"], L["OPTIONS_SEE_HIDDEN_ITEMS_TOOLTIP"], function()
        if addon.HiddenItemsFrame then
            addon.HiddenItemsFrame:ShowFrame()
        end
    end)
    hiddenItemsBtn:SetPoint("TOPLEFT", COL1_X, yOffset - 28)

    -- Report an Issue, right-aligned on the Hidden Items row: shows the issue tracker
    -- link in the copy-link popup
    local reportIssueBtn = CreateSettingsActionButton(panel, L["OPTIONS_REPORT_ISSUE"], L["OPTIONS_REPORT_ISSUE_TOOLTIP"], function(btn)
        addon:ShowURLPopup(addon.CONSTANTS.ISSUES_URL, btn)
    end)
    reportIssueBtn:SetPoint("RIGHT", panel, "TOPRIGHT", -16, yOffset - 28 - addon.CONSTANTS.ACTION_BUTTON.HEIGHT / 2)

    -- Addon version, right-aligned just above Report an Issue
    local versionText = addon:CreateFontString(panel, "ARTWORK", "GameFontNormalSmall")
    versionText:SetPoint("BOTTOMRIGHT", reportIssueBtn, "TOPRIGHT", 0, 3)
    versionText:SetText(string.format(L["VERSION_FORMAT"], addon.version))
    versionText:SetTextColor(unpack(addon.CONSTANTS.COLORS.TEXT_DISABLED))

    -- Custom Font toggle button
    local customFontBtn
    local function UpdateCustomFontButtonText()
        if not customFontBtn then return end
        local useCustomFont = addon.db and addon.db.settings.useCustomFont
        customFontBtn:SetText(useCustomFont and L["OPTIONS_DISABLE_CUSTOM_FONT"] or L["OPTIONS_ENABLE_CUSTOM_FONT"])
    end

    customFontBtn = addon:CreateActionButton(panel, L["OPTIONS_DISABLE_CUSTOM_FONT"], function()
        if not addon.db then return end
        local enableCustomFont = not addon.db.settings.useCustomFont
        local label = enableCustomFont and L["OPTIONS_ENABLE_CUSTOM_FONT"] or L["OPTIONS_DISABLE_CUSTOM_FONT"]
        local message = string.format(L["OPTIONS_CUSTOM_FONT_CONFIRM"], label, L["OPTIONS_DISABLE_CUSTOM_FONT_TOOLTIP"])
        StaticPopup_Show("HOUSINGCODEX_CUSTOM_FONT_CONFIRM", message, nil, {
            enabled = enableCustomFont,
        })
    end, function(btn)
        local useCustomFont = addon.db and addon.db.settings.useCustomFont
        local label = useCustomFont and L["OPTIONS_DISABLE_CUSTOM_FONT"] or L["OPTIONS_ENABLE_CUSTOM_FONT"]
        GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
        GameTooltip:SetText(label, 1, 0.82, 0)
        GameTooltip:AddLine(L["OPTIONS_DISABLE_CUSTOM_FONT_TOOLTIP"], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    AnchorButtonAfter(customFontBtn, welcomeBtn)
    self.UpdateCustomFontButtonText = UpdateCustomFontButtonText
    UpdateCustomFontButtonText()

    --------------------------------------------------------------------------------
    -- Register with WoW Settings system
    --------------------------------------------------------------------------------
    local category = Settings.RegisterCanvasLayoutCategory(panel, L["SETTINGS_CATEGORY_NAME"])
    Settings.RegisterAddOnCategory(category)
    self.category = category

    -- Resync all checkbox states when the settings panel is shown
    -- (Blizzard calls panel.OnRefresh via securecallfunction each time the category is displayed)
    local settings = self
    panel.OnRefresh = function()
        local db = addon.db
        if not db then return end
        local s = db.settings
        if not s then return end
        for _, refresh in ipairs(checkboxRefreshers) do
            refresh()
        end
        settings.UpdateCustomFontButtonText()
        UpdateKeybindButtonText()
    end

    -- Update TomTom state once detection has run (DATA_LOADED fires after ADDON_LOADED)
    addon:RegisterInternalEvent("DATA_LOADED", UpdateTomTomState)

    addon:Debug("Settings panel initialized")
end

--------------------------------------------------------------------------------
-- Open the settings panel
--------------------------------------------------------------------------------
function addon.Settings:Open()
    if self.category then
        Settings.OpenToCategory(self.category:GetID())
    end
end
