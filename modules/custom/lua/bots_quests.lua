-----------------------------------
-- FFXI Offline: bot players, step 4.4c - quests and nation missions ("goal trips"). Used by bots.lua.
--
-- The server's own quest and mission scripts (scripts/quests, scripts/missions) are the source: their
-- questgivers (the "!pos" lines in each file), their rewards (gil, items, fame, titles, rank points, rank)
-- and their order. A bot:
--   1. picks a quest of its nation / a town it knows, or its next nation mission (by level, like players do),
--   2. travels to the real questgiver and talks to it (a little while),
--   3. goes out to do it - real fights in an area for its level (missions always, quests often),
--   4. comes back to the questgiver, and the server records the quest / mission complete with its real rewards
--      (npcUtil.completeQuest / completeMission: gil, items, fame, title, rank points; rank ups 1->2 after x-3).
--   5. tells the people around it ("finally done with Lizard Skins!", "rank 3 now :)").
-- The cutscenes and menu answers are skipped (a bot has no game window): that is the only shortcut.
-- Era only: San d'Oria / Bastok / Windurst / Jeuno / other areas / outlands / Aht Urhgan quests, nation missions,
-- and the expansion storylines in order: Rise of the Zilart (from nation rank 6), Chains of Promathia (rank 3+)
-- and Treasures of Aht Urhgan, each gated by the levels players did them at. Progress per storyline is kept in
-- char vars ([Bot]ML_zilart / _cop / _toau = how many it has done), so a script that sets its next mission in a
-- cutscene does not stall the bot.
-----------------------------------
local Q = {}
local ranks = require('modules/custom/lua/bots_ranks') -- (2026-12-28) nation missions: levels, party sizes, who wants to

local QUEST_LOGS = { [0] = 'sandoria', [1] = 'bastok', [2] = 'windurst', [3] = 'jeuno', [4] = 'otherAreas', [5] = 'outlands', [6] = 'ahtUrhgan' }
local QUEST_MIN_LVL = { [0] = 1, [1] = 1, [2] = 1, [3] = 25, [4] = 10, [5] = 20, [6] = 50 }
local NATION_FOLDER = { [0] = 'sandoria', [1] = 'bastok', [2] = 'windurst' }
-- the expansion storylines: folder, the nation rank they need, the level of mission i (or of CoP chapter i)
local LINES = {
    { key = 'zilart', folder = 'rotz', label = 'ZM', rank = 6,
      lvl = function(n) return ({ 50, 50, 50, 50, 55, 60, 60, 65, 65, 70, 70, 70, 70, 75, 75, 75, 75 })[n] or 75 end,
      hub = { name = 'Norg', x = -25.8, y = 1.1, z = -41.0, zone = 252 } },
    { key = 'cop', folder = 'cop', label = 'PM', rank = 3,
      lvl = function(chapter) return ({ 30, 40, 50, 55, 60, 65, 70, 75 })[chapter] or 75 end,
      hub = { name = 'Upper Jeuno', x = 2.2, y = -3.2, z = 58.4, zone = 244 } },
    { key = 'toau', folder = 'toau', label = 'TOAU', rank = 1,
      lvl = function(n) return math.min(75, 20 + math.floor((n - 1) * 55 / 47)) end,
      hub = { name = 'Naja Salaheem', x = 22.7, y = -8.8, z = -45.6, zone = 50 } },
}
local SETTING = { zilart = 'ENABLE_ROTZ', cop = 'ENABLE_COP', toau = 'ENABLE_TOAU' }
local TALK_TIME   = { 8, 20 }    -- seconds at the questgiver
local ERRAND_MIN  = { 8, 25 }    -- minutes out doing it
local QUEST_GAP   = 40 * 60      -- seconds before the same bot tries a quest it gave up on again
-- (2026-12-05) a mission with a boss fight is done with a party of lonely bots (bots_hunt.lua H.missionParty)
local HELP_MIN    = { 20, 45 }   -- minutes the party is out
local HELP_EVERY  = 20           -- seconds between two looks for helpers at the questgiver
local HELP_WAIT   = 5 * 60       -- seconds it looks before it leaves the mission for later
local HELP_WIDE   = 2 * 60       -- seconds it looks before it also asks bots that look for an exp party
-- (2026-12-11) before an errand a quest bot may want company: always for a hard one (from GROUP_HARD_LVL,
-- where alone it takes easy prey at most, or a job that does not melee), now and then (GROUP_CASUAL) for an easy one. It
-- waits at the questgiver (GROUP_WAIT) for bots on the same quest, who join it; then idle bots of its level tag along
-- up to its wish (1 or 2 more). Nobody: it goes alone, as before.
local GROUP_HARD_LVL = 15
local GROUP_CASUAL   = 0.35
local GROUP_WAIT     = { hard = 180, easy = 75 }  -- seconds at the questgiver
local GROUP_EVERY    = 15           -- seconds between two looks
local GROUP_LEVELS   = 5            -- a bot on the same quest joins from this many levels apart
local WEAK_JOBS      = { [3] = true, [4] = true, [10] = true, [15] = true } -- WHM, BLM, BRD, SMN

local Q_state                    -- [bot id] = st (from bots.lua)
local hunt, life
local catalog                    -- { quests = { ... }, missions = { [nation] = { ... } } }
local gaveUp = {}                -- ['botid:file'] = os.time()

local function rnd(a, b)
    return math.random(a, b)
end

local function now()
    return os.time()
end

local function pick(list)
    return list[rnd(1, #list)]
end

local function note(text)
    print('[bots] ' .. text)
end

function Q.setup(brainState, huntModule, lifeModule)
    Q_state, hunt, life = brainState, huntModule, lifeModule
end

-----------------------------------
-- the catalog: every quest / mission script the server loaded, with its questgiver position
-----------------------------------
local function prettyName(file)
    local base = file:match('([^/]+)$') or file
    base = base:gsub('%.lua$', ''):gsub('^%d+_%d+_%d*_?', ''):gsub('^%d+_%d+_', ''):gsub('^%d+_', '')
    base = base:gsub('_[A-Z][a-z]+$', function(s)
        return s -- keep "Lure_of_the_Wildcat_Sandoria" readable
    end)
    return (base:gsub('_', ' '))
end

-- the first "Name : !pos x y z zone" line of the file
local function questgiver(path)
    local f = io.open(path, 'r')
    if not f then
        return nil
    end

    local found
    for _ = 1, 40 do
        local line = f:read('*l')
        if not line then
            break
        end

        -- ("Name : !pos x y z zone"; a few files write "Name - !pos ...", Windurst 2-2 among them)
        local name, x, y, z, zone = line:match('^%-%-%s*([^:]-)%s*[:%-]%s*!pos%s+(%-?[%d%.]+)%s+(%-?[%d%.]+)%s+(%-?[%d%.]+)%s+(%d+)')
        if name then
            found = { name = name, x = tonumber(x), y = tonumber(y), z = tonumber(z), zone = tonumber(zone) }
            break
        end
    end

    f:close()
    return found
end

-- (2026-12-05) a mission with a boss fight: its script enters a battlefield. Not done alone (Q.think: help first)
local function bossFight(path)
    local f = io.open(path, 'r')
    if not f then
        return false
    end

    local text = f:read('*a') or ''
    f:close()
    return text:find('[Bb]attlefield') ~= nil
end

local function load(file)
    local mod = file:gsub('%.lua$', '')
    local ok, obj = pcall(require, mod)
    if ok and type(obj) == 'table' then
        return obj
    end

    return nil
end

-- a Trust quest's file (Trust_Sandoria.lua, Trust_Maat.lua, ...)
function Q.isTrust(file)
    return (file:match('([^/]+)$') or file):find('^Trust_') ~= nil
end

local function buildCatalog()
    catalog = { quests = {}, missions = { [0] = {}, [1] = {}, [2] = {} }, lines = {} }
    for _, line in ipairs(LINES) do
        catalog.lines[line.key] = {}
    end

    -- (2026-11-26) The server hands this list over as a C++ list: it has a length and numbered entries, but it is
    -- not a Lua table and ipairs does not walk it. On Windows its paths also use backslashes. Either one left the
    -- catalog empty, so no bot ever did a real quest or mission (only the "job quest" trips, on the spot).
    local ok, listed = pcall(GetContainerFilenamesList)
    local files = {}
    if ok and listed ~= nil then
        local okCount, count = pcall(function()
            return #listed
        end)
        for i = 1, okCount and tonumber(count) or 0 do
            local okName, name = pcall(function()
                return listed[i]
            end)
            if okName and type(name) == 'string' then
                files[#files + 1] = name
            end
        end
    end

    for _, listedName in ipairs(files) do
        -- `file` (forward slashes) is for reading and for names; the script itself is asked for under the name the
        -- server loaded it by (`listedName`), so it is the same object and not a second copy
        local file = listedName:gsub('\\', '/')
        local function load()
            local okLoad, obj = pcall(require, (listedName:gsub('%.lua$', '')))
            return okLoad and type(obj) == 'table' and obj or nil
        end

        local folder, area = file:match('scripts/(%a+)/([%a]+)/')
        if folder == 'quests' then
            for logId, name in pairs(QUEST_LOGS) do
                -- (2026-12-27) Trusts are not of the level 75 era
                if area == name and not file:find('/hiddenQuests/') and not Q.isTrust(file) then
                    local obj = load(file)
                    local giver = questgiver(file:find('%.lua$') and file or (file .. '.lua'))
                    if obj and obj.areaId == logId and obj.questId and giver and giver.zone then
                        local job = file:match('/([A-Z][A-Z][A-Z])_AF%d')
                        local af = tonumber(file:match('_AF(%d)'))
                        catalog.quests[#catalog.quests + 1] = {
                            file = file, obj = obj, logId = logId, giver = giver, name = prettyName(file),
                            minLvl = af and (30 + af * 10) or QUEST_MIN_LVL[logId], job = job,
                        }
                    end
                end
            end
        elseif folder == 'missions' then
            for nation, name in pairs(NATION_FOLDER) do
                if area == name then
                    local t, n, sub = file:match('/(%d)_(%d)_?(%d*)_')
                    t, n = tonumber(t), tonumber(n)
                    local obj = t and load(file)
                    if obj and obj.missionId and ranks.MISSIONS[t] then
                        local giver = questgiver(file:find('%.lua$') and file or (file .. '.lua'))
                        catalog.missions[nation][#catalog.missions[nation] + 1] = {
                            file = file, obj = obj, tier = t, num = n, sub = tonumber(sub) or 0, giver = giver, name = prettyName(file),
                            minLvl = ranks.level(t, n), need = ranks.party(t, n),
                            party = bossFight(file:find('%.lua$') and file or (file .. '.lua')),
                        }
                    end
                end
            end

            for _, line in ipairs(LINES) do
                if area == line.folder then
                    local base = file:match('([^/]+)$') or ''
                    local a, b = base:match('^(%d+)_(%d+)_')
                    local order, lvl
                    if line.key == 'cop' and a then
                        order, lvl = tonumber(a) * 100 + tonumber(b), line.lvl(tonumber(a))
                    else
                        local n = tonumber(base:match('^(%d+)_'))
                        order, lvl = n, n and line.lvl(n)
                    end

                    local obj = order and load(file)
                    if obj and obj.missionId and obj.areaId then
                        local list = catalog.lines[line.key]
                        list[#list + 1] = {
                            file = file, obj = obj, order = order, line = line.key, label = line.label, rank = line.rank,
                            giver = questgiver(file:find('%.lua$') and file or (file .. '.lua')), name = prettyName(file),
                            minLvl = lvl, hub = line.hub, party = bossFight(file:find('%.lua$') and file or (file .. '.lua')),
                        }
                    end
                end
            end
        end
    end

    for key, list in pairs(catalog.lines) do
        table.sort(list, function(a, b)
            return a.order < b.order
        end)
        for i, m in ipairs(list) do
            m.idx = i
            m.label = key == 'cop' and string.format('PM%d-%d', math.floor(m.order / 100), m.order % 100) or (m.label .. m.order)
            m.giver = m.giver or (list[i - 1] and list[i - 1].giver) or m.hub -- (no "!pos" in the file: where the last one was)
        end
    end

    for nation = 0, 2 do
        table.sort(catalog.missions[nation], function(a, b)
            if a.tier ~= b.tier then
                return a.tier < b.tier
            elseif a.num ~= b.num then
                return a.num < b.num
            end

            return a.sub < b.sub
        end)
        -- (a mission file with no "!pos" line would stop that nation's bots at it for good: where the last one was)
        for i, m in ipairs(catalog.missions[nation]) do
            m.giver = m.giver or (catalog.missions[nation][i - 1] and catalog.missions[nation][i - 1].giver)
        end
    end

    note(string.format('quest catalog: %d quests, %d / %d / %d nation missions, %d Zilart / %d Promathia / %d Aht Urhgan missions',
        #catalog.quests, #catalog.missions[0], #catalog.missions[1], #catalog.missions[2],
        #catalog.lines.zilart, #catalog.lines.cop, #catalog.lines.toau))
    return catalog
end

function Q.catalog()
    return catalog or buildCatalog()
end

-----------------------------------
-- what is next for this bot
-----------------------------------
local function jobName(bot)
    local JOBS = { 'WAR', 'MNK', 'WHM', 'BLM', 'RDM', 'THF', 'PLD', 'DRK', 'BST', 'BRD', 'RNG', 'SAM', 'NIN', 'DRG', 'SMN', 'BLU', 'COR', 'PUP', 'DNC', 'SCH', 'GEO', 'RUN' }
    return JOBS[bot:getMainJob()] or 'WAR'
end

local function nationOf(bot)
    local ok, n = pcall(function()
        return bot:getNation()
    end)
    return (ok and n) or 0
end

local function missionDone(bot, m)
    local ok, done = pcall(function()
        return bot:hasCompletedMission(m.obj.areaId, m.obj.missionId)
    end)
    return ok and done
end

-- (2026-12-28) is this mission a part of 2-3 it does not do now? (the parts have an order, and one route of the two
-- is enough: bots_ranks.lua)
local function otherPart(bot, list, m)
    if m.tier ~= 2 or m.num ~= 3 then
        return false
    end

    local parts = {}
    for _, o in ipairs(list) do
        if o.tier == 2 and o.num == 3 then
            parts[o.sub] = o
        end
    end

    return m.sub ~= ranks.threeNations(bot:getID(), function(sub)
        return parts[sub] ~= nil and missionDone(bot, parts[sub]) == true
    end)
end

-- a nation mission it accepted and has not finished
local function accepted(bot, m)
    local ok, current = pcall(function()
        return bot:getCurrentMission(m.obj.areaId)
    end)
    return ok and current == m.obj.missionId
end

-- its next nation mission (the first one not done), if its level and rank are enough
local function nationMission(bot)
    local list = Q.catalog().missions[nationOf(bot)] or {}
    local seen = {}
    local rank = 1
    pcall(function()
        rank = bot:getRank(nationOf(bot))
    end)
    for _, m in ipairs(list) do
        if not seen[m.obj.missionId] then
            seen[m.obj.missionId] = true
            if not missionDone(bot, m) and not otherPart(bot, list, m) then
                if bot:getMainLvl() >= m.minLvl and rank >= m.tier and m.giver and (gaveUp[bot:getID() .. ':' .. m.file] or 0) + QUEST_GAP < now() then
                    return m
                end

                return nil
            end
        end
    end

    return nil
end

local function questOpen(bot, q)
    local ok, done = pcall(function()
        return bot:hasCompletedQuest(q.logId, q.obj.questId)
    end)
    if not ok or done then
        return false
    end

    if bot:getMainLvl() < q.minLvl or (q.job and q.job ~= jobName(bot)) then
        return false
    end

    return (gaveUp[bot:getID() .. ':' .. q.file] or 0) + QUEST_GAP < now()
end

-- quests of its own nation's towns first, then the other places it can reach
local function pickQuest(bot)
    local nation = nationOf(bot)
    local own, other = {}, {}
    for _, q in ipairs(Q.catalog().quests) do
        if questOpen(bot, q) then
            if q.logId == nation then
                own[#own + 1] = q
            else
                other[#other + 1] = q
            end
        end
    end

    if #own > 0 and (#other == 0 or math.random() < 0.7) then
        return pick(own)
    elseif #other > 0 then
        return pick(other)
    end

    return nil
end

local function lineOn(key)
    local ok, v = pcall(function()
        return xi.settings.main[SETTING[key]]
    end)
    return not (ok and v == 0) -- (only a setting that says 0 turns a storyline off)
end

-- how far it is in a storyline (missions done)
local function lineDone(bot, key)
    return math.max(0, bot:getCharVar('[Bot]ML_' .. key))
end

-- its next mission of a storyline, if its level and nation rank are enough
local function lineMission(bot, key)
    if not lineOn(key) then
        return nil
    end

    local list = Q.catalog().lines[key] or {}
    local m = list[lineDone(bot, key) + 1]
    if not m then
        return nil
    end

    local rank = 1
    pcall(function()
        rank = bot:getRank(nationOf(bot))
    end)
    if bot:getMainLvl() >= m.minLvl and rank >= m.rank and (gaveUp[bot:getID() .. ':' .. m.file] or 0) + QUEST_GAP < now() then
        return m
    end

    return nil
end

-- (2026-12-28) its nation calls: it goes for its next mission now (bots_ranks.lua: its own interest, more and more with
-- each level it is behind). bots.lua and bots_growth.lua ask each time a bot chooses what to do. wantsRank: its goal is
-- a nation rank
local mood = {} -- [bot id] = true: just did a mission, and feels like the next one
local reportAt = now() + ranks.REPORT

local function reportRanks()
    if now() < reportAt then
        return
    end

    reportAt = now() + ranks.REPORT
    local list = {}
    for id in pairs(Q_state or {}) do
        pcall(function()
            local b = GetPlayerByID(id)
            if b then
                list[#list + 1] = { lvl = b:getMainLvl(), rank = b:getRank(nationOf(b)) }
            end
        end)
    end

    for _, line in ipairs(ranks.report(list)) do
        note('nation ranks of the bots that are on, ' .. line)
    end
end

function Q.nationCalls(bot, wantsRank)
    pcall(reportRanks)
    if not ranks.on() then
        return false
    end

    local id = bot:getID()
    local again = mood[id]
    mood[id] = nil
    local m = nationMission(bot)
    if not m or (m.party and hunt and hunt.warmingUp and hunt.warmingUp()) then
        return false -- (no party forms in the first minutes after the server came up)
    end

    local p = ranks.chance(bot, m, wantsRank, accepted(bot, m))
    return p > 0 and (again == true or math.random() < p)
end

-- the missions it could do now: its nation's (preferred when it wants rank) and the storylines
local function nextMission(bot, preferNation)
    local nation = nationMission(bot)
    if nation and preferNation then
        return nation
    end

    -- (a random pick of a mission: not one of its nation's before it feels like it)
    if nation and ranks.on() and ranks.chance(bot, nation, false, accepted(bot, nation)) <= 0 then
        nation = nil
    end

    local options = {}
    if nation then
        options[#options + 1] = nation
        options[#options + 1] = nation -- (its nation's story first, as most players did)
    end

    for _, line in ipairs(LINES) do
        local m = lineMission(bot, line.key)
        if m then
            options[#options + 1] = m
        end
    end

    return #options > 0 and pick(options) or nil
end

function Q.available(bot)
    return nextMission(bot) ~= nil or pickQuest(bot) ~= nil
end

-----------------------------------
-- the trip
-----------------------------------
local function goTo(bot, giver)
    local a = math.random() * 2 * math.pi
    local x, z = giver.x + 2.5 * math.cos(a), giver.z + 2.5 * math.sin(a)
    if bot:getZoneID() ~= giver.zone then
        if xi.navguard then xi.navguard.setPos(bot, x, giver.y, z, 0, giver.zone, { x = giver.x, y = giver.y, z = giver.z }) else bot:setPos(x, giver.y, z, 0, giver.zone) end
        return 'zoning'
    end

    BotMoveTo(bot:getID(), x, giver.y, z)
    return true
end

-- starts its next mission (preferred when it wants rank) or a quest; true / 'zoning' when started
function Q.start(bot, st, preferMission)
    local m = nextMission(bot, preferMission)
    local q = (not m or (not preferMission and math.random() < 0.5)) and pickQuest(bot) or nil
    local job
    if q then
        job = { kind = 'quest', item = q, errand = math.random() < 0.6 }
    elseif m then
        job = { kind = 'mission', item = m, errand = true }
    else
        return false
    end

    BotHeal(bot:getID(), false)
    st.life, st.task = nil, nil
    st.quest = { kind = job.kind, item = job.item, errand = job.errand, phase = 'talk', at = now() + rnd(TALK_TIME[1], TALK_TIME[2]) + 6 }
    pcall(function()
        -- a mission it accepted before (and gave up) is still its current one: accepting it again only logs
        -- "Lua::addMission: player has a current mission"
        local o = job.item.obj
        -- (logs 0-2, the nations, mark none with 65535; the others with 0, so a mission 0 there is never current)
        if job.kind == 'mission' and o.areaId and o.missionId and (o.areaId <= 2 or o.missionId ~= 0) then
            local ok, current = pcall(function() return bot:getCurrentMission(o.areaId) end)
            if ok and current == o.missionId then
                return
            end

            -- (2026-12-28) a part of 2-3 while another part is its current one: that one is put away first, as the
            -- scripts do at the consulates
            if ok and o.areaId <= 2 and current ~= 65535 and bot.delMission then
                bot:delMission(o.areaId, current)
            end
        end

        job.item.obj:begin(bot) -- (addQuest / addMission, as accepting it from the questgiver does)
    end)
    note(string.format('%s starts the %s "%s" (Lv%d)', bot:getName(), job.kind, (job.item.label and (job.item.label .. ' ') or '') .. job.item.name, bot:getMainLvl()))
    return goTo(bot, job.item.giver)
end

-- a trip that is not in the quest scripts (the subjob quest, a job quest): done() runs when it reports back
function Q.startSpecial(bot, st, name, done)
    local givers = {}
    for _, q in ipairs(Q.catalog().quests) do
        if q.logId == nationOf(bot) then
            givers[#givers + 1] = q.giver
        end
    end

    local pos = bot:getPos()
    local giver = #givers > 0 and pick(givers) or { x = pos.x, y = pos.y, z = pos.z, zone = bot:getZoneID() }
    local item = {
        name = name, giver = giver, file = 'special:' .. name,
        obj = { begin = function() end, complete = function(_, b) done(b) return true end },
    }
    BotHeal(bot:getID(), false)
    st.life, st.task = nil, nil
    st.quest = { kind = 'quest', item = item, errand = true, phase = 'talk', at = now() + rnd(TALK_TIME[1], TALK_TIME[2]) + 6 }
    note(string.format('%s starts %s (Lv%d)', bot:getName(), name, bot:getMainLvl()))
    return goTo(bot, giver)
end

local function finish(bot, st)
    local qs = st.quest
    st.quest = nil
    local item = qs.item
    local id = bot:getID()
    local rankBefore = 1
    pcall(function()
        rankBefore = bot:getRank(nationOf(bot))
    end)
    local ok, done = pcall(function()
        return item.obj:complete(bot)
    end)
    if not ok or not done then
        gaveUp[id .. ':' .. item.file] = now()
        note(string.format('%s could not finish "%s" (%s)', bot:getName(), item.name, ok and 'no room for the reward' or tostring(done)))
        return
    end

    if qs.kind == 'mission' and Q.outMinutes(bot, item) > 0 then
        bot:setCharVar(Q.OUT_VAR, 0)
    end

    -- the rank ups the scripts do in their cutscenes: after x-3 (San d'Oria 1-3 / 2-3, Bastok, Windurst alike)
    if item.line then
        bot:setCharVar('[Bot]ML_' .. item.line, math.max(lineDone(bot, item.line), item.idx))
    end

    if qs.kind == 'mission' and not item.line and item.num == 3 and (item.sub or 0) == 0 then
        pcall(function()
            if bot:getRank(nationOf(bot)) < item.tier + 1 then
                bot:setRank(item.tier + 1)
            end
        end)
    end

    if qs.kind == 'mission' and not item.line and math.random() < ranks.MOOD then
        mood[id] = true
    end

    bot:setCharVar('[Bot]Quests', bot:getCharVar('[Bot]Quests') + 1)
    local rankNow = rankBefore
    pcall(function()
        rankNow = bot:getRank(nationOf(bot))
    end)
    local line
    if rankNow > rankBefore then
        line = pick({ 'rank ' .. rankNow .. ' now :)', 'finally rank ' .. rankNow .. '!', 'woo rank ' .. rankNow })
    elseif item.line and item.idx == #(Q.catalog().lines[item.line] or {}) then
        local story = ({ zilart = 'Zilart', cop = 'CoP', toau = 'ToAU' })[item.line]
        line = pick({ 'FINALLY finished ' .. story .. ' missions!!', story .. ' done, what a ride', 'beat the last ' .. story .. ' mission :)' })
    elseif item.line then
        line = pick({ item.label .. ' ' .. item.name .. ' done', 'finished ' .. item.name .. '!', 'one more ' .. (item.line == 'toau' and 'ToAU mission' or item.line == 'cop' and 'CoP mission' or 'ZM') .. ' down', 'that ' .. item.label .. ' fight was rough lol' })
    elseif qs.kind == 'mission' then
        line = pick({ 'mission done', 'finished ' .. item.name .. '!', 'one more mission down' })
    else
        line = pick({ 'finally done with ' .. item.name .. '!', item.name .. ' done :)', 'quest complete' })
    end

    note(string.format('%s completed the %s "%s"%s', bot:getName(), qs.kind, (item.label and (item.label .. ' ') or '') .. item.name, rankNow > rankBefore and (' - rank ' .. rankNow) or ''))
    if xi.bots and xi.bots.diary and not Q.quiet then
        xi.bots.diary(bot, rankNow > rankBefore and ('made nation rank ' .. rankNow) or ('finished the ' .. qs.kind .. ' ' .. item.name), rankNow > rankBefore)
    end
    if math.random() < 0.6 and not Q.quiet then
        BotChat(id, 0, line)
    end
end

-- (2026-12-28) a nation mission with a boss fight needs its party here too: that many bots of its level that are on
local function helpAround(bot, m)
    if not m.party or not m.need or not ranks.on() then
        return true
    end

    local n = 1
    for id in pairs(Q_state or {}) do
        local b = id ~= bot:getID() and GetPlayerByID(id) or nil
        if b and b:getMainLvl() >= bot:getMainLvl() - 3 then
            n = n + 1
            if n >= m.need then
                return true
            end
        end
    end

    return false
end

-- for bots_growth.lua: a quest or its next mission done while you were away (rewards as usual); its name or nil
function Q.completeNow(bot, preferMission)
    local m = nextMission(bot, preferMission)
    if m and not helpAround(bot, m) then
        m = nil
    end

    local q = (not m or (not preferMission and math.random() < 0.5)) and pickQuest(bot) or nil
    local item, kind = q or m, q and 'quest' or 'mission'
    if not item then
        return nil
    end

    pcall(function()
        -- a mission it accepted before (and gave up) is still its current one: accepting it again only logs
        -- "Lua::addMission: player has a current mission"
        local o = item.obj
        -- (logs 0-2, the nations, mark none with 65535; the others with 0, so a mission 0 there is never current)
        if kind == 'mission' and o.areaId and o.missionId and (o.areaId <= 2 or o.missionId ~= 0) then
            local ok, current = pcall(function() return bot:getCurrentMission(o.areaId) end)
            if ok and current == o.missionId then
                return
            end

            if ok and o.areaId <= 2 and current ~= 65535 and bot.delMission then
                bot:delMission(o.areaId, current)
            end
        end

        item.obj:begin(bot)
    end)
    local st = { quest = { kind = kind, item = item } }
    local before = bot:getCharVar('[Bot]Quests')
    Q.quiet = true
    pcall(finish, bot, st)
    Q.quiet = false
    return bot:getCharVar('[Bot]Quests') > before and item.name or nil
end

-----------------------------------
-- quest groups
-----------------------------------
-- the bots that joined `leaderId`'s group (on the same quest, waiting with it)
function Q.joined(leaderId)
    local out = {}
    for id, ost in pairs(Q_state or {}) do
        local oq = ost.quest
        if oq and oq.phase == 'with' and oq.groupWith == leaderId then
            local b = GetPlayerByID(id)
            if b and b:isAlive() then
                out[#out + 1] = b
            end
        end
    end

    return out
end

-- (2026-12-30: "Save the Children" is 20 to 45 minutes out with a party, and the server is up about an hour at a time: 13
-- of the 18 bots it stopped under on 2026-12-29 began again from nothing the next day, 6 of them for the third time) the
-- minutes a bot was out with a party for its mission are kept (a char var, every OUT_SAVE s: the mission and the minutes in one
-- number), and come off the next party's time for the same mission: OUT_LEAST minutes are always left. Done: forgotten.
-- Q.OUT_SAVE = false: as before.
Q.OUT_VAR, Q.OUT_LEAST = '[Bot]MissionOut', 15 -- (10 left no time for others to join, nor to find a fight)
if Q.OUT_SAVE == nil then
    Q.OUT_SAVE = 120
end

local function outKey(item)
    local o = item and item.obj
    local area, id = o and tonumber(o.areaId), o and tonumber(o.missionId)
    return area and id and area >= 0 and area < 100 and id >= 0 and id < 10000 and (area * 10000 + id + 1) * 1000 or nil
end

-- the minutes it was out for this mission already (0: none, or another mission's)
function Q.outMinutes(bot, item)
    local key = Q.OUT_SAVE and outKey(item)
    local v = key and tonumber(bot:getCharVar(Q.OUT_VAR)) or 0
    return key and v >= key and v < key + 1000 and v - key or 0
end

-- once a turn while it is out (bots.lua)
function Q.outTick(bot, st)
    local qs, t = st.quest, now()
    if not Q.OUT_SAVE or qs.phase ~= 'errand' or qs.kind ~= 'mission' or not qs.item.party then
        return
    end

    local gap = t - (qs.outAt or t)
    qs.outAt = t
    if gap > 60 or bot:getPartySize() < 2 then
        return -- (its brain slept, or it is out alone)
    end

    qs.outNew = (qs.outNew or 0) + gap
    if qs.outNew >= Q.OUT_SAVE then
        local key = outKey(qs.item)
        if key then
            bot:setCharVar(Q.OUT_VAR, key + math.min(999, Q.outMinutes(bot, qs.item) + math.floor(qs.outNew / 60)))
        end

        qs.outNew = qs.outNew % 60
    end
end

-- the minutes its next party is out for it
function Q.partyMinutes(bot, item)
    local minutes, had = rnd(HELP_MIN[1], HELP_MIN[2]), Q.outMinutes(bot, item)
    if had <= 0 then
        return minutes, 0
    end

    return math.max(math.min(Q.OUT_LEAST, minutes), minutes - had), had
end

-- the hunt for it is over: it reports back. One that was to go with a party of its mission and was never in it (the invite did
-- not come: its leader fell or left, the party was full) waits for help again
local function cameBack(qs)
    if qs.withParty and not qs.went then
        qs.phase, qs.helpSince, qs.withParty = 'talk', nil, nil
    else
        qs.phase = 'back'
    end
end

-- (2026-12-29) the others that wait for help with the same mission: their ids, the longest waiting first
function Q.sameMission(bot, qs)
    local out = {}
    for id, ost in pairs(Q_state or {}) do
        local oq = ost.quest
        if id ~= bot:getID() and oq and oq.phase == 'talk' and oq.kind == 'mission' and oq.helpSince and oq.item.file == qs.item.file then
            out[#out + 1] = { id = id, since = oq.helpSince }
        end
    end

    table.sort(out, function(x, y)
        if x.since ~= y.since then
            return x.since < y.since
        end

        return x.id < y.id
    end)
    for i, e in ipairs(out) do
        out[i] = e.id
    end

    return out
end

-- a party already out for the same mission with room for one more: it goes along (H.joinMission)
function Q.joinsMission(bot, qs)
    for id, ost in pairs(Q_state or {}) do
        local oq = ost.quest
        if id ~= bot:getID() and oq and oq.phase == 'errand' and ost.hunt and oq.kind == 'mission' and oq.item.file == qs.item.file then
            local b = GetPlayerByID(id)
            local ok, yes = pcall(function()
                return b ~= nil and b:isAlive() and hunt.joinMission ~= nil and hunt.joinMission(bot, b)
            end)
            if ok and yes then
                return true
            end
        end
    end

    return false
end

-- a bot waiting at the questgiver with a group for the same quest, room left, near its level
function Q.groupToJoin(bot, qs)
    local lvl = bot:getMainLvl()
    for id, ost in pairs(Q_state or {}) do
        local oq = ost.quest
        if id ~= bot:getID() and oq and oq.phase == 'talk' and oq.group and oq.item.file == qs.item.file then
            local o = GetPlayerByID(id)
            if o and o:isAlive() and math.abs(o:getMainLvl() - lvl) <= GROUP_LEVELS and #Q.joined(id) < oq.group.want then
                return o, oq
            end
        end
    end

    return nil
end

-- how many more it wants with it (0: alone), and whether the errand is a hard one for it
function Q.groupWish(bot)
    local lvl, job = bot:getMainLvl(), bot:getMainJob()
    if job == 9 then
        return 0, false -- (a Beastmaster has its pet)
    end

    -- (2026-12-27) pairs are rare: the higher the level, the harder it is to fight as two
    -- from GROUP_HARD_LVL always two more (was: one or two); two go out only when just one is around
    if lvl >= GROUP_HARD_LVL then
        return 2, true
    end

    if WEAK_JOBS[job] and lvl >= 5 then
        return math.random() < 0.5 and 2 or 1, true
    end

    return math.random() < GROUP_CASUAL and 1 or 0, false
end

-- a member waiting with its group leader: true while it waits, false when it is on its own again
local function thinkWith(bot, st, t)
    local qs = st.quest
    local lst = Q_state[qs.groupWith]
    local lq = lst and lst.quest
    local leader = GetPlayerByID(qs.groupWith)
    if leader and leader:isAlive() and lq and lq.phase == 'talk' and lq.group and t - qs.withSince < GROUP_WAIT.hard + 60 then
        return true
    end

    note(string.format('%s\'s quest group for "%s" broke up before it left: it goes on alone', bot:getName(), qs.item.name))
    qs.phase, qs.groupWith, qs.noGroup, qs.at = 'talk', nil, true, t + 2
    return false
end

-- the leader at the questgiver: 'wait', or what hunt.start / hunt.questParty returned, or false (alone, as before)
local function thinkGroup(bot, st, t, minutes)
    local qs = st.quest
    local g = qs.group
    local name = (qs.item.label and (qs.item.label .. ' ') or '') .. qs.item.name
    local joined = Q.joined(bot:getID())
    if #joined < g.want and t - g.since < g.wait then
        return 'wait'
    end

    local helpers = hunt.questHelpers and hunt.questHelpers(bot, g.want - #joined, joined) or {}
    local members = {}
    for _, m in ipairs(joined) do
        members[#members + 1] = m
    end

    for _, m in ipairs(helpers) do
        members[#members + 1] = m
    end

    local r = false
    -- (2026-12-28) no healer or nobody to fight in front among them: no group, each does it alone (easy prey only)
    local lacks = #members > 0 and hunt.questLacks and hunt.questLacks(bot, members) or {}
    if #lacks > 0 then
        note(string.format('%s waited %d s for company on "%s" and found no %s near Lv%d: each goes alone', bot:getName(), t - g.since, name,
            table.concat(lacks, ' and no '), bot:getMainLvl()))
    elseif #members > 0 then
        local okP, res = pcall(hunt.questParty, bot, members, minutes, '"' .. name .. '"')
        if not okP then
            note('quest group failed: ' .. tostring(res))
        end

        r = okP and res or false
    else
        note(string.format('%s waited %d s at the questgiver for company on "%s" (%s): nobody came, it goes alone', bot:getName(),
            t - g.since, name, g.hard and 'a hard one for it' or 'an easy one'))
    end

    qs.group = nil
    for _, m in ipairs(joined) do
        local mq = Q_state[m:getID()] and Q_state[m:getID()].quest
        if mq then
            if r then
                mq.phase, mq.groupWith = 'errand', nil
            else
                mq.phase, mq.groupWith, mq.noGroup, mq.at = 'talk', nil, true, t + 2
            end
        end
    end

    if r and #helpers > 0 then
        BotChat(bot:getID(), 0, pick({ 'thanks for coming along!', 'ty for the help', 'lets go :)' }))
    end

    return r
end

-- one second of a quest trip; returns 'zoning' or nil
function Q.think(bot, st)
    local qs = st.quest
    local t = now()
    local giver = qs.item.giver
    if bot:isDead() then
        gaveUp[bot:getID() .. ':' .. qs.item.file] = t
        st.quest = nil
        return
    end

    if bot:getZoneID() ~= giver.zone then
        if qs.phase == 'errand' then
            cameBack(qs) -- (the errand hunt ended without us: it died or was sent home)
        end

        return goTo(bot, giver) == 'zoning' and 'zoning' or nil
    end

    if qs.phase == 'errand' and not st.hunt then
        cameBack(qs)
        qs.at = t + rnd(TALK_TIME[1], TALK_TIME[2])
    end

    if BotIsMoving(bot:getID()) or t < qs.at then
        return
    end

    -- (2026-12-05) a mission with a boss fight: it asks lonely bots for help (bots_hunt.lua H.missionParty) and
    -- goes out with them; nobody around after HELP_WAIT: it leaves it for now (QUEST_GAP) and goes on with its day
    if qs.phase == 'talk' and qs.kind == 'mission' and qs.item.party and hunt and hunt.missionParty then
        local name = (qs.item.label and (qs.item.label .. ' ') or '') .. qs.item.name
        if not qs.helpSince then
            qs.helpSince = t
            BotChat(bot:getID(), 1, pick({ 'LFG ' .. name .. ', need a few people!', 'anyone free to help with ' .. name .. '?',
                                            'need help with a mission fight (' .. name .. '), any job welcome' }))
        end

        if Q.joinsMission(bot, qs) then
            qs.phase, qs.withParty, qs.went = 'errand', true, nil
            return
        end

        local mates = Q.sameMission(bot, qs)
        local minutes, had = Q.partyMinutes(bot, qs.item)
        local okP, r, why = pcall(hunt.missionParty, bot, minutes, '"' .. name .. '"', ranks.on() and qs.item.need or nil,
            mates, t - qs.helpSince >= HELP_WIDE)
        if not okP then
            note('mission party failed: ' .. tostring(r))
        elseif r then
            qs.phase = 'errand'
            if had > 0 then
                note(string.format('%s goes on with the mission "%s": %d min of it were done before, %d more', bot:getName(), name, had, minutes))
            end

            for _, id in ipairs(mates) do -- (those that came along: it is their mission too, as in the era)
                local ost = Q_state[id]
                if ost and ost.quest and ost.hunt then
                    ost.quest.phase, ost.quest.withParty, ost.quest.went = 'errand', true, nil
                end
            end

            return r == 'zoning' and 'zoning' or nil
        end

        if t - qs.helpSince >= HELP_WAIT then
            gaveUp[bot:getID() .. ':' .. qs.item.file] = t
            st.quest = nil
            note(string.format('%s found no help for the mission "%s": later%s', bot:getName(), name, why and (' (' .. tostring(why) .. ')') or ''))
            if math.random() < 0.5 then
                BotChat(bot:getID(), 0, pick({ 'nobody around for ' .. name .. ', maybe later', 'no help today, ill try again later' }))
            end
            return
        end

        qs.at = t + HELP_EVERY
        return
    end

    if qs.phase == 'with' then
        if thinkWith(bot, st, t) then
            qs.at = t + GROUP_EVERY
        end

        return
    end

    if qs.phase == 'talk' then
        if qs.errand and hunt and hunt.questParty and not qs.noGroup then
            -- company first: a group on the same quest to join, else its own wish
            if not qs.group then
                local other, oq = Q.groupToJoin(bot, qs)
                if other then
                    qs.phase, qs.groupWith, qs.withSince, qs.at = 'with', other:getID(), t, t + GROUP_EVERY
                    note(string.format('%s joins %s for "%s" (both on it, Lv%d and Lv%d)', bot:getName(), other:getName(), qs.item.name,
                        bot:getMainLvl(), other:getMainLvl()))
                    BotChat(bot:getID(), 0, pick({ 'oh youre doing ' .. qs.item.name .. ' too? lets go together', 'me too! inv pls',
                        'same quest here, group up?' }))
                    BotMoveTo(bot:getID(), qs.item.giver.x + rnd(-2, 2), qs.item.giver.y, qs.item.giver.z + rnd(-2, 2))
                    return
                end

                local want, hard = Q.groupWish(bot)
                if want > 0 then
                    qs.group = { want = want, hard = hard, since = t, wait = hard and GROUP_WAIT.hard or GROUP_WAIT.easy }
                    note(string.format('%s (Lv%d) wants %d more along for "%s" (%s): it waits up to %d s at the questgiver', bot:getName(),
                        bot:getMainLvl(), want, qs.item.name, hard and 'a hard one for it' or 'for company', qs.group.wait))
                    BotChat(bot:getID(), 1, pick({ 'anyone doing ' .. qs.item.name .. '? looking for ' .. want .. ' to come along',
                        'LFG ' .. qs.item.name .. ', ' .. want .. ' more, any job', 'going out for ' .. qs.item.name .. ', want company?' }))
                else
                    qs.noGroup = true
                end
            end

            if qs.group then
                local minutes = rnd(ERRAND_MIN[1], ERRAND_MIN[2])
                local r = thinkGroup(bot, st, t, minutes)
                if r == 'wait' then
                    qs.at = t + GROUP_EVERY
                    return
                elseif r then
                    qs.phase = 'errand'
                    return r == 'zoning' and 'zoning' or nil
                end

                qs.noGroup = true -- (alone after all: on below)
            end
        end

        if qs.errand and hunt then
            qs.phase = 'errand'
            local minutes = rnd(ERRAND_MIN[1], ERRAND_MIN[2])
            if hunt.start(bot, st, minutes) then
                return 'zoning'
            end

            if st.hunt then
                return
            end

            qs.phase = 'back' -- no camp for its level right now: it did the errand in town
        else
            qs.phase = 'back'
        end

        qs.at = t + rnd(TALK_TIME[1], TALK_TIME[2])
        return
    end

    if qs.phase == 'back' then
        finish(bot, st)
    end
end

-- the errand hunt is over (hunt returned 'home'): back to the questgiver instead of home
function Q.afterHunt(bot, st)
    local qs = st.quest
    if not qs or qs.phase ~= 'errand' then
        return nil
    end

    cameBack(qs)
    qs.at = now() + rnd(TALK_TIME[1], TALK_TIME[2])
    return goTo(bot, qs.item.giver)
end

function Q.drop(bot, st)
    st.quest = nil
end

function Q.describe(st)
    local qs = st.quest
    if not qs then
        return nil
    end

    local where = ({ talk = qs.group and 'at the questgiver, waiting for company' or 'at the questgiver', with = 'waiting with its quest group',
                     errand = 'out doing it', back = 'reporting back' })[qs.phase] or qs.phase
    return string.format('%s "%s" (%s)', qs.kind, qs.item.name, where)
end

-- its place in the expansion stories, for its chat: "Zilart 5/17, CoP 2-3" (or nil)
function Q.story(bot)
    local parts = {}
    for _, line in ipairs(LINES) do
        local list = Q.catalog().lines[line.key] or {}
        local done = lineDone(bot, line.key)
        if done > 0 and #list > 0 then
            local name = ({ zilart = 'Zilart', cop = 'CoP', toau = 'ToAU' })[line.key]
            parts[#parts + 1] = done >= #list and (name .. ' finished') or string.format('%s %d of %d', name, done, #list)
        end
    end

    return #parts > 0 and table.concat(parts, ', ') or nil
end

function Q.summary(bot)
    local rank = 1
    pcall(function()
        rank = bot:getRank(nationOf(bot))
    end)
    return rank, bot:getCharVar('[Bot]Quests')
end

return Q
