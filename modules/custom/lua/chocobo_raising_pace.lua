-----------------------------------
-- Chocobo Raising pace (XI: Forever Offline, 2026-11-29, the user: "a chocobo raising ticker in rates ... the default
-- will be the era"). Launcher Rules > Travel > "Chocobo raising pace" (settings main.CHOCOBO_RAISING_PACE):
--   0 = the era (default): one raising day is one Earth day (adult on day 29, about a month)
--   1 = one Vana'diel week (7 h 41 min) a raising day: adult in about 9 days
--   2 = one Vana'diel day (57.6 min) a raising day: adult in about 28 hours
-- Phoenix's Chocobo Raising counts a chocobo's age as (now - created) / dayLength. So that a chocobo already being
-- raised keeps its age when the pace changes (and doesn't jump to retirement), its start time is rescaled at the
-- owner's next log in (char var [Choco]PaceLen = the day length it was last counted with; 0 = the era's 86400).
-----------------------------------
require('modules/module_utils')
pcall(require, 'scripts/globals/hobbies/chocobo_raising/settings')
-----------------------------------
local m = Module:new('chocobo_raising_pace')

local PACES   = { [0] = 86400, [1] = 27648, [2] = 3456 }
local VAR_LEN = '[Choco]PaceLen'

xi.chocoboRaisingPace = xi.chocoboRaisingPace or {}
local P = xi.chocoboRaisingPace

P.dayLength = function()
    local v = xi.settings and xi.settings.main and tonumber(xi.settings.main.CHOCOBO_RAISING_PACE) or 0
    return PACES[v] or PACES[0]
end

P.apply = function()
    xi.chocoboRaising = xi.chocoboRaising or {}
    xi.chocoboRaising.dayLength = P.dayLength()
end

-- keeps a raised chocobo's age when the pace changed since it was last counted
P.rescale = function(player, now)
    local len = P.dayLength()
    local old = player:getCharVar(VAR_LEN)
    if old <= 0 then
        old = PACES[0]
    end

    if old ~= len then
        local info = player:getChocoboRaisingInfo()
        if info and (info.created or 0) > 0 then
            now = now or GetSystemTime()
            local elapsed = math.max(0, now - info.created)
            info.created = now - math.floor(elapsed * len / old)
            player:setChocoboRaisingInfo(info)
        end
    end

    player:setCharVar(VAR_LEN, len == PACES[0] and 0 or len)
end

P.apply()

m:addOverride('xi.server.onServerStart', function()
    super()
    P.apply()
end)

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    local result = super(player, firstLogin, zoning)
    if not zoning then
        local ok, err = pcall(P.rescale, player)
        if not ok then
            print('[chocobo_raising_pace] ' .. tostring(err))
        end
    end
    return result
end)

return m
