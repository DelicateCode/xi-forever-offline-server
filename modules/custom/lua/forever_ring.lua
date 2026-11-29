-----------------------------------
-- Forever Ring (XI: Forever Offline, 2026-11-29, the user)
-----------------------------------
-- Kupofried's Ring (item 15840) becomes the Forever Ring: +67% experience for up to 24 hours, at most 8000 bonus
-- experience a use, 3 charges, and it can never be recharged (nothing in the game recharges it: once its 3 charges
-- are used it stays a keepsake). Rare/Ex, as the ring always was.
-- The game window's name, description, charges and its purple icon with a blue crystal come from the launcher's
-- client patch (client-patches\forever_ring.json); the 3 charges are also in the database (item_usable, the launcher's
-- house_rules.py). Only one experience effect at a time, as with the bands and the Anniversary Ring.
-- How players get it: the end of the tutorial (Alaune / Gulldago / Selele, modules/custom/lua/tutorial_forever.lua),
-- existing characters too. GM: !additem 15840.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('forever_ring')

local POWER     = 67
local DURATION  = 24 * 3600
local MAX_BONUS = 8000

m:addOverride('xi.items.kupofrieds_ring.onItemCheck', function(target, item, caster)
    if target:hasStatusEffect(xi.effect.DEDICATION) then
        return xi.msg.basic.ITEM_UNABLE_TO_USE_2
    end

    return 0
end)

m:addOverride('xi.items.kupofrieds_ring.onItemUse', function(target)
    xi.itemUtils.addItemExpEffect(target, xi.effect.DEDICATION, POWER, DURATION, MAX_BONUS)
end)

return m
