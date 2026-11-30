-- (2026-11-30, Discord SprinklesAK "Self: MP >= 50%" on a bot never fired) a bot player's Rule Set conditions with their own
-- subject (Self / Enemy: id + subject * ai.SUBJECT_STEP), the conditions bots can judge, and the note when a set is chosen.
-- The real bots_party.lua and gambits.lua are loaded with stand-ins for the engine; nothing is written.
--   luajit test_bots_rule_subjects.lua <server root>
local SERVER = assert(arg[1], 'usage: test_bots_rule_subjects.lua <server root>')
local LUA = SERVER .. '/modules/custom/lua'
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end

dofile(SERVER .. '/scripts/globals/gambits.lua')
xi = rawget(_G, 'xi') or {}
xi.recast = { ABILITY = 1 }
xi.magic = { spell = {} }
xi.objType = { PC = 1, MOB = 2 }
xi.effectFlag = { ERASABLE = 2 }
xi.squad = { profileFor = function() return {} end }
package.preload['modules/custom/lua/squad_jobs'] = function() return dofile(LUA .. '/squad_jobs.lua') end
package.preload['modules/custom/lua/squad_rulesets'] = function() error('not needed') end
GetSpell = function() return nil end
GetAbility = function() return nil end

local P = dofile(LUA .. '/bots_party.lua')
local chk = P._check
local C, S = ai.c, ai.SUBJECT_STEP

local function entity(t)
    local e = { hpp = t.hpp or 100, mpp = t.mpp or 0, maxmp = t.maxmp or 0, obj = t.obj or 1, engaged = t.engaged or false,
                eco = t.eco, flags = t.flags or 0, mods = t.mods or {} }
    function e:getHPP() return self.hpp end
    function e:getMPP() return self.mpp end
    function e:getMaxMP() return self.maxmp end
    function e:getObjType() return self.obj end
    function e:isEngaged() return self.engaged end
    function e:getEcosystem() return self.eco end
    function e:hasStatusEffectByFlag(f) return self.flags % (f * 2) >= f end
    function e:getMod(m) return self.mods[m] or 0 end
    function e:getID() return t.id or 0 end
    return e
end

local bot = entity({ id = 1, mpp = 80, maxmp = 300 })
local mob = entity({ id = 2, hpp = 40, obj = 2, eco = 8 })
local ctx = { self = bot, mob = mob, members = {} }

-- the report: Check Enemy -> Act on Enemy, "Target: HP < 50%" and "Self: MP >= 50%"
local rule = { { C.HPP_LT, 50 }, { C.MPP_GTE + S * ai.subject.SELF, 50 } }
check(chk(rule, mob, ctx), 'Target HP < 50% + Self MP >= 50%: fires (bot 80% MP, monster 40% HP)')
bot.mpp = 30
check(not chk(rule, mob, ctx), '... and not with the bot at 30% MP')
bot.mpp = 80
mob.hpp = 70
check(not chk(rule, mob, ctx), '... and not with the monster at 70% HP')
mob.hpp = 40

-- the old way still works: an MP check on the monster without a subject is about the bot (2026-11-17)
check(chk({ C.MPP_GTE, 50 }, mob, ctx), '"Target: MP >= 50%" on an enemy rule: still read on the bot, as before')

-- Enemy subject on a party rule: "Party member HP < 50% + Enemy HP >= 20%"
local ally = entity({ id = 3, hpp = 45 })
local partyRule = { { C.HPP_LT, 50 }, { C.HPP_GTE + S * ai.subject.ENEMY, 20 } }
check(chk(partyRule, ally, ctx), 'Enemy subject: reads the monster (40% >= 20%)')
check(not chk(partyRule, ally, { self = bot, members = {} }), 'Enemy subject with no enemy: false')

-- Self subject on a party rule reads the bot, not the member
check(chk({ C.MPP_GTE + S * ai.subject.SELF, 50 }, ally, ctx), 'Self subject on a party rule: the bot (80% MP)')
check(not chk({ C.MPP_GTE, 50 }, ally, ctx), 'no subject on a party rule: the member (no MP)')

-- conditions bots can judge now
check(chk({ C.HAS_MP_MPP_GTE, 50 }, bot, ctx), 'HAS_MP_MPP_GTE')
check(not chk({ C.HAS_MP, 0 }, ally, ctx), 'HAS_MP: false without an MP pool')
check(chk({ C.ENEMY_ECOSYSTEM, 8 }, ally, ctx) and not chk({ C.ENEMY_ECOSYSTEM, 9 }, ally, ctx), 'ENEMY_ECOSYSTEM reads the enemy')
ally.flags = 2
check(chk({ C.ERASABLE, 0 }, ally, ctx), 'ERASABLE')
check(chk({ C.MOD_LT, 7 + 2 * 65536 }, bot, ctx), 'MOD_LT (no shadows < 2)')
check(chk({ C.OUT_OF_COMBAT, 0 }, bot, ctx), 'OUT_OF_COMBAT: bot not engaged')
bot.engaged = true
check(not chk({ C.OUT_OF_COMBAT, 0 }, bot, ctx), '... false while engaged')
check(not chk({ C.TIMER, 30 }, bot, ctx), 'TIMER: still a condition bots cannot judge (rule never fires)')

-- the note when a set is chosen
local function condList(r) return r.conds or { r.cond, r.cond2 } end
local set = { rules = {
    { cond = { 'HPP_LT', 50 } },
    { conds = { { 'MPP_GTE', 50, of = 'SELF' }, { 'TIMER', 30 } } },
    { cond = { 'MB_AVAILABLE' } },
    { cond = { 'OUT_OF_COMBAT' } },
} }
local missed = P.unjudged(set, condList)
check(#missed == 2 and missed[1].rule == 2 and missed[1].cond == 'TIMER' and missed[2].rule == 3 and missed[2].cond == 'MB_AVAILABLE',
    'unjudged: rule 2 (TIMER) and rule 3 (MB_AVAILABLE)')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
