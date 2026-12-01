-----------------------------------
-- xi.effect.WEIGHT
-----------------------------------
---@type TEffect
local effectObject = {}

effectObject.onEffectGain = function(target, effect)
    effect:addMod(xi.mod.MOVE_SPEED_WEIGHT_PENALTY, effect:getPower())
    -- (XI: Forever Offline, 2026-12-01, Josh) era: Weight also lowered evasion by 10 until the July 2014 update
    effect:addMod(xi.mod.EVA, -10)

    -- Immunobreak reset.
    target:setMod(xi.mod.GRAVITY_IMMUNOBREAK, 0)
end

effectObject.onEffectTick = function(target, effect)
end

effectObject.onEffectLose = function(target, effect)
end

return effectObject
