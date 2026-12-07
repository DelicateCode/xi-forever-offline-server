-- (2026-12-07, manual test: the Gambits window never finished loading the Rule Sets) a set problem line ("prob") longer
-- than one chat line was turned into an error, so the addon never got the rest of the list. Its text is for the player,
-- like an error's, so it is shortened now; data lines are still never cut.
--   luajit test_gambits_reply_problem.lua <server folder>
local SERVER = assert(arg[1], 'usage: test_gambits_reply_problem.lua <server folder>')
local passed, failed = 0, 0
local function check(c, label) if c then passed = passed + 1 else failed = failed + 1 io.write('FAIL: ', label, '\n') end end

xi = { msg = { channel = { SYSTEM_3 = 1 } } }
local G = dofile(string.format('%s/modules/custom/lua/gambits_squad.lua', SERVER))
local sent = {}
local player = { printToPlayer = function(_, line) sent[#sent + 1] = line end }
local long = string.rep('x', 200)

G.reply(player, 1, 'prob', long)
check(#sent[1] <= G.REPLY_MAX and sent[1]:find('^GSQ|1|prob|xxx') and sent[1]:find('%.%.%.$'), 'a long problem line is shortened, not dropped')

G.reply(player, 2, 'err', 'code', long)
check(#sent[2] <= G.REPLY_MAX and sent[2]:find('^GSQ|2|err|code|xxx'), 'a long error text is still shortened')

G.reply(player, 3, 'set', long)
check(sent[3] == 'GSQ|3|err|toolong|an answer did not fit one chat line', 'a long data line is still refused, never cut')

G.reply(player, 4, 'prob', 'set 6: rule 2: unknown target')
check(sent[4] == 'GSQ|4|prob|set 6: rule 2: unknown target', 'a short problem line is unchanged')

print(string.format('test_gambits_reply_problem: %d passed, %d failed', passed, failed))
os.exit(failed == 0 and 0 or 1)
