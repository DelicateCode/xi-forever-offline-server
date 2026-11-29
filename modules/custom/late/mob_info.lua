-----------------------------------
-- Monster info for add-ons (XI: Forever Offline, 2026-11-28; diceysoft: "I'm recompiling xi_map.exe for every new
-- release" to show monster levels and difficulty icons). Pure Lua: no map server change needed.
--
--   !mobinfo <id>[,<id>...]     up to 10 monster server ids, in your zone
--
-- The answer is one line on the system channel:
--   [mobinfo] <id>:<level>:<check>:<nm>;<id>:<level>:<check>:<nm>;...
--     level  the monster's level
--     check  what /check would say, for your level: 0 too weak, 1 incredibly easy prey, 2 easy prey,
--            3 decent challenge, 4 even match, 5 tough, 6 very tough, 7 incredibly tough
--     nm     1 = a notorious monster
-- Despawned, dead, unknown or other-zone ids are left out. An add-on asks with "/say !mobinfo ..." and hides the
-- answer line (the mobinfo add-on does).
-----------------------------------
require('modules/module_utils')
-----------------------------------
local MAX_IDS = 10 -- (keeps the answer within one chat line)

local command = {}
command.cmdprops = { permission = 0, parameters = 's' } -- every player

command.onTrigger = function(player, list)
    local out, n = {}, 0
    local zone = player:getZoneID()
    for token in string.gmatch(tostring(list or ''), '%d+') do
        n = n + 1
        if n > MAX_IDS then
            break
        end

        local mob = GetMobByID(tonumber(token))
        if mob and mob:isSpawned() and mob:isAlive() and mob:getZoneID() == zone then
            local ok, check = pcall(function()
                return player:checkDifficulty(mob)
            end)

            local okNm, nm = pcall(function()
                return mob:isNM()
            end)

            table.insert(out, string.format('%d:%d:%d:%d', mob:getID(), mob:getMainLvl(), ok and tonumber(check) or 0,
                (okNm and nm) and 1 or 0))
        end
    end

    player:printToPlayer('[mobinfo] ' .. table.concat(out, ';'), xi.msg.channel.SYSTEM_3)
end

xi.module.registerCommand('mobinfo', command)
