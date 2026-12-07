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

--- - **EVENT_PLAYER_ACTIVATED **
-- Startup Info string.
--- @param eventId integer
--- @param initial boolean
local function LoadScreen(eventId, initial)
    eventManager:UnregisterForEvent(LUIE.name, eventId)
    if not LUIE.SV.StartupInfo then
        LUIE.ChatOutput:Print(LUIE.FormatStartupChatMessage(), true)
    end
    if LibDebugLogger then
        LibDebugLogger:ClearLog()
    end
end

--- - **EVENT_ADD_ON_LOADED **
-- LuiExtended Initialization.
--- @param eventId integer
--- @param addonName string
local function OnAddOnLoaded(eventId, addonName)
    if addonName ~= LUIE.name then
        return
    end
    LUIE.SavedVarsProfile = GetWorldName()
    LUIE.MigrateDisplaySubtreeFromLegacyProfile()
    -- -----------------------------------------------------------------------------
    -- Load saved variables
    -- Addon options
    LUIE.SV = ZO_SavedVars:NewAccountWide(LUIE.SVName, LUIE.SVVer, nil, LUIE.Defaults, LUIE.SavedVarsProfile)
    if LUIE.IsCharacterSpecificSavedVarsEnabled() then
        LUIE.SV = ZO_SavedVars:New(LUIE.SVName, LUIE.SVVer, nil, LUIE.Defaults, LUIE.SavedVarsProfile)
    end
    LUIE.MigrateSplitModuleSavedVarsFromLuiESV()
    LUIE.RepairSplitModuleSavedVarsFromLegacy()
    LUIE.SeedCharacterModuleSavedVarsFromAccountWide()
    LUIE.PruneLegacyLuiESVDefaultProfileBranch()
    LUIE.MigrateChatOutputToCore()
    LUIE.MigrateTempSlashAlertsToChatAnnouncements()
    LUIE.UpdateGuildData(nil, nil, nil, nil)
    -- -----------------------------------------------------------------------------
    -- Initialize Hooks
    LUIE.API_Hooks()
    if LUIE.SV.CustomIcons then
        LUIE.HookActionButton()
        LUIE.InitializeHooksSkillAdvisor()
        LUIE.HookGamePadIcons()
        LUIE.HookGamePadStats()
        LUIE.HookGamePadMap()
    end
    LUIE.RegisterDebugEnvironmentLogoutHooks()
    -- -----------------------------------------------------------------------------
    -- Toggle Alert Frame Visibility if needed
    LUIE.SetupAlertFrameVisibility()
    LUIE.PlayerNameRaw = GetRawUnitName("player")
    LUIE.PlayerNameFormatted = zo_strformat("<<C:1>>", GetUnitName("player"))
    LUIE.PlayerDisplayName = zo_strformat("<<C:1>>", GetUnitDisplayName("player"))
    LUIE.PlayerFaction = GetUnitAlliance("player")
    -- -----------------------------------------------------------------------------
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
    LUIE.CreateConsoleSettings()
    if LUIE.SV.ChatAnnouncements_Enable then
        LUIE.ChatAnnouncements.CreateConsoleSettings()
    end
    if LUIE.SV.ActionBar_Enabled then
        LUIE.ActionBar.CreateConsoleSettings()
    end
    if LUIE.SV.CombatInfo_Enabled then
        LUIE.CombatInfo.CreateConsoleSettings()
    end
    if LUIE.SV.CombatText_Enabled then
        LUIE.CombatText.CreateConsoleSettings()
    end
    if LUIE.SV.InfoPanel_Enabled then
        LUIE.InfoPanel.CreateConsoleSettings()
    end
    if LUIE.SV.UnitFrames_Enabled then
        LUIE.UnitFrames.CreateConsoleSettings()
    end
    if LUIE.SV.SpellCastBuff_Enable then
        LUIE.SpellCastBuffs.CreateConsoleSettings()
    end
    if LUIE.SV.MiniMap_Enabled then
        LUIE.MiniMap.CreateConsoleSettings()
    end
    if LUIE.SV.SlashCommands_Enable then
        LUIE.SlashCommands.CreateConsoleSettings()
    end
    -- -----------------------------------------------------------------------------
    -- Register global event listeners
    eventManager:RegisterForEvent(LUIE.name, EVENT_PLAYER_ACTIVATED, LoadScreen)
    --
    if LUIE.SlashCommandRegistry then
        LUIE.SlashCommandRegistry.ApplyPostInitSlashCommandIntegration()
    else
        SLASH_COMMANDS["/luie"] = LUIE.OnLuieSlashCommand
    end
    --
    -- Event registrations
    if LUIE.SV.SlashCommands_Enable or LUIE.SV.ChatAnnouncements_Enable then
        eventManager:RegisterForEvent(LUIE.name .. "ChatAnnouncements", EVENT_GUILD_SELF_JOINED_GUILD, LUIE.UpdateGuildData)
        eventManager:RegisterForEvent(LUIE.name .. "ChatAnnouncements", EVENT_GUILD_SELF_LEFT_GUILD, LUIE.UpdateGuildData)
    end
    -- -----------------------------------------------------------------------------
    LUIE.ScheduleDebugEnvironmentReloadChat()
    -- Dev locale audit: enable lang/_LocalizationCoverage_Dev.lua in LuiExtended.addon, then:
    -- if LUIE_ScheduleLocalizationCoverageReport then LUIE_ScheduleLocalizationCoverageReport() end
    eventManager:UnregisterForEvent(addonName, eventId)
end

eventManager:RegisterForEvent(LUIE.name, EVENT_ADD_ON_LOADED, OnAddOnLoaded)
