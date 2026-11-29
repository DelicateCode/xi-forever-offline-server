-----------------------------------
-- Dynamis wait toggle (XI: Forever Offline, 2026-11-28; Art-Machine asked)
--
-- The launcher's Rules page, "Dynamis wait" (main.DYNAMIS_LOCKOUT). On (1, the default) = Phoenix's 72-hour lockout
-- after registering an hourglass. Off (0) = no lockout: a new hourglass can be made right away. A wait already running
-- is ignored while it is off and counts again if it is switched back on.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('dynamis_lockout_toggle')

local function waitOn()
    local v = xi.settings.main.DYNAMIS_LOCKOUT
    return v == nil or v == true or (tonumber(v) or 1) ~= 0
end

m:addOverride('xi.dynamis.isPlayerLockedOut', function(player, returnDays)
    if not waitOn() then
        return 0
    end

    return super(player, returnDays)
end)

m:addOverride('xi.dynamis.recordLockout', function(player)
    if not waitOn() then
        return
    end

    return super(player)
end)

-- the older Dynamis wait (scripts/globals/dynamis.lua, dynaWaitxDay and BETWEEN_2DYNA_WAIT_TIME) goes with it
if xi.settings and xi.settings.main and not waitOn() then
    xi.settings.main.BETWEEN_2DYNA_WAIT_TIME = 0
end

return m
