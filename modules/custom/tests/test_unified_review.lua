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
-- (owner, 2026-12-08) the skillchain roles are gone from squad.lua: nobody is given an opener / closer role, a member's
-- weapon skill rules open and close skillchains. (This section tested who got which role, and that the player never did.)
local squad = readAll(string.format('%s/modules/custom/lua/squad.lua', server))
check(squad:find('local function skillchainRoles(player)', 1, true) == nil and squad:find('local function skillchainTick(mob)', 1, true) == nil,
    'S2: squad.lua gives no skillchain roles any more')
check(squad:find('xi.squad.skillchainRoles', 1, true) == nil, 'S2: nothing is exported for the bots to call (bots_party.lua asks first)')
check(squad:find("trust:addListener('WEAPONSKILL_USE', 'SQUAD_SC'", 1, true) ~= nil, 'S2: the opener\'s call in party chat stays (it listens to the weapon skill)')
print(string.format('test_unified_review: %d passed, %d failed', passed, failed))
os.exit(failed == 0 and 0 or 1)
