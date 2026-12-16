-----------------------------------
-- Crystal Boy thank-you tablets (XI: Forever Offline)
-- (2026-12-12) The user: "we will also send this one out to every player in their delivery box, a one time thank you."
-- (2026-12-14, Hurami: "we'll also send a copy to everyone in game too, for the beta testers") the same for the new
-- games: Flappy Moogle (8111) and Forever Folk (8112, only while FOLK_OPEN: its ROM does not ship, see
-- crystalboy_quests.lua). Each tablet is also a Gobbiebag part Bluffnix mends (Parts II-IV).
--
-- For each tablet:
--   * a character that exists when it arrives: one in the delivery box at the next log in, once
--   * a character made afterwards: nothing here. It earns the tablet from Bluffnix, like every other Recollection.
--   Bot players never get one. A character that already has one anywhere is only marked.
--
-- Markers: 1 = sent to the delivery box, 2 = nothing to send (made afterwards, or had one already).
-- crystalboy_quests.lua reads 1 as "this character has it" (one waiting in the delivery box is invisible to the game's
-- own check), so Bluffnix never asks materials for a second one. Keep the two files in step.
-- Nothing is sent while the item is not on the server (custom/sql/crystalboy_items.sql not loaded): it waits.
--
-- (2026-12-15, Hurami: "dont send it to everyone but if theyve done it make sure they get it retroactively") Hex Pop
-- (8113, the Spire Recollection) is not a gift to everyone: it goes only to a character that had finished Gobbiebag
-- Part V before Part V gave it (then a plain bag quest). Decided once, at the first log in after this update: finished
-- Part V -> sent (or marked, if one is had already); not finished -> marked 2, and Bluffnix gives it with Part V.
-- (2026-12-15) "had already" counts the trove too (XITrove): a tablet stored there must not bring a second Rare copy.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('duel_recollection_gift')

local FOLK_OPEN = true -- (keep in step with crystalboy_quests.lua)

local GIFTS =
{
    { item = 8110, marker = '[CB]DuelGift',   text = 'the Duel Recollection, a fighting game for your Crystal Boy!' },
    { item = 8111, marker = '[CB]FlappyGift', text = 'the Moogle Recollection: Flappy Moogle for your Crystal Boy!' },
    { item = 8112, marker = '[CB]FolkGift',   text = 'the Folk Recollection: Forever Folk for your Crystal Boy!', open = FOLK_OPEN },
    { item = 8113, marker = '[CB]HexPopGift', text = 'the Spire Recollection: Hex Pop! for your Crystal Boy, for the Gobbiebag Part V you finished!',
      only = function(player) -- finished Part V already
          local id = xi.quest and xi.quest.id and xi.quest.id.jeuno and xi.quest.id.jeuno.THE_GOBBIEBAG_PART_V
          return id ~= nil and player:hasCompletedQuest(xi.questLog.JEUNO, id)
      end },
}

-- (2026-12-15) one stored in XITrove counts as had (see crystalboy_quests.lua, inTrove: keep the two in step)
local function inTrove(player, id)
    if XiTrovePage == nil then return false end
    local after = 0
    for _ = 1, 40 do
        local ok, page = pcall(XiTrovePage, player, after, 50)
        if not ok or type(page) ~= 'table' or not page.ok or type(page.rows) ~= 'table' then return false end
        for _, row in ipairs(page.rows) do
            if row.itemId == id then return true end
            after = row.id or after
        end
        if not page.more then return false end
    end
    return false
end

local function has(player, id)
    return player:hasItem(id) or inTrove(player, id)
end

local function isBot(player)
    if player:getCharVar('[Bot]Started') ~= 0 then
        return true
    end

    return BotIsBot ~= nil and BotIsBot(player:getID()) and true or false
end

local function onServer(item)
    return GetItemByID == nil or GetItemByID(item) ~= nil
end

local function active(g)
    return g.open ~= false
end

m:addOverride('xi.player.charCreate', function(player)
    super(player)
    for _, g in ipairs(GIFTS) do
        if active(g) and player:getCharVar(g.marker) == 0 then
            player:setCharVar(g.marker, 2)
        end
    end
end)

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    local result = super(player, firstLogin, zoning)
    if zoning or isBot(player) then
        return result
    end

    local told = false
    for _, g in ipairs(GIFTS) do
        if active(g) and player:getCharVar(g.marker) == 0 then
            -- (a character whose creation this file did not see, e.g. made while the module was off, still counts as new)
            if firstLogin or has(player, g.item) or (g.only and not g.only(player)) then
                player:setCharVar(g.marker, 2)
            elseif SendItemToDeliveryBox ~= nil and onServer(g.item) then
                -- marked first, so a send never repeats; only a clear failure (2-4) is tried again at the next login
                player:setCharVar(g.marker, 1)
                local code = tonumber(SendItemToDeliveryBox(player:getName(), g.item, 1, 'Forever Offline'))
                if code ~= nil and code >= 2 then
                    player:setCharVar(g.marker, 0)
                    print(string.format('[duel_recollection_gift] delivery box send of %d for %s failed (code %d)', g.item, player:getName(), code))
                else
                    player:printToPlayer('A thank-you from the XI: Forever Offline team is in your delivery box: ' .. g.text, xi.msg.channel.SYSTEM_3)
                    told = true
                end
            end
        end
    end

    if told and not has(player, 8100) then
        player:printToPlayer('No Crystal Boy yet? Bluffnix in Lower Jeuno mends one (the first Gobbiebag quest).', xi.msg.channel.SYSTEM_3)
    end

    return result
end)

return m
