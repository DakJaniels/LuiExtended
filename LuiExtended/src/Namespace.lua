-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

-- -----------------------------------------------------------------------------
--- **LuiExtended** namespace bootstrap.
---
--- Loaded first (before lang/_RegisterStrings.lua) so localization helpers can be attached
--- to the addon table instead of leaking into _G. The remainder of the namespace is
--- populated by src/LuiExtended.lua.
---
--- @class (partial) LuiExtended
LUIE = {}
LUIE.__index = LUIE
LUIE.tag = "LUIE"
LUIE.name = "LuiExtended"
