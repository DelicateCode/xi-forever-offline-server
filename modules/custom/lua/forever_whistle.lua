-----------------------------------
-- Forever Whistle (item 23875, XI: Forever Offline, 2026-11-29)
-- The beta testers' mount whistle: its own item (the Chocobo Whistle in the Forever colours; the game files come from
-- FFXISOLO\forever_whistle.py, the rows from modules/custom/sql/forever_whistle.sql). 15 charges.
--   * It calls mounts: the Mounts menu or /mount take it like a Chocobo Whistle and use one of its charges first
--     (src/map/packets/c2s/0x01a_action.cpp). Using the item itself only tells you that.
--   * It never calls a chocobo, so Chocobo Raising and the real Chocobo Whistle are untouched.
--   * Recharge: trade it to a chocobo stable's whistle NPC (the same ones that recharge the Chocobo Whistle) for
--     500 gil a used charge (xi.chocoboRaising.whistle.pricePerCharge, set in mounts.lua).
--
-- Everyone gets one, once (like the shirt, the patch, the track pants and the gloves):
--   * a new character: in their bags at creation (xi.player.charCreate)
--   * a character that already exists: sent to their delivery box at their next login (xi.player.onGameIn)
--   Bot players never get one. A character that already has one anywhere is only marked. Marker: [FWhistle]Given.
--   !betagifts (custom/late/betagifts.lua) gives it back if it's missing.
-----------------------------------
require('modules/module_utils')
pcall(require, 'scripts/globals/hobbies/chocobo_raising/whistle')
-----------------------------------
local m = Module:new('forever_whistle')

local ITEM      = 23875
local GIVEN     = '[FWhistle]Given'
local CHARGES   = 15

xi.foreverWhistle = { item = ITEM, charges = CHARGES, given = GIVEN }

local function say(player, text)
    player:printToPlayer(text, xi.msg.channel.SYSTEM_3)
end

local function isBot(player)
    if player:getCharVar('[Bot]Started') ~= 0 then
        return true
    end

    return BotIsBot ~= nil and BotIsBot(player:getID()) and true or false
end

xi.module.ensureTable('xi.items.forever_whistle')

-- using the whistle itself: it's for mounts only
m:addOverride('xi.items.forever_whistle.onItemCheck', function(target, item, caster)
    if target:isPC() then
        say(target, 'The Forever Whistle calls your mounts: open the Mounts menu or use /mount. Each ride uses one charge.')
    end
    return xi.msg.basic.ITEM_UNABLE_TO_USE
end)

m:addOverride('xi.items.forever_whistle.onItemUse', function(target, user)
end)

-- the gift
m:addOverride('xi.player.charCreate', function(player)
    super(player)
    if isBot(player) or player:getCharVar(GIVEN) ~= 0 then
        return
    end

    if not player:hasItem(ITEM) then
        player:addItem(ITEM)
    end

    player:setCharVar(GIVEN, 1)
end)

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    local result = super(player, firstLogin, zoning)
    if zoning or firstLogin or player:getCharVar(GIVEN) ~= 0 or isBot(player) then
        return result
    end

    if player:hasItem(ITEM) then
        player:setCharVar(GIVEN, 1)
        return result
    end

    -- marked first, so a send never repeats; only a clear failure (2-4) is tried again at the next login
    player:setCharVar(GIVEN, 1)
    local code = tonumber(SendItemToDeliveryBox(player:getName(), ITEM, 1, 'Forever Offline'))
    if code ~= nil and code >= 2 then
        player:setCharVar(GIVEN, 0)
        print(string.format('[forever_whistle] delivery box send for %s failed (code %d)', player:getName(), code))
    else
        say(player, 'Another gift from the XI: Forever Offline team is in your delivery box: the Forever Whistle! It calls your mounts (15 charges; recharge it at a chocobo stable).')
    end

    return result
end)

-- recharging at a stable: trade the Forever Whistle alone to the whistle NPC. No cutscene (the stable's own scene is
-- the Chocobo Whistle's): the price is told and taken, and the whistle comes back full.
local function chargesOf(trade)
    for i = 0, trade:getSlotCount() - 1 do
        local item = trade:getItem(i)
        if item and item:getID() == ITEM then
            return item:getCurrentCharges()
        end
    end
    return nil
end

m:addOverride('xi.chocoboRaising.whistle.onTrade', function(player, npc, trade)
    local W = xi.chocoboRaising and xi.chocoboRaising.whistle
    local events = W and W.events and W.events[player:getZoneID()]
    if events and npcUtil.tradeHasExactly(trade, { ITEM }) then
        local left = chargesOf(trade) or CHARGES
        local used = math.max(0, CHARGES - left)
        local price = used * (W.pricePerCharge or 500)
        if used == 0 then
            say(player, 'Your Forever Whistle is already full.')
            return true
        end

        if player:getGil() < price then
            say(player, string.format('Recharging your Forever Whistle (%d charge%s) costs %d gil.', used, used == 1 and '' or 's', price))
            return true
        end

        player:confirmTrade()
        if player:addItem(ITEM) then
            player:delGil(price)
            say(player, string.format('Your Forever Whistle is recharged: %d charges, for %d gil.', CHARGES, price))
        else
            -- the old whistle is gone; give it back as a new one at the next try
            player:setCharVar(GIVEN, 0)
            say(player, 'There was no room for your Forever Whistle. Free a slot and type !betagifts to get it back.')
        end
        return true
    end

    return super(player, npc, trade)
end)

return m
