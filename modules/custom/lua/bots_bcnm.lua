-----------------------------------
-- FFXI Offline: bot players - battlefields (BCNMs and KSNMs). Used by bots.lua.
--
-- Orbs are earned the era way: a bot keeps the Beastmen's and Kindred's Seals its kills drop, and when it has enough for
-- an orb that fits its level it takes them to Shami in Port Jeuno (Cloudy 20, Sky 30, Star 40, Comet 50, Moon 60
-- Beastmen's Seals; Clotho / Lachesis / Atropos 30 and Themis 99 Kindred's Seals). The exchange itself is done for it
-- (a bot cannot answer her menu), but the seals are really spent and the orb is a real item in its bag.
-- Now and then a bot carrying an orb gathers a few free bots of about its level (20+) for that battlefield, like
-- players of the era did: the leader shouts for members, they travel to the Burning Circle
-- (Horlais Peak, Waughroon Shrine, Balga's Dais, Ghelsba ...), and enter through the server's own battlefield system
-- (registerBattlefield / enterBattlefield: the level cap, the time limit, the real monsters, the record).
-- They fight it out with their usual fighting (squad job profiles, cures, weapon skills), open the Armoury Crate (the
-- server's own loot rolls: gil to each, items into the party's treasure pool), and come back out. A wipe is a wipe:
-- the orb is gone, they go home. Their names end up in the battlefield records you see at the circle.
-- The catalog is the server's own: xi.battlefield.contents, orb battlefields for 3+ players (no missions, no ENMs).
-----------------------------------
local BF = {}

-- (2026-12-11: one try every 15 min at 60 percent, the orb carrier and its members all idle in town at that moment: 0-1
-- runs a session for about 45 orbs bought) every 5 min, every time; bots hunting alone or busy in town count as free
local CHECK_EVERY  = 300        -- seconds between two tries to start a battlefield run (server wide)
-- (2026-12-11, Meli: "Maybe let's not tackle BCNM for now. Revert the changes that bots go to BCNM until we get a real
-- strategy that we will check later") off: no bot trades seals for an orb, no bot run starts. A run already going ends as
-- usual, a bot left in an arena still goes home (BF.stray). true again once the strategy is checked.
BF.BOTS_RUN = false
local MIN_LEVEL    = 20
local GATHER_WAIT  = 70         -- seconds the leader waits at the circle for its members to join
local RUN_LIMIT    = 45 * 60    -- a run that takes longer than this is over
local LEAVE_AFTER  = 75         -- seconds after a win before it walks out on its own
-- (2026-12-11 evening session) 3 of 7 runs fell apart at the circle: an invite that failed once (the recruit had a
-- pending invite, or a party of its own) was never sent again. Now: again every INVITE_EVERY seconds, the recruit
-- leaving any other party first. And 3 runs went in hurt and low on MP (recruits came straight from their hunts) and
-- lost in 1-2 minutes: they rest at the circle first, up to REST_WAIT seconds, until HP and MP reach READY_PCT.
local INVITE_EVERY = 10
local REST_WAIT    = 150
local READY_PCT    = 90
local START_CHANCE = 1.0
local ORB_EVERY    = 120        -- seconds between two looks for bots with enough seals for an orb
local SHAMI        = { x = -53.9, y = 0, z = 10.8, zone = 246 } -- Port Jeuno
local SEAL         = { BEASTMEN = 1126, KINDRED = 1127 }
-- orb -> { seal, cost } (Shami's own price list, scripts/zones/Port_Jeuno/npcs/Shami.lua)
local ORBS = {
    [1551] = { 1126, 20, 'Cloudy Orb' }, [1552] = { 1126, 30, 'Sky Orb' }, [1131] = { 1126, 40, 'Star Orb' },
    [1177] = { 1126, 50, 'Comet Orb' }, [1130] = { 1126, 60, 'Moon Orb' },
    [1175] = { 1127, 30, 'Clotho Orb' }, [1178] = { 1127, 30, 'Lachesis Orb' }, [1180] = { 1127, 30, 'Atropos Orb' },
    [1553] = { 1127, 99, 'Themis Orb' },
}

local state, hunt, craft
local nextCheck = 0
local nextOrbCheck = 0
local catalogCache
local runs = 0

local function now()
    return os.time()
end

local function rnd(a, b)
    return math.random(a, b)
end

local function pick(list)
    return list[rnd(1, #list)]
end

local function note(text)
    print('[bots] ' .. text)
end

function BF.setup(brainState, huntModule, craftModule)
    state, hunt, craft = brainState, huntModule, craftModule
end

-----------------------------------
-- the catalog: the server's orb battlefields
-----------------------------------
-- (2026-12-11) each battlefield's plan (bots_bcnm_plans.lua: the era guides): run or not, jobs, kill order
local okPlans, PLANS = pcall(require, 'modules/custom/lua/bots_bcnm_plans')
if not okPlans or type(PLANS) ~= 'table' then
    print('[bots] battlefield plans missing (bots_bcnm_plans.lua): ' .. tostring(PLANS))
    PLANS = {}
end

BF.PLANS = PLANS

-- 'WINGS_OF_FURY' -> 'Wings Of Fury'
local function title(key)
    return (tostring(key):lower():gsub('_', ' '):gsub('(%a)([%w]*)', function(a, b)
        return a:upper() .. b
    end))
end

-- letters and digits only, lower case: monster names compared ("Chahnameed's Stomach" = Chahnameeds_Stomach)
local function flat(name)
    return (tostring(name or ''):lower():gsub('[^%w]', ''))
end

BF.flat = flat

function BF.catalog()
    if catalogCache then
        return catalogCache
    end

    local keyOf = {}
    for k, v in pairs(xi.battlefield and xi.battlefield.id or {}) do
        keyOf[v] = k
    end

    local out, held = {}, 0
    local contents = xi.battlefield and xi.battlefield.contents or {}
    for id, c in pairs(contents) do
        if type(c) == 'table' and not c.isMission and not c.experimental and type(c.requiredItems) == 'table' and
            type(c.requiredItems[1]) == 'number' and (#(c.requiredKeyItems or {}) == 0) and (c.maxPlayers or 0) >= 3 and
            type(c.entryNpcs) == 'table' and c.entryNpcs[1] and c.zoneId then
            local key = keyOf[c.battlefieldId or id] or keyOf[id]
            local plan = key and PLANS[key]
            if plan and plan.run == 'yes' and (c.maxPlayers or 0) <= 6 then
                out[#out + 1] = { id = id, content = c, cap = c.levelCap or 0, orb = c.requiredItems[1], zone = c.zoneId,
                                  entry = c.entryNpcs[1], max = c.maxPlayers, key = key, name = title(key), plan = plan,
                                  minutes = math.floor((c.timeLimit or 0) / 60) }
            else
                held = held + 1
            end
        end
    end

    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    catalogCache = out
    note(string.format('battlefield catalog: %d orb battlefields bots run, %d held back (their plan says not yet, or no plan)%s', #out, held,
        BF.BOTS_RUN and '' or ' | bot runs are OFF for now (BF.BOTS_RUN): no orb trips, no runs'))
    return out
end

-- does a battlefield fit a level? (2026-12-11) at its cap or up to 12 over it (the cap brings everyone down to it; the
-- guides: bring members at the cap); a KSNM (no cap) only at 75
BF.KSNM_LEVEL = 75
local function fits(b, level)
    if b.cap > 0 then
        return level >= b.cap and level <= b.cap + 12
    end

    return level >= BF.KSNM_LEVEL
end

BF.fits = fits

-- the battlefields of this orb a leader of this level can run (their plan says so)
local function options(orb, level)
    local out = {}
    for _, b in ipairs(BF.catalog()) do
        if b.orb == orb and fits(b, level) then
            out[#out + 1] = b
        end
    end

    return out
end

-- (2026-12-11) the jobs: a tank, a healer and what the plan needs (bots_bcnm_plans.lua)
local TANK = { [1] = true, [7] = true, [13] = true }           -- WAR PLD NIN
local HEAL = { [3] = true, [5] = true }                         -- WHM RDM
local NEEDS = {
    sleeper = { [4] = true, [10] = true, [5] = true },          -- BLM BRD RDM
    blm     = { [4] = true },
    ranged  = { [11] = true, [4] = true, [15] = true },         -- RNG BLM SMN
}
local NOT_MELEE = { [4] = true, [10] = true, [15] = true }      -- BLM BRD SMN

-- the members for battlefield b around its leader: b.max in all (a 6-player one: 5 will do), a tank, a healer and the
-- plan's needs filled first; nil and why when it cannot be done. pool: the free bots, its linkshell mates first.
function BF.recruit(leader, b, pool)
    local plan = b.plan or {}
    local melee = false
    for _, n in ipairs(plan.needs or {}) do
        melee = melee or n == 'melee'
    end

    local function ok(m)
        local lvl = m:getMainLvl()
        return m:getID() ~= leader:getID() and fits(b, lvl) and math.abs(lvl - leader:getMainLvl()) <= 3 and
            not (melee and NOT_MELEE[m:getMainJob()])
    end

    if melee and NOT_MELEE[leader:getMainJob()] then
        return nil, 'it is a caster and this fight wants melee'
    end

    local members, used = {}, { [leader:getID()] = true }
    local function has(set)
        if set[leader:getMainJob()] then
            return true
        end

        for _, m in ipairs(members) do
            if set[m:getMainJob()] then
                return true
            end
        end

        return false
    end

    local function take(set)
        for _, m in ipairs(pool) do
            if not used[m:getID()] and ok(m) and set[m:getMainJob()] then
                used[m:getID()] = true
                members[#members + 1] = m
                return true
            end
        end

        return false
    end

    local want = { { 'a tank', TANK }, { 'a healer', HEAL } }
    for _, n in ipairs(plan.needs or {}) do
        if NEEDS[n] then
            want[#want + 1] = { 'a ' .. n, NEEDS[n] }
        end
    end

    for _, w in ipairs(want) do
        if not has(w[2]) and not take(w[2]) then
            return nil, 'no ' .. w[1] .. ' of its level free'
        end
    end

    for _, m in ipairs(pool) do
        if #members >= b.max - 1 then
            break
        end

        if not used[m:getID()] and ok(m) then
            used[m:getID()] = true
            members[#members + 1] = m
        end
    end

    local least = b.max <= 3 and b.max or b.max - 1
    if #members + 1 < least then
        return nil, string.format('%d of its level free, %d wanted', #members + 1, least)
    end

    return members
end

local function count(bot, item)
    local ok, n = pcall(function()
        return bot:getItemCount(item)
    end)
    return (ok and n) or 0
end

-- the orb it carries that fits its level, or nil
local function carriedOrb(bot)
    local lvl = bot:getMainLvl()
    for orb in pairs(ORBS) do
        if count(bot, orb) > 0 then
            for _, b in ipairs(BF.catalog()) do
                if b.orb == orb and fits(b, lvl) then
                    return orb
                end
            end
        end
    end

    return nil
end

-- the best orb its seals buy for its level, or nil
local function orbToBuy(bot)
    if carriedOrb(bot) then
        return nil
    end

    local lvl = bot:getMainLvl()
    local best, bestCap
    for orb, o in pairs(ORBS) do
        if count(bot, o[1]) >= o[2] then
            for _, b in ipairs(BF.catalog()) do
                if b.orb == orb and fits(b, lvl) then
                    local cap = b.cap > 0 and b.cap or 99
                    if not best or cap > bestCap then
                        best, bestCap = orb, cap
                    end
                end
            end
        end
    end

    return best
end

local function zoneName(zoneId)
    local ok, name = pcall(function()
        return GetZone(zoneId):getName()
    end)
    return ok and name and name:gsub('_', ' ') or 'the circle'
end

-- where the circle is (the entry NPC), or nil
local function entryPos(b)
    local ok, pos = pcall(function()
        local zone = GetZone(b.zone)
        local list = zone and zone:queryEntitiesByName(b.entry)
        local npc = list and list[1]
        return npc and npc:getPos()
    end)
    return ok and pos or nil
end

-----------------------------------
-- forming a group (xi.bots.onTick, every few minutes)
-----------------------------------
local function free(id)
    local bot = GetPlayerByID(id)
    if not bot or not bot:isAlive() or bot:getMainLvl() < MIN_LEVEL or bot:getPartySize() > 1 or bot:isEngaged() then
        return nil
    end

    local st = state and state[id]
    if not st or st.quest or st.bf or st.errand then
        return nil
    end

    -- (2026-12-11) a bot hunting alone, or crafting, gathering, fishing, at the market: it can be taken too (it was
    -- only bots idle in town: hardly any orb carrier ever was)
    if st.hunt and (st.hunt.leaderOf or st.hunt.phase == 'member') then
        return nil
    end

    return bot
end

-- bots with enough seals go to Shami (at most two at a time)
local function orbTrips(onlineIds)
    local sent = 0
    for _, id in ipairs(onlineIds or {}) do
        local bot = free(id)
        local orb = bot and orbToBuy(bot)
        if orb then
            local st = state[id]
            st.life, st.task = nil, nil
            st.bf = { role = 'orb', orb = orb, phase = 'shami', since = now(), startedAt = now() }
            note(string.format('%s takes its seals to Shami for a %s', bot:getName(), ORBS[orb][3]))
            sent = sent + 1
            if sent >= 2 then
                return
            end
        end
    end
end

function BF.tick(onlineIds)
    if not BF.BOTS_RUN then
        return
    end

    local t = now()
    if t >= nextOrbCheck then
        nextOrbCheck = t + ORB_EVERY
        orbTrips(onlineIds)
    end

    if t < nextCheck then
        return
    end

    nextCheck = t + CHECK_EVERY + rnd(-120, 120)
    if math.random() > START_CHANCE then
        return
    end

    local list = {}
    for _, id in ipairs(onlineIds or {}) do
        local bot = free(id)
        if bot then
            list[#list + 1] = bot
        end
    end

    if #list < 3 then
        return
    end

    -- only a bot that carries an orb can lead one
    local leaders = {}
    for _, bot in ipairs(list) do
        if carriedOrb(bot) then
            leaders[#leaders + 1] = bot
        end
    end

    if #leaders == 0 then
        return
    end

    -- (2026-12-11) each leader with an orb (in turn, from a random one): a battlefield of its orb that fits its level and
    -- whose plan says bots can run it, and the members it needs: its size (3 or 6), its jobs (bots_bcnm_plans.lua)
    local lsOrder = function(leader)
        local lsOf = leader:getCharVar('[Bot]LS')
        local pool = {}
        for _, m in ipairs(list) do
            pool[#pool + 1] = m
        end

        table.sort(pool, function(x, y)
            local xs = (lsOf > 0 and x:getCharVar('[Bot]LS') == lsOf) and 1 or 0
            local ys = (lsOf > 0 and y:getCharVar('[Bot]LS') == lsOf) and 1 or 0
            return xs > ys
        end)
        return pool
    end

    local start = rnd(1, #leaders)
    local whyNot = {}
    for i = 0, #leaders - 1 do
        local leader = leaders[(start + i - 1) % #leaders + 1]
        local orb = carriedOrb(leader)
        local opts = options(orb, leader:getMainLvl())
        if #opts == 0 then
            whyNot[#whyNot + 1] = string.format('%s Lv%d: no battlefield of its %s fits its level', leader:getName(), leader:getMainLvl(),
                ORBS[orb] and ORBS[orb][3] or ('orb ' .. orb))
        else
            local b = pick(opts)
            local members, why = BF.recruit(leader, b, lsOrder(leader))
            local pos = members and entryPos(b)
            if members and pos then
                for _, m in ipairs(members) do
                    if hunt and hunt.freeUp then
                        pcall(hunt.freeUp, m, state[m:getID()])
                    end
                end

                if hunt and hunt.freeUp then
                    pcall(hunt.freeUp, leader, state[leader:getID()])
                end

                BF.start(leader, members, b, pos)
                return
            end

            whyNot[#whyNot + 1] = string.format('%s Lv%d for %s (%d players): %s', leader:getName(), leader:getMainLvl(), b.name, b.max,
                why or 'no way to its entrance')
        end
    end

    if #whyNot > 0 then
        note('no battlefield run this time: ' .. table.concat(whyNot, '; ', 1, math.min(#whyNot, 4)))
    end
end

function BF.start(leader, members, b, pos)
    local t = now()
    local name = zoneName(b.zone)
    local capText = b.cap > 0 and ('BCNM ' .. b.cap) or 'KSNM'
    BotChat(leader:getID(), 1, pick({
        string.format('LFM %s at %s, %d more', capText, name, #members),
        string.format('%s run at %s, got the orb, need %d', capText, name, #members),
        string.format('going to %s for %s, pst', name, capText),
    }))

    local lst = state[leader:getID()]
    lst.life, lst.task = nil, nil
    lst.bf = { role = 'leader', b = b, pos = pos, phase = 'gather', since = t, members = {}, startedAt = t }
    for _, m in ipairs(members) do
        local mst = state[m:getID()]
        mst.life, mst.task = nil, nil
        mst.bf = { role = 'member', leaderId = leader:getID(), b = b, pos = pos, phase = 'gather', since = t, startedAt = t }
        lst.bf.members[#lst.bf.members + 1] = m:getID()
    end

    runs = runs + 1
    local JOBS = { 'WAR', 'MNK', 'WHM', 'BLM', 'RDM', 'THF', 'PLD', 'DRK', 'BST', 'BRD', 'RNG', 'SAM', 'NIN', 'DRG', 'SMN', 'BLU', 'COR', 'PUP' }
    local jobs = { (JOBS[leader:getMainJob()] or '?') .. leader:getMainLvl() }
    for _, m in ipairs(members) do
        jobs[#jobs + 1] = (JOBS[m:getMainJob()] or '?') .. m:getMainLvl()
    end

    local plan = b.plan or {}
    note(string.format('%s leads a battlefield run: %s (%s at %s, %d of %d players: %s, %s, %d min) | plan: %s%s%s',
        leader:getName(), b.name or '?', capText, name, #members + 1, b.max or 0, table.concat(jobs, ' '),
        ORBS[b.orb] and ORBS[b.orb][3] or ('orb ' .. b.orb), b.minutes or 0,
        plan.first and ('kill order ' .. table.concat(plan.first, ' > ')) or 'no kill order',
        plan.one and ', one monster only' or '', plan.avoid and (', never ' .. table.concat(plan.avoid, ', ')) or ''))
    return true
end

-----------------------------------
-- one second of a battlefield run
-----------------------------------
local function partyIds(bot)
    local ids = {}
    for _, m in pairs(bot:getParty() or {}) do
        ids[m:getID()] = m
    end

    return ids
end

local function finish(bot, st, line)
    local bf = st.bf
    st.bf = nil
    BotHeal(bot:getID(), false)
    if bf and bf.role == 'leader' then
        if line then
            BotChat(bot:getID(), 4, line)
        end
    end

    pcall(function()
        if bot:getPartySize() > 1 then
            BotLeaveParty(bot:getID())
        end
    end)
    st.goHome = true
end

-- the leader registers and everybody enters (the same calls the circle's own menu makes)
local function enter(leader, bf)
    local b = bf.b
    local c = b.content
    local maxAreas = 3
    pcall(function()
        maxAreas = xi.battlefield.getMaxAreas(b.zone) or 3
    end)
    local code = xi.battlefield.returnCode or {}
    local area
    for a = 1, maxAreas do
        local ok, result = pcall(function()
            return leader:registerBattlefield(b.id, a, leader:getID(), c)
        end)
        if ok and result == (code.CUTSCENE or 0) then
            area = a
            break
        end
    end

    if not area then
        return false, 'every arena is busy'
    end

    local entered = pcall(function()
        leader:enterBattlefield()
        leader:setEnteredBattlefield(true)
    end)
    if not entered or not leader:getBattlefield() then
        pcall(function()
            leader:delStatusEffect(xi.effect.BATTLEFIELD)
        end)
        return false, 'could not enter'
    end

    pcall(function()
        leader:delItem(b.orb, 1) -- (the orb, used up)
    end)
    local effect = leader:getStatusEffect(xi.effect.BATTLEFIELD)
    for id, m in pairs(partyIds(leader)) do
        if id ~= leader:getID() and m:getZoneID() == leader:getZoneID() and not m:getBattlefield() then
            pcall(function()
                m:copyStatusEffect(effect)
                m:registerBattlefield(b.id, area, leader:getID(), c)
                if BotIsBot(id) then
                    m:enterBattlefield()
                    m:setEnteredBattlefield(true)
                end
            end)
            if not BotIsBot(id) then
                bf.playerInvited = true -- (you enter through the circle yourself, like any member)
            end
        end
    end

    return true, area
end

-- the monsters of this battlefield: the ones it must beat and the adds, else every monster of the zone in that arena
local function battleMobs(bot, battlefield)
    local ok, mobs = pcall(function()
        return battlefield:getMobs(true, true)
    end)
    if ok and type(mobs) == 'table' and #mobs > 0 then
        return mobs
    end

    local out = {}
    pcall(function()
        local area, bid = battlefield:getArea(), battlefield:getID()
        for _, mob in ipairs(bot:getZone():getMobs() or {}) do
            local mb = mob:getBattlefield()
            if mb and mb:getID() == bid and mb:getArea() == area then
                out[#out + 1] = mob
            end
        end
    end)
    return out
end

-- inside: near the monsters (the client's cutscene would carry a player there)
local function intoArena(bot, battlefield)
    local mobs = battleMobs(bot, battlefield)
    local ok = true

    local mob = ok and type(mobs) == 'table' and mobs[1] or nil
    if not mob then
        return false
    end

    local p = mob:getPos()
    local a = math.random() * 2 * math.pi
    if xi.navguard then xi.navguard.setPos(bot, p.x + 6 * math.cos(a), p.y, p.z + 6 * math.sin(a), 0, nil, p) else bot:setPos(p.x + 6 * math.cos(a), p.y, p.z + 6 * math.sin(a), 0) end
    return true
end

-- (2026-12-11) the monster to fight: never one the plan avoids; a "one monster" fight keeps to the one it engaged; then
-- the plan's kill order (the first name first); then one already on the party; then the nearest.
-- (2026-12-11 evening session: in Wings of Fury the RDM fought one Furies, the THF and WAR the other) the whole party
-- fights the leader's monster until it falls (bf: the leader's run)
local function target(bot, battlefield, plan, bf)
    plan = plan or {}
    if bf and bf.lastTarget then
        local cur = GetMobByID(bf.lastTarget)
        local okA, alive = pcall(function()
            return cur and cur:isAlive() and cur:getZoneID() == bot:getZoneID()
        end)
        if okA and alive then
            return cur
        end
    end
    local mobs = battleMobs(bot, battlefield)
    local mine = partyIds(bot)
    local avoid, rank = {}, {}
    for _, n in ipairs(plan.avoid or {}) do
        avoid[flat(n)] = true
    end

    for i, n in ipairs(plan.first or {}) do
        rank[flat(n)] = i
    end

    if plan.one and bf and bf.oneId then
        local m = GetMobByID(bf.oneId)
        if m and m:isAlive() then
            return m
        end
    end

    local best, bestScore
    local pos = bot:getPos()
    for _, mob in ipairs(mobs) do
        local name = flat(mob:getName())
        if mob:isAlive() and mob:getZoneID() == bot:getZoneID() and not avoid[name] then
            local t = mob:getTarget()
            local onUs = t and mine[t:getID()] ~= nil
            local mp = mob:getPos()
            local r = rank[name] or 99
            local score = r * 1e7 + (mp.x - pos.x) ^ 2 + (mp.z - pos.z) ^ 2 - (onUs and 10000 or 0)
            if plan.one and not onUs and bf and bf.oneId == nil and r == 99 and next(rank) ~= nil then
                score = score + 1e9 -- (one monster only: the plan's first choice, if it is there)
            end

            if not best or score < bestScore then
                best, bestScore = mob, score
            end
        end
    end

    if best and plan.one and bf then
        bf.oneId = best:getID()
    end

    return best
end

BF.target = target

-- the trip to Shami: seals for an orb
local function thinkOrb(bot, st)
    local bf = st.bf
    local t = now()
    if bot:getZoneID() ~= SHAMI.zone then
        if xi.navguard then xi.navguard.setPos(bot, SHAMI.x + rnd(-2, 2), SHAMI.y, SHAMI.z + rnd(-2, 2), 0, SHAMI.zone, { x = SHAMI.x, y = SHAMI.y, z = SHAMI.z }) else bot:setPos(SHAMI.x + rnd(-2, 2), SHAMI.y, SHAMI.z + rnd(-2, 2), 0, SHAMI.zone) end
        return 'zoning'
    end

    bf.at = bf.at or (t + rnd(8, 20)) -- (talking to her)
    if t < bf.at then
        return
    end

    local o = ORBS[bf.orb]
    if o and count(bot, o[1]) >= o[2] and bot:getFreeSlotsCount() > 0 then
        -- (one at a time: delItem only takes from one stack, and the seals may be in several)
        local ok = pcall(function()
            for _ = 1, o[2] do
                if bot:delItem(o[1], 1) == false then
                    error('seals')
                end
            end

            bot:addItem(bf.orb, 1)
        end)
        if ok then
            note(string.format('%s traded %d %s for a %s', bot:getName(), o[2], o[1] == SEAL.BEASTMEN and "Beastmen's Seals" or "Kindred's Seals", o[3]))
            if xi.bots and xi.bots.diary then
                xi.bots.diary(bot, 'finally traded my seals for a ' .. o[3]:lower())
            end
            if math.random() < 0.4 then
                BotChat(bot:getID(), 0, pick({ 'finally enough seals for a ' .. o[3]:lower() .. '!', 'got my orb, who wants to bcnm?', 'traded my seals in :)' }))
            end
        end
    end

    st.bf = nil
    st.goHome = true
end

-- (2026-12-11) below READY_PCT of its HP, or of its MP when it has any
function BF.low(m)
    local okH, hp = pcall(function()
        return m:getHPP()
    end)
    local okM, mp, maxMp = pcall(function()
        return m:getMPP(), m:getMaxMP()
    end)
    return (okH and hp < READY_PCT) or (okM and (maxMp or 0) > 0 and mp < READY_PCT)
end

-- who in the leader's party still needs rest (names with HP / MP, for the log)
function BF.tired(leader)
    local out = {}
    for _, m in pairs(partyIds(leader)) do
        if BF.low(m) then
            out[#out + 1] = string.format('%s HP %d MP %d', m:getName(), m:getHPP(), (m:getMaxMP() or 0) > 0 and m:getMPP() or 100)
        end
    end

    return out
end

function BF.think(bot, st)
    local bf = st.bf
    local t = now()
    local id = bot:getID()
    if bf.role == 'orb' then
        return thinkOrb(bot, st)
    end
    if t - bf.startedAt > RUN_LIMIT then
        pcall(function()
            if bot:getBattlefield() then
                bot:leaveBattlefield(1)
            end
        end)
        finish(bot, st, 'took too long, calling it')
        return
    end

    -- members follow the leader's run
    if bf.role == 'member' then
        local leader = GetPlayerByID(bf.leaderId)
        local lst = leader and state[bf.leaderId]
        if not leader or not lst or not lst.bf then
            if bot:getBattlefield() then
                pcall(function()
                    bot:leaveBattlefield(1)
                end)
            end

            finish(bot, st)
            return
        end

        if bf.phase == 'gather' then
            if bot:getZoneID() ~= bf.b.zone then
                if xi.navguard then xi.navguard.setPos(bot, bf.pos.x + rnd(-3, 3), bf.pos.y, bf.pos.z + rnd(-3, 3), 0, bf.b.zone, bf.pos) else bot:setPos(bf.pos.x + rnd(-3, 3), bf.pos.y, bf.pos.z + rnd(-3, 3), 0, bf.b.zone) end
                return 'zoning'
            end

            if bot:getBattlefield() then
                bf.phase = 'fight'
                intoArena(bot, bot:getBattlefield())
            end

            return
        end
    end

    if bf.phase == 'gather' then
        if bot:getZoneID() ~= bf.b.zone then
            if xi.navguard then xi.navguard.setPos(bot, bf.pos.x + rnd(-2, 2), bf.pos.y, bf.pos.z + rnd(-2, 2), 0, bf.b.zone, bf.pos) else bot:setPos(bf.pos.x + rnd(-2, 2), bf.pos.y, bf.pos.z + rnd(-2, 2), 0, bf.b.zone) end
            return 'zoning'
        end

        -- invite the members as they arrive
        local inParty = partyIds(bot)
        local here, all = 0, #bf.members
        for _, mid in ipairs(bf.members) do
            local m = GetPlayerByID(mid)
            if m and m:getZoneID() == bot:getZoneID() then
                bf.invited = bf.invited or {}
                if not inParty[mid] and t - (bf.invited[mid] or -INVITE_EVERY) >= INVITE_EVERY then
                    bf.invited[mid] = t
                    pcall(function()
                        if m:getPartySize() > 1 then
                            BotLeaveParty(mid) -- (a party of its own: it leaves it for the run)
                        end
                    end)
                    BotInvite(id, m)
                end

                if inParty[mid] then
                    here = here + 1
                end
            end
        end

        -- you joined the run: it waits for you at the circle (8 minutes at most)
        local you = bf.player and GetPlayerByID(bf.player)
        local youInParty = you and inParty[bf.player] ~= nil
        local youHere = youInParty and you:getZoneID() == bot:getZoneID()
        if youInParty and not youHere and t - bf.since < 8 * 60 then
            return
        end

        if here >= all or (t - bf.since >= GATHER_WAIT and here >= 2) or (youHere and here >= 1) then
            -- everyone rests to READY_PCT first (at most REST_WAIT; not when you are in: you call it)
            if not youInParty then
                bf.readyAt = bf.readyAt or t
                local tired = BF.tired(bot)
                if #tired > 0 and t - bf.readyAt < REST_WAIT then
                    if not bf.restNoted then
                        bf.restNoted = true
                        note(string.format('%s\'s party rests at the circle before %s: %s', bot:getName(), bf.b.name or '?',
                            table.concat(tired, ', ')))
                        BotChat(id, 4, pick({ 'rest up first, then we go', 'heal up before we go in', 'full mp first pls' }))
                    end

                    for mid, m in pairs(inParty) do
                        pcall(function()
                            if not m:isEngaged() and BF.low(m) then
                                BotHeal(mid, true)
                            end
                        end)
                    end

                    return
                end
            end

            local ok, why = enter(bot, bf)
            if not ok then
                note(string.format('%s\'s battlefield run is called off (%s): %s', bot:getName(), bf.b.name or '?', why or '?'))
                BotChat(id, 4, why == 'every arena is busy' and 'all arenas taken, lets try later' or 'cant get in, nvm')
                finish(bot, st)
                return
            end

            bf.restedFor = bf.readyAt and (t - bf.readyAt) or 0

            BotChat(id, 4, bf.playerInvited and 'orb is in! touch the circle to come in, we wait inside' or pick({ 'going in, buff up', 'orb traded, lets do this', 'entering, good luck all' }))
            bf.phase = 'fight'
            bf.since = t
            intoArena(bot, bot:getBattlefield())
        elseif t - bf.since >= GATHER_WAIT * 2 then
            local missing = {}
            for _, mid in ipairs(bf.members) do
                if not inParty[mid] then
                    local m = GetPlayerByID(mid)
                    missing[#missing + 1] = m and (m:getName() .. (m:getZoneID() == bot:getZoneID() and ' (here, not in the party)' or ' (not here)')) or ('#' .. mid .. ' (offline)')
                end
            end

            note(string.format('%s\'s battlefield run is called off (%s): %d of %d came, missing %s', bot:getName(),
                bf.b.name or '?', here + 1, all + 1, table.concat(missing, ', ')))
            BotChat(id, 4, 'not enough people, cancelling')
            finish(bot, st)
        end

        return
    end

    local battlefield = bot:getBattlefield()
    if not battlefield then
        -- out again: won (and walked out), lost, or the time ran out
        local won = bf.won
        if xi.bots and xi.bots.diary and bf.b then
            local capText = bf.b.cap > 0 and ('BCNM ' .. bf.b.cap) or 'KSNM'
            xi.bots.diary(bot, (won and 'cleared a ' or 'wiped in a ') .. capText .. ' at ' .. zoneName(bf.b.zone), won and bf.role == 'leader')
        end
        if bf.role == 'leader' then
            local capText = bf.b.cap > 0 and ('BCNM ' .. bf.b.cap) or 'KSNM'
            note(string.format('%s\'s battlefield run is over (%s %s): %s after %d min%s', bot:getName(), capText, bf.b.name or '?',
                won and 'won' or (bf.givenUp and 'given up' or 'not won'), math.floor((t - (bf.since or t)) / 60),
                bf.crate and (' | the crate: ' .. bf.crate) or ''))
            bot:setCharVar('[Bot]BCNM', bot:getCharVar('[Bot]BCNM') + (won and 1 or 0))
        end

        if bot:getZoneID() == bf.b.zone and bot:isAlive() then
            if xi.navguard then xi.navguard.setPos(bot, bf.pos.x + rnd(-3, 3), bf.pos.y, bf.pos.z + rnd(-3, 3), 0, nil, bf.pos) else bot:setPos(bf.pos.x + rnd(-3, 3), bf.pos.y, bf.pos.z + rnd(-3, 3), 0) end
        end

        finish(bot, st, won and pick({ 'gg all, thanks!', 'nice run!', 'that went well :)' }) or pick({ 'that was rough, sorry guys', 'well we tried', 'next time...' }))
        return
    end

    local status = battlefield:getStatus()
    local WON = xi.battlefield.status and xi.battlefield.status.WON or 2
    local LOST = xi.battlefield.status and xi.battlefield.status.LOST or 3
    if status == WON then
        if not bf.won then
            bf.won, bf.wonAt = true, t
            if bf.role == 'leader' then
                BotChat(id, 4, pick({ 'we did it!!', 'woo cleared', 'down! check the crate' }))
            end
        end

        -- the leader opens the Armoury Crate (the server's own loot rolls)
        if bf.role == 'leader' and not bf.opened then
            bf.opened = true
            pcall(function()
                local crateId = battlefield:getArmouryCrate()
                if (crateId or 0) == 0 and bf.b.content.armouryCrates then
                    crateId = bf.b.content.armouryCrates[battlefield:getArea()]
                end

                local crate = crateId and crateId ~= 0 and GetNPCByID(crateId)
                if crate then
                    bf.b.content:handleOpenArmouryCrate(bot, crate)
                    -- (2026-12-11) what it held, for the log (the treasure pool: the bots lot by their own rules)
                    pcall(function()
                        local names = {}
                        for _, it in ipairs(bot:getTreasurePool():getItems() or {}) do
                            local itemId = type(it) == 'table' and (it.itemId or it.id) or it
                            local item = GetItemByID and GetItemByID(itemId)
                            names[#names + 1] = item and item:getName() or ('item ' .. tostring(itemId))
                        end

                        bf.crate = #names > 0 and table.concat(names, ', ') or 'gil only'
                    end)
                end
            end)
        end

        if t - bf.wonAt >= LEAVE_AFTER then
            pcall(function()
                bot:leaveBattlefield(1)
            end)
        end

        return
    elseif status == LOST then
        return -- (the server takes them out)
    end

    -- (2026-12-11) the leader calls it off when it is lost: two or more down and no healer standing with MP
    if bf.role == 'leader' and not bf.givenUp then
        local down, healer = 0, false
        for _, m in pairs(partyIds(bot)) do
            if m:isDead() and (m:getHP() or 0) <= 0 then
                down = down + 1
            elseif HEAL[m:getMainJob()] and m:getMPP() >= 15 then
                healer = true
            end
        end

        if down >= 2 and not healer then
            bf.givenUp = true
            note(string.format('%s\'s party gives up %s: %d down and no healer with MP left (after %d min)', bot:getName(),
                bf.b.name or '?', down, math.floor((t - bf.since) / 60)))
            BotChat(id, 4, pick({ 'we cant win this, out!', 'pulling out, sorry', 'its over, leaving' }))
            for mid, m in pairs(partyIds(bot)) do
                pcall(function()
                    if m:getBattlefield() and BotIsBot(mid) then
                        m:leaveBattlefield(1)
                    end
                end)
            end

            return
        end
    end

    -- fighting
    local runOf = bf -- (a member follows its leader's choices: in a "one monster" fight, the leader's monster)
    if bf.role == 'member' then
        local lst = state[bf.leaderId]
        runOf = (lst and lst.bf) or bf
    end

    local mob = target(bot, battlefield, bf.b and bf.b.plan, runOf)
    if mob and bf.role == 'leader' and bf.lastTarget ~= mob:getID() then
        bf.lastTarget = mob:getID()
        note(string.format('%s\'s party fights %s in %s (%d min in)', bot:getName(), mob:getName(), bf.b.name or '?',
            math.floor((t - bf.since) / 60)))
    end

    if mob and hunt and hunt.fight then
        BotHeal(id, false)
        hunt.fight(bot, bf, mob)
    elseif not mob then
        bf.attacking = nil
    end
end

-- (2026-12-03, Capt. Destro: "I did the Black Dragon fight and bots were inside my instance chilling ... They were
-- strangers ... I did a call for help and they didnt even engage") A bot standing in a battlefield area with no run of
-- its own. That happens when the world is stopped while a bot party is inside (the bots come back where they stood,
-- without their run) and when a bot drops its run (BF.drop): nothing took it out of the arena, so it sat there and was
-- in the way of the next fight in that arena, yours included. True for such a bot; bots.lua then sends it home.
function BF.stray(bot, st)
    if st.bf or bot:getBattlefield() then
        return false
    end

    local zoneId = bot:getZoneID()
    for _, b in ipairs(BF.catalog()) do
        if b.zone == zoneId then
            return true
        end
    end

    return false
end

-- it joined your party (or something else took over): leave the run
function BF.drop(bot, st)
    if st.bf then
        pcall(function()
            if bot:getBattlefield() then
                bot:leaveBattlefield(1)
            end
        end)
        st.bf = nil
    end
end

function BF.describe(st)
    local bf = st.bf
    if not bf then
        return nil
    end

    if bf.role == 'orb' then
        return 'taking seals to Shami for an orb'
    end

    local capText = bf.b.cap > 0 and ('BCNM ' .. bf.b.cap) or 'KSNM'
    local where = ({ gather = 'getting the party together', fight = 'inside the battlefield' })[bf.phase] or bf.phase
    return string.format('%s at %s (%s)', capText, zoneName(bf.b.zone), where)
end

function BF.runs()
    return runs
end

-- for the tests
BF._reset = function()
    nextCheck, nextOrbCheck, catalogCache, runs = 0, 0, nil, 0
end

BF.SEALS = { SEAL.BEASTMEN, SEAL.KINDRED, 2955, 2956, 2957 } -- (kept, never sold: bots_craft.lua)

return BF
