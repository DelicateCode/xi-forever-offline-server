-----------------------------------
-- XI: Forever Offline (2026-12-03, Hurami): automaton attachments from after the era are swapped for in-era ones
-- of the same element, the valuable ToAU set that Rararoon only sells to Puppetmasters of level 80 and up.
--   Imperial Standing (Besieged quartermasters): Phoenix's era_imperial_standing_shop.lua made the four later
--     attachments' slots give nothing; here they give the swap for the same 5000. Load after phoenix/lua.
--     The menu is the game client's own, so it still names the old attachment; the item received names the real one.
--   The game's own casket tables (used when casket_tweaks.lua is not loaded): the same swaps.
--   Ob's drops: modules/custom/data/zones/alzadaal_undersea_ruins/mobs.yaml.
--   Crafting: modules/custom/sql/era_automaton_recipes.sql.   Auction house: the kit's ah_sim.py.
-----------------------------------
require('modules/module_utils')
require('scripts/globals/besieged')
require('scripts/globals/casket_loot')
-----------------------------------
local m = Module:new('era_automaton')

xi = xi or {}
xi.eraAutomaton = xi.eraAutomaton or {}

-- later attachment -> in-era attachment of the same element
xi.eraAutomaton.swap =
{
    [xi.item.HEAT_CAPACITOR]    = xi.item.REACTIVE_SHIELD, -- fire
    [xi.item.POWER_COOLER]      = xi.item.TRANQUILIZER,    -- ice
    [xi.item.BARRAGE_TURBINE]   = xi.item.TURBO_CHARGER,   -- wind
    [xi.item.COILER]            = xi.item.DYNAMO,          -- thunder
    [xi.item.GALVANIZER]        = xi.item.DYNAMO,          -- thunder
    [xi.item.BARRIER_MODULE_II] = xi.item.SCHURZEN,        -- earth
    [xi.item.STEAM_JACKET]      = xi.item.CONDENSER,       -- water
    [xi.item.PERCOLATOR]        = xi.item.CONDENSER,       -- water
    [xi.item.VIVI_VALVE]        = xi.item.OPTIC_FIBER,     -- light
    [xi.item.DISRUPTOR]         = xi.item.ECONOMIZER,      -- dark
}

-- Imperial Standing menu options (scripts/globals/besieged.lua) -> what they give now
xi.eraAutomaton.standing =
{
    [36865] = xi.item.REACTIVE_SHIELD, -- menu: Heat Capacitor
    [40961] = xi.item.TRANQUILIZER,    -- menu: Power Cooler
    [45057] = xi.item.TURBO_CHARGER,   -- menu: Barrage Turbine
    [53249] = xi.item.DYNAMO,          -- menu: Galvanizer
}
local STANDING_PRICE = 5000

xi.eraAutomaton.swapCasketTables = function()
    local count = 0
    local tables = xi.casket_loot and xi.casket_loot.casketItems or {}
    for _, zone in pairs(tables) do
        if type(zone) == 'table' then
            for _, list in pairs(zone) do
                if type(list) == 'table' then
                    for _, entry in pairs(list) do
                        if type(entry) == 'table' and entry.itemId and xi.eraAutomaton.swap[entry.itemId] then
                            entry.itemId = xi.eraAutomaton.swap[entry.itemId]
                            count = count + 1
                        end
                    end
                end
            end
        end
    end

    return count
end

xi.eraAutomaton.swapCasketTables()

m:addOverride('xi.besieged.onEventFinish', function(player, csid, option, npc)
    local itemId = xi.eraAutomaton.standing[option]
    if not itemId then
        return super(player, csid, option, npc)
    end

    if xi.besieged.getMercenaryRank(player) == 0 or player:getCurrency('imperial_standing') < STANDING_PRICE then
        return
    end

    if npcUtil.giveItem(player, itemId) then
        player:delCurrency('imperial_standing', STANDING_PRICE)
    end
end)

return m
