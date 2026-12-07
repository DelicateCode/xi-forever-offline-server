-- (2026-11-30, the owner; Discord: a PLD with a Rule Set never healed: its magic switch was off while the card said
-- "Actions ON") under a Rule Set the single action switches are ignored; all off still pauses. squad.lua SQUAD_SWITCHES,
-- run from the file itself.
--   luajit test_squad_switches_ruleset.lua <server root>
local ROOT = assert(arg[1], 'usage: test_squad_switches_ruleset.lua <server root>')
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end
local f = assert(io.open(ROOT .. '/modules/custom/lua/squad.lua', 'rb'))
local src = f:read('*a')
f:close()

local a = assert(src:find('SQUAD_SWITCHES = SQUAD_SWITCHES or {}', 1, true))
local b = assert(src:find('\nlocal commandObj', a, true))
SW_ALL = 15
assert((loadstring or load)(src:sub(a, b), '=squad.lua SQUAD_SWITCHES'))()
local E, N = SQUAD_SWITCHES.effective, SQUAD_SWITCHES.note

-- bits: melee 1, ranged 2, ja 4, magic 8
check(E(15 - 8, true) == 15, 'Rule Set, magic off: ignored (all on)')
check(E(15 - 1, true) == 15, 'Rule Set, melee off: ignored')
check(E(0, true) == 0, 'Rule Set, all off: still the pause')
check(E(15 - 8, false) == 7, 'job rules, magic off: counts as before')
check(E(0, false) == 0, 'job rules, all off: as before')
check(E(15, true) == 15 and E(15, false) == 15, 'all on: all on')

check(N(15 - 8, true) ~= nil, 'note when single switches are ignored')
check(N(15, true) == nil and N(0, true) == nil and N(7, false) == nil, 'no note when nothing is ignored')

-- the spawn uses it before the rules are built, and the sw command for a live mate
check(src:find('switches = SQUAD_SWITCHES.effective(switches, customSet ~= nil)', 1, true) ~= nil, 'squadSpawn applies it')
-- (owner, 2026-12-07, the sweep) the old body of !squad sw is gone: the command only says so
check(src:find("SQUAD_SWITCHES.effective(mask, live ~= nil", 1, true) == nil and src:find("if action == 'sw' or action == 'switch' or action == 'switches' then", 1, true) ~= nil,
    '!squad sw only says that the switches are gone')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
