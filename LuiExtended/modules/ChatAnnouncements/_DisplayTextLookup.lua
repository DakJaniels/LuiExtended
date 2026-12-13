-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

--- @class (partial) LUIE.ChatAnnouncements
local ChatAnnouncements = LUIE.ChatAnnouncements

-- -----------------------------------------------------------------------------
-- Shared EVENT_DISPLAY_ANNOUNCEMENT text lookup helpers.
-- Used by the ChatAnnouncements*Display.lua classifiers. Each string id is resolved with
-- GetString so lookups match the client's active language.
-- -----------------------------------------------------------------------------

--- Adds the localized text of every string id to an existing lookup table.
--- @param lookup table<string, any> Table to add to, keyed by localized text.
--- @param stringIds integer[] LUIE string ids to resolve with GetString.
--- @param lookupValue any Value stored for each text (defaults to true).
function ChatAnnouncements.AddPrimaryTextLookup(lookup, stringIds, lookupValue)
    if lookupValue == nil then
        lookupValue = true
    end
    for stringIndex = 1, #stringIds do
        lookup[GetString(stringIds[stringIndex])] = lookupValue
    end
end

--- Creates a new lookup table keyed by the localized text of every string id.
--- @param stringIds integer[] LUIE string ids to resolve with GetString.
--- @return table<string, boolean> lookup
function ChatAnnouncements.CreatePrimaryTextLookup(stringIds)
    local lookup = {}
    ChatAnnouncements.AddPrimaryTextLookup(lookup, stringIds, true)
    return lookup
end
