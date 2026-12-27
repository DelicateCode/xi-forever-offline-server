-----------------------------------
-- FFXI Offline: bot players out hunting, part "roles" of bots_hunt.lua.
-- (2026-12-20) The role watcher: is the world short of tanks, healers or damage dealers for its parties?
--
-- Every party check (H.tick) it looks at the bots seeking a party: one that has waited ROLE_LONG s or more is "left
-- waiting". Per level band (10-19, 20-29 ...) and role (tank: WAR PLD NIN, healer: WHM RDM, damage: the rest) it
-- averages how many are left waiting, over about ROLE_SPAN (each ROLE_EVERY s counts for ROLE_EVERY / ROLE_SPAN of
-- it). A role nobody of that band is left waiting in (under ROLE_SHORT on average) while another role has ROLE_SURPLUS
-- or more is "in demand": parties of that band would form if there were more of it.
--
-- LOG ONLY for now (H.ROLE_ACT = false): no bot changes its job. Each report says what it would do, so a session's
-- log shows whether a real shortage ever shows up before anything acts on it:
--   * for a while: a bot left waiting, of the role with the most waiting, that has the job in demand levelled to
--     within ROLE_TEMP_BEHIND of its main level would play it for a session (bots_live_favorites.lua rotation);
--   * for good, rarely: a bot under ROLE_KEEP_UNDER, of an adventurous personality (hunter, all-rounder), whose
--     favorite jobs no player chose, would take the job into its favorites and level it from where it is.
-- At most ROLE_TEMP_MAX and ROLE_KEEP_MAX of them a band a report, and a bot named once is not named again for
-- ROLE_BOT_GAP s: never the whole band at once.
-- Lines: "[bots-roles] ..." in the map server's log.
-----------------------------------
local H, P = ...
if P == nil then
    return -- run on its own (the server's FileWatcher re-runs a file that changed): bots_hunt.lua loads it
end

local craftMod -- bots_craft.lua (the bot's personality)
P.onSetCraft[#P.onSetCraft + 1] = function(v)
    craftMod = v
end

local state
P.onSetup[#P.onSetup + 1] = function(v)
    state = v
end

H.ROLE_ACT = false -- (log only)
H.ROLE_EVERY, H.ROLE_SPAN, H.ROLE_LONG = 600, 3 * 3600, 300
H.ROLE_SHORT, H.ROLE_SURPLUS = 0.5, 3
H.ROLE_TEMP_MAX, H.ROLE_KEEP_MAX, H.ROLE_TEMP_BEHIND, H.ROLE_KEEP_UNDER = 2, 1, 5, 20
H.ROLE_BOT_GAP = 6 * 3600

local JOB_ID = { WAR = 1, MNK = 2, WHM = 3, BLM = 4, RDM = 5, THF = 6, PLD = 7, DRK = 8, BST = 9, BRD = 10, RNG = 11,
                 SAM = 12, NIN = 13, DRG = 14, SMN = 15, BLU = 16, COR = 17, PUP = 18 }
local JOB_NAME = {}
for k, v in pairs(JOB_ID) do
    JOB_NAME[v] = k
end

H.ROLE_JOBS = { tank = { 'WAR', 'PLD', 'NIN' }, healer = { 'WHM', 'RDM' } }
H.ROLE_NAMES = { tank = 'tanks', healer = 'healers', dd = 'damage dealers' }
local ROLE_OF = { WAR = 'tank', PLD = 'tank', NIN = 'tank', WHM = 'healer', RDM = 'healer' }

function H.roleOf(jobName)
    return ROLE_OF[jobName] or 'dd'
end

function H.roleBand(lvl)
    return math.floor(lvl / 10) * 10
end

H.roleAvg = H.roleAvg or {}     -- [band] = { tank =, healer =, dd = } (the average left waiting)
H.roleNamedAt = H.roleNamedAt or {} -- [bot id] = when it was last named
local win = { sums = {}, samples = 0, waiting = {} }
local nextReport

-- one look at the seekers (H.tick); a report every ROLE_EVERY s
function H.roleSample(seekers, t)
    nextReport = nextReport or (t + H.ROLE_EVERY)
    local count, waiting = {}, {}
    for _, bot in ipairs(seekers) do
        local st = state and state[bot:getID()]
        local since = st and st.seek and st.seek.since
        if since and t - since >= H.ROLE_LONG then
            local band = H.roleBand(bot:getMainLvl())
            local role = H.roleOf(JOB_NAME[bot:getMainJob()] or '?')
            count[band] = count[band] or { tank = 0, healer = 0, dd = 0 }
            count[band][role] = count[band][role] + 1
            waiting[band] = waiting[band] or {}
            waiting[band][#waiting[band] + 1] = bot
        end
    end

    for band, c in pairs(count) do
        local s = win.sums[band] or { tank = 0, healer = 0, dd = 0 }
        for role, n in pairs(c) do
            s[role] = s[role] + n
        end

        win.sums[band] = s
    end

    win.samples = win.samples + 1
    win.waiting = waiting
    if t < nextReport then
        return nil
    end

    nextReport = t + H.ROLE_EVERY
    local share = math.min(1, H.ROLE_EVERY / H.ROLE_SPAN)
    local bands = {}
    for band in pairs(H.roleAvg) do
        bands[band] = true
    end

    for band in pairs(win.sums) do
        bands[band] = true
    end

    local reports = {}
    for band in pairs(bands) do
        local s = win.sums[band] or { tank = 0, healer = 0, dd = 0 }
        local a = H.roleAvg[band]
        local mean = {}
        for _, role in ipairs({ 'tank', 'healer', 'dd' }) do
            mean[role] = s[role] / math.max(1, win.samples)
        end

        if a then
            for role, m in pairs(mean) do
                a[role] = a[role] + share * (m - a[role])
            end
        else
            H.roleAvg[band] = mean
        end

        reports[#reports + 1] = band
    end

    table.sort(reports)
    local lines = {}
    for _, band in ipairs(reports) do
        lines[#lines + 1] = H.roleReport(band, H.roleAvg[band], win.waiting[band] or {}, t)
    end

    win = { sums = {}, samples = 0, waiting = {} }
    return lines
end

-- the roles in demand in a band (a list, the shortest first) and the role with the most left waiting
function H.roleDemand(avg)
    local most, mostN = nil, 0
    for _, role in ipairs({ 'tank', 'healer', 'dd' }) do
        if avg[role] > mostN then
            most, mostN = role, avg[role]
        end
    end

    local short = {}
    if mostN >= H.ROLE_SURPLUS then
        for _, role in ipairs({ 'tank', 'healer', 'dd' }) do
            if role ~= most and avg[role] < H.ROLE_SHORT then
                short[#short + 1] = role
            end
        end

        local order = { tank = 1, healer = 2, dd = 3 }
        table.sort(short, function(x, y)
            if avg[x] ~= avg[y] then
                return avg[x] < avg[y]
            end

            return order[x] < order[y] -- (a tie: tanks first, as every party needs one)
        end)
    end

    return short, most
end

local function jobLevel(bot, name)
    local ok, lv = pcall(function()
        return bot:getJobLevel(JOB_ID[name])
    end)
    return ok and type(lv) == 'number' and lv or 0
end

local function styleOf(bot)
    local ok, p = pcall(function()
        return craftMod and craftMod.personality and craftMod.personality(bot)
    end)
    return ok and p and p.style or nil
end

local function playerChoseFavorites(bot)
    local ok, v = pcall(function()
        return bot:getCharVar('[BotFav]Set')
    end)
    return ok and v == 1
end

-- the jobs of a role this bot could play now, levelled to within ROLE_TEMP_BEHIND of its main (the best first)
function H.roleJobsFor(bot, role)
    local lvl, out = bot:getMainLvl(), {}
    for _, name in ipairs(H.ROLE_JOBS[role] or {}) do
        local jl = jobLevel(bot, name)
        if JOB_ID[name] ~= bot:getMainJob() and jl >= math.max(1, lvl - H.ROLE_TEMP_BEHIND) then
            out[#out + 1] = { name = name, lvl = jl }
        end
    end

    table.sort(out, function(x, y)
        return x.lvl > y.lvl
    end)
    return out
end

-- a job of the role a bot would start for good (the six starting jobs; PLD and NIN once unlocked)
function H.roleNewJob(bot, role)
    for _, name in ipairs(H.ROLE_JOBS[role] or {}) do
        if JOB_ID[name] ~= bot:getMainJob() then
            local ok, has = pcall(function()
                return JOB_ID[name] <= 6 or bot:hasJob(JOB_ID[name])
            end)
            if ok and has then
                return name
            end
        end
    end

    return nil
end

function H.roleReport(band, avg, waiting, t)
    local head = string.format('[bots-roles] Lv%d-%d: left waiting for a party (3 h average): tanks %.1f, healers %.1f, damage %.1f',
        band, band + 9, avg.tank, avg.healer, avg.dd)
    local short, most = H.roleDemand(avg)
    if #short == 0 then
        print(head .. ': balanced')
        return head .. ': balanced'
    end

    local names = {}
    for _, role in ipairs(short) do
        names[#names + 1] = H.ROLE_NAMES[role]
    end

    local line = string.format('%s: %s in demand (%s wait)%s', head, table.concat(names, ' and '), H.ROLE_NAMES[most],
        H.ROLE_ACT and '' or ', log only')
    local temps, keeps = {}, {}
    for _, bot in ipairs(waiting) do
        local id = bot:getID()
        local mine = H.roleOf(JOB_NAME[bot:getMainJob()] or '?')
        if mine == most and t - (H.roleNamedAt[id] or -1e9) >= H.ROLE_BOT_GAP then
            for _, role in ipairs(short) do
                local jobs = H.roleJobsFor(bot, role)
                if jobs[1] and #temps < H.ROLE_TEMP_MAX then
                    temps[#temps + 1] = string.format('%s (%s%d, %s %d)', bot:getName(), JOB_NAME[bot:getMainJob()] or '?',
                        bot:getMainLvl(), jobs[1].name, jobs[1].lvl)
                    H.roleNamedAt[id] = t
                    break
                end

                local style = styleOf(bot)
                local new = H.roleNewJob(bot, role)
                if not jobs[1] and new and #keeps < H.ROLE_KEEP_MAX and bot:getMainLvl() < H.ROLE_KEEP_UNDER
                    and (style == 'hunter' or style == 'allround') and not playerChoseFavorites(bot) then
                    keeps[#keeps + 1] = string.format('%s (%s%d, %s, %s %d)', bot:getName(), JOB_NAME[bot:getMainJob()] or '?',
                        bot:getMainLvl(), style, new, jobLevel(bot, new))
                    H.roleNamedAt[id] = t
                    break
                end
            end
        end
    end

    line = line .. string.format('; would play another job for a while: %s; would take one up for good: %s',
        #temps > 0 and table.concat(temps, ', ') or 'nobody fits', #keeps > 0 and table.concat(keeps, ', ') or 'nobody fits')
    print(line)
    return line
end

-----------------------------------
-- (2026-12-27) why they waited, a loop or an error: every ROLE_EVERY s, also with nobody waiting: how
-- many look for a party, how long the ones that stopped had looked and how it ended, why the looks found them none (per ten
-- levels), and the ones that waited the longest. H.tick (bots_hunt_parties.lua) says why at every look: H.roleTried.
--   stuck: STUCK_LOOKS looks in a row (20 s each) with one and the same reason
--   again: it stopped without a party and looks again within AGAIN s
-- No percent sign in a line: the server's log reads it as a format.
-----------------------------------
local STUCK_LOOKS, AGAIN, NAMED, WHYS = 10, 15 * 60, 5, 4
local GAVE_UP = P.SEEK_GIVE_UP or 30 * 60
local watch, ended = {}, {}          -- [bot id] = its search now; when and how often it stopped without a party
local tally, nextLine, looks         -- this ROLE_EVERY's sums
local faultAt = -1e9

local function newTally()
    tally, looks = { waits = {}, ends = {}, why = {}, long = {} }, 0
end
newTally()

function H.roleFault(what, err, t)
    if t - faultAt >= 60 then
        faultAt = t
        print(string.format('[bots-roles] ERROR in %s: %s', what, (tostring(err):gsub('%%', ' pct'))))
    end
end

local function minutes(s)
    return s < 60 and string.format('%d s', s) or string.format('%.0f min', s / 60)
end

-- the reasons, most looks first: "no healer free near its level 12, fighting at that moment 3"
local function listed(whys, most)
    local out = {}
    for why, n in pairs(whys) do
        out[#out + 1] = { why, n }
    end

    table.sort(out, function(x, y)
        return x[2] > y[2] or (x[2] == y[2] and x[1] < y[1])
    end)
    local text = {}
    for i = 1, math.min(#out, most) do
        text[i] = out[i][1] .. ' ' .. out[i][2]
    end

    return table.concat(text, ', ')
end

-- how this search ended
local function endOf(st, waited, t)
    if st.hunt and (st.hunt.leaderOf or st.hunt.phase == 'member') then
        return 'found a party'
    elseif st.noRoomUntil and st.noRoomUntil > t then
        return 'every zone full'
    elseif waited >= GAVE_UP then
        return 'gave up'
    end

    return 'went on to something else'
end

local function finish(id, w, how, t)
    watch[id] = nil
    w.waited, w.how = t - w.since, how
    tally.ends[how] = (tally.ends[how] or 0) + 1
    if how == 'found a party' then
        tally.waits[#tally.waits + 1] = w.waited
        ended[id] = nil
    else
        ended[id] = { at = t, n = w.again + 1 }
    end

    if w.waited >= H.ROLE_LONG then
        tally.long[#tally.long + 1] = w
    end
end

-- its search now (nil: it looks for none, or is not online)
local function searchOf(id, t)
    local st = state and state[id]
    local w, bot = watch[id], GetPlayerByID(id)
    if w and (not bot or not st or not st.seek or st.seek.since ~= w.since) then
        finish(id, w, not bot and 'went offline' or not st and 'no brain' or endOf(st, t - w.since, t), t)
        w = nil
    end

    if not w and bot and st and st.seek then
        local e = ended[id]
        w = { since = st.seek.since, name = bot:getName(), job = JOB_NAME[bot:getMainJob()] or '?', lvl = bot:getMainLvl(),
              whys = {}, row = 0, longest = 0, again = e and st.seek.since - e.at <= AGAIN and e.n or 0 }
        watch[id] = w
    end

    return w
end

-- one look passed this bot over
local function tried(id, why, t)
    local w = searchOf(id, t)
    if not w then
        return
    end

    why = why or 'no reason given'
    w.whys[why] = (w.whys[why] or 0) + 1
    w.row = w.last == why and w.row + 1 or 1
    w.last = why
    if w.row > w.longest then
        w.longest, w.longWhy = w.row, why
    end

    local band = H.roleBand(w.lvl)
    tally.why[band] = tally.why[band] or {}
    tally.why[band][why] = (tally.why[band][why] or 0) + 1
end

local function report(t)
    local now, long, left, top = 0, 0, {}, nil
    for _, w in pairs(watch) do
        w.waited, w.how = t - w.since, nil
        now = now + 1
        if w.waited >= H.ROLE_LONG then
            long, left[#left + 1] = long + 1, w
        end

        if not top or w.waited > top.waited then
            top = w
        end
    end

    local lines = {}
    local function say(s)
        lines[#lines + 1] = s
        print(s)
    end

    table.sort(tally.waits)
    local found = #tally.waits
    local ends = {}
    for how, n in pairs(tally.ends) do
        if how ~= 'found a party' then
            ends[how] = n
        end
    end

    say(string.format('[bots-roles] last %s, %d looks: %d look for a party now, %d of them for %s or more%s; %d found one%s; stopped without: %s',
        minutes(H.ROLE_EVERY), looks, now, long, minutes(H.ROLE_LONG),
        top and string.format(' (the longest %s, %s)', top.name, minutes(top.waited)) or '', found,
        found > 0 and string.format(' (half within %s, the longest wait %s)', minutes(tally.waits[math.ceil(found / 2)]), minutes(tally.waits[found])) or '',
        next(ends) and listed(ends, 6) or 'nobody'))

    local bands = {}
    for band in pairs(tally.why) do
        bands[#bands + 1] = band
    end

    table.sort(bands)
    for _, band in ipairs(bands) do
        say(string.format('[bots-roles] Lv%d-%d passed over, looks by reason: %s', band, band + 9, listed(tally.why[band], WHYS)))
    end

    for _, w in ipairs(tally.long) do
        left[#left + 1] = w
    end

    table.sort(left, function(x, y)
        return x.waited > y.waited
    end)
    for i = 1, math.min(#left, NAMED) do
        local w = left[i]
        say(string.format('[bots-roles] %s (%s%d) waited %s, %s: %s%s%s', w.name, w.job, w.lvl, minutes(w.waited), w.how or 'still looking',
            next(w.whys) and listed(w.whys, WHYS) or 'NEVER LOOKED AT',
            w.longest >= STUCK_LOOKS and string.format('; STUCK %d looks in a row on: %s', w.longest, w.longWhy) or '',
            w.again > 0 and string.format('; AGAIN: it stopped without a party %d times before', w.again) or ''))
    end

    return lines
end

function H.roleTried(id, why, t)
    local ok, err = pcall(tried, id, why, t)
    if not ok then
        H.roleFault('noting why a bot waits', err, t)
    end
end

-- once a look (H.tick): searches that began or ended since the last one; the lines every ROLE_EVERY s
function H.roleWatch(t)
    local ok, res = pcall(function()
        nextLine = nextLine or t + H.ROLE_EVERY
        looks = looks + 1
        for id, st in pairs(state or {}) do
            if st.seek or watch[id] then
                searchOf(id, t)
            end
        end

        for id in pairs(watch) do
            if not state[id] then
                searchOf(id, t) -- (its brain is gone)
            end
        end

        if t < nextLine then
            return nil
        end

        nextLine = t + H.ROLE_EVERY
        local lines = report(t)
        newTally()
        for id, e in pairs(ended) do
            if t - e.at > AGAIN then
                ended[id] = nil
            end
        end

        return lines
    end)
    if not ok then
        H.roleFault('its report', res, t)
        nextLine = t + H.ROLE_EVERY
        newTally()
        return nil
    end

    return res
end
