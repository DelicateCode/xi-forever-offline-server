-- (2026-12-20) the role watcher (bots_hunt_roles.lua, log only) and quest groups that take in nobody (bots_hunt_parties.lua
-- topUp).
--   luajit test_bots_roles.lua <server root>
local root = assert(arg[1], 'usage: test_bots_roles.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n')
    end
end

local HT = dofile(root .. '/modules/custom/tests/bots_hunt_text.lua')
local hunt = HT.text(root)
check(HT.compiles(root), 'the hunting parts compile')

-- quest groups ----------------------------------------------------------------------------------------------------
check(hunt:find('if leader and leader:isAlive() and not lh.questGroup and (lh.untilT or 0) - t >= TOP_UP_LEFT then', 1, true) ~= nil,
    'topUp: a quest group takes in nobody')
check(hunt:find('and not (short and state[b:getID()].seek) then', 1, true) ~= nil, 'topUp: a mission party still takes in no seeker')
check(hunt:find('pcall(H.roleSample, seekers, t)', 1, true) and hunt:find('        H.roleWatch(t)\n', 1, true) ~= nil,
    'H.tick shows the watcher who seeks a party')
local names = HT.parts(root)
check(names[#names] == 'roles', 'bots_hunt.lua loads the roles part', names[#names])

-- the watcher -----------------------------------------------------------------------------------------------------
local said = {}
local realPrint = print
print = function(s) said[#said + 1] = s end
local H, P = {}, { onSetup = {}, onSetCraft = {} }
assert(loadfile(root .. '/modules/custom/lua/bots_hunt_roles.lua'))(H, P)
local state = {}
P.onSetup[1](state)
local styles = {}
P.onSetCraft[1]({ personality = function(bot) return { style = styles[bot:getID()] or 'crafter' } end })

local JOB = { WAR = 1, MNK = 2, WHM = 3, BLM = 4, RDM = 5, THF = 6, PLD = 7, NIN = 13 }
local nextId = 0
local function bot(name, job, lvl, levels, opts)
    nextId = nextId + 1
    local id = nextId
    opts = opts or {}
    styles[id] = opts.style
    state[id] = { seek = { since = opts.since or 0 } }
    return {
        getID = function() return id end,
        getName = function() return name end,
        getMainJob = function() return JOB[job] end,
        getMainLvl = function() return lvl end,
        getJobLevel = function(_, j)
            for n, v in pairs(levels or {}) do
                if JOB[n] == j then
                    return v
                end
            end
            return j == JOB[job] and lvl or 1
        end,
        hasJob = function(_, j) return j <= 6 or (levels and (levels.PLD and j == 7 or levels.NIN and j == 13)) or false end,
        getCharVar = function(_, k) return k == '[BotFav]Set' and (opts.favSet and 1 or 0) or 0 end,
    }
end

check(H.ROLE_ACT == false, 'log only: no bot changes its job')
check(H.roleOf('WAR') == 'tank' and H.roleOf('NIN') == 'tank' and H.roleOf('RDM') == 'healer' and H.roleOf('THF') == 'dd',
    'roles: WAR PLD NIN tank, WHM RDM healer, the rest damage')
check(H.roleBand(14) == 10 and H.roleBand(20) == 20, 'bands of ten levels')

-- demand
local short, most = H.roleDemand({ tank = 0.2, healer = 0.0, dd = 6 })
check(most == 'dd' and #short == 2 and short[1] == 'healer', 'damage dealers wait, tanks and healers do not: both in demand, healers first',
    table.concat(short, ','))
short = H.roleDemand({ tank = 1, healer = 1, dd = 2 })
check(#short == 0, 'a few waiting everywhere: balanced')
short = H.roleDemand({ tank = 0, healer = 0, dd = 2.9 })
check(#short == 0, 'under ROLE_SURPLUS waiting: balanced')

-- a whole report: 6 THF/MNK left waiting in the 10s for 10 minutes, no healer or tank waiting
local t = 10000
local seekers = {
    bot('Thiefa', 'THF', 15, { WHM = 14 }, { since = t - 900 }),          -- has WHM near its level: for a while
    bot('Thiefb', 'THF', 15, { RDM = 12 }, { since = t - 900 }),          -- RDM 12: also within 5
    bot('Thiefc', 'THF', 15, { WHM = 13 }, { since = t - 900 }),          -- a third: over ROLE_TEMP_MAX
    bot('Monka', 'MNK', 12, nil, { since = t - 900, style = 'hunter' }),   -- nothing levelled, adventurous: for good
    bot('Monkb', 'MNK', 13, nil, { since = t - 900, style = 'crafter' }),  -- a crafter: never
    bot('Monkc', 'MNK', 14, nil, { since = t - 900, style = 'allround', favSet = true }), -- a player chose: never
    bot('Fresh', 'THF', 16, { WHM = 16 }, { since = t - 60 }),            -- waited only a minute: not counted
}
check(H.roleSample(seekers, t) == nil, 'the first look starts the window')
local lines = H.roleSample(seekers, t + H.ROLE_EVERY)
check(lines and #lines == 1, 'a report after ROLE_EVERY, one line for the band', lines and #lines)
local line = lines and lines[1] or ''
check(line:find('Lv10-19', 1, true) and line:find('damage 6.5', 1, true), 'six, then seven left waiting in the 10s', line)
check(line:find('tanks and healers in demand (damage dealers wait), log only', 1, true) ~= nil, 'says what is in demand, log only', line)
check(line:find('Thiefa (THF15, WHM 14)', 1, true) and line:find('Thiefb (THF15, RDM 12)', 1, true), 'two would play a healer for a while', line)
check(not line:find('Thiefc', 1, true), 'not a third (ROLE_TEMP_MAX)', line)
check(line:find('Monka (MNK12, hunter, WAR 1)', 1, true) ~= nil, 'an adventurous one would take a tank job up for good', line)
check(not line:find('Monkb', 1, true) and not line:find('Monkc', 1, true) and not line:find('Fresh', 1, true),
    'never a crafter, a bot whose favorites a player chose, or one that only just started looking', line)
check(said[#said] == line, 'it goes to the log')

-- named once: not again for ROLE_BOT_GAP
lines = H.roleSample(seekers, t + 2 * H.ROLE_EVERY)
line = lines and lines[1] or ''
check(line:find('Thiefc (THF15, WHM 13)', 1, true) and not line:find('Thiefa', 1, true), 'next report: the next one, not the same bots', line)

-- nobody waiting any more: the average comes down slowly (3 h), not at once
local before = H.roleAvg[10].dd
lines = H.roleSample({}, t + 3 * H.ROLE_EVERY)
check(H.roleAvg[10].dd < before and H.roleAvg[10].dd > before * 0.8, 'the average comes down slowly', H.roleAvg[10].dd)

-- a tank in demand where it has none: PLD only once unlocked
local w = bot('Lvl25', 'WHM', 25, { PLD = 0 })
check(H.roleNewJob(w, 'tank') == 'WAR', 'a new tank job: WAR (PLD and NIN need their quests)')
check(#H.roleJobsFor(bot('Sub', 'BLM', 20, { WHM = 10 }), 'healer') == 0, 'a healer job 10 levels behind does not count for a while')

-- (2026-12-27) the line every ROLE_EVERY s: why they waited -----------------------------------------------------------
local all = {}
GetPlayerByID = function(id) return all[id] end
for id in pairs(state) do state[id] = nil end
local function seeker(name, job, lvl, since)
    local b = bot(name, job, lvl, nil, { since = since })
    all[b:getID()] = b
    return b:getID()
end
local function has(list, ...)
    for _, l in ipairs(list or {}) do
        local yes = true
        for _, s in ipairs({ ... }) do yes = yes and l:find(s, 1, true) ~= nil end
        if yes then return true end
    end
    return false
end

local t0 = 50000
check(H.roleWatch(t0) == nil, 'the first look: no line yet')
lines = H.roleWatch(t0 + H.ROLE_EVERY)
check(#lines == 1 and has(lines, '2 looks: 0 look for a party now', '0 found one', 'stopped without: nobody'), 'nobody looks: a line all the same', lines[1])

local base = t0 + H.ROLE_EVERY
local stuck, quick, away, never = seeker('Stucka', 'THF', 17, base), seeker('Quicka', 'WHM', 15, base), seeker('Awaya', 'MNK', 24, base), seeker('Nevera', 'BLM', 12, base)
for k = 1, 29 do
    local tt = base + 20 * k
    if k == 4 then state[quick].seek, state[quick].hunt = nil, { phase = 'member' } end
    if k == 20 then all[away] = nil end
    H.roleTried(stuck, k <= 25 and 'no healer free near its level' or 'fighting at that moment', tt)
    if k < 20 then H.roleTried(away, k % 2 == 0 and 'fighting at that moment' or 'on an errand', tt) end
    H.roleWatch(tt)
end
lines = H.roleWatch(base + H.ROLE_EVERY)
check(has(lines, '30 looks: 2 look for a party now, 2 of them for 5 min or more', '1 found one (half within 1 min', 'went offline 1'), 'how many look, found one, or left', lines[1])
check(has(lines, 'Lv10-19 passed over', 'no healer free near its level 25, fighting at that moment 4'), 'the reasons per ten levels', lines[2])
check(has(lines, 'Stucka (THF17) waited 10 min, still looking', 'STUCK 25 looks in a row on: no healer'), 'one stuck on the same reason', table.concat(lines, '\n'))
check(has(lines, 'Awaya (MNK24) waited 7 min, went offline') and not has(lines, 'Awaya', 'STUCK'), 'one that waited long and left; not stuck: its reasons change', table.concat(lines, '\n'))
check(has(lines, 'Nevera (BLM12)', 'NEVER LOOKED AT'), 'one no look ever reached')
check(not has(lines, 'Quicka'), 'a quick one is not named')

-- it stops without a party and looks again: a loop
base = base + H.ROLE_EVERY
state[never].seek = nil
state[stuck].seek = nil
H.roleWatch(base + 20)
state[stuck].seek = { since = base + 60 }
for k = 4, 29 do H.roleTried(stuck, 'fighting at that moment', base + 20 * k); H.roleWatch(base + 20 * k) end
lines = H.roleWatch(base + H.ROLE_EVERY)
check(has(lines, 'went on to something else 2'), 'how the others stopped', lines[1])
check(has(lines, 'Stucka (THF17) waited 9 min', 'AGAIN: it stopped without a party 1 times before'), 'looking again after no party: said', table.concat(lines, '\n'))
check(not has(lines, '%'), 'no percent sign (the log reads it as a format)')

-- an error is said, once a minute, and the watcher goes on
base = base + H.ROLE_EVERY
all[stuck].getName = function() error('bad name 50%') end
state[stuck].seek = { since = base }
local n0 = #said
H.roleTried(stuck, 'x', base + 20)
H.roleWatch(base + 40)
check(#said == n0 + 1 and said[#said]:find('[bots-roles] ERROR in noting why a bot waits:', 1, true) and not said[#said]:find('%', 1, true), 'an error is printed, not hidden, once a minute', said[#said])
state[stuck].seek = nil
check(H.roleWatch(base + H.ROLE_EVERY + 40) ~= nil, '... and the lines go on')

-- why no party (chooseMembers, cut out of bots_hunt_parties.lua)
local a1 = assert(hunt:find('local function roleOf(b)', 1, true))
local a2 = assert(hunt:find('H.chooseMembers = chooseMembers', a1, true))
local choose = setfenv(assert(loadstring(hunt:sub(a1, a2 - 1) .. '\nreturn chooseMembers')), setmetatable({
    TANK_JOBS = { PLD = 1, WAR = 2, NIN = 3 }, HEAL_JOBS = { WHM = 1, RDM = 2 }, jobOf = function(b) return b.job end }, { __index = _G }))()
local function pal(id, job) return { job = job, getID = function() return id end, getMainLvl = function() return 20 end } end
local thf, war, whm, mnk = pal(1, 'THF'), pal(2, 'WAR'), pal(3, 'WHM'), pal(4, 'MNK')
local function why(...) local m, w = choose(...) return m == nil and w or 'formed ' .. #m + 1 end
check(why(thf, {}, 3, 6) == 'nobody else free near its level', 'alone')
check(why(thf, { mnk }, 3, 6) == 'no tank and no healer free near its level', 'no tank, no healer', why(thf, { mnk }, 3, 6))
check(why(thf, { mnk, war }, 3, 6) == 'no healer free near its level', 'a tank, no healer')
check(why(thf, { war, whm }, 6, 6) == 'every role there, waiting for more to fill it', 'three of six')
check(why(thf, { war, whm }, 3, 6) == 'formed 3' and why(thf, { war, whm, mnk }, 3, 6) == 'formed 4', 'the parties themselves form as before')

-- the real H.tick with the watcher in it: who is told what
local function tickRun(free, forms, broken)
    local told, tried, watched, faults = {}, {}, 0, 0
    local st2 = {}
    local ids = {}
    for i, f in ipairs(free) do st2[i] = { seek = f.seek and { since = i } or nil }; ids[i] = i end
    local E
    E = setmetatable({
        H = { warmingUp = function() return false end, roleTried = function(id, w) told[id] = w end, roleWatch = function() watched = watched + 1 end,
              roleSample = function() if broken then error('x') end end, roleFault = function() faults = faults + 1 end },
        guardHeal = function() end, now = function() return 100 end, nextPartyCheck = 0, PARTY_CHECK = 20, state = st2,
        freeForParty = function(id) if free[id].why then return nil, free[id].why end return { getID = function() return id end } end,
        topUp = function(f) return f end, pick = function(f) return f[1] end,
        formParty = function(b) tried[#tried + 1] = b:getID(); if forms == b:getID() then return true end return false, 'no healer' end,
    }, { __index = _G })
    local a = assert(hunt:find('function H.tick(onlineIds)', 1, true))
    local b = assert(hunt:find('\nformParty = function(', a, true))
    setfenv(assert(loadstring(hunt:sub(a, b))), E)()
    E.H.tick(ids)
    return told, tried, watched, faults
end
local S1 = { seek = true }
local told, tried, watched = tickRun({ S1, S1, S1, S1, S1, { seek = true, why = 'fighting at that moment' } })
check(#tried == 3 and told[1] == 'no healer' and told[3] == 'no healer', 'tick: three tried, each told why')
check(told[4] and told[4]:find('not its turn', 1, true) and told[5] == told[4], '... the others: not their turn', told[4])
check(told[6] == 'fighting at that moment' and watched == 1, '... one not free: why; one watch a look')
told, tried = tickRun({ S1, S1, S1, S1 }, 2)
check(#tried == 2 and told[1] == 'no healer' and told[2] == nil and told[3]:find('not its turn', 1, true) ~= nil, 'tick: a party formed: one a look, as before')
told, tried = tickRun({ S1, S1 })
check(#tried == 0 and told[1] == 'fewer than 3 bots free anywhere', 'tick: only two free')
local _, tried2, watched2, faults2 = tickRun({ S1, S1, S1 }, 1, true)
check(#tried2 == 1 and watched2 == 1 and faults2 == 1, 'tick: the watcher breaks: said, and parties form all the same')

print = realPrint
io.write(string.format('test_bots_roles: %d passed, %d failed\n', passed, failed))
if failed > 0 then
    os.exit(1)
end
