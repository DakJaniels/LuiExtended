-- -----------------------------------------------------------------------------
--  LuiExtended - ActionBar implementation (namespace: Namespace.lua)
--  Distributed under The MIT License (MIT) (see LICENSE file)
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

--- @class (partial) LUIE.ActionBar
local ActionBar = LUIE.ActionBar
local CastBar = ActionBar.CastBar
local Backbar = ActionBar.Backbar
local LuiData = LuiData
local Data = LuiData.Data
local Effects = Data.Effects
local Abilities = Data.Abilities
local Castbar = Data.CastBarTable
local ChatOutput = LUIE.ChatOutput
local GetSlotTrueBoundId = LUIE.GetSlotTrueBoundId

local GameManagers =
{
    animationManager = GetAnimationManager(),
    chatSystem = ZO_GetChatSystem(),
    eventManager = GetEventManager(),
    windowManager = GetWindowManager(),
}

local moduleName = ActionBar.ModuleName

local BAR_INDEX_START = ActionBar.BAR_INDEX_START
local BAR_INDEX_END = ActionBar.BAR_INDEX_END
local BACKBAR_INDEX_END = ActionBar.BACKBAR_INDEX_END
local BACKBAR_INDEX_OFFSET = ActionBar.BACKBAR_INDEX_OFFSET
local OAKENSOUL_RING_ITEM_ID = ActionBar.OAKENSOUL_RING_ITEM_ID
local DROP_CALLOUT_VALIDITY_BY_ACTION_TYPE = ActionBar.DROP_CALLOUT_VALIDITY_BY_ACTION_TYPE
local CooldownMethod = ActionBar.CooldownMethod

local uiQuickSlot = ActionBar.uiQuickSlot
local uiUltimate = ActionBar.uiUltimate
local uiCompanionUltimate = ActionBar.uiCompanionUltimate
local GAMEPAD_CONSTANTS = ActionBar.GAMEPAD_CONSTANTS
local KEYBOARD_CONSTANTS = ActionBar.KEYBOARD_CONSTANTS
local isStackCounter = ActionBar.isStackCounter
local isStackBaseAbility = ActionBar.isStackBaseAbility
local LuaFunctions =
{
    ipairs = ipairs,
    pairs = pairs,
    string_format = string.format,
    type = type,
}
local GameFunctions =
{
    DoesUnitExist = DoesUnitExist,
    GetGameTimeMilliseconds = GetGameTimeMilliseconds,
    GetNumBuffs = GetNumBuffs,
    GetString = GetString,
    IsInGamepadPreferredMode = IsInGamepadPreferredMode,
    PlaySound = PlaySound,
    ZO_ActionBar_GetButton = ZO_ActionBar_GetButton,
    zo_floor = zo_floor,
    GetAbilityDuration = GetAbilityDuration,
    zo_strformat = zo_strformat,
}
local GameConstants =
{
    ACTION_BAR_ULTIMATE_SLOT_INDEX = ACTION_BAR_ULTIMATE_SLOT_INDEX,
    BOTTOMRIGHT = BOTTOMRIGHT,
    CENTER = CENTER,
    COMBAT_MECHANIC_FLAGS_ULTIMATE = COMBAT_MECHANIC_FLAGS_ULTIMATE,
    COMBAT_UNIT_TYPE_PLAYER = COMBAT_UNIT_TYPE_PLAYER,
    CT_LABEL = CT_LABEL,
    DT_HIGH = DT_HIGH,
    EFFECT_RESULT_FADED = EFFECT_RESULT_FADED,
    EFFECT_RESULT_GAINED = EFFECT_RESULT_GAINED,
    EVENT_COMBAT_EVENT = EVENT_COMBAT_EVENT,
    EVENT_POWER_UPDATE = EVENT_POWER_UPDATE,
    HOTBAR_CATEGORY_BACKUP = HOTBAR_CATEGORY_BACKUP,
    HOTBAR_CATEGORY_COMPANION = HOTBAR_CATEGORY_COMPANION,
    SETTING_TYPE_UI = SETTING_TYPE_UI,
    TEXT_ALIGN_CENTER = TEXT_ALIGN_CENTER,
    TEXT_WRAP_MODE_ELLIPSIS = TEXT_WRAP_MODE_ELLIPSIS,
    TOPLEFT = TOPLEFT,
}

--- Grim Focus track buffs: API duration 0; stacks on bar from buff (not legacy counter combat id).
local function IsGrimFocusTrack(abilityId)
    return Effects.IsGrimFocus[abilityId]
end
local PROC_SOUND_THRESHOLDS = ActionBar.PROC_SOUND_THRESHOLDS
local ACTION_BUTTON_BORDERS = ActionBar.ACTION_BUTTON_BORDERS
local BOUNCE_DURATION_MS = ActionBar.BOUNCE_DURATION_MS

--- Resolved on first use (file load must not call IsItEnabled / GetAddOnInfo).
local isFancyActionBarEnabled = nil
local function IsFancyActionBarEnabled()
    if isFancyActionBarEnabled == nil then
        isFancyActionBarEnabled = LUIE.IsItEnabled("FancyActionBar\43") or LUIE.IsItEnabled("FancyActionBar")
    end
    return isFancyActionBarEnabled
end

local g_ultimateCost = 0    -- Cost of ultimate Ability in Slot
local g_ultimateCurrent = 0 -- Current ultimate value
local g_ultimateSlot = ActionBar.ULTIMATE_SLOT_INDEX
local function GetPlayerUltimatePowerType()
    return IsPlayerInWerewolfForm() and COMBAT_MECHANIC_FLAGS_WEREWOLF or GameConstants.COMBAT_MECHANIC_FLAGS_ULTIMATE
end
local g_uiProcAnimation = {} -- Animation for bar slots
--- @type table<number, any>
local g_uiCustomToggle = {}  -- Toggle slots for bar Slots (value: control or true placeholder)
--- Returns the custom toggle control for slotNum, or nil if missing or still a placeholder.
function ActionBar.GetCustomToggleControl(slotNum)
    local toggleEntry = g_uiCustomToggle[slotNum]
    return (toggleEntry and toggleEntry ~= true) and toggleEntry or nil
end

local GetCustomToggleControl = ActionBar.GetCustomToggleControl

local g_hotbarCategory = GetActiveHotbarCategory()

function ActionBar.GetHotbarCategory()
    return g_hotbarCategory
end

function ActionBar.SetHotbarCategory(category)
    g_hotbarCategory = category
end

local g_actionBarActiveWeaponPair = GetHeldWeaponPair()

function ActionBar.GetHeldWeaponPair()
    return g_actionBarActiveWeaponPair
end

--- @param activeHotbarCategory HotBarCategory
--- @return HotBarCategory
local function GetInactiveHotbarCategory(activeHotbarCategory)
    if activeHotbarCategory == HOTBAR_CATEGORY_PRIMARY then
        return GameConstants.HOTBAR_CATEGORY_BACKUP
    end
    if activeHotbarCategory == GameConstants.HOTBAR_CATEGORY_BACKUP then
        return HOTBAR_CATEGORY_PRIMARY
    end
    if g_actionBarActiveWeaponPair == ACTIVE_WEAPON_PAIR_BACKUP then
        return HOTBAR_CATEGORY_PRIMARY
    end
    return GameConstants.HOTBAR_CATEGORY_BACKUP
end

--- @param remain integer
--- @return string
local function FormatDurationSeconds(remain)
    return LuaFunctions.string_format((ActionBar.SV.BarMillis and ((remain < ActionBar.SV.BarMillisThreshold * 1000) or ActionBar.SV.BarMillisAboveTen)) and "%.1f" or "%.1d", remain * 0.001)
end

--- Forward declarations (OnAbilityUsed is defined above these helpers).
local forEachToggledBarSlot
local SetToggledStackLabels
local HideToggledSlots
local ShowToggledSlots
local DecrementBarHighlightCombatStack
local ClearBarHighlightCombatStacks
local g_triggeredSlotsFront = {}           -- Triggered bar highlight slots
local g_triggeredSlotsBack = {}            -- Triggered bar highlight slots
--- @type table<number, number>
local g_triggeredSlotsRemain = {}          -- Table of remaining durations on proc abilities
local g_toggledSlotsBack = {}              -- Toggled bar highlight slots
local g_toggledSlotsFront = {}             -- Toggled bar highlight slots
--- @type table<number, number>
local g_toggledSlotsRemain = {}            -- Table of remaining durations on active abilities
--- @type table<number, number>
local g_toggledSlotsStack = {}             -- Table of stacks for active abilities
--- @type table<number, boolean>
local g_toggledSlotsPlayer = {}            -- Table of abilities that target the player (bar highlight doesn't fade on reticleover change)
local g_potionUsed = false                 -- Toggled on when a potion is used to prevent OnSlotsFullUpdate from updating timers.
--- @type {[integer]:boolean}
local g_barOverrideCI = {}                 -- Table for storing abilityId's from Effects.BarHighlightOverride that should show as an aura
--- @type {[integer]:boolean}
local g_barFakeAura = {}                   -- Table for storing abilityId's that only display a fakeaura
--- @type {[integer]:number}
local g_barDurationOverride = {}           -- Table for storing abilitiyId's that ignore ending event
--- @type {[integer]:boolean}
local g_barNoRemove = {}                   -- Table of abilities we don't remove from bar highlight
--- @type {[integer]:boolean}
local g_barCombatTrack = {}                -- Track ids registered via BarHighlightOverride.combatTrack
--- @type {[integer]:number}
local g_barCombatStackMax = {}             -- Max stacks (Effects.BarHighlightStack) for combatTrack highlights
--- @type {[integer]:integer}
local g_barConsumeStackOnCast = {}         -- Bound id -> track id (Effects.BarHighlightStackConsume)
--- @type {[integer]:integer}
local g_barConsumeStackOnDamage = {}       -- Damage ability id -> charge track id (Effects.BarHighlightStackConsumeOnDamage)
--- @type {[integer]:boolean}
local g_barStackResetOnGainDuration = {}   -- Charge track ids that restart at max stacks on EFFECT_GAINED_DURATION
--- @type {[integer]:integer}
local g_barStackSpendAllOnCast = {}        -- Slotted id -> track id (Effects.BarHighlightStackSpendAllOnCast)
--- @type {[integer]: "keep"|"clear"}
local g_barCombatStackZeroEffect = {}      -- Effects.BarHighlightStackZeroEffect for track buff ids
--- @type {[integer]: integer}
local g_barCombatEventRemap = {}           -- Slotted ability id -> combatTrack newId (from BarHighlightOverride)
--- @type {[integer]: boolean}
local g_barCombatTrackRemainOnSlotted = {} -- Track id: bar timer only from slotted-id combat / effect (not tick newId combat)
--- @type {[integer]: boolean}
local g_barCombatStackNoExpire = {}        -- Track ids: keep bar highlight while stacks remain (BarHighlightOverride.combatTrackNoExpire)
--- @type {[integer]: boolean}
local g_barTauntSlotted = {}               -- Slotted bound ids (Effects.BarHighlightTauntSlotted)
local g_barTauntDebuffId                   -- Shared innate Taunt debuff on reticleover (38254)
--- Dur-0 stack highlights: internal remain so OnUpdate / BarSlotUpdate do not expire immediately
local BAR_COMBAT_STACK_PLACEHOLDER_REMAIN_MS = 3600000
--- @type string[]
local g_barCombatEventNames = {}           -- EVENT_COMBAT_EVENT handler names (unregistered before rebuild)
--- @type {[integer]:number}
local g_protectAbilityRemoval = {}         -- AbilityId's set to a timestamp here to prevent removal of bar highlight when refreshing ground auras from causing the highlight to fade.
--- @type {[integer]:number}
local g_mineStacks = {}                    -- Individual AbilityId ground mine stack information
--- @type {[integer]:boolean}
local g_mineNoTurnOff = {}                 -- When this variable is true for an abilityId - don't remove the bar highlight for a mine (We we have reticleover target and the mine effect applies on the enemy)
local g_reticleHidden = false              -- Track if reticle is hidden to skip unnecessary processing
local g_barFont                            -- Font for Ability Highlight Label
local g_potionFont                         -- Font for Potion Timer Label
local g_ultimateFont                       -- Font for Ultimate Percentage Label
local g_companionUltimateFont              -- Font for companion ultimate percent label
local g_ProcSound                          -- Proc Sound
local g_boundArmamentsPlayed = {}          -- Specific variable to lockout Bound Armaments/Grim Focus from playing a proc sound at 5 stacks to only once per 5 seconds.
--- @type {[integer]:boolean}
local g_disableProcSound = {}              -- When we play a proc sound from a bar ability changing (like power lash) we put a 3 sec ICD on it so it doesn't spam when mousing on/off a target, etc
local g_actionBarDisplayAlpha              -- Last alpha applied to ZO_ActionBar1 (re-apply if UI resets it)
local g_activeWeaponSwapInProgress = false -- Toggled on when weapon swapping, TODO: maybe not needed
--- Always resolve at runtime; file-load snapshot of ZO_ActionBar1 can be wrong before UI exists.
local function GetActionBarControl()
    return ZO_ActionBar1
end
--- Resolved in ActionBar.Initialize (not at file load).
local ACTION_BAR = nil

local g_companionUltimateLabelsCreated = false

--- Matches ZOS `ShouldShowCompanionUltimateButton` (same condition as `Ingame/ActionBar/ActionBar.lua`): companion may not exist until summoned/active.
--- @return boolean
local function ShouldShowCompanionUltimateButton()
    return GameFunctions.DoesUnitExist("companion") and HasActiveCompanion()
end

-- -----------------------------------------------------------------------------

--- @return LUIE_ACTIONBAR_GAMEPAD_CONSTANTS | LUIE_ACTIONBAR_KEYBOARD_CONSTANTS
local function GetPlatformConstants()
    return GameFunctions.IsInGamepadPreferredMode() and GAMEPAD_CONSTANTS or KEYBOARD_CONSTANTS
end

--- ZOS `SetCompanionAnchors` KeybindBG + quickslot chain, plus FAB-style companion slot pin when the companion button exists (see ZOS `Ingame/ActionBar/ActionBar.lua`).
--- @param style LUIE_ACTIONBAR_GAMEPAD_CONSTANTS | LUIE_ACTIONBAR_KEYBOARD_CONSTANTS
--- @param weaponSwapControl table
local function ApplyCompanionAnchors(style, weaponSwapControl)
    local companionBtn = GameFunctions.ZO_ActionBar_GetButton(GameConstants.ACTION_BAR_ULTIMATE_SLOT_INDEX + 1, GameConstants.HOTBAR_CATEGORY_COMPANION)
    local quickslotBtn = GameFunctions.ZO_ActionBar_GetButton(nil, HOTBAR_CATEGORY_QUICKSLOT_WHEEL)
    local keybindBG = ACTION_BAR:GetNamedChild("KeybindBG")
    if not quickslotBtn or not weaponSwapControl then
        return
    end
    local IS_ANCHORED_LEFT = true
    local scale = ACTION_BAR:GetScale()

    if ShouldShowCompanionUltimateButton() then
        if companionBtn then
            companionBtn:SetEnabled(true)
            companionBtn.slot:ClearAnchors()
            companionBtn.slot:SetAnchor(RIGHT, weaponSwapControl, LEFT, -style.quickslotOffsetXFromFirstSlot * scale)
            quickslotBtn:ApplyAnchor(companionBtn.slot, style.quickslotOffsetXFromCompanionUltimate, IS_ANCHORED_LEFT)
        else
            quickslotBtn:ApplyAnchor(weaponSwapControl, style.quickslotOffsetXFromFirstSlot, IS_ANCHORED_LEFT)
        end
        if keybindBG and not GameFunctions.IsInGamepadPreferredMode() then
            keybindBG:SetDimensions(style.keybindBGWidth, style.keybindBGHeight)
            keybindBG:SetAnchor(BOTTOM, nil, nil, style.keybindBGAnchorOffsetX, 0)
        end
    else
        if companionBtn then
            companionBtn:SetEnabled(false)
        end
        quickslotBtn:ApplyAnchor(weaponSwapControl, style.quickslotOffsetXFromFirstSlot, IS_ANCHORED_LEFT)
        if keybindBG and not GameFunctions.IsInGamepadPreferredMode() then
            keybindBG:SetDimensions(style.keybindBGWidthWithoutCompanion, style.keybindBGHeight)
            keybindBG:SetAnchor(BOTTOM, nil, nil, style.keybindBGAnchorOffsetXWithoutCompanion, 0)
        end
    end
end

local function RefreshCompanionQuickslotAnchors()
    if IsFancyActionBarEnabled() then
        return
    end
    local styleConstants = GetPlatformConstants()
    local weaponSwapControl = ACTION_BAR:GetNamedChild("WeaponSwap")
    if weaponSwapControl then
        ApplyCompanionAnchors(styleConstants, weaponSwapControl)
    end
end

ActionBar.RefreshCompanionQuickslotAnchors = RefreshCompanionQuickslotAnchors

--- Re-applies ZOS keyboard ultimate anchor after LUIE backbar layout (see `Ingame/ActionBar/ActionBar.lua` `ApplyStyle`).
function ActionBar.SyncMainRowUltimateAnchor()
    if IsFancyActionBarEnabled() or GameFunctions.IsInGamepadPreferredMode() then
        return
    end
    local style = KEYBOARD_CONSTANTS
    local lastNormalSlotIndex = ACTION_BAR_FIRST_NORMAL_SLOT_INDEX + ACTION_BAR_SLOTS_PER_PAGE - 1
    local lastNormalButton = GameFunctions.ZO_ActionBar_GetButton(lastNormalSlotIndex)
    local ultimateButton = GameFunctions.ZO_ActionBar_GetButton(GameConstants.ACTION_BAR_ULTIMATE_SLOT_INDEX + 1)
    if lastNormalButton and ultimateButton and lastNormalButton.slot then
        ultimateButton:ApplyAnchor(lastNormalButton.slot, style.ultimateSlotOffsetX)
    end
end

--- Refreshes backbar layout, companion anchors, and overlay fonts when input mode changes.
local function OnGamepadPreferredModeChanged()
    Backbar.BackbarSetupTemplate()
    RefreshCompanionQuickslotAnchors()
    ActionBar.ApplyFont()
    ActionBar.ResetUltimateLabel()
    ActionBar.ResetPotionTimerLabel()
end

-- -----------------------------------------------------------------------------

-- Game slot-effect fallback. Assigned after the remain tables exist. Callers close over these.
local UpdateGameFallbackTimers
local UpdateGameFallbackSlot
local ClearAllGameFallbackSlots
local HideGameFallbackSlot
local DropGameFallbackIfAbilityChanged
local InstallNativeActionButtonTimerHooks
local OnGameFallbackEffectUpdated
--- @type table<integer, boolean>
local g_gameFallbackVisible = {}
--- @type table<integer, integer>
local g_gameFallbackAbilityId = {}
--- Captured once, same as ActionButton:SetTimer endTimeMS and FancyActionBar+ parentEndTime.
--- Counting this down avoids re-reading GetActionSlotEffectTimeRemaining, which does not tick every update.
--- @type table<integer, integer>
local g_gameFallbackEndTimeMs = {}
--- @type table<integer, integer>
local g_gameFallbackStackCount = {}
--- @type table<integer, integer>
local g_gameFallbackSnapshotAbilityId = {}
--- Set when the hotbar swap flip starts; g_hotbarCategory is already the new bar but the icons have not flipped yet.
local g_gameFallbackSwapPending = false

local slotsUpdated = {}

---
--- @param animation AnimationTimeline
--- @param button ActionButton
--- @param isBackBarSlot boolean
local function OnSwapAnimationHalfDone(animation, button, isBackBarSlot)
    for i = BAR_INDEX_START, BAR_INDEX_END do
        if not slotsUpdated[i] then
            local targetButton = Backbar.GetButton(i + BACKBAR_INDEX_OFFSET)
            ActionBar.BarSlotUpdate(i, false, false)
            ActionBar.BarSlotUpdate(i + BACKBAR_INDEX_OFFSET, false, false)
            -- Don't try to setup back bar ultimate
            if i < 8 then
                Backbar.SetupBackBarIcons(targetButton, true)
            end
            if i == 8 then
                ActionBar.UpdateUltimateLabel()
            end
            slotsUpdated[i] = true
        end
    end
    if g_gameFallbackSwapPending then
        g_gameFallbackSwapPending = false
        UpdateGameFallbackTimers(GameFunctions.GetGameTimeMilliseconds(), true)
    end
end

---
--- @param animation AnimationTimeline
--- @param button ActionButton
local function OnSwapAnimationDone(animation, button)
    if g_gameFallbackSwapPending then
        g_gameFallbackSwapPending = false
        UpdateGameFallbackTimers(GameFunctions.GetGameTimeMilliseconds(), true)
    end
    button.noUpdates = false
    if button:GetSlot() == GameConstants.ACTION_BAR_ULTIMATE_SLOT_INDEX + 1 then
        g_activeWeaponSwapInProgress = false
    end
    slotsUpdated = {}
end

--- @param button ActionButton
local function SetupBounceAnimation(button)
    local mainTimeline = GameManagers.animationManager:CreateTimelineFromVirtual("ActionSlotBounceAnimation", button.flipCard)
    local iconTimeline = GameManagers.animationManager:CreateTimelineFromVirtual("ActionSlotBounceAnimation", button.icon)

    button.bounceAnimation = mainTimeline
    button.iconBounceAnimation = iconTimeline

    button.glowAnimation = ZO_AlphaAnimation:New(button.glow)
    button.glowAnimation:SetMinMaxAlpha(0, 1)

    button.needsAnimationParameterUpdate = true
end

---
--- @param button ActionButton
local function SetupSwapAnimation(button)
    button:SetupSwapAnimation(OnSwapAnimationHalfDone, OnSwapAnimationDone)
end

--- Bounce/swap animations for LUIE backbar ActionButtons.
function ActionBar.SetupBackbarButtonAnimations(button)
    SetupSwapAnimation(button)
    SetupBounceAnimation(button)
end

--- Backfill missing RGBA components on cast bar gradient saved colors (CombatInfo migration, LAM legacy).
--- @param savedGradientColor AB_Color|table|nil
--- @param defaultGradientColor AB_Color
--- @return AB_Color
local function BackfillCastBarGradientSavedColor(savedGradientColor, defaultGradientColor)
    if LuaFunctions.type(savedGradientColor) ~= "table" then
        return
        {
            defaultGradientColor[1],
            defaultGradientColor[2],
            defaultGradientColor[3],
            defaultGradientColor[4],
        }
    end
    if savedGradientColor[1] == nil and savedGradientColor.r ~= nil then
        local savedAlpha = savedGradientColor.a
        if savedAlpha == nil then
            savedAlpha = savedGradientColor.alpha
        end
        if savedAlpha == nil then
            savedAlpha = defaultGradientColor[4]
        end
        return { savedGradientColor.r, savedGradientColor.g, savedGradientColor.b, savedAlpha }
    end
    local function gradientComponentOrDefault(gradientComponentIndex)
        local savedComponentValue = savedGradientColor[gradientComponentIndex]
        if savedComponentValue == nil then
            return defaultGradientColor[gradientComponentIndex]
        end
        return savedComponentValue
    end
    return
    {
        gradientComponentOrDefault(1),
        gradientComponentOrDefault(2),
        gradientComponentOrDefault(3),
        gradientComponentOrDefault(4),
    }
end

-- Module initialization
--- Load saved vars, run migrations, create UI (quickslot/ultimate/backbar/castbar), register events.
--- @param enabled boolean
function ActionBar.Initialize(enabled)
    -- -----------------------------------------------------------------------------
    -- Load settings
    local isCharacterSpecific = LUIE.IsCharacterSpecificSavedVarsEnabled()
    if isCharacterSpecific then
        ActionBar.SV = LUIE.CreateCharacterSavedVars(LUIE.ModuleSavedVarNames.ActionBar, ActionBar.Defaults)
    else
        ActionBar.SV = ZO_SavedVars:NewAccountWide(LUIE.ModuleSavedVarNames.ActionBar, LUIE.SVVer, nil, ActionBar.Defaults, LUIE.SavedVarsProfile)
    end

    -- -----------------------------------------------------------------------------
    -- Migrate from CombatInfo module (one-time migration)
    if not LUIE.IsMigrationDone("actionbar_from_combatinfo") then
        local profile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
        local displayName = GetDisplayName()
        local luiDisplayRoot = _G[LUIE.SVName][profile] and _G[LUIE.SVName][profile][displayName]
        local rawSavedVars
        if isCharacterSpecific then
            rawSavedVars = luiDisplayRoot and luiDisplayRoot[LUIE.GetCharacterSavedVarsKey()]
        else
            rawSavedVars = luiDisplayRoot and luiDisplayRoot["$AccountWide"]
        end

        local combatInfoSavedVars
        if rawSavedVars and rawSavedVars.CombatInfo then
            combatInfoSavedVars = rawSavedVars.CombatInfo
        else
            combatInfoSavedVars = isCharacterSpecific and LUIE.GetRawModuleCharacterLeaf(LUIE.ModuleSavedVarNames.CombatInfo)
                or LUIE.GetRawModuleAccountWideLeaf(LUIE.ModuleSavedVarNames.CombatInfo)
        end

        if combatInfoSavedVars then
            -- List of fields that moved from CombatInfo to ActionBar
            local migrateFields =
            {
                "blacklist", "durationOverrides", "GlobalShowGCD", "GlobalPotion", "GlobalFlash",
                "GlobalDesat", "GlobalLabelColor", "GlobalMethod", "UltimateLabelEnabled",
                "UltimatePctEnabled", "UltimateHideFull", "UltimateGeneration", "UltimateLabelPosition",
                "UltimateFontFace", "UltimateFontStyle", "UltimateFontSize", "ShowTriggered",
                "ProcEnableSound", "ProcSoundName", "ShowToggled",
                "ShowToggledUltimate", "BarShowLabel", "BarLabelPosition", "BarFontFace",
                "BarFontStyle", "BarFontSize", "BarMillis", "BarMillisAboveTen", "BarMillisThreshold",
                "BarShowBack", "BarDarkUnused", "BarDesaturateUnused", "BarHideUnused",
                "PotionTimerShow", "PotionTimerLabelPosition", "PotionTimerFontFace",
                "PotionTimerFontStyle", "PotionTimerFontSize", "PotionTimerColor", "PotionTimerMillis",
                "CastBarEnable", "CastBarSizeW", "CastBarSizeH", "CastBarIconSize", "CastBarTexture",
                "CastBarLabel", "CastBarTimer", "CastBarFontFace", "CastBarFontStyle", "CastBarFontSize",
                "CastBarGradientC1", "CastBarGradientC2", "CastBarHeavy",
                "CastBarTimerFormat"
            }

            for _, field in LuaFunctions.ipairs(migrateFields) do
                if combatInfoSavedVars[field] ~= nil then
                    ActionBar.SV[field] = combatInfoSavedVars[field]
                    combatInfoSavedVars[field] = nil
                end
            end
        end

        LUIE.MarkMigrationDone("actionbar_from_combatinfo")
    end

    -- -----------------------------------------------------------------------------
    -- Backfill companion ultimate SV keys (FAB-aligned); must run before font style migration
    if not LUIE.IsMigrationDone("actionbar_companion_ultimate_v1") then
        local moduleDefaults = ActionBar.Defaults
        local companionKeys =
        {
            "CompanionUltimateLabelEnabled", "CompanionUltimatePctEnabled", "CompanionUltimateHideFull",
            "CompanionUltimateLabelPosition", "CompanionUltimateFontFace", "CompanionUltimateFontStyle",
            "CompanionUltimateFontSize", "CompanionUltimateColorDefault", "CompanionUltimateColor100",
            "CompanionUltimateColor80", "CompanionUltimateColor50",
        }
        for _, key in LuaFunctions.ipairs(companionKeys) do
            if ActionBar.SV[key] == nil then
                local defaultValue = moduleDefaults[key]
                if LuaFunctions.type(defaultValue) == "table" then
                    ActionBar.SV[key] = { defaultValue[1], defaultValue[2], defaultValue[3], defaultValue[4] }
                else
                    ActionBar.SV[key] = defaultValue
                end
            end
        end
        LUIE.MarkMigrationDone("actionbar_companion_ultimate_v1")
    end

    -- -----------------------------------------------------------------------------
    -- Migrate font styles if needed
    -- Migrate font styles (string/display/nil -> valid 0-7); run once per account
    if not LUIE.IsMigrationDone("actionbar_fontstyles_v2") then
        ActionBar.SV.UltimateFontStyle = LUIE.MigrateFontStyle(ActionBar.SV.UltimateFontStyle)
        ActionBar.SV.BarFontStyle = LUIE.MigrateFontStyle(ActionBar.SV.BarFontStyle)
        ActionBar.SV.PotionTimerFontStyle = LUIE.MigrateFontStyle(ActionBar.SV.PotionTimerFontStyle)
        ActionBar.SV.CastBarFontStyle = LUIE.MigrateFontStyle(ActionBar.SV.CastBarFontStyle)
        ActionBar.SV.CompanionUltimateFontStyle = LUIE.MigrateFontStyle(ActionBar.SV.CompanionUltimateFontStyle)
        LUIE.MarkMigrationDone("actionbar_fontstyles_v2")
    end

    -- -----------------------------------------------------------------------------
    -- Migrate GlobalMethod if it's set to invalid value 3 (removed "Vertical" option)
    if not LUIE.IsMigrationDone("actionbar_globalmethod") then
        if ActionBar.SV.GlobalMethod == 3 then
            ActionBar.SV.GlobalMethod = 2 -- "Vertical Reveal"
        end
        LUIE.MarkMigrationDone("actionbar_globalmethod")
    end

    -- Cast bar gradients: CombatInfo / old saves may omit alpha (index 4)
    ActionBar.SV.CastBarGradientC1 = BackfillCastBarGradientSavedColor(
        ActionBar.SV.CastBarGradientC1, ActionBar.Defaults.CastBarGradientC1)
    ActionBar.SV.CastBarGradientC2 = BackfillCastBarGradientSavedColor(
        ActionBar.SV.CastBarGradientC2, ActionBar.Defaults.CastBarGradientC2)
    ActionBar.SV.CastBarIconFrameColor = BackfillCastBarGradientSavedColor(
        ActionBar.SV.CastBarIconFrameColor, ActionBar.Defaults.CastBarIconFrameColor)

    -- -----------------------------------------------------------------------------
    -- Disable module if setting not toggled on
    if not enabled then
        return
    end
    ActionBar.Enabled = true
    ACTION_BAR = GetActionBarControl()
    ActionBar.AttachPlatformWeaponSwap(ACTION_BAR)

    if ActionBar.SV.oocAlpha == nil then
        ActionBar.SV.oocAlpha = ActionBar.Defaults.oocAlpha
    end
    if ActionBar.SV.incAlpha == nil then
        ActionBar.SV.incAlpha = ActionBar.Defaults.incAlpha
    end

    -- -----------------------------------------------------------------------------
    ActionBar.ApplyFont()
    ActionBar.ApplyProcSound()

    -- -----------------------------------------------------------------------------
    -- Create Quickslot (Potion) Timer Label
    -- ZO_ActionBar_GetButton always returns the quickslot button when the category is HOTBAR_CATEGORY_QUICKSLOT_WHEEL, so there is no reason to pass in a slot
    local UNUSED = nil
    local quickslotButton = GameFunctions.ZO_ActionBar_GetButton(UNUSED, HOTBAR_CATEGORY_QUICKSLOT_WHEEL)
    local quickslotButtonButton = quickslotButton and quickslotButton.button

    local quickslotLabel = quickslotButtonButton:CreateControl("$(parent)Label", GameConstants.CT_LABEL)
    quickslotLabel:SetAnchor(GameConstants.CENTER, quickslotButtonButton, GameConstants.CENTER, 0, 0)
    quickslotLabel:SetFont(g_potionFont or LUIE.Font.GetDefaultFont())
    quickslotLabel:SetHorizontalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    quickslotLabel:SetVerticalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    quickslotLabel:SetWrapMode(GameConstants.TEXT_WRAP_MODE_ELLIPSIS)
    quickslotLabel:SetDrawLayer(DL_OVERLAY)
    quickslotLabel:SetDrawTier(GameConstants.DT_HIGH)
    quickslotLabel:SetHidden(true)
    uiQuickSlot.label = quickslotLabel

    if ActionBar.SV.PotionTimerColor then
        quickslotLabel:SetColor(unpack(uiQuickSlot.colour))
    else
        quickslotLabel:SetColor(1, 1, 1, 1)
    end
    ActionBar.ResetPotionTimerLabel() -- Set the label position

    -- Create Ultimate Overlay Labels
    local ActionButton8 = GameFunctions.ZO_ActionBar_GetButton(GameConstants.ACTION_BAR_ULTIMATE_SLOT_INDEX + 1)
    local ActionButton8_button = ActionButton8 and ActionButton8.button
    -- Ultimate value label (numeric display above slot)
    local ultimateValueLabel = ActionButton8_button:CreateControl("$(parent)LabelVal", GameConstants.CT_LABEL)
    ultimateValueLabel:SetAnchor(BOTTOM, ActionButton8_button, TOP, 0, -3)
    ultimateValueLabel:SetFont("$(BOLD_FONT)|16|soft-shadow-thick")
    ultimateValueLabel:SetHorizontalAlignment(TEXT_ALIGN_LEFT)
    ultimateValueLabel:SetVerticalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    ultimateValueLabel:SetWrapMode(GameConstants.TEXT_WRAP_MODE_ELLIPSIS)
    ultimateValueLabel:SetHidden(true)
    uiUltimate.LabelVal = ultimateValueLabel

    -- Ultimate percentage label (overlay on slot)
    local ultimatePctLabel = ActionButton8_button:CreateControl("$(parent)LabelPct", GameConstants.CT_LABEL)
    ultimatePctLabel:SetFont(g_ultimateFont or LUIE.Font.GetDefaultFont())
    ultimatePctLabel:SetHorizontalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    ultimatePctLabel:SetVerticalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    ultimatePctLabel:SetWrapMode(GameConstants.TEXT_WRAP_MODE_ELLIPSIS)
    ultimatePctLabel:SetAnchor(GameConstants.TOPLEFT, ActionButton8_button)
    ultimatePctLabel:SetAnchor(GameConstants.BOTTOMRIGHT, ActionButton8_button, nil, 0, -ActionBar.SV.UltimateLabelPosition)
    ultimatePctLabel:SetColor(unpack(uiUltimate.colour))
    ultimatePctLabel:SetHidden(true)
    uiUltimate.LabelPct = ultimatePctLabel

    -- Ultimate ready burst texture
    local ultimateTexture = ActionButton8_button:CreateControl("$(parent)Texture", CT_TEXTURE)
    ultimateTexture:SetAnchor(GameConstants.CENTER, ActionButton8_button, GameConstants.CENTER, 0, 0)
    ultimateTexture:SetDimensions(160, 160)
    ultimateTexture:SetTexture("/esoui/art/crafting/white_burst.dds")
    ultimateTexture:SetDrawLayer(DL_BACKGROUND)
    ultimateTexture:SetBlendMode(TEX_BLEND_MODE_ADD)
    ultimateTexture:SetHidden(true)
    uiUltimate.Texture = ultimateTexture

    -- -----------------------------------------------------------------------------
    Backbar.CreateUI()
    Backbar.RegisterPlatformStyle()
    ActionBar.RegisterEvents()
    InstallNativeActionButtonTimerHooks()

    -- -----------------------------------------------------------------------------
    if ActionBar.SV.GlobalShowGCD then
        ActionBar.HookGCD()
    end

    -- -----------------------------------------------------------------------------
    CastBar.Initialize()
    LUIE.RefreshMoverOverlayFonts()

    ActionBar.ApplyDisplayAlpha()
end

-- -----------------------------------------------------------------------------
--- Called when active weapon pair changes; updates hotbar category and backbar.
--- @param activeWeaponPair ActiveWeaponPair
--- @param locked boolean
function ActionBar.OnActiveWeaponPairChanged(activeWeaponPair, locked)
    g_actionBarActiveWeaponPair = activeWeaponPair
    ActionBar.SetHotbarCategory(GetActiveHotbarCategory())
    g_activeWeaponSwapInProgress = true
    Backbar.UpdateButtonActionIds()
end

-- -----------------------------------------------------------------------------
--- Resolve physical slot, hotbar, and cooldown for ActionButton (LUIE backbar uses offset slot ids).
--- @param button ActionButton
--- @return integer physicalSlot
--- @return HotBarCategory hotbarCategory
--- @return integer remain
--- @return integer duration
--- @return boolean global
--- @return integer? globalSlotType
local function GetActionButtonCooldownInfo(button)
    local luiSlotNum = button:GetSlot()
    local physicalSlot = luiSlotNum
    local hotbarCategory
    local isLuiBackbarSlot = luiSlotNum >= BAR_INDEX_START + BACKBAR_INDEX_OFFSET

    if button.slot.slotNum == 1 then
        hotbarCategory = HOTBAR_CATEGORY_QUICKSLOT_WHEEL
    elseif isLuiBackbarSlot then
        physicalSlot = luiSlotNum - BACKBAR_INDEX_OFFSET
        hotbarCategory = button:GetHotbarCategory()
    else
        hotbarCategory = g_hotbarCategory
    end

    local remain, duration, global, globalSlotType = GetSlotCooldownInfo(physicalSlot, hotbarCategory)

    -- Active-bar GCD replaces an empty or global backbar cooldown. A real backbar cooldown keeps its own timer.
    if ActionBar.SV.GlobalShowGCD and isLuiBackbarSlot and (duration == 0 or global) then
        local remainActive, durationActive, globalActive, globalSlotTypeActive = GetSlotCooldownInfo(physicalSlot, g_hotbarCategory)
        if durationActive > 0 and globalActive then
            remain, duration, global, globalSlotType = remainActive, durationActive, globalActive, globalSlotTypeActive
        end
    end

    return physicalSlot, hotbarCategory, remain, duration, global, globalSlotType
end

-- -----------------------------------------------------------------------------
--- Routes activation highlight to Backbar (offset slot ids) or vanilla ActionButton.
--- @param button ActionButton?
function ActionBar.UpdateActivationHighlightForButton(button)
    if not button then
        return
    end
    local luiSlot = button:GetSlot()
    if luiSlot >= BAR_INDEX_START + BACKBAR_INDEX_OFFSET then
        Backbar.UpdateActivationHighlight(luiSlot)
    else
        button:UpdateActivationHighlight()
    end
end

-- -----------------------------------------------------------------------------
-- Named handler matches vanilla "CooldownUpdate" on both platforms. Keyboard radial runs from StartCooldown.
local vanillaActionButtonApplyStyle = ActionButton.ApplyStyle
local COOLDOWN_UPDATE_HANDLER_NAME = "CooldownUpdate"

--- Action slot control. LUIE stores the button here so the named OnUpdate handler can refresh that button's cooldown.
--- @class LUIE_ActionButtonSlotControl : Control
--- @field luiActionButton ActionButton|nil

--- @param slotControl LUIE_ActionButtonSlotControl
local function OnActionButtonCooldownUpdate(slotControl)
    local actionButton = slotControl.luiActionButton
    if actionButton then
        actionButton:RefreshCooldown()
    end
end

--- Install or clear the named per-frame handler while a cooldown is showing.
--- @param actionButton ActionButton
local function SyncCooldownUpdateHandler(actionButton)
    if not actionButton or not actionButton.slot then
        return
    end
    local slotControl = actionButton.slot --- @type LUIE_ActionButtonSlotControl
    if actionButton.showingCooldown then
        slotControl.luiActionButton = actionButton
        slotControl:SetHandler("OnUpdate", OnActionButtonCooldownUpdate, COOLDOWN_UPDATE_HANDLER_NAME)
    else
        slotControl:SetHandler("OnUpdate", nil, COOLDOWN_UPDATE_HANDLER_NAME)
    end
end

-- -----------------------------------------------------------------------------
-- Hook to update GCD support
--- Hooks ActionButton UpdateUsable/UpdateCooldown for global GCD display.
function ActionBar.HookGCD()
    ActionBar.SyncCooldownUpdateHandler = SyncCooldownUpdateHandler

    ---
    --- @param self ActionButton
    --- @param template string
    --- @diagnostic disable-next-line: duplicate-set-field
    function ActionButton:ApplyStyle(template)
        vanillaActionButtonApplyStyle(self, template)
        SyncCooldownUpdateHandler(self)
    end

    ---
    --- @param self ActionButton
    --- @diagnostic disable-next-line: duplicate-set-field
    function ActionButton:RefreshCooldown()
        local slotnum, hotbarCategory, remain, duration = GetActionButtonCooldownInfo(self)
        local percentComplete = duration > 0 and (1 - remain / duration) or 1
        if GameFunctions.IsInGamepadPreferredMode() then
            self:SetCooldownPercentComplete(percentComplete)
            self:UpdateUsable(slotnum, hotbarCategory, duration)
        end
        self.icon.percentComplete = percentComplete
    end

    ---
    --- @param self ActionButton
    --- @param slotnum integer|nil Resolved physical slot. When nil, cooldown info is resolved here.
    --- @param hotbarCategory HotBarCategory|nil
    --- @param cooldownDuration integer|nil
    --- @diagnostic disable-next-line: duplicate-set-field
    function ActionButton:UpdateUsable(slotnum, hotbarCategory, cooldownDuration)
        local duration = cooldownDuration
        if slotnum == nil then
            local _
            slotnum, hotbarCategory, _, duration = GetActionButtonCooldownInfo(self)
        end
        local isGamepad = GameFunctions.IsInGamepadPreferredMode()
        local isShowingCooldown = self.showingCooldown
        local isKeyboardUltimateSlot = not isGamepad and self.slot.slotNum == GameConstants.ACTION_BAR_ULTIMATE_SLOT_INDEX + 1
        local usable = false
        if not self.useFailure and not isShowingCooldown then
            usable = true
        elseif isKeyboardUltimateSlot and self.costFailureOnly and not isShowingCooldown then
            usable = true
            -- Fix to grey out potions
        elseif IsSlotItemConsumable(slotnum, hotbarCategory) and duration <= 1000 and not self.useFailure then
            usable = true
        end

        if usable ~= self.usable or isGamepad ~= self.isGamepad then
            self.usable = usable
            self.isGamepad = isGamepad
        end
        -- Have to move this out of conditional to fix desaturation from getting stuck on icons.
        local useDesaturation = (isShowingCooldown and ActionBar.SV.GlobalDesat)
        ZO_ActionSlot_SetUnusable(self.icon, not usable, useDesaturation)
    end

    -- Hook to update GCD support
    ---
    --- @param self ActionButton
    --- @param options table
    --- @diagnostic disable-next-line: duplicate-set-field
    function ActionButton:UpdateCooldown(options)
        local slotnum, hotbarCategory, remain, duration, global, globalSlotType = GetActionButtonCooldownInfo(self)
        local isInCooldown = duration > 0
        local slotType = GetSlotType(slotnum, hotbarCategory)
        local showGlobalCooldownForCollectible = global and slotType == ACTION_TYPE_COLLECTIBLE and globalSlotType == ACTION_TYPE_COLLECTIBLE
        local showCooldown = isInCooldown and (ActionBar.SV.GlobalShowGCD or not global or showGlobalCooldownForCollectible)
        local updateChromaQuickslot = slotType ~= ACTION_TYPE_ABILITY and slotType ~= ACTION_TYPE_CRAFTED_ABILITY and ZO_RZCHROMA_EFFECTS
        local NO_LEADING_EDGE = false
        self.cooldown:SetHidden(not showCooldown)

        if showCooldown then
            local percentComplete = duration > 0 and (1 - remain / duration) or 1
            self.icon.percentComplete = percentComplete
            -- For items with a long CD we need to be sure not to hide the countdown radial timer, so if the duration is the 1 sec GCD, then we don't turn off the cooldown animation.
            if not IsSlotItemConsumable(slotnum, hotbarCategory) or duration > 1000 or ActionBar.SV.GlobalPotion then
                self.cooldown:StartCooldown(remain, duration, CooldownMethod[ActionBar.SV.GlobalMethod], nil, NO_LEADING_EDGE)
                if self.cooldownCompleteAnim.animation then
                    self.cooldownCompleteAnim.animation:GetTimeline():PlayInstantlyToStart()
                end

                if GameFunctions.IsInGamepadPreferredMode() then
                    self.cooldown:SetHidden(true)
                    if not self.showingCooldown then
                        self:SetNeedsAnimationParameterUpdate(true)
                        self:PlayAbilityUsedBounce()
                    end
                else
                    self.cooldown:SetHidden(false)
                end

                if updateChromaQuickslot then
                    ZO_RZCHROMA_EFFECTS:RemoveKeybindActionEffect("ACTION_BUTTON_9")
                end
            end
        else
            if ActionBar.SV.GlobalFlash then
                if self.showingCooldown then
                    -- Stop flash from appearing on potion/ultimate if toggled off.
                    if not IsSlotItemConsumable(slotnum, hotbarCategory) or duration > 1000 or ActionBar.SV.GlobalPotion then
                        if self.cooldownCompleteAnim.animation == nil then
                            self.cooldownCompleteAnim.animation = CreateSimpleAnimation(ANIMATION_TEXTURE, self.cooldownCompleteAnim)
                        end
                        local cooldownFlashAnimation = self.cooldownCompleteAnim.animation
                        if cooldownFlashAnimation then
                            self.cooldownCompleteAnim:SetHidden(false)
                            self.cooldown:SetHidden(false)

                            cooldownFlashAnimation:SetImageData(16, 1)
                            cooldownFlashAnimation:SetFramerate(30)
                            cooldownFlashAnimation:GetTimeline():PlayFromStart()

                            if updateChromaQuickslot then
                                ZO_RZCHROMA_EFFECTS:AddKeybindActionEffect("ACTION_BUTTON_9")
                            end
                        end
                    end
                end
            end
            self.icon.percentComplete = 1
            self.cooldown:ResetCooldown()
        end

        if showCooldown ~= self.showingCooldown then
            self:SetShowCooldown(showCooldown)
            ActionBar.UpdateActivationHighlightForButton(self)

            if GameFunctions.IsInGamepadPreferredMode() then
                self:SetCooldownPercentComplete(self.icon.percentComplete)
            end
        end

        if showCooldown or self.itemQtyFailure then
            self.icon:SetDesaturation(1)
        else
            self.icon:SetDesaturation(0)
        end

        local textColor
        if ActionBar.SV.GlobalLabelColor then
            textColor = showCooldown and INTERFACE_TEXT_COLOR_FAILED or INTERFACE_TEXT_COLOR_SELECTED
        else
            textColor = INTERFACE_TEXT_COLOR_SELECTED
        end
        self.buttonText:SetColor(GetInterfaceColor(INTERFACE_COLOR_TYPE_TEXT_COLORS, textColor))

        self.isGlobalCooldown = global
        self:UpdateUsable()
        SyncCooldownUpdateHandler(self)
    end

    Backbar.OnActionUpdateCooldowns()
end

-- -----------------------------------------------------------------------------
-- Resolve ability rank for GetAbilityDuration/GetAbilityCastInfo (overrideRank).
-- Prefer GetAbilityProgressionRankFromAbilityId (correct for morphs, e.g. rank 4); fallback to progression chain then API 5th return.
---
--- @param abilityId integer
--- @return integer|nil rank 1-based rank, or nil to let API use default
local function GetAbilityRankForDuration(abilityId)
    local resolvedRank = GetAbilityProgressionRankFromAbilityId(abilityId)
    if resolvedRank == nil then
        local skillType, skillLineIndex, skillIndex, morphChoice, rankFromApi = GetSpecificSkillAbilityKeysByAbilityId(abilityId)
        resolvedRank = rankFromApi
        if skillType and skillLineIndex then
            local progressionId = GetProgressionSkillProgressionId(skillType, skillLineIndex, skillIndex)
            local morphSlot = (morphChoice == 0 and MORPH_SLOT_BASE) or (morphChoice == 1 and MORPH_SLOT_MORPH_1 or MORPH_SLOT_MORPH_2)
            if progressionId and morphSlot then
                local abilityIds = { GetProgressionSkillMorphSlotChainedAbilityIds(progressionId, morphSlot) }
                for rankIndex, chainAbilityId in LuaFunctions.ipairs(abilityIds) do
                    if chainAbilityId == abilityId then
                        resolvedRank = rankIndex
                        break
                    end
                end
            end
        end
    end

    return resolvedRank
end

-- -----------------------------------------------------------------------------
-- Helper function to get override ability duration.
---
--- @param abilityId integer
--- @return integer duration
local function GetUpdatedAbilityDuration(abilityId)
    local overrideCasterUnitTag = "player"
    local overrideActiveRank = GetAbilityRankForDuration(abilityId)
    local duration

    -- Prefer hardcoded override; otherwise use game API (ZOS tooltip order)
    duration = g_barDurationOverride[abilityId]
    if duration == nil then
        local isToggled = IsAbilityDurationToggled(abilityId, overrideCasterUnitTag)
        if isToggled then
            duration = 0 -- ZOS: toggles have no numeric duration
        else
            duration = GameFunctions.GetAbilityDuration(abilityId, overrideActiveRank, overrideCasterUnitTag)
        end
    end

    -- If duration is 0, may be cast/channel - use cast time (ZOS: GetAbilityCastInfo 2nd return)
    if duration == 0 then
        local _, castTime = GetAbilityCastInfo(abilityId, overrideActiveRank, overrideCasterUnitTag)
        duration = castTime
    end

    return duration or 0
end

--- @param tableKeyAbilityId integer BarHighlightOverride row key (slotted or combat source id)
--- @param overrideRow BarHighlightOverrideOptions
local function ApplyBarHighlightDurationOverride(tableKeyAbilityId, overrideRow)
    if not overrideRow.duration then
        return
    end
    local trackId = overrideRow.newId
    if trackId and trackId ~= tableKeyAbilityId then
        g_barDurationOverride[tableKeyAbilityId] = overrideRow.duration
    elseif trackId then
        g_barDurationOverride[trackId] = overrideRow.duration
    else
        g_barDurationOverride[tableKeyAbilityId] = overrideRow.duration
    end
end

-- -----------------------------------------------------------------------------
-- Called on initialization and menu changes
-- Pull data from Effects.BarHighlightOverride Tables to filter the display of Bar Highlight abilities based off menu settings.
--- Rebuilds bar highlight override/fake-aura tables and (re)registers combat event filters.
function ActionBar.UpdateBarHighlightTables()
    for _, eventName in LuaFunctions.ipairs(g_barCombatEventNames) do
        GameManagers.eventManager:UnregisterForEvent(eventName, GameConstants.EVENT_COMBAT_EVENT)
    end
    g_barCombatEventNames = {}

    g_uiProcAnimation = {}
    g_uiCustomToggle = {}
    g_triggeredSlotsFront = {}
    g_triggeredSlotsBack = {}
    g_triggeredSlotsRemain = {}
    g_toggledSlotsFront = {}
    g_toggledSlotsBack = {}
    g_toggledSlotsRemain = {}
    g_toggledSlotsStack = {}
    g_toggledSlotsPlayer = {}
    g_barOverrideCI = {}
    g_barFakeAura = {}
    g_barDurationOverride = {}
    g_barNoRemove = {}
    g_barCombatTrack = {}
    g_barCombatStackMax = {}
    g_barConsumeStackOnCast = {}
    g_barConsumeStackOnDamage = {}
    g_barStackResetOnGainDuration = {}
    g_barCombatStackZeroEffect = {}
    g_barCombatEventRemap = {}
    g_barCombatTrackRemainOnSlotted = {}
    g_barCombatStackNoExpire = {}
    g_barTauntSlotted = {}
    g_barTauntDebuffId = Effects.BarHighlightTauntDebuffId
    if Effects.BarHighlightTauntSlotted then
        for slottedId in LuaFunctions.pairs(Effects.BarHighlightTauntSlotted) do
            g_barTauntSlotted[slottedId] = true
        end
    end

    if ActionBar.SV.ShowTriggered or ActionBar.SV.ShowToggled then
        -- Grab any aura's from the list that have on EVENT_COMBAT_EVENT AURA support
        for abilityId, value in LuaFunctions.pairs(Effects.BarHighlightOverride) do
            if value.showFakeAura == true then
                if value.newId then
                    g_barOverrideCI[value.newId] = true
                    ApplyBarHighlightDurationOverride(abilityId, value)
                    if value.noRemove then
                        g_barNoRemove[value.newId] = true
                    end
                    g_barFakeAura[value.newId] = true
                else
                    g_barOverrideCI[abilityId] = true
                    ApplyBarHighlightDurationOverride(abilityId, value)
                    if value.noRemove then
                        g_barNoRemove[abilityId] = true
                    end
                    g_barFakeAura[abilityId] = true
                end
            elseif value.combatTrack == true then
                local combatTrackAbilityId = value.newId or abilityId
                g_barOverrideCI[combatTrackAbilityId] = true
                g_barCombatTrack[combatTrackAbilityId] = true
                ApplyBarHighlightDurationOverride(abilityId, value)
                if value.noRemove or value.combatStackNoExpire then
                    g_barNoRemove[combatTrackAbilityId] = true
                end
                if value.combatStackNoExpire then
                    g_barCombatStackNoExpire[combatTrackAbilityId] = true
                end
                -- Slotted id also fires combat (e.g. Engulfing 20930 BEGIN/GAIN DUR 4750); bar slot keys track id (32821).
                if value.newId and value.newId ~= abilityId then
                    g_barCombatEventRemap[abilityId] = combatTrackAbilityId
                    g_barOverrideCI[abilityId] = true
                end
                if value.combatTrackRemainOnSlotted and combatTrackAbilityId then
                    g_barCombatTrackRemainOnSlotted[combatTrackAbilityId] = true
                end
            else
                if value.newId then
                    ApplyBarHighlightDurationOverride(abilityId, value)
                    if value.noRemove then
                        g_barNoRemove[value.newId] = true
                    end
                else
                    ApplyBarHighlightDurationOverride(abilityId, value)
                    if value.noRemove then
                        g_barNoRemove[abilityId] = true
                    end
                end
            end
        end
        ActionBar.RegisterBarCombatEvent(GameManagers.eventManager, g_barCombatEventNames, moduleName .. "CombatEventBar", REGISTER_FILTER_IS_ERROR, false, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, GameConstants.COMBAT_UNIT_TYPE_PLAYER)
        -- combatTrack buff fades often have no player source on FADE; target = player still clears bar highlight.
        ActionBar.RegisterBarCombatEvent(GameManagers.eventManager, g_barCombatEventNames, moduleName .. "CombatEventBarFade", REGISTER_FILTER_IS_ERROR, false, REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE, GameConstants.COMBAT_UNIT_TYPE_PLAYER, REGISTER_FILTER_COMBAT_RESULT, ACTION_RESULT_EFFECT_FADED)
        for combatTrackAbilityId, maxStacks in LuaFunctions.pairs(Effects.BarHighlightStack) do
            if g_barOverrideCI[combatTrackAbilityId] then
                g_barCombatStackMax[combatTrackAbilityId] = maxStacks
            end
        end
        for slottedAbilityId, combatTrackAbilityId in LuaFunctions.pairs(Effects.BarHighlightStackConsume) do
            g_barConsumeStackOnCast[slottedAbilityId] = combatTrackAbilityId
        end
        if Effects.BarHighlightStackConsumeOnDamage then
            for damageAbilityId, trackAbilityId in LuaFunctions.pairs(Effects.BarHighlightStackConsumeOnDamage) do
                g_barConsumeStackOnDamage[damageAbilityId] = trackAbilityId
                g_barStackResetOnGainDuration[trackAbilityId] = true
            end
        end
        g_barStackSpendAllOnCast = {}
        local spendAllTracks = {}
        if Effects.BarHighlightStackSpendAllOnCast then
            for slottedAbilityId, combatTrackAbilityId in LuaFunctions.pairs(Effects.BarHighlightStackSpendAllOnCast) do
                g_barStackSpendAllOnCast[slottedAbilityId] = combatTrackAbilityId
                spendAllTracks[combatTrackAbilityId] = true
            end
        end
        for slottedAbilityId, override in LuaFunctions.pairs(Effects.BarHighlightOverride) do
            local trackId = override and override.newId
            if trackId and spendAllTracks[trackId] then
                g_barStackSpendAllOnCast[slottedAbilityId] = trackId
            end
        end
        for combatTrackAbilityId, mode in LuaFunctions.pairs(Effects.BarHighlightStackZeroEffect) do
            g_barCombatStackZeroEffect[combatTrackAbilityId] = mode
        end
        if Effects.BarHighlightStackCounter then
            for counterId in LuaFunctions.pairs(Effects.BarHighlightStackCounter) do
                ActionBar.isStackCounter[counterId] = true
            end
        end
        if Effects.BarHighlightStackBaseAbility then
            for slottedId in LuaFunctions.pairs(Effects.BarHighlightStackBaseAbility) do
                isStackBaseAbility[slottedId] = true
            end
        end
        if Effects.BarHighlightProcSoundThresholds then
            for trackId, thresholds in LuaFunctions.pairs(Effects.BarHighlightProcSoundThresholds) do
                ActionBar.PROC_SOUND_THRESHOLDS[trackId] = thresholds
            end
        end
    end
end

-- -----------------------------------------------------------------------------
-- Clear and then (maybe) re-register event listeners for Combat/Power/Slot Updates
--- Registers update loop and all ActionBar event handlers (player activated, combat, power, slots, etc.).
function ActionBar.RegisterEvents()
    GameManagers.eventManager:UnregisterForUpdate(moduleName .. "OnUpdate")
    GameManagers.eventManager:UnregisterForEvent(moduleName, EVENT_PLAYER_ACTIVATED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CombatState", EVENT_PLAYER_COMBAT_STATE)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "ShowActionBarSetting", EVENT_INTERFACE_SETTING_CHANGED)
    GameManagers.eventManager:UnregisterForEvent(moduleName, GameConstants.EVENT_COMBAT_EVENT)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CombatEvent1", GameConstants.EVENT_COMBAT_EVENT)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CombatEvent2", GameConstants.EVENT_COMBAT_EVENT)
    GameManagers.eventManager:UnregisterForEvent(moduleName, GameConstants.EVENT_POWER_UPDATE)
    GameManagers.eventManager:UnregisterForEvent(moduleName, EVENT_ACTION_SLOTS_ACTIVE_HOTBAR_UPDATED)
    GameManagers.eventManager:UnregisterForEvent(moduleName, EVENT_ACTION_SLOTS_ALL_HOTBARS_UPDATED)
    GameManagers.eventManager:UnregisterForEvent(moduleName, EVENT_ACTION_SLOT_UPDATED)
    GameManagers.eventManager:UnregisterForEvent(moduleName, EVENT_ACTIVE_WEAPON_PAIR_CHANGED)
    GameManagers.eventManager:UnregisterForEvent(moduleName, EVENT_INVENTORY_ITEM_USED)
    GameManagers.eventManager:UnregisterForEvent(moduleName, EVENT_ACTION_SLOT_ABILITY_USED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "OakensoulBackbar", EVENT_INVENTORY_SINGLE_SLOT_UPDATE)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CursorPickup", EVENT_CURSOR_PICKUP)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CursorDropped", EVENT_CURSOR_DROPPED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "SlotUsedStacks", EVENT_ACTION_SLOT_ABILITY_USED)
    GameManagers.eventManager:UnregisterForEvent(moduleName, EVENT_RETICLE_HIDDEN_UPDATE)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CompanionPower", GameConstants.EVENT_POWER_UPDATE)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "UltCostChanged", EVENT_ULTIMATE_ABILITY_COST_CHANGED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CompanionZone", EVENT_ZONE_CHANGED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CompanionState", EVENT_ACTIVE_COMPANION_STATE_CHANGED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "CompanionAnchorsWpn", EVENT_ACTIVE_WEAPON_PAIR_CHANGED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "GamepadMode", EVENT_GAMEPAD_PREFERRED_MODE_CHANGED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "GameFallbackEffectsCleared", EVENT_ACTION_SLOT_EFFECTS_CLEARED)
    GameManagers.eventManager:UnregisterForEvent(moduleName .. "GameFallbackEffectUpdated", EVENT_ACTION_SLOT_EFFECT_UPDATE)


    GameManagers.eventManager:RegisterForUpdate(moduleName .. "OnUpdate", 100, ActionBar.OnUpdate)
    GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_PLAYER_ACTIVATED, function (eventId, initial)
        ActionBar.OnPlayerActivated()
    end)

    GameManagers.eventManager:RegisterForEvent(moduleName .. "CombatState", EVENT_PLAYER_COMBAT_STATE, function (eventId, inCombat)
        ActionBar.ApplyDisplayAlpha()
    end)

    GameManagers.eventManager:RegisterForEvent(moduleName .. "ShowActionBarSetting", EVENT_INTERFACE_SETTING_CHANGED, function (eventId, settingSystemType, settingId)
        if settingSystemType == GameConstants.SETTING_TYPE_UI and settingId == UI_SETTING_SHOW_ACTION_BAR then
            ActionBar.ApplyDisplayAlpha()
        end
    end)
    GameManagers.eventManager:AddFilterForEvent(moduleName .. "ShowActionBarSetting", EVENT_INTERFACE_SETTING_CHANGED, REGISTER_FILTER_SETTING_SYSTEM_TYPE, GameConstants.SETTING_TYPE_UI)

    if ActionBar.SV.UltimateLabelEnabled or ActionBar.SV.UltimatePctEnabled then
        GameManagers.eventManager:RegisterForEvent(moduleName .. "CombatEvent1", GameConstants.EVENT_COMBAT_EVENT, function (_, result, isError, abilityName, abilityGraphic, abilityActionSlotType, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
            ActionBar.OnCombatEvent(result, isError, abilityName, abilityGraphic, abilityActionSlotType, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
        end)
        GameManagers.eventManager:AddFilterForEvent(moduleName .. "CombatEvent1", GameConstants.EVENT_COMBAT_EVENT, REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE, GameConstants.COMBAT_UNIT_TYPE_PLAYER, REGISTER_FILTER_IS_ERROR, false, REGISTER_FILTER_COMBAT_RESULT, ACTION_RESULT_BLOCKED_DAMAGE)
        GameManagers.eventManager:RegisterForEvent(moduleName .. "PowerUpdate", GameConstants.EVENT_POWER_UPDATE, function (_, unitTag, powerIndex, powerType, powerValue, powerMax, powerEffectiveMax)
            ActionBar.OnPowerUpdatePlayer(unitTag, powerIndex, powerType, powerValue, powerMax, powerEffectiveMax)
        end)
        GameManagers.eventManager:AddFilterForEvent(moduleName .. "PowerUpdate", GameConstants.EVENT_POWER_UPDATE, REGISTER_FILTER_UNIT_TAG, "player")
        GameManagers.eventManager:RegisterForEvent(moduleName .. "InventoryUpdate", EVENT_INVENTORY_SINGLE_SLOT_UPDATE, function (_, bagId, slotIndex, isNewItem, itemSoundCategory, inventoryUpdateReason, stackCountChange, triggeredByCharacterName, triggeredByDisplayName, isLastUpdateForMessage, bonusDropSource)
            ActionBar.OnInventorySlotUpdate(bagId, slotIndex, isNewItem, itemSoundCategory, inventoryUpdateReason, stackCountChange, triggeredByCharacterName, triggeredByDisplayName, isLastUpdateForMessage, bonusDropSource)
        end)
        GameManagers.eventManager:AddFilterForEvent(moduleName .. "InventoryUpdate", EVENT_INVENTORY_SINGLE_SLOT_UPDATE, REGISTER_FILTER_BAG_ID, BAG_WORN, REGISTER_FILTER_INVENTORY_UPDATE_REASON, INVENTORY_UPDATE_REASON_DEFAULT, REGISTER_FILTER_IS_NEW_ITEM, false)
    end
    if ActionBar.SV.UltimateLabelEnabled or ActionBar.SV.UltimatePctEnabled then
        GameManagers.eventManager:RegisterForEvent(moduleName .. "CombatEvent2", GameConstants.EVENT_COMBAT_EVENT, function (_, result, isError, abilityName, abilityGraphic, abilityActionSlotType, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
            ActionBar.OnCombatEvent(result, isError, abilityName, abilityGraphic, abilityActionSlotType, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
        end)
        GameManagers.eventManager:AddFilterForEvent(moduleName .. "CombatEvent2", GameConstants.EVENT_COMBAT_EVENT, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, GameConstants.COMBAT_UNIT_TYPE_PLAYER, REGISTER_FILTER_IS_ERROR, false)
    end
    CastBar.RegisterEvents()
    if ActionBar.SV.ShowToggled then
        GameManagers.eventManager:RegisterForEvent(moduleName .. "SlotUsedStacks", EVENT_ACTION_SLOT_ABILITY_USED, function (_, actionSlotIndex)
            ActionBar.OnAbilityUsed(actionSlotIndex)
        end)
    end
    if ActionBar.SV.ShowTriggered or ActionBar.SV.ShowToggled or ActionBar.SV.UltimateLabelEnabled or ActionBar.SV.UltimatePctEnabled then
        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_ACTION_SLOTS_ACTIVE_HOTBAR_UPDATED, function (_, didActiveHotbarChange, shouldUpdateAbilityAssignments, activeHotbarCategory)
            ActionBar.OnActiveHotbarUpdate(didActiveHotbarChange, shouldUpdateAbilityAssignments, activeHotbarCategory)
        end)
        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_ACTION_SLOTS_ALL_HOTBARS_UPDATED, function (_)
            ActionBar.OnSlotsFullUpdate()
        end)
        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_ACTION_SLOT_UPDATED, function (_, actionSlotIndex)
            ActionBar.OnSlotUpdated(actionSlotIndex)
        end)
        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_ACTIVE_WEAPON_PAIR_CHANGED, function (_, activeWeaponPair, locked)
            ActionBar.OnActiveWeaponPairChanged(activeWeaponPair, locked)
        end)
    end
    if ActionBar.SV.ShowTriggered or ActionBar.SV.ShowToggled then
        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_UNIT_DEATH_STATE_CHANGED, function (_, unitTag, isDead)
            ActionBar.OnDeath(unitTag, isDead)
        end)
        GameManagers.eventManager:AddFilterForEvent(moduleName, EVENT_UNIT_DEATH_STATE_CHANGED, REGISTER_FILTER_UNIT_TAG, "player")
        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_TARGET_CHANGED, function (_, unitTag)
            ActionBar.OnTargetChange(unitTag)
        end)
        GameManagers.eventManager:AddFilterForEvent(moduleName, EVENT_TARGET_CHANGED, REGISTER_FILTER_UNIT_TAG, "player")
        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_RETICLE_TARGET_CHANGED, function (_)
            ActionBar.OnReticleTargetChanged()
        end)

        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_INVENTORY_ITEM_USED, function (_, itemSoundCategory)
            ActionBar.InventoryItemUsed()
        end)

        -- Setup bar highlight
        ActionBar.UpdateBarHighlightTables()
    end
    -- EVENT_EFFECT_CHANGED: bar highlights and vampire ultimate label (cast break is on CastBar)
    if ActionBar.SV.ShowTriggered or ActionBar.SV.ShowToggled or ActionBar.SV.UltimateLabelEnabled or ActionBar.SV.UltimatePctEnabled then
        GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_EFFECT_CHANGED, function (eventId, changeType, effectSlot, effectName, unitTag, beginTime, endTime, stackCount, iconName, deprecatedBuffType, effectType, abilityType, statusEffectType, unitName, unitId, abilityId, sourceType, passThrough, savedId)
            ActionBar.OnEffectChanged(changeType, effectSlot, effectName, unitTag, beginTime, endTime, stackCount, iconName, deprecatedBuffType, effectType, abilityType, statusEffectType, unitName, unitId, abilityId, sourceType, passThrough, savedId)
        end)
        GameManagers.eventManager:AddFilterForEvent(moduleName, EVENT_EFFECT_CHANGED, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, GameConstants.COMBAT_UNIT_TYPE_PLAYER)
    end
    -- Register for ring slot changes - Oaken soul Ring (187658) equip/unequip toggles backbar visibility when BarShowBack
    Backbar.RegisterEvents()
    -- Drop callout handlers (mirrors ZOS: show valid/invalid slot highlight when dragging abilities)
    GameManagers.eventManager:RegisterForEvent(moduleName .. "CursorPickup", EVENT_CURSOR_PICKUP, function (eventId, cursorType, param1, param2, param3, param4, param5, param6, itemSoundCategory)
        if cursorType == MOUSE_CONTENT_ACTION and DROP_CALLOUT_VALIDITY_BY_ACTION_TYPE[param1] then
            Backbar.ShowAppropriateAbilityActionButtonDropCallouts(param1, param3)
        end
    end)
    GameManagers.eventManager:RegisterForEvent(moduleName .. "CursorDropped", EVENT_CURSOR_DROPPED, function (eventId, cursorType, param1, param2, param3, param4, param5, param6)
        if cursorType == MOUSE_CONTENT_ACTION then
            Backbar.HideAllAbilityActionButtonDropCallouts()
        end
    end)
    -- Hide the native Ultimate Number only while LUI percentage occupies the ultimate slot.
    -- Display Ultimate Value sits above the slot, so it can stay on with the native number.
    if ActionBar.SV.UltimatePctEnabled then
        if not ZO_IsConsoleOrGameCoreUI() then
            SetSetting(GameConstants.SETTING_TYPE_UI, UI_SETTING_ULTIMATE_NUMBER, 0)
        end
    end

    if ActionBar.SV.CompanionUltimateLabelEnabled or ActionBar.SV.CompanionUltimatePctEnabled then
        GameManagers.eventManager:RegisterForEvent(moduleName .. "CompanionPower", GameConstants.EVENT_POWER_UPDATE, function (eventId, unitTag, powerIndex, powerType, powerValue, powerMax, powerEffectiveMax)
            ActionBar.OnPowerUpdateCompanion(unitTag, powerIndex, powerType, powerValue, powerMax, powerEffectiveMax)
        end)
        GameManagers.eventManager:AddFilterForEvent(moduleName .. "CompanionPower", GameConstants.EVENT_POWER_UPDATE, REGISTER_FILTER_POWER_TYPE, GameConstants.COMBAT_MECHANIC_FLAGS_ULTIMATE, REGISTER_FILTER_UNIT_TAG, "companion")
    end
    if ActionBar.SV.UltimateLabelEnabled or ActionBar.SV.UltimatePctEnabled or ActionBar.SV.CompanionUltimateLabelEnabled or ActionBar.SV.CompanionUltimatePctEnabled then
        GameManagers.eventManager:RegisterForEvent(moduleName .. "UltCostChanged", EVENT_ULTIMATE_ABILITY_COST_CHANGED, function (eventId, cost, ultimateResource)
            ActionBar.UpdateUltimateLabel()
            ActionBar.UpdateCompanionUltimateLabel()
        end)
    end

    GameManagers.eventManager:RegisterForEvent(moduleName .. "CompanionZone", EVENT_ZONE_CHANGED, function (eventId, zoneName, subZoneName, newSubzone, zoneId, subZoneId)
        RefreshCompanionQuickslotAnchors()
    end)
    GameManagers.eventManager:RegisterForEvent(moduleName .. "CompanionState", EVENT_ACTIVE_COMPANION_STATE_CHANGED, function (eventId, newState, oldState)
        ActionBar.OnActiveCompanionStateChanged(newState)
    end)
    GameManagers.eventManager:RegisterForEvent(moduleName .. "CompanionAnchorsWpn", EVENT_ACTIVE_WEAPON_PAIR_CHANGED, function (eventId, activeWeaponPair, locked)
        RefreshCompanionQuickslotAnchors()
    end)

    GameManagers.eventManager:RegisterForEvent(moduleName .. "GamepadMode", EVENT_GAMEPAD_PREFERRED_MODE_CHANGED, function (eventId, gamepadPreferred)
        OnGamepadPreferredModeChanged()
    end)

    GameManagers.eventManager:RegisterForEvent(moduleName, EVENT_RETICLE_HIDDEN_UPDATE, function (eventId, hidden)
        ActionBar.OnReticleHiddenUpdate(hidden)
    end)

    -- ZOS clears slot timers and stack counts here (EsoUI/Ingame/ActionBar/ActionBar.lua OnActionSlotEffectsCleared).
    GameManagers.eventManager:RegisterForEvent(moduleName .. "GameFallbackEffectsCleared", EVENT_ACTION_SLOT_EFFECTS_CLEARED, function (eventId)
        ClearAllGameFallbackSlots()
    end)
    -- ZOS OnActionSlotEffectUpdated -> SetTimer. Capture the end time here instead of waiting for the 100ms poll.
    GameManagers.eventManager:RegisterForEvent(moduleName .. "GameFallbackEffectUpdated", EVENT_ACTION_SLOT_EFFECT_UPDATE, function (_, hotbarCategory, actionSlotIndex)
        OnGameFallbackEffectUpdated(hotbarCategory, actionSlotIndex)
    end)
end

-- -----------------------------------------------------------------------------
--- Clears all entries from a custom list (e.g. blacklist); prints to chat.
--- @param list AB_CustomList
function ActionBar.ClearCustomList(list)
    local customListLabel = list == ActionBar.SV.blacklist and GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_CASTBAR_BLACKLIST) or ""
    for listKey, _ in LuaFunctions.pairs(list) do
        list[listKey] = nil
    end
    GameManagers.chatSystem:Maximize()
    GameManagers.chatSystem.primaryContainer:FadeIn()
    ChatOutput:Print(GameFunctions.zo_strformat(GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_CLEARED), customListLabel), true)
end

-- -----------------------------------------------------------------------------
-- List Handling (Add) for Prominent Auras & Blacklist
--- Adds an ability id or name to a custom list (e.g. blacklist); prints to chat.
--- @param list AB_CustomList
--- @param input any Ability id (number string) or name string
function ActionBar.AddToCustomList(list, input)
    local abilityId = tonumber(input)
    local customListLabel = list == ActionBar.SV.blacklist and GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_CASTBAR_BLACKLIST) or ""
    if abilityId and abilityId > 0 then
        local abilityDisplayName = GameFunctions.zo_strformat("<<C:1>>", GetAbilityName(abilityId))
        if abilityDisplayName ~= nil and abilityDisplayName ~= "" then
            local abilityListIcon = zo_iconFormat(GetAbilityIcon(abilityId), 16, 16)
            list[abilityId] = true
            GameManagers.chatSystem:Maximize()
            GameManagers.chatSystem.primaryContainer:FadeIn()
            ChatOutput:Print(GameFunctions.zo_strformat(GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_ADDED_ID), abilityListIcon, abilityId, abilityDisplayName, customListLabel), true)
        else
            GameManagers.chatSystem:Maximize()
            GameManagers.chatSystem.primaryContainer:FadeIn()
            ChatOutput:Print(GameFunctions.zo_strformat(GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_ADDED_FAILED), input, customListLabel), true)
        end
    else
        if input ~= "" then
            list[input] = true
            GameManagers.chatSystem:Maximize()
            GameManagers.chatSystem.primaryContainer:FadeIn()
            ChatOutput:Print(GameFunctions.zo_strformat(GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_ADDED_NAME), input, customListLabel), true)
        end
    end
end

-- -----------------------------------------------------------------------------
-- List Handling (Remove) for Prominent Auras & Blacklist
--- Removes an ability id or name from a custom list (e.g. blacklist); prints to chat.
--- @param list AB_CustomList
--- @param input any Ability id (number string) or name string
function ActionBar.RemoveFromCustomList(list, input)
    local abilityId = tonumber(input)
    local customListLabel = list == ActionBar.SV.blacklist and GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_CASTBAR_BLACKLIST) or ""
    if abilityId and abilityId > 0 then
        local abilityDisplayName = GameFunctions.zo_strformat("<<C:1>>", GetAbilityName(abilityId))
        local abilityListIcon = zo_iconFormat(GetAbilityIcon(abilityId), 16, 16)
        list[abilityId] = nil
        GameManagers.chatSystem:Maximize()
        GameManagers.chatSystem.primaryContainer:FadeIn()
        ChatOutput:Print(GameFunctions.zo_strformat(GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_REMOVED_ID), abilityListIcon, abilityId, abilityDisplayName, customListLabel), true)
    else
        if input ~= "" then
            list[input] = nil
            GameManagers.chatSystem:Maximize()
            GameManagers.chatSystem.primaryContainer:FadeIn()
            ChatOutput:Print(GameFunctions.zo_strformat(GameFunctions.GetString(LUIE_STRING_CUSTOM_LIST_REMOVED_NAME), input, customListLabel), true)
        end
    end
end

-- -----------------------------------------------------------------------------
--- True when base game Ability Bar is set to Automatic (contextual HUD fade owns ZO_ActionBar1 alpha).
--- @return boolean
function ActionBar.IsAutomaticAbilityBarSetting()
    return tonumber(GetSetting(GameConstants.SETTING_TYPE_UI, UI_SETTING_SHOW_ACTION_BAR)) == ACTION_BAR_SETTING_CHOICE_AUTOMATIC
end

-- -----------------------------------------------------------------------------
--- Set action bar and cast bar opacity from in-combat / out-of-combat saved values (0�100).
function ActionBar.ApplyDisplayAlpha()
    if not ActionBar.Enabled then
        g_actionBarDisplayAlpha = nil
        return
    end

    local oocAlpha = ActionBar.SV.oocAlpha or 100
    local incAlpha = ActionBar.SV.incAlpha or 100
    local alpha = 0.01 * (IsUnitInCombat("player") and incAlpha or oocAlpha)
    g_actionBarDisplayAlpha = alpha

    local actionBar = GetActionBarControl()
    local backbarContainer = Backbar.GetContainer()
    if ActionBar.IsAutomaticAbilityBarSetting() then
        if actionBar and actionBar.SetAlpha then
            actionBar:SetAlpha(1)
        end
        if backbarContainer and backbarContainer.SetAlpha then
            backbarContainer:SetAlpha(alpha)
        end
    else
        if actionBar and actionBar.SetAlpha then
            actionBar:SetAlpha(alpha)
        end
        if backbarContainer and backbarContainer.SetAlpha then
            backbarContainer:SetAlpha(1)
        end
    end

    CastBar.ApplyDisplayAlpha(alpha)
end

-- -----------------------------------------------------------------------------
-- Used to populate abilities icons after the user has logged on
--- Runs on EVENT_PLAYER_ACTIVATED: full slot update, ultimate label, backbar visibility, drop callouts.
function ActionBar.OnPlayerActivated()
    -- Manually trigger event to update stats
    g_hotbarCategory = GetActiveHotbarCategory()
    g_gameFallbackSwapPending = false
    ActionBar.CreateCompanionUltimateLabels()
    RefreshCompanionQuickslotAnchors()
    ActionBar.OnSlotsFullUpdate()
    Backbar.BackbarSetupTemplate()
    for i = (BAR_INDEX_START + BACKBAR_INDEX_OFFSET), (BACKBAR_INDEX_END + BACKBAR_INDEX_OFFSET) do
        -- Update Bar Slots on initial load (don't want to do it normally when we do a slot update)
        ActionBar.BarSlotUpdate(i, true, false)
    end
    if ShouldShowCompanionUltimateButton() then
        ActionBar.OnPowerUpdateCompanion("companion", nil, GameConstants.COMBAT_MECHANIC_FLAGS_ULTIMATE, GetUnitPower("companion", GameConstants.COMBAT_MECHANIC_FLAGS_ULTIMATE))
    end
    Backbar.HideAllAbilityActionButtonDropCallouts()
    Backbar.OnPlayerActivatedScan()

    ActionBar.ApplyDisplayAlpha()
    UpdateGameFallbackTimers(GameFunctions.GetGameTimeMilliseconds(), true)
end

-- -----------------------------------------------------------------------------
--- Whether the bar toggle duration label should be hidden for this ability id.
--- @param abilityId integer
--- @return boolean
local function ShouldHideBarDurationLabel(abilityId)
    if IsGrimFocusTrack(abilityId) or Effects.IsBloodFrenzy[abilityId] then
        return true
    end
    if Effects.BarHighlightHideDurationLabel[abilityId] then
        return true
    end
    local override = Effects.BarHighlightOverride[abilityId]
    local trackId = override and override.newId
    return trackId and Effects.BarHighlightHideDurationLabel[trackId] or false
end

--- @param remain integer
--- @param abilityId integer
--- @return string
local function SetBarRemainLabel(remain, abilityId)
    if ShouldHideBarDurationLabel(abilityId) then
        return ""
    end

    return FormatDurationSeconds(remain)
end

-- -----------------------------------------------------------------------------
-- Game action-slot timer fallback.
-- ZOS: EsoUI/Ingame/ActionBar/ActionBar.lua MINIMUM_ACTION_BAR_TIMER_DISPLAYED_TIME_MS.
-- Shown only while this slot has no live LUIE remain (g_toggledSlotsRemain / g_triggeredSlotsRemain).
local GAME_FALLBACK_MIN_REMAIN_MS = 1000

--- @type table<integer, integer>
local g_slotLiveLuiRemainStamp = {}
local g_liveLuiRemainStampCurrent = 0

local function BeginLiveLuiRemainStamp()
    g_liveLuiRemainStampCurrent = g_liveLuiRemainStampCurrent + 1
end

--- @param luiSlotNum integer|nil
local function MarkSlotHasLiveLuiRemain(luiSlotNum)
    if luiSlotNum then
        g_slotLiveLuiRemainStamp[luiSlotNum] = g_liveLuiRemainStampCurrent
    end
end

--- @param slotByAbilityId table<integer, integer>
--- @param remainByAbilityId table<integer, integer>
--- @param currentTimeMS integer
local function MarkLiveRemainSlotsFromMap(slotByAbilityId, remainByAbilityId, currentTimeMS)
    for abilityId, effectEndTimeMs in LuaFunctions.pairs(remainByAbilityId) do
        if effectEndTimeMs and effectEndTimeMs > currentTimeMS then
            MarkSlotHasLiveLuiRemain(slotByAbilityId[abilityId])
        end
    end
end

--- @param currentTimeMS integer
local function RebuildSlotHasLiveLuiRemainCache(currentTimeMS)
    BeginLiveLuiRemainStamp()
    MarkLiveRemainSlotsFromMap(g_toggledSlotsFront, g_toggledSlotsRemain, currentTimeMS)
    MarkLiveRemainSlotsFromMap(g_toggledSlotsBack, g_toggledSlotsRemain, currentTimeMS)
    MarkLiveRemainSlotsFromMap(g_triggeredSlotsFront, g_triggeredSlotsRemain, currentTimeMS)
    MarkLiveRemainSlotsFromMap(g_triggeredSlotsBack, g_triggeredSlotsRemain, currentTimeMS)
end

--- @param luiSlotNum integer
--- @param currentTimeMS integer|nil
--- @return boolean
local function SlotHasLiveLuiRemain(luiSlotNum, currentTimeMS)
    return g_slotLiveLuiRemainStamp[luiSlotNum] == g_liveLuiRemainStampCurrent
end

--- @param slotByAbilityId table<integer, integer>
--- @param remainByAbilityId table<integer, integer>
--- @param luiSlotNum integer
--- @param currentTimeMS integer
--- @return boolean
local function SlotMapHasLiveRemain(slotByAbilityId, remainByAbilityId, luiSlotNum, currentTimeMS)
    for abilityId, slotNum in LuaFunctions.pairs(slotByAbilityId) do
        if slotNum == luiSlotNum then
            local effectEndTimeMs = remainByAbilityId[abilityId]
            if effectEndTimeMs and effectEndTimeMs > currentTimeMS then
                return true
            end
        end
    end
    return false
end

--- True when this LUIE slot still has a live toggled/triggered remain or a visible game-fallback timer.
--- Used by backbar hide-unused so a settings/hotbar refresh does not hide slots that still have time left.
--- @param luiSlotNum integer
--- @return boolean
function ActionBar.SlotHasLiveBarTimer(luiSlotNum)
    if not luiSlotNum then
        return false
    end
    if g_gameFallbackVisible[luiSlotNum] then
        return true
    end
    local currentTimeMS = GameFunctions.GetGameTimeMilliseconds()
    if SlotMapHasLiveRemain(g_toggledSlotsFront, g_toggledSlotsRemain, luiSlotNum, currentTimeMS) then
        return true
    end
    if SlotMapHasLiveRemain(g_toggledSlotsBack, g_toggledSlotsRemain, luiSlotNum, currentTimeMS) then
        return true
    end
    if SlotMapHasLiveRemain(g_triggeredSlotsFront, g_triggeredSlotsRemain, luiSlotNum, currentTimeMS) then
        return true
    end
    if SlotMapHasLiveRemain(g_triggeredSlotsBack, g_triggeredSlotsRemain, luiSlotNum, currentTimeMS) then
        return true
    end
    return false
end

--- @type table<integer, integer>
local g_gameFallbackRefreshedStamp = {}
local g_gameFallbackPassStamp = 0

--- @return boolean
local function GameFallbackTimersAreEnabled()
    if IsFancyActionBarEnabled() then
        return false
    end
    if not ActionBar.SV.BarGameFallbackTimers or not ActionBar.SV.ShowToggled or not ActionBar.SV.BarShowLabel then
        return false
    end
    return true
end

--- @param luiSlotNum integer
--- @return integer physicalSlotNum
--- @return HotBarCategory hotbarCategory
local function GetGameFallbackSlotBinding(luiSlotNum)
    if luiSlotNum > BACKBAR_INDEX_OFFSET then
        local physicalSlotNum = luiSlotNum - BACKBAR_INDEX_OFFSET
        local hotbarCategory = GetInactiveHotbarCategory(ActionBar.GetHotbarCategory())
        return physicalSlotNum, hotbarCategory
    end
    return luiSlotNum, ActionBar.GetHotbarCategory()
end

--- Matches BarSlotUpdate: back-bar destruction staff morph rewrite, then the slotted ability id.
--- @param luiSlotNum integer
--- @param physicalSlotNum integer
--- @param hotbarCategory HotBarCategory
--- @return integer abilityId
local function GetGameFallbackAbilityId(luiSlotNum, physicalSlotNum, hotbarCategory)
    local abilityId = GetSlotTrueBoundId(physicalSlotNum, hotbarCategory)
    if luiSlotNum <= BACKBAR_INDEX_OFFSET then
        return abilityId
    end
    local weaponSlot = hotbarCategory == GameConstants.HOTBAR_CATEGORY_BACKUP and EQUIP_SLOT_BACKUP_MAIN or EQUIP_SLOT_MAIN_HAND
    local weaponType = GetItemWeaponType(BAG_WORN, weaponSlot)
    if weaponType == WEAPONTYPE_FIRE_STAFF or weaponType == WEAPONTYPE_FROST_STAFF or weaponType == WEAPONTYPE_LIGHTNING_STAFF or weaponType == WEAPONTYPE_NONE then
        local destroFix = Effects.BarHighlightDestroFix[abilityId]
        if destroFix and destroFix[weaponType] then
            abilityId = destroFix[weaponType]
        end
    end
    return abilityId
end

--- @param abilityId integer
--- @return boolean
local function ShouldSkipGameFallback(abilityId)
    if not abilityId or abilityId == 0 then
        return true
    end
    local overrideRow = Effects.BarHighlightOverride[abilityId]
    if overrideRow and overrideRow.hide then
        return true
    end
    return ShouldHideBarDurationLabel(abilityId)
end

--- Drops fallback bookkeeping. Hides the toggle only when LUIE does not own the slot.
--- @param luiSlotNum integer
--- @param abilityId integer|nil
HideGameFallbackSlot = function (luiSlotNum, abilityId)
    if not g_gameFallbackVisible[luiSlotNum] then
        return
    end
    g_gameFallbackVisible[luiSlotNum] = nil
    g_gameFallbackAbilityId[luiSlotNum] = nil
    if SlotHasLiveLuiRemain(luiSlotNum, GameFunctions.GetGameTimeMilliseconds()) then
        return
    end
    local customToggleControl = GetCustomToggleControl(luiSlotNum)
    if customToggleControl and customToggleControl.stack then
        customToggleControl.stack:SetText("")
    end
    ActionBar.HideSlot(luiSlotNum, abilityId or 0)
end

--- @param luiSlotNum integer
local function ClearGameFallbackSnapshot(luiSlotNum)
    g_gameFallbackEndTimeMs[luiSlotNum] = nil
    g_gameFallbackStackCount[luiSlotNum] = nil
    g_gameFallbackSnapshotAbilityId[luiSlotNum] = nil
end

--- @param luiSlotNum integer
--- @param abilityId integer
DropGameFallbackIfAbilityChanged = function (luiSlotNum, abilityId)
    if g_gameFallbackSnapshotAbilityId[luiSlotNum] and g_gameFallbackSnapshotAbilityId[luiSlotNum] ~= abilityId then
        ClearGameFallbackSnapshot(luiSlotNum)
    end
    if g_gameFallbackVisible[luiSlotNum] and g_gameFallbackAbilityId[luiSlotNum] ~= abilityId then
        HideGameFallbackSlot(luiSlotNum, g_gameFallbackAbilityId[luiSlotNum])
    end
end

ClearAllGameFallbackSlots = function ()
    local slotsToHide = {}
    for luiSlotNum, _ in LuaFunctions.pairs(g_gameFallbackVisible) do
        slotsToHide[#slotsToHide + 1] = luiSlotNum
    end
    for luiSlotNum, _ in LuaFunctions.pairs(g_gameFallbackEndTimeMs) do
        if not g_gameFallbackVisible[luiSlotNum] then
            slotsToHide[#slotsToHide + 1] = luiSlotNum
        end
    end
    for slotIndex = 1, #slotsToHide do
        local luiSlotNum = slotsToHide[slotIndex]
        ClearGameFallbackSnapshot(luiSlotNum)
        HideGameFallbackSlot(luiSlotNum, g_gameFallbackAbilityId[luiSlotNum])
    end
end

--- @param luiSlotNum integer
--- @param abilityId integer
--- @param remainMs integer
--- @param stackCount integer
local function ShowGameFallbackSlot(luiSlotNum, abilityId, remainMs, stackCount)
    ActionBar.ShowCustomToggle(luiSlotNum)
    if luiSlotNum > BACKBAR_INDEX_OFFSET then
        if luiSlotNum ~= BAR_INDEX_END + BACKBAR_INDEX_OFFSET then
            Backbar.BackbarShowSlot(luiSlotNum)
            Backbar.ToggleBackbarSaturation(luiSlotNum, false)
        end
    end
    if luiSlotNum == g_ultimateSlot and ActionBar.SV.UltimatePctEnabled then
        uiUltimate.LabelPct:SetHidden(true)
    end
    local customToggleControl = GetCustomToggleControl(luiSlotNum)
    if not customToggleControl then
        return
    end
    customToggleControl.label:SetText(SetBarRemainLabel(remainMs, abilityId))
    if stackCount > 0 then
        customToggleControl.stack:SetText(stackCount)
    else
        customToggleControl.stack:SetText("")
    end
    g_gameFallbackVisible[luiSlotNum] = true
    g_gameFallbackAbilityId[luiSlotNum] = abilityId
end

--- ZOS ActionButton:SetTimer stores endTimeMS = GetFrameTimeMilliseconds() + durationMS and counts down locally.
--- FancyActionBar+ OnActionSlotEffectUpdated stores parentEndTime = GetGameTimeSeconds() + remain the same way.
--- @param luiSlotNum integer
--- @param frameTimeMs integer
local function CaptureGameFallbackEndTime(luiSlotNum, frameTimeMs)
    local physicalSlotNum, hotbarCategory = GetGameFallbackSlotBinding(luiSlotNum)
    local abilityId = GetGameFallbackAbilityId(luiSlotNum, physicalSlotNum, hotbarCategory)
    local remainMs = GetActionSlotEffectTimeRemaining(physicalSlotNum, hotbarCategory)
    if remainMs <= GAME_FALLBACK_MIN_REMAIN_MS or ShouldSkipGameFallback(abilityId) then
        ClearGameFallbackSnapshot(luiSlotNum)
        return
    end
    g_gameFallbackEndTimeMs[luiSlotNum] = frameTimeMs + remainMs
    g_gameFallbackStackCount[luiSlotNum] = GetActionSlotEffectStackCount(physicalSlotNum, hotbarCategory)
    g_gameFallbackSnapshotAbilityId[luiSlotNum] = abilityId
end

--- @param hotbarCategory HotBarCategory
--- @param actionSlotIndex integer
--- @return integer|nil luiSlotNum
local function GetGameFallbackLuiSlotFromEvent(hotbarCategory, actionSlotIndex)
    if actionSlotIndex < BAR_INDEX_START or actionSlotIndex > BAR_INDEX_END then
        return nil
    end
    local activeHotbarCategory = ActionBar.GetHotbarCategory()
    if hotbarCategory == activeHotbarCategory then
        if actionSlotIndex == BAR_INDEX_END and not ActionBar.SV.ShowToggledUltimate then
            return nil
        end
        return actionSlotIndex
    end
    if not ActionBar.SV.BarShowBack then
        return nil
    end
    if hotbarCategory ~= GetInactiveHotbarCategory(activeHotbarCategory) then
        return nil
    end
    if actionSlotIndex > BACKBAR_INDEX_END then
        return nil
    end
    return actionSlotIndex + BACKBAR_INDEX_OFFSET
end

--- @param hotbarCategory HotBarCategory
--- @param actionSlotIndex integer
OnGameFallbackEffectUpdated = function (hotbarCategory, actionSlotIndex)
    if g_gameFallbackSwapPending or not GameFallbackTimersAreEnabled() then
        return
    end
    local luiSlotNum = GetGameFallbackLuiSlotFromEvent(hotbarCategory, actionSlotIndex)
    if not luiSlotNum then
        return
    end
    CaptureGameFallbackEndTime(luiSlotNum, GetFrameTimeMilliseconds())
    local currentTimeMS = GameFunctions.GetGameTimeMilliseconds()
    RebuildSlotHasLiveLuiRemainCache(currentTimeMS)
    UpdateGameFallbackSlot(luiSlotNum, currentTimeMS, false)
end

--- @param luiSlotNum integer
--- @param currentTimeMS integer
--- @param resnapshotFromApi boolean
UpdateGameFallbackSlot = function (luiSlotNum, currentTimeMS, resnapshotFromApi)
    if SlotHasLiveLuiRemain(luiSlotNum, currentTimeMS) then
        HideGameFallbackSlot(luiSlotNum, g_gameFallbackAbilityId[luiSlotNum])
        return
    end

    local physicalSlotNum, hotbarCategory = GetGameFallbackSlotBinding(luiSlotNum)
    local slotType = GetSlotType(physicalSlotNum, hotbarCategory)
    if slotType ~= ACTION_TYPE_ABILITY and slotType ~= ACTION_TYPE_CRAFTED_ABILITY then
        ClearGameFallbackSnapshot(luiSlotNum)
        HideGameFallbackSlot(luiSlotNum, g_gameFallbackAbilityId[luiSlotNum])
        return
    end

    local abilityId = GetGameFallbackAbilityId(luiSlotNum, physicalSlotNum, hotbarCategory)
    if ShouldSkipGameFallback(abilityId) then
        ClearGameFallbackSnapshot(luiSlotNum)
        HideGameFallbackSlot(luiSlotNum, abilityId)
        return
    end

    if resnapshotFromApi or (g_gameFallbackSnapshotAbilityId[luiSlotNum] and g_gameFallbackSnapshotAbilityId[luiSlotNum] ~= abilityId) then
        CaptureGameFallbackEndTime(luiSlotNum, GetFrameTimeMilliseconds())
    end

    local endTimeMs = g_gameFallbackEndTimeMs[luiSlotNum]
    if not endTimeMs then
        HideGameFallbackSlot(luiSlotNum, abilityId)
        return
    end

    local remainMs = endTimeMs - GetFrameTimeMilliseconds()
    if remainMs <= GAME_FALLBACK_MIN_REMAIN_MS then
        ClearGameFallbackSnapshot(luiSlotNum)
        HideGameFallbackSlot(luiSlotNum, abilityId)
        return
    end

    local stackCount = g_gameFallbackStackCount[luiSlotNum] or 0
    ShowGameFallbackSlot(luiSlotNum, abilityId, remainMs, stackCount)
end

--- @param slotCallback fun(luiSlotNum: integer)
local function ForEachGameFallbackSlot(slotCallback)
    local lastFrontSlot = ActionBar.SV.ShowToggledUltimate and BAR_INDEX_END or (BAR_INDEX_END - 1)
    for luiSlotNum = BAR_INDEX_START, lastFrontSlot do
        slotCallback(luiSlotNum)
    end
    if ActionBar.SV.BarShowBack then
        local backSlotStart = BAR_INDEX_START + BACKBAR_INDEX_OFFSET
        local backSlotEnd = BACKBAR_INDEX_END + BACKBAR_INDEX_OFFSET
        for luiSlotNum = backSlotStart, backSlotEnd do
            slotCallback(luiSlotNum)
        end
    end
end

--- FancyActionBar+ syncActionButton: ZOS still paints TimerText, StackCountText, and TimerOverlay on the slot.
--- SetTimer unhides TimerText even when the countdown label is ours, so showTimer has to stay false.
--- @param actionButton ActionButton|nil
local function HideNativeActionButtonTimer(actionButton)
    if not actionButton then
        return
    end
    actionButton.showTimer = false
    if actionButton.stackCountText then
        actionButton.stackCountText:SetHidden(true)
    end
    if actionButton.timerText then
        actionButton.timerText:SetHidden(true)
    end
    if actionButton.timerOverlay then
        actionButton.timerOverlay:SetHidden(true)
    end
end

--- @param actionButton ActionButton|nil
local function RestoreNativeActionButtonTimer(actionButton)
    if not actionButton or not actionButton.timerText then
        return
    end
    actionButton.showTimer = GetSetting_Bool(GameConstants.SETTING_TYPE_UI, UI_SETTING_SHOW_ACTION_BAR_TIMERS)
end

--- @param buttonCallback fun(actionButton: ActionButton|nil)
local function ForEachNativeActionButton(buttonCallback)
    for slotNum = BAR_INDEX_START, BAR_INDEX_END do
        buttonCallback(GameFunctions.ZO_ActionBar_GetButton(slotNum))
    end
    local backbarButtons = Backbar.GetButtons()
    if backbarButtons then
        for _, actionButton in LuaFunctions.pairs(backbarButtons) do
            buttonCallback(actionButton)
        end
    end
end

--- True only after this session hid the native widgets. Fallback off must not write showTimer every update.
--- FancyActionBar+ syncActionButton keeps showTimer false; restoring it turns the game timer back on.
local g_nativeActionButtonTimersHidden = false

local function ApplyNativeActionButtonTimerVisibility()
    if IsFancyActionBarEnabled() then
        return
    end
    if GameFallbackTimersAreEnabled() then
        if not g_nativeActionButtonTimersHidden then
            ForEachNativeActionButton(HideNativeActionButtonTimer)
            g_nativeActionButtonTimersHidden = true
        end
        return
    end
    if not g_nativeActionButtonTimersHidden then
        return
    end
    g_nativeActionButtonTimersHidden = false
    ForEachNativeActionButton(RestoreNativeActionButtonTimer)
end

local g_nativeActionButtonTimerHooksReady = false

--- SetTimer, SetStackCount, and the timer setting all turn the native widgets back on. Keep them off while fallback is on.
--- Called from ActionBar.Initialize after the module is enabled.
InstallNativeActionButtonTimerHooks = function ()
    if g_nativeActionButtonTimerHooksReady then
        return
    end
    g_nativeActionButtonTimerHooksReady = true
    local function suppressNativeTimer(actionButton)
        if GameFallbackTimersAreEnabled() then
            HideNativeActionButtonTimer(actionButton)
        end
    end
    ZO_PostHook(ActionButton, "SetTimer", suppressNativeTimer)
    ZO_PostHook(ActionButton, "SetStackCount", suppressNativeTimer)
    ZO_PostHook(ActionButton, "UpdateTimer", suppressNativeTimer)
    ZO_PostHook(ActionButton, "OnInterfaceSettingChanged", suppressNativeTimer)
end

--- @param currentTimeMS integer
--- @param resnapshotFromApi boolean|nil True on hotbar rebuilds. FancyActionBar+ OnAllHotbarsUpdated ticks overlays immediately; ZOS UpdateAllSlots calls SetTimer again.
--- @param liveRemainCacheReady boolean|nil
UpdateGameFallbackTimers = function (currentTimeMS, resnapshotFromApi, liveRemainCacheReady)
    ApplyNativeActionButtonTimerVisibility()
    if not GameFallbackTimersAreEnabled() then
        ClearAllGameFallbackSlots()
        return
    end
    if g_gameFallbackSwapPending then
        return
    end

    if not liveRemainCacheReady then
        RebuildSlotHasLiveLuiRemainCache(currentTimeMS)
    end

    g_gameFallbackPassStamp = g_gameFallbackPassStamp + 1
    local passStamp = g_gameFallbackPassStamp
    ForEachGameFallbackSlot(function (luiSlotNum)
        g_gameFallbackRefreshedStamp[luiSlotNum] = passStamp
        UpdateGameFallbackSlot(luiSlotNum, currentTimeMS, resnapshotFromApi)
    end)

    for luiSlotNum, _ in LuaFunctions.pairs(g_gameFallbackVisible) do
        if g_gameFallbackRefreshedStamp[luiSlotNum] ~= passStamp then
            HideGameFallbackSlot(luiSlotNum, g_gameFallbackAbilityId[luiSlotNum])
        end
    end
end

--- Settings and other callers re-read the game remain once, then the update loop counts down from that end time.
function ActionBar.UpdateGameFallbackTimers(currentTimeMS)
    UpdateGameFallbackTimers(currentTimeMS, true, false)
end

-- -----------------------------------------------------------------------------
-- Updates all floating labels. Called every 100ms
---
--- @param currentTimeMS integer
function ActionBar.OnUpdate(currentTimeMS)
    if g_actionBarDisplayAlpha then
        local alpha = g_actionBarDisplayAlpha
        if ActionBar.IsAutomaticAbilityBarSetting() then
            local backbarContainer = Backbar.GetContainer()
            if backbarContainer and backbarContainer.GetAlpha and backbarContainer.SetAlpha then
                if zo_abs(backbarContainer:GetAlpha() - alpha) > 0.001 then
                    backbarContainer:SetAlpha(alpha)
                end
            end
        else
            local actionBar = GetActionBarControl()
            if actionBar and actionBar.GetAlpha and actionBar.SetAlpha then
                if zo_abs(actionBar:GetAlpha() - alpha) > 0.001 then
                    actionBar:SetAlpha(alpha)
                end
            end
        end
    end

    BeginLiveLuiRemainStamp()

    -- Procs
    for highlightAbilityId, effectEndTimeMs in LuaFunctions.pairs(g_triggeredSlotsRemain) do
        local remain = effectEndTimeMs - currentTimeMS
        local frontSlotNum = g_triggeredSlotsFront[highlightAbilityId]
        local backSlotNum = g_triggeredSlotsBack[highlightAbilityId]
        local frontAnim = frontSlotNum and g_uiProcAnimation[frontSlotNum]
        local backAnim = backSlotNum and g_uiProcAnimation[backSlotNum]
        -- If duration reaches 0 then remove effect
        if effectEndTimeMs < currentTimeMS then
            if frontAnim then
                frontAnim:Stop()
            end
            if backAnim then
                backAnim:Stop()
            end
            g_triggeredSlotsRemain[highlightAbilityId] = nil
        else
            MarkSlotHasLiveLuiRemain(frontSlotNum)
            MarkSlotHasLiveLuiRemain(backSlotNum)
        end
        -- Update Label (FRONT)(BACK)
        if ActionBar.SV.BarShowLabel and remain then
            if frontAnim then
                frontAnim.procLoopTexture.label:SetText(SetBarRemainLabel(remain, highlightAbilityId))
            end
            if backAnim then
                backAnim.procLoopTexture.label:SetText(SetBarRemainLabel(remain, highlightAbilityId))
            end
        end
    end
    -- Ability Highlight
    for highlightAbilityId, effectEndTimeMs in LuaFunctions.pairs(g_toggledSlotsRemain) do
        local remain = effectEndTimeMs - currentTimeMS
        local frontSlotNum = g_toggledSlotsFront[highlightAbilityId]
        local backSlotNum = g_toggledSlotsBack[highlightAbilityId]
        local frontToggleControl = frontSlotNum and GetCustomToggleControl(frontSlotNum)
        local backToggleControl = backSlotNum and GetCustomToggleControl(backSlotNum)
        -- Update Label (FRONT)
        if effectEndTimeMs < currentTimeMS then
            if  (g_barCombatStackNoExpire[highlightAbilityId] or IsGrimFocusTrack(highlightAbilityId))
            and g_toggledSlotsStack[highlightAbilityId] and g_toggledSlotsStack[highlightAbilityId] > 0 then
                g_toggledSlotsRemain[highlightAbilityId] = currentTimeMS + BAR_COMBAT_STACK_PLACEHOLDER_REMAIN_MS
                MarkSlotHasLiveLuiRemain(frontSlotNum)
                MarkSlotHasLiveLuiRemain(backSlotNum)
            else
                if frontToggleControl then
                    ActionBar.HideSlot(frontSlotNum, highlightAbilityId)
                end
                if backToggleControl then
                    ActionBar.HideSlot(backSlotNum, highlightAbilityId)
                end
                g_toggledSlotsRemain[highlightAbilityId] = nil
                g_toggledSlotsStack[highlightAbilityId] = nil
            end
        else
            MarkSlotHasLiveLuiRemain(frontSlotNum)
            MarkSlotHasLiveLuiRemain(backSlotNum)
        end
        -- Update Label (BACK)
        if ActionBar.SV.BarShowLabel and remain then
            if frontToggleControl then
                frontToggleControl.label:SetText(SetBarRemainLabel(remain, highlightAbilityId))
            end
            if backToggleControl then
                backToggleControl.label:SetText(SetBarRemainLabel(remain, highlightAbilityId))
            end
        end
    end

    UpdateGameFallbackTimers(currentTimeMS, nil, true)

    -- Quickslot cooldown
    if ActionBar.SV.PotionTimerShow then
        local slotIndex = GetCurrentQuickslot()
        local remain, duration, _ = GetSlotCooldownInfo(slotIndex, HOTBAR_CATEGORY_QUICKSLOT_WHEEL)
        local label = uiQuickSlot.label
        local timeColours = uiQuickSlot.timeColours
        if duration > 5000 then
            label:SetHidden(false)
            if not ActionBar.SV.PotionTimerColor then
                label:SetColor(1, 1, 1, 1)
            else
                local color = uiQuickSlot.colour
                local r, g, b, a = color[1], color[2], color[3], color[4]
                for i = #timeColours, 1, -1 do
                    if remain < timeColours[i].remain then
                        color = timeColours[i].colour
                        break
                    end
                end
                label:SetColor(r, g, b, a)
            end
            local text
            if remain > 86400000 then
                text = GameFunctions.zo_floor(remain / 86400000) .. " d"
            elseif remain > 6000000 then
                text = GameFunctions.zo_floor(remain / 3600000) .. "h"
            elseif remain > 600000 then
                text = GameFunctions.zo_floor(remain / 60000) .. "m"
            elseif remain > 60000 then
                local minutesPart = GameFunctions.zo_floor(remain / 60000)
                local secondsPart = remain * 0.001 - 60 * minutesPart
                text = minutesPart .. ":" .. LuaFunctions.string_format("%.2d", secondsPart)
            else
                text = LuaFunctions.string_format(ActionBar.SV.PotionTimerMillis and "%.1f" or "%.1d", 0.001 * remain)
            end
            label:SetText(text)
        else
            label:SetHidden(true)
        end
    end

    -- Hide Ultimate generation texture if it is time to do so
    if ActionBar.SV.UltimateGeneration then
        if not uiUltimate.Texture:IsHidden() and uiUltimate.FadeTime < currentTimeMS then
            uiUltimate.Texture:SetHidden(true)
        end
    end
end

-- -----------------------------------------------------------------------------
--- @param actionSlotIndex number
function ActionBar.OnAbilityUsed(actionSlotIndex)
    if not ActionBar.SV.ShowToggled then
        return
    end
    local slottedAbilityId = GetSlotTrueBoundId(actionSlotIndex, g_hotbarCategory)
    local spendAllTrack = g_barStackSpendAllOnCast[slottedAbilityId]
    if spendAllTrack then
        ClearBarHighlightCombatStacks(spendAllTrack)
        return
    end
    local combatTrackAbilityId = g_barConsumeStackOnCast[slottedAbilityId]
    if combatTrackAbilityId and (g_toggledSlotsFront[combatTrackAbilityId] or g_toggledSlotsBack[combatTrackAbilityId]
        or g_toggledSlotsFront[slottedAbilityId] or g_toggledSlotsBack[slottedAbilityId]) then
        if g_toggledSlotsStack[combatTrackAbilityId] or g_toggledSlotsStack[slottedAbilityId] then
            DecrementBarHighlightCombatStack(combatTrackAbilityId)
        end
    end
end

-- -----------------------------------------------------------------------------
---
--- @param fontNameKey string
--- @param fontStyleKey string
--- @param fontSizeKey string
--- @param defaultFontStyle integer
--- @param defaultFontSize integer
--- @return string
local function buildModuleFontString(fontNameKey, fontStyleKey, fontSizeKey, defaultFontStyle, defaultFontSize)
    local fontStyle = ActionBar.SV[fontStyleKey] or defaultFontStyle
    local fontSize = (ActionBar.SV[fontSizeKey] and ActionBar.SV[fontSizeKey] > 0) and ActionBar.SV[fontSizeKey] or defaultFontSize
    return LUIE.Font.Resolve(ActionBar.SV[fontNameKey], fontSize, fontStyle)
end

-- -----------------------------------------------------------------------------
-- Updates local variables with new font.
--- Applies SV font settings to bar, quickslot, ultimate, and castbar labels.
function ActionBar.ApplyFont()
    if not ActionBar.Enabled then
        return
    end

    g_barFont = buildModuleFontString("BarFontFace", "BarFontStyle", "BarFontSize", FONT_STYLE_OUTLINE, 17)
    for slotNum, _ in LuaFunctions.pairs(g_uiProcAnimation) do
        g_uiProcAnimation[slotNum].procLoopTexture.label:SetFont(g_barFont)
    end
    for slotNum, _ in LuaFunctions.pairs(g_uiCustomToggle) do
        if g_uiCustomToggle[slotNum] ~= true then
            g_uiCustomToggle[slotNum].label:SetFont(g_barFont)
            g_uiCustomToggle[slotNum].stack:SetFont(g_barFont)
        end
    end

    g_potionFont = buildModuleFontString("PotionTimerFontFace", "PotionTimerFontStyle", "PotionTimerFontSize", FONT_STYLE_OUTLINE, 17)
    if uiQuickSlot.label then
        uiQuickSlot.label:SetFont(g_potionFont)
    end

    g_ultimateFont = buildModuleFontString("UltimateFontFace", "UltimateFontStyle", "UltimateFontSize", FONT_STYLE_OUTLINE, 17)
    if uiUltimate.LabelPct then
        uiUltimate.LabelPct:SetFont(g_ultimateFont)
    end
    if uiUltimate.LabelVal then
        uiUltimate.LabelVal:SetFont("$(BOLD_FONT)|16|soft-shadow-thick")
    end

    g_companionUltimateFont = buildModuleFontString("CompanionUltimateFontFace", "CompanionUltimateFontStyle", "CompanionUltimateFontSize", FONT_STYLE_OUTLINE, 17)
    if uiCompanionUltimate.LabelPct then
        uiCompanionUltimate.LabelPct:SetFont(g_companionUltimateFont)
    end

    CastBar.ApplyFont(buildModuleFontString("CastBarFontFace", "CastBarFontStyle", "CastBarFontSize", FONT_STYLE_SOFT_SHADOW_THIN, 16))
end

-- -----------------------------------------------------------------------------
-- Updates Proc Sound - called on initialization and menu changes
--- Sets proc sound from SV; optionally plays it if menu is provided.
--- @param previewMenuContext table? If set, plays the sound for preview.
function ActionBar.ApplyProcSound(previewMenuContext)
    local barProcSound = LUIE.Sounds[ActionBar.SV.ProcSoundName]
    if not barProcSound or barProcSound == "" then
        ChatOutput:Print(GameFunctions.GetString(LUIE_STRING_ERROR_SOUND), true)
        barProcSound = "DeathRecap_KillingBlowShown"
    end

    g_ProcSound = barProcSound

    if previewMenuContext then
        GameFunctions.PlaySound(g_ProcSound)
    end
end

-- -----------------------------------------------------------------------------
-- Resets the ultimate labels on menu option change
--- Re-anchors ultimate percent label using SV UltimateLabelPosition.
function ActionBar.ResetUltimateLabel()
    uiUltimate.LabelPct:ClearAnchors()
    local ActionButton8 = GameFunctions.ZO_ActionBar_GetButton(GameConstants.ACTION_BAR_ULTIMATE_SLOT_INDEX + 1)
    local ultimateActionButtonSlot = ActionButton8 and ActionButton8.slot
    uiUltimate.LabelPct:SetAnchor(GameConstants.TOPLEFT, ultimateActionButtonSlot)
    uiUltimate.LabelPct:SetAnchor(GameConstants.BOTTOMRIGHT, ultimateActionButtonSlot, nil, 0, -ActionBar.SV.UltimateLabelPosition)
end

-- -----------------------------------------------------------------------------
--- Creates companion ultimate overlay labels on first use (after CompanionUltimateButton exists).
function ActionBar.CreateCompanionUltimateLabels()
    if g_companionUltimateLabelsCreated then
        return
    end
    if not ActionBar.SV.CompanionUltimateLabelEnabled and not ActionBar.SV.CompanionUltimatePctEnabled then
        return
    end
    local companionBtn = GameFunctions.ZO_ActionBar_GetButton(g_ultimateSlot, GameConstants.HOTBAR_CATEGORY_COMPANION)
    local companionButton = companionBtn and companionBtn.button
    if not companionButton then
        return
    end

    local ultimateValueLabel = companionButton:CreateControl("$(parent)LUIECompanionLabelVal", GameConstants.CT_LABEL)
    ultimateValueLabel:SetAnchor(BOTTOM, companionButton, TOP, 0, -3)
    ultimateValueLabel:SetFont("$(BOLD_FONT)|16|soft-shadow-thick")
    ultimateValueLabel:SetHorizontalAlignment(TEXT_ALIGN_LEFT)
    ultimateValueLabel:SetVerticalAlignment(TEXT_ALIGN_TOP)
    ultimateValueLabel:SetWrapMode(GameConstants.TEXT_WRAP_MODE_ELLIPSIS)
    ultimateValueLabel:SetHidden(not ActionBar.SV.CompanionUltimateLabelEnabled)
    uiCompanionUltimate.LabelVal = ultimateValueLabel

    local ultimatePctLabel = companionButton:CreateControl("$(parent)LUIECompanionLabelPct", GameConstants.CT_LABEL)
    ultimatePctLabel:SetFont(g_companionUltimateFont or LUIE.Font.GetDefaultFont())
    ultimatePctLabel:SetHorizontalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    ultimatePctLabel:SetVerticalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    ultimatePctLabel:SetWrapMode(GameConstants.TEXT_WRAP_MODE_ELLIPSIS)
    ultimatePctLabel:SetAnchor(GameConstants.TOPLEFT, companionButton)
    ultimatePctLabel:SetAnchor(GameConstants.BOTTOMRIGHT, companionButton, nil, 0, -ActionBar.SV.CompanionUltimateLabelPosition)
    ultimatePctLabel:SetColor(unpack(ActionBar.SV.CompanionUltimateColorDefault))
    ultimatePctLabel:SetDrawLayer(DL_OVERLAY)
    ultimatePctLabel:SetDrawTier(GameConstants.DT_HIGH)
    ultimatePctLabel:SetHidden(not ActionBar.SV.CompanionUltimatePctEnabled)
    uiCompanionUltimate.LabelPct = ultimatePctLabel

    g_companionUltimateLabelsCreated = true
    ActionBar.ApplyFont()
    ActionBar.ResetCompanionUltimateLabel()
end

--- Re-anchors companion ultimate percent label using SV CompanionUltimateLabelPosition.
function ActionBar.ResetCompanionUltimateLabel()
    if not uiCompanionUltimate.LabelPct then
        return
    end
    uiCompanionUltimate.LabelPct:ClearAnchors()
    local companionBtn = GameFunctions.ZO_ActionBar_GetButton(g_ultimateSlot, GameConstants.HOTBAR_CATEGORY_COMPANION)
    local companionSlot = companionBtn and companionBtn.slot
    if not companionSlot then
        return
    end
    uiCompanionUltimate.LabelPct:SetAnchor(GameConstants.TOPLEFT, companionSlot)
    uiCompanionUltimate.LabelPct:SetAnchor(GameConstants.BOTTOMRIGHT, companionSlot, nil, 0, -ActionBar.SV.CompanionUltimateLabelPosition)
end

--- Refreshes companion ultimate slot label (cost, percentage) from companion power and slot ability.
--- @param optionalCurrentPower number|nil Current ultimate value; if nil, read from API.
function ActionBar.UpdateCompanionUltimateLabel(optionalCurrentPower)
    if not ActionBar.SV.CompanionUltimateLabelEnabled and not ActionBar.SV.CompanionUltimatePctEnabled then
        if uiCompanionUltimate.LabelVal then
            uiCompanionUltimate.LabelVal:SetHidden(true)
        end
        if uiCompanionUltimate.LabelPct then
            uiCompanionUltimate.LabelPct:SetHidden(true)
        end
        return
    end
    ActionBar.CreateCompanionUltimateLabels()
    if not uiCompanionUltimate.LabelVal and not uiCompanionUltimate.LabelPct then
        return
    end
    local isCompanionActive = ShouldShowCompanionUltimateButton()
    if not isCompanionActive then
        if uiCompanionUltimate.LabelVal then
            uiCompanionUltimate.LabelVal:SetHidden(true)
        end
        if uiCompanionUltimate.LabelPct then
            uiCompanionUltimate.LabelPct:SetHidden(true)
        end
        return
    end

    local current = optionalCurrentPower
    if current == nil then
        current = GetUnitPower("companion", GameConstants.COMBAT_MECHANIC_FLAGS_ULTIMATE)
    end
    local maxCost = GetSlotAbilityCost(g_ultimateSlot, GameConstants.COMBAT_MECHANIC_FLAGS_ULTIMATE, GameConstants.HOTBAR_CATEGORY_COMPANION)

    if maxCost <= 0 or not IsSlotUsed(g_ultimateSlot, GameConstants.HOTBAR_CATEGORY_COMPANION) then
        if uiCompanionUltimate.LabelVal then
            uiCompanionUltimate.LabelVal:SetHidden(true)
        end
        if uiCompanionUltimate.LabelPct then
            uiCompanionUltimate.LabelPct:SetHidden(true)
        end
        return
    end

    local ultimatePercent = GameFunctions.zo_floor((current / maxCost) * 100)
    if ultimatePercent > 100 then
        ultimatePercent = 100
    end

    local settings = ActionBar.SV
    if uiCompanionUltimate.LabelVal and settings.CompanionUltimateLabelEnabled then
        uiCompanionUltimate.LabelVal:SetText(current .. "/" .. maxCost)
        local hideVal = settings.CompanionUltimateHideFull and current >= maxCost
        uiCompanionUltimate.LabelVal:SetHidden(hideVal)
    end

    if uiCompanionUltimate.LabelPct and settings.CompanionUltimatePctEnabled then
        local colourRow = settings.CompanionUltimateColor50
        if ultimatePercent >= 100 then
            colourRow = settings.CompanionUltimateColor100
        elseif ultimatePercent >= 80 then
            colourRow = settings.CompanionUltimateColor80
        end
        uiCompanionUltimate.LabelPct:SetColor(unpack(colourRow))
        uiCompanionUltimate.LabelPct:SetText(ultimatePercent .. "%")
        local hidePct = settings.CompanionUltimateHideFull and current >= maxCost
        uiCompanionUltimate.LabelPct:SetHidden(hidePct)
    end
end

--- Companion ultimate power path only (see `REGISTER_FILTER_UNIT_TAG` / `REGISTER_FILTER_POWER_TYPE` on CompanionPower).
--- @param _unitTag string Filtered to `"companion"`.
--- @param _powerIndex luaindex?
--- @param _powerType CombatMechanicFlags Filtered to ultimate.
--- @param powerValue integer
--- @param powerMax integer
--- @param _powerEffectiveMax integer
function ActionBar.OnPowerUpdateCompanion(_unitTag, _powerIndex, _powerType, powerValue, powerMax, _powerEffectiveMax)
    uiCompanionUltimate.NotFull = (powerValue < powerMax)
    ActionBar.UpdateCompanionUltimateLabel(powerValue)
end

--- @param newState CompanionState
function ActionBar.OnActiveCompanionStateChanged(newState)
    RefreshCompanionQuickslotAnchors()
    local active = newState == COMPANION_STATE_ACTIVE
    if active then
        if uiCompanionUltimate.LabelVal and ActionBar.SV.CompanionUltimateLabelEnabled then
            uiCompanionUltimate.LabelVal:SetHidden(false)
        end
        if uiCompanionUltimate.LabelPct and ActionBar.SV.CompanionUltimatePctEnabled then
            uiCompanionUltimate.LabelPct:SetHidden(false)
        end
        ActionBar.UpdateCompanionUltimateLabel()
    else
        if uiCompanionUltimate.LabelVal then
            uiCompanionUltimate.LabelVal:SetHidden(true)
        end
        if uiCompanionUltimate.LabelPct then
            uiCompanionUltimate.LabelPct:SetHidden(true)
        end
    end
end

-- -----------------------------------------------------------------------------
-- Resets bar labels on menu option change
--- Clears and re-anchors all bar highlight labels (proc + toggle) per SV BarLabelPosition.
function ActionBar.ResetBarLabel()
    for slotNum, _ in LuaFunctions.pairs(g_uiProcAnimation) do
        g_uiProcAnimation[slotNum].procLoopTexture.label:SetText("")
    end

    for slotNum, _ in LuaFunctions.pairs(g_uiCustomToggle) do
        if g_uiCustomToggle[slotNum] ~= true then
            g_uiCustomToggle[slotNum].label:SetText("")
        end
    end

    for i = BAR_INDEX_START, BAR_INDEX_END do
        -- Clear base action bars
        local actionButton = GameFunctions.ZO_ActionBar_GetButton(i)
        local actionButtonSlot = actionButton and actionButton.slot
        local customToggleControl = GetCustomToggleControl(i)
        if customToggleControl then
            customToggleControl.label:ClearAnchors()
            customToggleControl.label:SetAnchor(GameConstants.TOPLEFT, actionButtonSlot)
            customToggleControl.label:SetAnchor(GameConstants.BOTTOMRIGHT, actionButtonSlot, nil, 0, -ActionBar.SV.BarLabelPosition)
        elseif g_uiProcAnimation[i] then
            g_uiProcAnimation[i].procLoopTexture.label:ClearAnchors()
            g_uiProcAnimation[i].procLoopTexture.label:SetAnchor(GameConstants.TOPLEFT, actionButtonSlot)
            g_uiProcAnimation[i].procLoopTexture.label:SetAnchor(GameConstants.BOTTOMRIGHT, actionButtonSlot, nil, 0, -ActionBar.SV.BarLabelPosition)
        end

        local backIndex = i + BACKBAR_INDEX_OFFSET
        local actionButtonBB = Backbar.GetButton(backIndex)
        local backbarCustomToggleControl = GetCustomToggleControl(backIndex)
        if backbarCustomToggleControl then
            backbarCustomToggleControl.label:ClearAnchors()
            backbarCustomToggleControl.label:SetAnchor(GameConstants.TOPLEFT, actionButtonBB.slot)
            backbarCustomToggleControl.label:SetAnchor(GameConstants.BOTTOMRIGHT, actionButtonBB.slot, nil, 0, -ActionBar.SV.BarLabelPosition)
        elseif g_uiProcAnimation[backIndex] then
            g_uiProcAnimation[backIndex].procLoopTexture.label:ClearAnchors()
            g_uiProcAnimation[backIndex].procLoopTexture.label:SetAnchor(GameConstants.TOPLEFT, actionButtonBB.slot)
            g_uiProcAnimation[backIndex].procLoopTexture.label:SetAnchor(GameConstants.BOTTOMRIGHT, actionButtonBB.slot, nil, 0, -ActionBar.SV.BarLabelPosition)
        end
    end
end

-- -----------------------------------------------------------------------------
-- Resets Potion Timer label - called on initialization and menu changes
--- Re-anchors quickslot timer label using SV PotionTimerLabelPosition.
function ActionBar.ResetPotionTimerLabel()
    local QSB = ACTION_BAR:GetNamedChild("QuickslotButtonButton")
    uiQuickSlot.label:ClearAnchors()
    uiQuickSlot.label:SetAnchor(GameConstants.TOPLEFT, QSB)
    uiQuickSlot.label:SetAnchor(GameConstants.BOTTOMRIGHT, QSB, nil, 0, -ActionBar.SV.PotionTimerLabelPosition)
end

-- -----------------------------------------------------------------------------
-- Runs on the EVENT_TARGET_CHANGE listener.
-- This handler fires every time the someone target changes.
-- This function is needed in case the player teleports via Way Shrine
--- Refreshes bar highlight on reticle target when player becomes the target (e.g. wayshrine).
--- @param unitTag string
function ActionBar.OnTargetChange(unitTag)
    if unitTag ~= "player" then
        return
    end
    ActionBar.OnReticleTargetChanged()
end

-- -----------------------------------------------------------------------------
-- Runs on the EVENT_RETICLE_HIDDEN_UPDATE listener.
-- This handler fires when the reticle visibility changes
--- Stores reticle hidden state for skipping bar highlight updates.
--- @param hidden boolean
function ActionBar.OnReticleHiddenUpdate(hidden)
    g_reticleHidden = hidden
end

-- -----------------------------------------------------------------------------
-- Runs on the EVENT_RETICLE_TARGET_CHANGED listener.
-- This handler fires every time the player's reticle target changes
--- Updates bar highlights when reticle target changes; hides/shows toggled slots and re-scans buffs.
function ActionBar.OnReticleTargetChanged()
    -- Skip processing if reticle is hidden
    if g_reticleHidden then
        return
    end

    local unitTag = "reticleover"

    for highlightAbilityId, _effectEndTimeMs in LuaFunctions.pairs(g_toggledSlotsRemain) do
        if ((g_toggledSlotsFront[highlightAbilityId] and g_uiCustomToggle[g_toggledSlotsFront[highlightAbilityId]]) or (g_toggledSlotsBack[highlightAbilityId] and g_uiCustomToggle[g_toggledSlotsBack[highlightAbilityId]])) and not (g_toggledSlotsPlayer[highlightAbilityId] or g_barNoRemove[highlightAbilityId]) then
            if g_toggledSlotsFront[highlightAbilityId] and g_uiCustomToggle[g_toggledSlotsFront[highlightAbilityId]] then
                local slotNum = g_toggledSlotsFront[highlightAbilityId]
                ActionBar.HideSlot(slotNum, highlightAbilityId)
            end
            if g_toggledSlotsBack[highlightAbilityId] and g_uiCustomToggle[g_toggledSlotsBack[highlightAbilityId]] then
                local slotNum = g_toggledSlotsBack[highlightAbilityId]
                ActionBar.HideSlot(slotNum, highlightAbilityId)
            end
            g_toggledSlotsRemain[highlightAbilityId] = nil
            g_toggledSlotsStack[highlightAbilityId] = nil
            if Effects.BarHighlightCheckOnFade[highlightAbilityId] then
                ActionBar.BarHighlightSwap(highlightAbilityId)
            end
        end
    end

    if GameFunctions.DoesUnitExist("reticleover") then
        -- Fill it again
        for i = 1, GameFunctions.GetNumBuffs(unitTag) do
            local unitName = GetRawUnitName(unitTag)
            local buffName, timeStarted, timeEnding, buffSlot, stackCount, iconFilename, buffType, effectType, abilityType, statusEffectType, abilityId, canClickOff, castByPlayer
            buffName, timeStarted, timeEnding, buffSlot, stackCount, iconFilename, buffType, effectType, abilityType, statusEffectType, abilityId, canClickOff, castByPlayer = GetUnitBuffInfo(unitTag, i)
            -- Convert boolean to number value if cast by player
            if castByPlayer == true then
                castByPlayer = 1
            else
                castByPlayer = 5
            end
            if not IsUnitDead(unitTag) then
                ActionBar.OnEffectChanged(
                    EFFECT_RESULT_UPDATED,
                    buffSlot,
                    buffName,
                    unitTag,
                    timeStarted,
                    timeEnding,
                    stackCount,
                    iconFilename,
                    buffType,
                    effectType,
                    abilityType,
                    statusEffectType,
                    unitName,
                    0,
                    abilityId,
                    castByPlayer,
                    false,
                    nil)
            end
        end
    end
end

-- -----------------------------------------------------------------------------
---
-- When the primary tracked effect fades, iterate over unit buffs to see if another buff is present.
-- If found, send a dummy EFFECT_RESULT_GAINED event using that buff's duration/stack info but the original ability's id.
-- This allows bar highlights to "swap" to an alternative buff (e.g. Minor Maim from Grave Grasp vs Ghostly Embrace).
--
--- @param abilityId integer The original ability id (key into BarHighlightCheckOnFade).
--
-- Priority system: id1 > id2 > id3. First match wins. Each id may use a different unitTag via id2Tag/id3Tag.
-- castByPlayer must be true: when two instances of the same buff exist (one player-cast, one not), we only highlight our own.
--
-- Paths:
--   1. duration > 0: duration and durationMod are ability IDs. GetUpdatedAbilityDuration(id) returns ms; we use duration_ms - durationMod_ms for the synthetic aura.
--   2. id1/id2/id3: Scan buffs on unitTag (or id2Tag/id3Tag overrides), find first match, fire event.
function ActionBar.BarHighlightSwap(abilityId)
    local fadeCheckConfig = Effects.BarHighlightCheckOnFade[abilityId]
    if not fadeCheckConfig then return end

    local unitTag = fadeCheckConfig.unitTag
    if not GameFunctions.DoesUnitExist(unitTag) then return end

    -- Path 1: Fake duration. duration and durationMod are ability IDs; GetUpdatedAbilityDuration returns ms. Result: duration_ms - durationMod_ms.
    local duration = fadeCheckConfig.duration or 0
    local durationMod = fadeCheckConfig.durationMod or 0
    if duration > 0 then
        local fakeDuration = GetUpdatedAbilityDuration(duration) - GetUpdatedAbilityDuration(durationMod)
        local timeStarted = GetGameTimeSeconds()
        local timeEnding = timeStarted + (fakeDuration * 0.001)
        ActionBar.OnEffectChanged(GameConstants.EFFECT_RESULT_GAINED, nil, nil, unitTag, timeStarted, timeEnding, 0, nil, nil, 1, ABILITY_TYPE_BONUS, 0, nil, nil, abilityId, 1, true, nil)
        return
    end

    -- Path 2: Buff scan. Build priority-ordered checks: { id, tag } per fallback.
    -- id1 uses unitTag; id2 uses id2Tag if set, else unitTag; id3 uses id3Tag if set, else current tag.
    local checks = {}
    local fallbackAbilityId1 = fadeCheckConfig.id1 or 0
    local fallbackAbilityId2 = fadeCheckConfig.id2 or 0
    local fallbackAbilityId3 = fadeCheckConfig.id3 or 0
    if fallbackAbilityId1 ~= 0 then checks[#checks + 1] = { abilityId = fallbackAbilityId1, unitTag = unitTag } end
    if fallbackAbilityId2 ~= 0 then
        unitTag = fadeCheckConfig.id2Tag or unitTag
        checks[#checks + 1] = { abilityId = fallbackAbilityId2, unitTag = unitTag }
    end
    if fallbackAbilityId3 ~= 0 then
        unitTag = fadeCheckConfig.id3Tag or unitTag
        checks[#checks + 1] = { abilityId = fallbackAbilityId3, unitTag = unitTag }
    end

    for _, buffCheck in LuaFunctions.ipairs(checks) do
        for i = 1, GameFunctions.GetNumBuffs(buffCheck.unitTag) do
            local buffName, timeStarted, timeEnding, buffSlot, stackCount, iconFilename, buffType, effectType, abilityType, statusEffectType, abilityIdNew, canClickOff, castByPlayer = GetUnitBuffInfo(buffCheck.unitTag, i)
            if buffCheck.abilityId == abilityIdNew and castByPlayer then
                ActionBar.OnEffectChanged(GameConstants.EFFECT_RESULT_GAINED, nil, nil, buffCheck.unitTag, timeStarted, timeEnding, stackCount, nil, buffType, effectType, abilityType, statusEffectType, nil, nil, abilityId, GameConstants.COMBAT_UNIT_TYPE_PLAYER, true, nil)
                return
            end
        end
    end
end

--- Iterate over front and back toggled slots for abilityId; call slotCallback(slotNum) for each valid slot.
forEachToggledBarSlot = function (abilityId, slotCallback)
    local frontSlotNum = g_toggledSlotsFront[abilityId]
    local backSlotNum = g_toggledSlotsBack[abilityId]
    if frontSlotNum then
        slotCallback(frontSlotNum)
    end
    if backSlotNum then
        slotCallback(backSlotNum)
    end
end

local function GetSkullChargeSource(trackId)
    return Effects.BarHighlightSkullChargeSource and Effects.BarHighlightSkullChargeSource[trackId]
end

--- Necromancer skull: bar label capped by BarHighlightSkullChargeTrack (Flame/Ricochet 1�2, Venom 1�3). Proc at label max.
local function GetSkullDisplayStack(trackId, rawStack)
    if not rawStack or rawStack <= 0 then
        return nil
    end
    local labelMax = Effects.BarHighlightSkullChargeTrack and Effects.BarHighlightSkullChargeTrack[trackId]
    if not labelMax then
        return rawStack
    end
    if rawStack >= labelMax then
        return labelMax
    end
    return rawStack
end

local function StopSkullProcOnSlots(trackId)
    forEachToggledBarSlot(trackId, function (slotNum)
        local anim = g_uiProcAnimation[slotNum]
        if anim then
            anim:Stop()
        end
    end)
end

local function UpdateSkullProcState(trackId)
    local labelMax = Effects.BarHighlightSkullChargeTrack and Effects.BarHighlightSkullChargeTrack[trackId]
    if not labelMax or not ActionBar.SV.ShowTriggered then
        return
    end
    local stacks = g_toggledSlotsStack[trackId]
    forEachToggledBarSlot(trackId, function (slotNum)
        if stacks == labelMax then
            ActionBar.PlayProcAnimations(slotNum)
        else
            local anim = g_uiProcAnimation[slotNum]
            if anim then
                anim:Stop()
            end
        end
    end)
end

local function ClearSkullChargeStacks(trackId)
    g_toggledSlotsStack[trackId] = nil
    g_toggledSlotsRemain[trackId] = nil
    StopSkullProcOnSlots(trackId)
    HideToggledSlots(trackId)
    SetToggledStackLabels(trackId, nil)
end

local function ReadSkullChargeStackFromPlayerBuff(trackId)
    if not GameFunctions.DoesUnitExist("player") then
        return nil
    end
    for i = 1, GameFunctions.GetNumBuffs("player") do
        local _, _, _, _, stackCount, _, _, _, _, _, abilityIdNew, _, castByPlayer = GetUnitBuffInfo("player", i)
        if abilityIdNew == trackId and castByPlayer and stackCount and stackCount > 0 then
            return stackCount
        end
    end
    return nil
end

local function ApplySkullChargeStacks(trackId, rawStack)
    local displayStack = GetSkullDisplayStack(trackId, rawStack)
    if not displayStack then
        ClearSkullChargeStacks(trackId)
        return
    end
    g_toggledSlotsStack[trackId] = displayStack
    local currentTimeMs = GameFunctions.GetGameTimeMilliseconds()
    if g_barCombatStackNoExpire[trackId] then
        g_toggledSlotsRemain[trackId] = currentTimeMs + BAR_COMBAT_STACK_PLACEHOLDER_REMAIN_MS
    end
    if ActionBar.SV.ShowToggled then
        ShowToggledSlots(trackId, currentTimeMs)
        SetToggledStackLabels(trackId, displayStack)
        UpdateSkullProcState(trackId)
    end
end

--- Slotted bound id -> charge label when the game swaps the bar icon (charged morph ids).
local function TrySyncSkullChargeFromSlottedBound(boundAbilityId)
    local slottedDisplay = Effects.BarHighlightSkullSlottedDisplay and Effects.BarHighlightSkullSlottedDisplay[boundAbilityId]
    if not slottedDisplay or slottedDisplay <= 0 then
        return
    end
    local trackId = Effects.BarHighlightExtraId and Effects.BarHighlightExtraId[boundAbilityId]
    if not trackId or not (g_toggledSlotsFront[trackId] or g_toggledSlotsBack[trackId]) then
        return
    end
    ApplySkullChargeStacks(trackId, slottedDisplay)
end

--- Set stack label on all toggled slots for abilityId. textOrNil: number to display, or nil/0 for empty.
SetToggledStackLabels = function (abilityId, textOrNil)
    local display = GetSkullDisplayStack(abilityId, textOrNil) or textOrNil
    local stackLabelText = (display and display > 0) and tostring(display) or ""
    forEachToggledBarSlot(abilityId, function (slotNum)
        local customToggleControl = g_uiCustomToggle[slotNum]
        if customToggleControl and customToggleControl.stack then
            customToggleControl.stack:SetText(stackLabelText)
        end
    end)
end

--- Hide all toggled slots for abilityId.
HideToggledSlots = function (abilityId)
    forEachToggledBarSlot(abilityId, function (slotNum)
        ActionBar.HideSlot(slotNum, abilityId)
    end)
end

--- Show all toggled slots for abilityId.
ShowToggledSlots = function (abilityId, currentTime)
    if g_toggledSlotsFront[abilityId] then
        ActionBar.ShowSlot(g_toggledSlotsFront[abilityId], abilityId, currentTime, false)
    end
    if g_toggledSlotsBack[abilityId] then
        ActionBar.ShowSlot(g_toggledSlotsBack[abilityId], abilityId, currentTime, false)
    end
end

--- @param fn fun(slottedId: integer)
local function ForEachSlottedTauntOnBar(fn)
    for slottedId in LuaFunctions.pairs(g_barTauntSlotted) do
        if g_toggledSlotsFront[slottedId] or g_toggledSlotsBack[slottedId] then
            fn(slottedId)
        end
    end
end

--- Fan-out innate Taunt debuff (38254) to every slotted taunt highlight key.
--- @param endTime number
local function ApplyTauntDebuffToSlottedHighlights(endTime)
    if not ActionBar.SV.ShowToggled then
        return
    end
    local currentTime = GameFunctions.GetGameTimeMilliseconds()
    local newRemain = 1000 * endTime
    ForEachSlottedTauntOnBar(function (slottedId)
        g_toggledSlotsRemain[slottedId] = newRemain
        ShowToggledSlots(slottedId, currentTime)
    end)
end

local function ClearTauntDebuffFromSlottedHighlights()
    ForEachSlottedTauntOnBar(function (slottedId)
        if g_toggledSlotsRemain[slottedId] then
            HideToggledSlots(slottedId)
            g_toggledSlotsRemain[slottedId] = nil
            g_toggledSlotsStack[slottedId] = nil
        end
    end)
    if g_barTauntDebuffId and g_toggledSlotsRemain[g_barTauntDebuffId] then
        HideToggledSlots(g_barTauntDebuffId)
        g_toggledSlotsRemain[g_barTauntDebuffId] = nil
        g_toggledSlotsStack[g_barTauntDebuffId] = nil
    end
end

--- Clear all stacks and stack highlight for combatTrack + slotted rows (Effects.BarHighlightStackSpendAllOnCast).
ClearBarHighlightCombatStacks = function (combatTrackAbilityId)
    g_toggledSlotsStack[combatTrackAbilityId] = nil
    g_toggledSlotsRemain[combatTrackAbilityId] = nil
    HideToggledSlots(combatTrackAbilityId)
    if ActionBar.SV.BarShowLabel then
        SetToggledStackLabels(combatTrackAbilityId, nil)
    end
    for slottedId, override in LuaFunctions.pairs(Effects.BarHighlightOverride) do
        if override.newId == combatTrackAbilityId then
            g_toggledSlotsStack[slottedId] = nil
            g_toggledSlotsRemain[slottedId] = nil
            HideToggledSlots(slottedId)
            if ActionBar.SV.BarShowLabel then
                SetToggledStackLabels(slottedId, nil)
            end
        end
    end
end

--- Decrement combatTrack stack buff (Effects.BarHighlightStackConsume) after slotted ability use.
DecrementBarHighlightCombatStack = function (combatTrackAbilityId)
    local stacks = g_toggledSlotsStack[combatTrackAbilityId]
    if not stacks or stacks <= 0 then
        return
    end
    stacks = stacks - 1
    g_toggledSlotsStack[combatTrackAbilityId] = stacks > 0 and stacks or nil

    local currentTimeMs = GameFunctions.GetGameTimeMilliseconds()
    if not g_toggledSlotsStack[combatTrackAbilityId] then
        g_toggledSlotsRemain[combatTrackAbilityId] = nil
        HideToggledSlots(combatTrackAbilityId)
    else
        ShowToggledSlots(combatTrackAbilityId, currentTimeMs)
    end
    if ActionBar.SV.BarShowLabel and g_barCombatStackMax[combatTrackAbilityId] then
        SetToggledStackLabels(combatTrackAbilityId, g_toggledSlotsStack[combatTrackAbilityId])
    end
    for slottedId, override in LuaFunctions.pairs(Effects.BarHighlightOverride) do
        if override.newId == combatTrackAbilityId then
            g_toggledSlotsStack[slottedId] = g_toggledSlotsStack[combatTrackAbilityId]
            if ActionBar.SV.BarShowLabel then
                SetToggledStackLabels(slottedId, g_toggledSlotsStack[slottedId])
            end
            if not g_toggledSlotsStack[slottedId] then
                HideToggledSlots(slottedId)
            else
                ShowToggledSlots(slottedId, currentTimeMs)
            end
        end
    end
end

--- @param trackId integer
--- @param unitTag string
--- @return integer|nil
local function ReadPlayerBuffStacksForTrack(trackId, unitTag)
    if unitTag ~= "player" or not GameFunctions.DoesUnitExist(unitTag) then
        return nil
    end
    for i = 1, GameFunctions.GetNumBuffs(unitTag) do
        local _, _, _, _, buffStacks, _, _, _, _, _, abilityIdNew, _, castByPlayer = GetUnitBuffInfo(unitTag, i)
        if abilityIdNew == trackId and castByPlayer and buffStacks and buffStacks > 0 then
            local maxStack = g_barCombatStackMax[trackId]
            if maxStack and buffStacks > maxStack then
                return maxStack
            end
            return buffStacks
        end
    end
    return nil
end

--- @param trackId integer
--- @param unitTag string
--- @param eventStackCount integer|nil
--- @return integer|nil
local function ResolveBarHighlightStacks(trackId, unitTag, eventStackCount)
    if Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[trackId] then
        return ReadPlayerBuffStacksForTrack(trackId, unitTag)
    end
    local buffStacks = ReadPlayerBuffStacksForTrack(trackId, unitTag)
    return buffStacks or eventStackCount
end

--- Grim Focus track buff (122585 etc.) has API duration 0; stacks live on the buff, not counter 61905 in combat log.
local function ApplyGrimFocusBarStacks(trackId, stackCount)
    if not (IsGrimFocusTrack(trackId) or Effects.BarHighlightReloadStackFromBuff[trackId]) then
        return
    end
    if Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[trackId] then
        stackCount = ReadPlayerBuffStacksForTrack(trackId, "player")
    elseif not stackCount or stackCount <= 0 then
        if GameFunctions.DoesUnitExist("player") then
            for i = 1, GameFunctions.GetNumBuffs("player") do
                local _, _, _, _, buffStacks, _, _, _, _, _, abilityIdNew, _, castByPlayer = GetUnitBuffInfo("player", i)
                if abilityIdNew == trackId and castByPlayer and buffStacks and buffStacks > 0 then
                    stackCount = buffStacks
                    break
                end
            end
        end
    end
    if not stackCount or stackCount <= 0 then
        return
    end
    local currentTimeMs = GameFunctions.GetGameTimeMilliseconds()
    g_toggledSlotsStack[trackId] = stackCount
    g_toggledSlotsRemain[trackId] = currentTimeMs + BAR_COMBAT_STACK_PLACEHOLDER_REMAIN_MS
    for slottedId in LuaFunctions.pairs(isStackBaseAbility) do
        local override = Effects.BarHighlightOverride[slottedId]
        if override and override.newId == trackId then
            g_toggledSlotsStack[slottedId] = stackCount
            local slotNum = g_toggledSlotsFront[slottedId] or g_toggledSlotsBack[slottedId]
            if ActionBar.SV.ShowToggled and slotNum then
                ActionBar.ShowSlot(slotNum, slottedId, currentTimeMs, false)
            end
            if ActionBar.SV.BarShowLabel and slotNum then
                SetToggledStackLabels(slottedId, stackCount)
            end
        end
    end
    if ActionBar.SV.ShowToggled and (g_toggledSlotsFront[trackId] or g_toggledSlotsBack[trackId]) then
        ShowToggledSlots(trackId, currentTimeMs)
        if ActionBar.SV.BarShowLabel then
            SetToggledStackLabels(trackId, stackCount)
        end
    end
end

--- Play proc sound at stack thresholds. Used by Grim Focus and Bound Armaments.
local function PlayProcSoundAtStacks(abilityId, stackCount)
    local thresholds = PROC_SOUND_THRESHOLDS[abilityId]
    if not thresholds or not ActionBar.SV.ShowTriggered or not ActionBar.SV.ProcEnableSound then return end
    if not g_boundArmamentsPlayed[abilityId] then
        g_boundArmamentsPlayed[abilityId] = {}
    end
    local t1, t2 = thresholds[1], thresholds[2]
    if (stackCount == t1 or stackCount == t2) and not g_boundArmamentsPlayed[abilityId][stackCount] then
        GameFunctions.PlaySound(g_ProcSound)
        GameFunctions.PlaySound(g_ProcSound)
        g_boundArmamentsPlayed[abilityId][stackCount] = true
    end
    if stackCount < t1 then
        g_boundArmamentsPlayed[abilityId][t1] = false
        g_boundArmamentsPlayed[abilityId][t2] = false
    elseif stackCount < t2 and stackCount > t1 then
        g_boundArmamentsPlayed[abilityId][t2] = false
    end
end

--- Try BarHighlightSwap if abilityId has a CheckOnFade config.
local function TryBarHighlightSwap(abilityId)
    if Effects.BarHighlightCheckOnFade[abilityId] then
        ActionBar.BarHighlightSwap(abilityId)
    end
end

--- Handle ground effect FADED: mine stack decrement, stack labels, HideSlot when stacks reach 0, or non-mine fade.
local function OnGroundEffectFaded(abilityId)
    if abilityId == 32958 then return end -- Ignore Shifting Standard
    local currentTime = GameFunctions.GetGameTimeMilliseconds()
    if g_protectAbilityRemoval[abilityId] and g_protectAbilityRemoval[abilityId] >= currentTime then return end

    if Effects.IsGroundMineAura[abilityId] or Effects.IsGroundMineStack[abilityId] then
        if not g_mineStacks[abilityId] then return end
        g_mineStacks[abilityId] = g_mineStacks[abilityId] - Effects.EffectGroundDisplay[abilityId].stackRemove

        if ActionBar.SV.BarShowLabel and not Effects.HideGroundMineStacks[abilityId] then
            SetToggledStackLabels(abilityId, g_mineStacks[abilityId] > 0 and g_mineStacks[abilityId] or nil)
        end

        if g_mineStacks[abilityId] == 0 and not g_mineNoTurnOff[abilityId] then
            if g_toggledSlotsRemain[abilityId] then HideToggledSlots(abilityId) end
            g_toggledSlotsRemain[abilityId] = nil
            g_toggledSlotsStack[abilityId] = nil
            TryBarHighlightSwap(abilityId)
        end
    else
        if g_barNoRemove[abilityId] then return end
        if g_toggledSlotsRemain[abilityId] then HideToggledSlots(abilityId) end
        g_toggledSlotsRemain[abilityId] = nil
        g_toggledSlotsStack[abilityId] = nil
    end
end

--- Handle ground effect GAINED: mine stack init, ShowSlot.
local function OnGroundEffectGained(abilityId, endTime, stackCount)
    if g_mineNoTurnOff[abilityId] then g_mineNoTurnOff[abilityId] = nil end
    local currentTime = GameFunctions.GetGameTimeMilliseconds()
    g_protectAbilityRemoval[abilityId] = currentTime + 150

    if Effects.IsGroundMineAura[abilityId] then
        g_mineStacks[abilityId] = Effects.EffectGroundDisplay[abilityId].stackReset
    elseif Effects.IsGroundMineStack[abilityId] then
        g_mineStacks[abilityId] = g_mineStacks[abilityId] and (g_mineStacks[abilityId] + Effects.EffectGroundDisplay[abilityId].stackRemove) or 1
        if g_mineStacks[abilityId] > Effects.EffectGroundDisplay[abilityId].stackReset then
            g_mineStacks[abilityId] = Effects.EffectGroundDisplay[abilityId].stackReset
        end
    end

    if ActionBar.SV.ShowToggled and (g_toggledSlotsFront[abilityId] or g_toggledSlotsBack[abilityId]) then
        g_toggledSlotsPlayer[abilityId] = true
        g_toggledSlotsRemain[abilityId] = 1000 * endTime
        g_toggledSlotsStack[abilityId] = stackCount
        ShowToggledSlots(abilityId, currentTime)
    end
end

local BAR_SLOTTED_MAJOR_CAP_TOLERANCE_MS = 1000

--- True when the player still has a player-cast buff with this ability id (shared majors refresh with FADE then GAIN).
local function PlayerStillHasCastBuff(unitTag, buffAbilityId)
    if not GameFunctions.DoesUnitExist(unitTag) then
        return false
    end
    for buffIndex = 1, GameFunctions.GetNumBuffs(unitTag) do
        local _, _, _, _, _, _, _, _, _, _, abilityIdOnBuff, _, castByPlayer = GetUnitBuffInfo(unitTag, buffIndex)
        if abilityIdOnBuff == buffAbilityId and castByPlayer then
            return true
        end
    end
    return false
end

--- Clear slotted bar timers tied to a shared Major/Minor display id (see Effects.BarHighlightSlottedMajorCap).
local function ClearSlottedMajorDisplayCap(majorDisplayAbilityId)
    local capTable = Effects.BarHighlightSlottedMajorCap and Effects.BarHighlightSlottedMajorCap[majorDisplayAbilityId]
    if not capTable then
        return
    end
    for slottedAbilityId in LuaFunctions.pairs(capTable) do
        if g_toggledSlotsRemain[slottedAbilityId] then
            g_toggledSlotsRemain[slottedAbilityId] = nil
            if not isStackBaseAbility[slottedAbilityId] then
                g_toggledSlotsStack[slottedAbilityId] = nil
            end
            HideToggledSlots(slottedAbilityId)
        end
    end
end

--- Apply player Major/Minor display buff time to slotted bar keys only when duration matches that skill's cap (blade.txt timings).
local function ApplySlottedMajorDisplayCap(majorDisplayAbilityId, unitTag, endTime)
    if unitTag ~= "player" or not ActionBar.SV.ShowToggled then
        return
    end
    local capTable = Effects.BarHighlightSlottedMajorCap and Effects.BarHighlightSlottedMajorCap[majorDisplayAbilityId]
    if not capTable then
        return
    end
    local remainEndMs = 1000 * endTime
    local currentTimeMs = GameFunctions.GetGameTimeMilliseconds()
    local incomingRemainMs = remainEndMs - currentTimeMs
    if incomingRemainMs <= 0 then
        return
    end
    for slottedAbilityId, capMs in LuaFunctions.pairs(capTable) do
        if incomingRemainMs <= capMs + BAR_SLOTTED_MAJOR_CAP_TOLERANCE_MS then
            if g_toggledSlotsFront[slottedAbilityId] or g_toggledSlotsBack[slottedAbilityId] then
                g_toggledSlotsRemain[slottedAbilityId] = remainEndMs
                ShowToggledSlots(slottedAbilityId, currentTimeMs)
            end
        end
    end
end

--- Handle non-ground effect FADED: Grim Focus stack clear, proc stop, toggle hide, BarHighlightSwap.
local function OnEffectFaded(abilityId)
    if isStackCounter[abilityId] then
        for stackBaseAbilityId in LuaFunctions.pairs(isStackBaseAbility) do
            local override = Effects.BarHighlightOverride[stackBaseAbilityId]
            if override and override.newId and IsGrimFocusTrack(override.newId) then
                ApplyGrimFocusBarStacks(override.newId, nil)
            end
        end
    elseif IsGrimFocusTrack(abilityId) then
        g_toggledSlotsStack[abilityId] = nil
        for slottedId in LuaFunctions.pairs(isStackBaseAbility) do
            local override = Effects.BarHighlightOverride[slottedId]
            if override and override.newId == abilityId then
                g_toggledSlotsStack[slottedId] = nil
            end
        end
    end

    if Effects.BarHighlightSlottedMajorCap and Effects.BarHighlightSlottedMajorCap[abilityId] then
        local majorDisplayAbilityId = abilityId
        zo_callLater(function ()
                         if not PlayerStillHasCastBuff("player", majorDisplayAbilityId) then
                             ClearSlottedMajorDisplayCap(majorDisplayAbilityId)
                         end
                     end, 0)
    end

    if g_barNoRemove[abilityId] then
        TryBarHighlightSwap(abilityId)
        return
    end

    if g_triggeredSlotsRemain[abilityId] then
        if g_triggeredSlotsFront[abilityId] and g_uiProcAnimation[g_triggeredSlotsFront[abilityId]] then
            g_uiProcAnimation[g_triggeredSlotsFront[abilityId]]:Stop()
        end
        if g_triggeredSlotsBack[abilityId] and g_uiProcAnimation[g_triggeredSlotsBack[abilityId]] then
            g_uiProcAnimation[g_triggeredSlotsBack[abilityId]]:Stop()
        end
        local backSlotNum = g_triggeredSlotsBack[abilityId]
        if backSlotNum then
            Backbar.UpdateActivationHighlight(backSlotNum)
        end
        g_triggeredSlotsRemain[abilityId] = nil
    end

    if g_toggledSlotsRemain[abilityId] then
        HideToggledSlots(abilityId)
        g_toggledSlotsRemain[abilityId] = nil
        if not isStackBaseAbility[abilityId] then g_toggledSlotsStack[abilityId] = nil end
    end

    TryBarHighlightSwap(abilityId)
end

--- Handle non-ground effect GAINED: proc sound, proc animation, ShowSlot, Grim Focus stack labels.
local function OnEffectGained(abilityId, unitTag, endTime, stackCount, changeType, passThrough)
    if not Effects.IsGrimFocus[abilityId] then
        PlayProcSoundAtStacks(abilityId, stackCount)
    end

    if g_triggeredSlotsFront[abilityId] or g_triggeredSlotsBack[abilityId] then
        if ActionBar.SV.ShowTriggered then
            local currentTime = GameFunctions.GetGameTimeMilliseconds()
            if ActionBar.SV.ProcEnableSound and unitTag == "player" and g_triggeredSlotsFront[abilityId] then
                if abilityId == 46327 and changeType == GameConstants.EFFECT_RESULT_GAINED then
                    GameFunctions.PlaySound(g_ProcSound)
                    GameFunctions.PlaySound(g_ProcSound)
                else
                    GameFunctions.PlaySound(g_ProcSound)
                    GameFunctions.PlaySound(g_ProcSound)
                end
            end
            g_triggeredSlotsRemain[abilityId] = 1000 * endTime
            local remain = g_triggeredSlotsRemain[abilityId] - currentTime
            if g_triggeredSlotsFront[abilityId] then
                ActionBar.PlayProcAnimations(g_triggeredSlotsFront[abilityId])
                if ActionBar.SV.BarShowLabel and g_uiProcAnimation[g_triggeredSlotsFront[abilityId]] then
                    g_uiProcAnimation[g_triggeredSlotsFront[abilityId]].procLoopTexture.label:SetText(FormatDurationSeconds(remain))
                end
            end
            if g_triggeredSlotsBack[abilityId] then
                ActionBar.PlayProcAnimations(g_triggeredSlotsBack[abilityId])
                if ActionBar.SV.BarShowLabel and g_uiProcAnimation[g_triggeredSlotsBack[abilityId]] then
                    g_uiProcAnimation[g_triggeredSlotsBack[abilityId]].procLoopTexture.label:SetText(FormatDurationSeconds(remain))
                end
            end
        end
    end

    if g_toggledSlotsFront[abilityId] or g_toggledSlotsBack[abilityId] then
        if ActionBar.SV.ShowToggled then
            local maxStack = g_barCombatStackMax[abilityId]
            if maxStack then
                if Effects.BarHighlightSkullChargeTrack and Effects.BarHighlightSkullChargeTrack[abilityId] then
                    local skullSource = GetSkullChargeSource(abilityId)
                    if stackCount and stackCount > 0 then
                        ApplySkullChargeStacks(abilityId, stackCount)
                    elseif skullSource == "trackBuff" and (passThrough or (changeType == GameConstants.EFFECT_RESULT_GAINED and unitTag == "player")) then
                        local buffStacks = ReadSkullChargeStackFromPlayerBuff(abilityId)
                        if buffStacks and buffStacks > 0 then
                            ApplySkullChargeStacks(abilityId, buffStacks)
                        else
                            local keepStacks = g_toggledSlotsStack[abilityId] and g_toggledSlotsStack[abilityId] > 0
                            if keepStacks then
                                ShowToggledSlots(abilityId, GameFunctions.GetGameTimeMilliseconds())
                                UpdateSkullProcState(abilityId)
                            end
                        end
                    elseif stackCount == 0 then
                        local zeroMode = g_barCombatStackZeroEffect[abilityId]
                        if zeroMode == "clear" then
                            ClearSkullChargeStacks(abilityId)
                        else
                            local keepStacks = g_toggledSlotsStack[abilityId] and g_toggledSlotsStack[abilityId] > 0
                            if keepStacks then
                                ShowToggledSlots(abilityId, GameFunctions.GetGameTimeMilliseconds())
                                UpdateSkullProcState(abilityId)
                            end
                        end
                    end
                elseif stackCount == 0 then
                    local zeroMode = g_barCombatStackZeroEffect[abilityId]
                    local keepStacks = g_toggledSlotsStack[abilityId] and g_toggledSlotsStack[abilityId] > 0
                    if zeroMode == "keep" and (g_toggledSlotsRemain[abilityId] or (g_barCombatStackNoExpire[abilityId] and keepStacks)) then
                        ShowToggledSlots(abilityId, GameFunctions.GetGameTimeMilliseconds())
                    elseif zeroMode == "clear" then
                        ClearBarHighlightCombatStacks(abilityId)
                    end
                else
                    local resolvedStacks = ResolveBarHighlightStacks(abilityId, unitTag, stackCount)
                    if  Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[abilityId]
                    and (not resolvedStacks or resolvedStacks <= 0) then
                        local zeroMode = g_barCombatStackZeroEffect[abilityId]
                        if zeroMode == "clear" then
                            ClearBarHighlightCombatStacks(abilityId)
                        end
                    else
                        local currentTime = GameFunctions.GetGameTimeMilliseconds()
                        if g_barCombatStackNoExpire[abilityId] then
                            g_toggledSlotsRemain[abilityId] = currentTime + BAR_COMBAT_STACK_PLACEHOLDER_REMAIN_MS
                        else
                            g_toggledSlotsRemain[abilityId] = 1000 * endTime
                        end
                        if not isStackBaseAbility[abilityId] then
                            if resolvedStacks and resolvedStacks > 0 then
                                g_toggledSlotsStack[abilityId] = resolvedStacks
                            elseif stackCount and stackCount > 0
                            and    not (Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[abilityId]) then
                                g_toggledSlotsStack[abilityId] = stackCount
                            elseif not g_toggledSlotsStack[abilityId] and g_toggledSlotsRemain[abilityId]
                            and    not (Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[abilityId]) then
                                g_toggledSlotsStack[abilityId] = maxStack
                            end
                        end
                        ShowToggledSlots(abilityId, currentTime)
                        if ActionBar.SV.BarShowLabel and g_toggledSlotsStack[abilityId] then
                            SetToggledStackLabels(abilityId, g_toggledSlotsStack[abilityId])
                        end
                    end
                end
            elseif IsGrimFocusTrack(abilityId) then
                ApplyGrimFocusBarStacks(abilityId, stackCount)
                if stackCount and stackCount > 0 then
                    PlayProcSoundAtStacks(abilityId, stackCount)
                end
            else
                local currentTime = GameFunctions.GetGameTimeMilliseconds()
                local newRemain = 1000 * endTime
                if g_barCombatTrackRemainOnSlotted[abilityId] and g_toggledSlotsRemain[abilityId] and g_toggledSlotsRemain[abilityId] > currentTime then
                    if newRemain > g_toggledSlotsRemain[abilityId] then
                        g_toggledSlotsRemain[abilityId] = newRemain
                    end
                else
                    g_toggledSlotsRemain[abilityId] = newRemain
                end
                if not isStackBaseAbility[abilityId] then
                    if stackCount and stackCount > 0 then
                        g_toggledSlotsStack[abilityId] = stackCount
                    end
                end
                ShowToggledSlots(abilityId, currentTime)
            end
        end
    end

    if isStackCounter[abilityId] then
        local zeroMode = g_barCombatStackZeroEffect[abilityId]
        local displayStacks = ResolveBarHighlightStacks(abilityId, unitTag, stackCount)
        if not displayStacks or displayStacks <= 0 then
            if zeroMode == "clear" then
                ClearBarHighlightCombatStacks(abilityId)
            end
            return
        end
        local currentTimeMs = GameFunctions.GetGameTimeMilliseconds()
        g_toggledSlotsStack[abilityId] = displayStacks
        if g_barCombatStackNoExpire[abilityId] then
            g_toggledSlotsRemain[abilityId] = currentTimeMs + BAR_COMBAT_STACK_PLACEHOLDER_REMAIN_MS
        end
        for slottedId, override in LuaFunctions.pairs(Effects.BarHighlightOverride) do
            if override.newId == abilityId then
                g_toggledSlotsStack[slottedId] = displayStacks
                local slotNum = g_toggledSlotsFront[slottedId] or g_toggledSlotsBack[slottedId]
                if ActionBar.SV.ShowToggled and slotNum then
                    ActionBar.ShowSlot(slotNum, slottedId, currentTimeMs, false)
                end
                if ActionBar.SV.BarShowLabel and slotNum then
                    SetToggledStackLabels(slottedId, displayStacks)
                end
                if displayStacks > 0 then
                    PlayProcSoundAtStacks(abilityId, displayStacks)
                end
            end
        end
    end

    ApplySlottedMajorDisplayCap(abilityId, unitTag, endTime)
end

-- Extra returns here - passThrough & savedId
--- Handles EVENT_EFFECT_CHANGED: bar highlights, cast bar break, BarHighlightSwap, etc.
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
--- @param passThrough any
--- @param savedId integer
function ActionBar.OnEffectChanged(changeType, effectSlot, effectName, unitTag, beginTime, endTime, stackCount, iconName, deprecatedBuffType, effectType, abilityType, statusEffectType, unitName, unitId, abilityId, sourceType, passThrough, savedId)
    -- If we're displaying a fake bar highlight then bail out here (sometimes we need a fake aura that doesn't end to simulate effects that can be overwritten, such as Major/Minor buffs.
    -- Technically we don't want to stop the highlight of the original ability since we can only track one buff per slot and overwriting the buff with a longer duration buff shouldn't throw the player off by making the glow disappear earlier.
    if g_barFakeAura[abilityId] and not passThrough then
        local allowLiveMajorMinor = unitTag == "player" and Effects.MajorMinor[abilityId]
        if not allowLiveMajorMinor then
            return
        end
    end
    -- Bail out if this effect wasn't cast by the player.
    if sourceType ~= GameConstants.COMBAT_UNIT_TYPE_PLAYER then
        return
    end

    -- Slotted bar keys (BarHighlightExtraId) before combatTrack newId remap (e.g. DK molten 76518 --> 31874, not 61665).
    if not IsFancyActionBarEnabled() and not passThrough then
        local slottedBarKey = Effects.BarHighlightExtraId and Effects.BarHighlightExtraId[abilityId]
        if slottedBarKey then
            abilityId = slottedBarKey
        end
    end

    local combatTrackRemap = g_barCombatEventRemap[abilityId]
    if combatTrackRemap then
        abilityId = combatTrackRemap
    end

    -- Update ultimate label on vampire stage change.
    if Effects.IsVamp[abilityId] and changeType == GameConstants.EFFECT_RESULT_GAINED then
        ActionBar.UpdateUltimateLabel()
    end

    -- If this effect is on the player than as long as it remains it won't fade when we mouseover another target.
    if unitTag == "player" then
        if changeType ~= GameConstants.EFFECT_RESULT_FADED then
            g_toggledSlotsPlayer[abilityId] = true
        else
            g_toggledSlotsPlayer[abilityId] = nil
        end
    end

    if (Effects.EffectGroundDisplay[abilityId] or Effects.LinkedGroundMine[abilityId]) and not passThrough then
        if Effects.LinkedGroundMine[abilityId] then abilityId = Effects.LinkedGroundMine[abilityId] end
        if changeType == GameConstants.EFFECT_RESULT_FADED then
            OnGroundEffectFaded(abilityId)
        else
            OnGroundEffectGained(abilityId, endTime, stackCount)
        end
        return
    end

    -- Hijack abilityId for extra bar highlights (skip if FancyActionBar active)
    if not IsFancyActionBarEnabled() and not passThrough then
        local extraId = Effects.BarHighlightExtraId[abilityId]
        if extraId then
            abilityId = extraId
            if Effects.IsGroundMineAura[abilityId] then
                g_toggledSlotsPlayer[abilityId] = nil
                if unitTag == "reticleover" then g_mineNoTurnOff[abilityId] = true end
            end
        end
    end

    if unitTag ~= "player" and unitTag ~= "reticleover" then return end

    if g_barTauntDebuffId and abilityId == g_barTauntDebuffId and unitTag == "reticleover" then
        if changeType == GameConstants.EFFECT_RESULT_FADED then
            ClearTauntDebuffFromSlottedHighlights()
        else
            ApplyTauntDebuffToSlottedHighlights(endTime)
        end
        return
    end

    if  Effects.BarHighlightIgnoreBarStackEvent and Effects.BarHighlightIgnoreBarStackEvent[abilityId]
    and changeType ~= GameConstants.EFFECT_RESULT_FADED then
        return
    end

    if changeType == GameConstants.EFFECT_RESULT_FADED then
        OnEffectFaded(abilityId)
    else
        OnEffectGained(abilityId, unitTag, endTime, stackCount, changeType, passThrough)
    end
end

-- -----------------------------------------------------------------------------
--- Hides the custom toggle control for a slot; updates backbar/saturation/ultimate pct as needed.
--- @param slotNum integer
--- @param abilityId integer
function ActionBar.HideSlot(slotNum, abilityId)
    local customToggleControl = GetCustomToggleControl(slotNum)
    if customToggleControl then
        customToggleControl:SetHidden(true)
    end
    if slotNum > BACKBAR_INDEX_OFFSET then
        if slotNum ~= BAR_INDEX_END + BACKBAR_INDEX_OFFSET then
            Backbar.BackbarHideSlot(slotNum)
            Backbar.ToggleBackbarSaturation(slotNum, ActionBar.SV.BarDarkUnused)
        end
    end
    if slotNum == g_ultimateSlot and ActionBar.SV.UltimatePctEnabled and IsSlotUsed(g_ultimateSlot, g_hotbarCategory) then
        uiUltimate.LabelPct:SetHidden(false)
    end
end

-- -----------------------------------------------------------------------------
--- Shows the custom toggle for a slot, updates backbar/saturation, and sets duration/stack labels.
--- @param slotNum integer
--- @param abilityId integer
--- @param currentTimeMS integer
--- @param desaturate boolean
function ActionBar.ShowSlot(slotNum, abilityId, currentTimeMS, desaturate)
    ActionBar.ShowCustomToggle(slotNum)
    if slotNum > BACKBAR_INDEX_OFFSET then
        if slotNum ~= BAR_INDEX_END + BACKBAR_INDEX_OFFSET then
            Backbar.BackbarShowSlot(slotNum)
            Backbar.ToggleBackbarSaturation(slotNum, desaturate)
        end
    end
    if slotNum == 8 and ActionBar.SV.UltimatePctEnabled then
        uiUltimate.LabelPct:SetHidden(true)
    end
    if ActionBar.SV.BarShowLabel then
        local customToggleControl = GetCustomToggleControl(slotNum)
        if not customToggleControl then
            return
        end
        local toggledEffectEndMs = g_toggledSlotsRemain[abilityId]
        local remain = toggledEffectEndMs and (toggledEffectEndMs - currentTimeMS) or 0
        customToggleControl.label:SetText(SetBarRemainLabel(remain, abilityId))
        if g_toggledSlotsStack[abilityId] and g_toggledSlotsStack[abilityId] > 0 then
            customToggleControl.stack:SetText(g_toggledSlotsStack[abilityId])
        elseif g_mineStacks[abilityId] and g_mineStacks[abilityId] > 0 then
            -- No stack for Time Freeze
            if not Effects.HideGroundMineStacks[abilityId] then
                customToggleControl.stack:SetText(g_mineStacks[abilityId])
            end
        else
            customToggleControl.stack:SetText("")
        end
    end
end

-- -----------------------------------------------------------------------------

local validDamageResults =
{
    [ACTION_RESULT_DAMAGE] = true,
    [ACTION_RESULT_CRITICAL_DAMAGE] = true,
    [ACTION_RESULT_PRECISE_DAMAGE] = true,
    [ACTION_RESULT_WRECKING_DAMAGE] = true,
    [ACTION_RESULT_DOT_TICK] = true,
    [ACTION_RESULT_DOT_TICK_CRITICAL] = true,
    [ACTION_RESULT_IMMUNE] = true,
    [ACTION_RESULT_REFLECTED] = true,
    [ACTION_RESULT_ABSORBED] = true,
    [ACTION_RESULT_PARRIED] = true,
    [ACTION_RESULT_DODGED] = true,
    [ACTION_RESULT_BLOCKED] = true,
    [ACTION_RESULT_BLOCKED_DAMAGE] = true,
    [ACTION_RESULT_RESIST] = true,
    [ACTION_RESULT_PARTIAL_RESIST] = true,
    [ACTION_RESULT_MISS] = true,
    [ACTION_RESULT_DEFENDED] = true,
    [ACTION_RESULT_INTERCEPTED] = true,
    [ACTION_RESULT_FALL_DAMAGE] = true,
    [ACTION_RESULT_DAMAGE_SHIELDED] = true,
}

local function isValidDamageResult(result)
    return validDamageResults[result]
end

--- - **EVENT_COMBAT_EVENT ** (ultimate generation, trap beast ground-mine handling)
function ActionBar.OnCombatEvent(result, isError, abilityName, abilityGraphic, abilityActionSlotType, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
    if ActionBar.SV.UltimateGeneration and uiUltimate.NotFull and ((result == ACTION_RESULT_BLOCKED_DAMAGE and targetType == GameConstants.COMBAT_UNIT_TYPE_PLAYER) or (Effects.IsWeaponAttack[abilityName] and sourceType == GameConstants.COMBAT_UNIT_TYPE_PLAYER and targetName ~= "")) then
        uiUltimate.Texture:SetHidden(false)
        uiUltimate.FadeTime = GameFunctions.GetGameTimeMilliseconds() + 8000
    end

    if Effects.IsGroundMineDamage[abilityId] then
        if isValidDamageResult(result) then
            local compareId
            if abilityId == 35754 then
                compareId = 35750
            elseif abilityId == 40389 then
                compareId = 40382
            elseif abilityId == 40376 then
                compareId = 40372
            end
            if compareId then
                if g_barNoRemove[compareId] then
                    if Effects.BarHighlightCheckOnFade[compareId] then
                        ActionBar.BarHighlightSwap(compareId)
                    end
                    return
                end
            end
        end
    end
end

--- Resolve bar-highlight timer length from combatTrack override data and combat hitValue (ms).
local function GetCombatTrackToggleDurationMs(combatAbilityId, result, hitValue)
    local combatTrackAbilityId = g_barCombatEventRemap[combatAbilityId] or combatAbilityId
    if not g_barCombatTrack[combatTrackAbilityId] then
        return nil
    end
    if  (result == ACTION_RESULT_BEGIN or result == ACTION_RESULT_EFFECT_GAINED or result == ACTION_RESULT_EFFECT_GAINED_DURATION)
    and LuaFunctions.type(hitValue) == "number" and hitValue >= 500 then
        return hitValue
    end
    return g_barDurationOverride[combatAbilityId] or g_barDurationOverride[combatTrackAbilityId]
end

--- @param barAbilityId integer Highlight / remain key (usually combatTrack newId)
--- @param combatAbilityId integer Raw abilityId from EVENT_COMBAT_EVENT
--- @param currentTimeMS integer
--- @param durationMs integer|nil
local function SetCombatTrackToggleRemain(barAbilityId, combatAbilityId, currentTimeMS, durationMs)
    if not durationMs or durationMs <= 0 then
        return
    end
    if g_barCombatTrackRemainOnSlotted[barAbilityId] and not g_barCombatEventRemap[combatAbilityId] then
        return
    end
    g_toggledSlotsRemain[barAbilityId] = currentTimeMS + durationMs
end

--- @param result ActionResult
--- @param isError boolean
--- @param abilityName string
--- @param abilityGraphic integer
--- @param abilityActionSlotType ActionSlotType
--- @param sourceName string
--- @param sourceType CombatUnitType
--- @param targetName string
--- @param targetType CombatUnitType
--- @param hitValue integer
--- @param powerType CombatMechanicFlags
--- @param damageType DamageType
--- @param log boolean
--- @param sourceUnitId integer
--- @param targetUnitId integer
--- @param abilityId integer
--- @param overflow integer
function ActionBar.OnCombatEventBar(result, isError, abilityName, abilityGraphic, abilityActionSlotType, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
    -- If the source/target isn't the player then bail out now.
    if sourceType ~= GameConstants.COMBAT_UNIT_TYPE_PLAYER and targetType ~= GameConstants.COMBAT_UNIT_TYPE_PLAYER then
        return
    end

    local combatAbilityId = abilityId
    local barAbilityId = g_barCombatEventRemap[abilityId] or abilityId

    if  not isError and sourceType == GameConstants.COMBAT_UNIT_TYPE_PLAYER
    and (result == ACTION_RESULT_DAMAGE or result == ACTION_RESULT_CRITICAL_DAMAGE) then
        local chargeTrackAbilityId = g_barConsumeStackOnDamage[abilityId]
        if chargeTrackAbilityId then
            DecrementBarHighlightCombatStack(chargeTrackAbilityId)
        end
    end

    if sourceType == GameConstants.COMBAT_UNIT_TYPE_PLAYER and targetType == GameConstants.COMBAT_UNIT_TYPE_PLAYER then
        g_toggledSlotsPlayer[barAbilityId] = true
    end

    -- Special handling for Crystallized Shield + Morphs
    if abilityId == 86135 or abilityId == 86139 or abilityId == 86143 then
        -- Make sure this event occured on the player only. If we hit another Warden's shield we don't want to change stack count.
        if result == ACTION_RESULT_DAMAGE_SHIELDED and targetType == GameConstants.COMBAT_UNIT_TYPE_PLAYER then
            if g_toggledSlotsFront[abilityId] or g_toggledSlotsBack[abilityId] then
                -- Reduce stack by one
                if g_toggledSlotsStack[abilityId] then
                    g_toggledSlotsStack[abilityId] = g_toggledSlotsStack[abilityId] - 1
                end
                if g_toggledSlotsFront[abilityId] then
                    local slotNum = g_toggledSlotsFront[abilityId]
                    local customToggleControl = GetCustomToggleControl(slotNum)
                    if customToggleControl then
                        if g_toggledSlotsStack[abilityId] and g_toggledSlotsStack[abilityId] > 0 then
                            customToggleControl.stack:SetText(g_toggledSlotsStack[abilityId])
                        else
                            customToggleControl.stack:SetText("")
                        end
                    end
                end
                if g_toggledSlotsBack[abilityId] then
                    local slotNum = g_toggledSlotsBack[abilityId]
                    local customToggleControl = GetCustomToggleControl(slotNum)
                    if customToggleControl then
                        if g_toggledSlotsStack[abilityId] and g_toggledSlotsStack[abilityId] > 0 then
                            customToggleControl.stack:SetText(g_toggledSlotsStack[abilityId])
                        else
                            customToggleControl.stack:SetText("")
                        end
                    end
                end
            end
        end
    end

    if result == ACTION_RESULT_BEGIN or result == ACTION_RESULT_EFFECT_GAINED or result == ACTION_RESULT_EFFECT_GAINED_DURATION then
        local currentTimeMS = GetFrameTimeMilliseconds()
        local empoweredSkullTrack = Effects.BarHighlightSkullEmpoweredCast and Effects.BarHighlightSkullEmpoweredCast[combatAbilityId]
        if empoweredSkullTrack and (result == ACTION_RESULT_BEGIN or result == ACTION_RESULT_EFFECT_GAINED) then
            ClearSkullChargeStacks(empoweredSkullTrack)
            return
        end
        if g_toggledSlotsFront[barAbilityId] or g_toggledSlotsBack[barAbilityId] then
            if ActionBar.SV.ShowToggled then
                local skipToggleShow = false
                local maxStack = g_barCombatStackMax[barAbilityId]
                local isSkullChargeTrack = Effects.BarHighlightSkullChargeTrack and Effects.BarHighlightSkullChargeTrack[barAbilityId] ~= nil
                local skullChargeSource = isSkullChargeTrack and GetSkullChargeSource(barAbilityId) or nil
                local skullStacksFromCombat = not (skullChargeSource == "trackBuff" and combatAbilityId ~= barAbilityId)
                if maxStack then
                    -- combatTrack stack buff: hitValue = stack count (EFFECT_GAINED) or duration ms (EFFECT_GAINED_DURATION).
                    if result == ACTION_RESULT_EFFECT_GAINED_DURATION and LuaFunctions.type(hitValue) == "number" and hitValue >= 500 then
                        local buffOnlyTrack = Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[barAbilityId]
                        local durationStacks = buffOnlyTrack and ResolveBarHighlightStacks(barAbilityId, "player", nil)
                        if not buffOnlyTrack or (durationStacks and durationStacks > 0) then
                            g_toggledSlotsRemain[barAbilityId] = currentTimeMS + hitValue
                            local resetStacksOnGainDuration = g_barStackResetOnGainDuration[barAbilityId]
                            if resetStacksOnGainDuration or not g_toggledSlotsStack[barAbilityId] then
                                if buffOnlyTrack then
                                    g_toggledSlotsStack[barAbilityId] = durationStacks
                                else
                                    g_toggledSlotsStack[barAbilityId] = maxStack
                                end
                                if ActionBar.SV.BarShowLabel and g_toggledSlotsStack[barAbilityId] then
                                    SetToggledStackLabels(barAbilityId, g_toggledSlotsStack[barAbilityId])
                                end
                            end
                        end
                    elseif result == ACTION_RESULT_EFFECT_GAINED and LuaFunctions.type(hitValue) == "number" and hitValue > 0 and hitValue <= maxStack then
                        if isSkullChargeTrack and skullStacksFromCombat then
                            ApplySkullChargeStacks(barAbilityId, hitValue)
                            skipToggleShow = true
                        elseif isSkullChargeTrack then
                            skipToggleShow = true
                        else
                            local combatStacks = hitValue
                            if Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[barAbilityId] then
                                combatStacks = ResolveBarHighlightStacks(barAbilityId, "player", hitValue)
                                if not combatStacks or combatStacks <= 0 then
                                    skipToggleShow = true
                                end
                            end
                            if combatStacks and combatStacks > 0 then
                                g_toggledSlotsStack[barAbilityId] = combatStacks
                                if ActionBar.SV.BarShowLabel then
                                    SetToggledStackLabels(barAbilityId, combatStacks)
                                end
                                if not g_toggledSlotsRemain[barAbilityId] then
                                    local duration = g_barDurationOverride[barAbilityId] or GetUpdatedAbilityDuration(barAbilityId)
                                    if duration > 0 then
                                        g_toggledSlotsRemain[barAbilityId] = currentTimeMS + duration
                                    elseif g_barCombatStackNoExpire[barAbilityId] then
                                        g_toggledSlotsRemain[barAbilityId] = currentTimeMS + BAR_COMBAT_STACK_PLACEHOLDER_REMAIN_MS
                                    end
                                end
                            end
                        end
                    elseif result == ACTION_RESULT_EFFECT_GAINED then
                        local castStacks = Effects.BarHighlightStackFromCast and Effects.BarHighlightStackFromCast[combatAbilityId]
                        if castStacks and castStacks > 0 and castStacks <= maxStack and skullStacksFromCombat then
                            if isSkullChargeTrack then
                                ApplySkullChargeStacks(barAbilityId, castStacks)
                                skipToggleShow = true
                            else
                                g_toggledSlotsStack[barAbilityId] = castStacks
                                if ActionBar.SV.BarShowLabel then
                                    SetToggledStackLabels(barAbilityId, castStacks)
                                end
                                if not g_toggledSlotsRemain[barAbilityId] and g_barCombatStackNoExpire[barAbilityId] then
                                    g_toggledSlotsRemain[barAbilityId] = currentTimeMS + BAR_COMBAT_STACK_PLACEHOLDER_REMAIN_MS
                                end
                            end
                        end
                    end
                else
                    local durationMs = GetCombatTrackToggleDurationMs(abilityId, result, hitValue)
                    if not durationMs or durationMs <= 0 then
                        if result == ACTION_RESULT_EFFECT_GAINED_DURATION and LuaFunctions.type(hitValue) == "number" and hitValue >= 500 then
                            durationMs = hitValue
                        else
                            durationMs = GetUpdatedAbilityDuration(barAbilityId)
                        end
                    end
                    if durationMs and durationMs > 0 then
                        SetCombatTrackToggleRemain(barAbilityId, abilityId, currentTimeMS, durationMs)
                    end
                end
                -- Handling for Crystallized Shield + Morphs
                if barAbilityId == 86135 or barAbilityId == 86139 or barAbilityId == 86143 then
                    g_toggledSlotsStack[barAbilityId] = 3
                end
                -- Handling for Trap Beast
                if barAbilityId == 35750 or barAbilityId == 40382 or barAbilityId == 40372 then
                    g_toggledSlotsStack[barAbilityId] = 1
                end
                -- Toggle highlight on
                if not skipToggleShow then
                    if Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[barAbilityId] then
                        local stacks = g_toggledSlotsStack[barAbilityId]
                        local remain = g_toggledSlotsRemain[barAbilityId]
                        if (not stacks or stacks <= 0) and not remain then
                            skipToggleShow = true
                        end
                    end
                end
                if not skipToggleShow then
                    if g_toggledSlotsFront[barAbilityId] then
                        local slotNum = g_toggledSlotsFront[barAbilityId]
                        ActionBar.ShowSlot(slotNum, barAbilityId, currentTimeMS, false)
                    end
                    if g_toggledSlotsBack[barAbilityId] then
                        local slotNum = g_toggledSlotsBack[barAbilityId]
                        ActionBar.ShowSlot(slotNum, barAbilityId, currentTimeMS, false)
                    end
                elseif Effects.BarHighlightStackBuffOnly and Effects.BarHighlightStackBuffOnly[barAbilityId] then
                    HideToggledSlots(barAbilityId)
                    for slottedId, override in LuaFunctions.pairs(Effects.BarHighlightOverride) do
                        if override.newId == barAbilityId then
                            HideToggledSlots(slottedId)
                        end
                    end
                end
            end
        end
    elseif result == ACTION_RESULT_EFFECT_FADED then
        -- Ignore fading event if override is true
        if g_barNoRemove[barAbilityId] then
            if Effects.BarHighlightCheckOnFade[barAbilityId] then
                ActionBar.BarHighlightSwap(barAbilityId)
            end
            return
        end

        if g_toggledSlotsRemain[barAbilityId] then
            if g_toggledSlotsFront[barAbilityId] and g_uiCustomToggle[g_toggledSlotsFront[barAbilityId]] then
                local slotNum = g_toggledSlotsFront[barAbilityId]
                ActionBar.HideSlot(slotNum, barAbilityId)
            end
            if g_toggledSlotsBack[barAbilityId] and g_uiCustomToggle[g_toggledSlotsBack[barAbilityId]] then
                local slotNum = g_toggledSlotsBack[barAbilityId]
                ActionBar.HideSlot(slotNum, barAbilityId)
            end
            g_toggledSlotsRemain[barAbilityId] = nil
            g_toggledSlotsStack[barAbilityId] = nil
        end
        if Effects.BarHighlightCheckOnFade[barAbilityId] and targetType == GameConstants.COMBAT_UNIT_TYPE_PLAYER then
            ActionBar.BarHighlightSwap(barAbilityId)
        end
    end
end

--- @param actionSlotIndex luaindex
function ActionBar.OnSlotUpdated(actionSlotIndex)
    -- Update ultimate label
    if actionSlotIndex == 8 then
        ActionBar.UpdateUltimateLabel()
    end
    -- Update the slot if the bound id has a proc
    if actionSlotIndex >= BAR_INDEX_START and actionSlotIndex <= BAR_INDEX_END then
        local abilityId = GetSlotTrueBoundId(actionSlotIndex, g_hotbarCategory)
        local inactiveHotbarCategory = Backbar.GetInactiveHotbarCategory()
        local inactiveAbilityId = GetSlotTrueBoundId(actionSlotIndex, inactiveHotbarCategory)
        local isProcSlot = Effects.IsAbilityProc[abilityId] or Effects.BaseForAbilityProc[abilityId]
            or Effects.IsAbilityProc[inactiveAbilityId] or Effects.BaseForAbilityProc[inactiveAbilityId]
        if isProcSlot then
            ActionBar.BarSlotUpdate(actionSlotIndex, false, true)
            if ActionBar.SV.BarShowBack then
                local backSlotNum = actionSlotIndex + BACKBAR_INDEX_OFFSET
                ActionBar.BarSlotUpdate(backSlotNum, false, true)
                Backbar.UpdateActivationHighlight(backSlotNum)
            end
        end
    end
end

-- Handle slot update for action bars
---
--- @param slotNum integer
--- @param wasFullUpdate boolean
--- @param onlyProc boolean
function ActionBar.BarSlotUpdate(slotNum, wasFullUpdate, onlyProc)
    -- Look only for action bar slots
    if slotNum < BACKBAR_INDEX_OFFSET then
        if ActionBar.SV.ShowToggledUltimate then
            if slotNum < BAR_INDEX_START or slotNum > BAR_INDEX_END then
                return
            end
        else
            if slotNum < BAR_INDEX_START or slotNum > (BAR_INDEX_END - 1) then
                return
            end
        end
    end

    -- Remove saved triggered proc information
    for abilityId, slot in LuaFunctions.pairs(g_triggeredSlotsFront) do
        if (slot == slotNum) then
            g_triggeredSlotsFront[abilityId] = nil
        end
    end
    for abilityId, slot in LuaFunctions.pairs(g_triggeredSlotsBack) do
        if (slot == slotNum) then
            g_triggeredSlotsBack[abilityId] = nil
        end
    end

    -- Stop possible proc animation
    if g_uiProcAnimation[slotNum] and g_uiProcAnimation[slotNum]:IsPlaying() then
        -- g_uiProcAnimation[slotNum].procLoopTexture.label:SetText("")
        g_uiProcAnimation[slotNum]:Stop()
    end

    if onlyProc == false then
        -- Remove custom toggle information and custom highlight
        for abilityId, slot in LuaFunctions.pairs(g_toggledSlotsFront) do
            if (slot == slotNum) then
                g_toggledSlotsFront[abilityId] = nil
            end
        end
        for abilityId, slot in LuaFunctions.pairs(g_toggledSlotsBack) do
            if (slot == slotNum) then
                g_toggledSlotsBack[abilityId] = nil
            end
        end

        local customToggleControl = GetCustomToggleControl(slotNum)
        if customToggleControl then
            customToggleControl:SetHidden(true)
        end
    end

    local physicalSlotNum
    local hotbarCategory
    if slotNum > BACKBAR_INDEX_OFFSET then
        physicalSlotNum = slotNum - BACKBAR_INDEX_OFFSET
        hotbarCategory = g_hotbarCategory == GameConstants.HOTBAR_CATEGORY_BACKUP and HOTBAR_CATEGORY_PRIMARY or GameConstants.HOTBAR_CATEGORY_BACKUP
    else
        physicalSlotNum = slotNum
        hotbarCategory = g_hotbarCategory
    end

    -- Bail out if slot is not used and we're not referencing a fake backbar slot.
    if GetSlotType(physicalSlotNum, hotbarCategory) == ACTION_TYPE_NOTHING then
        ClearGameFallbackSnapshot(slotNum)
        HideGameFallbackSlot(slotNum, g_gameFallbackAbilityId[slotNum])
        return
    end

    local abilityId = GetSlotTrueBoundId(slotNum, g_hotbarCategory)
    if slotNum > BACKBAR_INDEX_OFFSET then
        local inactiveHotbarCategory = GetInactiveHotbarCategory(ActionBar.GetHotbarCategory())
        abilityId = GetSlotTrueBoundId(slotNum - BACKBAR_INDEX_OFFSET, inactiveHotbarCategory)

        local weaponSlot = inactiveHotbarCategory == GameConstants.HOTBAR_CATEGORY_BACKUP and EQUIP_SLOT_BACKUP_MAIN or EQUIP_SLOT_MAIN_HAND
        local weaponType = GetItemWeaponType(BAG_WORN, weaponSlot)

        if weaponType == WEAPONTYPE_FIRE_STAFF or weaponType == WEAPONTYPE_FROST_STAFF or weaponType == WEAPONTYPE_LIGHTNING_STAFF or weaponType == WEAPONTYPE_NONE then
            if Effects.BarHighlightDestroFix[abilityId] and Effects.BarHighlightDestroFix[abilityId][weaponType] then
                abilityId = Effects.BarHighlightDestroFix[abilityId][weaponType]
            end
        end
    end

    DropGameFallbackIfAbilityChanged(slotNum, abilityId)

    if onlyProc == false then
        TrySyncSkullChargeFromSlottedBound(abilityId)
    end

    local slottedAbilityId = abilityId
    local showFakeAura = (Effects.BarHighlightOverride[abilityId] and Effects.BarHighlightOverride[abilityId].showFakeAura)

    if Effects.BarHighlightOverride[abilityId] then
        if Effects.BarHighlightOverride[abilityId].hide then
            return
        end
        if Effects.BarHighlightOverride[abilityId].newId then
            abilityId = Effects.BarHighlightOverride[abilityId].newId
        end
    end

    if showFakeAura and abilityId then
        if not g_barFakeAura[abilityId] then
            g_barFakeAura[abilityId] = true
            g_barOverrideCI[abilityId] = true

            local override = Effects.BarHighlightOverride[abilityId]
            if override and override.duration then
                g_barDurationOverride[abilityId] = override.duration
            end
        end
    end

    local isTauntSlotted = slottedAbilityId and g_barTauntSlotted[slottedAbilityId]
    local toggleSlotKey = isTauntSlotted and slottedAbilityId or abilityId
    local durationAbilityId = isTauntSlotted and g_barTauntDebuffId or abilityId

    local abilityName = Effects.EffectOverride[abilityId] and Effects.EffectOverride[abilityId].name or GetAbilityName(abilityId, "player") -- GetSlotName(slotNum)
    -- local _, _, channel = GetAbilityCastInfo(abilityId)
    local duration = g_barDurationOverride[slottedAbilityId] or GetUpdatedAbilityDuration(durationAbilityId)
    local currentTime = GameFunctions.GetGameTimeMilliseconds()

    local triggeredSlots
    if slotNum > BACKBAR_INDEX_OFFSET then
        triggeredSlots = g_triggeredSlotsBack
    else
        triggeredSlots = g_triggeredSlotsFront
    end

    -- Check if currently this ability is in proc state
    local procAbilityKey = Effects.HasAbilityProc[abilityName]
    if Effects.IsAbilityProc[abilityId] then
        if ActionBar.SV.ShowTriggered then
            ActionBar.PlayProcAnimations(slotNum)
            if ActionBar.SV.ProcEnableSound then
                if not wasFullUpdate and not g_disableProcSound[slotNum] then
                    GameFunctions.PlaySound(g_ProcSound)
                    GameFunctions.PlaySound(g_ProcSound)
                    -- Only play a proc sound every 3 seconds (matches Power Lash cd)
                    g_disableProcSound[slotNum] = true
                    zo_callLater(function ()
                                     g_disableProcSound[slotNum] = false
                                 end, 3000)
                end
            end
        end
    elseif procAbilityKey then
        triggeredSlots[procAbilityKey] = slotNum
        if g_triggeredSlotsRemain[procAbilityKey] then
            if ActionBar.SV.ShowTriggered then
                ActionBar.PlayProcAnimations(slotNum)
                if ActionBar.SV.BarShowLabel then
                    if not g_uiProcAnimation[slotNum] then return end
                    local remain = g_triggeredSlotsRemain[procAbilityKey] - currentTime
                    g_uiProcAnimation[slotNum].procLoopTexture.label:SetText(FormatDurationSeconds(remain))
                end
            end
        end
    end

    local toggledSlots
    if slotNum > BACKBAR_INDEX_OFFSET then
        toggledSlots = g_toggledSlotsBack
    else
        toggledSlots = g_toggledSlotsFront
    end

    -- Check for active duration to display highlight for abilities on bar swap
    if onlyProc == false and toggledSlots and toggleSlotKey then
        if duration > 0 or Effects.AddNoDurationBarHighlight[durationAbilityId] or Effects.MajorMinor[durationAbilityId] then
            toggledSlots[toggleSlotKey] = slotNum
        end
        if slottedAbilityId and Effects.BarHighlightStackBaseAbility and Effects.BarHighlightStackBaseAbility[slottedAbilityId] then
            toggledSlots[slottedAbilityId] = slotNum
        end
        -- ReloadUI / slot refresh: track buff stacks already on player (Grim Focus, Leeching, etc.)
        if onlyProc == false and slottedAbilityId and Effects.BarHighlightStackBaseAbility[slottedAbilityId] then
            local override = Effects.BarHighlightOverride[slottedAbilityId]
            local trackId = override and override.newId
            if trackId and Effects.BarHighlightReloadStackFromBuff[trackId] then
                ApplyGrimFocusBarStacks(trackId, nil)
            end
        end
        local showAbilityId
        if g_toggledSlotsRemain[toggleSlotKey] then
            showAbilityId = toggleSlotKey
        elseif g_toggledSlotsRemain[abilityId] then
            showAbilityId = abilityId
        elseif slottedAbilityId and g_toggledSlotsRemain[slottedAbilityId] then
            showAbilityId = slottedAbilityId
        elseif slottedAbilityId and Effects.BarHighlightStackBaseAbility and Effects.BarHighlightStackBaseAbility[slottedAbilityId]
        and    g_toggledSlotsStack[slottedAbilityId] and g_toggledSlotsStack[slottedAbilityId] > 0 then
            showAbilityId = slottedAbilityId
        end
        if showAbilityId and ActionBar.SV.ShowToggled then
            local showSlotNum = toggledSlots[showAbilityId]
            if showSlotNum then
                local desaturate
                local slotIndex = showSlotNum > BACKBAR_INDEX_OFFSET and showSlotNum - BACKBAR_INDEX_OFFSET or nil
                if slotIndex then
                    local customToggleControl = GetCustomToggleControl(slotIndex)
                    if customToggleControl then
                        desaturate = false
                        if customToggleControl:IsHidden() then
                            Backbar.BackbarHideSlot(showSlotNum)
                            desaturate = true
                        end
                    end
                end
                ActionBar.ShowSlot(showSlotNum, showAbilityId, currentTime, desaturate)
            end
        end
    end
end

--- -----------------------------------------------------------------------------
--- Refreshes ultimate slot label (cost, percentage) from current power and slot ability.
function ActionBar.UpdateUltimateLabel()
    local powerType = GetPlayerUltimatePowerType()
    local currentPower, maxPower, effectiveMax = GetUnitPower("player", powerType)

    -- Werewolf override stays
    if powerType == COMBAT_MECHANIC_FLAGS_WEREWOLF then
        maxPower = (maxPower > 0) and maxPower or 1000
        effectiveMax = maxPower
    end

    -- Call handler with correct argument order
    ActionBar.OnPowerUpdatePlayer(
        "player",
        nil, -- powerIndex (unused)
        powerType,
        currentPower,
        maxPower,
        effectiveMax
    )
end

--- -----------------------------------------------------------------------------
--- Called when an inventory item is used; refreshes ultimate label.
function ActionBar.InventoryItemUsed()
    g_potionUsed = true
    zo_callLater(function ()
                     g_potionUsed = false
                 end, 200)
end

--- Mirrors ZOS UpdateAllSlotsForActiveHotbar timerSwapAnimation / stackCountSwapAnimation on LUIE bar labels.
local function PlaySwapLabelFadeAnimations()
    for _, customToggleControl in LuaFunctions.pairs(g_uiCustomToggle) do
        if customToggleControl ~= true then
            if customToggleControl.labelSwapAnimation then
                customToggleControl.labelSwapAnimation:PlayFromStart()
            end
            if customToggleControl.stackSwapAnimation then
                customToggleControl.stackSwapAnimation:PlayFromStart()
            end
        end
    end
    for _, procAnimation in LuaFunctions.pairs(g_uiProcAnimation) do
        if procAnimation ~= true then
            local procLoopTexture = procAnimation.procLoopTexture
            if procLoopTexture and procLoopTexture.labelSwapAnimation then
                procLoopTexture.labelSwapAnimation:PlayFromStart()
            end
        end
    end
end

--- Handles EVENT_ACTION_SLOTS_ACTIVE_HOTBAR_UPDATED: updates hotbar category, backbar icons, ultimate.
--- @param didActiveHotbarChange boolean
--- @param shouldUpdateAbilityAssignments boolean
--- @param activeHotbarCategory HotBarCategory
function ActionBar.OnActiveHotbarUpdate(didActiveHotbarChange, shouldUpdateAbilityAssignments, activeHotbarCategory)
    if didActiveHotbarChange == true or shouldUpdateAbilityAssignments == true then
        for _, physicalSlot in LuaFunctions.pairs(Backbar.GetButtons()) do
            if physicalSlot.hotbarSwapAnimation then
                physicalSlot.noUpdates = true
                physicalSlot.hotbarSwapAnimation:PlayFromStart()
            end
        end
        PlaySwapLabelFadeAnimations()
        -- Fallback re-reads the new bar in OnSwapAnimationHalfDone, same moment as BarSlotUpdate.
        g_gameFallbackSwapPending = true
        return
    end
    g_activeWeaponSwapInProgress = false
    Backbar.RefreshAllActivationHighlights()
    UpdateGameFallbackTimers(GameFunctions.GetGameTimeMilliseconds(), true)
end

--- - **EVENT_ACTION_SLOTS_ALL_HOTBARS_UPDATED**
--- Full refresh of all bar slots (main + backbar), potion timer, and backbar visibility.
function ActionBar.OnSlotsFullUpdate()
    -- Don't update bars if this full update event was from using an inventory item
    if g_potionUsed == true then
        return
    end
    g_gameFallbackSwapPending = false

    -- Handle ultimate label first
    ActionBar.UpdateUltimateLabel()
    ActionBar.UpdateCompanionUltimateLabel()
    RefreshCompanionQuickslotAnchors()

    -- Update action bar skills
    for i = BAR_INDEX_START, BAR_INDEX_END do
        ActionBar.BarSlotUpdate(i, true, false)
    end

    for i = (BAR_INDEX_START + BACKBAR_INDEX_OFFSET), (BACKBAR_INDEX_END + BACKBAR_INDEX_OFFSET) do
        local button = Backbar.GetButton(i)
        Backbar.SetupBackBarIcons(button, nil)
        ActionBar.BarSlotUpdate(i, true, false)
    end
    UpdateGameFallbackTimers(GameFunctions.GetGameTimeMilliseconds(), true)
end

--- Play proc/ready animation for an action slot<br>
--- Creates animation controls on first call, then plays the timeline
--- @param slotNum integer The action slot index
function ActionBar.PlayProcAnimations(slotNum)
    -- Early return if animation exists and is playing
    local existingAnimation = g_uiProcAnimation[slotNum]
    if existingAnimation then
        if not existingAnimation:IsPlaying() then
            existingAnimation:PlayFromStart()
        end
        return
    end

    -- Don't create for backbar ultimate slot
    if slotNum == (BAR_INDEX_END + BACKBAR_INDEX_OFFSET) then
        return
    end

    -- Set placeholder immediately to prevent race condition
    g_uiProcAnimation[slotNum] = true

    -- Get action button
    local actionButton = slotNum < BACKBAR_INDEX_OFFSET
        and GameFunctions.ZO_ActionBar_GetButton(slotNum)
        or Backbar.GetButton(slotNum)

    -- Create proc loop texture from virtual template
    local procLoopTexture = GameManagers.windowManager:CreateControlFromVirtual("$(parent)Loop_LUIE", actionButton.slot, "ZO_PendingLoop_Glow")
    procLoopTexture:SetAnchor(GameConstants.TOPLEFT, actionButton.slot:GetNamedChild("FlipCard"))
    procLoopTexture:SetAnchor(GameConstants.BOTTOMRIGHT, actionButton.slot:GetNamedChild("FlipCard"))
    procLoopTexture:SetDrawLayer(DL_OVERLAY)
    procLoopTexture:SetDrawTier(GameConstants.DT_HIGH)
    procLoopTexture:SetHidden(true)

    -- Create label control
    local label = procLoopTexture:CreateControl("$(parent)Label", GameConstants.CT_LABEL)
    label:SetFont(g_barFont or LUIE.Font.GetDefaultFont())
    label:SetHorizontalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    label:SetVerticalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    label:SetWrapMode(GameConstants.TEXT_WRAP_MODE_ELLIPSIS)
    label:SetAnchor(GameConstants.TOPLEFT, actionButton.slot)
    label:SetAnchor(GameConstants.BOTTOMRIGHT, actionButton.slot, nil, 0, -ActionBar.SV.BarLabelPosition)
    label:SetDrawLayer(DL_OVERLAY)
    label:SetDrawTier(GameConstants.DT_HIGH)
    label:SetColor(1, 1, 1, 1)
    label:SetHidden(false)
    procLoopTexture.label = label
    procLoopTexture.labelSwapAnimation = GameManagers.animationManager:CreateTimelineFromVirtual("TimerSwapAnimation", label)

    -- Create timeline animation
    local procLoopTimeline = GameManagers.animationManager:CreateTimelineFromVirtual("UltimateReadyLoop", procLoopTexture)
    procLoopTimeline.procLoopTexture = procLoopTexture
    procLoopTimeline:SetHandler("OnPlay", function ()
        procLoopTexture:SetHidden(false)
    end)
    procLoopTimeline:SetHandler("OnStop", function ()
        procLoopTexture:SetHidden(true)
    end)

    -- Replace placeholder with actual timeline and start playing
    g_uiProcAnimation[slotNum] = procLoopTimeline
    procLoopTimeline:PlayFromStart()
end

--- - **EVENT_UNIT_DEATH_STATE_CHANGED **
---
--- @param unitTag string
--- @param isDead boolean
function ActionBar.OnDeath(unitTag, isDead)
    -- And toggle buttons
    if unitTag == "player" then
        for slotNum = BAR_INDEX_START, BAR_INDEX_END do
            local customToggleControl = GetCustomToggleControl(slotNum)
            if customToggleControl then
                customToggleControl:SetHidden(true)
                --[[if slotNum == 8 and ActionBar.SV.UltimatePctEnabled and IsSlotUsed(g_ultimateSlot) then
                    uiUltimate.LabelPct:SetHidden(false)
                end]]
                --
            end
        end
        for slotNum = BAR_INDEX_START + BACKBAR_INDEX_OFFSET, BACKBAR_INDEX_END + BACKBAR_INDEX_OFFSET do
            local customToggleControl = GetCustomToggleControl(slotNum)
            if customToggleControl then
                customToggleControl:SetHidden(true)
            end
        end
    end
end

--- Display custom toggle texture for an action slot<br>
--- Creates toggle controls on first call, then shows the cached control<br>
--- Uses placeholder pattern to prevent race condition during control creation
--- @param slotNum integer The action slot index
function ActionBar.ShowCustomToggle(slotNum)
    if IsFancyActionBarEnabled() then
        return
    end

    -- Early return if already exists and is a control (not placeholder)
    local existingToggle = g_uiCustomToggle[slotNum]
    if existingToggle and existingToggle ~= true then
        existingToggle:SetHidden(false)
        return
    end

    -- Don't create for backbar ultimate slot
    if slotNum == (BAR_INDEX_END + BACKBAR_INDEX_OFFSET) then
        return
    end

    -- If placeholder exists, skip (creation already in progress)
    if existingToggle == true then
        return
    end

    -- Set placeholder immediately to prevent race condition
    g_uiCustomToggle[slotNum] = true

    -- Get action button
    local actionButton = slotNum < BACKBAR_INDEX_OFFSET
        and GameFunctions.ZO_ActionBar_GetButton(slotNum)
        or Backbar.GetButton(slotNum)

    -- Create toggle frame
    local toggleFrame = actionButton.slot:CreateControl("$(parent)Toggle_LUIE", CT_TEXTURE)
    toggleFrame:SetAnchor(GameConstants.TOPLEFT, actionButton.slot:GetNamedChild("FlipCard"))
    toggleFrame:SetAnchor(GameConstants.BOTTOMRIGHT, actionButton.slot:GetNamedChild("FlipCard"))
    toggleFrame:SetTexture("/esoui/art/actionbar/actionslot_toggledon.dds")
    toggleFrame:SetBlendMode(TEX_BLEND_MODE_ADD)
    toggleFrame:SetDrawLayer(DL_BACKGROUND)
    toggleFrame:SetDrawLevel(actionButton.slot:GetDrawLevel() + 1)
    toggleFrame:SetDrawTier(GameConstants.DT_HIGH)
    toggleFrame:SetColor(0.5, 1, 0.5, 1)

    -- Create label control
    local label = toggleFrame:CreateControl("$(parent)Label", GameConstants.CT_LABEL)
    label:SetFont(g_barFont or LUIE.Font.GetDefaultFont())
    label:SetHorizontalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    label:SetVerticalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    label:SetWrapMode(GameConstants.TEXT_WRAP_MODE_ELLIPSIS)
    label:SetAnchor(GameConstants.TOPLEFT, actionButton.slot)
    label:SetAnchor(GameConstants.BOTTOMRIGHT, actionButton.slot, nil, 0, -ActionBar.SV.BarLabelPosition)
    label:SetDrawLayer(DL_CONTROLS)
    label:SetDrawLevel(toggleFrame:GetDrawLevel() + 1)
    label:SetDrawTier(GameConstants.DT_HIGH)
    label:SetColor(1, 1, 1, 1)
    label:SetHidden(false)
    toggleFrame.label = label

    -- Create stack label control
    local stack = toggleFrame:CreateControl("$(parent)Stack", GameConstants.CT_LABEL)
    stack:SetFont(g_barFont or LUIE.Font.GetDefaultFont())
    stack:SetHorizontalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    stack:SetVerticalAlignment(GameConstants.TEXT_ALIGN_CENTER)
    stack:SetWrapMode(GameConstants.TEXT_WRAP_MODE_ELLIPSIS)
    stack:SetAnchor(GameConstants.CENTER, actionButton.slot, BOTTOMLEFT)
    stack:SetAnchor(GameConstants.CENTER, actionButton.slot, TOPRIGHT, -12, 14)
    stack:SetDrawLayer(DL_CONTROLS)
    stack:SetDrawLevel(toggleFrame:GetDrawLevel() + 1)
    stack:SetDrawTier(GameConstants.DT_HIGH)
    stack:SetColor(1, 1, 1, 1)
    stack:SetHidden(false)
    toggleFrame.stack = stack
    -- Labels anchor to the slot, not FlipCard, so they do not squash with the swap flip. Fade like ZOS timerText.
    toggleFrame.labelSwapAnimation = GameManagers.animationManager:CreateTimelineFromVirtual("TimerSwapAnimation", label)
    toggleFrame.stackSwapAnimation = GameManagers.animationManager:CreateTimelineFromVirtual("TimerSwapAnimation", stack)

    -- Replace placeholder with actual frame and show it
    g_uiCustomToggle[slotNum] = toggleFrame
    toggleFrame:SetHidden(false)
end

--- - **EVENT_POWER_UPDATE **
---
--- @param unitTag string
--- @param powerIndex luaindex
--- @param powerType CombatMechanicFlags
--- @param powerValue integer
--- @param powerMax integer
--- @param powerEffectiveMax integer
function ActionBar.OnPowerUpdatePlayer(unitTag, powerIndex, powerType, powerValue, powerMax, powerEffectiveMax)
    if unitTag ~= "player" then
        return
    end
    if powerType ~= GetPlayerUltimatePowerType() then
        return
    end

    uiUltimate.NotFull = (powerValue < powerMax)

    local displayMax

    if powerType == COMBAT_MECHANIC_FLAGS_WEREWOLF then
        displayMax = (powerMax > 0) and powerMax or 1000
    else
        local slot = g_ultimateSlot
        local hotbar = g_hotbarCategory
        displayMax = GetSlotAbilityCost(slot, GameConstants.COMBAT_MECHANIC_FLAGS_ULTIMATE, hotbar)
    end


    local ultimatePercent = (displayMax > 0) and GameFunctions.zo_floor((powerValue / displayMax) * 100) or 0
    if ultimatePercent > 100 then
        ultimatePercent = 100
    end

    if IsSlotUsed(g_ultimateSlot, g_hotbarCategory) then
        if ActionBar.SV.UltimateLabelEnabled or ActionBar.SV.UltimatePctEnabled then
            if ActionBar.SV.UltimatePctEnabled then
                uiUltimate.LabelPct:SetText(ultimatePercent .. "%")
            end
            if ActionBar.SV.UltimateLabelEnabled then
                uiUltimate.LabelVal:SetText(powerValue .. "/" .. displayMax)
            end

            if ultimatePercent < 100 then
                local setHiddenPct = not ActionBar.SV.UltimatePctEnabled
                local ultimateSlotToggle = GetCustomToggleControl(8)
                if ActionBar.SV.ShowToggledUltimate and ultimateSlotToggle and not ultimateSlotToggle:IsHidden() then
                    setHiddenPct = true
                end
                uiUltimate.LabelPct:SetHidden(setHiddenPct)

                if ActionBar.SV.UltimateLabelEnabled then
                    for i = #uiUltimate.pctColours, 1, -1 do
                        if ultimatePercent < uiUltimate.pctColours[i].pct then
                            local color = uiUltimate.pctColours[i].colour
                            uiUltimate.LabelVal:SetColor(color[1], color[2], color[3], color[4])
                            break
                        end
                    end
                end
            else
                local setHiddenPct = not ActionBar.SV.UltimatePctEnabled
                local ultimateSlotToggle = GetCustomToggleControl(8)
                if (ActionBar.SV.ShowToggledUltimate and ultimateSlotToggle and not ultimateSlotToggle:IsHidden())
                or ActionBar.SV.UltimateHideFull then
                    setHiddenPct = true
                end
                uiUltimate.LabelPct:SetHidden(setHiddenPct)

                if ActionBar.SV.UltimateLabelEnabled then
                    local color = uiUltimate.colour
                    uiUltimate.LabelVal:SetColor(color[1], color[2], color[3], color[4])
                end
            end

            uiUltimate.LabelVal:SetHidden(not ActionBar.SV.UltimateLabelEnabled)
        end
    else
        uiUltimate.LabelPct:SetHidden(true)
        uiUltimate.LabelVal:SetHidden(true)
    end

    g_ultimateCurrent = powerValue
end

-- -----------------------------------------------------------------------------
--- - **EVENT_INVENTORY_SINGLE_SLOT_UPDATE **
---
--- @param bagId Bag
--- @param slotIndex integer
--- @param isNewItem boolean
--- @param itemSoundCategory ItemUISoundCategory
--- @param inventoryUpdateReason integer
--- @param stackCountChange integer
--- @param triggeredByCharacterName string?
--- @param triggeredByDisplayName string?
--- @param isLastUpdateForMessage boolean
--- @param bonusDropSource BonusDropSource
function ActionBar.OnInventorySlotUpdate(bagId, slotIndex, isNewItem, itemSoundCategory, inventoryUpdateReason, stackCountChange, triggeredByCharacterName, triggeredByDisplayName, isLastUpdateForMessage, bonusDropSource)
    if stackCountChange >= 0 then
        ActionBar.UpdateUltimateLabel()
    end
end
