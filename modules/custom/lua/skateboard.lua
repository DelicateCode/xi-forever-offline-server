-----------------------------------
-- Skateboard mount (XI: Forever Offline, 2026-12-03, the user: the ChatGPT prototype, "impliment this")
--
-- A new mount, not a replacement: the game's mount 50 = the server's mount 51 (xi.mount.SKATEBOARD), key item 3122
-- (xi.keyItem.SKATEBOARD_COMPANION). Its model and menu text are put in the game files by FFXISOLO\forever_skateboard.py.
--
-- Riding follows the mount rules (level 20, Chocobo License, a whistle charge, no enmity, 30 min) with one difference:
-- it can also be ridden in towns, and in dungeons when main.SKATEBOARD_ZONES is 2 (C++: mountutils::canRide, used by
-- /mount, the zone lines and arriving in an area). Never in a Mog House, an instanced area or Dynamis.
-- /jump on the board is an ollie (C++: packets/c2s/0x11d_jump.cpp plays the model's 'olie' routine).
--
-- How players earn it is not decided yet, so nothing here gives it: it is in no drop, milestone or random list of
-- mounts.lua. Until then:
--   !skateboard            what you have and where it can be ridden
--   !skateboard give|take  (GM) the key item, for testing
--   !ollie [tag]           (GM) plays a routine of the mount's model on yourself; default 'olie'
-----------------------------------
require('modules/module_utils')

local m = Module:new('xifo_skateboard')

xi.xifoSkateboard = xi.xifoSkateboard or {}
local S = xi.xifoSkateboard

S.MOUNT    = (xi.mount and xi.mount.SKATEBOARD) or 51
S.KEY_ITEM = (xi.keyItem and xi.keyItem.SKATEBOARD_COMPANION) or 3122
S.NAME     = 'Skateboard'

-- mounts.lua names mounts in its messages from this table; the skateboard is in none of its lists
if xi.xifoMounts and xi.xifoMounts.NAMES then
    xi.xifoMounts.NAMES[S.MOUNT] = S.NAME
end

local function say(player, text)
    player:printToPlayer(text, xi.msg.channel.SYSTEM_3)
end

S.has = function(player)
    return player:hasKeyItem(S.KEY_ITEM)
end

-- where it can be ridden besides the normal mount areas (settings/default/main.lua SKATEBOARD_ZONES)
S.zonesText = function()
    local where = tonumber(xi.settings.main.SKATEBOARD_ZONES) or 0
    if where >= 2 then
        return 'in towns and dungeons too'
    elseif where == 1 then
        return 'in towns too'
    end

    return 'only where every mount can go'
end

S.give = function(player)
    if S.has(player) then
        return false
    end

    player:addKeyItem(S.KEY_ITEM)

    local ID = zones and zones[player:getZoneID()]
    if ID and ID.text and ID.text.KEYITEM_OBTAINED then
        player:messageSpecial(ID.text.KEYITEM_OBTAINED, S.KEY_ITEM)
    end

    return true
end

S.riding = function(player)
    local effect = player:getStatusEffect(xi.effect.MOUNTED)
    return effect ~= nil and effect:getPower() == S.MOUNT
end

-----------------------------------
-- !skateboard [give|take]
-----------------------------------
local cmd = {}
cmd.cmdprops = { permission = 0, parameters = 's' }

cmd.onTrigger = function(player, action)
    action = action and string.lower(action) or ''

    if action == 'give' or action == 'take' then
        if player:getGMLevel() < 1 then
            say(player, 'Only a GM can do that.')
            return
        end

        if action == 'give' then
            if S.give(player) then
                say(player, 'Skateboard companion added. Open the Mounts menu or type /mount skateboard (level 20, a Chocobo License and a whistle charge needed).')
            else
                say(player, 'You already have the Skateboard companion.')
            end
        else
            if S.riding(player) then
                player:delStatusEffectSilent(xi.effect.MOUNTED)
            end

            player:delKeyItem(S.KEY_ITEM)
            say(player, 'Skateboard companion removed.')
        end

        return
    end

    say(player, string.format('Skateboard: %s. It can be ridden %s. /jump while riding is an ollie.',
        S.has(player) and 'you have it' or 'you don\'t have it yet', S.zonesText()))
end

xi.module.registerCommand('skateboard', cmd)

-----------------------------------
-- !ollie [tag] (GM): for trying the model's routines in the game
-----------------------------------
local ollie = {}
ollie.cmdprops = { permission = 1, parameters = 's' }

ollie.onTrigger = function(player, tag)
    tag = tag or 'olie'
    if #tag ~= 4 then
        say(player, 'A routine name has four letters (olie, cdam, coff).')
        return
    end

    if not S.riding(player) then
        say(player, 'Get on the skateboard first (/mount skateboard).')
        return
    end

    player:entityAnimationPacket(tag)
    say(player, 'Played \'' .. tag .. '\'.')
end

xi.module.registerCommand('ollie', ollie)

return m
