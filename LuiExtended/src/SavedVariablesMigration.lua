-- -----------------------------------------------------------------------------
--  LuiExtended - SavedVariables migration (per-megaserver profile + per-module globals)
--  See ZO_SavedVars in esoui/libraries/utility/zo_savedvars.lua for path layout.
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

local GetDisplayName = GetDisplayName
local GetString = GetString
local ZO_DeepTableCopy = ZO_DeepTableCopy
local zo_strformat = zo_strformat
local pairs = pairs
local ipairs = ipairs
local type = type
local tostring = tostring

--- Written by `ZO_SavedVars` into every character-id keyed leaf (see `GetNewSavedVars` in ZO_SavedVars.lua); per-character metadata, never settings.
local LAST_CHARACTER_NAME_KEY = "$LastCharacterName"

--- Saved-variable key for the logged-in character (matches `ZO_SavedVars:NewCharacterIdSettings`).
--- @return string
function LUIE.GetCharacterSavedVarsKey()
    return GetCurrentCharacterId()
end

--- Character-specific saved vars keyed by character id. `ZO_SavedVars` moves an existing name-keyed leaf to the id key on creation.
--- @param globalName string
--- @param defaults table
--- @param profile string|nil Defaults to `LUIE.SavedVarsProfile`.
--- @return table
function LUIE.CreateCharacterSavedVars(globalName, defaults, profile)
    return ZO_SavedVars:NewCharacterIdSettings(globalName, LUIE.SVVer, nil, defaults, profile or LUIE.SavedVarsProfile)
end

--- Display label for a saved-vars bucket key: last known character name for id keys, the key itself otherwise.
--- @param bucketKey string
--- @param bucketTable table|nil
--- @return string
function LUIE.GetCharacterSavedVarsLabel(bucketKey, bucketTable)
    if type(bucketTable) == "table" and type(bucketTable[LAST_CHARACTER_NAME_KEY]) == "string" then
        return bucketTable[LAST_CHARACTER_NAME_KEY]
    end
    return bucketKey
end

--- Character name (as returned by `GetUnitName("player")`) to character id for every character on this account and server.
--- @return table<string, string>
local function GetCharacterIdsByName()
    local characterIdsByName = {}
    for characterIndex = 1, GetNumCharacters() do
        local characterName, _, _, _, _, _, characterId = GetCharacterInfo(characterIndex)
        characterIdsByName[zo_strformat("<<1>>", characterName)] = characterId
    end
    return characterIdsByName
end

--- @param destinationTable table
--- @param sourceTable table
local function ShallowMergeTableSkipVersion(destinationTable, sourceTable)
    for key, value in pairs(sourceTable) do
        if key ~= "version" and key ~= LAST_CHARACTER_NAME_KEY then
            if type(value) == "table" then
                if destinationTable[key] == nil then
                    destinationTable[key] = {}
                end
                ZO_DeepTableCopy(value, destinationTable[key])
            else
                destinationTable[key] = value
            end
        end
    end
end

--- Merge keys from legacy display subtree into the megaserver row when both exist (fixes empty-shell @account rows created before legacy `Default` data was copied).
--- @param destinationSubtree table
--- @param sourceSubtree table
local function MergeDisplaySubtreeMissingFromLegacy(destinationSubtree, sourceSubtree)
    if type(destinationSubtree) ~= "table" or type(sourceSubtree) ~= "table" then
        return
    end
    for key, value in pairs(sourceSubtree) do
        if key == "$AccountWide" and type(value) == "table" then
            if destinationSubtree[key] == nil then
                destinationSubtree[key] = {}
                ZO_DeepTableCopy(value, destinationSubtree[key])
            else
                ShallowMergeTableSkipVersion(destinationSubtree[key], value)
            end
        elseif type(value) == "table" and key ~= "$AccountWide" then
            if destinationSubtree[key] == nil then
                destinationSubtree[key] = {}
                ZO_DeepTableCopy(value, destinationSubtree[key])
            else
                ShallowMergeTableSkipVersion(destinationSubtree[key], value)
            end
        elseif destinationSubtree[key] == nil then
            if type(value) == "table" then
                destinationSubtree[key] = {}
                ZO_DeepTableCopy(value, destinationSubtree[key])
            else
                destinationSubtree[key] = value
            end
        end
    end
end

--- Raw `LUIESV` / `_G[LUIE.SVName]` account-wide leaf (`$AccountWide`) for the active megaserver profile.
--- Used for legacy keys that remain on core SV (e.g. `AdjustVars*`).
--- @return table
function LUIE.GetCoreAccountWideRawTable()
    local savedVarsRoot = _G[LUIE.SVName]
    local profile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local displayName = GetDisplayName()
    savedVarsRoot[profile] = savedVarsRoot[profile] or {}
    savedVarsRoot[profile][displayName] = savedVarsRoot[profile][displayName] or {}
    savedVarsRoot[profile][displayName]["$AccountWide"] = savedVarsRoot[profile][displayName]["$AccountWide"] or {}
    return savedVarsRoot[profile][displayName]["$AccountWide"]
end

--- Account-wide toggle for per-character LuiExtended profiles (stored on `$AccountWide`, not on character core `LUIE.SV`).
--- @return boolean
function LUIE.IsCharacterSpecificSavedVarsEnabled()
    local accountWideTable = LUIE.GetCoreAccountWideRawTable()
    return accountWideTable.CharacterSpecificSV == true
end

--- If legacy ZO profile `"Default"` holds this @DisplayName, merge or copy into the megaserver profile branch.
function LUIE.MigrateDisplaySubtreeFromLegacyProfile()
    local savedVarsRoot = _G[LUIE.SVName]
    if not savedVarsRoot then
        return
    end
    local legacyProfile = LUIE.LegacySavedVarsProfile
    local worldProfile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local displayName = GetDisplayName()
    if not savedVarsRoot[legacyProfile] or not savedVarsRoot[legacyProfile][displayName] then
        return
    end
    if not savedVarsRoot[worldProfile] or not savedVarsRoot[worldProfile][displayName] then
        savedVarsRoot[worldProfile] = savedVarsRoot[worldProfile] or {}
        savedVarsRoot[worldProfile][displayName] = {}
        ZO_DeepTableCopy(savedVarsRoot[legacyProfile][displayName], savedVarsRoot[worldProfile][displayName])
        return
    end
    MergeDisplaySubtreeMissingFromLegacy(savedVarsRoot[worldProfile][displayName], savedVarsRoot[legacyProfile][displayName])
end

--- @param globalName string
--- @param profile string
--- @param displayName string
--- @return table|nil
local function GetRawAccountWideLeaf(globalName, profile, displayName)
    local savedVarsGlobal = _G[globalName]
    if not savedVarsGlobal or not savedVarsGlobal[profile] or not savedVarsGlobal[profile][displayName] then
        return nil
    end
    return savedVarsGlobal[profile][displayName]["$AccountWide"]
end

--- @param globalName string
--- @param profile string
--- @param displayName string
--- @param characterKey string
--- @return table|nil
local function GetRawCharacterLeaf(globalName, profile, displayName, characterKey)
    local savedVarsGlobal = _G[globalName]
    if not savedVarsGlobal or not savedVarsGlobal[profile] or not savedVarsGlobal[profile][displayName] then
        return nil
    end
    return savedVarsGlobal[profile][displayName][characterKey]
end

--- @return table
local function BuildModuleDefaultsLookup()
    return
    {
        UnitFrames = LUIE.UnitFrames.Defaults,
        CombatText = LUIE.CombatText.Defaults,
        ChatAnnouncements = LUIE.ChatAnnouncements.Defaults,
        SpellCastBuffs = LUIE.SpellCastBuffs.Defaults,
        ActionBar = LUIE.ActionBar.Defaults,
        InfoPanel = LUIE.InfoPanel.Defaults,
        SlashCommands = LUIE.SlashCommands.Defaults,
        CombatInfo = LUIE.CombatInfo.Defaults,
        MiniMap = LUIE.MiniMap.Defaults,
    }
end

--- Move each module namespace from one `LUIESV` profile row into split module globals, clearing keys on the legacy bucket.
--- @param coreSavedVarsRoot table
--- @param profile string
--- @param isCharacterSpecific boolean
--- @param savedVarsVersion integer
--- @param moduleDefaults table
--- @param displayName string
local function MigrateModuleNamespacesFromLuiESVProfile(coreSavedVarsRoot, profile, isCharacterSpecific, savedVarsVersion, moduleDefaults, displayName)
    for _, moduleKey in ipairs(LUIE.ModuleSavedVarNamespaceKeys) do
        local globalName = LUIE.ModuleSavedVarNames[moduleKey]
        local defaults = moduleDefaults[moduleKey]
        if globalName and defaults then
            if isCharacterSpecific then
                local displayRoot = coreSavedVarsRoot and coreSavedVarsRoot[profile] and coreSavedVarsRoot[profile][displayName]
                if displayRoot then
                    local moduleSavedVars = LUIE.CreateCharacterSavedVars(globalName, defaults, profile)
                    local playerName = GetUnitName("player")
                    local currentCharacterId = LUIE.GetCharacterSavedVarsKey()
                    local characterIdsByName = GetCharacterIdsByName()
                    for characterKey, characterBucket in pairs(displayRoot) do
                        if characterKey ~= "$AccountWide" and type(characterBucket) == "table" then
                            local legacyModuleTable = characterBucket[moduleKey]
                            if legacyModuleTable and type(legacyModuleTable) == "table" then
                                if characterKey == playerName or characterKey == currentCharacterId then
                                    ShallowMergeTableSkipVersion(moduleSavedVars, legacyModuleTable)
                                else
                                    local destinationKey = characterIdsByName[characterKey] or characterKey
                                    local savedVarsGlobal = _G[globalName]
                                    savedVarsGlobal[profile] = savedVarsGlobal[profile] or {}
                                    savedVarsGlobal[profile][displayName] = savedVarsGlobal[profile][displayName] or {}
                                    if not savedVarsGlobal[profile][displayName][destinationKey] then
                                        savedVarsGlobal[profile][displayName][destinationKey] = {}
                                    end
                                    local characterDestination = savedVarsGlobal[profile][displayName][destinationKey]
                                    if characterDestination.version == nil or characterDestination.version < savedVarsVersion then
                                        ZO_ClearTable(characterDestination)
                                        characterDestination.version = savedVarsVersion
                                    end
                                    ShallowMergeTableSkipVersion(characterDestination, legacyModuleTable)
                                end
                                characterBucket[moduleKey] = nil
                            end
                        end
                    end
                end
            else
                local moduleSavedVars = ZO_SavedVars:NewAccountWide(globalName, savedVarsVersion, nil, defaults, profile)
                local legacyAccountWideLeaf = GetRawAccountWideLeaf(LUIE.SVName, profile, displayName)
                local legacyModuleTable = legacyAccountWideLeaf and legacyAccountWideLeaf[moduleKey]
                if legacyModuleTable and type(legacyModuleTable) == "table" then
                    ShallowMergeTableSkipVersion(moduleSavedVars, legacyModuleTable)
                    legacyAccountWideLeaf[moduleKey] = nil
                end
            end
        end
    end
end

--- @param coreSavedVarsRoot table
--- @param profile string
--- @param displayName string
--- @param isCharacterSpecific boolean
--- @return integer
local function CountLegacyModuleNamespacesInLuiESVProfile(coreSavedVarsRoot, profile, displayName, isCharacterSpecific)
    local displayRoot = coreSavedVarsRoot and coreSavedVarsRoot[profile] and coreSavedVarsRoot[profile][displayName]
    if not displayRoot then
        return 0
    end
    local namespaceCount = 0
    local function CountModuleNamespacesInBucket(bucket)
        if type(bucket) ~= "table" then
            return
        end
        for _, moduleKey in ipairs(LUIE.ModuleSavedVarNamespaceKeys) do
            if bucket[moduleKey] ~= nil then
                namespaceCount = namespaceCount + 1
            end
        end
    end
    if isCharacterSpecific then
        for characterKey, characterBucket in pairs(displayRoot) do
            if characterKey ~= "$AccountWide" and type(characterBucket) == "table" then
                CountModuleNamespacesInBucket(characterBucket)
            end
        end
    else
        CountModuleNamespacesInBucket(displayRoot["$AccountWide"])
    end
    return namespaceCount
end

--- After core `LUIE.SV` exists: move each module namespace from `LUIESV` into its own global, then clear the old namespace key.
function LUIE.MigrateSplitModuleSavedVarsFromLuiESV()
    if LUIE.IsMigrationDone("split_module_saved_vars_v1") then
        return
    end

    local profile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local displayName = GetDisplayName()
    local isCharacterSpecific = LUIE.IsCharacterSpecificSavedVarsEnabled()
    local savedVarsVersion = LUIE.SVVer
    local moduleDefaults = BuildModuleDefaultsLookup()
    local coreSavedVarsRoot = _G[LUIE.SVName]

    MigrateModuleNamespacesFromLuiESVProfile(coreSavedVarsRoot, profile, isCharacterSpecific, savedVarsVersion, moduleDefaults, displayName)

    LUIE.MarkMigrationDone("split_module_saved_vars_v1")
end

--- Repair: migrate any module namespaces still present under `LUIESV` for this account (including profile `Default` after v1 only scanned the megaserver row, or after partial backup restore).
function LUIE.RepairSplitModuleSavedVarsFromLegacy()
    if LUIE.IsMigrationDone("split_module_saved_vars_v2") then
        return
    end
    if not LUIE.SV then
        return
    end

    local coreSavedVarsRoot = _G[LUIE.SVName]
    if not coreSavedVarsRoot then
        return
    end

    local isCharacterSpecific = LUIE.IsCharacterSpecificSavedVarsEnabled()
    local savedVarsVersion = LUIE.SVVer
    local displayName = GetDisplayName()
    local moduleDefaults = BuildModuleDefaultsLookup()
    local worldProfile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local legacyProfile = LUIE.LegacySavedVarsProfile

    MigrateModuleNamespacesFromLuiESVProfile(coreSavedVarsRoot, worldProfile, isCharacterSpecific, savedVarsVersion, moduleDefaults, displayName)
    if legacyProfile ~= worldProfile then
        MigrateModuleNamespacesFromLuiESVProfile(coreSavedVarsRoot, legacyProfile, isCharacterSpecific, savedVarsVersion, moduleDefaults, displayName)
    end

    if CountLegacyModuleNamespacesInLuiESVProfile(coreSavedVarsRoot, worldProfile, displayName, isCharacterSpecific) > 0 then
        return
    end
    if legacyProfile ~= worldProfile and CountLegacyModuleNamespacesInLuiESVProfile(coreSavedVarsRoot, legacyProfile, displayName, isCharacterSpecific) > 0 then
        return
    end

    LUIE.MarkMigrationDone("split_module_saved_vars_v2")
end

--- @param displayName string
--- @return boolean
function LUIE.LuiESVLegacyModuleNamespacesEmptyForDisplay(displayName)
    if not LUIE.SV then
        return true
    end
    local coreSavedVarsRoot = _G[LUIE.SVName]
    if not coreSavedVarsRoot then
        return true
    end
    local isCharacterSpecific = LUIE.IsCharacterSpecificSavedVarsEnabled()
    local worldProfile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local legacyProfile = LUIE.LegacySavedVarsProfile
    if CountLegacyModuleNamespacesInLuiESVProfile(coreSavedVarsRoot, worldProfile, displayName, isCharacterSpecific) > 0 then
        return false
    end
    if legacyProfile ~= worldProfile and CountLegacyModuleNamespacesInLuiESVProfile(coreSavedVarsRoot, legacyProfile, displayName, isCharacterSpecific) > 0 then
        return false
    end
    return true
end

--- Count non-version keys in a raw saved-vars leaf (cheap “populated” signal for diagnostics).
--- @param leaf table|nil
--- @return integer
function LUIE.SavedVarsRawLeafNonVersionKeyCount(leaf)
    if type(leaf) ~= "table" then
        return 0
    end
    local nonVersionKeyCount = 0
    for key in pairs(leaf) do
        if key ~= "version" and key ~= LAST_CHARACTER_NAME_KEY then
            nonVersionKeyCount = nonVersionKeyCount + 1
        end
    end
    return nonVersionKeyCount
end

--- Print SavedVariables migration diagnostics to chat (`/luie svstatus`).
function LUIE.PrintSavedVariablesMigrationStatus()
    local migrations = LUIE.SV and LUIE.SV.Migrations
    local function GetMigrationFlagText(migrationKey)
        return migrations and migrations[migrationKey] == true and "true" or "false"
    end

    local worldProfile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local legacyProfile = LUIE.LegacySavedVarsProfile
    local displayName = GetDisplayName()
    local isCharacterSpecific = LUIE.IsCharacterSpecificSavedVarsEnabled()

    LUIE.ChatOutput:Print(GetString(LUIE_STRING_SV_STATUS_HEADER), true)
    LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_WORLD_PROFILE), tostring(worldProfile)), true)
    LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_DISPLAY_NAME), displayName), true)
    LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_CHAR_SPECIFIC), tostring(isCharacterSpecific)), true)
    LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_SPLIT_V1), GetMigrationFlagText("split_module_saved_vars_v1")), true)
    LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_SPLIT_V2), GetMigrationFlagText("split_module_saved_vars_v2")), true)
    LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_PRUNED_V1), GetMigrationFlagText("lui_pruned_legacy_default_profile_v1")), true)

    local coreSavedVarsRoot = _G[LUIE.SVName]
    if type(coreSavedVarsRoot) == "table" then
        local hasLegacyProfileBranch = coreSavedVarsRoot[legacyProfile] ~= nil and coreSavedVarsRoot[legacyProfile][displayName] ~= nil
        local hasWorldProfileBranch = coreSavedVarsRoot[worldProfile] ~= nil and coreSavedVarsRoot[worldProfile][displayName] ~= nil
        LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_DEFAULT_EXISTS), tostring(hasLegacyProfileBranch)), true)
        LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_WORLD_EXISTS), tostring(worldProfile), tostring(hasWorldProfileBranch)), true)
        local legacyProfileNamespaceCount = CountLegacyModuleNamespacesInLuiESVProfile(coreSavedVarsRoot, legacyProfile, displayName, isCharacterSpecific)
        local worldProfileNamespaceCount = CountLegacyModuleNamespacesInLuiESVProfile(coreSavedVarsRoot, worldProfile, displayName, isCharacterSpecific)
        LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_LEGACY_NS_DEFAULT), tostring(legacyProfileNamespaceCount)), true)
        LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_LEGACY_NS_WORLD), tostring(worldProfileNamespaceCount)), true)
    else
        LUIE.ChatOutput:Print(GetString(LUIE_STRING_SV_STATUS_ROOT_MISSING), true)
    end

    for _, moduleKey in ipairs(LUIE.ModuleSavedVarNamespaceKeys) do
        local globalName = LUIE.ModuleSavedVarNames[moduleKey]
        if globalName then
            local leaf
            if isCharacterSpecific then
                leaf = GetRawCharacterLeaf(globalName, worldProfile, displayName, LUIE.GetCharacterSavedVarsKey())
            else
                leaf = GetRawAccountWideLeaf(globalName, worldProfile, displayName)
            end
            local nonVersionKeyCount = LUIE.SavedVarsRawLeafNonVersionKeyCount(leaf)
            LUIE.ChatOutput:Print(zo_strformat(GetString(LUIE_STRING_SV_STATUS_RAW_LEAF_KEYS), globalName, tostring(nonVersionKeyCount)), true)
        end
    end
end

--- After per-module globals are live, remove the duplicate ZO profile branch `LUIESV["Default"][@DisplayName]`
--- so the SavedVariables file stops carrying two copies of the same account (megaserver profile is canonical).
--- Safe once split migrations completed and legacy module namespaces are gone from `LUIESV` for this display name.
function LUIE.PruneLegacyLuiESVDefaultProfileBranch()
    if LUIE.IsMigrationDone("lui_pruned_legacy_default_profile_v1") then
        return
    end
    if not LUIE.IsMigrationDone("split_module_saved_vars_v1") then
        return
    end
    if not LUIE.IsMigrationDone("split_module_saved_vars_v2") then
        return
    end

    local savedVarsRoot = _G[LUIE.SVName]
    if not savedVarsRoot then
        return
    end

    local legacyProfile = LUIE.LegacySavedVarsProfile
    local worldProfile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local displayName = GetDisplayName()

    if legacyProfile == worldProfile then
        LUIE.MarkMigrationDone("lui_pruned_legacy_default_profile_v1")
        return
    end

    -- Do not drop the legacy branch unless the megaserver profile has a subtree for this @name (avoids wiping the only copy).
    if not (savedVarsRoot[worldProfile] and savedVarsRoot[worldProfile][displayName]) then
        return
    end

    if savedVarsRoot[legacyProfile] and savedVarsRoot[legacyProfile][displayName] then
        savedVarsRoot[legacyProfile][displayName] = nil
    end

    LUIE.MarkMigrationDone("lui_pruned_legacy_default_profile_v1")
end

--- Raw account-wide module leaf on a split global (`namespace == nil` in `ZO_SavedVars`).
--- @param globalName string
--- @return table|nil
function LUIE.GetRawModuleAccountWideLeaf(globalName)
    local profile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    return GetRawAccountWideLeaf(globalName, profile, GetDisplayName())
end

--- Raw character module leaf on a split global (for migrations that predate `CombatInfo.Initialize`).
--- @param globalName string
--- @return table|nil
function LUIE.GetRawModuleCharacterLeaf(globalName)
    local profile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    return GetRawCharacterLeaf(globalName, profile, GetDisplayName(), LUIE.GetCharacterSavedVarsKey())
end

--- When character profiles were enabled but modules still bound account-wide, module data may only exist on `$AccountWide` split leaves. Seed the current character raw leaf from account-wide for keys not yet present (does not overwrite).
function LUIE.SeedCharacterModuleSavedVarsFromAccountWide()
    if not LUIE.IsCharacterSpecificSavedVarsEnabled() then
        return
    end

    local profile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local displayName = GetDisplayName()
    local characterKey = LUIE.GetCharacterSavedVarsKey()

    for _, moduleKey in ipairs(LUIE.ModuleSavedVarNamespaceKeys) do
        local globalName = LUIE.ModuleSavedVarNames[moduleKey]
        if globalName then
            local accountWideLeaf = GetRawAccountWideLeaf(globalName, profile, displayName)
            if type(accountWideLeaf) == "table" and LUIE.SavedVarsRawLeafNonVersionKeyCount(accountWideLeaf) > 0 then
                local characterLeaf = GetRawCharacterLeaf(globalName, profile, displayName, characterKey)
                local characterLeafKeyCount = LUIE.SavedVarsRawLeafNonVersionKeyCount(characterLeaf)
                if characterLeaf == nil or characterLeafKeyCount == 0 then
                    local savedVarsGlobal = _G[globalName]
                    savedVarsGlobal[profile] = savedVarsGlobal[profile] or {}
                    savedVarsGlobal[profile][displayName] = savedVarsGlobal[profile][displayName] or {}
                    if characterLeaf == nil then
                        savedVarsGlobal[profile][displayName][characterKey] = {}
                        characterLeaf = savedVarsGlobal[profile][displayName][characterKey]
                    end
                    ShallowMergeTableSkipVersion(characterLeaf, accountWideLeaf)
                end
            end
        end
    end
end

-- -----------------------------------------------------------------------------
--  Chat output settings: LUIE_ChatAnnouncements_SV -> LUIESV.ChatOutput (account-wide routing)
-- -----------------------------------------------------------------------------

local CHAT_OUTPUT_MIGRATION_KEYS =
{
    "ChatMethod",
    "ChatBypassFormat",
    "TimeStamp",
    "TimeStampFormat",
}

--- Copy legacy chat routing keys from Chat Announcements module SV into `LUIE.SV.ChatOutput`.
--- Tab/timestamp preferences become account-wide (or per-character when `CharacterSpecificSV` is on).
function LUIE.MigrateChatOutputToCore()
    if not LUIE.SV or LUIE.IsMigrationDone("chat_output_to_core") then
        return
    end

    LUIE.SV.ChatOutput = LUIE.SV.ChatOutput or {}
    local chatOutputSettings = LUIE.SV.ChatOutput

    local globalName = LUIE.ModuleSavedVarNames.ChatAnnouncements
    local legacyChatSettings = LUIE.GetRawModuleAccountWideLeaf(globalName)
    if LUIE.IsCharacterSpecificSavedVarsEnabled() then
        local characterChatSettings = LUIE.GetRawModuleCharacterLeaf(globalName)
        if characterChatSettings then
            legacyChatSettings = characterChatSettings
        end
    end

    if type(legacyChatSettings) == "table" then
        for _, key in ipairs(CHAT_OUTPUT_MIGRATION_KEYS) do
            if legacyChatSettings[key] ~= nil then
                chatOutputSettings[key] = legacyChatSettings[key]
            end
        end
        if type(legacyChatSettings.ChatTab) == "table" then
            chatOutputSettings.ChatTab = chatOutputSettings.ChatTab or {}
            ZO_DeepTableCopy(legacyChatSettings.ChatTab, chatOutputSettings.ChatTab)
        end
        if type(legacyChatSettings.TimeStampColor) == "table" then
            chatOutputSettings.TimeStampColor = { unpack(legacyChatSettings.TimeStampColor) }
        end
        if type(legacyChatSettings.Social) == "table" then
            chatOutputSettings.Social = chatOutputSettings.Social or {}
            if legacyChatSettings.Social.FriendStatusCA ~= nil then
                chatOutputSettings.Social.FriendStatusCA = legacyChatSettings.Social.FriendStatusCA
            end
            if legacyChatSettings.Social.FriendIgnoreCA ~= nil then
                chatOutputSettings.Social.FriendIgnoreCA = legacyChatSettings.Social.FriendIgnoreCA
            end
        end
    end

    chatOutputSettings.Social = chatOutputSettings.Social or {}
    if chatOutputSettings.Social.FriendStatusCA == nil then
        chatOutputSettings.Social.FriendStatusCA = LUIE.Defaults.ChatOutput.Social.FriendStatusCA
    end
    if chatOutputSettings.Social.FriendIgnoreCA == nil then
        chatOutputSettings.Social.FriendIgnoreCA = LUIE.Defaults.ChatOutput.Social.FriendIgnoreCA
    end

    LUIE.MarkMigrationDone("chat_output_to_core")
end

--- Move deprecated core `TempAlert*` slash toggles into Chat Announcements `Notify.*` and remove legacy keys.
function LUIE.MigrateTempSlashAlertsToChatAnnouncements()
    if not LUIE.SV or LUIE.IsMigrationDone("temp_slash_alerts_to_ca") then
        return
    end

    local coreAccountWideTable = LUIE.GetCoreAccountWideRawTable()
    local globalName = LUIE.ModuleSavedVarNames.ChatAnnouncements
    local profile = LUIE.SavedVarsProfile or LUIE.LegacySavedVarsProfile
    local defaults = LUIE.ChatAnnouncements.Defaults
    local chatAnnouncementsSavedVars
    if LUIE.IsCharacterSpecificSavedVarsEnabled() then
        chatAnnouncementsSavedVars = LUIE.CreateCharacterSavedVars(globalName, defaults, profile)
    else
        chatAnnouncementsSavedVars = ZO_SavedVars:NewAccountWide(globalName, LUIE.SVVer, nil, defaults, profile)
    end

    chatAnnouncementsSavedVars.Notify = chatAnnouncementsSavedVars.Notify or {}
    local notifySettings = chatAnnouncementsSavedVars.Notify

    if coreAccountWideTable.TempAlertHome == true then
        notifySettings.SlashHomeAlert = true
        notifySettings.SlashHomeCA = true
    end
    if coreAccountWideTable.TempAlertCampaign == true then
        notifySettings.SlashCampaignAlert = true
        notifySettings.SlashCampaignCA = true
        notifySettings.CampaignQueueAlert = true
        notifySettings.CampaignQueueCA = true
    end
    if coreAccountWideTable.TempAlertOutfit == true then
        notifySettings.OutfitEquipAlert = true
        notifySettings.OutfitEquipCA = true
    end

    coreAccountWideTable.TempAlertHome = nil
    coreAccountWideTable.TempAlertCampaign = nil
    coreAccountWideTable.TempAlertOutfit = nil
    if LUIE.SV then
        LUIE.SV.TempAlertHome = nil
        LUIE.SV.TempAlertCampaign = nil
        LUIE.SV.TempAlertOutfit = nil
    end

    LUIE.MarkMigrationDone("temp_slash_alerts_to_ca")
end
