"""Mog Wardrobe 8 as everyone's cosmetic wardrobe with classic bags (2026-12-01, the user, from Tetsu's suggestion).

Runs the real modules/custom/late/hardcore_wardrobe.lua under LuaJIT (lupa) with stand-ins for the module system,
the bags setting and the player, and checks the C++ half reads the same flag.
"""
import os
import unittest

from lupa import luajit21

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
LUA_FILE = os.path.join(ROOT, "modules", "custom", "late", "hardcore_wardrobe.lua")
CPP_FILE = os.path.join(ROOT, "modules", "custom", "cpp", "hardcore_wardrobe.cpp")

HARNESS = r"""
overrides = {}
Module = { new = function(_, name) return { addOverride = function(_, path, f) overrides[path] = f end } end }
fullBags = false
package.preload['modules/module_utils'] = function() return true end
package.preload['modules/custom/lua/storage_config'] = function() return { full_bags = fullBags } end
package.preload['modules/phoenix/lua/data/cosmetic_wardrobe_items'] = function() return { 11280, 11281 } end
GetReadOnlyItem = function(id) return {} end
printed = {}
print = function(s) printed[#printed + 1] = s end
modes = {}
xi = { inv = { WARDROBE_8 = 16 }, msg = { channel = { SYSTEM_3 = 29 } },
       hardcore = { mode = function(p) return modes[p:getID()] or 0 end, cosmeticPool = function() return { 26000 } end } }
BotIsBot = function(id) return id == 99 end

function makePlayer(id)
    local p = { id = id, size = 0, lines = {} }
    function p:getID() return self.id end
    function p:getContainerSize(c) return self.size end
    function p:changeContainerSize(c, n) self.size = self.size + n end
    function p:printToPlayer(s) self.lines[#self.lines + 1] = s end
    return p
end

function boot(full)
    fullBags = full
    package.loaded['modules/custom/lua/storage_config'] = nil
    xi.hardcore.cosmeticWardrobe = nil
    xi.hardcore.cosmeticWardrobeForAll = nil
    overrides = {}
    assert(loadstring(SRC))()
    super = function() end
    overrides['xi.server.onServerStart']()
end

function login(p)
    super = function() return 'super' end
    return overrides['xi.player.onGameIn'](p, false, false)
end
"""


class CosmeticWardrobeForAll(unittest.TestCase):
    def setUp(self):
        self.L = luajit21.LuaRuntime(unpack_returned_tuples=True)
        self.L.globals().SRC = open(LUA_FILE, encoding="utf-8").read()
        self.L.execute(HARNESS)

    def test_classic_bags_open_it_for_a_normal_character(self):
        L = self.L
        L.execute("boot(false); p = makePlayer(1); r = login(p)")
        self.assertEqual(L.eval("p.size"), 80)
        self.assertEqual(L.eval("r"), "super")
        self.assertIn("(cosmetic wardrobe)", L.eval("p.lines[1]"))
        self.assertTrue(L.eval("xi.hardcore.cosmeticWardrobeForAll"))
        # the list: Phoenix's, the hardcore pool, the Forever items and the FOXI Polo
        for item in (11280, 26000, 25725, 23867, 23868, 23869, 25723):
            self.assertTrue(L.eval("xi.hardcore.cosmeticWardrobe[%d]" % item), item)

    def test_full_bags_leave_a_normal_character_alone(self):
        L = self.L
        L.execute("boot(true); p = makePlayer(1); login(p)")
        self.assertEqual(L.eval("p.size"), 0)
        self.assertFalse(L.eval("xi.hardcore.cosmeticWardrobeForAll"))

    def test_hardcore_gets_it_whatever_the_bags(self):
        L = self.L
        L.execute("modes[2] = 2; boot(true); p = makePlayer(2); login(p)")
        self.assertEqual(L.eval("p.size"), 80)
        self.assertIn("hardcore cosmetic wardrobe", L.eval("p.lines[1]"))

    def test_bots_and_full_wardrobes_are_left_alone(self):
        L = self.L
        L.execute("boot(false); b = makePlayer(99); login(b); q = makePlayer(3); q.size = 80; login(q)")
        self.assertEqual(L.eval("b.size"), 0)
        self.assertEqual(L.eval("q.size"), 80)
        self.assertEqual(L.eval("#q.lines"), 0)

    def test_cpp_reads_the_same_flag(self):
        src = open(CPP_FILE, encoding="utf-8").read()
        self.assertIn('::lua["xi"]["hardcore"]["cosmeticWardrobeForAll"].get_or(false)', src)
        self.assertIn("hardcoreutils::mode(PChar) == 0 &&", src)


if __name__ == "__main__":
    unittest.main()
