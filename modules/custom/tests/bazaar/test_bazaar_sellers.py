"""(2026-12-01) bazaar_sellers.lua in LuaJIT with stand-ins: the day's sellers (1-4, the same after a restart, new
the next day), prices 10% under the AH's, the day's stock and what is taken back beyond it, the crafter's recipes from
the real synth_recipes.sql (era switches), its quality rates, fee and refusals, hardcore rules.
Run from the server folder: python modules/custom/tests/bazaar/test_bazaar_sellers.py   (needs: pip install lupa)"""
import os
import sys
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", ".."))

STANDIN = r"""
package.path = ROOT .. '/?.lua;' .. package.path
xi = { settings = { main = { AH_PRICE_RATE = 1, RESTRICT_CONTENT = 1, ENABLE_COP = 1, ENABLE_TOAU = 1, ENABLE_ROTZ = 1,
         ENABLE_WOTG = 0, ENABLE_ABYSSEA = 0, ENABLE_SOA = 0, ENABLE_ROV = 0, ENABLE_TVR = 0 } },
       msg = { channel = { SAY = 0, SYSTEM_3 = 6 } }, objType = { NPC = 2 }, status = { DISAPPEAR = 3 },
       itemFlag = { RARE = 0x8000 }, shop = {} }
bit = bit or require('bit')
package.loaded['modules/module_utils'] = true
package.loaded['scripts/globals/shop'] = true
package.loaded['scripts/globals/npc_util'] = true
Module = { new = function() return { addOverride = function() end } end }
vars = {}
function GetServerVariable(k) return vars[k] or 0 end
function SetServerVariable(k, v) if v == 0 then vars[k] = nil else vars[k] = v end end
said, shops, given = {}, {}, {}
npcUtil = { giveItem = function(p, list) if p.full then return false end given[#given + 1] = list[1] return true end }
xi.shop.general = function(player, stock) shops[#shops + 1] = stock end
rareItems = {}
function GetItemByID(id) return { getFlag = function() return rareItems[id] and 0x8000 or 0 end } end
function makePlayer(o)
  o = o or {}
  local p = { gil = o.gil or 100000, inv = {}, full = o.full, mode = o.mode or 0, confirmed = false }
  function p:printToPlayer(t) said[#said + 1] = t end
  function p:getGil() return self.gil end
  function p:delGil(n) self.gil = self.gil - n end
  function p:addGil(n) self.gil = self.gil + n end
  function p:delItem(id, n) self.inv[id] = (self.inv[id] or 0) - n end
  function p:hasItem(id) return (self.inv[id] or 0) > 0 end
  function p:confirmTrade() self.confirmed = true end
  return p
end
xi.hardcore = { mode = function(p) return p.mode end }
function makeTrade(list)   -- { {id, qty}, ... }
  return { getItemId = function(_, s) local e = list[s + 1] return e and e[1] or 0 end,
           getSlotQty = function(_, s) local e = list[s + 1] return e and e[2] or 0 end }
end
B = dofile(ROOT .. '/modules/custom/lua/bazaar_sellers.lua') and xi.bazaarSellers
"""


def runtime():
    try:
        import lupa.luajit21 as lupa
    except ImportError:
        return None
    lua = lupa.LuaRuntime(unpack_returned_tuples=True)
    lua.globals().ROOT = ROOT.replace("\\", "/")
    lua.execute(STANDIN)
    return lua


class BazaarTest(unittest.TestCase):
    def setUp(self):
        self.lua = runtime()
        if self.lua is None:
            self.skipTest("lupa with LuaJIT is not installed")
        self.B = self.lua.globals().B
        os.chdir(ROOT)

    def layout(self, day, zone):
        sellers = []
        for s in self.B.layout(day, zone).values():
            sellers.append([(it.id, it.price, it.stock) for it in s["items"].values()])
        return sellers

    def test_one_to_four_sellers_same_all_day_new_the_next(self):
        counts = set()
        for day in range(20261201, 20261231):
            for zone in (230, 232, 234, 235, 239, 241, 243, 245, 50):
                lay = self.layout(day, zone)
                self.assertTrue(1 <= len(lay) <= 4, (day, zone, len(lay)))
                counts.add(len(lay))
                for items in lay:
                    self.assertTrue(4 <= len(items) <= 8)
        self.assertEqual(counts, {1, 2, 3, 4})
        self.assertEqual(self.layout(20261201, 245), self.layout(20261201, 245))
        self.assertNotEqual(self.layout(20261201, 245), self.layout(20261202, 245))

    def test_prices_are_ten_percent_under_the_auction_house(self):
        unit, size = self.B.unitPrice(4096)  # fire crystal: a stack of 12 at 3000 -> 250 each
        self.assertEqual((unit, size), (250, 12))
        self.assertEqual(self.B.price(4096), 225)
        self.assertEqual(self.B.price(4112), 428)   # potion: single 475 -> 427.5
        self.lua.globals().xi.settings.main.AH_PRICE_RATE = 2
        self.assertEqual(self.B.price(4112), min(855, self.B.price(4112)))   # the rate counts (capped by the shop)

    def test_stock_and_what_is_taken_back(self):
        L = self.lua
        L.execute("""
          zoneNpcs = {}
          live_test = { zone = 245, slot = 1, items = { { id = 4096, price = 225, stock = 12 } }, day = B.today() }
        """)
        B = self.B
        B.addSold(245, 1, 4096, 10)
        self.assertEqual(B.sold(245, 1, 4096), 10)
        # a new day forgets yesterday's sales
        L.execute("vars['[Bazaar]day'] = 20261130")
        lay = B.layout(20261130, 245)
        first = lay[1]
        it = first["items"][1]
        B.addSold(245, first.slot, it.id, 3)
        B.newDay(20261201)
        self.assertEqual(B.sold(245, first.slot, it.id), 0)
        self.assertEqual(L.eval("vars['[Bazaar]day']"), 20261201)

    def test_recipes_from_the_real_file_with_era_switches(self):
        recipes = self.B.loadRecipes("sql/synth_recipes.sql")
        # only the collector's pop items (any crystal that works for them)
        results = {r.result[1] for r in recipes.values()}
        self.assertEqual(results, {1298, 1825, 1823, 5210, 12359, 1827, 18014, 1824})
        self.assertIsNone(recipes["4098:715,850"])      # Ash Clogs: an ordinary synth is not his
        cluster = recipes["4102:924,1288,1289,1290,1291,1292"]
        self.assertEqual(cluster.result[1], 1298)
        self.assertEqual(cluster.level, 84)
        self.assertEqual(recipes["4244:924,1288,1289,1290,1291,1292"].result[1], 1298)   # the HQ crystal works too
        # a WotG (switched off) recipe is not known
        line = "INSERT INTO `synth_recipes` VALUES (1,0,0,0,0,0,0,0,0,0,10,4096,4238,4509,0,0,0,0,0,0,0,4509,4509,4509,4509,1,1,1,1,'Test','WOTG');"
        self.assertIsNone(self.B.parseRecipe(line))
        self.assertIsNotNone(self.B.parseRecipe(line.replace("'WOTG'", "NULL")))
        self.assertIsNone(self.B.parseRecipe("-- " + line))
        desynth = line.replace("VALUES (1,0,", "VALUES (1,1,").replace("'WOTG'", "NULL")
        self.assertIsNone(self.B.parseRecipe(desynth))

    def test_quality_rates_follow_the_game(self):
        L = self.lua
        L.execute("""
          function hqRate(level, n)
            local r = { skills = { 0, 0, 0, 0, 0, 0, level, 0 } }
            local hq = 0
            for i = 1, n do if B.quality(r) > 0 then hq = hq + 1 end end
            return hq / n
          end
        """)
        self.assertAlmostEqual(L.eval("hqRate(40, 20000)"), 0.50, delta=0.02)   # 60 over: tier 4
        self.assertAlmostEqual(L.eval("hqRate(84, 20000)"), 0.0625, delta=0.01)  # 16 over: tier 2
        self.assertEqual(L.eval("hqRate(105, 2000)"), 0)                         # above the cap: never HQ

    def test_crafter_trade(self):
        L = self.lua
        L.execute("""
          npc = { getPacketName = function() return 'Tinkertoto' end }
          ok = makePlayer()
          trade = makeTrade({ { 4102, 1 }, { 924, 1 }, { 1288, 1 }, { 1289, 1 }, { 1290, 1 }, { 1291, 1 }, { 1292, 1 } })
          crafterTrade = nil
        """)
        # reach the local handler through the module's own spawn table: run ensure-free path via B internals
        L.execute("""
          local src = io.open(ROOT .. '/modules/custom/lua/bazaar_sellers.lua'):read('*a')
          assert(src:find('local function onCrafterTrade'))
        """)
        # call the handler: it is local, so load it by running a copy that exports it
        L.execute("""
          local src = io.open(ROOT .. '/modules/custom/lua/bazaar_sellers.lua'):read('*a')
          src = src:gsub('\\nreturn m%s*$', '\\nB.onCrafterTrade = onCrafterTrade\\nB.onSellerBuy = onSellerBuy\\nreturn m\\n')
          assert(loadstring(src))()
          B = xi.bazaarSellers
        """)
        L.execute("B.onCrafterTrade(ok, npc, trade)")
        p = L.eval("ok")
        self.assertTrue(p.confirmed)
        self.assertEqual(p.gil, 100000 - 84 * 20)
        self.assertIn(L.eval("given[#given][1]"), (1298,))
        # unknown mix, too little gil, hardcore, full bags: nothing taken
        L.execute("""
          p2 = makePlayer(); B.onCrafterTrade(p2, npc, makeTrade({ { 4096, 1 }, { 4509, 3 } }))
          p3 = makePlayer({ gil = 50 }); B.onCrafterTrade(p3, npc, trade)
          p4 = makePlayer({ mode = 1 }); B.onCrafterTrade(p4, npc, trade)
          p5 = makePlayer({ full = true }); B.onCrafterTrade(p5, npc, trade)
          p6 = makePlayer({ mode = 4 }); B.onCrafterTrade(p6, npc, trade)
          p7 = makePlayer(); B.onCrafterTrade(p7, npc, makeTrade({ { 4098, 1 }, { 715, 1 }, { 850, 1 } }))  -- Ash Clogs
          p8 = makePlayer()
          B.onCrafterTrade(p8, npc, makeTrade({ { 4096, 1 }, { 654, 1 }, { 677, 1 }, { 724, 1 } }))  -- Odorous Knife
        """)
        self.assertEqual(L.eval("given[#given][1]"), 18014)   # never the HQ knife, which pops nothing
        for name in ("p2", "p3", "p4", "p5", "p7"):
            self.assertFalse(L.eval(name).confirmed, name)
        self.assertTrue(L.eval("p6").confirmed)          # Randomized may
        self.assertEqual(L.eval("p3").gil, 50)

    def test_buying_beyond_the_stock_is_given_back(self):
        L = self.lua
        L.execute("""
          local src = io.open(ROOT .. '/modules/custom/lua/bazaar_sellers.lua'):read('*a')
          src = src:gsub('\\nreturn m%s*$', '\\nB.onSellerBuy = onSellerBuy\\nB._live = live\\nreturn m\\n')
          assert(loadstring(src))()
          B = xi.bazaarSellers
          B._live[245] = { day = B.today(), npcs = { [9001] = { zone = 245, slot = 2, day = B.today(),
            items = { { id = 4096, price = 225, stock = 12 } } } } }
          seller = { getID = function() return 9001 end, getZoneID = function() return 245 end,
                     getPacketName = function() return 'Seller' end }
          buyer = makePlayer()
          buyer.inv[4096] = 12
          B.onSellerBuy(buyer, seller, 4096, 12, 12 * 225)   -- all twelve: fine
          buyer.inv[4096] = buyer.inv[4096] + 5
          B.onSellerBuy(buyer, seller, 4096, 5, 5 * 225)     -- the window was still open: five more
        """)
        self.assertEqual(self.B.sold(245, 2, 4096), 12)
        self.assertEqual(self.lua.eval("buyer.inv[4096]"), 12)
        self.assertEqual(self.lua.eval("buyer.gil"), 100000 + 5 * 225)


if __name__ == "__main__":
    unittest.main()
