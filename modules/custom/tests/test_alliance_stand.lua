-----------------------------------
-- (2026-12-17, the owner) Where they stand in a fight, for a player with plans: Tank, Melee and Ranged position, Ranged spacing
-- (alliance_stand.lua), played second by second in a small model of the game: members and the monster walk 5 yalms a second, the
-- monster looks at the one it attacks and goes to it. The ways of bots.lua around it (the order of a fighting turn, casterTurn, the
-- Thief's and the camp tank's) are cut out of the file; alliance.lua and alliance_marks.lua are the real ones.
-- First the fight of the owner's page: Fafnir, a cone in front and a tail behind, a tank swap. Each check is a player's sentence.
--   luajit test_alliance_stand.lua <server root>
-----------------------------------
local root = assert(arg[1], 'usage: test_alliance_stand.lua <server root>')
local F = dofile(root .. '/modules/custom/tests/alliance_marks_fixture.lua')(root)
local check, A, M = F.check, F.A, F.M

local function readAll(path)
    local f = assert(io.open(path, 'rb'))
    local text = f:read('*a')
    f:close()
    return (text:gsub('\r\n', '\n'))
end

local src = readAll(root .. '/modules/custom/lua/bots.lua')
local function part(from, to)
    local a = assert(src:find(from, 1, true), 'not found: ' .. from)
    local b = assert(src:find(to, a + 1, true), 'not found: ' .. to)
    return src:sub(a, b - 1)
end

-----------------------------------
-- the pieces
-----------------------------------
local states, camp, plans = {}, nil, true
xi.v2 = { party = { alliancesOn = function() return true end, campInfo = function() return camp end }, member = { cardOf = function() return nil end } }
xi.bots.state = function(id) return states[id] end
xi.bots.planned = function() return plans end
xi.bots.steppingIn = function() return false end
xi.alliance.calls =
{
    plansFor = function() return plans end,
    planValue = function(bot, _, key) return plans and A.call(bot, key) or nil end,
}
xi.job.THF, xi.effect.SNEAK_ATTACK, xi.effect.TRICK_ATTACK, xi.settings = 6, 65, 87, { main = {} }
BotAbility = function() end
BotFoesOn = function() return 0 end
GetAbility = function(id) return { getRecastID = function() return id end } end

local stand = assert(loadfile(root .. '/modules/custom/lua/alliance_stand.lua'))()
check(A.stand == stand, 'alliance_stand.lua is there')
local partyPlay = package.loaded['modules/custom/lua/bots_party']

local turnOf = assert((loadstring or load)(table.concat({
    'local partyPlay, MELEE_STOP = ...\n',
    part('local thiefSpots = {}', '-- (2026-11-30, Discord SprinklesAK "Caster bots stand too far away"'),
    part('xi.bots.CASTER = {', '-- (unified gambits, 2026-12-05) a squad mate\'s engage delay'),
    part('-- stands: (2026-12-17, plans) the player chose this distance', '-- (2026-11-30, Discord SprinklesAK) a bot that died with you'),
    part('xi.bots.CAMP_TANK = {', '-- (2026-12-12) tell the camp that a pull is over'),
    'return function(bot, st, leader, target, camp, id)\n',
    part('                local stand = xi.bots.standBy(bot, leader)', '                -- the server only lets a character swing at'),
    '\nend',
}), '=bots.lua (a fighting turn)'))(partyPlay, 1.6)

-----------------------------------
-- the model
-----------------------------------
local SPEED = 5
local me = F.character(1, 'Player', 1, false)
local names, all = {}, {}
local nextId = 21000001
local function member(name, job, back, range)
    local e = F.character(nextId, name, job, true)
    nextId = nextId + 1
    e.back, e.standOff, e.engaged = back, range, true
    e.getGambitsEnabled = function() return true end
    e.playsBySquadRules = function() return true end
    e.isBehind = function() return false end
    states[e.id] = { mode = 'follow' }
    names[name], all[#all + 1] = e, e
    return e
end

local koten, oriel = member('Koten', 7, false), member('Oriel', 7, false)
local sten, wabu = member('Sten', 1, false), member('Wabu', 1, false)
local mira, paku = member('Mira', 3, true, 15), member('Paku', 4, true, 15)
F.party(me, koten, oriel, sten, wabu, mira, paku)
for _, e in ipairs(all) do
    A.register(me, e, 1)
end

A.ensure(me)
A.setRole(me, 'tanks', { 'Koten', 'Oriel' })

local dragon = F.monster(0x1000000 + 100 * 4096 + 1, 'Fafnir')
dragon.hitbox = 6
local orders, jumps = {}, {}
local moveTo, follow = BotMoveTo, BotFollow
BotMoveTo = function(id, x, y, z)
    orders[id] = (orders[id] or 0) + 1
    return moveTo(id, x, y, z)
end
BotCombatMoveTo = BotMoveTo
BotFollow = function(id, target, dist)
    F.follows[id], F.moves[id], F.moving[id] = { target = target, dist = dist }, nil, true
    return true
end
for _, e in ipairs(all) do
    e.getMeleeRange = function(_, target) return (target and target:getHitboxSize() or 1) + 3 end
end

local function front()
    local t = dragon.target
    return math.atan2(t.z - dragon.z, t.x - dragon.x)
end

local function turned(a, b)
    return math.abs((a - b + math.pi) % (2 * math.pi) - math.pi)
end

-- degrees from where the monster looks
local function off(e)
    return math.deg(turned(math.atan2(e.z - dragon.z, e.x - dragon.x), front()))
end

local function far(a, b)
    return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

local function step(e, to, stop, speed)
    local d = far(e, to)
    local go = math.min(speed, math.max(0, d - stop))
    if go > 0 then
        e.x, e.z = e.x + (to.x - e.x) * go / d, e.z + (to.z - e.z) * go / d
    end

    return d - go <= stop + 0.01
end

local inCone, most, hate = {}, 0, nil -- seconds in a cone, the most the monster turned in a second
local CONE = 45
local lastFront = nil
local function second()
    F.clock = F.clock + 1
    for _, c in pairs(A.records) do
        A.tickRecord(me, c, F.clock)
    end

    if hate ~= nil then
        hate()
    end

    for _, e in ipairs(all) do
        if e.alive then
            local st = states[e.id]
            e.target = dragon
            M.begin(e, st, me)
            if st.markRun then
                M.run(e, st, me)
            elseif e.back then
                xi.bots.backTurn(e, st, me, dragon, camp, partyPlay)
            else
                turnOf(e, st, me, dragon, st.markCamp or camp, e.id)
            end
        end
    end

    for _ = 1, 4 do
        for _, e in ipairs(all) do
            local goal, f = F.moves[e.id], F.follows[e.id]
            if goal ~= nil and F.moving[e.id] and not F.casting[e.id] then
                if step(e, goal, 0, SPEED / 4) then
                    F.moving[e.id] = false
                end
            elseif f ~= nil and not F.casting[e.id] then
                F.moving[e.id] = not step(e, f.target, f.dist + (f.target == dragon and dragon.hitbox or 0), SPEED / 4)
            end
        end

        if dragon.target ~= nil and not dragon.still then
            step(dragon, dragon.target, dragon.hitbox + 2, SPEED / 4)
        end
    end

    if dragon.target ~= nil then
        dragon.rot = (-front() / (2 * math.pi) * 256) % 256
        most = math.max(most, lastFront ~= nil and math.deg(turned(front(), lastFront)) or 0)
        lastFront = front()
        for _, e in ipairs(all) do
            local angle = off(e)
            if e.alive and e ~= dragon.target and far(e, dragon) < 30 and (angle < CONE or angle > 180 - CONE) then
                inCone[e.name] = (inCone[e.name] or 0) + 1
            end
        end
    end
end

local function run(n)
    inCone, orders, most = {}, {}, 0
    for _ = 1, n do
        second()
    end
end

local function cones()
    local out = {}
    for name, n in pairs(inCone) do
        out[#out + 1] = string.format('%s %d s', name, n)
    end

    table.sort(out)
    return table.concat(out, ', ')
end

local function moved()
    local n = 0
    for _, k in pairs(orders) do
        n = n + k
    end

    return n
end

local function rows(tankpos, melee, ranged, spacing)
    A.setCall(me, all, 'tankpos', tankpos)
    A.setCall(me, all, 'meleepos', melee)
    A.setCall(me, all, 'rangedpos', ranged)
    A.setCall(me, all, 'spacing', spacing)
end

local function start(tank)
    for _, key in ipairs({ 'to', 'away', 'stack', 'pos' }) do
        A.clearCall(me, all, key)
    end

    for n, e in ipairs(all) do
        e.alive, e.effects = true, {}
        F.put(e, 30 + n * 1.2, -12 - n)
        states[e.id] = { mode = 'follow' }
        F.moves[e.id], F.follows[e.id], F.moving[e.id], F.casting[e.id] = nil, nil, false, nil
    end

    stand.mobs, stand.seconds, stand.swaps, M.cache = {}, {}, {}, {}
    A.setRole(me, 'tanks', { 'Koten', 'Oriel' })
    camp, F.said, lastFront = nil, {}, nil
    F.blocked, F.walkable = function() return false end, function() return true end
    F.put(me, 30, -20)
    F.put(dragon, 22, 0)
    dragon.alive, dragon.target, dragon.still, hate = true, tank, nil, nil
end

-- the new main tank takes the hate two seconds after it is the main tank (its Provoke)
local function provoke()
    local since = nil
    return function()
        local tank = A.mainTank(me)
        if tank ~= nil and tank ~= dragon.target then
            since = since or F.clock
            if F.clock - since >= 2 and far(tank, dragon) <= 20 then
                dragon.target, since = tank, nil
            end
        else
            since = nil
        end
    end
end

local store = A.plan(me)
store.zones = { [100] = { marks = { tank = { x = 0, y = 0, z = 0 }, back = { x = 4, y = 0, z = 15 } }, routes = {}, layouts = {} } }

-----------------------------------
-- Fafnir, as the page says: the tank on mark A, melee at the side, the others on mark B
-----------------------------------
start(koten)
rows('tank', 'side', 'any', 4)
A.setCall(me, { mira, paku }, 'to', 'back')
hate = provoke()
run(40)
check(far(koten, { x = 0, z = 0 }) <= 1.6, 'Koten took the dragon to mark A and stands there')
check(far(dragon, koten) <= dragon.hitbox + 2.1, 'the dragon came along')
for _, e in ipairs({ oriel, sten, wabu }) do
    check(off(e) > CONE and off(e) < 180 - CONE and far(e, dragon) <= dragon.hitbox + 3, string.format('%s stands at its side, in reach (%d degrees, %.1f yalms)', e.name, off(e), far(e, dragon)))
end

check(math.abs(far(mira, paku) - 4) <= 1.6 and far(mira, { x = 4, z = 15 }) <= 5, string.format('Mira and Paku stand around mark B, 4 yalms apart (%.1f)', far(mira, paku)))
run(60)
check(cones() == '', 'for a minute nobody but Koten is in front of it or behind it: ' .. cones())
check(moved() == 0, 'and nobody walks about: ' .. moved() .. ' walks')

local facing = front()
check(select(2, A.swap(me)) == 'coming' and A.mainTank(me) == koten, 'tank swap: Oriel is on the way, Koten still tanks')
run(1)
local there = nil
for n = 1, 14 do
    local before = A.mainTank(me)
    second()
    if before == koten and A.mainTank(me) == oriel then
        there = { n = n, d = far(oriel, koten) }
    end
end

check(there ~= nil and there.d <= 3.5, string.format('Oriel takes over only when it stands beside Koten (after %s s, %.1f yalms)', there and there.n or 'no', there and there.d or 99))
check(dragon.target == oriel, 'the dragon is on Oriel')
run(15)
local swapTurn = math.deg(turned(front(), facing))
check(math.deg(turned(front(), facing)) <= 25, string.format('the dragon looks the same way as before (%d degrees)', math.deg(turned(front(), facing))))
check(most <= 25, string.format('and hardly turned meanwhile (%d degrees in a second at most)', most))
check(far(oriel, { x = 0, z = 0 }) <= 3.2, 'Oriel stands on mark A')
run(40)
check(off(koten) > CONE and off(koten) < 180 - CONE, string.format('Koten went to its side (%d degrees)', off(koten)))
check(cones() == '', 'and nobody else is in a cone: ' .. cones())
check(moved() == 0, 'nobody walks about: ' .. moved())

-----------------------------------
-- the same without mark B: Ranged position Side, at 15 yalms
-----------------------------------
start(koten)
rows('tank', 'side', 'side', 4)
hate = provoke()
run(45)
local function ranged(text)
    for _, e in ipairs({ mira, paku }) do
        check(off(e) > CONE and off(e) < 180 - CONE and math.abs(far(e, dragon) - 20) <= 4, string.format('%s: %s at its side, 15 yalms from its edge (%d degrees, %.1f)', text, e.name, off(e), far(e, dragon)))
    end

    check(far(mira, paku) >= 3, string.format('%s: they keep their room (%.1f)', text, far(mira, paku)))
end

ranged('before the swap')
run(30)
check(cones() == '' and moved() == 0, 'nobody in a cone, nobody walks: ' .. cones() .. ' ' .. moved())
A.swap(me)
run(40)
check(A.mainTank(me) == oriel and dragon.target == oriel, '(the swap is done)')
ranged('after the swap')
run(30)
check(cones() == '' and moved() == 0, 'after the swap nobody in a cone: ' .. cones() .. ' ' .. moved())

-----------------------------------
-- a swap never hangs
-----------------------------------
start(koten)
rows('front', 'side', 'any', 3)
run(20)
F.noWay[oriel.id] = true
A.swap(me)
run(stand.SWAP.most + 1)
check(A.mainTank(me) == oriel, 'no way to the old tank: after 12 seconds Oriel takes over all the same')
F.noWay[oriel.id] = nil
start(koten)
rows('front', 'side', 'any', 3)
run(20)
A.swap(me)
run(1)
koten.alive = false
run(1)
check(A.mainTank(me) == oriel and stand.swaps[me.id] == nil, 'the old tank falls meanwhile: Oriel takes over at once')
start(koten)
rows('front', 'side', 'any', 3)
run(10)
dragon.target = paku
check(select(2, A.swap(me)) == nil and A.mainTank(me) == oriel, 'the dragon runs loose already: the swap is at once')
start(koten)
rows('front', 'side', 'any', 3)
run(20)
A.swap(me)
oriel.effects[xi.effect.WEAKNESS] = true
run(2)
check(A.mainTank(me) == koten and stand.swaps[me.id] == nil and F.heard('cannot take over now'), 'Oriel cannot take it any more: Koten keeps it, and it is said')

-----------------------------------
-- Behind, and the way there: never through its front
-----------------------------------
start(koten)
rows('front', 'behind', 'any', 3)
run(25)
for _, e in ipairs({ sten, wabu, oriel }) do
    check(off(e) >= 180 - 60, string.format('Melee position Behind: %s (%d degrees)', e.name, off(e)))
end

check(far(sten, wabu) >= 1.4 and far(sten, oriel) >= 1.4, 'side by side, not on one spot')
-- it turns for a moment (an add, a spell) and back
run(5)
local keep = dragon.target
dragon.still, dragon.target = true, mira
run(1)
dragon.target = keep
run(6)
check(moved() == 0, 'it looks at Mira for a second: nobody walks (' .. moved() .. ')')
-- it turns for good: the tank runs round it
dragon.still = true
local at = { x = dragon.x - (koten.x - dragon.x), z = dragon.z - (koten.z - dragon.z) }
F.put(koten, at.x, at.z)
run(30)

for _, e in ipairs({ sten, wabu, oriel }) do
    check(off(e) >= 180 - 60, string.format('it turned round for good: %s walks behind it again (%d degrees)', e.name, off(e)))
end

local S = stand
local walk = {}
for _, place in ipairs(S.places('behind', math.rad(20), 8, 1.6, 'melee')) do
    walk[#walk + 1] = place.a
end

check(walk[1] > math.rad(90) and walk[1] < math.rad(180), 'one that stands 20 degrees left of its front goes round on the left')
walk = S.places('behind', math.rad(340), 8, 1.6, 'melee')
check(walk[1].a > math.rad(180) and walk[1].a < math.rad(270), 'one on the right goes round on the right')
dragon.still = nil

-----------------------------------
-- who is what: by what it does, not by its job
-----------------------------------
start(koten)
rows('front', 'side', 'behind', 3)
mira.back, mira.standOff = false, nil
run(30)
check(off(mira) > CONE and off(mira) < 180 - CONE and far(mira, dragon) <= 9, 'a White Mage with Range Melee stands close, at the Melee position, whether it hits or not')
check(off(paku) >= 180 - 60 and math.abs(far(paku, dragon) - 20) <= 4, 'a Black Mage with Range 15: at the Ranged position, Behind')
mira.back, mira.standOff = true, 15
run(30)
check(off(mira) >= 180 - 60 and far(mira, dragon) >= 16, 'her Range set to 15: she walks to the others by herself')
check(koten == dragon.target and off(koten) < 1, '(the active tank goes by its own row)')
A.setCall(me, { sten }, 'meleepos', 'behind')
run(20)
check(off(sten) >= 180 - 60 and off(wabu) < 180 - CONE, 'a row for one person: Sten behind, Wabu at the side')
A.setCall(me, { sten, paku }, 'pos', 6)
run(30)
check(off(sten) < 180 - CONE and off(paku) < 180 - CONE, '"position side" of a tactic counts at any Range')
A.clearCall(me, { sten, paku }, 'pos')

-----------------------------------
-- Any, and Ranged spacing
-----------------------------------
start(koten)
rows('front', 'any', 'any', 5)
run(15)
F.put(mira, dragon.x + 20, dragon.z + 2)
F.put(paku, dragon.x + 20, dragon.z + 3)
run(1)
local mx, mz = mira.x, mira.z
run(12)
check(far(mira, paku) >= 4.5 and far(mira, { x = mx, z = mz }) < 0.1, string.format('Any: Mira stays, Paku steps aside to 5 yalms (%.1f)', far(mira, paku)))
run(20)
check(moved() == 0, 'and they stay so: ' .. moved())
A.setCall(me, all, 'spacing', 0)
run(20)
check(far(mira, paku) <= 3.5, string.format('spacing 0: close together (%.1f)', far(mira, paku)))
-- not while it casts
F.put(paku, mira.x, mira.z)
A.setCall(me, all, 'spacing', 5)
F.casting[paku.id] = true
run(8)
check(moved() == 0, 'one that casts does not move')
F.casting[paku.id] = nil
run(10)
check(far(mira, paku) >= 4.5, 'after the spell it does')

-----------------------------------
-- no room, a mark, a camp
-----------------------------------
start(koten)
rows('front', 'any', 'side', 3)
F.walkable = function(pos) return pos.z - dragon.z < 6 end -- (a wall on one side)
run(40)
check(off(mira) > CONE and off(mira) < 180 - CONE and off(paku) > CONE and off(paku) < 180 - CONE and mira.z - dragon.z < 6 and paku.z - dragon.z < 6,
    string.format('a wall on one side: both stand on the other (%d, %d degrees)', off(mira), off(paku)))
start(koten)
rows('front', 'any', 'side', 3)
F.walkable = function(pos) return math.abs(pos.z - dragon.z) < 4 end -- (a narrow way)
run(40)
check(far(mira, dragon) > 12 and far(mira, dragon) < 25, string.format('no room at the sides at all: as with Any, at their distance (%.1f)', far(mira, dragon)))
F.walkable = function() return true end
start(koten)
rows('front', 'any', 'side', 3)
camp = { x = dragon.x, z = dragon.z, y = 0, zone = 100, fight = 20 }
F.put(mira, dragon.x - 20, dragon.z + 1)
local before = off(mira)
run(10)
check(states[mira.id].stand == nil, 'at a camp the direction of those who stand back does not count')
camp = nil

-----------------------------------
-- the tank's mark: elsewhere, out of reach, a monster that does not come
-----------------------------------
start(koten)
rows('nowhere', 'side', 'any', 3)
run(20)
check(F.moving[koten.id] ~= true and far(koten, dragon) <= dragon.hitbox + 3, 'a mark this area does not have: the tank holds it where the fight is')
start(koten)
rows('tank', 'side', 'any', 3)
dragon.still = true
run(20)
check(far(koten, dragon) <= dragon.hitbox + 12, 'a monster that does not come: the tank does not run off alone')
start(koten)
rows('tank', 'side', 'any', 3)
F.noWay[koten.id] = true
run(10)
check(F.heard('no way to') and far(koten, dragon) <= dragon.hitbox + 12, 'no way to the mark: said, and it is held where the fight is')
F.noWay[koten.id] = nil

-----------------------------------
-- two monsters; a small one; stand back
-----------------------------------
start(koten)
rows('front', 'side', 'any', 3)
dragon.hitbox = 1
run(30)
check(off(sten) > CONE and off(sten) < 180 - CONE and far(sten, dragon) <= 4, string.format('a small monster: at its side, next to it (%.1f)', far(sten, dragon)))
dragon.hitbox = 6
A.setCall(me, { wabu }, 'away', '20')
run(20)
check(far(wabu, dragon) >= 24, string.format('"stand back 20" for Wabu: %.1f yalms', far(wabu, dragon)))
A.clearCall(me, { wabu }, 'away')
run(25)
check(far(wabu, dragon) <= 9, 'it ends: back to its place')
oriel.target = dragon
dragon.target = oriel
run(5)
check(moved() <= 20 and F.moving[oriel.id] ~= true, 'an off tank the monster is on stands where it is')

-----------------------------------
-- without plans the release's ways
-----------------------------------
plans = false
check(xi.bots.standBy(sten, me) == nil and S.startSwap(me, koten, oriel) == false, 'no plans: none of it, a swap is at once')
plans = true

-----------------------------------
-- what it costs: eighteen members for five minutes
-----------------------------------
for n = 1, 11 do
    local e = member(string.format('M%s', string.char(96 + n)), n % 2 == 0 and 4 or 1, n % 2 == 0, n % 2 == 0 and 15 or nil)
    e.getMeleeRange = koten.getMeleeRange
    table.insert(me.party.members, e)
    e.party = me.party
    A.register(me, e, 2)
end

start(koten)
rows('tank', 'side', 'side', 2)
local clock = os.clock
local t0 = clock()
run(300)
local cost = (clock() - t0) / 300 * 1000
check(cost < 25, string.format('17 members: %.2f ms a second for all, the model included', cost))
run(60)
check(moved() <= 4, 'and they stand still: ' .. moved())

io.write(string.format('(17 members: %.2f ms a second, the model included; the swap turned the dragon %.0f degrees)\n', cost, swapTurn))
F.finish('test_alliance_stand')
