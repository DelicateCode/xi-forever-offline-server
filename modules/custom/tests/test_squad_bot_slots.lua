-- (2026-12-07, manual test: "!squad ruleset 104 7" stored nothing) the Gambits editor's member slots for the bot players of
-- your party: every bot of the party is listed (another zone, its engine off), and a bot's slot is its character id, so a
-- bot that zones, stops its engine, leaves or joins never changes another bot's slot, and a departed bot's slot never
-- names a newcomer. xi.squad.extraMembers, botMember and botAway are cut out of squad.lua and run on stand-ins.
--   luajit test_squad_bot_slots.lua <server folder>
local SERVER = assert(arg[1], 'usage: test_squad_bot_slots.lua <server folder>')
local passed, failed = 0, 0
local function check(c, label) if c then passed = passed + 1 else failed = failed + 1 io.write('FAIL: ', label, '\n') end end
local function readAll(p) local f = assert(io.open(p, 'rb')); local s = f:read('*a'); f:close(); return (s:gsub('\r\n', '\n')) end
-- (review #68 S5: the member records moved from squad.lua to gambits_member.lua)
local squad = readAll(SERVER .. '/modules/custom/lua/gambits_member.lua')
local a = assert(squad:find('xi.squad.MEMBER_SLOT_ME   = 99', 1, true), 'the member slots')
local b = assert(squad:find("-- The stand-in squad.lua's rule build", a, true), 'the end of botAway')

xi = { squad = {}, msg = { channel = { SYSTEM_3 = 1 } } }
assert(loadstring(squad:sub(a, b - 1), 'gambits_member.lua member slots'))()

local bots = {}
BotIsBot = function(id) return bots[id] == true end
local function char(id, name, job, zone)
    local c = { id = id, name = name, job = job, zone = zone, engine = true, said = {} }
    function c:getID() return self.id end
    function c:getName() return self.name end
    function c:getMainJob() return self.job end
    function c:getMainLvl() return 30 end
    function c:getSubJob() return 0 end
    function c:getSubLvl() return 0 end
    function c:getZoneID() return self.zone end
    function c:getGambitsEnabled() return self.engine end
    function c:printToPlayer(text) self.said[#self.said + 1] = text end
    return c
end

local player = char(7, 'Zelko', 1, 103)
local party = { player }
function player:getParty() return party end
local function join(id, name, job)
    bots[id] = true
    local m = char(id, name, job, 103)
    party[#party + 1] = m
    return m
end

local function leave(m)
    for i, p in ipairs(party) do
        if p == m then
            table.remove(party, i)
            return
        end
    end
end

local function slotOf(name)
    for _, rec in ipairs(xi.squad.extraMembers(player)) do
        if rec.name == name then
            return rec.slot
        end
    end

    return nil
end

local yotri = join(16000031, 'Yotri', 3)
local grunug = join(16000029, 'Grunug', 7)
check(slotOf('Zelko') == 99, 'you are slot 99')
check(slotOf('Yotri') == 16000031 and slotOf('Grunug') == 16000029, 'a bot\'s slot is its character id')

-- a bot whose engine stopped (it went to town) or that is in another zone is still listed, with the same slot
yotri.engine = false
yotri.zone = 234
check(slotOf('Yotri') == 16000031, 'engine off, another zone: listed, same slot')
check(slotOf('Grunug') == 16000029, 'the other bot keeps its slot')

-- one bot leaves and a different one joins: the remaining bot is unchanged, the newcomer has its own id
leave(grunug)
local lilith = join(16000500, 'Lilith', 4)
check(slotOf('Grunug') == nil, 'a bot that left is not listed')
check(slotOf('Yotri') == 16000031, 'the remaining bot keeps its slot')
check(slotOf('Lilith') == lilith:getID(), 'the newcomer: its own id')

-- !squad <command> <slot | name> finds that bot, in any zone, engine on or off
check(xi.squad.botMember(player, '16000031').name == 'Yotri', 'slot (id): Yotri, in another zone, engine off')
check(xi.squad.botMember(player, 16000500).name == 'Lilith', 'slot as a number')
check(xi.squad.botMember(player, 'yotri').slot == 16000031, 'by name, any case')
check(xi.squad.botMember(player, 'me').me == true, 'me: you')
check(xi.squad.botMember(player, '16000029') == nil, 'the departed bot\'s slot: nobody')

-- a command with the departed bot's slot stores nothing and says so; a mate slot or a bot of the party is not stopped
check(xi.squad.botAway(player, '16000029') == true and #player.said == 1 and player.said[1]:find('not in your party', 1, true) ~= nil,
    'the departed bot: "not in your party", nothing changed')
check(xi.squad.botAway(player, '16000031') == false, 'a bot of the party: goes on')
check(xi.squad.botAway(player, '3') == false, 'a mate slot: goes on')
check(xi.squad.botAway(player, 'Yotri') == false, 'a name: goes on (botMember decides)')
check(xi.squad.botAway(player, '20000000') == false, 'a number that is no bot: goes on')
check(#player.said == 1, 'only the departed bot was reported')

-- another player's list is their own
local other = char(9, 'Other', 1, 103)
local otherParty = { other }
function other:getParty() return otherParty end
check(#xi.squad.extraMembers(other) == 1, 'another player: only itself')

print(string.format('test_squad_bot_slots: %d passed, %d failed', passed, failed))
os.exit(failed == 0 and 0 or 1)
