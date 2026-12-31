-- (2026-12-29) help for a mission (bots_hunt_parties.lua H.missionParty, bots_quests.lua Q.sameMission): bots that wait for help
-- with the same mission go together, and after two minutes those looking for a party come along. The real modules on stand-ins.
--   luajit test_bots_mission_help.lua <server root>
local root = assert(arg[1], 'usage: test_bots_mission_help.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n')
    end
end

package.path = root .. '/?.lua;' .. package.path
local clock = 100000
os.time = function() return clock end
local said = {}
print = function(s) said[#said + 1] = tostring(s) end
local function heard(p) for _, s in ipairs(said) do if s:find(p, 1, true) then return s end end end

xi = { objType = { PC = 1, MOB = 16 }, effect = { POISON = 3 }, slot = {}, item = {}, jobAbility = {}, magic = { spell = {} }, bots = {}, settings = { main = {}, map = {} } }
local JOB = { WAR = 1, MNK = 2, WHM = 3, BLM = 4, RDM = 5, THF = 6, BRD = 10, RNG = 11 }
local ents, foes, zones = {}, {}, {}
local E = {}
E.__index = function(_, k)
    return rawget(E, k) or (k:find('^%l+%u') and function() return nil end) or nil -- (any other binding: nothing)
end
local nextId = 0
local function bot(name, job, lvl, t)
    nextId = nextId + 1
    local e = { id = nextId, name = name, job = JOB[job], lvl = lvl, hpp = 100, mpp = 100, pos = { x = 0, y = 0, z = 0 }, zone = 100, anim = 0 }
    for k, v in pairs(t or {}) do e[k] = v end
    ents[e.id] = setmetatable(e, E)
    return e
end
function E:getID() return self.id end
function E:getName() return self.name end
function E:getMainJob() return self.job end
function E:getSubJob() return 0 end
function E:getSubLvl() return 0 end
function E:getMainLvl() return self.lvl end
function E:getHPP() return self.hpp end
function E:getMPP() return self.mpp end
function E:getTP() return 0 end
function E:getMP() return self.mpp end
function E:getMaxMP() return (self.job == 3 or self.job == 4 or self.job == 5) and 100 or 0 end
function E:getPos() return self.pos end
function E:getZoneID() return self.zone end
function E:getZone() return zones[self.zone] end
function E:isDead() return self.hpp <= 0 end
function E:isAlive() return self.hpp > 0 end
function E:isEngaged() return self.foe ~= nil end
function E:getTarget() return self.foe end
function E:getPartySize() return self.party and #self.party or 1 end
function E:getParty() return self.party or { self } end
function E:getPartyLeader() return self.party and self.party[1] or self end
function E:getObjType() return self.kind or 1 end
function E:getAnimation() return self.anim end
function E:getGambitsEnabled() return true end
function E:getNation() return 0 end
function E:hasStatusEffect() return false end
function E:getCharVar() return 0 end
function E:getEquipID() return 1 end
function E:hasSpell() return true end
function E:setPos(x, y, z, _, zone) self.pos = { x = x, y = y, z = z }; self.zone = zone or self.zone end
for _, z in ipairs({ 100, 101, 102 }) do
    zones[z] = setmetatable({ getID = function() return z end, getMobs = function() return {} end, getName = function() return 'Zone' .. z end, getPlayers = function() return {} end,
        isNavigablePoint = function() return true end }, { __index = function() return function() return nil end end })
end
GetZone = function(z) return zones[z] end
GetPlayerByID = function(id) return ents[id] end
GetMobByID = function(id) return ents[id] end
BotIsBot = function() return true end
BotIsMoving = function() return false end
BotFoesOn = function(id) return foes[id] or 0 end
BotHeal = function(id, on) local e = ents[id]; if on and e.foe then return false end e.anim = on and 33 or 0 e.sat = on and (e.sat or 0) + 1 or e.sat return true end
BotAttackOff = function(id) ents[id].foe = nil end
BotAttack = function(id, target) ents[id].foe = target return true end
local none = function() return true end
BotStop, BotFollow, BotMoveTo, BotChat, BotLeaveParty, BotInvite, BotCast, BotAbility, BotWeaponSkill, BotShoot, BotHomepoint = none, none, none, none, none, none, none, none, none, none, none
xi.bots.attackTurn = function(b, _, target) b.fought = (b.fought or 0) + 1; b.foe = target; BotHeal(b.id, false) end
xi.bots.isCasting = function(b) return b.casting == true end

local H = dofile(root .. '/modules/custom/lua/bots_hunt.lua')
local state = {}
H.setup(state)
H.warmingUp = function() return false end

-- walking: 5 yalms a second to where it was sent
local blocked = false
BotMoveTo = function(id, x, y, z) ents[id].goal = { x = x, y = y, z = z } return not blocked end
BotStop = function(id) ents[id].goal = nil return true end
BotIsMoving = function(id) return ents[id].goal ~= nil and not blocked end
local function step(e)
    local g = e.goal
    if not g or blocked then
        return
    end

    local dx, dz = g.x - e.pos.x, g.z - e.pos.z
    local d = math.sqrt(dx * dx + dz * dz)
    if d <= 5 then
        e.pos, e.goal = { x = g.x, y = g.y, z = g.z }, nil
    else
        e.pos = { x = e.pos.x + dx / d * 5, y = 0, z = e.pos.z + dz / d * 5 }
    end
end

function E:getAllegiance() return 0 end
function E:isNM() return false end
function E:checkDifficulty() return 3 end
local senses = require('modules/custom/lua/bots_senses')
senses.watchers = function() return {} end
local mobs = {}
for z in pairs(zones) do zones[z].getMobs = function() return z == 100 and mobs or {} end end
BotFoesOn = function(id)
    local n = 0
    for _, m in ipairs(mobs) do if m.foe and m.foe.id == id then n = n + 1 end end
    return n
end

BotFollow = function(id, to) ents[id].goal = { x = to.pos.x, y = 0, z = to.pos.z } return true end

-- the real quests, with that hunt
xi.effect.POISON = 3
local Q = dofile(root .. '/modules/custom/lua/bots_quests.lua')
Q.setup(state, H, {})
Q.quiet = true
function E:setCharVar() end
function E:getRank() return 1 end
function E:setRank() end
H.partyCampFor = function() return 100, { x = 50, y = 0, z = 50 } end
JOB.PLD, JOB.NIN = 7, 13
math.randomseed(1)
local finished = {}
local function item(file)
    return { file = file or 'missions/sandoria/1_3.lua', name = 'Save the Children', tier = 1, num = 3, party = true, need = 3, giver = { x = 0, y = 0, z = 0, zone = 100 },
        obj = { begin = function() end, complete = function(_, b) finished[b.id] = true return true end } }
end
local function fresh()
    for k in pairs(ents) do ents[k] = nil end
    for k in pairs(state) do state[k] = nil end
    clock, said, finished = clock + 5000, {}, {}
end
-- one at the questgiver with that mission
local function waiter(name, job, lvl, file)
    local b = bot(name, job, lvl)
    state[b.id] = { quest = { kind = 'mission', item = item(file), phase = 'talk', at = clock } }
    return b
end
local function idle(name, job, lvl) local b = bot(name, job, lvl) state[b.id] = {} return b end
-- one that hunts alone until a party wants it
local function seeker(name, job, lvl, hunt)
    local b = bot(name, job, lvl)
    state[b.id] = { seek = { since = clock }, hunt = hunt ~= false and { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = 'find' } or nil }
    return b
end
local function order() local ids = {} for id in pairs(state) do ids[#ids + 1] = id end table.sort(ids) return ids end
local function run(n)
    for _ = 1, n do
        clock = clock + 1
        for _, id in ipairs(order()) do
            local st = state[id]
            step(ents[id])
            if st.quest and not st.hunt then Q.think(ents[id], st) end
        end
    end
end
local function leads(b) return state[b.id].hunt and state[b.id].hunt.mission == true end
local function goes(b) return state[b.id].hunt ~= nil and state[b.id].hunt.phase == 'member' or leads(b) end

-- 1. 12:03:43: a Warrior, a Red Mage and two Monks wait for the same mission
do
    fresh()
    local a, b, c, d = waiter('Hazel', 'WAR', 14), waiter('Linden', 'RDM', 15), waiter('Myrtle', 'MNK', 14), waiter('Yarrow', 'MNK', 15)
    run(45)
    check(goes(a) and goes(b) and goes(c) and goes(d), 'four waiting for the same mission go together', said[#said])
    local n = 0
    for _, x in ipairs({ a, b, c, d }) do n = n + (leads(x) and 1 or 0) check(state[x.id].quest and state[x.id].quest.phase == 'errand', x.name .. ' keeps its mission') end
    check(n == 1, 'one leads', n)
    check(heard('(same mission)'), 'the log says so', said[#said])
    -- the party's time is up: each reports back and has its mission
    for _, x in ipairs({ a, b, c, d }) do state[x.id].quest.went = true state[x.id].hunt = nil Q.afterHunt(x, state[x.id]) end
    run(60)
    check(finished[a.id] and finished[b.id] and finished[c.id] and finished[d.id], 'each finishes its own mission')
end

-- 1b. one that comes later goes along, up to six; not for another mission, not when little time is left
do
    fresh()
    local a, b, c = waiter('A', 'WAR', 14), waiter('B', 'RDM', 15), waiter('C', 'MNK', 14)
    run(5)
    check(goes(a) and goes(b) and goes(c), '(three set out)')
    run(120)
    local lead
    for _, x in ipairs({ a, b, c }) do lead = leads(x) and x or lead end
    local late, other = waiter('Late', 'MNK', 13), waiter('Other', 'MNK', 15, 'missions/bastok/1_3.lua')
    run(2)
    check(goes(late) and state[late.id].quest.phase == 'errand' and heard("takes in MNK13 Late for the same mission (now"), 'a latecomer goes along', said[#said])
    check(not goes(other), 'not one with another mission')
    local l2, l3, l4 = waiter('L2', 'THF', 14), waiter('L3', 'BLM', 14), waiter('L4', 'THF', 14)
    run(3)
    check((goes(l2) and 1 or 0) + (goes(l3) and 1 or 0) + (goes(l4) and 1 or 0) == 2, 'six at most')
    fresh()
    a, b, c = waiter('A', 'WAR', 14), waiter('B', 'RDM', 15), waiter('C', 'MNK', 14)
    run(5)
    for _, x in ipairs({ a, b, c }) do state[x.id].hunt.untilT = clock + 300 end
    late = waiter('Late', 'MNK', 13)
    run(2)
    check(not goes(late), 'five minutes left: it does not')
    fresh()
    a, b, c = waiter('A', 'WAR', 20), waiter('B', 'RDM', 20), waiter('C', 'MNK', 20)
    run(5)
    late = waiter('Late', 'MNK', 14)
    run(2)
    check(not goes(late), 'six levels under what they hunt: it does not')
end

-- 2. not for another mission, not one too low, not one busy
do
    fresh()
    local a, b, c = waiter('A', 'WAR', 20), waiter('B', 'RDM', 20, 'missions/bastok/1_3.lua'), waiter('C', 'MNK', 20)
    run(100)
    check(not goes(a) and not goes(b) and not goes(c), 'a Red Mage on another mission: no healer, nobody goes')
    fresh()
    a, b, c = waiter('A', 'WAR', 20), waiter('B', 'RDM', 13), waiter('C', 'MNK', 20)
    run(1)
    check(not leads(a) and not leads(c), 'a Red Mage 7 levels under them does not come along')
    fresh()
    a, b, c = waiter('A', 'WAR', 20), waiter('B', 'RDM', 20), waiter('C', 'MNK', 20)
    state[b.id].quest.phase, state[b.id].hunt = 'errand', { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = 'member' }
    run(30)
    check(not goes(a) and not goes(c), 'one already out on it is not taken')
end

-- 3. idle ones as before, at once; those on the mission before them
do
    fresh()
    local mate = waiter('Mate', 'BLM', 16)
    run(3) -- (it waits already)
    local a, w, m, t1, t2, t3, t4 = waiter('A', 'MNK', 14), idle('W', 'WAR', 25), idle('H', 'WHM', 20), idle('T1', 'THF', 14), idle('T2', 'BLM', 14), idle('T3', 'THF', 14), idle('T4', 'BRD', 14)
    run(25)
    check((leads(a) or leads(mate)) and goes(a) and goes(w) and goes(m) and goes(mate), 'idle ones help, the one on the same mission has a place', said[#said])
    local n = 0
    for _, x in ipairs({ a, w, m, t1, t2, t3, t4, mate }) do n = n + (goes(x) and 1 or 0) end
    check(n == 6, 'six at most', n)
end

-- 4. those looking for a party: only after two minutes
do
    fresh()
    local a, w, m = waiter('A', 'MNK', 14), seeker('W', 'WAR', 14), seeker('H', 'WHM', 15, false)
    run(100)
    check(not goes(a), 'under two minutes: they are left to look for their party')
    run(60)
    check(leads(a) and goes(w) and goes(m) and state[w.id].seek == nil, 'after two minutes they come along', said[#said])
    check(state[w.id].quest == nil, '... with no mission of their own')
    fresh()
    a = waiter('A', 'MNK', 14)
    w, m = seeker('W', 'WAR', 14), seeker('H', 'WHM', 15)
    ents[w.id].foe = bot('Hare', 'WAR', 10, { kind = 16 })
    run(200)
    check(not goes(a) and state[w.id].seek ~= nil, 'one in a fight is not pulled out of it')
end

-- 4b. only the roles that are missing, of its level; those on the mission before a higher tank
do
    fresh()
    local a, w = waiter('A', 'MNK', 14), waiter('W', 'WAR', 14)
    local h1, h2, p, s1, s2 = seeker('H1', 'WHM', 14), seeker('H2', 'WHM', 15), seeker('P', 'PLD', 60), seeker('S1', 'THF', 14), seeker('S2', 'BLM', 14)
    run(170)
    local n = 0
    for _, x in ipairs({ h1, h2, p, s1, s2 }) do n = n + (goes(x) and 1 or 0) end
    check(goes(a) and goes(w) and n == 1 and (goes(h1) or goes(h2)), 'one healer was missing: one healer comes', n)
    fresh()
    a, p, h1 = waiter('A', 'MNK', 14), seeker('P', 'PLD', 60), seeker('H', 'WHM', 14)
    run(200)
    check(not goes(a) and state[p.id].seek ~= nil, 'a level 60 that looks for a party is not asked')
    fresh()
    a, w, h1 = waiter('A', 'MNK', 14), waiter('W', 'WAR', 14), waiter('H', 'RDM', 14)
    local big = idle('Big', 'PLD', 60)
    run(2)
    check(goes(w) and state[w.id].quest.phase == 'errand', 'the Warrior on the mission goes, with an idle Paladin 60 around')
end

-- 4c. the invite never came: no mission done for nothing, it waits for help again
do
    fresh()
    local a, b, c = waiter('A', 'WAR', 14), waiter('B', 'RDM', 14), waiter('C', 'MNK', 14)
    run(5)
    local lead, mates = nil, {}
    for _, x in ipairs({ a, b, c }) do if leads(x) then lead = x else mates[#mates + 1] = x end end
    state[lead.id] = nil
    ents[lead.id] = nil
    for _, x in ipairs(mates) do state[x.id].hunt = nil end
    run(100)
    check(not finished[mates[1].id] and not finished[mates[2].id] and state[mates[1].id].quest and state[mates[1].id].quest.phase == 'talk',
        'never in the party: it waits again, nothing is finished', state[mates[1].id].quest and state[mates[1].id].quest.phase)
    -- the real brain marks one that is in it
    fresh()
    local l, m = waiter('L', 'WAR', 14), waiter('M', 'RDM', 14)
    l.party = { l, m } m.party = l.party
    for i, x in ipairs(l.party) do
        state[x.id].quest.phase = 'errand'
        state[x.id].hunt = { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = i == 1 and 'rest' or 'member', leaderOf = i == 1 or nil, untilT = clock + 900, lastHP = 100 }
    end
    H.think(m, state[m.id])
    check(state[m.id].quest.went == true, 'in the party: marked')
end

-- 5. nobody: later, with the reason
do
    fresh()
    local a = waiter('A', 'MNK', 14)
    idle('T', 'THF', 14)
    run(330)
    check(state[a.id].quest == nil and heard('found no help for the mission "Save the Children": later (no tank and no healer free near its level)'), 'no help: it says why', said[#said])
end

-- 6. no camp: nobody loses its own hunt for it
do
    fresh()
    local real = H.partyCampFor
    H.partyCampFor = function() return nil end
    local a, w, m = waiter('A', 'MNK', 14), seeker('W', 'WAR', 14), seeker('H', 'WHM', 15)
    run(200)
    check(state[w.id].hunt and state[w.id].seek and state[m.id].seek and not goes(a), 'no camp: they hunt on alone')
    H.partyCampFor = real
end

io.write(string.format('test_bots_mission_help: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
