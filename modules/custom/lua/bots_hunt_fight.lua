-----------------------------------
-- FFXI Offline: bot players out hunting, part "fight" of bots_hunt.lua.
-- The fight: party members, Raise, healing, tanking, provoke, skillchains and bursts,
-- 2-hours, the back line, rest.
--
-- bots_hunt.lua loads its parts in this order with its H table (what other files call) and P (what the
-- parts share): data, util, camps, fight, pull, think, parties. A part takes the names it uses from the
-- parts before it through P (the copies below) and hands its own on at its end. (2026-12-18: the one file
-- had reached Lua's limit of 200 locals; the code itself is as it was.)
-----------------------------------
local H, P = ...
if P == nil then
    return -- run on its own (the server's FileWatcher re-runs a file that changed): bots_hunt.lua loads it
end

local CURES = P.CURES
local CURE_BELOW = P.CURE_BELOW
local HEALERS = P.HEALERS
local MELEE_STOP = P.MELEE_STOP
local NUKERS = P.NUKERS
local NUKES = P.NUKES
local RAISE_AGAIN = P.RAISE_AGAIN
local REST_BELOW_HP = P.REST_BELOW_HP
local REST_BELOW_MP = P.REST_BELOW_MP
local REST_UNTIL_HP = P.REST_UNTIL_HP
local REST_UNTIL_MP = P.REST_UNTIL_MP
local TANK_JOBS = P.TANK_JOBS
local bestSpell = P.bestSpell
local chain = P.chain
local d2 = P.d2
local findCamp = P.findCamp
local groundPoint = P.groundPoint
local grounded = P.grounded
local isEnemy = P.isEnemy
local jobOf = P.jobOf
local mobsOf = P.mobsOf
local now = P.now
local rnd = P.rnd
local senses = P.senses
local sleeper = P.sleeper
local weaponSkills = P.weaponSkills

local state -- the brains' state table from bots.lua (H.setup, bots_hunt_util.lua, hands it to every part)
P.onSetup[#P.onSetup + 1] = function(v)
    state = v
end

-----------------------------------
-- one second of hunting (alone or in a bot party)
-----------------------------------
local function partyBots(bot)
    local list = {}
    for _, m in pairs(bot:getParty() or {}) do
        if m:getObjType() == xi.objType.PC then
            list[#list + 1] = m
        end
    end

    return list
end

-- (2026-12-04) someone alive in this bot's party, in its area, who knows a Raise (Raise, Raise II, Raise III; the MP
-- comes back with a rest)
local RAISE_IDS = { 12, 13, 140 }
local function partyCanRaise(bot)
    for _, m in ipairs(partyBots(bot)) do
        if m:getID() ~= bot:getID() and m:isAlive() and m:getZoneID() == bot:getZoneID() then
            for _, sid in ipairs(RAISE_IDS) do
                if m:hasSpell(sid) then
                    return true
                end
            end
        end
    end

    return false
end
H.partyCanRaise = partyCanRaise

-- (2026-12-04) Raise: the best one it knows and has the MP for (nil: none)
local RAISES = { 'raise_iii', 'raise_ii', 'raise' }
local function raiseSpell(bot)
    for _, name in ipairs(RAISES) do
        local sid = bestSpell(bot, { name })
        local okC, cost = pcall(function()
            return GetSpell(sid):getMPCost()
        end)
        if sid and okC and cost and cost <= bot:getMP() then
            return sid
        end
    end

    return nil
end
H.raiseSpell = raiseSpell

-- (2026-12-04: "when the bot dies, and a whitemage is present, the whitemage will raise the bot") a healer with
-- nobody to cure raises a fallen party member in its area: it walks up to the body and casts. Between fights only
-- (healTurn runs when nothing is being fought), once every RAISE_AGAIN per member while the Raise is not taken.
-- (2026-12-05: "Only in their camp the whitemage will try to raise if they have it") the party's camp (its
-- leader's), and whether a spot is in it
local RAISE_CAMP = 25 -- yalms around the camp
local function partyCamp(bot, h)
    local lead = bot:getPartySize() > 1 and bot:getPartyLeader() or nil
    local lst = lead and state and state[lead:getID()]
    return (lst and lst.hunt and lst.hunt.camp) or (h and h.camp) or nil
end

local function inCamp(bot, h, p)
    local camp = partyCamp(bot, h)
    return camp == nil or d2(p, camp) <= RAISE_CAMP * RAISE_CAMP
end

-- (2026-12-05, 16:52: a party "stuck at that spot": a Giant Bat Lv21 (night) at the camp of a party whose
-- weakest is Lv10 killed its members 7 times in 7 minutes; each came back from its Home Point to the same camp and fell
-- again) deaths are counted per camp: DEATH_LOOP of them within DEATH_WINDOW s and the camp is given up for one at least
-- DEATH_AWAY yalms off (the members on their way back from their Home Point go to the new one)
-- (2026-12-10, the 17:07 session: slow loops, two members falling every 7 minutes at one camp for 40 minutes, 15 deaths
-- and 1 kill, never 4 in 5 minutes) the window is 15 minutes
local DEATH_LOOP, DEATH_WINDOW, DEATH_AWAY = 4, 900, 150
local campDeaths = {}
local function campKey(zoneId, camp)
    return camp and string.format('%d:%d:%d', zoneId, math.floor(camp.x + 0.5), math.floor(camp.z + 0.5)) or nil
end

local function deathAtCamp(bot, h, t)
    local key = campKey(bot:getZoneID(), partyCamp(bot, h))
    if key then
        campDeaths[key] = campDeaths[key] or {}
        table.insert(campDeaths[key], t)
    end

    if H.onCampDeath then
        pcall(H.onCampDeath, bot:getZoneID(), partyCamp(bot, h), t) -- (2026-12-10: deaths per camp table spot, bots_camps.lua)
    end

    pcall(H.onWayDeath, bot, partyCamp(bot, h), t)
end

-- (2026-12-16, the 13:15 session: one Malboro Lv27 in Pashhow killed 11 bots of two Lv13-19 parties, 13 minutes apart,
-- both on their way to the same camp) a party member killed WAY_FAR+ yalms from its camp by a monster
-- WAY_OVER+ levels above it: for WAY_BLOCK s no party up to that monster's level camps within WAY_NEAR yalms of where it
-- fell (findCamp), nor at the camp it was walking to when that is a camp table spot (bots_camps.lua H.onWayBlockSpot)
H.WAY_FAR, H.WAY_OVER, H.WAY_BLOCK, H.WAY_NEAR = 60, 2, 3600, 100
H.wayDanger = H.wayDanger or {} -- [zone id] = { { x, z, lvl, untilT, name } }
function H.onWayDeath(bot, camp, t)
    local pos = bot:getPos()
    if not camp or d2(pos, camp) <= H.WAY_FAR * H.WAY_FAR then
        return
    end

    local killer = xi.bots and type(xi.bots.killerOf) == 'function' and xi.bots.killerOf(bot) or nil
    if not killer or killer:getMainLvl() < bot:getMainLvl() + H.WAY_OVER then
        return
    end

    local zoneId, kl = bot:getZoneID(), killer:getMainLvl()
    local list = H.wayDanger[zoneId] or {}
    H.wayDanger[zoneId] = list
    list[#list + 1] = { x = pos.x, z = pos.z, lvl = kl, untilT = t + H.WAY_BLOCK, name = killer:getName() }
    if H.onWayBlockSpot then
        pcall(H.onWayBlockSpot, zoneId, camp, kl, t + H.WAY_BLOCK)
    end

    print(string.format('[bots] %s fell %d yalms from its camp to %s Lv%d on its way: no party up to Lv%d camps near there for %d minutes',
        bot:getName(), math.sqrt(d2(pos, camp)), killer:getName(), kl, kl, math.floor(H.WAY_BLOCK / 60)))
end

-- the places closed to a party of `lvl` in a zone now: { { x, z, lvl, untilT, name } }
function H.wayDangerFor(zoneId, lvl, t)
    local out, list = {}, H.wayDanger[zoneId]
    if not list then
        return out
    end

    for i = #list, 1, -1 do
        local d = list[i]
        if d.untilT <= t then
            table.remove(list, i)
        elseif lvl <= d.lvl then
            out[#out + 1] = d
        end
    end

    return out
end

local function deathsAtCamp(zoneId, camp, t)
    local list, n = campDeaths[campKey(zoneId, camp) or ''] or {}, 0
    for _, at in ipairs(list) do
        if t - at <= DEATH_WINDOW then
            n = n + 1
        end
    end

    return n
end

local function raiseTurn(bot, h, sitting)
    local fallen
    for _, m in ipairs(partyBots(bot)) do
        if m:getID() ~= bot:getID() and m:isDead() and m:getZoneID() == bot:getZoneID()
                and now() >= ((h.raiseAt or {})[m:getID()] or 0) and inCamp(bot, h, m:getPos()) then
            local okR, offered = pcall(function() return m:hasRaiseTractorMenu() end)
            if not (okR and offered) then
                fallen = m
                break
            end
        end
    end

    local spell = fallen and raiseSpell(bot)
    if not spell then
        return false
    end

    local id = bot:getID()
    if d2(fallen:getPos(), bot:getPos()) > 15 * 15 then
        if sitting then
            BotHeal(id, false)
        end

        if not BotIsMoving(id) then
            local fp = fallen:getPos()
            H.moveTo(id, fp.x, fp.y, fp.z)
        end

        return true
    end

    if sitting then
        BotHeal(id, false)
        h.healBusy = now() + 2
        return true
    end

    if BotIsMoving(id) then
        BotStop(id)
    end

    h.raiseAt = h.raiseAt or {}
    h.raiseAt[fallen:getID()] = now() + RAISE_AGAIN
    BotCast(id, spell, fallen)
    h.castWait = now() + 6
    h.healBusy = now() + 2
    h.castSent = true
    print(string.format('[bots] %s raises %s', bot:getName(), fallen:getName()))
    return true
end
H.raiseTurn = raiseTurn

-- (2026-12-05: "Also add that whitemage casts poisona if the bot is poisoned") nobody to cure: a poisoned member
-- in reach gets Poisona (a poisoned bot cannot rest: each tick wakes it)
local function poisonaTurn(bot, h, sitting)
    if not (xi.effect and xi.effect.POISON) then
        return false
    end

    local spell = bestSpell(bot, { 'poisona' })
    local okC, cost = pcall(function()
        return GetSpell(spell):getMPCost()
    end)
    if not spell or not okC or not cost or cost > bot:getMP() then
        return false
    end

    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() and d2(m:getPos(), bot:getPos()) <= 20 * 20 and
            m:hasStatusEffect(xi.effect.POISON) then
            if sitting then
                BotHeal(bot:getID(), false) -- (up first: cast on the next turn)
                h.healBusy = now() + 2
                return true
            end

            BotCast(bot:getID(), spell, m)
            h.castWait = now() + 4
            h.healBusy = now() + 2
            h.castSent = true
            print(string.format('[bots] %s casts Poisona on %s', bot:getName(), m:getName()))
            return true
        end
    end

    return false
end

H.poisonaTurn = poisonaTurn

local function healTurn(bot, h)
    -- a bot that is casting (or has just started a cure) is busy: returning false here let the rest step sit it down,
    -- which interrupted the cure, so a hurt healer stood up, cast, sat, cast... forever (wildthing, 2026-11-16)
    local casting = xi.bots.isCasting and xi.bots.isCasting(bot)
    if casting then
        h.castSeen = true
    end

    if now() < (h.healBusy or 0) or casting then
        return true
    end

    -- (2026-11-23, K-Andy, Hasuko: a world party's healer in West Sarutabaruta stood up, sat down, stood up... forever)
    -- a cure that never started (refused: still sitting when it was sent, out of sight...) used to be tried again
    -- every 4 seconds, with the rest step sitting the bot down in between. Two in a row that never showed up as a
    -- cast: no cures for 30 seconds, so the party rests and the bot gets its MP and footing back.
    if h.castSent and not h.castSeen then
        h.castMissed = (h.castMissed or 0) + 1
        if h.castMissed >= 2 then
            h.castMissed = 0
            h.castWait = now() + 30
        end
    elseif h.castSent then
        h.castMissed = 0
    end
    h.castSent, h.castSeen = nil, nil

    local job = jobOf(bot)
    if not HEALERS[job] or now() < (h.castWait or 0) then
        return false
    end

    -- sitting (the party rests): only a real emergency gets it up; resting brings the rest back
    local sitting = bot:getAnimation() == 33
    -- (unified gambits) a bot the gambit engine runs cures and casts -na through its rules (also between fights, "Also
    -- out of combat"): here it only raises a fallen member at the camp, the party's job
    if bot:getGambitsEnabled() then
        return raiseTurn(bot, h, sitting)
    end

    local worst, worstHP = nil, sitting and 30 or CURE_BELOW
    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() and m:getHPP() < worstHP and d2(m:getPos(), bot:getPos()) <= 20 * 20 then
            worst, worstHP = m, m:getHPP()
        end
    end

    if not worst then
        -- (nobody to cure: a poisoned member? a fallen member to raise?)
        return poisonaTurn(bot, h, sitting) or raiseTurn(bot, h, sitting)
    end

    -- the best cure it has the MP for: with too little MP for its best one it stood up, the cast was refused, it sat
    -- down, stood up again ... (the party "resting and standing, up and down" in the Dunes, 2026-11-17)
    local spell
    for _, name in ipairs(CURES) do
        local id = bestSpell(bot, { name })
        local okC, cost = pcall(function()
            return GetSpell(id):getMPCost()
        end)
        if id and okC and cost and cost <= bot:getMP() then
            spell = id
            break
        end
    end

    if spell then
        if sitting then
            -- stand up now and cast on the next turn: a spell sent in the same moment as standing up was refused, as
            -- the bot was still resting when it arrived
            BotHeal(bot:getID(), false)
            h.healBusy = now() + 2
            return true
        end

        BotCast(bot:getID(), spell, worst)
        h.castWait = now() + 4
        h.healBusy = now() + 2   -- until the cast shows up as the bot's current action
        h.castSent = true
        return true
    end

    return false
end

-- pets of the pet jobs (bots_pets.lua)
local okPets, pets = pcall(require, 'modules/custom/lua/bots_pets')
if not okPets or type(pets) ~= 'table' then
    print('[bots] pets are off: bots_pets.lua could not be loaded: ' .. tostring(pets))
    pets = nil
end

local partyPlay -- bots_party.lua (the squad mates' job profiles), when a bot hunts in a party

function H.setParty(p)
    partyPlay = p
end

local BACK_LINE = 14 -- yalms: where a mage that does not melee stands in a party (inside casting range)

-----------------------------------
-- (2026-12-05, stage 4) teamwork: skillchains, magic bursts, 2-hours (bots_chain.lua)
-----------------------------------
-- the party's shared hunt state (its leader's), or its own when alone
local function partyHunt(bot, h)
    if bot:getPartySize() <= 1 then
        return h
    end

    local lead = bot:getPartyLeader()
    local lst = lead and state and state[lead:getID()]
    return (lst and lst.hunt) or h
end

local function staysBack(m)
    if not partyPlay or not partyPlay.stayBack then
        return false
    end

    local ok, back = pcall(partyPlay.stayBack, m)
    return ok and back == true
end

-- the weapon skill to use now (nil: none, or it holds its TP for a skillchain)
local function teamWeaponSkill(bot, h, target)
    local t = now()
    if bot:getTP() < 1000 or t < (h.wsWait or 0) then
        return nil
    end

    local list = weaponSkills(bot)
    local fallback = list[#list]
    if not fallback or not chain then
        return fallback
    end

    local lh = partyHunt(bot, h)
    local partners, any = {}, false
    for _, m in ipairs(partyBots(bot)) do
        if m:getID() ~= bot:getID() and state[m:getID()] and m:isAlive() and m:getZoneID() == bot:getZoneID() and not staysBack(m) then
            local mws = chain.wsOptions(weaponSkills(m))
            if #mws > 0 then
                any = true
                if m:getTP() >= 1000 then
                    partners[#partners + 1] = { bot = m, ws = mws }
                end
            end
        end
    end

    local ok, ws, how, formed = pcall(chain.decide, bot, target, h, lh, chain.wsOptions(list), fallback, partners, any, lh.bad == true, t)
    if not ok then
        print('[bots] skillchain choice failed: ' .. tostring(ws))
        return fallback
    end

    if ws then
        chain.used(bot, lh, t)
        if how == 'close' then
            print(string.format('[bots] %s closes a skillchain on %s: %s', bot:getName(), target:getName(), chain.name(formed)))
        end
    end

    return ws
end

-- a Black Mage / Red Mage: the nuke of a skillchain's element right after it forms
local function burstTurn(bot, h, target)
    if not chain or not NUKERS[jobOf(bot)] or bot:getMPP() < 10 or (xi.bots.isCasting and xi.bots.isCasting(bot)) then
        return false
    end

    local elements, key = chain.burst(target, h)
    if not elements then
        return false
    end

    h.mbKey = key
    local spell = bestSpell(bot, chain.nukesFor(elements))
    if not spell then
        return false
    end

    BotCast(bot:getID(), spell, target)
    h.castWait = now() + rnd(4, 8)
    print(string.format('[bots] %s magic bursts on %s (%s)', bot:getName(), target:getName(), table.concat(elements, '/')))
    return true
end

-- the party's tank: a Paladin or Ninja first, then a Warrior (TANK_JOBS), the highest level of them; nil: none here
local function partyTank(bot)
    local best, rank, lvl
    for _, m in ipairs(partyBots(bot)) do
        local r = TANK_JOBS[jobOf(m)]
        if r and m:isAlive() and m:getZoneID() == bot:getZoneID() and
            (not best or r < rank or (r == rank and m:getMainLvl() > lvl)) then
            best, rank, lvl = m, r, m:getMainLvl()
        end
    end

    return best
end

local walkSafe -- (forward: defined with the pull walks, bots_hunt_pull.lua, which hands it over here)
P.setWalkSafe = function(f)
    walkSafe = f
end

-- the camp given up after DEATH_LOOP deaths (party: nil = one of its members fell: count it)
local function deathLoopTurn(bot, h, party, t)
    if party == nil then
        deathAtCamp(bot, h, t)
        return false
    end

    -- (2026-12-05) a camp where the party keeps falling (DEATH_LOOP deaths in DEATH_WINDOW s): one well away from it
    -- (2026-12-10, the 14:21 session: a party fell 229 times at Gusgen's Skeletons: each step aside made a new camp and the
    -- count started over, and no camp 150 yalms away in that small zone) also a camp table spot blocked for its deaths;
    -- no camp far enough here: the party leaves the zone (H.noWayEscape's last step)
    local blocked = H.campBlocked and h.camp and h.zone and H.campBlocked(h.zone, h.camp)
    if h.phase ~= 'fight' and #party > 1 and h.camp and bot:getZoneID() == h.zone and (blocked or deathsAtCamp(h.zone, h.camp, t) >= DEATH_LOOP) then
        local old, n = h.camp, deathsAtCamp(h.zone, h.camp, t)
        local probe = senses and senses.probe(party)
        local lvl = math.min(bot:getMainLvl(), h.huntLvl or 99)
        local camp
        for _ = 1, 8 do
            local c = findCamp(h.zone, lvl, #party >= 3 and #party, probe, nil, nil, H.partyLevels(party, h))
            if c and d2(c, old) >= DEATH_AWAY * DEATH_AWAY then
                camp = c
                break
            end
        end

        campDeaths[campKey(h.zone, old)] = nil
        if camp then
            print(string.format("[bots] %s's party lost %d members at its camp in %d minutes: a camp elsewhere", bot:getName(), n,
                math.floor(DEATH_WINDOW / 60)))
            h.camp, h.phase, h.safeWalk, h.safeWalkAt, h.campMovedAt = camp, 'find', nil, 0, t
            BotHeal(bot:getID(), false)
            walkSafe(bot, h, camp)
            return true
        end

        h.noWayMoves = 2
        if H.noWayEscape(bot, nil, h, string.format('lost %d members at its camp in %d minutes, no camp far enough in the zone', n,
                math.floor(DEATH_WINDOW / 60))) == 'zoning' then
            return true
        end
    end

    return false
end

-- the camp watch: true when the camp moved (it walks there now)
local DANGER_EVERY = 4    -- seconds between two looks
-- levels over the party's weakest member: far too strong, by party size (solo / 2 members: 5).
-- (2026-12-05, 20:36: a party of 6 stepped away from a Goblin Bounty Hunter Lv17, its weakest Lv12, and pulled a
-- Lv18 one 6 s later: a party of 6 pulls up to 6 over (LEVEL_CAP); far too strong is one more than it would pull)
local DANGER_LEVELS = { [6] = 7, [5] = 6, [4] = 5, [3] = 5 }
local DANGER_MARGIN = 12  -- yalms beyond the monster's notice range: it is coming close
-- (2026-12-05, a party: 8 moves in 3 minutes, never at a camp) after a move the camp stays CAMP_MOVE_WAIT s, and
-- it is watched only once the party is there (a camp it is walking to is not one it is in danger at)
local CAMP_MOVE_WAIT = 90

-- (2026-12-05: "when you saw a high level monster, you tried to stay away from it in your camp or you moved
-- camp just a bit so you wouldn't aggro the monster") the first answer to a monster far too strong roaming close is a
-- step aside: a spot STEP_DIST yalms from the camp, away from it (straight away, else a little to either side), on
-- the walking map, that the camp can walk to, where that monster and any other far too strong one would not notice
-- the party. Nil when there is none: then a camp elsewhere (findCamp), as before.
-- (no new main-chunk locals here: that chunk is at Lua's 200-local limit, so it lives in H)
H.STEP_WAIT = 20 -- seconds after a step before the camp is watched again (a whole move: CAMP_MOVE_WAIT)
function H.stepAside(bot, h, threat, probe, plvl, over)
    local STEP_DIST = { 15, 20, 25, 30 }
    local STEP_TURN = { 0, 35, -35, 70, -70 } -- degrees off "straight away"
    local zone = bot:getZone()
    local camp, tp = h.camp, threat:getPos()
    local dx, dz = camp.x - tp.x, camp.z - tp.z
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.5 then
        dx, dz, len = 1, 0, 1
    end

    local base = math.atan2(dz / len, dx / len)
    -- (2026-12-05, the performance check: with no quiet spot, 20 spots x every monster of the zone took 7 ms) only the
    -- monsters that could notice a spot: within the farthest step (30) + a wide notice range (30) + DANGER_MARGIN
    local mobs = {}
    local reach = 30 + 30 + DANGER_MARGIN
    for _, m in ipairs(mobsOf(zone)) do
        if d2(m:getPos(), camp) <= reach * reach then
            mobs[#mobs + 1] = m
        end
    end

    local now = d2(camp, tp)
    for _, dist in ipairs(STEP_DIST) do
        for _, turn in ipairs(STEP_TURN) do
            local a = base + math.rad(turn)
            local q = groundPoint(zone, { x = camp.x + math.cos(a) * dist, y = camp.y, z = camp.z + math.sin(a) * dist })
            if q and d2(q, tp) > now + 100 then
                local okW, near = pcall(senses.watchers, q, mobs, probe, nil, DANGER_MARGIN)
                local quiet = okW
                for _, m in ipairs(okW and near or {}) do
                    if m:getMainLvl() >= plvl + (over or 5) or H.isNM(m) then
                        quiet = false
                        break
                    end
                end

                if quiet then
                    local okR, reach = pcall(function()
                        return zone:canReach(camp, q)
                    end)
                    if not okR or reach ~= false then
                        return { x = q.x, y = q.y, z = q.z }, dist
                    end
                end
            end
        end
    end

    return nil
end

local function campDanger(bot, h, party, t)
    if not senses or not h.camp or bot:getZoneID() ~= h.zone or t < (h.dangerAt or 0) or t < (h.campMovedAt or 0) + CAMP_MOVE_WAIT then
        return false
    end

    if d2(bot:getPos(), h.camp) > 20 * 20 then
        return false
    end

    h.dangerAt = t + DANGER_EVERY
    local probe = senses.probe(party) or bot
    local plvl = probe:getMainLvl()
    local zone = bot:getZone()
    -- (2026-12-12) night monsters far too strong about to spawn by the camp: a camp away from them, before they come
    if t >= (h.nightAt or 0) then
        h.nightAt = t + 30
        local night = H.nightRisk(bot:getZoneID(), h.camp, plvl + (DANGER_LEVELS[#party] or 5))
        if night then
            local lvlN = math.min(bot:getMainLvl(), h.huntLvl or 99)
            local campN = findCamp(bot:getZoneID(), lvlN, #party >= 3 and #party or nil, probe, nil, bot:getPos(), H.partyLevels(party, h))
            if campN and not H.nightRisk(bot:getZoneID(), campN, plvl + (DANGER_LEVELS[#party] or 5)) then
                print(string.format("[bots] %s%s moves camp before nightfall: %s spawns near it (the party's weakest is Lv%d)",
                    bot:getName(), #party > 1 and "'s party" or '', night, plvl))
                h.camp, h.phase, h.safeWalk, h.safeWalkAt, h.campMovedAt = campN, 'find', nil, 0, t
                BotHeal(bot:getID(), false)
                walkSafe(bot, h, campN)
                return true
            end

            if not h.nightNoted then
                h.nightNoted = true
                print(string.format("[bots] %s%s would move camp before nightfall (%s), but finds no camp clear of it here",
                    bot:getName(), #party > 1 and "'s party" or '', night))
            end
        end
    end

    local ok, near = pcall(senses.watchers, h.camp, mobsOf(zone), probe, nil, DANGER_MARGIN)
    if not ok then
        return false
    end

    local threat
    for _, m in ipairs(near or {}) do
        if (m:getMainLvl() >= plvl + (DANGER_LEVELS[#party] or 5) or H.isNM(m)) and (not threat or m:getMainLvl() > threat:getMainLvl()) then
            threat = m
        end
    end

    if not threat then
        return false
    end

    local step, dist = H.stepAside(bot, h, threat, probe, plvl, DANGER_LEVELS[#party] or 5)
    if step then
        print(string.format("[bots] %s%s steps its camp %d yalms away from %s Lv%d (the party's weakest is Lv%d)", bot:getName(),
            #party > 1 and "'s party" or '', dist, threat:getName(), threat:getMainLvl(), plvl))
        h.camp, h.phase, h.safeWalk, h.safeWalkAt = step, 'find', nil, 0
        h.campMovedAt, h.directTo = t - CAMP_MOVE_WAIT + H.STEP_WAIT, step
        BotHeal(bot:getID(), false)
        H.moveTo(bot:getID(), step.x, step.y, step.z)
        return true
    end

    local lvl = math.min(bot:getMainLvl(), h.huntLvl or 99)
    local camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party or nil, probe, nil, bot:getPos(), H.partyLevels(party, h))
    if not camp or d2(camp, threat:getPos()) <= d2(h.camp, threat:getPos()) then
        return false -- (nowhere better: it stays, and fights what comes)
    end

    print(string.format("[bots] %s%s moves camp: %s Lv%d roams too close (the party's weakest is Lv%d)", bot:getName(),
        #party > 1 and "'s party" or '', threat:getName(), threat:getMainLvl(), plvl))
    h.camp, h.phase, h.safeWalk, h.safeWalkAt, h.campMovedAt = camp, 'find', nil, 0, t
    BotHeal(bot:getID(), false)
    walkSafe(bot, h, camp)
    return true
end

-- (2026-12-05: "a monster 5+ levels over its weakest member roaming near its camp AND that the monster is an aggro
-- monster or can chain with the current fighting monster, it steps aside first") in a fight, a far too strong monster
-- of the fought one's link group roaming within its link range: the party steps its camp away from it (H.stepAside),
-- and the member the monster is on walks it there (dragTo), out of that one's link range. Twice a fight at most.
function H.chainWatch(bot, h, party, target, t)
    if not senses or not target or t < (h.chainAt or 0) or H.neverMoves(target) then -- (a worm cannot be dragged off)
        return false
    end

    h.chainAt = t + DANGER_EVERY
    h.chainDrags = h.chainDrags or {}
    local tid = target:getID()
    if (h.chainDrags[tid] or 0) >= 2 then
        return false
    end

    local probe = senses.probe(party) or bot
    local plvl = probe:getMainLvl()
    local mobs = mobsOf(bot:getZone())
    local function strong(list)
        local best
        for _, m in ipairs(list or {}) do
            if (m:getMainLvl() >= plvl + (DANGER_LEVELS[#party] or 5) or H.isNM(m)) and (not best or m:getMainLvl() > best:getMainLvl()) then
                best = m
            end
        end
        return best
    end

    local ok, near = pcall(senses.linkers, target, mobs, target:getPos())
    local threat = ok and strong(near)
    if not threat then
        return false
    end

    local okH, holder = pcall(function() return target:getTarget() end)
    local hs = okH and holder and state and state[holder:getID()] and state[holder:getID()].hunt
    if not hs then
        return false
    end

    local step = h.camp and H.stepAside(bot, h, threat, probe, plvl, DANGER_LEVELS[#party] or 5)
    local okS, still = pcall(senses.linkers, target, mobs, step or h.camp)
    if not step or not okS or strong(still) then
        return false -- (nowhere out of its reach close by: the fight goes on where it is)
    end

    h.chainDrags[tid] = (h.chainDrags[tid] or 0) + 1
    h.camp = step
    hs.dragTo, hs.dragUntil = step, t + 25
    print(string.format("[bots] %s%s drags %s away from %s Lv%d (it would link; the party's weakest is Lv%d)", bot:getName(),
        #party > 1 and "'s party" or '', target:getName(), threat:getName(), threat:getMainLvl(), plvl))
    return true
end

-- (2026-12-05, 20:37: a bot "still alone doing nothing standing at the same spot") a member far from its party
-- (back from its Home Point while the party moved camp twice; it only followed the leader 4 yalms, and rested
-- wherever it stood whenever the leader rested): it walks to the leader's camp. No nearer by 5 yalms in CATCH_STUCK
-- seconds (no way on the walking map): it is put at the camp, as a boxed-in party is.
-- (2026-12-28: a group in Qufim rested 320 yalms from its camp, the members that fell behind walked to that camp,
-- or were put there, alone among monsters of Lv28-29: 3 deaths) where the party is: its camp, or its leader when that one is
-- PARTY_AWAY yalms or more from the camp and not out pulling (as far as a bot alone walks to its camp first, H.SOLO_FAR).
-- Returns the place, and true when it is not the camp.
H.PARTY_AWAY = 60
function H.partyPlace(leader, lh)
    local camp = lh and lh.camp
    if not camp or not leader or lh.pullPhase or not leader:isAlive() or (lh.zone and leader:getZoneID() ~= lh.zone) then
        return camp, false
    end

    local p = leader:getPos()
    if d2(p, camp) < H.PARTY_AWAY * H.PARTY_AWAY then
        return camp, false
    end

    return { x = p.x, y = p.y, z = p.z }, true
end

-- does it leave its camp for a party that is away from it? When most of the party is there: a Black Mage resting alone at the
-- camp, one back from its Home Point. Not when most of it is here (its leader comes back, after a fight far out).
function H.leavesCamp(bot, leader, camp)
    local here, there = 0, 0
    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() then
            here = here + (d2(m:getPos(), camp) <= 20 * 20 and 1 or 0)
            there = there + (d2(m:getPos(), leader:getPos()) <= 20 * 20 and 1 or 0)
        end
    end

    return there > here
end

-- a fight of its party this far off is not one it runs to through the area's other monsters: it walks to its party first.
-- (30 yalms over HELP_FAR: the leader, who decides at HELP_FAR, and the members beside it go together or not at all)
-- Never too far for the leader: it takes only what is within HELP_FAR of it, and the fight may be met on the camp's other side
function H.farFight(bot, target)
    local leader = bot:getPartyLeader()
    if leader and leader:getID() == bot:getID() then
        return false
    end

    -- (2026-12-29: a leader fighting 145 to 155 yalms off split the members at the camp, each measured from
    -- where it stood) those at the camp measure from the camp: they go together or stay together
    local lh = leader and state and state[leader:getID()] and state[leader:getID()].hunt
    local from = lh and lh.camp and d2(bot:getPos(), lh.camp) <= 20 * 20 and lh.camp or bot:getPos()
    local reach = H.HELP_FAR + 30
    return d2(from, target:getPos()) > reach * reach
end

-- (2026-12-29) its leader walks back to the camp (h.goesHome: its own turn, bots_hunt_think.lua) and this one is at the camp
-- already: it waits there. It used to follow its leader, so it ran out to it and came back with it. A leader farther off than
-- HELP_FAR or blocked on its way (h.goesHome is empty then) is still gone to. One that sits stays seated.
H.AT_CAMP = 25 -- yalms from the camp
function H.waitsAtCamp(bot, h, leader, lh, t)
    local camp, p, lp = lh.camp, bot:getPos(), leader:getPos()
    local mine, its = d2(p, camp), d2(lp, camp)
    if
        not lh.goesHome or t - lh.goesHome > 3 or not leader:isAlive() or
        mine > H.AT_CAMP * H.AT_CAMP or mine >= its or its > H.HELP_FAR * H.HELP_FAR
    then
        h.atCamp = nil
        return false
    end

    local id = bot:getID()
    if not h.atCamp then
        h.atCamp = true
        h.catchFrom, h.catchBest, h.catchTo, h.safeWalk = nil, nil, nil, nil
        BotStop(id) -- (it was following)
    end

    local a = (id % 8) * math.pi / 4
    local slot = { x = camp.x + 2.5 * math.cos(a), y = camp.y, z = camp.z + 2.5 * math.sin(a) }
    if d2(p, slot) > 6 * 6 then
        BotHeal(id, false)
        walkSafe(bot, h, slot)
    end

    return true
end

function H.memberCatchUp(bot, h, leader, lh, t)
    local CATCH_FAR, CATCH_STUCK = 20, 45 -- (in here: the main chunk is at Lua's 200-local limit)
    local camp = lh and lh.camp
    if not camp or leader:getZoneID() ~= bot:getZoneID() then
        return false
    end

    if H.waitsAtCamp(bot, h, leader, lh, t) then
        return true
    end

    local id, p = bot:getID(), bot:getPos()
    local place, away = H.partyPlace(leader, lh)
    if away and d2(p, camp) < d2(p, leader:getPos()) and not H.leavesCamp(bot, leader, camp) then
        place, away = camp, false -- (nearer the camp, and most of the party is there)
    end

    if d2(p, leader:getPos()) <= CATCH_FAR * CATCH_FAR or (d2(p, camp) <= CATCH_FAR * CATCH_FAR and not away) then
        h.catchFrom, h.catchBest, h.catchTo = nil, nil, nil
        return false
    end

    -- (one goal until the party is 12 yalms from it: a new way is planned only then. Its place there is 2.5 yalms beside the
    -- goal, so it is never left standing more than CATCH_FAR from its party. The time without getting nearer goes on)
    if not h.catchTo or d2(h.catchTo, place) > (away and 12 * 12 or 1) then
        if h.catchTo then
            BotStop(id)
            h.safeWalk, h.catchBest = nil, math.sqrt(d2(p, place))
        end

        h.catchTo = place
    end

    camp = h.catchTo
    local d = math.sqrt(d2(p, camp))
    if not h.catchFrom or d < h.catchBest - 5 then
        h.catchFrom, h.catchBest, h.catchNudged = t, d, nil
    elseif not h.catchNudged and t - h.catchFrom >= 8 then
        h.catchNudged = true -- (2026-12-06: once, before it is put at the camp after CATCH_STUCK s)
        H.nudge(bot, 'to its camp')
    end

    local a = (id % 8) * math.pi / 4
    local slot = { x = camp.x + 2.5 * math.cos(a), y = camp.y, z = camp.z + 2.5 * math.sin(a) }
    if t - h.catchFrom >= CATCH_STUCK then
        h.catchFrom, h.catchBest, h.catchTo = nil, nil, nil
        print(string.format(away and '[bots] %s cannot get to its party, away from its camp (%d yalms off): it is put back with it'
            or "[bots] %s cannot get to its party's camp (%d yalms off): it is put back with it", bot:getName(), d))
        if away then
            camp = place -- (where the leader is now, not where the walk went)
            slot = { x = camp.x + 2.5 * math.cos(a), y = camp.y, z = camp.z + 2.5 * math.sin(a) }
        end

        local g = grounded(bot:getZone(), slot)
        if xi.navguard then xi.navguard.setPos(bot, g.x, g.y, g.z, 0, bot:getZoneID(), camp) else bot:setPos(g.x, g.y, g.z, 0, bot:getZoneID()) end
        return true
    end

    if not h.catchSaid then
        h.catchSaid = true
        print(string.format(away and '[bots] %s walks to its party, away from its camp (%d yalms off)'
            or "[bots] %s walks to its party's camp (%d yalms off)", bot:getName(), d))
    end

    BotHeal(id, false)
    walkSafe(bot, h, slot)
    return true
end

-- (2026-12-05) a job ability for a tense moment (bots_chain.lua tactic), once a second in a fight
-- (2026-12-05: "Does the bot tank always provoke when possible as soon as the ability is available?" - 16:56-17:12:
-- no: 16 s from "Provoke ready, a monster on someone else" to Provoke at the median, 44 s at 1 in 10, many never. The
-- tank only looked at its own monster (an add chewing on the healer was not its business), and Provoke kept its own
-- 30 s count from each try, also a pull's Provoke or one out of range that the server refused) the tank asks the server
-- whether Provoke is back (recast id 5), and Provokes its own monster when it is on someone else, else any monster on
-- another member within its reach (16 yalms), the one on a healer first; one asleep is left asleep
local PROVOKE_ID, PROVOKE_RECAST_ID, PROVOKE_REACH = 35, 5, 15.5
local function provokeTurn(bot, h, target, lh, t)
    local ok, ready = pcall(function()
        local war = (bot:getMainJob() == 1 and bot:getMainLvl() >= 5) or (bot:getSubJob() == 1 and (bot:getSubLvl() or 0) >= 5)
        return war and not bot:hasRecast(xi.recast.ABILITY, PROVOKE_RECAST_ID)
    end)
    if not ok or not ready then
        return false
    end

    local id, members = bot:getID(), {}
    for _, m in ipairs(partyBots(bot)) do
        members[m:getID()] = m
    end

    local function onOther(mob)
        local okT, tg = pcall(function()
            return mob:getTarget()
        end)
        return okT and tg ~= nil and tg:getID() ~= id and members[tg:getID()] ~= nil and tg or nil
    end

    local pick, pickScore
    local function consider(mob)
        local victim = mob and mob:isAlive() and onOther(mob)
        if not victim or d2(mob:getPos(), bot:getPos()) > PROVOKE_REACH * PROVOKE_REACH then
            return
        end

        if sleeper and lh and target and mob:getID() ~= target:getID() and sleeper.held(lh, mob, t) then
            return -- (asleep, or being put to sleep: left alone)
        end

        local score = (HEALERS[jobOf(victim)] and 0 or 10) + (target and mob:getID() == target:getID() and 0 or 1)
        if not pick or score < pickScore then
            pick, pickScore = mob, score
        end
    end

    consider(target)
    for _, mob in ipairs(mobsOf(bot:getZone())) do
        if isEnemy(mob) and (not target or mob:getID() ~= target:getID()) then
            consider(mob)
        end
    end

    if not pick then
        return false
    end

    BotAbility(id, PROVOKE_ID, pick)
    local victim = onOther(pick)
    print(string.format('[bots] %s uses Provoke on %s: it was on %s', bot:getName(), pick:getName(), victim and victim:getName() or 'another member'))
    return true
end

H.provokeTurn = function(...) return provokeTurn(...) end

local function tacticTurn(bot, h, target)
    if not chain or not chain.tactic or not BotAbility then
        return false
    end

    local t = now()
    if t < (h.tacticLook or 0) then
        return false
    end

    h.tacticLook = t + 1
    local lh = partyHunt(bot, h)
    local low = 0
    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() and m:getHPP() < 35 then
            low = low + 1
        end
    end

    local tank = bot:getPartySize() > 1 and partyTank(bot) or nil
    local isTank = tank ~= nil and tank:getID() == bot:getID()
    local onOther = false
    if isTank and target then
        local ok, tg = pcall(function()
            return target:getTarget()
        end)
        onOther = ok and tg ~= nil and tg:getID() ~= bot:getID() and tg:getObjType() == xi.objType.PC
    end

    if isTank and provokeTurn(bot, h, target, lh, t) then
        return true
    end

    -- (Provoke is provokeTurn's now: the tactic table does the rest)
    local ok, id, name = pcall(chain.tactic, bot, h, { low = low, isTank = isTank, onOther = false, bad = lh.bad == true }, t)
    if not ok or not id then
        return false
    end

    -- Divine Seal / Defender / Sentinel / Convert / Elemental Seal on itself; Provoke on the monster
    BotAbility(bot:getID(), id, id == 35 and target or bot)
    print(string.format('[bots] %s uses %s%s', bot:getName(), name, id == 35 and (' on ' .. target:getName() .. ': it was on another member') or ''))
    return true
end

-- its 2-hour, when the fight goes badly
local function twoHourTurn(bot, h)
    if not chain or not BotAbility then
        return false
    end

    local lh = partyHunt(bot, h)
    if lh.bad ~= true then
        return false -- (the usual case: nothing to count)
    end

    local low = 0
    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() and m:getHPP() < 40 then
            low = low + 1
        end
    end

    local t = now()
    local ok, ability = pcall(chain.twoHour, bot, h, lh.bad == true, low, t)
    if not ok or not ability then
        return false
    end

    chain.twoHourUsed(h, t)
    BotAbility(bot:getID(), ability, bot)
    print(string.format('[bots] %s uses its 2-hour: the fight goes badly', bot:getName()))
    return true
end

-- (2026-12-05: a party died to a Hill Lizard in Valkurm: "The lizard started attacking the white mage. The
-- white mage keeps moving more and more ... the party follows the lizard, and now 4 lizards and 2 sand bats are killing
-- them all") a mage at the back followed the monster at BACK_LINE: with a real player in the zone the server holds such a
-- follower exactly that far from the monster (bots.cpp reserveCombatPosition), so a monster that turned on it pushed it
-- back and back, through the other monsters, and the melee ran after. Now, as players did and as the bots in your party
-- and the squad mates do (bots.lua casterTurn): a monster on it, or within its casting reach: it stands where it is and
-- casts; farther: it walks in once, to BACK_LINE on its own line, and stops.
local CAST_REACH = 19 -- yalms: a little inside the game's 20.4 for spells
local LEASH      = 25 -- yalms from the camp a member follows a monster that is on someone else

-- (2026-12-29: Black Mages in caves stood through whole fights at full MP and cast nothing, 9 to 18 yalms from the
-- monster) where a zone has los_player_block (most caves and dungeons) the server refuses a spell through a wall
-- (magic_state.cpp), without a word to the bot. The same test as the server's: invisible walls let spells through (canSee without a flag).
function H.blind(bot, target)
    local ok, walls = pcall(function()
        return bot:canUseMisc(xi.zoneMisc.LOS_PLAYER_BLOCK)
    end)
    if not ok or walls ~= true then
        return false
    end

    local okS, seen = pcall(function()
        return bot:canSee(target)
    end)
    return okS and seen == false
end

-- a mage at the back that cannot see the party's monster: it walks toward it, around the wall, and stops at the first spot
-- it sees it from. SIGHT_AFTER s unseen first (a monster on its way in comes round the corner by itself). The way round may be
-- long, past other monsters: it ends after SIGHT_WALK s, SIGHT_FAR yalms from the monster or LEASH from its camp (a party
-- at its camp), it goes back to where it stood, and looks again SIGHT_WAIT s later (the second time in vain: a minute). A White Mage that sees who the monster is on can cure: it stays.
-- H.SIGHT_STEP = false: as before. True: it walks.
H.SIGHT_STEP = H.SIGHT_STEP ~= false
H.SIGHT_AFTER, H.SIGHT_WALK, H.SIGHT_WAIT, H.SIGHT_FAR = 2, 8, 15, CAST_REACH + 4
local function lookFailed(id, s, t)
    s.walkAt, s.tries = nil, (s.tries or 0) + 1
    s.waitTill = t + (s.tries >= 2 and 60 or H.SIGHT_WAIT)
    if BotIsMoving(id) then
        BotStop(id)
    end

    if s.from and H.moveTo(id, s.from.x, s.from.y, s.from.z) then
        s.backTill = t + H.SIGHT_WALK + 4
        return true
    end

    s.holdTill = t + H.SIGHT_WAIT -- (no way back: it stands, rather than the long way round again)
    return true
end

function H.toSight(bot, h, target, d)
    local id, t = bot:getID(), now()
    if not H.SIGHT_STEP then
        return false
    end

    local s = h.sight
    if not s or s.mob ~= target:getID() then
        if s and (s.walkAt or s.backTill) and BotIsMoving(id) then
            BotStop(id) -- (its walk was to another monster)
        end

        s = { mob = target:getID() }
        h.sight = s
    elseif t - (s.turnAt or t) > 5 then -- (an older fight with it, or a rest between: nothing of that walk counts now)
        s = { mob = s.mob, tries = t < (s.waitTill or 0) and s.tries or nil, waitTill = s.waitTill }
        h.sight = s
    end

    s.turnAt = t

    local blind = H.blind(bot, target)
    if blind and bot:getMainJob() == xi.job.WHM then
        local okV, who = pcall(function()
            return target:getTarget()
        end)
        blind = not okV or not who or H.blind(bot, who)
    end

    if s.backTill then -- on its way back
        local p = bot:getPos()
        if xi.bots.isCasting and xi.bots.isCasting(bot) then
            s.backTill = t + H.SIGHT_WALK + 4 -- (it stands while it casts: no walking time)
        end

        if t < s.backTill and BotIsMoving(id) and d2(p, s.from) > 1 and (blind or d > CAST_REACH) then
            return true
        end

        s.backTill = nil
        s.holdTill = d > CAST_REACH and t + H.SIGHT_WAIT or nil -- (it did not get back)
        if BotIsMoving(id) then
            BotStop(id)
        end
    end

    if not blind then
        s.since, s.waitTill, s.holdTill = nil, nil, nil
        if s.walkAt and d <= CAST_REACH then
            s.walkAt = nil
            if BotIsMoving(id) then
                BotStop(id)
            end
        end

        if s.walkAt and d > H.SIGHT_FAR then
            s.walkAt = nil -- (in plain view, far off: the walk in below, as before)
        end

        return s.walkAt ~= nil and BotIsMoving(id) -- (seen from a little too far: it goes on)
    end

    if s.holdTill and t < s.holdTill and d > CAST_REACH then
        return true
    end

    s.since = s.since or t
    if t - s.since < H.SIGHT_AFTER or t < (s.waitTill or 0) then
        return false
    end

    if s.walkAt then
        local out = h.camp and s.atCamp and d2(bot:getPos(), h.camp) > LEASH * LEASH
        if out or d > H.SIGHT_FAR or t - s.walkAt >= H.SIGHT_WALK then
            return lookFailed(id, s, t)
        end
    end

    if xi.bots.isCasting and xi.bots.isCasting(bot) then
        s.walkAt = s.walkAt and t -- (a cure on someone it does see: no walking time)
        return true
    end

    if not BotIsMoving(id) then
        local p = target:getPos()
        if d <= MELEE_STOP + 1 or not H.moveTo(id, p.x, p.y, p.z) then
            s.walkAt, s.waitTill = nil, t + H.SIGHT_WAIT
            return false
        end
    end

    if not s.walkAt then
        local p = bot:getPos()
        s.walkAt, s.from = t, { x = p.x, y = p.y, z = p.z }
        s.atCamp = h.camp ~= nil and d2(p, h.camp) <= LEASH * LEASH and not H.neverMoves(target) and not H.goHelp(bot, h.camp, target)
    end

    h.walkIn = nil
    return true
end

local function backLineTurn(bot, h, target)
    local id = bot:getID()
    local onMe = false
    pcall(function()
        local t = target:getTarget()
        onMe = t ~= nil and t:getID() == id
    end)
    if not onMe and type(BotFoesOn) == 'function' then
        local ok, n = pcall(BotFoesOn, id)
        onMe = ok and type(n) == 'number' and n > 0
    end

    local d = math.sqrt(d2(target:getPos(), bot:getPos()))
    -- (2026-12-28) the melee members' leash is the mages' too: one at the camp does not walk out to a monster LEASH yalms
    -- or more from it, on someone else (a Red Mage went 72 yalms out to its puller alone, and fell there)
    local leashed = not onMe and bot:getPartySize() > 1 and h.camp and not h.pullPhase and not H.neverMoves(target)
        and d2(target:getPos(), h.camp) > LEASH * LEASH and d2(bot:getPos(), h.camp) <= LEASH * LEASH
        and not H.goHelp(bot, h.camp, target)
    if not onMe and not leashed and (d <= CAST_REACH or (h.sight and (h.sight.walkAt or h.sight.backTill or h.sight.holdTill))) and H.toSight(bot, h, target, d) then
        return
    end

    if h.sight then
        h.sight.walkAt, h.sight.backTill, h.sight.holdTill = nil, nil, nil -- (on it, held at the camp, or done)
    end

    if onMe or d <= CAST_REACH then
        if BotIsMoving(id) and (onMe or not h.walkIn or d <= BACK_LINE + 1) then
            BotStop(id) -- (also ends a follow of the monster left from before)
        end

        if not BotIsMoving(id) then
            h.walkIn = nil
        end

        return
    end

    if leashed then
        if BotIsMoving(id) then
            BotStop(id)
        end

        h.walkIn = nil
        return
    end

    if not BotIsMoving(id) then
        local tp, bp = target:getPos(), bot:getPos()
        local k = BACK_LINE / math.max(d, 0.1)
        h.walkIn = H.moveTo(id, tp.x + (bp.x - tp.x) * k, tp.y, tp.z + (bp.z - tp.z) * k) or nil
        if not h.walkIn then
            BotFollow(id, target, BACK_LINE) -- (no way along its own line: as before)
        end
    end
end

H.backLineTurn = function(...) return backLineTurn(...) end

-- (2026-12-27, the 13:15 session: a Land Worm 43 yalms from the camp took 9 minutes, the Monk, Warrior and Thief stood at
-- the camp all along) a monster that never moves (base speed 0 in data/ecosystems.yaml: worms, mimics) cannot be brought to
-- the camp, and nobody runs after it: the leash is not for it. The base speed, not the speed of now: a bound monster has 0 too
function H.neverMoves(target)
    local ok, speed = pcall(function()
        return target:getBaseSpeed()
    end)
    return ok and speed == 0
end

-- (2026-12-28, the 14:38 session: a Black Mage did nothing at all in 1 party fight of 10, 103 of the 112 times with 40 to
-- 59 pct of its MP) it nukes down to a floor (bots_gambit_library.lua L.NUKE_MIN_MPP) and the party rests only when someone is
-- under 40: between the two it stood there, fight after fight. Now it sits down and gets its MP back, in the fight and
-- between two, until H.MAGE_REST_UNTIL. Not its party's leader; not with a monster on it, in a fight that goes badly, or
-- away from its party. Resting, the engine still runs its "wake to act" rules (magic burst, emergency Cure): it stands up for
-- those. A character cannot rest while engaged: it lets go of the monster first.
H.MAGE_REST_UNTIL, H.MAGE_REST_NEAR = 75, 20
function H.mageRest(bot, h, leader, lh)
    if bot:getMainJob() ~= 4 or bot:getPartySize() < 2 or not bot:getGambitsEnabled() then
        h.mpRest = nil
        return false
    end

    local okL, lib = pcall(require, 'modules/custom/lua/bots_gambit_library')
    local floor = okL and type(lib) == 'table' and lib.ENABLED and tonumber(lib.NUKE_MIN_MPP) or nil
    local mpp = bot:getMPP()
    if not floor or mpp >= H.MAGE_REST_UNTIL then
        h.mpRest = nil
    elseif mpp < floor then
        h.mpRest = true
    end

    if not h.mpRest or (lh and lh.bad) then
        return false
    end

    local p, near = bot:getPos(), H.MAGE_REST_NEAR * H.MAGE_REST_NEAR
    if d2(p, leader:getPos()) > near and not (lh and lh.camp and d2(p, lh.camp) <= near) then
        return false
    end

    local okF, n = pcall(function()
        return BotFoesOn(bot:getID())
    end)
    return not (okF and type(n) == 'number' and n > 0)
end

function H.mageRestTurn(bot, h)
    local id = bot:getID()
    if xi.bots.isCasting and xi.bots.isCasting(bot) then
        return
    end

    h.attacking, h.sight = nil, nil
    if BotIsMoving(id) then
        BotStop(id)
    end

    if bot:isEngaged() then
        BotAttackOff(id) -- (it sits down on the next turn)
    else
        BotHeal(id, true)
    end
end

-- (2026-12-28, Alder in Qufim: its puller fell 98 yalms from the camp, the monster turned on it, and it fought alone for 3
-- minutes, 72 yalms out, while its party rested: the party sees a monster on a member up to 50 yalms from its camp) a
-- member (not the leader) with a monster on it, far from the camp the others are at: it runs there with the monster, and
-- the party, on its way out to it (H.goHelp), takes it. FALL_STUCK s on one spot: it fights where it stands. True: it is on its way.
H.FALL_STUCK, H.FALL_HOME = 8, 8 -- seconds on one spot; yalms from the camp where it turns and fights
H.RUN_MAX = 90 -- seconds: no run home (H.fallBack, a puller's) is longer

-- (2026-12-28, a player: "a bot that is getting attacked, the party goes and helps, which is what would happen with real
-- players") the party leaves its camp for a member attacked out there. A puller on its way home is met only when its pull
-- goes badly: under HELP_HP, two monsters on it, or HELP_LATE s on the way (else the fight stays at the camp).
H.HELP_FAR, H.HELP_HP, H.HELP_LATE, H.HELP_OVER = 120, 60, 20, 6 -- yalms from the camp; %; seconds; levels over the weakest
function H.tooStrong(bot, mob)
    local weakest = senses and senses.probe(partyBots(bot)) or bot
    return mob:getMainLvl() > weakest:getMainLvl() + H.HELP_OVER
end

-- a puller with its monster on it needs its party out there: hurt, two monsters on it, or HELP_LATE s on its way home
function H.pullGoesBadly(puller, h)
    return puller:getHPP() < H.HELP_HP or BotFoesOn(puller:getID()) > 1 or
        (h.pullPhase == 'back' and now() - (h.homeFrom or now()) >= H.HELP_LATE)
end

-- does the party go out to `target` (a monster on one of its members, far from the camp)?
function H.goHelp(bot, camp, target)
    local ok, yes = pcall(function()
        local v = target:getTarget()
        if not v or not camp or v:getID() == bot:getID() or not v:isAlive() or v:getZoneID() ~= bot:getZoneID() then
            return false
        end

        local mine = false
        for _, m in ipairs(partyBots(bot)) do
            mine = mine or m:getID() == v:getID()
        end

        -- (a party away from its camp helps around its leader; there, one beside it needs help too: no camp to hold)
        local leader = bot:getPartyLeader()
        local _, away = H.partyPlace(leader, leader and state and state[leader:getID()] and state[leader:getID()].hunt)
        local far = d2(v:getPos(), camp)
        local reach = H.HELP_FAR * H.HELP_FAR
        if not mine or (far <= LEASH * LEASH and not away) or H.farFight(bot, target) or H.tooStrong(bot, target) then
            return false
        end

        -- (from the camp or from the leader, as the leader's own look for attackers does: partyThreat)
        if far > reach and not (leader and leader:isAlive() and d2(v:getPos(), leader:getPos()) <= reach) then
            return false
        end

        local vh = state and state[v:getID()] and state[v:getID()].hunt
        if vh and vh.pullPhase then
            return H.pullGoesBadly(v, vh)
        end

        return true
    end)
    return ok and yes == true
end

-- the others came out to it (two of them, or all there are): it stops running and they fight there
function H.helpMet(bot, camp)
    if d2(bot:getPos(), camp) <= LEASH * LEASH then
        return false
    end

    local near, all = 0, 0
    for _, m in ipairs(partyBots(bot)) do
        if m:getID() ~= bot:getID() and m:isAlive() and m:getZoneID() == bot:getZoneID() then
            all = all + 1
            near = near + (d2(m:getPos(), bot:getPos()) <= 12 * 12 and 1 or 0)
        end
    end

    return all > 0 and near >= math.min(2, all)
end

-- a run home is over: help came, FALL_STUCK s on one spot (no way), or RUN_MAX s in all. Not by the distance to the camp:
-- the way around a cliff leads away from it first.
function H.runEnds(bot, h, camp, t)
    local p = bot:getPos()
    if not h.homeAt or d2(p, h.homeAt) >= 2 * 2 then
        h.homeAt, h.homeMoved = { x = p.x, y = p.y, z = p.z }, t
    end

    -- (2026-12-28, the 17:33 session: half the pulls were fought where they landed, 1 in 11 before) the members trail their
    -- puller on its way out: near it is not "they came to help" while its pull goes well, it brings the monster home
    if (not h.pullPhase or H.pullGoesBadly(bot, h)) and H.helpMet(bot, camp) then
        return 'met'
    end

    return (t - h.homeMoved >= H.FALL_STUCK or t - h.homeFrom >= H.RUN_MAX) and 'stuck' or nil
end

-- (2026-12-29: a Thief Lv12 on its way to its new party ran 390 yalms from a goblin Lv10, a Red Mage 587 from one Lv19) too far
-- off for its party to come (HELP_FAR), it fights what it would fight alone: one monster, no notorious one, within its own
-- /check (H.soloCheckCap), while it goes well: HELP_HP pct or more, more of its HP left than the monster has, or (a
-- fight half won was dropped for a run of 390 yalms, the worst of both) on its way to win at the pace so far. The monster lost
-- nothing for ALONE_STALL s: they cannot get at each other (a ledge, water), it runs
H.ALONE_STALL = 25
function H.fightsAlone(bot, h, target, d, t)
    if d <= H.HELP_FAR or BotFoesOn(bot:getID()) > 1 then
        h.alone = nil
        return false
    end

    local ok, yes = pcall(function()
        return not H.isNM(target) and bot:checkDifficulty(target) <= H.soloCheckCap(bot)
    end)
    if not ok or yes ~= true then
        return false
    end

    local mine, its = bot:getHPP(), target:getHPP()
    local a = h.alone
    if not a or a.id ~= target:getID() or t - a.seen > 10 then
        a = { id = target:getID(), mine = mine, its = its, low = its, lowAt = t }
        h.alone = a
    end

    a.seen = t
    if its < a.low then
        a.lowAt = t
    elseif t - a.lowAt >= H.ALONE_STALL then
        return false
    end

    a.low = its -- (what it had at the last look: one that heals itself still loses HP after that)

    return mine >= H.HELP_HP or mine > its or mine * (a.its - its) > its * (a.mine - mine)
end

function H.fallBack(bot, h, target)
    local id, t = bot:getID(), now()
    local leader = bot:getPartySize() > 1 and bot:getPartyLeader() or nil
    local lst = leader and leader:getID() ~= id and state and state[leader:getID()] or nil
    local camp = lst and lst.hunt and H.partyPlace(leader, lst.hunt) or nil -- (its camp, or its leader when away from it)
    local okT, onMe = pcall(function()
        local tg = target:getTarget()
        return tg ~= nil and tg:getID() == id
    end)
    local d = camp and math.sqrt(d2(bot:getPos(), camp)) or 0
    if
        not camp or bot:getZoneID() ~= lst.hunt.zone or not (okT and onMe) or H.neverMoves(target) or
        d <= (h.fallFrom and H.FALL_HOME or LEASH) or H.holdsAlone(bot, lst.hunt.camp, target)
    then
        if h.fallFrom then
            h.fallFrom = nil
            BotStop(id)
        end

        return false
    end

    if h.fallNoWay == target:getID() then
        return false
    end

    -- (at its camp it stays and fights: its puller, out there with the party, comes back to it. Not when the party is too far
    -- off to come: then it runs to it, as from anywhere else)
    if not h.fallFrom and d <= H.HELP_FAR and d2(bot:getPos(), lst.hunt.camp) <= LEASH * LEASH then
        return false
    end

    if not h.fallFrom then
        -- the others are at the camp, not out here with it (a party on its way, all of it in this fight: it stays)
        local home, here = 0, 0
        for _, m in ipairs(partyBots(bot)) do
            if m:getID() ~= id and m:isAlive() and m:getZoneID() == bot:getZoneID() then
                if d2(m:getPos(), camp) <= LEASH * LEASH then
                    home = home + 1
                elseif d2(m:getPos(), bot:getPos()) <= 20 * 20 then
                    here = here + 1
                end
            end
        end

        if home == 0 or home < here or H.tooStrong(bot, target) or H.fightsAlone(bot, h, target, d, t) then -- (one it cannot beat is not brought to the party)
            return false
        end

        h.fallFrom, h.homeFrom, h.homeAt, h.fallTo = t, t, nil, camp
        print(string.format("[bots] %s runs back to its party's camp with %s on it (%d yalms off)", bot:getName(), target:getName(), d))
        BotStop(id)
    end

    local ends = H.runEnds(bot, h, camp, t)
    if ends then
        h.fallFrom, h.fallNoWay = nil, target:getID()
        print(string.format(ends == 'met' and "[bots] %s is met by its party %d yalms from its camp: they fight there"
            or "[bots] %s cannot get back to its party's camp (%d yalms off): it fights where it stands", bot:getName(), d))
        BotStop(id)
        return false
    end

    if xi.bots.isCasting and xi.bots.isCasting(bot) then
        return true -- (a cure on its way: it lands first)
    end

    BotHeal(id, false)
    if bot:isEngaged() then
        BotAttackOff(id) -- (engaged, the gambit engine goes on casting at the monster)
    end

    h.attacking = nil
    if not h.fallTo or d2(h.fallTo, camp) > 12 * 12 then
        h.fallTo = camp -- (the party moved, or is back at its camp: it runs there now)
        BotStop(id)
    end

    if not BotIsMoving(id) then
        local a = (id % 8) * math.pi / 4
        H.moveTo(id, camp.x + 2.5 * math.cos(a), camp.y, camp.z + 2.5 * math.sin(a))
    end

    return true
end

-- Between camps the leader checks for attackers around itself. A follower
-- already beside it can assist there without pulling anyone away from camp.
local function besideAttackedLeader(bot, h, target)
    if h.phase ~= 'member' or d2(bot:getPos(), h.camp) <= LEASH * LEASH then
        return false
    end

    local leader = bot:getPartyLeader()
    local victim = target:getTarget()
    if not leader or not victim or victim:getID() ~= leader:getID() or leader:getZoneID() ~= bot:getZoneID() then
        return false
    end

    local entry = state and state[leader:getID()]
    local hunt = entry and entry.hunt
    return hunt and hunt.leaderOf and hunt.phase == 'fight' and not hunt.pullPhase and
        hunt.target == target:getID() and d2(leader:getPos(), h.camp) > 30 * 30 and
        d2(bot:getPos(), target:getPos()) <= P.PULL_IN * P.PULL_IN and
        d2(leader:getPos(), target:getPos()) <= P.PULL_IN * P.PULL_IN
end

local function fightTurn(bot, h, target)
    local id = bot:getID()
    if H.fallBack(bot, h, target) then
        return
    end

    -- (2026-12-05) H.chainWatch: the monster is on it, a linking one close: it walks it to the new spot first
    if h.dragTo then
        local okT, onMe = pcall(function()
            local tg = target:getTarget()
            return tg ~= nil and tg:getID() == id
        end)
        if now() > (h.dragUntil or 0) or not (okT and onMe) or d2(bot:getPos(), h.dragTo) <= 2 * 2 then
            h.dragTo, h.dragSent = nil, nil
        else
            if h.dragSent ~= h.dragTo or not BotIsMoving(id) then
                h.dragSent = h.dragTo
                H.moveTo(id, h.dragTo.x, h.dragTo.y, h.dragTo.z)
            end

            return
        end
    end

    local inParty = bot:getPartySize() > 1
    -- in a party a WHM / BLM / BRD / SMN stays back and casts, as it does in your party (it used to run into melee)
    local back = inParty and partyPlay and partyPlay.stayBack(bot) or false
    if back then
        -- (2026-12-16, the 14:42 session: Black Mages in bot parties never nuked - a Lv17 one stood a whole hour at full MP
        -- and cast nothing) one that
        -- stays back engages too, as it does in your party and as a squad mate does (bots.lua: "a mage that does not melee
        -- engages too ... the gambit engine runs its fight rules, with the monster as its target, only while it is engaged"):
        -- not engaged, the engine ran only its support rules (cures, -na), never a nuke, Dia or Paralyze. It keeps its place
        -- at the back (backLineTurn) and does not melee.
        -- The shared attack (xi.bots.attackTurn) is used when the server has it, as for the bots that melee.
        if partyPlay and partyPlay.ENGINE and bot:getGambitsEnabled() then
            if xi.bots.attackTurn then
                xi.bots.attackTurn(bot, h, target)
            elseif not (xi.bots.isCasting and xi.bots.isCasting(bot)) and
                (h.attacking ~= target:getID() or (not bot:isEngaged() and now() >= (h.attackAt or 0))) then
                h.attackAt = now() + 3
                h.attacking = BotAttack(id, target) and target:getID() or nil
            end
        end

        backLineTurn(bot, h, target)
    else
        -- the attack is sent again (every 3 s) until the server really has the bot engaged: a refused packet
        -- (it was resting, stunned, asleep ...) used to leave it next to the monster doing nothing for the whole fight
        xi.bots.attackTurn(bot, h, target)

        -- (2026-12-05: "when the tank loses enmity and while waiting for provoke to recharge, other members don't
        -- move at all and stay within their camp") a monster LEASH yalms or more from the camp, on someone else: the
        -- member holds the camp instead of running after it (no chase through the other monsters). On it: it fights.
        local leashed = false
        if inParty and h.camp and not h.pullPhase and d2(target:getPos(), h.camp) > LEASH * LEASH and not H.neverMoves(target) then
            local okT, onMe = pcall(function()
                local t = target:getTarget()
                return t ~= nil and t:getID() == id
            end)
            -- (a member out there gets help; between camps, one beside its attacked leader too)
            leashed = not (okT and onMe) and not H.goHelp(bot, h.camp, target) and not besideAttackedLeader(bot, h, target)
        end

        if leashed then
            if BotIsMoving(id) then
                BotStop(id)
            end
        elseif not (xi.bots.thiefTurn and xi.bots.thiefTurn(bot, target)) then
            BotFollow(id, target, MELEE_STOP)
        end
    end

    -- the server only lets a character swing at, weapon skill or cast on something it faces
    if not BotIsMoving(id) then
        pcall(function()
            bot:lookAt(target:getPos())
        end)
    end

    -- a pet job: its pet is out and goes for the same monster (wyvern, jug pet, avatar + Blood Pact, automaton)
    if pets then
        pcall(pets.fight, bot, h, target)
    end

    -- (2026-12-05, stage 4) a skillchain just formed: a mage bursts it; the fight goes badly: its 2-hour; a tense
    -- moment: Divine Seal, Provoke by the tank, Defender, Sentinel, Convert, Elemental Seal
    -- (unified gambits) a bot the gambit engine runs bursts through its rules ("Magic burst"): only the party's tactics
    -- (2-hours, Provoke by the tank, Defender, Sentinel ...) stay here, as abilities a recast keeps from doubling
    local engineOn = bot:getGambitsEnabled()
    if
        (not engineOn and burstTurn(bot, h, target)) or twoHourTurn(bot, h) or tacticTurn(bot, h, target)
    then
        return
    end

    -- its job abilities and spells, from the same job profiles the squad mates use. (This used to run only in a
    -- party: a bot hunting alone never used Berserk, Boost, Provoke, its buffs ... at all.)
    -- (unified gambits) a bot hunting alone runs the gambit engine too, as its own leader (P.ENGINE_SOLO = false: the
    -- old Lua job profile, as before)
    local soloLeader = (partyPlay and partyPlay.ENGINE_SOLO ~= false) and bot or nil
    if
        partyPlay and partyPlay.act(bot, h, inParty and bot:getPartyLeader() or soloLeader, target)
    then
        return
    end

    if healTurn(bot, h) then
        return
    end

    -- (2026-12-05, stage 4) with a party: open or close a skillchain, or hold its TP for one
    local ws = (not back) and teamWeaponSkill(bot, h, target) or nil
    if ws then
        BotWeaponSkill(id, ws, target)
        h.wsWait = now() + 5
        return
    end

    -- a mage nukes now and then (not every chance: MP for cures and the next fight)
    if NUKERS[jobOf(bot)] and now() >= (h.castWait or 0) and bot:getMPP() >= 45 and math.random() < 0.35 then
        local spell = bestSpell(bot, NUKES)
        if spell then
            BotCast(id, spell, target)
            h.castWait = now() + rnd(8, 14)
        end
    end
end

-- a monster attacking this bot (it has to fight back, even when resting)
local function attacker(bot, zone)
    for _, mob in ipairs(mobsOf(zone)) do
        local ok, t = pcall(function()
            return mob:isEngaged() and mob:getTarget()
        end)
        if ok and t and t:getID() == bot:getID() and mob:isAlive() then
            return mob
        end
    end

    return nil
end

-- (2026-12-05: "a goblin aggroed them and they still went to pull a bat") the party's fight: a monster on any
-- member of the party (or a member's pet), not only on this bot. The leader looks once every THREAT_EVERY seconds (or at
-- once when it is hurt) and keeps the answer in its hunt state, where the members read it: one look per party, not one
-- per bot. SquadPartyFoes (squad.cpp, the squad camp's own rule) does it in one call; without it, one pass over the
-- area's monsters (cached for 3 s by mobsOf). Returns the monster, nearest to `anchor` first, or nil.
local THREAT_EVERY = 2
-- (2026-12-05: "while they walk towards their camp place, if they pull even one aggro monster, they will try to fight
-- it if it's in their level range, maybe max 6-7 levels higher, and if the monster is too high, they keep walking
-- towards the camp, sacrificing one member that will have to come back") on its way to its camp (the leader 20+ yalms
-- from it), a monster more than TRAVEL_FIGHT levels over the weakest member is not the party's fight: the member it is on
-- fights it alone, the others walk on. (On the leader: the party fights, it follows its leader.)
local TRAVEL_FIGHT = 6
local function passBy(leader, lh, mob)
    if not lh or not lh.camp or not mob or lh.phase == 'fight' or d2(leader:getPos(), lh.camp) <= 20 * 20 then
        return false
    end

    local ok, onLeader = pcall(function()
        local t = mob:getTarget()
        return t ~= nil and t:getID() == leader:getID()
    end)
    if ok and onLeader then
        return false
    end

    local weakest = senses and senses.probe(partyBots(leader)) or leader
    return mob:getMainLvl() > weakest:getMainLvl() + TRAVEL_FIGHT
end

H.passBy = passBy

-- (2026-12-30) on the road a monster no party of theirs can beat (12 of 13 such fights with one 8+ levels over the
-- strongest, or 6+ for three or fewer, left them all dead) takes one of them, not all: whoever it is on fights it, the leader
-- too, the others get LEAVE_FAR yalms away from it and wait there. The fallen one comes back from its Home Point as before.
-- Bot parties only, more than LEAVE_CAMP yalms from their camp. LEAVE_FAR = false: off (they fight beside their leader).
if H.LEAVE_FAR == nil then
    H.LEAVE_FAR = 45
end

H.LEAVE_OVER, H.LEAVE_SMALL, H.LEAVE_CAMP, H.LEAVE_STEP = 8, 6, 50, 20
H.LEAVE_MAX = 120 -- s: no longer than this away from one monster
function H.hopeless(bot, foe)
    local party = partyBots(bot)
    local top, n = 0, 0
    for _, m in ipairs(party) do
        top, n = math.max(top, m:getMainLvl()), n + 1
    end

    return n > 1 and foe:getMainLvl() >= top + (n <= 3 and H.LEAVE_SMALL or H.LEAVE_OVER) and H.allBots(bot)
end

-- the one such a monster is on, on the road: it does not run to the others with it
function H.holdsAlone(bot, camp, foe)
    return H.LEAVE_FAR and camp and d2(bot:getPos(), camp) > H.LEAVE_CAMP * H.LEAVE_CAMP and H.hopeless(bot, foe) or false
end

-- true: `foe` is such a monster, on another of the party; this one keeps away from it (its whole turn). No foe seen: the one
-- it keeps away from already (it is out of the leader's sight at LEAVE_FAR yalms, and still there)
function H.leaveIt(bot, h, camp, foe, t)
    foe = foe or (h.leftIt and GetMobByID(h.leftIt)) or nil
    if not foe then
        return false
    end

    local id, on = bot:getID(), foe:getTarget()
    if
        not H.LEAVE_FAR or not foe:isAlive() or foe:getZoneID() ~= bot:getZoneID() or not on or on:getID() == id or
        not camp or (d2(bot:getPos(), camp) <= H.LEAVE_CAMP * H.LEAVE_CAMP and
            -- (2026-12-31: keeping away took it over that line, back it went, and away again: 148 times in 100 s. Once it keeps away it
            -- does so at the camp too, unless the monster itself is there)
            (h.leftIt ~= foe:getID() or d2(foe:getPos(), camp) <= H.LEAVE_CAMP * H.LEAVE_CAMP)) or
        not H.oursFight(partyBots(bot), foe) or not H.hopeless(bot, foe)
    then
        h.leftIt = nil
        return false
    end

    if h.leftIt ~= foe:getID() then
        h.leftIt, h.leftAt = foe:getID(), t
        print(string.format('[bots] %s keeps away from %s Lv%d: %s holds it, the party cannot beat it', bot:getName(), foe:getName(),
            foe:getMainLvl(), on:getName()))
        BotStop(id)
        if partyPlay and partyPlay.engineStop then
            pcall(partyPlay.engineStop, bot) -- (no cures from its rules: they would turn the monster on it; on again in its next fight)
        end
    end

    if t - h.leftAt > H.LEAVE_MAX then
        return false
    end

    if bot:isEngaged() then
        BotAttackOff(id)
    end

    h.attacking = nil
    BotHeal(id, false)
    local pos, fp = bot:getPos(), foe:getPos()
    local gap = math.sqrt(d2(pos, fp))
    if gap >= H.LEAVE_FAR or BotIsMoving(id) then
        return true
    end

    -- straight away from it, else more and more to a side
    local zone, mobs = bot:getZone(), mobsOf(bot:getZone())
    local base = gap > 0.1 and math.atan2(pos.z - fp.z, pos.x - fp.x) or 0
    for _, turn in ipairs({ 0, 0.6, -0.6, 1.2, -1.2 }) do
        local p = grounded(zone, { x = pos.x + H.LEAVE_STEP * math.cos(base + turn), y = pos.y, z = pos.z + H.LEAVE_STEP * math.sin(base + turn) })
        local okN, there = pcall(function()
            return zone:isNavigablePoint(p) and zone:canReach(pos, p)
        end)
        local okW, others = pcall(senses.watchers, p, mobs, bot)
        if okN and there and not (okW and #others > 0) then
            H.moveTo(id, p.x, p.y, p.z)
            return true
        end
    end

    return true
end

local function partyThreat(bot, h, t, anchor)
    local THREAT_REACH = 50 -- yalms around the camp: as far as a puller goes out (CAMP_RADIUS) and a bit (in here: the
                            -- main chunk is at Lua's 200-local limit)
    if t < (h.threatAt or 0) then
        local m = h.threatId and GetMobByID(h.threatId) or nil
        return (m and m:isAlive()) and m or nil
    end

    h.threatAt, h.threatId = t + THREAT_EVERY, nil
    local a = anchor or bot:getPos()
    local mob
    local f = rawget(_G, 'SquadPartyFoes')
    if type(f) == 'function' then
        local ok, n, _, targ = pcall(f, bot, a.x, a.y or 0, a.z, THREAT_REACH)
        if ok and type(n) == 'number' and n > 0 and type(targ) == 'number' and targ > 0 then
            mob = xi.bots.mobByTargid(bot, targ)
        end
    else
        local ids = {}
        for _, m in pairs(bot:getParty() or {}) do
            ids[m:getID()] = true
        end

        local bestD
        for _, m in ipairs(mobsOf(bot:getZone())) do
            local ok, tg = pcall(function()
                return m:isEngaged() and m:getTarget()
            end)
            if ok and tg and ids[tg:getID()] and m:isAlive() and isEnemy(m) then
                local d = d2(m:getPos(), a)
                if d <= THREAT_REACH * THREAT_REACH and (not bestD or d < bestD) then
                    mob, bestD = m, d
                end
            end
        end
    end

    -- (2026-12-28) nothing near the camp: a member attacked farther off (up to HELP_FAR), the party goes there (H.goHelp)
    if not mob and type(BotFoesOn) == 'function' then
        for _, m in ipairs(partyBots(bot)) do
            local ok, n = pcall(BotFoesOn, m:getID())
            if ok and n and n > 0 and m:isAlive() and m:getZoneID() == bot:getZoneID() and d2(m:getPos(), a) <= H.HELP_FAR * H.HELP_FAR then
                local foe = attacker(m, bot:getZone())
                if foe and not H.tooStrong(bot, foe) then
                    mob = foe
                    break
                end
            end
        end
    end

    if mob and mob:isAlive() then
        h.threatId = mob:getID()
        return mob
    end

    return nil
end

-- (2026-12-29: one attacked at the camp while the leader rested more than 120 yalms off, and those beside it
-- stood by: only the leader looks for what attacks the party) a member at the camp, too far from its leader for that look, looks
-- itself, as often as the leader does. Only at the camp: on the road it walks on to its party (there it would stand on its leash
-- beside the fight, or take one far too strong)
function H.lookAround(bot, h, leader, t)
    local lh = state and state[leader:getID()] and state[leader:getID()].hunt
    local p = bot:getPos()
    if not lh or not lh.camp or d2(p, leader:getPos()) <= H.HELP_FAR * H.HELP_FAR then
        return nil
    end

    -- (one that set out from the camp to help goes on: it would turn round at 20 yalms, see the fight again, and so on)
    local going = h.helpAt and t - h.helpAt <= 3
    if d2(p, lh.camp) > 20 * 20 and not going then
        return nil
    end

    local mob = partyThreat(bot, h, t, lh.camp)
    h.helpAt = mob and t or nil
    return mob
end

-- a monster on this bot itself. BotFoesOn (bots.cpp) counts them cheaply; the pass over the area's monsters that finds
-- which one only runs when there is one. (A party member used to make that pass every second, fight or no fight.)
local function foeOn(bot, zone)
    if type(BotFoesOn) == 'function' then
        local ok, n = pcall(BotFoesOn, bot:getID())
        if ok and n == 0 then
            return nil
        end
    end

    return attacker(bot, zone)
end

-- (2026-12-31: those that kept away from a monster nobody can beat stood by while another one fell upon a member beside them, the
-- Black Mage fell every time) while the party keeps away: a monster it can fight on one of those near this bot, or nil. Not one
-- close to the monster they keep away from. bad: that monster, when this bot does not keep away from it yet
H.ADD_HELP, H.ADD_CLEAR = 40, 20
function H.addOnOthers(bot, h, bad)
    bad = h.leftIt and GetMobByID(h.leftIt) or bad
    if not H.LEAVE_FAR or not bad or not bad:isAlive() or (not h.leftIt and not H.hopeless(bot, bad)) then
        return nil
    end

    local p, zone, holder = bot:getPos(), bot:getZone(), bad:getTarget()
    for _, m in ipairs(partyBots(bot)) do
        if
            m:getID() ~= bot:getID() and m:isAlive() and m:getZoneID() == bot:getZoneID() and
            not (holder and holder:getID() == m:getID()) and d2(m:getPos(), p) <= H.ADD_HELP * H.ADD_HELP
        then
            local foe = foeOn(m, zone)
            if
                foe and foe:isAlive() and foe:getID() ~= bad:getID() and not H.hopeless(bot, foe) and
                d2(foe:getPos(), bad:getPos()) > H.ADD_CLEAR * H.ADD_CLEAR
            then
                return foe
            end
        end
    end

    return nil
end

-- MP counts for resting only when the main or support job casts (and with some MP to speak of). A Monk/Thief with
-- 2 MP from its Bastokan Knuckles stood at 1 of 2, which resting never refills for those jobs: its party waited for
-- 90% and sat for good.
function H.usesMP(m)
    -- WHM, BLM, RDM, PLD, DRK, SMN, BLU, SCH, GEO, RUN
    local casters = { [3] = true, [4] = true, [5] = true, [7] = true, [8] = true, [15] = true, [16] = true, [20] = true, [21] = true, [22] = true }
    local ok, yes = pcall(function()
        local main = casters[m:getMainJob()]
        local sub  = casters[m:getSubJob()] and (m:getSubLvl() or 0) > 0

        return m:getMaxMP() >= 10 and (main or sub) and true or false
    end)

    return ok and yes
end

local REST_MAX = 5 * 60 -- seconds: a party rest never lasts longer (a member that cannot get there does not hold it)

-- (2026-12-12) the 12:12 session: Lv5-9
-- bots alone pulled again 2-3 s after a kill at 57-67% HP (the party rule below: rest only under 55%), two of them won
-- against a Forest Funguar and died to its poison right after; 87 of the 132 deaths of bots alone were Lv5-9. Alone (a
-- party of one, its pet aside): it rests under SOLO_REST_BELOW of its HP or MP, up to full, and while it is poisoned (no
-- pull before the poison wears off: resting outheals it).
H.SOLO_REST_BELOW = 95
H.SOLO_REST_UNTIL = 100
function H.poisoned(m)
    local ok, yes = pcall(function()
        return m:hasStatusEffect(xi.effect.POISON)
    end)
    return ok and yes == true
end

local function needsRest(bot, list)
    if #list == 1 then
        local m = list[1]
        return m:getHPP() < H.SOLO_REST_BELOW or (H.usesMP(m) and m:getMPP() < H.SOLO_REST_BELOW) or H.poisoned(m)
    end

    for _, m in ipairs(list) do
        if
            m:getHPP() < REST_BELOW_HP or
            (H.usesMP(m) and m:getMPP() < REST_BELOW_MP)
        then
            return true
        end
    end

    return false
end

local function rested(list)
    if #list == 1 then
        local m = list[1]
        return m:getHPP() >= H.SOLO_REST_UNTIL and (not H.usesMP(m) or m:getMPP() >= H.SOLO_REST_UNTIL) and not H.poisoned(m)
    end

    for _, m in ipairs(list) do
        if
            m:getHPP() < REST_UNTIL_HP or
            (H.usesMP(m) and m:getMPP() < REST_UNTIL_MP)
        then
            return false
        end
    end

    return true
end

H.needsRest, H.rested = needsRest, rested

-- (2026-12-04) a mage with nothing to shoot pulls with a spell from range, as players did (Dia, Stone, Banish)
local PULL_SPELLS = { 'dia', 'stone', 'banish' }

local function pullSpell(bot)
    if bot:getMP() < 10 then
        return nil
    end

    return bestSpell(bot, PULL_SPELLS)
end

H.pullSpell = pullSpell

-- (2026-12-05, stage 2) a Warrior, or a tank with Warrior as its support job, with nothing to shoot pulls with
-- Provoke (no MP, a 30 s recast), as players did
local PROVOKE_RANGE  = 15
local PROVOKE_RECAST = 30
local JOB_WAR, PROVOKE_LVL = 1, 5

local function canProvoke(bot, h)
    if not BotAbility or (h and now() < (h.provokeAt or 0)) then
        return false
    end

    local ok, yes = pcall(function()
        return (bot:getMainJob() == JOB_WAR and bot:getMainLvl() >= PROVOKE_LVL) or
            (bot:getSubJob() == JOB_WAR and (bot:getSubLvl() or 0) >= PROVOKE_LVL)
    end)
    return ok and yes == true
end

H.canProvoke = canProvoke

-- (2026-12-04) who pulls for a bot party: a ranged weapon it can shoot (a bow or a gun with ammunition, a throwing
-- weapon) first, then the jobs players pulled with, mages last. Lower is better.
local SKILL_ARCHERY, SKILL_MARKSMANSHIP, SKILL_THROWING = 25, 26, 27
local PULL_JOB = { THF = 1, RNG = 1, NIN = 1, WAR = 2, PLD = 2, COR = 2, DRK = 3, SAM = 3, MNK = 3, DRG = 3, BST = 3, BLU = 4, PUP = 4,
                   RDM = 5, BRD = 5, SMN = 6, BLM = 6, WHM = 7,
                   RUN = 2, DNC = 3, GEO = 6, SCH = 6 } -- (2026-12-27, the optional jobs)

local function canShoot(bot)
    if not BotShoot or not xi.slot or xi.slot.RANGED == nil or xi.slot.AMMO == nil then
        return false
    end

    local ok, yes = pcall(function()
        local ranged, ammo = bot:getEquipID(xi.slot.RANGED), bot:getEquipID(xi.slot.AMMO)
        if ranged ~= 0 then
            local skill = bot:getWeaponSkillType(xi.slot.RANGED)
            if skill == SKILL_ARCHERY or skill == SKILL_MARKSMANSHIP then
                return ammo ~= 0 -- (a bow or a gun shoots only with arrows / bullets on)
            end

            return skill == SKILL_THROWING
        end

        return ammo ~= 0 and bot:getWeaponSkillType(xi.slot.AMMO) == SKILL_THROWING -- (shuriken, pebbles ...)
    end)
    return ok and yes == true
end

H.canShoot = canShoot

local function pullScore(bot)
    local s = PULL_JOB[jobOf(bot)] or 5
    if canShoot(bot) then
        return s - 10
    end

    return s - ((pullSpell(bot) or canProvoke(bot)) and 4 or 0)
end

-- the best puller of a party being formed (the first one picked when it is a tie: nothing changes then)
local function bestPuller(first, others)
    local best, bestScore = first, pullScore(first)
    for _, m in ipairs(others) do
        local s = pullScore(m)
        if s < bestScore then
            best, bestScore = m, s
        end
    end

    return best
end

H.bestPuller = bestPuller

-- for the parts after this one
P.PROVOKE_RANGE = PROVOKE_RANGE
P.PROVOKE_RECAST = PROVOKE_RECAST
P.attacker = attacker
P.bestPuller = bestPuller
P.campDanger = campDanger
P.canProvoke = canProvoke
P.canShoot = canShoot
P.deathLoopTurn = deathLoopTurn
P.fightTurn = fightTurn
P.foeOn = foeOn
P.healTurn = healTurn
P.inCamp = inCamp
P.needsRest = needsRest
P.partyBots = partyBots
P.partyCanRaise = partyCanRaise
P.partyThreat = partyThreat
P.passBy = passBy
P.pets = pets
P.pullScore = pullScore
P.pullSpell = pullSpell
P.rested = rested
P.walkSafe = walkSafe
