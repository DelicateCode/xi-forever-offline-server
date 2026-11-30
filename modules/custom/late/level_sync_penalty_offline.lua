-----------------------------------
-- XI: Forever Offline (2026-11-28, the user: Level Sync like Phoenix, with the exp penalty past 10 levels)
-- Phoenix's own module (modules/phoenix/lua/custom/level_sync_penalty.lua) takes the penalty per level from the
-- number of players online: 0 below 500, so it never applied on a world of your own. This sets the rate from
-- xi.settings.main.LEVEL_SYNC_EXP_PENALTY instead (tenths of a percent per level; 15 = Phoenix's first step), right
-- after Phoenix's module sets its own. Phoenix's module does the rest (grace of 10 levels, at most 50%).
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('xifo_level_sync_penalty')

local function setRate()
    local rate = tonumber(xi.settings.main.LEVEL_SYNC_EXP_PENALTY) or 15
    SetServerVariable('[SyncPenalty]RatePerLevel', math.max(0, math.floor(rate)))
end

m:addOverride('xi.server.onServerStart', function()
    -- (2026-11-30, Kroked's log) an earlier module's failing start step no longer skips this one; it is logged
    local okStart, result = pcall(super)
    if not okStart then
        print('[level_sync_penalty_offline] an earlier server-start step failed: ' .. tostring(result))
        result = nil
    end
    setRate()
end)

m:addOverride('xi.zones.GM_Home.Zone.onGameHour', function(zone)
    super(zone)
    setRate()
end)

return m
