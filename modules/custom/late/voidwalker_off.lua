-----------------------------------
-- XI: Forever Offline (2026-12-03): the Voidwalker NMs are Wings of the Goddess content (content: wotg in the zones'
-- mobs.yaml), so with ENABLE_WOTG = 0 they are never loaded. Each of the 13 Voidwalker zones still looked up its
-- 12 NMs at every server start, and each lookup logged "luautils::GetMobByID Mob doesn't exist" (about 160 lines a
-- start). With Wings of the Goddess switched off the zones now skip that step; switched on, nothing changes.
-----------------------------------
require('modules/module_utils')
require('scripts/globals/voidwalker')
-----------------------------------
local m = Module:new('voidwalker_off')

m:addOverride('xi.voidwalker.zoneOnInit', function(zone)
    if xi.settings.main.ENABLE_WOTG ~= 1 then
        return
    end

    super(zone)
end)

return m
