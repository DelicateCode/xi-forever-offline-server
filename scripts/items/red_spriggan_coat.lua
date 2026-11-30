-----------------------------------
-- ID: 27873
-- Item: Red Spriggan Coat
-- Dispense: Red Spriggan Lolli (once a day, after 30 s worn: item_usable)
-- (XI: Forever Offline, 2026-11-30, Josh: "Unable to use item")
-----------------------------------
---@type TItem
local itemObject = {}

local LOLLI = 6192 -- red_spriggan_lolli

itemObject.onItemCheck = function(target, item, caster)
    return xi.itemUtils.itemBoxOnItemCheck(target)
end

itemObject.onItemUse = function(target)
    npcUtil.giveItem(target, { { LOLLI, 1 } })
end

return itemObject
