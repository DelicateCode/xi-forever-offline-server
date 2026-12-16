-----------------------------------
-- New squad mates in Dynamis (XI: Forever Offline, 2026-12-15, Discord Syfin)
--
-- In Dynamis - Bastok every New squad mate was sent to Bastok Mines 30-40 s after it came in, again after re-entry
-- and with a new hourglass. The era zone tick (scripts/globals/dynamis/dynamis_system.lua) asks
-- xi.dynamis.hasHourglass for every character inside every 10 s; that looks for a Perpetual Hourglass of this run in
-- the character's own items and ejects whoever has none. A mate's body follows its player in and holds no glass.
--
-- Here a squad mate's body passes that check while its player is in the same Dynamis zone and holds a glass of this
-- run (or is a GM, whom the tick never checks). Nothing goes into the mate's bag (it may be full) and nothing is kept
-- per run: every entry and every new hourglass is judged by the player's glass at that moment. A mate whose player
-- left, or whose player's glass is not for this run, gets the normal check and is ejected like anyone.
--
-- The era files are loaded by phoenix/dynamis/lua/ (modules/init.txt); custom/late is loaded last, so this wraps the
-- era hasHourglass. It only ever returns true early or hands the call on, so it stacks with another wrap.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('dynamis_squad_mates')

-- the player holding this squad mate's body, when that player may pass for it in this run; nil otherwise
local function vouchingOwner(player, expectedStartTime, expectedZoneId, zoneExpiration)
    local members = xi.v2 ~= nil and xi.v2.member or nil
    if members == nil or type(members.heldBy) ~= 'function' then
        return nil
    end

    local ownerId = tonumber(members.heldBy(player)) or 0
    if ownerId <= 0 or ownerId == player:getID() then
        return nil
    end

    local owner = GetPlayerByID(ownerId)
    if
        owner == nil or
        owner:getZoneID() ~= player:getZoneID() or
        owner:getZoneID() ~= expectedZoneId or
        (tonumber(expectedStartTime) or 0) == 0 or
        (tonumber(zoneExpiration) or 0) <= GetSystemTime()
    then
        return nil
    end

    if xi.dynamis.isGM ~= nil and xi.dynamis.isGM(owner) then
        return owner
    end

    -- read only (hasHourglass on the owner would eject the owner)
    if #xi.dynamis.getMatchingGlasses(owner, expectedZoneId, expectedStartTime) > 0 then
        return owner
    end

    return nil
end

m:addOverride('xi.dynamis.hasHourglass', function(player, expectedStartTime, expectedZoneId, zoneExpiration)
    local ok, owner = pcall(vouchingOwner, player, expectedStartTime, expectedZoneId, zoneExpiration)
    if ok and owner ~= nil then
        return true
    end

    return super(player, expectedStartTime, expectedZoneId, zoneExpiration)
end)

return m
