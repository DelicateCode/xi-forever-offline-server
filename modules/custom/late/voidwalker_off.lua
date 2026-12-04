-----------------------------------
-- XI: Forever Offline (2026-12-03): the Voidwalker NMs of the 13 classic zones are Wings of the Goddess content
-- (content: wotg in the zones' mobs.yaml), so with ENABLE_WOTG = 0 they are never loaded. Each of those zones still
-- looked up its 12 NMs at every server start, and each lookup logged "luautils::GetMobByID Mob doesn't exist"
-- (about 160 lines a start). A zone now places its Voidwalker NMs only when they exist: a silent look at them
-- first (GetEntityByID's third argument). Where they are loaded (Wings of the Goddess on, or a [S] zone, whose NMs
-- carry no tag of their own) nothing changes.
-----------------------------------
require('modules/module_utils')
require('scripts/globals/voidwalker')
-----------------------------------
local m = Module:new('voidwalker_off')

-- true when at least one of the zone's Voidwalker NMs is loaded
local function anyLoaded(zone)
    local ids = zones and zones[zone:getID()] and zones[zone:getID()].mob and zones[zone:getID()].mob.VOIDWALKER
    if type(ids) ~= 'table' then
        return true -- (nothing to tell: as before)
    end

    for _, list in pairs(ids) do
        for _, mobId in pairs(list) do
            if GetEntityByID(mobId, nil, true) then
                return true
            end
        end
    end

    return false
end

m:addOverride('xi.voidwalker.zoneOnInit', function(zone)
    if not anyLoaded(zone) then
        return
    end

    super(zone)
end)

return m
