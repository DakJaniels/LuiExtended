-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE
--- @class (partial) LUIE.SpellCastBuffs
local SpellCastBuffs = LUIE.SpellCastBuffs

local Abilities = LuiData.Data.Abilities
local Tooltips = LuiData.Data.Tooltips

local zo_strformat = zo_strformat

local g_currentDuelTarget = nil -- Saved Duel Target for generating Battle Spirit icon when enabled

local BATTLE_SPIRIT_ICON = "/esoui/art/icons/artificialeffect_battle-spirit.dds"
local BATTLE_SPIRIT_FAKE_ABILITY_ID = 999014

--- Player Battle Spirit when API artificial ids 1/3 are missing (not Cyro Vengeance - no Battle Spirit there).
--- @return boolean
function SpellCastBuffs.ShouldCreatePlayerBattleSpiritFallback()
    -- SV is assigned in SpellCastBuffs.Initialize. Character stats calls this even when that module is disabled.
    local spellCastBuffsSavedVars = SpellCastBuffs.SV
    if spellCastBuffsSavedVars and spellCastBuffsSavedVars.IgnoreBattleSpiritPlayer then
        return false
    end
    if not LUIE.ShouldShowPlayerBattleSpirit() then
        return false
    end
    if IsInImperialCity() then
        return false
    end
    if IsInCyrodiil() then
        return true
    end
    if IsActiveWorldBattleground() then
        return true
    end
    if LUIE.ResolvePVPZone() then
        return true
    end
    return false
end

--- @param storeArtificialEffectId integer
--- @param tooltip string
function SpellCastBuffs.CreatePlayerBattleSpiritListEntry(storeArtificialEffectId, tooltip)
    local context = "player1"
    SpellCastBuffs.EffectsList[context][BATTLE_SPIRIT_FAKE_ABILITY_ID] =
    {
        uid = storeArtificialEffectId,
        artificialEffectId = storeArtificialEffectId,
        target = SpellCastBuffs.DetermineTarget(context),
        type = BUFF_EFFECT_TYPE_BUFF,
        id = BATTLE_SPIRIT_FAKE_ABILITY_ID,
        name = Abilities.Skill_Battle_Spirit,
        icon = BATTLE_SPIRIT_ICON,
        tooltip = tooltip,
        dur = 0,
        starts = 1,
        ends = nil,
        forced = "long",
        restart = true,
        iconNum = 0,
        artificial = false,
    }
end

-- EVENT_DUEL_STARTED handler for creating Battle Spirit Icon on Target
--- @param eventId integer|nil
function SpellCastBuffs.DuelStart(eventId)
    -- P51 GetDuelInfo: duelState, partnerCharacterName, partnerCrossplayDisplayName, timeRemainingMS, partnerPlatformDisplayName
    local duelState, partnerCharacterName = GetDuelInfo()
    if duelState == 3 and not SpellCastBuffs.SV.HideTargetBuffs and not SpellCastBuffs.SV.IgnoreBattleSpiritTarget then
        g_currentDuelTarget = zo_strformat("<<C:1>>", partnerCharacterName)
        SpellCastBuffs.ReloadEffects("reticleover")
    end
end

-- EVENT_DUEL_FINISHED handler for removing Battle Spirit Icon on Target
--- @param eventId integer
--- @param duelResult DuelResult
--- @param wasLocalPlayersResult boolean
--- @param opponentCharacterName string
--- @param opponentCrossplayDisplayName string
--- @param opponentAlliance Alliance
--- @param opponentGender Gender
--- @param opponentClassId integer
--- @param opponentRaceId integer
--- @param opponentPlatformDisplayName string|nil
function SpellCastBuffs.DuelEnd(eventId, duelResult, wasLocalPlayersResult, opponentCharacterName, opponentCrossplayDisplayName, opponentAlliance, opponentGender, opponentClassId, opponentRaceId, opponentPlatformDisplayName)
    g_currentDuelTarget = nil
    SpellCastBuffs.ReloadEffects("reticleover")
end

-- Called by SpellCastBuffs.ReloadEffects(unitTag) from the EVENT_RETICLE_TARGET_CHANGED handler
function SpellCastBuffs.LoadBattleSpiritTarget()
    -- Return if we don't have Battle Spirit enabled for Target
    if SpellCastBuffs.SV.IgnoreBattleSpiritTarget then
        return
    end
    if IsInCyrodiil() and not LUIE.ShouldShowPlayerBattleSpirit() then
        return
    end

    -- Create Battle Spirit Buff if we are in a PVP zone or this is our current Duel Target
    if (LUIE.ResolvePVPZone() and IsUnitPlayer("reticleover") and (GetUnitReaction("reticleover") == UNIT_REACTION_PLAYER_ALLY)) or GetUnitName("reticleover") == g_currentDuelTarget then
        local abilityId = 999014
        local tooltip
        -- Imperial City version of battle spirit doesn't extend the range of our abilities, unlike the variant used for Cyrodiil, Duels, and BGs.
        if IsInImperialCity() then
            tooltip = Tooltips.Innate_Battle_Spirit_Imperial_City
        else
            tooltip = Tooltips.Innate_Battle_Spirit
        end
        SpellCastBuffs.EffectsList["reticleover1"][abilityId] =
        {
            type = 1,
            id = abilityId,
            name = Abilities.Skill_Battle_Spirit,
            icon = "/esoui/art/icons/artificialeffect_battle-spirit.dds",
            tooltip = tooltip,
            dur = 0,
            starts = 1,
            ends = nil,
            forced = "short",
            restart = true,
            iconNum = 0,
        }
    end
end
