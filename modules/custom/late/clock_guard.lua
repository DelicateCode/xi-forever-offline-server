-----------------------------------
-- Clock guard (2026-12-05, Phenomffxi's "Squad recast" report)
-----------------------------------
-- When the PC's clock jumps backwards (waking from sleep with a wrong clock, a Windows/Linux dual boot that reads the
-- hardware clock differently, or the time changed by hand), every timer saved as a real-world time lands in the future:
-- the player's own job ability and spell recasts (the engine keeps them as clock times in char_recast) and the squad's
-- call timers (SQUAD_CALLED_<mate id>, os.time() when called) then show 14+ hours instead of minutes.
--
-- At log in and every zone change this module:
--   * stamps [CLK]Seen with the current time;
--   * if the stamp from last time is more than 10 minutes ahead of now, or a squad mate's call time is in the future,
--     the clock went back: the player's ability and spell recasts are reset, and every future call time is cleared.
-- A real call time or stamp is never in the future, so nothing changes for a player whose clock is right.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('clock_guard')

local SEEN_VAR = '[CLK]Seen'
local SLACK    = 600 -- seconds: small clock corrections (internet time sync) are left alone

local function guard(player)
    if not player or player:getObjType() ~= xi.objType.PC then
        return
    end

    if BotIsBot and BotIsBot(player:getID()) then
        return
    end

    local now       = os.time()
    local seen      = player:getCharVar(SEEN_VAR)
    local wentBack  = seen > now + SLACK
    local cleared   = 0

    if GetSquad then
        local ok, squad = pcall(GetSquad, player:getID())
        if ok and type(squad) == 'table' then
            for _, mate in ipairs(squad) do
                if mate and mate.id then
                    local var = 'SQUAD_CALLED_' .. mate.id
                    if player:getCharVar(var) > now + 60 then
                        player:setCharVar(var, 0)
                        cleared  = cleared + 1
                        wentBack = true
                    end
                end
            end
        end
    end

    if wentBack then
        player:resetRecasts()
        player:printToPlayer('Your PC\'s clock went back since your last visit, so timers saved earlier were hours too long. '
            .. 'Your ability and spell recasts' .. (cleared > 0 and ' and your squad\'s call timers' or '') .. ' have been reset.', xi.msg.channel.SYSTEM_3)
    end

    player:setCharVar(SEEN_VAR, now)
end

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    super(player, firstLogin, zoning)
    local ok, err = pcall(guard, player)
    if not ok then
        print('[clock_guard] ' .. tostring(err))
    end
end)

return m
