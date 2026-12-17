-----------------------------------
-- Where a member stands in a fight (2026-12-17, the owner: one concept for everybody), for a player who uses plans. Published as
-- xi.alliance.stand; bots.lua asks it in a member's turn.
--
-- What a member does at this moment decides, not its job nor a role tick:
--   tank    the active tank: the first that stands of the Tanks order, or the one a tank swap named (alliance.lua A.mainTank). While
--           the player holds the monster himself he is it, and no member is (S.byPlayer)
--   melee   everybody else whose Range is Melee, whether it hits or not (Attack)
--   back    everybody with another Range
-- Three questions, each a choice of its own: how far (Range), in which direction of the monster (Position: any, behind, side,
-- front), how far apart (Ranged spacing). The rows of the plan's Defaults: "tankpos front | <mark>", "meleepos <v>", "rangedpos
-- <v>", "spacing <yalms>", each also for a party, a role or a name, in a tactic, or as an order. A member has no Position of its own
-- beside them ("koten meleepos side" is the row for one person). The active tank goes by its own row alone.
--
-- Nobody dances: a member that has its place keeps it while the monster turns a little or for a moment, and walks again only
-- when it has stood clearly on the wrong side for some seconds (S.WRONG) and the monster's front has come to rest (S.REST). It
-- walks round the monster, never past its front to get behind. One that casts stands still. With no room in that direction (a
-- wall, a ledge, no sight of the monster) it takes the nearest place that is good, else it stands as with "any".
-- Directions are told from where the monster looks: at the one it attacks. Distances are the Range, counted
-- from the edge of a large monster (its hitbox), not from its middle: a dragon is stood beside, not inside.
-----------------------------------
xi = xi or {}
-- (alliances switched off: alliance.lua set nothing up, and this file loads nothing)
if rawget(xi, 'alliance') == nil then
    return {}
end

local A = xi.alliance
local S = type(A.stand) == 'table' and A.stand or {}

local partyOk, partyPlay = pcall(require, 'modules/custom/lua/bots_party')
if not partyOk or type(partyPlay) ~= 'table' then
    partyPlay = nil
end

local TURN  = 2 * math.pi
S.POS       = { [1] = 'behind', [5] = 'front', [6] = 'side', [7] = 'any' } -- "position <v>" of a tactic or an order (2 ta, 3 withyou, 4 tank are places of their own)
S.CENTRE    = { behind = { math.pi }, side = { math.pi / 2, 3 * math.pi / 2 }, front = { 0 } } -- from the monster's front
S.HALF      = math.rad(35)                             -- the places of a direction lie this far on both sides of its middle
S.LOOSE     = math.rad(25)                             -- and one that has its place keeps it this much further out
S.WRONG     = { melee = 2, back = 3 }                  -- seconds on the wrong side before it walks round
S.REST      = 2                                        -- seconds the monster's front must have been at rest for that
S.FRONT_OFF = math.rad(25)                             -- a turn of more than this is a new front
S.MOVED     = 1.5                                      -- yalms: the monster moved (it is being fought where it goes: nobody walks round)
S.STEP      = math.rad(45)                             -- round the monster in steps of this
S.MELEE_GAP = 1.6                                      -- yalms between two that fight up close
S.NEAR      = { melee = 0.8, back = 1.5 }              -- yalms from its place: it is there
S.CROWDED   = 0.6                                      -- of the spacing: closer than this is too close
S.GATHERED  = 3                                        -- yalms: close together enough (spacing 0)
S.NO_ROOM   = 20                                       -- seconds it stands as with "any" when there is no room
S.PROBES    = 8                                        -- places looked at for room, at most, each time it needs one
S.MARK      = { at = 1.5, off = 3, lead = 10, wait = 8, giveUp = 60, again = 30, fails = 3 } -- the tank's mark: yalms and seconds
S.SWAP      = { beside = 2.5, most = 12 }              -- a tank swap: yalms beside the old tank, and the longest the new one may take (s)
S.HELD      = 3                                        -- seconds the monster must be on somebody before that counts as holding it
S.KEEP      = 60                                       -- seconds a monster nobody asks about is remembered

S.seconds = S.seconds or {} -- [player id] = { at, tank, back }: worked out once a second for all the members of a player
S.mobs    = S.mobs or {}    -- [player id .. monster id] = what the monster does (S.watch)
S.held    = S.held or {}    -- [player id] = who holds the player's monster (S.byPlayer)
S.swaps   = S.swaps or {}   -- [player id] = { new, old, mob, at }: a tank swap whose new tank is on its way

-- an angle from 0 to a full turn; the shortest way between two, -pi to pi
local function norm(a)
    return a % TURN
end

local function turned(a)
    return (a + math.pi) % TURN - math.pi
end

local function apart(a, b)
    return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- the value a row, a tactic or an order gives this member now
S.value = function(bot, leader, key)
    return A.calls.planValue(bot, leader, key)
end

-----------------------------------
-- Which of the three it is
-----------------------------------
-- (2026-12-17, the owner: the player may tank himself) does the player hold the monster he fights? Then he is the active tank, and every
-- member goes by the Melee or Ranged position. He is it once the monster has been on him for S.HELD seconds (at once when he has the role
-- Tank and nobody of the Tanks order has it), and stays it when it looks elsewhere for a moment or runs loose. A member of the Tanks order
-- is it again when it had the monster for S.HELD seconds (its own rules took it), when a tank swap gave it to it (S.handOver), and
-- when the player falls or fights another monster. After a swap only a player with the role Tank gets it back, by holding it.
-- -> true, or false and the member of the Tanks order that took it from him (nil: alliance.lua A.mainTank decides)
S.byPlayer = function(leader)
    local id, now = leader:getID(), GetSystemTime()
    local mob = leader:isAlive() and leader:isEngaged() and leader:getTarget() or nil
    if mob == nil or not mob:isAlive() or mob:getObjType() ~= xi.objType.MOB then
        S.held[id] = nil
        return false
    end

    local h = S.held[id]
    if h == nil or h.mob ~= mob:getID() then
        h = { mob = mob:getID() }
        S.held[id] = h
    end

    local hated = mob:getTarget()
    local on = hated ~= nil and hated:getID() or 0
    if on ~= h.on then
        h.on, h.since = on, now
    end

    local okJ, J = pcall(require, 'modules/custom/lua/squad_jobs')
    local ticked = okJ and type(J) == 'table' and type(J.inRole) == 'function' and J.inRole(leader, A.PARTY_ROLES.tanks)
    h.ticked = ticked
    local long = now - h.since >= S.HELD
    local byTank = on ~= id and hated ~= nil and A.hasRole(hated, 'tanks')
    if byTank and long then
        h.player, h.member, h.had = false, on, true
    elseif h.told and not (ticked and h.had) then
        h.player = false -- (a member was told to take it)
    elseif on == id and (long or (ticked and not h.told)) then
        h.player, h.member = true, nil
    elseif ticked and not byTank and h.member == nil and not h.told then
        h.player = true -- (he is about to take it: nobody has it yet)
    end

    return h.player == true, h.member
end

-- a tank swap: from now on it is the member's, also while the monster still looks at the player
S.handOver = function(leader)
    local h = S.held[leader:getID()]
    if h ~= nil then
        h.told, h.had, h.player, h.member = true, nil, false, nil
    end

    S.seconds[leader:getID()] = nil
end

-- main: the active tank; tank: the same for the monster the player fights (mob), 0 while he holds that one himself; back: who stands
-- back on what
S.now = function(leader)
    local id, now = leader:getID(), GetSystemTime()
    local kept = S.seconds[id]
    if kept ~= nil and kept.at == now then
        return kept
    end

    local player, member = S.byPlayer(leader)
    local tank = (member ~= nil and GetPlayerByID(member)) or A.mainTank(leader)
    tank = (member ~= nil and tank ~= nil and not tank:isAlive()) and A.mainTank(leader) or tank
    local mob = S.held[id] ~= nil and S.held[id].mob or 0
    local main = A.mainTank(leader)
    kept = { at = now, mob = mob, main = main ~= nil and main:getID() or 0, tank = (not player and tank ~= nil) and tank:getID() or 0, back = {} }
    S.seconds[id] = kept
    -- (2026-12-17, the owner) the same for the rules of the members (gambits_container.cpp ActiveTank reads these two: the target Main tank, "My
    -- hate below N% of the tank's", "The main tank is not on this monster"), told when the order of the tanks does not say it: the
    -- player himself when he has the role Tank, or the member that took the monster from him. Without the role Tank his tanks
    -- go on taking it off him
    local told = 0
    if player then
        told = S.held[id].ticked and id or 0
    elseif member ~= nil and kept.tank == member then
        told = member
    end

    S.tellEngine(leader, told ~= 0 and mob or 0, told)
    return kept
end

S.tellEngine = function(leader, mob, tank)
    for var, value in pairs({ ALLY_TANK_MOB = mob, ALLY_TANK_ID = tank }) do
        if leader:getLocalVar(var) ~= value then
            leader:setLocalVar(var, value)
        end
    end
end

-- once a second (alliance.lua A.tickRecord), also between the members' turns: the engine is told, or told nothing without plans
S.publish = function(controller)
    local one = (A.all(controller) or {})[1]
    if one ~= nil and xi.bots.planned(one, controller) then
        S.now(controller)
    else
        S.tellEngine(controller, 0, 0)
    end
end

-- -> 'tank', 'melee' or 'back', on this monster. back: its Range is not Melee (bots_party.lua P.stayBack)
S.of = function(bot, leader, back, target)
    local now = S.now(leader)
    if (target:getID() == now.mob and now.tank or now.main) == bot:getID() then
        return 'tank'
    end

    return back and 'back' or 'melee'
end

-- "stand back <n>": the least yalms it keeps, or nil
S.away = function(bot, leader)
    return A.number(S.value(bot, leader, 'away'))
end

-- -> 'any', 'behind', 'side', 'front', or nil for a place of its own kind (with you, behind the tank, your Trick Attack partner)
S.position = function(bot, leader, who)
    local now = S.value(bot, leader, 'pos') -- ("position <v>": a tactic or an order, at whatever Range)
    if now ~= nil then
        return S.POS[now]
    end

    local row = S.value(bot, leader, who == 'melee' and 'meleepos' or 'rangedpos') or (who == 'melee' and 'behind' or 'any')
    return (row == 'any' or S.CENTRE[row] ~= nil) and row or nil
end

S.spacing = function(bot, leader)
    return A.number(S.value(bot, leader, 'spacing')) or 3
end

-----------------------------------
-- The monster: where its front is, and since when it has been at rest
-----------------------------------
S.watch = function(leader, target)
    local now = GetSystemTime()
    local key = string.format('%d:%d', leader:getID(), target:getID())
    local m = S.mobs[key]
    if m ~= nil and m.at == now then
        return m
    end

    local pos, hated = target:getPos(), target:getTarget()
    local front = norm(-(pos.rot / 256) * TURN)
    if hated ~= nil then
        local hp = hated:getPos()
        if (hp.x - pos.x) ^ 2 + (hp.z - pos.z) ^ 2 > 0.01 then
            front = norm(math.atan2(hp.z - pos.z, hp.x - pos.x))
        end
    end

    if m == nil then
        for old, one in pairs(S.mobs) do
            if now - one.at > S.KEEP then
                S.mobs[old] = nil
            end
        end

        m = { places = {}, restFront = front, frontAt = now, x = pos.x, z = pos.z, movedAt = now - S.REST }
        S.mobs[key] = m
    end

    if apart(m, pos) > S.MOVED then
        m.x, m.z, m.movedAt = pos.x, pos.z, now
    end

    if math.abs(turned(front - m.restFront)) > S.FRONT_OFF then
        m.restFront, m.frontAt = front, now
    end

    m.at, m.pos, m.front = now, pos, front
    return m
end

-----------------------------------
-- Places
-----------------------------------
-- how far this angle (from the monster's front) is from the middle of the nearest side of that direction
local function offFrom(direction, rel)
    local least = math.pi
    for _, centre in ipairs(S.CENTRE[direction]) do
        least = math.min(least, math.abs(turned(rel - centre)))
    end

    return least
end

-- the way from one angle to another, round the monster: never across its front, but to stand there
local function way(direction, from, to)
    if direction == 'front' then
        return turned(to - from)
    end

    return norm(to) - norm(from)
end

-- who else has a place of this direction: the ones that asked in the last seconds
local function taken(list, id, now)
    local out = {}
    for memberId, place in pairs(list) do
        if now - place.at > 5 then
            list[memberId] = nil
        elseif memberId ~= id then
            out[#out + 1] = place
        end
    end

    return out
end

-- the places of a direction, the ones this member comes to first at the front of the list: { a = angle from the front, r = yalms }
S.places = function(direction, rel, r, gap, who)
    local step = math.max(2 * math.asin(math.min(1, gap / (2 * math.max(r, 0.5)))), math.rad(1))
    local count = math.floor(S.HALF / step)
    local out = {}
    for ring = 0, who == 'back' and 1 or 0 do
        for _, centre in ipairs(S.CENTRE[direction]) do
            for k = -count, count do
                local a = norm(centre + k * step)
                -- (a second row behind the first, when the first is full; the middle of a side before its ends when the way is the same)
                out[#out + 1] = { a = a, r = r + ring * math.max(gap, 1.5), cost = math.abs(way(direction, rel, a)) + ring * 100 + math.abs(k) * 0.01 }
            end
        end
    end

    table.sort(out, function(p, q)
        return p.cost < q.cost
    end)

    return out
end

-- can it stand there: ground near that spot, a way to it, and the monster in sight. -> the ground, or nil
S.room = function(bot, m, spot)
    local zone = bot:getZone()
    if zone == nil or type(zone.findClosestNavPoint) ~= 'function' then
        return spot
    end

    local ground = A.marks.snap(zone, spot)
    if ground == nil or apart(ground, spot) > 1.5 then
        return nil
    end

    local okR, reach = pcall(zone.canReach, zone, bot:getPos(), ground)
    if not okR or not reach then
        return nil
    end

    if type(zone.lineOfSight) == 'function' then
        local okS, sight = pcall(zone.lineOfSight, zone, ground, m.pos)
        if okS and not sight then
            return nil
        end
    end

    return ground
end

local function spotAt(m, angle, r, y)
    return { x = m.pos.x + math.cos(angle) * r, y = y, z = m.pos.z + math.sin(angle) * r }
end

-- a free place with room in that direction, the nearest on its way round; nil when there is none. low: the least yalms
S.choose = function(bot, m, direction, rel, r, gap, who, low)
    local id, y = bot:getID(), m.pos.y
    local list = m.places[direction] or {}
    m.places[direction] = list
    local others = taken(list, id, GetSystemTime())
    local tried = 0
    for _, closer in ipairs(who == 'back' and { 0, 3, 6 } or { 0 }) do
        for _, place in ipairs(r - closer >= low and S.places(direction, rel, r - closer, gap, who) or {}) do
            local spot, free = spotAt(m, m.front + place.a, place.r, y), true
            for _, other in ipairs(others) do
                free = free and apart(spot, other) >= gap * 0.9
            end

            if free and tried < S.PROBES then
                tried = tried + 1
                local ground = S.room(bot, m, spot)
                if ground ~= nil then
                    list[id] = { x = spot.x, z = spot.z, at = GetSystemTime() }
                    return place, ground
                end
            end
        end
    end

    return nil
end

-----------------------------------
-- Getting there
-----------------------------------
-- stands still, once: whatever moved it ends (also a follow)
local function hold(bot, st)
    local id = bot:getID()
    if not st.standStill or BotIsMoving(id) then
        st.standStill = true
        BotStop(id)
    end
end

-- a walk to this point; a new order only when the point moved, or it stands still short of it (every 2 s). -> false when there is
-- no way for the third time
local function walk(bot, st, point, exact)
    local id, now = bot:getID(), GetSystemTime()
    local last = st.standWalk
    st.standStill = nil
    if last ~= nil and apart(last, point) <= 1 and (BotIsMoving(id) or now < last.at + 2) then
        return true
    end

    local go = exact and BotMoveTo or BotCombatMoveTo or BotMoveTo
    local ok = go(id, point.x, point.y, point.z)
    st.standWalk = { x = point.x, z = point.z, at = now, fails = ok and 0 or (last ~= nil and last.fails or 0) + 1 }
    return st.standWalk.fails < S.MARK.fails
end

-- its place at this moment. who: 'melee' or 'back'; r: its yalms from the middle of the monster; low, high: how much closer or
-- further is still right; least: the closest it may be sent when there is no room. -> 'stay' (it stands right), a point to walk
-- to, or nil (as usual: no direction counts for it now)
S.aim = function(bot, st, m, mobId, who, direction, r, low, high, least, gap)
    local now, me = GetSystemTime(), bot:getPos()
    local s = st.stand
    if s == nil or s.mob ~= mobId or s.direction ~= direction or s.who ~= who then
        s = { mob = mobId, direction = direction, who = who }
        st.stand = s
    end

    if now < (s.anyUntil or 0) then
        return nil
    end

    local d, rel = apart(me, m.pos), norm(math.atan2(me.z - m.pos.z, me.x - m.pos.x) - m.front)
    local far = d < r - low or d > r + high
    if now - m.movedAt < S.REST then
        s.goal, s.wrong = nil, nil
        return (not far) and 'stay' or nil -- (it is led somewhere: they keep their distance and wait for it to stand)
    end

    local off = offFrom(direction, rel)
    local rests = now - m.frontAt >= S.REST
    if s.goal ~= nil and s.goal.front ~= m.restFront then
        s.goal = nil -- (it turned while this one walked)
    end

    if s.goal == nil then
        local right = off <= S.HALF + (s.settled and S.LOOSE or 0)
        local mine = m.places[direction] ~= nil and m.places[direction][bot:getID()] or nil
        if right and not far and s.settled then
            s.wrong = nil
            if mine ~= nil then
                mine.at = now
            end

            return 'stay'
        end

        s.wrong = s.wrong or now
        local wait = (s.settled and not right) and S.WRONG[who] or 0
        if not rests or now - s.wrong < wait then
            return (not far) and 'stay' or nil
        end

        local place, ground = S.choose(bot, m, direction, rel, r, gap, who, least)
        if place == nil then
            s.anyUntil, s.wrong, s.settled = now + S.NO_ROOM, nil, nil
            return nil
        end

        s.goal = { a = place.a, r = place.r, ground = ground, front = m.restFront, since = now }
    end

    local goal = s.goal
    local list = m.places[direction]
    if list ~= nil and list[bot:getID()] ~= nil then
        list[bot:getID()].at = now
    end

    -- (as near as its place was free: bots.cpp puts two that would stand on one spot side by side)
    if apart(me, goal.ground) <= S.NEAR[who] or (now - goal.since >= 4 and not BotIsMoving(bot:getID()) and apart(me, goal.ground) <= 2.5) then
        s.goal, s.wrong, s.settled = nil, nil, true
        return 'stay'
    end

    local left = way(direction, rel, goal.a)
    if math.abs(left) > S.STEP * 1.2 then
        local wide = math.max(goal.r, math.min(d, goal.r + 4))
        local point = spotAt(m, m.front + rel + (left > 0 and S.STEP or -S.STEP), wide, m.pos.y)
        return A.marks.snap(bot:getZone(), point) or point
    end

    return goal.ground
end

-----------------------------------
-- The active tank
-----------------------------------
-- the mark of its row in this area, or nil ("front", or a mark this area does not have)
S.tankMark = function(bot, leader)
    local name = S.value(bot, leader, 'tankpos')
    if name == nil or name == 'front' then
        return nil
    end

    return A.marks.get(leader, bot:getZoneID(), name), name
end

-- the monster is on it and its row names a mark: it walks there with the monster after it, and stands there. -> true while the
-- mark decides where it is
S.holdMark = function(bot, st, leader, target)
    local K, now = S.MARK, GetSystemTime()
    local mark, name = S.tankMark(bot, leader)
    if mark == nil then
        st.tankMark = nil
        return false
    end

    local t = st.tankMark
    if t == nil or t.mob ~= target:getID() or t.name ~= name then
        t = { mob = target:getID(), name = name, since = now }
        st.tankMark = t
    end

    if now < (t.gaveUntil or 0) then
        return false
    end

    local away, dist = apart(bot:getPos(), mark), bot:checkDistance(target)
    local reach = math.max(bot:getMeleeRange(target), target:getHitboxSize() + 1)
    if away <= (t.there and K.off or K.at) then
        t.there, t.since = true, now
        -- (one that casts or shoots and does not come: it is fought where it stands for a while)
        t.outAt = dist > reach and (t.outAt or now) or nil
        if t.outAt ~= nil and now - t.outAt >= K.wait then
            t.gaveUntil, t.outAt, t.there = now + K.again, nil, nil
            return false
        end

        hold(bot, st)
        bot:lookAt(target:getPos())
        return true
    end

    t.there = nil
    if now - t.since > K.giveUp then
        t.gaveUntil, t.since = now + K.again, now + K.again
        return false
    elseif dist > reach + K.lead then
        hold(bot, st) -- (not away from a monster that stopped coming after it)
        bot:lookAt(target:getPos())
        return true
    end

    if not walk(bot, st, mark, true) then
        A.say(bot, string.format('no way to %s: I hold it here', A.marks.shown(name)))
        t.gaveUntil = now + 3600 -- (this monster)
        return false
    end

    return true
end

-----------------------------------
-- A tank swap: the new tank walks to the old one first, then it takes the hate (alliance.lua A.swap, A.tickRecord)
-----------------------------------
-- -> true when the swap waits for the new tank to be there. At once (false): the old tank is down, the monster is not on it, or the
-- new tank stands beside it already
S.startSwap = function(controller, old, new)
    S.swaps[controller:getID()] = nil
    if not xi.bots.planned(new, controller) or old == nil or not old:isAlive() or old:getZoneID() ~= new:getZoneID() then
        return false
    end

    local mob = old:isEngaged() and old:getTarget() or nil
    local on = mob ~= nil and mob:isAlive() and mob:getTarget() or nil
    -- (one that fights another monster does not walk off with it: it takes over where it stands, as before)
    local other = new:isEngaged() and new:getTarget() ~= nil and mob ~= nil and new:getTarget():getID() ~= mob:getID()
    if on == nil or other or on:getID() ~= old:getID() or new:checkDistance(old) <= S.SWAP.beside then
        return false
    end

    S.swaps[controller:getID()] = { new = new:getID(), old = old:getID(), mob = mob:getID(), at = GetSystemTime() }
    return true
end

-- -> 'go' (the new tank takes over now), 'off' (it cannot any more), or nil (it is on its way, or no swap)
S.swapState = function(controller)
    local w = S.swaps[controller:getID()]
    if w == nil then
        return nil
    end

    local new, old, mob = GetPlayerByID(w.new), GetPlayerByID(w.old), GetMobByID(w.mob)
    if new == nil or not new:isAlive() or new:hasStatusEffect(xi.effect.WEAKNESS) or new:getZoneID() ~= controller:getZoneID() then
        return 'off'
    elseif
        old == nil or
        not old:isAlive() or
        old:getZoneID() ~= new:getZoneID() or
        mob == nil or
        not mob:isAlive() or
        mob:getTarget() == nil or
        mob:getTarget():getID() ~= w.old or
        new:checkDistance(old) <= S.SWAP.beside or
        GetSystemTime() - w.at >= S.SWAP.most
    then
        return 'go'
    end

    return nil
end

S.swapTick = function(controller)
    local state = S.swapState(controller)
    if state == nil then
        return
    end

    local w = S.swaps[controller:getID()]
    S.swaps[controller:getID()] = nil
    local new = GetPlayerByID(w.new)
    if state == 'go' then
        S.handOver(controller)
        A.swap(controller, new, true)
        S.seconds[controller:getID()] = nil
    elseif new ~= nil then
        A.answer(controller, A.all(controller), string.format('%s cannot take over now', new:getName()))
    end
end

-- the new tank on its way. -> true while it walks
local function swapWalk(bot, st, leader)
    local w = S.swaps[leader:getID()]
    if w == nil or w.new ~= bot:getID() then
        return false
    end

    local old = GetPlayerByID(w.old)
    if old == nil or xi.bots.isCasting(bot) then
        return old ~= nil
    end

    st.stand = nil
    local at = old:getPos()
    return walk(bot, st, { x = at.x, y = at.y, z = at.z }, true)
end

-----------------------------------
-- A member's turn in a fight (bots.lua)
-----------------------------------
-- the monster is on it: it stands where it is, so the monster does not turn. -> false while it is out of its reach
local function holdGround(bot, st, target)
    if bot:checkDistance(target) > math.max(bot:getMeleeRange(target), 2.5) then
        return false
    end

    hold(bot, st)
    bot:lookAt(target:getPos())
    return true
end

local function onIt(bot, target)
    local hated = target:getTarget()
    return hated ~= nil and hated:getID() == bot:getID()
end

-- first in its turn, also before the camp's own ways: a tank swap, the tank's mark, a mark of its own, gathered on the tank.
-- -> true: it is placed
S.first = function(bot, st, leader, target, back)
    if swapWalk(bot, st, leader) then
        return true
    end

    if S.of(bot, leader, back, target) == 'tank' then
        if onIt(bot, target) and not xi.bots.isCasting(bot) and S.holdMark(bot, st, leader, target) then
            return true
        end

        return false
    end

    if st.markCamp ~= nil or S.value(bot, leader, 'stack') ~= nil then
        return A.marks.turn(bot, st, leader, target, back)
    end

    return false
end

-- what S.aim said, done. -> true: it is placed
local function act(bot, st, target, aim)
    if aim == nil then
        st.standStill, st.standWalk = nil, nil
        return false
    elseif aim == 'stay' then
        hold(bot, st)
        bot:lookAt(target:getPos())
        return true
    end

    if not walk(bot, st, aim, false) then
        if st.stand ~= nil then
            st.stand.anyUntil, st.stand.goal = GetSystemTime() + S.NO_ROOM, nil
        end

        st.spaced, st.crowdNext, st.standWalk = nil, GetSystemTime() + S.NO_ROOM, nil
        return false
    end

    return true
end

-- one that fights up close, after the ways of its own (a Thief's Sneak and Trick Attack, "with you", behind the tank). -> true:
-- placed; false: it goes to the monster as usual
S.melee = function(bot, st, leader, target)
    if onIt(bot, target) then
        st.stand = nil
        return holdGround(bot, st, target)
    elseif xi.bots.isCasting(bot) then
        return true -- (a step would break the spell)
    end

    local direction = S.position(bot, leader, 'melee')
    if S.of(bot, leader, false, target) == 'tank' or (S.CENTRE[direction or ''] == nil and S.away(bot, leader) == nil) then
        st.stand = nil
        return act(bot, st, target, nil)
    end

    local away = S.away(bot, leader)
    if away ~= nil then
        if not S.back(bot, st, leader, target, away, nil) then
            hold(bot, st)
            bot:lookAt(target:getPos())
        end

        return true
    end

    local edge, reach = target:getHitboxSize() + 0.8, bot:getMeleeRange(target) - 0.4
    local r = math.max(1.8, math.min(edge, reach))
    local m = S.watch(leader, target)
    return act(bot, st, target, S.aim(bot, st, m, target:getID(), 'melee', direction, r, 1.2, math.max(0.4, reach - r), r, S.MELEE_GAP))
end

-- the others on this monster that stand back and were there before it: { x, z } of each
local function before(bot, leader, target)
    local kept = S.now(leader)
    local list = kept.back[target:getID()]
    if list == nil then
        list = {}
        kept.back[target:getID()] = list
        for _, member in ipairs(A.all(leader)) do
            if
                member:isAlive() and
                member:getZoneID() == target:getZoneID() and
                member:isEngaged() and
                member:getTarget() ~= nil and
                member:getTarget():getID() == target:getID() and
                A.call(member, 'to') == nil and
                A.call(member, 'layout') == nil and
                partyPlay ~= nil and
                partyPlay.stayBack(member)
            then
                list[#list + 1] = { id = member:getID(), pos = member:getPos() }
            end
        end
    end

    local out = {}
    for _, one in ipairs(list) do
        if one.id == bot:getID() then
            break
        end

        local st = xi.bots.state(one.id)
        out[#out + 1] = st ~= nil and st.spaced or one.pos
    end

    return out
end

-- "any": it stands as it stands, as long as the others have their room (the first in the order stays, a later one steps aside on
-- its own distance). -> 'stay', a point, or nil (as usual)
S.spread = function(bot, st, leader, target, r, low, high, gap)
    local m, me, now = S.watch(leader, target), bot:getPos(), GetSystemTime()
    local d = apart(me, m.pos)
    local far = d < r - low or d > r + high
    local goal = st.spaced
    if far or now - m.movedAt < S.REST then
        st.spaced, st.crowdAt = nil, nil
        return nil
    elseif goal ~= nil and apart(me, goal) > S.NEAR.back and now - goal.since < 8 then
        return goal
    end

    local others, least = before(bot, leader, target), nil
    for _, other in ipairs(others) do
        least = math.min(least or math.huge, apart(me, other))
    end

    local right = least == nil or (gap > 0 and least >= gap * S.CROWDED) or (gap == 0 and apart(me, others[1]) <= S.GATHERED)
    if right then
        st.crowdAt = nil
        return nil
    end

    st.crowdAt = st.crowdAt or now
    if now - st.crowdAt < S.REST or now < (st.crowdNext or 0) then
        return nil
    end

    local mine = math.atan2(me.z - m.pos.z, me.x - m.pos.x)
    if gap == 0 then
        mine = math.atan2(others[1].z - m.pos.z, others[1].x - m.pos.x)
    end

    local step = 2 * math.asin(math.min(1, math.max(gap, 1.2) / (2 * d)))
    local tried = 0
    for k = gap == 0 and 0 or 1, 12 do
        for _, sign in ipairs({ 1, -1 }) do
            local spot, free = spotAt(m, mine + sign * k * step, d, m.pos.y), true
            for _, other in ipairs(others) do
                free = free and apart(spot, other) >= math.max(gap, 1) * 0.95
            end

            if free and tried < S.PROBES then
                tried = tried + 1
                local ground = S.room(bot, m, spot)
                if ground ~= nil then
                    st.spaced, st.crowdAt = { x = ground.x, y = ground.y, z = ground.z, since = now }, nil
                    return st.spaced
                end
            end
        end
    end

    st.crowdNext = now + S.NO_ROOM
    return nil
end

-- one that stands back: r its yalms from the middle of the monster (its Range, or what its job keeps now: bots.lua casterTurn). camp: it holds a camp, whose place
-- wins over a direction. -> true: placed; false: as usual
S.back = function(bot, st, leader, target, r, camp)
    if onIt(bot, target) or xi.bots.isCasting(bot) then
        return false -- (it stands and casts: bots.lua casterTurn)
    end

    local tolerance = xi.bots.CASTER.tolerance
    local low, away = tolerance, S.away(bot, leader)
    away = away ~= nil and away + math.max(0, target:getHitboxSize() - 1) or nil
    if away ~= nil and away >= r then
        r, low = away, 0.5
        -- "stand back" never wins over reaching the member a healer must cure: it steps in as far as it needs, and back after
        local need = A.marks.cureNeed(bot, target, bot:getPos())
        if need ~= nil then
            local me = bot:getPos()
            local d = apart(me, need)
            local k = (A.marks.CURE - 2) / d
            return act(bot, st, target, { x = need.x + (me.x - need.x) * k, y = me.y, z = need.z + (me.z - need.z) * k })
        end
    end

    local direction = camp == nil and S.position(bot, leader, 'back') or 'any'
    local gap = S.spacing(bot, leader)
    if S.of(bot, leader, true, target) == 'tank' then
        direction = 'any'
    end

    if S.CENTRE[direction] ~= nil then
        st.spaced = nil
        local m = S.watch(leader, target)
        local aim = S.aim(bot, st, m, target:getID(), 'back', direction, r, low, tolerance, math.min(r, 6), gap)
        if aim ~= nil then
            return act(bot, st, target, aim)
        end
    else
        st.stand = nil
    end

    local aim = S.spread(bot, st, leader, target, r, low, tolerance, gap)
    if aim == nil and away == r then
        -- ("stand back": at least that far, straight away from the monster)
        local m, me = S.watch(leader, target), bot:getPos()
        if apart(me, m.pos) < r - low then
            local spot = spotAt(m, math.atan2(me.z - m.pos.z, me.x - m.pos.x), r, me.y)
            aim = A.marks.snap(bot:getZone(), spot) or spot
        end
    end

    return act(bot, st, target, aim)
end

A.stand = S

return S
