-- (2026-12-30) the road to a camp: a wide way around a monster far too strong for the party, never from inside its
-- range (H.lookAhead), and the others keep away from one the party cannot beat (H.leaveIt). The real bots_hunt.lua and
-- bots_senses.lua on stand-ins.
--   luajit test_bots_safe_roads.lua <server root>
local root = assert(arg[1], 'usage: test_bots_safe_roads.lua <server root>')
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

local JOB = { WAR = 1, MNK = 2, WHM = 3, BLM = 4, RDM = 5, THF = 6 }
xi = { job = JOB, objType = { PC = 1, MOB = 16 }, effect = {}, slot = {}, item = {}, jobAbility = {}, magic = { spell = {} }, bots = {}, settings = { main = {}, map = {} }, allegiance = { MOB = 0 } }
local ents, foes, zones, mobs = {}, {}, {}, {}
local E = {}
E.__index = function(_, k)
    return rawget(E, k) or (k:find('^%l+%u') and function() return nil end) or nil
end
local nextId = 0
local function ent(name, job, lvl, x, z, t)
    nextId = nextId + 1
    local e = { id = nextId, name = name, job = JOB[job], lvl = lvl, hpp = 100, pos = { x = x or 0, y = 0, z = z or 0 }, zone = 100 }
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
function E:getMPP() return 100 end
function E:getMP() return 100 end
function E:getMaxMP() return 100 end
function E:getMaxHP() return 500 end
function E:getHP() return 5 * self.hpp end
function E:getTP() return 0 end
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
function E:getAnimation() return 0 end
function E:getGambitsEnabled() return true end
function E:hasStatusEffect() return false end
function E:getCharVar() return 0 end
function E:getLocalVar() return 0 end
function E:getEquipID() return 1 end
function E:isNM() return false end
function E:getAllegiance() return 0 end
function E:checkDifficulty(m) return m.lvl > self.lvl - 6 and 3 or 0 end

local walls = {} -- (x of a wall across the way: no sight from one side to the other)
zones[100] = setmetatable({ getID = function() return 100 end, getMobs = function() return mobs end, getName = function() return 'Zone' end, getPlayers = function() return {} end,
    isNavigablePoint = function(_, p) return not (walls.nav and walls.nav(p)) end, canReach = function() return true end,
    lineOfSight = function(_, a, b) return not (walls.sight and walls.sight(a, b)) end }, { __index = function() return function() return nil end end })
GetZone = function(z) return zones[z] end
GetPlayerByID = function(id) return ents[id] end
GetMobByID = function(id) return ents[id] end
local real = {}
BotIsBot = function(id) return not real[id] end
local moving, goal, stops = {}, {}, 0
BotIsMoving = function(id) return moving[id] == true end
BotFoesOn = function(id) return foes[id] or 0 end
BotHeal = function() return true end
BotAttackOff = function(id) ents[id].foe = nil end
BotStop = function(id) moving[id] = nil; stops = stops + 1 end
BotMoveTo = function(id, x, y, z) goal[id] = { x = x, y = y, z = z }; moving[id] = true return true end
local none = function() return true end
BotAttack, BotFollow, BotChat, BotLeaveParty, BotInvite, BotCast, BotAbility, BotWeaponSkill, BotShoot, BotHomepoint = none, none, none, none, none, none, none, none, none, none

local H = dofile(root .. '/modules/custom/lua/bots_hunt.lua')
local senses = require('modules/custom/lua/bots_senses')
-- (a monster's senses, as the server would say them)
senses.info = function(m) return m.kind == 16 and { aggressive = m.aggro ~= false, noAggro = false, detects = 1, sight = 15, sound = 8, magic = 10, linkRadius = 10 } or nil end
local state = {}
H.setup(state)

local lead, two, three = ent('Lead', 'WAR', 24), ent('Two', 'WHM', 24), ent('Three', 'BLM', 24)
local function group(...) local p = { ... } for _, m in ipairs(p) do m.party = p end return p end
local dest = { x = 300, y = 0, z = 0 }
local h
local function begin(x, z, lvl)
    clock = clock + 1000
    walls, moving, goal, foes, stops, said = {}, {}, {}, {}, 0, {}
    group(lead, two, three)
    for _, m in ipairs({ lead, two, three }) do m.pos, m.foe, m.hpp = { x = 0, y = 0, z = 0 }, nil, 100 end
    mobs = { ent('Evil_Weapon', 'WAR', lvl or 37, x, z or 0, { kind = 16 }) }
    h = { camp = dest, phase = 'travel' }
    state[lead.id], state[two.id], state[three.id] = { hunt = h }, { hunt = { camp = dest } }, { hunt = { camp = dest } }
    return mobs[1]
end
-- how near the way comes to p
local function nearest(way, p)
    local best, a = math.huge, lead.pos
    for _, b in ipairs(way) do best = math.min(best, H.wayGap(a, b, p)); a = b end
    return best
end

-- the way around
local m = begin(38)
check(H.lookAhead(lead, h, dest) == false and h.safeWalk ~= nil, 'seen from afar: it walks around it')
check(nearest(h.safeWalk.route, m.pos) >= 25, '... 25 yalms clear of it or more (it notices from 15)', h.safeWalk and nearest(h.safeWalk.route, m.pos))

m = begin(17)
check(H.lookAhead(lead, h, dest) == true and h.safeWalk == nil, 'inside its range already: no way "around" it')
check(goal[lead.id] and goal[lead.id].x < 0, '... it steps back first', goal[lead.id] and goal[lead.id].x)

m = begin(22)
check(H.lookAhead(lead, h, dest) == true and h.safeWalk == nil and goal[lead.id].x < 0, 'nearer than the wide way: back first')
lead.pos = { x = -15, y = 0, z = 0 }; moving = {}; clock = clock + 2
check(H.lookAhead(lead, h, dest) == false and nearest(h.safeWalk.route, m.pos) >= 25, '... then the wide way')

m = begin(38); walls.sight = function(a, b) return math.abs(b.z - a.z) > 5 end
check(H.lookAhead(lead, h, dest) == true and h.safeWalk == nil and h.lookWaitUntil ~= nil, 'a tunnel (the way bends): it waits, no detour')

m = begin(10, 13, 37)
check(H.lookAhead(lead, h, dest) == true and h.safeWalk == nil and goal[lead.id].x < 0, 'inside its range, beside the way: back too')
m = begin(10, 13, 37); H.ROAD_BERTH = false
check(H.lookAhead(lead, h, dest) == false and h.safeWalk ~= nil, 'switched off: as before (past its nose)')
H.ROAD_BERTH = 10

m = begin(38, 14, 27)
check(H.lookAhead(lead, h, dest) == false and nearest(h.safeWalk.route, m.pos) < 25, 'one they can fight: the short way, as before')

m = begin(38, 0, 29)
check(H.roadStrong(lead, m), 'three Lv24: 5 levels over them is far too strong')
group(lead, two, three, ent('A', 'WAR', 24), ent('B', 'WAR', 24), ent('C', 'WAR', 24))
check(not H.roadStrong(lead, m), '... six: not yet (7)')
lead.party = nil
check(not H.roadStrong(lead, m), 'alone: 7, as before')

-- keeping away from a fight nobody can win
m = begin(5); m.foe = lead
local hm = state[two.id].hunt
check(H.leaveIt(two, hm, dest, m, clock) == true and goal[two.id] and goal[two.id].x < -10, 'Lv37 on the leader: the others go away from it', goal[two.id] and goal[two.id].x)
check(heard('Two keeps away from Evil_Weapon Lv37: Lead holds it') ~= nil, '... said')
do -- (2026-12-31) going away took it to within 50 yalms of the camp: it does not go back for that
    local at, mpos = two.pos, m.pos
    two.pos, moving, goal[two.id] = { x = dest.x - 40, y = 0, z = dest.z }, {}, nil
    m.pos = { x = dest.x - 60, y = 0, z = dest.z }
    check(H.leaveIt(two, hm, dest, m, clock + 1) == true, 'it keeps away at the camp too')
    m.pos = { x = dest.x - 45, y = 0, z = dest.z }
    check(H.leaveIt(two, hm, dest, m, clock + 1) == false and hm.leftIt == nil, '... until the monster itself is there')
    m.pos = mpos
    two.pos = at
    H.leaveIt(two, hm, dest, m, clock + 1)
end
two.pos, moving = { x = -45, y = 0, z = 0 }, {}; goal[two.id] = nil
check(H.leaveIt(two, hm, dest, m, clock + 5) == true and goal[two.id] == nil, '45 yalms off: it waits there')
check(H.leaveIt(two, hm, dest, nil, clock + 6) == true, '... also when nobody names the monster any more')
do -- (2026-12-31) another monster falls upon one of those who keep away: help comes first, but only for one they can fight
    local add = ent('Tiger', 'WAR', 25, { kind = 16 })
    add.pos, add.foe = { x = three.pos.x + 2, y = 0, z = three.pos.z }, three
    mobs[#mobs + 1] = add
    three.pos = { x = two.pos.x + 5, y = 0, z = two.pos.z }
    add.pos = { x = three.pos.x, y = 0, z = 3 }
    hm.leftIt, foes[three.id], foes[lead.id] = m:getID(), 1, 1
    check(H.addOnOthers(two, hm) == add, 'a monster they can fight on one beside it: that one first')
    add.lvl = 40
    check(H.addOnOthers(two, hm) == nil, '... not one as hopeless as the first')
    add.lvl, add.pos = 25, { x = m.pos.x + 5, y = 0, z = m.pos.z }
    check(H.addOnOthers(two, hm) == nil, '... nor one beside the monster they keep away from')
    add.foe = lead
    add.pos = { x = three.pos.x, y = 0, z = 3 }
    check(H.addOnOthers(two, hm) == nil, '... nor for the one that holds it: it has its fight')
    hm.leftIt, add.foe = nil, three
    check(H.addOnOthers(two, hm) == nil, 'nothing to keep away from: not its business (the usual help)')
    hm.leftIt, add.hpp, add.foe, foes[three.id], foes[lead.id] = m:getID(), 0, nil, nil, nil
end
lead.hpp = 0; m.foe = nil
check(H.leaveIt(two, hm, dest, m, clock + 7) == false and hm.leftIt == nil, 'the leader fell: over')
check(H.leaveIt(lead, h, dest, m, clock) == false, 'nobody on it: over')

m = begin(5); m.foe = two
check(H.leaveIt(two, state[two.id].hunt, dest, m, clock) == false, 'the one it is on fights it')
check(H.leaveIt(lead, h, dest, m, clock) == true and goal[lead.id].x < -10, '... the leader goes too')

m = begin(5, 0, 29); m.foe = lead
check(not H.leaveIt(two, state[two.id].hunt, dest, m, clock), '5 levels over them: they fight together')
m.lvl = 30
check(H.leaveIt(two, state[two.id].hunt, dest, m, clock), '... 6, three of them: not')
group(lead, two, three, ent('D', 'WAR', 24), ent('E', 'WAR', 24), ent('F', 'WAR', 24))
check(not H.leaveIt(two, state[two.id].hunt, dest, m, clock), '... six of them: they fight it')
m.lvl = 32
check(H.leaveIt(two, state[two.id].hunt, dest, m, clock), '... 8 levels over: not')

m = begin(5); m.foe = lead
check(not H.leaveIt(two, state[two.id].hunt, { x = 30, y = 0, z = 0 }, m, clock), 'at their camp: as before')
real[three.id] = true
check(not H.leaveIt(two, state[two.id].hunt, dest, m, clock), 'a real player in the party: they never leave')
real = {}
H.LEAVE_FAR = false
check(not H.leaveIt(two, state[two.id].hunt, dest, m, clock), 'switched off')
H.LEAVE_FAR = 45
m.foe = ent('Stranger', 'WAR', 20)
check(not H.leaveIt(two, state[two.id].hunt, dest, m, clock), 'on somebody else: not theirs')

m = begin(5); m.foe = lead; hm = state[two.id].hunt
H.leaveIt(two, hm, dest, m, clock)
check(not H.leaveIt(two, hm, dest, m, clock + 121), 'no longer than two minutes')

m = begin(5); m.foe = lead; walls.nav = function(p) return p.x < -10 end
check(H.leaveIt(two, state[two.id].hunt, dest, m, clock) == true and goal[two.id] and goal[two.id].x > -10, 'a wall behind it: to a side', goal[two.id] and goal[two.id].x)

-- the whole turn: a member does not help its leader there
m = begin(5); m.foe = lead; lead.foe = m
h.phase, h.target = 'fight', m.id
hm = state[two.id].hunt; hm.zone, hm.untilT, h.zone, h.untilT, hm.phase = 100, clock + 3000, 100, clock + 3000, 'member'
two.fought = 0
xi.bots.attackTurn = function(b) b.fought = (b.fought or 0) + 1 end
local ok, err = pcall(H.think, two, state[two.id])
check(ok, 'the turn runs', err)
check(two.fought == 0 and goal[two.id] and goal[two.id].x < -10, '... it leaves the monster to its leader')

-- the leader's own turns, a member attacked: it goes away and stays there (30 turns), the member healthy or hurt
for _, hp in ipairs({ 100, 40 }) do
    m = begin(5); m.foe = two; two.hpp = hp; foes[two.id] = 1
    two.pos = { x = 3, y = 0, z = 0 }
    h.zone, h.untilT, h.startAt, h.huntLvl = 100, clock + 3000, clock, 24
    BotIsMoving = function(id) return moving[id] == true and (goal[id].x - ents[id].pos.x) ^ 2 + (goal[id].z - ents[id].pos.z) ^ 2 > 1 end
    local bad, sat = -math.huge, 0
    BotHeal = function(id, on) if on and id == lead.id then sat = sat + 1 end return true end
    for _ = 1, 30 do
        clock = clock + 1
        local okL, errL = pcall(H.think, lead, state[lead.id])
        if not okL then check(false, 'the leader turn runs', errL) break end
        local g = goal[lead.id]
        if g and moving[lead.id] then -- (5 yalms a second)
            local dx, dz = g.x - lead.pos.x, g.z - lead.pos.z
            local len = math.sqrt(dx * dx + dz * dz)
            local f = len > 5 and 5 / len or 1
            lead.pos = { x = lead.pos.x + dx * f, y = 0, z = lead.pos.z + dz * f }
        end
        bad = math.max(bad, lead.pos.x)
    end
    check(bad <= 0 and lead.pos.x <= -35, 'a member at ' .. hp .. '% holds it: the leader stays away', lead.pos.x .. ' / ' .. bad)
    check(sat == 0, '... on its feet', sat)
end
BotHeal = function() return true end
BotIsMoving = function(id) return moving[id] == true end

-- the hills, a pet, another zone, the one it is on, the same monster later
m = begin(38); dest.y = 60
walls.sight = function(a, b) return math.abs(b.y - a.y) > 0.5 * math.sqrt((b.x - a.x) ^ 2 + (b.z - a.z) ^ 2) end
check(H.lookAhead(lead, h, dest) == false and h.safeWalk ~= nil, 'a camp far below: it still walks around')
dest.y = 0

m = begin(5); m.foe = ent('Carbuncle', 'WAR', 24, 5, 0, { kind = 2, getMaster = function() return lead end })
check(H.leaveIt(two, state[two.id].hunt, dest, m, clock), 'the pet of one of them holds it: they keep away too')
m.zone = 101
check(not H.leaveIt(two, state[two.id].hunt, dest, m, clock), 'in another zone: no')

m = begin(5); m.foe = two
check(H.holdsAlone(two, dest, m) and not H.holdsAlone(two, { x = 20, y = 0, z = 0 }, m), 'the one it is on does not bring it to the others, but near their camp')

m = begin(5); m.foe = lead; hm = state[two.id].hunt
H.leaveIt(two, hm, dest, m, clock); m.hpp = 0; H.leaveIt(two, hm, dest, nil, clock + 60)
check(hm.leftIt == nil, 'it died: forgotten')
m.hpp = 100
check(H.leaveIt(two, hm, dest, m, clock + 600), '... back later: they keep away again')

-- something weaker on the leader while a member holds the strong one: it fights that
m = begin(5); m.foe = two; foes[two.id] = 1
local gob = ent('Goblin', 'WAR', 20, -41, 0, { kind = 16 }); mobs[2] = gob
lead.pos = { x = -40, y = 0, z = 0 }
h.zone, h.untilT, h.startAt, h.huntLvl = 100, clock + 3000, clock, 24
pcall(H.think, lead, state[lead.id])
check(h.leftIt == m.id, 'the leader keeps away ...', h.leftIt)
gob.foe, foes[lead.id], lead.fought = lead, 1, 0
for _ = 1, 10 do clock = clock + 1; local okF, errF = pcall(H.think, lead, state[lead.id]); if not okF then check(false, 'turn', errF) break end end
check(h.target == gob.id and h.phase == 'fight', '... until a goblin is on it: it fights that one', h.target)

-- the strong one turns on a member and back: the member's gambits go off again
m = begin(5); m.foe = lead; lead.foe = m; h.phase, h.target = 'fight', m.id
hm = state[two.id].hunt; hm.zone, hm.untilT, h.zone, h.untilT, hm.phase = 100, clock + 3000, 100, clock + 3000, 'member'
local off = 0
H.setParty({ engineStop = function() off = off + 1 end, stayBack = function() return false end, act = function() return true end })
pcall(H.think, two, state[two.id])
check(off == 1, 'it keeps away: its gambits off', off)
m.foe, foes[two.id] = two, 1; clock = clock + 1; pcall(H.think, two, state[two.id])
check(hm.leftIt == nil and off == 1, '... the monster on itself: it fights')
m.foe, foes[two.id] = lead, 0; clock = clock + 1; pcall(H.think, two, state[two.id])
check(off == 2 and hm.leftAt == clock, '... and back: off again, the two minutes anew', off)

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
