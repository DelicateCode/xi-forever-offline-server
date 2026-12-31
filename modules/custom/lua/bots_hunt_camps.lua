-----------------------------------
-- FFXI Offline: bot players out hunting, part "camps" of bots_hunt.lua.
-- Choosing where to hunt: areas and camps by level, night and route dangers, room between
-- parties, farming, starting a hunt, looking for a party.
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

local AREAS = P.AREAS
local CAMP_RADIUS = P.CAMP_RADIUS
local CAMP_SPACE = P.CAMP_SPACE
local FILL_WAIT = P.FILL_WAIT
local HEAL_JOBS = P.HEAL_JOBS
local HOME_NATION = P.HOME_NATION
local HUNT_MINUTES = P.HUNT_MINUTES
local PARTY_AREAS = P.PARTY_AREAS
local PARTY_FULL = P.PARTY_FULL
local PARTY_MIN_LVL = P.PARTY_MIN_LVL
local PARTY_WANT = P.PARTY_WANT
local SEEK_GIVE_UP = P.SEEK_GIVE_UP
local SOLO_JOBS = P.SOLO_JOBS
local TANK_JOBS = P.TANK_JOBS
local ZONE_FULL_BIG = P.ZONE_FULL_BIG
local ZONE_FULL_SMALL = P.ZONE_FULL_SMALL
local claimed = P.claimed
local d2 = P.d2
local grounded = P.grounded
local isEnemy = P.isEnemy
local jobOf = P.jobOf
local mobsOf = P.mobsOf
local now = P.now
local pick = P.pick
local prepare = P.prepare
local realPlayersIn = P.realPlayersIn
local rnd = P.rnd
local senses = P.senses

local state -- the brains' state table from bots.lua (H.setup, bots_hunt_util.lua, hands it to every part)
P.onSetup[#P.onSetup + 1] = function(v)
    state = v
end

-----------------------------------
-- choosing where to hunt
-----------------------------------
local function nationOf(bot)
    local ok, n = pcall(function()
        return bot:getNation()
    end)
    return (ok and n) or HOME_NATION[bot:getZoneID()] or 0
end

-- monster levels a bot hunts: alone "easy prey" to "decent challenge"; a party of 3+ "even match" to "tough";
-- (2026-12-04) a party of 5-6 (a number: its size) from level 30 up to "very tough", the monsters full parties
-- chained in the era. (Below 30 too, at first: in one evening the level 10-14 parties of 5-6 in Valkurm Dunes met
-- monsters 5 levels up, and 133 bots fell 209 times in 35 minutes. Low parties stay at "tough".)
-- (2026-12-05: "I'm tired of seeing dead bots because they're 3 fighting a monster higher than what they can
-- take ... prioritize 6 members when going to level up on VT or INC monsters") how tough, by the party's size, as the
-- game's /check says it to its weakest member (EMobDifficulty: 3 decent challenge, 4 even match, 5 tough,
-- 6 very tough, 7 incredibly tough):
local CHECK_FLOOR   = 3 -- a party never hunts easier than "decent challenge" (little exp)
-- (2026-12-05, after the 13:10 session: level 10 parties of six went for Lv16-20 Snippers and were wiped by them
-- and the goblins around) "a group of 6 party members can tackle up to 5 or 6 levels over their lowest party members,
-- a group of 5, 4 or 5 levels over, a group of 4, 3-4 levels over", and "focusing on the lowest level monsters first".
-- So: never more than LEVEL_CAP levels over the weakest member, never easier than decent challenge (its /check), and
-- among those the lowest monsters first, then the nearest. (Was: very tough / incredibly tough first for six.)
local LEVEL_CAP = { [6] = 6, [5] = 5, [4] = 4, [3] = 2 }
-- (2026-12-09) the server gives a party its exp by its HIGHEST member's level
-- (charutils DistributeExperiencePoints: a monster "too weak" to that member gives nobody exp), and the 12:01 session's
-- parties took 66% of their kills under their highest member's level. So a party of 3+ (no Level Sync) takes:
--  * exp: decent challenge or harder to its HIGHEST member (CHECK_FLOOR, its /check);
--  * safety: at most GUARD_CAP over its GUARD, the lower of its tank and its healer (they take the hits and the hate),
--    and at most LOW_CAP over its weakest member (it stays back). LEVEL_CAP over the weakest member was the rule before.
-- (2026-12-09, the 14:44 session, with the guard +6 / weakest +8 of the first try: 20.7 kills and 12.2 deaths an hour per
-- party, was 27.2 and 7.7; bot deaths per 10 pulls 1-5 up to the guard +2, 9.7 at +3, 12.5 at +4, 19.3 at +5, and 14-23
-- at the weakest +5 and over; Warrior tanks 67% of the party deaths) for six: guard +3, weakest +5.
-- A party so spread out that nothing fits both (its cap under its highest member's level - 2): the weakest member's
-- /check again, as before (`relax`).
H.GUARD_CAP = { [6] = 3, [5] = 2, [4] = 1, [3] = 0 } -- (fields: the main chunk is at 200 locals)
H.LOW_CAP   = { [6] = 5, [5] = 4, [4] = 3, [3] = 2 }
local function levelRange(lvl, party, pl)
    if party == 2 then
        party = nil -- (2026-12-27: two hunt by H.pairFit, the monsters under their level)
    end

    if party then
        local n = math.max(3, math.min(6, type(party) == 'number' and party or 3))
        if pl then
            return math.max(1, lvl - 3), pl.cap
        end

        return math.max(1, lvl - 3), lvl + LEVEL_CAP[n]
    end

    return math.max(1, lvl - (lvl <= 10 and 3 or 5)), lvl + (lvl <= 5 and 1 or 0)
end

H.levelRange = levelRange

-- (2026-12-11) a pull that would link ONE more monster: taken now and then (LINK_CHANCE a look, once per LINK_EVERY s at
-- most) by a party of LINK_SIZE+ whose members all stand at LINK_HP+ HP, a healer with LINK_MP+ MP, when the monster
-- that would come along is one it would pull anyway (fits). Two or more links, adds from elsewhere, no way: never.
H.LINK_CHANCE, H.LINK_EVERY, H.LINK_SIZE, H.LINK_HP, H.LINK_MP = 0.15, 600, 5, 85, 60
-- (2026-12-16, the 18:09 session: parties gave a camp up 480 times because every pull there would link - Yagudo,
-- sheep, bats, goblins - and moved camp every 7 minutes, 61% of camps after 2 pulls or fewer
-- to "a full, healthy party pulls a monster that brings one more of the same kind, if that one is its level or
-- lower") a link at or under the party's highest level: taken every time, once per LINK_EVERY_EASY s at most (the
-- party fights two, rests, pulls again), as the era's parties did; a stronger link: the old chance above.
H.LINK_EVERY_EASY = 120
H.NEW_CAMP_WAIT, H.RISKY_WATCH = 300, 300
function H.takesChance(bot, h, party, link, t, fits)
    if #party < H.LINK_SIZE or H.isNM(link) or not fits(link) then
        return false
    end

    local healer, high = false, 0
    for _, m in ipairs(party) do
        if not m:isAlive() or m:getHPP() < H.LINK_HP then
            return false
        end

        if HEAL_JOBS[jobOf(m)] and m:getMPP() >= H.LINK_MP then
            healer = true
        end

        high = math.max(high, m:getMainLvl() or 0)
    end

    local okL, ll = pcall(function()
        return link:getMainLvl()
    end)
    local easy = okL and type(ll) == 'number' and ll <= high
    if not healer or t - (h.chanceAt or -1e9) < (easy and H.LINK_EVERY_EASY or H.LINK_EVERY) then
        return false
    end

    if not easy and math.random() >= H.LINK_CHANCE then
        return false
    end

    h.chanceAt = t
    return true
end

-- (2026-12-11) a bot alone (or two) takes what its own /check calls
-- "decent challenge" at most (was: up to its own level, "even match", one over under Lv6: the 13:40 and 15:22 sessions'
-- Lv1-4 bots alone died 3-3.6 times an hour, 80 of 88 to a monster one level over them, a third Black Mages); a job that
-- does not melee (WHM, BLM, BRD, SMN) "easy prey" at most from Lv5. Never "too weak" (no exp). The fit: the toughest
-- allowed first (decent challenge, then easy prey, ...), the nearest among them.
-- /check (EMobDifficulty): 0 too weak, 1 incredibly easy prey, 2 easy prey, 3 decent challenge, 4 even match, 5 tough
H.SOLO_CHECK = 3
H.SOLO_CHECK_WEAK = 2
H.SOLO_WEAK_JOBS = { [3] = true, [4] = true, [10] = true, [15] = true, [20] = true, [21] = true } -- (.. SCH, GEO)
-- (2026-12-11 evening session: 60 of 464 hunts alone were Lv15+ bots on a quest errand, which the party rule above does
-- not stop; 9 of them died) from SOLO_STOP (not a Beastmaster): "easy prey" at most, a job that does not melee
-- "incredibly easy prey"
function H.soloCheckCap(bot)
    local lvl, job = bot:getMainLvl(), bot:getMainJob()
    local weak = H.SOLO_WEAK_JOBS[job] and lvl >= 5
    if lvl >= H.SOLO_STOP and job ~= 9 then
        return weak and 1 or H.SOLO_CHECK_WEAK
    end

    return weak and H.SOLO_CHECK_WEAK or H.SOLO_CHECK
end

-- (2026-12-27, that day's sessions: 68 of 107 hunts by two, all of them quest groups, never got a kill, 2 of 95 by three)
-- two got a party's camp (monsters about their level) and pulled by the rule of a bot alone (easy prey at most from Lv15),
-- so they stood by monsters they would not pull. Two have one rule for both: "decent challenge" at most by the /check
-- of the lower one (two mages: easy prey), and exp in it for the higher one. (Their pulls from 2 levels under the
-- lower one to its level that day: 27, no death; all their pulls 0.5 deaths per 10, three 0.5.)
H.PAIR_MAGES = { [3] = true, [4] = true, [5] = true, [10] = true, [15] = true } -- WHM, BLM, RDM, BRD, SMN

-- the two of them, the lower level first: H.pairPicked while their first camp is chosen (they are no party yet), else
-- the bot's party. nil: not two, or one is down or in another area (the one left hunts as a bot alone)
function H.pairOf(bot)
    local two = H.pairPicked
    if not two then
        local ok, party = pcall(function()
            return P.partyBots(bot)
        end)
        two = ok and party or nil
    end

    if not two or #two ~= 2 then
        return nil
    end

    local a, b = two[1], two[2]
    if a:getID() ~= bot:getID() and b:getID() ~= bot:getID() then
        return nil
    end

    if not a:isAlive() or not b:isAlive() or (not H.pairPicked and a:getZoneID() ~= b:getZoneID()) then
        return nil
    end

    if b:getMainLvl() < a:getMainLvl() then
        a, b = b, a
    end

    return a, b
end

function H.pairFit(low, high, mob)
    local ok, c, ch = pcall(function()
        return low:checkDifficulty(mob), high:checkDifficulty(mob)
    end)
    if not ok or type(c) ~= 'number' or type(ch) ~= 'number' then
        return nil
    end

    local mages = low:getMainLvl() >= 5 and H.PAIR_MAGES[low:getMainJob()] and H.PAIR_MAGES[high:getMainJob()]
    local cap = mages and H.SOLO_CHECK_WEAK or H.SOLO_CHECK
    if c < 1 or ch < 1 or c > cap then
        return nil
    end

    return cap - c
end

function H.soloFit(bot, mob)
    local low, high = H.pairOf(bot)
    if low then
        return H.pairFit(low, high, mob)
    end

    local ok, c = pcall(function()
        return bot:checkDifficulty(mob)
    end)
    if not ok or type(c) ~= 'number' then
        return 0 -- (cannot tell: as before, its level window)
    end

    local cap = H.soloCheckCap(bot)
    if c < 1 or c > cap then
        return nil
    end

    return cap - c
end

-- (2026-12-11) the evening session: 43 of 97 bots that died alone were gatherers, Lv15-20
-- miners among Lv25 bats. A gathering point is unsafe for a bot of `lvl` alone when an aggressive monster that would
-- attack it (not "too weak" for it) can reach it: where it stands now, or where it spawns (a dead one comes back while
-- the bot is there; roamers wander NODE_ROAM yalms from their spawn), within its notice range. Unsafe: one of them at
-- the bot's level or over (even match and up), or NODE_GANG of them within NODE_GANG_UNDER levels under it (gangs:
-- three Lv14 Quadav killed Lv17 miners). Returns nil (safe) or the reason ('Seeker_Bats Lv25').
-- (2026-12-12, the 15:58 session: Bogy Lv28-29, a night ghost, killed 27 bots at the camps of Lv17-22 parties that
-- chose them in the day; a hunt lasts 30-90 min, more than a Vana'diel day) the monsters that spawn only at night or in the evening (bots_night_data.lua, from the zone files:
-- where they spawn, their levels). They count from NIGHT_AHEAD Vana'diel hours before their time (2.4 min each): the
-- camp choice leaves their spots out, the camp watch moves a party away before they come, a gatherer leaves its point.
-- NIGHT_NEAR: their spawn area's middle to the spot (they roam their area, and notice from there).
H.NIGHT_AHEAD = 2
H.NIGHT_NEAR = 80
function H.nightNow(ahead)
    local ok, hour = pcall(VanadielHour)
    if not ok or type(hour) ~= 'number' then
        return { at_night = false, at_evening = false }
    end

    local a = ahead or H.NIGHT_AHEAD
    local function within(from, to) -- [from, to) around midnight, from `a` hours earlier
        local h = (hour + a) % 24
        return hour >= from - a or hour < to or h >= from or h < to
    end

    return { at_night = within(20, 4), at_evening = within(18, 6) }
end

-- the night / evening monsters of `zoneId` up now (or within NIGHT_AHEAD) of level `minLvl` and over: { {x, z, lo, hi, name, when} }
function H.nightStrong(zoneId, minLvl, time)
    if H.nightData == nil then
        local ok, d = pcall(require, 'modules/custom/lua/bots_night_data')
        H.nightData = (ok and type(d) == 'table') and d or false
    end

    local out = {}
    local list = H.nightData and H.nightData[zoneId]
    if not list then
        return out
    end

    time = time or H.nightNow()
    for _, n in ipairs(list) do
        if time[n[6]] and n[4] >= minLvl then
            out[#out + 1] = n
        end
    end

    return out
end

-- one of them near `pos` (nil: none): 'Bogy Lv28-29 (at night)'
function H.nightRisk(zoneId, pos, minLvl, time)
    for _, n in ipairs(H.nightStrong(zoneId, minLvl, time)) do
        if (n[1] - pos.x) ^ 2 + (n[2] - pos.z) ^ 2 <= H.NIGHT_NEAR * H.NIGHT_NEAR then
            return string.format('%s Lv%d-%d (%s)', n[5], n[3], n[4], n[6] == 'at_night' and 'at night' or 'in the evening')
        end
    end

    return nil
end

H.NODE_ROAM = 15
H.NODE_GANG = 3
H.NODE_GANG_UNDER = 3
-- (2026-12-12, the 15:58 session: a Lv13 Black Mage digging in Tahrongi fought off a goblin with two Fire spells; 30 s
-- later a Lv19 Poltergeist, an evil weapon that notices by hearing AND by spells, came from far off its spawn area and
-- killed it) opts.caster: a bot that fights back with spells, so monsters that notice spells count
-- with their magic range too (MAGIC_RANGE, 20 by default); opts.watch (the half-minute watch at its point): a monster up
-- and about counts from NODE_WATCH yalms beyond its notice range (roamers wander in from afar).
H.NODE_WATCH = 30
H.DETECT_MAGIC = 0x20
function H.nodeRisk(zone, pos, lvl, opts)
    opts = opts or {}
    if not senses or not zone or not pos then
        return nil
    end

    local okN, night = pcall(function()
        return H.nightRisk(zone:getID(), pos, lvl)
    end)
    if okN and night then
        return night
    end

    local okM, mobs = pcall(mobsOf, zone)
    if not okM or type(mobs) ~= 'table' then
        return nil
    end

    -- (2026-12-12, the 17:32 session: two White Mages alone, Lv20-21, killed by Lv18-19 Poltergeists at their points)
    -- opts.cap with opts.bot: a weak job alone (H.SOLO_WEAK_JOBS) counts any of
    -- them tougher than that /check (H.SOLO_CHECK_WEAK: "easy prey") as unsafe, the rule it hunts alone by
    local tough = nil
    local gang, worst, worstLvl = 0, nil, -1
    for _, m in ipairs(mobs) do
        local okR, near, ml = pcall(function()
            if not isEnemy(m) then
                return false
            end

            local info = senses.info(m)
            local r = senses.noticeRange(info)
            if opts.caster and info and info.aggressive and not info.noAggro and bit.band(info.detects or 0, H.DETECT_MAGIC) ~= 0 then
                r = math.max(r, info.magic or 20)
            end

            local gap = (lvl <= 20 and 4) or (lvl <= 40 and 6) or 8 -- ("too weak": it leaves the bot alone, as bots_senses.lua)
            if r <= 0 or m:getMainLvl() <= lvl - gap then
                return false
            end

            local close = false
            if m:isAlive() then
                local r2 = (r + (opts.watch and H.NODE_WATCH or 5)) ^ 2
                close = d2(m:getPos(), pos) <= r2
            end

            if not close then
                local sp = m:getSpawnPos()
                local r2 = (r + H.NODE_ROAM) ^ 2
                close = type(sp) == 'table' and sp.x ~= nil and d2(sp, pos) <= r2
            end

            return close, m:getMainLvl()
        end)
        if okR and near and type(ml) == 'number' then
            if opts.cap and opts.bot and not tough then
                local okC, c = pcall(function()
                    return opts.bot:checkDifficulty(m)
                end)
                if not okC or type(c) ~= 'number' then
                    c = (ml >= lvl - 3) and 3 or 2 -- (cannot tell: "decent challenge" from 3 levels under it)
                end

                if c > opts.cap then
                    tough = { m, ml }
                end
            end

            if ml >= lvl - H.NODE_GANG_UNDER then
                gang = gang + 1
            end

            if ml > worstLvl then
                worst, worstLvl = m, ml
            end
        end
    end

    if worst and (worstLvl >= lvl or gang >= H.NODE_GANG) then
        local okN, name = pcall(function()
            return worst:getName()
        end)
        return string.format('%s Lv%d%s', okN and name or '?', worstLvl, gang >= H.NODE_GANG and string.format(', %d aggressive ones near', gang) or '')
    end

    if tough then
        local okN, name = pcall(function()
            return tough[1]:getName()
        end)
        return string.format('%s Lv%d, too tough for its job alone', okN and name or '?', tough[2])
    end

    return nil
end

-- (2026-12-11) from SOLO_STOP a bot seeking a party does not hunt alone meanwhile: it crafts, gathers, fishes, sells
-- or stays in town (a party can take it from any of those, freeForParty) - a Beastmaster still hunts alone
H.SOLO_STOP = 15
function H.soloBlocked(bot, st)
    return st ~= nil and st.seek ~= nil and bot:getMainLvl() >= H.SOLO_STOP and bot:getMainJob() ~= 9
end

-- (2026-12-17) a bot that waits for a party (H.soloBlocked) or finds no room for one (H.noRoom) may go farming instead,
-- as players did while they looked for a group: alone, on easy prey under its level (H.soloCheckCap), for the drops and
-- the gil they sell for, FARM_MINUTES at most. A party that forms still takes a bot that seeks one from its farm.
H.FARM_CHANCE, H.FARM_MINUTES = 0.4, { 20, 40 }
function H.farmPick(bot)
    return bot:getMainLvl() >= PARTY_MIN_LVL and math.random() < H.FARM_CHANCE
end

function H.farm(bot, st)
    print(string.format('[bots] %s (Lv%d %s) goes farming: easy prey alone for drops and gil, until a party wants it',
        bot:getName(), bot:getMainLvl(), jobOf(bot)))
    local zoning = H.start(bot, st, rnd(H.FARM_MINUTES[1], H.FARM_MINUTES[2]))
    if st.hunt then
        st.hunt.farm = true
    end

    return zoning
end

-- how well a monster fits a party of `size` (`lvl`: its lowest member's level): nil too tough or too easy, else its
-- levels over the weakest member (lower first: the lowest monsters are taken first)
local function partyFit(probe, mob, size, lvl, levels)
    if size == 2 then
        return H.soloFit(probe, mob) -- (2026-12-27: two, H.pairFit)
    end

    local n = math.max(3, math.min(6, size))
    local okL, pl = pcall(function()
        return probe:getMainLvl()
    end)
    local low = (okL and type(pl) == 'number') and math.min(lvl, pl) or lvl
    local d = mob:getMainLvl() - low
    if levels then
        -- (2026-12-09) exp by the highest member, safety by the guard and the weakest member (H.partyLevels)
        if mob:getMainLvl() > levels.cap then
            return nil
        end

        local okH, ch = pcall(function()
            return levels.highE:checkDifficulty(mob)
        end)
        if okH and type(ch) == 'number' then
            if ch >= CHECK_FLOOR then
                return d
            elseif not levels.relax then
                return nil
            end
        end
    elseif d > LEVEL_CAP[n] then
        return nil
    end

    local ok, c = pcall(function()
        return probe:checkDifficulty(mob)
    end)
    if ok and type(c) == 'number' then
        if c < CHECK_FLOOR then
            return nil
        end
    elseif d < -2 then
        return nil -- (no /check: about decent challenge and up)
    end

    return d
end

-- (2026-12-16, the 13:15 session: parties gave a camp up 266 times because "nothing to pull here", about every 4
-- minutes; a party then walked through other monsters to a camp it knew nothing about, where the era's parties sat and
-- waited for the respawns) how long after its last pull a party waits at its camp
-- for its monsters to come back: the respawn time (the zone files, mob:getRespawnTime) of the dead monsters that fit it
-- whose spawn is around the camp, the shortest of them, + RESPAWN_MARGIN s; RESPAWN_MIN to RESPAWN_MAX. 0: none of its
-- monsters is down around here (nothing will come back): it moves on.
H.RESPAWN_MARGIN, H.RESPAWN_MIN, H.RESPAWN_MAX, H.RESPAWN_DEFAULT = 90, 300, 660, 300
H.deadSeen = H.deadSeen or {} -- [mob id] = when it was first seen dead (the respawn counts from its death)

function H.respawnOf(mob)
    local ok, r = pcall(function()
        return mob:getRespawnTime()
    end)
    r = ok and tonumber(r) or nil
    if r and r > 36000 then
        r = r / 1000 -- (milliseconds)
    end

    return (r and r > 0) and r or H.RESPAWN_DEFAULT
end

function H.campWait(h, party, probe, lvl, t)
    h.respawnWhy = nil
    local zone = party[1] and party[1]:getZone()
    if not zone or not h.camp then
        return 0
    end

    local levels = H.partyLevels(party, h)
    local reach = (math.max(CAMP_RADIUS, h.reach or 0) + 10) ^ 2 -- (2026-12-19: its own reach, H.campReach)
    local shortest, soonest, n = nil, nil, 0
    for _, m in ipairs(mobsOf(zone)) do
        local ok, dead, sp = pcall(function()
            return not m:isAlive(), m:getSpawnPos()
        end)
        if ok and dead and type(sp) == 'table' and sp.x and d2(sp, h.camp) <= reach and isEnemy(m) then
            local okF, fit = pcall(partyFit, probe or party[1], m, #party, lvl, levels)
            if okF and fit then
                local id = m:getID()
                H.deadSeen[id] = H.deadSeen[id] or t
                local r = H.respawnOf(m)
                local left = r - (t - H.deadSeen[id])
                n = n + 1
                shortest = shortest and math.min(shortest, r) or r
                soonest = soonest and math.min(soonest, left) or left
            end
        end
    end

    -- (alive again: forget when it fell)
    for id, at in pairs(H.deadSeen) do
        if t - at > 2 * H.RESPAWN_MAX then
            H.deadSeen[id] = nil
        end
    end

    if n == 0 then
        return 0
    end

    h.respawnWhy = string.format('%d of its monsters down here, they respawn every %d min, the first in about %d min', n,
        math.floor(shortest / 60 + 0.5), math.max(0, math.floor((soonest or 0) / 60 + 0.5)))
    return math.max(H.RESPAWN_MIN, math.min(H.RESPAWN_MAX, shortest + H.RESPAWN_MARGIN))
end

H.partyFit = partyFit

-- (2026-12-09) a party's levels for partyFit / levelRange: nil for fewer than 3 standing, or a Level Sync party (it
-- fights at its synced level, as before). { low, high, highE, guard, cap, relax }
function H.partyLevels(party, h)
    if not party or (h and h.sync) then
        return nil
    end

    local low, high, highE, tank, tankRank, heal, healRank
    local n = 0
    for _, m in ipairs(party) do
        local ok, alive, lv = pcall(function()
            return m:isAlive(), m:getMainLvl()
        end)
        if ok and alive and type(lv) == 'number' then
            n = n + 1
            low = math.min(low or lv, lv)
            if not high or lv > high then
                high, highE = lv, m
            end

            local okJ, j = pcall(jobOf, m)
            local tr = okJ and TANK_JOBS[j]
            if tr and (not tank or tr < tankRank or (tr == tankRank and lv > tank)) then
                tank, tankRank = lv, tr
            end

            local hr = okJ and HEAL_JOBS[j]
            if hr and (not heal or hr < healRank or (hr == healRank and lv > heal)) then
                heal, healRank = lv, hr
            end
        end
    end

    if n < 3 then
        return nil
    end

    local size = math.min(6, n)
    local guard = math.min(tank or low, heal or tank or low)
    local cap = math.min(guard + H.GUARD_CAP[size], low + H.LOW_CAP[size])
    return { low = low, high = high, highE = highE, guard = guard, cap = cap, relax = cap < high - 2 }
end

local function partiesIn(zoneId)
    local n = 0
    for _, st in pairs(state or {}) do
        local h = st.hunt
        if h and h.leaderOf and h.phase ~= 'member' and h.zone == zoneId then
            n = n + 1
        end
    end

    return n
end

-- (2026-12-19, the 14:56 session: Beadeaux and Oztroja held room for Lv14 parties but no camp for them, so the band never
-- counted as full; the parties tried them, found nothing and went to the least crowded full zone - Valkurm 17 and Buburimu
-- 18 parties for 10, the small zones 7-8 for 4) a zone where the camp finder found no camp for a party of this level is
-- left out of the draws and of H.bandFull for NO_CAMP_FOR s
H.NO_CAMP_FOR = 600
H.noCampAt = H.noCampAt or {}
function H.markNoCamp(zoneId, lvl, t)
    if H.quietMax or H.pickQuest then
        return -- (no quiet camp there: it may have another, H.quietFirst; and what a small group finds says nothing about a full party)
    end

    H.noCampAt[zoneId .. ':' .. lvl] = (t or now()) + H.NO_CAMP_FOR
    if H.roomCache then
        H.roomCache[lvl] = nil
    end
end

function H.noCamp(zoneId, lvl, t)
    local u = H.noCampAt[zoneId .. ':' .. lvl]
    return u ~= nil and (t or now()) < u
end

-- (2026-12-19) how many parties a zone holds for a party of `lvl` (its lowest member's level): bots_zone_caps_data.lua,
-- made from our spawn data by modules/custom/tools/gen_bots_zone_caps.py (the monsters of its levels there, their spots
-- and their respawns; 0: no camp for that level there, its row left out). A zone that file does not hold: as before,
-- ZONE_FULL_BIG when a row of its band (or the bands next to it) gives it 25+, else ZONE_FULL_SMALL
function H.zoneCaps()
    if H.zoneCapsData == nil then
        local ok, t = pcall(require, 'modules/custom/lua/bots_zone_caps_data')
        H.zoneCapsData = ok and type(t) == 'table' and t or false
    end

    return H.zoneCapsData or {}
end

local function zoneCap(zoneId, lvl)
    local byLvl = H.zoneCaps()[zoneId]
    if byLvl then
        return byLvl[math.max(1, math.min(#byLvl, lvl - 9))] or 0
    end

    local cap = ZONE_FULL_SMALL
    for _, a in ipairs(PARTY_AREAS) do
        if a[3] == zoneId and a[4] >= 25 and lvl >= a[1] - H.SPREAD_NEAR and lvl <= a[2] + H.SPREAD_NEAR then
            cap = ZONE_FULL_BIG
        end
    end

    return cap
end

H.zoneCap = zoneCap

-- the band's usual camp (its heaviest row): where a party goes when the drawn zone has no camp for it
local function mainArea(lvl)
    local best
    for _, a in ipairs(PARTY_AREAS) do
        if lvl >= a[1] and lvl <= a[2] and (not best or a[4] > best[4]) then
            best = a
        end
    end

    return best and best[3] or 103
end

H.mainArea = mainArea

-- a weighted draw among the rows for this level, each weight cut down by the parties already there
-- (2026-12-06: "if Valkurm had max parties ... they go to another zone in the list from their leveling range
-- zones") a full zone is left out while the band has one with room (all full: the least crowded ones, see below);
-- `skip`: zones already tried ([zone id] = true) - nil when every zone of the band was tried
local function areaRows(lvl, crowd, skip)
    crowd = crowd or partiesIn
    local rows, seen = {}, {}
    -- (2026-12-11) a zone's share goes down to nothing as it fills (it went down to half: a full Valkurm kept half its
    -- 50 against a 6 of an empty La Theine)
    local function add(a, scale)
        local full = H.zoneCap(a[3], lvl) -- (2026-12-19: from the spawn data; 0: no camp for this level there)
        if full <= 0 then
            return
        end

        local n = crowd(a[3])
        rows[#rows + 1] = { a[3], n >= full and 0 or a[4] * scale * (1 - n / full), n, n >= full, n / full, a[4] }
        seen[a[3]] = true
    end

    for _, a in ipairs(PARTY_AREAS) do
        if lvl >= a[1] and lvl <= a[2] and not (skip and skip[a[3]]) and not seen[a[3]] and not H.noCamp(a[3], lvl) then
            add(a, 1)
        end
    end

    local function roomy()
        for _, row in ipairs(rows) do
            if not row[4] then
                return true
            end
        end

        return false
    end

    -- (2026-12-11) every zone of its band full: the zones of the bands next to it (their levels within SPREAD_NEAR of
    -- the party's; the camp finder still picks monsters for the party's own levels there), at half their weight
    if not roomy() then
        for _, a in ipairs(PARTY_AREAS) do
            if lvl >= a[1] - H.SPREAD_NEAR and lvl <= a[2] + H.SPREAD_NEAR and not (skip and skip[a[3]]) and not seen[a[3]] and
                not H.noCamp(a[3], lvl) then
                add(a, 0.5)
            end
        end
    end

    if skip and #rows == 0 then
        return rows
    end

    -- (2026-12-06, 16:05) every zone full, the bands next to it too: the least crowded ones were drawn - (2026-12-19) no
    -- more: that sent the parties into full zones (Valkurm 17, Buburimu 18 for 10). Every full zone weighs 0: no zone, no
    -- party (formParty, H.bandFull); a party moving camp stays in its zone or ends.
    return rows
end

local function partyArea(lvl, crowd, skip)
    local rows = areaRows(lvl, crowd, skip)
    if skip and #rows == 0 then
        return nil, 0
    end

    -- (2026-12-19) the party's own leanings (H.prefer: home nation, taste, close by, its last hunts there)
    local total, ws = 0, {}
    for i, row in ipairs(rows) do
        ws[i] = H.prefer(row[1], row[2], lvl)
        total = total + ws[i]
    end

    if total <= 0 then
        -- (2026-12-31: with every zone full no quest group found a camp, and its members went out one by one, the healer too) a
        -- quest group is out for a short while: it takes the least crowded one, up to QUEST_OVER times what the zone holds (with it), and only
        -- a spot well clear of the other camps there (H.clearOnly)
        local least
        for _, row in ipairs(H.pickQuest and rows or {}) do
            if (row[3] + 1) / H.zoneCap(row[1], lvl) <= H.QUEST_OVER and (not least or row[5] < least[5]) then
                least = row
            end
        end

        if least then
            return least[1], 1, least[3]
        end

        return nil, 0
    end

    local r = math.random() * total
    for i, row in ipairs(rows) do
        r = r - ws[i]
        if r <= 0 and ws[i] > 0 then
            return row[1], ws[i] / total, row[3]
        end
    end

    local last = #rows
    return rows[last][1], ws[last] / total, rows[last][3]
end

H.SPREAD_NEAR = 2 -- levels (partyArea)
H.QUEST_OVER = 1.5 -- (partyArea: a quest group, every zone full)
H.partyArea = partyArea

-- (2026-12-19, the 13:41 session: the camp table drew its spots from every zone at once, so the zones with the most
-- spots filled up - Jugner 25 parties, Buburimu 21, Valkurm 20 for 10 each - and the Lv20+ zones stayed empty)
-- each zone's share for a party of `lvl`, as partyArea draws it: [zone id] = weight (0: full or left out),
-- `avoid` left out. A zone the camp table holds but no row of this level names: OTHER_W, cut down as it fills
-- (its cap, H.zoneCap), and only while the zones of its band have room.
H.OTHER_W = 3
function H.zoneWeights(lvl, avoid)
    local w, roomy = {}, false
    for _, row in ipairs(areaRows(lvl, nil, avoid and { [avoid] = true } or nil)) do
        w[row[1]] = row[2]
        roomy = roomy or not row[4]
    end

    local function other(zoneId)
        if w[zoneId] ~= nil then
            return w[zoneId]
        end

        if zoneId == avoid or not roomy then
            return 0
        end

        local n, cap = partiesIn(zoneId), H.zoneCap(zoneId, lvl)
        return n >= cap and 0 or H.OTHER_W * (1 - n / cap)
    end

    return function(zoneId)
        return H.prefer(zoneId, other(zoneId), lvl) -- (2026-12-19: the party's own leanings)
    end
end

-- (2026-12-19: "we also want to add randomness and natural in it too. I don't want all bots at x level to just go to
-- that place because it hasn't reach the cap yet ... (of course the higher weight of a zone weighs bigger)"; "in the
-- beginning, bots are likely to party around their home nation, which dissipates the higher level they become because
-- at some point it won't matter when you reach Jeuno") the zone draw leans by who picks it (H.pickFor, set by
-- H.partyCampFor around a party's zone choice): each zone's weight to PREF_POW (the big camps still lead, the small
-- ones come up more often), times
--  * its home nation's fields and dungeons: up to x(1 + HOME_BONUS) at HOME_FULL and under, nothing from HOME_GONE;
--  * its own taste for the zone: TASTE_LO to TASTE_HI, the same every time for the same bot (from its name);
--  * HERE_BONUS for the zone it stands in;
--  * its last hunts there (H.rememberHunt): MEM_GOOD after good exp, MEM_BAD after a poor or deadly one, for a while.
-- Full zones stay at 0 and the caps hold: this only changes which of the zones with room it likes.
H.PREF_POW, H.HOME_BONUS, H.HOME_FULL, H.HOME_GONE = 0.75, 1.0, 12, 30
H.TASTE_LO, H.TASTE_HI, H.HERE_BONUS = 0.7, 1.4, 1.3
H.NATION_ZONES = {
    -- San d'Oria: the Ronfaures, La Theine, Jugner, Batallia, Carpenters' Landing, Ghelsba's Yughott Grotto, Davoi,
    -- King Ranperre's Tomb, Ordelle's Caves
    [0] = { [100] = true, [101] = true, [102] = true, [104] = true, [105] = true, [2] = true, [142] = true, [149] = true,
            [190] = true, [193] = true },
    -- Bastok: the Gustabergs, Konschtat, Pashhow, Rolanberry, Palborough, Beadeaux, Dangruf, Korroloka, Gusgen
    [1] = { [106] = true, [107] = true, [108] = true, [109] = true, [110] = true, [143] = true, [147] = true, [191] = true,
            [173] = true, [196] = true },
    -- Windurst: the Sarutabarutas, Tahrongi, Buburimu, Meriphataud, Sauromugue, Giddeus, Castle Oztroja, the Horutoto
    -- ruins, the Maze of Shakhrami
    [2] = { [115] = true, [116] = true, [117] = true, [118] = true, [119] = true, [120] = true, [145] = true, [151] = true,
            [192] = true, [194] = true, [198] = true },
}

function H.taste(name, zoneId)
    local h = (zoneId * 2654435761) % 4294967296
    for i = 1, #name do
        h = (h * 31 + name:byte(i)) % 4294967296
    end

    return H.TASTE_LO + (h % 1000) / 999 * (H.TASTE_HI - H.TASTE_LO)
end

-- who picks: its name, nation, the zone it stands in and its memory of zones
function H.pickerOf(bot)
    local st = state and state[bot:getID()]
    return { name = bot:getName(), nation = bot:getNation(), here = bot:getZoneID(), mem = st and st.zoneMem or nil }
end

-- how much `p` likes zoneId for a party of `lvl`: the factor, and why (a list of words for the log)
function H.zonePref(p, zoneId, lvl, t)
    local f, why = 1, {}
    local home = H.NATION_ZONES[p.nation]
    local fade = math.max(0, math.min(1, (H.HOME_GONE - lvl) / (H.HOME_GONE - H.HOME_FULL)))
    if home and home[zoneId] and fade > 0 then
        f = f * (1 + H.HOME_BONUS * fade)
        why[#why + 1] = 'home nation'
    end

    local taste = H.taste(p.name or '?', zoneId)
    f = f * taste
    if taste >= 1.25 then
        why[#why + 1] = 'likes it'
    elseif taste <= 0.8 then
        why[#why + 1] = 'not its favorite'
    end

    if p.here == zoneId then
        f = f * H.HERE_BONUS
        why[#why + 1] = 'close by'
    end

    local m = p.mem and p.mem[zoneId]
    if m and (t or now()) < m.untilT then
        f = f * m.f
        why[#why + 1] = m.f > 1 and 'good exp there last time' or 'a poor hunt there last time'
    end

    return f, why
end

function H.prefer(zoneId, w, lvl)
    local p = H.pickFor
    if not p or w <= 0 then
        return w
    end

    return (w ^ H.PREF_POW) * (H.zonePref(p, zoneId, lvl))
end

-- H.partyCamp with `bot`'s leanings on its zone draw
function H.partyCampFor(bot, ...)
    local okP, p = pcall(H.pickerOf, bot)
    H.pickFor = okP and p or nil
    local st = state and state[bot:getID()]
    H.pickQuest = (st and (st.questPick or (st.hunt and st.hunt.questGroup))) and true or false
    local function finish(ok, ...)
        H.pickFor, H.pickQuest, H.clearOnly = nil, false, nil
        if not ok then
            error((...), 0)
        end

        return ...
    end

    local huntLvl, size = ...
    if H.pickQuest and H.quietSize(size) then
        return finish(H.quietFirst(H.partyCamp, ...))
    end

    return finish(pcall(H.partyCamp, ...))
end

-- (2026-12-30, seven sessions of 29 and 30 Dec, 1,478 camps of quest groups of 2 to 4) their deaths at camp follow how many
-- aggressive monsters QUIET_OVER+ levels over the lowest of them spawn within QUIET_NEAR yalms: none 0.5 in 100 kills, one 1.7,
-- two or three 2.7, four and more 6 to 8 (the Maze of Shakhrami: 1.3 with fewer than two, 25 with more). They walk in, or link,
-- on top of a fight; a full party copes (0.5 to 0.8 everywhere). So a quest group that small looks for a camp with fewer than
-- QUIET[1] of them first (in any zone, or in its own when it moves camp), then QUIET[2], then as before. QUIET = false: off.
H.QUIET, H.QUIET_OVER, H.QUIET_NEAR, H.QUIET_HIGH, H.QUIET_SIZE = { 2, 4 }, 2, 60, 12, 4
-- A quiet spot must be clear of the other parties' camps too, and a group that asks for another camp in its zone
-- again within QUIET_AGAIN s gets one as before (it must get away from where it is: deaths there, no way, nothing to pull).
-- Two alone: only when they set out (moving camp they count as bots alone).
H.QUIET_AGAIN = 60
H.quietAsked = {} -- [leader's id] = when it last asked for one inside its zone
H.quietMax = nil -- (the limit the camp looked for now keeps to; nil: none)

function H.quietSize(size)
    return H.QUIET and type(size) == 'number' and size >= 2 and size <= H.QUIET_SIZE
end

-- pcall(fn, ...) with each limit in turn until it finds something, then without one
function H.quietFirst(fn, ...)
    for _, max in ipairs(H.QUIET) do
        H.quietMax = max
        local r = { pcall(fn, ...) }
        H.quietMax = nil
        if not r[1] or r[2] then
            return unpack(r, 1, 5)
        end
    end

    return pcall(fn, ...)
end

-- is `probe` (a party member) in a quest group this small? (the camp moves inside a zone ask findCamp themselves)
function H.quietGroup(probe, size)
    if not H.quietSize(size) or type(probe) ~= 'userdata' and type(probe) ~= 'table' then
        return false
    end

    local ok, yes = pcall(function()
        local id = (probe:getPartyLeader() or probe):getID()
        local st = state[id]
        if not (st and st.hunt and st.hunt.questGroup) then
            return false
        end

        local last = H.quietAsked[id]
        H.quietAsked[id] = now()
        return not last or now() - last >= H.QUIET_AGAIN
    end)
    return ok and yes == true
end

-- the monsters that count for it in a zone ({ where it spawns, where it is }); kept a few seconds: one search asks often
H.loudKept = {}
function H.loudOnes(zoneId, mobs, lvl, probe)
    local key = zoneId .. ':' .. lvl
    local kept = H.loudKept[key]
    if kept and now() - kept.at < 5 then
        return kept.out
    end

    local out = {}
    for _, m in ipairs(mobs) do
        local ok, yes = pcall(function()
            return m:getMainLvl() >= lvl + H.QUIET_OVER and isEnemy(m) and m:isAlive() and senses.aggroesOn(m, probe or lvl)
        end)
        if ok and yes then
            out[#out + 1] = { H.spawnOf(m), m:getPos() }
        end
    end

    H.loudKept[key] = { at = now(), out = out }
    return out
end

function H.loudAt(spot, loud)
    local n, r2 = 0, H.QUIET_NEAR * H.QUIET_NEAR
    for _, l in ipairs(loud) do
        for _, p in ipairs(l) do
            if d2(p, spot) <= r2 and math.abs(p.y - spot.y) < H.QUIET_HIGH then
                n = n + 1
                break
            end
        end
    end

    return n
end

-- the words for the log: why `bot` leaned to zoneId ('' when nothing special)
function H.prefWhy(bot, zoneId, lvl)
    local ok, p = pcall(H.pickerOf, bot)
    if not ok then
        return ''
    end

    local _, why = H.zonePref(p, zoneId, lvl)
    return #why > 0 and ('; ' .. table.concat(why, ', ')) or ''
end

-- (2026-12-19: "we don't want 'high kills per hour'. At level 60, the monster kill takes a much longer time than a
-- level 20 party ... the value that is more important is the experience points per hour") a party's exp, from the
-- server's own reckoning: xi.experiencePoints.calculate is wrapped (H.hookExp) and each bot's share of every kill is
-- added to its party leader's hunt (expSum); the exp a bot loses when it falls (the server keeps it in its "expLost"
-- char var, from map.EXP_LOSS_LEVEL) comes off (expLoss). The era amount: before the server's EXP_RATE.
function H.onExp(member, res)
    local exp = type(res) == 'table' and tonumber(res.exp) or nil
    local st = exp and exp > 0 and state and state[member:getID()]
    local h = st and st.hunt
    if not h then
        return
    end

    local lh = h
    if not h.leaderOf then
        local L = member:getPartyLeader()
        local lst = L and state[L:getID()]
        lh = lst and lst.hunt or h
    end

    lh.expSum = (lh.expSum or 0) + exp
end

function H.hookExp()
    local XP = xi and xi.experiencePoints
    if type(XP) ~= 'table' or type(XP.calculate) ~= 'function' or XP.calculate == H.expWrap then
        return
    end

    local orig = XP.calculate
    H.expWrap = function(member, mob, data)
        local res = orig(member, mob, data)
        pcall(H.onExp, member, res)
        return res
    end
    XP.calculate = H.expWrap
end

pcall(H.hookExp)

function H.noteExpLoss(bot, st)
    local lossLvl = tonumber(xi and xi.settings and xi.settings.map and xi.settings.map.EXP_LOSS_LEVEL) or 31
    if bot:getMainLvl() < lossLvl then
        return
    end

    local lost = tonumber(bot:getCharVar('expLost')) or 0
    local h = st.hunt
    if lost <= 0 or not h then
        return
    end

    local lh = h
    if not h.leaderOf then
        local L = bot:getPartyLeader()
        local lst = L and state[L:getID()]
        lh = lst and lst.hunt or h
    end

    lh.expLoss = (lh.expLoss or 0) + lost
end

-- a party's net exp an hour for each member (nil: too short to tell)
function H.expRate(h, members, t)
    local secs = t - (h.startedAt or t)
    if secs < 300 or members < 1 then
        return nil
    end

    return ((h.expSum or 0) - (h.expLoss or 0)) / members * 3600 / secs
end

-- (2026-12-19) at a party's end every member remembers the zone: MEM_GOOD for MEM_GOOD_FOR s after exp an hour
-- MEM_GOOD_AT+ times the usual for its level (H.expUsual, learned from the parties' ends), MEM_BAD for MEM_BAD_FOR s
-- after MEM_BAD_AT or less. Hunts under MEM_MIN_MIN minutes, and quest and mission groups, teach nothing.
H.MEM_GOOD, H.MEM_GOOD_AT, H.MEM_GOOD_FOR = 1.4, 1.25, 6 * 3600
H.MEM_BAD, H.MEM_BAD_AT, H.MEM_BAD_FOR = 0.5, 0.6, 3 * 3600
H.MEM_MIN_MIN, H.USUAL_MIN, H.USUAL_KEEP = 20, 3, 0.8
H.expUsual = H.expUsual or {} -- [lowest level] = { rate, samples }
function H.rememberHunt(h, party, t, lvl)
    if h.questGroup or h.mission or t - (h.startedAt or t) < H.MEM_MIN_MIN * 60 then
        return nil
    end

    local rate = H.expRate(h, #party, t)
    if not rate then
        return nil
    end

    local u = H.expUsual[lvl]
    local ratio = (u and u[2] >= H.USUAL_MIN and u[1] > 0) and rate / u[1] or nil
    H.expUsual[lvl] = u and { u[1] * H.USUAL_KEEP + rate * (1 - H.USUAL_KEEP), u[2] + 1 } or { rate, 1 }
    if not ratio then
        return rate, nil
    end

    local f, for_ = nil, nil
    if ratio >= H.MEM_GOOD_AT then
        f, for_ = H.MEM_GOOD, H.MEM_GOOD_FOR
    elseif ratio <= H.MEM_BAD_AT then
        f, for_ = H.MEM_BAD, H.MEM_BAD_FOR
    end

    if f then
        for _, m in ipairs(party) do
            local mst = state and state[m:getID()]
            if mst then
                mst.zoneMem = mst.zoneMem or {}
                mst.zoneMem[h.zone] = { f = f, untilT = t + for_ }
            end
        end
    end

    return rate, ratio
end

-- (2026-12-17) the 16:11 session had 25 parties in Jugner (it holds 4) and 18-20
-- in La Theine, Konschtat, Buburimu and Valkurm: with every zone full partyArea still sends a party to the least full.
-- Now: every zone a party of `lvl` may go to (its band and the bands next to it, as partyArea draws them) holds its
-- full count of parties: no new party forms for it (formParty), and a bot that would look for one goes on with its
-- day instead for ROOM_WAIT (H.lookForParty, bots.lua H.noRoom). Returns full, the parties there, the zones
H.ROOM_EVERY, H.ROOM_WAIT = 30, 20 * 60
H.roomCache = H.roomCache or {}
function H.bandFull(lvl, t)
    t = t or now()
    local c = H.roomCache[lvl]
    if c and t < c[1] then
        return c[2], c[3], c[4]
    end

    local caps = {}
    for _, a in ipairs(PARTY_AREAS) do
        if lvl >= a[1] - H.SPREAD_NEAR and lvl <= a[2] + H.SPREAD_NEAR then
            local cap = H.zoneCap(a[3], lvl) -- (2026-12-19: from the spawn data; 0: no room for this level there)
            if cap > 0 then
                caps[a[3]] = cap
            end
        end
    end

    -- (2026-12-19) a zone with no camp for this level (H.noCamp) is no room for it
    local full, n, zones = true, 0, 0
    for zoneId, cap in pairs(caps) do
        local p = partiesIn(zoneId)
        n, zones = n + p, zones + 1
        if p < cap and not H.noCamp(zoneId, lvl, t) then
            full = false
        end
    end

    if zones == 0 then
        full = false
    end

    H.roomCache[lvl] = { t + H.ROOM_EVERY, full, n, zones }
    return full, n, zones
end

-- a bot told "no room" lately (H.lookForParty, formParty): it does something else than hunting (bots.lua)
function H.noRoom(bot, st)
    return st ~= nil and st.noRoomUntil ~= nil and now() < st.noRoomUntil and bot:getMainLvl() >= PARTY_MIN_LVL
end

-- (2026-12-17) a bot party's end, so a session shows how long parties last
function H.partyEndSay(bot, h, party, t, why)
    local okZ, zName = pcall(function()
        return GetZone(h.zone):getName()
    end)
    -- (2026-12-19) its exp an hour each, and what the members remember of the zone (H.rememberHunt)
    local lvl = bot:getMainLvl()
    for _, m in ipairs(party) do
        local ok, lv = pcall(function()
            return m:getMainLvl()
        end)
        if ok and type(lv) == 'number' then
            lvl = math.min(lvl, lv)
        end
    end

    local okR, rate, ratio = pcall(H.rememberHunt, h, party, t, lvl)
    local expText = ''
    if okR and rate then
        expText = string.format(', %d exp an hour each%s', math.floor(rate + 0.5),
            ratio and string.format(' (%d pct of the usual at Lv%d)', math.floor(ratio * 100 + 0.5), lvl) or '')
    end

    print(string.format("[bots] %s's party ends after %d min in %s (%d members, %s%s): everyone goes back to town",
        bot:getName(), math.floor((t - (h.startedAt or t)) / 60 + 0.5), okZ and zName or ('zone ' .. tostring(h.zone)), #party, why,
        expText))
end

-- (2026-12-27, a player: "Bots should avoid NM and HNM because they can't handle it") bots never pulled one (freeMob), but
-- one walked into their camps (Panzer Percival in Jugner twice, Trickster Kinetix in Qufim, one day's logs). An aggressive
-- NM counts as far too strong whatever its level: no camp near one that is up, the camp moves off when one comes close,
-- no far pulls and no chance taken on a link with one about. One that attacks anyway is fought back.
function H.isNM(mob)
    local ok, yes = pcall(function()
        return mob:isNM()
    end)
    return ok and yes == true
end

-- (2026-12-27, a player: "keep quest groups out of zones that are too strong for them") a quest group (2-3 bots, often no
-- healer) takes no zone where STRONG_SHARE or more of the aggressive monsters are STRONG_OVER+ levels over its lowest member
-- (of those that would notice it: down to STRONG_UNDER levels below it; no NM). From 171 quest groups in our logs (three
-- sessions, 20 and 27 Dec 2026): 0.48 deaths a group in such zones (31 groups), 0.21 in the others (140).
H.STRONG_SHARE, H.STRONG_OVER, H.STRONG_UNDER, H.STRONG_KEEP, H.STRONG_SIZE = 0.75, 4, 4, 3600, 6
H.aggroLevels = {} -- [zone id] = { at = time, [level] = aggressive monsters }
function H.strongShare(zoneId, lvl)
    local c = H.aggroLevels[zoneId]
    if not c or now() - c.at >= H.STRONG_KEEP then
        local ok, zone = pcall(GetZone, zoneId)
        if not ok or not zone or not senses then
            return 0
        end

        c = { at = now(), n = {} }
        for _, m in ipairs(mobsOf(zone)) do
            local okM, ml = pcall(function()
                return isEnemy(m) and not H.isNM(m) and senses.noticeRange(senses.info(m)) > 0 and m:getMainLvl() or 0
            end)
            if okM and type(ml) == 'number' and ml > 0 then
                c.n[ml] = (c.n[ml] or 0) + 1
            end
        end

        H.aggroLevels[zoneId] = c
    end

    local all, over = 0, 0
    for ml, n in pairs(c.n) do
        if ml >= lvl - H.STRONG_UNDER then
            all = all + n
            over = over + (ml >= lvl + H.STRONG_OVER and n or 0)
        end
    end

    return all > 0 and over / all or 0
end

-- true: this zone is too strong for the quest group a camp is looked for now (H.pickQuest, set by partyCampFor)
function H.tooStrongFor(zoneId, lvl, size)
    if not H.pickQuest or (type(size) == 'number' and size >= H.STRONG_SIZE) then
        return false
    end

    local share = H.strongShare(zoneId, lvl)
    if share < H.STRONG_SHARE then
        return false
    end

    if H.quietMax and H.quietMax ~= H.QUIET[1] then
        return true -- (said the first time round)
    end

    local okZ, name = pcall(function()
        return GetZone(zoneId):getName()
    end)
    print(string.format('[bots] a quest group of %s at Lv%d leaves %s out: %d pct of its aggressive monsters are Lv%d or more',
        tostring(size), lvl, okZ and name or tostring(zoneId), math.floor(share * 100 + 0.5), lvl + H.STRONG_OVER))
    return true
end

-- (2026-12-06) a zone and a camp for a party: the drawn zone; no camp there (none safe from strong roamers, no
-- monsters it would pull, no room): the next draw among the band's zones not tried yet; then its usual zone.
-- Returns zoneId, camp, chance, parties there (chance nil: its usual camp) - camp nil: nowhere
function H.partyCamp(huntLvl, size, probe, avoid, levels)
    local tried = {}
    if avoid then
        tried[avoid] = true -- (2026-12-06: a party leaving a zone it could not pull in goes to another one)
    end

    for _ = 1, 12 do
        local zoneId, chance, there = partyArea(huntLvl, nil, tried)
        if not zoneId then
            break
        end

        tried[zoneId] = true
        if not H.tooStrongFor(zoneId, huntLvl, size) then
            H.clearOnly = H.pickQuest and partiesIn(zoneId) >= H.zoneCap(zoneId, huntLvl) or nil
            local camp = H.findCamp(zoneId, huntLvl, size, probe, nil, nil, levels)
            H.clearOnly = nil
            if camp then
                return zoneId, camp, chance, there
            end

            H.markNoCamp(zoneId, huntLvl)
        end
    end

    -- its usual zone, only while it has room (2026-12-19)
    local main = mainArea(huntLvl)
    if not tried[main] and partiesIn(main) < zoneCap(main, huntLvl) and not H.noCamp(main, huntLvl) and not H.tooStrongFor(main, huntLvl, size) then
        local camp = H.findCamp(main, huntLvl, size, probe, nil, nil, levels)
        if camp then
            return main, camp, nil, nil
        end

        H.markNoCamp(main, huntLvl)
    end

    return nil, nil
end

local function areaFor(lvl, nation)
    local options = {}
    for _, a in ipairs(AREAS) do
        if lvl >= a[1] and lvl <= a[2] then
            for _, z in ipairs(a[3][nation] or a[3][0]) do
                options[#options + 1] = z
            end
        end
    end

    if #options == 0 then
        options = AREAS[#AREAS][3][nation] or AREAS[#AREAS][3][0]
    end

    return pick(options)
end

-- a camp: next to a monster of the right level, far from real players, on walkable ground.
-- (2026-12-05) and out of reach of the aggressive monsters around (where they stand and where they spawn), as players
-- chose a camp: the spot with the fewest of them when none is clear. `probe`: the party's weakest member (or a level).
-- (2026-12-05: "Bots should also be dispersed around the map ... not camp near each others ... and also not camp
-- near the player party") a party camps PARTY_SPACE yalms or more from every other party's camp (their hunting
-- circles, CAMP_RADIUS each, do not overlap), a bot alone SOLO_SPACE from a party's camp; both stay CAMP_SPACE + 20
-- from you and your party. A party's camp goes by the lowest monsters it may hunt ("a level 10 party should be focusing
-- on the lowest level monsters in the map first"). No spot that far from everyone: the one farthest from the others.
local PARTY_SPACE = 80
local SOLO_SPACE  = 45

local function campsIn(zoneId)
    local out = {}
    for _, st in pairs(state or {}) do
        local h = st.hunt
        if h and h.leaderOf and h.phase ~= 'member' and h.zone == zoneId and h.camp then
            out[#out + 1] = h.camp
        end
    end

    return out
end

-- (2026-12-16) the far look before a party gives its camp up (see the pull scan): yalms out, once per camp
H.PULL_FAR = 90
function H.farLook(bot, h, party)
    if #party < 2 or not h.camp or h.far == h.camp then
        return false
    end

    local foe = H.farDanger(bot, h, party, os.time())
    if foe then
        print(string.format("[bots] %s's party does not send its puller far out: %s Lv%d roams near its camp",
            bot:getName(), foe:getName(), foe:getMainLvl()))
        return false
    end

    h.far = h.camp
    print(string.format("[bots] %s's party looks farther out for a pull (up to %d yalms) before it gives its camp up",
        bot:getName(), H.PULL_FAR))
    return true
end

-- the far look on: the other parties' camps in the zone (nil: it looks as usual)
function H.farCamps(bot, h, party)
    if #party < 2 or not h.camp or h.far ~= h.camp or (h.empty or 0) < 3 then
        return nil
    end

    if H.farDanger(bot, h, party, os.time()) then
        return nil -- (it looks as usual meanwhile)
    end

    return H.otherCamps(bot, h)
end

-- the other parties' camps in the bot's zone
function H.otherCamps(bot, h)
    local others = {}
    for _, c in ipairs(campsIn(bot:getZoneID())) do
        if c ~= h.camp then
            others[#others + 1] = c
        end
    end

    return others
end

-- (2026-12-17, the 11:35 session: far pulls (60+ yalms) ended with a party death 2.9% of the time, near ones about
-- 1%: Lv12-15 parties' pullers ran out through Jugner's Lv24-25 Forest Tigers, 29 bots killed) no far look while an aggressive monster FAR_SAFE_OVER+ levels over the party's guard is alive within
-- PULL_FAR + FAR_SAFE_MARGIN yalms of its camp, as a player checks for the tiger before running out. Looked at once per
-- FAR_SAFE_EVERY s.
H.FAR_SAFE_OVER, H.FAR_SAFE_MARGIN, H.FAR_SAFE_EVERY = 6, 30, 10
function H.farDanger(bot, h, party, t)
    if h.farDangerAt and t < h.farDangerAt and h.farDangerOf == h.camp then
        local m = h.farDangerId and GetMobByID(h.farDangerId) or nil
        return (m and m:isAlive()) and m or nil
    end

    h.farDangerAt, h.farDangerOf, h.farDangerId = t + H.FAR_SAFE_EVERY, h.camp, nil
    local levels = H.partyLevels(party, h)
    local low = nil
    for _, m in ipairs(party) do
        local ok, lv = pcall(function()
            return m:getMainLvl()
        end)
        if ok and type(lv) == 'number' then
            low = math.min(low or lv, lv)
        end
    end

    local guard = (levels and levels.guard) or low
    if not guard or not h.camp then
        return nil
    end

    local okZ, zone = pcall(function()
        return bot:getZone()
    end)
    if not okZ or not zone then
        return nil
    end

    local r = H.PULL_FAR + H.FAR_SAFE_MARGIN
    for _, m in ipairs(mobsOf(zone)) do
        local ok, hit = pcall(function()
            return m:isAlive() and isEnemy(m) and (m:getMainLvl() >= guard + H.FAR_SAFE_OVER or H.isNM(m)) and
                d2(m:getPos(), h.camp) <= r * r and (not senses or senses.aggroesOn(m, low))
        end)
        if ok and hit then
            h.farDangerId = m:getID()
            return m
        end
    end

    return nil
end

-- (2026-12-17, the 11:35 session: 16 bots killed again by the monster that had just killed them, Beneaine 3 times in
-- 3 minutes: a bot back from its Home Point is set down at its party's camp, and the Forest Tiger was still there) its
-- killer is noted when it falls; back from its Home Point it waits there while that monster, BACK_OVER+ levels over it,
-- is alive within BACK_NEAR yalms of the camp, BACK_WAIT_MAX s at most, looking again every BACK_LOOK s
H.BACK_OVER, H.BACK_NEAR, H.BACK_WAIT_MAX, H.BACK_LOOK = 2, 60, 300, 15
function H.noteKiller(bot, st)
    st.killer = nil
    local k = xi.bots and type(xi.bots.killerOf) == 'function' and xi.bots.killerOf(bot, st.lastFoe) or nil
    if k then
        local ok, id, lv = pcall(function()
            return k:getID(), k:getMainLvl()
        end)
        if ok and id and lv then
            st.killer = { id = id, lvl = lv, nm = H.isNM(k) }
        end
    end
end

-- the killer still at the camp (in its zone): the monster, else nil
function H.killerAtCamp(bot, st, zoneId, camp)
    local k = st.killer
    if not k or not camp or (k.lvl < bot:getMainLvl() + H.BACK_OVER and not k.nm) then
        return nil
    end

    local m = GetMobByID(k.id)
    local ok, there = pcall(function()
        return m and m:isAlive() and m:getZoneID() == zoneId and d2(m:getPos(), camp) <= H.BACK_NEAR * H.BACK_NEAR
    end)
    return (ok and there) and m or nil
end

-- a monster at mp (dc: its squared distance to our camp) inside another party's hunting circle and nearer to that camp
-- (2026-12-19: that party's own reach, H.campReach)
function H.inOtherCamp(mp, dc, others)
    for _, c in ipairs(others) do
        local d = d2(mp, c)
        local r = (H.reachOf and H.reachOf[c]) or CAMP_RADIUS
        if d <= r * r and d < dc then
            return true
        end
    end

    return false
end

-- (2026-12-19: "I'm at Valkurm and there's a bot party ... mostly all level 20 ish ... killing crabs there but only 4
-- crabs spawn there and killing the crabs too fast") a party's hunting reach at its camp: the shortest, from CAMP_RADIUS
-- to PULL_FAR, REACH_STEP at a time, that holds REACH_NEED monsters it would pull (where they spawn, up or down: about
-- 40 kills an hour at a 5 minute respawn), none of them nearer another party's camp within that one's reach. Monsters
-- are sparse in the big fields (La Theine: Valkurm's number on 4 times its ground): the era's pullers ran out farther
-- there. CAMP_RADIUS while an aggressive monster FAR_SAFE_OVER+ levels over its guard roams near (H.farDanger); every
-- pull still passes the link / add / way checks. Looked at again every REACH_EVERY s (the other parties come and go).
H.REACH_NEED, H.REACH_STEP, H.REACH_EVERY = 5, 15, 120
H.reachOf = H.reachOf or setmetatable({}, { __mode = 'k' }) -- [camp table] = its party's reach
function H.campReach(bot, h, party, probe, lvl, levels, t)
    if not h.camp or #party < 3 or not probe then
        return CAMP_RADIUS
    end

    if h.reachCamp == h.camp and t < (h.reachAt or 0) then
        return h.reach or CAMP_RADIUS
    end

    h.reachCamp, h.reachAt = h.camp, t + H.REACH_EVERY
    local old, r, near, why = h.reach, CAMP_RADIUS, 0, nil
    local foe = H.farDanger(bot, h, party, t)
    if foe then
        why = string.format('%s Lv%d roams near', foe:getName(), foe:getMainLvl())
    else
        local okZ, zone = pcall(function()
            return bot:getZone()
        end)
        local others = H.otherCamps(bot, h)
        local dists = {}
        for _, m in ipairs(okZ and zone and mobsOf(zone) or {}) do
            local ok, sp = pcall(function()
                return isEnemy(m) and m:getSpawnPos()
            end)
            if ok and type(sp) == 'table' and sp.x then
                local dc = d2(sp, h.camp)
                if dc <= H.PULL_FAR * H.PULL_FAR and not H.inOtherCamp(sp, dc, others) then
                    local okF, fit = pcall(partyFit, probe, m, #party, lvl, levels)
                    if okF and fit then
                        dists[#dists + 1] = dc
                        if dc <= CAMP_RADIUS * CAMP_RADIUS then
                            near = near + 1
                        end
                    end
                end
            end
        end

        table.sort(dists)
        local need = dists[H.REACH_NEED]
        local d = need and math.sqrt(need) or H.PULL_FAR
        while r < d and r < H.PULL_FAR do
            r = r + H.REACH_STEP
        end

        r = math.min(r, H.PULL_FAR)
    end

    h.reach = r
    H.reachOf[h.camp] = r
    if r ~= (old or CAMP_RADIUS) then
        print(string.format("[bots] %s's party hunts out to %d yalms from its camp (%s)", bot:getName(), r,
            why or string.format('%d of its monsters spawn within %d yalms', near, CAMP_RADIUS)))
    end

    return r
end

-- (2026-12-05, 14:34: a party of bots "all standing there doing nothing": its camp moved 8
-- times in 3 minutes, anywhere in the zone, a pull was tried 608 yalms from it) `near`: a spot ({x, y, z}): monsters
-- within NEAR_CAMP of it first (a camp a party can walk to); none there: anywhere, as before
local NEAR_CAMP = 120 -- (2026-12-05: was 200; a party walked across half of Valkurm to it)

-- (2026-12-10, camp step 4) `only`: a camp table spot (bots_camps.lua): only its monsters ([mob id] = true, .name);
-- without it a party's camp comes from the camp table first (H.tableCamp), this finder when the table has none
local function findCamp(zoneId, lvl, partyLvl, probe, otherCamps, near, levels, only)
    -- (2026-12-30) a small quest group that moves its camp: a quiet one first (H.quietFirst)
    if not only and not H.quietMax and not H.pickQuest and H.quietGroup(probe, partyLvl) then
        H.pickQuest = true
        local ok, camp = H.quietFirst(H.findCamp, zoneId, lvl, partyLvl, probe, otherCamps, near, levels)
        H.pickQuest = false
        if not ok then
            error(camp, 0)
        end

        return camp
    end

    if partyLvl and not only and H.tableCamp then
        local okT, tableCamp = pcall(H.tableCamp, zoneId, lvl, partyLvl, probe, otherCamps, near, levels)
        if okT and tableCamp then
            return tableCamp
        end
    end

    local zone = GetZone(zoneId)
    if not zone then
        return nil
    end

    local players = realPlayersIn(zone)
    local lo, hi = levelRange(lvl, partyLvl, partyLvl and levels or nil)
    local others = otherCamps or campsIn(zoneId)
    local space = partyLvl and PARTY_SPACE or SOLO_SPACE

    local function nearPlayer(pos)
        for _, p in ipairs(players) do
            if d2(p:getPos(), pos) <= (CAMP_SPACE + 20) ^ 2 then
                return true
            end
        end

        return false
    end

    local candidates = {}
    for _, mob in ipairs(mobsOf(zone)) do
        local ml = mob:getMainLvl()
        if
            (not only or only[mob:getID()]) and
            ml >= lo and ml <= hi and isEnemy(mob) and mob:isAlive() and not mob:isNM() and
            not (xi.growNm ~= nil and xi.growNm.leave ~= nil and xi.growNm.leave[mob:getID()] == true) and -- (see freeMob)
            not nearPlayer(mob:getPos())
        then
            candidates[#candidates + 1] = mob
        end
    end

    if near and #candidates > 0 then
        local close = {}
        for _, m in ipairs(candidates) do
            if d2(m:getPos(), near) <= NEAR_CAMP * NEAR_CAMP then
                close[#close + 1] = m
            end
        end

        if #close > 0 then
            candidates = close
        end
    end

    -- (2026-12-11) a bot alone camps only by monsters it would fight (H.soloFit: decent challenge at most)
    if not partyLvl and probe ~= nil and type(probe) ~= 'number' and #candidates > 0 then
        local fit = {}
        for _, m in ipairs(candidates) do
            if H.soloFit(probe, m) ~= nil then
                fit[#fit + 1] = m
            end
        end

        candidates = fit
    end

    -- (2026-12-05, 17:06: a party in Tahrongi Canyon pulled nothing for 5 minutes: its camp was by the lowest
    -- monsters there, Lv9-11, easier than "decent challenge" to its Lv12, which it never pulls) a party camps only by
    -- monsters it would pull (partyFit by its weakest member)
    if partyLvl and type(probe) ~= 'number' and probe ~= nil and #candidates > 0 then
        local fit = {}
        for _, m in ipairs(candidates) do
            local okF, f = pcall(partyFit, probe, m, type(partyLvl) == 'number' and partyLvl or 3, lvl, levels)
            if okF and f ~= nil then
                fit[#fit + 1] = m
            end
        end

        candidates = fit
    end

    -- (2026-12-11) a party camped by
    -- the lowest monsters it fits 6 times in 10 (the 13:40 and 15:22 sessions: 58 of 151 Valkurm camps in its east end,
    -- 36 "beside Hill_Lizard"). Now any monster it fits can be the camp's, drawn by room (H.roomyPick below): the
    -- farther its spawn is from the other camps, the likelier. (Was: the lowest group, or 4 in 10 a tougher one.)
    local why = { fit = #candidates, camp = only and only.name, draw = (partyLvl and not only) and 'room' or nil }
    -- how far a spot is from the nearest other camp (and real player): big is good
    local function room(camp)
        local near = math.huge
        for _, c in ipairs(others) do
            near = math.min(near, d2(c, camp))
        end

        for _, p in ipairs(players) do
            near = math.min(near, d2(p:getPos(), camp))
        end

        return math.sqrt(near)
    end

    local mobs = mobsOf(zone)
    -- (2026-12-06: "a bot shouldn't be near a camp with high level strong roaming monsters ... They could go
    -- somewhere else") the morning's log: 17 of 59 bots that fell were killed by three Lv34 monsters roaming through the
    -- camps of Lv16-21 parties (Korroloka, Beadeaux, Ordelles). An aggressive monster far above the weakest member (the
    -- camp watch's levels: 7 for six, 6 for five, else 5) where it stands or where it spawns keeps every camp 50 yalms
    -- beyond its notice range; no such spot here: no camp (the party tries another zone of its band)
    local strong = {}
    if senses then
        local over = ({ [6] = 7, [5] = 6 })[type(partyLvl) == 'number' and partyLvl or 0] or 5
        for _, m in ipairs(mobs) do
            local okS, yes = pcall(function()
                return isEnemy(m) and m:isAlive() and (m:getMainLvl() >= lvl + over or H.isNM(m)) and senses.aggroesOn(m, probe or lvl)
            end)
            if okS and yes then
                local r = senses.noticeRange(senses.info(m)) + 50
                local okP, sp = pcall(function()
                    return m:getSpawnPos()
                end)
                strong[#strong + 1] = { p = m:getPos(), sp = okP and type(sp) == 'table' and sp.x ~= nil and sp or nil, r2 = r * r }
            end
        end

        -- (2026-12-12) and the night ones, from NIGHT_AHEAD before their time (H.nightStrong)
        for _, n in ipairs(H.nightStrong(zoneId, lvl + over)) do
            strong[#strong + 1] = { p = { x = n[1], y = 0, z = n[2] }, r2 = H.NIGHT_NEAR * H.NIGHT_NEAR }
        end

        -- (2026-12-16) where a member of a party fell on its way to camp to a monster far above it (H.onWayDeath)
        for _, d in ipairs(H.wayDangerFor(zoneId, lvl, now())) do
            strong[#strong + 1] = { p = { x = d.x, y = 0, z = d.z }, r2 = H.WAY_NEAR * H.WAY_NEAR }
        end
    end

    local function nearStrong(camp)
        for _, s in ipairs(strong) do
            if d2(s.p, camp) <= s.r2 or (s.sp and d2(s.sp, camp) <= s.r2) then
                return true
            end
        end

        return false
    end

    -- (2026-12-30) only by monsters with few strong aggressive ones around (a small quest group: H.quietFirst)
    local loud = H.quietMax and senses and H.loudOnes(zoneId, mobs, lvl, probe) or nil
    if loud then
        local quiet = {}
        for _, m in ipairs(candidates) do
            if H.loudAt(H.spawnOf(m), loud) < H.quietMax then
                quiet[#quiet + 1] = m
            end
        end

        candidates = quiet
    end

    local weights = H.roomWeights(candidates, room)
    local best, bestScore
    -- (2026-12-05: 24 tries, was 12 - with half the monsters by another party's camp, all 12 picks fell there about once
    -- in 4000 camp choices, and the party camped beside it; a spaced spot found returns at once, so this costs nothing then)
    for _ = 1, 24 do
        if #candidates == 0 then
            return nil
        end

        local anchor = H.roomyPick(candidates, weights)
        local mp = H.spawnOf(anchor) -- (2026-12-11: where it spawns, not where it roamed to)
        why.tries = (why.tries or 0) + 1
        for _ = 1, 6 do
            local a = math.random() * 2 * math.pi
            local r = 12 + math.random() * 10
            local spot = { x = mp.x + r * math.cos(a), y = mp.y, z = mp.z + r * math.sin(a) }
            local camp = zone:isNavigablePoint(spot) and not nearStrong(spot) and grounded(zone, spot)
            -- The monster may have roamed away from its spawn. Even a fallback camp must leave players room.
            if camp and not nearPlayer(camp) and not (loud and H.loudAt(camp, loud) >= H.quietMax) then
                local gap = room(camp)
                local risk = senses and #senses.campRisk(camp, mobs, probe or lvl) or 0
                if risk == 0 and gap >= space and not (loud and H.campBlocked and H.campBlocked(zoneId, camp)) then
                    H.noteCamp(zoneId, camp, why, anchor, gap, risk, space, true)
                    return camp
                end

                -- (spaced first, then the fewest aggressive ones near, then the most room)
                local fine = not (loud or H.clearOnly) or (gap >= space and not (H.campBlocked and H.campBlocked(zoneId, camp)))
                local score = (gap >= space and 0 or 1000) + risk * 100 - math.min(gap, space)
                if fine and (not best or score < bestScore) then
                    best, bestScore = camp, score
                    why.bestAnchor, why.bestGap, why.bestRisk = anchor, gap, risk
                end
            end
        end
    end

    if best then
        H.noteCamp(zoneId, best, why, why.bestAnchor, why.bestGap, why.bestRisk, space, false)
    end

    return best
end

H.findCamp = findCamp

-- (2026-12-11) a monster's spawn point (its position when the server cannot say)
function H.spawnOf(mob)
    local ok, sp = pcall(function()
        return mob:getSpawnPos()
    end)
    if ok and type(sp) == 'table' and sp.x ~= nil and sp.z ~= nil then
        return { x = sp.x, y = sp.y or mob:getPos().y, z = sp.z }
    end

    return mob:getPos()
end

-- (2026-12-11) each candidate's weight in the camp draw: its spawn's room (yalms to the nearest other camp or real
-- player, up to ROOM_CAP) squared, so the empty parts of a zone fill first; with no other camp, all the same
H.ROOM_CAP = 400
function H.roomWeights(candidates, room)
    local w = {}
    for i, m in ipairs(candidates) do
        local r = math.min(H.ROOM_CAP, room(H.spawnOf(m)))
        w[i] = 1 + r * r
    end

    return w
end

function H.roomyPick(candidates, weights)
    local total = 0
    for i = 1, #candidates do
        total = total + (weights[i] or 1)
    end

    local r = math.random() * total
    for i, m in ipairs(candidates) do
        r = r - (weights[i] or 1)
        if r <= 0 then
            return m
        end
    end

    return candidates[#candidates]
end
H.campsIn = campsIn
H.realPlayersIn = realPlayersIn

-- (2026-12-09) the last camps findCamp chose, with why, for the combat log's
-- CAMP line (it matches a camp by its spot). Steps 3-4 (the camp table) replace this with the camp's own name and reasons.
-- Cost: one small record per camp chosen.
H.campWhy = {}
function H.noteCamp(zoneId, camp, why, anchor, gap, risk, space, clean)
    pcall(function()
        local parts = {}
        if why.camp then
            parts[#parts + 1] = 'the camp table: ' .. why.camp
        end

        if anchor then
            parts[#parts + 1] = string.format('beside %s Lv%d', anchor:getName(), anchor:getMainLvl())
        end

        if why.draw == 'room' then
            parts[#parts + 1] = 'drawn by room (the farther from the other camps, the likelier)'
        elseif why.draw == 'higher' then
            parts[#parts + 1] = string.format('the 4-in-10 draw for tougher ones: Lv%d-%d (the lowest it fits: Lv%d)', why.from, why.to, why.low)
        elseif why.draw == 'lowest' then
            parts[#parts + 1] = string.format('the lowest it fits: Lv%d-%d', why.from, why.to)
        end

        parts[#parts + 1] = string.format('%d monsters fit it in the zone', why.fit or 0)
        parts[#parts + 1] = string.format('%d %s', why.tries or 1, (why.tries or 1) == 1 and 'try' or 'tries')
        if clean then
            parts[#parts + 1] = string.format('%d+ yalms from other camps, no aggressive monster near', space)
        else
            parts[#parts + 1] = string.format('no clear spot: the best one, %d yalms from the nearest camp (wanted %d), %d aggressive near',
                math.floor(gap or 0), space, risk or 0)
        end

        local list = H.campWhy
        list[#list + 1] = { at = os.time(), zone = zoneId, x = camp.x, z = camp.z, text = table.concat(parts, ', ') }
        if #list > 60 then
            table.remove(list, 1)
        end
    end)
end

-- goes out hunting now (alone); returns true when it is on its way (it zones)
function H.start(bot, st, minutes)
    local lvl = bot:getMainLvl()
    local zoneId = areaFor(lvl, nationOf(bot))
    local extras = xi.bots and xi.bots.extras or nil
    -- (2026-11-21) an area it died in lately is passed over when its level has another one (bots_memory.lua)
    if extras and extras.chooseArea then
        local okArea, z = pcall(extras.chooseArea, bot, zoneId, function()
            return areaFor(lvl, nationOf(bot))
        end)
        if okArea and type(z) == 'number' then
            zoneId = z
        end
    end

    -- (2026-12-28) not where it just found nothing to fight (H.leaveEmpty), when its level has another zone
    for _ = 1, 8 do
        if zoneId ~= st.emptyZone or now() >= (st.emptyUntil or 0) then
            break
        end

        zoneId = areaFor(lvl, nationOf(bot))
    end

    local camp = findCamp(zoneId, lvl, nil, bot)
    -- ... and not a camp next to where it died within the hour
    if camp and extras and extras.campOk then
        for _ = 1, 3 do
            local okCamp, fine = pcall(extras.campOk, bot, zoneId, camp)
            if not okCamp or fine ~= false then
                break
            end

            camp = findCamp(zoneId, lvl, nil, bot) or camp
        end
    end

    local okZ, zName = pcall(function()
        return GetZone(zoneId):getName()
    end)
    zName = okZ and zName or ('zone ' .. tostring(zoneId))
    if not camp then
        -- (2026-12-11: every decision in the log) no monster there it would fight alone (H.soloFit)
        print(string.format('[bots] %s (Lv%d %s) would hunt alone in %s, but finds no camp with monsters it can take', bot:getName(),
            lvl, jobOf(bot), zName))
        return false
    end

    prepare(bot)
    BotHeal(bot:getID(), false)
    st.life = nil
    st.hunt = { zone = zoneId, camp = camp, phase = 'find', untilT = now() + (minutes or rnd(HUNT_MINUTES[1], HUNT_MINUTES[2])) * 60, scanAt = 0, lastHP = 0 }
    print(string.format('[bots] %s (Lv%d %s) goes hunting alone in %s for %d min (alone it takes up to %s)', bot:getName(), lvl,
        jobOf(bot), zName, math.floor((st.hunt.untilT - now()) / 60), ({ 'incredibly easy prey', 'easy prey', 'decent challenge' })[H.soloCheckCap(bot)] or '?'))
    if bot:getZoneID() == zoneId then
        H.moveTo(bot:getID(), camp.x, camp.y, camp.z)
        return false
    end

    -- (2026-11-21) it runs to the town gate first and leaves from there (bots_gates.lua). The walk takes a
    -- while: if someone stands at that camp by then, it takes another one.
    if extras and extras.leave then
        local h = st.hunt
        local function go(b)
            local zone = GetZone(zoneId)
            for _, p in ipairs(zone and realPlayersIn(zone) or {}) do
                if d2(p:getPos(), h.camp) <= (CAMP_SPACE + 20) ^ 2 then
                    h.camp = findCamp(zoneId, lvl, nil, bot) or h.camp
                    break
                end
            end

            local g = grounded(GetZone(zoneId), h.camp)
            b:setPos(g.x, g.y, g.z, 0, zoneId)
        end

        local okLeave, walking = pcall(extras.leave, bot, st, zoneId, go)
        if okLeave and walking == true then
            return false -- (not zoning yet: bots.lua walks it to the gate, st.trip; st.hunt marks it as busy)
        end

        st.trip = nil -- (no gate walk: it leaves at once, as before)
    end

    local g = grounded(GetZone(zoneId), camp)
    bot:setPos(g.x, g.y, g.z, 0, zoneId)
    return true
end

-- how keen it is to go hunting (lower levels more: new characters want exp)
function H.wantsToHunt(bot)
    if H.warmingUp() then
        return false -- (the server just came up: town things first)
    end

    local lvl = bot:getMainLvl()
    local chance = lvl < 10 and 0.6 or (lvl < 30 and 0.45 or 0.3)
    return math.random() < chance
end

-- (2026-12-04) the bot wants exp: does it look for a party? true: it is seeking (H.tick invites it into a party
-- that forms). Either way it goes on with its day (bots.lua sends it hunting alone meanwhile): nobody waits in town.
-- After SEEK_GIVE_UP of looking it stops, until the next time it wants exp.
-- (2026-12-05: "If a bot goes to level, they have to have all of their gear equipped, especially a weapon ... If
-- they have no money, they start can craft or train on easy monsters for drops and sells the drops in auction house
-- until they acquire the gear they need") no weapon (a Monk has its fists): it buys one now if it has the gil; else it
-- does not look for a party, and goes on with its day (it hunts alone at its level, crafts, sells on the auction
-- house) until it buys one in town (bots_gear.lua check: a weapon first)
local function weaponOn(bot)
    local ok, yes = pcall(function()
        return bot:getMainJob() == 2 or bot:getEquipID(0) ~= 0
    end)
    return not ok or yes == true -- (cannot tell: as before)
end

local function armed(bot, st)
    local okG, gearMod = pcall(require, 'modules/custom/lua/bots_gear')
    local ok, has
    if okG and type(gearMod) == 'table' and gearMod.weaponFirst then
        ok, has = pcall(gearMod.weaponFirst, bot)
    else
        ok, has = true, weaponOn(bot) -- (no gear module: nothing to buy one with)
    end

    if ok and has == false then
        if not st.noWeaponSaid or now() - st.noWeaponSaid > 1800 then
            st.noWeaponSaid = now()
            local okN, name, gil = pcall(function()
                return bot:getName(), bot:getGil()
            end)
            if okN then
                print(string.format('[bots] %s has no weapon and not the gil for one: no party until it buys one (%d gil)', name, gil))
            end
        end

        return false
    end

    return true
end

H.armed = armed

function H.lookForParty(bot, st)
    local t = now()
    if H.warmingUp() then
        return false
    end
    if not st.seek and not armed(bot, st) then
        return false
    end
    if st.seek then
        if t - st.seek.since < SEEK_GIVE_UP then
            return true
        end

        st.seek = nil
        print(string.format('[bots] %s found no party in %d min: it stops looking for now', bot:getName(), math.floor(SEEK_GIVE_UP / 60)))
        return false
    end

    local lvl, want = bot:getMainLvl(), 0
    for _, w in ipairs(PARTY_WANT) do
        if lvl >= w[1] then
            want = w[2]
            break
        end
    end

    want = want * (SOLO_JOBS[jobOf(bot)] or 1)
    if want <= 0 or math.random() >= want then
        return false
    end

    if st.noRoomUntil and t < st.noRoomUntil then
        return false
    end

    local full, n, zones = H.bandFull(lvl, t)
    if full then
        st.noRoomUntil = t + H.ROOM_WAIT
        print(string.format('[bots] %s (Lv%d %s) would look for a party, but every zone for its level is full (%d parties in %d zones): it does something else',
            bot:getName(), lvl, jobOf(bot), n, zones))
        return false
    end

    st.seek = { since = t }
    print(string.format('[bots] %s (Lv%d %s) looks for a party', bot:getName(), lvl, jobOf(bot)))
    return true
end

-- the fewest bots a party of this level sets out with; waited: seconds its first one has been seeking
-- (2026-12-05: "parties level 10 and 11 can be 4 bots members, up to 6 if they want. There's no hard 6 members
-- for level 10 and 11") under Lv12 a party sets out with 4 at once (3 after FILL_WAIT), and wants 4 to 6 (partySize)
local function partyNeed(lvl, waited)
    if lvl < PARTY_MIN_LVL + 2 then
        return (waited or 0) >= FILL_WAIT and 3 or 4
    end

    return (waited or 0) >= FILL_WAIT and 3 or PARTY_FULL
end

-- the size a party wants to be: 6, or 4 to 6 under Lv12 (H.partyNeed)
function H.partySize(lvl)
    return lvl < PARTY_MIN_LVL + 2 and rnd(4, PARTY_FULL) or PARTY_FULL
end

H.partyNeed = partyNeed

function H.active(st)
    return st.hunt ~= nil
end

-- (2026-12-03) back from its market errand (bots.lua calls this once the market is done): back to its hunt
function H.resume(bot, st)
    local e = st.errand
    st.errand = nil
    if not e or bot:isDead() then
        return nil
    end

    local t = now()
    if e.role == 'solo' then
        if e.remaining < 60 then
            return nil -- (its time was up anyway: it stays in town)
        end

        local h = e.h
        h.untilT, h.phase, h.scanAt, h.lastHP, h.errandDone = t + e.remaining, 'find', t + 5, 0, true
        st.hunt = h
        print(string.format('[bots] %s goes back to its hunt (%d min left)', bot:getName(), math.floor(e.remaining / 60)))
        if bot:getZoneID() ~= h.zone then
            local g = grounded(GetZone(h.zone), h.camp)
            bot:setPos(g.x, g.y, g.z, 0, h.zone)
            return 'zoning'
        end

        H.moveTo(bot:getID(), h.camp.x, h.camp.y, h.camp.z)
        return nil
    end

    -- it was in a party: back only if that party still hunts, has room, and has time left
    local leader = GetPlayerByID(e.leaderId)
    local ls = state[e.leaderId]
    local lh = ls and ls.hunt or nil
    if not (leader and lh and lh.leaderOf and lh.untilT - t >= 60 and leader:getPartySize() < 6 and not leader:isDead()) then
        print(string.format('[bots] %s stays in town: its party has finished', bot:getName()))
        return nil
    end

    st.hunt = { zone = lh.zone, camp = lh.camp, phase = 'member', untilT = lh.untilT, errandDone = true, rejoin = e.leaderId, waitUntil = t + 90 }
    print(string.format('[bots] %s goes back to its party (%d min left on the party\'s timer)', bot:getName(), math.floor((lh.untilT - t) / 60)))
    if bot:getZoneID() ~= lh.zone then
        local g = grounded(GetZone(lh.zone), { x = lh.camp.x + 1, y = lh.camp.y, z = lh.camp.z + 1 })
        bot:setPos(g.x, g.y, g.z, 0, lh.zone)
        return 'zoning'
    end

    H.moveTo(bot:getID(), lh.camp.x + 1, lh.camp.y, lh.camp.z + 1)
    return nil
end

local function stopHunt(bot, st, goHome)
    local h = st.hunt
    st.hunt = nil
    if h and h.target then
        claimed[h.target] = nil
    end

    if bot:isEngaged() then
        BotAttackOff(bot:getID())
    end

    BotStop(bot:getID())
    if h and h.leaderOf then
        BotLeaveParty(bot:getID())
    end

    if goHome then
        return 'home'
    end
end

-- for the parts after this one
P.findCamp = findCamp
P.levelRange = levelRange
P.partyFit = partyFit
P.partyNeed = partyNeed
P.stopHunt = stopHunt
P.weaponOn = weaponOn
