-----------------------------------
-- ID: 11490
-- Snow Bunny Hat
-- (XI: Forever Offline, 2026-12-07, Josh: "Snow Bunny Hat unusable") the hat had no script, so using it failed;
-- it is the same White Rabbit costume as the +1, with 10 charges (item_usable)
-- Enchantment: 60Min, Costume - White Rarab
-----------------------------------
---@type TItem
local itemObject = {}

itemObject.onItemCheck = function(target, item, caster)
    if not target:canUseMisc(xi.zoneMisc.COSTUME) then
        return xi.msg.basic.CANT_BE_USED_IN_AREA
    end

    return 0
end

itemObject.onItemUse = function(target, user)
    target:addStatusEffect(xi.effect.COSTUME, { power = 270, duration = 3600, origin = user })
end

return itemObject
