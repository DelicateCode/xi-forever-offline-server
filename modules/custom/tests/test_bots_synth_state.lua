-- (2026-12-03) "getCurrentAction: Unhandled State for <bot>, defaulting to NONE (0)": 30-80 a session, every one a
-- bot in the middle of a synthesis. xi.bots.isCasting (bots.lua) asked getCurrentAction, which has no case for the
-- synthesis state (CSynthState, 16 s). bots_craft.lua now notes when a synthesis starts (xi.bots.synthUntil, 20 s)
-- and isCasting answers "not casting" in that window without asking.
-- This test runs the real isCasting (bots.lua) and the real synthesis step (bots_craft.lua thinkCraft) with a stand-in
-- for the core's states, then simulates crafting batches of 10 syntheses, a think every second, like the bots.
--   luajit test_bots_synth_state.lua <server root> [seed]
local ROOT = assert(arg[1], 'usage: test_bots_synth_state.lua <server root> [seed]')
math.randomseed(tonumber(arg[2]) or 1)
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end
local function readAll(p) local f = assert(io.open(p, 'rb')); local s = f:read('*a'); f:close(); return (s:gsub('\r\n', '\n')) end

local clock = 100000
os.time = function() return clock end
xi = { bots = {}, action = { MAGIC_CASTING = 30 } }

-- the real isCasting
local bots = readAll(ROOT .. '/modules/custom/lua/bots.lua')
local a = assert(bots:find('xi%.bots%.isCasting = function%(bot%)'), 'isCasting not found')
local b = assert(bots:find('\nend\n', a), 'end of isCasting not found')
assert((loadstring or load)(bots:sub(a, b + 4), '=bots.lua isCasting'))()
check(type(xi.bots.isCasting) == 'function', '1. bots.lua isCasting loads')

-- the real synthesis step: from the BotSynth call to the task update after it (thinkCraft)
local craft = readAll(ROOT .. '/modules/custom/lua/bots_craft.lua')
local s1 = assert(craft:find('\n    [%w ]*BotSynth%(bot:getID%(%), r%[3%], r%[4%]%)'), 'BotSynth call not found')
local s2 = assert(craft:find('\n    task%.left = task%.left %- 1', s1), 'task update not found')
local synthStep = assert((loadstring or load)('local bot, r = ...\n' .. craft:sub(s1 + 1, s2), '=bots_craft.lua synthesis'))
check(true, '2. bots_craft.lua synthesis step found')

-- the core: BotSynth starts a 16 s synthesis state (when it can); getCurrentAction knows casting, not synthesizing
local SYNTH = 16
local unhandled, asked = 0, 0
local function newBot(id)
    local bot = { id = id, synthEnd = -1, castEnd = -1, synthFails = false }
    function bot:getID() return self.id end
    function bot:getCurrentAction()
        asked = asked + 1
        if clock < self.synthEnd then unhandled = unhandled + 1; return 0 end -- ("Unhandled State", logged)
        if clock < self.castEnd then return xi.action.MAGIC_CASTING end
        return 16
    end
    return bot
end
local byId = {}
BotSynth = function(id)
    local bot = byId[id]
    if bot.synthFails then return false end
    bot.synthEnd = clock + SYNTH
    return true
end
local function synth(bot) synthStep(bot, { 0, 0, 4096, { 640 } }) end

-- 3-9: the cases
local bot, other = newBot(1), newBot(2)
byId[1], byId[2] = bot, other
check(xi.bots.isCasting(bot) == false and asked == 1, '3. idle bot: not casting (asked the core)')
bot.castEnd = clock + 5
check(xi.bots.isCasting(bot) == true, '4. casting bot: casting')
clock = clock + 10
synth(bot)
asked, unhandled = 0, 0
local seen = {}
for t = 0, SYNTH - 1 do
    seen[#seen + 1] = xi.bots.isCasting(bot)
    clock = clock + 1
end
local any = false
for _, v in ipairs(seen) do any = any or v end
check(unhandled == 0, '5. during a synthesis: never an Unhandled State (' .. unhandled .. ' in 16 thinks)')
check(not any, '6. ... and not casting')
other.castEnd = clock + 5
synth(bot)
check(xi.bots.isCasting(other) == true, '7. another bot casting during this one\'s synthesis: still casting')
clock = clock + 20
bot.castEnd = clock + 5
check(xi.bots.isCasting(bot) == true, '8. 20 s after its synthesis began, a cast is seen again')
clock = clock + 10
bot.synthFails = true
synth(bot)
asked = 0
check(xi.bots.isCasting(bot) == false and asked == 1, '9. a synthesis that did not start leaves no mark (the core is asked)')
bot.synthFails = false

-- 10-11: crafting batches, a think a second, 10 syntheses each, 18-24 s apart (bots_craft SYNTH_EVERY)
local function batches(n)
    asked, unhandled = 0, 0
    local syntheses = 0
    for _ = 1, n do
        local b2 = newBot(100 + _)
        byId[b2.id] = b2
        local nextAt = clock
        local left = 10
        while left > 0 or clock < b2.synthEnd do
            if left > 0 and clock >= nextAt then
                synth(b2)
                syntheses = syntheses + 1
                left = left - 1
                nextAt = clock + math.random(18, 24)
            end
            xi.bots.isCasting(b2)
            clock = clock + 1
        end
    end
    return syntheses
end
local n = batches(50)
io.write(string.format('   50 batches: %d syntheses, %d thinks asked the core, %d Unhandled State\n', n, asked, unhandled))
check(n == 500 and unhandled == 0, '10. 500 syntheses, a think every second: no Unhandled State (' .. unhandled .. ')')
check(asked > 0, '11. between syntheses the core is still asked (' .. asked .. ' times)')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
