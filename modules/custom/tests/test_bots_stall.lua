-- (2026-12-19) a fight the party "cannot win" (bots_hunt_think.lua H.fightStall) is this fight's own: the wait starts
-- over with every pull or attack, not while it sleeps; a party that leaves for
-- another zone leaves together (bots_hunt_pull.lua H.takeAlong); a member keeps its hunt while its leader changes zones.
--   luajit test_bots_stall.lua <server root>
local root = assert(arg[1], 'usage: test_bots_stall.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n')
    end
end

local HT = dofile(root .. '/modules/custom/tests/bots_hunt_text.lua')
local hunt = HT.text(root)
check(HT.compiles(root), 'the hunting parts compile')

local function cut(from, to)
    local a = assert(hunt:find(from, 1, true), from)
    local _, b = assert(hunt:find(to, a, true))
    return hunt:sub(a, b)
end

-- H.fightStall ---------------------------------------------------------------------------------------------------
local said, escaped, stopped, offs = {}, {}, {}, {}
local H = { FIGHT_STALL = 120 }
H.noWayEscape = function(_, _, _, why) escaped[#escaped + 1] = why end
local xi = { effect = { SLEEP_I = 2, SLEEP_II = 19, LULLABY = 193 } }
local chunk = assert((loadstring or load)(
    'local H, claimed, BotAttackOff, BotStop, print, xi = ...\n' ..
    cut('\nH.SLEEPS = ', '\n    H.noWayEscape(bot, st, h, string.format(\'a fight with %s it could not win\', target:getName()))\n    return true\nend\n'),
    '=fightStall'))
chunk(H, {}, function(id) offs[#offs + 1] = id end, function(id) stopped[#stopped + 1] = id end,
    function(s) said[#said + 1] = s end, xi)

local function mobOf(id, hpp, sleeps)
    return {
        getID = function() return id end,
        getHPP = function() return hpp end,
        getName = function() return 'Marsh_Funguar' end,
        getMainLvl = function() return 24 end,
        hasStatusEffect = function(_, e) return sleeps and e == xi.effect.SLEEP_I or false end,
    }
end

local bot = { getName = function() return 'Juniper' end }
local member = { getID = function() return 2 end, isEngaged = function() return true end }
local party = { bot, member }
bot.getID, bot.isEngaged = function() return 1 end, function() return false end

-- the old way: a monster fought before (no HP lost) and pulled again 13 s ago gave up at once
local h = { fightAt = 0 }
local m = mobOf(7, 100)
check(H.fightStall(bot, {}, h, party, m, 0) == false, 'first look: the wait starts')
h.fightAt = nil -- (that fight ends: no kill, the pull given up)
h.fightAt = 180 -- (pulled again)
check(H.fightStall(bot, {}, h, party, m, 193) == false, 'pulled again 13 s ago: no give-up (a new fight)')
check(h.stallAt == 193, 'the wait starts at this pull', h.stallAt)
check(H.fightStall(bot, {}, h, party, m, 193 + 119) == false, '119 s of this fight: not yet')
check(H.fightStall(bot, {}, h, party, m, 193 + 120) == true, '120 s of this fight, no HP lost: it gives up')
check(#escaped == 1 and escaped[1]:find('could not win', 1, true), 'and leaves (noWayEscape)', escaped[1])
check(said[#said]:find('lost no HP in 120 s', 1, true) ~= nil, 'it says 120 s', said[#said])
check(h.stallFight == nil and h.stallAt == nil, 'the wait is cleared after it')

-- asleep: an add held asleep is not a fight it cannot win
h = { fightAt = 0 }
local z = mobOf(8, 100, true)
H.fightStall(bot, {}, h, party, z, 0)
check(H.fightStall(bot, {}, h, party, z, 500) == false, 'asleep for 500 s: no give-up')

-- HP lost: starts over; healing back up is no progress (the 2026-12-11 rule, test_bots_fight_stall.lua)
h = { fightAt = 0 }
H.fightStall(bot, {}, h, party, mobOf(9, 80), 0)
check(H.fightStall(bot, {}, h, party, mobOf(9, 70), 100) == false and h.stallAt == 100, 'it lost HP: the wait starts over')
check(H.fightStall(bot, {}, h, party, mobOf(9, 75), 150) == false and h.stallHPP == 70, 'it heals to 75: its low stays 70')
check(H.fightStall(bot, {}, h, party, mobOf(9, 72), 220) == true, '120 s never under 70: gives up')

-- H.takeAlong ----------------------------------------------------------------------------------------------------
local state, moved = {}, {}
local function botOf(id, zone, alive, engaged)
    local b = { id = id, zone = zone }
    b.getID = function() return id end
    b.getZoneID = function() return b.zone end
    b.isAlive = function() return alive end
    b.isEngaged = function() return engaged end
    b.setPos = function(_, x, y, z, rot, zoneId) moved[#moved + 1] = { id = id, zone = zoneId, x = x, z = z } end
    return b
end

local H2 = {}
offs, stopped = {}, {}
local chunk2 = assert((loadstring or load)(
    'local H, state, GetZone, grounded, BotAttackOff, BotStop, xi = ...\n' ..
    cut('\nfunction H.takeAlong(', '\n    return #along\nend\n'), '=takeAlong'))
chunk2(H2, state, function(zid) return { id = zid } end, function(_, p) return p end,
    function(id) offs[#offs + 1] = id end, function(id) stopped[#stopped + 1] = id end, {})

local leader = botOf(1, 4, true, false)
local fighting = botOf(2, 4, true, true)   -- a monster on it
local resting = botOf(3, 4, true, false)
local dead = botOf(4, 4, false, false)
local away = botOf(5, 99, true, false)     -- elsewhere (its errand)
local homeRun = botOf(6, 4, true, false)   -- back from its Home Point, on its way
state[1] = { hunt = { zone = 4 } }
state[2] = { hunt = { zone = 4, waitUntil = 10 } }
state[3] = { hunt = { zone = 4 } }
state[4] = { hunt = { zone = 4 } }
state[5] = { hunt = { zone = 4 } }
state[6] = { hunt = { zone = 4, backAt = 5 } }
local camp = { x = 100, y = 0, z = 100 }
local n = H2.takeAlong(leader, { leader, fighting, resting, dead, away, homeRun }, 120, camp)
check(n == 2, 'two members go along with it', n)
local went = {}
for _, mv in ipairs(moved) do
    went[mv.id] = mv
end

check(went[1] and went[1].zone == 120, 'the leader goes')
check(went[2] and went[2].zone == 120 and went[3] and went[3].zone == 120, 'the members beside it go at once (a monster on one too)')
check(not went[4] and not went[5] and not went[6], 'not the fallen, not one elsewhere, not one on its run back')
check(went[2] and (went[2].x ~= camp.x or went[2].z ~= camp.z), 'each beside the camp, not on it')
check(offs[1] == 2, 'the one in a fight lets go of it')
for id = 2, 6 do
    check(state[id].hunt.zone == 120 and state[id].hunt.camp == camp, 'member ' .. id .. ' knows the new zone and camp')
end

check(state[2].hunt.waitUntil == nil, 'an old invite wait is cleared')

-- the texts ------------------------------------------------------------------------------------------------------
check(hunt:find("if leader and leader:getID() ~= id and isBot(leader) then\n        -- (2026-12-19, the 18:16 session)", 1, true) ~= nil
    and hunt:find('        h.waitUntil = nil\n', 1, true) ~= nil, 'a member in its party: the invite wait is over')
check(hunt:find('            st.hunt = nil\n            if bot:getPartySize() > 1 then\n                BotLeaveParty(id)', 1, true) ~= nil,
    'a member that gives its hunt up leaves the party too')
local _, nTake = hunt:gsub('H%.takeAlong%(bot, party, zoneId, newCamp%)', '')
check(nTake == 2, 'no-way escape and asked-to-move both take the party along', nTake)
check(hunt:find('h.stallFight ~= h.fightAt', 1, true) ~= nil, 'the wait is the fight\'s own')

io.write(string.format('test_bots_stall: %d passed, %d failed\n', passed, failed))
if failed > 0 then
    os.exit(1)
end
