-- (2026-12-30) the minutes a bot was out with a party for its mission survive a server that stops: its next party for the
-- same mission is out for what is left (bots_quests.lua Q.outTick, Q.partyMinutes). The real bots_quests.lua, loaded anew for each start.
--   luajit test_bots_mission_out.lua <server root>
local root = assert(arg[1], 'usage: test_bots_mission_out.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n')
    end
end

package.path = root .. '/?.lua;' .. package.path
local clock = 100000
os.time = function() return clock end
local said = {}
print = function(s) said[#said + 1] = tostring(s) end
local function heard(p) for _, s in ipairs(said) do if s:find(p, 1, true) then return s end end end

xi = { objType = { PC = 1, MOB = 16 }, effect = { POISON = 3 }, slot = {}, item = {}, jobAbility = {}, magic = { spell = {} }, bots = {}, settings = { main = {}, map = {} } }
local JOB = { WAR = 1, MNK = 2, WHM = 3, BLM = 4, RDM = 5, THF = 6, BRD = 10, RNG = 11 }
local ents, foes, zones = {}, {}, {}
local E = {}
E.__index = function(_, k)
    return rawget(E, k) or (k:find('^%l+%u') and function() return nil end) or nil -- (any other binding: nothing)
end
local nextId = 0
local function bot(name, job, lvl, t)
    nextId = nextId + 1
    local e = { id = nextId, name = name, job = JOB[job], lvl = lvl, hpp = 100, mpp = 100, pos = { x = 0, y = 0, z = 0 }, zone = 100, anim = 0 }
    for k, v in pairs(t or {}) do e[k] = v end
    ents[e.id] = setmetatable(e, E)
    return e
end
function E:getID() return self.id end
function E:getName() return self.name end
function E:getMainJob() return self.job end
function E:getSubJob() return 0 end
function E:getSubLvl() return 0 end
function E:getMainLvl() return self.lvl end
function E:getHPP() return self.hpp end
function E:getMPP() return self.mpp end
function E:getTP() return 0 end
function E:getMP() return self.mpp end
function E:getMaxMP() return (self.job == 3 or self.job == 4 or self.job == 5) and 100 or 0 end
function E:getPos() return self.pos end
function E:getZoneID() return self.zone end
function E:getZone() return zones[self.zone] end
function E:isDead() return self.hpp <= 0 end
function E:isAlive() return self.hpp > 0 end
function E:isEngaged() return self.foe ~= nil end
function E:getTarget() return self.foe end
function E:getPartySize() return self.party and #self.party or 1 end
function E:getParty() return self.party or { self } end
function E:getPartyLeader() return self.party and self.party[1] or self end
function E:getObjType() return self.kind or 1 end
function E:getAnimation() return self.anim end
function E:getGambitsEnabled() return true end
function E:getNation() return 0 end
function E:hasStatusEffect() return false end
function E:getCharVar(n) return self.vars and self.vars[n] or 0 end
function E:setCharVar(n, v) self.vars = self.vars or {}; self.vars[n] = v; self.writes = (self.writes or 0) + 1 end
function E:getEquipID() return 1 end
function E:hasSpell() return true end
function E:setPos(x, y, z, _, zone) self.pos = { x = x, y = y, z = z }; self.zone = zone or self.zone end
for _, z in ipairs({ 100, 101, 102 }) do
    zones[z] = setmetatable({ getID = function() return z end, getMobs = function() return {} end, getName = function() return 'Zone' .. z end, getPlayers = function() return {} end,
        isNavigablePoint = function() return true end }, { __index = function() return function() return nil end end })
end
GetZone = function(z) return zones[z] end
GetPlayerByID = function(id) return ents[id] end
GetMobByID = function(id) return ents[id] end
BotIsBot = function() return true end
BotIsMoving = function() return false end
BotFoesOn = function(id) return foes[id] or 0 end
BotHeal = function(id, on) local e = ents[id]; if on and e.foe then return false end e.anim = on and 33 or 0 e.sat = on and (e.sat or 0) + 1 or e.sat return true end
BotAttackOff = function(id) ents[id].foe = nil end
BotAttack = function(id, target) ents[id].foe = target return true end
local none = function() return true end
BotStop, BotFollow, BotMoveTo, BotChat, BotLeaveParty, BotInvite, BotCast, BotAbility, BotWeaponSkill, BotShoot, BotHomepoint = none, none, none, none, none, none, none, none, none, none, none
xi.bots.attackTurn = function(b, _, target) b.fought = (b.fought or 0) + 1; b.foe = target; BotHeal(b.id, false) end
xi.bots.isCasting = function(b) return b.casting == true end

function E:getRank() return 1 end
function E:setRank() end
local asked
local hunt = { missionParty = function(_, minutes) asked = minutes return true end, joinMission = function() return false end }
local Q, state
local function serverStarts()
    Q = dofile(root .. '/modules/custom/lua/bots_quests.lua')
    state = {}
    Q.setup(state, hunt, {})
end
local function mission(id, name)
    return { name = name, file = name, party = true, tier = 1, num = 3, giver = { x = 0, y = 0, z = 0, zone = 100 },
        obj = { areaId = 0, missionId = id, complete = function() return true end } }
end
local STC, OTHER = mission(3, 'Save the Children'), mission(7, 'Another')
local b = bot('Linden', 'RDM', 15)
b.party = { b, b, b }
local function setsOut(item)
    state[b.id] = { quest = { kind = 'mission', item = item or STC, errand = true, phase = 'talk', at = 0 } }
    asked = nil
    clock = clock + 1
    Q.think(b, state[b.id])
    state[b.id].hunt = {}
    return asked
end
local function out(minutes) for _ = 1, minutes * 60 do clock = clock + 1; Q.outTick(b, state[b.id]) end end
math.randomseed(5)

serverStarts()
local m = setsOut()
check(m >= 20 and m <= 45 and state[b.id].quest.phase == 'errand', 'the first time: 20 to 45 minutes', m)
b.writes = 0
out(15)
check(Q.outMinutes(b, STC) >= 13 and Q.outMinutes(b, STC) <= 15, '15 minutes out are kept', Q.outMinutes(b, STC))
check(b.writes <= 8, '... with a write every 2 minutes at most', b.writes)
local had = Q.outMinutes(b, STC)

serverStarts()
check(Q.outMinutes(b, STC) == had and Q.outMinutes(b, OTHER) == 0, 'the server stopped and came back: still known, for that mission only')
local low, high = 99, 0
for _ = 1, 300 do local n = Q.partyMinutes(b, STC); low, high = math.min(low, n), math.max(high, n) end
check(low == 15 and high == 45 - had, 'the next party is out for what is left, 15 minutes at least', low .. ' to ' .. high)
m = setsOut()
check(m >= 15 and m <= 45 - had and heard('goes on with the mission "Save the Children": ' .. had .. ' min of it were done before'), '... and it says so', m)
out(10)
check(Q.outMinutes(b, STC) >= had + 8, 'the minutes add up', Q.outMinutes(b, STC))

setsOut(OTHER)
local v = b.vars[Q.OUT_VAR]
check(asked >= 20, 'another mission: the whole time')
out(3)
check(Q.outMinutes(b, OTHER) == 2 and Q.outMinutes(b, STC) == 0 and v ~= b.vars[Q.OUT_VAR], '... one mission is remembered, the last')

b.party = nil
local before = Q.outMinutes(b, OTHER)
out(10)
check(Q.outMinutes(b, OTHER) == before, 'alone out there: no party time')
b.party = { b, b }
state[b.id].quest.kind = 'quest'
out(10)
check(Q.outMinutes(b, OTHER) == before, 'a quest: nothing kept')
state[b.id].quest.kind = 'mission'
clock = clock + 3600
Q.outTick(b, state[b.id])
check((state[b.id].quest.outNew or 0) <= 120, 'an hour asleep is no hour out')

setsOut(); out(6)
state[b.id].quest.phase, state[b.id].quest.at, state[b.id].hunt = 'back', 0, nil
clock = clock + 5
Q.think(b, state[b.id])
check(state[b.id].quest == nil and heard('completed the mission "Save the Children"') and b.vars[Q.OUT_VAR] == 0, 'done: forgotten')

Q.OUT_SAVE = false
setsOut(); out(20)
check(Q.outMinutes(b, STC) == 0 and b.vars[Q.OUT_VAR] == 0, 'switched off: as before')
Q.OUT_SAVE = 120

STC.obj.areaId, STC.obj.missionId = 0, 65535
setsOut(); out(5)
check(b.vars[Q.OUT_VAR] == 0, 'no real mission number: nothing written')
STC.obj.areaId, STC.obj.missionId = 6, 9000
setsOut(); out(5)
check(b.vars[Q.OUT_VAR] < 2 ^ 31 and Q.outMinutes(b, STC) == 4, 'the largest number fits', b.vars[Q.OUT_VAR])

io.write(string.format('test_bots_mission_out: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
