-----------------------------------
-- XI: Forever Offline: land kings on a timer (sparkiie, 2026-11-22)
--
-- main.LAND_KINGS_TIMED = 0 (the default): nothing changes. Fafnir / Nidhogg, Adamantoise / Aspidochelone and
-- Behemoth / King Behemoth are called at their ??? with the item, as they have been on this server.
--
-- 1: the era's way, which modules/era/lua/globals/era_hnm_system.lua does (it reads the same setting): the ??? is
-- gone, a king appears by itself 21 to 24 hours after the last one fell (the first one within a day), and from the
-- fourth kill in a row the big one can come in its place. The time is kept as a date in the server's variables, so
-- hours with the servers off count too.
--
-- This file adds the one thing that module leaves out: the kings' scripts tell them to leave after 90 seconds
-- without a fight, which is right for a king called at a ??? and wrong for one that has to stand and wait for you.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local function timed()
    local v = xi.settings and xi.settings.main and xi.settings.main.LAND_KINGS_TIMED
    return v == true or (type(v) == 'number' and v ~= 0)
end

local m = Module:new('xifo_land_kings', timed())

local kings =
{
    'xi.zones.Dragons_Aery.mobs.Fafnir',
    'xi.zones.Dragons_Aery.mobs.Nidhogg',
    'xi.zones.Valley_of_Sorrows.mobs.Adamantoise',
    'xi.zones.Valley_of_Sorrows.mobs.Aspidochelone',
    'xi.zones.Behemoths_Dominion.mobs.Behemoth',
    'xi.zones.Behemoths_Dominion.mobs.King_Behemoth',
}

for _, king in ipairs(kings) do
    m:addOverride(king .. '.onMobInitialize', function(mob)
        super(mob)
        mob:setMobMod(xi.mobMod.IDLE_DESPAWN, 0) -- stays until someone comes for it
    end)
end

-- (2026-12-02, Phenomffxi: Behemoth and King Behemoth both up, Adamantoise and Aspidochelone too) the era module picks
-- which king of a pair comes next and gives only that one a timer, but it never switches off the one it did not pick:
-- a king the game had given a respawn wait came back by itself as well (both about a day later at Timed NM wait 1, both
-- within the hour at 0.05). When a king appears, both of its pair stop respawning by themselves; when it falls, the era
-- module's timer brings back only the one it picked.
local pairOf =
{
    { zone = 'DRAGONS_AERY', path = 'Dragons_Aery', names = { 'Fafnir', 'Nidhogg' }, ids = { 'FAFNIR', 'NIDHOGG' } },
    { zone = 'VALLEY_OF_SORROWS', path = 'Valley_of_Sorrows', names = { 'Adamantoise', 'Aspidochelone' },
        ids = { 'ADAMANTOISE', 'ASPIDOCHELONE' } },
    { zone = 'BEHEMOTHS_DOMINION', path = 'Behemoths_Dominion', names = { 'Behemoth', 'King_Behemoth' },
        ids = { 'BEHEMOTH', 'KING_BEHEMOTH' } },
}

for _, pair in ipairs(pairOf) do
    for _, name in ipairs(pair.names) do
        m:addOverride('xi.zones.' .. pair.path .. '.mobs.' .. name .. '.onMobSpawn', function(mob)
            super(mob)
            pcall(function()
                local ID = zones[xi.zone[pair.zone]]
                for _, key in ipairs(pair.ids) do
                    if ID and ID.mob and ID.mob[key] then
                        DisallowRespawn(ID.mob[key], true)
                    end
                end
            end)
        end)
    end
end

-- (2026-12-03, Phenomffxi: "the ??? is still there and functional") the era module hides each king's ??? when the
-- zone starts, but Phoenix's npc_visibility.lua (phoenix/lua, loaded after era/lua) puts any hidden ??? it lists back,
-- qm_fafnir, qm_adamantoise and qm_behemoth included. This file loads after both, so it hides them again.
local qmOf =
{
    { path = 'Dragons_Aery',       zone = 'DRAGONS_AERY',       key = 'FAFNIR_QM' },
    { path = 'Valley_of_Sorrows',  zone = 'VALLEY_OF_SORROWS',  key = 'ADAMANTOISE_QM' },
    { path = 'Behemoths_Dominion', zone = 'BEHEMOTHS_DOMINION', key = 'BEHEMOTH_QM' },
}

for _, entry in ipairs(qmOf) do
    m:addOverride('xi.zones.' .. entry.path .. '.Zone.onInitialize', function(zone)
        super(zone)
        pcall(function()
            local ID = zones[xi.zone[entry.zone]]
            local qm = ID and ID.npc and ID.npc[entry.key] and GetNPCByID(ID.npc[entry.key])
            if qm then
                qm:setStatus(xi.status.DISAPPEAR)
            end
        end)
    end)
end

return m
