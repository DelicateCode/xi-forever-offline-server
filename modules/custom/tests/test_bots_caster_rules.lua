-- (2026-11-30, Discord SprinklesAK "Caster bots stand too far away") the squad mates' placing rules for bots that stay back:
-- xi.bots.casterTurn, run from bots.lua itself with stand-ins for the bot functions.
--   luajit test_bots_caster_rules.lua <server root>
local ROOT = assert(arg[1], 'usage: test_bots_caster_rules.lua <server root>')
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end
local function readAll(p) local f = assert(io.open(p, 'rb')); local s = f:read('*a'); f:close(); return s end

local src = readAll(ROOT .. '/modules/custom/lua/bots.lua')
local a = assert(src:find('xi%.bots%.CASTER = {'))
local b = assert(src:find('\n%-%- %(bots%.cpp registers BotList', a))
xi = { bots = { planned = function() return false end } } -- (plans: test_bots_plain_places.lua)
local clock = 1000
os.time = function() return clock end
local foes, moving, casting = 0, false, false
local moves, stops = {}, 0
BotFoesOn = function() return foes end
BotIsMoving = function() return moving end
BotStop = function() stops = stops + 1; moving = false end
BotCombatMoveTo = function(id, x, y, z) moves[#moves + 1] = { x = x, z = z }; moving = true end
xi.bots.isCasting = function() return casting end
assert((loadstring or load)(src:sub(a, b), '=bots.lua casterTurn'))()

local function entity(id, x, z, job)
    local e = { id = id, p = { x = x, y = 0, z = z }, job = job, alive = true }
    function e:getID() return self.id end
    function e:getPos() return { x = self.p.x, y = self.p.y, z = self.p.z, rot = 0 } end
    function e:isAlive() return self.alive end
    function e:getMainJob() return self.job end
    function e:lookAt() end
    function e:getTarget() return self.tgt end
    return e
end

local function reset() moves, stops, moving, casting, foes = {}, 0, false, false, 0; clock = clock + 100 end
local function dist(m, p) return math.sqrt((m.x - p.x) ^ 2 + (m.z - p.z) ^ 2) end

-- 1. a BLM 3 yalms from the monster goes out to 15, on its own line (it keeps its side)
reset()
local mob = entity(1, 0, 0)
local blm = entity(2, 3, 0, 4)
local st = {}
xi.bots.casterTurn(blm, st, mob, nil)
check(#moves == 1 and math.abs(dist(moves[1], mob.p) - 15) < 0.01 and moves[1].x > 0 and math.abs(moves[1].z) < 0.01,
    'BLM: walks out to 15 yalms on its own line to the monster')

-- 2. within the tolerance (4 yalms) it stays
reset()
blm.p = { x = 12, y = 0, z = 0 }
xi.bots.casterTurn(blm, st, mob, nil)
check(#moves == 0, 'BLM at 12 (15 - 3): stays (moves only beyond 4 yalms)')

-- 3. a monster on it: it stands still (stops a walk) and does not move
reset()
moving, foes = true, 1
blm.p = { x = 3, y = 0, z = 0 }
xi.bots.casterTurn(blm, st, mob, nil)
check(stops == 1 and #moves == 0, 'a monster attacking it: it stops and does not walk off')

-- 4. at most every 3 s
reset()
blm.p = { x = 2, y = 0, z = 0 }
local st2 = {}
xi.bots.casterTurn(blm, st2, mob, nil)
xi.bots.casterTurn(blm, st2, mob, nil)
check(#moves == 1, 'a second move in the same second waits (every 3 s)')
clock = clock + 3
xi.bots.casterTurn(blm, st2, mob, nil)
check(#moves == 2, '... and comes 3 s later')

-- 5. mid / far: the Bots tab distance
reset()
local st3 = {}
blm.p = { x = 3, y = 0, z = 0 }
xi.bots.casterTurn(blm, st3, mob, 20)
check(#moves == 1 and math.abs(dist(moves[1], mob.p) - 20) < 0.01, 'far (20): walks out to 20 yalms')

-- 6. RDM: its own squad range (9)
reset()
local rdm = entity(3, 2, 0, 5)
xi.bots.casterTurn(rdm, {}, mob, nil)
check(#moves == 1 and math.abs(dist(moves[1], mob.p) - 9) < 0.01, 'RDM: 9 yalms, the squad range')

-- 7. (2026-12-18, Discord Tetsu) the free spot nearest to its distance: the server refuses spots (a wall, off the ground)
local function refusing(free)
    BotCombatMoveTo = function(id, x, y, z)
        if not free(x, z) then
            return false
        end

        moves[#moves + 1] = { x = x, z = z }
        moving = true
        return true
    end
end

local nearer = 0
local goNearerBefore = xi.bots.goNearer
xi.bots.goNearer = function(_, _, _, _, refused)
    nearer = nearer + (refused and 1 or 0)
    return false
end

-- 7a. a wall on its own line (nothing beyond x = 1): another angle, still at 15
reset()
refusing(function(x) return x <= 1 end)
blm.p = { x = 3, y = 0, z = 0 }
local st4 = {}
xi.bots.casterTurn(blm, st4, mob, nil)
check(#moves == 1 and math.abs(dist(moves[1], mob.p) - 15) < 0.01 and moves[1].x <= 1,
    'a wall on its own line: another angle around the monster, at the full 15 yalms')

-- 7b. a corridor along x (walls beyond 2 yalms each side): down the corridor at 15, not in melee
reset()
refusing(function(_, z) return math.abs(z) <= 2 end)
blm.p = { x = 0, y = 0, z = 1.5 }
local st6 = {}
xi.bots.casterTurn(blm, st6, mob, nil)
check(#moves == 1 and math.abs(dist(moves[1], mob.p) - 15) < 0.01 and math.abs(moves[1].z) <= 2,
    'a corridor: it goes 15 yalms down the corridor (' .. (moves[1] and string.format('%.1f, %.1f', moves[1].x, moves[1].z) or 'no move') .. ')')

-- 7c. a small room (nothing beyond 7 yalms of the monster): the nearest distance that fits, below its job's 8
reset()
refusing(function(x, z) return math.sqrt(x * x + z * z) <= 7 end)
blm.p = { x = 2, y = 0, z = 0 }
local st7 = {}
xi.bots.casterTurn(blm, st7, mob, nil)
check(#moves == 1 and math.abs(dist(moves[1], mob.p) - 5) < 0.01, 'a small room: 5 yalms, the farthest that fits')

-- 7d. nowhere at all: it goes nearer, as before
reset()
nearer = 0
refusing(function() return false end)
xi.bots.casterTurn(blm, {}, mob, nil)
check(#moves == 0 and nearer == 1, 'no spot at all: it goes nearer (xi.bots.goNearer)')

-- 7e. a spot the server took but it got nowhere (a door, a ledge): skipped next time, another one at 15
reset()
BotCombatMoveTo = function(id, x, y, z) moves[#moves + 1] = { x = x, z = z } end -- (taken, it never moves)
blm.p = { x = 3, y = 0, z = 0 }
local st8 = {}
xi.bots.casterTurn(blm, st8, mob, nil)
clock = clock + 3
xi.bots.casterTurn(blm, st8, mob, nil)
check(#moves == 2 and dist(moves[1], moves[2]) > 1 and math.abs(dist(moves[2], mob.p) - 15) < 0.01,
    'got nowhere: the next try is another spot at 15')
for _ = 1, 11 do
    clock = clock + 3
    xi.bots.casterTurn(blm, st8, mob, nil)
end
check(math.abs(dist(moves[#moves], mob.p) - 12) < 0.01, 'every spot at 15 got nowhere: 12 yalms (' .. string.format('%.1f', dist(moves[#moves], mob.p)) .. ')')
clock = clock + 41
xi.bots.casterTurn(blm, st8, mob, nil)
check(math.abs(dist(moves[#moves], mob.p) - 15) < 0.01, 'after 40 s the skipped spots are tried again: 15')

-- 7f. it keeps the direction that worked: the next walk goes the same way, not further round
reset()
refusing(function(x) return x <= 1 end)
local st9 = {}
blm.p = { x = 3, y = 0, z = 0 }
xi.bots.casterTurn(blm, st9, mob, nil)
local first = moves[1]
blm.p = { x = first.x * 0.5, y = 0, z = first.z * 0.5 } -- (halfway, then the monster's turn pushed it)
clock = clock + 3
xi.bots.casterTurn(blm, st9, mob, nil)
check(#moves == 2 and dist(moves[2], first) < 0.01, 'the same spot again on the next walk')
BotCombatMoveTo = function(id, x, y, z) moves[#moves + 1] = { x = x, z = z }; moving = true end
xi.bots.goNearer = goNearerBefore

-- 8. a White Mage in cure reach (17) of the one the monster is on
reset()
local whm = entity(4, 15, 0, 3)
local tank = entity(5, -5, 0, 1)
mob.tgt = tank
local st5 = {}
xi.bots.casterTurn(whm, st5, mob, nil)
check(st5.space.want == 13, 'WHM 20 yalms from the tank: its range comes in 2 (15 -> 13)')
mob.tgt = nil

-- 9. a new monster starts from the full range again
reset()
local mob2 = entity(9, 50, 50)
blm.p = { x = 50, y = 0, z = 53 }
xi.bots.casterTurn(blm, st4, mob2, nil)
check(st4.space.want == 15 and st4.space.foe == 9, 'a new monster: the full range again')

-- 9b. (2026-12-13, Discord tealeah) at a camp: the same distance as anywhere, not its camp spot
reset()
do
    local vars, follows, steps, behind = {}, 0, 0, false
    local whmFar = entity(7, 3, 0, 3)
    function whmFar:getLocalVar(k) return vars[k] or 0 end
    function whmFar:getGambitsEnabled() return true end
    local you = entity(8, 0, 1, 1)
    local far = { standOff = function() return 20 end }
    local camp = { x = 0, y = 0, z = 0, zone = 1 }
    xi.bots.steppingIn = function() return vars.STEP == 1 end
    xi.bots.stepIn = function() steps = steps + 1 end
    xi.bots.behindTankTurn = function(_, _, radius) behind = radius return vars.TANK == 1 end
    BotFollow = function() follows = follows + 1 end
    xi.bots.backTurn(whmFar, {}, you, mob, camp, far)
    check(#moves == 1 and math.abs(dist(moves[1], mob.p) - 20) < 0.01, 'camp, Range far: 20 yalms from the monster')
    reset()
    xi.bots.backTurn(whmFar, {}, you, mob, camp, { standOff = function() return nil end })
    check(#moves == 1 and math.abs(dist(moves[1], mob.p) - 15) < 0.01, 'camp, Range auto: its job\'s 15 yalms')
    reset()
    moving, foes = true, 1
    xi.bots.backTurn(whmFar, {}, you, mob, camp, far)
    check(stops == 1 and #moves == 0, 'camp, a monster on it: it stands still')
    reset()
    vars.STEP = 1
    xi.bots.backTurn(whmFar, {}, you, mob, camp, far)
    check(steps == 0 and #moves == 1, 'camp: it does not walk to you for an area spell')
    xi.bots.backTurn(whmFar, {}, you, mob, nil, far)
    check(steps == 1, 'no camp: it does, as before')
    reset()
    vars.STEP, vars.SQUAD_POSITION = 0, 3
    xi.bots.backTurn(whmFar, {}, you, mob, camp, far)
    check(follows == 1 and #moves == 0, 'camp, position with you: at your side')
    vars.SQUAD_POSITION, vars.TANK = 4, 1
    xi.bots.backTurn(whmFar, {}, you, mob, camp, far)
    check(behind == 20 and #moves == 0, 'camp, position behind the tank: with its own distance')
end

-- 10. a dead bot back from its Home Point waits for the call timer ([Bot]BackAt) before following again
reset()
check(xi.bots.backWaitSec() == 300, 'call timer without squad_config: 5 minutes (' .. tostring(xi.bots.backWaitSec()) .. ')')
local vars = {}
local dead = entity(6, 0, 0, 1)
function dead:getCharVar(k) return vars[k] or 0 end
function dead:setCharVar(k, v) vars[k] = v end
check(xi.bots.backReady(dead), 'never died: follows at once')
vars['[Bot]BackAt'] = clock + 300
check(not xi.bots.backReady(dead), 'just went home: waits')
clock = clock + 299
check(not xi.bots.backReady(dead), '... still waits at 299 s')
clock = clock + 1
check(xi.bots.backReady(dead) and vars['[Bot]BackAt'] == 0, '... follows at 300 s and clears the mark')
vars['[Bot]BackAt'] = clock + 5000
check(xi.bots.backReady(dead), 'a mark too far ahead (clock went back): never stuck')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
