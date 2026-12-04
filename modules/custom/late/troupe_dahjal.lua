-----------------------------------
-- XI: Forever Offline: Dahjal stands with Troupe Valeriano in Southern San d'Oria (2026-12-03, Dexee: "Dahjal, the
-- galka firebreather that goes with Valeriano, is sitting in the mog house balconies")
-- The zone data has him at 177.985 -8.800 177.646, up by the Mog House: the spot where the game keeps him while the
-- troupe is away. conquest_regional_npcs_always_up.lua shows the troupe whatever the conquest result, so he was shown
-- there, alone. His own script names his place with the troupe (!pos -18.032 2.000 -12.757); this puts him there
-- when the zone starts. Only from the parked spot: a place another file chose for him stays.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('troupe_dahjal')

local SPOT = { x = -18.032, y = 2.000, z = -12.757, rot = 96 }

m.place = function(zone)
    local moved = 0
    for _, npc in pairs(zone:queryEntitiesByName('Dahjal')) do
        if npc:getXPos() > 100 then
            npc:setPos(SPOT.x, SPOT.y, SPOT.z, SPOT.rot)
            moved = moved + 1
        end
    end
    return moved
end

m:addOverride('xi.zones.Southern_San_dOria.Zone.onInitialize', function(zone)
    super(zone)
    local ok, problem = pcall(m.place, zone)
    if not ok then
        print('[troupe_dahjal] ' .. tostring(problem))
    end
end)

return m
