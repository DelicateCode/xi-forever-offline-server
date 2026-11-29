-----------------------------------
-- Your nation in 1st place (XI: Forever Offline, 2026-11-29; Akiraheaven asked for a way to pick the nation in 1st
-- place, to get the 1st-place shop items and the rest; the user: a switch, off by default, on = your nation is #1)
--
-- main.CONQUEST_OWN_FIRST: 0 = off (the default: the conquest tally decides, as in the era), 1 = on.
-- On: every game script that asks for a nation's conquest place (GetNationRank: shops, Conquest Overseers, signet,
-- guards) hears 1st for the nation of any player character who has logged in since the server started (bots don't
-- count). The real tally and region control don't change; the other nations keep their own places, so two nations can
-- both be 1st when yours wasn't.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('conquest_own_first')

local ourNations = {}

local function switchOn()
    local v = xi.settings.main.CONQUEST_OWN_FIRST
    return v == true or (tonumber(v) or 0) ~= 0
end

local function isBot(player)
    if player:getCharVar('[Bot]Started') ~= 0 then
        return true
    end

    return BotIsBot ~= nil and BotIsBot(player:getID()) and true or false
end

if CONQUEST_OWN_FIRST_ORIGINAL == nil and type(GetNationRank) == 'function' then
    CONQUEST_OWN_FIRST_ORIGINAL = GetNationRank -- (global: kept once, so a module reload doesn't wrap twice)
end

if CONQUEST_OWN_FIRST_ORIGINAL ~= nil then
    GetNationRank = function(nation)
        if switchOn() and nation ~= nil and ourNations[tonumber(nation) or -1] then
            return 1
        end

        return CONQUEST_OWN_FIRST_ORIGINAL(nation)
    end
end

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    pcall(function()
        if player:getObjType() == xi.objType.PC and not isBot(player) then
            ourNations[player:getNation()] = true
        end
    end)

    super(player, firstLogin, zoning)
end)

return m
