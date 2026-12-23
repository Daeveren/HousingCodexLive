--[[
    Housing Codex - DecorHoverPreview.lua
    Popout with a slowly turning 3D model (or the icon) of the decor under the cursor.
    Used by the zone overlay on the world map and the limited-time icons in Progress.
]]

local _, addon = ...

local CONSTS = addon.CONSTANTS
local MODEL_SCENE_ID = CONSTS.MODEL_SCENE_ID
local ROTATION_SPEED = CONSTS.CAMERA.ROTATION_SPEED
local FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
local BORDER_ROOM = 8    -- the frame is this much larger than the preview
local ICON_MARGIN = 16   -- a 2D icon is this much smaller than the preview

local PreviewMixin = {}

function PreviewMixin:SetPreviewSize(size)
    self:SetSize(size + BORDER_ROOM, size + BORDER_ROOM)
    local iconSize = math.max(1, size - ICON_MARGIN)
    self.icon:SetSize(iconSize, iconSize)
end

function PreviewMixin:GetOrCreateModelScene()
    if self.modelScene then return self.modelScene end

    local modelScene = CreateFrame("ModelScene", nil, self, "NonInteractableModelSceneMixinTemplate")
    modelScene:SetPoint("TOPLEFT", 4, -4)
    modelScene:SetPoint("BOTTOMRIGHT", -4, 4)
    modelScene:TransitionToModelSceneID(MODEL_SCENE_ID,
        CONSTS.CAMERA.TRANSITION_IMMEDIATE, CONSTS.CAMERA.MODIFICATION_MAINTAIN, true)

    -- Auto-rotate via child driver frame (avoids taint on ModelScene OnUpdate)
    local rotationDriver = CreateFrame("Frame", nil, modelScene)
    modelScene.rotationDriver = rotationDriver
    rotationDriver:SetScript("OnUpdate", function(driver, elapsed)
        local actor = driver.actor
        if actor then
            local yaw = actor:GetYaw() or 0
            actor:SetYaw(yaw + elapsed * ROTATION_SPEED)
        end
    end)

    self.modelScene = modelScene
    return modelScene
end

-- Shows the record's 3D model, or its icon when it has none. Hides without a record.
function PreviewMixin:ShowRecord(record)
    if not record then
        self:Hide()
        return
    end

    if record.modelAsset and record.modelAsset > 0 then
        local modelScene = self:GetOrCreateModelScene()
        local actor = modelScene:GetActorByTag("decor") or modelScene:GetActorByTag("item")
        if actor then actor:SetPreferModelCollisionBounds(true) end
        if actor and actor:SetModelByFileID(record.modelAsset) then
            modelScene.rotationDriver.actor = actor
            actor:SetYaw(0)
            modelScene:Show()
            self.icon:Hide()
            self:Show()
            return
        end
    end

    if self.modelScene then self.modelScene:Hide() end
    addon:SetIcon(self.icon, record.icon or FALLBACK_ICON, record.iconType)
    if record.iconType ~= "atlas" then
        -- An earlier atlas leaves its own texcoords behind; restore the icon crop
        self.icon:SetTexCoord(unpack(CONSTS.ICON_CROP_COORDS))
    end
    self.icon:Show()
    self:Show()
end

-- The caller picks the parent and strata, and anchors the frame before showing a record
function addon:CreateDecorHoverPreview(parent, strata, size)
    local preview = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Mixin(preview, PreviewMixin)
    preview:SetFrameStrata(strata)
    preview:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    preview:SetBackdropColor(0.08, 0.08, 0.1, 0.95)
    preview:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
    preview:Hide()

    local icon = preview:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("CENTER")
    preview.icon = icon

    preview:SetPreviewSize(size)
    return preview
end
