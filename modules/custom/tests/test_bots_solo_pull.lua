-- (2026-12-29) a bot alone opens its fights from range, as a party's puller does (bots_hunt_pull.lua H.opensFromRange,
-- H.soloMeets): a shot or Provoke, then it lets the monster come. The real bots_hunt.lua on stand-ins, a second at a time.
--   luajit test_bots_solo_pull.lua <server root>
local root = assert(arg[1], 'usage: test_bots_solo_pull.lua <server root>')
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

-- what it wears and does at range
xi.slot = { RANGED = 2, AMMO = 3 }
local gear = require('modules/custom/lua/bots_gear')
gear.pullRounds = function(b) return b.rounds or 0 end
function E:getEquipID(slot) return slot == 2 and (self.bow or 0) or slot == 3 and ((self.rounds or 0) > 0 and 17318 or 0) or 1 end
function E:getWeaponSkillType(slot) return slot == 2 and self.bow and 25 or 0 end
function E:checkDifficulty() return 2 end -- (easy prey: what a bot alone takes from Lv15)
function E:getBaseSpeed() return self.speed or 50 end
function E:getSubJob() return self.sub or 0 end
function E:getSubLvl() return self.subLvl or 0 end
BotFollow = function(id, to, near)
    local p, q = ents[id].pos, to.pos
    local d = math.sqrt((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2)
    if d > near then
        ents[id].goal = { x = q.x + (p.x - q.x) / d * near, y = 0, z = q.z + (p.z - q.z) / d * near }
    end
    return true
end
local lands, log = true, {}
local function gap(a, b) return math.sqrt((a.pos.x - b.pos.x) ^ 2 + (a.pos.z - b.pos.z) ^ 2) end
-- (the server: no shot at what it does not face, within 45 degrees)
function E:lookAt(p) local d = math.max(0.01, math.sqrt((p.x - self.pos.x) ^ 2 + (p.z - self.pos.z) ^ 2)) self.face = { (p.x - self.pos.x) / d, (p.z - self.pos.z) / d } end
local function faces(b, m)
    local d = math.max(0.01, gap(b, m))
    return b.face ~= nil and (b.face[1] * (m.pos.x - b.pos.x) + b.face[2] * (m.pos.z - b.pos.z)) / d > 0.7
end
BotShoot = function(id, target)
    if not faces(ents[id], target) then log[#log + 1] = { 'refused', gap(ents[id], target) } return false end
    log[#log + 1] = { 'shot', gap(ents[id], target) }
    ents[id].rounds = ents[id].rounds - 1
    if lands then target.foe = ents[id] end
    return true
end
BotAbility = function(id, ability, target)
    log[#log + 1] = { 'provoke', gap(ents[id], target), ability }
    if lands and target.foe == nil then target.foe = ents[id] end
    return true
end
BotFoesOn = function(id) local n = 0 for _, m in ipairs(mobs) do if m.foe and m.foe.id == id then n = n + 1 end end return n end

local function begin(job, lvl, t)
    for k in pairs(ents) do ents[k] = nil end
    for k in pairs(state) do state[k] = nil end
    clock, said, looks, risky, blocked, lands, log = clock + 100, {}, {}, false, false, true, {}
    local b = bot('Lone', job, lvl, t)
    local hare = bot('Hare', 'WAR', lvl - 2, { kind = 16, pos = { x = 35, y = 0, z = 0 } })
    for i = #mobs, 1, -1 do mobs[i] = nil end
    mobs[1] = hare
    state[b.id] = { hunt = { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = 'find', untilT = clock + 7200, scanAt = 0, lastHP = 100, errandDone = true } }
    return b, hare, state[b.id].hunt
end
-- a second: the bot walks, the monster runs at whoever it is on (6 yalms), then the bot thinks. Stops when the bot fights
local function run(b, n, till)
    for k = 1, n do
        clock = clock + 1
        step(b)
        for _, m in ipairs(mobs) do
            if m.foe and (m.speed or 50) > 0 and gap(m, m.foe) > 2 then
                local d = gap(m, m.foe)
                local s = math.min(6, d - 2)
                m.pos = { x = m.pos.x + (m.foe.pos.x - m.pos.x) / d * s, y = 0, z = m.pos.z + (m.foe.pos.z - m.pos.z) / d * s }
            end
        end
        if state[b.id].hunt then H.think(b, state[b.id]) end
        if till and till() then return k end
    end
end
local function first() return log[1] and log[1][1] or 'none' end

-- 1. a Thief and a Warrior with a bow: a shot from range, the monster comes to them
for _, job in ipairs({ 'THF', 'WAR', 'MNK' }) do
    local b, hare = begin(job, 20, { bow = 17153, rounds = 24 })
    local at = run(b, 40, function() return b.foe ~= nil end)
    check(first() == 'shot' and log[1][2] >= 12 and log[1][2] <= 18, job .. ' alone shoots first', first() .. ' ' .. tostring(log[1] and log[1][2]))
    check(#log == 1, '... once', #log)
    check(at and b.pos.x < 24 and gap(b, hare) <= 5.1, '... and lets it come', (at or 'never') .. ' at ' .. b.pos.x .. ' gap ' .. gap(b, hare))
end

-- 2. Provoke without a bow, or with few rounds left
do
    local b = begin('WAR', 20)
    run(b, 40, function() return b.foe ~= nil end)
    check(first() == 'provoke' and log[1][2] <= 15 and log[1][3] == 35 and b.foe ~= nil, 'no bow: Provoke', first())
    b = begin('WAR', 20, { bow = 17153, rounds = 7 })
    run(b, 40, function() return b.foe ~= nil end)
    check(first() == 'provoke' and b.rounds == 7, '7 rounds left: Provoke, the arrows are kept', first() .. ' ' .. b.rounds)
    b = begin('THF', 20, { sub = 1, subLvl = 10 })
    run(b, 40, function() return b.foe ~= nil end)
    check(first() == 'provoke', 'a Thief with Warrior as its support job: Provoke', first())
end

-- 3. nothing to pull with: walks up, as before
do
    for _, c in ipairs({ { 'THF', 20 }, { 'WAR', 4 }, { 'MNK', 20 }, { 'THF', 20, { bow = 17153, rounds = 7 } } }) do
        local b, hare = begin(c[1], c[2], c[3])
        local at = run(b, 40, function() return b.foe ~= nil end)
        check(#log == 0 and at, c[1] .. c[2] .. ' with nothing: walks up', first() .. ' ' .. tostring(at))
    end
end

-- 4. a Ranger, a Black Mage: not this
do
    for _, job in ipairs({ 'RNG', 'BLM', 'WHM', 'RDM', 'BRD' }) do
        local b, _, h = begin(job, 20, { bow = 17153, rounds = 24 })
        run(b, 3)
        check(#log == 0 and not H.opensFromRange(b, { target = 1 }) and h.soloPull == nil, job .. ': by its own rules')
    end
end

-- 5. nothing lands: it walks in, within half a minute
do
    local b = begin('THF', 20, { bow = 17153, rounds = 24 })
    lands = false
    local at = run(b, 60, function() return b.foe ~= nil end)
    check(at and at <= 30 and #log <= 4, 'its shots do not land: it walks in', tostring(at) .. ' shots ' .. #log)
end

-- 6. when it does not wait: a worm, one hit from afar, a second monster
do
    local b, worm = begin('THF', 20, { bow = 17153, rounds = 24 })
    worm.speed = 0
    local at = run(b, 40, function() return b.foe ~= nil end)
    check(at and at <= 8, 'a worm: it goes to it', at)
    local b2, archer = begin('THF', 20, { bow = 17153, rounds = 24 })
    archer.speed = 0.0001
    run(b2, 40, function() return archer.foe ~= nil end)
    b2.hpp = 90
    at = run(b2, 6, function() return b2.foe ~= nil end)
    check(at and at <= 3, 'hit from afar: it goes to it', at)
    local b3, slow = begin('THF', 20, { bow = 17153, rounds = 24 })
    slow.speed = 0.0001
    slow.pos.x = 35
    run(b3, 40, function() return slow.foe ~= nil end)

    for _, m in ipairs(mobs) do m.speed = 0.0001 end
    at = run(b3, 12, function() return b3.foe ~= nil end)
    check(at ~= nil and at <= 12, 'one that never comes: 6 s at most', at)
end

-- 6b. the monster is close and behind it: it turns and shoots at once
for _, x in ipairs({ -10, -17 }) do
    local b, hare = begin('THF', 20, { bow = 17153, rounds = 24, face = { 1, 0 } })
    hare.pos.x = x
    local at = run(b, 30, function() return b.foe ~= nil end)
    check(first() == 'shot' and #log == 1 and at and at <= 6, 'behind it, ' .. -x .. ' yalms: it turns and shoots', first() .. ' ' .. #log .. ' after ' .. tostring(at))
end

-- 6c. another monster attacks it on its way to the shot: that one first
do
    local b, hare, h = begin('THF', 20, { bow = 17153, rounds = 24 })
    hare.pos.x = 45
    run(b, 2)
    local rat = bot('Rat', 'WAR', 15, { kind = 16, pos = { x = b.pos.x + 3, y = 0, z = 0 } })
    rat.isEngaged = function() return true end
    rat.foe = b
    mobs[2] = rat
    local at = run(b, 8, function() return b.foe ~= nil end)
    check(at and b.foe == rat and h.target == rat.id and #log == 0, 'attacked on the way: it fights that one', tostring(at) .. ' ' .. first())
end

-- 6d. the same turn for a party's puller
do
    local b, hare, h = begin('THF', 20, { bow = 17153, rounds = 24, face = { 1, 0 } })
    local mate = bot('Mate', 'WAR', 20, { pos = { x = 1, y = 0, z = 0 } })
    b.party = { b, mate }
    mate.party = b.party
    state[mate.id] = { hunt = { zone = 100, camp = h.camp, phase = 'member', untilT = clock + 7200, lastHP = 100 } }
    hare.pos.x = -12
    h.leaderOf = true
    run(b, 12, function() return #log > 0 end)
    check(first() == 'shot', "a party's puller turns to it too", first() .. ' ' .. tostring(h.phase))
end

-- 7. the off switch
do
    H.SOLO_PULL = false
    local b = begin('THF', 20, { bow = 17153, rounds = 24 })
    run(b, 40, function() return b.foe ~= nil end)
    check(#log == 0 and b.foe ~= nil, 'switched off: walks up, as before', first())
    H.SOLO_PULL = true
end

-- 8. a party's puller: as before, a spell counts, its last arrows too
do
    local b = begin('THF', 20, { bow = 17153, rounds = 3 })
    check(H.opensFromRange(b, { pullPhase = 'out' }) == true, 'in a party it shoots its last arrows')
    b = begin('MNK', 20)
    check(not H.opensFromRange(b, { pullPhase = 'out' }), '... with nothing: by hand')
end

io.write(string.format('test_bots_solo_pull: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
