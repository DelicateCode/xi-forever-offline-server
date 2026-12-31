-----------------------------------
-- FFXI Offline: bot players - nation missions at a natural pace. Used by bots_quests.lua (which does the trips).
--
-- (2026-12-28) Before: a mission was a small random pick that did not look at the level, so half the bots of level 25
-- and up were still rank 1. Now each bot has its own interest in its nation's story, kept for life ([Bot]Story), and
-- for each step of the story a level at which it feels like doing it: never under the level the mission needs. From
-- there on each time it chooses what to do there is a chance that it goes, and the chance grows with every level it is
-- behind. It is never forced, so bots of one level have different ranks.
--
-- A new level cap, a changed level or party size: only the table below. How much bots care: INTEREST. How fast:
-- settings/main.lua BOT_MISSION_RATE (1 = as here when it is not there, 2 = twice the chance, 0 = off: no missions of their own accord, only as a random pick).
-----------------------------------
local R = {}

R.MAX_LEVEL = 75

-- [rank it needs][number] = { level, bots in the party when its script has a boss fight }. party = 3: at least a tank,
-- a healer and a damage dealer (up to six come along when they are free).
-- Levels from guides: 2-3 level 25 (its arenas were capped there), 3-3 level 40, 4-1 45 to 50, 5-1 capped at 50 with a
-- party of six (its boss is level 45 in data/zones/qubia_arena), 5-2 55 to 60 or higher with a full party (the Shadow
-- Lord is level 60 in data/zones/throne_room), 6-1 from 60, 9-2 from 70. The others: between those.
R.MISSIONS = {
    [1] = { { 1, 3 }, { 8, 3 }, { 12, 3 } },
    [2] = { { 15, 3 }, { 20, 3 }, { 25, 3 } },
    [3] = { { 30, 3 }, { 35, 3 }, { 40, 3 } },
    [4] = { { 50, 6 } },
    [5] = { { 50, 6 }, { 60, 6 } },
    [6] = { { 60, 6 }, { 65, 6 } },
    [7] = { { 65, 6 }, { 70, 6 } },
    [8] = { { 70, 6 }, { 75, 6 } },
    [9] = { { 75, 6 }, { 75, 6 } },
}

-- share = of 100 bots; wait = levels over what a mission needs before it feels like doing it; never = the share of
-- them who stop caring at some rank
R.INTEREST = {
    { name = 'eager',        share = 20, wait = { 0, 2 },   never = 0 },
    { name = 'steady',       share = 45, wait = { 2, 10 },  never = 0 },
    { name = 'late',         share = 25, wait = { 8, 20 },  never = 0 },
    { name = 'hardly cares', share = 10, wait = { 20, 40 }, never = 0.35 },
}

R.CHANCE = { base = 0.06, perLevel = 0.02, most = 0.45 } -- each time it chooses what to do
R.RESUME = 0.8   -- a mission it accepted and could not finish (the server stopped, it died, no help): goes on with it
R.MOOD   = 0.4   -- after a mission: it feels like doing the next one too, when it is not too early for it
R.REPORT = 30 * 60

function R.rate()
    local ok, v = pcall(function()
        return xi.settings.main.BOT_MISSION_RATE
    end)
    v = ok and tonumber(v) or 1
    return math.max(0, math.min(5, v))
end

function R.on()
    return R.rate() > 0
end

local function entry(tier, num)
    local t = R.MISSIONS[tier]
    return t and (t[num] or t[#t]) or nil
end

function R.level(tier, num)
    local e = entry(tier, num)
    return e and e[1] or R.MAX_LEVEL
end

function R.party(tier, num)
    local e = entry(tier, num)
    return e and e[2] or 6
end

-- a number from 0 to 1 that stays the same for this bot and this step (no char var for each)
local function own(id, salt)
    local h = (id % 1000003) * 7919 + salt * 104729 + 12345
    for _ = 1, 3 do
        h = (h * 16807 + 11) % 2147483647
    end

    return h / 2147483647
end

-- its interest in the story: picked once, kept on the character. A bot whose goal is a nation rank is eager
function R.interest(bot, wantsRank)
    if wantsRank then
        return R.INTEREST[1]
    end

    local n = bot:getCharVar('[Bot]Story')
    if not R.INTEREST[n] then
        local total, roll = 0, nil
        for _, i in ipairs(R.INTEREST) do
            total = total + i.share
        end

        roll = math.random() * total
        n = #R.INTEREST
        for i, it in ipairs(R.INTEREST) do
            roll = roll - it.share
            if roll < 0 then
                n = i
                break
            end
        end

        bot:setCharVar('[Bot]Story', n)
    end

    return R.INTEREST[n]
end

-- the level at which it feels like doing the missions of this rank and number, or nil: it never will
function R.feelsAt(bot, m, wantsRank)
    local it, id = R.interest(bot, wantsRank), bot:getID()
    if it.never > 0 and own(id, 77) < it.never and m.tier > 1 + math.floor(own(id, 78) * 3) then
        return nil
    end

    local wait = it.wait[1] + own(id, m.tier) * (it.wait[2] - it.wait[1])
    return math.min(R.MAX_LEVEL, m.minLvl + math.floor(wait + 0.5))
end

-- the chance that it goes now (m: its next mission, its level and rank are enough for it)
function R.chance(bot, m, wantsRank, accepted)
    local rate = R.rate()
    if rate <= 0 then
        return 0
    end

    if accepted then
        return R.RESUME
    end

    local at = R.feelsAt(bot, m, wantsRank)
    local behind = at and bot:getMainLvl() - at or -1
    if behind < 0 then
        return 0
    end

    return math.min(R.CHANCE.most, R.CHANCE.base + R.CHANCE.perLevel * behind) * math.min(rate, 1 / R.CHANCE.most)
end

-- mission 2-3: the letter goes to one nation (part 1 or 2), then the other one with the dragon fight (4 after 1, 3
-- after 2), and back home (part 0) for rank 3. done(sub) -> true when that part is done. The part that is next, or nil
function R.threeNations(id, done)
    if done(0) then
        return nil -- (also the bots that did it in the wrong order before 2026-12-28)
    end

    if (done(1) and done(4)) or (done(2) and done(3)) then
        return 0
    end

    local first = own(id, 23) < 0.5 and 1 or 2
    if done(1) ~= done(2) then
        first = done(1) and 1 or 2
    end

    if not done(first) then
        return first
    end

    return first == 1 and 4 or 3
end

-- the ranks of the bots that are on, by level, for the log: "Lv20-29: 12 bots, rank 1 25%, rank 2 75%"
function R.report(list)
    local bands = {}
    for _, e in ipairs(list) do
        local b = math.floor(e.lvl / 10)
        bands[b] = bands[b] or { n = 0 }
        bands[b].n = bands[b].n + 1
        bands[b][e.rank] = (bands[b][e.rank] or 0) + 1
    end

    local lines = {}
    for b = 0, 9 do
        local c = bands[b]
        if c then
            local parts = {}
            for r = 1, 10 do
                if c[r] then
                    parts[#parts + 1] = string.format('rank %d %d%%', r, math.floor(c[r] * 100 / c.n + 0.5))
                end
            end

            lines[#lines + 1] = string.format('Lv%d-%d: %d bots, %s', b * 10, b * 10 + 9, c.n, table.concat(parts, ', '))
        end
    end

    return lines
end

return R
