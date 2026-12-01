-- (2026-11-30, Cove) !squad spells locked: the real squad_spells_locked.lua with stand-ins for the engine.
--   luajit test_squad_spells_locked.lua <server root>
local SERVER = assert(arg[1], 'usage: test_squad_spells_locked.lua <server root>')
package.path = SERVER .. '/?.lua;' .. package.path
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end

-- a tiny spell list: Cure II (WHM 11: automatic), Raise (WHM 25), Holy (WHM 50: later), Fire (BLM 13, RDM 19),
-- Head Butt (BLU 12/... ignored), Teleport-Holla (WHM 36, no scroll)
package.loaded['modules/custom/lua/core_spell_data'] = { SPELL = {
    CURE_II        = { id = 2,   lv = { [3] = 11 } },
    RAISE          = { id = 12,  lv = { [3] = 25, [5] = 38 } },
    HOLY           = { id = 21,  lv = { [3] = 50 } },
    FIRE           = { id = 144, lv = { [4] = 13, [5] = 19 } },
    HEAD_BUTT      = { id = 623, lv = { [16] = 12 } },
    COCOON         = { id = 547, lv = { [16] = 8 } },
    METALLIC_BODY  = { id = 637, lv = { [16] = 18 } },
    TELEPORT_HOLLA = { id = 120, lv = { [3] = 36 } },
} }
SquadScrollSpell = function(itemId)
    local spell = itemId - 4608
    if spell == 120 or spell > 512 then return nil end -- no scroll for these
    return { spell = spell, name = 'x' }
end

local said = {}
local ctx = {
    say = function(_, text) said[#said + 1] = text end,
    pretty = function(n) return (n:gsub('_', ' '):gsub('(%a)(%w*)', function(a, b) return a:upper() .. b end)) end,
    jobNames = { [3] = 'WHM', [4] = 'BLM', [5] = 'RDM', [16] = 'BLU' },
    spellKey = 60000,
    levelsFor = function(mate) return mate.lvl, mate.sjob or 0, mate.slvl or 0 end,
}

local locked = dofile(SERVER .. '/modules/custom/lua/squad_spells_locked.lua')
local squad = {
    { mjob = 3, lvl = 40, sjob = 5, slvl = 20 },   -- WHM40/RDM20
    { mjob = 16, lvl = 40 },                        -- BLU (learns from monsters)
}

locked(nil, squad, {}, ctx)
local text = table.concat(said, '\n')
check(text:find('WHM %(lv 40%): Raise') ~= nil, 'Raise listed for WHM 40: ' .. text)
check(text:find('Teleport') == nil, 'no scroll, not listed')
check(text:find('Cure II') == nil, 'below 18 is automatic')
check(text:find('RDM %(lv 20%): Fire') ~= nil, 'Fire for the RDM support job (19)')
check(text:find('Metallic') == nil and text:find('Head Butt') == nil, 'blue magic left out')
check(text:find('1 more') ~= nil, 'Holy counted for later')

said = {}
locked(nil, squad, { [60012] = true, [60144] = true }, ctx)
text = table.concat(said, '\n')
check(text:find('Raise') == nil and text:find('Fire') == nil, 'learned spells are not listed')
check(text:find('Nothing is locked') ~= nil, 'says nothing is locked now')

said = {}
locked(nil, {}, {}, ctx)
check(said[1] == 'You have no squad mates yet.', 'empty squad')

-- (2026-12-01, Hasuko) the level-up line: a spell at 18+ only once its scroll was given (scrolls on)
local mod = dofile(SERVER .. '/modules/custom/lua/squad_spells_locked.lua')
local whm = { getMainJob = function() return 3 end }
local shown = mod.levelUpShown(whm, { 'cure_ii', 'raise', 'holy', 'not_a_spell' }, true, { [60021] = true }, 60000)
check(table.concat(shown, ',') == 'cure_ii,holy,not_a_spell', 'level-up line: ' .. table.concat(shown, ','))
check(#mod.levelUpShown(whm, { 'raise' }, false, {}, 60000) == 1, 'scrolls off: everything named')

io.write(('squad_spells_locked: %d passed, %d failed\n'):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
