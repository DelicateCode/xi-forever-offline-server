-- (2026-12-29) the harder cases of the party help of 2026-12-28 (bots_hunt_fight.lua H.fallBack, H.goHelp,
-- H.partyPlace, H.memberCatchUp). The real bots_hunt.lua, run a second at a time on stand-ins; BotFollow keeps following.
--   luajit test_bots_party_review.lua <server root>
local root = assert(arg[1], 'usage: test_bots_party_review.lua <server root>')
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

-- the server's BotFollow keeps after its target until it is told something else
local follow = {}
local moveTo, stopIt = BotMoveTo, BotStop
BotFollow = function(id, to, near) follow[id] = { to = to, near = near or 2 } return true end
BotMoveTo = function(id, ...) follow[id] = nil return moveTo(id, ...) end
BotStop = function(id) follow[id] = nil return stopIt(id) end
local step1 = run
local function run(n, till)
    for k = 1, n do
        for id, f in pairs(follow) do
            local e = ents[id]
            local d = e and math.abs(e.pos.x - f.to.pos.x) or 0
            if e then e.goal = d > f.near and { x = f.to.pos.x + (e.pos.x > f.to.pos.x and f.near or -f.near), y = 0, z = 0 } or nil end
        end

        step1(1)
        if till and till() then return k end
    end
end

-- 1. the puller 75 yalms out with the others behind it, a monster on the one left at the camp: it is fought at the camp
for _, out in ipairs({ 65, 75, 90 }) do
    local m, h = begin(1)
    follow = {}
    local lh = state[party[1].id].hunt
    for i = 1, 3 do party[i].pos = { x = out + i, y = 0, z = 0 } end
    local far = bot('Sheep', 'WAR', 27, { kind = 16, pos = { x = out + 12, y = 0, z = 0 } })
    mobs[2] = far
    lh.phase, lh.target, lh.pullPhase, lh.fightAt, lh.threatAt = 'fight', far.id, 'out', clock, 0
    run(30)
    check(math.abs(giant.pos.x) <= 25 and party[2].foe == giant and party[1].foe == giant, 'a pull called off ' .. out .. ' yalms out: the fight is at the camp', giant.pos.x)
    check(not heard('runs back'), '... the one at the camp did not run out')
end

-- 2. one back at the empty camp goes to its party; the way there does not end beside the goal, out of reach of the party
do
    for slot = 0, 7 do
        nextId = nextId - nextId % 8 + 8 + slot - 4 -- (the 4th has every place around the goal once)
        local m = lost(320, 200)
        follow = {}
        run(12)
        for i = 1, 3 do party[i].pos.x = party[i].pos.x + 19 end
        run(80)
        check(gap(m) <= 20 and not heard('put back'), 'the party 19 yalms on: slot ' .. m.id % 8, gap(m))
    end
end

-- 3. the leader 40 yalms from the camp, one attacked 135 from it: they come
for _, at in ipairs({ 40, 50, 70 }) do
    local m = begin(135)
    follow = {}
    for i = 1, 3 do party[i].pos = { x = at + i, y = 0, z = 0 } end
    local took = run(40, function() return party[1].foe == giant and party[2].foe == giant and math.abs(party[2].pos.x - giant.pos.x) <= 12 end)
    check(took ~= nil, 'leader ' .. at .. ' from the camp, a member attacked at 135: it gets help', party[2].pos.x .. ' ' .. giant.pos.x)
end

-- 4. nobody crosses the area alone to a fight
do
    local m = begin(322)
    follow = {}
    party[1].pos, party[2].pos, party[3].pos = { x = 320, y = 0, z = 0 }, { x = 1, y = 0, z = 0 }, { x = 2, y = 0, z = 0 }
    giant.foe = party[1]
    m.pos.x = 3
    state[party[1].id].hunt.phase, state[party[1].id].hunt.target = 'fight', giant.id
    run(20)
    check(math.abs(party[2].pos.x) <= 25 and math.abs(party[3].pos.x) <= 25 and party[2].foe == nil, 'most of the party at the camp, its leader fights 320 off: they stay', party[2].pos.x)

    m = begin(5)
    follow = {}
    for i = 1, 3 do party[i].pos = { x = 320 + i, y = 0, z = 0 } end
    local took = run(90, function() return party[2].foe == giant and party[3].foe == giant and math.abs(party[2].pos.x - giant.pos.x) <= 12 end)
    check(took ~= nil, 'attacked alone at the empty camp, the party 320 off: it runs to it and gets help', m.pos.x)

    m = lost(320, 25)
    follow = {}
    party[2].pos.x, party[3].pos.x = 1, 2
    run(30)
    check(math.abs(m.pos.x) <= 25, 'most of the party at the camp: one 25 yalms from it does not go to the leader alone', m.pos.x)
end

-- 4b. attacked far from its party: it gets help from anywhere, whoever thinks first
for _, first in ipairs({ 'leader', 'members' }) do
    local function go(n, till)
        for k = 1, n do
            if first == 'members' then party[1], party[4] = party[4], party[1] end -- (run() goes through them in order)
            local done = run(1)
            if first == 'members' then party[1], party[4] = party[4], party[1] end
            if till() then return k end
        end
    end
    local function together(m, lead) return function()
        for _, e in ipairs({ lead, party[2], party[3], m }) do
            if e.foe ~= giant or math.abs(e.pos.x - giant.pos.x) > 12 then return false end
        end
        return true
    end end
    for _, at in ipairs({ 100, 119, 130, 145, 192, 300 }) do
        local m = begin(at)
        follow = {}
        party[2].pos.x, party[3].pos.x = -2, -3
        local lead = party[1]
        E.getPartyLeader = function(self) return self.party and lead or self end
        check(go(120, together(m, lead)) ~= nil, first .. ' first, attacked ' .. at .. ' yalms off: all of them fight beside it', m.pos.x .. ' ' .. lead.pos.x .. ' ' .. party[2].pos.x)
    end

    for _, c in ipairs({ { 80, -45 }, { 90, -35 }, { 60, -65 }, { 88, -258 }, { 85, -132 }, { 90, -113 } }) do
        local m = begin(c[2])
        follow = {}
        local lead = party[1]
        E.getPartyLeader = function(self) return self.party and lead or self end
        lead.pos.x = c[1]
        local lh = state[lead.id].hunt
        local far = bot('Sheep', 'WAR', 27, { kind = 16, pos = { x = c[1] + 12, y = 0, z = 0 } })
        mobs[2] = far
        lh.phase, lh.target, lh.pullPhase, lh.fightAt, lh.threatAt = 'fight', far.id, 'out', clock, 0
        check(go(90, together(m, lead)) ~= nil, first .. ' first, a pull called off at ' .. c[1] .. ', one attacked at ' .. c[2] .. ': they come', m.pos.x .. ' ' .. lead.pos.x .. ' ' .. party[2].pos.x)
    end
end
E.getPartyLeader = function(self) return self.party and self.party[1] or self end

-- 5. a long fight on the way is not "no way"
do
    local m = lost(320, 200)
    follow = {}
    run(3)
    giant.foe, giant.pos, mobs = m, { x = m.pos.x + 2, y = 0, z = 0 }, { giant }
    local fb = H.fallBack
    H.fallBack = function() return false end
    run(60)
    H.fallBack = fb
    giant.foe, giant.hpp, mobs, m.foe = nil, 0, {}, nil
    for _, e in ipairs(party) do e.foe = nil end
    said = {}
    run(3)
    check(not heard('put back'), 'after a fight of 60 s it walks on, it is not put there')
end

-- 6. no way, its party on the move: put back in time
do
    local m = lost(400, 500)
    follow = {}
    local real = BotMoveTo
    local x = m.pos.x
    local took
    for k = 1, 100 do
        for i = 1, 3 do party[i].pos.x = party[i].pos.x - 3 end
        m.pos.x, m.goal = heard('put back') and m.pos.x or x, nil
        run(1)
        if not took and heard('put back') then took = k end
    end
    check(took and took <= 60, 'no way to a party on its way: put back after about 45 s', took)
    BotMoveTo = real
end

-- 7. the same monster again, later: it runs again; a dead leader is not where the party is
do
    local m, h = begin(72)
    follow = {}
    h.fallNoWay = giant.id
    giant.foe, mobs = nil, {}
    run(2)
    check(h.fallNoWay == nil, 'the fight over: that monster is forgotten')
    m, h = begin(72)
    follow = {}
    local lh = state[party[1].id].hunt
    party[1].pos.x, party[1].hpp = 100, 0
    local place, away = H.partyPlace(party[1], lh)
    check(place == lh.camp and away == false, 'its leader dead 100 yalms off: the party is at the camp')
end

-- 8. those at the camp go to a far fight together, or stay together
do
    for _, at in ipairs({ 144, 146, 148, 150, 152, 154, 156 }) do
        local m = begin(-4)
        follow = {}
        for i, x in ipairs({ -at, 4, -3 }) do party[i].pos.x = x end
        giant.foe, giant.pos = party[1], { x = -at - 2, y = 0, z = 0 }
        state[party[1].id].hunt.phase, state[party[1].id].hunt.target = 'fight', giant.id
        local n = 0
        for i = 2, 4 do n = n + (H.farFight(party[i], giant) and 1 or 0) end
        check(n == 0 or n == 3, 'the leader fights ' .. at .. ' yalms off: too far for all of them or for none', n)
    end
end

-- 9. one attacked at the camp, the leader resting too far off to see it: those beside it help
for _, at in ipairs({ 125, 160, 220, 320 }) do
    local m = begin(3)
    follow = {}
    party[1].pos.x, party[1].hpp = at, 60
    party[2].pos.x, party[3].pos.x = 1, -2
    local took = run(20, function() return party[2].foe == giant and party[3].foe == giant and m.foe == giant end)
    check(took ~= nil, 'attacked at the camp, the leader ' .. at .. ' off: those beside it fight', took)
end

-- 10. on the road, far from the camp and from the leader: they walk on to their party, nobody stands beside
-- a fight, and none is drawn into one far too strong. "Fights" is: engaged AND at the monster
do
    local function road(lvl, pull)
        local m = begin(-290)
        follow = {}
        party[1].pos.x, party[1].hpp = 0, 60
        party[2].pos.x, party[3].pos.x = -275, -300
        giant.lvl = lvl
        if pull then
            local lh = state[party[1].id].hunt
            lh.phase, lh.pullPhase, lh.target = 'fight', 'out', bot('Sheep', 'WAR', 27, { kind = 16, pos = { x = 60, y = 0, z = 0 } }).id
        end
        return m
    end
    local function idle() -- the longest a member stood engaged, out of its monster's reach
        local worst, since = 0, {}
        return function()
            for i = 2, 3 do
                local e = party[i]
                since[i] = e.foe and math.abs(e.pos.x - e.foe.pos.x) > 6 and since[i] or e.foe and math.abs(e.pos.x - e.foe.pos.x) > 6 and clock or nil
                if since[i] then worst = math.max(worst, clock - since[i]) end
            end
        end, function() return worst end
    end

    road(30)
    local each, worst = idle()
    run(90, function() each() end)
    check(worst() <= 15, 'one attacked on the road, a fair monster: nobody stands beside it out of reach', worst())
    local near = 0
    for i = 2, 3 do near = near + (math.abs(party[i].pos.x - giant.pos.x) <= 12 and party[i].foe == giant and 1 or 0) end
    check(near == 2, '... in the end both are at the monster', near)

    road(45)
    run(25)
    check(party[2].foe == nil and party[3].foe == nil, 'a monster 18 levels up on the road: the others do not take it')
    check(party[2].pos.x > -230 and party[3].pos.x > -255, '... and walk on to their party', party[2].pos.x .. ' ' .. party[3].pos.x)

    road(30, true)
    local safe, real = 0, H.memberCatchUp
    H.memberCatchUp = function(...) safe = safe + 1 return real(...) end
    run(5)
    H.memberCatchUp = real
    check(safe >= 8, 'the leader out pulling: those on the road keep to the safe walk', safe)
end

-- 11. one attacked past the edge of the camp, the leader far off: those at the camp go and get there, they do
-- not turn round at the edge
for _, at in ipairs({ 24, 30, 45, 60, 80, 110 }) do
    -- (held: it cannot run to them. Not from 110: the stand-in fight drifts outward, past the 120 yalms anyone comes out for)
    for _, held in ipairs(at < 100 and { false, true } or { false }) do
        local m = begin(at)
        follow = {}
        party[1].pos.x, party[1].hpp = -230, 60
        party[2].pos.x, party[3].pos.x = 2, -3
        local real = H.fallBack
        if held then H.fallBack = function() return false end end
        local last, way, turns, there = {}, {}, 0, false
        run(90, function()
            local n = 0
            for i = 2, 3 do
                local x = party[i].pos.x
                local dx = last[i] and x - last[i] or 0
                if math.abs(dx) > 0.5 then
                    local w = dx > 0 and 1 or -1
                    if way[i] and way[i] ~= w then turns = turns + 1 end
                    way[i] = w
                end
                last[i] = x
                n = n + (party[i].foe == giant and math.abs(x - giant.pos.x) <= 12 and 1 or 0)
            end
            there = there or n == 2
        end)
        H.fallBack = real
        check(there, 'attacked ' .. at .. ' yalms from the camp' .. (held and ', held there' or '') .. ': both get to it', party[2].pos.x .. ' ' .. giant.pos.x)
        check(turns <= 4, '... without turning back and forth', turns)
    end
end

-- 12. (2026-12-29, Aspen and Hawthorn) far from its party with a monster it takes when it hunts alone: it fights it there
do
    local check0, asked = E.checkDifficulty, 2 -- (2 easy prey, 3 decent challenge, 5 tough)
    E.checkDifficulty = function() return asked end
    local function far(at, difficulty, t)
        asked = difficulty
        local m, h = begin(at)
        follow = {}
        for k, v in pairs(t or {}) do m[k] = v end
        return m, h
    end

    local m = far(390, 2, { job = JOB.THF })
    for _ = 1, 20 do giant.hpp = giant.hpp - 1 run(1) end
    check(not heard('runs back') and m.foe == giant and math.abs(m.pos.x - giant.pos.x) <= 8, 'easy prey, 390 yalms off: it fights it there', m.pos.x)
    giant.hpp, giant.foe, mobs, m.foe = 0, nil, {}, nil
    run(120)
    check(gap(m) <= 20, '... and then goes on to its party', gap(m))

    m = far(390, 5, { job = JOB.THF })
    run(3)
    check(heard('runs back') and m.pos.x < 390, 'a tough one: it runs, as before')
    m = far(204, 5)
    local took = run(90, function() return party[2].foe == giant and math.abs(party[2].pos.x - giant.pos.x) <= 12 end)
    check(took ~= nil, '... and gets help', took)

    m = far(110, 2, { job = JOB.THF })
    run(3)
    check(heard('runs back'), 'near enough for its party to come: it goes to them, as before')

    m = far(390, 2, { job = JOB.THF })
    local second = bot('Ascetic', 'WAR', 30, { kind = 16, pos = { x = 392, y = 0, z = 0 } })
    second.foe = m
    mobs[2] = second
    run(3)
    check(heard('runs back'), 'two on it: it runs')

    m = far(390, 2, { job = JOB.THF, hpp = 50 })
    run(3)
    check(heard('runs back'), 'hurt, the monster hardly: it runs')
    m = far(390, 2, { job = JOB.THF, hpp = 50 })
    giant.hpp = 20
    run(3)
    check(not heard('runs back') and m.foe == giant, 'hurt, but the monster nearly dead: it finishes it')

    -- it starts well and goes badly: one run, no to and fro
    m = far(390, 2, { job = JOB.THF })
    run(5)
    m.hpp = 55
    run(60)
    local runs = 0
    for _, s in ipairs(said) do runs = runs + (s:find('runs back', 1, true) and 1 or 0) end
    check(runs == 1 and m.pos.x < 200, 'it goes badly: then it runs, once', runs .. ' ' .. m.pos.x)

    -- they cannot get at each other: not for good
    local real = BotFollow
    m = far(390, 2, { job = JOB.THF })
    took = run(120, function() return heard('runs back') ~= nil end)
    check(took and took >= 20 and took <= 32, 'the monster loses nothing: after 25 s it runs', took)

    -- both lose HP: a fight on its way to be won is not dropped at 59 pct, a lost one is
    local function duel(mine, its, from)
        m = far(390, 2, { job = JOB.THF, hpp = from or 100 })
        for _ = 1, 60 do
            m.hpp, giant.hpp = math.max(1, m.hpp - mine), math.max(1, giant.hpp - its)
            run(1)
            if heard('runs back') then return m.hpp, giant.hpp end
            if giant.hpp <= 2 then return nil end
        end
    end
    check(duel(1.2, 2.2, 75) == nil, 'it began at 75 pct and wins: it fights on under 60, with less HP left than the monster')
    local left, its = duel(2, 1)
    check(left and left >= 50 and left < 60, 'losing: it runs at 60 pct, not later', left)

    m = far(390, 2, { job = JOB.THF })
    giant.hpp = 50
    run(5)
    giant.hpp = 90 -- (it heals itself)
    for _ = 1, 35 do giant.hpp = giant.hpp - 1 run(1) end
    check(not heard('runs back') and m.foe == giant, 'the monster heals itself: the fight goes on')

    m = far(390, 2, { job = JOB.THF })
    local nm = H.isNM
    H.isNM = function() return true end
    run(3)
    H.isNM = nm
    check(heard('runs back'), 'a notorious monster: it runs')
    BotFollow = real
    E.checkDifficulty = check0
end

io.write(string.format('test_bots_party_review: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
