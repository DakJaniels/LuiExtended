-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

--- @class (partial) UnitFrames
local UnitFrames = LUIE.UnitFrames
local pairs = pairs
local tostring = tostring
local type = type
local ATTRIBUTE_HEALTH = ATTRIBUTE_HEALTH
local COMBAT_MECHANIC_FLAGS_HEALTH = COMBAT_MECHANIC_FLAGS_HEALTH
local STAT_MITIGATION = STAT_MITIGATION
local string = string

-- -----------------------------------------------------------------------------
-- * DEBUG FUNCTIONS *
-- -----------------------------------------------------------------------------
-- Slash command driven previews that exercise the same layout / static / power
-- pipelines used at runtime so debugging reflects the user's saved positions,
-- bar dimensions, label visibility, and SV-driven control toggles.
--
-- All previews mirror live data from the player so power bars, names, class
-- icon, etc. populate immediately without waiting for unrelated events.
local PREVIEW_SOURCE_UNIT = "player"

UnitFrames.debugAttributeVisualOverrides = UnitFrames.debugAttributeVisualOverrides or {}
UnitFrames.debugReticleTargetLog = false

local function VisualEffectCacheKey(visualType, statType, attributeType, powerType)
    return string.format("%d_%d_%d_%d", visualType, statType, attributeType, powerType)
end

local function SetDebugVisualOverride(visualUnitTag, visualType, statType, attributeType, powerType, value)
    UnitFrames.debugAttributeVisualOverrides[visualUnitTag] = UnitFrames.debugAttributeVisualOverrides[visualUnitTag] or {}
    local key = VisualEffectCacheKey(visualType, statType, attributeType, powerType)
    if value == nil or value == 0 then
        UnitFrames.debugAttributeVisualOverrides[visualUnitTag][key] = nil
    else
        UnitFrames.debugAttributeVisualOverrides[visualUnitTag][key] = value
    end
    if UnitFrames.InvalidateAttributeVisualEffectCache then
        UnitFrames.InvalidateAttributeVisualEffectCache(visualUnitTag)
    end
end

function UnitFrames.ClearDebugAttributeVisualOverrides(visualUnitTag)
    if visualUnitTag then
        UnitFrames.debugAttributeVisualOverrides[visualUnitTag] = nil
        if UnitFrames.InvalidateAttributeVisualEffectCache then
            UnitFrames.InvalidateAttributeVisualEffectCache(visualUnitTag)
        end
    else
        UnitFrames.debugAttributeVisualOverrides = {}
        if UnitFrames.InvalidateAttributeVisualEffectCache then
            UnitFrames.InvalidateAttributeVisualEffectCache(nil)
        end
    end
end

local function InitSavedHealthForFrame(frameKey, sourceUnitTag)
    if not UnitFrames.savedHealth[frameKey] then
        UnitFrames.savedHealth[frameKey] = { 1, 1, 1, 0, 0 }
    end
    local saved = UnitFrames.savedHealth[frameKey]
    local healthValue, healthMax, healthEffectiveMax = GetUnitPower(sourceUnitTag, COMBAT_MECHANIC_FLAGS_HEALTH)
    saved[1] = healthValue
    saved[2] = healthMax
    saved[3] = healthEffectiveMax
end

-- Pushes live power into `frame` while using `frameKey` for savedHealth / visualizer lookups.
local function PushPowerValuesForFrame(frame, frameKey, sourceUnitTag)
    if not frame then return end
    InitSavedHealthForFrame(frameKey, sourceUnitTag)
    for powerType, control in pairs(frame) do
        if type(powerType) == "number" and control then
            local powerValue, powerMax, powerEffectiveMax = GetUnitPower(sourceUnitTag, powerType)
            UnitFrames.UpdateAttribute(frameKey, powerType, control, powerValue, powerEffectiveMax, false, nil)
        end
    end
end

local function ResolveFrameKey(frameArg)
    if not frameArg or frameArg == "" then
        return "player"
    end
    local aliases =
    {
        sg1 = "SmallGroup1",
        sg2 = "SmallGroup2",
        sg3 = "SmallGroup3",
        sg4 = "SmallGroup4",
        rg1 = "RaidGroup1",
        rg2 = "RaidGroup2",
        tar = "reticleover",
        target = "reticleover",
    }
    local key = aliases[string.lower(frameArg)] or frameArg
    if UnitFrames.CustomFrames[key] then
        return key
    end
    return key
end

local function RefreshDebugAttributeVisualizers(visualUnitTag)
    local healthEffectiveMax = 1
    if UnitFrames.savedHealth[visualUnitTag] then
        healthEffectiveMax = UnitFrames.savedHealth[visualUnitTag][3] or 1
    end
    if healthEffectiveMax < 1 then
        healthEffectiveMax = 1
    end

    UnitFrames.ForEachVisualizerForUnit(visualUnitTag, function (visualizer)
        for module in pairs(visualizer.visualModules or {}) do
            if module.UpdateStat then
                module:UpdateStat(visualUnitTag, STAT_ARMOR_RATING, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH)
                module:UpdateStat(visualUnitTag, STAT_POWER, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH)
            end
            if module.UpdateForceArmorShred and ATTRIBUTE_VISUAL_FORCE_ARMOR_SHRED then
                module:UpdateForceArmorShred(visualUnitTag, STAT_ARMOR_RATING, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH)
            end
            if module.UpdateRegen then
                module:UpdateRegen(visualUnitTag, STAT_HEALTH_REGEN_COMBAT, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH)
                module:UpdateRegen(visualUnitTag, STAT_MAGICKA_REGEN_COMBAT, ATTRIBUTE_MAGICKA, COMBAT_MECHANIC_FLAGS_MAGICKA)
                module:UpdateRegen(visualUnitTag, STAT_STAMINA_REGEN_COMBAT, ATTRIBUTE_STAMINA, COMBAT_MECHANIC_FLAGS_STAMINA)
            end
            if module.UpdatePossession then
                local possessionValue = UnitFrames.GetAttributeVisualEffectValue(visualUnitTag, ATTRIBUTE_VISUAL_POSSESSION, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH)
                module:UpdatePossession(visualUnitTag, possessionValue)
            end
            if module.UpdateInvulnerable then
                module:UpdateInvulnerable(visualUnitTag)
            end
            if module.UpdateShield then
                local shieldValue = UnitFrames.GetAttributeVisualEffectValue(visualUnitTag, ATTRIBUTE_VISUAL_POWER_SHIELDING, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH)
                local traumaValue = UnitFrames.GetAttributeVisualEffectValue(visualUnitTag, ATTRIBUTE_VISUAL_TRAUMA, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH)
                local noHealValue = UnitFrames.GetAttributeVisualEffectValue(visualUnitTag, ATTRIBUTE_VISUAL_NO_HEALING, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH)
                module:UpdateShield(visualUnitTag, shieldValue, healthEffectiveMax)
                module:UpdateTrauma(visualUnitTag, traumaValue, healthEffectiveMax)
                module:UpdateNoHealing(visualUnitTag, noHealValue)
            end
        end
    end)
end

local DEBUG_VISUAL_PRESET_NAMES =
{
    "power", "powerdec", "armor", "armordec", "armorshred", "hot", "dot", "maghot", "stamhot",
    "shield", "trauma", "noheal", "possession", "unwavering", "clear",
}

local function ApplyDebugVisualPreset(visualUnitTag, presetName)
    presetName = string.lower(presetName or "")

    local isKnown = presetName == "" or presetName == "clear"
    if not isKnown then
        for _, name in ipairs(DEBUG_VISUAL_PRESET_NAMES) do
            if name == presetName then
                isKnown = true
                break
            end
        end
    end
    if not isKnown then
        return false
    end

    UnitFrames.ClearDebugAttributeVisualOverrides(visualUnitTag)
    if UnitFrames.savedHealth[visualUnitTag] then
        UnitFrames.savedHealth[visualUnitTag][4] = 0
        UnitFrames.savedHealth[visualUnitTag][5] = 0
    end

    local maxHealth = (UnitFrames.savedHealth[visualUnitTag] and UnitFrames.savedHealth[visualUnitTag][3]) or 20000
    if maxHealth < 1 then maxHealth = 20000 end

    if presetName == "clear" or presetName == "" then
        RefreshDebugAttributeVisualizers(visualUnitTag)
        return true
    end

    if presetName == "power" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_INCREASED_STAT, STAT_POWER, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, 1)
    elseif presetName == "powerdec" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_DECREASED_STAT, STAT_POWER, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, -1)
    elseif presetName == "armor" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_DECREASED_STAT, STAT_ARMOR_RATING, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, -1)
    elseif presetName == "armordec" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_INCREASED_STAT, STAT_ARMOR_RATING, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, 1)
    elseif presetName == "armorshred" then
        if ATTRIBUTE_VISUAL_FORCE_ARMOR_SHRED then
            SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_FORCE_ARMOR_SHRED, STAT_ARMOR_RATING, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, 1)
        end
    elseif presetName == "hot" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_INCREASED_REGEN_POWER, STAT_HEALTH_REGEN_COMBAT, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, -1)
    elseif presetName == "dot" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_DECREASED_REGEN_POWER, STAT_HEALTH_REGEN_COMBAT, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, 1)
    elseif presetName == "maghot" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_INCREASED_REGEN_POWER, STAT_MAGICKA_REGEN_COMBAT, ATTRIBUTE_MAGICKA, COMBAT_MECHANIC_FLAGS_MAGICKA, -1)
    elseif presetName == "stamhot" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_INCREASED_REGEN_POWER, STAT_STAMINA_REGEN_COMBAT, ATTRIBUTE_STAMINA, COMBAT_MECHANIC_FLAGS_STAMINA, -1)
    elseif presetName == "shield" then
        local shieldAmount = zo_floor(maxHealth * 0.35)
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_POWER_SHIELDING, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, shieldAmount)
        if UnitFrames.savedHealth[visualUnitTag] then
            UnitFrames.savedHealth[visualUnitTag][4] = shieldAmount
        end
    elseif presetName == "trauma" then
        local traumaAmount = zo_floor(maxHealth * 0.25)
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_TRAUMA, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, traumaAmount)
        if UnitFrames.savedHealth[visualUnitTag] then
            UnitFrames.savedHealth[visualUnitTag][5] = traumaAmount
        end
    elseif presetName == "noheal" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_NO_HEALING, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, 1)
    elseif presetName == "possession" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_POSSESSION, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, 1)
    elseif presetName == "unwavering" then
        SetDebugVisualOverride(visualUnitTag, ATTRIBUTE_VISUAL_UNWAVERING_POWER, STAT_MITIGATION, ATTRIBUTE_HEALTH, COMBAT_MECHANIC_FLAGS_HEALTH, 1)
    else
        return false
    end

    RefreshDebugAttributeVisualizers(visualUnitTag)
    return true
end

local function NotifyMissing(name)
    LUIE.ChatOutput:AddSystemMessage(string.format("[LUIE] UnitFrames debug: '%s' frame not enabled in settings.", name))
end

-- -----------------------------------------------------------------------------
-- Shared helpers
-- -----------------------------------------------------------------------------

-- Re-applies SV-backed (or dynamic-default) anchors to every custom TLW.
local function ApplyPositions()
    if UnitFrames.CustomFramesSetPositions then
        UnitFrames.CustomFramesSetPositions()
    end
end

-- Pushes live attribute values from `sourceUnitTag` into every numeric power
-- key on the supplied frame, exactly like UnitFrames.OnPowerUpdate would on a
-- real EVENT_POWER_UPDATE for that unit.
local function PushPowerValues(frame, sourceUnitTag)
    if not frame then return end
    for powerType, control in pairs(frame) do
        if type(powerType) == "number" and control then
            local powerValue, _, powerEffectiveMax = GetUnitPower(sourceUnitTag, powerType)
            UnitFrames.UpdateAttribute(sourceUnitTag, powerType, control, powerValue, powerEffectiveMax, false, nil)
        end
    end
end

-- Sets the preview unitTag and refreshes name labels, class icon, role icon,
-- AVA rank, etc. through the same path the runtime uses.
local function RefreshFrameStatics(frame, sourceUnitTag)
    if not frame then return end
    frame.unitTag = sourceUnitTag
    UnitFrames.UpdateStaticControls(frame)
end

-- Unhides both the TLW and the inner control. Layout functions only flip the
-- TLW when called with unhide=true; we always pass false so we can pick which
-- frames within a shared layout group become visible.
local function ShowFrame(frame)
    if not frame then return end
    if frame.tlw then frame.tlw:SetHidden(false) end
    if frame.control then frame.control:SetHidden(false) end
end

local function PreviewFrame(frame, sourceUnitTag)
    if not frame then return end
    ShowFrame(frame)
    RefreshFrameStatics(frame, sourceUnitTag)
    PushPowerValues(frame, sourceUnitTag)
end

local function ShowFrameForDebug(frameKey)
    local frame = UnitFrames.CustomFrames[frameKey]
    if not frame then
        return nil
    end
    ShowFrame(frame)
    if string.sub(frameKey, 1, 10) == "SmallGroup" then
        ApplyPositions()
        UnitFrames.CustomFramesApplyLayoutGroup(false)
        UnitFrames.RefreshCustomFrameShields()
        if frame.tlw then frame.tlw:SetHidden(false) end
    elseif string.sub(frameKey, 1, 9) == "RaidGroup" then
        ApplyPositions()
        UnitFrames.CustomFramesApplyLayoutRaid(false, true)
        UnitFrames.RefreshCustomFrameShields()
        if frame.tlw then frame.tlw:SetHidden(false) end
    elseif frameKey == "player" then
        ApplyPositions()
        UnitFrames.CustomFramesApplyLayoutPlayerFrame(false)
    elseif frameKey == "reticleover" then
        ApplyPositions()
        UnitFrames.CustomFramesApplyLayoutReticleoverFrame(false)
    elseif string.sub(frameKey, 1, 4) == "boss" then
        ApplyPositions()
        UnitFrames.CustomFramesApplyLayoutBosses(true)
    end
    RefreshFrameStatics(frame, PREVIEW_SOURCE_UNIT)
    PushPowerValuesForFrame(frame, frameKey, PREVIEW_SOURCE_UNIT)
    return frame
end

local function DebugAttributeVisuals(arg1, arg2)
    if not arg1 or arg1 == "" or string.lower(arg1) == "help" then
        LUIE.ChatOutput:AddSystemMessage("[LUIE] /luieufdebug <frame> <preset>  - frame: player, reticleover, SmallGroup1, sg1, RaidGroup1, boss1, …")
        LUIE.ChatOutput:AddSystemMessage("[LUIE] Presets: " .. table.concat(DEBUG_VISUAL_PRESET_NAMES, ", "))
        return
    end

    local frameKey
    local presetName

    if arg2 and arg2 ~= "" then
        frameKey = ResolveFrameKey(arg1)
        presetName = string.lower(arg2)
    else
        frameKey = ResolveFrameKey("player")
        presetName = string.lower(arg1)
    end

    if not UnitFrames.CustomFrames[frameKey] then
        LUIE.ChatOutput:AddSystemMessage(string.format("[LUIE] UnitFrames debug: unknown or disabled frame '%s'.", frameKey))
        return
    end

    ShowFrameForDebug(frameKey)

    if not ApplyDebugVisualPreset(frameKey, presetName) then
        LUIE.ChatOutput:AddSystemMessage(string.format("[LUIE] Unknown visual preset '%s'. Use /luieufdebug help.", presetName))
        return
    end

    LUIE.ChatOutput:AddSystemMessage(string.format("[LUIE] UnitFrames visual debug: %s --> %s", frameKey, presetName))
end

-- -----------------------------------------------------------------------------
-- Single-frame previews
-- -----------------------------------------------------------------------------

local function DebugPlayer()
    local frame = UnitFrames.CustomFrames["player"]
    if not frame then
        NotifyMissing("player")
        return
    end
    ApplyPositions()
    UnitFrames.CustomFramesApplyLayoutPlayerFrame(false)
    PreviewFrame(frame, PREVIEW_SOURCE_UNIT)
end

local function DebugTarget()
    local frame = UnitFrames.CustomFrames["reticleover"]
    if not frame then
        NotifyMissing("reticleover")
        return
    end
    ApplyPositions()
    UnitFrames.CustomFramesApplyLayoutReticleoverFrame(false)
    PreviewFrame(frame, PREVIEW_SOURCE_UNIT)
end

local function DebugAva()
    local frame = UnitFrames.CustomFrames["AvaPlayerTarget"]
    if not frame then
        NotifyMissing("AvaPlayerTarget")
        return
    end
    ApplyPositions()
    UnitFrames.CustomFramesApplyLayoutAvaPlayerTargetFrame(false)
    PreviewFrame(frame, PREVIEW_SOURCE_UNIT)
end

local function DebugCompanion()
    local frame = UnitFrames.CustomFrames["companion"]
    if not frame then
        NotifyMissing("companion")
        return
    end
    ApplyPositions()
    UnitFrames.CustomFramesApplyLayoutCompanion(false)
    PreviewFrame(frame, PREVIEW_SOURCE_UNIT)
end

local function DebugGroup()
    local first = UnitFrames.CustomFrames["SmallGroup1"]
    if not first then
        NotifyMissing("SmallGroup")
        return
    end
    ApplyPositions()
    UnitFrames.CustomFramesApplyLayoutGroup(false)
    if first.tlw then first.tlw:SetHidden(false) end
    for i = 1, 4 do
        PreviewFrame(UnitFrames.CustomFrames["SmallGroup" .. i], PREVIEW_SOURCE_UNIT)
    end
    UnitFrames.OnLeaderUpdate(nil, "SmallGroup1")
end

--- /luiufraid [6|9]: with a team size argument the raid preview pretends to be in a Big Team Battles battleground of
--- that size (UnitFrames.GetBattlegroundRaidTeamSize honours debugBattlegroundTeamSizeOverride), so the
--- RaidLayoutBattleground shapes can be checked outside a match. No argument = regular 12 player layout.
--- @param arg string|nil
local function DebugRaid(arg)
    local first = UnitFrames.CustomFrames["RaidGroup1"]
    if not first then
        NotifyMissing("RaidGroup")
        return
    end
    local trimmedArg = (type(arg) == "string" and arg:match("^%s*(.-)%s*$")) or ""
    local battlegroundTeamSize = tonumber(trimmedArg)
    if battlegroundTeamSize and battlegroundTeamSize > STANDARD_GROUP_SIZE_THRESHOLD and battlegroundTeamSize <= 12 then
        UnitFrames.debugBattlegroundTeamSizeOverride = battlegroundTeamSize
        LUIE.ChatOutput:AddSystemMessage(string.format("[LUIE] Raid preview: battleground layout for a %d player team. Run /luiufraid without a number to go back to the 12 player layout.", battlegroundTeamSize))
    else
        UnitFrames.debugBattlegroundTeamSizeOverride = nil
    end
    ApplyPositions()
    UnitFrames.CustomFramesApplyLayoutRaid(false, true)
    if first.tlw then first.tlw:SetHidden(false) end
    for i = 1, 12 do
        PreviewFrame(UnitFrames.CustomFrames["RaidGroup" .. i], PREVIEW_SOURCE_UNIT)
    end
    UnitFrames.OnLeaderUpdate(nil, "RaidGroup1")
end

local function DebugPets()
    local first = UnitFrames.CustomFrames["PetGroup1"]
    if not first then
        NotifyMissing("PetGroup")
        return
    end
    ApplyPositions()
    UnitFrames.CustomFramesApplyLayoutPet(false)
    if first.tlw then first.tlw:SetHidden(false) end
    for i = 1, 7 do
        PreviewFrame(UnitFrames.CustomFrames["PetGroup" .. i], PREVIEW_SOURCE_UNIT)
    end
end

local DEBUG_BOSS_THRESHOLD_HP_STEPS = { 100, 88, 76, 74, 49, 24, 5 }
local debugBossThresholdHpStepIndex = 1

local function DebugBossThresholdHp(arg)
    if not UnitFrames.debugBossThresholdPreviewActive then
        LUIE.ChatOutput:AddSystemMessage("[LUIE] Run /luiufboss first to enable boss threshold mechanic preview.")
        return
    end

    local percent
    local trimmed = (arg and arg:match("^%s*(.-)%s*$")) or ""
    if trimmed == "" then
        debugBossThresholdHpStepIndex = (debugBossThresholdHpStepIndex % #DEBUG_BOSS_THRESHOLD_HP_STEPS) + 1
        percent = DEBUG_BOSS_THRESHOLD_HP_STEPS[debugBossThresholdHpStepIndex]
    elseif string.lower(trimmed) == "reset" then
        debugBossThresholdHpStepIndex = 1
        percent = DEBUG_BOSS_THRESHOLD_HP_STEPS[1]
    else
        percent = tonumber(trimmed)
        if not percent then
            LUIE.ChatOutput:AddSystemMessage("[LUIE] /luiufbosshp [percent|reset] - e.g. 88, 74, or empty to step through demo HP.")
            return
        end
    end

    if UnitFrames.SetBossThresholdDebugPreviewHealth(percent) then
        LUIE.ChatOutput:AddSystemMessage(string.format(
            "[LUIE] Boss threshold debug HP set to %d%% (next-upcoming mechanic + fade).",
            zo_clamp(zo_round(percent), 0, 100)
        ))
    end
end

local function DebugBosses()
    local first = UnitFrames.CustomFrames["boss1"]
    if not first then
        NotifyMissing("boss")
        return
    end

    if not UnitFrames.SV.BossShowThresholdMarkers then
        LUIE.ChatOutput:AddSystemMessage("[LUIE] Enable Unit Frames → Boss → Show threshold markers, then run /luiufboss again.")
    end

    ApplyPositions()
    UnitFrames.CustomFramesApplyLayoutBosses(true)

    for i = BOSS_RANK_ITERATION_BEGIN, BOSS_RANK_ITERATION_END do
        local frame = UnitFrames.CustomFrames["boss" .. i]
        if frame and frame.control then
            if i == BOSS_RANK_ITERATION_BEGIN then
                ShowFrame(frame)
                if frame.name then
                    frame.name:SetText("Saint Olms the Just (debug)")
                end
            else
                frame.control:SetHidden(true)
            end
        end
    end

    debugBossThresholdHpStepIndex = 1
    if UnitFrames.ApplyBossThresholdMarkersSlashDebugPreview() then
        UnitFrames.SetBossThresholdDebugPreviewHealth(DEBUG_BOSS_THRESHOLD_HP_STEPS[1])
        LUIE.ChatOutput:AddSystemMessage(
            "[LUIE] Boss threshold preview: 90/75/50/25 \"Big Jump\" at 100%% HP. Use /luiufbosshp to step HP (88→76→74…) or /luiufbosshp 77 for imminent band."
        )
    end
end

-- -----------------------------------------------------------------------------
-- Toggle-all
-- -----------------------------------------------------------------------------

UnitFrames.debugAllActive = UnitFrames.debugAllActive or false

local function EnableAllPreviews()
    DebugPlayer()
    DebugTarget()
    DebugAva()
    DebugCompanion()
    DebugGroup()
    DebugRaid()
    DebugPets()
    DebugBosses()
end

-- Restores game-driven state by routing through the same public refresh
-- functions runtime uses. Avoids duplicating hide/clear logic.
local function DisableAllPreviews()
    UnitFrames.ClearDebugAttributeVisualOverrides(nil)

    if UnitFrames.CustomFrames["player"] and UnitFrames.ReloadValues then
        UnitFrames.ReloadValues("player")
    end

    if UnitFrames.CustomFrames["reticleover"] or UnitFrames.CustomFrames["AvaPlayerTarget"] then
        if DoesUnitExist("reticleover") and UnitFrames.OnReticleTargetChanged then
            UnitFrames.OnReticleTargetChanged(nil)
        elseif UnitFrames.ClearTargetFrame then
            UnitFrames.ClearTargetFrame()
        end
    end

    if UnitFrames.CustomFrames["companion"] and UnitFrames.CompanionUpdate then
        UnitFrames.CompanionUpdate()
    end

    if UnitFrames.CustomFrames["PetGroup1"] and UnitFrames.CustomPetUpdate then
        UnitFrames.CustomPetUpdate()
    end

    -- Drop any /luiufraid 6|9 battleground team size override before the live group state is restored
    UnitFrames.debugBattlegroundTeamSizeOverride = nil
    if (UnitFrames.CustomFrames["SmallGroup1"] or UnitFrames.CustomFrames["RaidGroup1"]) and UnitFrames.CustomFramesGroupUpdate then
        UnitFrames.CustomFramesGroupUpdate()
    end

    if UnitFrames.ClearBossThresholdDebugPreview then
        UnitFrames.ClearBossThresholdDebugPreview()
    end

    if UnitFrames.CustomFrames["boss1"] and UnitFrames.OnBossesChanged then
        UnitFrames.OnBossesChanged(nil)
    end
end

local function DebugAll()
    UnitFrames.debugAllActive = not UnitFrames.debugAllActive
    if UnitFrames.debugAllActive then
        UnitFrames.debugAllCapturedMovingState = UnitFrames.CustomFramesMovingState == true
        EnableAllPreviews()
        UnitFrames.CustomFramesSetMovingState(true)
    else
        local revertMoving = UnitFrames.debugAllCapturedMovingState == true
        UnitFrames.debugAllCapturedMovingState = nil
        DisableAllPreviews()
        UnitFrames.CustomFramesSetMovingState(revertMoving)
    end
end

-- -----------------------------------------------------------------------------
-- Font diagnostics dump
-- -----------------------------------------------------------------------------

-- One representative custom-frame unitTag per appearance category. Used by the
-- font dump to read the live `name` label height for that category.
local DUMP_REPRESENTATIVE_FRAME =
{
    player = "player",
    target = "reticleover",
    group = "SmallGroup1",
    raid = "RaidGroup1",
    companion = "companion",
    pet = "PetGroup1",
    boss = "boss1",
    ava = "AvaPlayerTarget",
}

local function formatNumber(value)
    if value == nil then
        return "nil"
    end
    if type(value) == "number" then
        if value == math.floor(value) then
            return tostring(value)
        end
        return string.format("%.1f", value)
    end
    return tostring(value)
end

-- Returns the SV bar width / name-clip values that drive the name label width
-- for each category, plus the expected label width math (for cross-checking
-- whether layout actually applied the clip on the live label). nil = no SV.
local function geometrySVForCategory(category)
    local sv = UnitFrames.SV
    if not sv then return nil end
    if category == "raid" then
        local iconOption = sv.RaidIconOptions or 1
        -- Minimum gutter only. A wider health or dead label reserves more at runtime.
        -- Inset 5 with no icon, 22 with a class/role/leader icon, plus the 5px right anchor and 4px gap.
        local leftInset = (iconOption == 1) and 5 or 22
        local minimumReserve = (sv.RaidNameClip or 0) + 5 + 4
        return
        {
            barWidth = sv.RaidBarWidth,
            clip = sv.RaidNameClip,
            iconOption = iconOption,
            expectedNameWidth = zo_max(0, sv.RaidBarWidth - leftInset - minimumReserve),
        }
    elseif category == "pet" then
        local minimumReserve = (sv.PetNameClip or 0) + 5 + 4
        return
        {
            barWidth = sv.PetWidth,
            clip = sv.PetNameClip,
            expectedNameWidth = zo_max(0, sv.PetWidth - 5 - minimumReserve),
        }
    elseif category == "companion" then
        local minimumReserve = (sv.CompanionNameClip or 0) + 5 + 4
        return
        {
            barWidth = sv.CompanionWidth,
            clip = sv.CompanionNameClip,
            expectedNameWidth = zo_max(0, sv.CompanionWidth - 5 - minimumReserve),
        }
    elseif category == "boss" then
        return
        {
            barWidth = sv.BossBarWidth,
            expectedNameWidth = zo_max(0, sv.BossBarWidth - 5 - 9),
        }
    end
    return nil
end

-- Returns the rhb/control width for the given frame and category (so the dump can
-- show whether the parent that the name label is anchored to is sized correctly).
-- ESO's COMBAT_MECHANIC_FLAGS_HEALTH is the live key the unitframe table uses.
local function parentBarWidthForFrame(frame)
    if not frame then return nil end
    local healthEntry = frame[COMBAT_MECHANIC_FLAGS_HEALTH]
    if healthEntry and healthEntry.backdrop and healthEntry.backdrop.GetWidth then
        return healthEntry.backdrop:GetWidth()
    end
    if frame.control and frame.control.GetWidth then
        return frame.control:GetWidth()
    end
    return nil
end

local function tlwHiddenForFrame(frame)
    if not frame or not frame.tlw or not frame.tlw.IsHidden then return nil end
    return frame.tlw:IsHidden()
end

function UnitFrames.DumpFontDiagnostics()
    LUIE.ChatOutput:AddSystemMessage("[LUIE] UnitFrames font diagnostics:")
    local sv = UnitFrames.SV
    local svRoot = sv and sv.CustomFrameAppearance or {}
    local groupSize = GetGroupSize()
    LUIE.ChatOutput:AddSystemMessage(string.format("  context: groupSize=%d", groupSize))
    for _, category in ipairs(UnitFrames.APPEARANCE_CATEGORY_IDS) do
        local rawEntry = svRoot[category] or {}
        local resolved = UnitFrames.GetCustomFrameAppearance(category)
        local captionSize = UnitFrames.GetCustomFrameCaptionSize(category)
        local frameKey = DUMP_REPRESENTATIVE_FRAME[category]
        local frame = frameKey and UnitFrames.CustomFrames[frameKey]
        local nameWidth = "n/a"
        local nameHeight = "n/a"
        local textWidth = "n/a"
        local textHeight = "n/a"
        local nameHidden = "n/a"
        if frame and frame.name then
            nameWidth = formatNumber(frame.name:GetWidth())
            nameHeight = formatNumber(frame.name:GetHeight())
            textWidth = formatNumber(frame.name:GetTextWidth())
            textHeight = formatNumber(frame.name:GetTextHeight())
            if frame.name.IsHidden then
                nameHidden = tostring(frame.name:IsHidden())
            end
        end
        LUIE.ChatOutput:AddSystemMessage(string.format(
            "  %s: raw{face=%s style=%s bars=%s other=%s tex=%s} resolved{bars=%s other=%s caption=%s} label{w=%s h=%s text=%sx%s hidden=%s frame=%s}",
            category,
            tostring(rawEntry.fontFace),
            formatNumber(rawEntry.fontStyle),
            formatNumber(rawEntry.fontBars),
            formatNumber(rawEntry.fontOther),
            tostring(rawEntry.texture),
            formatNumber(resolved.fontBars),
            formatNumber(resolved.fontOther),
            formatNumber(captionSize),
            nameWidth,
            nameHeight,
            textWidth,
            textHeight,
            nameHidden,
            tostring(frameKey)
        ))
        local geom = geometrySVForCategory(category)
        if geom then
            local parts = {}
            if geom.barWidth then parts[#parts + 1] = "barW=" .. formatNumber(geom.barWidth) end
            if geom.clip then parts[#parts + 1] = "clip=" .. formatNumber(geom.clip) end
            if geom.iconOption then parts[#parts + 1] = "iconOpt=" .. formatNumber(geom.iconOption) end
            if geom.expectedNameWidth then parts[#parts + 1] = "expectedW=" .. formatNumber(geom.expectedNameWidth) end
            local parentW = parentBarWidthForFrame(frame)
            if parentW then parts[#parts + 1] = "rhbW=" .. formatNumber(parentW) end
            local hidden = tlwHiddenForFrame(frame)
            if hidden ~= nil then parts[#parts + 1] = "tlwHidden=" .. tostring(hidden) end
            LUIE.ChatOutput:AddSystemMessage(string.format("    %s SV: %s", category, table.concat(parts, " ")))
        end
    end
end

--- Prints the measurements the compact name clip / shrink-to-fit uses for one frame.
--- "/luiufnamefit list" prints every visible custom frame key.
--- @param frameKey string|nil UnitFrames.CustomFrames key or "list", defaults to "companion"
function UnitFrames.DumpNameFitDiagnostics(frameKey)
    if frameKey == nil or frameKey == "" then
        frameKey = "companion"
    end
    if frameKey == "list" then
        LUIE.ChatOutput:AddSystemMessage("[LUIE] namefit list: visible custom frames")
        for registryKey, listedFrame in pairs(UnitFrames.CustomFrames) do
            if type(listedFrame) == "table" and listedFrame.control and listedFrame.name and not listedFrame.control:IsControlHidden() then
                LUIE.ChatOutput:AddSystemMessage(string.format("  %s (category=%s unitTag=%s) name='%s'",
                                                               tostring(registryKey), tostring(listedFrame.frameCategory), tostring(listedFrame.unitTag),
                                                               tostring(listedFrame.name:GetText())))
            end
        end
        return
    end
    local output = LUIE.ChatOutput
    local frame = UnitFrames.CustomFrames[frameKey]
    if frame == nil or frame.name == nil then
        output:AddSystemMessage(string.format("[LUIE] namefit: no frame/name for '%s'", frameKey))
        return
    end
    local uiGlobalScale = GetUIGlobalScale()
    output:AddSystemMessage(string.format("[LUIE] namefit %s: category=%s uiScale=%s controlHidden=%s",
                                          frameKey, tostring(frame.frameCategory), formatNumber(uiGlobalScale),
                                          tostring(frame.control and frame.control:IsControlHidden())))

    local function describeLabel(labelName, label)
        if label == nil then
            output:AddSystemMessage(string.format("  %s: nil", labelName))
            return
        end
        local text = label:GetText() or ""
        output:AddSystemMessage(string.format("  %s: hidden=%s text='%s' stringWidthRaw=%s stringWidthUI=%s textWidth=%s width=%s fontHeight=%s",
                                              labelName, tostring(label:IsHidden()), text,
                                              formatNumber(label:GetStringWidth(text)),
                                              formatNumber(LUIE.GetLabelStringWidthUI(label, text)),
                                              formatNumber(label:GetTextWidth()),
                                              formatNumber(label:GetWidth()),
                                              formatNumber(label:GetFontHeight())))
    end

    local healthEntry = frame[COMBAT_MECHANIC_FLAGS_HEALTH]
    describeLabel("health", healthEntry and healthEntry.label)
    describeLabel("dead", frame.dead)
    describeLabel("name", frame.name)

    local name = frame.name
    output:AddSystemMessage(string.format("  name markupWidthUI=%s leftInset=%s fit{text='%s' maxW=%s size=%s min=%s shrunk=%s}",
                                          formatNumber(LUIE.GetLabelMarkupTextWidthUI(name, name:GetText())),
                                          formatNumber(frame.compactNameLeftInset),
                                          tostring(name.nameFitText),
                                          formatNumber(name.nameFitMaxWidth),
                                          formatNumber(name.nameFitFontSize),
                                          formatNumber(name.nameFitMinFontSize),
                                          tostring(name.nameFitWasShrunk)))

    local appearanceCategory = frame.frameCategory
    if appearanceCategory == "smallGroup" then
        appearanceCategory = "group"
    elseif appearanceCategory == "avaTarget" then
        appearanceCategory = "ava"
    end
    local appearance, canShrink = UnitFrames.GetNameFontInfo(appearanceCategory)
    output:AddSystemMessage(string.format("  appearance %s: face=%s fontOther=%s nameMinFont=%s canShrink=%s",
                                          appearanceCategory, tostring(appearance.fontFace), formatNumber(appearance.fontOther),
                                          formatNumber(appearance.nameMinFont), tostring(canShrink)))
end

-- -----------------------------------------------------------------------------
-- Slash command registration
-- -----------------------------------------------------------------------------

local lastReticleTargetLogSignature = nil

--- Same dead-NPC rule as UnitFrames.ShouldQuickHideDeadReticleover.
--- @param reactionType integer|nil
--- @return boolean
local function GetReticleoverQuickHideDead(reactionType)
    return UnitFrames.ShouldQuickHideDeadReticleover(reactionType)
end

--- One chat line when the custom target show/hide decision changes. /luireticlelog toggles this.
function UnitFrames.LogReticleTargetShowHide()
    if not UnitFrames.debugReticleTargetLog then
        return
    end
    local unitExists = DoesUnitExist("reticleover")
    local reactionType = unitExists and GetUnitReaction("reticleover") or nil
    local isPlayer = unitExists and IsUnitPlayer("reticleover")
    local isDead = unitExists and IsUnitDead("reticleover")
    local showAvaPlayerTarget = UnitFrames.ShouldShowAvaPlayerTargetForReticleover(reactionType)
    local quickHideDead = GetReticleoverQuickHideDead(reactionType)
    local targetFrame = UnitFrames.CustomFrames["reticleover"]
    local avaPlayerTargetFrame = UnitFrames.CustomFrames["AvaPlayerTarget"]
    local targetControlHidden = true
    if targetFrame and targetFrame.control then
        targetControlHidden = targetFrame.control:IsControlHidden()
    end
    local avaControlHidden = true
    if avaPlayerTargetFrame and avaPlayerTargetFrame.control then
        avaControlHidden = avaPlayerTargetFrame.control:IsControlHidden()
    end
    local unitName = unitExists and GetUnitName("reticleover") or ""
    local signature = string.format("%s|%s|%s|%s|%s|%s|%s|%s|%s",
                                    tostring(unitExists), tostring(reactionType), tostring(isPlayer), tostring(isDead),
                                    tostring(showAvaPlayerTarget), tostring(quickHideDead), tostring(targetControlHidden), tostring(avaControlHidden), unitName)
    if signature == lastReticleTargetLogSignature then
        return
    end
    lastReticleTargetLogSignature = signature
    LUIE:Log("Debug", string.format("[LUIE reticle] name=%s exists=%s reaction=%s player=%s dead=%s showAva=%s quickHide=%s targetHidden=%s avaHidden=%s",
                                    unitName, tostring(unitExists), tostring(reactionType), tostring(isPlayer), tostring(isDead),
                                    tostring(showAvaPlayerTarget), tostring(quickHideDead), tostring(targetControlHidden), tostring(avaControlHidden)))
end

local function ToggleReticleTargetLog()
    UnitFrames.debugReticleTargetLog = not UnitFrames.debugReticleTargetLog
    lastReticleTargetLogSignature = nil
    LUIE:Log("Debug", string.format("[LUIE] reticle target log %s", UnitFrames.debugReticleTargetLog and "on" or "off"))
end

local DEBUG_COMMANDS =
{
    ["/luiufsm"]        = DebugGroup,
    ["/luiufraid"]      = DebugRaid,
    ["/luiufplayer"]    = DebugPlayer,
    ["/luiuftar"]       = DebugTarget,
    ["/luiufava"]       = DebugAva,
    ["/luiufpet"]       = DebugPets,
    ["/luiufboss"]      = DebugBosses,
    ["/luiufcomp"]      = DebugCompanion,
    ["/luiufall"]       = DebugAll,
    ["/luiufdumpfonts"] = UnitFrames.DumpFontDiagnostics,
    ["/luiufnamefit"]   = UnitFrames.DumpNameFitDiagnostics,
    ["/luireticlelog"]  = ToggleReticleTargetLog,
}

--- Registered from UnitFrames.Initialize when the module is enabled (not at file load).
function UnitFrames.RegisterDebugSlashCommands()
    SLASH_COMMANDS["/luieufdebug"] = function (arg)
        local frameArg, presetArg = arg:match("^(%S+)%s+(%S+)$")
        if frameArg then
            DebugAttributeVisuals(frameArg, presetArg)
        else
            DebugAttributeVisuals(arg, nil)
        end
    end

    for command, handler in pairs(DEBUG_COMMANDS) do
        SLASH_COMMANDS[command] = handler
    end

    SLASH_COMMANDS["/luiufbosshp"] = function (text)
        DebugBossThresholdHp(text)
    end
end
