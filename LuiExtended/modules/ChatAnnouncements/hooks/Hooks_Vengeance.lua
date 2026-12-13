-- -----------------------------------------------------------------------------
--  LuiExtended - Chat Announcements hooks: Cyrodiil Vengeance loadout CSA
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

--- @class (partial) LUIE.ChatAnnouncements
local ChatAnnouncements = LUIE.ChatAnnouncements

local campaignVengeanceLoadoutEquipAnnouncementFormat = GetString(SI_CAMPAIGN_VENGEANCE_LOADOUT_EQUIP_ANNOUNCEMENT)
local campaignVengeanceLoadoutAnnouncementDecriptionText = GetString(SI_CAMPAIGN_VENGEANCE_LOADOUT_ANNOUNCEMENT_DECRIPTION)


local Internal = ChatAnnouncements.Internal

--- @param ctx CAHookContext
function ChatAnnouncements.Hooks.RegisterVengeance(ctx)
    local eventManager = ctx.eventManager
    local moduleName = ctx.moduleName

    local handler = ctx.FindCsaCallbackHandler("VengeanceLoadoutRoleChanged", ZO_VENGEANCE_MANAGER)
    if not handler then
        return
    end

    local function VengeanceLoadoutRoleChangedHook()
        if not Internal.AnyVengeanceLoadoutAnnouncementEnabled() then
            return
        end
        local equippedLoadoutData = ZO_VENGEANCE_MANAGER:GetEquippedLoadoutData()
        if not equippedLoadoutData then
            return true
        end
        local primaryText = zo_strformat(campaignVengeanceLoadoutEquipAnnouncementFormat, equippedLoadoutData:GetRawName())
        local secondaryText = campaignVengeanceLoadoutAnnouncementDecriptionText
        local formattedMessage = zo_strformat("<<1>>: <<2>>", primaryText, secondaryText)
        local vengeanceSettings = ChatAnnouncements.SV.Vengeance

        if vengeanceSettings.LoadoutEquippedCA then
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = formattedMessage, type = "EXPERIENCE" }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end

        if vengeanceSettings.LoadoutEquippedCSA then
            local messageParams = CENTER_SCREEN_ANNOUNCE:CreateMessageParams(CSA_CATEGORY_LARGE_TEXT, SOUNDS.VENGEANCE_LOADOUT_EQUIPPED_ANNOUNCEMENT)
            messageParams:SetText(primaryText, secondaryText)
            messageParams:SetCSAType(CENTER_SCREEN_ANNOUNCE_TYPE_VENGEANCE_LOADOUT_EQUIPPED)
            CENTER_SCREEN_ANNOUNCE:AddMessageWithParams(messageParams)
        else
            PlaySound(SOUNDS.VENGEANCE_LOADOUT_EQUIPPED_ANNOUNCEMENT)
        end

        if vengeanceSettings.LoadoutEquippedAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, formattedMessage)
        end

        return true
    end

    ZO_PreHook(handler, "callbackFunction", VengeanceLoadoutRoleChangedHook)
end
