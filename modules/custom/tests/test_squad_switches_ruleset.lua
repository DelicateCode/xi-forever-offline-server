-- (owner, 2026-12-08) the action switches, "Melee off" and the "all off" pause are gone for good: nothing in squad.lua reads
-- a switch any more. (2026-11-30: this file tested SQUAD_SWITCHES.effective, the rule "under a Rule Set the single
-- switches are ignored"; with the Stock sets every member has a set, and the code went.)
--   luajit test_squad_switches_ruleset.lua <server root>
local ROOT = assert(arg[1], 'usage: test_squad_switches_ruleset.lua <server root>')
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end
local f = assert(io.open(ROOT .. '/modules/custom/lua/squad.lua', 'rb'))
local src = f:read('*a')
f:close()

check(src:find('SQUAD_SWITCHES.effective', 1, true) == nil and src:find('SQUAD_SWITCHES.note', 1, true) == nil,
    'the "switches under a Rule Set" helpers are gone')
check(src:find('activeSwitches', 1, true) == nil and src:find('switchForAction', 1, true) == nil and src:find('switchesForMob', 1, true) == nil,
    'no rule is dropped by a switch while a mate\'s rules are built')
check(src:find('activeBehavior', 1, true) == nil and src:find('behaviorFilter', 1, true) == nil and src:find('ROLE_KEEPS', 1, true) == nil,
    'no rule is dropped or changed by a Role or a Mode')
check(src:find("if action == 'sw' or action == 'switch' or action == 'switches' then", 1, true) ~= nil
    and src:find("if action == 'role' or action == 'mode' then", 1, true) ~= nil, '!squad sw, !squad role and !squad mode still answer (that they are gone)')
check(src:find('function SQUAD_SWITCHES.stockSets()', 1, true) ~= nil and src:find('function SQUAD_SWITCHES.autoAttack(choice, jobId)', 1, true) ~= nil
    and src:find('function SQUAD_SWITCHES.wsByRules()', 1, true) ~= nil, 'what is left under that name: the Stock sets, auto-attack and weapon-skills-by-rules answers')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)