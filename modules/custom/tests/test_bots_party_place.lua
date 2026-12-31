-- (2026-12-28) where the party is (bots_hunt_fight.lua H.partyPlace): a member that fell behind walks to its party, not to a
-- camp the party is not at (H.memberCatchUp); attacked, it runs to it (H.fallBack) and gets help there (H.goHelp). The real
-- bots_hunt.lua, run a second at a time on stand-ins.
--   luajit test_bots_party_place.lua <server root>
local root = assert(arg[1], 'usage: test_bots_party_place.lua <server root>')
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

local party, giant
-- Alder's party: the leader and two others at the camp (0, 0), the mage `off` yalms out, the giant on it
local function begin(off, leadPos)
    for k in pairs(ents) do ents[k] = nil end
    for k in pairs(state) do state[k] = nil end
    clock, said, blocked = clock + 100, {}, false
    local at = leadPos or 0
    party = { bot('Sorrel', 'THF', 28, { pos = { x = at, y = 0, z = 0 } }), bot('Bracken', 'WAR', 27, { pos = { x = at + 1, y = 0, z = 0 } }),
              bot('Lisa', 'WAR', 29, { pos = { x = at + 2, y = 0, z = 0 } }), bot('Alder', 'RDM', 27, { pos = { x = off, y = 0, z = 0 } }) }
    giant = bot('Giant', 'RNG', 30, { kind = 16, pos = { x = off + 2, y = 0, z = 0 } })
    giant.foe = party[4]
    mobs = { giant }
    for i, m in ipairs(party) do
        m.party = party
        state[m.id] = { hunt = { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = i == 1 and 'rest' or 'member', leaderOf = i == 1 or nil,
            untilT = clock + 7200, scanAt = clock + 9999, lastHP = 100 } }
    end
    return party[4], state[party[4].id].hunt
end
local function run(n, till)
    for k = 1, n do
        clock = clock + 1
        for _, m in ipairs(party) do step(m) end
        if giant.foe then giant.pos = { x = giant.foe.pos.x + 2, y = 0, z = giant.foe.pos.z } end
        for _, m in ipairs(party) do if state[m.id].hunt then H.think(m, state[m.id]) end end
        if till and till() then return k end
    end
end

-- the party (3 of them) at x = `at`, the 4th at x = `off`, the camp at 0, no monster on anyone
local function lost(at, off, phase)
    local m, h = begin(off)
    giant.foe, mobs = nil, {}
    for i = 1, 3 do
        party[i].pos = { x = at + i, y = 0, z = 0 }
        party[i].mpp, party[i].hpp = 50, 50 -- (it rests)
    end

    state[party[1].id].hunt.phase = phase or 'rest'
    return m, h
end
local function gap(m) return math.abs(m.pos.x - party[1].pos.x) end

-- 1. Briony's case: the party rests 320 yalms from its camp
do
    local m = lost(320, 240)
    run(20)
    check(gap(m) <= 20, 'it walks to its party', gap(m))
    check(heard('Alder walks to its party, away from its camp (81 yalms off)'), '... and says so', said[1])
    m = lost(320, 100)
    run(50)
    check(gap(m) <= 20, 'nearer the camp than its party: to its party too', gap(m))
end

-- 2. the party at its camp, or not far: as before
do
    local m = lost(0, 60)
    run(20)
    check(math.abs(m.pos.x) <= 20 and heard("walks to its party's camp"), 'the party at its camp: there', m.pos.x)
    m = lost(50, 130)
    run(4)
    check(heard("walks to its party's camp (130 yalms off)"), 'the leader 51 yalms from the camp: to the camp')
    m = lost(320, 5)
    run(80)
    check(gap(m) <= 20, 'alone at the camp, its party 320 yalms off: it goes to it', gap(m))
    m = lost(320, 5)
    party[2].pos.x, party[3].pos.x = 3, 4
    run(10)
    check(math.abs(m.pos.x) <= 10, 'most of the party at the camp: it stays there', m.pos.x)
end

-- 3. the leader out pulling: the party is at the camp
do
    local m = lost(90, 60)
    local lh = state[party[1].id].hunt
    lh.pullPhase = 'out'
    local place, away = H.partyPlace(party[1], lh)
    check(place == lh.camp and away == false, 'out pulling: the camp')
    lh.pullPhase = nil
    place, away = H.partyPlace(party[1], lh)
    check(away and place.x == 91, 'not pulling, 91 yalms off: the leader')
    check(H.partyPlace(party[1], nil) == nil, 'no hunt: nothing')
end

-- 4. no way there: it is put with its party, not at the camp
do
    local m = lost(320, 200)
    blocked = true
    run(50)
    check(gap(m) <= 5, 'no way: put with its party', m.pos.x)
    m = lost(0, 200)
    blocked = true
    run(50)
    check(math.abs(m.pos.x) <= 5, '... the party at its camp: put there', m.pos.x)
end

-- 5. the party walks on: it follows to where the party is now, with few new plans
do
    local m = lost(320, 200)
    local stops, stop = 0, BotStop
    BotStop = function(id) if id == m.id then stops = stops + 1 end return stop(id) end
    for k = 1, 40 do
        if k <= 20 then
            for i = 1, 3 do party[i].pos.x = party[i].pos.x + 3 end
        end

        run(1)
    end

    BotStop = stop
    check(gap(m) <= 20, 'it catches up with a party on its way', gap(m))
    check(stops <= 5, '... without a new way each second', stops)
end

-- 6. attacked on its way to a party that is away from its camp
do
    local m = begin(250)
    for i = 1, 3 do party[i].pos = { x = 320 + i, y = 0, z = 0 } end
    m.foe = giant
    local from = m.pos.x
    run(3)
    check(m.pos.x > from, 'it runs to its party, not to the camp', m.pos.x)
    local took = run(30, function() return party[1].foe == giant and party[2].foe == giant and party[3].foe == giant end)
    check(took ~= nil, 'the party comes and fights with it', took)
    run(10)
    check(math.abs(party[2].pos.x - giant.pos.x) <= 12 and math.abs(party[3].pos.x - giant.pos.x) <= 12 and m.foe == giant,
        '... all at the monster', party[2].pos.x .. ' ' .. giant.pos.x)
end

-- 7. a party on its way, one of them attacked beside the others: they fight, nobody stands by
do
    local m = begin(322)
    for i = 1, 3 do party[i].pos = { x = 320 + i * 6, y = 0, z = 0 } end
    run(12)
    for i = 1, 3 do
        check(party[i].foe == giant and math.abs(party[i].pos.x - giant.pos.x) <= 8, 'beside it: member ' .. i .. ' fights', party[i].pos.x .. ' ' .. giant.pos.x)
    end

    m = begin(322)
    giant.lvl = 45
    for i = 1, 3 do party[i].pos = { x = 320 + i, y = 0, z = 0 } end
    check(H.goHelp(party[2], { x = 0, y = 0, z = 0 }, giant) == false, 'a monster 18 levels up: no help, as before')
end

io.write(string.format('test_bots_party_place: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
