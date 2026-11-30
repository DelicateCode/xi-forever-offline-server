-----------------------------------
-- XI: Forever Offline (2026-11-30, the user): GM command to unlock every Home Point crystal for a character.
--   !homepoints                 yourself
--   !homepoints <name>          a character who is logged in
--   !homepoints <name> all      also the crystals in expansions this world has switched off
-- By default a crystal is skipped when its area belongs to an expansion that is off on this world (main.lua
-- ENABLE_COP / ENABLE_TOAU / ENABLE_WOTG / ENABLE_SOA), so nobody is offered a warp into content that isn't there.
-- The new crystals show in the Home Point menu the next time the character touches a crystal. Nothing else changes:
-- no gil, no key items, no Survival Guides.
-- A command and nothing else, so there is no Module:new here (a module without overrides is an error line at start).
-----------------------------------
require('scripts/globals/homepoint')
-----------------------------------

local EXPANSION_ZONES =
{
    ENABLE_COP  = { 'RIVERNE_SITE_A01', 'RIVERNE_SITE_B01', 'ALTAIEU', 'TAVNAZIAN_SAFEHOLD', 'MISAREAUX_COAST',
                    'NEWTON_MOVALPOLOS', 'GRAND_PALACE_OF_HUXZOI', 'THE_GARDEN_OF_RUHMET', 'ULEGUERAND_RANGE',
                    'PSOXJA', 'ATTOHWA_CHASM' },
    ENABLE_TOAU = { 'AHT_URHGAN_WHITEGATE', 'AL_ZAHBI', 'NASHMAU', 'MOUNT_ZHAYOLM', 'CAEDARVA_MIRE', 'BHAFLAU_THICKETS' },
    ENABLE_WOTG = { 'SOUTHERN_SAN_DORIA_S', 'BASTOK_MARKETS_S', 'WINDURST_WATERS_S', 'XARCABARD_S', 'CASTLE_ZVAHL_KEEP_S' },
    ENABLE_SOA  = { 'WESTERN_ADOULIN', 'EASTERN_ADOULIN', 'CEIZAK_BATTLEGROUNDS', 'FORET_DE_HENNETIEL', 'YORCIA_WEALD',
                    'MORIMAR_BASALT_FIELDS', 'MARJAMI_RAVINE', 'KAMIHR_DRIFTS', 'LEAFALLIA', 'RAKAZNAR_INNER_COURT' },
}

-- { [zone id] = true } for the areas of expansions that are off on this world
local function switchedOff()
    local off = {}
    local main = xi.settings and xi.settings.main or {}
    for flag, zones in pairs(EXPANSION_ZONES) do
        if main[flag] ~= nil and main[flag] ~= 1 and main[flag] ~= true then
            for _, name in ipairs(zones) do
                if xi.zone[name] ~= nil then
                    off[xi.zone[name]] = true
                end
            end
        end
    end

    return off
end

local command = {}
command.cmdprops = { permission = 1, parameters = 'ss' } -- GMs

command.onTrigger = function(player, name, extra)
    local say = function(text)
        player:printToPlayer(text, xi.msg.channel.SYSTEM_3)
    end

    if name ~= nil and string.lower(name) == 'all' and extra == nil then -- "!homepoints all" means yourself, everything
        name, extra = nil, 'all'
    end

    local target = player
    if name ~= nil and name ~= '' then
        target = GetPlayerByName(name)
        if target == nil then
            say(string.format('No character named "%s" is logged in. Usage: !homepoints [name] [all]', name))
            return
        end
    end

    if type(xi.homepoint.allIndices) ~= 'function' then
        say('This server does not have the Home Point list yet (scripts/globals/homepoint.lua is older).')
        return
    end

    local everything = extra ~= nil and string.lower(extra) == 'all'
    local off = everything and {} or switchedOff()
    local added, had, skipped = 0, 0, 0
    for index, zone in pairs(xi.homepoint.allIndices()) do
        if off[zone] then
            skipped = skipped + 1
        else
            local hpBit, hpSet = index % 32, math.floor(index / 32)
            if target:hasTeleport(xi.teleport.type.HOMEPOINT, hpBit, hpSet) then
                had = had + 1
            else
                target:addTeleport(xi.teleport.type.HOMEPOINT, hpBit, hpSet)
                added = added + 1
            end
        end
    end

    local who = target:getID() == player:getID() and 'You' or target:getName()
    say(string.format('%s: %d Home Point crystal(s) unlocked, %d already known%s.', who, added, had,
        skipped > 0 and string.format(', %d skipped (expansions switched off here; add "all" to include them)', skipped) or ''))
    if target:getID() ~= player:getID() and added > 0 then
        target:printToPlayer(string.format('A GM unlocked %d Home Point crystal(s) for you. Touch any crystal to see them.', added), xi.msg.channel.SYSTEM_3)
    end
end

xi.module.registerCommand('homepoints', command)
