-----------------------------------
-- Corsair rolls left by a squad mate who is gone (XI: Forever Offline, 2026-11-29; silenthill27 reported)
--
-- The two-rolls limit is counted per corsair, by the corsair's id. A squad mate who is sent home and called again comes
-- back with a new id, so the rolls from its last call stayed on everyone and did not count: three, four or more rolls
-- at once. On retail a corsair's rolls go when the corsair leaves. Here, when a roll lands on someone, rolls on them from
-- a squad mate or other non-player that is no longer in the party are taken off first. Player corsairs (co-op) are
-- never touched: their rolls are theirs even while they are in another area.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('corsair_roll_orphans')

local PLAYER_ID_MAX = 0xFFFFFF -- (player ids are character numbers; squad mates and other spawned allies are above this)

local function clearOrphans(caster, target)
    if target == nil or caster == nil then
        return
    end

    local present = { [caster:getID()] = true, [target:getID()] = true }
    local anchor = caster
    if caster:getObjType() ~= xi.objType.PC then
        local master = caster:getMaster()
        if master ~= nil then
            anchor = master
        end
    end

    local okP, party = pcall(function() return anchor:getPartyWithTrusts() end)
    if okP and type(party) == 'table' then
        for _, member in pairs(party) do
            present[member:getID()] = true
        end
    end

    local gone = {}
    for _, effect in pairs(target:getStatusEffects() or {}) do
        local src = effect:getSourceTypeParam()
        if
            effect:getSourceType() == xi.effectSourceType.CORSAIR_ROLL and
            effect:hasEffectFlag(xi.effectFlag.ROLL) and
            effect:getEffectType() ~= xi.effect.DOUBLE_UP_CHANCE and
            effect:getEffectType() ~= xi.effect.BUST and
            src > PLAYER_ID_MAX and
            not present[src]
        then
            gone[#gone + 1] = effect:getEffectType()
        end
    end

    for _, effectId in ipairs(gone) do
        target:delStatusEffectSilent(effectId)
    end
end

m:addOverride('xi.job_utils.corsair.applyRoll', function(caster, target, inAbility, total, isDoubleup, currentAbility)
    pcall(clearOrphans, caster, target)
    return super(caster, target, inAbility, total, isDoubleup, currentAbility)
end)

return m
