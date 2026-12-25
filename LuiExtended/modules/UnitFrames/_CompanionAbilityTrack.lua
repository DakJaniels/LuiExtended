--- @diagnostic disable: undefined-field, missing-fields
-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

--- @class (partial) UnitFrames
local UnitFrames = LUIE.UnitFrames
if not UnitFrames then
    return
end

local LuiData = LuiData
local Effects = LuiData.Data.Effects
--- @type CompanionAbilityTrack
local CompanionAbilityTrackData = Effects.CompanionAbilityTrack
local BUILTIN_INTERRUPT_ABILITY_ID = Effects.CompanionBuiltInInterruptAbilityId
local BUILTIN_INTERRUPT_SLOT_KEY = "builtin_interrupt"

local eventManager = GetEventManager()
local moduleName = UnitFrames.moduleName

local HOTBAR = HOTBAR_CATEGORY_COMPANION
local ipairs = ipairs
local tostring = tostring
local ZO_ClearTable = ZO_ClearTable
local TOPLEFT = TOPLEFT
local SkillTooltip = SkillTooltip
-- Companion bar: five actives (FIRST..ULTIMATE-1) plus ultimate at ACTION_BAR_ULTIMATE_SLOT_INDEX + 1 (see ActionBar.lua).
local FIRST_SLOT = ACTION_BAR_FIRST_NORMAL_SLOT_INDEX + 1
local LAST_SLOT = ACTION_BAR_ULTIMATE_SLOT_INDEX + 1

local ICON_SPACING = 2
local ROW_BELOW_GAP = 2
local UPDATE_INTERVAL_MS = 100
-- Ignore sub-tick remaining jitter. A real refresh (new end time) jumps by more than this.
local COOLDOWN_REFRESH_RESTART_MS = 250
local UPDATE_NAME = moduleName .. "CompanionAbilityTrackTick"
-- ZOS companion skill tooltips pass this caster tag into AddAbilityStats / GetAbilityCooldown.
local COMPANION_CASTER_UNIT_TAG = "companion"

--- @alias UnitFrames.CompanionAbilitySlotKind "hotbar" | "builtin"

--- @class UnitFrames.CompanionAbilitySlotOptions
--- @field kind UnitFrames.CompanionAbilitySlotKind
--- @field slotIndex integer|nil HOTBAR slot index when kind == "hotbar"
--- @field abilityId integer|nil Fixed ability id when kind == "builtin"

--- @class UnitFrames.CompanionAbilityTrackSettings
--- @field enabled boolean
--- @field iconSize integer
--- @field iconSpacing integer
--- @field showEffectTimer boolean
--- @field showStacks boolean
--- @field showBuiltinInterrupt boolean

--- @class UnitFrames.CompanionAbilityBuffSource
--- @field unitTag string
--- @field abilityId integer

--- @class UnitFrames.CompanionAuraCacheEntry
--- @field endTimeSeconds number
--- @field stackCount integer|nil
--- @field durationMs integer|nil

-- -----------------------------------------------------------------------------
-- Settings and shared helpers
-- -----------------------------------------------------------------------------

--- @param unitTag string
--- @param abilityId integer
--- @return string
local function GetAuraCacheKey(unitTag, abilityId)
    return unitTag .. "\31" .. tostring(abilityId)
end

--- @return UnitFrames.CompanionAbilityTrackSettings
local function GetCompanionAbilityTrackSettings()
    local defaults = UnitFrames.Defaults.CompanionAbilityTrack
    local settings = UnitFrames.SV.CompanionAbilityTrack
    if not settings then
        settings = ZO_ShallowTableCopy(defaults)
        UnitFrames.SV.CompanionAbilityTrack = settings
        return settings
    end
    if settings.iconSize == nil then
        settings.iconSize = defaults.iconSize
    end
    if settings.iconSpacing == nil then
        settings.iconSpacing = defaults.iconSpacing
    end
    if settings.showEffectTimer == nil then
        settings.showEffectTimer = defaults.showEffectTimer
    end
    if settings.showStacks == nil then
        settings.showStacks = defaults.showStacks
    end
    if settings.showBuiltinInterrupt == nil then
        settings.showBuiltinInterrupt = defaults.showBuiltinInterrupt
    end
    return settings
end

--- @param iconSize integer
--- @return string
local function GetSlotLabelFont(iconSize)
    local appearance = UnitFrames.GetCustomFrameAppearance("companion")
    return LUIE.Font.Resolve(appearance.fontFace, zo_max(12, iconSize - 6), appearance.fontStyle)
end

--- @param timeStarted number
--- @param timeEnding number
--- @return integer|nil
local function GetAuraDurationMs(timeStarted, timeEnding)
    if timeEnding <= timeStarted then
        return nil
    end
    return zo_floor((timeEnding - timeStarted) * 1000 + 0.5)
end

--- @param unitTag string
--- @param abilityIds integer[]
--- @param track UnitFrames.CompanionAbilityTrack
--- @return integer|nil bestRemainingMs
--- @return integer|nil bestStacks
--- @return integer|nil bestDurationMs
local function GetBestRemainingMsAndStacksFromUnitBuffScan(unitTag, abilityIds, track)
    if not DoesUnitExist(unitTag) then
        return nil, nil, nil
    end

    local abilityIdLookup = {}
    for _, abilityId in ipairs(abilityIds) do
        abilityIdLookup[abilityId] = true
    end

    local bestRemaining
    local bestStacks
    local bestDurationMs
    for buffIndex = 1, GetNumBuffs(unitTag) do
        local _, timeStarted, timeEnding, _, stackCount, _, _, _, _, _, buffAbilityId = GetUnitBuffInfo(unitTag, buffIndex)
        if abilityIdLookup[buffAbilityId] then
            local durationMs = GetAuraDurationMs(timeStarted, timeEnding)
            track:SetAuraCacheEntry(unitTag, buffAbilityId, timeEnding, stackCount, durationMs)
            local remainingS = timeEnding - GetFrameTimeSeconds()
            local remainingMs
            if remainingS > 0 then
                remainingMs = zo_floor(remainingS * 1000 + 0.5)
            end
            if remainingMs and (not bestRemaining or remainingMs > bestRemaining) then
                bestRemaining = remainingMs
                bestStacks = stackCount
                bestDurationMs = durationMs
            elseif stackCount and stackCount > 0 and not bestRemaining then
                bestStacks = stackCount
            end
        end
    end
    return bestRemaining, bestStacks, bestDurationMs
end

--- @param entry CompanionAbilityTrackEntry
--- @return UnitFrames.CompanionAbilityBuffSource[]
local function BuildTrackBuffSourcesFromEntry(entry)
    --- @type UnitFrames.CompanionAbilityBuffSource[]
    local sources = {}
    if entry.trackId then
        sources[#sources + 1] = { unitTag = entry.unitTag or "companion", abilityId = entry.trackId }
    end
    if entry.extraTrackIds then
        local unitTag = entry.unitTag or "companion"
        for _, extraId in ipairs(entry.extraTrackIds) do
            sources[#sources + 1] = { unitTag = unitTag, abilityId = extraId }
        end
    end
    if entry.alternateTrackId then
        sources[#sources + 1] = { unitTag = entry.alternateUnitTag or "reticleover", abilityId = entry.alternateTrackId }
    end
    if entry.alternateTrackIds then
        local unitTag = entry.alternateUnitTag or "reticleover"
        for _, altId in ipairs(entry.alternateTrackIds) do
            sources[#sources + 1] = { unitTag = unitTag, abilityId = altId }
        end
    end
    return sources
end

-- -----------------------------------------------------------------------------
-- UnitFrames.CompanionAbilitySlot
-- -----------------------------------------------------------------------------

--- @class UnitFrames.CompanionAbilitySlot : ZO_Object
--- @field backdrop object
--- @field icon object
--- @field abilityCooldown object
--- @field durationLabel object
--- @field stackLabel object
--- @field options UnitFrames.CompanionAbilitySlotOptions
--- @field slottedId integer|nil
--- @field actionSlotIndex integer|nil
--- @field shownCooldownRemainingMs integer|nil
local CompanionAbilitySlot = ZO_Object:Subclass()
UnitFrames.CompanionAbilitySlot = CompanionAbilitySlot

--- @param backdrop object
--- @param options UnitFrames.CompanionAbilitySlotOptions
--- @return UnitFrames.CompanionAbilitySlot
function CompanionAbilitySlot:New(backdrop, options)
    local slot = ZO_Object.New(self)
    slot.backdrop = backdrop
    slot.icon = backdrop:GetNamedChild("_Icon")
    slot.abilityCooldown = backdrop:GetNamedChild("_Cooldown")
    slot.durationLabel = backdrop:GetNamedChild("_Duration")
    slot.stackLabel = backdrop:GetNamedChild("_Stack")
    slot.options = options
    slot.slottedId = nil
    slot.actionSlotIndex = options.kind == "hotbar" and options.slotIndex or nil
    slot.shownCooldownRemainingMs = nil
    slot:InitializeDisplay()
    slot:SetupTooltip()
    return slot
end

function CompanionAbilitySlot:InitializeDisplay()
    local labelFont = GetSlotLabelFont(24)
    self.durationLabel:SetDrawTier(DT_HIGH)
    self.durationLabel:SetFont(labelFont)
    self.durationLabel:SetHidden(true)
    self.stackLabel:SetDrawTier(DT_HIGH)
    self.stackLabel:SetFont(labelFont)
    self.abilityCooldown:SetHidden(true)
    self.backdrop:SetMouseEnabled(true)
end

--- @param iconSize integer
function CompanionAbilitySlot:ApplyDimensions(iconSize)
    self.backdrop:SetDimensions(iconSize, iconSize)
    self.icon:SetDimensions(iconSize - 2, iconSize - 2)
end

--- @param iconSize integer
function CompanionAbilitySlot:ApplyLabelFonts(iconSize)
    local labelFont = GetSlotLabelFont(iconSize)
    self.durationLabel:SetFont(labelFont)
    self.stackLabel:SetFont(labelFont)
end

--- @param label string
--- @param value string
local function AddCompanionAbilityTooltipStatLine(label, value)
    SkillTooltip:AddLine(string.format("%s: %s", label, value), "ZoFontGame")
end

--- @param abilityId integer
local function ShowCompanionAbilityTooltip(control, abilityId)
    InitializeTooltip(SkillTooltip, control, BOTTOM, 0, -4, TOP)
    -- Skills menu uses SetCompanionSkill (CompanionSkillsData.lua). Bash is a built-in
    -- interrupt, not a companion skill-line ability, so SetCompanionSkill adds "Unlocked at Rank 1."
    if COMPANION_SKILLS_DATA_MANAGER:GetSkillDataByAbilityId(abilityId) then
        SkillTooltip:SetCompanionSkill(abilityId)
        return
    end

    -- SkillTooltip is a native Tooltip control. GetStyle / AddAbilityStats are ZO_Tooltip methods.
    local NO_OVERRIDE_RANK = nil
    SkillTooltip:AddLine(zo_strformat(SI_ABILITY_NAME, GetAbilityName(abilityId, COMPANION_CASTER_UNIT_TAG)), "ZoFontWinH2")

    if not IsAbilityPassive(abilityId) then
        local channeled, castDurationMs = GetAbilityCastInfo(abilityId, NO_OVERRIDE_RANK, COMPANION_CASTER_UNIT_TAG)
        if castDurationMs then
            local castTimeLabel = channeled and GetString(SI_ABILITY_TOOLTIP_CHANNEL_TIME_LABEL) or GetString(SI_ABILITY_TOOLTIP_CAST_TIME_LABEL)
            local castTimeFormat = channeled and TIME_FORMAT_STYLE_CHANNEL_TIME or TIME_FORMAT_STYLE_CAST_TIME
            AddCompanionAbilityTooltipStatLine(castTimeLabel, ZO_FormatTimeMilliseconds(castDurationMs, castTimeFormat, TIME_FORMAT_PRECISION_TENTHS_RELEVANT, TIME_FORMAT_DIRECTION_NONE))
        end

        local targetDescription = GetAbilityTargetDescription(abilityId, NO_OVERRIDE_RANK, COMPANION_CASTER_UNIT_TAG)
        if targetDescription and targetDescription ~= "" then
            AddCompanionAbilityTooltipStatLine(GetString(SI_ABILITY_TOOLTIP_TARGET_TYPE_LABEL), targetDescription)
        end

        local _, maxRangeCM = GetAbilityRange(abilityId, NO_OVERRIDE_RANK, COMPANION_CASTER_UNIT_TAG)
        if maxRangeCM and maxRangeCM > 0 then
            AddCompanionAbilityTooltipStatLine(GetString(SI_ABILITY_TOOLTIP_RANGE_LABEL), zo_strformat(SI_ABILITY_TOOLTIP_RANGE, FormatFloatRelevantFraction(maxRangeCM / 100)))
        end

        local durationMs = GetAbilityDuration(abilityId, NO_OVERRIDE_RANK, COMPANION_CASTER_UNIT_TAG)
        if durationMs and durationMs > 0 then
            AddCompanionAbilityTooltipStatLine(GetString(SI_ABILITY_TOOLTIP_DURATION_LABEL), ZO_FormatTimeMilliseconds(durationMs, TIME_FORMAT_STYLE_DURATION, TIME_FORMAT_PRECISION_TENTHS_RELEVANT, TIME_FORMAT_DIRECTION_NONE))
        end

        local cooldownMs = GetAbilityCooldown(abilityId, COMPANION_CASTER_UNIT_TAG)
        if cooldownMs and cooldownMs > 0 then
            AddCompanionAbilityTooltipStatLine(GetString(SI_ABILITY_TOOLTIP_COOLDOWN), ZO_FormatTimeMilliseconds(cooldownMs, TIME_FORMAT_STYLE_DURATION, TIME_FORMAT_PRECISION_TENTHS_RELEVANT, TIME_FORMAT_DIRECTION_NONE))
        end
    end

    local description = GetAbilityDescription(abilityId, NO_OVERRIDE_RANK, COMPANION_CASTER_UNIT_TAG)
    if description ~= "" then
        ZO_Tooltip_AddDivider(SkillTooltip)
        SkillTooltip:AddLine(description, "ZoFontGame")
    end
end

function CompanionAbilitySlot:SetupTooltip()
    local slot = self
    self.backdrop:SetHandler("OnMouseEnter", function (control)
        if IsInGamepadPreferredMode() then
            return
        end
        local abilityId = slot.slottedId or slot.options.abilityId
        if not abilityId or abilityId == 0 then
            return
        end
        ShowCompanionAbilityTooltip(control, abilityId)
    end)
    self.backdrop:SetHandler("OnMouseExit", function ()
        ClearTooltip(SkillTooltip)
    end)
end

--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @param stacks integer|nil
--- @param maxStacks integer|nil
function CompanionAbilitySlot:ApplyStackVisual(settings, stacks, maxStacks)
    if settings.showStacks and stacks and stacks > 0 then
        if maxStacks and maxStacks > 0 then
            self.stackLabel:SetText(string.format("%d/%d", stacks, maxStacks))
        else
            self.stackLabel:SetText(tostring(stacks))
        end
        self.stackLabel:SetHidden(false)
    else
        self.stackLabel:SetHidden(true)
    end
end

--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @param cooldownRemainingMs integer|nil
--- @param cooldownDurationMs integer|nil
function CompanionAbilitySlot:ApplyCooldownVisual(settings, cooldownRemainingMs, cooldownDurationMs)
    local showCooldown = settings.showEffectTimer and cooldownRemainingMs and cooldownRemainingMs > 0
    local previousRemainingMs = self.shownCooldownRemainingMs
    if showCooldown then
        self.shownCooldownRemainingMs = cooldownRemainingMs
    else
        self.shownCooldownRemainingMs = nil
    end

    if showCooldown then
        self.abilityCooldown:SetHidden(false)
        local durationMs = cooldownDurationMs or cooldownRemainingMs
        if durationMs < cooldownRemainingMs then
            durationMs = cooldownRemainingMs
        end
        -- StartCooldown restarts the sweep from scratch. Only start when idle or the remaining time jumped.
        local overlayDurationMs = self.abilityCooldown:GetDuration()
        local cooldownRestarted = previousRemainingMs and cooldownRemainingMs > (previousRemainingMs + COOLDOWN_REFRESH_RESTART_MS)
        if overlayDurationMs == 0 or cooldownRestarted then
            self.abilityCooldown:StartCooldown(cooldownRemainingMs, durationMs, CD_TYPE_RADIAL, nil, false)
        end
        local labelSeconds = zo_ceil(cooldownRemainingMs * 0.001)
        self.durationLabel:SetText(tostring(labelSeconds))
        self.durationLabel:SetHidden(false)
        self.icon:SetColor(0.85, 0.85, 0.85, 1)
    else
        self.abilityCooldown:ResetCooldown()
        self.abilityCooldown:SetHidden(true)
        self.durationLabel:SetText("")
        self.durationLabel:SetHidden(true)
        self.icon:SetColor(1, 1, 1, 1)
    end
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @param stacks integer|nil
--- @param maxStacks integer|nil
function CompanionAbilitySlot:ApplySlotTimers(track, settings, stacks, maxStacks)
    self:ApplyStackVisual(settings, stacks, maxStacks)

    local cooldownRemainingMs
    local cooldownDurationMs
    if self.slottedId then
        cooldownRemainingMs, cooldownDurationMs = track:ResolveCooldownRemaining(self.slottedId)
    end
    self:ApplyCooldownVisual(settings, cooldownRemainingMs, cooldownDurationMs)
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @param rowVisible boolean
function CompanionAbilitySlot:Update(track, settings, rowVisible)
    if not rowVisible then
        self.backdrop:SetHidden(true)
        return
    end

    if self.options.kind == "builtin" then
        self:UpdateBuiltinStatic(settings)
        self:UpdateBuiltinEffect(track, settings)
    else
        self:UpdateHotbarStatic(settings)
        self:UpdateHotbarEffect(track, settings)
    end
end

--- @param settings UnitFrames.CompanionAbilityTrackSettings
function CompanionAbilitySlot:UpdateBuiltinStatic(settings)
    if not settings.showBuiltinInterrupt then
        self.backdrop:SetHidden(true)
        return
    end

    self.backdrop:SetHidden(false)
    self.slottedId = BUILTIN_INTERRUPT_ABILITY_ID
    self.actionSlotIndex = nil
    self.icon:SetTexture(GetAbilityIcon(BUILTIN_INTERRUPT_ABILITY_ID))
    self.icon:SetColor(1, 1, 1, 1)
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @param allowBuffScan boolean|nil
function CompanionAbilitySlot:UpdateBuiltinEffect(track, settings, allowBuffScan)
    if not settings.showBuiltinInterrupt or self.backdrop:IsHidden() then
        return
    end

    local entry = CompanionAbilityTrackData[BUILTIN_INTERRUPT_ABILITY_ID]
    local internalRemainingMs, stacks, internalDurationMs = track:ResolveEffectRemaining(BUILTIN_INTERRUPT_ABILITY_ID, entry, allowBuffScan)
    self:ApplyStackVisual(settings, stacks, entry.maxStacks)

    local cooldownRemainingMs, cooldownDurationMs = track:ResolveCooldownRemaining(BUILTIN_INTERRUPT_ABILITY_ID)
    if cooldownRemainingMs and cooldownRemainingMs > 0 then
        self:ApplyCooldownVisual(settings, cooldownRemainingMs, cooldownDurationMs)
    else
        self:ApplyCooldownVisual(settings, internalRemainingMs, internalDurationMs)
    end
end

--- @param settings UnitFrames.CompanionAbilityTrackSettings
function CompanionAbilitySlot:UpdateHotbarStatic(settings)
    local slotIndex = self.options.slotIndex
    self.backdrop:SetHidden(false)
    self.actionSlotIndex = slotIndex

    if IsActionSlotLocked(slotIndex, HOTBAR) then
        self.icon:SetTexture("EsoUI/Art/actionbar/quickslotBG.dds")
        self.icon:SetColor(0.4, 0.4, 0.4, 0.8)
        self.slottedId = nil
        return
    end

    if GetSlotType(slotIndex, HOTBAR) == ACTION_TYPE_NOTHING or not IsSlotUsed(slotIndex, HOTBAR) then
        self.icon:SetTexture(ZO_NO_TEXTURE_FILE)
        self.slottedId = nil
        return
    end

    local slottedId = LUIE.GetSlotTrueBoundId(slotIndex, HOTBAR)
    if slottedId > 0 then
        self.slottedId = slottedId
        self.icon:SetTexture(GetAbilityIcon(slottedId))
    else
        self.slottedId = nil
        self.icon:SetTexture(GetSlotTexture(slotIndex, HOTBAR))
    end
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @param allowBuffScan boolean|nil
function CompanionAbilitySlot:UpdateHotbarEffect(track, settings, allowBuffScan)
    local slotIndex = self.options.slotIndex
    if self.backdrop:IsHidden() then
        return
    end

    if IsActionSlotLocked(slotIndex, HOTBAR) or GetSlotType(slotIndex, HOTBAR) == ACTION_TYPE_NOTHING or not IsSlotUsed(slotIndex, HOTBAR) then
        self:ApplySlotTimers(track, settings, nil, nil)
        return
    end

    local slottedId = self.slottedId
    local entry = slottedId and CompanionAbilityTrackData[slottedId]
    local stacks
    local maxStacks
    if entry then
        stacks = select(2, track:ResolveEffectRemaining(slottedId, entry, allowBuffScan))
        maxStacks = entry.maxStacks
    end

    self:ApplySlotTimers(track, settings, stacks, maxStacks)
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @return boolean
function CompanionAbilitySlot:NeedsEffectTick(track)
    if self.backdrop:IsHidden() then
        return false
    end

    if self.shownCooldownRemainingMs then
        return true
    end

    local slottedId = self.slottedId
    if not slottedId then
        return false
    end

    if self.options.kind == "builtin" then
        return track:BuiltinInterruptNeedsTick()
    end

    return track:SlottedIdNeedsEffectTick(slottedId)
end

-- -----------------------------------------------------------------------------
-- UnitFrames.CompanionAbilityRow
-- -----------------------------------------------------------------------------

--- @class UnitFrames.CompanionAbilityRow : ZO_Object
--- @field container object
--- @field slots table<integer|string, UnitFrames.CompanionAbilitySlot>
--- @field interruptSlotKey string
local CompanionAbilityRow = ZO_Object:Subclass()
UnitFrames.CompanionAbilityRow = CompanionAbilityRow

--- @param container object
--- @return UnitFrames.CompanionAbilityRow
function CompanionAbilityRow:New(container)
    local row = ZO_Object.New(self)
    row.container = container
    row.slots = {}
    row.interruptSlotKey = BUILTIN_INTERRUPT_SLOT_KEY
    return row
end

--- @return table
--- @return object healthBackdrop
function CompanionAbilityRow:GetCompanionFrame()
    local frame = UnitFrames.CustomFrames["companion"]
    local health = frame[COMBAT_MECHANIC_FLAGS_HEALTH]
    return frame, health.backdrop
end

--- @return boolean
function CompanionAbilityRow:IsFeatureEnabled()
    local settings = GetCompanionAbilityTrackSettings()
    return UnitFrames.Enabled
        and UnitFrames.SV.CustomFramesCompanion
        and settings.enabled
end

--- @return boolean
function CompanionAbilityRow:ShouldShow()
    return self:IsFeatureEnabled()
        and DoesUnitExist("companion")
        and HasActiveCompanion()
end

--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @return integer
function CompanionAbilityRow:GetRowIconCount(settings)
    local count = LAST_SLOT - FIRST_SLOT + 1
    if settings.showBuiltinInterrupt then
        count = count + 1
    end
    return count
end

--- @param settings UnitFrames.CompanionAbilityTrackSettings
function CompanionAbilityRow:ApplyLayout(settings)
    local iconSize = settings.iconSize
    local spacing = settings.iconSpacing
    local iconCount = self:GetRowIconCount(settings)
    local rowWidth = (iconSize * iconCount) + (spacing * zo_max(0, iconCount - 1))
    self.container:SetDimensions(rowWidth, iconSize)

    local frame, healthBackdrop = self:GetCompanionFrame()
    local anchorBelow = healthBackdrop
    if frame[COMBAT_MECHANIC_FLAGS_HEALTH].shieldbackdrop then
        anchorBelow = frame[COMBAT_MECHANIC_FLAGS_HEALTH].shieldbackdrop
    end

    self.container:ClearAnchors()
    self.container:SetAnchor(TOPLEFT, anchorBelow, BOTTOMLEFT, 0, ROW_BELOW_GAP)

    local prevBackdrop
    local interruptSlot = self.slots[self.interruptSlotKey]
    if settings.showBuiltinInterrupt then
        interruptSlot:ApplyDimensions(iconSize)
        interruptSlot:ApplyLabelFonts(iconSize)
        interruptSlot.backdrop:ClearAnchors()
        interruptSlot.backdrop:SetAnchor(TOPLEFT, self.container, TOPLEFT, 0, 0)
        prevBackdrop = interruptSlot.backdrop
    else
        interruptSlot.backdrop:SetHidden(true)
    end

    for slotIndex = FIRST_SLOT, LAST_SLOT do
        local slot = self.slots[slotIndex]
        slot:ApplyDimensions(iconSize)
        slot:ApplyLabelFonts(iconSize)
        slot.backdrop:ClearAnchors()
        if prevBackdrop then
            slot.backdrop:SetAnchor(LEFT, prevBackdrop, RIGHT, spacing, 0)
        else
            slot.backdrop:SetAnchor(TOPLEFT, self.container, TOPLEFT, 0, 0)
        end
        prevBackdrop = slot.backdrop
    end
end

--- @param row UnitFrames.CompanionAbilityRow
--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @return boolean rowVisible
local function GetCompanionAbilityRowVisibility(row, settings)
    if not row:IsFeatureEnabled() then
        row.container:SetHidden(true)
        return false
    end

    if not row:ShouldShow() then
        row.container:SetHidden(true)
        return false
    end

    row.container:SetHidden(false)
    return true
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param settings UnitFrames.CompanionAbilityTrackSettings
function CompanionAbilityRow:RefreshAllStatic(track, settings)
    if not GetCompanionAbilityRowVisibility(self, settings) then
        return
    end

    self.slots[self.interruptSlotKey]:UpdateBuiltinStatic(settings)

    for slotIndex = FIRST_SLOT, LAST_SLOT do
        self.slots[slotIndex]:UpdateHotbarStatic(settings)
    end
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param settings UnitFrames.CompanionAbilityTrackSettings
--- @param allowBuffScan boolean|nil
function CompanionAbilityRow:RefreshAllEffects(track, settings, allowBuffScan)
    if not GetCompanionAbilityRowVisibility(self, settings) then
        return
    end

    local interruptSlot = self.slots[self.interruptSlotKey]
    if allowBuffScan or interruptSlot:NeedsEffectTick(track) then
        interruptSlot:UpdateBuiltinEffect(track, settings, allowBuffScan)
    end

    for slotIndex = FIRST_SLOT, LAST_SLOT do
        local slot = self.slots[slotIndex]
        if allowBuffScan or slot:NeedsEffectTick(track) then
            slot:UpdateHotbarEffect(track, settings, allowBuffScan)
        end
    end
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param settings UnitFrames.CompanionAbilityTrackSettings
function CompanionAbilityRow:RefreshAll(track, settings)
    self:RefreshAllStatic(track, settings)
    self:RefreshAllEffects(track, settings, false)
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param slotIndex integer
function CompanionAbilityRow:RefreshHotbarSlot(track, slotIndex)
    local settings = GetCompanionAbilityTrackSettings()
    local slot = self.slots[slotIndex]
    local rowVisible = self:ShouldShow()
    if not self:IsFeatureEnabled() or not rowVisible then
        slot.backdrop:SetHidden(true)
        return
    end
    slot:Update(track, settings, rowVisible)
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param slottedId integer
--- @param allowBuffScan boolean|nil
function CompanionAbilityRow:RefreshSlottedAbilityEffect(track, slottedId, allowBuffScan)
    local settings = GetCompanionAbilityTrackSettings()
    if not self:IsFeatureEnabled() or not self:ShouldShow() then
        return
    end

    if slottedId == BUILTIN_INTERRUPT_ABILITY_ID then
        self.slots[self.interruptSlotKey]:UpdateBuiltinEffect(track, settings, allowBuffScan)
    end
    for slotIndex = FIRST_SLOT, LAST_SLOT do
        if LUIE.GetSlotTrueBoundId(slotIndex, HOTBAR) == slottedId then
            self.slots[slotIndex]:UpdateHotbarEffect(track, settings, allowBuffScan)
        end
    end
end

--- @param track UnitFrames.CompanionAbilityTrack
--- @param slottedId integer
function CompanionAbilityRow:RefreshSlottedAbility(track, slottedId)
    if slottedId == BUILTIN_INTERRUPT_ABILITY_ID then
        local settings = GetCompanionAbilityTrackSettings()
        local interruptSlot = self.slots[self.interruptSlotKey]
        interruptSlot:UpdateBuiltinStatic(settings)
        interruptSlot:UpdateBuiltinEffect(track, settings, false)
    end
    for slotIndex = FIRST_SLOT, LAST_SLOT do
        if LUIE.GetSlotTrueBoundId(slotIndex, HOTBAR) == slottedId then
            self:RefreshHotbarSlot(track, slotIndex)
        end
    end
end

-- -----------------------------------------------------------------------------
-- UnitFrames.CompanionAbilityTrack
-- -----------------------------------------------------------------------------

--- @class UnitFrames.CompanionAbilityTrack : ZO_Object
--- @field companionAbilityTrackData UnitFrames.CompanionAbilityTrack|nil
--- @field row UnitFrames.CompanionAbilityRow|nil
--- @field trackIdToSlotted table<integer, integer>
--- @field slottedIds table<integer, boolean>
--- @field combatTrackEndMs table<integer, integer>
--- @field combatTrackDurationMs table<integer, integer>
--- @field combatCooldownEndMs table<integer, integer>
--- @field combatCooldownDurationMs table<integer, integer>
--- @field slottedIdsWithReticleoverTrack table<integer, boolean>
--- @field auraCacheByKey table<string, UnitFrames.CompanionAuraCacheEntry>
--- @field eventsRegistered boolean
--- @field updateTickRegistered boolean
--- @field hasteResetGeneration integer
local CompanionAbilityTrack = ZO_Object:Subclass()
UnitFrames.CompanionAbilityTrack = CompanionAbilityTrack

function CompanionAbilityTrack.CreateCompanionAbilityTrackData()
    local companionAbilityTrackData = CompanionAbilityTrack:New()
    CompanionAbilityTrack.companionAbilityTrackData = companionAbilityTrackData
    return companionAbilityTrackData
end

--- @return UnitFrames.CompanionAbilityTrack
function CompanionAbilityTrack:New()
    local track = ZO_Object.New(self)
    track.row = nil
    track.trackIdToSlotted = {}
    track.slottedIds = {}
    track.combatTrackEndMs = {}
    track.combatTrackDurationMs = {}
    track.combatCooldownEndMs = {}
    track.combatCooldownDurationMs = {}
    track.slottedIdsWithReticleoverTrack = {}
    track.auraCacheByKey = {}
    track.eventsRegistered = false
    track.updateTickRegistered = false
    track.hasteResetGeneration = 0
    return track
end

--- @param hotbarCategory integer
--- @param actionSlotIndex integer
--- @return boolean
local function IsCompanionBarSlot(hotbarCategory, actionSlotIndex)
    return hotbarCategory == HOTBAR
        and actionSlotIndex >= FIRST_SLOT
        and actionSlotIndex <= LAST_SLOT
end

function CompanionAbilityTrack:BuildLookupTables()
    ZO_ClearTable(self.slottedIds)
    ZO_ClearTable(self.trackIdToSlotted)
    ZO_ClearTable(self.slottedIdsWithReticleoverTrack)

    for slottedId, entry in pairs(CompanionAbilityTrackData) do
        if entry.alternateTrackId or entry.alternateTrackIds then
            local alternateUnitTag = entry.alternateUnitTag or "reticleover"
            if alternateUnitTag == "reticleover" then
                self.slottedIdsWithReticleoverTrack[slottedId] = true
            end
        end
        self.slottedIds[slottedId] = true
        if entry.trackId then
            self.trackIdToSlotted[entry.trackId] = slottedId
        end
        if entry.alternateTrackId then
            self.trackIdToSlotted[entry.alternateTrackId] = slottedId
        end
        if entry.alternateTrackIds then
            for _, altId in ipairs(entry.alternateTrackIds) do
                self.trackIdToSlotted[altId] = slottedId
            end
        end
        if entry.groundTrackId then
            self.trackIdToSlotted[entry.groundTrackId] = slottedId
        end
        if entry.groundTrackIds then
            for _, groundId in ipairs(entry.groundTrackIds) do
                self.trackIdToSlotted[groundId] = slottedId
            end
        end
        if entry.extraTrackIds then
            for _, extraId in ipairs(entry.extraTrackIds) do
                self.trackIdToSlotted[extraId] = slottedId
            end
        end
    end
end

function CompanionAbilityTrack:ClearAuraCache()
    ZO_ClearTable(self.auraCacheByKey)
end

--- @param unitTag string
function CompanionAbilityTrack:ClearAuraCacheForUnitTag(unitTag)
    local prefix = unitTag .. "\31"
    for cacheKey in pairs(self.auraCacheByKey) do
        if zo_strsub(cacheKey, 1, #prefix) == prefix then
            self.auraCacheByKey[cacheKey] = nil
        end
    end
end

--- @param unitTag string
--- @param abilityId integer
--- @return integer|nil remainingMs
--- @return integer|nil stackCount
--- @return integer|nil durationMs
function CompanionAbilityTrack:GetAuraRemainingMsFromCache(unitTag, abilityId)
    local cached = self.auraCacheByKey[GetAuraCacheKey(unitTag, abilityId)]
    if not cached then
        return nil, nil, nil
    end

    local remainingSeconds = cached.endTimeSeconds - GetFrameTimeSeconds()
    if remainingSeconds > 0 then
        local remainingMs = zo_floor(remainingSeconds * 1000 + 0.5)
        local durationMs = cached.durationMs
        if not durationMs or durationMs < remainingMs then
            durationMs = remainingMs
        end
        return remainingMs, cached.stackCount, durationMs
    end
    return nil, cached.stackCount, nil
end

--- @param unitTag string
--- @param abilityId integer
--- @param endTimeSeconds number
--- @param stackCount integer|nil
--- @param durationMs integer|nil
function CompanionAbilityTrack:SetAuraCacheEntry(unitTag, abilityId, endTimeSeconds, stackCount, durationMs)
    self.auraCacheByKey[GetAuraCacheKey(unitTag, abilityId)] =
    {
        endTimeSeconds = endTimeSeconds,
        stackCount = stackCount,
        durationMs = durationMs,
    }
end

--- @param unitTag string
--- @param abilityId integer
function CompanionAbilityTrack:ClearAuraCacheEntry(unitTag, abilityId)
    self.auraCacheByKey[GetAuraCacheKey(unitTag, abilityId)] = nil
end

--- @param bestRemaining integer|nil
--- @param bestStacks integer|nil
--- @param bestDurationMs integer|nil
--- @param remaining integer|nil
--- @param stacks integer|nil
--- @param durationMs integer|nil
--- @return integer|nil
--- @return integer|nil
--- @return integer|nil
local function MergeBestEffectRemaining(bestRemaining, bestStacks, bestDurationMs, remaining, stacks, durationMs)
    if remaining and (not bestRemaining or remaining > bestRemaining) then
        if stacks == nil then
            stacks = bestStacks
        end
        return remaining, stacks, durationMs
    elseif stacks and stacks > 0 and not bestRemaining then
        return bestRemaining, stacks, bestDurationMs
    end
    return bestRemaining, bestStacks, bestDurationMs
end

--- @param bestRemaining integer|nil
--- @param bestStacks integer|nil
--- @param bestDurationMs integer|nil
--- @param unitTag string
--- @param abilityIds integer[]
--- @param allowBuffScan boolean|nil
--- @return integer|nil
--- @return integer|nil
--- @return integer|nil
function CompanionAbilityTrack:ConsiderUnitBuffsForEffect(bestRemaining, bestStacks, bestDurationMs, unitTag, abilityIds, allowBuffScan)
    local missingAbilityIds
    for _, abilityId in ipairs(abilityIds) do
        local remaining, stacks, durationMs = self:GetAuraRemainingMsFromCache(unitTag, abilityId)
        bestRemaining, bestStacks, bestDurationMs = MergeBestEffectRemaining(bestRemaining, bestStacks, bestDurationMs, remaining, stacks, durationMs)
        if allowBuffScan and not self.auraCacheByKey[GetAuraCacheKey(unitTag, abilityId)] then
            missingAbilityIds = missingAbilityIds or {}
            missingAbilityIds[#missingAbilityIds + 1] = abilityId
        end
    end

    if missingAbilityIds then
        local scanRemaining, scanStacks, scanDurationMs = GetBestRemainingMsAndStacksFromUnitBuffScan(unitTag, missingAbilityIds, self)
        bestRemaining, bestStacks, bestDurationMs = MergeBestEffectRemaining(bestRemaining, bestStacks, bestDurationMs, scanRemaining, scanStacks, scanDurationMs)
    end

    return bestRemaining, bestStacks, bestDurationMs
end

--- @param slottedId integer
--- @return boolean
function CompanionAbilityTrack:SlottedIdNeedsEffectTick(slottedId)
    return self.combatCooldownEndMs[slottedId] ~= nil
end

--- @return boolean
function CompanionAbilityTrack:BuiltinInterruptNeedsTick()
    if self.combatCooldownEndMs[BUILTIN_INTERRUPT_ABILITY_ID] or self.combatTrackEndMs[BUILTIN_INTERRUPT_ABILITY_ID] then
        return true
    end

    local entry = CompanionAbilityTrackData[BUILTIN_INTERRUPT_ABILITY_ID]
    for _, source in ipairs(BuildTrackBuffSourcesFromEntry(entry)) do
        local remainingMs = self:GetAuraRemainingMsFromCache(source.unitTag, source.abilityId)
        if remainingMs and remainingMs > 0 then
            return true
        end
    end
    return false
end

--- @param slottedId integer
--- @param entry CompanionAbilityTrackEntry
--- @param allowBuffScan boolean|nil
--- @return integer|nil effectRemainingMs
--- @return integer|nil stacks
--- @return integer|nil effectDurationMs
function CompanionAbilityTrack:ResolveEffectRemaining(slottedId, entry, allowBuffScan)
    local bestRemaining
    local bestStacks
    local bestDurationMs

    local abilityIdsByUnitTag = {}
    for _, source in ipairs(BuildTrackBuffSourcesFromEntry(entry)) do
        local unitAbilityIds = abilityIdsByUnitTag[source.unitTag]
        if not unitAbilityIds then
            unitAbilityIds = {}
            abilityIdsByUnitTag[source.unitTag] = unitAbilityIds
        end
        unitAbilityIds[#unitAbilityIds + 1] = source.abilityId
    end

    for unitTag, abilityIds in pairs(abilityIdsByUnitTag) do
        bestRemaining, bestStacks, bestDurationMs = self:ConsiderUnitBuffsForEffect(bestRemaining, bestStacks, bestDurationMs, unitTag, abilityIds, allowBuffScan)
    end

    local trackEnd = self.combatTrackEndMs[slottedId]
    if trackEnd then
        local trackRemaining = trackEnd - GetGameTimeMilliseconds()
        if trackRemaining > 0 then
            bestRemaining, bestStacks, bestDurationMs = MergeBestEffectRemaining(bestRemaining, bestStacks, bestDurationMs, trackRemaining, nil, self.combatTrackDurationMs[slottedId])
        else
            self:ClearCombatTrackTimer(slottedId)
        end
    end

    return bestRemaining, bestStacks, bestDurationMs
end

--- @param slottedId integer
function CompanionAbilityTrack:ClearCombatTrackTimer(slottedId)
    self.combatTrackEndMs[slottedId] = nil
    self.combatTrackDurationMs[slottedId] = nil
end

function CompanionAbilityTrack:ClearAllCombatTrackTimers()
    ZO_ClearTable(self.combatTrackEndMs)
    ZO_ClearTable(self.combatTrackDurationMs)
end

--- @param slottedId integer
--- @return integer|nil cooldownRemainingMs
--- @return integer|nil cooldownDurationMs
function CompanionAbilityTrack:ResolveCooldownRemaining(slottedId)
    local cooldownEndMs = self.combatCooldownEndMs[slottedId]
    if not cooldownEndMs then
        return nil, nil
    end

    local cooldownRemainingMs = cooldownEndMs - GetGameTimeMilliseconds()
    if cooldownRemainingMs > 0 then
        return cooldownRemainingMs, self.combatCooldownDurationMs[slottedId]
    end

    self:ClearCombatCooldown(slottedId)
    return nil, nil
end

--- @param slottedId integer
function CompanionAbilityTrack:ClearCombatCooldown(slottedId)
    self.combatCooldownEndMs[slottedId] = nil
    self.combatCooldownDurationMs[slottedId] = nil
end

function CompanionAbilityTrack:ClearAllCombatCooldowns()
    self.hasteResetGeneration = self.hasteResetGeneration + 1
    ZO_ClearTable(self.combatCooldownEndMs)
    ZO_ClearTable(self.combatCooldownDurationMs)
end

--- @param keepSlottedId integer
function CompanionAbilityTrack:ClearOtherCombatCooldowns(keepSlottedId)
    local slottedIdsToClear = {}
    for slottedId in pairs(self.combatCooldownEndMs) do
        if slottedId ~= keepSlottedId then
            slottedIdsToClear[#slottedIdsToClear + 1] = slottedId
        end
    end
    for _, slottedId in ipairs(slottedIdsToClear) do
        self:ClearCombatCooldown(slottedId)
    end
    self:RefreshAllEffects(false)
end

--- @param hasteAbilityId integer
function CompanionAbilityTrack:ScheduleHasteCooldownReset(hasteAbilityId)
    self.hasteResetGeneration = self.hasteResetGeneration + 1
    local resetGeneration = self.hasteResetGeneration
    local _, castTimeMs = GetAbilityCastInfo(hasteAbilityId, nil, COMPANION_CASTER_UNIT_TAG)
    local track = self
    local function ResetOtherCooldowns()
        if track.hasteResetGeneration ~= resetGeneration then
            return
        end
        track:ClearOtherCombatCooldowns(hasteAbilityId)
    end
    if castTimeMs and castTimeMs > 0 then
        zo_callLater(ResetOtherCooldowns, castTimeMs)
    else
        ResetOtherCooldowns()
    end
end

--- @param slottedId integer
function CompanionAbilityTrack:StartCombatCooldown(slottedId)
    local existingEndMs = self.combatCooldownEndMs[slottedId]
    if existingEndMs then
        local remainingMs = existingEndMs - GetGameTimeMilliseconds()
        if remainingMs > 0 then
            return
        end
    end

    local durationMs = GetAbilityCooldown(slottedId, COMPANION_CASTER_UNIT_TAG)
    if durationMs and durationMs > 0 then
        self.combatCooldownEndMs[slottedId] = GetGameTimeMilliseconds() + durationMs
        self.combatCooldownDurationMs[slottedId] = durationMs
        self:SyncUpdateTick()
    end
end

--- @param slottedId integer
--- @param trackAbilityId integer
--- @param hitValue integer
function CompanionAbilityTrack:StartCombatTrackTimer(slottedId, trackAbilityId, hitValue)
    local durationMs = hitValue
    if durationMs < 500 then
        durationMs = GetAbilityDuration(trackAbilityId)
    end
    if durationMs and durationMs > 0 then
        self.combatTrackEndMs[slottedId] = GetGameTimeMilliseconds() + durationMs
        self.combatTrackDurationMs[slottedId] = durationMs
        self:SyncUpdateTick()
    end
end

--- @param frameData table
function CompanionAbilityTrack:BindSlotControls(frameData)
    local container = frameData.control:GetNamedChild("_CompanionAbilities")

    if not self.row then
        self.row = CompanionAbilityRow:New(container)
    end

    container:SetDrawLayer(DL_CONTROLS)
    container:SetDrawTier(DT_MEDIUM)

    local settings = GetCompanionAbilityTrackSettings()
    local iconSize = settings.iconSize

    if not self.row.slots[BUILTIN_INTERRUPT_SLOT_KEY] then
        local interruptBackdrop = container:GetNamedChild("_SlotBuiltinInterrupt")
        self.row.slots[BUILTIN_INTERRUPT_SLOT_KEY] = CompanionAbilitySlot:New(interruptBackdrop,
                                                                              {
                                                                                  kind = "builtin",
                                                                                  abilityId = BUILTIN_INTERRUPT_ABILITY_ID,
                                                                              })
        self.row.slots[BUILTIN_INTERRUPT_SLOT_KEY]:ApplyLabelFonts(iconSize)
    end

    for slotIndex = FIRST_SLOT, LAST_SLOT do
        if not self.row.slots[slotIndex] then
            local backdrop = container:GetNamedChild("_Slot" .. tostring(slotIndex))
            self.row.slots[slotIndex] = CompanionAbilitySlot:New(backdrop,
                                                                 {
                                                                     kind = "hotbar",
                                                                     slotIndex = slotIndex,
                                                                 })
            self.row.slots[slotIndex]:ApplyLabelFonts(iconSize)
        end
    end

    frameData.companionAbilities =
    {
        container = container,
        row = self.row,
    }
end

--- @param frameData table
function CompanionAbilityTrack:CreateControls(frameData)
    if frameData.companionAbilities then
        return
    end
    self:BindSlotControls(frameData)
    self:ApplyLayout()
end

function CompanionAbilityTrack:RefreshAll()
    if not self.row then
        return
    end
    self.row:RefreshAll(self, GetCompanionAbilityTrackSettings())
    self:SyncUpdateTick()
end

function CompanionAbilityTrack:RefreshAllStatic()
    if not self.row then
        return
    end
    self.row:RefreshAllStatic(self, GetCompanionAbilityTrackSettings())
end

--- @param allowBuffScan boolean|nil
function CompanionAbilityTrack:RefreshAllEffects(allowBuffScan)
    if not self.row then
        return
    end
    self.row:RefreshAllEffects(self, GetCompanionAbilityTrackSettings(), allowBuffScan)
    self:SyncUpdateTick()
end

function CompanionAbilityTrack:ReconcileAuraCacheForVisibleSlots()
    self:ClearAuraCache()
    if not self.row then
        return
    end
    self.row:RefreshAllEffects(self, GetCompanionAbilityTrackSettings(), true)
    self:SyncUpdateTick()
end

--- @param slotIndex integer
function CompanionAbilityTrack:RefreshSlot(slotIndex)
    if not self.row then
        return
    end
    self.row:RefreshHotbarSlot(self, slotIndex)
    self:SyncUpdateTick()
end

--- @param slottedId integer
function CompanionAbilityTrack:RefreshSlottedAbility(slottedId)
    if not self.row then
        return
    end
    self.row:RefreshSlottedAbility(self, slottedId)
    self:SyncUpdateTick()
end

--- @param slottedId integer
--- @param allowBuffScan boolean|nil
function CompanionAbilityTrack:RefreshSlottedAbilityEffect(slottedId, allowBuffScan)
    if not self.row then
        return
    end
    self.row:RefreshSlottedAbilityEffect(self, slottedId, allowBuffScan)
    self:SyncUpdateTick()
end

function CompanionAbilityTrack:ApplyLayout()
    if not self.row then
        return
    end
    local settings = GetCompanionAbilityTrackSettings()
    self.row:ApplyLayout(settings)
    self:RefreshAllStatic()
    self:RefreshAllEffects(false)
end

--- @return integer
function CompanionAbilityTrack:GetCompanionFrameExtraHeight()
    if not self.row or not self.row:IsFeatureEnabled() then
        return 0
    end
    return GetCompanionAbilityTrackSettings().iconSize + ROW_BELOW_GAP
end

function CompanionAbilityTrack:NeedsUpdateTick()
    if not self.row or not self.row:IsFeatureEnabled() or not self.row:ShouldShow() then
        return false
    end

    if next(self.combatCooldownEndMs) ~= nil then
        return true
    end

    return self:BuiltinInterruptNeedsTick()
end

function CompanionAbilityTrack:UnregisterUpdateTick()
    if not self.updateTickRegistered then
        return
    end
    eventManager:UnregisterForUpdate(UPDATE_NAME)
    self.updateTickRegistered = false
end

function CompanionAbilityTrack:SyncUpdateTick()
    if self:NeedsUpdateTick() then
        self:RegisterUpdateTick()
    else
        self:UnregisterUpdateTick()
    end
end

function CompanionAbilityTrack:RegisterUpdateTick()
    if self.updateTickRegistered then
        return
    end
    local track = self
    eventManager:RegisterForUpdate(UPDATE_NAME, UPDATE_INTERVAL_MS, function ()
        if not track.row or not track.row:IsFeatureEnabled() or not track.row:ShouldShow() then
            track:UnregisterUpdateTick()
            return
        end
        track:RefreshAllEffects(false)
    end)
    self.updateTickRegistered = true
end

--- @param hotbarCategory integer
--- @param actionSlotIndex integer
function CompanionAbilityTrack:OnCompanionHotbarSlotUpdated(hotbarCategory, actionSlotIndex)
    if not IsCompanionBarSlot(hotbarCategory, actionSlotIndex) then
        return
    end
    self:RefreshSlot(actionSlotIndex)
end

--- @param hotbarCategory integer
--- @param actionSlotIndex integer
function CompanionAbilityTrack:OnActionSlotEffectUpdate(hotbarCategory, actionSlotIndex)
    if not IsCompanionBarSlot(hotbarCategory, actionSlotIndex) then
        return
    end
    local slottedId = LUIE.GetSlotTrueBoundId(actionSlotIndex, HOTBAR)
    if slottedId > 0 then
        self:RefreshSlottedAbility(slottedId)
    else
        self:RefreshSlot(actionSlotIndex)
    end
end

--- @param changeType EffectResult
--- @param unitTag string
--- @param beginTime number
--- @param endTime number
--- @param stackCount integer
--- @param abilityId integer
function CompanionAbilityTrack:OnEffectChanged(changeType, unitTag, beginTime, endTime, stackCount, abilityId)
    local slottedId = self.trackIdToSlotted[abilityId]
    if not slottedId then
        return
    end

    if changeType == EFFECT_RESULT_FADED then
        self:ClearAuraCacheEntry(unitTag, abilityId)
    else
        self:SetAuraCacheEntry(unitTag, abilityId, endTime, stackCount, GetAuraDurationMs(beginTime, endTime))
    end

    self:RefreshSlottedAbilityEffect(slottedId)
end

function CompanionAbilityTrack:OnReticleTargetChanged()
    if not self.row or not self.row:ShouldShow() then
        return
    end

    self:ClearAuraCacheForUnitTag("reticleover")

    if self.slottedIdsWithReticleoverTrack[BUILTIN_INTERRUPT_ABILITY_ID] then
        self:RefreshSlottedAbilityEffect(BUILTIN_INTERRUPT_ABILITY_ID, true)
    end

    for slotIndex = FIRST_SLOT, LAST_SLOT do
        local boundId = LUIE.GetSlotTrueBoundId(slotIndex, HOTBAR)
        if self.slottedIdsWithReticleoverTrack[boundId] then
            self:RefreshSlottedAbilityEffect(boundId, true)
        end
    end
end

--- @param newState CompanionState
--- @param oldState CompanionState
function CompanionAbilityTrack:OnActiveCompanionStateChanged(newState, oldState)
    if newState ~= COMPANION_STATE_ACTIVE then
        self:ClearAllCombatTrackTimers()
        self:ClearAllCombatCooldowns()
        self:ClearAuraCache()
    end
    self:RefreshAll()
end

--- @param summonResult CompanionSummonResult
function CompanionAbilityTrack:OnCompanionSummonResult(summonResult)
    if summonResult == COMPANION_SUMMON_RESULT_SUMMON_REQUESTED
    or summonResult == COMPANION_SUMMON_RESULT_SUMMON_AUTO_REQUESTED
    or summonResult == COMPANION_SUMMON_RESULT_ADDED_FOR_GROUP_PLAYER then
        self:RefreshAll()
    else
        self:ClearAllCombatTrackTimers()
        self:ClearAllCombatCooldowns()
        self:ClearAuraCache()
        self:RefreshAll()
    end
end

--- @param result ActionResult
--- @param abilityId integer
function CompanionAbilityTrack:OnCombatEventEffectFaded(result, abilityId)
    if result ~= ACTION_RESULT_EFFECT_FADED then
        return
    end
    local slottedFromTrack = self.trackIdToSlotted[abilityId]
    if not slottedFromTrack then
        return
    end
    self:ClearCombatTrackTimer(slottedFromTrack)
    self:RefreshSlottedAbilityEffect(slottedFromTrack)
end

--- @param result ActionResult
--- @param hitValue integer
--- @param abilityId integer
function CompanionAbilityTrack:OnCombatEventCompanion(result, hitValue, abilityId)
    if result == ACTION_RESULT_BEGIN and self.slottedIds[abilityId] then
        self:StartCombatCooldown(abilityId)
        local entry = CompanionAbilityTrackData[abilityId]
        if entry.resetsOtherCooldowns then
            self:ScheduleHasteCooldownReset(abilityId)
        end
        self:RefreshSlottedAbilityEffect(abilityId)
    end

    local slottedFromTrack = self.trackIdToSlotted[abilityId]
    if not slottedFromTrack then
        return
    end
    if result == ACTION_RESULT_EFFECT_GAINED or result == ACTION_RESULT_EFFECT_GAINED_DURATION then
        self:StartCombatTrackTimer(slottedFromTrack, abilityId, hitValue)
        self:RefreshSlottedAbilityEffect(slottedFromTrack)
    elseif result == ACTION_RESULT_BEGIN and not self.slottedIds[abilityId] then
        self:StartCombatTrackTimer(slottedFromTrack, abilityId, hitValue)
        self:RefreshSlottedAbilityEffect(slottedFromTrack)
    end
end

function CompanionAbilityTrack:RegisterEvents()
    if self.eventsRegistered then
        return
    end
    self.eventsRegistered = true

    local handler = moduleName .. "CompanionAbilityTrack"
    local track = self

    local function RegisterHotbarEvents()
        eventManager:RegisterForEvent(handler .. "HotbarSlot", EVENT_HOTBAR_SLOT_STATE_UPDATED, function (eventId, actionSlotIndex, hotbarCategory)
            track:OnCompanionHotbarSlotUpdated(hotbarCategory, actionSlotIndex)
        end)
        eventManager:RegisterForEvent(handler .. "SlotEffect", EVENT_ACTION_SLOT_EFFECT_UPDATE, function (eventId, hotbarCategory, actionSlotIndex)
            track:OnActionSlotEffectUpdate(hotbarCategory, actionSlotIndex)
        end)
        eventManager:RegisterForEvent(handler, EVENT_ACTION_SLOTS_ALL_HOTBARS_UPDATED, function (eventId)
            track:RefreshAll()
        end)
        eventManager:RegisterForEvent(handler, EVENT_COMPANION_SKILLS_FULL_UPDATE, function (eventId, isInit)
            track:RefreshAll()
        end)
        eventManager:RegisterForEvent(handler, EVENT_ACTION_BAR_LOCKED_REASON_CHANGED, function (eventId)
            track:RefreshAll()
        end)
    end

    local function RegisterEffectEvents()
        local function OnEffectChangedEvent(eventId, changeType, effectSlot, effectName, unitTag, beginTime, endTime, stackCount, iconName, deprecatedBuffType, effectType, abilityType, statusEffectType, unitName, unitId, abilityId, sourceType)
            track:OnEffectChanged(changeType, unitTag, beginTime, endTime, stackCount, abilityId)
        end
        local effectUnitTags = { "companion", "reticleover", "player", "reticleovertarget", "reticleovercompanion" }
        for index, unitTag in ipairs(effectUnitTags) do
            local effectHandler = handler .. "Effect" .. tostring(index)
            eventManager:RegisterForEvent(effectHandler, EVENT_EFFECT_CHANGED, OnEffectChangedEvent)
            eventManager:AddFilterForEvent(effectHandler, EVENT_EFFECT_CHANGED, REGISTER_FILTER_UNIT_TAG, unitTag)
        end
    end

    local function RegisterCombatEvents()
        eventManager:RegisterForEvent(handler .. "CombatFade", EVENT_COMBAT_EVENT, function (eventId, result, isError, abilityName, abilityGraphic, abilityActionSlotType, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
            track:OnCombatEventEffectFaded(result, abilityId)
        end)
        eventManager:AddFilterForEvent(handler .. "CombatFade", EVENT_COMBAT_EVENT, REGISTER_FILTER_IS_ERROR, false)

        eventManager:RegisterForEvent(handler .. "CombatCompanion", EVENT_COMBAT_EVENT, function (eventId, result, isError, abilityName, abilityGraphic, abilityActionSlotType, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
            track:OnCombatEventCompanion(result, hitValue, abilityId)
        end)
        eventManager:AddFilterForEvent(handler .. "CombatCompanion", EVENT_COMBAT_EVENT, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER_COMPANION, REGISTER_FILTER_IS_ERROR, false)
    end

    local function RegisterCompanionLifecycleEvents()
        eventManager:RegisterForEvent(handler, EVENT_ACTIVE_COMPANION_STATE_CHANGED, function (eventId, newState, oldState)
            track:OnActiveCompanionStateChanged(newState, oldState)
        end)
        eventManager:RegisterForEvent(handler, EVENT_COMPANION_ACTIVATED, function (eventId, companionId)
            track:RefreshAllStatic()
            track:ReconcileAuraCacheForVisibleSlots()
        end)
        eventManager:RegisterForEvent(handler, EVENT_COMPANION_DEACTIVATED, function (eventId)
            track:ClearAllCombatTrackTimers()
            track:ClearAllCombatCooldowns()
            track:ClearAuraCache()
            track:RefreshAll()
        end)
        eventManager:RegisterForEvent(handler, EVENT_COMPANION_SUMMON_RESULT, function (eventId, summonResult, companionId)
            track:OnCompanionSummonResult(summonResult)
        end)
        eventManager:RegisterForEvent(handler, EVENT_RETICLE_TARGET_CHANGED, function (eventId)
            track:OnReticleTargetChanged()
        end)
    end

    RegisterHotbarEvents()
    RegisterEffectEvents()
    RegisterCombatEvents()
    RegisterCompanionLifecycleEvents()
end

function CompanionAbilityTrack:Initialize()
    self:BuildLookupTables()

    local frame = UnitFrames.CustomFrames["companion"]
    if frame then
        if not frame.companionAbilities then
            self:CreateControls(frame)
        elseif not self.row then
            self:BindSlotControls(frame)
            self:ApplyLayout()
        end
    end

    self:RegisterEvents()
    self:RefreshAllStatic()
    self:ReconcileAuraCacheForVisibleSlots()
end
