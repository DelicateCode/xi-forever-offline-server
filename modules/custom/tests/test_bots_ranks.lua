-- Nation missions at a natural pace (bots_ranks.lua, bots_quests.lua). (2026-12-28)
-- The real quest code with stand-in bots and the real missions' order, levels and party sizes.
--   luajit test_bots_ranks.lua <server root> [seed]
local ROOT = arg and arg[1] or '.'
math.randomseed(tonumber(arg and arg[2]) or 7)
package.path = ROOT .. '/?.lua;' .. package.path
local passed, failed = 0, 0
local function check(ok, label)
    if ok then passed = passed + 1 else failed = failed + 1; print('FAIL: ' .. label) end
end
local realPrint = print
xi = { settings = { main = {} } }
local players = {}
GetPlayerByID = function(id) return players[id] end
BotChat, BotMoveTo, BotHeal, BotIsMoving = function() end, function() end, function() end, function() return false end
local R = require('modules/custom/lua/bots_ranks')
local Q = dofile(ROOT .. '/modules/custom/lua/bots_quests.lua')
local state, warm = {}, false
Q.setup(state, { warmingUp = function() return warm end }, {})
print = function() end

-- the nations' missions, as bots_quests.lua reads them from the scripts (24 each; ids as in globals/missions.lua)
local ORDER = { { 1, 1 }, { 1, 2 }, { 1, 3 }, { 2, 1 }, { 2, 2 }, { 2, 3, 0 }, { 2, 3, 1 }, { 2, 3, 2 }, { 2, 3, 3 }, { 2, 3, 4 },
    { 3, 1 }, { 3, 2 }, { 3, 3 }, { 4, 1 }, { 5, 1 }, { 5, 2 }, { 6, 1 }, { 6, 2 }, { 7, 1 }, { 7, 2 }, { 8, 1 }, { 8, 2 }, { 9, 1 }, { 9, 2 } }
local FIGHT = { ['1-3-0'] = true, ['2-3-3'] = true, ['2-3-4'] = true, ['5-1-0'] = true, ['5-2-0'] = true, ['7-2-0'] = true, ['9-2-0'] = true }
local done = {} -- every mission done: { id, tier, num, sub, lvl, rankBefore }
local cat = { quests = {}, missions = {}, lines = { zilart = {}, cop = {}, toau = {} } }
for nation = 0, 2 do
    cat.missions[nation] = {}
    for i, o in ipairs(ORDER) do
        local m = { file = nation .. '/' .. i, tier = o[1], num = o[2], sub = o[3] or 0, name = 'M' .. i, giver = { x = 0, y = 0, z = 0, zone = 230 },
                    minLvl = R.level(o[1], o[2]), need = R.party(o[1], o[2]) }
        m.party = FIGHT[m.tier .. '-' .. m.num .. '-' .. m.sub] or false
        m.obj = { areaId = nation, missionId = i - 1 }
        function m.obj:begin(b) b:addMission(nation, i - 1) end
        function m.obj:complete(b)
            assert(b.cur == i - 1, 'completed a mission that is not its current one')
            done[#done + 1] = { id = b.id, tier = m.tier, num = m.num, sub = m.sub, lvl = b.lvl, rank = b.rank }
            b.done[i - 1], b.cur = true, 65535
            if m.tier >= 4 and m.num == (m.tier == 4 and 1 or 2) then b.rank = m.tier + 1 end -- (the scripts' reward)
            if m.tier <= 3 and m.num == 3 and m.sub == 0 then b.rank = m.tier + 1 end
            return true
        end
        cat.missions[nation][i] = m
    end
end
Q.catalog = function() return cat end

local warnings = 0
local function bot(id, lvl)
    local b = { id = id, lvl = lvl, rank = 1, cur = 65535, done = {}, vars = {}, nation = id % 3 }
    function b:getID() return self.id end
    function b:getName() return 'B' .. self.id end
    function b:getMainLvl() return self.lvl end
    function b:getMainJob() return 1 end
    function b:getNation() return self.nation end
    function b:getRank() return self.rank end
    function b:setRank(r) self.rank = r end
    function b:isAlive() return true end
    function b:getZoneID() return 230 end
    function b:getCharVar(k) return self.vars[k] or 0 end
    function b:setCharVar(k, v) self.vars[k] = v end
    function b:hasCompletedMission(_, i) return self.done[i] == true end
    function b:getCurrentMission() return self.cur end
    function b:addMission(_, i) if self.cur ~= 65535 then warnings = warnings + 1 return end self.cur = i end
    function b:delMission(_, i) if self.cur == i then self.cur = 65535 end end
    players[id], state[id] = b, state[id] or {}
    return b
end

-- 1. the table: levels never go down along the story, the rule for rank 5
local last, up = 0, true
for _, o in ipairs(ORDER) do up, last = up and R.level(o[1], o[2]) >= last, R.level(o[1], o[2]) end
check(up, 'the levels never go down along the story')
check(R.level(4, 1) >= 50 and R.level(5, 1) >= 50 and R.party(5, 1) == 6 and R.party(5, 2) == 6, 'rank 5 from level 50, 5-1 and 5-2 with six')

-- 2. the interest: kept, all four kinds, near their shares
local kinds = {}
for id = 1, 4000 do
    local b = bot(id, 1)
    local a = R.interest(b)
    kinds[a.name] = (kinds[a.name] or 0) + 1
    if R.interest(b) ~= a then check(false, 'the interest changed') end
end
for _, i in ipairs(R.INTEREST) do
    check(math.abs((kinds[i.name] or 0) / 40 - i.share) < 3, i.name .. ': about ' .. i.share .. '% (' .. (kinds[i.name] or 0) / 40 .. ')')
end

-- 3. the chance: none before it feels like it, more with each level, never sure
local b = bot(5001, 1)
b.vars['[Bot]Story'] = 2
local m13 = cat.missions[b.nation][3]
local at = R.feelsAt(b, m13)
check(at >= 14 and at <= 22, 'a steady bot feels like 1-3 (level 12) from 14 to 22: ' .. at)
b.lvl = at - 1
check(R.chance(b, m13) == 0, 'a level before: it does not go')
local prev, grows = 0, true
for l = at, at + 15 do b.lvl = l; local c = R.chance(b, m13); grows, prev = grows and c > prev, c end
check(grows and prev < 1, 'the chance grows with each level and is never sure (' .. prev .. ')')
b.lvl = 75
check(R.chance(b, m13) <= R.CHANCE.most, 'at most ' .. R.CHANCE.most)

-- 4. mission 2-3
for _, first in ipairs({ 1, 2 }) do
    local d = { [first] = true }
    local f = function(s) return d[s] == true end
    check(R.threeNations(9, f) == (first == 1 and 4 or 3), 'after visit ' .. first .. ': the other nation with the dragon')
    d[first == 1 and 4 or 3] = true
    check(R.threeNations(9, f) == 0, 'then home for rank 3')
    d[0] = true
    check(R.threeNations(9, f) == nil, 'then no part is left')
end
check(R.threeNations(9, function(s) return s == 0 end) == nil, 'a bot with rank 3 from the old order: no part left')
local old = bot(5002, 30)
old.rank, old.vars['[Bot]Story'], old.nation = 3, 1, 0
for i = 0, 5 do old.done[i] = true end
Q.completeNow(old, true)
check(old.done[10] == true, 'a bot from the old order goes on with 3-1')

-- 5. a trip that was cut off: it goes on with it
local cut = bot(5003, 12)
cut.vars['[Bot]Story'], cut.done[0], cut.cur = 4, true, 1
local n = 0
for _ = 1, 1000 do n = n + (Q.nationCalls(cut, false) and 1 or 0) end
check(n > 730 and n < 870, 'an accepted mission is gone on with (' .. n .. ' of 1000)')
-- a part of 2-3 of the old order as its current mission: put away, no warning
local mid = bot(5004, 25)
mid.rank, mid.cur, mid.vars['[Bot]Story'] = 2, 5, 1
for i = 0, 4 do mid.done[i] = true end
warnings = 0
Q.completeNow(mid, true)
check((mid.done[6] or mid.done[7]) and mid.rank == 2 and warnings == 0, 'the old order\'s 2-3 in progress: its first visit, still rank 2')

-- 6. warming up: no mission with a party; off: as before
local w = bot(5005, 30)
w.vars['[Bot]Story'], w.nation = 1, 0
w.done[0], w.done[1], w.cur = true, true, 2
warm = true
n = 0
for _ = 1, 200 do n = n + (Q.nationCalls(w, false) and 1 or 0) end
check(n == 0, 'the first minutes: no boss mission')
warm = false
xi.settings.main.BOT_MISSION_RATE = 0
for _ = 1, 200 do n = n + (Q.nationCalls(w, false) and 1 or 0) end
check(n == 0, 'BOT_MISSION_RATE 0: the nation never calls')
xi.settings.main.BOT_MISSION_RATE = nil

-- 7. away, a boss mission needs its six
for id in pairs(players) do players[id], state[id] = nil, nil end
local five = bot(6000, 52)
five.rank, five.nation, five.vars['[Bot]Story'] = 5, 0, 1
for i = 0, 13 do five.done[i] = true end
for i = 1, 4 do bot(6000 + i, 50) end
Q.completeNow(five, true)
check(not five.done[14], '5-1 with five of its level around: not done')
bot(6005, 49)
Q.completeNow(five, true)
check(five.done[14] == true, '... with six: done')

-- 8. a world of bots that levels from 1 to 75. About 10 choices per level (measured in the logs, 2026-12-28), one in
-- ten a quest or mission by its personality, 61% of the trips finished (277 of 457 in the logs)
for id in pairs(players) do players[id], state[id] = nil, nil end
done = {}
for i = 1, 6 do bot(9000 + i, 75) end -- (help is around)
local N, spread, started = 2400, {}, 0
for id = 1, N do
    local p = bot(id, 1)
    local goal = math.random() < 0.16
    for lvl = 1, 75 do
        p.lvl = lvl
        for _ = 1, 10 do
            local called = Q.nationCalls(p, goal)
            if (called or math.random() < 0.1) then
                started = started + 1
                if math.random() < 0.61 then Q.completeNow(p, called or goal) end
            end
        end
        if lvl % 5 == 0 then
            spread[lvl] = spread[lvl] or {}
            spread[lvl][p.rank] = (spread[lvl][p.rank] or 0) + 1
        end
    end
    players[id], state[id] = nil, nil
end
local okLvl, okOrder, okRank = true, true, true
local seen = {}
for _, d in ipairs(done) do
    okLvl = okLvl and d.lvl >= R.level(d.tier, d.num)
    okRank = okRank and d.rank == d.tier
    local k = d.tier * 100 + d.num * 10 + (d.sub == 0 and 9 or 0)
    okOrder = okOrder and k >= (seen[d.id] or 0)
    seen[d.id] = k
end
check(okLvl, 'no mission under its level (' .. #done .. ' missions)')
check(okOrder and okRank, 'every mission in its order, at its own rank')
check(warnings == 0, 'no "has a current mission" warnings (' .. warnings .. ')')
for _, lvl in ipairs({ 15, 20, 25, 30, 40, 50, 60, 70, 75 }) do
    local parts, kindsHere = {}, 0
    for r = 1, 10 do
        local c = (spread[lvl][r] or 0) * 100 / N
        parts[#parts + 1] = string.format('%5.1f', c)
        kindsHere = kindsHere + (c >= 3 and 1 or 0)
    end
    realPrint('   Lv' .. lvl .. '  rank 1-10 %: ' .. table.concat(parts, ' '))
    if lvl >= 20 then check(kindsHere >= 2, 'Lv' .. lvl .. ': more than one rank') end
end
check((spread[30][1] or 0) / N < 0.25, 'level 30: rank 1 is the exception')
local high = 0
for r = 4, 10 do high = high + (spread[30][r] or 0) end
check(high == 0, 'level 30: nobody over rank 3')
high = 0
for r = 5, 10 do high = high + (spread[45][r] or 0) end
check(high == 0, 'level 45: nobody at rank 5')
-- 9. the report
local lines = R.report({ { lvl = 25, rank = 1 }, { lvl = 29, rank = 2 }, { lvl = 31, rank = 3 } })
check(lines[1] == 'Lv20-29: 2 bots, rank 1 50%, rank 2 50%' and #lines == 2, 'the report by level')

realPrint(string.format('%d passed, %d failed', passed, failed))
if failed > 0 then os.exit(1) end
