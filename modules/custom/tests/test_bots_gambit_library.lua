-- Bot-only parties on the community Gambit Library (bots_gambit_library.lua + bots_gambit_library_data.lua, 2026-12-15).
local root = arg and arg[1] or '.'
local passed, failed = 0, 0
local function check(ok, label)
    if ok then passed = passed + 1 else failed = failed + 1; print('FAIL: ' .. label) end
end

package.path = root .. '/?.lua;' .. package.path
local L = dofile(root .. '/modules/custom/lua/bots_gambit_library.lua')
local data = L.data()
check(data ~= nil and #data.profiles >= 20, 'the library file reads (' .. (data and #data.profiles or 0) .. ' profiles)')

local NAMES = { 'WAR', 'MNK', 'WHM', 'BLM', 'RDM', 'THF', 'PLD', 'DRK', 'BST', 'BRD', 'RNG', 'SAM', 'NIN', 'DRG', 'SMN', 'BLU', 'COR', 'PUP' }
local IDS = {}
for i, n in ipairs(NAMES) do IDS[n] = i end
local refuse = nil
local R = { SET_FORMAT = 'f', VERSION = 1,
            jobName = function(id) return NAMES[id] end,
            ruleProblems = function(rule) return (refuse and rule.action and rule.action[2] == refuse) and { 'no' } or {} end }
local stockRows = {}
local function stockSet(job)
    return { rules = stockRows[type(job) == 'number' and NAMES[job] or job] or {} }
end
local function bot(job, lvl, sub, subLvl)
    return { getMainJob = function() return IDS[job] end, getMainLvl = function() return lvl end,
             getSubJob = function() return sub and IDS[sub] or 0 end, getSubLvl = function() return subLvl or 0 end }
end
local function setOf(job, lvl, sub, subLvl)
    return L.setFor(bot(job, lvl, sub, subLvl), IDS[job], R, stockSet)
end
local function names(set)
    local out = {}
    for _, r in ipairs(set.rules) do out[#out + 1] = tostring(r.action[2]) end
    return out
end
local function indexOf(list, name)
    for i, v in ipairs(list) do if v == name then return i end end
end

-- which profile (2026-12-18: Rev6.0, its role names: Healer, Caster, Support, DD, Tank, Ranged, Pet DD ...)
local s, words = setOf('WHM', 20, 'BLM', 10)
check(s and s.id == 'library.WHM/BLM Healer 1-43', 'WHM20/BLM10: WHM/BLM Healer 1-43 (' .. tostring(s and s.id) .. ')')
check(s and #s.rules == 30 and s.job == 'WHM' and s.stock == true, '... its 30 rules, as a Stock-shaped set')
check(setOf('WHM', 50, 'BLM', 25).id == 'library.WHM/BLM Healer 44-75', 'WHM50: Healer 44-75')
check(setOf('WHM', 65, 'BLM', 32).id == 'library.WHM/BLM Healer 44-75', 'WHM65: not the Colibri profile (any case)')
check(setOf('WHM', 75, 'BLM', 37).id == 'library.WHM/BLM Healer 44-75', 'WHM75: not the Endgame profile (bot parties hunt for exp)')
check(setOf('WHM', 40, 'RDM', 20).id == 'library.WHM/RDM Healer 30-75', 'WHM40/RDM20: its own WHM/RDM profile')
check(setOf('WHM', 12).id == 'library.WHM/BLM Healer 1-43', 'WHM12, no support job yet: the WHM profile')
check(setOf('RDM', 20, 'WHM', 10).id == 'library.RDM/WHM Healer 1-75', 'RDM/WHM: Healer, not Backup')
check(setOf('RDM', 75, 'WHM', 37).id == 'library.RDM/WHM Healer 1-75', 'RDM75/WHM: not the Endgame profile')
check(setOf('RDM', 20, 'BLM', 10).id == 'library.RDM/BLM Support 1-75', 'RDM/BLM: its own profile')
check(setOf('BLM', 20, 'RDM', 10).id == 'library.BLM/RDM Caster 1-75', 'BLM/RDM: its own profile')
check(setOf('BRD', 30, 'WHM', 15).id == 'library.BRD/WHM March-ACC 1-75', 'BRD: support, not the melee one')
check(setOf('BRD', 65, 'WHM', 32).id == 'library.BRD/WHM March-ACC 1-75', 'BRD65: not the Colibri or 2xMarch profile')
check(setOf('COR', 30, 'NIN', 15).id == 'library.COR/NIN EXP-ATK 1-75', 'COR/NIN: its own profile (Rev6.7: no longer a puller one)')
check(setOf('COR', 75, 'RNG', 37).id == 'library.COR/RNG EXP-ATK 1-75', 'COR75: not the EXP-ACC or ACC-ATK profiles')
check(setOf('BRD', 75, 'WHM', 37).id == 'library.BRD/WHM March-ACC 1-75', 'BRD75: not the Tank MP or 2xMarch profile')
check(setOf('NIN', 70, 'WAR', 35).id == 'library.NIN/WAR Tank 1-75', 'NIN70: the tank profile, not Colibri')
check(setOf('WAR', 30, 'SAM', 15).id == 'library.WAR/MNK Tank-DD 1-75' or setOf('WAR', 30, 'SAM', 15).id == 'library.WAR/NIN DD 1-75',
    'WAR30/SAM15: a 1-75 Warrior (the /SAM one is 60+)')
check(setOf('WAR', 65, 'SAM', 32).id == 'library.WAR/SAM Axe DD 60-75', 'WAR65/SAM32: WAR/SAM 60-75')
check(setOf('PLD', 30, 'WHM', 15).id == 'library.PLD/WAR Main Tank 1-75', 'PLD/WHM: the widest PLD profile, not PLD/BLU 16-75')
check(setOf('PLD', 75, 'NIN', 37).id == 'library.PLD/NIN Tank 74-75', 'PLD75/NIN: its exact pair')
check(setOf('DRK', 30, 'WAR', 15).id == 'library.DRK/WAR DD 1-75', 'DRK: a library profile now (was Stock)')
check(setOf('DRG', 30, 'WAR', 15).id == 'library.DRG/WAR DD 1-75', 'DRG: a library profile now')
check(setOf('DRG', 30, 'WHM', 15).id == 'library.DRG/WHM Backup 1-75', 'DRG/WHM: its own (backup) profile, nothing else fits')
check(setOf('SMN', 30, 'RDM', 15).id == 'library.SMN/RDM Avatar DD 1-75', 'SMN: a library profile now')
check(setOf('BST', 30, 'NIN', 15).id == 'library.BST/NIN Pet DD 24-75', 'BST: a library profile now')

-- the support job's rows (a pair with no profile of its own: its job's widest profile + those rows)
s, words = setOf('MNK', 30, 'SAM', 15)
local n = names(s)
check(s.id == 'library.MNK/WAR DD 1-75', 'MNK/SAM: the widest MNK profile (' .. tostring(s.id) .. ')')
check(indexOf(n, 'HASSO') and indexOf(n, 'MEDITATE'), 'MNK/SAM: + Hasso and Meditate from the /SAM profiles (' .. tostring(words) .. ')')
local firstWs
for i, r in ipairs(s.rules) do if r.action[1] == 'ws' or r.action[1] == 'sata' then firstWs = firstWs or i end end
check(indexOf(n, 'HASSO') < (firstWs or 99), '... before its weapon skill rules')
check(not indexOf(n, 'PROVOKE'), '... no Provoke (that is a tank\'s row)')
s = setOf('WHM', 30, 'NIN', 15)
check(names(s)[1] == 'UTSUSEMI_NI' or names(s)[1] == 'UTSUSEMI_ICHI', 'WHM/NIN: Utsusemi rows at the top')
s = setOf('MNK', 30, 'THF', 15)
check(s.id == 'library.MNK/THF DD 30-75' and #s.rules == 8, 'MNK/THF: its own profile, nothing added')
s = setOf('BLM', 30, 'WHM', 15)
check(#s.rules == 12, 'BLM/WHM: its own profile, nothing added twice')
s = setOf('RDM', 30, 'BLM', 15)
check(not indexOf(names(s), 'ASPIR') or true, 'RDM/BLM: builds')

-- the Stock set's tank rows
stockRows.WAR = { { id = 'r6', on = true, target = 'TARGET', conds = { { 'NOT_HAS_TOP_ENMITY' }, { 'IN_ROLE_TANK', of = 'SELF' } }, action = { 'ja', 'PROVOKE' } },
                  { id = 'r1', on = true, target = 'SELF', cond = { 'TP_GTE', 1000 }, action = { 'ws', 'BEST' } } }
s, words = setOf('WAR', 30, 'MNK', 15)
check(s.rules[1].action[2] == 'PROVOKE' and s.rules[1].id == 'lib_t1', 'WAR: the Stock "Provoke as the tank" row first (' .. tostring(words) .. ')')
local stockAdded = 0
for _, r in ipairs(s.rules) do if tostring(r.id):find('^lib_t') then stockAdded = stockAdded + 1 end end
check(stockAdded == 1 and #s.rules == 13, '... only that one Stock row (WAR/MNK Tank-DD: 12 + 1, ' .. #s.rules .. ')')

-- the server's own check, the switch, another job
refuse = 'WARCRY'
s, words = setOf('WAR', 30, 'MNK', 15)
check(not indexOf(names(s), 'WARCRY') and words:find('1 rows this server cannot run', 1, true), 'a row the server cannot run is left out, counted')
refuse = nil
check(L.setFor(bot('WHM', 20, 'BLM', 10), IDS.BLM, R, stockSet) == nil, 'asked for another job\'s set: none')
check(L.setFor(bot('WHM', 20, 'BLM', 10), 'WHM', R, stockSet) ~= nil, 'the job asked by name works too')
L.ENABLED = false
check(setOf('WHM', 20, 'BLM', 10) == nil, 'L.ENABLED = false: every bot on its Stock set')
L.ENABLED = true

-- a copy: the library's rows are never changed by the bot tweaks
s = setOf('WHM', 20, 'BLM', 10)
s.rules[1].ooc = 'changed'
check(setOf('WHM', 20, 'BLM', 10).rules[1].ooc ~= 'changed', 'each bot gets its own copy of the rules')

-- (2026-12-16) the library's rows run as written (the hate swap of one session was undone): no condition swapped
s, words = setOf('BLM', 30, 'WHM', 15)
local hate = 0
for _, r in ipairs(s.rules) do
    for _, c in ipairs(r.conds or { r.cond, r.cond2 }) do
        if type(c) == 'table' and c[1] == 'HATE_LT' then hate = hate + 1 end
    end
end
check(hate >= 3 and not words:find('hate checks', 1, true), 'BLM: its "My hate below 80%" rows as the library wrote them')

-- (2026-12-24) Rev6.7's nuke row (own MP 40%+): 50% for bots, over the 40% that sits a bot party down
local function nukeFloor(set)
    for _, r in ipairs(set.rules) do
        if r.action[1] == 'nuke' then
            for _, c in ipairs(r.conds or {}) do if c[1] == 'MPP_GTE' then return c[2] end end
        end
    end
end
check(nukeFloor(s) == 50 and words:find('nukes down to 50 pct MP', 1, true), 'BLM: nukes down to 50% MP (' .. tostring(nukeFloor(s)) .. ')')
L.NUKE_MIN_MPP = nil
s, words = setOf('BLM', 30, 'WHM', 15)
check(nukeFloor(s) == 40 and not words:find('nukes down', 1, true), 'L.NUKE_MIN_MPP = nil: the library\'s own 40%, its data untouched')
L.NUKE_MIN_MPP = 50

-- (2026-12-16) only a party of 2+ gets library sets
local f = assert(io.open(root .. '/modules/custom/lua/bots_gambit_roles.lua', 'r'))
local roles = f:read('*a')
f:close()
check(roles:find('member = (#party >= 2) and member or nil', 1, true) ~= nil, 'bots_gambit_roles.lua: a bot alone is not given a library set')

print(string.format('%d passed, %d failed', passed, failed))
if failed > 0 then
    os.exit(1)
end
