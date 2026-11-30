-----------------------------------
-- XI: Forever Offline (v0.3.12, 2026-11-25, the user): a Chocobo Egg for everyone
--
-- Every player character gets one Chocobo Egg (faintly warm, item 2312: the one Dabih Jajalioh in Ru'Lude Gardens sells,
-- ready for chocobo raising) in their delivery box at their next login, once. Hardcore and Randomized characters too
-- (items the server sends reach them; only player-to-player sending is closed to them).
-- Not given: to bot players.
-- (2026-11-30, Ricc: Iron characters got none) It used to skip open worlds such as The Hub, where hardcore characters
-- live; the other Forever gifts never did. A visitor's character carries its marker from home, so it still gets one egg.
-- Marker: char var [Gift]Egg0312 (1 = sent). A clear failure (2 = no such player, 3 = no such item, 4 = database
-- error) is tried again at the next login.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('chocobo_egg_gift')

local ITEM  = 2312 -- Chocobo Egg (faintly warm)
local GIVEN = '[Gift]Egg0312'

local function isBot(player)
    if player:getCharVar('[Bot]Started') ~= 0 then
        return true
    end

    return BotIsBot ~= nil and BotIsBot(player:getID()) and true or false
end

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    local result = super(player, firstLogin, zoning)
    if zoning or player:getCharVar(GIVEN) ~= 0 or isBot(player) then
        return result
    end

    -- marked first, so a send can never repeat at every login
    player:setCharVar(GIVEN, 1)
    local code = tonumber(SendItemToDeliveryBox(player:getName(), ITEM, 1, 'Forever Offline'))
    if code ~= nil and code >= 2 then
        player:setCharVar(GIVEN, 0)
        print(string.format('[chocobo_egg_gift] delivery box send for %s failed (code %d)', player:getName(), code))
    else
        player:printToPlayer('A gift from the XI: Forever Offline team is waiting in your delivery box: a Chocobo Egg! Keep it warm.', xi.msg.channel.SYSTEM_3)
    end

    return result
end)

return m
