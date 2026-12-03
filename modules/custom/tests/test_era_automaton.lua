-- (2026-12-03, Hurami) era_automaton.lua: later automaton attachments swapped for in-era ones of the same element.
-- The real module with stand-ins for the engine.   luajit test_era_automaton.lua <server root>
local SERVER = assert(arg[1], 'usage: test_era_automaton.lua <server root>')
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end

-- item numbers from scripts/enum/item.lua
xi = { item = {
    HEAT_CAPACITOR = 3307, POWER_COOLER = 3308, BARRAGE_TURBINE = 3309, BARRIER_MODULE_II = 3310, GALVANIZER = 3311,
    PERCOLATOR = 3312, VIVI_VALVE = 3313, DISRUPTOR = 3314, COILER = 2413, STEAM_JACKET = 2414,
    REACTIVE_SHIELD = 2347, TRANQUILIZER = 2348, TURBO_CHARGER = 2349, SCHURZEN = 2350, DYNAMO = 2351,
    CONDENSER = 2352, OPTIC_FIBER = 2353, ECONOMIZER = 2354, POTION = 4112,
} }

local overrides = {}
package.preload['modules/module_utils'] = function()
    Module = {}
    function Module:new() return { addOverride = function(_, target, fn) overrides[target] = fn end } end
    return true
end
package.preload['scripts/globals/besieged'] = function()
    xi.besieged = { getMercenaryRank = function(p) return p.rank end }
    return true
end
package.preload['scripts/globals/casket_loot'] = function()
    xi.casket_loot = { casketItems = {
        [1] = { items = { { itemId = xi.item.VIVI_VALVE, weight = 450 }, { itemId = xi.item.POTION, weight = 10 } },
                itemsHi = { { itemId = xi.item.HEAT_CAPACITOR, weight = 230 }, { itemId = xi.item.GALVANIZER, weight = 110 } },
                regionalItems = { 13000 } },
    } }
    return true
end
local given = {}
npcUtil = { giveItem = function(_, id) given[#given + 1] = id; return true end }

local superCalls = 0
local function call(target, ...)
    setfenv(overrides[target], setmetatable({ super = function() superCalls = superCalls + 1 end }, { __index = _G }))
    return overrides[target](...)
end

dofile(SERVER .. '/modules/custom/lua/era_automaton.lua')

local z = xi.casket_loot.casketItems[1]
check(z.items[1].itemId == xi.item.OPTIC_FIBER and z.items[1].weight == 450, 'casket: Vivi-Valve -> Optic Fiber, same weight')
check(z.items[2].itemId == xi.item.POTION, 'casket: other items untouched')
check(z.itemsHi[1].itemId == xi.item.REACTIVE_SHIELD and z.itemsHi[2].itemId == xi.item.DYNAMO, 'casket: Heat Capacitor, Galvanizer swapped')
check(z.regionalItems[1] == 13000, 'casket: regional list untouched')

-- every swap keeps the element (item_puppet.sql)
local element = { [3307] = 'fire', [2347] = 'fire', [3308] = 'ice', [2348] = 'ice', [3309] = 'wind', [2349] = 'wind',
    [2413] = 'thunder', [3311] = 'thunder', [2351] = 'thunder', [3310] = 'earth', [2350] = 'earth',
    [2414] = 'water', [3312] = 'water', [2352] = 'water', [3313] = 'light', [2353] = 'light', [3314] = 'dark', [2354] = 'dark' }
local n = 0
for from, to in pairs(xi.eraAutomaton.swap) do
    n = n + 1
    check(element[from] and element[from] == element[to], 'same element ' .. from .. ' -> ' .. to)
end
check(n == 10, 'ten swaps: ' .. n)

local function player(rank, standing)
    local p = { rank = rank, standing = standing }
    function p:getCurrency() return self.standing end
    function p:delCurrency(_, amount) self.standing = self.standing - amount end
    return p
end

local p = player(1, 6000)
call('xi.besieged.onEventFinish', p, 0, 36865, nil)
check(given[1] == xi.item.REACTIVE_SHIELD and p.standing == 1000, 'Heat Capacitor slot: Reactive Shield for 5000')
call('xi.besieged.onEventFinish', p, 0, 53249, nil)
check(#given == 1 and p.standing == 1000, 'not enough standing: nothing')
local q = player(0, 9000)
call('xi.besieged.onEventFinish', q, 0, 40961, nil)
check(#given == 1 and q.standing == 9000, 'no mercenary rank: nothing')
call('xi.besieged.onEventFinish', player(1, 9000), 0, 45057, nil)
check(given[2] == xi.item.TURBO_CHARGER, 'Barrage Turbine slot: Turbo Charger')
call('xi.besieged.onEventFinish', player(1, 9000), 0, 4097, nil)
check(superCalls == 1 and #given == 2, 'other options go to the shop as before')

io.write(passed, ' passed, ', failed, ' failed\n')
os.exit(failed == 0 and 0 or 1)
