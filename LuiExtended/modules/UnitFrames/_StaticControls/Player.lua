-- -----------------------------------------------------------------------------
--  LuiExtended - Player custom frame static controls
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

local UnitFrames = LUIE.UnitFrames

--- @class UnitFrames.CustomFrameObject
local FrameObject = UnitFrames.CustomFrameObject

function FrameObject:UpdatePlayerFrameStaticControls()
    FrameObject.UpdateStaticControlClassIcon(self)
    FrameObject.UpdateStaticControlFriendIcon(self)
    FrameObject.UpdateTopInfoOverlandIcon(self)
    FrameObject.UpdateStaticControlNameLabel(self, "player")
    FrameObject.UpdateStaticControlLevelRow(self)
    FrameObject.LayoutTopInfoPlayer(self)
    FrameObject.UpdateStaticControlTitleAndAva(self)
    FrameObject.UpdateStaticControlDeadAndGroupAlpha(self)
end

return FrameObject
