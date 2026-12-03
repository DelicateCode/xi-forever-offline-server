-- lua/skateboard.lua: the skateboard mount's names, numbers and commands (2026-12-03).
-- The file is loaded the way the map server loads a module file (the real modules/module_utils.lua) with the real
-- generated enums (scripts/enum/mount.codegen.lua, key_item.codegen.lua) and stand-in players.
-- No server, no database; nothing is written.
--   luajit test_skateboard.lua <server folder>
local SERVER = arg[1]
assert(SERVER, 'usage: test_skateboard.lua <server folder>')

local passed, failed = 0, 0
local function check(c, label) if c then passed = passed + 1 else failed = failed + 1 io.write('FAIL: ', label, '\n') end end
local function section(n) io.write('\n== ', n, '\n') end

package.path = SERVER .. '/?.lua;' .. package.path
xi    = { settings = { main = { SKATEBOARD_ZONES = 2 } }, msg = { channel = { SYSTEM_3 = 29 } }, effect = { MOUNTED = 252 } }
utils = { splitStr = function() return {} end }
zones = { [230] = { text = { KEYITEM_OBTAINED = 6400 } } }

assert(loadfile(SERVER .. '/scripts/enum/mount.codegen.lua'))()
assert(loadfile(SERVER .. '/scripts/enum/key_item.codegen.lua'))()
assert(loadfile(SERVER .. '/modules/module_utils.lua'))()                       -- as the loader does first
package.loaded['modules/module_utils'] = true                                   -- the file's own require
xi.xifoMounts = { NAMES = { [39] = 'Forever Crab' } }                           -- mounts.lua is loaded before it
assert(loadfile(SERVER .. '/modules/custom/lua/skateboard.lua'))()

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
check(#xi.module.registry[1].overrides == 0, 'no override: nothing gives the mount by itself')
local commands = {}
for _, c in ipairs(xi.module.commandRegistry) do commands[c.name] = c.command end
check(commands.skateboard ~= nil and commands.ollie ~= nil, '!skateboard and !ollie')
check(commands.skateboard.cmdprops.permission == 0 and commands.ollie.cmdprops.permission == 1, '!skateboard for everyone, !ollie for GMs')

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

section('!skateboard')
local p = newPlayer()
commands.skateboard.onTrigger(p)
check(#p.said == 1 and p.said[1]:find('don\'t have it yet', 1, true) and p.said[1]:find('towns and dungeons', 1, true), 'tells a player what they have and where it goes')
commands.skateboard.onTrigger(p, 'give')
check(not p.keys[3122] and p.said[2] == 'Only a GM can do that.', 'a player cannot give it to themselves')
commands.skateboard.onTrigger(p, 'take')
check(p.said[3] == 'Only a GM can do that.', 'nor use take')

local gm = newPlayer({ gm = 1 })
commands.skateboard.onTrigger(gm, 'GIVE')
check(gm.keys[3122] == true, 'a GM gets the key item')
check(#gm.special == 1 and gm.special[1][1] == 6400 and gm.special[1][2] == 3122, 'with the game\'s own "obtained" line')
commands.skateboard.onTrigger(gm, 'give')
check(#gm.special == 1 and gm.said[#gm.said]:find('already', 1, true), 'a second give changes nothing')
commands.skateboard.onTrigger(gm)
check(gm.said[#gm.said]:find('you have it', 1, true), 'and the plain command says so')
gm.mount = 51
commands.skateboard.onTrigger(gm, 'take')
check(gm.keys[3122] == nil and gm.mount == nil, 'take removes it, and gets the rider off first')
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
