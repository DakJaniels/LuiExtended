-- -----------------------------------------------------------------------------
--  LuiExtended                                                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

--- @class (partial) LUIE.ChatAnnouncements
local ChatAnnouncements = LUIE.ChatAnnouncements
local GetActiveCollectibleByType = GetActiveCollectibleByType
local GetBagSize = GetBagSize
local GetItemId = GetItemId
local GetItemInfo = GetItemInfo
local GetItemLink = GetItemLink
local GetItemType = GetItemType
local GetString = GetString
local pairs = pairs
local unpack = unpack
local ZO_ColorDef = ZO_ColorDef
local ZO_CommaDelimitDecimalNumber = ZO_CommaDelimitDecimalNumber
local ZO_Currency_GetPlatformCurrencyIcon = ZO_Currency_GetPlatformCurrencyIcon
local ZO_PreHook = ZO_PreHook
local zo_strformat = zo_strformat
local zo_strgsub = zo_strgsub
local ACTIVITY_FINDER_STATUS_QUEUED = ACTIVITY_FINDER_STATUS_QUEUED
local BAG_BACKPACK = BAG_BACKPACK
local BAG_BANK = BAG_BANK
local BAG_FURNITURE_VAULT = BAG_FURNITURE_VAULT
local BAG_SUBSCRIBER_BANK = BAG_SUBSCRIBER_BANK
local BAG_VIRTUAL = BAG_VIRTUAL
local BAG_WORN = BAG_WORN
local CENTER_SCREEN_ANNOUNCE_TYPE_COUNTDOWN = CENTER_SCREEN_ANNOUNCE_TYPE_COUNTDOWN
local COLLECTIBLE_CATEGORY_TYPE_ABILITY_FX_OVERRIDE = COLLECTIBLE_CATEGORY_TYPE_ABILITY_FX_OVERRIDE
local COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE = COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE
local CURRENCY_CHANGE_REASON_KILL = CURRENCY_CHANGE_REASON_KILL
local CURRENCY_CHANGE_REASON_LOOT = CURRENCY_CHANGE_REASON_LOOT
local CURRENCY_CHANGE_REASON_PVP_KILL_TRANSFER = CURRENCY_CHANGE_REASON_PVP_KILL_TRANSFER
local CURT_CROWN_GEMS = CURT_CROWN_GEMS
local CURT_MONEY = CURT_MONEY
local EVENT_INVENTORY_SINGLE_SLOT_UPDATE = EVENT_INVENTORY_SINGLE_SLOT_UPDATE
local GAMEPLAY_ACTOR_CATEGORY_PLAYER = GAMEPLAY_ACTOR_CATEGORY_PLAYER
local INVENTORY_UPDATE_REASON_DEFAULT = INVENTORY_UPDATE_REASON_DEFAULT
local UI_ALERT_CATEGORY_ALERT = UI_ALERT_CATEGORY_ALERT
local ZO_GAME_REPRESENTATIVE_TEXT = ZO_GAME_REPRESENTATIVE_TEXT
local ZO_SELECTED_TEXT = ZO_SELECTED_TEXT
local SOUNDS = SOUNDS

local campaignBrowserQueuedFormat = GetString(SI_CAMPAIGN_BROWSER_QUEUED)
local campaignBrowserReadyFormat = GetString(SI_CAMPAIGN_BROWSER_READY)
local campaignQueueJoinedFormat = GetString(LUIE_STRING_CA_CAMPAIGN_QUEUE_JOINED)
local campaignQueueLeftFormat = GetString(LUIE_STRING_CA_CAMPAIGN_QUEUE_LEFT)
local campaignQueueStateFormat = GetString(LUIE_STRING_CA_CAMPAIGN_QUEUE_STATE)
local questJournalUnknownQuestNameText = GetString(SI_QUEST_JOURNAL_UNKNOWN_QUEST_NAME)
local friendsFriendAddedFormat = GetString(LUIE_STRING_CA_FRIENDS_FRIEND_ADDED)
local friendsFriendRemovedFormat = GetString(LUIE_STRING_CA_FRIENDS_FRIEND_REMOVED)
local friendsIncomingFriendRequestFormat = GetString(LUIE_STRING_CA_FRIENDS_INCOMING_FRIEND_REQUEST)
local friendsListIgnoreAddedFormat = GetString(LUIE_STRING_CA_FRIENDS_LIST_IGNORE_ADDED)
local friendsListIgnoreRemovedFormat = GetString(LUIE_STRING_CA_FRIENDS_LIST_IGNORE_REMOVED)
local groupIncomingQuestShareFormat = GetString(LUIE_STRING_CA_GROUP_INCOMING_QUEST_SHARE)
local groupIncomingQuestShareP2pFormat = GetString(LUIE_STRING_CA_GROUP_INCOMING_QUEST_SHARE_P2P)
local groupfinderAlertLfgJoinedFormat = GetString(LUIE_STRING_CA_GROUPFINDER_ALERT_LFG_JOINED)
local groupfinderQueueEndText = GetString(LUIE_STRING_CA_GROUPFINDER_QUEUE_END)
local groupfinderQueueStartText = GetString(LUIE_STRING_CA_GROUPFINDER_QUEUE_START)
local lfgreadycheckcancelreason3Text = GetString(SI_LFGREADYCHECKCANCELREASON3)
local groupfinderReadyCheckActivityRoleFormat = GetString(LUIE_STRING_CA_GROUPFINDER_READY_CHECK_ACTIVITY_ROLE)
local groupfinderReadyCheckActivityFormat = GetString(LUIE_STRING_CA_GROUPFINDER_READY_CHECK_ACTIVITY)
local groupRoleUpdatedFormat = GetString(LUIE_STRING_CA_GROUP_ROLE_UPDATED)
local groupRoleUpdatedSelfFormat = GetString(LUIE_STRING_CA_GROUP_ROLE_UPDATED_SELF)
local groupDisconnectedFormat = GetString(LUIE_STRING_CA_GROUP_DISCONNECTED)
local groupReconnectedFormat = GetString(LUIE_STRING_CA_GROUP_RECONNECTED)
local debugMsgCurrencyFormat = GetString(LUIE_STRING_CA_DEBUG_MSG_CURRENCY)
local storageBagtype1Text = GetString(LUIE_STRING_CA_STORAGE_BAGTYPE1)
local storageBagtype2Text = GetString(LUIE_STRING_CA_STORAGE_BAGTYPE2)
local currencyNameHeraldryText = GetString(LUIE_STRING_CA_CURRENCY_NAME_HERALDRY)
local storageRidingtype1Text = GetString(LUIE_STRING_CA_STORAGE_RIDINGTYPE1)
local storageRidingtype2Text = GetString(LUIE_STRING_CA_STORAGE_RIDINGTYPE2)
local storageRidingtype3Text = GetString(LUIE_STRING_CA_STORAGE_RIDINGTYPE3)
local lockpickSuccessText = GetString(LUIE_STRING_CA_LOCKPICK_SUCCESS)
local inventoryBagUpgradeAnouncementDescriptionFormat = GetString(SI_INVENTORY_BAG_UPGRADE_ANOUNCEMENT_DESCRIPTION)
local inventoryBankUpgradeAnouncementDescriptionFormat = GetString(SI_INVENTORY_BANK_UPGRADE_ANOUNCEMENT_DESCRIPTION)
local mailDeletedMsgText = GetString(LUIE_STRING_CA_MAIL_DELETED_MSG)
local mailGuildStoreItemSoldSubjectText = GetString(LUIE_STRING_CA_MAIL_GUILD_STORE_ITEM_SOLD_SUBJECT)
local gamepadGuildHeaderGuildServicesStoreText = GetString(SI_GAMEPAD_GUILD_HEADER_GUILD_SERVICES_STORE)
local mailReceivedCodText = GetString(LUIE_STRING_CA_MAIL_RECEIVED_COD)
local mailReceivedText = GetString(LUIE_STRING_CA_MAIL_RECEIVED)
local mailSentCodText = GetString(LUIE_STRING_CA_MAIL_SENT_COD)
local mailSentText = GetString(LUIE_STRING_CA_MAIL_SENT)
local journalProgressCategoryGeneralText = GetString(SI_JOURNAL_PROGRESS_CATEGORY_GENERAL)
local timedActivityClaimedProgressText = GetString(SI_TIMED_ACTIVITY_CLAIMED_PROGRESS)
local timedactivitytype0Text = GetString(SI_TIMEDACTIVITYTYPE0)
local timedactivitytype1Text = GetString(SI_TIMEDACTIVITYTYPE1)
local timedactivitytype2Text = GetString(SI_TIMEDACTIVITYTYPE2)
local timedActivitiesTypeHeaderFormat = GetString(SI_TIMED_ACTIVITIES_TYPE_HEADER)
local timedActivityRerollGoldResetFormat = GetString(LUIE_STRING_CA_TIMED_ACTIVITY_REROLL_GOLD_RESET)
local timedActivityRerollGoldResetMinText = GetString(LUIE_STRING_CA_TIMED_ACTIVITY_REROLL_GOLD_RESET_MIN)
local tamrielTomesSeasonEndDialogTitleText = GetString(SI_TAMRIEL_TOMES_SEASON_END_DIALOG_TITLE)
local promotionalEventTrackerHeaderText = GetString(SI_PROMOTIONAL_EVENT_TRACKER_HEADER)
local promotionalEventRewardClaimedAnnouncementText = GetString(SI_PROMOTIONAL_EVENT_REWARD_CLAIMED_ANNOUNCEMENT)
local tooltipItemNameFormat = GetString(SI_TOOLTIP_ITEM_NAME)
local currencyNameFormatFormat = GetString(SI_CURRENCY_NAME_FORMAT)
local craftedAbilityUnlockedAnnounceTitleText = GetString(SI_CRAFTED_ABILITY_UNLOCKED_ANNOUNCE_TITLE)
local craftedAbilityScriptUnlockedAnnounceTitleText = GetString(SI_CRAFTED_ABILITY_SCRIPT_UNLOCKED_ANNOUNCE_TITLE)
local furnitureVaultStowedAllItemsFormat = GetString(SI_FURNITURE_VAULT_STOWED_ALL_ITEMS)
local furnitureVaultStowedItemsFormat = GetString(SI_FURNITURE_VAULT_STOWED_ITEMS)
local lootHistoryAdventureZoneFactionReputationText = GetString(SI_LOOT_HISTORY_ADVENTURE_ZONE_FACTION_REPUTATION)
local justiceConfiscatedBountyItemsMsgText = GetString(LUIE_STRING_CA_JUSTICE_CONFISCATED_BOUNTY_ITEMS_MSG)
local justiceConfiscatedMsgText = GetString(LUIE_STRING_CA_JUSTICE_CONFISCATED_MSG)
local justiceDisguiseStateDangerText = GetString(LUIE_STRING_CA_JUSTICE_DISGUISE_STATE_DANGER)
local justiceDisguiseStateSuspiciousText = GetString(LUIE_STRING_CA_JUSTICE_DISGUISE_STATE_SUSPICIOUS)
local justiceDisguiseStateNoneText = GetString(LUIE_STRING_CA_JUSTICE_DISGUISE_STATE_NONE)
local justiceDisguiseStateDisguisedText = GetString(LUIE_STRING_CA_JUSTICE_DISGUISE_STATE_DISGUISED)
local stuckErrorOnCooldownFormat = GetString(SI_STUCK_ERROR_ON_COOLDOWN)
local inventoryErrorInventoryFullText = GetString(SI_INVENTORY_ERROR_INVENTORY_FULL)
local inventoryErrorInsufficientSpaceFormat = GetString(SI_INVENTORY_ERROR_INSUFFICIENT_SPACE)
local groupQuitLfgText = GetString(LUIE_STRING_CA_GROUP_QUIT_LFG)
local groupInviteMessageFormat = GetString(LUIE_STRING_CA_GROUP_INVITE_MESSAGE)
local chatAnnouncementInLargeGroupText = GetString(SI_CHAT_ANNOUNCEMENT_IN_LARGE_GROUP)
local chatAnnouncementInSmallGroupText = GetString(SI_CHAT_ANNOUNCEMENT_IN_SMALL_GROUP)
local groupElectionReadyCheckMessageText = GetString(SI_GROUP_ELECTION_READY_CHECK_MESSAGE)
local groupfinderVotekickStartFormat = GetString(LUIE_STRING_CA_GROUPFINDER_VOTEKICK_START)
local pledgeOfMaraSenderMessageFormat = GetString(SI_PLEDGE_OF_MARA_SENDER_MESSAGE)
local pledgeOfMaraMessageFormat = GetString(SI_PLEDGE_OF_MARA_MESSAGE)
local duelStartedWithIconFormat = GetString(LUIE_STRING_CA_DUEL_STARTED_WITH_ICON)
local duelStartedText = GetString(LUIE_STRING_CA_DUEL_STARTED)
local slashcmdsCollectibleCakeText = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_CAKE)
local slashcmdsCollectiblePieText = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_PIE)
local slashcmdsCollectibleMeadText = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_MEAD)
local slashcmdsCollectibleWitchText = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_WITCH)
local slashcmdsCollectibleSummonNnFormat = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_SUMMON_NN)
local slashcmdsCollectibleSummonFormat = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_SUMMON)
local slashcmdsCollectibleUnsummonNnFormat = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_UNSUMMON_NN)
local slashcmdsCollectibleUnsummonFormat = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_UNSUMMON)
local collectiblecategorytype29Text = GetString(SI_COLLECTIBLECATEGORYTYPE29)
local collectiblecategorytype30Text = GetString(SI_COLLECTIBLECATEGORYTYPE30)
local collectiblecategorytype10Text = GetString(SI_COLLECTIBLECATEGORYTYPE10)
local collectiblecategorytype13Text = GetString(SI_COLLECTIBLECATEGORYTYPE13)
local collectiblecategorytype17Text = GetString(SI_COLLECTIBLECATEGORYTYPE17)
local collectiblecategorytype14Text = GetString(SI_COLLECTIBLECATEGORYTYPE14)
local collectiblecategorytype15Text = GetString(SI_COLLECTIBLECATEGORYTYPE15)
local collectiblecategorytype16Text = GetString(SI_COLLECTIBLECATEGORYTYPE16)
local collectiblecategorytype4Text = GetString(SI_COLLECTIBLECATEGORYTYPE4)
local collectiblecategorytype18Text = GetString(SI_COLLECTIBLECATEGORYTYPE18)
local collectiblecategorytype11Text = GetString(SI_COLLECTIBLECATEGORYTYPE11)
local collectiblecategorytype9Text = GetString(SI_COLLECTIBLECATEGORYTYPE9)
local collectiblecategorytype12Text = GetString(SI_COLLECTIBLECATEGORYTYPE12)
local slashcmdsCollectibleUseCategoryFormat = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_USE_CATEGORY)
local slashcmdsCollectibleDisableCategoryFormat = GetString(LUIE_STRING_SLASHCMDS_COLLECTIBLE_DISABLE_CATEGORY)

local S = ChatAnnouncements.State
local I = ChatAnnouncements.Internal
local B = ChatAnnouncements.Brackets

local ColorizeColors = ChatAnnouncements.Colors

local Data = LuiData.Data
local Effects = Data.Effects
local Quests = Data.Quests

local ChatOutput = LUIE.ChatOutput
local string_format = string.format
local table_insert = table.insert
local table_concat = table.concat

local eventManager = GetEventManager()

local moduleName = LUIE.name .. "ChatAnnouncements"

local inventorySingleSlotUpdateBags =
{
    BAG_WORN,
    BAG_BACKPACK,
    BAG_VIRTUAL,
    BAG_BANK,
    BAG_SUBSCRIBER_BANK,
    BAG_FURNITURE_VAULT,
    BAG_HOUSE_BANK_ONE,
    BAG_HOUSE_BANK_TWO,
    BAG_HOUSE_BANK_THREE,
    BAG_HOUSE_BANK_FOUR,
    BAG_HOUSE_BANK_FIVE,
    BAG_HOUSE_BANK_SIX,
    BAG_HOUSE_BANK_SEVEN,
    BAG_HOUSE_BANK_EIGHT,
    BAG_HOUSE_BANK_NINE,
    BAG_HOUSE_BANK_TEN,
}

local inventoryUpdateLootBags =
{
    BAG_WORN,
    BAG_BACKPACK,
    BAG_VIRTUAL,
}

local inventoryUpdateCraftBags =
{
    BAG_WORN,
    BAG_BACKPACK,
    BAG_BANK,
    BAG_SUBSCRIBER_BANK,
    BAG_VIRTUAL,
}

local inventoryUpdateBankBags =
{
    BAG_BACKPACK,
    BAG_BANK,
    BAG_SUBSCRIBER_BANK,
    BAG_FURNITURE_VAULT,
    BAG_VIRTUAL,
    BAG_HOUSE_BANK_ONE,
    BAG_HOUSE_BANK_TWO,
    BAG_HOUSE_BANK_THREE,
    BAG_HOUSE_BANK_FOUR,
    BAG_HOUSE_BANK_FIVE,
    BAG_HOUSE_BANK_SIX,
    BAG_HOUSE_BANK_SEVEN,
    BAG_HOUSE_BANK_EIGHT,
    BAG_HOUSE_BANK_NINE,
    BAG_HOUSE_BANK_TEN,
}

local inventoryUpdateBackpackAndCraftBags =
{
    BAG_BACKPACK,
    BAG_VIRTUAL,
}

--- @param bagId Bag
--- @return string
local function GetInventorySingleSlotUpdateEventName(bagId)
    return moduleName .. "InventoryBag" .. bagId
end

--- Unregister every ChatAnnouncements EVENT_INVENTORY_SINGLE_SLOT_UPDATE bag listener.
function ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    for bagIndex = 1, #inventorySingleSlotUpdateBags do
        local bagId = inventorySingleSlotUpdateBags[bagIndex]
        eventManager:UnregisterForEvent(GetInventorySingleSlotUpdateEventName(bagId), EVENT_INVENTORY_SINGLE_SLOT_UPDATE)
    end
end

--- Register one filtered EVENT_INVENTORY_SINGLE_SLOT_UPDATE listener per bag.
--- One AddFilterForEvent registration can carry only one REGISTER_FILTER_BAG_ID.
--- @param callback fun(eventId:integer, bagId:Bag, slotId:integer, isNewItem:boolean, itemSoundCategory:integer, inventoryUpdateReason:InventoryUpdateReason, stackCountChange:integer)
--- @param bagIds Bag[]
function ChatAnnouncements.RegisterInventorySingleSlotUpdate(callback, bagIds)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    for bagIndex = 1, #bagIds do
        local bagId = bagIds[bagIndex]
        local eventName = GetInventorySingleSlotUpdateEventName(bagId)
        eventManager:RegisterForEvent(eventName, EVENT_INVENTORY_SINGLE_SLOT_UPDATE, callback)
        eventManager:AddFilterForEvent(eventName, EVENT_INVENTORY_SINGLE_SLOT_UPDATE, REGISTER_FILTER_BAG_ID, bagId, REGISTER_FILTER_INVENTORY_UPDATE_REASON, INVENTORY_UPDATE_REASON_DEFAULT)
    end
end

function ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
    ChatAnnouncements.RegisterInventorySingleSlotUpdate(ChatAnnouncements.InventoryUpdate, inventoryUpdateLootBags)
end

function ChatAnnouncements.RegisterCraftInventorySingleSlotUpdate()
    ChatAnnouncements.RegisterInventorySingleSlotUpdate(ChatAnnouncements.InventoryUpdateCraft, inventoryUpdateCraftBags)
end

function ChatAnnouncements.RegisterBankInventorySingleSlotUpdate()
    ChatAnnouncements.RegisterInventorySingleSlotUpdate(ChatAnnouncements.InventoryUpdateBank, inventoryUpdateBankBags)
end

function ChatAnnouncements.RegisterGuildBankInventorySingleSlotUpdate()
    ChatAnnouncements.RegisterInventorySingleSlotUpdate(ChatAnnouncements.InventoryUpdateGuildBank, inventoryUpdateBackpackAndCraftBags)
end

function ChatAnnouncements.RegisterFenceInventorySingleSlotUpdate()
    ChatAnnouncements.RegisterInventorySingleSlotUpdate(ChatAnnouncements.InventoryUpdateFence, inventoryUpdateBackpackAndCraftBags)
end

------------------------------------------------
-- LOCAL (GLOBAL) VARIABLE SETUP ---------------
------------------------------------------------

-- Basic
S.g_activatedFirstLoad = true

-- Loot/Currency
S.g_savedPurchase = {}
S.g_savedLaunder = {}
S.g_savedItem = {}
S.g_savedGemExtractItem = {}
S.g_savedGemExtractCurrency = {}
S.g_gemConversionPending = false
S.g_gemExtractHookPrinted = false
S.g_gemExtractPredictedCrownGems = nil
S.g_pendingPromotionalEventChoiceId = nil
S.g_isLooted = false                -- Toggled on to modify loot notification to "looted."
S.g_isPickpocketed = false          -- Toggled on to modify loot notification to "pickpocketed."
S.g_isStolen = false                -- Toggled on to modify loot notification to "stolen."
S.g_containerRecentlyOpened = false -- Toggled on when a container has been recently opened.
S.g_deferredContainerCurrency = {}  -- Gold/currency loot held until "You empty [container]" prints first
S.g_deferredContainerGoldThrottleAmount = 0
S.g_deferredContainerGoldThrottleTotal = 0
S.g_itemReceivedIsQuestReward = false  -- Toggled on to modify loot notification to "received." This overrides the "looted" tag applied to quest item rewards.
S.g_itemReceivedIsQuestAbandon = false -- Toggled on to modify remove notification to "removed" when a quest is abandoned.
S.g_itemsConfiscated = false           -- Toggled on when items are confiscated to modify the notification message.
S.g_weAreInAStore = false              -- Toggled on when the player opens a store.
S.g_weAreInAFence = false              -- Toggled on when the player opens a fence.
S.g_weAreInAGuildStore = false         -- Toggled on when the player opens a guild store.
S.g_itemWasDestroyed = false           -- Tracker for item being destroyed
S.g_packSiege = false                  -- Tracker for siege packed
S.g_lockpickBroken = false             -- Tracker for lockpick being broken
S.g_groupLootIndex = {}                -- Table to hold group member names for group loot display.
S.g_factionRepAnnounceDedupe = { delta = 0, time = 0 }
S.g_stackSplit = false                 -- Determines if we just split an inventory item stack
S.g_combinedRecipe = false             -- Determines if we just used an item that combines a recipe to stop the "learned" message from showing.
S.g_InventoryOn = false                -- Determines if Inventory Updates for Item Changes are on
S.g_bankOn = false                     -- Determines if Bank Updates for Item Changes are on

-- Currency Throttle
S.g_currencyGoldThrottleValue = 0 -- Held value for gold throttle (counter)
S.g_currencyGoldThrottleTotal = 0 -- Held value for gold throttle (total gold)
S.g_currencyAPThrottleValue = 0   -- Held value for AP throttle (counter)
S.g_currencyAPThrottleTotal = 0   -- Held value for AP throttle (total gold)
S.g_currencyTVThrottleValue = 0   -- Held value for TV throttle (counter)
S.g_currencyTVThrottleTotal = 0   -- Held value for TV throttle (total gold)

-- Loot (Crafting)
S.g_smithing = {}   -- Table for smithing mode
S.g_enchanting = {} -- Table for enchanting mode
S.g_enchant_prefix_pos = {}
S.g_enchant_prefix_neg = {}
S.g_smithing_prefix_pos = {}
S.g_smithing_prefix_neg = {}
S.g_itemCounterGain = 0          -- Counter value for items created via crafting
S.g_itemCounterGainTracker = 0   -- Tracker for how many items have been counted, when we reach a certain threshold, it is too many items to display so we cut the string off.
S.g_itemStringGain = ""          -- Counter value for items created via crafting
S.g_itemCounterLoss = 0          -- Counter value for items removed via crafting
S.g_itemCounterLossTracker = 0   -- Tracker for how many items have been counted, when we reach a certain threshold, it is too many items to display so we cut the string off.
S.g_itemStringLoss = ""          -- Combined string variable for items removed via crafting
S.g_oldItem = {}                 -- Saved old item for crafting upgrades
S.g_improvementAttempt = nil     -- Slotted item captured when an improvement craft starts
S.g_improvementSucceeded = false -- Set when that slotted item's functional quality increases

-- Mail
S.g_mailCOD = 0            -- Tracks COD amount
S.g_postageAmount = 0      -- Tracks Postage amount
S.g_mailAmount = 0         -- Tracks sent money amount
S.g_mailCODPresent = false -- Tracks whether the currently opened mail has a COD value present. On receiving items from the mail this will modify the message displayed.
S.g_inMail = false         -- Toggled on when looting mail to prevent notable item display from hiding items acquired.
S.g_mailTarget = ""        -- Target of mail being sent.
S.g_mailStacksOut = {}     -- Table for storing items to be mailed out.
-- Take All loot queue: one entry per gold/attachment slot (mailId + sender), inbox index order at Take All start
S.g_mailLootQueue = {}
S.g_mailSenderMap = {}        -- mailId -> colored sender (filled on take-success; used for lookup)
S.g_mailDelayedLootLines = {} -- Batch Take All: lines buffered then printed sorted by mailId (CompareId64s)
S.g_mailLootLineSequence = 0
S.g_mailIsTakingMail = false
S.g_mailBatchTakeAll = false        -- Category Take All in progress (no S.g_mailTarget fallback)
S.g_mailIncomingCurrencySender = "" -- Per-line mail gold sender during batch Take All
S.g_mailPendingCurrencySender = ""  -- Set by EVENT_MAIL_TAKE_ATTACHED_MONEY_SUCCESS before currency update
S.g_mailPendingCurrencyMailId = nil -- mailId paired with pending currency sender (dedupe per mail)
S.g_mailPendingItemSender = ""      -- Legacy; prefer S.g_mailItemSenderFifo per attachment
S.g_mailItemSenderFifo = {}         -- FIFO { mailId, sender } per attachment line (LWC / rapid take)
S.g_mailNotifySuppressUntilMs = 0   -- Suppress Mail received/deleted while Loot Mail lines are in flight
local MAIL_CURRENCY_ANNOUNCE_DEDUPE_MS = 2500
local MAIL_NOTIFY_SUPPRESS_AFTER_LOOT_MS = 2000
S.g_lastMailCurrencyAnnounce = { amount = 0, senderKey = "", mailId = nil, timeMs = 0 }

local TIMED_ACTIVITY_PROGRESS_ANNOUNCE_DEDUPE_MS = 500
S.g_lastTimedActivityProgressAnnounce = {}

-- Disguise
S.g_currentDisguise = nil -- Holds current disguise itemId
S.g_disguiseState = nil   -- Holds current disguise state

-- Indexing
S.g_bankBag = nil
S.g_currentBankBagId = nil         -- actual bag id of current bank tab (BAG_BANK, BAG_FURNITURE_VAULT, house bank, etc.)
S.g_bankStacks = {}                -- Bank Inventory Index
S.g_banksubStacks = {}             -- Subscriber Bank Inventory Index
S.g_houseBags = {}                 -- House Storage Index
S.g_furnitureVaultStacks = {}      -- Furnishing Vault (BAG_FURNITURE_VAULT) index
S.g_equippedStacks = {}            -- Equipped Items Index
S.g_inventoryStacks = {}           -- Inventory Index
S.g_JusticeStacks = {}             -- Justice Items Index (only filled as a comparison table when items are confiscated)
S.g_guildBankCarry = nil           -- Saves item data when an item is removed/deposited into the guild bank.
S.g_selectedGuildBankId = nil      -- Active guild bank tab (EVENT_GUILD_BANK_SELECTED / open bank)
S.g_guildBankAnnounceGuildId = nil -- Guild id for deferred guild-bank item announce (cleared after print)

-- Group
S.g_currentGroupLeaderRawName = nil     -- Tracks current Group Leader Name
S.g_currentGroupLeaderDisplayName = nil -- Tracks current Group Leader Display Name
S.g_lastLargeGroup = nil                -- Last EVENT_GROUP_TYPE_CHANGED classification; nil until seeded

-- LFG
S.g_currentActivityId = nil       -- current activity ID for LFG.
S.g_stopGroupLeaveQueue = false   -- Stops group notification messages from printing for a short time an LFG group is formed - Called when a ready check has the possible result of success.
S.g_lfgDisableGroupEvents = false -- Stops group notification messages from printing for a short time an LFG group is formed - Called when succesfully joining a new LFG activity.
S.g_joinLFGOverride = false       -- Toggled on to stop display of standard group join message when joining an LFG group. Instead an alternate message with the LFG activity name will display.
S.g_leaveLFGOverride = false      -- Toggled on to modify group leave message to display "You are no longer in an LFG group."
S.g_showActivityStatus = true     -- Variable to control display of LFG status
S.g_lfgHideStatusCancel = false   -- Hide the cancel message that can be triggered by someone dropping queue while in an existing group.
S.g_showRCUpdates = true          -- Variable to control display of LFG Ready Check Announcements
S.g_weDeclinedTheQueue = false    -- Flagged when we decline a ready check popup for LFG queue.
S.g_savedQueueValue = 0           -- Saved LFG queue status
S.g_rcSpamPrevention = false      -- Stops LFG failed ready checks from spamming the player

-- Guild
S.g_selectedGuild = 1                  -- Set selected guild to 1 by default, whenever the player reloads their first guild will always be selected
S.g_pendingHeraldryCost = 0            -- Pending cost of heraldry change used to modify currency messages. TODO: Fix later
S.g_heraldrySaveGuildId = nil          -- Guild ID whose heraldry save was last initiated (apply or purchase); cleared after use in GuildHeraldrySaved
S.g_disableRankMessage = false         -- Variable is toggled to true when the player modifies a guild memeber's rank, this prevents the normal rank change message from displaying.
S.pendingGuildMailSend = nil           -- { guildId, subject, rankIds } while RequestSendGuildMail is in flight
S.pendingGuildMailDelete = nil         -- { guildMailId, guildId, subject } while RequestDeleteGuildMail is in flight
S.knownGuildMailIds = {}               -- zo_getSafeId64Key(mailId) set for EVENT_GUILD_MAIL_UPDATE diffing
S.g_guildMailIdsSeeded = false         -- First EVENT_GUILD_MAIL_UPDATE pass seeds known ids without notifying
S.guildMailIncomingSuppressUntilMs = 0 -- Suppress incoming guild-mail notify after local send success

-- Achievements
S.g_achievementLastPercentage = {} -- Here we will store last displayed percentage for achievement

-- Collectible Usage Tracking
S.currentAssistant = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_ASSISTANT, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentCompanion = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_COMPANION, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentVanity = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_VANITY_PET, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentSpecial = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_ABILITY_FX_OVERRIDE, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentHat = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_HAT, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentHair = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_HAIR, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentHeadMark = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_HEAD_MARKING, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentFacialHair = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_FACIAL_HAIR_HORNS, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentMajorAdorn = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_FACIAL_ACCESSORY, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentMinorAdorn = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_PIERCING_JEWELRY, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentCostume = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_COSTUME, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentBodyMarking = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_BODY_MARKING, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentSkin = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_SKIN, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentPersonality = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_PERSONALITY, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.currentPolymorph = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_POLYMORPH, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
S.lastCollectibleUsed = 0

-- Customized Actions (COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE) - one active collectible per harvest/ability slot
S.currentPlayerFxHarvest = {}
S.currentPlayerFxAbility = 0

--- @param harvestingType PlayerFxWhileHarvestingType
--- @return boolean
function I.IsPlayerFxHarvestTypeTracked(harvestingType)
    return harvestingType ~= PLAYER_FX_WHILE_HARVESTING_TYPE_NONE
        and harvestingType ~= PLAYER_FX_WHILE_HARVESTING_TYPE_TEMP_VALUE_1
        and harvestingType ~= PLAYER_FX_WHILE_HARVESTING_TYPE_TEMP_VALUE_2
        and harvestingType ~= PLAYER_FX_WHILE_HARVESTING_TYPE_TEMP_VALUE_3
end

--- @param harvestingType PlayerFxWhileHarvestingType
--- @return integer collectibleId
function I.GetActivePlayerFxHarvestCollectibleId(harvestingType)
    local total = GetTotalCollectiblesByCategoryType(COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE)
    for i = 1, total do
        local collectibleId = GetCollectibleIdFromType(COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE, i)
        if collectibleId and collectibleId > 0 then
            if  GetCollectiblePlayerFxOverrideType(collectibleId) == PLAYER_FX_OVERRIDE_TYPE_HARVEST
            and GetCollectiblePlayerFxWhileHarvestingType(collectibleId) == harvestingType
            and IsCollectibleActive(collectibleId, GAMEPLAY_ACTOR_CATEGORY_PLAYER) then
                return collectibleId
            end
        end
    end
    return 0
end

--- @return integer collectibleId
function I.GetActivePlayerFxAbilityCollectibleId()
    local total = GetTotalCollectiblesByCategoryType(COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE)
    for i = 1, total do
        local collectibleId = GetCollectibleIdFromType(COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE, i)
        if collectibleId and collectibleId > 0 then
            if  GetCollectiblePlayerFxOverrideType(collectibleId) == PLAYER_FX_OVERRIDE_TYPE_ABILITY
            and IsCollectibleActive(collectibleId, GAMEPLAY_ACTOR_CATEGORY_PLAYER) then
                return collectibleId
            end
        end
    end
    return 0
end

function I.InitPlayerFxOverrideState()
    for harvestingType = PLAYER_FX_WHILE_HARVESTING_TYPE_ITERATION_BEGIN, PLAYER_FX_WHILE_HARVESTING_TYPE_ITERATION_END do
        if I.IsPlayerFxHarvestTypeTracked(harvestingType) then
            S.currentPlayerFxHarvest[harvestingType] = I.GetActivePlayerFxHarvestCollectibleId(harvestingType)
        end
    end
    S.currentPlayerFxAbility = I.GetActivePlayerFxAbilityCollectibleId()
end

-- Quest
S.g_stopDisplaySpam = false   -- Toggled on to stop spam display of EVENT_DISPLAY_ANNOUNCEMENTS from IC zone transitions.
S.g_questIndex = {}           -- Index of all current quests. Allows us to read the index so that all quest notifications can use the difficulty icon.
S.g_questItemAdded = {}       -- Hold index of Quest items that are added - Prevents pointless and annoying messages from appearing when the same quest item is immediately added and removed when quest updates.
S.g_questItemRemoved = {}     -- Hold index of Quest items that are removed - Prevents pointless and annoying messages from appearing when the same quest item is immediately added and removed when quest updates.
S.g_loginHideQuestLoot = true -- Set to true onPlayerActivated and toggled after 3 sec
S.g_talkingToNPC = false      -- Toggled when we're in dialogue with an NPC (EVENT_CHATTER_BEGIN & EVENT_CHATTER_END)

-- Trade
S.g_tradeTarget = ""      -- Saves name of target player being traded with.
S.g_tradeStacksIn = {}    -- Table for storing items to be traded in.
S.g_tradeStacksOut = {}   -- Table for storing items to be traded out.
S.g_inTrade = false       -- Toggled on when in a trade.

S.pendingHomeJump = false -- Set before RequestJumpToHouse from slash; cleared on EVENT_JUMP_FAILED.

-- Antiquities
S.g_weAreInADig = false -- When in a digsite.

--- @param currencyType CurrencyType
--- @return integer
I.GetCarriedCurrencyAmount = function (currencyType)
    return GetCurrencyAmount(currencyType, CURRENCY_LOCATION_CHARACTER)
end

--- One-shot delayed update (see zo_callLater / EVENT_MANAGER RegisterForUpdate doOnce).
--- @param updateName string
--- @param minIntervalMs integer
--- @param callback function
function I.RegisterForUpdateOnce(updateName, minIntervalMs, callback)
    eventManager:RegisterForUpdate(updateName, minIntervalMs, callback, true)
end

------------------------------------------------
-- ITEM BLACKLIST ------------------------------
------------------------------------------------

-- List of items to whitelist as notable loot
S.g_notableIDs =
{
    [56862] = true, -- Fortified Nirncrux
    [56863] = true, -- Potent Nirncrux
    [68342] = true, -- Hakeijo
}

-- List of items that can be removed from the players equipped item slots.
S.g_removableIDs =
{
    [44486] = true, -- Prismatic Blade (Fighters Guild Quests)
    [44487] = true, -- Prismatic Greatblade (Fighters Guild Quests)
    [44488] = true, -- Prismatic Long Bow (Fighters Guild Quests)
    [44489] = true, -- Prismatic Flamestaff (Fighters Guild Quests)
    [33235] = true, -- Wabbajack (Mages Guild Quests)
}

-- List of items to blacklist as annoying loot
S.g_blacklistIDs =
{
    -- General
    [64713] = true, -- Laurel
    [64690] = true, -- Malachite Shard
    [69432] = true, -- Glass Style Motif Fragment

    -- Trial Plunder
    [114427] = true, -- Undaunted Plunder
    [81180] = true,  -- The Serpent's Egg-Tooth
    [74453] = true,  -- The Rid-Thar's Moon Pearls
    [87701] = true,  -- Star-Studded Champion's Baldric
    [87700] = true,  -- Periapt of Elinhir

    -- Trial Weekly Coffers
    [139664] = true, -- Mage's Ignorant Coffer
    [139674] = true, -- Saint's Beatified Coffer
    [139670] = true, -- Dro-m'Athra's Burnished Coffer
    [138711] = true, -- Welkynar's Grounded Coffer

    -- Transmutation Geodes
    [134583] = true, -- Transmutation Geode
    [134588] = true, -- Transmutation Geode
    [134590] = true, -- Transmutation Geode
    [134591] = true, -- Transmutation Geode
    [134595] = true, -- Tester's Infinite Transmutation Geode
    [134618] = true, -- Uncracked Transmutation Geode
    [134622] = true, -- Uncracked Transmutation Geode
    [134623] = true, -- Uncracked Transmutation Geode
    [140222] = true, -- 200 Transmute Crystals (This is probably just a test item)
}

--- @param value boolean
function ChatAnnouncements.SetPendingHomeJump(value)
    S.pendingHomeJump = value
end

--- @param message string
--- @param alertCategory integer
--- @param sound integer|nil
function ChatAnnouncements.AnnounceNotifyAlert(message, alertCategory, sound)
    if not ChatAnnouncements.SV or not ChatAnnouncements.SV.Notify then
        return
    end
    ZO_Alert(alertCategory or UI_ALERT_CATEGORY_ALERT, sound or SOUNDS.NONE, message)
end

--- @param message string
--- @param alertCategory integer
--- @param sound integer|nil
--- @param caEnabled boolean
--- @param alertEnabled boolean
function ChatAnnouncements.AnnounceNotify(message, alertCategory, sound, caEnabled, alertEnabled)
    if not ChatAnnouncements.SV or not ChatAnnouncements.SV.Notify then
        return
    end
    if ChatAnnouncements.Enabled and caEnabled then
        ChatOutput:Print(message, true)
    end
    if alertEnabled then
        ChatAnnouncements.AnnounceNotifyAlert(message, alertCategory, sound)
    end
end

--- @param message string
--- @param alertCategory integer
--- @param sound integer|nil
--- @param caKey string
--- @param alertKey string
function ChatAnnouncements.AnnounceNotifySetting(message, alertCategory, sound, caKey, alertKey)
    if not ChatAnnouncements.Enabled or not ChatAnnouncements.SV or not ChatAnnouncements.SV.Notify then
        return
    end
    local notify = ChatAnnouncements.SV.Notify
    ChatAnnouncements.AnnounceNotify(message, alertCategory, sound, notify[caKey], notify[alertKey])
end

local CAMPAIGN_QUEUE_PENDING_STATE_MESSAGES =
{
    [CAMPAIGN_QUEUE_REQUEST_STATE_PENDING_JOIN] = SI_CAMPAIGN_BROWSER_QUEUE_PENDING_JOIN,
    [CAMPAIGN_QUEUE_REQUEST_STATE_PENDING_LEAVE] = SI_CAMPAIGN_BROWSER_QUEUE_PENDING_LEAVE,
    [CAMPAIGN_QUEUE_REQUEST_STATE_PENDING_ACCEPT] = SI_CAMPAIGN_BROWSER_QUEUE_PENDING_ACCEPT,
}

-- Match ZO_CampaignBrowser_Manager:GetQueueMessage (CampaignBrowser_Manager.lua).
local function CampaignQueueStateLabel(campaignId, isGroup, state)
    local pendingMessageId = CAMPAIGN_QUEUE_PENDING_STATE_MESSAGES[state]
    if pendingMessageId then
        return GetString(pendingMessageId)
    end
    if state == CAMPAIGN_QUEUE_REQUEST_STATE_WAITING then
        return zo_strformat(campaignBrowserQueuedFormat, GetCampaignQueuePosition(campaignId, isGroup))
    elseif state == CAMPAIGN_QUEUE_REQUEST_STATE_CONFIRMING then
        local timeString = ZO_FormatTime(GetCampaignQueueRemainingConfirmationSeconds(campaignId, isGroup), TIME_FORMAT_STYLE_COLONS, TIME_FORMAT_PRECISION_TWELVE_HOUR)
        return zo_strformat(campaignBrowserReadyFormat, timeString)
    end
    return tostring(state)
end

--- @param _ integer
--- @param campaignId integer
function ChatAnnouncements.OnCampaignQueueJoined(_, campaignId)
    local campaignName = GetCampaignName(campaignId)
    local message = zo_strformat(campaignQueueJoinedFormat, campaignName)
    ChatAnnouncements.AnnounceNotifySetting(message, UI_ALERT_CATEGORY_ALERT, SOUNDS.NONE, "CampaignQueueCA", "CampaignQueueAlert")
end

--- @param _ integer
--- @param campaignId integer
function ChatAnnouncements.OnCampaignQueueLeft(_, campaignId)
    local campaignName = GetCampaignName(campaignId)
    local message = zo_strformat(campaignQueueLeftFormat, campaignName)
    ChatAnnouncements.AnnounceNotifySetting(message, UI_ALERT_CATEGORY_ALERT, SOUNDS.NONE, "CampaignQueueCA", "CampaignQueueAlert")
end

--- @param _ integer
--- @param campaignId integer
--- @param isGroup boolean
--- @param state CampaignQueueRequestStateType
function ChatAnnouncements.OnCampaignQueueStateChanged(_, campaignId, isGroup, state)
    local campaignName = GetCampaignName(campaignId)
    local stateLabel = CampaignQueueStateLabel(campaignId, isGroup, state)
    local message = zo_strformat(campaignQueueStateFormat, campaignName, stateLabel)
    ChatAnnouncements.AnnounceNotifySetting(message, UI_ALERT_CATEGORY_ALERT, SOUNDS.NONE, "CampaignQueueCA", "CampaignQueueAlert")
end

function ChatAnnouncements.RegisterCampaignQueueEvents()
    eventManager:RegisterForEvent(moduleName, EVENT_CAMPAIGN_QUEUE_JOINED, ChatAnnouncements.OnCampaignQueueJoined)
    eventManager:RegisterForEvent(moduleName, EVENT_CAMPAIGN_QUEUE_LEFT, ChatAnnouncements.OnCampaignQueueLeft)
    eventManager:RegisterForEvent(moduleName, EVENT_CAMPAIGN_QUEUE_STATE_CHANGED, ChatAnnouncements.OnCampaignQueueStateChanged)
end

--- @param enabled boolean
function ChatAnnouncements.Initialize(enabled)
    -- Load settings
    local isCharacterSpecific = LUIE.IsCharacterSpecificSavedVarsEnabled()
    if isCharacterSpecific then
        ChatAnnouncements.SV = LUIE.CreateCharacterSavedVars(LUIE.ModuleSavedVarNames.ChatAnnouncements, ChatAnnouncements.Defaults)
    else
        ChatAnnouncements.SV = ZO_SavedVars:NewAccountWide(LUIE.ModuleSavedVarNames.ChatAnnouncements, LUIE.SVVer, nil, ChatAnnouncements.Defaults, LUIE.SavedVarsProfile)
    end

    ChatAnnouncements.RefreshMessageFormatDefaultsTable()
    ChatAnnouncements.NormalizeStoredMessageFormats()

    ChatAnnouncements.SV.Social = ChatAnnouncements.SV.Social or {}
    if ChatAnnouncements.SV.Social.FriendStatusNameFormat == nil then
        ChatAnnouncements.SV.Social.FriendStatusNameFormat = ChatAnnouncements.Defaults.Social.FriendStatusNameFormat
    end

    ChatAnnouncements.InvalidateQuestCounterFilterCache()

    -- Some modules might need to pull some of the color settings from CA so we want these to always be set regardless of CA module being enabled/disabled.
    ChatAnnouncements.RegisterColorEvents()
    -- Always register this function for other components to use
    eventManager:RegisterForEvent(moduleName, EVENT_COLLECTIBLE_USE_RESULT, ChatAnnouncements.CollectibleUsed)

    -- Disable module if setting not toggled on
    if not enabled then
        ChatAnnouncements.Enabled = false
        return
    end
    ChatAnnouncements.Enabled = true

    I.InitPlayerFxOverrideState()

    -- Get current group leader
    S.g_currentGroupLeaderRawName = GetRawUnitName(GetGroupLeaderUnitTag())
    S.g_currentGroupLeaderDisplayName = GetUnitDisplayName(GetGroupLeaderUnitTag())
    S.g_currentActivityId = GetCurrentLFGActivityId()

    -- Posthook Crafting Interface
    ChatAnnouncements.CraftModeOverrides()
    eventManager:RegisterForEvent(moduleName, EVENT_GAMEPAD_PREFERRED_MODE_CHANGED, function ()
        ChatAnnouncements.CraftModeOverrides()
    end)

    -- Register events
    ChatAnnouncements.RegisterGoldEvents()
    ChatAnnouncements.RegisterRespecEvents()
    ChatAnnouncements.RegisterLootEvents()
    ChatAnnouncements.RegisterLootHistoryHooks()
    ChatAnnouncements.RegisterMailEvents()
    ChatAnnouncements.RegisterXPEvents()
    ChatAnnouncements.RegisterAbilityProgressionXpEvents()
    ChatAnnouncements.RegisterAchievementsEvent()
    -- TODO: Possibly don't register these unless enabled, I'm not sure -- at least move to better sorted order
    eventManager:RegisterForEvent(moduleName, EVENT_INVENTORY_BAG_CAPACITY_CHANGED, ChatAnnouncements.StorageBag)
    eventManager:RegisterForEvent(moduleName, EVENT_INVENTORY_BANK_CAPACITY_CHANGED, ChatAnnouncements.StorageBank)
    -- TODO: Move these too:
    LINK_HANDLER:RegisterCallback(LINK_HANDLER.LINK_MOUSE_UP_EVENT, LUIE.HandleClickEvent)
    LINK_HANDLER:RegisterCallback(LINK_HANDLER.LINK_CLICKED_EVENT, LUIE.HandleClickEvent)

    -- TODO: also move this
    eventManager:RegisterForEvent(moduleName, EVENT_SKILL_XP_UPDATE, ChatAnnouncements.SkillXPUpdate)
    eventManager:RegisterForEvent(moduleName, EVENT_PLAYER_ACTIVATED, ChatAnnouncements.OnPlayerActivated)

    -- TODO: Maybe move this, is needed for ALL INVENTORY & QUEST
    eventManager:RegisterForEvent(moduleName, EVENT_CHATTER_BEGIN, ChatAnnouncements.OnChatterBegin)
    eventManager:RegisterForEvent(moduleName, EVENT_CHATTER_END, ChatAnnouncements.OnChatterEnd)

    -- TEMP: Register Antiquity Dig Toggle
    eventManager:RegisterForEvent(moduleName, EVENT_ANTIQUITY_DIGGING_READY_TO_PLAY, ChatAnnouncements.OnDigStart)
    eventManager:RegisterForEvent(moduleName, EVENT_ANTIQUITY_DIGGING_GAME_OVER, ChatAnnouncements.OnDigEnd)

    -- Timed Activity
    if IsTimedActivitySystemAvailable() then
        eventManager:UnregisterForEvent(moduleName, EVENT_TIMED_ACTIVITY_TRACKING_UPDATED)
        eventManager:UnregisterForEvent(moduleName, EVENT_TIMED_ACTIVITY_PROGRESS_UPDATED)
        eventManager:RegisterForEvent(moduleName, EVENT_TIMED_ACTIVITY_TRACKING_UPDATED, ChatAnnouncements.OnTimedActivityTrackingUpdated)
        eventManager:RegisterForEvent(moduleName, EVENT_TIMED_ACTIVITY_PROGRESS_UPDATED, ChatAnnouncements.OnTimedActivityProgressUpdated)
        eventManager:RegisterForEvent(moduleName, EVENT_TIMED_ACTIVITIES_REROLL_PRICE_RESET, ChatAnnouncements.OnTimedActivitiesRerollPriceReset)
    end

    eventManager:RegisterForEvent(moduleName, EVENT_TAMRIEL_TOMES_END_OF_SEASON_RECAP_AVAILABLE, ChatAnnouncements.OnTamrielTomesEndOfSeasonRecapAvailable)

    -- Promotional Events Activity
    eventManager:RegisterForEvent(moduleName, EVENT_PROMOTIONAL_EVENTS_ACTIVITY_PROGRESS_UPDATED, ChatAnnouncements.OnPromotionalEventsActivityProgressUpdated)
    ChatAnnouncements.RegisterPromotionalEventClaimHooks()
    ChatAnnouncements.RegisterGemExtractHooks()

    eventManager:RegisterForEvent(moduleName, EVENT_CRAFTED_ABILITY_LOCK_STATE_CHANGED, ChatAnnouncements.OnCraftedAbilityLockStateChanged)
    eventManager:RegisterForEvent(moduleName, EVENT_CRAFTED_ABILITY_SCRIPT_LOCK_STATE_CHANGED, ChatAnnouncements.OnCraftedAbilityScriptLockStateChanged)

    ChatAnnouncements.RegisterGuildEvents()
    ChatAnnouncements.RegisterSocialEvents()
    ChatAnnouncements.RegisterCampaignQueueEvents()
    ChatAnnouncements.RegisterDisguiseEvents()
    ChatAnnouncements.RegisterQuestEvents()

    ChatAnnouncements.HookFunction()

    -- Index members for Group Loot
    ChatAnnouncements.IndexGroupLoot()
end

---------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------
-- EVENT HANDLER AND COLOR REGISTRATION -----------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------

function ChatAnnouncements.RegisterColorEvents()
    local SV = ChatAnnouncements.SV -- store the SV table in a local variable for better performance

    ColorizeColors.CurrencyColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyColor))
    ColorizeColors.CurrencyUpColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyColorUp))
    ColorizeColors.CurrencyDownColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyColorDown))
    ColorizeColors.CollectibleColorize1 = ZO_ColorDef:New(unpack(SV.Collectibles.CollectibleColor1))
    ColorizeColors.CollectibleColorize2 = ZO_ColorDef:New(unpack(SV.Collectibles.CollectibleColor2))
    ColorizeColors.CollectibleUseColorize = ZO_ColorDef:New(unpack(SV.Collectibles.CollectibleUseColor))
    ColorizeColors.CurrencyGoldColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyGoldColor))
    ColorizeColors.CurrencyAPColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyAPColor))
    ColorizeColors.CurrencyTVColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyTVColor))
    ColorizeColors.CurrencyWVColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyWVColor))
    ColorizeColors.CurrencyOutfitTokenColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyOutfitTokenColor))
    ColorizeColors.CurrencyUndauntedColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyUndauntedColor))
    ColorizeColors.CurrencyUndauntedCrestsColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyUndauntedCrestsColor))
    ColorizeColors.CurrencyTransmuteColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyTransmuteColor))
    ColorizeColors.CurrencyCrownsColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyCrownsColor))
    ColorizeColors.CurrencyCrownGemsColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyCrownGemsColor))
    ColorizeColors.CurrencyEndlessColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyEndlessColor))
    ColorizeColors.CurrencySealsColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencySealsColor))
    ColorizeColors.CurrencyTradeBarsColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyTradeBarsColor))
    ColorizeColors.CurrencyTomePointsColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyTomePointsColor))
    ColorizeColors.CurrencyTomePointCachesColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyTomePointCachesColor))
    ColorizeColors.CurrencyTomeTokensColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyTomeTokensColor))
    ColorizeColors.CurrencyTomeChallengeRerollsColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyTomeChallengeRerollsColor))
    ColorizeColors.CurrencyImperialFragmentsColorize = ZO_ColorDef:New(unpack(SV.Currency.CurrencyImperialFragmentsColor))
    ColorizeColors.DisguiseAlertColorize = ZO_ColorDef:New(unpack(SV.Notify.DisguiseAlertColor))
    ColorizeColors.AchievementColorize1 = ZO_ColorDef:New(unpack(SV.Achievement.AchievementColor1))
    ColorizeColors.AchievementColorize2 = ZO_ColorDef:New(unpack(SV.Achievement.AchievementColor2))
    ColorizeColors.LorebookColorize1 = ZO_ColorDef:New(unpack(SV.Lorebooks.LorebookColor1))
    ColorizeColors.LorebookColorize2 = ZO_ColorDef:New(unpack(SV.Lorebooks.LorebookColor2))
    ColorizeColors.ExperienceMessageColorize = ZO_ColorDef:New(unpack(SV.XP.ExperienceColorMessage)):ToHex()
    ColorizeColors.ExperienceNameColorize = ZO_ColorDef:New(unpack(SV.XP.ExperienceColorName)):ToHex()
    ColorizeColors.ExperienceLevelUpColorize = ZO_ColorDef:New(unpack(SV.XP.ExperienceLevelUpColor))
    ColorizeColors.SkillPointColorize1 = ZO_ColorDef:New(unpack(SV.Skills.SkillPointColor1))
    ColorizeColors.SkillPointColorize2 = ZO_ColorDef:New(unpack(SV.Skills.SkillPointColor2))
    ColorizeColors.SkillLineColorize = ZO_ColorDef:New(unpack(SV.Skills.SkillLineColor))
    ColorizeColors.SkillGuildColorize = ZO_ColorDef:New(unpack(SV.Skills.SkillGuildColor)):ToHex()
    ColorizeColors.SkillGuildColorizeFG = ZO_ColorDef:New(unpack(SV.Skills.SkillGuildColorFG)):ToHex()
    ColorizeColors.SkillGuildColorizeMG = ZO_ColorDef:New(unpack(SV.Skills.SkillGuildColorMG)):ToHex()
    ColorizeColors.SkillGuildColorizeUD = ZO_ColorDef:New(unpack(SV.Skills.SkillGuildColorUD)):ToHex()
    ColorizeColors.SkillGuildColorizeTG = ZO_ColorDef:New(unpack(SV.Skills.SkillGuildColorTG)):ToHex()
    ColorizeColors.SkillGuildColorizeDB = ZO_ColorDef:New(unpack(SV.Skills.SkillGuildColorDB)):ToHex()
    ColorizeColors.SkillGuildColorizePO = ZO_ColorDef:New(unpack(SV.Skills.SkillGuildColorPO)):ToHex()
    ColorizeColors.QuestColorLocNameColorize = ZO_ColorDef:New(unpack(SV.Quests.QuestColorLocName)):ToHex()
    ColorizeColors.QuestColorLocDescriptionColorize = ZO_ColorDef:New(unpack(SV.Quests.QuestColorLocDescription)):ToHex()
    ColorizeColors.QuestColorQuestNameColorize = ZO_ColorDef:New(unpack(SV.Quests.QuestColorName))
    ColorizeColors.QuestColorQuestDescriptionColorize = ZO_ColorDef:New(unpack(SV.Quests.QuestColorDescription)):ToHex()
    ColorizeColors.StorageRidingColorize = ZO_ColorDef:New(unpack(SV.Notify.StorageRidingColor))
    ColorizeColors.StorageRidingBookColorize = ZO_ColorDef:New(unpack(SV.Notify.StorageRidingBookColor))
    ColorizeColors.StorageBagColorize = ZO_ColorDef:New(unpack(SV.Notify.StorageBagColor))
    ColorizeColors.ArmoryBuildColorize = ZO_ColorDef:New(unpack(SV.Notify.ArmoryBuildColor))
    ColorizeColors.GuildColorize = ZO_ColorDef:New(unpack(SV.Social.GuildColor))
    ColorizeColors.AntiquityColorize = ZO_ColorDef:New(unpack(SV.Antiquities.AntiquityColor))
end

local function GetChatOutputSocialSettings()
    return LUIE.SV and LUIE.SV.ChatOutput and LUIE.SV.ChatOutput.Social
end

function ChatAnnouncements.RegisterSocialEvents()
    eventManager:RegisterForEvent(moduleName, EVENT_FRIEND_ADDED, ChatAnnouncements.FriendAdded)
    eventManager:RegisterForEvent(moduleName, EVENT_FRIEND_REMOVED, ChatAnnouncements.FriendRemoved)
    eventManager:RegisterForEvent(moduleName, EVENT_INCOMING_FRIEND_INVITE_ADDED, ChatAnnouncements.FriendInviteAdded)
    eventManager:RegisterForEvent(moduleName, EVENT_IGNORE_ADDED, ChatAnnouncements.IgnoreAdded)
    eventManager:RegisterForEvent(moduleName, EVENT_IGNORE_REMOVED, ChatAnnouncements.IgnoreRemoved)
    eventManager:RegisterForEvent(moduleName, EVENT_FRIEND_PLAYER_STATUS_CHANGED, ChatAnnouncements.FriendPlayerStatus)
    ChatAnnouncements.RegisterSocialChatRouter()
end

function ChatAnnouncements.RegisterQuestEvents()
    eventManager:RegisterForEvent(moduleName, EVENT_QUEST_SHARED, ChatAnnouncements.QuestShared)
    -- Create a table for quests
    for i = 1, MAX_JOURNAL_QUESTS do
        if IsValidQuestIndex(i) then
            local name = GetJournalQuestName(i)
            local questType = GetJournalQuestType(i)
            local zoneDisplayType = GetJournalQuestZoneDisplayType(i)

            if name == "" then
                name = questJournalUnknownQuestNameText
            end

            S.g_questIndex[name] =
            {
                questType = questType,
                zoneDisplayType = zoneDisplayType,
            }
        end
    end
end

function ChatAnnouncements.RegisterAchievementsEvent()
    eventManager:UnregisterForEvent(moduleName, EVENT_ACHIEVEMENT_UPDATED)
    if ChatAnnouncements.SV.Achievement.AchievementUpdateCA or ChatAnnouncements.SV.Achievement.AchievementUpdateAlert then
        eventManager:RegisterForEvent(moduleName, EVENT_ACHIEVEMENT_UPDATED, ChatAnnouncements.OnAchievementUpdated)
    end
end

function ChatAnnouncements.RegisterXPEvents()
    eventManager:UnregisterForEvent(moduleName, EVENT_EXPERIENCE_GAIN)
    if ChatAnnouncements.SV.XP.Experience or ChatAnnouncements.SV.XP.ExperienceLevelUpAlert then
        eventManager:RegisterForEvent(moduleName, EVENT_EXPERIENCE_GAIN, ChatAnnouncements.OnExperienceGain)
    end
end

function ChatAnnouncements.RegisterAbilityProgressionXpEvents()
    eventManager:UnregisterForEvent(moduleName, EVENT_ABILITY_PROGRESSION_XP_UPDATE)
    eventManager:UnregisterForEvent(moduleName .. "AbilityXpSkills", EVENT_SKILLS_FULL_UPDATE)
    if ChatAnnouncements.SV.Skills.SkillAbilityXpCA or ChatAnnouncements.SV.Skills.SkillAbilityXpAlert then
        eventManager:RegisterForEvent(moduleName, EVENT_ABILITY_PROGRESSION_XP_UPDATE, ChatAnnouncements.OnAbilityProgressionXpUpdate)
        eventManager:RegisterForEvent(moduleName .. "AbilityXpSkills", EVENT_SKILLS_FULL_UPDATE, function ()
            ChatAnnouncements.MarkAbilityProgressionXpCacheDirty()
            ChatAnnouncements.RefreshAbilityProgressionXpCache()
        end)
        ChatAnnouncements.RefreshAbilityProgressionXpCache()
    else
        ChatAnnouncements.RefreshAbilityProgressionXpCache()
    end
end

function ChatAnnouncements.RegisterGoldEvents()
    eventManager:UnregisterForEvent(moduleName, EVENT_CURRENCY_UPDATE)
    eventManager:UnregisterForEvent(moduleName, EVENT_PENDING_CURRENCY_REWARD_CACHED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_ATTACHMENT_ADDED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_ATTACHMENT_REMOVED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_CLOSE_MAILBOX)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_SEND_SUCCESS)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_ATTACHED_MONEY_CHANGED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_COD_CHANGED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_REMOVED)

    eventManager:RegisterForEvent(moduleName, EVENT_CURRENCY_UPDATE, ChatAnnouncements.OnCurrencyUpdate)
    eventManager:RegisterForEvent(moduleName, EVENT_PENDING_CURRENCY_REWARD_CACHED, ChatAnnouncements.OnPendingCurrencyRewardCached)
    eventManager:RegisterForEvent(moduleName, EVENT_LOOT_UPDATED, ChatAnnouncements.OnLootUpdated)
    eventManager:RegisterForEvent(moduleName, EVENT_MAIL_ATTACHMENT_ADDED, ChatAnnouncements.OnMailAttach)
    eventManager:RegisterForEvent(moduleName, EVENT_MAIL_ATTACHMENT_REMOVED, ChatAnnouncements.OnMailAttachRemove)
    eventManager:RegisterForEvent(moduleName, EVENT_MAIL_CLOSE_MAILBOX, ChatAnnouncements.OnMailCloseBox)
    eventManager:RegisterForEvent(moduleName, EVENT_MAIL_SEND_SUCCESS, ChatAnnouncements.OnMailSuccess)
    eventManager:RegisterForEvent(moduleName, EVENT_MAIL_ATTACHED_MONEY_CHANGED, ChatAnnouncements.MailMoneyChanged)
    eventManager:RegisterForEvent(moduleName, EVENT_MAIL_COD_CHANGED, ChatAnnouncements.MailCODChanged)
    eventManager:RegisterForEvent(moduleName, EVENT_MAIL_REMOVED, ChatAnnouncements.MailRemoved)
end

function ChatAnnouncements.RegisterMailEvents()
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_READABLE)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_TAKE_ATTACHED_ITEM_SUCCESS)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_TAKE_ATTACHED_MONEY_SUCCESS)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_TAKE_ALL_ATTACHMENTS_IN_CATEGORY_RESPONSE)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_ATTACHMENT_ADDED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_ATTACHMENT_REMOVED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_OPEN_MAILBOX)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_CLOSE_MAILBOX)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_SEND_SUCCESS)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_ATTACHED_MONEY_CHANGED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_COD_CHANGED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_REMOVED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_INBOX_UPDATE)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_LISTS_INITIALIZED)
    eventManager:UnregisterForEvent(moduleName, EVENT_MAIL_LISTS_UPDATED)
    if ChatAnnouncements.SV.Inventory.LootMail then
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_READABLE, ChatAnnouncements.OnMailReadable)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_TAKE_ATTACHED_ITEM_SUCCESS, ChatAnnouncements.OnMailTakeAttachedItem)
    end
    if ChatAnnouncements.SV.Inventory.LootMail or ChatAnnouncements.SV.Currency.CurrencyGoldChange then
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_TAKE_ATTACHED_MONEY_SUCCESS, ChatAnnouncements.OnMailTakeAttachedMoney)
    end
    eventManager:RegisterForEvent(moduleName, EVENT_MAIL_TAKE_ALL_ATTACHMENTS_IN_CATEGORY_RESPONSE, ChatAnnouncements.OnMailTakeAllResponse)
    ChatAnnouncements.InstallTakeAllMailHook()
    if ChatAnnouncements.SV.Inventory.LootMail or ChatAnnouncements.SV.Currency.CurrencyGoldChange then
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_ATTACHMENT_ADDED, ChatAnnouncements.OnMailAttach)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_ATTACHMENT_REMOVED, ChatAnnouncements.OnMailAttachRemove)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_SEND_SUCCESS, ChatAnnouncements.OnMailSuccess)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_ATTACHED_MONEY_CHANGED, ChatAnnouncements.MailMoneyChanged)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_COD_CHANGED, ChatAnnouncements.MailCODChanged)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_REMOVED, ChatAnnouncements.MailRemoved)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_INBOX_UPDATE, ChatAnnouncements.OnMailInboxUpdate)
    end
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootMail or ChatAnnouncements.SV.Currency.CurrencyGoldChange then
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_OPEN_MAILBOX, ChatAnnouncements.OnMailOpenBox)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_CLOSE_MAILBOX, ChatAnnouncements.OnMailCloseBox)
    end
    if ChatAnnouncements.SV.Inventory.LootMail then
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_LISTS_INITIALIZED, ChatAnnouncements.OnMailListsUpdated)
        eventManager:RegisterForEvent(moduleName, EVENT_MAIL_LISTS_UPDATED, ChatAnnouncements.OnMailListsUpdated)
    end
end

--- P50 mail list refresh (hireling sender fallback uses GetMailInfoFromMailList at loot time).
function ChatAnnouncements.OnMailListsUpdated()
end

function ChatAnnouncements.RegisterLootEvents()
    -- NON CONDITIONAL EVENTS
    -- LOCKPICK
    eventManager:RegisterForEvent(moduleName, EVENT_LOCKPICK_BROKE, ChatAnnouncements.MiscAlertLockBroke)
    eventManager:RegisterForEvent(moduleName, EVENT_LOCKPICK_SUCCESS, ChatAnnouncements.MiscAlertLockSuccess)
    -- LOOT RECEIVED
    eventManager:UnregisterForEvent(moduleName, EVENT_LOOT_RECEIVED)
    eventManager:UnregisterForEvent(moduleName, EVENT_INVENTORY_ITEM_USED)
    -- QUEST REWARD CONTEXT
    -- INDEX
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    -- VENDOR
    eventManager:UnregisterForEvent(moduleName, EVENT_BUYBACK_RECEIPT)
    eventManager:UnregisterForEvent(moduleName, EVENT_BUY_RECEIPT)
    eventManager:UnregisterForEvent(moduleName, EVENT_SELL_RECEIPT)
    eventManager:UnregisterForEvent(moduleName, EVENT_OPEN_FENCE)
    eventManager:UnregisterForEvent(moduleName, EVENT_CLOSE_STORE)
    eventManager:UnregisterForEvent(moduleName, EVENT_OPEN_STORE)
    eventManager:UnregisterForEvent(moduleName, EVENT_CLOSE_TRADING_HOUSE)
    eventManager:UnregisterForEvent(moduleName, EVENT_OPEN_TRADING_HOUSE)
    eventManager:UnregisterForEvent(moduleName, EVENT_ITEM_LAUNDER_RESULT)
    -- TRADING POST
    eventManager:UnregisterForEvent(moduleName, EVENT_TRADING_HOUSE_RESPONSE_RECEIVED)
    -- BANK
    eventManager:UnregisterForEvent(moduleName, EVENT_OPEN_BANK)
    eventManager:UnregisterForEvent(moduleName, EVENT_CLOSE_BANK)
    eventManager:UnregisterForEvent(moduleName, EVENT_OPEN_GUILD_BANK)
    eventManager:UnregisterForEvent(moduleName, EVENT_CLOSE_GUILD_BANK)
    eventManager:UnregisterForEvent(moduleName, EVENT_GUILD_BANK_SELECTED)
    eventManager:UnregisterForEvent(moduleName, EVENT_GUILD_BANK_ITEM_ADDED)
    eventManager:UnregisterForEvent(moduleName, EVENT_GUILD_BANK_ITEM_REMOVED)
    eventManager:UnregisterForEvent(moduleName, EVENT_FURNITURE_ITEMS_TRANSFERRED_TO_FURNITURE_VAULT)
    -- CRAFT
    eventManager:UnregisterForEvent(moduleName, EVENT_CRAFTING_STATION_INTERACT)
    eventManager:UnregisterForEvent(moduleName, EVENT_END_CRAFTING_STATION_INTERACT)
    eventManager:UnregisterForEvent(moduleName, EVENT_CRAFT_STARTED)
    eventManager:UnregisterForEvent(moduleName, EVENT_CRAFT_COMPLETED)
    eventManager:UnregisterForUpdate(moduleName .. "ImprovementResult")
    -- TRADE
    eventManager:UnregisterForEvent(moduleName, EVENT_TRADE_ITEM_ADDED)
    eventManager:UnregisterForEvent(moduleName, EVENT_TRADE_ITEM_REMOVED)
    -- JUSTICE
    eventManager:UnregisterForEvent(moduleName, EVENT_JUSTICE_STOLEN_ITEMS_REMOVED)
    eventManager:UnregisterForEvent(moduleName, EVENT_JUSTICE_GOLD_PICKPOCKETED)
    eventManager:UnregisterForEvent(moduleName .. "WeaponPair", EVENT_ACTIVE_WEAPON_PAIR_CHANGED)
    -- LOOT FAILED
    eventManager:UnregisterForEvent(moduleName, EVENT_QUEST_COMPLETE_ATTEMPT_FAILED_INVENTORY_FULL)
    eventManager:UnregisterForEvent(moduleName, EVENT_INVENTORY_IS_FULL)
    eventManager:UnregisterForEvent(moduleName, EVENT_LOOT_ITEM_FAILED)
    eventManager:UnregisterForEvent(moduleName, EVENT_ADVENTURE_ZONE_FACTION_REPUTATION_CHANGED)

    -- LOOT RECEIVED
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootQuestAdd or ChatAnnouncements.SV.Inventory.LootQuestRemove then
        eventManager:RegisterForEvent(moduleName, EVENT_LOOT_RECEIVED, ChatAnnouncements.OnLootReceived)
        eventManager:RegisterForEvent(moduleName, EVENT_INVENTORY_ITEM_USED, ChatAnnouncements.OnInventoryItemUsed)
    end
    if ChatAnnouncements.SV.Inventory.Loot then
        eventManager:RegisterForEvent(moduleName, EVENT_JUSTICE_GOLD_PICKPOCKETED, ChatAnnouncements.OnJusticeGoldPickpocketed)
    end
    -- QUEST LOOT
    if ChatAnnouncements.SV.Inventory.LootQuestAdd or ChatAnnouncements.SV.Inventory.LootQuestRemove then
        ChatAnnouncements.AddQuestItemsToIndex()
    end
    -- INDEX
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise then
        ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
        S.g_equippedStacks = {}
        S.g_inventoryStacks = {}
        ChatAnnouncements.IndexEquipped()
        ChatAnnouncements.IndexInventory()
    end
    if ChatAnnouncements.SV.Inventory.Loot then
        eventManager:RegisterForEvent(moduleName, EVENT_ADVENTURE_ZONE_FACTION_REPUTATION_CHANGED, ChatAnnouncements.OnAdventureZoneFactionReputationChanged)
    end
    -- VENDOR
    if ChatAnnouncements.SV.Inventory.LootVendor then
        eventManager:RegisterForEvent(moduleName, EVENT_BUYBACK_RECEIPT, ChatAnnouncements.OnBuybackItem)
        eventManager:RegisterForEvent(moduleName, EVENT_BUY_RECEIPT, ChatAnnouncements.OnBuyItem)
        eventManager:RegisterForEvent(moduleName, EVENT_SELL_RECEIPT, ChatAnnouncements.OnSellItem)
        eventManager:RegisterForEvent(moduleName, EVENT_ITEM_LAUNDER_RESULT, ChatAnnouncements.FenceSuccess)
    end
    -- TRADING POST
    if ChatAnnouncements.SV.Inventory.LootShowList then
        eventManager:RegisterForEvent(moduleName, EVENT_TRADING_HOUSE_RESPONSE_RECEIVED, ChatAnnouncements.TradingHouseResponseReceived)
    end
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootVendor then
        eventManager:RegisterForEvent(moduleName, EVENT_OPEN_FENCE, ChatAnnouncements.FenceOpen)
        eventManager:RegisterForEvent(moduleName, EVENT_OPEN_STORE, ChatAnnouncements.StoreOpen)
        eventManager:RegisterForEvent(moduleName, EVENT_CLOSE_STORE, ChatAnnouncements.StoreClose)
        eventManager:RegisterForEvent(moduleName, EVENT_OPEN_TRADING_HOUSE, ChatAnnouncements.GuildStoreOpen)
        eventManager:RegisterForEvent(moduleName, EVENT_CLOSE_TRADING_HOUSE, ChatAnnouncements.GuildStoreClose)
    end
    -- BANK
    if ChatAnnouncements.SV.Inventory.LootBank then
        eventManager:RegisterForEvent(moduleName, EVENT_GUILD_BANK_ITEM_ADDED, ChatAnnouncements.GuildBankItemAdded)
        eventManager:RegisterForEvent(moduleName, EVENT_GUILD_BANK_ITEM_REMOVED, ChatAnnouncements.GuildBankItemRemoved)
    end
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootBank then
        eventManager:RegisterForEvent(moduleName, EVENT_OPEN_BANK, ChatAnnouncements.BankOpen)
        eventManager:RegisterForEvent(moduleName, EVENT_CLOSE_BANK, ChatAnnouncements.BankClose)
        eventManager:RegisterForEvent(moduleName, EVENT_OPEN_GUILD_BANK, ChatAnnouncements.GuildBankOpen)
        eventManager:RegisterForEvent(moduleName, EVENT_CLOSE_GUILD_BANK, ChatAnnouncements.GuildBankClose)
        eventManager:RegisterForEvent(moduleName, EVENT_FURNITURE_ITEMS_TRANSFERRED_TO_FURNITURE_VAULT, ChatAnnouncements.OnFurnitureItemsTransferredToVault)
    end
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootBank or ChatAnnouncements.SV.Currency.CurrencyGoldChange then
        eventManager:RegisterForEvent(moduleName, EVENT_GUILD_BANK_SELECTED, ChatAnnouncements.GuildBankSelected)
    end
    if ChatAnnouncements.SV.Inventory.LootTrade then
        eventManager:RegisterForEvent(moduleName, EVENT_TRADE_ITEM_ADDED, ChatAnnouncements.OnTradeAdded)
        eventManager:RegisterForEvent(moduleName, EVENT_TRADE_ITEM_REMOVED, ChatAnnouncements.OnTradeRemoved)
    end
    -- TRADE
    eventManager:RegisterForEvent(moduleName, EVENT_TRADE_INVITE_ACCEPTED, ChatAnnouncements.TradeInviteAccepted)
    -- CRAFT
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootCraft then
        eventManager:RegisterForEvent(moduleName, EVENT_CRAFTING_STATION_INTERACT, ChatAnnouncements.CraftingOpen)
        eventManager:RegisterForEvent(moduleName, EVENT_END_CRAFTING_STATION_INTERACT, ChatAnnouncements.CraftingClose)
    end
    -- DESTROY
    eventManager:RegisterForEvent(moduleName, EVENT_INVENTORY_ITEM_DESTROYED, ChatAnnouncements.DestroyItem)
    -- PACK SIEGE
    eventManager:RegisterForEvent(moduleName, EVENT_DISABLE_SIEGE_PACKUP_ABILITY, ChatAnnouncements.OnPackSiege)
    -- JUSTICE
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Notify.NotificationConfiscateCA or ChatAnnouncements.SV.Notify.NotificationConfiscateAlert or ChatAnnouncements.SV.Inventory.LootShowDisguise then
        eventManager:RegisterForEvent(moduleName, EVENT_JUSTICE_STOLEN_ITEMS_REMOVED, ChatAnnouncements.JusticeStealRemove)
    end
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootConfiscate or ChatAnnouncements.SV.Notify.NotificationConfiscateCA or ChatAnnouncements.SV.Notify.NotificationConfiscateAlert then
        eventManager:RegisterForEvent(moduleName .. "WeaponPair", EVENT_ACTIVE_WEAPON_PAIR_CHANGED, ChatAnnouncements.OnActiveWeaponPairChanged)
    end

    --[[if ChatAnnouncements.SV.ShowLootFail then
        eventManager:RegisterForEvent(moduleName, EVENT_QUEST_COMPLETE_ATTEMPT_FAILED_INVENTORY_FULL, ChatAnnouncements.InventoryFullQuest)
        eventManager:RegisterForEvent(moduleName, EVENT_INVENTORY_IS_FULL, ChatAnnouncements.InventoryFull)
        eventManager:RegisterForEvent(moduleName, EVENT_LOOT_ITEM_FAILED, ChatAnnouncements.LootItemFailed)
    end]]
end

function ChatAnnouncements.RegisterLootHistoryHooks()
    -- See HookFunction for rationale: ZO_PostHook is multiplicative; sentinel
    -- prevents double-fire if RegisterLootHistoryHooks is invoked more than once.
    if ChatAnnouncements._lootHistoryHooksInstalled then
        return
    end
    ZO_PostHook(ZO_LootHistory_Shared, "AddAdventureZoneFactionReputation", function (_, reputationAdded)
        ChatAnnouncements.QueueAdventureZoneFactionReputationGain(reputationAdded)
    end)
    ChatAnnouncements._lootHistoryHooksInstalled = true
end

function ChatAnnouncements.RegisterDisguiseEvents()
    eventManager:UnregisterForEvent(moduleName .. "Player", EVENT_DISGUISE_STATE_CHANGED)
    if ChatAnnouncements.SV.Notify.DisguiseCA or ChatAnnouncements.SV.Notify.DisguiseCSA or ChatAnnouncements.SV.Notify.DisguiseAlert or ChatAnnouncements.SV.Notify.DisguiseWarnCA or ChatAnnouncements.SV.Notify.DisguiseWarnCSA or ChatAnnouncements.SV.Notify.DisguiseWarnAlert then
        eventManager:RegisterForEvent(moduleName .. "Player", EVENT_DISGUISE_STATE_CHANGED, ChatAnnouncements.DisguiseState)
        eventManager:AddFilterForEvent(moduleName .. "Player", EVENT_DISGUISE_STATE_CHANGED, REGISTER_FILTER_UNIT_TAG, "player")
        S.g_currentDisguise = GetItemId(BAG_WORN, EQUIP_SLOT_COSTUME) -- Get the currently equipped disguise itemId if any
        if S.g_activatedFirstLoad then
            S.g_disguiseState = 0
            S.g_activatedFirstLoad = false
        else
            S.g_disguiseState = GetUnitDisguiseState("player") -- Get current player disguise state
            if S.g_disguiseState > 0 then
                S.g_disguiseState = 1                          -- Simplify all the various states into a basic 0 = false, 1 = true value
            end
        end
    end
end

---------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------

--- Build a display-name chat link, or plain linkText if undecoratedDisplayName is missing (avoids malformed |H1:display|h links).
--- @param linkText string Text shown for the link
--- @param undecoratedDisplayName string|nil Undecorated @name stored in link data (must be non-empty for a link)
--- @return string
function ChatAnnouncements.CreateDisplayNameLink(linkText, undecoratedDisplayName)
    if undecoratedDisplayName == nil or undecoratedDisplayName == "" then
        return linkText or ""
    end
    if ChatAnnouncements.SV.BracketOptionCharacter == 1 then
        return ZO_LinkHandler_CreateLinkWithoutBrackets(linkText, nil, DISPLAY_NAME_LINK_TYPE, undecoratedDisplayName)
    end
    return ZO_LinkHandler_CreateLink(linkText, nil, DISPLAY_NAME_LINK_TYPE, undecoratedDisplayName)
end

--- Build a character chat link, or empty string if characterName is missing.
--- @param characterName string|nil
--- @return string
function ChatAnnouncements.CreateCharacterLink(characterName)
    if characterName == nil or characterName == "" then
        return ""
    end
    if ChatAnnouncements.SV.BracketOptionCharacter == 1 then
        return ZO_LinkHandler_CreateLinkWithoutBrackets(characterName, nil, CHARACTER_LINK_TYPE, characterName)
    end
    return ZO_LinkHandler_CreateLink(characterName, nil, CHARACTER_LINK_TYPE, characterName)
end

local function NameFieldNonEmpty(name)
    return name ~= nil and name ~= ""
end

-- Called by most functions that use character or display name to resolve LINK display method.
-- platformDisplayName is optional. Index 4 shows it, and links still target the crossplay @UserID.
-- An empty platform name uses the same result as index 1.
--- @param characterName string
--- @param displayName string
--- @param platformDisplayName string|nil
--- @return string
function ChatAnnouncements.ResolveNameLink(characterName, displayName, platformDisplayName)
    local hasChar = NameFieldNonEmpty(characterName)
    local hasDisplay = NameFieldNonEmpty(displayName)
    local hasPlatform = NameFieldNonEmpty(platformDisplayName)
    local opt = ChatAnnouncements.SV.ChatPlayerDisplayOptions

    if opt == 4 and not hasPlatform then
        opt = 1
    end

    if opt == 1 then
        if hasDisplay then
            return ChatAnnouncements.CreateDisplayNameLink(displayName, displayName)
        end
        if hasChar then
            return ChatAnnouncements.CreateCharacterLink(characterName)
        end
        return ""
    elseif opt == 2 then
        if hasChar then
            return ChatAnnouncements.CreateCharacterLink(characterName)
        end
        if hasDisplay then
            return ChatAnnouncements.CreateDisplayNameLink(displayName, displayName)
        end
        return ""
    elseif opt == 3 then
        if hasDisplay then
            local displayBothString = zo_strformat("<<1>><<2>>", hasChar and characterName or "", displayName)
            return ChatAnnouncements.CreateDisplayNameLink(displayBothString, displayName)
        end
        if hasChar then
            return ChatAnnouncements.CreateCharacterLink(characterName)
        end
        return ""
    elseif opt == 4 then
        if hasDisplay then
            return ChatAnnouncements.CreateDisplayNameLink(platformDisplayName, displayName)
        end
        return platformDisplayName
    end
    return ""
end

-- Called by most functions that use character or display name to resolve NON-LINK display method (mostly used for alerts).
-- platformDisplayName is optional. Index 4 shows it, or the index 1 name when it is empty.
--- @param characterName string
--- @param displayName string
--- @param platformDisplayName string|nil
--- @return string
function ChatAnnouncements.ResolveNameNoLink(characterName, displayName, platformDisplayName)
    local hasChar = NameFieldNonEmpty(characterName)
    local hasDisplay = NameFieldNonEmpty(displayName)
    local hasPlatform = NameFieldNonEmpty(platformDisplayName)
    local opt = ChatAnnouncements.SV.ChatPlayerDisplayOptions

    if opt == 4 and not hasPlatform then
        opt = 1
    end

    if opt == 1 then
        return (hasDisplay and displayName) or (hasChar and characterName) or ""
    elseif opt == 2 then
        return (hasChar and characterName) or (hasDisplay and displayName) or ""
    elseif opt == 3 then
        return zo_strformat("<<1>><<2>>", hasChar and characterName or "", hasDisplay and displayName or "")
    elseif opt == 4 then
        return platformDisplayName
    end
    return ""
end

function ChatAnnouncements.OnDigStart()
    S.g_weAreInADig = true
end

function ChatAnnouncements.OnDigEnd()
    zo_callLater(function ()
                     S.g_weAreInADig = false
                 end, 1000)
end

-- Copied from Writ Creator for CSA handling purposes - Only called when WritCreater is detected so shouldn't cause issues
--- @param questId integer
--- @return boolean|nil
function I.isQuestWritQuest(questId)
    local writs = WritCreater.writSearch()
    for k, v in pairs(writs) do
        if v == questId then
            return true
        end
    end
end

-- Copied from Writ Creator for CSA handling purposes - Only called when WritCreater is detected so shouldn't cause issues
--- @param questIndex integer
--- @return string|false
function I.rejectQuest(questIndex)
    if not WritCreater or not WritCreater.GetSettings then
        return false
    end
    local settings = WritCreater:GetSettings()
    if not settings or not settings.skipItemQuests then
        return false
    end
    for itemLink, _ in pairs(settings.skipItemQuests) do
        if not settings.skipItemQuests[itemLink] then
            for i = 1, GetJournalQuestNumConditions(questIndex, QUEST_MAIN_STEP_INDEX) do
                if DoesItemLinkFulfillJournalQuestCondition(itemLink, questIndex, 1, i) then
                    return itemLink
                end
            end
        end
    end
    return false
end

--- @param eventId integer
--- @param displayName string
function ChatAnnouncements.FriendAdded(eventId, displayName)
    local social = GetChatOutputSocialSettings()
    if social and social.FriendIgnoreCA then
        local displayNameLink = ChatAnnouncements.CreateDisplayNameLink(displayName, displayName)
        ChatOutput:Print(zo_strformat(friendsFriendAddedFormat, displayNameLink), true)
    end
    if ChatAnnouncements.SV.Social.FriendIgnoreAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, zo_strformat(friendsFriendAddedFormat, displayName))
    end
end

--- @param eventId integer
--- @param displayName string
function ChatAnnouncements.FriendRemoved(eventId, displayName)
    local social = GetChatOutputSocialSettings()
    if social and social.FriendIgnoreCA then
        local displayNameLink = ChatAnnouncements.CreateDisplayNameLink(displayName, displayName)
        ChatOutput:Print(zo_strformat(friendsFriendRemovedFormat, displayNameLink), true)
    end
    if ChatAnnouncements.SV.Social.FriendIgnoreAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, zo_strformat(friendsFriendRemovedFormat, displayName))
    end
end

--- @param eventId integer
--- @param displayName string
function ChatAnnouncements.FriendInviteAdded(eventId, displayName)
    local social = GetChatOutputSocialSettings()
    if social and social.FriendIgnoreCA then
        local displayNameLink = ChatAnnouncements.CreateDisplayNameLink(displayName, displayName)
        ChatOutput:Print(zo_strformat(friendsIncomingFriendRequestFormat, displayNameLink), true)
    end
    if ChatAnnouncements.SV.Social.FriendIgnoreAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, zo_strformat(friendsIncomingFriendRequestFormat, displayName))
    end
end

--- @param eventId integer
--- @param displayName string
function ChatAnnouncements.IgnoreAdded(eventId, displayName)
    local social = GetChatOutputSocialSettings()
    if social and social.FriendIgnoreCA then
        local displayNameLink = ChatAnnouncements.CreateDisplayNameLink(displayName, displayName)
        ChatOutput:Print(zo_strformat(friendsListIgnoreAddedFormat, displayNameLink), true)
    end
    if ChatAnnouncements.SV.Social.FriendIgnoreAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, zo_strformat(friendsListIgnoreAddedFormat, displayName))
    end
end

--- @param eventId integer
--- @param displayName string
function ChatAnnouncements.IgnoreRemoved(eventId, displayName)
    local social = GetChatOutputSocialSettings()
    if social and social.FriendIgnoreCA then
        local displayNameLink = ChatAnnouncements.CreateDisplayNameLink(displayName, displayName)
        ChatOutput:Print(zo_strformat(friendsListIgnoreRemovedFormat, displayNameLink), true)
    end
    if ChatAnnouncements.SV.Social.FriendIgnoreAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, zo_strformat(friendsListIgnoreRemovedFormat, displayName))
    end
end

--- @param eventId integer
--- @param displayName string
--- @param characterName string
--- @param oldStatus integer
--- @param newStatus integer
function ChatAnnouncements.FriendPlayerStatus(eventId, displayName, characterName, oldStatus, newStatus)
    local wasOnline = oldStatus ~= PLAYER_STATUS_OFFLINE
    local isOnline = newStatus ~= PLAYER_STATUS_OFFLINE

    if wasOnline ~= isOnline then
        local loggedString = isOnline and LUIE_STRING_CA_FRIENDS_LIST_LOGGED_ON or LUIE_STRING_CA_FRIENDS_LIST_LOGGED_OFF
        local loggedCharacterString = isOnline and LUIE_STRING_CA_FRIENDS_LIST_CHARACTER_LOGGED_ON or LUIE_STRING_CA_FRIENDS_LIST_CHARACTER_LOGGED_OFF
        local nameFormat = ChatAnnouncements.SV.Social.FriendStatusNameFormat or 1
        local hasChar = NameFieldNonEmpty(characterName)
        local chatText
        local alertText

        if nameFormat == 2 and hasChar then
            local displayNameLink = ChatAnnouncements.CreateDisplayNameLink(displayName, displayName)
            local characterNameLink = ChatAnnouncements.CreateCharacterLink(characterName)
            chatText = zo_strformat(loggedCharacterString, displayNameLink, characterNameLink)
            alertText = zo_strformat(loggedCharacterString, displayName, characterName)
        else
            local nameLink = ChatAnnouncements.ResolveNameLink(characterName, displayName)
            local alertName = ChatAnnouncements.ResolveNameNoLink(characterName, displayName)
            chatText = zo_strformat(loggedString, nameLink)
            alertText = zo_strformat(loggedString, alertName)
        end

        local social = GetChatOutputSocialSettings()
        if social and social.FriendStatusCA then
            ChatOutput:Print(chatText, true)
        end
        if ChatAnnouncements.SV.Social.FriendStatusAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alertText)
        end
    end
end

--- @param eventId integer
--- @param questId integer
function ChatAnnouncements.QuestShared(eventId, questId)
    if ChatAnnouncements.SV.Quests.QuestShareCA or ChatAnnouncements.SV.Quests.QuestShareAlert then
        local questName, characterName, timeSinceRequestMs, displayName = GetOfferedQuestShareInfo(questId)

        local finalName = ChatAnnouncements.ResolveNameLink(characterName, displayName)

        local message = zo_strformat(groupIncomingQuestShareFormat, finalName, ColorizeColors.QuestColorQuestNameColorize:Colorize(questName))
        local alertMessage = zo_strformat(groupIncomingQuestShareP2pFormat, finalName, questName)

        if ChatAnnouncements.SV.Quests.QuestShareCA then
            ChatOutput:Print(message, true)
        end
        if ChatAnnouncements.SV.Quests.QuestShareAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alertMessage)
        end
    end
end

-- EVENT_CHATTER_BEGIN
function ChatAnnouncements.OnChatterBegin()
    S.g_talkingToNPC = true
end

-- EVENT_CHATTER_END
function ChatAnnouncements.OnChatterEnd()
    S.g_talkingToNPC = false
end

-- EVENT_GROUPING_TOOLS_LFG_JOINED
--- @param eventId integer
--- @param locationName string
function ChatAnnouncements.GroupingToolsLFGJoined(eventId, locationName)
    -- Update the current activity id with the one we are in now.
    S.g_currentActivityId = GetCurrentLFGActivityId()
    -- Get the name of the current activityId that is generated on initialization.
    local currentActivityName = I.GetActivityName(S.g_currentActivityId)
    -- If the locationName is different thant the saved currentActivityName we have entered a new LFG instance, so display this message.
    if locationName ~= currentActivityName then
        if ChatAnnouncements.SV.Group.GroupLFGCA then
            ChatOutput:Print(zo_strformat(groupfinderAlertLfgJoinedFormat, locationName), true)
        end
        if ChatAnnouncements.SV.Group.GroupLFGAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, zo_strformat(groupfinderAlertLfgJoinedFormat, locationName))
        end
        S.g_lfgDisableGroupEvents = true
        zo_callLater(function ()
                         S.g_lfgDisableGroupEvents = false
                     end, 3000)
    end
    S.g_joinLFGOverride = true
end

-- EVENT_ACTIVITY_FINDER_STATUS_UPDATE
--- @param eventId integer
--- @param status integer
function ChatAnnouncements.ActivityStatusUpdate(eventId, status)
    -- d("status: " .. status)
    local message
    if S.g_showActivityStatus then
        if not S.g_weDeclinedTheQueue then
            -- If we are NOT queued and were formerly queued, forming group, or in a ready check, display left queue message.
            if status == ACTIVITY_FINDER_STATUS_NONE and (S.g_savedQueueValue == ACTIVITY_FINDER_STATUS_QUEUED or S.g_savedQueueValue == ACTIVITY_FINDER_STATUS_READY_CHECK) then
                message = (groupfinderQueueEndText)
            end
            -- If we are queued and previously we were not queued then display a message.
            if status == ACTIVITY_FINDER_STATUS_QUEUED and (S.g_savedQueueValue == ACTIVITY_FINDER_STATUS_NONE or S.g_savedQueueValue == ACTIVITY_FINDER_STATUS_IN_PROGRESS) then
                message = (groupfinderQueueStartText)
            end
            -- If we were in the queue and are now in progress without a ready check triggered, we left the queue to find a replacement member so this should be displayed.
            if status == ACTIVITY_FINDER_STATUS_IN_PROGRESS and (S.g_savedQueueValue == ACTIVITY_FINDER_STATUS_QUEUED) then
                message = (groupfinderQueueEndText)
            end
        end
    end

    -- If we queue as a group in a completed LFG activity then if someone drops the queue don't show that a group was succesfully formed.
    -- This event handles everyone but the player that declined the check.
    if (status == ACTIVITY_FINDER_STATUS_COMPLETE and S.g_savedQueueValue == ACTIVITY_FINDER_STATUS_QUEUED) or (status == ACTIVITY_FINDER_STATUS_QUEUED and S.g_savedQueueValue == ACTIVITY_FINDER_STATUS_READY_CHECK) then
        -- Don't show if we already got a ready check cancel message.
        if not S.g_lfgHideStatusCancel then
            message = (lfgreadycheckcancelreason3Text)
        end
        S.g_showRCUpdates = true
    end

    if message then
        if ChatAnnouncements.SV.Group.GroupLFGQueueCA then
            ChatOutput:Print(message, true)
        end
        if ChatAnnouncements.SV.Group.GroupLFGQueueAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
        end
    end

    -- Should always trigger at the end result of a ready check failing (none when not in an activity already, complete when in a finished one).
    if status == ACTIVITY_FINDER_STATUS_NONE then
        S.g_showRCUpdates = true
    end
    if status == ACTIVITY_FINDER_STATUS_READY_CHECK then
        S.g_showRCUpdates = false
    end

    -- Debug
    -- if status == ACTIVITY_FINDER_STATUS_FORMING_GROUP and S.g_savedQueueValue ~= ACTIVITY_FINDER_STATUS_FORMING_GROUP then
    --     if LUIE.IsDevDebugEnabled() then
    --         LogRespecDevDebug("Old ACTIVITY_FINDER_STATUS_FORMING_GROUP event triggered")
    --     end
    -- end

    S.g_savedQueueValue = status
end

-- Map activity types to their string IDs and descriptors
local ACTIVITY_TYPE_STRINGS =
{
    [LFG_ACTIVITY_AVA] = { stringId = SI_LFGACTIVITY1 },
    [LFG_ACTIVITY_DUNGEON] = { stringId = SI_LFGACTIVITY2, descriptor = SI_DUNGEON_FINDER_GENERAL_ACTIVITY_DESCRIPTOR },
    [LFG_ACTIVITY_MASTER_DUNGEON] = { stringId = SI_LFGACTIVITY3, descriptor = SI_DUNGEON_FINDER_GENERAL_ACTIVITY_DESCRIPTOR },
    [LFG_ACTIVITY_TRIAL] = { stringId = SI_LFGACTIVITY4 },
    [LFG_ACTIVITY_BATTLE_GROUND_CHAMPION] = { stringId = SI_LFGACTIVITY5, descriptor = SI_BATTLEGROUND_FINDER_GENERAL_ACTIVITY_DESCRIPTOR },
    [LFG_ACTIVITY_HOME_SHOW] = { stringId = SI_LFGACTIVITY6 },
    [LFG_ACTIVITY_BATTLE_GROUND_NON_CHAMPION] = { stringId = SI_LFGACTIVITY7, descriptor = SI_BATTLEGROUND_FINDER_GENERAL_ACTIVITY_DESCRIPTOR },
    [LFG_ACTIVITY_BATTLE_GROUND_LOW_LEVEL] = { stringId = SI_LFGACTIVITY8, descriptor = SI_BATTLEGROUND_FINDER_GENERAL_ACTIVITY_DESCRIPTOR },
    [LFG_ACTIVITY_TRIBUTE_COMPETITIVE] = { stringId = SI_LFGACTIVITY9 },
    [LFG_ACTIVITY_TRIBUTE_CASUAL] = { stringId = SI_LFGACTIVITY10 },
    -- [LFG_ACTIVITY_EXPLORATION] = { stringId = SI_LFGACTIVITY11 },
    -- [LFG_ACTIVITY_ARENA] = { stringId = SI_LFGACTIVITY12 },
    -- [LFG_ACTIVITY_ENDLESS_DUNGEON] = { stringId = SI_LFGACTIVITY13 },
}

-- Helper function to get activity name based on type
--- @param activityType LFGActivity
--- @return string|nil
function I.GetActivityName(activityType)
    local activityInfo = ACTIVITY_TYPE_STRINGS[activityType]
    if not activityInfo then return nil end

    if activityInfo.descriptor then
        return zo_strformat("<<1>> <<2>>", GetString(activityInfo.stringId), GetString(activityInfo.descriptor))
    else
        return GetString(activityInfo.stringId)
    end
end

--- @param eventId integer
function ChatAnnouncements.ReadyCheckUpdate(eventId)
    local activityType, playerRole = GetLFGReadyCheckNotificationInfo()
    local tanksAccepted, tanksPending, healersAccepted, healersPending, dpsAccepted, dpsPending = GetLFGReadyCheckCounts()

    if S.g_showRCUpdates then
        -- Return early if invalid activity type
        if activityType == LFG_ACTIVITY_INVALID then return end

        local activityName = I.GetActivityName(activityType)
        if not activityName then return end

        local message, alertText
        if playerRole ~= 0 then
            local roleIconSmall = zo_strformat("<<1>> ", zo_iconFormat(ZO_GetRoleIcon(playerRole), 16, 16)) or ""
            local roleIconLarge = zo_strformat("<<1>> ", zo_iconFormat(ZO_GetRoleIcon(playerRole), "100%", "100%")) or ""
            local roleString = GetString("SI_LFGROLE", playerRole)

            message = zo_strformat(groupfinderReadyCheckActivityRoleFormat, activityName, roleIconSmall, roleString)
            alertText = zo_strformat(groupfinderReadyCheckActivityRoleFormat, activityName, roleIconLarge, roleString)
        else
            message = zo_strformat(groupfinderReadyCheckActivityFormat, activityName)
            alertText = message
        end

        if ChatAnnouncements.SV.Group.GroupLFGCA then
            ChatOutput:Print(message, true)
        end
        if ChatAnnouncements.SV.Group.GroupLFGAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alertText)
        end
    end

    S.g_showRCUpdates = false

    -- Handle ready check completion or cancellation
    local allCountsZero = tanksAccepted == 0 and tanksPending == 0 and
        healersAccepted == 0 and healersPending == 0 and
        dpsAccepted == 0 and dpsPending == 0

    if not S.g_showRCUpdates and allCountsZero and not S.g_rcSpamPrevention then
        S.g_rcSpamPrevention = true

        -- Reset spam prevention after 1 second
        zo_callLater(function ()
                         S.g_rcSpamPrevention = false
                     end, 1000)

        -- Reset activity status after 1 second
        S.g_showActivityStatus = false
        zo_callLater(function ()
                         S.g_showActivityStatus = true
                     end, 1000)

        -- Reset group leave queue after 1 second
        S.g_stopGroupLeaveQueue = true
        zo_callLater(function ()
                         S.g_stopGroupLeaveQueue = false
                     end, 1000)

        S.g_showRCUpdates = true
    end
end

--[[ Would love to be able to use this function but its too buggy for now. Spams every single time someone updates their role, as well as when people join/leave group. If the player joins a large party for the first time then
this broadcasts the role of every single player in the party. Too bad this doesn't only trigger when someone in group actually updates their role instead.
No localization support yet.
--- @param eventId integer
--- @param unitTag string
--- @param dps boolean
--- @param healer boolean
--- @param tank boolean
function ChatAnnouncements.GMRC(eventId, unitTag, dps, healer, tank)

local updatedRoleName = GetUnitName(unitTag)
local updatedRoleAccountName = GetUnitDisplayName(unitTag)

local characterNameLink = ZO_LinkHandler_CreateCharacterLink(updatedRoleName)
local displayNameLink = ZO_LinkHandler_CreateDisplayNameLink(updatedRoleAccountName)
local displayBothString = ( zo_strformat("<<1>><<2>>", updatedRoleName, updatedRoleAccountName) )
local displayBoth = ChatAnnouncements.CreateDisplayNameLink(displayBothString, updatedRoleAccountName)

local rolestring1 = ""
local rolestring2 = ""
local rolestring3 = ""
local message = ""

    -- Return here in case something happens
    if not (dps or healer or tank) then
        return
    end

    -- fill in strings for roles
    if dps then
        rolestring3 = "DPS"
    end
    if healer then
        rolestring2 = "Healer"
    end
    if tank then
        rolestring1 = "Tank"
    end

    -- Get appropriate 2nd string for role
    if dps and not (healer or tank) then
        message = (zo_strformat("<<1>>", rolestring3) )
    elseif healer and not (dps or tank) then
        message = (zo_strformat("<<1>>", rolestring2) )
    elseif tank and not (dps or healer) then
        message = (zo_strformat("<<1>>", rolestring1) )
    elseif dps and healer and not tank then
        message = (zo_strformat("<<1>>, <<2>>", rolestring2, rolestring3) )
    elseif dps and tank and not healer then
        message = (zo_strformat("<<1>>, <<2>>", rolestring1, rolestring3) )
    elseif healer and tank and not dps then
        message = (zo_strformat("<<1>>, <<2>>", rolestring1, rolestring2) )
    elseif dps and healer and tank then
        message = (zo_strformat("<<1>>, <<2>>, <<3>>", rolestring1, rolestring2, rolestring3) )
    end

    if updatedRoleName ~= LUIE.PlayerNameFormatted then
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 1 then
            ChatOutput:Print(zo_strformat(groupRoleUpdatedFormat, displayNameLink, message) )
        end
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 2 then
            ChatOutput:Print(zo_strformat(groupRoleUpdatedFormat, characterNameLink, message) )
        end
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 3 then
            ChatOutput:Print(zo_strformat(groupRoleUpdatedFormat, displayBoth, message) )
        end
    else
        ChatOutput:Print(zo_strformat(groupRoleUpdatedSelfFormat, message) )
    end
end
]]
--

--[[ Would love to be able to use this function but its too buggy for now. When a single player disconnects for the first time in the group, another player will see a message for the online/offline status of every other
player in the group. Possibly reimplement and limit it to 2 player groups?
No localization support yet.
--- @param eventId integer
--- @param unitTag string
--- @param isOnline boolean
function ChatAnnouncements.GMCS(eventId, unitTag, isOnline)

    local onlineRoleName = GetUnitName(unitTag)
    local onlineRoleDisplayName = GetUnitDisplayName(unitTag)

    local characterNameLink = ZO_LinkHandler_CreateCharacterLink(onlineRoleName)
    local displayNameLink = ZO_LinkHandler_CreateDisplayNameLink(onlineRoleDisplayName)
    local displayBothString = ( zo_strformat("<<1>><<2>>", onlineRoleName, onlineRoleDisplayName) )
    local displayBoth = ChatAnnouncements.CreateDisplayNameLink(displayBothString, onlineRoleDisplayName)


    if not isOnline and onlineRoleName ~=LUIE.PlayerNameFormatted then
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 1 then
            ChatOutput:Print(zo_strformat(groupDisconnectedFormat, displayNameLink) )
        end
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 2 then
            ChatOutput:Print(zo_strformat(groupDisconnectedFormat, characterNameLink) )
        end
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 3 then
            ChatOutput:Print(zo_strformat(groupDisconnectedFormat, displayBoth) )
        end
    elseif isOnline and onlineRoleName ~=LUIE.PlayerNameFormatted then
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 1 then
            ChatOutput:Print(zo_strformat(groupReconnectedFormat, displayNameLink) )
        end
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 2 then
            ChatOutput:Print(zo_strformat(groupReconnectedFormat, characterNameLink) )
        end
        if ChatAnnouncements.SV.ChatPlayerDisplayOptions == 3 then
            ChatOutput:Print(zo_strformat(groupReconnectedFormat, displayBoth) )
        end
    end
end
]]
--

function I.IsContainerLootCurrencyReason(changeReason)
    return changeReason == CURRENCY_CHANGE_REASON_LOOT
        or changeReason == CURRENCY_CHANGE_REASON_LOOT_CURRENCY_CONTAINER
end

--- @param changeReason CurrencyChangeReason
--- @return boolean
function I.IsLootLikeCurrencyReason(changeReason)
    return changeReason == CURRENCY_CHANGE_REASON_LOOT
        or changeReason == CURRENCY_CHANGE_REASON_LOOT_CURRENCY_CONTAINER
        or changeReason == CURRENCY_CHANGE_REASON_KILL
        or changeReason == CURRENCY_CHANGE_REASON_PVP_KILL_TRANSFER
        or changeReason == CURRENCY_CHANGE_REASON_REWARD
        or changeReason == CURRENCY_CHANGE_REASON_QUESTREWARD
end

function ChatAnnouncements.FlushDeferredContainerLootCurrency()
    if S.g_deferredContainerGoldThrottleAmount > 0 then
        S.g_currencyGoldThrottleValue = S.g_deferredContainerGoldThrottleAmount
        S.g_currencyGoldThrottleTotal = S.g_deferredContainerGoldThrottleTotal
        S.g_deferredContainerGoldThrottleAmount = 0
        S.g_deferredContainerGoldThrottleTotal = 0
        ChatAnnouncements.CurrencyGoldThrottlePrinter()
    end
    for i = 1, #S.g_deferredContainerCurrency do
        local d = S.g_deferredContainerCurrency[i]
        ChatAnnouncements.CurrencyPrinter(d.currency, d.formattedValue, d.changeColor, d.changeType, d.currencyTypeColor, d.currencyIcon, d.currencyName, d.currencyTotal, d.messageChange, d.messageTotal, d.type)
    end
    S.g_deferredContainerCurrency = {}
end

function I.BeginContainerLootOrderingWindow()
    S.g_containerRecentlyOpened = true
    local function ResetContainerRecentlyOpened()
        ChatAnnouncements.FlushDeferredContainerLootCurrency()
        S.g_containerRecentlyOpened = false
    end
    eventManager:RegisterForUpdate(moduleName .. "ResetContainer", 200, ResetContainerRecentlyOpened, true)
end

--- @param eventId integer
function ChatAnnouncements.OnLootUpdated(eventId)
    I.BeginContainerLootOrderingWindow()
end

--- @param eventId integer
--- @param currency CurrencyType
--- @param currencyLocation CurrencyLocation
--- @param newValue integer
--- @param oldValue integer
--- @param reason CurrencyChangeReason
--- @param reasonSupplementaryInfo integer
function ChatAnnouncements.OnCurrencyUpdate(eventId, currency, currencyLocation, newValue, oldValue, reason, reasonSupplementaryInfo)
    if currencyLocation ~= CURRENCY_LOCATION_CHARACTER and currencyLocation ~= CURRENCY_LOCATION_ACCOUNT then
        return
    end

    local UpOrDown = newValue - oldValue

    -- DEBUG
    -- d("currency: " .. currency)
    -- d("NV: " .. newValue)
    -- d("OV: " .. oldValue)
    -- d("reason: " .. reason)

    -- If the total gold change was 0 or (Reason 7 = Command) or (Reason 28 = Mount Feed) or (Reason 35 = Player Init) or (Reason 81 = Expiration) - End Now
    if UpOrDown == 0 or reason == CURRENCY_CHANGE_REASON_COMMAND or reason == CURRENCY_CHANGE_REASON_FEED_MOUNT or reason == CURRENCY_CHANGE_REASON_PLAYER_INIT or reason == CURRENCY_CHANGE_REASON_EXPIRATION then
        return
    end

    -- CURT_TRADE_BARS loot-like gains follow ZOS loot history via EVENT_CURRENCY_UPDATE (see LootHistory_Manager).
    -- If PTR shows gaps without CURRENCY_UPDATE, register EVENT_TRADE_BAR_UPDATE and forward to OnCurrencyUpdate.
    if currency == CURT_TRADE_BARS and UpOrDown > 0 and I.IsLootLikeCurrencyReason(reason) then
        if not ChatAnnouncements.SV.Inventory.Loot or not ChatAnnouncements.SV.Currency.CurrencyTradeBarsChange then
            return
        end
    end

    local formattedValue = ZO_CommaDelimitDecimalNumber(newValue)
    local changeColor       -- Gets the value from ColorizeColors.CurrencyUpColorize or ColorizeColors.CurrencyDownColorize to color strings
    local changeType        -- Amount of currency gained or lost
    local currencyTypeColor -- Determines color to use for colorization of currency based off currency type.
    local currencyIcon      -- Determines icon to use for currency based off currency type.
    local currencyName      -- Determines name to use for currency based off type.
    local currencyTotal     -- Determines if the total should be displayed based off type.
    local messageChange     -- Set to a string value based on the reason code.
    local messageTotal      -- Set to a string value based on the currency type.
    local type

    local function SavePurchaseToBuffer(changeTypeForBuffer, formattedValueForBuffer, currencyTypeColorForBuffer, currencyIconForBuffer, currencyNameForBuffer, currencyTotalForBuffer, messageTotalForBuffer)
        S.g_savedPurchase.changeType = changeTypeForBuffer
        S.g_savedPurchase.formattedValue = formattedValueForBuffer
        S.g_savedPurchase.currencyTypeColor = currencyTypeColorForBuffer
        S.g_savedPurchase.currencyIcon = currencyIconForBuffer
        S.g_savedPurchase.currencyName = currencyNameForBuffer
        S.g_savedPurchase.currencyTotal = currencyTotalForBuffer
        S.g_savedPurchase.messageTotal = messageTotalForBuffer
    end

    local function GetChangeColorAndType(amountDelta, oldvalue, newvalue)
        if amountDelta > 0 then
            local changeColorHex = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyUpColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
            return changeColorHex, ZO_CommaDelimitDecimalNumber(newvalue - oldvalue)
        elseif amountDelta < 0 then
            local changeColorHex = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyDownColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
            return changeColorHex, ZO_CommaDelimitDecimalNumber(oldvalue - newvalue)
        end
    end

    -- Descriptor table for currencies without throttle/filter (icon path uses |t16:16:...|t when CurrencyIcon is true)
    local SIMPLE_CURRENCY =
    {
        [CURT_WRIT_VOUCHERS]          = { "CurrencyWVChange", "CurrencyWVColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_WRIT_VOUCHERS), "CurrencyWVName", "CurrencyWVShowTotal", "CurrencyMessageTotalWV" },
        [CURT_STYLE_STONES]           = { "CurrencyOutfitTokenChange", "CurrencyOutfitTokenColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_STYLE_STONES), "CurrencyOutfitTokenName", "CurrencyOutfitTokenShowTotal", "CurrencyMessageTotalOutfitToken" },
        [CURT_TRANSMUTE_CRYSTALS]     = { "CurrencyTransmuteChange", "CurrencyTransmuteColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_TRANSMUTE_CRYSTALS), "CurrencyTransmuteName", "CurrencyTransmuteShowTotal", "CurrencyMessageTotalTransmute" },
        [CURT_UNDAUNTED_KEYS]         = { "CurrencyUndauntedChange", "CurrencyUndauntedColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_UNDAUNTED_KEYS), "CurrencyUndauntedName", "CurrencyUndauntedShowTotal", "CurrencyMessageTotalUndaunted" },
        [CURT_UNDAUNTED_CRESTS]       = { "CurrencyUndauntedCrestsChange", "CurrencyUndauntedCrestsColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_UNDAUNTED_CRESTS), "CurrencyUndauntedCrestsName", "CurrencyUndauntedCrestsShowTotal", "CurrencyMessageTotalUndauntedCrests" },
        [CURT_CROWNS]                 = { "CurrencyCrownsChange", "CurrencyCrownsColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_CROWNS), "CurrencyCrownsName", "CurrencyCrownsShowTotal", "CurrencyMessageTotalCrowns" },
        [CURT_CROWN_GEMS]             = { "CurrencyCrownGemsChange", "CurrencyCrownGemsColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_CROWN_GEMS), "CurrencyCrownGemsName", "CurrencyCrownGemsShowTotal", "CurrencyMessageTotalCrownGems" },
        [CURT_ARCHIVAL_FORTUNES]      = { "CurrencyEndlessChange", "CurrencyEndlessColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_ARCHIVAL_FORTUNES), "CurrencyEndlessName", "CurrencyEndlessShowTotal", "CurrencyMessageTotalEndless" },
        [CURT_SEALS]                  = { "CurrencySealsChange", "CurrencySealsColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_SEALS), "CurrencySealsName", "CurrencySealsShowTotal", "CurrencyMessageTotalSeals" },
        [CURT_TRADE_BARS]             = { "CurrencyTradeBarsChange", "CurrencyTradeBarsColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_TRADE_BARS), "CurrencyTradeBarsName", "CurrencyTradeBarsShowTotal", "CurrencyMessageTotalTradeBars" },
        [CURT_TOME_POINTS]            = { "CurrencyTomePointsChange", "CurrencyTomePointsColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_TOME_POINTS), "CurrencyTomePointsName", "CurrencyTomePointsShowTotal", "CurrencyMessageTotalTomePoints" },
        [CURT_TOME_POINT_CACHES]      = { "CurrencyTomePointCachesChange", "CurrencyTomePointCachesColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_TOME_POINT_CACHES), "CurrencyTomePointCachesName", "CurrencyTomePointCachesShowTotal", "CurrencyMessageTotalTomePointCaches" },
        [CURT_TOME_TOKENS]            = { "CurrencyTomeTokensChange", "CurrencyTomeTokensColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_TOME_TOKENS), "CurrencyTomeTokensName", "CurrencyTomeTokensShowTotal", "CurrencyMessageTotalTomeTokens" },
        [CURT_TOME_CHALLENGE_REROLLS] = { "CurrencyTomeChallengeRerollsChange", "CurrencyTomeChallengeRerollsColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_TOME_CHALLENGE_REROLLS), "CurrencyTomeChallengeRerollsName", "CurrencyTomeChallengeRerollsShowTotal", "CurrencyMessageTotalTomeChallengeRerolls" },
        [CURT_IMPERIAL_FRAGMENTS]     = { "CurrencyImperialFragmentsChange", "CurrencyImperialFragmentsColorize", ZO_Currency_GetPlatformCurrencyIcon(CURT_IMPERIAL_FRAGMENTS), "CurrencyImperialFragmentsName", "CurrencyImperialFragmentsShowTotal", "CurrencyMessageTotalImperialFragments" },
    }

    local function GetCurrencyDisplayInfo(currencyType, amountDelta, changeReason)
        local currencySettings = ChatAnnouncements.SV.Currency
        if currencyType == CURT_MONEY then
            if not currencySettings.CurrencyGoldChange then return nil end
            if currencySettings.CurrencyGoldThrottle and (changeReason == CURRENCY_CHANGE_REASON_LOOT or changeReason == CURRENCY_CHANGE_REASON_KILL) then
                if S.g_containerRecentlyOpened and amountDelta > 0 and I.IsContainerLootCurrencyReason(changeReason) then
                    S.g_deferredContainerGoldThrottleAmount = S.g_deferredContainerGoldThrottleAmount + amountDelta
                    S.g_deferredContainerGoldThrottleTotal = I.GetCarriedCurrencyAmount(1)
                    return "skip"
                end
                zo_callLater(ChatAnnouncements.CurrencyGoldThrottlePrinter, 50)
                S.g_currencyGoldThrottleValue = S.g_currencyGoldThrottleValue + amountDelta
                S.g_currencyGoldThrottleTotal = I.GetCarriedCurrencyAmount(1)
                return "skip"
            end
            if currencySettings.CurrencyGoldFilter > 0 and (changeReason == CURRENCY_CHANGE_REASON_LOOT or changeReason == CURRENCY_CHANGE_REASON_KILL) and amountDelta < currencySettings.CurrencyGoldFilter then
                return "skip"
            end
            return
            {
                currencyTypeColor = ColorizeColors.CurrencyGoldColorize:ToHex(),
                currencyIcon = currencySettings.CurrencyIcon and ("|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(CURT_MONEY) .. "|t") or "",
                currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat("CurrencyGoldName"), amountDelta),
                currencyTotal = currencySettings.CurrencyGoldShowTotal,
                messageTotal = ChatAnnouncements.GetCurrencyMessageFormat("CurrencyMessageTotalGold"),
            }
        elseif currencyType == CURT_ALLIANCE_POINTS then
            if not currencySettings.CurrencyAPShowChange then return nil end
            if currencySettings.CurrencyAPThrottle > 0 and (changeReason == CURRENCY_CHANGE_REASON_KILL or changeReason == CURRENCY_CHANGE_REASON_KEEP_REPAIR or changeReason == CURRENCY_CHANGE_REASON_PVP_RESURRECT) then
                eventManager:RegisterForUpdate(moduleName .. "BufferedAP", currencySettings.CurrencyAPThrottle, ChatAnnouncements.CurrencyAPThrottlePrinter, true)
                S.g_currencyAPThrottleValue = S.g_currencyAPThrottleValue + amountDelta
                S.g_currencyAPThrottleTotal = I.GetCarriedCurrencyAmount(2)
                return "skip"
            end
            if currencySettings.CurrencyAPFilter > 0 and (changeReason == CURRENCY_CHANGE_REASON_KILL or changeReason == CURRENCY_CHANGE_REASON_KEEP_REPAIR or changeReason == CURRENCY_CHANGE_REASON_PVP_RESURRECT) and amountDelta < currencySettings.CurrencyAPFilter then
                return "skip"
            end
            if currencySettings.CurrencyAPThrottle > 0 and (changeReason ~= CURRENCY_CHANGE_REASON_KILL and changeReason ~= CURRENCY_CHANGE_REASON_KEEP_REPAIR and changeReason ~= CURRENCY_CHANGE_REASON_PVP_RESURRECT) then
                ChatAnnouncements.CurrencyAPThrottlePrinter()
            end
            return
            {
                currencyTypeColor = ColorizeColors.CurrencyAPColorize:ToHex(),
                currencyIcon = currencySettings.CurrencyIcon and ("|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(CURT_ALLIANCE_POINTS) .. "|t") or "",
                currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat("CurrencyAPName"), amountDelta),
                currencyTotal = currencySettings.CurrencyAPShowTotal,
                messageTotal = ChatAnnouncements.GetCurrencyMessageFormat("CurrencyMessageTotalAP"),
            }
        elseif currencyType == CURT_TELVAR_STONES then
            if not currencySettings.CurrencyTVChange then return nil end
            if currencySettings.CurrencyTVThrottle > 0 and (changeReason == CURRENCY_CHANGE_REASON_LOOT or changeReason == CURRENCY_CHANGE_REASON_PVP_KILL_TRANSFER) and not S.g_containerRecentlyOpened then
                eventManager:RegisterForUpdate(moduleName .. "BufferedTV", currencySettings.CurrencyTVThrottle, ChatAnnouncements.CurrencyTVThrottlePrinter, true)
                S.g_currencyTVThrottleValue = S.g_currencyTVThrottleValue + amountDelta
                S.g_currencyTVThrottleTotal = I.GetCarriedCurrencyAmount(3)
                return "skip"
            end
            if currencySettings.CurrencyTVFilter > 0 and (changeReason == CURRENCY_CHANGE_REASON_LOOT or changeReason == CURRENCY_CHANGE_REASON_PVP_KILL_TRANSFER) and amountDelta < currencySettings.CurrencyTVFilter then
                return "skip"
            end
            if currencySettings.CurrencyTVThrottle > 0 and (changeReason ~= CURRENCY_CHANGE_REASON_LOOT and changeReason ~= CURRENCY_CHANGE_REASON_PVP_KILL_TRANSFER) then
                ChatAnnouncements.CurrencyTVThrottlePrinter()
            end
            return
            {
                currencyTypeColor = ColorizeColors.CurrencyTVColorize:ToHex(),
                currencyIcon = currencySettings.CurrencyIcon and ("|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(CURT_TELVAR_STONES) .. "|t") or "",
                currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat("CurrencyTVName"), amountDelta),
                currencyTotal = currencySettings.CurrencyTVShowTotal,
                messageTotal = ChatAnnouncements.GetCurrencyMessageFormat("CurrencyMessageTotalTV"),
            }
        else
            local currencyDescriptor = SIMPLE_CURRENCY[currencyType]
            if not currencyDescriptor then return nil end
            local enabledKey, colorizeKey, iconPath, nameKey, showTotalKey, messageTotalKey = currencyDescriptor[1], currencyDescriptor[2], currencyDescriptor[3], currencyDescriptor[4], currencyDescriptor[5], currencyDescriptor[6]
            if not currencySettings[enabledKey] then return nil end
            local iconString = "|t16:16:" .. iconPath .. "|t"
            return
            {
                currencyTypeColor = ColorizeColors[colorizeKey]:ToHex(),
                currencyIcon = currencySettings.CurrencyIcon and iconString or "",
                currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat(nameKey), amountDelta),
                currencyTotal = currencySettings[showTotalKey],
                messageTotal = ChatAnnouncements.GetCurrencyMessageFormat(messageTotalKey),
            }
        end
    end

    local displayInfo = GetCurrencyDisplayInfo(currency, UpOrDown, reason)
    if reason == CURRENCY_CHANGE_REASON_ITEM_CONVERTED_TO_GEMS then
        I.SetGemConversionPending()
        if displayInfo == nil or displayInfo == "skip" then
            if not S.g_gemExtractHookPrinted then
                ChatAnnouncements.ScheduleGemExtractFlush()
            end
            return
        end
    elseif displayInfo == nil or displayInfo == "skip" then
        return
    end
    currencyTypeColor = displayInfo.currencyTypeColor
    currencyIcon = displayInfo.currencyIcon
    currencyName = displayInfo.currencyName
    currencyTotal = displayInfo.currencyTotal
    messageTotal = displayInfo.messageTotal

    -- Did we gain or lose currency
    changeColor, changeType = GetChangeColorAndType(UpOrDown, oldValue, newValue)

    -- Reason -> message key (ContextMessages key) for simple cases; reason -> type for bag/bank
    local reasonToMessageKey =
    {
        [CURRENCY_CHANGE_REASON_QUESTREWARD] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_DECONSTRUCT] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_MEDAL] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_TRADINGHOUSE_REFUND] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_JUMP_FAILURE_REFUND] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_CONVERSATION] = "CurrencyMessagePay",
        [CURRENCY_CHANGE_REASON_TRAVEL_GRAVEYARD] = "CurrencyMessageWayshrine",
        [CURRENCY_CHANGE_REASON_VENDOR_REPAIR] = "CurrencyMessageRepair",
        [CURRENCY_CHANGE_REASON_STUCK] = "CurrencyMessageUnstuck",
        [CURRENCY_CHANGE_REASON_BOUNTY_PAID_FENCE] = "CurrencyMessageBounty",
        [CURRENCY_CHANGE_REASON_ANTIQUITY_REWARD] = "CurrencyMessageExcavate",
        [CURRENCY_CHANGE_REASON_BANK_DEPOSIT] = "CurrencyMessageDeposit",
        [CURRENCY_CHANGE_REASON_GUILD_BANK_DEPOSIT] = "CurrencyMessageDepositGuild",
        [CURRENCY_CHANGE_REASON_BANK_WITHDRAWAL] = "CurrencyMessageWithdraw",
        [CURRENCY_CHANGE_REASON_GUILD_BANK_WITHDRAWAL] = "CurrencyMessageWithdrawGuild",
        [CURRENCY_CHANGE_REASON_PICKPOCKET] = "CurrencyMessagePickpocket",
        [CURRENCY_CHANGE_REASON_LOOT] = "CurrencyMessageLoot",
        [CURRENCY_CHANGE_REASON_PVP_KILL_TRANSFER] = "CurrencyMessageLoot",
        [CURRENCY_CHANGE_REASON_LOOT_CURRENCY_CONTAINER] = "CurrencyMessageLoot",
        [CURRENCY_CHANGE_REASON_LOOT_STOLEN] = "CurrencyMessageSteal",
        [CURRENCY_CHANGE_REASON_DEATH] = "CurrencyMessageLost",
        [CURRENCY_CHANGE_REASON_EDIT_GUILD_HERALDRY] = "CurrencyMessageSpend",
        [CURRENCY_CHANGE_REASON_GUILD_TABARD] = "CurrencyMessageSpend",
        [CURRENCY_CHANGE_REASON_KEEP_REPAIR] = "CurrencyMessageEarn",
        [CURRENCY_CHANGE_REASON_PVP_RESURRECT] = "CurrencyMessageEarn",
        [CURRENCY_CHANGE_REASON_OFFENSIVE_KEEP_REWARD] = "CurrencyMessageEarn",
        [CURRENCY_CHANGE_REASON_DEFENSIVE_KEEP_REWARD] = "CurrencyMessageEarn",
        [CURRENCY_CHANGE_REASON_CRAFT] = "CurrencyMessageUse",
        [CURRENCY_CHANGE_REASON_RECONSTRUCTION] = "CurrencyMessageUse",
        [CURRENCY_CHANGE_REASON_CROWN_CRATE_DUPLICATE] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_CROWNS_PURCHASED] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_PURCHASED_WITH_SEALS] = "CurrencyMessageSpend",
        [CURRENCY_CHANGE_REASON_PURCHASED_WITH_TRADE_BARS] = "CurrencyMessageSpend",
        [CURRENCY_CHANGE_REASON_EVENT_TICKET_TO_TRADE_BARS_CONVERSION] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_CACHE_REDEEMED_FOR_TOME_POINTS] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_PURCHASED_TAMRIEL_TOMES_PREMIUM_PLUS] = "CurrencyMessageSpend",
        [CURRENCY_CHANGE_REASON_PURCHASED_TAMRIEL_TOMES_REWARD] = "CurrencyMessageSpend",
        [CURRENCY_CHANGE_REASON_TOME_CHALLENGE_REROLL] = "CurrencyMessageSpend",
        [CURRENCY_CHANGE_REASON_WEEKLY_REROLL_GRANT] = "CurrencyMessageReceive",
        [CURRENCY_CHANGE_REASON_ENDLESS_DUNGEON_VISION_REROLL] = "CurrencyMessageSpend",
        [CURRENCY_CHANGE_REASON_TAMRIEL_TOMES_END_OF_SEASON_ROLLOVER_CAP] = "CurrencyMessageReceive",
    }
    local reasonToCurrencyType =
    {
        [CURRENCY_CHANGE_REASON_BAGSPACE] = "LUIE_CURRENCY_BAG",
        [CURRENCY_CHANGE_REASON_BANKSPACE] = "LUIE_CURRENCY_BANK",
        [CURRENCY_CHANGE_REASON_GUILD_BANK_DEPOSIT] = "LUIE_CURRENCY_GUILD_BANK",
        [CURRENCY_CHANGE_REASON_GUILD_BANK_WITHDRAWAL] = "LUIE_CURRENCY_GUILD_BANK",
    }
    local debugReasonIds =
    {
        [CURRENCY_CHANGE_REASON_ACTION] = true,
        [CURRENCY_CHANGE_REASON_KEEP_UPGRADE] = true,
        [CURRENCY_CHANGE_REASON_DEPRECATED_0] = true,
        [CURRENCY_CHANGE_REASON_DEPRECATED_2] = true,
        [CURRENCY_CHANGE_REASON_SOUL_HEAL] = true,
        [CURRENCY_CHANGE_REASON_CASH_ON_DELIVERY] = true,
        [CURRENCY_CHANGE_REASON_ABILITY_UPGRADE_PURCHASE] = true,
        [CURRENCY_CHANGE_REASON_DEPRECATED_1] = true,
        [CURRENCY_CHANGE_REASON_STABLESPACE] = true,
        [CURRENCY_CHANGE_REASON_ACHIEVEMENT] = true,
        [CURRENCY_CHANGE_REASON_TRAIT_REVEAL] = true,
        [CURRENCY_CHANGE_REASON_REFORGE] = true,
        [CURRENCY_CHANGE_REASON_RECIPE] = true,
        [CURRENCY_CHANGE_REASON_CONSUME_FOOD_DRINK] = true,
        [CURRENCY_CHANGE_REASON_CONSUME_POTION] = true,
        [CURRENCY_CHANGE_REASON_HARVEST_REAGENT] = true,
        [CURRENCY_CHANGE_REASON_RESEARCH_TRAIT] = true,
        [CURRENCY_CHANGE_REASON_GUILD_FORWARD_CAMP] = true,
        [CURRENCY_CHANGE_REASON_BANK_FEE] = true,
        [CURRENCY_CHANGE_REASON_CHARACTER_UPGRADE] = true,
        [CURRENCY_CHANGE_REASON_TRIBUTE] = true,
    }

    local function GetMessageChangeAndType(changeReason, currencyType, amountDelta)
        if changeReason == CURRENCY_CHANGE_REASON_VENDOR and amountDelta > 0 then
            if ChatAnnouncements.SV.Inventory.LootVendorCurrency then
                return ChatAnnouncements.GetContextMessage("CurrencyMessageReceive"), nil, "saved_purchase_return"
            end
            return ChatAnnouncements.GetContextMessage("CurrencyMessageReceive"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_ITEM_CONVERTED_TO_GEMS then
            return nil, nil, "saved_gem_extract_return"
        elseif changeReason == CURRENCY_CHANGE_REASON_VENDOR and amountDelta < 0 then
            if ChatAnnouncements.SV.Inventory.LootVendorCurrency then
                return ChatAnnouncements.GetContextMessage("CurrencyMessageSpend"), nil, "saved_purchase_return"
            end
            return ChatAnnouncements.GetContextMessage("CurrencyMessageSpend"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_MAIL and amountDelta > 0 then
            local mailSender = S.g_mailPendingCurrencySender
            local pendingMailId = S.g_mailPendingCurrencyMailId
            S.g_mailPendingCurrencySender = ""
            S.g_mailPendingCurrencyMailId = nil
            if mailSender == "" then
                mailSender = ChatAnnouncements.GetNextMailSender()
            end
            if S.g_mailBatchTakeAll then
                S.g_mailIncomingCurrencySender = mailSender
            elseif mailSender ~= "" then
                S.g_mailTarget = mailSender
            end
            local currencySender = S.g_mailBatchTakeAll and mailSender or S.g_mailTarget
            if currencyType == CURT_MONEY then
                local senderKey = currencySender ~= "" and currencySender or ""
                local nowMs = GetGameTimeMilliseconds()
                local mailIdForDedupe = pendingMailId
                if  mailIdForDedupe == nil
                and S.g_lastMailCurrencyAnnounce.amount == amountDelta
                and S.g_lastMailCurrencyAnnounce.senderKey == senderKey then
                    mailIdForDedupe = S.g_lastMailCurrencyAnnounce.mailId
                end
                if  not S.g_mailBatchTakeAll
                and S.g_lastMailCurrencyAnnounce.amount == amountDelta
                and S.g_lastMailCurrencyAnnounce.senderKey == senderKey
                and I.MailCurrencyDedupeIdsMatch(mailIdForDedupe, S.g_lastMailCurrencyAnnounce.mailId)
                and (nowMs - S.g_lastMailCurrencyAnnounce.timeMs) < MAIL_CURRENCY_ANNOUNCE_DEDUPE_MS then
                    return nil, nil, "return"
                end
                S.g_lastMailCurrencyAnnounce.amount = amountDelta
                S.g_lastMailCurrencyAnnounce.senderKey = senderKey
                S.g_lastMailCurrencyAnnounce.mailId = pendingMailId
                S.g_lastMailCurrencyAnnounce.timeMs = nowMs
            end
            local mailMessageChange = currencySender ~= "" and ChatAnnouncements.GetContextMessage("CurrencyMessageMailIn") or ChatAnnouncements.GetContextMessage("CurrencyMessageMailInNoName")
            local mailCurrencyType = (currencySender ~= "") and "LUIE_CURRENCY_MAIL" or nil
            return mailMessageChange, mailCurrencyType, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_MAIL and amountDelta < 0 then
            if not S.g_mailCODPresent then return nil, nil, "return" end
            local mailSender = S.g_mailPendingCurrencySender
            S.g_mailPendingCurrencySender = ""
            S.g_mailPendingCurrencyMailId = nil
            if mailSender == "" then
                mailSender = ChatAnnouncements.GetNextMailSender()
            end
            if S.g_mailBatchTakeAll then
                S.g_mailIncomingCurrencySender = mailSender
            elseif mailSender ~= "" then
                S.g_mailTarget = mailSender
            end
            local currencySender = S.g_mailBatchTakeAll and mailSender or S.g_mailTarget
            return ChatAnnouncements.GetContextMessage("CurrencyMessageMailCOD"), (currencySender ~= "" and "LUIE_CURRENCY_MAIL" or nil), "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_BUYBACK then
            if ChatAnnouncements.SV.Inventory.LootVendorCurrency then
                return ChatAnnouncements.GetContextMessage("CurrencyMessageSpend"), nil, "saved_purchase_return"
            end
            return ChatAnnouncements.GetContextMessage("CurrencyMessageSpend"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_TRADE and amountDelta > 0 then
            return (S.g_tradeTarget ~= "" and ChatAnnouncements.GetContextMessage("CurrencyMessageTradeIn") or ChatAnnouncements.GetContextMessage("CurrencyMessageTradeInNoName")), (S.g_tradeTarget ~= "" and "LUIE_CURRENCY_TRADE" or nil), "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_TRADE and amountDelta < 0 then
            return (S.g_tradeTarget ~= "" and ChatAnnouncements.GetContextMessage("CurrencyMessageTradeOut") or ChatAnnouncements.GetContextMessage("CurrencyMessageTradeOutNoName")), (S.g_tradeTarget ~= "" and "LUIE_CURRENCY_TRADE" or nil), "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_SELL_STOLEN then
            if ChatAnnouncements.SV.Inventory.LootVendorCurrency then
                return ChatAnnouncements.GetContextMessage("CurrencyMessageReceive"), nil, "saved_purchase_return"
            end
            return ChatAnnouncements.GetContextMessage("CurrencyMessageReceive"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_BAGSPACE then
            return ChatAnnouncements.GetContextMessage("CurrencyMessageStorage"), "LUIE_CURRENCY_BAG", "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_BANKSPACE then
            return ChatAnnouncements.GetContextMessage("CurrencyMessageStorage"), "LUIE_CURRENCY_BANK", "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_BATTLEGROUND then
            return (amountDelta < 0 and ChatAnnouncements.GetContextMessage("CurrencyMessageCampaign") or ChatAnnouncements.GetContextMessage("CurrencyMessageReceive")), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_TRADINGHOUSE_LISTING then
            if ChatAnnouncements.SV.Currency.CurrencyGoldHideListingAH then
                return nil, nil, "return"
            end
            return nil, nil, "saved_purchase_return"
        elseif changeReason == CURRENCY_CHANGE_REASON_RESPEC_SKILLS then
            ChatAnnouncements.PointRespecDisplay(ChatAnnouncements.RespecDisplay.Skills)
            return ChatAnnouncements.GetContextMessage("CurrencyMessageSkills"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_RESPEC_ATTRIBUTES then
            ChatAnnouncements.PointRespecDisplay(ChatAnnouncements.RespecDisplay.Attributes)
            return ChatAnnouncements.GetContextMessage("CurrencyMessageAttributes"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_RESPEC_MORPHS then
            ChatAnnouncements.PointRespecDisplay(ChatAnnouncements.RespecDisplay.Morphs)
            return ChatAnnouncements.GetContextMessage("CurrencyMessageMorphs"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_RESPEC_SUBCLASS then
            ChatAnnouncements.PointRespecDisplay(ChatAnnouncements.RespecDisplay.SkillLine)
            return ChatAnnouncements.GetContextMessage("CurrencyMessageSkillLine"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_RESPEC_CHAMPION then
            ChatAnnouncements.PointRespecDisplay(ChatAnnouncements.RespecDisplay.Champion)
            return ChatAnnouncements.GetContextMessage("CurrencyMessageChampion"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_VENDOR_LAUNDER then
            if ChatAnnouncements.SV.Inventory.LootVendorCurrency then
                return ChatAnnouncements.GetContextMessage("CurrencyMessageSpend"), nil, "saved_purchase_return"
            end
            return ChatAnnouncements.GetContextMessage("CurrencyMessageSpend"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_REWARD then
            return (currencyType == CURT_SEALS and ChatAnnouncements.GetContextMessage("CurrencyMessageEarn") or ChatAnnouncements.GetContextMessage("CurrencyMessageReceive")), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_TRADINGHOUSE_PURCHASE then
            if ChatAnnouncements.SV.Currency.CurrencyGoldHideAH then
                return nil, nil, "return"
            end
            return ChatAnnouncements.GetContextMessage("CurrencyMessageSpend"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_BOUNTY_PAID_GUARD or changeReason == CURRENCY_CHANGE_REASON_BOUNTY_CONFISCATED then
            zo_callLater(ChatAnnouncements.JusticeDisplayConfiscate, 100)
            return ChatAnnouncements.GetContextMessage("CurrencyMessageConfiscate"), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_KILL then
            return (currencyType == CURT_ALLIANCE_POINTS and ChatAnnouncements.GetContextMessage("CurrencyMessageEarn") or ChatAnnouncements.GetContextMessage("CurrencyMessageLoot")), nil, "continue"
        elseif changeReason == CURRENCY_CHANGE_REASON_PURCHASED_WITH_GEMS or changeReason == CURRENCY_CHANGE_REASON_PURCHASED_WITH_CROWNS then
            return (currencyType == CURT_STYLE_STONES or currencyType == CURT_SEALS or currencyType == CURT_TRADE_BARS) and ChatAnnouncements.GetContextMessage("CurrencyMessageReceive") or ChatAnnouncements.GetContextMessage("CurrencyMessageSpend"), nil, "continue"
        elseif debugReasonIds[changeReason] then
            return zo_strformat(debugMsgCurrencyFormat, changeReason), nil, "continue"
        end
        local contextMessageKey = reasonToMessageKey[changeReason]
        if contextMessageKey then
            return ChatAnnouncements.GetContextMessage(contextMessageKey), reasonToCurrencyType[changeReason], "continue"
        end
        return ChatAnnouncements.GetContextMessage("CurrencyMessageLoot"), nil, "continue"
    end

    local messageChangeResult, typeResult, action = GetMessageChangeAndType(reason, currency, UpOrDown)
    if action == "return" then return end
    if action == "saved_purchase_return" then
        SavePurchaseToBuffer(changeType, formattedValue, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageTotal)
        return
    end
    if action == "saved_gem_extract_return" then
        ChatAnnouncements.SaveGemExtractCurrency(currency, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageTotal, UpOrDown)
        return
    end
    messageChange = messageChangeResult
    type = typeResult

    -- Gold from opening a container often fires before the container item is removed; defer until "You empty …" prints.
    if S.g_containerRecentlyOpened and UpOrDown > 0 and currency == CURT_MONEY and I.IsContainerLootCurrencyReason(reason) then
        S.g_deferredContainerCurrency[#S.g_deferredContainerCurrency + 1] =
        {
            currency = currency,
            formattedValue = formattedValue,
            changeColor = changeColor,
            changeType = changeType,
            currencyTypeColor = currencyTypeColor,
            currencyIcon = currencyIcon,
            currencyName = currencyName,
            currencyTotal = currencyTotal,
            messageChange = messageChange,
            messageTotal = messageTotal,
            type = type,
        }
        return
    end

    -- CURRENCY_CHANGE_REASON_LOOT_CURRENCY_CONTAINER (76): opening currency containers (e.g. Transmutation Geode, other geodes that grant crystals/currency). Mapped to CurrencyMessageLoot above.
    -- if reason == CURRENCY_CHANGE_REASON_LOOT_CURRENCY_CONTAINER then
    --     if LUIE.IsDevDebugEnabled() then
    --         LogRespecDevDebug("Currency Change Reason 76 - CURRENCY_CHANGE_REASON_LOOT_CURRENCY_CONTAINER")
    --     end
    -- end

    -- Send relevant values over to the currency printer
    ChatAnnouncements.CurrencyPrinter(currency, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageChange, messageTotal, type)
end

-- Printer function receives values from currency update or from other functions that display currency updates.
-- Type here refers to an LUIE_CURRENCY_TYPE
--- @param baseCurrencyType CurrencyType
--- @param formattedValue string
--- @param changeColor string
--- @param changeType string
--- @param currencyTypeColor string
--- @param currencyIcon string
--- @param currencyName string
--- @param currencyTotal integer|nil
--- @param messageChange string
--- @param messageTotal string
--- @param type string
--- @param carriedItem string|nil
--- @param carriedItemTotal integer|nil
function ChatAnnouncements.CurrencyPrinter(baseCurrencyType, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageChange, messageTotal, type, carriedItem, carriedItemTotal)
    local messageP1 -- First part of message - Change
    local messageP2 -- Second part of the message (if enabled) - Total
    local item
    local name

    local function BuildCurrencyAmountSegment(icon, numericPart, namePart)
        if icon ~= "" then
            return icon .. " " .. numericPart .. namePart
        end
        return numericPart .. namePart
    end

    messageP1 = ("|r|c" .. currencyTypeColor .. BuildCurrencyAmountSegment(currencyIcon, changeType, currencyName) .. "|r|c" .. changeColor)

    if (currencyTotal and type ~= "LUIE_CURRENCY_HERALDRY") or (type == "LUIE_CURRENCY_VENDOR" and ChatAnnouncements.SV.Inventory.LootVendorTotalCurrency) then
        messageP2 = ("|r|c" .. currencyTypeColor .. BuildCurrencyAmountSegment(currencyIcon, formattedValue, "") .. "|r|c" .. changeColor)
    else
        messageP2 = "|r"
    end

    local formattedMessageP1
    if type == "LUIE_CURRENCY_BAG" or type == "LUIE_CURRENCY_BANK" then
        local function ResolveStorageType()
            local bagType
            local icon
            if type == "LUIE_CURRENCY_BAG" then
                bagType = string_format(B.linkBracket1[ChatAnnouncements.SV.BracketOptionItem] .. storageBagtype1Text .. B.linkBracket2[ChatAnnouncements.SV.BracketOptionItem])
                icon = ChatAnnouncements.SV.Inventory.LootIcons and "|t16:16:/esoui/art/icons/store_upgrade_bag.dds|t " or ""
            end
            if type == "LUIE_CURRENCY_BANK" then
                bagType = string_format(B.linkBracket1[ChatAnnouncements.SV.BracketOptionItem] .. storageBagtype2Text .. B.linkBracket2[ChatAnnouncements.SV.BracketOptionItem])
                icon = ChatAnnouncements.SV.Inventory.LootIcons and "|t16:16:/esoui/art/icons/store_upgrade_bank.dds|t " or ""
            end
            return string_format("|r" .. icon .. "|cFFFFFF" .. bagType .. "|r|c" .. changeColor)
        end
        formattedMessageP1 = (string_format(messageChange, ResolveStorageType(), messageP1))
        -- TODO:
    elseif type == "LUIE_CURRENCY_HERALDRY" then
        local icon = ChatAnnouncements.SV.Inventory.LootIcons and "|t16:16:" .. LUIE_MEDIA_UNITFRAMES_CA_HERALDRY_DDS .. "|t " or ""
        local heraldryMessage = string_format("|r" .. icon .. "|cFFFFFF" .. B.linkBracket1[ChatAnnouncements.SV.BracketOptionItem] .. currencyNameHeraldryText .. B.linkBracket2[ChatAnnouncements.SV.BracketOptionItem] .. "|r|c" .. changeColor)
        formattedMessageP1 = (string_format(messageChange, messageP1, heraldryMessage))
    elseif type == "LUIE_CURRENCY_RIDING_SPEED" or type == "LUIE_CURRENCY_RIDING_CAPACITY" or type == "LUIE_CURRENCY_RIDING_STAMINA" then
        local function ResolveRidingStats()
            -- if somevar then icon = else no
            local skillType
            local icon
            if type == "LUIE_CURRENCY_RIDING_SPEED" then
                skillType = string_format(B.linkBracket1[ChatAnnouncements.SV.BracketOptionItem] .. storageRidingtype1Text .. B.linkBracket2[ChatAnnouncements.SV.BracketOptionItem])
                icon = ChatAnnouncements.SV.Inventory.LootIcons and "|t16:16:/esoui/art/mounts/ridingskill_speed.dds|t " or ""
            elseif type == "LUIE_CURRENCY_RIDING_CAPACITY" then
                skillType = string_format(B.linkBracket1[ChatAnnouncements.SV.BracketOptionItem] .. storageRidingtype2Text .. B.linkBracket2[ChatAnnouncements.SV.BracketOptionItem])
                icon = ChatAnnouncements.SV.Inventory.LootIcons and "|t16:16:/esoui/art/mounts/ridingskill_capacity.dds|t " or ""
            elseif type == "LUIE_CURRENCY_RIDING_STAMINA" then
                skillType = string_format(B.linkBracket1[ChatAnnouncements.SV.BracketOptionItem] .. storageRidingtype3Text .. B.linkBracket2[ChatAnnouncements.SV.BracketOptionItem])
                icon = ChatAnnouncements.SV.Inventory.LootIcons and "|t16:16:/esoui/art/mounts/ridingskill_stamina.dds|t " or ""
            end
            return string_format("|r" .. icon .. "|cFFFFFF" .. skillType .. "|r|c" .. changeColor)
        end
        formattedMessageP1 = (string_format(messageChange, ResolveRidingStats(), messageP1))
    elseif type == "LUIE_CURRENCY_VENDOR" then
        item = string_format("|r" .. carriedItem .. "|c" .. changeColor)
        formattedMessageP1 = (string_format(messageChange, item, messageP1))
    elseif type == "LUIE_CURRENCY_GEM_EXTRACT" then
        item = string_format("|r" .. carriedItem .. "|c" .. changeColor)
        formattedMessageP1 = (string_format(messageChange, messageP1, item))
    elseif type == "LUIE_CURRENCY_TRADE" then
        name = string_format("|r" .. S.g_tradeTarget .. "|c" .. changeColor)
        formattedMessageP1 = (string_format(messageChange, messageP1, name))
    elseif type == "LUIE_CURRENCY_MAIL" then
        local mailCurrencyName = S.g_mailIncomingCurrencySender ~= "" and S.g_mailIncomingCurrencySender or S.g_mailTarget
        S.g_mailIncomingCurrencySender = ""
        name = string_format("|r" .. mailCurrencyName .. "|c" .. changeColor)
        formattedMessageP1 = (string_format(messageChange, messageP1, name))
    elseif type == "LUIE_CURRENCY_GUILD_BANK" then
        local guildLabel = ChatAnnouncements.FormatGuildLabelForChat(ChatAnnouncements.GetActiveGuildBankId()) or ""
        if guildLabel ~= "" then
            guildLabel = guildLabel .. "|c" .. changeColor
        end
        formattedMessageP1 = ChatAnnouncements.FormatGuildBankContextMessage(messageChange, messageP1, guildLabel)
    else
        formattedMessageP1 = (string_format(messageChange, messageP1))
    end
    local formattedMessageP2 = (currencyTotal or (type == "LUIE_CURRENCY_VENDOR" and ChatAnnouncements.SV.Inventory.LootVendorTotalCurrency)) and (string_format(messageTotal, messageP2)) or messageP2
    local finalMessage
    if currencyTotal and type ~= "LUIE_CURRENCY_HERALDRY" and type ~= "LUIE_CURRENCY_VENDOR" and type ~= "LUIE_CURRENCY_POSTAGE" or (type == "LUIE_CURRENCY_VENDOR" and ChatAnnouncements.SV.Inventory.LootVendorTotalCurrency) then
        if type == "LUIE_CURRENCY_VENDOR" then
            finalMessage = string_format("|c%s%s|r%s |c%s%s|r", changeColor, formattedMessageP1, carriedItemTotal, changeColor, formattedMessageP2)
        else
            finalMessage = string_format("|c%s%s|r |c%s%s|r", changeColor, formattedMessageP1, changeColor, formattedMessageP2)
        end
    else
        if type == "LUIE_CURRENCY_VENDOR" then
            finalMessage = string_format("|c%s%s|r%s", changeColor, formattedMessageP1, carriedItemTotal)
        else
            finalMessage = string_format("|c%s%s|r", changeColor, formattedMessageP1)
        end
    end

    -- If this value is being sent from the Throttle Printer, do not throttle the printout of the value
    if type == "LUIE_CURRENCY_THROTTLE" then
        ChatOutput:Print(finalMessage)
        -- Otherwise sent to our Print Queued Messages function to be processed on a 50 ms delay.
    else
        local resolveType = (type == "LUIE_CURRENCY_POSTAGE" and "CURRENCY POSTAGE") or (baseCurrencyType == CURT_CROWNS and "EXPERIENCE") or "CURRENCY"
        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = finalMessage, type = resolveType }
        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
        eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
    end
end

function ChatAnnouncements.CurrencyGoldThrottlePrinter()
    if S.g_currencyGoldThrottleValue > 0 and S.g_currencyGoldThrottleValue > ChatAnnouncements.SV.Currency.CurrencyGoldFilter then
        local formattedValue = ZO_CommaDelimitDecimalNumber(I.GetCarriedCurrencyAmount(1))
        local changeColor = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyUpColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
        local changeType = ZO_CommaDelimitDecimalNumber(S.g_currencyGoldThrottleValue)
        local currencyTypeColor = ColorizeColors.CurrencyGoldColorize:ToHex()
        local currencyIcon = ChatAnnouncements.SV.Currency.CurrencyIcon and ("|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(CURT_MONEY) .. "|t") or ""
        local currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat("CurrencyGoldName"), S.g_currencyGoldThrottleValue)
        local currencyTotal = ChatAnnouncements.SV.Currency.CurrencyGoldShowTotal
        local messageTotal = ChatAnnouncements.GetCurrencyMessageFormat("CurrencyMessageTotalGold")
        local messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessageLoot")
        local type = "LUIE_CURRENCY_THROTTLE"
        ChatAnnouncements.CurrencyPrinter(nil, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageChange, messageTotal, type)
    end
    S.g_currencyGoldThrottleValue = 0
    S.g_currencyGoldThrottleTotal = 0
end

function ChatAnnouncements.CurrencyAPThrottlePrinter()
    if S.g_currencyAPThrottleValue > 0 and S.g_currencyAPThrottleValue > ChatAnnouncements.SV.Currency.CurrencyAPFilter then
        local formattedValue = ZO_CommaDelimitDecimalNumber(S.g_currencyAPThrottleTotal)
        local changeColor = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyUpColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
        local changeType = ZO_CommaDelimitDecimalNumber(S.g_currencyAPThrottleValue)
        local currencyTypeColor = ColorizeColors.CurrencyAPColorize:ToHex()
        local currencyIcon = ChatAnnouncements.SV.Currency.CurrencyIcon and ("|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(CURT_ALLIANCE_POINTS) .. "|t") or ""
        local currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat("CurrencyAPName"), S.g_currencyAPThrottleValue)
        local currencyTotal = ChatAnnouncements.SV.Currency.CurrencyAPShowTotal
        local messageTotal = ChatAnnouncements.GetCurrencyMessageFormat("CurrencyMessageTotalAP")
        local messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessageEarn")
        local type = "LUIE_CURRENCY_THROTTLE"
        ChatAnnouncements.CurrencyPrinter(nil, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageChange, messageTotal, type)
    end
    S.g_currencyAPThrottleValue = 0
    S.g_currencyAPThrottleTotal = 0
end

function ChatAnnouncements.CurrencyTVThrottlePrinter()
    if S.g_currencyTVThrottleValue > 0 and S.g_currencyTVThrottleValue > ChatAnnouncements.SV.Currency.CurrencyTVFilter then
        local formattedValue = ZO_CommaDelimitDecimalNumber(S.g_currencyTVThrottleTotal)
        local changeColor = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyUpColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
        local changeType = ZO_CommaDelimitDecimalNumber(S.g_currencyTVThrottleValue)
        local currencyTypeColor = ColorizeColors.CurrencyTVColorize:ToHex()
        local currencyIcon = ChatAnnouncements.SV.Currency.CurrencyIcon and ("|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(CURT_TELVAR_STONES) .. "|t") or ""
        local currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat("CurrencyTVName"), S.g_currencyTVThrottleValue)
        local currencyTotal = ChatAnnouncements.SV.Currency.CurrencyTVShowTotal
        local messageTotal = ChatAnnouncements.GetCurrencyMessageFormat("CurrencyMessageTotalTV")
        local messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessageLoot")
        local type = "LUIE_CURRENCY_THROTTLE"
        ChatAnnouncements.CurrencyPrinter(nil, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageChange, messageTotal, type)
    end
    S.g_currencyTVThrottleValue = 0
    S.g_currencyTVThrottleTotal = 0
end

--- @param eventId integer
--- @param inactivityLengthMs integer
function ChatAnnouncements.MiscAlertLockBroke(eventId, inactivityLengthMs)
    S.g_lockpickBroken = true
    zo_callLater(function ()
                     S.g_lockpickBroken = false
                 end, 200)
end

--- @param eventId integer
function ChatAnnouncements.MiscAlertLockSuccess(eventId)
    if ChatAnnouncements.SV.Notify.NotificationLockpickCA then
        local message = lockpickSuccessText
        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "NOTIFICATION" }
        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
        eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
    end
    if ChatAnnouncements.SV.Notify.NotificationLockpickAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, lockpickSuccessText)
    end
    S.g_lockpickBroken = true
    zo_callLater(function ()
                     S.g_lockpickBroken = false
                 end, 200)
end

--- @param eventId integer
--- @param previousCapacity integer
--- @param currentCapacity integer
--- @param previousUpgrade integer
--- @param currentUpgrade integer
function ChatAnnouncements.StorageBag(eventId, previousCapacity, currentCapacity, previousUpgrade, currentUpgrade)
    if previousCapacity > 0 and previousCapacity ~= currentCapacity and previousUpgrade ~= currentUpgrade then
        if ChatAnnouncements.SV.Notify.StorageBagCA then
            local formattedString = ColorizeColors.StorageBagColorize:Colorize(zo_strformat(inventoryBagUpgradeAnouncementDescriptionFormat, previousCapacity, currentCapacity))
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = formattedString, type = "MESSAGE" }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end

        if ChatAnnouncements.SV.Notify.StorageBagAlert then
            local text = ZO_CachedStrFormat(LUIE_STRING_CA_STORAGE_BAG_UPGRADE)
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, text)
        end
    end
end

--- @param eventId integer
--- @param previousCapacity integer
--- @param currentCapacity integer
--- @param previousUpgrade integer
--- @param currentUpgrade integer
function ChatAnnouncements.StorageBank(eventId, previousCapacity, currentCapacity, previousUpgrade, currentUpgrade)
    if previousCapacity > 0 and previousCapacity ~= currentCapacity and previousUpgrade ~= currentUpgrade then
        if ChatAnnouncements.SV.Notify.StorageBagCA then
            local formattedString = ColorizeColors.StorageBagColorize:Colorize(zo_strformat(inventoryBankUpgradeAnouncementDescriptionFormat, previousCapacity, currentCapacity))
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = formattedString, type = "MESSAGE" }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end

        if ChatAnnouncements.SV.Notify.StorageBagAlert then
            local text = ZO_CachedStrFormat(LUIE_STRING_CA_STORAGE_BANK_UPGRADE)
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, text)
        end
    end
end

--- @param eventId integer
--- @param itemName string
--- @param quantity integer
--- @param money integer
--- @param itemSound integer
function ChatAnnouncements.OnBuybackItem(eventId, itemName, quantity, money, itemSound)
    local changeColor = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyDownColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
    if ChatAnnouncements.SV.Inventory.LootVendorCurrency and ChatAnnouncements.SV.Currency.CurrencyContextMergedColor then
        changeColor = ColorizeColors.CurrencyColorize:ToHex()
    end
    local itemIcon, _, _, _, _ = GetItemLinkInfo(itemName)
    local icon = itemIcon
    local formattedIcon = (ChatAnnouncements.SV.Inventory.LootIcons and icon and icon ~= "") and ("|t16:16:" .. icon .. "|t ") or ""
    local type = "LUIE_CURRENCY_VENDOR"
    local messageChange = (money ~= 0 and ChatAnnouncements.SV.Inventory.LootVendorCurrency) and ChatAnnouncements.GetContextMessage("CurrencyMessageBuyback") or ChatAnnouncements.GetContextMessage("CurrencyMessageBuybackNoV")
    local itemCount = quantity > 1 and (" |cFFFFFFx" .. quantity .. "|r") or ""
    local collectionStatusPrefix = ChatAnnouncements.GetFormattedCollectionStatusIcon(itemName)
    local carriedItem
    if ChatAnnouncements.SV.BracketOptionItem == 1 then
        carriedItem = (formattedIcon .. collectionStatusPrefix .. itemName .. itemCount)
    else
        carriedItem = (formattedIcon .. collectionStatusPrefix .. zo_strgsub(itemName, "^|H0", "|H1", 1) .. itemCount)
    end

    local carriedItemTotal = ""
    if ChatAnnouncements.SV.Inventory.LootVendorTotalItems then
        local total1, total2, total3 = GetItemLinkStacks(itemName)
        local total = total1 + total2 + total3
        if total > 1 then
            carriedItemTotal = string_format(" |c%s%s|r %s|cFFFFFF%s|r", changeColor, ChatAnnouncements.GetLootTotalString(), formattedIcon, ZO_CommaDelimitDecimalNumber(total))
        end
    end

    if money ~= 0 and ChatAnnouncements.SV.Inventory.LootVendorCurrency then
        -- Stop messages from printing if for some reason the currency event never triggers
        if S.g_savedPurchase.formattedValue then
            ChatAnnouncements.CurrencyPrinter(nil, S.g_savedPurchase.formattedValue, changeColor, S.g_savedPurchase.changeType, S.g_savedPurchase.currencyTypeColor, S.g_savedPurchase.currencyIcon, S.g_savedPurchase.currencyName, S.g_savedPurchase.currencyTotal, messageChange, S.g_savedPurchase.messageTotal, type, carriedItem, carriedItemTotal)
        end
    else
        local finalMessageP1 = string_format(carriedItem .. "|r|c" .. changeColor)
        local finalMessageP2 = string_format(messageChange, finalMessageP1)
        local finalMessage = string_format("|c%s%s|r%s", changeColor, finalMessageP2, carriedItemTotal)
        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = finalMessage, type = "CURRENCY" }
        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
        eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
    end
    S.g_savedPurchase = {}
end

-- TODO: Move to a data table outside of CA (maybe?)
local isShopCollectible =
{
    [GetCollectibleInfo(3)] = 3, -- Brown Paint Horse
    [GetCollectibleInfo(4)] = 4, -- Bay Dun Horse
    [GetCollectibleInfo(5)] = 5, -- Midnight Steed

    -- [GetCollectibleInfo(4673)] = 4673, -- Storage Coffer, Fortified (from level up rewards)
    [GetCollectibleInfo(4674)] = 4674, -- Storage Chest, Fortified (Tel Var / Writ Vouchers)
    [GetCollectibleInfo(4675)] = 4675, -- Storage Coffer, Oaken (Tel Var / Writ Vouchers)
    [GetCollectibleInfo(4676)] = 4676, -- Storage Coffer, Secure (Tel Var / Writ Vouchers)
    [GetCollectibleInfo(4677)] = 4677, -- Storage Coffer, Sturdy (Tel Var / Writ Vouchers)
    [GetCollectibleInfo(4678)] = 4678, -- Storage Chest, Oaken (Tel Var / Writ Vouchers)
    [GetCollectibleInfo(4679)] = 4679, -- Storage Chest, Secure (Tel Var / Writ Vouchers)
    [GetCollectibleInfo(4680)] = 4680, -- Storage Chest, Sturdy (Tel Var / Writ Vouchers)

    [GetCollectibleInfo(6706)] = 6706, -- Emerald Indrik Feather
    [GetCollectibleInfo(6707)] = 6707, -- Gilded Indrik Feather
    [GetCollectibleInfo(6708)] = 6708, -- Onyx Indrik Feather
    [GetCollectibleInfo(6709)] = 6709, -- Opaline Indrik Feather

    [GetCollectibleInfo(6659)] = 6659, -- Dawnwood Berries of Bloom
    [GetCollectibleInfo(6660)] = 6660, -- Dawnwood Berries of Budding
    [GetCollectibleInfo(6661)] = 6661, -- Dawnwood Berries of Growth
    [GetCollectibleInfo(6662)] = 6662, -- Dawnwood Berries of Ripeness

    [GetCollectibleInfo(6694)] = 6694, -- Luminous Berries of Bloom
    [GetCollectibleInfo(6695)] = 6695, -- Luminous Berries of Budding
    [GetCollectibleInfo(6696)] = 6696, -- Luminous Berries of Growth
    [GetCollectibleInfo(6697)] = 6697, -- Luminous Berries of Ripeness

    [GetCollectibleInfo(6698)] = 6698, -- Onyx Berries of Bloom
    [GetCollectibleInfo(6699)] = 6699, -- Onyx Berries of Budding
    [GetCollectibleInfo(6700)] = 6700, -- Onyx Berries of Growth
    [GetCollectibleInfo(6701)] = 6701, -- Onyx Berries of Ripeness

    [GetCollectibleInfo(6702)] = 6702, -- Pure-Snow Berries of Bloom
    [GetCollectibleInfo(6703)] = 6703, -- Pure-Snow Berries of Budding
    [GetCollectibleInfo(6704)] = 6704, -- Pure-Snow Berries of Growth
    [GetCollectibleInfo(6705)] = 6705, -- Pure-Snow Berries of Ripeness

    [GetCollectibleInfo(7021)] = 7021, -- Spectral Berries of Bloom
    [GetCollectibleInfo(7022)] = 7022, -- Spectral Berries of Budding
    [GetCollectibleInfo(7023)] = 7023, -- Spectral Berries of Growth
    [GetCollectibleInfo(7024)] = 7024, -- Spectral Berries of Ripeness

    [GetCollectibleInfo(7791)] = 7791, -- Icebreath Berries of Bloom
    [GetCollectibleInfo(7792)] = 7792, -- Icebreath Berries of Budding
    [GetCollectibleInfo(7793)] = 7793, -- Icebreath Berries of Growth
    [GetCollectibleInfo(7794)] = 7794, -- Icebreath Berries of Ripeness

    [GetCollectibleInfo(8126)] = 8126, -- Mossheart Berries of Bloom
    [GetCollectibleInfo(8127)] = 8127, -- Mossheart Berries of Budding
    [GetCollectibleInfo(8128)] = 8128, -- Mossheart Berries of Growth
    [GetCollectibleInfo(8129)] = 8129, -- Mossheart Berries of Ripeness

    [GetCollectibleInfo(8196)] = 8196, -- Pact Breton Terrier
    [GetCollectibleInfo(8197)] = 8197, -- Dominion Breton Terrier
    [GetCollectibleInfo(8198)] = 8198, -- Covenant Breton Terrier

    [GetCollectibleInfo(8866)] = 8866, -- Deadlands Flint (Unstable Morpholith)
    [GetCollectibleInfo(8867)] = 8867, -- Rune-Etched Striker (Unstable Morpholith)
    [GetCollectibleInfo(8868)] = 8868, -- Smoldering Bloodgrass Tinder (Unstable Morpholith)

    [GetCollectibleInfo(8869)] = 8869, -- Rune-Scribed Daedra Hide (Deadlands Scorcher)
    [GetCollectibleInfo(8870)] = 8870, -- Rune-Scribed Daedra Sleeve (Deadlands Scorcher)
    [GetCollectibleInfo(8871)] = 8871, -- Rune-Scribed Daedra Veil (Deadlands Scorcher)

    [GetCollectibleInfo(9085)] = 9085, -- Vial of Simmering Daedric Brew (Deadlands Firewalker)
    [GetCollectibleInfo(9086)] = 9086, -- Vial of Bubbling Daedric Brew (Deadlands Firewalker)
    [GetCollectibleInfo(9087)] = 9087, -- Vial of Scalding Daedric Brew (Deadlands Firewalker)

    [GetCollectibleInfo(9163)] = 9163, -- Black Iron Bit and Bridle (Dagonic Quasigriff)
    [GetCollectibleInfo(9164)] = 9164, -- Black Iron Stirrups (Dagonic Quasigriff)
    [GetCollectibleInfo(9162)] = 9162, -- Smoke-Wreathed Griffon Feather (Dagonic Quasigriff)
}

--- @param eventId integer
--- @param itemName string
--- @param entryType integer
--- @param quantity integer
--- @param money integer
--- @param specialCurrencyType1 integer
--- @param specialCurrencyInfo1 string
--- @param specialCurrencyQuantity1 integer
--- @param specialCurrencyType2 integer
--- @param specialCurrencyInfo2 string
--- @param specialCurrencyQuantity2 integer
--- @param itemSoundCategory integer
function ChatAnnouncements.OnBuyItem(eventId, itemName, entryType, quantity, money, specialCurrencyType1, specialCurrencyInfo1, specialCurrencyQuantity1, specialCurrencyType2, specialCurrencyInfo2, specialCurrencyQuantity2, itemSoundCategory)
    local itemIcon
    if entryType == STORE_ENTRY_TYPE_COLLECTIBLE then
        if isShopCollectible[itemName] then
            local id = isShopCollectible[itemName]
            itemName = GetCollectibleLink(id, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
            itemIcon = select(3, GetCollectibleInfo(id))
        else
            itemIcon = GetItemLinkInfo(itemName)
        end
    end

    local changeColor = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyDownColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
    if ChatAnnouncements.SV.Inventory.LootVendorCurrency and ChatAnnouncements.SV.Currency.CurrencyContextMergedColor then
        changeColor = ColorizeColors.CurrencyColorize:ToHex()
    end
    local icon = itemIcon
    local formattedIcon = (ChatAnnouncements.SV.Inventory.LootIcons and icon and icon ~= "") and ("|t16:16:" .. icon .. "|t ") or ""
    local type = "LUIE_CURRENCY_VENDOR"
    local messageChange = ((money ~= 0 or specialCurrencyQuantity1 ~= 0 or specialCurrencyQuantity2 ~= 0) and ChatAnnouncements.SV.Inventory.LootVendorCurrency) and ChatAnnouncements.GetContextMessage("CurrencyMessageBuy") or ChatAnnouncements.GetContextMessage("CurrencyMessageBuyNoV")
    local itemCount = quantity > 1 and (" |cFFFFFFx" .. quantity .. "|r") or ""
    local collectionStatusPrefix = ChatAnnouncements.GetFormattedCollectionStatusIcon(itemName)
    local carriedItem
    if ChatAnnouncements.SV.BracketOptionItem == 1 then
        carriedItem = (formattedIcon .. collectionStatusPrefix .. itemName .. itemCount)
    else
        carriedItem = (formattedIcon .. collectionStatusPrefix .. zo_strgsub(itemName, "^|H0", "|H1", 1) .. itemCount)
    end

    local carriedItemTotal = ""
    if ChatAnnouncements.SV.Inventory.LootVendorTotalItems then
        local total1, total2, total3 = GetItemLinkStacks(itemName)
        local total = total1 + total2 + total3
        if total > 1 then
            carriedItemTotal = string_format(" |c%s%s|r %s|cFFFFFF%s|r", changeColor, ChatAnnouncements.GetLootTotalString(), formattedIcon, ZO_CommaDelimitDecimalNumber(total))
        end
    end

    if (money ~= 0 or specialCurrencyQuantity1 ~= 0 or specialCurrencyQuantity2 ~= 0) and ChatAnnouncements.SV.Inventory.LootVendorCurrency then
        -- Stop messages from printing if for some reason the currency event never triggers
        if S.g_savedPurchase.formattedValue then
            ChatAnnouncements.CurrencyPrinter(nil, S.g_savedPurchase.formattedValue, changeColor, S.g_savedPurchase.changeType, S.g_savedPurchase.currencyTypeColor, S.g_savedPurchase.currencyIcon, S.g_savedPurchase.currencyName, S.g_savedPurchase.currencyTotal, messageChange, S.g_savedPurchase.messageTotal, type, carriedItem, carriedItemTotal)
        end
    else
        local finalMessageP1 = string_format(carriedItem .. "|r|c" .. changeColor)
        local finalMessageP2 = string_format(messageChange, finalMessageP1)
        local finalMessage = string_format("|c%s%s|r%s", changeColor, finalMessageP2, carriedItemTotal)
        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = finalMessage, type = "CURRENCY" }
        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
        eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
    end

    S.g_savedPurchase = {}
end

--- @param eventId integer
--- @param itemName string
--- @param quantity integer
--- @param money integer
function ChatAnnouncements.OnSellItem(eventId, itemName, quantity, money)
    local changeColor = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyUpColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
    if ChatAnnouncements.SV.Inventory.LootVendorCurrency and ChatAnnouncements.SV.Currency.CurrencyContextMergedColor then
        changeColor = ColorizeColors.CurrencyColorize:ToHex()
    end
    local itemIcon, _, _, _, _ = GetItemLinkInfo(itemName)
    local icon = itemIcon
    local formattedIcon = (ChatAnnouncements.SV.Inventory.LootIcons and icon and icon ~= "") and ("|t16:16:" .. icon .. "|t ") or ""
    local type = "LUIE_CURRENCY_VENDOR"
    local messageChange
    if S.g_weAreInAFence then
        messageChange = (money ~= 0 and ChatAnnouncements.SV.Inventory.LootVendorCurrency) and ChatAnnouncements.GetContextMessage("CurrencyMessageFence") or ChatAnnouncements.GetContextMessage("CurrencyMessageFenceNoV")
    else
        messageChange = (money ~= 0 and ChatAnnouncements.SV.Inventory.LootVendorCurrency) and ChatAnnouncements.GetContextMessage("CurrencyMessageSell") or ChatAnnouncements.GetContextMessage("CurrencyMessageSellNoV")
    end
    local itemCount = quantity > 1 and (" |cFFFFFFx" .. quantity .. "|r") or ""
    local collectionStatusPrefix = ChatAnnouncements.GetFormattedCollectionStatusIcon(itemName)
    local carriedItem
    if ChatAnnouncements.SV.BracketOptionItem == 1 then
        carriedItem = (formattedIcon .. collectionStatusPrefix .. itemName .. itemCount)
    else
        carriedItem = (formattedIcon .. collectionStatusPrefix .. zo_strgsub(itemName, "^|H0", "|H1", 1) .. itemCount)
    end

    local carriedItemTotal = ""
    if ChatAnnouncements.SV.Inventory.LootVendorTotalItems then
        local total1, total2, total3 = GetItemLinkStacks(itemName)
        local total = total1 + total2 + total3
        if total > 1 then
            carriedItemTotal = string_format(" |c%s%s|r %s|cFFFFFF%s|r", changeColor, ChatAnnouncements.GetLootTotalString(), formattedIcon, ZO_CommaDelimitDecimalNumber(total))
        end
    end

    if money ~= 0 and ChatAnnouncements.SV.Inventory.LootVendorCurrency then
        -- Stop messages from printing if for some reason the currency event never triggers
        if S.g_savedPurchase.formattedValue then
            ChatAnnouncements.CurrencyPrinter(nil, S.g_savedPurchase.formattedValue, changeColor, S.g_savedPurchase.changeType, S.g_savedPurchase.currencyTypeColor, S.g_savedPurchase.currencyIcon, S.g_savedPurchase.currencyName, S.g_savedPurchase.currencyTotal, messageChange, S.g_savedPurchase.messageTotal, type, carriedItem, carriedItemTotal)
        end
    else
        local finalMessageP1 = string_format(carriedItem .. "|r|c" .. changeColor)
        local finalMessageP2 = string_format(messageChange, finalMessageP1)
        local finalMessage = string_format("|c%s%s|r%s", changeColor, finalMessageP2, carriedItemTotal)
        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = finalMessage, type = "CURRENCY" }
        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
        eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
    end
    S.g_savedPurchase = {}
end

--- @param eventId integer
--- @param TradingHouseResult TradingHouseResult
--- @param result integer
function ChatAnnouncements.TradingHouseResponseReceived(eventId, TradingHouseResult, result)
    -- Bail if a pending item isn't being sold
    if TradingHouseResult ~= TRADING_HOUSE_RESULT_POST_PENDING then
        return
    end
    -- If we don't have both a valid saved currency transaction and saved message then bail out.
    if not S.g_savedPurchase.formattedValue or not S.g_savedItem.itemLink then
        S.g_savedPurchase = {}
        S.g_savedItem = {}
        return
    end

    local changeColor = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyDownColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
    if ChatAnnouncements.SV.Inventory.LootVendorCurrency and ChatAnnouncements.SV.Currency.CurrencyContextMergedColor then
        changeColor = ColorizeColors.CurrencyColorize:ToHex()
    end
    local type = "LUIE_CURRENCY_VENDOR"
    local messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessageListingValue")

    local icon = S.g_savedItem.icon
    local formattedIcon = (ChatAnnouncements.SV.Inventory.LootIcons and icon and icon ~= "") and ("|t16:16:" .. icon .. "|t ") or ""
    local stack = S.g_savedItem.stack
    local itemCount = stack > 1 and (" |cFFFFFFx" .. stack .. "|r") or ""
    local itemName = S.g_savedItem.itemLink
    local collectionStatusPrefix = ChatAnnouncements.GetFormattedCollectionStatusIcon(itemName)

    local carriedItem
    if ChatAnnouncements.SV.BracketOptionItem == 1 then
        carriedItem = (formattedIcon .. collectionStatusPrefix .. itemName .. itemCount)
    else
        carriedItem = (formattedIcon .. collectionStatusPrefix .. zo_strgsub(itemName, "^|H0", "|H1", 1) .. itemCount)
    end

    local carriedItemTotal = ""
    if ChatAnnouncements.SV.Inventory.LootVendorTotalItems then
        local total1, total2, total3 = GetItemLinkStacks(itemName)
        local total = total1 + total2 + total3
        if total > 1 then
            carriedItemTotal = string_format(" |c%s%s|r %s|cFFFFFF%s|r", changeColor, ChatAnnouncements.GetLootTotalString(), formattedIcon, ZO_CommaDelimitDecimalNumber(total))
        end
    end

    if ChatAnnouncements.SV.Inventory.LootVendorCurrency then
        ChatAnnouncements.CurrencyPrinter(nil, S.g_savedPurchase.formattedValue, changeColor, S.g_savedPurchase.changeType, S.g_savedPurchase.currencyTypeColor, S.g_savedPurchase.currencyIcon, S.g_savedPurchase.currencyName, S.g_savedPurchase.currencyTotal, messageChange, S.g_savedPurchase.messageTotal, type, carriedItem, carriedItemTotal)
    else
        type = "CURRENCY"
        messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessageList")
        local finalMessageP1 = string_format(carriedItem .. "|r|c" .. changeColor)
        local finalMessageP2 = string_format(messageChange, finalMessageP1)
        local finalMessage = string_format("|c%s%s|r%s", changeColor, finalMessageP2, carriedItemTotal)
        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = finalMessage, type = type }
        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
        eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessageListing")
        ChatAnnouncements.CurrencyPrinter(nil, S.g_savedPurchase.formattedValue, changeColor, S.g_savedPurchase.changeType, S.g_savedPurchase.currencyTypeColor, S.g_savedPurchase.currencyIcon, S.g_savedPurchase.currencyName, S.g_savedPurchase.currencyTotal, messageChange, S.g_savedPurchase.messageTotal, type)
    end
    S.g_savedPurchase = {}
    S.g_savedItem = {}
end

--- @param eventId integer
function ChatAnnouncements.MailMoneyChanged(eventId)
    S.g_mailCOD = 0
    S.g_postageAmount = GetQueuedMailPostage()
    local previousMailAmount = S.g_mailAmount
    local getMailAmount = GetQueuedMoneyAttachment()
    -- If we send more then half of the gold in our bags for some reason this event fires again so this is a workaround
    if getMailAmount == GetCurrencyAmount(CURT_MONEY, CURRENCY_LOCATION_CHARACTER) and getMailAmount ~= previousMailAmount then
        return
    else
        S.g_mailAmount = getMailAmount
    end
end

--- @param eventId integer
function ChatAnnouncements.MailCODChanged(eventId)
    S.g_mailCOD = GetQueuedCOD()
    S.g_postageAmount = GetQueuedMailPostage()
    S.g_mailAmount = GetQueuedMoneyAttachment()
end

function I.IsMailLootActive()
    return S.g_inMail or S.g_mailIsTakingMail or S.g_mailBatchTakeAll or #S.g_mailItemSenderFifo > 0
end

local GEM_EXTRACT_FLUSH_MS = 50
local GEM_CONVERSION_PENDING_MS = 2000
local CROWN_GEMS_NAME_KEY = "CurrencyCrownGemsName"

function I.IsGemExtractionShowing()
    local keyboard = ZO_CrownGemification_KeyboardTopLevel
    if keyboard and not keyboard:IsHidden() then
        return true
    end
    return not ZO_CrownGemification_GamepadTopLevel:IsHidden()
end

function I.IsGemExtractionActive()
    return I.IsGemExtractionShowing() or S.g_gemConversionPending
end

function I.SetGemConversionPending()
    S.g_gemConversionPending = true
    eventManager:RegisterForUpdate(moduleName .. "GemConversionPending", GEM_CONVERSION_PENDING_MS, function ()
                                       S.g_gemConversionPending = false
                                       S.g_gemExtractHookPrinted = false
                                       S.g_gemExtractPredictedCrownGems = nil
                                   end, true)
end

local function ClearGemExtractBuffers()
    S.g_savedGemExtractItem = {}
    S.g_savedGemExtractCurrency = {}
    eventManager:UnregisterForUpdate(moduleName .. "GemExtractFlush")
end

local function ApplyGemExtractCurrencyAmount(savedCurrency, gemAmount)
    savedCurrency.gemAmount = gemAmount
    savedCurrency.changeType = ZO_CommaDelimitDecimalNumber(gemAmount)
    savedCurrency.currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat(CROWN_GEMS_NAME_KEY), gemAmount)
end

local function BuildGemExtractCarriedItem(savedItem)
    local icon = savedItem.icon
    local formattedIcon = (ChatAnnouncements.SV.Inventory.LootIcons and icon and icon ~= "") and ("|t16:16:" .. icon .. "|t ") or ""
    local stack = savedItem.stack or 1
    local itemCountPrefix = stack > 1 and ("|cFFFFFFx" .. stack .. "|r ") or ""
    local itemName = savedItem.itemLink or ""
    local collectionStatusPrefix = ChatAnnouncements.GetFormattedCollectionStatusIcon(itemName)
    if ChatAnnouncements.SV.BracketOptionItem ~= 1 then
        itemName = zo_strgsub(itemName, "^|H0", "|H1", 1)
    end
    return formattedIcon .. collectionStatusPrefix .. itemCountPrefix .. itemName
end

local function SeedGemExtractCurrencyFromHook(gemCount)
    local currencySettings = ChatAnnouncements.SV.Currency
    local changeColorHex = currencySettings.CurrencyContextColor and ColorizeColors.CurrencyUpColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
    local storedLocation = GetCurrencyPlayerStoredLocation(CURT_CROWN_GEMS)
    local carriedGems = S.g_gemExtractPredictedCrownGems or GetCurrencyAmount(CURT_CROWN_GEMS, storedLocation)
    local predictedTotal = carriedGems + gemCount
    S.g_gemExtractPredictedCrownGems = predictedTotal
    S.g_savedGemExtractCurrency =
    {
        currency = CURT_CROWN_GEMS,
        formattedValue = ZO_CommaDelimitDecimalNumber(predictedTotal),
        changeColor = changeColorHex,
        currencyTypeColor = ColorizeColors.CurrencyCrownGemsColorize:ToHex(),
        currencyIcon = currencySettings.CurrencyIcon and ("|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(CURT_CROWN_GEMS) .. "|t") or "",
        currencyTotal = currencySettings.CurrencyCrownGemsShowTotal,
        messageTotal = ChatAnnouncements.GetCurrencyMessageFormat("CurrencyMessageTotalCrownGems"),
        gemAmountFromHook = true,
    }
    ApplyGemExtractCurrencyAmount(S.g_savedGemExtractCurrency, gemCount)
end

function ChatAnnouncements.FlushGemExtractAnnouncement()
    local savedItem = S.g_savedGemExtractItem
    local savedCurrency = S.g_savedGemExtractCurrency
    local hasItem = savedItem and savedItem.itemLink
    local hasCurrency = savedCurrency and savedCurrency.changeType
    local lootOn = ChatAnnouncements.SV.Inventory.Loot
    local gemsOn = ChatAnnouncements.SV.Currency.CurrencyCrownGemsChange

    if hasCurrency and hasItem and lootOn and gemsOn then
        local changeColor = savedCurrency.changeColor
        local carriedItem = BuildGemExtractCarriedItem(savedItem)
        local messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessageGemExtractFrom")
        ChatAnnouncements.CurrencyPrinter(savedCurrency.currency, savedCurrency.formattedValue, changeColor, savedCurrency.changeType, savedCurrency.currencyTypeColor, savedCurrency.currencyIcon, savedCurrency.currencyName, savedCurrency.currencyTotal, messageChange, savedCurrency.messageTotal, "LUIE_CURRENCY_GEM_EXTRACT", carriedItem, "")
    elseif hasCurrency and gemsOn then
        local messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessageGemExtract")
        ChatAnnouncements.CurrencyPrinter(savedCurrency.currency, savedCurrency.formattedValue, savedCurrency.changeColor, savedCurrency.changeType, savedCurrency.currencyTypeColor, savedCurrency.currencyIcon, savedCurrency.currencyName, savedCurrency.currencyTotal, messageChange, savedCurrency.messageTotal, nil)
    elseif hasItem and lootOn then
        local gainOrLoss = ChatAnnouncements.SV.Currency.CurrencyContextColor and 2 or 4
        ChatAnnouncements.ItemPrinter(savedItem.icon, savedItem.stack, savedItem.itemType, savedItem.itemId, savedItem.itemLink, "", ChatAnnouncements.GetContextMessage("CurrencyMessageGemExtract"), gainOrLoss, false)
    end

    ClearGemExtractBuffers()
end

function ChatAnnouncements.ScheduleGemExtractFlush()
    eventManager:RegisterForUpdate(moduleName .. "GemExtractFlush", GEM_EXTRACT_FLUSH_MS, ChatAnnouncements.FlushGemExtractAnnouncement, true)
end

function ChatAnnouncements.BeginGemExtract(gemifiable, itemCount, gemCount)
    I.SetGemConversionPending()
    if S.g_savedGemExtractItem.itemLink and not S.g_savedGemExtractItem.fromHook then
        ChatAnnouncements.FlushGemExtractAnnouncement()
    end
    S.g_savedGemExtractItem =
    {
        icon = gemifiable.icon,
        stack = itemCount,
        itemType = GetItemType(gemifiable.bagId, gemifiable.slotIndex),
        itemId = gemifiable.itemId,
        itemLink = GetItemLink(gemifiable.bagId, gemifiable.slotIndex, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem]),
        fromHook = true,
    }
    SeedGemExtractCurrencyFromHook(gemCount)
    ChatAnnouncements.FlushGemExtractAnnouncement()
    S.g_gemExtractHookPrinted = true
end

function ChatAnnouncements.SaveGemExtractCurrency(currency, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageTotal, amountDelta)
    if S.g_gemExtractHookPrinted then
        return
    end
    local savedCurrency = S.g_savedGemExtractCurrency
    local gemAmount = (savedCurrency.gemAmount or 0) + amountDelta
    S.g_savedGemExtractCurrency =
    {
        currency = currency,
        formattedValue = formattedValue,
        changeColor = changeColor,
        currencyTypeColor = currencyTypeColor,
        currencyIcon = currencyIcon,
        currencyTotal = currencyTotal,
        messageTotal = messageTotal,
    }
    ApplyGemExtractCurrencyAmount(S.g_savedGemExtractCurrency, gemAmount)
    ChatAnnouncements.ScheduleGemExtractFlush()
end

function ChatAnnouncements.SaveGemExtractItem(icon, stack, itemType, itemId, itemLink)
    if S.g_gemExtractHookPrinted then
        return
    end
    local savedItem = S.g_savedGemExtractItem
    if savedItem.itemId == itemId then
        savedItem.stack = (savedItem.stack or 0) + stack
        ChatAnnouncements.ScheduleGemExtractFlush()
        return
    elseif savedItem.itemLink then
        ChatAnnouncements.FlushGemExtractAnnouncement()
    end

    S.g_savedGemExtractItem =
    {
        icon = icon,
        stack = stack,
        itemType = itemType,
        itemId = itemId,
        itemLink = itemLink,
    }
    ChatAnnouncements.ScheduleGemExtractFlush()
end

function ChatAnnouncements.RegisterGemExtractHooks()
    if ChatAnnouncements._gemExtractHooksInstalled then
        return
    end
    ChatAnnouncements._gemExtractHooksInstalled = true

    ZO_PreHook(ZO_CrownGemificationSlot, "GemifyOne", function (gemificationSlot)
        local gemifiable = gemificationSlot:GetGemifiable()
        if gemifiable then
            ChatAnnouncements.BeginGemExtract(gemifiable, gemifiable.requiredPerConversion, gemifiable.gemsAwardedPerConversion)
        end
    end)

    ZO_PreHook(ZO_CrownGemificationSlot, "GemifyAll", function (gemificationSlot)
        local gemifiable = gemificationSlot:GetGemifiable()
        if gemifiable then
            ChatAnnouncements.BeginGemExtract(gemifiable, gemificationSlot:GetGemifyAllCount(), gemifiable.gemTotal)
        end
    end)
end

function I.TouchMailNotifySuppressWindow()
    S.g_mailNotifySuppressUntilMs = GetGameTimeMilliseconds() + MAIL_NOTIFY_SUPPRESS_AFTER_LOOT_MS
end

--- Loot Mail item lines already cover the take; skip redundant Mail received / Mail deleted notifications.
function I.ShouldSkipMailReceivedDeletedNotifications()
    if not ChatAnnouncements.SV.Inventory.LootMail then
        return false
    end
    if I.IsMailLootActive() then
        return true
    end
    return GetGameTimeMilliseconds() < S.g_mailNotifySuppressUntilMs
end

--- @param eventId integer
function ChatAnnouncements.MailRemoved(eventId)
    if I.ShouldSkipMailReceivedDeletedNotifications() then
        return
    end
    if ChatAnnouncements.SV.Notify.NotificationMailSendCA or ChatAnnouncements.SV.Notify.NotificationMailSendAlert then
        if ChatAnnouncements.SV.Notify.NotificationMailSendCA then
            local message = mailDeletedMsgText
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "NOTIFICATION", isSystem = true }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end
        if ChatAnnouncements.SV.Notify.NotificationMailSendAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, mailDeletedMsgText)
        end
    end
end

-- Guild trader sale proceeds use system mail with subject "Item Sold" (localized; must match client).
--- @param fromSystem boolean
--- @param subject string
--- @return boolean
function I.IsGuildStoreItemSoldMail(fromSystem, subject)
    if not fromSystem or subject == nil or subject == "" then
        return false
    end
    return subject == mailGuildStoreItemSoldSubjectText
end

--- @param authoritativeSender string
--- @return string
function I.ResolveGuildStoreSaleMailSender(authoritativeSender)
    local displayName = (authoritativeSender and authoritativeSender ~= "") and authoritativeSender
        or gamepadGuildHeaderGuildServicesStoreText
    return ZO_GAME_REPRESENTATIVE_TEXT:Colorize(displayName)
end

--- Fallback sender name from P50 hireling mail lists when GetMailSender is empty (subject match).
--- @param subject string
--- @return string|nil
function I.TryGetSenderFromHirelingMailList(subject)
    if subject == nil or subject == "" then
        return
    end
    for listIndex = 1, GetNumMailLists() do
        if GetMailListType(listIndex) == MAIL_LIST_TYPE_HIRELING then
            local numUnlocked = select(1, GetNumUnlockedMailsInMailList(listIndex))
            for mailIndex = 1, numUnlocked do
                local sender, listSubject = GetMailInfoFromMailList(listIndex, mailIndex)
                if listSubject == subject and sender and sender ~= "" then
                    return sender
                end
            end
        end
    end
end

-- Resolve sender display string and COD/attachment info for a mail (used by Take All queue).
--- @param mailId id64
--- @return string
--- @return boolean
--- @return integer
--- @return integer
function I.ResolveMailSender(mailId)
    local senderDisplayName, senderCharacterName, subject, _, _, fromSystem, fromCustomerService, _, numAttachments, attachedMoney, codAmount = GetMailItemInfo(mailId)
    numAttachments = numAttachments or 0
    attachedMoney = attachedMoney or 0
    local mailTarget = ""
    local authoritativeSender = GetMailSender(mailId)
    if (authoritativeSender == nil or authoritativeSender == "") then
        authoritativeSender = I.TryGetSenderFromHirelingMailList(subject)
    end
    if I.IsGuildStoreItemSoldMail(fromSystem, subject) then
        mailTarget = I.ResolveGuildStoreSaleMailSender(authoritativeSender)
    elseif fromSystem or fromCustomerService then
        if authoritativeSender and authoritativeSender ~= "" then
            mailTarget = ZO_GAME_REPRESENTATIVE_TEXT:Colorize(authoritativeSender)
        else
            mailTarget = ZO_GAME_REPRESENTATIVE_TEXT:Colorize(senderDisplayName or "")
        end
    elseif senderDisplayName ~= "" or senderCharacterName ~= "" then
        local finalName
        if senderDisplayName ~= "" and senderCharacterName ~= "" then
            finalName = ChatAnnouncements.ResolveNameLink(senderCharacterName, senderDisplayName)
        elseif senderDisplayName ~= "" then
            finalName = ChatAnnouncements.CreateDisplayNameLink(senderDisplayName, senderDisplayName)
        else
            finalName = ChatAnnouncements.CreateCharacterLink(senderCharacterName)
        end
        mailTarget = ZO_SELECTED_TEXT:Colorize(finalName)
    end
    if mailTarget == "" and (numAttachments > 0 or attachedMoney > 0) then
        if authoritativeSender and authoritativeSender ~= "" then
            mailTarget = ZO_GAME_REPRESENTATIVE_TEXT:Colorize(authoritativeSender)
        end
    end
    -- Gold from NPC/system services (e.g. Guild Store) often only has a reliable name in GetMailSender.
    if attachedMoney > 0 and authoritativeSender and authoritativeSender ~= "" and (fromSystem or fromCustomerService or senderCharacterName == "") then
        mailTarget = ZO_GAME_REPRESENTATIVE_TEXT:Colorize(authoritativeSender)
    end
    return mailTarget, (codAmount and codAmount > 0), numAttachments, attachedMoney
end

--- @param a id64
--- @param b id64
--- @return boolean
function I.MailCurrencyDedupeIdsMatch(a, b)
    if a == nil and b == nil then
        return true
    end
    if a == nil or b == nil then
        return false
    end
    return CompareId64s(a, b) == 0
end

--- @param mailId id64
--- @param mailTarget string
function I.StoreMailSenderForMailId(mailId, mailTarget)
    if mailId and mailTarget and mailTarget ~= "" then
        S.g_mailSenderMap[mailId] = mailTarget
    end
end

-- Build sender queue in Take All order (by category/index; one entry per attached gold).
-- Batch item loot uses g_mailItemSenderFifo, not this queue.
-- categoryFilter: when set, only that MailCategory is queued (category Take All).
--- @param mailId id64
--- @param mailTarget string
function I.EnqueueMailLootEntry(mailId, mailTarget)
    table.insert(S.g_mailLootQueue, { mailId = mailId, sender = mailTarget })
end

--- @return table|nil
function I.PopMailLootEntry()
    if #S.g_mailLootQueue > 0 then
        return table.remove(S.g_mailLootQueue, 1)
    end
    return nil
end

--- @param logPrefix string
--- @return boolean
function I.IsMailInLootLogPrefix(logPrefix)
    return ChatAnnouncements.ContextMessageMatches(logPrefix, "CurrencyMessageMailIn")
        or ChatAnnouncements.ContextMessageMatches(logPrefix, "CurrencyMessageMailInNoName")
end

--- @param sortByMailId boolean
function I.PrintMailDelayedLootLines(sortByMailId)
    if #S.g_mailDelayedLootLines == 0 then
        return
    end
    if sortByMailId then
        table.sort(S.g_mailDelayedLootLines, function (a, b)
            if a.mailId and b.mailId then
                local cmp = CompareId64s(a.mailId, b.mailId)
                if cmp ~= 0 then
                    return cmp < 0
                end
            elseif a.mailId then
                return true
            elseif b.mailId then
                return false
            end
            return a.order < b.order
        end)
    end
    for i = 1, #S.g_mailDelayedLootLines do
        local data = S.g_mailDelayedLootLines[i]
        ChatAnnouncements.ItemPrinter(data.icon, data.stack, data.itemType, data.itemId, data.itemLink, data.receivedBy, data.logPrefix, data.gainOrLoss, data.filter, data.groupLoot, data.alwaysFirst, data.delay)
    end
    S.g_mailDelayedLootLines = {}
    S.g_mailLootLineSequence = 0
end

function ChatAnnouncements.FlushMailDelayedLootLines()
    I.PrintMailDelayedLootLines(true)
end

function ChatAnnouncements.SendDelayedMailItems()
    if S.g_mailBatchTakeAll then
        return
    end
    I.PrintMailDelayedLootLines(false)
end

--- Clears mail loot/session state. When preserveMailboxOpen is true, keeps S.g_inMail and S.g_mailTarget (mailbox still open after Take All).
--- @param preserveMailboxOpen boolean|nil
function ChatAnnouncements.ResetMailSession(preserveMailboxOpen)
    if preserveMailboxOpen then
        S.g_mailIsTakingMail = false
        S.g_mailBatchTakeAll = false
        S.g_mailLootQueue = {}
        S.g_mailSenderMap = {}
        S.g_mailDelayedLootLines = {}
        S.g_mailLootLineSequence = 0
        S.g_mailIncomingCurrencySender = ""
        S.g_mailPendingCurrencySender = ""
        S.g_mailPendingCurrencyMailId = nil
        S.g_mailPendingItemSender = ""
        S.g_mailItemSenderFifo = {}
        eventManager:UnregisterForUpdate(moduleName .. "ClearMailTakingFlag")
        eventManager:UnregisterForUpdate(moduleName .. "FlushMailLoot")
        return
    end
    S.g_inMail = false
    S.g_mailTarget = ""
    S.g_mailCODPresent = false
    S.g_mailIsTakingMail = false
    S.g_mailBatchTakeAll = false
    S.g_mailStacksOut = {}
    S.g_mailLootQueue = {}
    S.g_mailSenderMap = {}
    S.g_mailDelayedLootLines = {}
    S.g_mailLootLineSequence = 0
    S.g_mailIncomingCurrencySender = ""
    S.g_mailPendingCurrencySender = ""
    S.g_mailPendingCurrencyMailId = nil
    S.g_mailPendingItemSender = ""
    S.g_mailItemSenderFifo = {}
    S.g_mailNotifySuppressUntilMs = 0
    eventManager:UnregisterForUpdate(moduleName .. "SendDelayedMailItems")
    eventManager:UnregisterForUpdate(moduleName .. "ClearMailTakingFlag")
    eventManager:UnregisterForUpdate(moduleName .. "FlushMailLoot")
end

--- @param categoryFilter MailCategory
function I.PopulateMailSenderQueue(categoryFilter)
    S.g_mailLootQueue = {}
    S.g_mailSenderMap = {}
    local categoryBegin = categoryFilter ~= nil and categoryFilter or MAIL_CATEGORY_ITERATION_BEGIN
    local categoryEnd = categoryFilter ~= nil and categoryFilter or MAIL_CATEGORY_ITERATION_END
    for category = categoryBegin, categoryEnd do
        local numMailItems = GetNumMailItemsByCategory(category)
        for index = 1, numMailItems do
            local mailId = GetMailIdByIndex(category, index)
            if mailId then
                local mailTarget, hasCOD, numAttachments, attachedMoney = I.ResolveMailSender(mailId)
                if (numAttachments and numAttachments > 0) or (attachedMoney and attachedMoney > 0) then
                    if attachedMoney > 0 then
                        I.EnqueueMailLootEntry(mailId, mailTarget)
                    end
                    I.StoreMailSenderForMailId(mailId, mailTarget)
                    for _ = 1, (numAttachments or 0) do
                        S.g_mailItemSenderFifo[#S.g_mailItemSenderFifo + 1] = { mailId = mailId, sender = mailTarget }
                    end
                end
            end
        end
    end
end

--- Returns the next sender from the Take All queue, or "" if queue is empty (e.g. single mail open).
--- @return string
function ChatAnnouncements.GetNextMailSender()
    local entry = I.PopMailLootEntry()
    if entry and entry.sender then
        return entry.sender
    end
    return ""
end

--- @return string mailSender
--- @return string logPrefix
--- @return id64|nil mailId
function I.GetMailSenderForInventoryLoot()
    local mailSender = ""
    local mailId
    if #S.g_mailItemSenderFifo > 0 then
        local fifoEntry = table.remove(S.g_mailItemSenderFifo, 1)
        mailSender = fifoEntry.sender or ""
        mailId = fifoEntry.mailId
    elseif S.g_mailPendingItemSender ~= "" then
        mailSender = S.g_mailPendingItemSender
        S.g_mailPendingItemSender = ""
    else
        local entry = I.PopMailLootEntry()
        if entry then
            mailSender = entry.sender or ""
            mailId = entry.mailId
        end
    end
    if mailSender == "" and mailId and S.g_mailSenderMap[mailId] then
        mailSender = S.g_mailSenderMap[mailId]
    end
    if mailSender == "" and not S.g_mailBatchTakeAll then
        mailSender = S.g_mailTarget
    end
    local logPrefix = mailSender ~= "" and ChatAnnouncements.GetContextMessage("CurrencyMessageMailIn") or ChatAnnouncements.GetContextMessage("CurrencyMessageMailInNoName")
    return mailSender, logPrefix, mailId
end

--- @param category MailCategory
--- @param deleteOnClaim boolean
function I.OnPreTakeAllMailAttachmentsInCategory(category, deleteOnClaim)
    S.g_mailBatchTakeAll = true
    S.g_mailIsTakingMail = true
    I.TouchMailNotifySuppressWindow()
    S.g_mailPendingCurrencySender = ""
    S.g_mailPendingCurrencyMailId = nil
    S.g_mailPendingItemSender = ""
    S.g_mailItemSenderFifo = {}
    S.g_mailDelayedLootLines = {}
    S.g_mailLootLineSequence = 0
    eventManager:UnregisterForUpdate(moduleName .. "SendDelayedItems")
    -- Inventory updates usually run before EVENT_MAIL_TAKE_*_SUCCESS during category Take All.
    I.PopulateMailSenderQueue(category)
end

function ChatAnnouncements.InstallTakeAllMailHook()
    if ChatAnnouncements._takeAllMailHookInstalled then
        return
    end
    -- ZO_PreHook global API (EsoUI/Libraries/Utility/ZO_Hook.lua); must run before the C call applies loot.
    local hookedGlobal = ZO_PreHook("TakeAllMailAttachmentsInCategory", I.OnPreTakeAllMailAttachmentsInCategory)
    if not hookedGlobal and ESO_Dialogs["MAIL_CONFIRM_TAKE_ALL"] then
        local takeAllButton = ESO_Dialogs["MAIL_CONFIRM_TAKE_ALL"].buttons[1]
        if takeAllButton then
            ZO_PreHook(takeAllButton, "callback", function (dialog)
                local category = dialog.data.category
                I.OnPreTakeAllMailAttachmentsInCategory(category, MAIL_MANAGER:ShouldDeleteOnClaim())
            end)
        end
    end
    ChatAnnouncements._takeAllMailHookInstalled = true
end

--- @param eventId integer
--- @param mailId id64
function ChatAnnouncements.OnMailReadable(eventId, mailId)
    local senderDisplayName, senderCharacterName, _, _, _, fromSystem, fromCustomerService, _, _, _, codAmount = GetMailItemInfo(mailId)

    -- Use different color if the mail is from System (Hireling Mail, Rewards for the Worthy, etc)
    if fromSystem or fromCustomerService then
        S.g_mailTarget = ZO_GAME_REPRESENTATIVE_TEXT:Colorize(senderDisplayName)
    elseif senderDisplayName ~= "" and senderCharacterName ~= "" then
        local finalName = ChatAnnouncements.ResolveNameLink(senderCharacterName, senderDisplayName)
        S.g_mailTarget = ZO_SELECTED_TEXT:Colorize(finalName)
    else
        local finalName
        if senderDisplayName ~= "" then
            finalName = ChatAnnouncements.CreateDisplayNameLink(senderDisplayName, senderDisplayName)
        elseif senderCharacterName ~= "" then
            finalName = ChatAnnouncements.CreateCharacterLink(senderCharacterName)
        else
            finalName = ""
        end
        S.g_mailTarget = ZO_SELECTED_TEXT:Colorize(finalName)
    end

    S.g_mailCODPresent = (codAmount and codAmount > 0)
end

--- @param eventId integer
--- @param mailId id64
function ChatAnnouncements.OnMailTakeAttachedItem(eventId, mailId)
    S.g_mailIsTakingMail = true
    I.TouchMailNotifySuppressWindow()
    local mailTarget, hasCOD, numAttachments = I.ResolveMailSender(mailId)
    I.StoreMailSenderForMailId(mailId, mailTarget)
    S.g_mailCODPresent = hasCOD
    numAttachments = numAttachments or 0
    if not S.g_mailBatchTakeAll then
        if numAttachments < 1 then
            numAttachments = 1
        end
        for _ = 1, numAttachments do
            S.g_mailItemSenderFifo[#S.g_mailItemSenderFifo + 1] = { mailId = mailId, sender = mailTarget }
        end
    end
    if not S.g_mailBatchTakeAll then
        I.EnqueueMailLootEntry(mailId, mailTarget)
    end

    eventManager:RegisterForUpdate(moduleName .. "ClearMailTakingFlag", 200, function ()
                                       S.g_mailIsTakingMail = false
                                       if not S.g_mailBatchTakeAll then
                                           ChatAnnouncements.SendDelayedMailItems()
                                       end
                                   end, true)

    if not I.ShouldSkipMailReceivedDeletedNotifications() and (ChatAnnouncements.SV.Notify.NotificationMailSendCA or ChatAnnouncements.SV.Notify.NotificationMailSendAlert) then
        local mailString
        if hasCOD then
            mailString = mailReceivedCodText
        else
            mailString = mailReceivedText
        end
        if mailString then
            if ChatAnnouncements.SV.Notify.NotificationMailSendCA then
                ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = mailString, type = "NOTIFICATION", isSystem = true }
                ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
                eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
            end
            if ChatAnnouncements.SV.Notify.NotificationMailSendAlert then
                ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, mailString)
            end
        end
    end
end

--- @param eventId integer
--- @param mailId id64
function ChatAnnouncements.OnMailTakeAttachedMoney(eventId, mailId)
    S.g_mailIsTakingMail = true
    I.TouchMailNotifySuppressWindow()
    local mailTarget = I.ResolveMailSender(mailId)
    I.StoreMailSenderForMailId(mailId, mailTarget)
    S.g_mailPendingCurrencySender = mailTarget
    S.g_mailPendingCurrencyMailId = mailId
    if not S.g_mailBatchTakeAll then
        I.EnqueueMailLootEntry(mailId, mailTarget)
    end
    eventManager:RegisterForUpdate(moduleName .. "ClearMailTakingFlag", 200, function ()
                                       S.g_mailIsTakingMail = false
                                   end, true)
end

--- @param eventId integer
--- @param result integer
--- @param category MailCategory
--- @param headersRemoved boolean
function ChatAnnouncements.OnMailTakeAllResponse(eventId, result, category, headersRemoved)
    local function FinishMailTakeAllBatch()
        ChatAnnouncements.FlushMailDelayedLootLines()
        ChatAnnouncements.ResetMailSession(true)
    end
    ChatAnnouncements.FlushMailDelayedLootLines()
    eventManager:RegisterForUpdate(moduleName .. "FlushMailLoot", 75, FinishMailTakeAllBatch, true)
end

--- @param eventId integer
function ChatAnnouncements.OnMailInboxUpdate(eventId)
    -- Sender queue is built in OnMailOpenBox and OnPreTakeAllMailAttachmentsInCategory only.
end

--- @param eventId integer
--- @param attachmentSlot integer
function ChatAnnouncements.OnMailAttach(eventId, attachmentSlot)
    S.g_postageAmount = GetQueuedMailPostage()
    S.g_mailAmount = GetQueuedMoneyAttachment()
    local mailIndex = attachmentSlot
    local bagId, slotId, icon, stack = GetQueuedItemAttachmentInfo(attachmentSlot)
    local itemId = GetItemId(bagId, slotId)
    local itemLink = GetMailQueuedAttachmentLink(attachmentSlot, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
    local itemType = GetItemLinkItemType(itemLink)
    S.g_mailStacksOut[mailIndex] = { icon = icon, stack = stack, itemId = itemId, itemLink = itemLink, itemType = itemType }
end

-- Removes items from index if they are removed from the trade
--- @param eventId integer
--- @param attachmentSlot integer
function ChatAnnouncements.OnMailAttachRemove(eventId, attachmentSlot)
    S.g_postageAmount = GetQueuedMailPostage()
    S.g_mailAmount = GetQueuedMoneyAttachment()
    local mailIndex = attachmentSlot
    S.g_mailStacksOut[mailIndex] = nil
end

--- @param eventId integer
function ChatAnnouncements.OnMailOpenBox(eventId)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.LootMail then
        ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
        S.g_inventoryStacks = {}
        ChatAnnouncements.IndexInventory() -- Index Inventory
    end
    S.g_inMail = true
end

--- @param eventId integer
function ChatAnnouncements.OnMailCloseBox(eventId)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise then
        ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
    end
    if not (ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise) then
        S.g_inventoryStacks = {}
    end
    eventManager:UnregisterForUpdate(moduleName .. "SendDelayedMailItems")
    ChatAnnouncements.SendDelayedMailItems()
    ChatAnnouncements.FlushMailDelayedLootLines()
    ChatAnnouncements.ResetMailSession()
end

-- Sends results of the trade to the Item Log print function and clears variables so they are reset for next trade interactions

--- @param eventId integer
function ChatAnnouncements.OnMailSuccess(eventId)
    local formattedValue = ZO_CommaDelimitDecimalNumber(I.GetCarriedCurrencyAmount(1))
    local changeColor = ChatAnnouncements.SV.Currency.CurrencyContextColor and ColorizeColors.CurrencyDownColorize:ToHex() or ColorizeColors.CurrencyColorize:ToHex()
    local currencyTypeColor = ColorizeColors.CurrencyGoldColorize:ToHex()
    local currencyIcon = ChatAnnouncements.SV.Currency.CurrencyIcon and ("|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(CURT_MONEY) .. "|t") or ""
    local currencyTotal = ChatAnnouncements.SV.Currency.CurrencyGoldShowTotal
    local messageTotal = ChatAnnouncements.GetCurrencyMessageFormat("CurrencyMessageTotalGold")

    if S.g_postageAmount > 0 then
        local type = "LUIE_CURRENCY_POSTAGE"
        local changeType = ZO_CommaDelimitDecimalNumber(S.g_postageAmount)
        local currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat("CurrencyGoldName"), S.g_postageAmount)
        local messageChange = ChatAnnouncements.GetContextMessage("CurrencyMessagePostage")
        ChatAnnouncements.CurrencyPrinter(nil, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageChange, messageTotal, type)
    end

    if not S.g_mailCODPresent and S.g_mailAmount > 0 then
        local type = "LUIE_CURRENCY_MAIL"
        local changeType = ZO_CommaDelimitDecimalNumber(S.g_mailAmount)
        local currencyName = zo_strformat(ChatAnnouncements.GetCurrencyDisplayNameFormat("CurrencyGoldName"), S.g_mailAmount)
        local messageChange = S.g_mailTarget ~= "" and ChatAnnouncements.GetContextMessage("CurrencyMessageMailOut") or ChatAnnouncements.GetContextMessage("CurrencyMessageMailOutNoName")
        ChatAnnouncements.CurrencyPrinter(nil, formattedValue, changeColor, changeType, currencyTypeColor, currencyIcon, currencyName, currencyTotal, messageChange, messageTotal, type)
    end

    if ChatAnnouncements.SV.Notify.NotificationMailSendCA or ChatAnnouncements.SV.Notify.NotificationMailSendAlert then
        local mailString
        if not S.g_mailCODPresent then
            mailString = S.g_mailCOD > 1 and mailSentCodText or mailSentText
        end
        if mailString then
            if ChatAnnouncements.SV.Notify.NotificationMailSendCA then
                ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = mailString, type = "NOTIFICATION", isSystem = true }
                ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
                eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
            end
            if ChatAnnouncements.SV.Notify.NotificationMailSendAlert then
                ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, mailString)
            end
        end
    end

    if ChatAnnouncements.SV.Inventory.LootMail then
        for mailIndex = 1, 6 do
            local item = S.g_mailStacksOut[mailIndex]
            if item ~= nil then
                local gainOrLoss = ChatAnnouncements.SV.Currency.CurrencyContextColor and 2 or 4
                local logPrefix = S.g_mailTarget ~= "" and ChatAnnouncements.GetContextMessage("CurrencyMessageMailOut") or ChatAnnouncements.GetContextMessage("CurrencyMessageMailOutNoName")
                ChatAnnouncements.ItemCounterDelayOut(item.icon, item.stack, item.itemType, item.itemId, item.itemLink, S.g_mailTarget, logPrefix, gainOrLoss, false)
            end
        end
    end

    S.g_mailCODPresent = false
    S.g_mailCOD = 0
    S.g_postageAmount = 0
    S.g_mailAmount = 0
    S.g_mailStacksOut = {}
end

-- Helper function to return color (without |c prefix) according to current percentage
--- @param pct number
--- @return string
function I.AchievementPctToColor(pct)
    return pct == 1 and "71DE73" or pct < 0.33 and "F27C7C" or pct < 0.66 and "EDE858" or "CCF048"
end

--- @param achievementId integer
--- @return luaindex|nil topLevelIndex
--- @return luaindex|nil categoryIndex
--- @return luaindex|nil achievementIndex
function I.GetCategoryInfoFromAchievementIdDetailed(achievementId)
    local topLevelIndex, categoryIndex, achievementIndex = GetCategoryInfoFromAchievementId(achievementId)
    if topLevelIndex then
        return topLevelIndex, categoryIndex, achievementIndex
    end

    -- Some achievements cannot find their category id properly, so try
    -- walking the achievement chain and look for one that has a category id.
    local tryAchievementId = GetFirstAchievementInLine(achievementId)
    while tryAchievementId ~= 0 do
        topLevelIndex, categoryIndex, achievementIndex = GetCategoryInfoFromAchievementId(tryAchievementId)
        if topLevelIndex then
            return topLevelIndex, categoryIndex, achievementIndex
        end
        tryAchievementId = GetNextAchievementInLine(tryAchievementId)
    end

    return nil, nil, nil
end

--- @param eventId integer
--- @param id integer
function ChatAnnouncements.OnAchievementUpdated(eventId, id)
    local topLevelIndex, categoryIndex, achievementIndex = I.GetCategoryInfoFromAchievementIdDetailed(id)
    -- Bail out if this achievement comes from unwanted category
    if ChatAnnouncements.SV.Achievement.AchievementCategoryIgnore[topLevelIndex] then
        return
    end

    if ChatAnnouncements.SV.Achievement.AchievementUpdateCA or ChatAnnouncements.SV.Achievement.AchievementUpdateAlert then
        local totalCmp = 0
        local totalReq = 0
        local showInfo = false

        local numCriteria = GetAchievementNumCriteria(id)
        local cmpInfo = {}
        for i = 1, numCriteria do
            local name, numCompleted, numRequired = GetAchievementCriterion(id, i)

            table_insert(cmpInfo, { zo_strformat(name), numCompleted, numRequired })

            -- Collect the numbers to calculate the correct percentage
            totalCmp = totalCmp + numCompleted
            totalReq = totalReq + numRequired

            -- Show the achievement on every special achievement because it's a rare event
            if numRequired == 1 and numCompleted == 1 then
                showInfo = true
            end
        end

        -- TODO: Resume debug later
        -- d(totalCmp)
        -- d(totalReq)
        -- d(showInfo)

        if not showInfo then
            -- If the progress is 100%, return (sometimes happens)
            if totalCmp == totalReq then
                return
            end

            -- This is the first progress step, show every time
            if totalCmp == 1 or (ChatAnnouncements.SV.Achievement.AchievementStep == 0) then
                showInfo = true
            else
                -- Achievement step hit
                local percentage = zo_floor(100 / totalReq * totalCmp)

                if percentage > 0 and percentage % ChatAnnouncements.SV.Achievement.AchievementStep == 0 and S.g_achievementLastPercentage[id] ~= percentage then
                    showInfo = true
                    S.g_achievementLastPercentage[id] = percentage
                end
            end
        end

        -- Bail out here if this achievement update event is not going to be printed to chat
        if not showInfo then
            return
        end

        local link = zo_strformat(GetAchievementLink(id, B.linkBrackets[ChatAnnouncements.SV.BracketOptionAchievement]))
        local name = zo_strformat(GetAchievementNameFromLink(link))

        if ChatAnnouncements.SV.Achievement.AchievementUpdateCA then
            local catName = GetAchievementCategoryInfo(topLevelIndex)
            local subcatName = categoryIndex ~= nil and GetAchievementSubCategoryInfo(topLevelIndex, categoryIndex) or journalProgressCategoryGeneralText
            local _, _, _, icon = GetAchievementInfo(id)
            icon = ChatAnnouncements.SV.Achievement.AchievementIcon and ("|t16:16:" .. icon .. "|t ") or ""

            -- Build string parts without using string_format on pre-formatted strings
            local stringpart1 = ColorizeColors.AchievementColorize1:Colorize(
                B.bracket1[ChatAnnouncements.SV.Achievement.AchievementBracketOptions] ..
                ChatAnnouncements.GetModuleMessageFormat("Achievement", "AchievementProgressMsg") ..
                B.bracket2[ChatAnnouncements.SV.Achievement.AchievementBracketOptions] .. " " ..
                icon .. link
            )

            local stringpart2 = ChatAnnouncements.SV.Achievement.AchievementColorProgress and
                ColorizeColors.AchievementColorize2:Colorize(" (") ..
                "|c" .. I.AchievementPctToColor(totalCmp / totalReq) .. zo_floor(100 * totalCmp / totalReq) .. "%|r" ..
                ColorizeColors.AchievementColorize2:Colorize(")") or
                ColorizeColors.AchievementColorize2:Colorize(" (" .. zo_floor(100 * totalCmp / totalReq) .. "%)")

            local stringpart3 = ""
            if ChatAnnouncements.SV.Achievement.AchievementCategory then
                stringpart3 = ColorizeColors.AchievementColorize2:Colorize(
                    " " .. B.bracket3[ChatAnnouncements.SV.Achievement.AchievementCatBracketOptions] ..
                    catName ..
                    (ChatAnnouncements.SV.Achievement.AchievementSubcategory and (" - " .. subcatName) or "") ..
                    B.bracket4[ChatAnnouncements.SV.Achievement.AchievementCatBracketOptions]
                )
            end

            -- Prepare details information
            local stringpart4 = ""
            if ChatAnnouncements.SV.Achievement.AchievementDetails then
                -- Skyshards needs separate treatment otherwise text become too long
                -- We also put this short information for achievements that has too many subitems
                if topLevelIndex == 9 or #cmpInfo > 12 then
                    stringpart4 = ChatAnnouncements.SV.Achievement.AchievementColorProgress and
                        ColorizeColors.AchievementColorize2:Colorize(" (") ..
                        "|c" .. I.AchievementPctToColor(totalCmp / totalReq) .. totalCmp .. "|r" ..
                        ColorizeColors.AchievementColorize2:Colorize("/") ..
                        "|c71DE73" .. totalReq .. "|r" ..
                        ColorizeColors.AchievementColorize2:Colorize(")") or
                        ColorizeColors.AchievementColorize2:Colorize(" (" .. totalCmp .. "/" .. totalReq .. ")")
                else
                    for i = 1, #cmpInfo do
                        if cmpInfo[i][3] == 1 then
                            cmpInfo[i] = "|c" .. I.AchievementPctToColor(cmpInfo[i][2]) .. cmpInfo[i][1] .. "|r"
                        else
                            local pct = cmpInfo[i][2] / cmpInfo[i][3]
                            cmpInfo[i] = ColorizeColors.AchievementColorize2:Colorize(cmpInfo[i][1] .. " (") ..
                                "|c" .. I.AchievementPctToColor(pct) .. cmpInfo[i][2] .. "|r" ..
                                ColorizeColors.AchievementColorize2:Colorize("/") ..
                                "|c71DE73" .. cmpInfo[i][3] .. "|r" ..
                                ColorizeColors.AchievementColorize2:Colorize(")")
                        end
                    end
                    stringpart4 = table_concat(cmpInfo, ColorizeColors.AchievementColorize2:Colorize(", "))
                end
            end

            -- Concatenate final string without using string_format
            local finalString = stringpart1 .. stringpart2 .. stringpart3 .. stringpart4
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = finalString, type = "ACHIEVEMENT" }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end

        if ChatAnnouncements.SV.Achievement.AchievementUpdateAlert then
            local alertMessage = zo_strformat("<<1>>: <<2>>", ChatAnnouncements.GetModuleMessageFormat("Achievement", "AchievementProgressMsg"), name)
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alertMessage)
        end
    end
end

--- @param index luaindex
--- @param timedActivityEncodedId id64|nil Event or tracked encoded id when index lookup may be stale
--- @return string
function I.GetTimedActivityProgressAnnounceKey(index, timedActivityEncodedId)
    if timedActivityEncodedId ~= nil then
        return string_format("e:%s", Id64ToString(timedActivityEncodedId))
    end
    local encodedId = GetTimedActivityEncodedId(index)
    if encodedId ~= nil then
        return string_format("e:%s", Id64ToString(encodedId))
    end
    local activityId = GetTimedActivityId(index)
    if activityId and activityId > 0 then
        return string_format("id:%i", activityId)
    end
    return string_format("i:%i", index)
end

--- Suppress duplicate chat/alert for the same challenge slot at the same progress (2 game events --> 2 lines, not 4).
--- @param index luaindex
--- @param currentProgress integer
--- @param timedActivityEncodedId id64|nil
--- @return boolean suppress
function I.ShouldSuppressTimedActivityProgressAnnounce(index, currentProgress, timedActivityEncodedId)
    local key = I.GetTimedActivityProgressAnnounceKey(index, timedActivityEncodedId)
    local nowMs = GetFrameTimeMilliseconds()
    local last = S.g_lastTimedActivityProgressAnnounce[key]
    if last and last.progress == currentProgress and (nowMs - last.timeMs) < TIMED_ACTIVITY_PROGRESS_ANNOUNCE_DEDUPE_MS then
        return true
    end
    return false
end

--- @param index luaindex
--- @param currentProgress integer
--- @param timedActivityEncodedId id64|nil
function I.RecordTimedActivityProgressAnnounce(index, currentProgress, timedActivityEncodedId)
    local key = I.GetTimedActivityProgressAnnounceKey(index, timedActivityEncodedId)
    S.g_lastTimedActivityProgressAnnounce[key] =
    {
        progress = currentProgress,
        timeMs = GetFrameTimeMilliseconds(),
    }
end

--- @param message string
--- @param encodedIdKey string|nil Same-slot key from GetTimedActivityProgressAnnounceKey; skips duplicate queue rows for one print batch
function I.QueueTimedActivityChatMessage(message, encodedIdKey)
    for i = 1, ChatAnnouncements.QueuedMessagesCounter - 1 do
        local queued = ChatAnnouncements.QueuedMessages[i]
        if queued and queued.type == "MESSAGE" then
            if queued.message == message then
                return
            end
            if encodedIdKey and queued.timedActivityAnnounceKey == encodedIdKey and queued.message == message then
                return
            end
        end
    end
    ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] =
    {
        message = message,
        type = "MESSAGE",
        timedActivityAnnounceKey = encodedIdKey,
    }
    ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
    eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
end

--- @param index luaindex
--- @param currentProgress integer
--- @param maxProgress integer
--- @param chatEnabled boolean
--- @param alertEnabled boolean
--- @param timedActivityEncodedId id64|nil
function I.AnnounceTimedActivityProgress(index, currentProgress, maxProgress, chatEnabled, alertEnabled, timedActivityEncodedId)
    if I.ShouldSuppressTimedActivityProgressAnnounce(index, currentProgress, timedActivityEncodedId) then
        return
    end
    I.RecordTimedActivityProgressAnnounce(index, currentProgress, timedActivityEncodedId)
    local announceKey = I.GetTimedActivityProgressAnnounceKey(index, timedActivityEncodedId)
    if chatEnabled then
        local message = I.BuildTimedActivityMessage(index, currentProgress, maxProgress)
        I.QueueTimedActivityChatMessage(message, announceKey)
    end
    if alertEnabled then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, I.BuildTimedActivityMessage(index, currentProgress, maxProgress, true))
    end
end

--- Claimed suffix for challenges (matches Timed Activities UI when total claimable > 0).
--- @param index luaindex
--- @param forAlert boolean|nil
--- @return string suffix Empty when infinitely repeatable (total claimable == 0)
function I.BuildTimedActivityClaimedSuffix(index, forAlert)
    local totalClaimable = GetTimedActivityTotalNumTimesClaimable(index)
    if totalClaimable <= 0 then
        return ""
    end
    local numClaimed = GetTimedActivityNumTimesClaimed(index)
    local formatStr = timedActivityClaimedProgressText:gsub("|c%x%x%x%x%x%x", ""):gsub("|r", "")
    local claimedProgress = zo_strformat(formatStr, numClaimed, totalClaimable)
    if forAlert then
        return string_format(" |cAAAAAA[%s]|r", claimedProgress)
    end
    return " [" .. claimedProgress .. "]"
end

--- @param index luaindex
--- @param currentProgress integer|nil
--- @param maxProgress integer|nil
--- @param forAlert boolean|nil
--- @return string
function I.BuildTimedActivityMessage(index, currentProgress, maxProgress, forAlert)
    local name = GetTimedActivityName(index)
    local activityType = GetTimedActivityType(index)
    currentProgress = currentProgress or GetTimedActivityProgress(index)
    maxProgress = maxProgress or GetTimedActivityMaxProgress(index)
    local progress = string_format("%i / %i", currentProgress, maxProgress)
    local claimedSuffix = I.BuildTimedActivityClaimedSuffix(index, forAlert)
    local typeName
    if activityType == TIMED_ACTIVITY_TYPE_DAILY then
        typeName = timedactivitytype0Text
    elseif activityType == TIMED_ACTIVITY_TYPE_WEEKLY then
        typeName = timedactivitytype1Text
    elseif activityType == TIMED_ACTIVITY_TYPE_SEASONAL then
        typeName = timedactivitytype2Text or "Seasonal"
    else
        typeName = tostring(activityType)
    end
    local challengeHeader = string_format("[%s]", zo_strformat(timedActivitiesTypeHeaderFormat, typeName))
    local bracketOpt = ChatAnnouncements.SV.BracketOptionItem or 1
    local formattedName = (bracketOpt == 1) and name or ("[" .. name .. "]")
    if forAlert then
        local headerColor = "71DE73"
        local nameColor = "FFFF00"
        local progressColor = "FFFFFF"
        return string_format("|c%s%s|r |c%s%s|r: |c%s%s|r%s", headerColor, challengeHeader, nameColor, formattedName, progressColor, progress, claimedSuffix)
    end
    return string_format("%s %s: %s%s", challengeHeader, formattedName, progress, claimedSuffix)
end

--- - *EVENT_TIMED_ACTIVITY_TRACKING_UPDATED* (P49)
--- @param eventId number
--- @param timedActivityEncodedId id64
function ChatAnnouncements.OnTimedActivityTrackingUpdated(eventId, timedActivityEncodedId)
    if not IsTimedActivitySystemAvailable() then return end
    if not (ChatAnnouncements.SV.Notify.TimedActivityCA or ChatAnnouncements.SV.Notify.TimedActivityAlert) then return end
    local index, trackedEncodedId = GetTrackedTimedActivityInfo()
    if index == nil or trackedEncodedId ~= timedActivityEncodedId then return end
    -- Progress handler owns kill/update lines when its chat or alert toggles are on.
    if ChatAnnouncements.SV.Notify.TimedActivityProgressCA or ChatAnnouncements.SV.Notify.TimedActivityProgressAlert then
        return
    end
    local currentProgress = GetTimedActivityProgress(index)
    local maxProgress = GetTimedActivityMaxProgress(index)
    I.AnnounceTimedActivityProgress(
        index,
        currentProgress,
        maxProgress,
        ChatAnnouncements.SV.Notify.TimedActivityCA,
        ChatAnnouncements.SV.Notify.TimedActivityAlert,
        timedActivityEncodedId
    )
end

--- - *EVENT_TIMED_ACTIVITY_PROGRESS_UPDATED*
--- @param eventId number
--- @param index luaindex
--- @param previousProgress integer
--- @param currentProgress integer
--- @param complete boolean
function ChatAnnouncements.OnTimedActivityProgressUpdated(eventId, index, previousProgress, currentProgress, complete)
    if not IsTimedActivitySystemAvailable() then return end
    if not (ChatAnnouncements.SV.Notify.TimedActivityProgressCA or ChatAnnouncements.SV.Notify.TimedActivityProgressAlert) then return end
    local scope = ChatAnnouncements.SV.Notify.TimedActivityProgressScope or "all"
    if scope == "tracked" then
        local trackedIndex = GetTrackedTimedActivityInfo()
        if trackedIndex == nil or trackedIndex ~= index then return end
    end
    local numActivities = GetNumTimedActivities()
    if index < 1 or index > numActivities then return end
    local maxProgress = GetTimedActivityMaxProgress(index)
    local freq = ChatAnnouncements.SV.Notify.TimedActivityProgressFrequency or "complete"
    if freq == "complete" and not complete then return end
    if freq == "milestone" then
        if maxProgress <= 0 then return end
        local pctPrev = (previousProgress / maxProgress) * 100
        local pctCur = (currentProgress / maxProgress) * 100
        local atMilestone = false
        for _, m in ipairs({ 25, 50, 75, 100 }) do
            if pctPrev < m and pctCur >= m then
                atMilestone = true
                break
            end
        end
        if not atMilestone then return end
    end
    I.AnnounceTimedActivityProgress(
        index,
        currentProgress,
        maxProgress,
        ChatAnnouncements.SV.Notify.TimedActivityProgressCA,
        ChatAnnouncements.SV.Notify.TimedActivityProgressAlert
    )
end

function ChatAnnouncements.OnTimedActivitiesRerollPriceReset()
    if not IsTimedActivitySystemAvailable() then
        return
    end
    if not (ChatAnnouncements.SV.Notify.TimedActivityCA or ChatAnnouncements.SV.Notify.TimedActivityAlert) then
        return
    end
    local goldCost = GetGoldCostOfNextTimedActivityReroll()
    local message
    if goldCost and goldCost > 0 then
        message = zo_strformat(timedActivityRerollGoldResetFormat, ZO_CommaDelimitDecimalNumber(goldCost))
    else
        message = timedActivityRerollGoldResetMinText
    end
    if message == nil or message == "" then
        return
    end
    if ChatAnnouncements.SV.Notify.TimedActivityCA then
        I.QueueTimedActivityChatMessage(message)
    end
    if ChatAnnouncements.SV.Notify.TimedActivityAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
    end
end

function ChatAnnouncements.OnTamrielTomesEndOfSeasonRecapAvailable()
    if not HasTamrielTomesEndOfSeasonRecap() then
        return
    end
    if not (ChatAnnouncements.SV.Notify.TimedActivityCA or ChatAnnouncements.SV.Notify.TimedActivityAlert) then
        return
    end
    local message = tamrielTomesSeasonEndDialogTitleText
    if ChatAnnouncements.SV.Notify.TimedActivityCA then
        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "NOTIFICATION", isSystem = true }
        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
        eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
    end
    if ChatAnnouncements.SV.Notify.TimedActivityAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
    end
end

--- - *EVENT_PROMOTIONAL_EVENTS_ACTIVITY_PROGRESS_UPDATED*
--- @param eventId integer
--- @param campaignKey id64
--- @param activityIndex luaindex
--- @param previousProgress integer
--- @param newProgress integer
--- @param rewardFlags PromotionalEventRewardFlags
function ChatAnnouncements.OnPromotionalEventsActivityProgressUpdated(eventId, campaignKey, activityIndex, previousProgress, newProgress, rewardFlags)
    if ChatAnnouncements.SV.Notify.PromotionalEventsActivityCA or ChatAnnouncements.SV.Notify.PromotionalEventsActivityAlert then
        local activityId, displayName, description, completionThreshold, rewardId, rewardQuantity = GetPromotionalEventCampaignActivityInfo(campaignKey, activityIndex)
        local progress = string_format("%i / %i", newProgress, completionThreshold)
        local iconString = zo_iconTextFormat("EsoUI/Art/LFG/LFG_indexIcon_PromotionalEvents_up.dds", 16, 16, promotionalEventTrackerHeaderText, true, true)
        local message = string_format("[%s] %s: %s", iconString, displayName, progress)

        if ChatAnnouncements.SV.Notify.PromotionalEventsActivityCA then
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] =
            {
                message = message,
                type = "MESSAGE",
                activityId = activityId,
                rewardId = rewardId,
                rewardQuantity = rewardQuantity
            }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end

        if ChatAnnouncements.SV.Notify.PromotionalEventsActivityAlert then
            local header = promotionalEventTrackerHeaderText
            local alertMessage = string_format("|c71DE73[%s]|r |cFFFF00%s|r: |cFFFFFF%s|r", header, displayName, progress)
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alertMessage)
        end
    end
end

-- Currency CA toggles keyed by CURT_* (same names as OnCurrencyUpdate).
local PROMOTIONAL_EVENT_CURRENCY_CHANGE_ENABLED_KEYS =
{
    [CURT_MONEY] = "CurrencyGoldChange",
    [CURT_ALLIANCE_POINTS] = "CurrencyAPShowChange",
    [CURT_TELVAR_STONES] = "CurrencyTVChange",
    [CURT_WRIT_VOUCHERS] = "CurrencyWVChange",
    [CURT_STYLE_STONES] = "CurrencyOutfitTokenChange",
    [CURT_TRANSMUTE_CRYSTALS] = "CurrencyTransmuteChange",
    [CURT_UNDAUNTED_KEYS] = "CurrencyUndauntedChange",
    [CURT_UNDAUNTED_CRESTS] = "CurrencyUndauntedCrestsChange",
    [CURT_CROWNS] = "CurrencyCrownsChange",
    [CURT_CROWN_GEMS] = "CurrencyCrownGemsChange",
    [CURT_ARCHIVAL_FORTUNES] = "CurrencyEndlessChange",
    [CURT_SEALS] = "CurrencySealsChange",
    [CURT_TRADE_BARS] = "CurrencyTradeBarsChange",
    [CURT_TOME_POINTS] = "CurrencyTomePointsChange",
    [CURT_TOME_POINT_CACHES] = "CurrencyTomePointCachesChange",
    [CURT_TOME_TOKENS] = "CurrencyTomeTokensChange",
    [CURT_TOME_CHALLENGE_REROLLS] = "CurrencyTomeChallengeRerollsChange",
    [CURT_IMPERIAL_FRAGMENTS] = "CurrencyImperialFragmentsChange",
}

local function QueuePromotionalEventClaimMessage(rewardText)
    local headerText = promotionalEventRewardClaimedAnnouncementText
    local formattedMessage = zo_strformat("<<1>>: <<2>>", headerText, rewardText)
    ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = formattedMessage, type = "DISPLAY" }
    ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
    eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
end

local function GetPromotionalEventLootIconMarkup(iconPath)
    if ChatAnnouncements.SV.Inventory.LootIcons then
        return "|t16:16:" .. iconPath .. "|t "
    end
    return ""
end

local function GetPromotionalEventQuantityPrefix(quantity)
    if quantity > 1 then
        return "|cFFFFFFx" .. quantity .. "|r "
    end
    return ""
end

local function IsPromotionalEventCurrencyAnnouncementEnabled(currencyType)
    local enabledKey = PROMOTIONAL_EVENT_CURRENCY_CHANGE_ENABLED_KEYS[currencyType]
    if not enabledKey then
        return false
    end
    return ChatAnnouncements.SV.Currency[enabledKey]
end

local function GetPromotionalEventClaimedRewardText(claimedReward)
    local rewardType = claimedReward:GetRewardType()
    local rewardId = claimedReward:GetRewardId()
    local quantity = claimedReward:GetQuantity()

    if rewardType == REWARD_ENTRY_TYPE_CHOICE then
        local choiceId = S.g_pendingPromotionalEventChoiceId
        S.g_pendingPromotionalEventChoiceId = nil
        if not choiceId then
            return nil
        end
        return GetPromotionalEventClaimedRewardText(REWARDS_MANAGER:GetInfoForReward(choiceId, quantity))
    end

    if rewardType == REWARD_ENTRY_TYPE_REWARD_LIST then
        local listRewards = REWARDS_MANAGER:GetAllRewardInfoForRewardList(GetRewardListIdFromReward(rewardId))
        for listIndex = 1, #listRewards do
            local listRewardText = GetPromotionalEventClaimedRewardText(listRewards[listIndex])
            if listRewardText then
                QueuePromotionalEventClaimMessage(listRewardText)
            end
        end
        return nil
    end

    if rewardType == REWARD_ENTRY_TYPE_LOOT_CRATE then
        if not ChatAnnouncements.SV.Inventory.Loot then
            return nil
        end
        local crateId = GetCrownCrateRewardCrateId(rewardId)
        local crateName = zo_strformat(tooltipItemNameFormat, GetCrownCrateName(crateId))
        local formattedName = B.linkBracket1[ChatAnnouncements.SV.BracketOptionItem] .. crateName .. B.linkBracket2[ChatAnnouncements.SV.BracketOptionItem]
        return GetPromotionalEventLootIconMarkup(GetCrownCrateIcon(crateId)) .. GetPromotionalEventQuantityPrefix(quantity) .. formattedName
    end

    if rewardType == REWARD_ENTRY_TYPE_ITEM then
        if not ChatAnnouncements.SV.Inventory.Loot then
            return nil
        end
        local itemLink = GetItemRewardItemLink(rewardId, quantity, claimedReward:GetDisplayFlags(), B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        return GetPromotionalEventLootIconMarkup(GetItemLinkIcon(itemLink)) .. GetPromotionalEventQuantityPrefix(quantity) .. itemLink
    end

    if rewardType == REWARD_ENTRY_TYPE_COLLECTIBLE then
        if not ChatAnnouncements.SV.Collectibles.CollectibleCA then
            return nil
        end
        local collectibleId = GetCollectibleRewardCollectibleId(rewardId)
        local collectibleLink = GetCollectibleLink(collectibleId, B.linkBrackets[ChatAnnouncements.SV.BracketOptionCollectible])
        local iconMarkup = ""
        if ChatAnnouncements.SV.Collectibles.CollectibleIcon then
            iconMarkup = "|t16:16:" .. GetCollectibleIcon(collectibleId) .. "|t "
        end
        return iconMarkup .. collectibleLink
    end

    if rewardType == REWARD_ENTRY_TYPE_ADD_CURRENCY then
        local currencyType = claimedReward:GetCurrencyType()
        if not IsPromotionalEventCurrencyAnnouncementEnabled(currencyType) then
            return nil
        end
        local iconMarkup = ""
        if ChatAnnouncements.SV.Currency.CurrencyIcon then
            iconMarkup = "|t16:16:" .. ZO_Currency_GetPlatformCurrencyIcon(currencyType) .. "|t "
        end
        local formattedAmount = ZO_CommaDelimitDecimalNumber(quantity)
        local currencyName = zo_strformat(currencyNameFormatFormat, GetCurrencyName(currencyType, quantity ~= 1, false))
        return iconMarkup .. formattedAmount .. " " .. currencyName
    end

    if rewardType == REWARD_ENTRY_TYPE_EXPERIENCE or rewardType == REWARD_ENTRY_TYPE_SKILL_LINE_EXPERIENCE or rewardType == REWARD_ENTRY_TYPE_ACTIVE_COMPANION_EXPERIENCE then
        if not ChatAnnouncements.SV.XP.Experience then
            return nil
        end
        local formattedName = claimedReward:GetFormattedNameWithStack() or claimedReward:GetFormattedName()
        return GetPromotionalEventLootIconMarkup(claimedReward:GetKeyboardIcon()) .. formattedName
    end

    if not ChatAnnouncements.SV.Inventory.Loot then
        return nil
    end

    local formattedName = claimedReward:GetFormattedNameWithStack() or claimedReward:GetFormattedName()
    return GetPromotionalEventLootIconMarkup(claimedReward:GetKeyboardIcon()) .. formattedName
end

function ChatAnnouncements.PrintPromotionalEventClaimedReward(claimedReward)
    local rewardText = GetPromotionalEventClaimedRewardText(claimedReward)
    if rewardText then
        QueuePromotionalEventClaimMessage(rewardText)
    end
end

function ChatAnnouncements.OnPromotionalEventsRewardsClaimed(_campaignData, rewards, _hasCapstoneReward)
    -- Internal UI fires RewardsClaimed with campaignData only (PromotionalEvent_Manager.lua).
    if not rewards then
        return
    end
    for rewardIndex = 1, #rewards do
        local rewardableEventData = rewards[rewardIndex].rewardableEventData
        local claimedReward = rewardableEventData:GetRewardData()
        local _, wasFallbackClaimed = rewardableEventData:IsRewardClaimed()
        if wasFallbackClaimed then
            claimedReward = claimedReward:GetFallbackRewardData()
        end
        ChatAnnouncements.PrintPromotionalEventClaimedReward(claimedReward)
    end
    S.g_pendingPromotionalEventChoiceId = nil
end

function ChatAnnouncements.RegisterPromotionalEventClaimHooks()
    if ChatAnnouncements._promotionalEventClaimHooksInstalled then
        return
    end

    -- Capture the chosen reward id when TryClaimReward runs so RewardsClaimed can
    -- resolve REWARD_ENTRY_TYPE_CHOICE (keyboard/gamepad pass currentSelectedChoice.rewardId).
    local function SavePromotionalEventChoiceId(_, rewardChoiceId)
        if rewardChoiceId then
            S.g_pendingPromotionalEventChoiceId = rewardChoiceId
        end
    end

    ZO_PreHook(ZO_PromotionalEventActivityData, "TryClaimReward", SavePromotionalEventChoiceId)
    ZO_PreHook(ZO_PromotionalEventMilestoneData, "TryClaimReward", SavePromotionalEventChoiceId)
    ZO_PreHook(ZO_PromotionalEventCampaignData, "TryClaimReward", SavePromotionalEventChoiceId)

    PROMOTIONAL_EVENT_MANAGER:RegisterCallback("RewardsClaimed", ChatAnnouncements.OnPromotionalEventsRewardsClaimed)
    ChatAnnouncements._promotionalEventClaimHooksInstalled = true
end

--- - *EVENT_CRAFTED_ABILITY_LOCK_STATE_CHANGED*
--- @param eventId integer
--- @param craftedAbilityDefId integer
--- @param isUnlocked boolean
--- @param isFromInit boolean
function ChatAnnouncements.OnCraftedAbilityLockStateChanged(eventId, craftedAbilityDefId, isUnlocked, isFromInit)
    -- Only show messages for new unlocks, not initial loading
    if isFromInit then return end

    if ChatAnnouncements.SV.Notify.CraftedAbilityCA or ChatAnnouncements.SV.Notify.CraftedAbilityAlert then
        local abilityName = GetCraftedAbilityDisplayName(craftedAbilityDefId)
        -- Get the ability icon
        local icon = GetCraftedAbilityIcon(craftedAbilityDefId)
        local iconString = icon and ("|t16:16:" .. icon .. "|t ") or ""

        -- Color formatting
        local nameColor = "FFFF00"  -- Yellow for the name
        local stateColor = "71DE73" -- Green for unlocked state

        local message = string_format("|c%s%s|r: %s|c%s%s|r",
                                      stateColor, craftedAbilityUnlockedAnnounceTitleText,
                                      iconString,
                                      nameColor, abilityName)

        if ChatAnnouncements.SV.Notify.CraftedAbilityCA then
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] =
            {
                message = message,
                type = "SKILL",
                abilityDefId = craftedAbilityDefId,
                isUnlocked = isUnlocked
            }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end

        if ChatAnnouncements.SV.Notify.CraftedAbilityAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
        end
    end
end

--- - *EVENT_CRAFTED_ABILITY_SCRIPT_LOCK_STATE_CHANGED*
--- @param eventId integer
--- @param craftedAbilityScriptDefId integer
--- @param isUnlocked boolean
function ChatAnnouncements.OnCraftedAbilityScriptLockStateChanged(eventId, craftedAbilityScriptDefId, isUnlocked)
    -- For scripts, we should only show messages when they're newly unlocked
    if not isUnlocked then return end

    if ChatAnnouncements.SV.Notify.CraftedAbilityScriptCA or ChatAnnouncements.SV.Notify.CraftedAbilityScriptAlert then
        local scriptName = GetCraftedAbilityScriptDisplayName(craftedAbilityScriptDefId)
        -- Get the script icon
        local icon = GetCraftedAbilityScriptIcon(craftedAbilityScriptDefId)
        local iconString = icon and ("|t16:16:" .. icon .. "|t ") or ""

        -- Color formatting
        local nameColor = "FFFF00"  -- Yellow for the name
        local stateColor = "71DE73" -- Green for unlocked state

        local message = string_format("|c%s%s|r: %s|c%s%s|r",
                                      stateColor, craftedAbilityScriptUnlockedAnnounceTitleText,
                                      iconString,
                                      nameColor, scriptName)

        if ChatAnnouncements.SV.Notify.CraftedAbilityScriptCA then
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] =
            {
                message = message,
                type = "SKILL",
                scriptDefId = craftedAbilityScriptDefId,
                isUnlocked = isUnlocked
            }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end

        if ChatAnnouncements.SV.Notify.CraftedAbilityScriptAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
        end
    end
end

--- @param eventId integer
--- @param numEligibleSlotsTransferred integer
--- @param numEligibleSlots integer
function ChatAnnouncements.OnFurnitureItemsTransferredToVault(eventId, numEligibleSlotsTransferred, numEligibleSlots)
    if not ChatAnnouncements.SV.Inventory.LootBank or numEligibleSlotsTransferred == 0 then
        return
    end
    local msg
    if numEligibleSlotsTransferred == numEligibleSlots then
        msg = zo_strformat(furnitureVaultStowedAllItemsFormat, numEligibleSlotsTransferred)
    else
        msg = zo_strformat(furnitureVaultStowedItemsFormat, numEligibleSlotsTransferred, numEligibleSlots)
    end
    ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = msg, type = "MESSAGE" }
    ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
    eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
end

function ChatAnnouncements.IndexInventory()
    -- d("Debug - Inventory Indexed!")
    S.g_inventoryStacks = {}
    local bagsize = GetBagSize(BAG_BACKPACK)

    for i = 0, bagsize do
        local icon, stack = GetItemInfo(BAG_BACKPACK, i)
        local itemType = GetItemType(BAG_BACKPACK, i)
        local itemId = GetItemId(BAG_BACKPACK, i)
        local itemLink = GetItemLink(BAG_BACKPACK, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        if itemLink ~= "" then
            S.g_inventoryStacks[i] = I.MakeStackEntry(BAG_BACKPACK, i, icon, stack, itemId, itemType, itemLink)
        end
    end
end

function ChatAnnouncements.IndexEquipped()
    -- d("Debug - Equipped Items Indexed!")
    S.g_equippedStacks = {}
    local bagsize = GetBagSize(BAG_WORN)

    for i = 0, bagsize do
        local icon, stack = GetItemInfo(BAG_WORN, i)
        local itemType = GetItemType(BAG_WORN, i)
        local itemId = GetItemId(BAG_WORN, i)
        local itemLink = GetItemLink(BAG_WORN, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        if itemLink ~= "" then
            S.g_equippedStacks[i] = I.MakeStackEntry(BAG_WORN, i, icon, stack, itemId, itemType, itemLink)
        end
    end
end

function ChatAnnouncements.IndexBank()
    -- ("Debug - Bank Indexed!")
    local bagsizebank = GetBagSize(BAG_BANK)
    local bagsizesubbank = GetBagSize(BAG_SUBSCRIBER_BANK)

    for i = 0, bagsizebank do
        local icon, stack = GetItemInfo(BAG_BANK, i)
        local bagitemlink = GetItemLink(BAG_BANK, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        local itemId = GetItemId(BAG_BANK, i)
        local itemLink = GetItemLink(BAG_BANK, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        local itemType = GetItemType(BAG_BANK, i)
        if bagitemlink ~= "" then
            S.g_bankStacks[i] = { icon = icon, stack = stack, itemId = itemId, itemType = itemType, itemLink = itemLink }
        end
    end

    for i = 0, bagsizesubbank do
        local icon, stack = GetItemInfo(BAG_SUBSCRIBER_BANK, i)
        local bagitemlink = GetItemLink(BAG_SUBSCRIBER_BANK, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        local itemId = GetItemId(BAG_SUBSCRIBER_BANK, i)
        local itemLink = GetItemLink(BAG_SUBSCRIBER_BANK, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        local itemType = GetItemType(BAG_SUBSCRIBER_BANK, i)
        if bagitemlink ~= "" then
            S.g_banksubStacks[i] = { icon = icon, stack = stack, itemId = itemId, itemType = itemType, itemLink = itemLink }
        end
    end
end

local HouseBags =
{
    [1] = BAG_HOUSE_BANK_ONE,
    [2] = BAG_HOUSE_BANK_TWO,
    [3] = BAG_HOUSE_BANK_THREE,
    [4] = BAG_HOUSE_BANK_FOUR,
    [5] = BAG_HOUSE_BANK_FIVE,
    [6] = BAG_HOUSE_BANK_SIX,
    [7] = BAG_HOUSE_BANK_SEVEN,
    [8] = BAG_HOUSE_BANK_EIGHT,
    [9] = BAG_HOUSE_BANK_NINE,
    [10] = BAG_HOUSE_BANK_TEN,
}

function ChatAnnouncements.IndexHouseBags()
    for bagIndex = 1, 10 do
        local bag = HouseBags[bagIndex]
        local bagsize = GetBagSize(bag)
        S.g_houseBags[bag] = {}

        for i = 0, bagsize do
            local icon, stack = GetItemInfo(bag, i)
            local bagitemlink = GetItemLink(bag, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
            local itemId = GetItemId(bag, i)
            local itemLink = GetItemLink(bag, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
            local itemType = GetItemType(bag, i)
            if bagitemlink ~= "" then
                S.g_houseBags[bag][i] = { icon = icon, stack = stack, itemId = itemId, itemType = itemType, itemLink = itemLink }
            end
        end
    end
end

function ChatAnnouncements.IndexFurnitureVault()
    S.g_furnitureVaultStacks = {}
    local slotId = GetNextFurnitureVaultSlotId(nil)
    while slotId do
        local icon, stack = GetItemInfo(BAG_FURNITURE_VAULT, slotId)
        local bagitemlink = GetItemLink(BAG_FURNITURE_VAULT, slotId, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        local itemId = GetItemId(BAG_FURNITURE_VAULT, slotId)
        local itemLink = GetItemLink(BAG_FURNITURE_VAULT, slotId, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
        local itemType = GetItemType(BAG_FURNITURE_VAULT, slotId)
        if bagitemlink ~= "" then
            S.g_furnitureVaultStacks[slotId] = { icon = icon, stack = stack, itemId = itemId, itemType = itemType, itemLink = itemLink }
        end
        slotId = GetNextFurnitureVaultSlotId(slotId)
    end
end

--- @param eventId integer
--- @param craftSkill TradeskillType
--- @param sameStation boolean
function ChatAnnouncements.CraftingOpen(eventId, craftSkill, sameStation)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.LootCraft then
        ChatAnnouncements.RegisterCraftInventorySingleSlotUpdate()
        eventManager:RegisterForEvent(moduleName, EVENT_CRAFT_STARTED, ChatAnnouncements.OnSmithingImprovementCraftStarted)
        eventManager:RegisterForEvent(moduleName, EVENT_CRAFT_COMPLETED, ChatAnnouncements.OnSmithingImprovementCraftCompleted)
        S.g_inventoryStacks = {}
        S.g_bankStacks = {}
        S.g_banksubStacks = {}
        ChatAnnouncements.IndexInventory() -- Index Inventory
        ChatAnnouncements.IndexBank()      -- Index Bank
    end
end

--- @param eventId integer
--- @param craftSkill TradeskillType
function ChatAnnouncements.CraftingClose(eventId, craftSkill)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    eventManager:UnregisterForEvent(moduleName, EVENT_CRAFT_STARTED)
    eventManager:UnregisterForEvent(moduleName, EVENT_CRAFT_COMPLETED)
    eventManager:UnregisterForUpdate(moduleName .. "ImprovementResult")
    S.g_improvementAttempt = nil
    S.g_improvementSucceeded = false
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise then
        ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
    end
    if not (ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise) then
        S.g_inventoryStacks = {}
    end
    S.g_bankStacks = {}
    S.g_banksubStacks = {}
end

--- @param eventId integer
--- @param bankBag Bag
function ChatAnnouncements.BankOpen(eventId, bankBag)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.LootBank then
        ChatAnnouncements.RegisterBankInventorySingleSlotUpdate()
        S.g_inventoryStacks = {}
        S.g_bankStacks = {}
        S.g_banksubStacks = {}
        S.g_houseBags = {}
        S.g_furnitureVaultStacks = {}
        ChatAnnouncements.IndexInventory()      -- Index Inventory
        ChatAnnouncements.IndexBank()           -- Index Bank
        ChatAnnouncements.IndexHouseBags()      -- Index House Bags
        ChatAnnouncements.IndexFurnitureVault() -- Index Furnishing Vault
    end
    S.g_bankBag = bankBag > 6 and 2 or 1
    S.g_currentBankBagId = bankBag
end

--- @param eventId integer
function ChatAnnouncements.BankClose(eventId)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise then
        ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
    end
    if not (ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise) then
        S.g_inventoryStacks = {}
    end
    S.g_bankStacks = {}
    S.g_banksubStacks = {}
    S.g_houseBags = {}
    S.g_furnitureVaultStacks = {}
end

--- @return integer|nil
function ChatAnnouncements.GetActiveGuildBankId()
    local guildId = GetSelectedGuildBankId()
    if guildId and guildId ~= 0 then
        return guildId
    end
    guildId = ZO_GUILD_SELECTOR_MANAGER:GetSelectedGuildBankId()
    if guildId and guildId ~= 0 then
        return guildId
    end
    return S.g_selectedGuildBankId
end

--- @param eventId integer
--- @param guildId integer
function ChatAnnouncements.GuildBankSelected(eventId, guildId)
    S.g_selectedGuildBankId = guildId
end

--- @param eventId integer
function ChatAnnouncements.GuildBankOpen(eventId)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    local selectedGuildBankId = GetSelectedGuildBankId()
    if selectedGuildBankId and selectedGuildBankId ~= 0 then
        S.g_selectedGuildBankId = selectedGuildBankId
    end
    if ChatAnnouncements.SV.Inventory.LootBank then
        ChatAnnouncements.RegisterGuildBankInventorySingleSlotUpdate()
        S.g_inventoryStacks = {}
        ChatAnnouncements.IndexInventory() -- Index Inventory
    end
end

--- @param eventId integer
function ChatAnnouncements.GuildBankClose(eventId)
    S.g_selectedGuildBankId = nil
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise then
        ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
    end
    if not (ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise) then
        S.g_inventoryStacks = {}
    end
end

--- @param eventId integer
--- @param allowSell boolean
--- @param allowLaunder boolean
function ChatAnnouncements.FenceOpen(eventId, allowSell, allowLaunder)
    S.g_weAreInAFence = true
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.LootVendor then
        ChatAnnouncements.RegisterFenceInventorySingleSlotUpdate()
        S.g_inventoryStacks = {}
        ChatAnnouncements.IndexInventory() -- Index Inventory
    end
end

--- @param eventId integer
function ChatAnnouncements.StoreOpen(eventId)
    S.g_weAreInAStore = true
end

--- @param eventId integer
function ChatAnnouncements.StoreClose(eventId)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise then
        ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
    end
    if not (ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise) then
        S.g_inventoryStacks = {}
    end
    zo_callLater(function ()
                     S.g_weAreInAStore = false
                     S.g_weAreInAFence = false
                 end, 1000)
end

--- @param eventId integer
function ChatAnnouncements.GuildStoreOpen(eventId)
    S.g_weAreInAStore = true
    S.g_weAreInAGuildStore = true
end

--- @param eventId integer
function ChatAnnouncements.GuildStoreClose(eventId)
    ChatAnnouncements.UnregisterInventorySingleSlotUpdate()
    if ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise then
        ChatAnnouncements.RegisterLootInventorySingleSlotUpdate()
    end
    if not (ChatAnnouncements.SV.Inventory.Loot or ChatAnnouncements.SV.Inventory.LootShowDisguise) then
        S.g_inventoryStacks = {}
    end
    zo_callLater(function ()
                     S.g_weAreInAStore = false
                     S.g_weAreInAGuildStore = false
                 end, 1000)
end

--- @param eventId integer
--- @param result integer
function ChatAnnouncements.FenceSuccess(eventId, result)
    if result == ITEM_LAUNDER_RESULT_SUCCESS then
        if ChatAnnouncements.SV.Inventory.LootVendorCurrency then
            if S.g_savedPurchase.formattedValue ~= nil and S.g_savedPurchase.formattedValue ~= "" then
                ChatAnnouncements.CurrencyPrinter(nil, S.g_savedPurchase.formattedValue, S.g_savedPurchase.changeColor, S.g_savedPurchase.changeType, S.g_savedPurchase.currencyTypeColor, S.g_savedPurchase.currencyIcon, S.g_savedPurchase.currencyName, S.g_savedPurchase.currencyTotal, S.g_savedPurchase.messageChange, S.g_savedPurchase.messageTotal, S.g_savedPurchase.type, S.g_savedPurchase.carriedItem, S.g_savedPurchase.carriedItemTotal)
            end
        else
            if S.g_savedLaunder.itemId ~= nil and S.g_savedLaunder.itemId ~= "" then
                ChatAnnouncements.ItemPrinter(S.g_savedLaunder.icon, S.g_savedLaunder.stack, S.g_savedLaunder.itemType, S.g_savedLaunder.itemId, S.g_savedLaunder.itemLink, "", S.g_savedLaunder.logPrefix, S.g_savedLaunder.gainOrLoss, false)
            end
        end
        S.g_savedLaunder = {}
        S.g_savedPurchase = {}
    end
end

-- Only active if destroyed items is enabled, flags the next item that is removed from inventory as destroyed.
--- @param eventId integer
--- @param itemSoundCategory integer
function ChatAnnouncements.DestroyItem(eventId, itemSoundCategory)
    S.g_itemWasDestroyed = true
end

function ChatAnnouncements.OnPackSiege()
    local function ResetPackSiege()
        S.g_packSiege = false
    end
    S.g_packSiege = true
    eventManager:RegisterForUpdate(moduleName .. "ResetPackSiege", 4000, ResetPackSiege, true)
end

-- Helper function for Craft Bag
--- @param itemId integer
--- @return string
function ChatAnnouncements.GetItemLinkFromItemId(itemId)
    local name = GetItemLinkName(ZO_LinkHandler_CreateLink("Test Trash", nil, ITEM_LINK_TYPE, itemId, 1, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 10000, 0))
    if ChatAnnouncements.SV.BracketOptionItem == 1 then
        return ZO_LinkHandler_CreateLinkWithoutBrackets(zo_strformat("<<t:1>>", name), nil, ITEM_LINK_TYPE, itemId, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    else
        return ZO_LinkHandler_CreateLink(zo_strformat("<<t:1>>", name), nil, ITEM_LINK_TYPE, itemId, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    end
end

--- @class questItem
--- @field questIndex integer
--- @field questItemId integer
--- @field stackCount integer
--- @field inventory table
--- @field slotIndex integer
--- @field iconFile string

--- @alias questItem_itemTable { [integer] : questItem }

--- @alias luiequestItemIndex {
--- stack : integer,
--- counter : integer,
--- icon : string,
--- }

--- @type table<integer, luiequestItemIndex>
local questItemIndex = {}

function ChatAnnouncements.AddQuestItemsToIndex()
    questItemIndex = {}

    local function AddQuests(questIndex)
        local inventory = PLAYER_INVENTORY.inventories[INVENTORY_QUEST_ITEM]
        local itemTable = inventory.slots[questIndex]
        if itemTable then
            -- remove all quest items from search
            for i = 1, #itemTable do
                local itemId = itemTable[i].questItemId
                local stackCount = itemTable[i].stackCount
                local icon = itemTable[i].iconFile
                questItemIndex[itemId] = { stack = stackCount, counter = 0, icon = icon }
            end
        end
    end

    for questIndex = 1, MAX_JOURNAL_QUESTS do
        AddQuests(questIndex)
    end
end

function ChatAnnouncements.ResolveQuestItemChange()
    for itemId, _ in pairs(questItemIndex) do
        local countChange = nil
        local newValue = questItemIndex[itemId].stack + questItemIndex[itemId].counter

        -- Only if the value changes
        if newValue > questItemIndex[itemId].stack or newValue < questItemIndex[itemId].stack then
            local icon = questItemIndex[itemId].icon
            local formattedIcon = (ChatAnnouncements.SV.Inventory.LootIcons and icon and icon ~= "") and ("|t16:16:" .. icon .. "|t ") or ""

            local itemLink
            if ChatAnnouncements.SV.BracketOptionItem == 1 then
                itemLink = string_format("|H0:quest_item:" .. itemId .. "|h|h")
            else
                itemLink = string_format("|H1:quest_item:" .. itemId .. "|h|h")
            end

            local color
            local logPrefix
            local total = questItemIndex[itemId].stack + questItemIndex[itemId].counter
            local totalString

            local formattedMessageP1
            local formattedMessageP2
            local finalMessage

            -- Lower
            if newValue < questItemIndex[itemId].stack then
                -- Easy temporary debug for my accounts only
                -- if LUIE.IsDevDebugEnabled() then
                --     LogRespecDevDebug(itemId .. " Removed")
                -- end
                --

                countChange = newValue + questItemIndex[itemId].counter
                S.g_questItemRemoved[itemId] = true
                -- nil (not false) so the key is removed from the table and the
                -- map stays bounded to currently-debouncing items rather than
                -- accumulating every unique quest itemId seen during the session.
                -- Downstream check at PrintQueuedMessages uses `if not S.g_questItemRemoved[itemId]`
                -- which evaluates the same for nil and false.
                zo_callLater(function ()
                                 S.g_questItemRemoved[itemId] = nil
                             end, 100)

                if not Quests.QuestItemHideRemove[itemId] and not S.g_loginHideQuestLoot then
                    if ChatAnnouncements.SV.Inventory.LootQuestRemove then
                        if ChatAnnouncements.SV.Currency.CurrencyContextColor then
                            color = ColorizeColors.CurrencyDownColorize:ToHex()
                        else
                            color = ColorizeColors.CurrencyColorize:ToHex()
                        end

                        logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessageRemove")

                        -- Any items that are removed at the same time a quest is turned or advanced in will be flagged to display as "Turned In."
                        if S.g_itemReceivedIsQuestReward then
                            logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessageQuestTurnIn")
                        end

                        if Quests.ItemRemovedMessage[itemId] and not Quests.ItemIgnoreTurnIn[itemId] then
                            logPrefix = Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_TURNIN and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestTurnIn") or Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_USE and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestUse") or Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_EXHAUST and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestExhaust") or Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_OFFER and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestOffer") or Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_DISCARD and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestDiscard") or Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_CONFISCATE and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestConfiscate") or Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_OPEN and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestOpen") or
                                Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_ADMINISTER and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestAdminister") or Quests.ItemRemovedMessage[itemId] == LUIE_QUEST_MESSAGE_PLACE and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestPlace")
                        end

                        if Quests.ItemRemovedInDialogueMessage[itemId] and S.g_talkingToNPC then
                            logPrefix = Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_TURNIN and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestTurnIn") or Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_USE and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestUse") or Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_EXHAUST and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestExhaust") or Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_OFFER and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestOffer") or Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_DISCARD and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestDiscard") or Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_CONFISCATE and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestConfiscate") or
                                Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_OPEN and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestOpen") or Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_ADMINISTER and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestAdminister") or Quests.ItemRemovedInDialogueMessage[itemId] == LUIE_QUEST_MESSAGE_PLACE and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestPlace")
                        end

                        -- Any items that are removed at the same time a quest is abandoned will be flagged to display as "Removed."
                        if S.g_itemReceivedIsQuestAbandon then
                            logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessageRemove")
                        end

                        local quantity = (countChange * -1) > 1 and (" |cFFFFFFx" .. (countChange * -1) .. "|r") or ""

                        formattedMessageP1 = ("|r" .. formattedIcon .. itemLink .. quantity .. "|c" .. color)
                        formattedMessageP2 = string_format(logPrefix, formattedMessageP1)

                        if ChatAnnouncements.SV.Inventory.LootTotal and total > 1 then
                            totalString = string_format(" |c%s%s|r %s|cFFFFFF%s|r", color, ChatAnnouncements.GetLootTotalString(), formattedIcon, ZO_CommaDelimitDecimalNumber(total))
                        else
                            totalString = ""
                        end

                        finalMessage = string_format("|c%s%s|r%s", color, formattedMessageP2, totalString)

                        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = finalMessage, type = "QUEST LOOT REMOVE", itemId = itemId }
                        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
                        eventManager:RegisterForUpdate(moduleName .. "Printer", 25, ChatAnnouncements.PrintQueuedMessages, true)
                    end
                end

                if Quests.QuestItemModifyOnRemove[itemId] then
                    Quests.QuestItemModifyOnRemove[itemId]()
                end
            end

            -- Higher
            if newValue > questItemIndex[itemId].stack then
                -- Easy debug for my devs only
                -- if LUIE.IsDevDebugEnabled() then
                --     LogRespecDevDebug(itemId .. " Added")
                -- end
                --
                countChange = newValue - questItemIndex[itemId].stack
                S.g_questItemAdded[itemId] = true
                -- See g_questItemRemoved above: nil keeps the map bounded.
                zo_callLater(function ()
                                 S.g_questItemAdded[itemId] = nil
                             end, 100)

                if not Quests.QuestItemHideLoot[itemId] and not S.g_loginHideQuestLoot then
                    if ChatAnnouncements.SV.Inventory.LootQuestAdd then
                        if ChatAnnouncements.SV.Currency.CurrencyContextColor then
                            color = ColorizeColors.CurrencyUpColorize:ToHex()
                        else
                            color = ColorizeColors.CurrencyColorize:ToHex()
                        end

                        if S.g_isLooted and not S.g_itemReceivedIsQuestReward and not S.g_isPickpocketed and not S.g_isStolen then
                            logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessageLoot")
                            -- reset variables that control looted, or at least ZO_CallLater them
                        elseif S.g_isPickpocketed then
                            logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessagePickpocket")
                        elseif S.g_isStolen and not S.g_isPickpocketed then
                            logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessageSteal")
                        else
                            logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessageReceive")
                        end
                        if Quests.ItemReceivedMessage[itemId] then
                            logPrefix = Quests.ItemReceivedMessage[itemId] == LUIE_QUEST_MESSAGE_BUNDLE and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestBundle") or Quests.ItemReceivedMessage[itemId] == LUIE_QUEST_MESSAGE_LOOT and ChatAnnouncements.GetContextMessage("CurrencyMessageLoot") or Quests.ItemReceivedMessage[itemId] == LUIE_QUEST_MESSAGE_COMBINE and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestCombine") or Quests.ItemReceivedMessage[itemId] == LUIE_QUEST_MESSAGE_MIX and ChatAnnouncements.GetContextMessage("CurrencyMessageQuestMix") or Quests.ItemReceivedMessage[itemId] == LUIE_QUEST_MESSAGE_STEAL and ChatAnnouncements.GetContextMessage("CurrencyMessageSteal")
                        end

                        -- Some quest items we want to limit the maximum possible quantity displayed when looted (for wierd item swapping) so replace the actual quantity with this value.
                        if Quests.QuestItemMaxQuantityAdd[itemId] then
                            countChange = Quests.QuestItemMaxQuantityAdd[itemId]
                        end
                        local quantity = countChange > 1 and (" |cFFFFFFx" .. countChange .. "|r") or ""

                        formattedMessageP1 = ("|r" .. formattedIcon .. itemLink .. quantity .. "|c" .. color)
                        -- Message for items being merged.
                        if Quests.QuestItemMerge[itemId] then
                            local line = ""
                            for i = 1, #Quests.QuestItemMerge[itemId] do
                                local comma
                                if #Quests.QuestItemMerge[itemId] > 2 then
                                    comma = i == #Quests.QuestItemMerge[itemId] and ", and " or i > 1 and ", " or ""
                                else
                                    comma = i > 1 and " and " or ""
                                end
                                local icon2 = GetQuestItemIcon(Quests.QuestItemMerge[itemId][i])
                                local formattedIcon1 = (ChatAnnouncements.SV.Inventory.LootIcons and icon2 and icon2 ~= "") and ("|t16:16:" .. icon2 .. "|t ") or ""
                                local usedId = Quests.QuestItemMerge[itemId][i]
                                local usedLink = ""
                                if ChatAnnouncements.SV.BracketOptionItem == 1 then
                                    usedLink = string_format("|H0:quest_item:" .. usedId .. "|h|h")
                                else
                                    usedLink = string_format("|H1:quest_item:" .. usedId .. "|h|h")
                                end
                                line = (line .. comma .. "|r" .. formattedIcon1 .. usedLink .. quantity .. "|c" .. color)
                            end

                            formattedMessageP2 = string_format(logPrefix, line, formattedMessageP1)
                            -- Or if we don't have a merged message just use the normal one
                        else
                            formattedMessageP2 = string_format(logPrefix, formattedMessageP1)
                        end

                        if ChatAnnouncements.SV.Inventory.LootTotal and total > 1 then
                            totalString = string_format(" |c%s%s|r %s|cFFFFFF%s|r", color, ChatAnnouncements.GetLootTotalString(), formattedIcon, ZO_CommaDelimitDecimalNumber(total))
                        else
                            totalString = ""
                        end

                        finalMessage = string_format("|c%s%s|r%s", color, formattedMessageP2, totalString)

                        ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = finalMessage, type = "QUEST LOOT ADD", itemId = itemId }
                        ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
                        eventManager:RegisterForUpdate(moduleName .. "Printer", 25, ChatAnnouncements.PrintQueuedMessages, true)
                    end
                end

                if Quests.QuestItemModifyOnAdd[itemId] then
                    Quests.QuestItemModifyOnAdd[itemId]()
                end
            end
        end

        -- If count changed, update it
        if countChange then
            questItemIndex[itemId].stack = newValue
            questItemIndex[itemId].counter = 0
            -- d("New Stack Value = " .. questItemIndex[itemId].stack)
            if questItemIndex[itemId].stack < 1 then
                questItemIndex[itemId] = nil
                -- d("Item reached 0 or below stacks, removing")
            end
        end
    end
end

--- @param itemId integer
--- @param stackCount integer
--- @param icon string
--- @param reset boolean
function I.DisplayQuestItem(itemId, stackCount, icon, reset)
    if not questItemIndex[itemId] then
        questItemIndex[itemId] = { stack = 0, counter = 0, icon = icon }
        -- d("New item created with 0 stack")
    end

    if reset then
        -- d(itemId .. " - Decrement by: " .. stackCount)
        questItemIndex[itemId].counter = questItemIndex[itemId].counter - stackCount
    else
        -- d(itemId .. " - Increment by: " .. stackCount)
        questItemIndex[itemId].counter = questItemIndex[itemId].counter + stackCount
    end
    eventManager:RegisterForUpdate(moduleName .. "QuestItemUpdater", 25, ChatAnnouncements.ResolveQuestItemChange, true)
end

--- @param eventId integer
--- @param receivedBy string
--- @param itemLink string
--- @param quantity integer
--- @param itemSound integer
--- @param lootType integer
--- @param lootedBySelf boolean
--- @param isPickpocketLoot boolean
--- @param questItemIcon string
--- @param itemId integer
--- @param isStolen boolean
function ChatAnnouncements.OnLootReceived(eventId, receivedBy, itemLink, quantity, itemSound, lootType, lootedBySelf, isPickpocketLoot, questItemIcon, itemId, isStolen)
    -- If the player loots an item
    if not isPickpocketLoot and lootedBySelf then
        S.g_isLooted = true

        local function ResetIsLooted()
            S.g_isLooted = false
        end
        eventManager:RegisterForUpdate(moduleName .. "ResetLooted", 150, ResetIsLooted, true)
    end

    -- If the player pickpockets an item
    if isPickpocketLoot and lootedBySelf then
        ChatAnnouncements.MarkPickpocketLootContext()
    end

    -- Return right now if we don't have group loot set to display
    if not ChatAnnouncements.SV.Inventory.LootGroup then
        return
    end

    -- Group loot handling
    if not lootedBySelf then
        local itemType = GetItemLinkItemType(itemLink)
        -- Check filter and if this item isn't included bail out now
        if not ChatAnnouncements.ItemFilter(itemType, itemId, itemLink, true) then
            return
        end

        local icon = GetItemLinkIcon(itemLink)
        local gainOrLoss = ChatAnnouncements.SV.Currency.CurrencyContextColor and 1 or 3
        local logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessageGroup")

        local formattedItemLink
        if ChatAnnouncements.SV.BracketOptionItem == 1 then
            formattedItemLink = itemLink
        else
            formattedItemLink = zo_strgsub(itemLink, "^|H0", "|H1", 1)
        end

        local recipient = ChatAnnouncements.FormatGroupLootRecipient(receivedBy)
        ChatAnnouncements.ItemPrinter(icon, quantity, itemType, itemId, formattedItemLink, recipient, logPrefix, gainOrLoss, false, true)
    end
end

--- @param eventId integer
--- @param goldAmount integer
function ChatAnnouncements.OnJusticeGoldPickpocketed(eventId, goldAmount)
    ChatAnnouncements.MarkPickpocketLootContext()
end

--- @param deltaReputation integer
--- @param playerReputationTotal integer|nil From EVENT_ADVENTURE_ZONE_FACTION_REPUTATION_CHANGED _newReputation_; else GetAdventureZonePlayerReputation()
function ChatAnnouncements.QueueAdventureZoneFactionReputationGain(deltaReputation, playerReputationTotal)
    if not ChatAnnouncements.SV.Inventory.Loot or deltaReputation == 0 then
        return
    end

    local now = GetGameTimeMilliseconds()
    if S.g_factionRepAnnounceDedupe.delta == deltaReputation and (now - S.g_factionRepAnnounceDedupe.time) < 250 then
        return
    end
    S.g_factionRepAnnounceDedupe.delta = deltaReputation
    S.g_factionRepAnnounceDedupe.time = now

    local faction = GetUnitAdventureZoneFaction("player")
    local label = lootHistoryAdventureZoneFactionReputationText
    local iconPath = ZO_GetAdventureZoneFactionIcon(faction) or ""
    local formattedIcon = (ChatAnnouncements.SV.Inventory.LootIcons and iconPath ~= "") and zo_strformat("<<1>> ", zo_iconFormat(iconPath, 16, 16)) or ""

    local color
    local gainOrLoss
    if deltaReputation > 0 then
        gainOrLoss = ChatAnnouncements.SV.Currency.CurrencyContextColor and 1 or 3
    else
        gainOrLoss = ChatAnnouncements.SV.Currency.CurrencyContextColor and 2 or 4
    end
    if gainOrLoss == 1 then
        color = ColorizeColors.CurrencyUpColorize:ToHex()
    elseif gainOrLoss == 2 then
        color = ColorizeColors.CurrencyDownColorize:ToHex()
    else
        color = ColorizeColors.CurrencyColorize:ToHex()
    end

    local absDelta = math.abs(deltaReputation)
    local quantity = string_format(" |cFFFFFFx%d|r", absDelta)
    local itemString = string_format("%s%s%s", formattedIcon, label, quantity)

    local logPrefix = ChatAnnouncements.GetContextMessagePrefix()

    local totalString = ""
    if ChatAnnouncements.SV.Inventory.LootTotal and faction ~= ADVENTURE_ZONE_FACTION_NONE then
        local totalRep = playerReputationTotal or GetAdventureZonePlayerReputation()
        if totalRep > 0 then
            totalString = string_format(" |c%s%s|r %s|cFFFFFF%s|r", color, ChatAnnouncements.GetLootTotalString(), formattedIcon, ZO_CommaDelimitDecimalNumber(totalRep))
        end
    end

    ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] =
    {
        message = itemString,
        type = "LOOT",
        formattedRecipient = "",
        color = color,
        logPrefix = logPrefix,
        totalString = totalString,
        groupLoot = false,
    }
    ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
    eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
end

--- @param eventId integer
--- @param newReputation integer
--- @param deltaReputation integer
function ChatAnnouncements.OnAdventureZoneFactionReputationChanged(eventId, newReputation, deltaReputation)
    ChatAnnouncements.QueueAdventureZoneFactionReputationGain(deltaReputation, newReputation)
end

--- @param eventId integer
--- @param currencyType CurrencyType
--- @param currencyLocation CurrencyLocation
--- @param amount integer
--- @param reason CurrencyChangeReason
--- @param reasonSupplementaryInfo integer
function ChatAnnouncements.OnPendingCurrencyRewardCached(eventId, currencyType, currencyLocation, amount, reason, reasonSupplementaryInfo)
    if amount == 0 then
        return
    end
    ChatAnnouncements.OnCurrencyUpdate(eventId, currencyType, currencyLocation, amount, 0, reason, reasonSupplementaryInfo)
end

--- @param eventId integer
--- @param itemSoundCategory integer
function ChatAnnouncements.OnInventoryItemUsed(eventId, itemSoundCategory)
    -- Container opens from the bag use this event before currency/inventory updates; start defer window early.
    I.BeginContainerLootOrderingWindow()

    local function ResetCombinedRecipe()
        S.g_combinedRecipe = false
    end

    -- Trophy items used for recipe combination seem to have no itemSoundCategory.
    if itemSoundCategory == 0 then
        S.g_combinedRecipe = true
        eventManager:RegisterForUpdate(moduleName .. "ResetCombinedRecipe", 150, ResetCombinedRecipe, true)
    end
end

-- Simple posthook into ZOS crafting mode functions, based off MultiCraft, thanks Ayantir!
function ChatAnnouncements.CraftModeOverrides()
    -- Get SMITHING mode
    S.g_smithing.GetMode = LUIE.GetSmithingMode

    -- Get ENCHANTING mode
    S.g_enchanting.GetMode = LUIE.GetEnchantingMode

    -- NOTE: Alchemy and provisioning don't matter, as the only options are to craft and use materials.

    -- Crafting Mode Syntax (Enchanting - Item Gain)
    S.g_enchant_prefix_pos =
    {
        [1] = ChatAnnouncements.GetContextMessage("CurrencyMessageCraft"),
        [2] = ChatAnnouncements.GetContextMessage("CurrencyMessageReceive"),
        [3] = ChatAnnouncements.GetContextMessage("CurrencyMessageCraft"),
    }

    -- Crafting Mode Syntax (Enchanting - Item Loss)
    S.g_enchant_prefix_neg =
    {
        [1] = ChatAnnouncements.GetContextMessage("CurrencyMessageUse"),
        [2] = ChatAnnouncements.GetContextMessage("CurrencyMessageExtract"),
        [3] = ChatAnnouncements.GetContextMessage("CurrencyMessageUse"),
    }

    -- Crafting Mode Syntax (Blacksmithing - Item Gain)
    S.g_smithing_prefix_pos =
    {
        [1] = ChatAnnouncements.GetContextMessage("CurrencyMessageReceive"),
        [2] = ChatAnnouncements.GetContextMessage("CurrencyMessageCraft"),
        [3] = ChatAnnouncements.GetContextMessage("CurrencyMessageReceive"),
        [4] = ChatAnnouncements.GetContextMessage("CurrencyMessageUpgrade"),
        [5] = "",
        [6] = ChatAnnouncements.GetContextMessage("CurrencyMessageCraft"),
    }

    -- Crafting Mode Syntax (Blacksmithing - Item Loss)
    S.g_smithing_prefix_neg =
    {
        [1] = ChatAnnouncements.GetContextMessage("CurrencyMessageRefine"),
        [2] = ChatAnnouncements.GetContextMessage("CurrencyMessageUse"),
        [3] = ChatAnnouncements.GetContextMessage("CurrencyMessageDeconstruct"),
        [4] = ChatAnnouncements.GetContextMessage("CurrencyMessageUpgradeFail"),
        [5] = ChatAnnouncements.GetContextMessage("CurrencyMessageResearch"),
        [6] = ChatAnnouncements.GetContextMessage("CurrencyMessageUse"),
    }
end

-- TODO: DELETE - This is a dummy function for testing chat messages being cut off.
function ChatAnnouncements.Dummy()
    -- Items Removed
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 808, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, -200)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 4482, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, -500)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 5820, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, -800)

    -- Items Gained
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 4487, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 83)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 5413, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 134)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 6000, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 33)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 6001, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 232)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 23107, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 12)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 46128, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 73)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 46129, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 44)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 46130, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 58)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 64489, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 91)
    LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 533, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 91)

    d(
        "|c0b610bYou craft |r|t16:16:/esoui/art/icons/crafting_smith_plug_standard_r_001.dds|t |H1:item:6000:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Dwarven Ingot]|h |cFFFFFFx33|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_ore_base_ebony_r3.dds|t |H1:item:6001:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Ebony Ingot]|h |cFFFFFFx232|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_ore_base_iron_r3.dds|t |H1:item:23107:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Orichalcum Ingot]|h |cFFFFFFx12|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_ore_base_iron_r2.dds|t |H1:item:5413:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Iron Ingot]|h |cFFFFFFx134|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_ore_base_high_iron_r3.dds|t |H1:item:4487:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Steel Ingot]|h |cFFFFFFx83|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_colossus_iron.dds|t |H1:item:64489:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Rubedite Ingot]|h |cFFFFFFx91|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_wood_base_oak_r3.dds|t |H1:item:533:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Sanded Oak]|h |cFFFFFFx91|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_ingot_voidstone.dds|t |H1:item:46130:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Voidstone Ingot]|h |cFFFFFFx58|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_ingot_moonstone.dds|t |H1:item:46129:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Quicksilver Ingot]|h |cFFFFFFx44|r|c0b610b,|r |t16:16:/esoui/art/icons/crafting_ingot_galatite.dds|t |H1:item:46128:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0:0|h[Galatite Ingot]|h |cFFFFFFx73|r|c0b610b.|r")

    -- LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 803, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 24)
    -- LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 23121, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 78)
    -- LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 23122, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 56)
    -- LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 23123, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 33)
    -- LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 46139, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 131)
    -- LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 46140, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 215)
    -- LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 46141, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 80)
    -- LUIE.ChatAnnouncements.InventoryUpdateCraft(0, BAG_VIRTUAL, 46142, true, nil, INVENTORY_UPDATE_REASON_DEFAULT, 66)
end

function ChatAnnouncements.OnActiveWeaponPairChanged()
    zo_callLater(function ()
                     S.g_equippedStacks = {}
                     ChatAnnouncements.IndexEquipped()
                 end, 50)
end

--- @param eventId integer
function ChatAnnouncements.JusticeStealRemove(eventId)
    zo_callLater(ChatAnnouncements.JusticeRemovePrint, 50)
end

function ChatAnnouncements.JusticeDisplayConfiscate()
    if ChatAnnouncements.SV.Notify.NotificationConfiscateCA or ChatAnnouncements.SV.Notify.NotificationConfiscateAlert then
        local ConfiscateMessage
        if S.g_itemsConfiscated then
            ConfiscateMessage = justiceConfiscatedBountyItemsMsgText
        else
            ConfiscateMessage = justiceConfiscatedMsgText
        end

        if ChatAnnouncements.SV.Notify.NotificationConfiscateCA then
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = ConfiscateMessage, type = "NOTIFICATION", isSystem = true }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        else
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, ConfiscateMessage)
        end
    end
    S.g_itemsConfiscated = false
end

function ChatAnnouncements.JusticeRemovePrint()
    S.g_itemsConfiscated = false
    local stolenConfiscatePrinted = 0

    -- PART 1 -- INVENTORY
    if ChatAnnouncements.SV.Inventory.LootConfiscate then
        -- Build an "after" snapshot across BOTH backpack and worn.
        -- Confiscation can force gear to move between worn/backpack; we only want items removed entirely.
        local afterStacks = {}

        local backpackSize = GetBagSize(BAG_BACKPACK)
        for i = 0, backpackSize do
            local icon, stack = GetItemInfo(BAG_BACKPACK, i)
            local itemType = GetItemType(BAG_BACKPACK, i)
            local itemId = GetItemId(BAG_BACKPACK, i)
            local itemLink = GetItemLink(BAG_BACKPACK, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
            if itemLink ~= "" then
                afterStacks[#afterStacks + 1] = { icon = icon, stack = stack, itemId = itemId, itemType = itemType, itemLink = itemLink }
            end
        end

        local wornSize = GetBagSize(BAG_WORN)
        for i = 0, wornSize do
            local icon, stack = GetItemInfo(BAG_WORN, i)
            local itemType = GetItemType(BAG_WORN, i)
            local itemId = GetItemId(BAG_WORN, i)
            local itemLink = GetItemLink(BAG_WORN, i, B.linkBrackets[ChatAnnouncements.SV.BracketOptionItem])
            if itemLink ~= "" then
                afterStacks[#afterStacks + 1] = { icon = icon, stack = stack, itemId = itemId, itemType = itemType, itemLink = itemLink }
            end
        end

        -- Build a "before" snapshot across BOTH backpack and worn.
        local beforeAll = {}
        for _, item in pairs(S.g_inventoryStacks) do
            beforeAll[#beforeAll + 1] = item
        end
        for _, item in pairs(S.g_equippedStacks) do
            beforeAll[#beforeAll + 1] = item
        end

        local beforeMap = I.BuildItemCountMap(beforeAll)
        local afterMap = I.BuildItemCountMap(afterStacks)
        local removedItems = I.DiffRemoved(beforeMap, afterMap)

        for i = 1, #removedItems do
            local removed = removedItems[i]
            local sample = removed.sample
            if sample and removed.removedCount > 0 and sample.stolen then
                local receivedBy = ""
                local gainOrLoss = ChatAnnouncements.SV.Currency.CurrencyContextColor and 2 or 4
                local logPrefix = ChatAnnouncements.GetContextMessage("CurrencyMessageConfiscate")
                ChatAnnouncements.ItemPrinter(sample.icon, removed.removedCount, sample.itemType, sample.itemId, sample.itemLink, receivedBy, logPrefix, gainOrLoss, false)
                stolenConfiscatePrinted = stolenConfiscatePrinted + 1
            end
        end
    end

    if stolenConfiscatePrinted > 0 then
        S.g_itemsConfiscated = true
    end

    S.g_JusticeStacks = {} -- Clear the Justice Item Stacks since we don't need this for anything else!
    S.g_equippedStacks = {}
    S.g_inventoryStacks = {}
    ChatAnnouncements.IndexEquipped()
    ChatAnnouncements.IndexInventory() -- Reindex the inventory with the correct values!
end

--- @param eventId integer
--- @param unitTag string
--- @param disguiseState DisguiseState
function ChatAnnouncements.DisguiseState(eventId, unitTag, disguiseState)
    -- if LUIE.IsDevDebugEnabled() then
    --     local traceback = "Disguise State:\n" ..
    --         "--> eventId: " .. tostring(eventId) .. "\n" ..
    --         "--> unitTag: " .. tostring(unitTag) .. "\n" ..
    --         "--> disguiseState: " .. tostring(disguiseState)
    --     LogRespecDevDebug(traceback)
    -- end

    if disguiseState == DISGUISE_STATE_DANGER then
        if ChatAnnouncements.SV.Notify.DisguiseWarnCA then
            local message = justiceDisguiseStateDangerText
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "MESSAGE" }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end
        if ChatAnnouncements.SV.Notify.DisguiseWarnCSA then
            local messageParams = CENTER_SCREEN_ANNOUNCE:CreateMessageParams(CSA_CATEGORY_MAJOR_TEXT, SOUNDS.GROUP_ELECTION_REQUESTED)
            messageParams:SetText(ColorizeColors.DisguiseAlertColorize:Colorize(justiceDisguiseStateDangerText))
            messageParams:SetCSAType(CENTER_SCREEN_ANNOUNCE_TYPE_COUNTDOWN)
            CENTER_SCREEN_ANNOUNCE:AddMessageWithParams(messageParams)
        end
        if ChatAnnouncements.SV.Notify.DisguiseWarnAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, justiceDisguiseStateDangerText)
        end

        if (ChatAnnouncements.SV.Notify.DisguiseWarnCA or ChatAnnouncements.SV.Notify.DisguiseWarnAlert) and not ChatAnnouncements.SV.Notify.DisguiseWarnCSA then
            PlaySound(SOUNDS.GROUP_ELECTION_REQUESTED)
        end
    end

    if disguiseState == DISGUISE_STATE_SUSPICIOUS then
        if ChatAnnouncements.SV.Notify.DisguiseWarnCA then
            local message = justiceDisguiseStateSuspiciousText
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "MESSAGE" }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end
        if ChatAnnouncements.SV.Notify.DisguiseWarnCSA then
            local messageParams = CENTER_SCREEN_ANNOUNCE:CreateMessageParams(CSA_CATEGORY_MAJOR_TEXT, SOUNDS.GROUP_ELECTION_REQUESTED)
            messageParams:SetText(ColorizeColors.DisguiseAlertColorize:Colorize(justiceDisguiseStateSuspiciousText))
            messageParams:SetCSAType(CENTER_SCREEN_ANNOUNCE_TYPE_COUNTDOWN)
            CENTER_SCREEN_ANNOUNCE:AddMessageWithParams(messageParams)
        end
        if ChatAnnouncements.SV.Notify.DisguiseWarnAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, justiceDisguiseStateSuspiciousText)
        end
        if (ChatAnnouncements.SV.Notify.DisguiseWarnCA or ChatAnnouncements.SV.Notify.DisguiseWarnAlert) and not ChatAnnouncements.SV.Notify.DisguiseWarnCSA then
            PlaySound(SOUNDS.GROUP_ELECTION_REQUESTED)
        end
    end

    -- If we're still disguised and S.g_disguiseState is true then don't waste resources and end the function
    if S.g_disguiseState == 1 and (disguiseState == DISGUISE_STATE_DISGUISED or disguiseState == DISGUISE_STATE_DANGER or disguiseState == DISGUISE_STATE_SUSPICIOUS or disguiseState == DISGUISE_STATE_DISCOVERED) then
        return
    end

    if S.g_disguiseState == 1 and (disguiseState == DISGUISE_STATE_NONE) then
        local message = zo_strformat("<<1>> <<2>>", justiceDisguiseStateNoneText, Effects.GetDisguiseDisplayData(S.g_currentDisguise).description)
        if ChatAnnouncements.SV.Notify.DisguiseCA then
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "MESSAGE" }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end
        if ChatAnnouncements.SV.Notify.DisguiseAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
        end
        if ChatAnnouncements.SV.Notify.DisguiseCSA then
            local messageParams = CENTER_SCREEN_ANNOUNCE:CreateMessageParams(CSA_CATEGORY_SMALL_TEXT)
            messageParams:SetText(message)
            messageParams:SetCSAType(CENTER_SCREEN_ANNOUNCE_TYPE_COUNTDOWN)
            CENTER_SCREEN_ANNOUNCE:AddMessageWithParams(messageParams)
        end
    end

    if S.g_disguiseState == 0 and (disguiseState == DISGUISE_STATE_DISGUISED or disguiseState == DISGUISE_STATE_DANGER or disguiseState == DISGUISE_STATE_SUSPICIOUS or disguiseState == DISGUISE_STATE_DISCOVERED) then
        S.g_currentDisguise = GetItemId(BAG_WORN, EQUIP_SLOT_COSTUME)
        local message = zo_strformat("<<1>> <<2>>", justiceDisguiseStateDisguisedText, Effects.GetDisguiseDisplayData(S.g_currentDisguise).description)
        if ChatAnnouncements.SV.Notify.DisguiseCA then
            ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "MESSAGE" }
            ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
            eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
        end
        if ChatAnnouncements.SV.Notify.DisguiseAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
        end
        if ChatAnnouncements.SV.Notify.DisguiseCSA then
            local messageParams = CENTER_SCREEN_ANNOUNCE:CreateMessageParams(CSA_CATEGORY_SMALL_TEXT)
            messageParams:SetText(message)
            messageParams:SetCSAType(CENTER_SCREEN_ANNOUNCE_TYPE_COUNTDOWN)
            CENTER_SCREEN_ANNOUNCE:AddMessageWithParams(messageParams)
        end
    end

    S.g_disguiseState = GetUnitDisguiseState("player")

    if S.g_disguiseState > 0 then
        S.g_disguiseState = 1
    end
end

--- @param eventId integer
function ChatAnnouncements.OnPlayerActivated(eventId)
    S.pendingHomeJump = false
    ChatAnnouncements.ResetMailSession()
    ChatAnnouncements.RefreshAbilityProgressionXpCache()

    -- Seed once so a zone-in replay of EVENT_GROUP_TYPE_CHANGED does not announce the current size.
    if S.g_lastLargeGroup == nil then
        S.g_lastLargeGroup = IsUnitGrouped("player") and GetGroupSize() > STANDARD_GROUP_SIZE_THRESHOLD
    end

    -- Get current trades if UI is reloaded
    -- P51 GetTradeInviteInfo: characterName, millisecondsSinceRequest, crossplayDisplayName, platformDisplayName
    local characterName, _, crossplayDisplayName, platformDisplayName = GetTradeInviteInfo()

    if characterName ~= "" and crossplayDisplayName ~= "" then
        local tradeName = ChatAnnouncements.ResolveNameLink(characterName, crossplayDisplayName, platformDisplayName)
        S.g_tradeTarget = ZO_SELECTED_TEXT:Colorize(zo_strformat("<<C:1>>", tradeName))
    end

    zo_callLater(function ()
                     S.g_loginHideQuestLoot = false
                 end, 3000)

    if ChatAnnouncements.SV.Notify.DisguiseCA or ChatAnnouncements.SV.Notify.DisguiseCSA or ChatAnnouncements.SV.Notify.DisguiseAlert or ChatAnnouncements.SV.Notify.DisguiseWarnCA or ChatAnnouncements.SV.Notify.DisguiseWarnCSA or ChatAnnouncements.SV.Notify.DisguiseWarnAlert then
        if S.g_disguiseState == 0 then
            S.g_disguiseState = GetUnitDisguiseState("player")
            if S.g_disguiseState == 0 then
                return
            elseif S.g_disguiseState ~= 0 then
                S.g_disguiseState = 1
                S.g_currentDisguise = GetItemId(BAG_WORN, EQUIP_SLOT_COSTUME)
                local message = zo_strformat("<<1>> <<2>>", justiceDisguiseStateDisguisedText, Effects.GetDisguiseDisplayData(S.g_currentDisguise).description)
                if ChatAnnouncements.SV.Notify.DisguiseCA then
                    ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "MESSAGE" }
                    ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
                    eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
                end
                if ChatAnnouncements.SV.Notify.DisguiseAlert then
                    ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
                end
                if ChatAnnouncements.SV.Notify.DisguiseCSA then
                    local messageParams = CENTER_SCREEN_ANNOUNCE:CreateMessageParams(CSA_CATEGORY_SMALL_TEXT)
                    messageParams:SetText(message)
                    messageParams:SetCSAType(CENTER_SCREEN_ANNOUNCE_TYPE_COUNTDOWN)
                    CENTER_SCREEN_ANNOUNCE:AddMessageWithParams(messageParams)
                end
                return
            end
        elseif S.g_disguiseState == 1 then
            S.g_disguiseState = GetUnitDisguiseState("player")
            if S.g_disguiseState == 0 then
                local message = zo_strformat("<<1>> <<2>>", justiceDisguiseStateNoneText, Effects.GetDisguiseDisplayData(S.g_currentDisguise).description)
                if ChatAnnouncements.SV.Notify.DisguiseCA then
                    ChatAnnouncements.QueuedMessages[ChatAnnouncements.QueuedMessagesCounter] = { message = message, type = "MESSAGE" }
                    ChatAnnouncements.QueuedMessagesCounter = ChatAnnouncements.QueuedMessagesCounter + 1
                    eventManager:RegisterForUpdate(moduleName .. "Printer", 50, ChatAnnouncements.PrintQueuedMessages, true)
                end
                if ChatAnnouncements.SV.Notify.DisguiseAlert then
                    ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
                end
                if ChatAnnouncements.SV.Notify.DisguiseCSA then
                    local messageParams = CENTER_SCREEN_ANNOUNCE:CreateMessageParams(CSA_CATEGORY_SMALL_TEXT)
                    messageParams:SetText(message)
                    messageParams:SetCSAType(CENTER_SCREEN_ANNOUNCE_TYPE_COUNTDOWN)
                    CENTER_SCREEN_ANNOUNCE:AddMessageWithParams(messageParams)
                end
                return
            elseif S.g_disguiseState ~= 0 then
                S.g_disguiseState = 1
                S.g_currentDisguise = GetItemId(BAG_WORN, EQUIP_SLOT_COSTUME)
                return
            end
        end
    end
end

--[[ STUCK REFERENCE
--- @param eventId integer
function ChatAnnouncements.StuckOnCooldown(eventId)
    local cooldownText = ZO_FormatTime(GetStuckCooldown(), TIME_FORMAT_STYLE_COLONS, TIME_FORMAT_PRECISION_TWELVE_HOUR)
    local cooldownRemainingText = ZO_FormatTimeMilliseconds(GetTimeUntilStuckAvailable(), TIME_FORMAT_STYLE_COLONS, TIME_FORMAT_PRECISION_TWELVE_HOUR)
    ChatOutput:Print(zo_strformat(stuckErrorOnCooldownFormat, cooldownText, cooldownRemainingText ))
end
]]

-- TODO: Replace/Remove

--[[
--- @param eventId integer
function ChatAnnouncements.InventoryFullQuest(eventId)
    ChatOutput:Print(inventoryErrorInventoryFullText, true)
end

--- @param eventId integer
--- @param numSlotsRequested integer
--- @param numSlotsFree integer
function ChatAnnouncements.InventoryFull(eventId, numSlotsRequested, numSlotsFree)
    local function DisplayItemFailed()
        if numSlotsRequested == 1 then
            ChatOutput:Print(inventoryErrorInventoryFullText, true)
        else
            ChatOutput:Print(zo_strformat(inventoryErrorInsufficientSpaceFormat, (numSlotsRequested - numSlotsFree) ))
        end
    end

    zo_callLater(DisplayItemFailed, 100)
end

--- @param eventId integer
--- @param reason integer
--- @param itemName string
function ChatAnnouncements.LootItemFailed(eventId, reason, itemName)
    -- Stop Spam
    eventManager:UnregisterForEvent(moduleName, EVENT_LOOT_ITEM_FAILED)

    local function ReactivateLootItemFailed()
    ChatOutput:Print(zo_strformat(GetString("SI_LOOTITEMRESULT", reason), itemName))
        eventManager:RegisterForEvent(moduleName, EVENT_LOOT_ITEM_FAILED, ChatAnnouncements.LootItemFailed)
    end

    zo_callLater(ReactivateLootItemFailed, 100)
end
]]

-------------------------------------------------------------------------
-- UPDATED CODE
-------------------------------------------------------------------------

-- LINK_HANDLER.LINK_MOUSE_UP_EVENT
-- LINK_HANDLER.LINK_CLICKED_EVENT
-- Custom Link Handlers to deal with when a book link in chat is clicked, this will open the book rather than the default link that only shows whether a lore entry has been read or not.
function LUIE.HandleClickEvent(rawLink, mouseButton, linkText, linkStyle, linkType, categoryIndex, collectionIndex, bookIndex)
    -- if LUIE.IsDevDebugEnabled() then
    --     local traceback = "Handle Click Event:\n" ..
    --         "--> rawLink: " .. tostring(rawLink) .. "\n" ..
    --         "--> mouseButton: " .. tostring(mouseButton) .. "\n" ..
    --         "--> linkText: " .. tostring(linkText) .. "\n" ..
    --         "--> linkStyle: " .. tostring(linkStyle) .. "\n" ..
    --         "--> linkType: " .. tostring(linkType) .. "\n" ..
    --         "--> categoryIndex: " .. tostring(categoryIndex) .. "\n" ..
    --         "--> collectionIndex: " .. tostring(collectionIndex) .. "\n" ..
    --         "--> bookIndex: " .. tostring(bookIndex)
    --     LogRespecDevDebug(traceback)
    -- end

    if linkType == "LINK_TYPE_LUIBOOK" then
        -- Read the book
        ZO_LoreLibrary_ReadBook(categoryIndex, collectionIndex, bookIndex)
        return true
    end
    if linkType == "LINK_TYPE_LUIANTIQUITY" then
        local categoryIndex1 = tonumber(categoryIndex)
        -- Open the codex
        if IsInGamepadPreferredMode() then
            local DONT_PUSH = false
            local antiquityData = ANTIQUITY_DATA_MANAGER:GetAntiquityData(categoryIndex1)
            assert(antiquityData ~= nil)
            if antiquityData then
                ANTIQUITY_LORE_GAMEPAD:ShowAntiquityOrSet(antiquityData, DONT_PUSH)
            end
        else
            ANTIQUITY_LORE_KEYBOARD:ShowAntiquity(categoryIndex1)
        end
        return true
    end
end

-- Alert & CSA prehooks: ChatAnnouncements.HookFunction() in ChatAnnouncementsHooks.lua


-- Called when another player joins the group.
--- @param SendMessage boolean
--- @param SendAlert boolean
function ChatAnnouncements.PrintJoinStatusNotSelf(SendMessage, SendAlert)
    -- Bail out if we're hiding events from LFG.
    if S.g_stopGroupLeaveQueue or S.g_lfgDisableGroupEvents then
        return
    end

    -- Otherwise print the message
    if ChatAnnouncements.SV.Group.GroupCA then
        ChatOutput:Print(SendMessage, true)
    end
    if ChatAnnouncements.SV.Group.GroupAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, SendAlert)
    end
end

-- Called on player leaving a group to determine if message syntax should show group or LFG group.
--- @param WasKicked boolean
function ChatAnnouncements.CheckLFGStatusLeave(WasKicked)
    -- Bail out if we joined an LFG group.
    if S.g_stopGroupLeaveQueue or S.g_lfgDisableGroupEvents then
        S.g_leaveLFGOverride = false
        return
    end
    if S.g_leaveLFGOverride and GetGroupSize() == 0 then
        if ChatAnnouncements.SV.Group.GroupCA then
            ChatOutput:Print(groupQuitLfgText, true)
        end
        if ChatAnnouncements.SV.Group.GroupAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, groupQuitLfgText)
        end
    end
    S.g_leaveLFGOverride = false
end

-- EVENT_GROUP_INVITE_RECEIVED
--- @param eventId integer
--- @param inviterName string
--- @param inviterDisplayName string
function ChatAnnouncements.OnGroupInviteReceived(eventId, inviterName, inviterDisplayName)
    if ChatAnnouncements.SV.Group.GroupCA then
        local finalName = ChatAnnouncements.ResolveNameLink(inviterName, inviterDisplayName)
        local message = zo_strformat(groupInviteMessageFormat, finalName)
        ChatOutput:Print(message, true)
    end
    if ChatAnnouncements.SV.Group.GroupAlert then
        local finalAlertName = ChatAnnouncements.ResolveNameNoLink(inviterName, inviterDisplayName)
        local alertText = zo_strformat(groupInviteMessageFormat, finalAlertName)
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alertText)
    end
end

function ChatAnnouncements.IndexGroupLoot()
    -- Rebuild rather than merge: previously this function only ever inserted,
    -- so every group composition seen during the session left a permanent
    -- characterName key in g_groupLootIndex (real growth across PUG/LFG nights).
    ZO_ClearTable(S.g_groupLootIndex)
    local groupSize = GetGroupSize()
    for i = 1, groupSize do
        local unitTag = "group" .. i
        local characterName = GetUnitName(unitTag)
        local displayName = GetUnitDisplayName(unitTag)
        local platformDisplayName = GetUnitPlatformDisplayName(unitTag)
        local entry = { characterName = characterName, displayName = displayName, platformDisplayName = platformDisplayName }
        S.g_groupLootIndex[characterName] = entry
        local formattedCharacterName = zo_strformat("<<C:1>>", characterName)
        if formattedCharacterName ~= characterName then
            S.g_groupLootIndex[formattedCharacterName] = entry
        end
    end
end

--- @param receivedBy string Character name from EVENT_LOOT_RECEIVED
--- @return table|nil entry with characterName, displayName, and platformDisplayName
function ChatAnnouncements.GetGroupLootMemberEntry(receivedBy)
    if receivedBy == nil or receivedBy == "" then
        return nil
    end
    local formattedReceivedBy = zo_strformat("<<C:1>>", receivedBy)
    local entry = S.g_groupLootIndex[formattedReceivedBy] or S.g_groupLootIndex[receivedBy]
    if entry then
        return entry
    end
    local groupSize = GetGroupSize()
    for groupIndex = 1, groupSize do
        local unitTag = "group" .. groupIndex
        local characterName = GetUnitName(unitTag)
        if characterName == receivedBy or characterName == formattedReceivedBy or zo_strformat("<<C:1>>", characterName) == formattedReceivedBy then
            return { characterName = characterName, displayName = GetUnitDisplayName(unitTag), platformDisplayName = GetUnitPlatformDisplayName(unitTag) }
        end
    end
    return nil
end

--- @param receivedBy string Character name from EVENT_LOOT_RECEIVED
--- @return string Colored chat link per ChatPlayerDisplayOptions
function ChatAnnouncements.FormatGroupLootRecipient(receivedBy)
    local entry = ChatAnnouncements.GetGroupLootMemberEntry(receivedBy)
    local characterName = zo_strformat("<<C:1>>", receivedBy)
    local displayName = ""
    local platformDisplayName = ""
    if entry then
        characterName = entry.characterName
        displayName = entry.displayName or ""
        platformDisplayName = entry.platformDisplayName or ""
    end
    return ZO_SELECTED_TEXT:Colorize(ChatAnnouncements.ResolveNameLink(characterName, displayName, platformDisplayName))
end

-- EVENT_GROUP_TYPE_CHANGED
--- @param eventId integer
--- @param largeGroup boolean
function ChatAnnouncements.OnGroupTypeChanged(eventId, largeGroup)
    -- Same classification (already large and another member joins, or a door replay) is not a reclassification.
    if S.g_lastLargeGroup == largeGroup then
        return
    end
    local hadPreviousLargeGroup = S.g_lastLargeGroup ~= nil
    S.g_lastLargeGroup = largeGroup
    if not hadPreviousLargeGroup then
        return
    end

    local message
    if largeGroup then
        message = chatAnnouncementInLargeGroupText
    else
        message = chatAnnouncementInSmallGroupText
    end

    if ChatAnnouncements.SV.Group.GroupCA then
        ChatOutput:Print(message, true)
    end
    if ChatAnnouncements.SV.Group.GroupAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
    end
end

-- EVENT_GROUP_ELECTION_NOTIFICATION_ADDED
--- @param eventId integer
function ChatAnnouncements.VoteNotify(eventId)
    local electionType, timeRemainingSeconds, electionDescriptor, targetUnitTag = GetGroupElectionInfo()
    if electionType == GROUP_ELECTION_TYPE_GENERIC_UNANIMOUS then -- Ready Check
        if ChatAnnouncements.SV.Group.GroupVoteCA then
            ChatOutput:Print(groupElectionReadyCheckMessageText, true)
        end
        if ChatAnnouncements.SV.Group.GroupVoteAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, groupElectionReadyCheckMessageText)
        end
    end

    if electionType == GROUP_ELECTION_TYPE_KICK_MEMBER then -- Vote Kick
        local kickMemberName = GetUnitName(targetUnitTag)
        local kickMemberAccountName = GetUnitDisplayName(targetUnitTag)
        local kickMemberPlatformDisplayName = GetUnitPlatformDisplayName(targetUnitTag)

        if ChatAnnouncements.SV.Group.GroupVoteCA then
            local finalName = ChatAnnouncements.ResolveNameLink(kickMemberName, kickMemberAccountName, kickMemberPlatformDisplayName)
            local message = zo_strformat(groupfinderVotekickStartFormat, finalName)
            ChatOutput:Print(message, true)
        end
        if ChatAnnouncements.SV.Group.GroupVoteAlert then
            local finalAlertName = ChatAnnouncements.ResolveNameNoLink(kickMemberName, kickMemberAccountName, kickMemberPlatformDisplayName)
            local alertText = zo_strformat(groupfinderVotekickStartFormat, finalAlertName)
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alertText)
        end
    end
end

-- EVENT_GROUPING_TOOLS_NO_LONGER_LFG
--- @param eventId integer
function ChatAnnouncements.LFGLeft(eventId)
    S.g_leaveLFGOverride = true
end

-- EVENT_PLEDGE_OF_MARA_OFFER - EVENT HANDLER
--- @param eventId integer
--- @param characterName string
--- @param isSender boolean
--- @param displayName string
function ChatAnnouncements.MaraOffer(eventId, characterName, isSender, displayName)
    -- Display CA
    if ChatAnnouncements.SV.Social.PledgeOfMaraCA then
        local finalName = ChatAnnouncements.ResolveNameLink(characterName, displayName)
        if isSender then
            ChatOutput:Print(zo_strformat(pledgeOfMaraSenderMessageFormat, finalName), true)
        else
            ChatOutput:Print(zo_strformat(pledgeOfMaraMessageFormat, finalName), true)
        end
    end

    -- Display Alert
    if ChatAnnouncements.SV.Social.PledgeOfMaraAlert then
        local finalAlertName = ChatAnnouncements.ResolveNameNoLink(characterName, displayName)
        local alertString
        if isSender then
            alertString = zo_strformat(pledgeOfMaraSenderMessageFormat, finalAlertName)
        else
            alertString = zo_strformat(pledgeOfMaraMessageFormat, finalAlertName)
        end
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alertString)
    end
end

-- EVENT_DUEL_STARTED -- EVENT HANDLER
--- @param eventId integer
function ChatAnnouncements.DuelStarted(eventId)
    -- Display CA
    if ChatAnnouncements.SV.Social.DuelStartCA or ChatAnnouncements.SV.Social.DuelStartAlert then
        local message
        local formattedIcon = zo_iconFormat("EsoUI/Art/HUD/HUD_Countdown_Badge_Dueling.dds", 16, 16)
        if ChatAnnouncements.SV.Social.DuelStartOptions == 1 then
            message = zo_strformat(duelStartedWithIconFormat, formattedIcon)
        elseif ChatAnnouncements.SV.Social.DuelStartOptions == 2 then
            message = duelStartedText
        elseif ChatAnnouncements.SV.Social.DuelStartOptions == 3 then
            message = zo_strformat("<<1>>", formattedIcon)
        end

        if ChatAnnouncements.SV.Social.DuelStartCA then
            ChatOutput:Print(message, true)
        end

        if ChatAnnouncements.SV.Social.DuelStartAlert then
            ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, message)
        end
    end

    -- Play sound if CSA is not enabled
    if not ChatAnnouncements.SV.Social.DuelStartCSA then
        PlaySound(SOUNDS.DUEL_START)
    end
end

function ChatAnnouncements.ResetStackSplit()
    S.g_stackSplit = false
    eventManager:UnregisterForUpdate(moduleName .. "StackTracker")
end

function ChatAnnouncements.PrintQueuedMessages()
    local messageTypes =
    {
        "NOTIFICATION",
        "QUEST_POI",
        "QUEST",
        "EXPERIENCE",
        "EXPERIENCE LEVEL",
        "SKILL GAIN",
        "SKILL MORPH",
        "SKILL LINE",
        "SKILL",
        "CURRENCY POSTAGE",
        "QUEST LOOT REMOVE",
        "CONTAINER",
        "CURRENCY",
        "QUEST LOOT ADD",
        "LOOT",
        "ANTIQUITY",
        "COLLECTIBLE",
        "ACHIEVEMENT",
        "DISPLAY",
        "MESSAGE"
    }

    for _, messageType in pairs(messageTypes) do
        for i = 1, #ChatAnnouncements.QueuedMessages do
            local message = ChatAnnouncements.QueuedMessages[i]
            if message and message.message ~= "" and message.type == messageType then
                if messageType == "QUEST LOOT REMOVE" then
                    local itemId = message.itemId
                    if not S.g_questItemAdded[itemId] then
                        ChatOutput:Print(message.message)
                    end
                elseif messageType == "CONTAINER" or messageType == "LOOT" then
                    ChatAnnouncements.ResolveItemMessage(message.message, message.formattedRecipient, message.color, message.logPrefix, message.totalString, message.groupLoot, message.guildAnnounceGuildId)
                elseif messageType == "QUEST LOOT ADD" then
                    local itemId = message.itemId
                    if not S.g_questItemRemoved[itemId] then
                        ChatOutput:Print(message.message)
                    end
                else
                    local isSystem = message.isSystem or false
                    ChatOutput:Print(message.message, isSystem)
                end
            end
        end
    end

    ZO_ClearTable(ChatAnnouncements.QueuedMessages)
    ChatAnnouncements.QueuedMessagesCounter = 1
end

local mementoTable =
{
    [10287] = slashcmdsCollectibleCakeText,
    [1167] = slashcmdsCollectiblePieText,
    [1168] = slashcmdsCollectibleMeadText,
    [479] = slashcmdsCollectibleWitchText,
}

function ChatAnnouncements.AnnounceMemento()
    local string = mementoTable[LUIE.LastMementoUsed] or nil
    if string == nil then
        LUIE.LastMementoUsed = 0
        return
    end

    local link = GetCollectibleLink(LUIE.LastMementoUsed, B.linkBrackets[ChatAnnouncements.SV.BracketOptionCollectibleUse])
    local name = GetCollectibleName(LUIE.LastMementoUsed)
    local icon = GetCollectibleIcon(LUIE.LastMementoUsed)

    local formattedIcon = ChatAnnouncements.SV.Collectibles.CollectibleUseIcon and ("|t16:16:" .. icon .. "|t ") or ""

    local message = zo_strformat(string, link, formattedIcon)
    local alert = zo_strformat(string, name, "")

    if message and ChatAnnouncements.SV.Collectibles.CollectibleUseCA or LUIE.LastMementoUsed > 0 then
        message = ColorizeColors.CollectibleUseColorize:Colorize(message)
        ChatOutput:Print(message)
    end
    if alert and ChatAnnouncements.SV.Collectibles.CollectibleUseAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alert)
    end

    LUIE.LastMementoUsed = 0
end

--- @param eventId integer
--- @param result integer
--- @param isAttemptingActivation boolean
function ChatAnnouncements.CollectibleUsed(eventId, result, isAttemptingActivation)
    if result ~= COLLECTIBLE_USAGE_BLOCK_REASON_NOT_BLOCKED then
        return
    end
    local latency = GetLatency()
    latency = latency + 100
    zo_callLater(ChatAnnouncements.CollectibleResult, latency)
end

function ChatAnnouncements.CollectibleResult()
    ChatAnnouncements.AnnounceMemento()

    local newAssistant = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_ASSISTANT, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newCompanion = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_COMPANION, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newVanity = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_VANITY_PET, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newSpecial = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_ABILITY_FX_OVERRIDE, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newHat = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_HAT, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newHair = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_HAIR, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newHeadMark = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_HEAD_MARKING, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newFacialHair = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_FACIAL_HAIR_HORNS, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newMajorAdorn = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_FACIAL_ACCESSORY, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newMinorAdorn = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_PIERCING_JEWELRY, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newCostume = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_COSTUME, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newBodyMarking = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_BODY_MARKING, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newSkin = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_SKIN, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newPersonality = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_PERSONALITY, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
    local newPolymorph = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_POLYMORPH, GAMEPLAY_ACTOR_CATEGORY_PLAYER)

    if newAssistant ~= S.currentAssistant then
        if newAssistant == 0 then
            S.lastCollectibleUsed = S.currentAssistant
        else
            S.lastCollectibleUsed = newAssistant
            -- S.currentCompanion = newAssistant -- fixes summoning assistant, if companion already summoned, from using sys message/icon of old companion instead of new assistant
        end
    end
    if newCompanion ~= S.currentCompanion then
        if newCompanion == 0 then
            S.lastCollectibleUsed = S.currentCompanion
        else
            S.lastCollectibleUsed = newCompanion
        end
    end
    if newVanity ~= S.currentVanity then
        if newVanity == 0 then
            S.lastCollectibleUsed = S.currentVanity
        else
            S.lastCollectibleUsed = newVanity
        end
    end
    if newSpecial ~= S.currentSpecial then
        if newSpecial == 0 then
            S.lastCollectibleUsed = S.currentSpecial
        else
            S.lastCollectibleUsed = newSpecial
        end
    end
    if newHat ~= S.currentHat then
        if newHat == 0 then
            S.lastCollectibleUsed = S.currentHat
        else
            S.lastCollectibleUsed = newHat
        end
    end
    if newHair ~= S.currentHair then
        if newHair == 0 then
            S.lastCollectibleUsed = S.currentHair
        else
            S.lastCollectibleUsed = newHair
        end
    end
    if newHeadMark ~= S.currentHeadMark then
        if newHeadMark == 0 then
            S.lastCollectibleUsed = S.currentHeadMark
        else
            S.lastCollectibleUsed = newHeadMark
        end
    end
    if newFacialHair ~= S.currentFacialHair then
        if newFacialHair == 0 then
            S.lastCollectibleUsed = S.currentFacialHair
        else
            S.lastCollectibleUsed = newFacialHair
        end
    end
    if newMajorAdorn ~= S.currentMajorAdorn then
        if newMajorAdorn == 0 then
            S.lastCollectibleUsed = S.currentMajorAdorn
        else
            S.lastCollectibleUsed = newMajorAdorn
        end
    end
    if newMinorAdorn ~= S.currentMinorAdorn then
        if newMinorAdorn == 0 then
            S.lastCollectibleUsed = S.currentMinorAdorn
        else
            S.lastCollectibleUsed = newMinorAdorn
        end
    end
    if newCostume ~= S.currentCostume then
        if newCostume == 0 then
            S.lastCollectibleUsed = S.currentCostume
        else
            S.lastCollectibleUsed = newCostume
        end
    end
    if newBodyMarking ~= S.currentBodyMarking then
        if newBodyMarking == 0 then
            S.lastCollectibleUsed = S.currentBodyMarking
        else
            S.lastCollectibleUsed = newBodyMarking
        end
    end
    if newSkin ~= S.currentSkin then
        if newSkin == 0 then
            S.lastCollectibleUsed = S.currentSkin
        else
            S.lastCollectibleUsed = newSkin
        end
    end
    if newPersonality ~= S.currentPersonality then
        if newPersonality == 0 then
            S.lastCollectibleUsed = S.currentPersonality
        else
            S.lastCollectibleUsed = newPersonality
        end
    end
    if newPolymorph ~= S.currentPolymorph then
        if newPolymorph == 0 then
            S.lastCollectibleUsed = S.currentPolymorph
        else
            S.lastCollectibleUsed = newPolymorph
        end
    end

    for harvestingType = PLAYER_FX_WHILE_HARVESTING_TYPE_ITERATION_BEGIN, PLAYER_FX_WHILE_HARVESTING_TYPE_ITERATION_END do
        if I.IsPlayerFxHarvestTypeTracked(harvestingType) then
            local newPlayerFxHarvest = I.GetActivePlayerFxHarvestCollectibleId(harvestingType)
            local previousPlayerFxHarvest = S.currentPlayerFxHarvest[harvestingType] or 0
            if newPlayerFxHarvest ~= previousPlayerFxHarvest then
                if newPlayerFxHarvest == 0 then
                    S.lastCollectibleUsed = previousPlayerFxHarvest
                else
                    S.lastCollectibleUsed = newPlayerFxHarvest
                end
                S.currentPlayerFxHarvest[harvestingType] = newPlayerFxHarvest
            end
        end
    end

    local newPlayerFxAbility = I.GetActivePlayerFxAbilityCollectibleId()
    if newPlayerFxAbility ~= S.currentPlayerFxAbility then
        if newPlayerFxAbility == 0 then
            S.lastCollectibleUsed = S.currentPlayerFxAbility
        else
            S.lastCollectibleUsed = newPlayerFxAbility
        end
        S.currentPlayerFxAbility = newPlayerFxAbility
    end

    S.currentAssistant = newAssistant
    S.currentCompanion = newCompanion
    S.currentVanity = newVanity
    S.currentSpecial = newSpecial
    S.currentHat = newHat
    S.currentHair = newHair
    S.currentHeadMark = newHeadMark
    S.currentFacialHair = newFacialHair
    S.currentMajorAdorn = newMajorAdorn
    S.currentMinorAdorn = newMinorAdorn
    S.currentCostume = newCostume
    S.currentBodyMarking = newBodyMarking
    S.currentSkin = newSkin
    S.currentPersonality = newPersonality
    S.currentPolymorph = newPolymorph

    -- If neither menu option is enabled, then bail out here
    if not (ChatAnnouncements.SV.Collectibles.CollectibleUseCA or ChatAnnouncements.SV.Collectibles.CollectibleUseAlert) then
        if not LUIE.SlashCollectibleOverride then
            S.lastCollectibleUsed = 0
            return
        end
    end

    if S.lastCollectibleUsed == 0 then
        LUIE.SlashCollectibleOverride = false
        return
    end
    local collectibleType = GetCollectibleCategoryType(S.lastCollectibleUsed)

    local message
    local alert
    local link = GetCollectibleLink(S.lastCollectibleUsed, B.linkBrackets[ChatAnnouncements.SV.BracketOptionCollectibleUse])
    local name = GetCollectibleName(S.lastCollectibleUsed)
    local nickname = GetCollectibleNickname(S.lastCollectibleUsed)
    local icon = GetCollectibleIcon(S.lastCollectibleUsed)
    local formattedIcon = ChatAnnouncements.SV.Collectibles.CollectibleUseIcon and ("|t16:16:" .. icon .. "|t ") or ""

    -- Vanity
    if collectibleType == COLLECTIBLE_CATEGORY_TYPE_VANITY_PET and (ChatAnnouncements.SV.Collectibles.CollectibleUseCategory10 or LUIE.SlashCollectibleOverride) then
        if GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_VANITY_PET, GAMEPLAY_ACTOR_CATEGORY_PLAYER) > 0 then
            if ChatAnnouncements.SV.Collectibles.CollectibleUsePetNickname and nickname then
                message = zo_strformat(slashcmdsCollectibleSummonNnFormat, link, nickname, formattedIcon)
                alert = zo_strformat(slashcmdsCollectibleSummonNnFormat, name, nickname, "")
            else
                message = zo_strformat(slashcmdsCollectibleSummonFormat, link, formattedIcon)
                alert = zo_strformat(slashcmdsCollectibleSummonFormat, name, "")
            end
        else
            if ChatAnnouncements.SV.Collectibles.CollectibleUsePetNickname and nickname then
                message = zo_strformat(slashcmdsCollectibleUnsummonNnFormat, link, nickname, formattedIcon)
                alert = zo_strformat(slashcmdsCollectibleUnsummonNnFormat, name, nickname, "")
            else
                message = zo_strformat(slashcmdsCollectibleUnsummonFormat, link, formattedIcon)
                alert = zo_strformat(slashcmdsCollectibleUnsummonFormat, name, "")
            end
        end
    end

    -- Assistants / Companions
    if (collectibleType == COLLECTIBLE_CATEGORY_TYPE_ASSISTANT or collectibleType == COLLECTIBLE_CATEGORY_TYPE_COMPANION) and (ChatAnnouncements.SV.Collectibles.CollectibleUseCategory7 or LUIE.SlashCollectibleOverride) then
        local activeAssistant = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_ASSISTANT, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
        local activeCompanion = GetActiveCollectibleByType(COLLECTIBLE_CATEGORY_TYPE_COMPANION, GAMEPLAY_ACTOR_CATEGORY_PLAYER)

        -- If summoning a new assistant/companion
        if (collectibleType == COLLECTIBLE_CATEGORY_TYPE_ASSISTANT and activeAssistant > 0) or
        (collectibleType == COLLECTIBLE_CATEGORY_TYPE_COMPANION and activeCompanion > 0) then
            message = zo_strformat(slashcmdsCollectibleSummonFormat, link, formattedIcon)
            alert = zo_strformat(slashcmdsCollectibleSummonFormat, name, "")
        else
            -- If dismissing the current assistant/companion
            message = zo_strformat(slashcmdsCollectibleUnsummonFormat, link, formattedIcon)
            alert = zo_strformat(slashcmdsCollectibleUnsummonFormat, name, "")
        end
    end

    -- Special / Appearance / Customized Actions
    if collectibleType == COLLECTIBLE_CATEGORY_TYPE_ABILITY_FX_OVERRIDE or collectibleType == COLLECTIBLE_CATEGORY_TYPE_HAT or collectibleType == COLLECTIBLE_CATEGORY_TYPE_HAIR or collectibleType == COLLECTIBLE_CATEGORY_TYPE_HEAD_MARKING or collectibleType == COLLECTIBLE_CATEGORY_TYPE_FACIAL_HAIR_HORNS or collectibleType == COLLECTIBLE_CATEGORY_TYPE_FACIAL_ACCESSORY or collectibleType == COLLECTIBLE_CATEGORY_TYPE_PIERCING_JEWELRY or collectibleType == COLLECTIBLE_CATEGORY_TYPE_COSTUME or collectibleType == COLLECTIBLE_CATEGORY_TYPE_BODY_MARKING or collectibleType == COLLECTIBLE_CATEGORY_TYPE_SKIN or collectibleType == COLLECTIBLE_CATEGORY_TYPE_PERSONALITY or collectibleType == COLLECTIBLE_CATEGORY_TYPE_POLYMORPH or collectibleType == COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE then
        local categoryString
        if collectibleType == COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE then
            local overrideType = GetCollectiblePlayerFxOverrideType(S.lastCollectibleUsed)
            if overrideType == PLAYER_FX_OVERRIDE_TYPE_HARVEST then
                local harvestType = GetCollectiblePlayerFxWhileHarvestingType(S.lastCollectibleUsed)
                categoryString = GetString("SI_PLAYERFXWHILEHARVESTINGTYPE", harvestType)
            elseif overrideType == PLAYER_FX_OVERRIDE_TYPE_ABILITY then
                local abilityType = GetCollectiblePlayerFxOverrideAbilityType(S.lastCollectibleUsed)
                categoryString = GetString("SI_PLAYERFXOVERRIDEABILITYTYPE", abilityType)
            else
                categoryString = collectiblecategorytype29Text
            end
        else
            categoryString = (collectibleType == COLLECTIBLE_CATEGORY_TYPE_ABILITY_FX_OVERRIDE) and collectiblecategorytype30Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_HAT) and collectiblecategorytype10Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_HAIR) and collectiblecategorytype13Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_HEAD_MARKING) and collectiblecategorytype17Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_FACIAL_HAIR_HORNS) and collectiblecategorytype14Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_FACIAL_ACCESSORY) and collectiblecategorytype15Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_PIERCING_JEWELRY) and collectiblecategorytype16Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_COSTUME) and collectiblecategorytype4Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_BODY_MARKING) and collectiblecategorytype18Text or
                (collectibleType == COLLECTIBLE_CATEGORY_TYPE_SKIN) and collectiblecategorytype11Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_PERSONALITY) and collectiblecategorytype9Text or (collectibleType == COLLECTIBLE_CATEGORY_TYPE_POLYMORPH) and collectiblecategorytype12Text
        end

        if (collectibleType == COLLECTIBLE_CATEGORY_TYPE_ABILITY_FX_OVERRIDE and (ChatAnnouncements.SV.Collectibles.CollectibleUseCategory12 or LUIE.SlashCollectibleOverride))
        or (collectibleType ~= COLLECTIBLE_CATEGORY_TYPE_ABILITY_FX_OVERRIDE and (ChatAnnouncements.SV.Collectibles.CollectibleUseCategory3 or LUIE.SlashCollectibleOverride)) then
            local isActive
            if collectibleType == COLLECTIBLE_CATEGORY_TYPE_PLAYER_FX_OVERRIDE then
                isActive = IsCollectibleActive(S.lastCollectibleUsed, GAMEPLAY_ACTOR_CATEGORY_PLAYER)
            else
                isActive = GetActiveCollectibleByType(GetCollectibleCategoryType(S.lastCollectibleUsed), GAMEPLAY_ACTOR_CATEGORY_PLAYER) > 0
            end
            if isActive then
                message = zo_strformat(slashcmdsCollectibleUseCategoryFormat, categoryString, link, formattedIcon)
                alert = zo_strformat(slashcmdsCollectibleUseCategoryFormat, categoryString, name, "")
            else
                message = zo_strformat(slashcmdsCollectibleDisableCategoryFormat, categoryString, link, formattedIcon)
                alert = zo_strformat(slashcmdsCollectibleDisableCategoryFormat, categoryString, name, "")
            end
        end
    end

    if message and ChatAnnouncements.SV.Collectibles.CollectibleUseCA or LUIE.SlashCollectibleOverride then
        message = ColorizeColors.CollectibleUseColorize:Colorize(message)
        ChatOutput:Print(message)
    end
    if alert and ChatAnnouncements.SV.Collectibles.CollectibleUseAlert then
        ZO_Alert(UI_ALERT_CATEGORY_ALERT, nil, alert)
    end

    S.lastCollectibleUsed = 0
    LUIE.SlashCollectibleOverride = false
end
