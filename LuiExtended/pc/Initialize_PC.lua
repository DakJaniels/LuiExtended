--- @diagnostic disable: duplicate-set-field
-- -----------------------------------------------------------------------------
--  LuiExtended
--  Distributed under The MIT License (MIT) (see LICENSE file)
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

-- Local references for better performance
local GetString = GetString
local zo_strformat = zo_strformat
local eventManager = GetEventManager()

-- Load saved settings.
local function LoadSavedVars()
    LUIE.SavedVarsProfile = GetWorldName()
    LUIE.MigrateDisplaySubtreeFromLegacyProfile()
    local profile = LUIE.SavedVarsProfile
    -- Addon options
    LUIE.SV = ZO_SavedVars:NewAccountWide(LUIE.SVName, LUIE.SVVer, nil, LUIE.Defaults, profile)
    if LUIE.IsCharacterSpecificSavedVarsEnabled() then
        LUIE.SV = ZO_SavedVars:New(LUIE.SVName, LUIE.SVVer, nil, LUIE.Defaults, profile)
    end
    -- -----------------------------------------------------------------------------

    LUIE.MigrateSplitModuleSavedVarsFromLuiESV()
    LUIE.RepairSplitModuleSavedVarsFromLegacy()
    LUIE.SeedCharacterModuleSavedVarsFromAccountWide()
    LUIE.PruneLegacyLuiESVDefaultProfileBranch()
    LUIE.MigrateChatOutputToCore()
    LUIE.MigrateTempSlashAlertsToChatAnnouncements()
end

--- - **EVENT_PLAYER_ACTIVATED **
-- Startup Info string.
--- @param eventId integer
--- @param initial boolean
local function LoadScreen(eventId, initial)
    eventManager:UnregisterForEvent(LUIE.name, eventId)
    -- Alert text alignment (default HUD layout is owned by the game HUD Editor)
    LUIE.ApplyAlertFrameAlignment()
    if not LUIE.SV.StartupInfo then
        LUIE.ChatOutput:Print(LUIE.FormatStartupChatMessage(), true)
    end
    if LUIE.SV.ShowChangeLog == true then
        LUIE.ChangelogScreen()
    end
end

-- Register events.
local function RegisterEvents()
    eventManager:RegisterForEvent(LUIE.name, EVENT_PLAYER_ACTIVATED, LoadScreen)
    -- -----------------------------------------------------------------------------
    -- Event registrations
    if LUIE.SV.SlashCommands_Enable or LUIE.SV.ChatAnnouncements_Enable then
        eventManager:RegisterForEvent(LUIE.name .. "ChatAnnouncements", EVENT_GUILD_SELF_JOINED_GUILD, LUIE.UpdateGuildData)
        eventManager:RegisterForEvent(LUIE.name .. "ChatAnnouncements", EVENT_GUILD_SELF_LEFT_GUILD, LUIE.UpdateGuildData)
    end
    -- LUIE.ApplySceneLogOverrides()
end

function LUIE:InitializeHooks()
    self.API_Hooks()
    -- Icon / skill / map / action-bar visual overrides only when CustomIcons is on.
    if LUIE.SV.CustomIcons then
        self.HookActionButton()
        -- self.HookSynergy() --TODO: Disabled due to performance issue. Investigating.
        self.InitializeHooksSkillAdvisor()
        self.HookGamePadIcons()
        self.HookGamePadStats()
        self.HookGamePadMap()

        self.HookKeyboardIcons()
        self.HookKeyboardStats()
        self.HookKeyboardMap()
    end

    self.RegisterDebugEnvironmentLogoutHooks()
end

--- - **EVENT_ADD_ON_LOADED **
-- LuiExtended Initialization.
--- @param eventId integer
--- @param addonName string
local function OnAddOnLoaded(eventId, addonName)
    if addonName ~= LUIE.name then
        return
    end
    -- -----------------------------------------------------------------------------
    -- Load saved variables
    LoadSavedVars()
    -- -----------------------------------------------------------------------------
    LUIE.UpdateGuildData(nil, nil, nil, nil)
    -- -----------------------------------------------------------------------------
    -- Initialize Hooks
    LUIE:InitializeHooks()
    -- -----------------------------------------------------------------------------
    -- Toggle Alert Frame Visibility if needed
    LUIE.SetupAlertFrameVisibility()
    LUIE.PlayerNameRaw = GetRawUnitName("player")
    LUIE.PlayerNameFormatted = zo_strformat("<<C:1>>", GetUnitName("player"))
    LUIE.PlayerDisplayName = zo_strformat("<<C:1>>", GetUnitDisplayName("player"))
    LUIE.PlayerFaction = GetUnitAlliance("player")
    -- -----------------------------------------------------------------------------
    -- LUIE-wide chat output (LCM / tabs / timestamps); independent of CA module
    LUIE.ChatOutput:InitializePrintRouting()
    -- -----------------------------------------------------------------------------
    -- Initialize enabled modules only (disabled modules must not run Initialize / migrations / UI wiring).
    if LUIE.SV.ChatAnnouncements_Enable then
        LUIE.ChatAnnouncements.Initialize(true)
    end
    if LUIE.SV.ActionBar_Enabled then
        LUIE.ActionBar.Initialize(true)
    end
    if LUIE.SV.CombatInfo_Enabled then
        LUIE.CombatInfo.Initialize(true)
    end
    if LUIE.SV.CombatText_Enabled then
        LUIE.CombatText.Initialize(true)
    end
    if LUIE.SV.InfoPanel_Enabled then
        LUIE.InfoPanel.Initialize(true)
    end
    if LUIE.SV.UnitFrames_Enabled then
        LUIE.UnitFrames.Initialize(true)
    end
    if LUIE.SV.SpellCastBuff_Enable then
        LUIE.SpellCastBuffs.Initialize(true)
    end
    if LUIE.SV.MiniMap_Enabled then
        LUIE.MiniMap.Initialize(true)
    end
    if LUIE.SV.SlashCommands_Enable then
        LUIE.SlashCommands.Initialize(true)
    end
    -- -----------------------------------------------------------------------------
    LUIE.ApplyZOBuffDebuffSuppression()
    LUIE.RegisterZOBuffDebuffSuppressionSettingListener()
    -- -----------------------------------------------------------------------------
    -- Load Timestamp Color
    LUIE.ChatOutput:UpdateTimeStampColor()
    -- -----------------------------------------------------------------------------
    -- Core settings always; module panels only when that module is enabled.
    LUIE.CreateSettings()
    if LUIE.SV.ChatAnnouncements_Enable then
        LUIE.ChatAnnouncements.CreateSettings()
    end
    if LUIE.SV.ActionBar_Enabled then
        LUIE.ActionBar.CreateSettings()
    end
    if LUIE.SV.CombatInfo_Enabled then
        LUIE.CombatInfo.CreateSettings()
    end
    if LUIE.SV.CombatText_Enabled then
        LUIE.CombatText.CreateSettings()
    end
    if LUIE.SV.InfoPanel_Enabled then
        LUIE.InfoPanel.CreateSettings()
    end
    if LUIE.SV.UnitFrames_Enabled then
        LUIE.UnitFrames.CreateSettings()
    end
    if LUIE.SV.SpellCastBuff_Enable then
        LUIE.SpellCastBuffs.CreateSettings()
    end
    if LUIE.SV.MiniMap_Enabled then
        LUIE.MiniMap.CreateSettings()
    end
    if LUIE.SV.SlashCommands_Enable then
        LUIE.SlashCommands.CreateSettings()
        LUIE.SlashCommands.MigrateSettings()
    end
    -- -----------------------------------------------------------------------------
    if LUIE.SlashCommandRegistry then
        LUIE.SlashCommandRegistry.ApplyPostInitSlashCommandIntegration()
    else
        SLASH_COMMANDS["/luie"] = LUIE.OnLuieSlashCommand
    end
    -- -----------------------------------------------------------------------------
    -- Register global event listeners
    RegisterEvents()
    LUIE.ScheduleDebugEnvironmentReloadChat()
    -- Dev locale audit: enable lang/_LocalizationCoverage_Dev.lua in LuiExtended.addon, then:
    -- if LUIE_ScheduleLocalizationCoverageReport then LUIE_ScheduleLocalizationCoverageReport() end
    --
    eventManager:UnregisterForEvent(addonName, eventId)
end

eventManager:RegisterForEvent(LUIE.name, EVENT_ADD_ON_LOADED, OnAddOnLoaded)
