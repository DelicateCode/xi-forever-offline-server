-----------------------------------
-- !squad spells locked (2026-11-30, Cove: "!squad spells could list current spells that are locked that your squad
-- could learn"). With the launcher option "learn spells from scrolls" on, a spell a job learns at level 18 or above
-- needs its scroll given to the squad once (squad.lua squadLearnScroll). This lists, for the jobs your mates are on
-- now (main and support job), the spells they are high enough to cast but still need the scroll for, and how many
-- more come at higher levels. Blue magic is left out: it is learned from monsters, not scrolls.
--
-- Called from squad.lua (near Lua's local limit, so the work is here):
--   require('modules/custom/lua/squad_spells_locked')(player, squad, unlocks, ctx)
--   squad   = GetSquad(charId); unlocks = GetSquadUnlocks(charId)
--   ctx     = { say, pretty (spell name), jobNames, levelsFor (xi.squad.levelsFor), spellKey (SQUAD_SPELL_KEY) }
-----------------------------------
local BLU          = 16
local SCROLL_BASE  = 4608 -- a spell's scroll is item 4608 + spell id (squad.cpp squadScrollSpell)
local AUTO_BELOW   = 18
local PER_LINE     = 10

local hasScroll = {} -- [spell id] = true / false (cached: SquadScrollSpell looks at the item)

local function scrollTeaches(spellId)
    if hasScroll[spellId] == nil then
        local ok, sc = pcall(SquadScrollSpell, SCROLL_BASE + spellId)
        hasScroll[spellId] = ok and type(sc) == 'table' and sc.spell == spellId
    end

    return hasScroll[spellId]
end

-- [job id] = the highest level a mate has it at right now (main or support job)
local function jobsInSquad(player, squad, levelsFor)
    local jobs = {}
    for _, mate in ipairs(squad or {}) do
        local ok, main, sub, subLevel = pcall(levelsFor, mate, nil, player)
        if ok then
            if mate.mjob and mate.mjob > 0 and (jobs[mate.mjob] or 0) < main then
                jobs[mate.mjob] = main
            end

            if sub and sub > 0 and (jobs[sub] or 0) < subLevel then
                jobs[sub] = subLevel
            end
        end
    end

    return jobs
end

local function locked(player, squad, unlocks, ctx)
    local okData, D = pcall(require, 'modules/custom/lua/core_spell_data')
    if not okData or type(D) ~= 'table' or type(D.SPELL) ~= 'table' then
        ctx.say(player, 'The spell list could not be read, so the locked spells cannot be shown.')
        return
    end

    if type(SquadScrollSpell) ~= 'function' then
        ctx.say(player, 'This server is too old to list locked spells.')
        return
    end

    local jobs = jobsInSquad(player, squad, ctx.levelsFor)
    if next(jobs) == nil then
        ctx.say(player, 'You have no squad mates yet.')
        return
    end

    local now, later = {}, 0 -- now[job] = { names }
    for name, s in pairs(D.SPELL) do
        local id = s.id
        if id and id > 0 and id < 1024 and type(s.lv) == 'table' and not unlocks[ctx.spellKey + id] then
            local anyNow, anyLater = false, false
            for job, level in pairs(jobs) do
                local at = s.lv[job]
                if job ~= BLU and at and at >= AUTO_BELOW and at < 255 and scrollTeaches(id) then
                    if at <= level then
                        now[job] = now[job] or {}
                        table.insert(now[job], { at = at, name = ctx.pretty(string.lower(name)) })
                        anyNow = true
                    else
                        anyLater = true
                    end
                end
            end

            if anyLater and not anyNow then
                later = later + 1
            end
        end
    end

    local order = {}
    for job in pairs(now) do
        order[#order + 1] = job
    end

    table.sort(order)
    if #order == 0 then
        ctx.say(player, 'Nothing is locked at your mates\' current jobs and levels: every spell they can cast now is learned.')
    else
        ctx.say(player, 'Spells your mates could cast now but still need the scroll for (trade it to a mate, or !squad give scroll_of_<spell>):')
        for _, job in ipairs(order) do
            local list = now[job]
            table.sort(list, function(a, b)
                if a.at ~= b.at then
                    return a.at < b.at
                end

                return a.name < b.name
            end)

            local names = {}
            for _, entry in ipairs(list) do
                names[#names + 1] = entry.name
            end

            for i = 1, #names, PER_LINE do
                ctx.say(player, string.format('%s%s', i == 1 and ((ctx.jobNames[job] or ('job ' .. job)) .. ' (lv ' .. jobs[job] .. '): ') or '   ',
                    table.concat(names, ', ', i, math.min(i + PER_LINE - 1, #names))))
            end
        end
    end

    if later > 0 then
        ctx.say(player, string.format('%d more of their jobs\' spells come at higher levels (they need scrolls too).', later))
    end
end

-- (2026-12-01, Hasuko: "it says she learnt them and she doesn't know them") the level-up line ("<mate> learns: ...")
-- named every spell of the new level. With spells from scrolls on, the ones the job gets at 18 or above come only from
-- a scroll: they are named only when the squad already learned that scroll. Anything that goes wrong: the list as it was.
local function levelUpShown(mate, names, scrollsOn, unlocks, spellKey)
    if not scrollsOn or type(names) ~= 'table' or #names == 0 then
        return names
    end

    local ok, result = pcall(function()
        local D = require('modules/custom/lua/core_spell_data')
        local job = mate:getMainJob()
        local out = {}
        for _, name in ipairs(names) do
            local s = D.SPELL[string.upper(tostring(name))]
            local at = s and type(s.lv) == 'table' and s.lv[job]
            if not (at and at >= AUTO_BELOW and at < 255) or (s.id and unlocks[(spellKey or 60000) + s.id]) then
                out[#out + 1] = name
            end
        end

        return out
    end)

    return ok and type(result) == 'table' and result or names
end

-- require('modules/custom/lua/squad_spells_locked')(player, squad, unlocks, ctx) lists the locked spells;
-- .levelUpShown(mate, names, scrollsOn, unlocks, spellKey) filters the level-up line
return setmetatable({ levelUpShown = levelUpShown }, {
    __call = function(_, ...)
        return locked(...)
    end,
})
