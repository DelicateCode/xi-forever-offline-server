-----------------------------------
-- ForeverPole (item 23033), XI: Forever Offline, 2026-11-29 (the user)
-----------------------------------
-- A cosmetic purple and gold fishing polearm with Fishing skill +1 (item_mods, modules/custom/sql/foreverpole.sql).
-- Use: advanced fishing image support, the same as a Fishermen's Guild NPC's advanced support (Fishing skill +2 for
-- 2 hours, scripts/globals/hobbies/crafting/image_support.lua) but free. Every 30 minutes (item_usable reuseDelay
-- 1800), and it never runs out (maxCharges 1 is never counted down). Like the NPC, it replaces any other crafting or
-- fishing image support you have.
-- There is no scripts/items/foreverpole.lua: the server finds the item's functions in xi.items.<name>.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('foreverpole')

xi.module.ensureTable('xi.items.foreverpole')

m:addOverride('xi.items.foreverpole.onItemCheck', function(target, item, caster)
    return 0
end)

m:addOverride('xi.items.foreverpole.onItemUse', function(target, user)
    target:delStatusEffectsByFlag(xi.effectFlag.SYNTH_SUPPORT, true)
    target:addStatusEffect(xi.effect.FISHING_IMAGERY, { power = 2, duration = 7200, origin = target })
end)

return m
