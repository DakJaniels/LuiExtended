-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE
--- @class (partial) LUIE.MiniMap
local MiniMap = LUIE.MiniMap

--- Centre character arrow (`LUIE_MiniMap_Player`, GetMapPlayerPosition heading) and camera arrow
--- (`LUIE_MiniMap_PlayerCam`, GetPlayerCameraHeading). Both use the world-map player pip art at
--- GetPlayerPinDrawSize and sit on the root control, anchored to the scroll centre. They only show
--- while the map follows the player. The world-map player pin in MiniMap_PinLayer stays visible in
--- both modes (see IsPlayerPinEntryHidden).
--- @class LUIE.MiniMap.PlayerPip : ZO_InitializingObject
--- @field panAndZoom LUIE.MiniMap.PanAndZoom
--- @field player TextureControl
--- @field playerCam TextureControl
--- @field lastPlayerHeading number|nil
--- @field lastCameraHeading number|nil
local PlayerPip = ZO_InitializingObject:Subclass()
MiniMap.PlayerPip = PlayerPip

--- @param playerControl TextureControl
--- @param playerCamControl TextureControl
--- @param scrollControl ScrollControl
--- @param panAndZoom LUIE.MiniMap.PanAndZoom
function PlayerPip:Initialize(playerControl, playerCamControl, scrollControl, panAndZoom)
    self.panAndZoom = panAndZoom
    self.player = playerControl
    self.playerCam = playerCamControl
    self.lastPlayerHeading = nil
    self.lastCameraHeading = nil

    self.player:SetMouseEnabled(false)
    self.playerCam:SetMouseEnabled(false)
    self.player:ClearAnchors()
    self.player:SetAnchor(CENTER, scrollControl, CENTER, 0, 0)
    self.playerCam:ClearAnchors()
    self.playerCam:SetAnchor(CENTER, scrollControl, CENTER, 0, 0)
    -- TextureControl:SetAddressMode / SetBlendMode (ESOUIDocumentation.txt)
    self.playerCam:SetAddressMode(TEX_MODE_CLAMP)
    self.playerCam:SetBlendMode(TEX_BLEND_MODE_ALPHA)

    self:ApplyDimensions()
    self:ApplyColors()
    self:ApplyVisibility()
end

function PlayerPip:ApplyDimensions()
    local drawSize = MiniMap.GetPlayerPinDrawSize()
    self.player:SetResizeToFitFile(false)
    self.player:SetDimensions(drawSize, drawSize)
    self.playerCam:SetResizeToFitFile(false)
    self.playerCam:SetDimensions(drawSize, drawSize)
end

function PlayerPip:ApplyColors()
    self.player:SetColor(MiniMap.GetPlayerPipColor())
    self.playerCam:SetColor(MiniMap.GetPlayerCameraPipColor())
end

--- Arrow is hidden unless following and `showPlayerPip`; the camera pip is hidden unless following.
function PlayerPip:ApplyVisibility()
    local followsPlayer = self.panAndZoom:GetFollowsPlayer()
    local showPlayerPip = MiniMap.SV.showPlayerPip ~= false
    local playerPipHidden = (not showPlayerPip) or (not followsPlayer)
    self.player:SetHidden(playerPipHidden)
    self.playerCam:SetHidden(not followsPlayer)
    if followsPlayer then
        self.player:SetDrawLayer(DL_OVERLAY)
        self.player:SetDrawTier(DT_HIGH)
        self.player:SetDrawLevel(2)
        self.playerCam:SetDrawLayer(DL_OVERLAY)
        self.playerCam:SetDrawTier(DT_HIGH)
        self.playerCam:SetDrawLevel(1)
        self.lastPlayerHeading = nil
        self.lastCameraHeading = nil
    end
end

--- Per frame (LUIE.MiniMap.Manager:OnFrameUpdate): arrow uses the player heading from GetMapPlayerPosition, camera pip uses GetPlayerCameraHeading.
--- @param playerHeading number|nil
--- @param cameraHeading number
function PlayerPip:UpdateHeadings(playerHeading, cameraHeading)
    if playerHeading ~= nil and playerHeading ~= self.lastPlayerHeading then
        self.lastPlayerHeading = playerHeading
        self.player:SetTextureRotation(playerHeading)
    end
    if cameraHeading ~= self.lastCameraHeading then
        self.lastCameraHeading = cameraHeading
        self.playerCam:SetTextureRotation(cameraHeading)
    end
end
