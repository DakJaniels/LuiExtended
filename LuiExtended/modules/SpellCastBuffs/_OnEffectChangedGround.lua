-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

-- SpellCastBuffs namespace
--- @class (partial) LUIE.SpellCastBuffs
local SpellCastBuffs = LUIE.SpellCastBuffs

local LuiData = LuiData
--- @type Data
local Data = LuiData.Data
--- @type Effects
local Effects = Data.Effects

-- Runs on the EVENT_EFFECT_CHANGED listener.
--- @param eventId integer
--- @param changeType EffectResult
--- @param effectSlot integer
--- @param effectName string
--- @param unitTag string
--- @param beginTime number
--- @param endTime number
--- @param stackCount integer
--- @param iconName string
--- @param deprecatedBuffType string
--- @param effectType BuffEffectType
--- @param abilityType AbilityType
--- @param statusEffectType StatusEffectType
--- @param unitName string
--- @param unitId integer
--- @param abilityId integer
--- @param sourceType CombatUnitType
function SpellCastBuffs.OnEffectChangedGround(eventId, changeType, effectSlot, effectName, unitTag, beginTime, endTime, stackCount, iconName, deprecatedBuffType, effectType, abilityType, statusEffectType, unitName, unitId, abilityId, sourceType)
    if SpellCastBuffs.SV.HideGroundEffects then
        return
    end

    -- Mines with multiple auras have to be linked into one id for the purpose of tracking stacks
    local linkedAbilityId = Effects.LinkedGroundMine[abilityId]
    if linkedAbilityId then
        abilityId = linkedAbilityId
    end

    local groundDisplay = Effects.EffectGroundDisplay[abilityId]
    if not groundDisplay then
        return
    end

    -- Initialize required contexts if missing
    for context, _ in pairs(SpellCastBuffs.containerRouting) do
        if not SpellCastBuffs.EffectsList[context] then
            SpellCastBuffs.EffectsList[context] = {}
        end
    end

    -- Bail out if this ability is blacklisted
    if SpellCastBuffs.SV.BlacklistTable[abilityId] or SpellCastBuffs.SV.BlacklistTable[effectName] then
        return
    end

    -- Create fake ground aura
    local groundType = {}
    groundType[1] =
    {
        info = groundDisplay.buff,
        context = "player1",
        promB = "promb_player",
        promD = "promd_player",
        type = BUFF_EFFECT_TYPE_BUFF,
    }
    groundType[2] =
    {
        info = groundDisplay.debuff,
        context = "player2",
        promB = "promb_target",
        promD = "promd_target",
        type = BUFF_EFFECT_TYPE_DEBUFF,
    }
    groundType[3] =
    {
        info = groundDisplay.ground,
        context = "ground",
        promB = "promb_ground",
        promD = "promd_ground",
        type = BUFF_EFFECT_TYPE_DEBUFF,
    }

    if changeType == EFFECT_RESULT_FADED then
        if groundDisplay.noRemove then
            return
        end -- Ignore some abilities
        local currentTimeMs = GetFrameTimeMilliseconds()
        if not SpellCastBuffs.protectAbilityRemoval[abilityId] or SpellCastBuffs.protectAbilityRemoval[abilityId] < currentTimeMs then
            for i = 1, 3 do
                if groundType[i].info == true then
                    -- Set container context
                    local context
                    if SpellCastBuffs.WantsProminentDebuff(abilityId, effectName) then
                        context = groundType[i].promD
                    elseif SpellCastBuffs.IsProminentBuff(abilityId, effectName) then
                        context = groundType[i].promB
                    else
                        context = groundType[i].context
                    end
                    if Effects.IsGroundMineAura[abilityId] or Effects.IsGroundMineStack[abilityId] then
                        -- Check to make sure aura exists in case of reloadUI
                        if SpellCastBuffs.EffectsList[context][abilityId] then
                            SpellCastBuffs.EffectsList[context][abilityId].stack = SpellCastBuffs.EffectsList[context][abilityId].stack - groundDisplay.stackRemove
                            if SpellCastBuffs.EffectsList[context][abilityId].stack == 0 then
                                SpellCastBuffs.EffectsList[context][abilityId] = nil
                            end
                        end
                    else
                        SpellCastBuffs.EffectsList[context][abilityId] = nil
                    end
                end
            end
        end
    elseif changeType == EFFECT_RESULT_GAINED then
        local currentTimeMs = GetFrameTimeMilliseconds()
        SpellCastBuffs.protectAbilityRemoval[abilityId] = currentTimeMs + 150

        local duration = endTime - beginTime
        local groundLabel = Effects.EffectOverride[abilityId] and Effects.EffectOverride[abilityId].groundLabel or false
        local toggle = Effects.EffectOverride[abilityId] and Effects.EffectOverride[abilityId].toggle or false
        iconName = groundDisplay.icon or iconName
        effectName = groundDisplay.name or effectName

        for i = 1, 3 do
            if groundType[i].info == true then
                -- Set container context
                local context
                if SpellCastBuffs.WantsProminentDebuff(abilityId, effectName) then
                    context = groundType[i].promD
                elseif SpellCastBuffs.IsProminentBuff(abilityId, effectName) then
                    context = groundType[i].promB
                else
                    context = groundType[i].context
                end
                if Effects.IsGroundMineAura[abilityId] then
                    stackCount = groundDisplay.stackReset
                    if Effects.HideGroundMineStacks[abilityId] then
                        stackCount = 0
                    end
                elseif Effects.IsGroundMineStack[abilityId] then
                    if SpellCastBuffs.EffectsList[context][abilityId] then
                        stackCount = SpellCastBuffs.EffectsList[context][abilityId].stack + groundDisplay.stackRemove
                    else
                        stackCount = 1
                    end
                    if stackCount > groundDisplay.stackReset then
                        stackCount = groundDisplay.stackReset
                    end
                end

                local skipGroundDuplicate = false
                -- Native reticleover debuff/buff already uses the same target container as context "ground".
                if unitTag == "reticleover" and SpellCastBuffs.UnitHasBuffAbilityId("reticleover", abilityId) then
                    local routedContainer = SpellCastBuffs.containerRouting[context]
                    local nativeContext = (groundType[i].type == BUFF_EFFECT_TYPE_DEBUFF) and "reticleover2" or "reticleover1"
                    if routedContainer and SpellCastBuffs.containerRouting[nativeContext] == routedContainer then
                        skipGroundDuplicate = true
                    end
                end

                if not skipGroundDuplicate then
                    local groundRow =
                    {
                        target = SpellCastBuffs.DetermineTarget(context),
                        type = groundType[i].type,
                        id = abilityId,
                        name = effectName,
                        icon = iconName,
                        dur = 1000 * duration,
                        starts = 1000 * beginTime,
                        ends = (duration > 0) and (1000 * endTime) or nil,
                        forced = nil,
                        restart = true,
                        iconNum = 0,
                        unbreakable = 0,
                        stack = stackCount,
                        buffSlot = effectSlot,
                        groundLabel = groundLabel,
                        toggle = toggle,
                    }
                    local existingGround = SpellCastBuffs.EffectsList[context][abilityId]
                    if existingGround then
                        SpellCastBuffs.ApplyEffectRowRefresh(existingGround, groundRow)
                    else
                        SpellCastBuffs.EffectsList[context][abilityId] = groundRow
                        if groundRow.dur and groundRow.dur > 0 then
                            SpellCastBuffs.NoteEffectExpiry(groundRow.ends)
                        end
                        SpellCastBuffs.MarkLightDirty()
                    end
                end
            end
        end
    end
    SpellCastBuffs.MarkDisplayDirty()
end
