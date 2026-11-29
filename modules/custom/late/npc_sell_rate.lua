-----------------------------------
-- NPC sell prices (XI: Forever Offline, 2026-11-28; Tailspin33 asked)
--
-- The launcher's Rules page, "NPC sell prices" (main.NPC_SELL_RATE): multiplies the gil an NPC shop pays for an item.
-- 1 = retail. The price shown when you pick the item and the gil you get both come from xi.shop.onSellPriceCheck,
-- so they always agree. Iron / Steel / Silver characters always sell at 1x (their rates are locked).
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('npc_sell_rate')

local function rateFor(player)
    local rate = tonumber(xi.settings.main.NPC_SELL_RATE) or 1
    if rate == 1 or rate < 0 then
        return 1
    end

    local mode = player and player:getCharVar('[HC]Mode') or 0
    if mode >= 1 and mode <= 3 then
        return 1
    end

    return rate
end

m:addOverride('xi.shop.onSellPriceCheck', function(player, itemId, fameArea)
    local price = super(player, itemId, fameArea)
    local rate  = rateFor(player)
    if rate == 1 or not price or price <= 0 then
        return price
    end

    return math.max(1, math.min(999999999, math.floor(price * rate)))
end)

return m
