-- lua/skateboard.lua: the skateboard mount's names, numbers, commands and how a venture brings it home (2026-12-03).
-- The file is loaded the way the map server loads a module file (the real modules/module_utils.lua) with the real
-- generated enums (scripts/enum/mount.codegen.lua, key_item.codegen.lua), the real squad_ventures.lua and stand-in
-- players. No server, no database; nothing is written.
--   luajit test_skateboard.lua <server folder>
local SERVER = arg[1]
assert(SERVER, 'usage: test_skateboard.lua <server folder>')

local passed, failed = 0, 0
local function check(c, label) if c then passed = passed + 1 else failed = failed + 1 io.write('FAIL: ', label, '\n') end end
local function section(n) io.write('\n== ', n, '\n') end

package.path = SERVER .. '/?.lua;' .. package.path
xi    = { settings = { main = { SKATEBOARD_ZONES = 2, SKATEBOARD_VENTURE_CHANCE = 1.0, MOUNTS = 1 } }, msg = { channel = { SYSTEM_3 = 29 } },
          effect = { MOUNTED = 252 }, objType = { TRUST = 2 } }
utils = { splitStr = function() return {} end }
zones = { [230] = { text = { KEYITEM_OBTAINED = 6400 } } }

assert(loadfile(SERVER .. '/scripts/enum/mount.codegen.lua'))()
assert(loadfile(SERVER .. '/scripts/enum/key_item.codegen.lua'))()
assert(loadfile(SERVER .. '/modules/module_utils.lua'))()                       -- as the loader does first
package.loaded['modules/module_utils'] = true                                   -- the file's own require
package.preload['modules/custom/lua/kit_paths'] = function() return { kit = '/nowhere/' } end   -- no venture files are read here
xi.xifoMounts = { NAMES = { [39] = 'Forever Crab' },                            -- mounts.lua is loaded before it
    enabled = function() return xi.settings.main.MOUNTS ~= 0 end }
assert(loadfile(SERVER .. '/modules/custom/lua/skateboard.lua'))()
local V = require('modules/custom/lua/squad_ventures')                          -- the same table squad.lua gets

section('numbers')
local S = xi.xifoSkateboard
check(xi.mount.SKATEBOARD == 51, 'xi.mount.SKATEBOARD is 51 (the game\'s mount 50)')
check(xi.keyItem.SKATEBOARD_COMPANION == 3122, 'xi.keyItem.SKATEBOARD_COMPANION is 3122')
check(S.MOUNT == 51 and S.KEY_ITEM == 3122, 'the module uses them')
check(S.KEY_ITEM == 3071 + S.MOUNT, 'key item = 3071 + mount, like every mount in mounts.lua')
check(S.KEY_ITEM - xi.keyItem.CHOCOBO_COMPANION == 50, 'the game asks for mount 50')
check(xi.mount.BUBBLE_CRAB == 39 and xi.keyItem.BUBBLE_CRAB_COMPANION == 3110, 'the game\'s own mounts are where they were')
check(xi.keyItem.SHEET_OF_SHADOW_LORD_TUNES == 3136, 'and the next key item after the mounts too')
check(xi.xifoMounts.NAMES[51] == 'Skateboard' and xi.xifoMounts.NAMES[39] == 'Forever Crab', 'mounts.lua can name it')

section('what the file registers')
check(#xi.module.registry == 1 and xi.module.registry[1].name == 'xifo_skateboard', 'one module')
check(#xi.module.registry[1].overrides == 0, 'no override')
local commands = {}
for _, c in ipairs(xi.module.commandRegistry) do commands[c.name] = c.command end
check(commands.skateboard ~= nil and commands.ollie ~= nil, '!skateboard and !ollie')
check(commands.skateboard.cmdprops.permission == 1 and commands.ollie.cmdprops.permission == 1,
    'both for GMs only: a player who types them learns nothing (it is a surprise)')
check(type(V.homeHooks) == 'table' and type(V.homeHooks.skateboard) == 'function', 'a hook on ventures that come home')

local function newPlayer(o)
    local p = { keys = {}, said = {}, special = {}, anims = {}, gm = 0, mount = nil, zone = 230 }
    for k, v in pairs(o or {}) do p[k] = v end
    function p:printToPlayer(text) self.said[#self.said + 1] = text end
    function p:hasKeyItem(k) return self.keys[k] == true end
    function p:addKeyItem(k) self.keys[k] = true end
    function p:delKeyItem(k) self.keys[k] = nil end
    function p:getGMLevel() return self.gm end
    function p:getZoneID() return self.zone end
    function p:messageSpecial(id, param) self.special[#self.special + 1] = { id, param } end
    function p:getStatusEffect(e)
        if e == xi.effect.MOUNTED and self.mount then
            local m = self.mount
            return { getPower = function() return m end }
        end
    end
    function p:delStatusEffectSilent(e) if e == xi.effect.MOUNTED then self.mount = nil end end
    function p:entityAnimationPacket(tag) self.anims[#self.anims + 1] = tag end
    return p
end

section('!skateboard (GM)')
local gm = newPlayer({ gm = 1 })
commands.skateboard.onTrigger(gm)
check(#gm.said == 1 and gm.said[1]:find('don\'t have it yet', 1, true) and gm.said[1]:find('towns and dungeons', 1, true)
    and gm.said[1]:find('1% an hour (12% for 12 hours)', 1, true), 'tells what you have, where it goes and the venture chance')
commands.skateboard.onTrigger(gm, 'GIVE')
check(gm.keys[3122] == true, 'give: the key item')
check(#gm.special == 1 and gm.special[1][1] == 6400 and gm.special[1][2] == 3122, 'with the game\'s own "obtained" line')
commands.skateboard.onTrigger(gm, 'give')
check(#gm.special == 1 and gm.said[#gm.said]:find('already', 1, true), 'a second give changes nothing')
gm.mount = 51
commands.skateboard.onTrigger(gm, 'take')
check(gm.keys[3122] == nil and gm.mount == nil, 'take removes it, and gets the rider off first')
commands.skateboard.onTrigger(gm, 'venture')
check(gm.keys[3122] == true and gm.said[#gm.said]:find('New mount: Skateboard!', 1, true), 'venture: handed over with the venture lines')
commands.skateboard.onTrigger(gm, 'venture')
check(gm.said[#gm.said]:find('already have', 1, true), 'venture again: nothing twice')
local elsewhere = newPlayer({ gm = 1, zone = 999 })
commands.skateboard.onTrigger(elsewhere, 'give')
check(elsewhere.keys[3122] == true and #elsewhere.special == 0, 'an area without that text still gives it')

section('where it can be ridden')
check(S.zonesText() == 'in towns and dungeons too', 'SKATEBOARD_ZONES 2')
xi.settings.main.SKATEBOARD_ZONES = 1
check(S.zonesText() == 'in towns too', 'SKATEBOARD_ZONES 1')
xi.settings.main.SKATEBOARD_ZONES = 0
check(S.zonesText() == 'only where every mount can go', 'SKATEBOARD_ZONES 0')
xi.settings.main.SKATEBOARD_ZONES = nil
check(S.zonesText() == 'only where every mount can go', 'a missing setting is the strict one')

section('the venture chance')
check(S.ventureChance(12) == 12 and S.ventureChance(1) == 1 and S.ventureChance(4) == 4, '1% an hour')
check(S.ventureChance(0.5) == 0.5, 'a venture called home after half an hour: half a percent')
check(S.ventureChance(40) == 12, 'never more than a 12-hour venture')
check(S.ventureChance(0) == 0 and S.ventureChance(nil) == 0 and S.ventureChance(-3) == 0, 'no time out, no chance')
xi.settings.main.SKATEBOARD_VENTURE_CHANCE = 0
check(S.ventureChance(12) == 0, 'the setting at 0 switches it off')
xi.settings.main.SKATEBOARD_VENTURE_CHANCE = nil
check(S.ventureChance(12) == 0, 'a missing setting too')
xi.settings.main.SKATEBOARD_VENTURE_CHANCE = 50
check(S.ventureChance(12) == 100, 'never more than 100')
xi.settings.main.SKATEBOARD_VENTURE_CHANCE = 1.0

section('a venture comes home')
local realRandom = math.random
local rolls = 0
local function roll(value) math.random = function() rolls = rolls + 1 return value end end
local told = {}
local function tell(_, text) told[#told + 1] = text end
local hook = V.homeHooks.skateboard

roll(0.5)                                                                       -- 50 on the 0-100 scale: not under 12
local p = newPlayer()
check(hook(p, { id = 'v1', camp = 'Qufim Island', hours = 12, mates = 2 }, tell) == false and not p.keys[3122] and #told == 0,
    'a roll over the chance: nothing, and not a word')
roll(0.119)                                                                     -- 11.9: under 12
check(hook(p, { id = 'v2', camp = 'Qufim Island', hours = 12, mates = 2 }, tell) == true and p.keys[3122] == true,
    'a roll under the chance: the key item')
check(#told == 2 and told[1]:find('Qufim Island', 1, true) and told[1]:find('skateboard', 1, true)
    and told[2]:find('/mount skateboard', 1, true), 'two lines: where it turned up, and how to ride it')
check(#p.special == 1 and p.special[1][2] == 3122, 'and the game\'s own "obtained" line')
for _, line in ipairs(told) do check(#line < 200, 'a line fits the chat log') end
rolls = 0
check(hook(p, { id = 'v3', camp = 'X', hours = 12, mates = 1 }, tell) == false and rolls == 0 and #told == 2,
    'a character who has it: no roll, nothing more')
roll(0.0)
local short = newPlayer()
check(hook(short, { id = 'v4', camp = 'X', hours = 0, mates = 1 }, tell) == false and not short.keys[3122],
    'a venture with no time out (called home at once): never, whatever the roll')
roll(0.0099)                                                                    -- 0.99: under the 1% of one hour
check(hook(short, { id = 'v5', camp = 'X', hours = 1, mates = 1 }, tell) == true, 'one hour: 1%')
xi.settings.main.MOUNTS = 0
roll(0.0)
local off = newPlayer()
check(hook(off, { id = 'v6', camp = 'X', hours = 12, mates = 1 }, tell) == false and not off.keys[3122],
    'mounts switched off on this world: not found')
xi.settings.main.MOUNTS = 1
check(hook(off, { id = 'v7', camp = 'X', hours = 12, mates = 1 }, tell) == true, 'and found again once they are on')
check(hook(newPlayer(), nil, tell) == false, 'a hand-in without details: nothing, no error')
math.random = realRandom

section('!ollie')
local rider = newPlayer({ gm = 1, mount = 51 })
commands.ollie.onTrigger(rider)
check(#rider.anims == 1 and rider.anims[1] == 'olie', 'plays the ollie routine by default')
commands.ollie.onTrigger(rider, 'cdam')
check(rider.anims[2] == 'cdam', 'or the routine asked for')
commands.ollie.onTrigger(rider, 'toolong')
check(#rider.anims == 2, 'a name that is not four letters is refused')
local crab = newPlayer({ gm = 1, mount = 39 })
commands.ollie.onTrigger(crab)
check(#crab.anims == 0, 'nothing on another mount')
local walker = newPlayer({ gm = 1 })
commands.ollie.onTrigger(walker)
check(#walker.anims == 0, 'nothing on foot')

io.write(string.format('\n%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
