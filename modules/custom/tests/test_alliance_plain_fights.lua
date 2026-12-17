-----------------------------------
-- (2026-12-17, the "plain meaning" audit) What Stop, Join fights, Defend the party, an attack and the camp's Fight radius say is what
-- the members do, for a player who uses plans. Run on the tick's choice, the stop, the end of an attack and the camp's target, cut
-- out of bots.lua, on the real alliance.lua and alliance_marks.lua (alliance_marks_fixture.lua). Each check is a player's sentence.
-- The last part: the same without plans is the release's way.
--   luajit test_alliance_plain_fights.lua <server root>
-----------------------------------
local root = assert(arg[1], 'usage: test_alliance_plain_fights.lua <server root>')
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

local function compile(code, name)
    return assert((loadstring or load)(code, '=' .. name))
end

local states, camp, plans = {}, nil, true
xi.v2 = { party = { alliancesOn = function() return true end, campInfo = function() return camp end }, member = { cardOf = function() return nil end } }
xi.bots.state = function(id) return states[id] end
xi.alliance.calls =
{
    plansFor = function() return plans end,
    planValue = function(bot, _, key) return plans and A.call(bot, key) or nil end,
    value = function() return nil end,
}

local code = table.concat({
    part('local CAMP_FIGHT = 20', '-- what to fight at camp'),
    part('xi.bots.ORDER_LEASH, xi.bots.ORDER_STALE', '-- (2026-12-06, parity audit gap 5) its gambit engine holds'),
    part('local function campTarget(', '-- its own spot around the camp'),
    part('xi.bots.raiseWait = function', '-- a member of the player\'s party (a character or a squad mate) by id'),
    part('xi.bots.stayOrFollow = function', '-- (2026-12-14, the owner: each "pt2 stay"'),
    'return function(bot, leader, camp, st)\n',
    part('        local target = xi.bots.orderedTarget(leader)', '        -- (2026-12-06, parity audit) the squad\'s skillchain wait'),
    '\n        return target\nend',
})
local choose = compile(code, 'bots.lua what it fights')()

-- you; Oriel (PLD), Mira (WHM, stays back)
local me = F.character(1, 'Player', 1, false)
local oriel, mira = F.character(21000001, 'Oriel', 7, true), F.character(21000002, 'Mira', 3, true)
for _, e in ipairs({ oriel, mira }) do
    e.getGambitsEnabled = function() return true end
    states[e:getID()] = { mode = 'follow' }
end

me.getYPos = function() return 0 end
F.party(me, oriel, mira)
A.register(me, oriel, 1)
A.register(me, mira, 1)
A.ensure(me)
local onParty, hate = {}, {}
for _, e in ipairs({ me, oriel, mira }) do
    e.getNotorietyList = function() return hate[e] or {} end
end

SquadPartyFoes = function(_, x, _, z, radius)
    local n, best, bestD = 0, nil, nil
    for _, foe in ipairs(onParty) do
        local d = (foe.x - x) ^ 2 + (foe.z - z) ^ 2
        if foe.alive and d <= radius * radius then
            n = n + 1
            if bestD == nil or d < bestD then
                best, bestD = foe, d
            end
        end
    end

    return n, best ~= nil and best:getName() or '', best ~= nil and best:getTargID() or 0
end

local count = 0
local function monster(name, x)
    count = count + 1
    local mob = F.monster(0x1000000 + 100 * 4096 + count, name)
    local targid = count
    mob.touched = 0
    mob.getTargID = function() return targid end
    mob.getCE = function() return mob.touched end
    mob.getVE = function() return 0 end
    F.put(mob, x, 0)
    return mob
end

local function engage(e, mob)
    e.engaged, e.target = mob ~= nil, mob
end

local function fights(e)
    local st = states[e:getID()]
    local target = choose(e, me, camp, st)
    return target ~= nil and target.alive and xi.bots.fightsNow(st, target) and target or nil
end

local function bothFight(mob)
    return fights(oriel) == mob and fights(mira) == mob
end

-- the party chat words, as bots.lua's partyOrder gives them to each member
local function stop()
    for _, e in ipairs({ oriel, mira }) do
        local st = states[e:getID()]
        st.order = nil
        xi.bots.stopMember(me, e, st)
    end
end

local function attack(mob, who)
    for _, e in ipairs(who or { oriel, mira }) do
        local st = states[e:getID()]
        st.order, st.orderOn, st.stopped, st.backFoe = mob:getID(), xi.bots.orderedWhileOn(me, mob), nil, nil
    end
end

-- !squad attack, as squad.lua writes it and bots.lua's squadOrder gives it to the members
local function squadAttack(mob)
    me.vars.SQUAD_ATTACK_TARGET, me.vars.SQUAD_ATTACK_ZONE, me.vars.SQUAD_ATTACK_SEEN = mob:getTargID(), 100, F.clock
    me.vars.ORDER_WHILE_ON = xi.bots.orderedWhileOn(me, mob)
    xi.bots.newSquadAttack(me)
end

local function fresh()
    engage(me, nil)
    engage(oriel, nil)
    engage(mira, nil)
    me.alive, me.vars, camp, onParty, hate = true, {}, nil, {}, {}
    for _, e in ipairs({ oriel, mira }) do
        states[e:getID()] = { mode = 'follow' }
        F.put(e, 0, 0)
        for _, key in ipairs({ 'engage', 'defend', 'assist', 'to' }) do
            A.clearCall(me, { e }, key)
        end
    end

    A.setCall(me, { oriel, mira }, 'engage', 1)
    A.setCall(me, { oriel, mira }, 'defend', 'on')
end

local crab, orc, bat = monster('Crab', 5), monster('Orc', 8), monster('Bat', 10)

-----------------------------------
-- Stop
-----------------------------------
fresh()
engage(me, crab)
onParty = { crab }
check(bothFight(crab), 'Join "when I engage": I fight, they fight')
stop()
F.clock = F.clock + 5
check(bothFight(nil), 'Stop: they stay out while I fight on (they were back after a second)')
F.clock = F.clock + 600
check(bothFight(nil), 'Stop: ten minutes later too, though Defend the party is on (it held 30 seconds)')
onParty = { crab, orc }
orc.target = mira
check(bothFight(nil), 'Stop: nor do they take one that attacks a member')
attack(orc)
check(bothFight(orc), 'an attack order ends the stop')
fresh()
engage(me, crab)
stop()
check(bothFight(nil), 'Stop again')
engage(me, nil)
check(bothFight(nil), 'I put my weapon away: still stopped')
engage(me, crab)
check(bothFight(crab), 'I engage again: they join, as Join says')
fresh()
stop()
check(bothFight(nil), 'Stop with my weapon away')
engage(me, crab)
check(bothFight(crab), 'and I engage: they join')
fresh()
engage(me, crab)
stop()
fights(oriel)
F.zone.id = 101
for _, e in ipairs({ me, oriel, mira, crab }) do
    e.zone = 101
end

check(fights(oriel) == crab, 'another area: the stop of the last one is over')
F.zone.id = 100
for _, e in ipairs({ me, oriel, mira, crab }) do
    e.zone = 100
end

fresh()
engage(me, crab)
stop()
camp = { x = 0, z = 0, zone = 100, fight = 20 }
onParty = { crab }
check(bothFight(nil), 'Stop at a camp: the camp does not send them back either')
xi.bots.endStop(me)
check(bothFight(crab), 'the camp\'s Start (or a pull I order) ends the stop')

-----------------------------------
-- Join fights: only on my order / after my first hit
-----------------------------------
fresh()
A.setCall(me, { oriel, mira }, 'assist', 'off')
engage(me, crab)
crab.target, crab.touched = me, 500
onParty, hate = { crab }, { [me] = { crab } }
check(bothFight(nil), 'Join "only on my order", Defend on: the monster I fight and hit is mine')
onParty, hate = { crab, orc }, { [me] = { crab }, [mira] = { orc } }
orc.target = mira
check(bothFight(orc), '... but the Orc that attacks Mira is fought, though mine is nearer')
crab.target = mira
onParty, hate = { crab }, { [me] = { crab }, [mira] = { crab } }
for _, e in ipairs({ oriel, mira }) do
    states[e:getID()].backFoe = nil
end

check(bothFight(crab), '... and mine as well once it turns on Mira')
crab.target = me
check(bothFight(crab), '... and they stay on it when I get its attention back (they started and stopped with its hate)')
F.put(crab, 40, 0)
check(bothFight(nil), '... until it is out of reach')
F.put(crab, 5, 0)
check(bothFight(nil), '... then it is mine alone again')
crab.target = mira
check(bothFight(crab), '(it turns on Mira again)')
crab.target = me
xi.bots.stayOrFollow(oriel, states[oriel:getID()], 'follow')
check(fights(oriel) == nil and fights(mira) == crab, 'Follow: Oriel leaves it to me')
engage(me, nil)
crab.target = me
check(bothFight(crab), '... and one that attacks me while I fight nothing')
A.setCall(me, { oriel, mira }, 'defend', 'off')
crab.target = mira
check(bothFight(nil), 'Join "only on my order" and Defend "off": nothing without an order')
attack(crab)
check(bothFight(crab), 'and the order is followed')

fresh()
A.setCall(me, { oriel, mira }, 'engage', 2)
crab.target, crab.touched = nil, 0
engage(me, crab)
check(bothFight(nil), 'Join "after my first hit": I have drawn my weapon only')
camp = { x = 0, z = 0, zone = 100, fight = 20 }
check(bothFight(nil), '... at a camp as well')
local st = states[oriel:getID()]
st.markCamp = { x = 0, z = 0, fight = 8 }
check(choose(oriel, me, st.markCamp, st) == nil, '... and at a mark')
crab.touched = 300
check(bothFight(crab) and choose(oriel, me, st.markCamp, st) == crab, 'my first hit: they join, at the camp and at the mark')
crab.touched = 0
engage(mira, orc)
check(fights(oriel) == orc, 'what another member fights at the camp is joined at once (my hit is about my monster)')

-----------------------------------
-- an attack
-----------------------------------
for _, defend in ipairs({ 'on', 'off' }) do
    local said = string.format('(Defend %s)', defend)
    fresh()
    A.setCall(me, { oriel, mira }, 'defend', defend)
    attack(orc)
    check(bothFight(orc), string.format('Attack: they fight it while I fight nothing %s', said))
    engage(me, orc)
    check(bothFight(orc), string.format('... and while I fight it too %s', said))
    engage(me, crab)
    check(bothFight(crab) and states[oriel:getID()].order == nil, string.format('I engage another monster: the attack is over, they come to mine %s', said))
    attack(orc)
    check(bothFight(orc), string.format('Attack on an add while I fight on: it is not over because of the fight I was in %s', said))
    engage(me, bat)
    check(bothFight(bat), string.format('... but when I turn to a third one %s', said))
    attack(orc)
    orc.alive = false
    check(bothFight(bat), string.format('the monster dies: it is over %s', said))
    orc.alive = true
    attack(orc)
    xi.bots.stayOrFollow(oriel, states[oriel:getID()], 'follow')
    check(fights(oriel) == bat and fights(mira) == orc, string.format('Follow ends it for the one who follows %s', said))
end

-- (review) the thing I was on belongs to each order
fresh()
engage(me, crab)
attack(orc, { mira })
check(fights(mira) == orc and fights(oriel) == crab, 'I fight the boss, "Mira attack" the add: Mira goes for the add')
attack(crab, { oriel })
check(fights(mira) == orc and fights(oriel) == crab, 'then "Oriel attack" the boss: Mira stays on the add')
attack(bat, { oriel })
check(fights(mira) == orc and fights(oriel) == bat, 'and "Oriel attack" a second add: each on its own')
engage(me, orc)
engage(me, crab)
check(fights(oriel) == bat or states[oriel:getID()].order == nil, '(a switch and back within a second)')
engage(me, orc)
check(fights(oriel) == orc and fights(mira) == orc, 'I turn to a third monster: the order on the second add is over')
engage(me, crab)
check(fights(mira) == crab and states[mira:getID()].order == nil, '... and Mira\'s, once I leave the monster it was about')

-- (review) Stop ends !squad attack for whom it reached
fresh()
squadAttack(orc)
check(bothFight(orc), '(!squad attack)')
xi.bots.stopMember(me, oriel, states[oriel:getID()])
check(fights(oriel) == nil and fights(mira) == orc, 'Oriel stop: Mira fights on')
states[oriel:getID()].stopped = nil
check(fights(oriel) == nil, 'the stop taken back (its x in In force): it does not go back to the old target')
squadAttack(orc)
check(bothFight(orc), 'a new !squad attack on the same monster: both')

-- !squad attack (the variables squad.lua writes)
fresh()
me.vars = { SQUAD_ATTACK_TARGET = orc:getTargID(), SQUAD_ATTACK_ZONE = 100, SQUAD_ATTACK_SEEN = F.clock }
check(bothFight(orc), '!squad attack: the same order')
engage(me, crab)
check(bothFight(crab) and me.vars.SQUAD_ATTACK_TARGET == 0, '... with the same end: I engage another monster')

-- beyond the camp
fresh()
camp = { x = 0, z = 0, zone = 100, fight = 10 }
F.put(orc, 45, 0)
attack(orc)
check(bothFight(orc), 'Attack with a camp on (Fight radius 10): they go for it 45 yalms away')
orc.alive = false
check(bothFight(nil), '... it is dead: nothing more to fight, the camp has them again')
orc.alive = true
me.vars = { SQUAD_ATTACK_TARGET = orc:getTargID(), SQUAD_ATTACK_ZONE = 100, SQUAD_ATTACK_SEEN = F.clock, SQUAD_ATTACK_BY_CAMP = 1 }
for _, e in ipairs({ oriel, mira }) do
    states[e:getID()].order = nil
end

check(bothFight(nil), 'the monster the puller brought is no order of mine: not beyond the Fight radius')
F.put(orc, 8, 0)

-----------------------------------
-- Defend the party: off
-----------------------------------
fresh()
orc.target = mira
onParty = { orc }
camp = { x = 0, z = 0, zone = 100, fight = 20 }
check(bothFight(orc), 'Defend on, at a camp: the Orc on Mira is fought')
A.setCall(me, { oriel, mira }, 'defend', 'off')
check(bothFight(nil), 'Defend off, at a camp: it is not')
st = states[oriel:getID()]
st.markCamp = { x = 0, z = 0, fight = 20 }
check(choose(oriel, me, st.markCamp, st) == nil, '... nor at a mark')
engage(mira, orc)
check(fights(oriel) == orc, 'Defend off: what another member fights is joined all the same (that is Join fights)')
engage(mira, nil)
me.alive = false
check(bothFight(orc), 'I have fallen: they fight what is on the party, Defend off or not')

-----------------------------------
-- the camp's Fight radius
-----------------------------------
fresh()
camp = { x = 0, z = 0, zone = 100, fight = 10 }
F.put(orc, 15, 0)
F.put(bat, 16, 0)
F.put(mira, 2, 0)
orc.engaged, orc.target, bat.engaged, bat.target = true, mira, true, mira
onParty = { orc, bat }
check(bothFight(nil), 'Fight radius 10: a monster that shoots from 15 is not fought yet')
camp.short = orc:getID()
me.vars.SQUAD_CAMP_FOCUS = orc:getTargID()
check(bothFight(orc), 'the pulled one that stopped short is, after its 8 seconds')
me.vars.SQUAD_CAMP_FOCUS = bat:getTargID()
camp.short = orc:getID()
orc.alive = false
check(bothFight(nil), '... it alone: another one at 16 stays outside the radius of 10')
orc.alive = true
camp.short = nil
F.put(mira, 14, 0)
check(bothFight(bat), 'one at the side of a member is fought out to twice the radius')
F.put(bat, 22, 0)
F.put(mira, 21, 0)
onParty = { bat }
check(bothFight(nil), '... and no further')

-----------------------------------
-- how long a fallen member waits
-----------------------------------
fresh()
xi.alliance.calls.RAISE_WAIT = { default = 3 }
check(xi.bots.raiseWait(oriel, me) == 180, 'no row: 3 minutes for a Raise, also when nobody near can cast one')
A.setCall(me, { oriel }, 'raisewait', 10)
check(xi.bots.raiseWait(oriel, me) == 600 and xi.bots.raiseWait(mira, me) == 180, 'Wait for Raise 10 for Oriel: ten minutes')

-----------------------------------
-- without plans: the release's way
-----------------------------------
plans = false
check(xi.bots.raiseWait(oriel, me) == nil, 'no plans: the times of the release (180 and 30 seconds)')
fresh()
F.put(orc, 8, 0)
F.put(mira, 0, 0)
engage(me, crab)
for _, e in ipairs({ oriel, mira }) do
    check(not xi.bots.stopMember(me, e, states[e:getID()]), 'no plans: the stop is the 30 seconds of the release')
end

check(bothFight(crab), 'no plans: back on my target')
attack(orc)
check(bothFight(orc), 'no plans: an attack stands while I fight another monster')
camp = { x = 0, z = 0, zone = 100, fight = 5 }
check(bothFight(crab), 'no plans: at a camp only within its reach')

F.finish('test_alliance_plain_fights')
