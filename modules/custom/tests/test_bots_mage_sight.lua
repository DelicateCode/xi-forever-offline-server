-- (2026-12-29) a mage at the back that cannot see the party's monster through a wall walks to where it sees it
-- (H.toSight), in the zones where the server refuses such a spell only. The real bots_hunt.lua on stand-ins.
--   luajit test_bots_mage_sight.lua <server root>
local root = assert(arg[1], 'usage: test_bots_mage_sight.lua <server root>')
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

xi = { job = { WHM = 3 }, objType = { PC = 1, MOB = 16 }, effect = { POISON = 3 }, slot = {}, item = {}, jobAbility = {}, magic = { spell = {} }, bots = {}, settings = { main = {}, map = {} } }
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

xi.zoneMisc = { LOS_PLAYER_BLOCK = 0x1000 }
local wallZone, wall, askedOpen = true, true, 0
function E:canUseMisc(m) return m == 0x1000 and wallZone end
local seesTank = false
function E:canSee(who, flag) assert(flag == nil or flag == true, 'invisible walls do not count, as for the server'); if seesTank and who.kind ~= 16 then return true end return not wall end
local moving, moves, stops, noWay = false, 0, 0, false
BotIsMoving = function() return moving end
BotStop = function() moving = false; stops = stops + 1 end
BotMoveTo = function(id, x, _, z) if noWay then return false end moves = moves + 1; moving = true; ents[id].goal = { x = x, z = z } return true end
BotFollow = function() moving = true; return true end

local H = dofile(root .. '/modules/custom/lua/bots_hunt.lua')
local state = {}
H.setup(state)
H.warmingUp = function() return false end

local leader, mage = bot('Lead', 'WAR', 20), bot('Mage', 'BLM', 20)
local party = { leader, mage }
leader.party, mage.party = party, party
local mob = bot('Rock', 'WAR', 20, { kind = 16 })
local h
local function begin(d)
    wallZone, wall, noWay, moving, moves, stops, H.SIGHT_STEP = true, true, false, false, 0, 0, true
    leader.pos, mage.pos, mob.pos = { x = 14, y = 0, z = 0 }, { x = 0, y = 0, z = 0 }, { x = d or 15, y = 0, z = 0 }
    mob.foe, mage.goal, mage.casting, foes[mage.id] = leader, nil, false, 0
    h = { camp = { x = 0, y = 0, z = 0 } }
    state[mage.id] = { hunt = h }
    state[leader.id] = { hunt = { camp = h.camp } }
end
local function run(n) for _ = 1, n do clock = clock + 1; H.backLineTurn(mage, h, mob) end end

begin(); run(1)
check(moves == 0, 'just out of sight: it waits a moment first')
run(3)
check(moves == 1 and mage.goal.x == 15, 'still behind the wall: it walks toward the monster', moves)
wall = false; run(1)
check(stops == 1 and not moving, 'it sees it: it stops there')
run(20)
check(moves == 1, '... and stays')

begin(); wall = false; run(30)
check(moves == 0, 'in sight: it stands and casts, as before')

begin(); wallZone = false; run(30)
check(moves == 0, 'a zone whose walls do not stop spells: as before')

begin(); H.SIGHT_STEP = false; run(30)
check(moves == 0, 'switched off: as before')

begin(); mob.foe, foes[mage.id] = mage, 1; run(30)
check(moves == 0, 'the monster is on it: it stands')

begin(); mage.casting = true; run(10)
check(moves == 0, 'casting (a cure): not cut short')
mage.casting = false; run(1)
check(moves == 1, '... then it goes')

begin(); noWay = true; run(6); noWay = false; run(10)
check(moves == 0, 'no way there: it does not ask again at once')
run(5)
check(moves == 1, '... but later')

begin(); run(5); mage.pos = { x = 2, y = 0, z = 3 }; run(7)
check(moves == 2 and mage.goal.x == 0 and mage.goal.z == 0, 'never in sight: after SIGHT_WALK s it goes back to where it stood', mage.goal.x)
mage.pos = { x = 0, y = 0, z = 0 }; run(1)
check(not moving, '... and stands there')
run(10)
check(moves == 2, '... for a while')
run(6)
check(moves == 3, '... then looks once more', moves)
mage.pos = { x = 2, y = 0, z = 3 }; run(9); mage.pos = { x = 0, y = 0, z = 0 }; moving = false; run(40)
check(moves == 4, '... in vain twice: not again for a minute', moves)

begin(); run(5); mage.pos = { x = -7, y = 0, z = 0 }; wall = false; run(1)
check(moving and stops == 0, 'on its way round, seen from too far: it goes on')
mage.pos = { x = 0, y = 0, z = 0 }; run(1)
check(not moving, '... and stops within reach')

begin(); mob.pos, mage.pos = { x = 40, y = 0, z = 0 }, { x = 22, y = 0, z = 0 }; leader.pos = { x = 2, y = 0, z = 0 }; run(12)
check(moves == 0, 'the monster past the leash, on someone at the camp: it holds the camp')

begin(2); run(12)
check(moves == 0, 'right beside it: nowhere nearer to go')

begin(); run(4)
local other = bot('Bat', 'WAR', 20, { kind = 16, pos = { x = -10, y = 0, z = 0 }, foe = leader })
clock = clock + 1; H.backLineTurn(mage, h, other)
check(not moving, 'another monster now: the old walk ends')

begin(); run(4); mage.pos = { x = -12, y = 0, z = 0 }; run(1)
check(mage.goal.x == 0 and moves == 2, 'the way round leads away from it: back to where it stood')
mage.pos = { x = -7, y = 0, z = 0 }; run(1)
check(moving and moves == 2, '... all the way, no walk-in between')

begin(); mob.pos = { x = 24, y = 0, z = 0 }; mage.pos = { x = 10, y = 0, z = 0 }; run(4); mage.pos = { x = 10, y = 0, z = 26 }
mob.pos = { x = 10, y = 0, z = 20 }; run(1)
check(mage.goal.x == 10 and mage.goal.z == 0, 'too far from its camp: back')

begin(); noWay = true; run(4); noWay = false; wall = false; mage.pos = { x = -7, y = 0, z = 0 }; run(1)
check(moves == 1, 'no way, then the monster moves off in plain view: it walks in at once, as before')

begin(); run(4); moving = false; clock = clock + 300; mage.pos = { x = -3, y = 0, z = 100 }; mob.pos = { x = 10, y = 0, z = 100 }; h.camp = nil; run(1)
check(moves == 1 and not moving, 'the same monster 5 minutes later: the old walk is forgotten')
run(3)
check(moves == 2 and mage.goal.x == 10, '... a new look', mage.goal.x)

begin(); run(4); noWay = true; mage.pos = { x = -12, y = 0, z = 0 }; run(3); noWay = false; run(8)
check(moves == 1 and not moving, 'no way back: it stands, no long walk', moves)
wall = false; run(1)
check(moves == 2, '... until it sees the monster: it walks in')

begin(); run(4); mage.pos = { x = -12, y = 0, z = 0 }; run(1); mage.casting = true; run(20); mage.casting = false; run(1)
check(moving and moves == 2 and mage.goal.x == 0, 'casting on the way back: it still goes back')

begin(); mage.job, seesTank = JOB.WHM, true; run(20)
check(moves == 0, 'a White Mage that sees the tank: it stays and cures')
seesTank = false; run(5)
check(moves == 1, '... that does not: it goes')
mage.job = JOB.BLM

begin(); run(4); H.mageRestTurn(mage, h)
check(h.sight == nil and not moving, 'it sits down for MP: the look is forgotten')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
