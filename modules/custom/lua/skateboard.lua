-----------------------------------
-- Skateboard mount (XI: Forever Offline, 2026-12-03, the user: the ChatGPT prototype, "impliment this")
--
-- A SURPRISE (the user: "i want it to be a suprise so we wont mention it in the notes"): no patch note, no guide, no
-- line in !mounts, and nothing here tells a player it exists before they have it.
--
-- A new mount, not a replacement: the game's mount 50 = the server's mount 51 (xi.mount.SKATEBOARD), key item 3122
-- (xi.keyItem.SKATEBOARD_COMPANION). Its model and menu text are put in the game files by the launcher
-- (FFXISOLO\forever_skateboard.py).
--
-- How it is found (the user: "obtainable by drop via ventures ... not in beta gifts"): a squad that comes home from a
-- venture may bring it along. One roll a venture, main.SKATEBOARD_VENTURE_CHANCE percent for each hour they were
-- out (1 = 12% for a 12-hour venture; a venture called home early counts the hours it lasted), until the character
-- has it. A key item cannot go through the delivery box like the venture's items, so it is handed over here, at the
-- moment the squad reports back in the game (squad_ventures.lua V.homeHooks). It is in no drop, milestone or random
-- list of mounts.lua, and not a beta gift.
--
-- Riding follows the mount rules (level 20, Chocobo License, a whistle charge, no enmity, 30 min) with one difference:
-- it can also be ridden in towns, and in dungeons when main.SKATEBOARD_ZONES is 2 (C++: mountutils::canRide, used by
-- /mount, the zone lines and arriving in an area). Never in a Mog House, an instanced area or Dynamis. Its pace is
-- main.SKATEBOARD_SPEED. /jump on the board is an ollie (C++: packets/c2s/0x11d_jump.cpp plays the model's 'olie'
-- routine).
--
-- GM only (a player typing these gets nothing, so they give nothing away):
--   !skateboard               what you have, where it can be ridden, the venture chance
--   !skateboard give|take     the key item
--   !skateboard venture       hands it over the way a venture would (to see the lines)
--   !ollie [tag]              plays a routine of the mount's model on yourself; default 'olie'
-----------------------------------
require('modules/module_utils')

local m = {} -- (a plain table: this file overrides nothing, and a Module:new with no overrides logs "No overrides declared" as an error at every server start)

xi.xifoSkateboard = xi.xifoSkateboard or {}
local S = xi.xifoSkateboard

S.MOUNT     = (xi.mount and xi.mount.SKATEBOARD) or 51
S.KEY_ITEM  = (xi.keyItem and xi.keyItem.SKATEBOARD_COMPANION) or 3122
S.NAME      = 'Skateboard'
S.MAX_HOURS = 12 -- the longest venture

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
-- Ventures: a squad may bring it home
-----------------------------------
-- percent for a venture that lasted this many hours
S.ventureChance = function(hours)
    local perHour = tonumber(xi.settings.main.SKATEBOARD_VENTURE_CHANCE) or 0
    hours = math.max(0, math.min(S.MAX_HOURS, tonumber(hours) or 0))
    return math.max(0, math.min(100, perHour * hours))
end

local function mountsOn()
    local M = xi.xifoMounts
    if M and type(M.enabled) == 'function' then
        return M.enabled()
    end

    return true
end

-- the hand-over itself, with its lines. Returns true when the character got it.
S.find = function(player, camp, tell)
    tell = tell or say
    if not S.give(player) then
        return false
    end

    tell(player, string.format('...and one more thing. Somewhere around %s they picked up a skateboard. Nobody will say who rode it home.',
        camp or 'camp'))
    tell(player, 'New mount: Skateboard! Ride it from the Mounts menu or with /mount skateboard (level 20 and a Chocobo License needed). It rolls through towns too. Try /jump.')
    return true
end

-- squad_ventures.lua calls this once for every venture that comes home (venture: id, camp, hours, mates)
S.onVentureHome = function(player, venture, tell)
    if S.has(player) or not mountsOn() then
        return false
    end

    local chance = S.ventureChance(venture and venture.hours)
    if chance <= 0 or math.random() * 100 >= chance then
        return false
    end

    return S.find(player, venture.camp, tell)
end

do
    local ok, ventures = pcall(require, 'modules/custom/lua/squad_ventures')
    if ok and type(ventures) == 'table' then
        ventures.homeHooks = ventures.homeHooks or {}
        ventures.homeHooks.skateboard = function(player, venture, tell)
            return S.onVentureHome(player, venture, tell)
        end
    else
        print('[skateboard] Ventures not found: the skateboard cannot be found on ventures (' .. tostring(ventures) .. ')')
    end
end

-----------------------------------
-- !skateboard [give|take|venture] (GM)
-----------------------------------
local cmd = {}
cmd.cmdprops = { permission = 1, parameters = 's' }

cmd.onTrigger = function(player, action)
    action = action and string.lower(action) or ''

    if action == 'give' then
        if S.give(player) then
            say(player, 'Skateboard companion added. Open the Mounts menu or type /mount skateboard (level 20, a Chocobo License and a whistle charge needed).')
        else
            say(player, 'You already have the Skateboard companion.')
        end
    elseif action == 'take' then
        if S.riding(player) then
            player:delStatusEffectSilent(xi.effect.MOUNTED)
        end

        player:delKeyItem(S.KEY_ITEM)
        say(player, 'Skateboard companion removed.')
    elseif action == 'venture' then
        if not S.find(player, 'the test camp') then
            say(player, 'You already have the Skateboard companion (!skateboard take first).')
        end
    else
        say(player, string.format('Skateboard: %s. It can be ridden %s. Ventures: %s%% an hour (%s%% for 12 hours)%s. /jump while riding is an ollie.',
            S.has(player) and 'you have it' or 'you don\'t have it yet', S.zonesText(),
            tostring(S.ventureChance(1)), tostring(S.ventureChance(12)), mountsOn() and '' or ', but mounts are switched off'))
    end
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
