-- (2026-12-27) what bots keep away from: NMs near a camp, zones too strong for a quest group, Trust quests; and the Gambit
-- Library's own add-sleep rows left out (bots_sleep.lua counts the casts).
--   luajit test_bots_avoid.lua <server root>
local root = assert(arg[1], 'usage: test_bots_avoid.lua <server root>')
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
check(HT.compiles(root), 'bots_hunt.lua and its parts compile')
local function cut(from, to)
    local a = assert(hunt:find(from, 1, true), from)
    local _, b = hunt:find(to, a, true)
    assert(b, to)
    return hunt:sub(a, b)
end

-- monsters: level, aggressive, NM, place
local function mob(lvl, aggro, nm, x, z)
    return { getMainLvl = function() return lvl end, isNM = function() return nm == true end, aggro = aggro, isAlive = function() return true end,
             getID = function() return lvl * 1000 + (x or 0) end, getName = function() return 'M' .. lvl end,
             getPos = function() return { x = x or 0, y = 0, z = z or 0 } end }
end
local senses = {
    info = function(m) return m end,
    noticeRange = function(i) return i.aggro and 15 or 0 end,
}
local zones, said, T = {}, {}, 1000
local function fill(id, list)
    zones[id] = { list = list, getName = function() return 'Z' .. id end }
end
local state = {}
local H = { quietSize = function() return false end, findCamp = function(z) return zones[z] and { x = z } or nil end, markNoCamp = function(z) H_noCamp = z end,
            noCamp = function() return false end, pickerOf = function() return {} end, zoneCap = function() return 5 end }
local order, main = {}, 1
local function partyArea(_, _, tried)
    for _, z in ipairs(order) do
        if not tried[z] then return z, 0.5, 0 end
    end
end
local body = 'local H, now, senses, mobsOf, isEnemy, GetZone, print, partyArea, mainArea, partiesIn, zoneCap, state = ...\n' ..
    cut('function H.isNM(mob)', 'return nil, nil\nend\n') .. cut('function H.partyCampFor(bot, ...)', '\nend\n')
assert((loadstring or load)(body, '=avoid'))(H, function() return T end, senses, function(z) return z.list end, function() return true end,
    function(id) return zones[id] end, function(s) said[#said + 1] = s end, partyArea, function() return main end, function() return 0 end,
    function() return 5 end, state)

check(H.isNM(mob(30, true, true)) == true and H.isNM(mob(30, true)) == false and H.isNM({}) == false, 'an NM is told from the others')

-- the share: 8 of 10 aggressive ones are 4+ over a Lv25; an NM, a harmless one and a far weaker one do not count
local strong = {}
for _ = 1, 8 do strong[#strong + 1] = mob(29, true) end
strong[#strong + 1], strong[#strong + 2] = mob(26, true), mob(21, true)
strong[#strong + 1], strong[#strong + 2], strong[#strong + 3] = mob(60, true, true), mob(60, false), mob(20, true)
fill(121, strong)
fill(126, { mob(24, true), mob(26, true), mob(30, true) })
check(math.abs(H.strongShare(121, 25) - 0.8) < 0.001, 'the share counts the right monsters', H.strongShare(121, 25))
check(H.strongShare(121, 26) < 0.2, 'one level more: Lv29 is only 3 over')
fill(7, {})
check(H.strongShare(7, 25) == 0 and H.strongShare(999, 25) == 0, 'an empty or unknown zone: not too strong')

-- a quest group passes the strong zone over, a normal party does not
local leader = { getID = function() return 1 end }
state[1] = {}
order, main = { 121, 126 }, 126
check(H.partyCampFor(leader, 25, 3, leader) == 121, 'a party: as before')
state[1].questPick = true
H_noCamp = nil
check(H.partyCampFor(leader, 25, 3, leader) == 126, 'a quest group of 3: the next zone')
check(H_noCamp == nil, '... and the strong zone is not marked as campless for the parties')
check(#said == 1 and said[1]:find('Z121 out: 80 pct', 1, true) ~= nil, '... with a line for the log', said[1])
check(H.partyCampFor(leader, 25, 6, leader) == 121, 'a quest group of six: a full party, as before')
state[1] = { hunt = { questGroup = true } }
check(H.partyCampFor(leader, 25, 2, leader) == 126, 'a quest group that changes zone later: the same')
order, main = { 121 }, 121
check(H.partyCampFor(leader, 25, 2, leader) == nil, 'only a too strong zone left: none (it goes alone, as with no camp)')
check(H.pickQuest == false, 'the flag is put back')

-- the camp watch and the camp choice know an NM
local _, n = hunt:gsub('H%.isNM%(m%)', '')
check(n >= 6, 'camp choice, camp watch, step aside, chain watch, far pulls look for NMs', n)
local C = { LINK_SIZE = 6, isNM = H.isNM }
assert((loadstring or load)('local H, HEAL_JOBS, jobOf = ...\n' .. cut('function H.takesChance(', '\nend\n'), '=chance'))(C, {}, function() return 1 end)
local asked = false
check(C.takesChance({}, {}, { 1, 2, 3, 4, 5, 6 }, mob(20, true, true), 0, function() asked = true return true end) == false and not asked,
    'no chance taken on a link that is an NM')

-- step aside: an NM of the party's own level near the spot is no quiet spot
local W = { isNM = H.isNM }
local watch = {}
assert((loadstring or load)('local H, mobsOf, d2, groundPoint, senses, DANGER_MARGIN = ...\n' .. cut('function H.stepAside(', '\nend\n'), '=step'))(W,
    function() return {} end, function(a, b) return (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 end, function(_, p) return p end,
    { watchers = function() return watch end }, 12)
local b = { getZone = function() return { canReach = function() return true end } end }
local nm = mob(25, true, true, 10, 0)
check(W.stepAside(b, { camp = { x = 0, y = 0, z = 0 } }, nm, {}, 25, 7) ~= nil, 'the camp steps away from an NM')
watch = { nm }
check(W.stepAside(b, { camp = { x = 0, y = 0, z = 0 } }, nm, {}, 25, 7) == nil, '... not to a spot another NM watches')
watch = { mob(26, true) }
check(W.stepAside(b, { camp = { x = 0, y = 0, z = 0 } }, nm, {}, 25, 7) ~= nil, '... a normal monster of its level is fine, as before')

-- Trust quests
xi = xi or {}
local Q = dofile(root .. '/modules/custom/lua/bots_quests.lua')
check(Q.isTrust('scripts/quests/sandoria/Trust_Sandoria.lua') and Q.isTrust('scripts/quests/jeuno/Trust_Maat.lua'), 'Trust quests are left out')
check(not Q.isTrust('scripts/quests/sandoria/A_Knights_Test.lua') and not Q.isTrust('scripts/quests/windurst/Blast_from_the_Trust.lua'), '... no other quest')
local catalog, asks = nil, 0
GetContainerFilenamesList = function()
    return { 'scripts\\quests\\sandoria\\Trust_Sandoria.lua' }
end
package.loaded['scripts\\quests\\sandoria\\Trust_Sandoria'] = setmetatable({}, { __index = function() asks = asks + 1 return 1 end })
local real = print
print = function() end
local ok = pcall(function() catalog = Q.catalog() end)
print = real
check(ok and catalog and #catalog.quests == 0 and asks == 0, 'the quest catalog does not take one in')

-- the library's add-sleep rows
local L = dofile(root .. '/modules/custom/lua/bots_gambit_library.lua')
check(L.sleepsAdd({ target = 'ENEMY_ADD', action = { 'family', 'SLEEP' } }) and L.sleepsAdd({ target = 'ENEMY_ADD', action = { 'spell', 'HORDE_LULLABY' } }),
    'Sleep and Lullaby on an add: left to bots_sleep')
check(not L.sleepsAdd({ target = 'TARGET', action = { 'family', 'SLEEP' } }) and not L.sleepsAdd({ target = 'ENEMY_ADD', action = { 'spell', 'DIA' } }),
    '... other rows stay')
L.ADD_SLEEP_ROWS = true
check(not L.sleepsAdd({ target = 'ENEMY_ADD', action = { 'family', 'SLEEP' } }), '... the switch brings them back')
L.ADD_SLEEP_ROWS = false
package.path = root .. '/?.lua;' .. package.path
local left, sets = 0, 0
local ids = { WHM = 3, BLM = 4, RDM = 5, BRD = 10 }
local names = {}
for k, v in pairs(ids) do names[v] = k end
local R = { jobName = function(j) return names[j] end, SET_FORMAT = 'x', VERSION = 1, ruleProblems = function() return {} end }
for _, id in pairs(ids) do
    for lvl = 10, 75 do
        local m = { getMainJob = function() return id end, getMainLvl = function() return lvl end, getSubJob = function() return 0 end, getSubLvl = function() return 0 end }
        local set = L.setFor(m, id, R, function() return nil end)
        if set then
            sets = sets + 1
            for _, r in ipairs(set.rules) do
                left = left + (L.sleepsAdd(r) and 1 or 0)
            end
        end
    end
end
check(sets > 100 and left == 0, 'no caster set at any level sleeps an add by itself', sets .. ' sets, ' .. left .. ' rows')

print(string.format('%d passed, %d failed', passed, failed))
if failed > 0 then
    os.exit(1)
end
