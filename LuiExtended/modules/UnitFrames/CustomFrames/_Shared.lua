-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE
local TOPLEFT = TOPLEFT

--- Shared control factories for custom unit frames (no frame-category business rules).
--- @class LUIE.CustomFramesShared
--- @field STAT_POWER_HALO_DRAW_LEVEL integer
--- @field STAT_POWER_TRACK_DRAW_LEVEL integer
--- @field HEALTH_BAR_FILL_DRAW_LEVEL integer
--- @field SHIELD_BAR_FRAME_BASE_NAMES string[]
--- @field FRAME_TLW_BASE_NAMES string[]
--- @field MOVER_ANCHOR_REGISTRY_KEYS string[]
--- @field SMALL_GROUP_SIZE integer
--- @field RAID_GROUP_SIZE integer
--- @field ForEachMovableAnchorFrame fun(callback: fun(registryKey: string, frame: UnitFrames.CustomFrameObject, tlw: UnitFrames.PositionableTopLevelWindow))
--- @field CreateLUIETopLevel fun(globalName: string, templateName: string): TopLevelWindow
--- @field ApplyStackedMemberAnchors fun(parent: Control, unitTagPrefix: string, count: number, startIndex: number|nil)
--- @field CreateMemberRangeFromVirtual fun(parent: Control, baseName: string, templateName: string, rangeMin: number, rangeMax: number)
--- @field RegisterCustomFrameHudFragment fun(tlw: UnitFrames.PositionableTopLevelWindow): ZO_HUDFadeSceneFragment
--- @field IsCustomFrameHudScene fun(scene: ZO_Scene|nil): boolean
--- @field CreateRegenAnimation fun(parent: Control, anchors: table|nil, dims: table|nil, alpha: number|nil, number: string): UnitFrames.RegenStripControl|nil
--- @field CreateRegenTimeline fun(control: UnitFrames.RegenStripControl|nil): boolean
--- @field ResizeRegenAnimation fun(control: UnitFrames.RegenStripControl|nil, dims: table)
--- @field FitDecreasedArmorOverlay fun(control: Control|nil, usableWidth: number, usableHeight: number)
--- @field SetHealthBarAbovePowerHalo fun(backdrop: Control, bar: StatusBarControl)
--- @field CreateHealthBarPowerHaloTrack fun(backdrop: Control, bar: StatusBarControl): StatusBarControl|nil
--- @field CreateBarBackgroundHalo fun(backdrop: Control, bar: StatusBarControl, controlNameSuffix: string, zoTextureVirtual: string, animationTimelineVirtual: string): Control|nil
--- @field CreatePossessionHaloAnimation fun(backdrop: Control, bar: StatusBarControl): Control|nil
--- @field CreateIncreasedPowerTexture fun(backdrop: Control, bar: StatusBarControl): Control|nil
--- @field CreateNoHealingFadeAnimation fun(overlay: StatusBarControl, stripeOverlay: StatusBarControl|nil): AnimationTimeline|nil
--- @field CreateCombatGlowBorder fun(backdrop: Control): Control
--- @field CreateDecreasedArmorOverlay fun(parent: Control, small: boolean): Control
--- @field CreateForceArmorShredOverlay fun(parent: Control): Control
local Shared = {}

--- @type LUIE.CustomFramesShared
LUIE.CustomFramesShared = Shared

-- STAT_POWER / possession full-bar halos: lowest layer on backdrop; opaque track + health fill draw above (see ArmorDamage.lua)
Shared.STAT_POWER_HALO_DRAW_LEVEL = 1
Shared.STAT_POWER_TRACK_DRAW_LEVEL = 5
Shared.HEALTH_BAR_FILL_DRAW_LEVEL = 10

Shared.SHIELD_BAR_FRAME_BASE_NAMES = { "player", "reticleover", "companion", "SmallGroup", "RaidGroup", "boss", "AvaPlayerTarget", "PetGroup" }

Shared.FRAME_TLW_BASE_NAMES = { "player", "reticleover", "companion", "SmallGroup", "RaidGroup", "boss", "AvaPlayerTarget", "PetGroup" }

Shared.SMALL_GROUP_SIZE = 4
Shared.RAID_GROUP_SIZE = 12

Shared.MOVER_ANCHOR_REGISTRY_KEYS =
{
    "player",
    "reticleover",
    "companion",
    "SmallGroup1",
    "RaidGroup1",
    "boss1",
    "AvaPlayerTarget",
    "PetGroup1",
}

--- Instantiate a custom unit frame top-level window from XML virtual template.
--- @param globalName string
--- @param templateName string
--- @return TopLevelWindow
function Shared.CreateLUIETopLevel(globalName, templateName)
    return CreateControlFromVirtual(globalName, GuiRoot, templateName)
end

--- Vertically stack member controls (first anchors to parent TOPLEFT).
--- @param parent Control
--- @param unitTagPrefix string e.g. "RaidGroup" (GetNamedChild uses "_" .. unitTagPrefix .. i)
--- @param count number
--- @param startIndex number|nil default 1
function Shared.ApplyStackedMemberAnchors(parent, unitTagPrefix, count, startIndex)
    startIndex = startIndex or 1
    local previous
    for offset = 0, count - 1 do
        local i = startIndex + offset
        local control = parent:GetNamedChild("_" .. unitTagPrefix .. i)
        if control then
            control:ClearAnchors()
            if offset == 0 then
                control:SetAnchor(TOPLEFT, parent, TOPLEFT, 0, 0)
            else
                control:SetAnchor(TOPLEFT, previous, BOTTOMLEFT, 0, 0)
            end
            previous = control
        end
    end
end

--- @param parent Control
--- @param baseName string
--- @param templateName string
--- @param rangeMin number
--- @param rangeMax number
function Shared.CreateMemberRangeFromVirtual(parent, baseName, templateName, rangeMin, rangeMax)
    CreateControlRangeFromVirtual(baseName, parent, templateName, rangeMin, rangeMax)
end

--- @param callback fun(registryKey: string, frame: UnitFrames.CustomFrameObject, tlw: UnitFrames.PositionableTopLevelWindow)
function Shared.ForEachMovableAnchorFrame(callback)
    --- @type UnitFrames
    local UnitFrames = LUIE.UnitFrames
    for keyIndex = 1, #Shared.MOVER_ANCHOR_REGISTRY_KEYS do
        local registryKey = Shared.MOVER_ANCHOR_REGISTRY_KEYS[keyIndex]
        local frame = UnitFrames.CustomFrames[registryKey]
        if frame and frame.tlw then
            callback(registryKey, frame, frame.tlw)
        end
    end
end

--- @param scene ZO_Scene|nil
--- @return boolean
function Shared.IsCustomFrameHudScene(scene)
    return LUIE.HudScene.IsHudGameplayScene(scene)
end

--- Register one HUD fade fragment on all custom-frame gameplay scenes (ZOS UNIT_FRAMES parity).
--- @param tlw UnitFrames.PositionableTopLevelWindow
--- @return ZO_HUDFadeSceneFragment
function Shared.RegisterCustomFrameHudFragment(tlw)
    return LUIE.HudScene.RegisterHudFadeFragmentOnGameplayScenes(tlw)
end

function Shared.CreateRegenAnimation(parent, anchors, dims, alpha, number)
    local animConfigs =
    {
        degen1 = { texture = LUIE_MEDIA_UNITFRAMES_REGENLEFT_DDS, distanceMult = -0.35, offsetXMult = 0.425 },
        degen2 = { texture = LUIE_MEDIA_UNITFRAMES_REGENRIGHT_DDS, distanceMult = 0.35, offsetXMult = -0.425 },
        regen1 = { texture = LUIE_MEDIA_UNITFRAMES_REGENRIGHT_DDS, distanceMult = 0.35, offsetXMult = 0.075 },
        regen2 = { texture = LUIE_MEDIA_UNITFRAMES_REGENLEFT_DDS, distanceMult = -0.35, offsetXMult = -0.075 },
    }

    local config = animConfigs[number]
    if not config then
        if LUIE.IsDevDebugEnabled() then
            LUIE:Log("Error", "[LUIE] CreateRegenAnimation: Invalid animation number '" .. tostring(number) .. "'.")
        end
        return nil
    end

    if dims == nil or #dims ~= 2 then
        dims = { parent:GetDimensions() }
    end

    local control = parent:CreateControl("$(parent)_RegenAnim_" .. number, CT_TEXTURE) --- @type UnitFrames.RegenStripControl
    if anchors ~= nil and #anchors >= 2 and #anchors <= 5 then
        control:SetAnchor(anchors[1], anchors[5] or parent, anchors[2], anchors[3] or 0, anchors[4] or 0)
    end
    control:SetTexture(config.texture)
    control:SetDrawLayer(DL_OVERLAY)
    control:SetDrawLevel(parent:GetDrawLevel() + 1)
    control:SetHidden(true)
    control:SetAlpha(alpha or 0)
    control.regenDistanceMult = config.distanceMult
    control.regenOffsetXMult = config.offsetXMult
    control.regenDims = dims

    for i = 0, MAX_ANCHORS - 1 do
        local isValid, _, _, _, _, offsetY = control:GetAnchor(i)
        if isValid then
            control.regenOffsetY = offsetY
            Shared.ResizeRegenAnimation(control, dims)
            return control
        end
    end

    if LUIE.IsDevDebugEnabled() then
        LUIE:Log("Error", "[LUIE] CreateRegenAnimation: No valid anchors found for animation.")
    end
    return nil
end

--- @param control UnitFrames.RegenStripControl|nil
--- @return boolean
function Shared.CreateRegenTimeline(control)
    if not control then
        return false
    end
    if control.timeline and control.animation then
        return true
    end

    control.timeline = ANIMATION_MANAGER:CreateTimelineFromVirtual("LUIE_RegenAnimationTemplate", control)
    control.animation = control.timeline:GetAnimation(1) --- @type AnimationObjectTranslate
    local dims = control.regenDims
    if dims == nil or #dims ~= 2 then
        local parent = control:GetParent()
        dims = parent and { parent:GetDimensions() } or nil
        control.regenDims = dims
    end
    Shared.ResizeRegenAnimation(control, dims)
    return control.animation ~= nil
end

--- Size one regen/degen strip for a bar of the given dimensions and recompute its translate offsets.
--- dims[1] is the usable bar width, dims[2] the usable bar height; the strip (regenleft/right.dds, 64x32) is drawn
--- 1.9 x / 0.85 x the usable height so its aspect stays close to the file's 2:1 and never exceeds the bar.
--- Called from CreateRegenAnimation and again from the raid layout whenever the health band height changes
--- (the expanded raid template's health band is far shorter than RaidBarHeight).
--- @param control UnitFrames.RegenStripControl|nil
--- @param dims table { usableWidth, usableHeight }
function Shared.ResizeRegenAnimation(control, dims)
    if not control or dims == nil or #dims ~= 2 then
        return
    end

    control.regenDims = dims
    control:SetDimensions(dims[2] * 1.9, dims[2] * 0.85)
    if not control.animation then
        return
    end
    local distance = dims[1] * control.regenDistanceMult
    local offsetX = dims[1] * control.regenOffsetXMult
    local offsetY = control.regenOffsetY or 0
    control.animation:SetTranslateOffsets(offsetX, offsetY, offsetX + distance, offsetY)
end

function Shared.SetHealthBarAbovePowerHalo(backdrop, bar)
    if not backdrop or not bar then
        return
    end

    bar:SetDrawLevel(Shared.HEALTH_BAR_FILL_DRAW_LEVEL)

    local trauma = backdrop:GetNamedChild("_Trauma")
    if trauma then
        trauma:SetDrawLevel(Shared.HEALTH_BAR_FILL_DRAW_LEVEL + 1)
    end

    local shield = backdrop:GetNamedChild("_Shield")
    if shield then
        shield:SetDrawLevel(Shared.HEALTH_BAR_FILL_DRAW_LEVEL + 2)
    end
end

function Shared.CreateHealthBarPowerHaloTrack(backdrop, bar)
    if not backdrop or not bar then
        return nil
    end
    --- @cast backdrop BackdropControl
    local track = backdrop:GetNamedChild("_PowerHaloTrack") --- @type StatusBarControl
    if not track then
        track = backdrop:CreateControl("$(parent)_PowerHaloTrack", CT_STATUSBAR)
        track:SetAnchor(TOPLEFT, bar, TOPLEFT, 0, 0)
        track:SetAnchor(BOTTOMRIGHT, bar, BOTTOMRIGHT, 0, 0)
        track:SetDrawTier(DT_LOW)
        track:SetDrawLayer(DL_BACKGROUND)
        track:SetDrawLevel(Shared.STAT_POWER_TRACK_DRAW_LEVEL)
        track:SetMinMax(0, 1)
        track:SetValue(1)
        track:SetMouseEnabled(false)
        local r, g, b, a = backdrop:GetCenterColor()
        track:SetColor(r, g, b, a)
    end

    return track
end

function Shared.CreateBarBackgroundHalo(backdrop, bar, controlNameSuffix, zoTextureVirtual, animationTimelineVirtual)
    if not backdrop or not bar then
        return nil
    end

    Shared.CreateHealthBarPowerHaloTrack(backdrop, bar)
    Shared.SetHealthBarAbovePowerHalo(backdrop, bar)

    local halo = CreateControlFromVirtual("$(parent)_" .. controlNameSuffix, backdrop, zoTextureVirtual)
    ApplyTemplateToControl(halo, ZO_GetPlatformTemplate(zoTextureVirtual))
    halo:SetDrawTier(DT_LOW)
    halo:SetDrawLayer(DL_BACKGROUND)
    halo:SetDrawLevel(Shared.STAT_POWER_HALO_DRAW_LEVEL)
    halo:SetAnchor(LEFT, bar, LEFT, -80, 0)
    halo:SetAnchor(RIGHT, bar, RIGHT, 80, 0)
    halo:SetHeight(128)
    halo:SetHidden(true)

    halo.timeline = ANIMATION_MANAGER:CreateTimelineFromVirtual(animationTimelineVirtual, halo)
    halo.animation = halo.timeline:GetAnimation(1)
    halo.animation:SetFramerate(32)

    return halo
end

function Shared.CreatePossessionHaloAnimation(backdrop, bar)
    return Shared.CreateBarBackgroundHalo(backdrop, bar, "PossessionHalo", "ZO_PossessionHaloTexture", "PossessionHaloAnimation")
end

function Shared.CreateIncreasedPowerTexture(backdrop, bar)
    return Shared.CreateBarBackgroundHalo(backdrop, bar, "IncreasedPowerHalo", "ZO_IncreasedPowerTexture", "IncreasedPowerAnimation")
end

function Shared.CreateNoHealingFadeAnimation(overlay, stripeOverlay)
    if not overlay then
        return nil
    end

    local fadeTimeline = ANIMATION_MANAGER:CreateTimelineFromVirtual("LUIE_NoHealingFadeAnimation", overlay)

    if stripeOverlay then
        local stripeFade = fadeTimeline:InsertAnimation(ANIMATION_ALPHA, stripeOverlay, 0)
        stripeFade:SetAlphaValues(0, 1)
        stripeFade:SetDuration(200)
        stripeFade:SetEasingFunction(ZO_EaseInQuadratic)
    end

    fadeTimeline.overlay = overlay
    fadeTimeline.stripe = stripeOverlay

    return fadeTimeline
end

function Shared.CreateCombatGlowBorder(backdrop)
    local glow = CreateControlFromVirtual("$(parent)_CombatGlow", backdrop, "LUIE_CombatGlowBorder")
    glow:SetBlendMode(TEX_BLEND_MODE_ADD)
    return glow
end

--- @param parent Control
--- @param small boolean
--- @return Control
function Shared.CreateDecreasedArmorOverlay(parent, small)
    local templateName = small and "LUIE_DecreasedArmorOverlay_Small" or "LUIE_DecreasedArmorOverlay"
    local control = CreateControlFromVirtual("$(parent)_DecreasedArmorOverlay", parent, templateName)

    control.smallTex = control:GetNamedChild("_SmallTex")
    if not small then
        control.normalTex = control:GetNamedChild("_NormalTex")
    end

    control.smallTex:SetTexture(LUIE_MEDIA_UNITFRAMES_UNITATTRIBUTEVISUALIZER_ATTRIBUTEBAR_DYNAMIC_DECREASEDARMOR_SMALL_DDS)
    if control.normalTex then
        control.normalTex:SetTexture(LUIE_MEDIA_UNITFRAMES_UNITATTRIBUTEVISUALIZER_ATTRIBUTEBAR_DYNAMIC_DECREASEDARMOR_STANDARD_DDS)
    end

    return control
end

--- Glow overlay for ATTRIBUTE_VISUAL_FORCE_ARMOR_SHRED. Separate from the cracked decreased-armor control.
--- @param parent Control
--- @return Control
function Shared.CreateForceArmorShredOverlay(parent)
    local control = CreateControlFromVirtual("$(parent)_ForceArmorShredOverlay", parent, "LUIE_ForceArmorShredOverlay")

    control.smallTex = control:GetNamedChild("_SmallTex")
    control.normalTex = control:GetNamedChild("_NormalTex")
    control.smallTex:SetTexture(LUIE_MEDIA_UNITFRAMES_UNITATTRIBUTEVISUALIZER_ATTRIBUTEBAR_DYNAMIC_DECREASEDARMOR_SMALL_GLOW_DDS)
    control.normalTex:SetTexture(LUIE_MEDIA_UNITFRAMES_UNITATTRIBUTEVISUALIZER_ATTRIBUTEBAR_DYNAMIC_DECREASEDARMOR_STANDARD_GLOW_DDS)

    return control
end

-- attributebar_dynamic_decreasedarmor_small/standard.dds file size (matches the 512x32 LUIE_DecreasedArmorOverlay template).
local DECREASED_ARMOR_TEXTURE_WIDTH = 512
local DECREASED_ARMOR_TEXTURE_HEIGHT = 32

--- Crop one decreased-armor texture to the given size at native pixel scale.
--- Uses TextureControl:SetTextureCoords(left, right, top, bottom) to sample only the centered region instead of
--- squashing the 512x32 file, so the overlay never draws outside a bar that is shorter or narrower than the file.
--- @param texture TextureControl|nil
--- @param width number
--- @param height number
local function CropDecreasedArmorTexture(texture, width, height)
    if not texture then
        return
    end
    local horizontalSpan = width / DECREASED_ARMOR_TEXTURE_WIDTH
    local verticalSpan = height / DECREASED_ARMOR_TEXTURE_HEIGHT
    texture:SetDimensions(width, height)
    texture:SetTextureCoords(0.5 - horizontalSpan * 0.5, 0.5 + horizontalSpan * 0.5, 0.5 - verticalSpan * 0.5, 0.5 + verticalSpan * 0.5)
end

--- Fit a decreased-armor overlay (CreateDecreasedArmorOverlay) inside a bar of the given usable size.
--- Both the container and its textures are clamped to the file size and cropped, never stretched.
--- @param control Control|nil overlay container with smallTex / normalTex
--- @param usableWidth number
--- @param usableHeight number
function Shared.FitDecreasedArmorOverlay(control, usableWidth, usableHeight)
    if not control then
        return
    end
    local width = zo_min(zo_max(usableWidth, 1), DECREASED_ARMOR_TEXTURE_WIDTH)
    local height = zo_min(zo_max(usableHeight, 1), DECREASED_ARMOR_TEXTURE_HEIGHT)
    control:SetDimensions(width, height)
    CropDecreasedArmorTexture(control.smallTex, width, height)
    CropDecreasedArmorTexture(control.normalTex, width, height)
end
