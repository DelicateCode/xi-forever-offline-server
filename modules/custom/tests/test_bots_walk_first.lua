-- (2026-12-28) a bot alone far from its camp walks there before it looks for a pull (bots_hunt_think.lua H.walkToCamp): it
-- used to judge pulls hundreds of yalms off, 0.5 s and more of the server's time each look. The real bots_hunt.lua, run a
-- second at a time on stand-ins.
--   luajit test_bots_walk_first.lua <server root>
local root = assert(arg[1], 'usage: test_bots_walk_first.lua <server root>')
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
function E:isDead() return false end
function E:isAlive() return true end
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

-- every pull looked at: how far its walk is
local senses = require('modules/custom/lua/bots_senses')
local looks, risky = {}, false
senses.pullRisk = function(mob, _, from)
    local p = mob:getPos()
    looks[#looks + 1] = math.sqrt((p.x - from.x) ^ 2 + (p.z - from.z) ^ 2)
    return risky and { mob } or {}, {}, { p }
end
senses.watchers = function() return {} end
local function longest() local m = 0 for _, d in ipairs(looks) do m = math.max(m, d) end return m end

function E:getAllegiance() return 0 end
function E:isNM() return false end
function E:checkDifficulty() return 3 end
local mobs = {}
for z in pairs(zones) do zones[z].getMobs = function() return z == 100 and mobs or {} end end

local function begin(x, t)
    for k in pairs(ents) do ents[k] = nil end
    for k in pairs(state) do state[k] = nil end
    clock = clock + 100
    said, looks, risky, blocked = {}, {}, false, false
    local b = bot('Lone', 'WAR', 8, { pos = { x = x, y = 0, z = 0 } })
    local hare = bot('Hare', 'WAR', 6, { kind = 16 })
    hare.pos = { x = 20, y = 0, z = 0 }
    mobs = { hare }
    local h = { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = 'find', untilT = clock + 7200, scanAt = 0, lastHP = 100 }
    for k, v in pairs(t or {}) do h[k] = v end
    state[b.id] = { hunt = h }
    return b, h
end
local function run(b, n, till)
    for k = 1, n do
        clock = clock + 1
        step(b)
        local r = H.think(b, state[b.id])
        if r or (till and till()) then return k, r end
    end
end

-- 1. 923 yalms off: it walks there, then looks
do
    local b, h = begin(923)
    local took = run(b, 400, function() return #looks > 0 end)
    check(took ~= nil, 'it gets there and looks for a pull')
    check(took and took >= 175 and took <= 200, '... after the walk of about 180 s', took)
    check(longest() <= 60, '... and that pull is a short walk', longest())
    check(h.target ~= nil and h.campWalk == nil, '... it pulls', h.target)

    local far = H.SOLO_FAR
    H.SOLO_FAR = math.huge -- (the rule off: as it was)
    b = begin(923)
    run(b, 400, function() return #looks > 0 end)
    check(longest() > 850, 'without the rule it looks from where it stands', longest())
    H.SOLO_FAR = far
end

-- 2. near its camp nothing changes
do
    check(H.SOLO_FAR == 60, 'the limit: 60 yalms', H.SOLO_FAR)
    local b, h = begin(55)
    local took = run(b, 10, function() return #looks > 0 end)
    check(took == 1 and h.campWalk == nil, '55 yalms off: it looks at once', took)
    b, h = begin(70)
    run(b, 1)
    check(#looks == 0 and h.campWalk ~= nil and b.goal ~= nil, '70 yalms off: it walks')
    run(b, 30, function() return #looks > 0 end)
    check(math.abs(b.pos.x) <= 15, '... to its camp, not only into the circle', b.pos.x)
end

-- 3. no way there: it camps where it stands; the third time in a row the hunt ends
do
    local b, h = begin(300)
    blocked = true
    run(b, 60, function() return heard('camps where it stands') ~= nil end)
    check(heard('Lone cannot get to its camp (300 yalms off): it camps where it stands'), 'no nearer for 40 s: it camps where it stands')
    check(h.camp.x == 300 and h.stuckTries == 1, '... its camp is there', h.camp.x)
    h.camp = { x = 0, y = 0, z = 0 }
    run(b, 60, function() return h.camp.x == 300 end)
    check(h.stuckTries == 2, 'a second time')
    h.camp = { x = 0, y = 0, z = 0 }
    local _, r = run(b, 60)
    check(r == 'home' and state[b.id].hunt == nil, 'a third time: the hunt ends', r)

    b, h = begin(300, { stuckTries = 2 })
    run(b, 100, function() return #looks > 0 end)
    check(h.stuckTries == nil, 'a camp it reached: the count starts again', h.stuckTries)
end

-- 4. held up on the way (a monster in its way, a fight) is not stuck
do
    local b, h = begin(300)
    blocked = true
    run(b, 5)
    for _ = 1, 100 do h.lookWaitUntil = clock + 30; run(b, 1) end
    check(not heard('cannot get to its camp'), 'waiting for a monster to move on: not stuck')
    h.lookWaitUntil = nil
    run(b, 10)
    clock = clock + 120 -- (a fight and a rest: H.think does not come here)
    run(b, 5)
    check(not heard('cannot get to its camp'), 'two minutes of a fight on the way: not stuck')
end

-- 4b. (2026-12-31) held up for good (a far too strong monster stays in the only passage): five minutes, then another zone
do
    local b, h = begin(300)
    blocked = true
    local took, r
    for k = 1, 600 do
        h.lookWaitUntil = clock + 30
        local _, ret = run(b, 1)
        if ret then took, r = k, ret break end
    end
    check(r == 'home' and took >= H.SOLO_HELD and took <= H.SOLO_HELD + 5, 'held for good: the hunt ends after 5 minutes', took)
    check(heard('comes no nearer to its camp for 5 min') and state[b.id].emptyZone == 100, '... and the next one is in another zone')
    -- a fight and a rest in between do not count
    b, h = begin(300)
    blocked = true
    for _ = 1, 200 do h.lookWaitUntil = clock + 30; run(b, 1) end
    clock = clock + 400
    local gone
    for _ = 1, 60 do h.lookWaitUntil = clock + 30; local _, ret = run(b, 1); gone = gone or ret end
    check(not gone, 'a fight of 400 s in between is not counted')
    b, h = begin(300)
    run(b, 5)
    clock = clock + 400 -- (a fight, and after it another camp)
    h.camp = { x = -200, y = 0, z = 0 }
    local _, ret = run(b, 3)
    check(ret == nil and state[b.id].hunt == h, '... nor when it takes another camp after it')
end

-- 5. the walk is not time without a monster (H.SOLO_EMPTY)
do
    local b, h = begin(923)
    mobs = {}
    h.emptySince = clock - 200
    run(b, 260, function() return h.campWalk == nil and h.emptySince ~= nil and math.abs(b.pos.x) <= 15 end)
    check(state[b.id].hunt == h, 'it is still hunting when it gets there')
    check(clock - h.emptySince >= 195 and clock - h.emptySince <= 215, '... with its 200 s, not 380', clock - h.emptySince)
end

-- 6. no way to the camp (the path finder says so): another camp at once, not 40 s of standing
-- (which monster the next camp is by, and on which side of it, is drawn: the draw is held here; 6a lets it run free)
local random = math.random
local function draw(v)
    math.random = v and function(a, b)
        if not a then
            return v
        end

        return (b and a or 1) + math.floor(v * ((b or a) - (b and a or 1) + 1))
    end or random
end

do
    draw(0.99) -- (the last monster of the list, on its far side)
    local z, high = zones[100], function() return true end
    z.canReach = function(_, _, to) return not high(to) end
    z.findClosestNavPoint = function(_, p) return p end
    local b, h = begin(90)
    local asked = 0
    high = function(p) asked = asked + 1 return p.x < 50 end -- (every spot by the first camp is up a cliff)
    local far = bot('Sheep', 'WAR', 6, { kind = 16 })
    far.pos = { x = 210, y = 0, z = 0 } -- (120 yalms from it: another place to hunt, on its own side)
    mobs[#mobs + 1] = far
    run(b, 1)
    check(heard('Lone has no way to its camp (90 yalms off): it looks for another one'), 'no way there: it says so at once')
    check(h.camp.x > 180, '... and has another camp the same second', h.camp.x)
    check(b.goal == nil and h.stuckTries == nil, '... it did not set off, and is not stuck')
    run(b, 60, function() return #looks > 0 end)
    check(#looks > 0 and longest() <= 60, '... it walks to that one and hunts there', longest())
    check(not heard('camps where it stands'), '... nowhere stuck')

    -- asked once a walk, not every second
    b, h = begin(923)
    asked, high = 0, function() asked = asked + 1 return false end
    run(b, 100)
    check(asked == 0 and h.campWalk ~= nil, 'more than 100 yalms off: not asked yet, it walks', asked)
    run(b, 70)
    check(asked == 1, 'a way there: asked once, near the camp', asked)

    -- the path finder's wrong "no" for a far camp (40 of 43 at 900 yalms and more): it walks there and hunts
    b, h = begin(923)
    local first = h.camp
    high = function() return b.pos.x > 512 end
    run(b, 300, function() return #looks > 0 end)
    check(#looks > 0 and h.camp == first and math.abs(b.pos.x) <= 15, 'a far camp it says "no way" to: it gets there', b.pos.x)
    check(not heard('no way to its camp') and not heard('camps where it stands'), '... and never gives it up')

    -- really no way, seen only when near: another camp then, and the walk was not time without a monster
    b, h = begin(500)
    mobs[#mobs + 1] = bot('Sheep', 'WAR', 6, { kind = 16, pos = { x = 210, y = 0, z = 0 } })
    high = function(p) return p.x < 50 end
    h.emptySince = clock - 100
    run(b, 120, function() return heard('has no way to its camp') ~= nil end)
    check(heard('has no way to its camp') and b.pos.x <= 100 and b.pos.x > 90, 'no way, seen at 100 yalms: another camp then', b.pos.x)
    check(h.camp.x > 100, '... elsewhere', h.camp.x)
    check(clock - h.emptySince <= 105, '... the walk is not counted as an empty place', clock - h.emptySince)

    -- no camp it can reach at all: SOLO_CAMPS tries, one a second, then where it stands; the third time the hunt ends
    draw(0.5) -- (on the side away from it: too far to hunt from where it stands)
    b, h = begin(90)
    high = function() return true end
    local took = run(b, 60, function() return heard('camps where it stands') ~= nil end)
    check(took == H.SOLO_CAMPS + 1, 'no camp with a way: after 5 more it camps where it stands', took)
    check(h.camp.x == 90 and h.noWayCamps == nil and h.stuckTries == 1, '... there', h.camp.x)
    h.stuckTries, h.camp = 2, { x = 0, y = 0, z = 0 }
    local _, r = run(b, 30)
    check(r == 'home', '... the third time in a row: the hunt ends', r)

    -- a path finder that fails is no reason to give the camp up
    b, h = begin(90)
    z.canReach = function() error('no map') end
    run(b, 2)
    check(h.campWalk ~= nil and b.goal ~= nil, 'the path finder fails: it walks as before')
    z.canReach, z.findClosestNavPoint = nil, nil
    draw(nil)
end

-- 6a. whatever is drawn: with one side of the zone open it always hunts within a minute, at a camp near it; with no way
-- anywhere it hunts near by or ends its hunt after three tries. Never does it stand there for good
do
    local z, worst, lost = zones[100], { 0, 0 }, 0
    z.findClosestNavPoint = function(_, p) return p end
    for seed = 1, 120 do
        math.randomseed(seed)
        local open = seed % 2 == 0
        z.canReach = function(_, _, to) return open and to.x >= 50 end
        local b, h = begin(90)
        mobs[#mobs + 1] = bot('Sheep', 'WAR', 6, { kind = 16, pos = { x = 210, y = 0, z = 0 } })
        local took, r = run(b, 200, function() return #looks > 0 end)
        local hunts = #looks > 0 and math.abs(b.pos.x - h.camp.x) <= 60
        local ends = not open and r ~= nil and heard('it ends this hunt') ~= nil
        worst[open and 1 or 2] = math.max(worst[open and 1 or 2], took or 999)
        lost = lost + ((hunts or ends) and 0 or 1)
    end

    check(lost == 0 and worst[1] <= 60 and worst[2] <= 120, '120 draws: it hunts, or ends its hunt', lost .. ' lost, the longest ' .. worst[1] .. ' and ' .. worst[2] .. ' s')
    z.canReach, z.findClosestNavPoint = nil, nil
end

-- 6b. a way that leads away from the camp first; what a walk that fails leaves behind
do
    -- 40 s away from the camp, then to it: a real way (Valkurm, 420 -190 to 730 -180)
    local b, h = begin(300)
    local first, move, t0 = h.camp, BotMoveTo, clock
    BotMoveTo = function(id, x, y, z) if clock - t0 < 40 then x = 900 end return move(id, x, y, z) end
    for _ = 1, 260 do
        if clock - t0 == 40 then b.goal = nil end
        run(b, 1)
        if #looks > 0 then break end
    end
    BotMoveTo = move
    check(h.camp == first and #looks > 0 and math.abs(b.pos.x) <= 15, 'a way that leads off for 40 s: it gets there', b.pos.x)

    -- standing on one spot: 40 s, not 90
    b, h = begin(300)
    blocked = true
    local took = run(b, 120, function() return heard('camps where it stands') ~= nil end)
    check(took and took <= 42, 'on one spot: 40 s', took)

    -- a long walk that ends stuck is no time without a monster
    b, h = begin(923)
    mobs = {}
    h.emptySince = clock - 25
    run(b, 100)
    blocked = true
    run(b, 60, function() return heard('camps where it stands') ~= nil end)
    check(heard('camps where it stands') and clock - h.emptySince <= 30, 'a walk that ends stuck: its 25 s without a monster are still 25', h.emptySince and clock - h.emptySince)

    -- a fight in between: not in a row
    b, h = begin(10, { stuckTries = 2 })
    local dead = bot('Sheep', 'WAR', 6, { kind = 16, hpp = 0 })
    h.phase, h.target, h.fightAt = 'fight', dead.id, clock
    ents[dead.id] = nil -- (killed)
    run(b, 1)
    check(h.stuckTries == nil, 'it fought here: the count starts again', h.stuckTries)
end

-- 7. a party keeps its own rule
do
    local called, walk = 0, H.walkToCamp
    H.walkToCamp = function(...) called = called + 1 return walk(...) end
    local a = begin(300)
    local c, d = bot('Healer', 'WHM', 8, { pos = { x = 300, y = 0, z = 0 } }), bot('Third', 'MNK', 8, { pos = { x = 300, y = 0, z = 0 } })
    for _, m in ipairs({ a, c, d }) do m.party = { a, c, d } end
    state[a.id].hunt.leaderOf = true
    state[c.id], state[d.id] = { hunt = { phase = 'member', zone = 100 } }, { hunt = { phase = 'member', zone = 100 } }
    run(a, 10)
    check(called == 0 and #looks == 0 and a.goal ~= nil, 'a party walks by its own rule, as before', called)
    H.walkToCamp = walk
end

io.write(string.format('test_bots_walk_first: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
