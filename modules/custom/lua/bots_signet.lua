-- Bot players get Signet (2026-12-01). Used by bots_extras.lua; the switch is bot_signet (launcher: World page, Bot
-- players, "Bots get Signet"; in game: !extras bot_signet on|off).
-- On:  every living bot player has Signet at all times: crystals, conquest points and influence, and better resting,
--      by the server's own rules (so only in the areas and from the monsters where Signet works for you too).
-- Off: the Signet is taken away again.
-- A real player and a squad mate never get or lose anything here.
local S = {}

local EVERY = 60 -- seconds between two looks at one bot; the first comes at a random moment, so 1500 bots are about 25 a second
local nextAt = {}

function S.tick(bot, on)
    local id, t = bot:getID(), os.time()
    if not nextAt[id] then
        nextAt[id] = t + math.random(0, EVERY - 1)
    end

    if t < nextAt[id] or type(BotIsBot) ~= 'function' or not BotIsBot(id) then
        return
    end

    nextAt[id] = t + EVERY
    local has = bot:hasStatusEffect(xi.effect.SIGNET)
    if on and not has and not bot:isDead() then
        bot:delStatusEffectsByFlag(xi.effectFlag.INFLUENCE, true) -- (as the conquest guards do: Signet replaces Sanction and Sigil)
        bot:addStatusEffect(xi.effect.SIGNET, { duration = 0, origin = bot, silent = true }) -- (0: it never runs out)
    elseif not on and has then
        bot:delStatusEffectSilent(xi.effect.SIGNET)
    end
end

return S
