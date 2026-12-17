-- (2026-12-17, the owner: "if rest is on, and they aren't executing a gambit, they should rest") Rest between fights with a plan's row:
-- the part of bots.lua that sits a member down, cut out of the file and run a second at a time on stand-ins. A member below its row's
-- % of HP or MP sits until it is full; a rule that acts stands it up, and it sits again a few seconds later; a rule that cannot act
-- leaves it seated; the same at camp. Without plans, or on a map server without the rules of a seated member: the numbers of before.
--   luajit test_bots_rest_first.lua <server root>
local ROOT = assert(arg[1], 'usage: test_bots_rest_first.lua <server root>')
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end
local f = assert(io.open(ROOT .. '/modules/custom/lua/bots.lua', 'rb'))
local source = f:read('*a'):gsub('\r\n', '\n')
f:close()
local function between(from, to)
    local a = assert(source:find(from, 1, true), from)
    local b = assert(source:find(to, a, true), to)
    return source:sub(a, b - 1)
end

local now = 1000
os.time = function() return now end
xi = { bots = { REST_NEAR = 20 }, animation = { NONE = 0, HEALING = 33 }, v2 = { party = { alliancesOn = function() return true end, campRestOn = function() return CAMP_REST end } } }
CAMP_REST = true
assert(loadstring(between('xi.bots.REST_AGAIN = 4', 'xi.bots.fightPause = function')))()
xi.bots.isCasting = function(bot) return bot.casting > 0 end
xi.bots.steppingIn = function(bot) return bot.walksIn == true end
xi.bots.stepIn = function() end
local turn = assert(loadstring([[
local petsMod, partyPlay, REST_STILL_S, campSpot, campStuck = ...
return function(bot, st, leader, camp, id)
]] .. between('            -- resting with you: when you /heal, or when it is low', '\n        end\n    elseif st.attacking then\n        if bot:isEngaged() then') .. '\nend'))

-- one member and its player; rules: what its gambit engine does this second while it sits or stands (gambit_char_controller.cpp)
local function world(hp, mp, row, engine)
    SquadRestRulesEngine = engine ~= false and function() return 1 end or nil
    local W = { sits = 0, stands = 0, log = {}, keeps = false, synced = 0 }
    local bot = { hp = hp, mp = mp, anim = 0, casting = 0, vars = {}, maxMp = 100 }
    function bot:getHPP() return self.hp end
    function bot:getMPP() return self.mp end
    function bot:getMaxMP() return self.maxMp end
    function bot:getAnimation() return self.anim end
    function bot:getLocalVar(k) return self.vars[k] or 0 end
    function bot:setLocalVar(k, v) self.vars[k] = v end
    function bot:getGambitsEnabled() return true end
    function bot:checkDistance() return self.far or 3 end
    function bot:getPos() return { x = 0, y = 0, z = 0 } end
    function bot:getParty() return {} end
    local leader = { anim = 0, x = 0, vars = {} }
    function leader:getPos() return { x = self.x, y = 0, z = 0 } end
    function leader:getAnimation() return self.anim end
    function leader:getCharVar(k) return self.vars[k] or 0 end
    function leader:getLocalVar() return 0 end
    xi.alliance = row ~= nil and { calls = { planValue = function(_, _, key) return key == 'rest' and W.row or nil end, value = function() return nil end } } or nil
    W.row, W.bot, W.leader, W.st = row, bot, leader, { mode = 'follow' }
    BotHeal = function(_, on)
        if on and bot.anim ~= 33 then W.sits = W.sits + 1 elseif not on and bot.anim == 33 then W.stands = W.stands + 1 end
        bot.anim = on and 33 or 0
        return true
    end
    BotStop, BotFollow, BotMoveTo, BotIsMoving = function() end, function() end, function() end, function() return false end
    W.think = turn({ keepsAvatarUp = function() return W.keeps end }, { engineDrives = function() W.synced = W.synced + 1 return true end, juice = function() return false end, act = function() end }, 8,
        function() return { x = 0, y = 0, z = 0 } end, function() return false end)
    -- n seconds; rule(): true when a rule can act this second
    function W.run(n, rule, camp)
        for _ = 1, n do
            now = now + 1
            if bot.casting > 0 then
                bot.casting = bot.casting - 1
                if bot.casting == 0 then bot.mp = math.max(0, bot.mp - 5) end
            elseif rule ~= nil and (bot.anim ~= 33 or bot.vars.SQUAD_REST_RULES == 1) and rule() then
                bot.anim, bot.casting = 0, 2 -- (the engine stands it up and casts)
            end
            W.think(bot, W.st, leader, camp, 1)
        end
    end
    return W
end
local function sitting(W) return W.bot.anim == 33 and W.st.resting == true end

-- 1. the line is the row's own, for HP and MP; down until both are full
local W = world(100, 99, 100)
W.run(7)
check(not sitting(W), 'rest 100: not before you stood still 8 seconds')
W.run(3)
check(sitting(W) and W.sits == 1, 'rest 100: 99 % MP sits')
W.bot.mp = 100
W.run(1)
check(not sitting(W) and W.stands == 1, 'full: up')
W = world(99, 100, 100) W.run(12)
check(sitting(W), 'rest 100: 99 % HP sits')
W = world(100, 100, 100) W.run(30)
check(W.sits == 0, 'full: it stands')
W = world(100, 85, 80) W.run(30)
check(W.sits == 0, 'rest 80: 85 % stands')
W.bot.mp = 79 W.run(2)
check(sitting(W), 'rest 80: 79 % MP sits')
W.bot.mp = 95 W.run(5)
check(sitting(W), '... and stays down past 80, until it is full')
W.bot.mp = 100 W.run(1)
check(not sitting(W), '... then up')
W = world(79, 100, 80) W.run(12)
check(sitting(W), 'rest 80: HP counts too')
W = world(30, 30, 0) W.run(30)
check(W.sits == 0, 'rest off: it stands at 30 %')
W.leader.anim = 33 W.run(1)
check(sitting(W), '... and sits when you rest')
W = world(100, 60, 100) W.bot.maxMp = 0 W.run(20)
check(W.sits == 0, 'no MP of its own: MP does not count')
W = world(100, 60, 100) W.bot.far = 25 W.run(20)
check(W.sits == 0, 'more than 20 yalms from you: no')
W = world(100, 60, 100) W.run(10) W.leader.x = 10 W.run(1)
check(not sitting(W), 'you move: up at once')
W = world(100, 60, 100) W.st.requestUntil = now + 100 W.run(20)
check(W.sits == 0, 'it works on a request of yours: no')
W = world(100, 60, 100) W.keeps = true W.run(20)
check(W.sits == 0, 'a Summoner that keeps its avatar out: not for MP (its "Between pulls" choice)')

-- 2. its rules first
W = world(100, 50, 100) W.run(10)
check(sitting(W) and W.bot.vars.SQUAD_REST_RULES == 1, 'it sits, and its engine is told that its rules come first')
local once = true
W.run(1, function() local go = once once = false return go end)
check(W.bot.casting > 0 and W.bot.anim == 0 and W.stands == 0, 'a rule acts: up for it, and nothing sits it down in the middle of the spell')
W.run(3)
check(W.bot.casting == 0 and not sitting(W), '... still up right after')
W.run(6)
check(sitting(W) and W.sits == 2, '... and down again a few seconds later')
local seconds, sits = 0, W.sits
W.run(60, function() seconds = seconds + 1 return false end)
check(seconds == 60 and W.sits == sits and W.bot.anim == 33, 'a rule that cannot act: asked every second, it stays seated for the whole minute')
W.run(60, function() return true end)
check(W.bot.mp == 0 and W.sits <= sits + 1, 'rules without end (a healer in a bad minute): it keeps casting, no sitting down between two spells: ' .. W.sits - sits)
check(W.synced > 0, 'its rules are kept up to date while it sits')
W = world(100, 50, 100) W.run(10) W.bot.walksIn = true W.run(1)
check(not sitting(W), 'an area spell it must walk in for: up, and it walks')
W.run(2) check(W.sits == 1, '... no sitting down on the way')
W.bot.walksIn = false W.run(6)
check(sitting(W), '... then it rests again')
-- an ability: no spell to see, it just stands
W = world(100, 50, 100) W.run(10) W.bot.anim = 0 W.run(3)
check(W.bot.anim == 0, 'stood up by an ability: up for a few seconds')
W.run(4) check(W.bot.anim == 33, '... then down again')

-- 3. at camp the same row
local camp = {}
W = world(100, 95, 100) W.run(2, nil, camp)
check(sitting(W), 'camp, rest 100: 95 % sits')
W = world(100, 70, 50) W.run(5, nil, camp)
check(W.sits == 0, 'camp, rest 50: 70 % stands (the row, not the 75 % of before)')
W = world(60, 60, 0) W.run(5, nil, camp)
check(W.sits == 0, 'camp, rest off: it stands')
W.run(2, nil, { waitIds = { 1 == 1 } })
check(sitting(W), '... but it sits when the next pull waits for it')
CAMP_REST = false
W = world(100, 50, 100) W.run(5, nil, camp)
check(W.sits == 0, 'the camp\'s own switch off: nobody sits at camp')
CAMP_REST = true

-- 4. as before: no plans; an older map server
for _, case in ipairs({ { nil, true, 'without plans' }, { 100, false, 'a map server without the rules of a seated member' } }) do
    W = world(100, 80, case[1], case[2]) W.run(20)
    check(W.sits == 0, case[3] .. ': 80 % MP stands')
    W.bot.mp = 74 W.run(1)
    check(sitting(W) and W.bot.vars.SQUAD_REST_RULES == nil, case[3] .. ': below 75 % MP it sits, its engine is told nothing')
    W.bot.anim = 0 W.run(1)
    check(W.bot.anim == 33, case[3] .. ': stood up, it sits down at once')
    W = world(71, 100, case[1], case[2]) W.run(20)
    check(W.sits == 0, case[3] .. ': 71 % HP stands')
    W = world(100, 76, case[1], case[2]) W.run(3, nil, camp)
    check(W.sits == 0, case[3] .. ', camp: 76 % MP stands')
    W.bot.hp = 79 W.run(1, nil, camp)
    check(sitting(W), case[3] .. ', camp: below 80 % HP it sits')
end
W = world(100, 50, nil) W.leader.vars.SQUAD_IDLEREST_OFF = 1 W.run(20)
check(W.sits == 0, 'without plans, !squad idlerest off: it stands')

print(string.format('test_bots_rest_first: %d passed, %d failed', passed, failed))
os.exit(failed == 0 and 0 or 1)
