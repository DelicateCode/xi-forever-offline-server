-- (2026-12-28) a member far from its party's camp with a monster on it runs back there (bots_hunt_fight.lua H.fallBack), the
-- party goes out to it and fights there (H.goHelp), a hurt puller keeps running home (H.runEnds), and a mage at the camp does not walk out past the leash (backLineTurn). The real
-- bots_hunt.lua, run a second at a time on stand-ins.
--   luajit test_bots_fall_back.lua <server root>
local root = assert(arg[1], 'usage: test_bots_fall_back.lua <server root>')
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

-- 1. Alder's case
do
    local m, h = begin(72)
    m.foe = giant
    run(1)
    check(heard("Alder runs back to its party's camp with Giant on it (72 yalms off)"), 'it runs back')
    check(m.foe == nil and m.goal ~= nil, '... not engaged, on its way')
    local took = run(40, function() return party[2].foe == giant and party[3].foe == giant and party[1].foe == giant end)
    check(took and took <= 12, 'the party goes out and takes it', took)
    run(15)
    check(heard('Alder is met by its party'), '... they meet on the way')
    check(m.pos.x > 25 and m.foe == giant and h.fallFrom == nil, '... and it turns and fights there with them', m.pos.x)
    for i = 1, 3 do check(math.abs(party[i].pos.x - giant.pos.x) <= 12, '... all of them at the monster', party[i].pos.x) end

    local fb, far = H.fallBack, H.HELP_FAR
    H.fallBack, H.HELP_FAR = function() return false end, 0 -- (off: as it was)
    m = begin(72)
    run(60)
    check(m.pos.x > 60 and party[2].foe == nil and party[1].foe == nil, 'without it: it stands there alone and nobody comes', m.pos.x)
    H.HELP_FAR = far
    begin(72)
    took = run(40, function() return party[2].foe == giant and party[1].foe == giant end)
    check(took and took <= 20, 'it cannot run: the party goes all the way out', took)
    H.fallBack = fb
end

-- 2. near the camp, or the party out here with it: it fights where it is
do
    local m = begin(20)
    run(1)
    check(m.foe == giant and not heard('runs back'), '20 yalms off: it fights')
    m = begin(72, 70)
    run(2)
    check(not heard('runs back') and m.foe == giant, 'the whole party out there: it stays and fights')
end

-- 3. no way back: it fights where it stands, and does not try again with this monster
do
    local m = begin(72)
    blocked = true
    run(12)
    check(heard('it fights where it stands') and m.foe == giant, 'no way back: it fights')
    said = {}
    run(20)
    check(not heard('runs back'), '... and it does not start again')
end

-- 4. a cure being cast is not cut short
do
    local m = begin(72)
    m.casting = true
    run(1)
    check(m.goal == nil, 'casting: it does not move yet')
    m.casting = false
    run(1)
    check(m.goal ~= nil, '... then it goes')
end

-- 5. the leash of a mage at the camp
do
    local m, h = begin(3)
    giant.foe = party[1]
    giant.pos = { x = 60, y = 0, z = 0 }
    H.backLineTurn(m, h, giant)
    check(m.goal == nil, 'a monster 60 yalms off on someone at the camp: the mage stays')
    party[1].pos = { x = 58, y = 0, z = 0 }
    H.backLineTurn(m, h, giant)
    check(m.goal ~= nil, '... on a member out there: it goes')
    m.goal, party[1].pos = nil, { x = 0, y = 0, z = 0 }
    giant.pos = { x = 24, y = 0, z = 0 }
    H.backLineTurn(m, h, giant)
    check(m.goal ~= nil, '24 yalms off: it walks in to cast')
    m, h = begin(100)
    giant.foe, giant.pos = party[1], { x = 140, y = 0, z = 0 }
    H.backLineTurn(m, h, giant)
    check(m.goal ~= nil, 'on the way, far from the camp: as before')
end

-- 6. the puller (the leader) on its way home, 95 yalms out
local function pull(hpp, off)
    begin(3)
    local p = party[1]
    local h = state[p.id].hunt
    p.pos, p.hpp = { x = off or 95, y = 0, z = 0 }, hpp
    giant.foe, giant.pos, giant.hpp = p, { x = (off or 95) + 2, y = 0, z = 0 }, 98
    h.phase, h.target, h.pullPhase, h.fightAt = 'fight', giant.id, 'out', clock
    return p, h
end
local function out() local n = 0 for i = 2, 4 do if math.abs(party[i].pos.x) > 25 then n = n + 1 end end return n end
do
    local p, h = pull(100, 70)
    run(5)
    check(h.pullPhase == 'back' and out() == 0, 'a healthy puller runs home, the party holds the camp', out())
    run(15)
    check(math.abs(p.pos.x) <= 25 and p.foe == giant and party[2].foe == giant, '... and they fight at the camp', p.pos.x)

    p, h = pull(40)
    run(4)
    check(h.pullPhase == 'back' and p.foe == nil and p.pos.x <= 80, 'at 40 of 100 HP it still runs', p.pos.x)
    run(12)
    check(h.pullPhase == nil and p.foe == giant and p.pos.x > 25 and party[2].foe == giant and party[3].foe == giant, '... the party meets it and they fight there', p.pos.x)

    p, h = pull(100)
    local second = bot('Ascetic', 'WAR', 30, { kind = 16, pos = { x = 97, y = 0, z = 0 } })
    second.foe = p
    mobs[2] = second
    run(4)
    check(party[2].pos.x > 10, 'two monsters on it: the party goes out at once', party[2].pos.x)

    p, h = pull(40)
    blocked = true
    run(12)
    check(h.pullPhase == nil and p.foe == giant, 'no way home: it fights where it stands')
end

-- 6b. the members trailed the puller out: a healthy one still brings its monster home, a hurt one is helped there
do
    local function trailed(hpp)
        local p, h = pull(hpp, 60)
        for i = 2, 4 do party[i].pos = { x = 54, y = 0, z = i } end
        return p, h
    end
    local p, h = trailed(100)
    run(3)
    check(h.pullPhase == 'back' and p.foe == nil, 'its party beside it, all well: it runs home', h.pullPhase)
    run(15)
    check(p.foe == giant and math.abs(p.pos.x) <= 25 and math.abs(giant.pos.x) <= 25 and out() == 0, '... and they fight at the camp', p.pos.x)
    p, h = trailed(40)
    run(3)
    check(h.pullPhase == nil and p.foe == giant and p.pos.x > 25, 'its party beside it, hurt: they fight there', p.pos.x)
end

-- 6c. the members' turn comes before the puller's (the puller is still 'out' when its monster turns on it)
do
    local order = { 2, 3, 4, 1 }
    local function runFirst(n, till)
        for k = 1, n do
            clock = clock + 1
            for _, m in ipairs(party) do step(m) end
            if giant.foe then giant.pos = { x = giant.foe.pos.x + 2, y = 0, z = giant.foe.pos.z } end
            for _, i in ipairs(order) do if state[party[i].id].hunt then H.think(party[i], state[party[i].id]) end end
        end
    end
    for _, at in ipairs({ 2, 54 }) do
        local p, h = pull(100, 60)
        for i = 2, 4 do party[i].pos = { x = at, y = 0, z = i } end
        runFirst(3)
        check(h.pullPhase == 'back' and p.foe == nil, 'members first, from x = ' .. at .. ': the puller runs home', h.pullPhase)
        runFirst(17)
        check(p.foe == giant and party[2].foe == giant and math.abs(giant.pos.x) <= 25, '... and they fight at the camp', giant.pos.x)
    end
    local p, h = pull(40, 60)
    runFirst(16)
    check(p.foe == giant and p.pos.x > 25 and party[2].foe == giant, 'members first, a hurt puller: they meet it out there', p.pos.x)
end

-- 7. a detour that leads away from the camp first is not "no way"
do
    local m, h = begin(72)
    local straight = BotMoveTo
    BotMoveTo = function(id, x, y, z) if id == m.id then ents[id].goal = { x = 110, y = 0, z = 0 } return true end return straight(id, x, y, z) end
    H.goHelp, H.wasHelp = function() return false end, H.goHelp
    run(8)
    check(m.pos.x > 100 and h.fallNoWay == nil, 'it goes on around', m.pos.x)
    BotMoveTo, H.goHelp = straight, H.wasHelp
end

-- 8. nobody walks into a fight that cannot be won, or across the zone
do
    begin(72)
    giant.lvl = 45
    run(20)
    check(out() == (party[4].pos.x > 25 and 1 or 0) and party[2].foe == nil, 'a monster 18 levels up: the party stays')
    check(not heard('runs back'), '... and it is not brought to them')
    begin(300)
    run(5)
    check(party[2].foe == nil and math.abs(party[2].pos.x) < 10, '300 yalms off: too far to go')
end

io.write(string.format('test_bots_fall_back: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
