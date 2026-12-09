-----------------------------------
-- Pso'Xja level caps (XI: Forever Offline, 2026-12-08; Hurami, after a player on Discord noticed Pso'Xja was uncapped)
--
-- Before the June 22, 2010 update three of Pso'Xja's six towers were level capped: the H-8 tower 40, J-8 50, H-10 60
-- (F-7, G-9 and I-7 uncapped). Phoenix keeps the other Chains of Promathia area caps (Promyvions, Phomiuna, Sacrarium,
-- Riverne: modules/phoenix/data/zones/*/zone.yaml level_restriction) and the mission battlefield caps
-- (modules/era/lua/battlefields/mission_level_caps.lua), but Pso'Xja's cap depends on the tower, so it can't be a
-- zone-wide level_restriction. The game's own code for it (Iron_Grate.lua stores the tower's cap, PsoXja Zone.lua
-- afterZoneIn applies it) only runs with xi.settings.main.ENABLE_COP_ZONE_CAP = 1, which would also apply the other
-- caps a second time, so it stays 0 and this module does the Pso'Xja part. Same era gate as mission_level_caps.
--
-- PSOXJA_RESTRICTION_LVL (the game's own char var): the cap of the tower you went in through an Iron Grate.
-- Arriving any other way than from Beaucedine Glacier, The Shrouded Maw or Pso'Xja itself (Home Point, warp,
-- Promyvion - Vahzl) clears it, so an old cap never follows you into an uncapped tower.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('xifo_psoxja_caps', xi.pre(xi.expansion.ABYSSEA))

local VAR       = 'PSOXJA_RESTRICTION_LVL'
local GRATE_CAP = { [200] = 50, [201] = 60, [202] = 0, [203] = 0, [204] = 40, [205] = 0 }
local KEEP_FROM = { [xi.zone.BEAUCEDINE_GLACIER] = true, [xi.zone.THE_SHROUDED_MAW] = true, [xi.zone.PSOXJA] = true }

m:addOverride('xi.zones.Beaucedine_Glacier.npcs.Iron_Grate.onEventFinish', function(player, csid, option, npc)
    super(player, csid, option, npc)

    if option == 1 and GRATE_CAP[csid] ~= nil then
        player:setCharVar(VAR, GRATE_CAP[csid])
    end
end)

m:addOverride('xi.zones.PsoXja.Zone.onZoneIn', function(player, prevZone)
    if not KEEP_FROM[prevZone] then
        player:setCharVar(VAR, 0)
    end

    return super(player, prevZone)
end)

m:addOverride('xi.zones.PsoXja.Zone.afterZoneIn', function(player)
    super(player)

    local cap = player:getCharVar(VAR)
    if xi.settings.main.ENABLE_COP_ZONE_CAP ~= 1 and cap > 0 then
        player:addStatusEffect(xi.effect.LEVEL_RESTRICTION, { power = cap, origin = player })
    end
end)

return m
