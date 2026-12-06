-----------------------------------
-- Bot players: "Live" quests (handoff L2). Loads after bots_live.lua (modules/init.txt);
-- its data is bots_live_quests_data.lua. Mode: bots_live.lua L.FEATURES.quests ('off' / 'watch' / 'on').
--
-- bots_quests.lua completes a quest by calling its script's quest:complete after a trip (travel + a generic hunt):
-- the full reward with none of the quest's steps (trades, NM fights, kill counts, prerequisites). That is fine for
-- most quests (gil, key items, common gear), but not for strong rewards (AF, Deathbringer, Maat's Cap ...).
-- This file, using bots_live_quests_data.lua (generated from the audit's quest risk table):
--   * in every growth setting: lets only the right job take an AF quest (retail rule; a fix, not a limit).
--     bots_quests only checks files named <JOB>_AF<n>, so e.g. Ninja Hakama, Drachen Brais or Healer's Duckbills
--     could go to any job;
--   * under Live only (growth off): holds back the quests whose high-value reward needs a real fight or real drops
--     (63 scripts), until bots can do those steps for real. How far bots progress on their own in the other growth
--     settings is the maintainer's call, so those are left as they are.
-- How: bots_quests asks Q.catalog() when it picks a quest (pickQuest, via Q.available / Q.start / Q.completeNow). We
-- remember which bot is picking and return a filtered view of the catalog for it. Missions are not changed.
-- Logs (grep "[bots-live] quests"): the catalog summary once, and in watch mode every pick it would have refused.
-----------------------------------
local L = require('modules/custom/lua/bots_live')
if L.questsInstalled then
    return
end

local okQ, Q = pcall(require, 'modules/custom/lua/bots_quests')
local okD, DATA = pcall(require, 'modules/custom/lua/bots_live_quests_data')
if not okQ or type(Q) ~= 'table' or type(Q.catalog) ~= 'function' then
    L.log('quests', 'bots_quests.lua not found or changed: Live quests not installed')
    return
end

if not okD or type(DATA) ~= 'table' then
    L.log('quests', 'bots_live_quests_data.lua missing: Live quests not installed')
    return
end

L.questsInstalled = true
local held, jobs = DATA.held or {}, DATA.jobs or {}

-- "scripts/quests/bastok/Blade_of_Death.lua" (any prefix, either slash) -> "quests/bastok/Blade_of_Death.lua"
local function keyOf(file)
    local f = tostring(file or ''):gsub(string.char(92), '/') -- (a backslash)
    f = f:match('scripts/(.+)$') or f
    -- (the server lists scripts by module name, without .lua: seen in-game 2026-12-01 as 0 matches)
    if not f:find('%.lua$') then
        f = string.format('%s.lua', f)
    end

    return f
end

-- why this bot may not take this quest under Live, or nil
local function refusal(bot, q)
    local key = keyOf(q.file)
    if held[key] and L.live() then
        return string.format('held: %s', held[key])
    end

    local need = jobs[key]
    if need then
        local job = L.jobName(bot)
        if not job or not need[job] then
            local list = {}
            for j in pairs(need) do
                list[#list + 1] = j
            end

            table.sort(list)
            return string.format('AF quest for %s, bot is %s', table.concat(list, '/'), tostring(job))
        end
    end

    return nil
end

local picking = nil  -- the bot bots_quests is choosing for right now
local views = {}     -- [job] = { src = catalog.quests, view = filtered catalog }
local summarized = false

local catalog = Q.catalog
Q.catalog = function(...)
    local c = catalog(...)
    if not summarized and type(c) == 'table' and type(c.quests) == 'table' then
        summarized = true
        local h, a = 0, 0
        for _, q in ipairs(c.quests) do
            local key = keyOf(q.file)
            if held[key] then
                h = h + 1
            elseif jobs[key] then
                a = a + 1
            end
        end

        L.log('quests', string.format('catalog: %d quests; under Live %d held back, %d more AF quests job-checked (mode %s, Live %s)',
            #c.quests, h, a, L.mode('quests'), tostring(L.live())))
    end

    if
        not picking or
        L.mode('quests') ~= 'on' or
        type(c) ~= 'table' or
        type(c.quests) ~= 'table'
    then
        return c
    end

    local job = string.format('%s%s', L.jobName(picking) or '?', L.live() and ':live' or '') -- (the view depends on both)
    local v = views[job]
    if not v or v.src ~= c.quests then
        local list = {}
        for _, q in ipairs(c.quests) do
            if not refusal(picking, q) then
                list[#list + 1] = q
            end
        end

        v = { src = c.quests, view = setmetatable({ quests = list }, { __index = c }) }
        views[job] = v
    end

    return v.view
end

local function pack(...)
    return { n = select('#', ...), ... }
end

-- run f for this bot with `picking` set (restored even on error)
local function as(bot, f, ...)
    local prev = picking
    picking = bot
    local r = pack(pcall(f, bot, ...))
    picking = prev
    if not r[1] then
        error(r[2], 0)
    end

    return unpack(r, 2, r.n)
end

for _, name in ipairs({ 'available', 'start', 'completeNow' }) do
    local f = Q[name]
    if type(f) == 'function' then
        Q[name] = function(bot, ...)
            return as(bot, f, ...)
        end
    end
end

-- watch mode: log the quests a bot starts that Live would refuse (and, when on, confirm nothing slipped through)
local start = Q.start
Q.start = function(bot, st, ...)
    local r = pack(start(bot, st, ...))
    local q = type(st) == 'table' and st.quest and st.quest.kind == 'quest' and st.quest.item or nil
    if q and q.file and L.mode('quests') ~= 'off' then
        local why = refusal(bot, q)
        if why then
            L.log('quests', string.format('%s %s "%s" (Lv%d %s): %s', bot:getName(),
                L.mode('quests') == 'on' and 'STARTED DESPITE THE RULE' or 'WOULD NOT start', q.name or keyOf(q.file), bot:getMainLvl(),
                L.jobName(bot) or '?', why))
        end
    end

    return unpack(r, 1, r.n)
end

local heldCount, jobsCount = 0, 0
for _ in pairs(held) do
    heldCount = heldCount + 1
end

for _ in pairs(jobs) do
    jobsCount = jobsCount + 1
end

L.log('quests', string.format('installed: %d held back, %d AF job checks (mode %s)', heldCount, jobsCount, L.mode('quests')))
