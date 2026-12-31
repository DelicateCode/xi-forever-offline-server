-- (2026-12-29) a party on its way to its camp: a fight, a rest or a new camp on the road is not "no way there" (H.toCampStuck),
-- and the members at the camp wait for a leader that walks back to it (H.waitsAtCamp). The real bots_hunt.lua, run a second at
-- a time on stand-ins.
--   luajit test_bots_camp_walk.lua <server root>
local root = assert(arg[1], 'usage: test_bots_camp_walk.lua <server root>')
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
local step
function step(e)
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

-- the leader (and the others) at x = `at`, the camp at 0, no monster on anyone; the leader looks for a pull
local function walk(at, members)
    begin(at, at)
    giant.foe, mobs = nil, {}
    for i, m in ipairs(party) do m.pos = { x = (i == 1 or not members) and at + i - 1 or members + i, y = 0, z = 0 } end
    local lh = state[party[1].id].hunt
    lh.phase = 'find'
    return party[1], lh
end
local heal = BotHeal
BotHeal = function(id, on) if on then ents[id].goal = nil end return heal(id, on) end -- (one that sits does not walk on)
local function gaveUp() return heard('cannot get to its camp') or heard('boxed in') end

-- 1. blocked for good: it gives the camp up, not before 40 s, soon after
do
    walk(300)
    blocked = true
    local at = run(120, gaveUp)
    check(at and at >= 40 and at <= 50, 'standing still: another camp after 40 s', at)
end

-- 2. a free way: it arrives
do
    local l = walk(400)
    run(110)
    check(not gaveUp() and math.abs(l.pos.x) <= 15, 'a free way: it arrives', l.pos.x)
end

-- 3. 35 s of fight and rest on the road, then on: it keeps its camp (Rowan's party, 11:54:48)
do
    local l, lh = walk(400)
    run(20)
    for _, m in ipairs(party) do m.hpp = 30 end -- (it sits down)
    run(60)
    check(l.anim == 33 and lh.phase == 'rest', '(it rests on the road)', lh.phase)
    for _, m in ipairs(party) do m.hpp = 100 end
    run(3)
    check(not gaveUp(), 'after a rest on the road: it walks on', said[#said])
    run(100)
    check(math.abs(l.pos.x) <= 15 and not gaveUp(), '... and arrives', l.pos.x)
end

-- 4. the same, but chased 30 yalms back by the fight: the way counts from there
do
    local l, lh = walk(200)
    run(20)
    lh.phase = 'rest'
    for _, m in ipairs(party) do m.hpp = 30; m.pos.x = m.pos.x + 60 end
    run(50)
    for _, m in ipairs(party) do m.hpp = 100 end
    run(60)
    check(math.abs(l.pos.x) <= 15 and not gaveUp(), 'farther off after the fight: it arrives', l.pos.x)
end

-- 5. rests between do not hide a camp with no way: the walking time adds up
do
    walk(300)
    blocked = true
    local walked
    for k = 1, 12 do
        run(10)
        if gaveUp() then walked = k * 10 break end
        for _, m in ipairs(party) do m.hpp = 30 end
        run(10)
        for _, m in ipairs(party) do m.hpp = 100 end
    end
    check(walked and walked >= 40 and walked <= 70, 'no way, with rests between: given up all the same', walked)
end

-- 6. another camp on the way, farther off: a new walk
do
    local l, lh = walk(100)
    run(8)
    lh.camp = { x = 500, y = 0, z = 0 }
    run(4)
    check(lh.toCamp and lh.toCamp.camp == lh.camp and lh.toCamp.best > 300, 'a new camp: a new count', lh.toCamp and lh.toCamp.best)
    run(160)
    check(math.abs(l.pos.x - 500) <= 15 and not gaveUp(), '... and it arrives there', l.pos.x)
end

-- 7. a way that leads round: moving, but no nearer for 60 s, is fine; for 90 s it is not
do
    local l, lh = walk(300)
    lh.camp = lh.camp
    local t0 = clock
    local function circle(n)
        for k = 1, n do
            clock = clock + 1
            if H.toCampStuck({ getPos = function() return { x = 300, y = 0, z = k * 5 } end }, lh, 300 + k, clock) then return k end
        end
    end
    check(circle(60) == nil, 'a way round of 60 s: it goes on')
    check(circle(60) ~= nil, '... 90 s without coming nearer: another camp')
end

-- 8. a monster in the way it waits for: not stuck
do
    local _, lh = walk(300)
    local yes
    for _ = 1, 100 do
        clock = clock + 1
        lh.lookWaitUntil = clock + 5
        yes = yes or H.toCampStuck(party[1], lh, 300, clock)
    end
    check(not yes, 'it waits for a monster in its way: not stuck')
end

-- 9. the leader walks back to its camp, the others are there: they stay
for _, far in ipairs({ 30, 50, 75, 110 }) do
    local l = walk(far, 0)
    local out = 0
    run(30, function() for i = 2, 4 do out = math.max(out, math.abs(party[i].pos.x)) end end)
    check(out <= 12, 'leader ' .. far .. ' yalms out, on its way back: they wait at the camp', out)
    check(math.abs(l.pos.x) <= 15, '... and it comes', l.pos.x)
end

-- 10. it rests out there, or is too far off: they go to it, as before
do
    local l, lh = walk(75, 0)
    lh.phase = 'rest'
    l.hpp = 30
    BotHeal(l.id, true)
    party[2].pos.x = 76
    party[3].pos.x = 77
    run(20)
    check(math.abs(party[4].pos.x - l.pos.x) <= 20, 'the leader rests 75 yalms out, most with it: the last one goes to it', party[4].pos.x)
    l = walk(300, 0)
    party[2].pos.x, party[3].pos.x = 301, 302
    run(12)
    check(party[4].pos.x > 20, 'a leader 300 yalms off: not waited for', party[4].pos.x)
end

-- 11. one resting at the camp stays seated while its leader walks back
do
    walk(60, 0)
    party[4].anim, party[4].goal = 33, nil
    local up
    run(6, function() up = up or party[4].anim ~= 33 end)
    check(not up, 'the one that sits stays seated')
end

-- 12. attacked at the camp while it waits: it fights
do
    walk(60, 0)
    giant.foe, mobs = party[3], { giant }
    giant.pos = { x = 4, y = 0, z = 0 }
    run(3)
    check(party[3].foe == giant, 'attacked while it waits: it fights')
end

-- 13. boxed in, and a fight every 30 s that moves it a few yalms: given up all the same
do
    local l = walk(300)
    blocked = true
    local at
    for k = 1, 10 do
        run(30)
        if gaveUp() then at = k * 30 break end
        for _, m in ipairs(party) do m.hpp = 30; m.pos.x = m.pos.x + 4 end
        run(10)
        for _, m in ipairs(party) do m.hpp = 100; m.pos.x = m.pos.x - 4 end
    end
    check(at and at <= 150, 'boxed in and attacked again and again: another camp', at or l.pos.x)
end

-- 14. the leader blocked 75 yalms out, the others at the camp: they come out to it, and it gives the camp up
do
    local l, lh = walk(75, 0)
    local real = step
    local id = l.id
    step = function(e) if e.id ~= id then real(e) end end
    local at = run(120, gaveUp)
    check(at and at <= 60, 'a blocked leader, its party at the camp: another camp within a minute', at)
    step = real
end

-- 15. its leader waits for a monster in its way, this one is alone at the camp: it goes to its party
do
    local l, lh = walk(75, 75)
    party[4].pos = { x = 0, y = 0, z = 0 }
    local look = H.lookAhead
    H.lookAhead = function(b, h) if b.id == l.id then h.lookWaitUntil = clock + 30 return true end return look(b, h, h.camp) end
    run(40)
    H.lookAhead = look
    check(math.abs(party[4].pos.x - l.pos.x) <= 20, 'alone at the camp, its party held up: it goes to it', party[4].pos.x)
end

-- 16. held 8 yalms from its camp by a missing member, then drawn 60 yalms off by a fight: it walks back
do
    local l, lh = walk(8, 0)
    party[4].pos.x = 60 -- (missing)
    local real, id = step, l.id
    step = function(e) if e.id ~= id and e.id ~= party[4].id then real(e) end end
    run(80, function() party[4].pos.x = 60 end) -- (it never arrives)
    check(l.pos.x == 8 and lh.waitSince ~= nil, '(it is held there)', l.pos.x)
    step = real
    l.pos.x, l.goal, lh.phase, party[4].pos.x = 68, nil, 'find', 66
    party[2].pos.x, party[3].pos.x = 67, 69
    run(40)
    check(not gaveUp() and math.abs(l.pos.x) <= 15, 'held up beside its camp, then drawn off: it walks back', l.pos.x)
end

io.write(string.format('test_bots_camp_walk: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
