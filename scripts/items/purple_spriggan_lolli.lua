-----------------------------------
-- ID: 6193
-- Item: Purple Spriggan Lolli
-- Enchantment: 60 min, Costume - Spriggan (model 2441, the Spriggan Graverobber of the 2014 crossover event)
-- (XI: Forever Offline, 2026-11-30, Josh: the Spriggan coats' lollis)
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
    target:addStatusEffect(xi.effect.COSTUME, { power = 2441, duration = 3600, origin = user })
end

return itemObject
