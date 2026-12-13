-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

local Data = LuiData.Data
local Effects = Data.Effects

local ChatOutput = LUIE.ChatOutput

-- -----------------------------------------------------------------------------
-- ESO API Locals.
-- -----------------------------------------------------------------------------

local GetString = GetString
local zo_strformat = zo_strformat

--- @type table<integer, string>
LUIE.buffTypes =
{
    [LUIE_BUFF_TYPE_BUFF] = GetString(LUIE_STRING_BUFF_TYPE_BUFF),
    [LUIE_BUFF_TYPE_DEBUFF] = GetString(LUIE_STRING_BUFF_TYPE_DEBUFF),
    [LUIE_BUFF_TYPE_UB_BUFF] = GetString(LUIE_STRING_BUFF_TYPE_UB_BUFF),
    [LUIE_BUFF_TYPE_UB_DEBUFF] = GetString(LUIE_STRING_BUFF_TYPE_UB_DEBUFF),
    [LUIE_BUFF_TYPE_GROUND_BUFF_TRACKER] = GetString(LUIE_STRING_BUFF_TYPE_GROUND_BUFF_TRACKER),
    [LUIE_BUFF_TYPE_GROUND_DEBUFF_TRACKER] = GetString(LUIE_STRING_BUFF_TYPE_GROUND_DEBUFF_TRACKER),
    [LUIE_BUFF_TYPE_GROUND_AOE_BUFF] = GetString(LUIE_STRING_BUFF_TYPE_GROUND_AOE_BUFF),
    [LUIE_BUFF_TYPE_GROUND_AOE_DEBUFF] = GetString(LUIE_STRING_BUFF_TYPE_GROUND_AOE_DEBUFF),
    [LUIE_BUFF_TYPE_ENVIRONMENT_BUFF] = GetString(LUIE_STRING_BUFF_TYPE_ENVIRONMENT_BUFF),
    [LUIE_BUFF_TYPE_ENVIRONMENT_DEBUFF] = GetString(LUIE_STRING_BUFF_TYPE_ENVIRONMENT_DEBUFF),
    [LUIE_BUFF_TYPE_NONE] = GetString(LUIE_STRING_BUFF_TYPE_NONE),
}

--- Label for a LUIE_BUFF_TYPE_* value. A combined offset with no row uses the None label.
--- @param buffType integer|nil
--- @return string
function LUIE.GetBuffTypeLabel(buffType)
    local buffTypeLabel = LUIE.buffTypes[buffType]
    if not buffTypeLabel then
        return LUIE.buffTypes[LUIE_BUFF_TYPE_NONE]
    end
    return buffTypeLabel
end

local function ResolveAbilityTexture(stockTexture, customTexture)
    if LUIE.SV.CustomIcons and customTexture then
        return customTexture
    end
    return stockTexture
end

function LUIE.API_Hooks()
    -- Friend / ignore chat feedback only when CA or SlashCommands is enabled.
    if LUIE.SV.ChatAnnouncements_Enable or LUIE.SV.SlashCommands_Enable then
        local zos_RequestFriend = RequestFriend
        -- Hook for request friend so menu option also displays invite message
        -- Menu is true if this request is sent from the Player to Player interaction menu
        --- @param charOrDisplayName string
        --- @param message string?
        --- @param menu boolean?
        RequestFriend = function (charOrDisplayName, message, menu)
            zos_RequestFriend(charOrDisplayName, message)
            if not menu then
                message = zo_strformat(GetString(LUIE_STRING_SLASHCMDS_FRIEND_INVITE_MSG), charOrDisplayName)
                ChatOutput:Print(message, true)
                if LUIE.ChatAnnouncements.SV and LUIE.ChatAnnouncements.SV.Social and LUIE.ChatAnnouncements.SV.Social.FriendIgnoreAlert then
                    ZO_Alert(UI_ALERT_CATEGORY_ERROR, SOUNDS.NONE, message)
                end
            end
        end

        local zos_AddIgnore = AddIgnore
        -- Hook for request ignore to handle error message if account name is already ignored
        --- @param charOrDisplayName string
        AddIgnore = function (charOrDisplayName)
            zos_AddIgnore(charOrDisplayName)

            if IsIgnored(charOrDisplayName) then -- Only lists account names, unfortunately
                ChatOutput:Print(GetString(LUIE_STRING_SLASHCMDS_IGNORE_FAILED_ALREADYIGNORE), true)
                if LUIE.ChatAnnouncements.SV and LUIE.ChatAnnouncements.SV.Social and LUIE.ChatAnnouncements.SV.Social.FriendIgnoreAlert then
                    ZO_Alert(UI_ALERT_CATEGORY_ERROR, SOUNDS.NONE, (GetString(LUIE_STRING_SLASHCMDS_IGNORE_FAILED_ALREADYIGNORE)))
                end
                PlaySound(SOUNDS.GENERAL_ALERT_ERROR)
                return
            end
        end
    end

    LUIE.ApplyProtectedHooks()

    local zos_GetSkillAbilityInfo = GetSkillAbilityInfo
    --- Hook for Icon/Name changes.
    --- @param skillType SkillType
    --- @param skillIndex luaindex
    --- @param abilityIndex luaindex
    --- @return string name
    --- @return textureName texture
    --- @return luaindex earnedRank
    --- @return boolean passive
    --- @return boolean ultimate
    --- @return boolean purchased
    --- @return luaindex|nil progressionIndex
    --- @return integer rank
    GetSkillAbilityInfo = function (skillType, skillIndex, abilityIndex)
        local abilityName, abilityTexture, earnedRank, passive, ultimate, purchased, progressionIndex, rankIndex = zos_GetSkillAbilityInfo(skillType, skillIndex, abilityIndex)
        local abilityId = GetSkillAbilityId(skillType, skillIndex, abilityIndex, true)
        local effectOverride = Effects.EffectOverride[abilityId]
        if effectOverride then
            abilityTexture = ResolveAbilityTexture(abilityTexture, effectOverride.icon)
            if effectOverride.name then
                abilityName = effectOverride.name
            end
        end
        return abilityName, abilityTexture, earnedRank, passive, ultimate, purchased, progressionIndex, rankIndex
    end

    local zos_GetSkillAbilityNextUpgradeInfo = GetSkillAbilityNextUpgradeInfo
    --- Hook for Icon/Name changes.
    --- @param skillType SkillType
    --- @param skillIndex luaindex
    --- @param abilityIndex luaindex
    --- @return string name
    --- @return textureName texture
    --- @return luaindex|nil earnedRank
    GetSkillAbilityNextUpgradeInfo = function (skillType, skillIndex, abilityIndex)
        local abilityName, abilityTexture, earnedRank = zos_GetSkillAbilityNextUpgradeInfo(skillType, skillIndex, abilityIndex)
        local abilityId = GetSkillAbilityId(skillType, skillIndex, abilityIndex, true)
        local effectOverride = Effects.EffectOverride[abilityId]
        if effectOverride then
            abilityTexture = ResolveAbilityTexture(abilityTexture, effectOverride.icon)
            if effectOverride.name then
                abilityName = effectOverride.name
            end
        end
        return abilityName, abilityTexture, earnedRank
    end

    local zos_GetUnitBuffInfo = GetUnitBuffInfo
    --- Hook for Icon/Name changes.
    --- @param unitTag string
    --- @param buffIndex luaindex
    --- @return string buffName
    --- @return number timeStarted
    --- @return number timeEnding
    --- @return integer buffSlot
    --- @return integer stackCount
    --- @return textureName iconFilename
    --- @return string deprecatedBuffType
    --- @return BuffEffectType effectType
    --- @return AbilityType abilityType
    --- @return StatusEffectType statusEffectType
    --- @return integer abilityId
    --- @return boolean canClickOff
    --- @return boolean castByPlayer
    GetUnitBuffInfo = function (unitTag, buffIndex)
        local buffName, startTime, endTime, buffSlot, stackCount, iconFile, buffType, effectType, abilityType, statusEffectType, abilityId, canClickOff, castByPlayer = zos_GetUnitBuffInfo(unitTag, buffIndex)
        local effectOverride = Effects.EffectOverride[abilityId]
        if effectOverride then
            if effectOverride.name then
                buffName = effectOverride.name
            end
            iconFile = ResolveAbilityTexture(iconFile, effectOverride.icon)
        end
        return buffName, startTime, endTime, buffSlot, stackCount, iconFile, buffType, effectType, abilityType, statusEffectType, abilityId, canClickOff, castByPlayer
    end

    local zos_GetKillingAttackerInfo = GetKillingAttackerInfo               -- Add a source to attacks that don't normally show one (mostly for environmental effects).
    local zos_GetKillingAttackInfo = GetKillingAttackInfo                   -- Change Source Name, Pet Name, or toggle damage that is sourced from the Player on/off.
    local zos_DoesKillingAttackHaveAttacker = DoesKillingAttackHaveAttacker -- Change Icon or Name (additional support for Zone based changes, and source attacker/pet changes).

    --- Override function for DoesKillingAttackHaveAttacker.
    --- @param index luaindex
    --- @return boolean hasAttacker
    DoesKillingAttackHaveAttacker = function (index)
        local hasAttacker = zos_DoesKillingAttackHaveAttacker(index)
        local attackName, attackDamage, attackIcon, wasKillingBlow, castTimeAgoMS, durationMS, numAttackHits, abilityId = zos_GetKillingAttackInfo(index)
        local effectSourceOverride = Effects.EffectSourceOverride[abilityId]
        if effectSourceOverride and effectSourceOverride.addSource then
            hasAttacker = true
        end
        return hasAttacker
    end

    --- Override function for GetKillingAttackerInfo.
    --- @param index luaindex
    --- @return string attackerRawName
    --- @return integer attackerChampionPoints
    --- @return integer attackerLevel
    --- @return integer attackerAvARank
    --- @return boolean isPlayer
    --- @return boolean isBoss
    --- @return Alliance alliance
    --- @return string minionName
    --- @return string attackerCrossplayDisplayName
    --- @return string attackerPlatformDisplayName
    GetKillingAttackerInfo = function (index)
        local attackerRawName, attackerChampionPoints, attackerLevel, attackerAvARank, isPlayer, isBoss, alliance, minionName, attackerCrossplayDisplayName, attackerPlatformDisplayName = zos_GetKillingAttackerInfo(index)
        local attackName, attackDamage, attackIcon, wasKillingBlow, castTimeAgoMS, durationMS, numAttackHits, abilityId = zos_GetKillingAttackInfo(index)
        local effectSourceOverride = Effects.EffectSourceOverride[abilityId]
        if effectSourceOverride then
            if effectSourceOverride.source then
                attackerRawName = effectSourceOverride.source
            end
            if effectSourceOverride.pet then
                minionName = effectSourceOverride.pet
            end
            if effectSourceOverride.removePlayer then
                isPlayer = false
            end
            local zoneDataOverride = Effects.ZoneDataOverride[abilityId]
            if zoneDataOverride then
                local zoneId = GetZoneId(GetCurrentMapZoneIndex())
                local zoneName = GetPlayerLocationName()
                local zoneIdOverride = zoneDataOverride[zoneId]
                if zoneIdOverride and zoneIdOverride.source then
                    attackerRawName = zoneIdOverride.source
                end
                local zoneNameOverride = zoneDataOverride[zoneName]
                if zoneNameOverride and zoneNameOverride.source then
                    attackerRawName = zoneNameOverride.source
                end
            end
        end
        return attackerRawName, attackerChampionPoints, attackerLevel, attackerAvARank, isPlayer, isBoss, alliance, minionName, attackerCrossplayDisplayName, attackerPlatformDisplayName
    end

    --- Override function for GetKillingAttackInfo.
    --- @param index luaindex
    --- @return string|nil attackName
    --- @return integer|nil attackDamage
    --- @return textureName|nil attackIcon
    --- @return boolean|nil wasKillingBlow
    --- @return integer|nil castTimeAgoMS
    --- @return integer|nil durationMS
    --- @return integer|nil numAttackHits
    --- @return integer|nil abilityId
    --- @return textureName|nil abilityFxIcon
    GetKillingAttackInfo = function (index)
        local attackerRawName, attackerChampionPoints, attackerLevel, attackerAvARank, isPlayer, isBoss, alliance, minionName, attackerCrossplayDisplayName, attackerPlatformDisplayName = zos_GetKillingAttackerInfo(index)
        local attackName, attackDamage, attackIcon, wasKillingBlow, castTimeAgoMS, durationMS, numAttackHits, abilityId, abilityFxIcon = zos_GetKillingAttackInfo(index)

        local effectOverride = Effects.EffectOverride[abilityId]
        if effectOverride then
            if effectOverride.name then
                attackName = effectOverride.name
            end
            attackIcon = ResolveAbilityTexture(attackIcon, effectOverride.icon)
        end

        local zoneDataOverride = Effects.ZoneDataOverride[abilityId]
        if zoneDataOverride then
            local zoneId = GetZoneId(GetCurrentMapZoneIndex())
            local zoneName = GetPlayerLocationName()

            local zoneIdOverride = zoneDataOverride[zoneId]
            if zoneIdOverride then
                attackIcon = ResolveAbilityTexture(attackIcon, zoneIdOverride.icon)
                if zoneIdOverride.name then
                    attackName = zoneIdOverride.name
                end
                if zoneIdOverride.hide then
                    return nil, nil, nil, nil, nil, nil, nil, nil, nil
                end
            end

            local zoneNameOverride = zoneDataOverride[zoneName]
            if zoneNameOverride then
                attackIcon = ResolveAbilityTexture(attackIcon, zoneNameOverride.icon)
                if zoneNameOverride.name then
                    attackName = zoneNameOverride.name
                end
                if zoneNameOverride.hide then
                    return nil, nil, nil, nil, nil, nil, nil, nil, nil
                end
            end
        end

        local mapDataOverride = Effects.MapDataOverride[abilityId]
        if mapDataOverride then
            local mapName = GetMapName()
            local mapNameOverride = mapDataOverride[mapName]
            if mapNameOverride then
                attackIcon = ResolveAbilityTexture(attackIcon, mapNameOverride.icon)
                if mapNameOverride.name then
                    attackName = mapNameOverride.name
                end
                if mapNameOverride.hide then
                    return nil, nil, nil, nil, nil, nil, nil, nil, nil
                end
            end
        end

        local effectOverrideByName = Effects.EffectOverrideByName[abilityId]
        if effectOverrideByName then
            local unitName = zo_strformat("<<C:1>>", attackerRawName)
            local petName = zo_strformat("<<C:1>>", minionName)

            local unitNameOverride = effectOverrideByName[unitName]
            if unitNameOverride then
                if unitNameOverride.hide then
                    return nil, nil, nil, nil, nil, nil, nil, nil, nil
                end
                if unitNameOverride.name then
                    attackName = unitNameOverride.name
                end
                attackIcon = ResolveAbilityTexture(attackIcon, unitNameOverride.icon)
            end

            local petNameOverride = effectOverrideByName[petName]
            if petNameOverride then
                if petNameOverride.hide then
                    return nil, nil, nil, nil, nil, nil, nil, nil, nil
                end
                if petNameOverride.name then
                    attackName = petNameOverride.name
                end
                attackIcon = ResolveAbilityTexture(attackIcon, petNameOverride.icon)
            end
        end

        if attackName == GetString(LUIE_STRING_SKILL_FALL_DAMAGE) then
            local fallDamageOverride = Effects.EffectOverride[10950]
            if fallDamageOverride then
                attackIcon = ResolveAbilityTexture(attackIcon, fallDamageOverride.icon)
            end
        end

        return attackName, attackDamage, attackIcon, wasKillingBlow, castTimeAgoMS, durationMS, numAttackHits, abilityId, abilityFxIcon
    end

    LUIE.GetAbilityIcon = GetAbilityIcon -- Used only for PTS testing
    local zos_GetAbilityIcon = GetAbilityIcon
    --- Hook support for Custom Ability Icons (Helps normalize with other addons)
    --- @param abilityId integer
    --- @return textureName icon
    GetAbilityIcon = function (abilityId)
        local abilityIcon = zos_GetAbilityIcon(abilityId)
        local effectOverride = Effects.EffectOverride[abilityId]
        if effectOverride then
            abilityIcon = ResolveAbilityTexture(abilityIcon, effectOverride.icon)
        end
        return abilityIcon
    end

    LUIE.GetAbilityName = GetAbilityName -- Used only for PTS testing
    local zos_GetAbilityName = GetAbilityName
    --- Hook support for Custom Ability Names (Helps normalize with other addons)
    --- @param abilityId integer
    --- @param casterUnitTag? string
    --- @return string abilityName
    GetAbilityName = function (abilityId, casterUnitTag)
        local overrideCasterUnitTag = casterUnitTag or "player"
        local abilityName = zos_GetAbilityName(abilityId, overrideCasterUnitTag)
        local effectOverride = Effects.EffectOverride[abilityId]
        if effectOverride and effectOverride.name then
            abilityName = effectOverride.name
        end
        return abilityName
    end

    LUIE.GetArtificialEffectInfo = GetArtificialEffectInfo -- Used only for PTS testing
    local zos_GetArtificialEffectInfo = GetArtificialEffectInfo
    --- Hook support for ArtificialEffectId's
    --- @param artificialEffectId integer
    --- @return string displayName
    --- @return textureName icon
    --- @return BuffEffectType effectType
    --- @return integer sortOrder
    --- @return number timeStartedS
    --- @return number timeEndingS
    GetArtificialEffectInfo = function (artificialEffectId)
        local displayName, iconFile, effectType, sortOrder, timeStarted, timeEnding = zos_GetArtificialEffectInfo(artificialEffectId)
        local artificialEffectOverride = Effects.ArtificialEffectOverride[artificialEffectId]
        if artificialEffectOverride and artificialEffectOverride.name then
            displayName = artificialEffectOverride.name
        end
        return displayName, iconFile, effectType, sortOrder, timeStarted, timeEnding
    end

    local zos_GetArtificialEffectTooltipText = GetArtificialEffectTooltipText
    LUIE.zos_GetArtificialEffectTooltipText = zos_GetArtificialEffectTooltipText
    --- Hook support to pull custom tooltips for ArtificialEffectId's
    --- @param artificialEffectId integer
    --- @return string tooltipText
    GetArtificialEffectTooltipText = function (artificialEffectId)
        local artificialEffectOverride = Effects.ArtificialEffectOverride[artificialEffectId]
        if artificialEffectOverride and artificialEffectOverride.tooltip and LUIE.FormatArtificialEffectTooltip then
            return LUIE.FormatArtificialEffectTooltip(artificialEffectId)
        end
        return zos_GetArtificialEffectTooltipText(artificialEffectId)
    end
end
