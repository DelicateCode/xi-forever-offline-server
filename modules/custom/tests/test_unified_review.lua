-- (2026-12-07, review of PR #68) two checks for squad mates and the members the gambit engine runs:
--   S1: the Gambits editor's Summoner section (sms, smba ...) refuses you (slot 99) and an engine-run bot: it never reaches the
--       avatar switch, which would dismiss the real character's avatar (S.release -> despawnPet).
--   S2: skillchainRoles with squad mates only (no engine-run member in the party) gives the roles it gave before unified
--       gambits: the first melee mate opens (a Red Mage last), the rest close, a lone melee mate holds for yours.
--   luajit test_unified_review.lua <server folder>
local server = assert(arg[1], 'usage: test_unified_review.lua <server folder>')
local passed, failed = 0, 0
local function check(c, label) if c then passed = passed + 1 else failed = failed + 1 io.write('FAIL: ', label, '\n') end end
local function readAll(p) local f = assert(io.open(p, 'rb')); local s = f:read('*a'); f:close(); return (s:gsub('\r\n', '\n')) end

-- S1 ---------------------------------------------------------------------------------------------------------------------
local released, summoned = 0, 0
package.loaded['modules/custom/lua/squad_summoner'] = {
    getRules = function() return {} end,
    release = function() released = released + 1 end,
    switchTo = function() released = released + 1 end,
    setChoice = function() released = released + 1 end,
    summon = function() summoned = summoned + 1 end,
}
xi = { msg = { channel = { SYSTEM_3 = 1 } }, job = { SMN = 15 }, objType = { TRUST = 2, PC = 0 }, squad = {} }
GetSquad = function() return {} end
local me = { id = 2000000000, slot = 99, name = 'Me', mjob = 15, me = true, bot = false, entity = {} }
local bot = { id = 16000135, slot = 16000135, name = 'Bot', mjob = 15, me = false, bot = true, entity = {} }
xi.squad.extraMembers = function() return { me, bot } end
local G = dofile(string.format('%s/modules/custom/lua/gambits_squad.lua', server))
local sent = {}
local player = { printToPlayer = function(_, line) sent[#sent + 1] = line end, getID = function() return 1 end,
                 getPartyWithTrusts = function() return {} end, getParty = function() return {} end }
-- every Summoner section request (each goes through smnMate)
for _, kind in ipairs({ 'smg', 'sms', 'smr', 'smd', 'smm', 'smp', 'smb', 'smbs', 'smbr', 'smbc', 'smba' }) do
    for _, slot in ipairs({ '99', '16000135' }) do
        sent = {}
        local handler = G._requests and G._requests[kind]
        if handler then
            pcall(handler, player, { '!gsq', '7', slot, 'carbuncle', '1' })
        end

        local refused = false
        for _, line in ipairs(sent) do
            refused = refused or line:find('|err|notmate|', 1, true) ~= nil
        end

        check(handler ~= nil and refused, string.format('S1: %s for slot %s is refused (notmate)', kind, slot))
    end
end

check(released == 0 and summoned == 0, string.format('S1: no avatar released or summoned (%d, %d)', released, summoned))

-- S2 ---------------------------------------------------------------------------------------------------------------------
local squad = readAll(string.format('%s/modules/custom/lua/squad.lua', server))
local a = assert(squad:find('local SC_MELEE    =', 1, true), 'SC_MELEE')
local b = assert(squad:find('local wsNames     = nil', a, true), 'end of the constants')
local c = assert(squad:find('local function skillchainRoles(player)', b, true), 'skillchainRoles')
local d = assert(squad:find('local function skillchainTick(mob)', c, true), 'skillchainTick')
local trusts = {}
ai = { tp = { OPENER = 1, CLOSER_UNTIL_TP = 2, ASAP = 3 }, s = { HIGHEST = 1 } }
local chunk = string.format('local squadTrusts = ...\n%s\n%s\nreturn skillchainRoles, SC_ROLE', squad:sub(a, b - 1), squad:sub(c, d - 1))
local roles, SC_ROLE = assert(loadstring(chunk, 'squad.lua skillchainRoles'))(function()
    local copy = {}
    for i, t in ipairs(trusts) do
        copy[i] = t
    end

    return copy
end)

local function mate(mateId, job)
    local m = { vars = { SQUAD_ID = mateId }, job = job, settings = nil }
    function m:getLocalVar(k) return self.vars[k] or 0 end
    function m:setLocalVar(k, v) self.vars[k] = v end
    function m:isAlive() return true end
    function m:getMainJob() return self.job end
    function m:getID() return 100 + mateId end
    function m:getGambitsEnabled() return false end
    function m:setTrustTPSkillSettings(trigger, select, value) self.settings = { trigger, select, value } end
    return m
end

local leader = { getID = function() return 1 end }
function leader:getParty() return { leader } end

-- one melee mate: alone (holds for yours)
trusts = { mate(1, 1) }
roles(leader)
check(trusts[1].vars.SQUAD_SC_ROLE == SC_ROLE.alone, 'S2: a lone melee mate is alone')

-- two melee mates: the first by mate id opens, the other closes
trusts = { mate(2, 1), mate(1, 6) }
roles(leader)
check(trusts[2].vars.SQUAD_SC_ROLE == SC_ROLE.opener and trusts[1].vars.SQUAD_SC_ROLE == SC_ROLE.closer, 'S2: mate 1 opens, mate 2 closes')

-- a Red Mage opens only if nobody else can
trusts = { mate(1, 5), mate(2, 7) }
roles(leader)
check(trusts[2].vars.SQUAD_SC_ROLE == SC_ROLE.opener and trusts[1].vars.SQUAD_SC_ROLE == SC_ROLE.closer, 'S2: the Red Mage closes, the Paladin opens')

-- a mage takes no role
trusts = { mate(1, 1), mate(2, 4) }
roles(leader)
check(trusts[1].vars.SQUAD_SC_ROLE == SC_ROLE.alone and trusts[2].vars.SQUAD_SC_ROLE == nil, 'S2: the Black Mage takes no role; the melee mate is alone')

-- the player is never counted, even with its own gambits on: a melee player with !gambits on in the party list
local me = mate(0, 1)
function me:getID() return 1 end
function me:getGambitsEnabled() return true end
local withMe = { getID = function() return 1 end }
function withMe:getParty() return { me } end
trusts = { mate(1, 1) }
roles(withMe)
check(me.vars.SQUAD_SC_ROLE == nil and trusts[1].vars.SQUAD_SC_ROLE == SC_ROLE.alone,
    'S2: the player (gambits on) takes no automatic role and the lone melee mate stays alone')

print(string.format('test_unified_review: %d passed, %d failed', passed, failed))
os.exit(failed == 0 and 0 or 1)
