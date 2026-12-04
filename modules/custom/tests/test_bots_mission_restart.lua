-- (2026-12-03) "Lua::addMission: player has a current mission (0)": 30-40 a session. A bot that gave up a nation
-- mission keeps it as its current one; its next pick is that same mission and Q.start accepted it again
-- (Mission:begin -> addMission), which the core refuses with the warning. Q.start and Q.completeNow now skip accepting
-- a mission that is already the bot's current one.
-- This test runs the real accept step of both (bots_quests.lua) against the core's addMission rule
-- (lua_base_entity.cpp: logs 0-2 have 65535 for "none", the others 0), then simulates bots doing their nation's
-- missions and the storylines with give-ups, and compares the progress with the unchanged accept step.
--   luajit test_bots_mission_restart.lua <server root> [seed]
local ROOT = assert(arg[1], 'usage: test_bots_mission_restart.lua <server root> [seed]')
local SEED = tonumber(arg[2]) or 1
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end
local function readAll(p) local f = assert(io.open(p, 'rb')); local s = f:read('*a'); f:close(); return (s:gsub('\r\n', '\n')) end

local src = readAll(ROOT .. '/modules/custom/lua/bots_quests.lua')
-- the pcall(function() ... end) around a begin call, as a function of the given arguments
local function acceptStep(beginLine, args)
    local at = assert(src:find(beginLine, 1, true), 'not found: ' .. beginLine)
    local head = '    pcall(function()\n'
    local a, last = nil, 1
    while true do
        local i = src:find(head, last, true)
        if not i or i > at then break end
        a, last = i, i + 1
    end
    local b = assert(src:find('\n    end)\n', at, true))
    return assert((loadstring or load)('local ' .. args .. ' = ...\n' .. src:sub(a, b + 9), '=bots_quests.lua accept'))
end
local startStep = acceptStep('job.item.obj:begin(bot)', 'bot, job')
local nowStep = acceptStep('item.obj:begin(bot)\n', 'bot, item, kind')
check(true, '1. the accept steps of Q.start and Q.completeNow are found')

-- the core
local NONE = function(log) return log > 2 and 0 or 65535 end
local warnings = 0
local function newBot()
    local bot = { cur = {}, done = {} }
    function bot:getCurrentMission(log) return self.cur[log] or NONE(log) end
    function bot:addMission(log, id)
        if (self.cur[log] or NONE(log)) ~= NONE(log) then warnings = warnings + 1 return end
        self.cur[log] = id
    end
    function bot:complete(log, id) self.done[log .. ':' .. id] = true; self.cur[log] = NONE(log) end
    return bot
end
local function mission(log, id)
    local o = { areaId = log, missionId = id }
    function o:begin(player) player:addMission(self.areaId, self.missionId) end
    return o
end
local function job(kind, log, id) return { kind = kind, item = { obj = mission(log, id) } } end
local function quest() local o = { questId = 15, areaId = 0, begun = 0 } function o:begin() self.begun = self.begun + 1 end return o end

-- 2-11: the cases, in Q.start and in Q.completeNow
local function both(label, setup, j, wantBegin)
    for n, step in ipairs({ startStep, nowStep }) do
        local bot = newBot()
        setup(bot)
        warnings = 0
        local before = bot.cur[j.item.obj.areaId]
        local began = false
        local realBegin = j.item.obj.begin
        j.item.obj.begin = function(self, p) began = true; return realBegin(self, p) end
        if n == 1 then step(bot, j) else step(bot, j.item, j.kind) end
        j.item.obj.begin = realBegin
        check(began == wantBegin and warnings == 0,
            string.format('%s (%s): begin %s, %d warnings', label, n == 1 and 'Q.start' or 'Q.completeNow', tostring(began), warnings))
    end
end
both('2. nation mission it already has: not accepted again', function(b) b.cur[0] = 1 end, job('mission', 0, 1), false)
both('3. nation mission 1-1 (id 0) it already has: not accepted again', function(b) b.cur[1] = 0 end, job('mission', 1, 0), false)
both('4. nation mission, none current: accepted', function() end, job('mission', 0, 1), true)
both('5. Zilart mission it already has: not accepted again', function(b) b.cur[3] = 5 end, job('mission', 3, 5), false)
both('6. Promathia mission 0, none current (0 means none there): accepted', function() end, job('mission', 6, 0), true)
both('7. a quest: accepted as before', function() end, { kind = 'quest', item = { obj = quest() } }, true)
-- (the next two can't count a warning: their begin has no addMission)
for n, step in ipairs({ startStep, nowStep }) do
    local o = { begun = 0 } function o:begin() self.begun = self.begun + 1 end
    local bot = newBot()
    if n == 1 then step(bot, { kind = 'mission', item = { obj = o } }) else step(bot, { obj = o }, 'mission') end
    check(o.begun == 1, '8. a special trip with no mission ids: begun as before (' .. n .. ')')
    local o2 = mission(0, 1)
    local broken = newBot()
    function broken:getCurrentMission() error('no such call') end
    local began = false
    local realBegin = o2.begin
    o2.begin = function(self, p) began = true end
    if n == 1 then step(broken, { kind = 'mission', item = { obj = o2 } }) else step(broken, { obj = o2 }, 'mission') end
    check(began, '9. getCurrentMission failing: accepted as before (' .. n .. ')')
end

-- 10-12: simulation. 300 bots, 3 nations + 2 storylines, 8 missions each; a picked mission is finished (70%) or
-- given up (30%) and picked again later, as bots_quests does (the first mission not done).
local function simulate(step)
    math.randomseed(SEED)
    warnings = 0
    local finished, starts, restarts = 0, 0, 0
    for i = 1, 300 do
        local bot = newBot()
        local nation = i % 3
        local logs = { nation, 3, 6 }
        local tried = {}
        for _ = 1, 40 do
            local log = logs[math.random(#logs)]
            local nextId
            for id = 0, 7 do if not bot.done[log .. ':' .. id] then nextId = id break end end
            if nextId then
                local key = log .. ':' .. nextId
                if tried[key] and not (log > 2 and nextId == 0) then restarts = restarts + 1 end -- (0 is "none" there: no warning)
                tried[key] = true
                starts = starts + 1
                step(bot, job('mission', log, nextId))
                if math.random() < 0.7 and bot:getCurrentMission(log) == nextId then
                    bot:complete(log, nextId)
                    finished = finished + 1
                end
            end
        end
    end
    return warnings, finished, starts, restarts
end
local plain = function(bot, j) pcall(function() j.item.obj:begin(bot) end) end -- (the accept step before the fix)
local w0, f0, s0, r0 = simulate(plain)
local w1, f1, s1, r1 = simulate(startStep)
io.write(string.format('   before: %d starts (%d restarts), %d finished, %d warnings\n', s0, r0, f0, w0))
io.write(string.format('   after:  %d starts (%d restarts), %d finished, %d warnings\n', s1, r1, f1, w1))
check(w0 > 0 and w0 == r0, '10. before: one warning per restart of a mission the bot still had (' .. w0 .. ' / ' .. r0 .. ')')
check(w1 == 0, '11. after: no warnings (' .. w1 .. ')')
check(f1 == f0 and s1 == s0, '12. after: the same missions started and finished as before')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
