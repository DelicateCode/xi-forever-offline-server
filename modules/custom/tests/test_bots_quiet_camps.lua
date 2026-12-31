-- (2026-12-30) a small quest group camps where few strong aggressive monsters spawn (H.quietFirst, H.loudAt,
-- findCamp). The real bots_hunt.lua and bots_senses.lua on stand-ins.
--   luajit test_bots_quiet_camps.lua <server root>
local root = assert(arg[1], 'usage: test_bots_quiet_camps.lua <server root>')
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

local JOB = { WAR = 1, MNK = 2, WHM = 3, BLM = 4, RDM = 5, THF = 6 }
xi = { job = JOB, objType = { PC = 1, MOB = 16 }, effect = {}, slot = {}, item = {}, jobAbility = {}, magic = { spell = {} }, bots = {}, settings = { main = {}, map = {} }, allegiance = { MOB = 0 } }
local ents, foes, zones, mobs = {}, {}, {}, {}
local E = {}
E.__index = function(_, k)
    return rawget(E, k) or (k:find('^%l+%u') and function() return nil end) or nil
end
local nextId = 0
local function ent(name, job, lvl, x, z, t)
    nextId = nextId + 1
    local e = { id = nextId, name = name, job = JOB[job], lvl = lvl, hpp = 100, pos = { x = x or 0, y = 0, z = z or 0 }, zone = 100 }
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
function E:getMPP() return 100 end
function E:getMP() return 100 end
function E:getMaxMP() return 100 end
function E:getMaxHP() return 500 end
function E:getHP() return 5 * self.hpp end
function E:getTP() return 0 end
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
function E:getAnimation() return 0 end
function E:getGambitsEnabled() return true end
function E:hasStatusEffect() return false end
function E:getCharVar() return 0 end
function E:getLocalVar() return 0 end
function E:getEquipID() return 1 end
function E:isNM() return false end
function E:getAllegiance() return 0 end
function E:checkDifficulty(m) return m.lvl > self.lvl - 6 and 3 or 0 end

local walls = {} -- (x of a wall across the way: no sight from one side to the other)
zones[100] = setmetatable({ getID = function() return 100 end, getMobs = function() return mobs end, getName = function() return 'Zone' end, getPlayers = function() return {} end,
    isNavigablePoint = function(_, p) return not (walls.nav and walls.nav(p)) end, canReach = function() return true end,
    lineOfSight = function(_, a, b) return not (walls.sight and walls.sight(a, b)) end }, { __index = function() return function() return nil end end })
GetZone = function(z) return zones[z] end
GetPlayerByID = function(id) return ents[id] end
GetMobByID = function(id) return ents[id] end
local real = {}
BotIsBot = function(id) return not real[id] end
local moving, goal, stops = {}, {}, 0
BotIsMoving = function(id) return moving[id] == true end
BotFoesOn = function(id) return foes[id] or 0 end
BotHeal = function() return true end
BotAttackOff = function(id) ents[id].foe = nil end
BotStop = function(id) moving[id] = nil; stops = stops + 1 end
BotMoveTo = function(id, x, y, z) goal[id] = { x = x, y = y, z = z }; moving[id] = true return true end
local none = function() return true end
BotAttack, BotFollow, BotChat, BotLeaveParty, BotInvite, BotCast, BotAbility, BotWeaponSkill, BotShoot, BotHomepoint = none, none, none, none, none, none, none, none, none, none

local H = dofile(root .. '/modules/custom/lua/bots_hunt.lua')
local senses = require('modules/custom/lua/bots_senses')
-- (a monster's senses, as the server would say them)
senses.info = function(m) return m.kind == 16 and { aggressive = m.aggro ~= false, noAggro = false, detects = 1, sight = 15, sound = 8, magic = 10, linkRadius = 10 } or nil end
local state = {}
H.setup(state)

H.tableCamp = nil
local lead, two, three = ent('Lead', 'WAR', 22), ent('Two', 'WHM', 22), ent('Three', 'BLM', 22)
for _, m in ipairs({ lead, two, three }) do m.party = { lead, two, three } end
local function prey(x, z, lvl) mobs[#mobs + 1] = ent('Prey', 'WAR', lvl or 22, x, z or 0, { kind = 16, aggro = false }) return mobs[#mobs] end
local function loud(x, z, lvl, t) mobs[#mobs + 1] = ent('Loud', 'WAR', lvl or 24, x, z or 0, t or { kind = 16 }) return mobs[#mobs] end
local function fresh(quest)
    clock = clock + 100
    mobs, said = {}, {}
    state[lead.id], state[two.id], state[three.id] = { hunt = { leaderOf = true, questGroup = quest } }, { hunt = {} }, { hunt = {} }
end
local function camps(n, size, near, others)
    local quiet, busy, none = 0, 0, 0
    for _ = 1, n do
        clock = clock + 61 -- (not asking again at once)
        local c = H.findCamp(100, 22, size or 3, two, others or {}, near, nil)
        if not c then none = none + 1 elseif c.x > 500 then quiet = quiet + 1 else busy = busy + 1 end
    end
    return quiet, busy, none
end

-- the count
fresh(true)
loud(0, 0); loud(40, 0); loud(80, 0); loud(0, 10, 23); loud(0, 20, 30, { kind = 16, aggro = false }); loud(5, 5, 30, { kind = 16, hpp = 0 })
local L = H.loudOnes(100, mobs, 22, two)
check(#L == 3, 'counted: alive, aggressive, 2+ levels over', #L)
check(H.loudAt({ x = 0, y = 0, z = 0 }, L) == 2, '... within 60 yalms', H.loudAt({ x = 0, y = 0, z = 0 }, L))
check(H.loudAt({ x = 0, y = 20, z = 0 }, L) == 0, '... not on another floor')
mobs[1].getSpawnPos = nil

-- a quest group of 3: the quiet side, every time
fresh(true)
for i = 1, 6 do prey(i * 4) end
prey(900)
for i = 1, 3 do loud(i * 5, 40) end
local q, b, n = camps(60)
check(q == 60, 'a quest group of 3 always takes the quiet camp', q .. ' ' .. b .. ' ' .. n)
q, b = camps(60, 6)
check(b > 0, 'a party of 6: as before', q .. ' ' .. b)
state[lead.id].hunt.questGroup = nil
q, b = camps(60)
check(b > 0, 'an exp party of 3: as before', q .. ' ' .. b)
state[lead.id].hunt.questGroup = true
H.QUIET, n = false, H.QUIET
q, b = camps(60)
check(b > 0, 'H.QUIET = false: as before', q .. ' ' .. b)
H.QUIET = n
check(H.quietMax == nil and not H.pickQuest, 'nothing left on after it')

q, b = camps(60, 3, nil, { { x = 905, y = 0, z = 0 } })
check(b == 60, 'another party at the quiet spot: not beside it', q .. ' ' .. b)
H.campBlocked = function(_, c) return c.x > 500 end
q, b = camps(60)
check(b == 60, 'the quiet spot closed after deaths: not there', q .. ' ' .. b)
H.campBlocked = nil
clock = clock + 61
local away = 0
check(H.findCamp(100, 22, 3, two, {}, nil, nil).x > 500, 'the first ask: quiet')
for _ = 1, 60 do away = away + (H.findCamp(100, 22, 3, two, {}, nil, nil).x < 500 and 1 or 0) end
check(away > 20, '... asking again at once (it must get away): as before', away)

-- nothing quiet: the second limit, then any
fresh(true)
for i = 1, 4 do prey(i * 4) end
prey(900)
for i = 1, 6 do loud(i * 3, 40) end
for i = 1, 3 do loud(900 + i * 3, 40) end
q, b = camps(40)
check(q == 40, 'three there and six here: the one with three', q .. ' ' .. b)
fresh(true)
for i = 1, 4 do prey(i * 4) end
for i = 1, 6 do loud(i * 3, 40) end
q, b, n = camps(20)
check(b == 20, 'busy everywhere: it still finds one', b .. ' ' .. n)

-- the zone draw: every zone with a limit first; a zone is not marked campless for it
local seen, answer = {}, {}
H.partyCamp = function(lvl, size, probe)
    seen[#seen + 1] = H.quietMax or 'any'
    H.markNoCamp(100, 22)
    if answer[#seen] then return 100, { x = 1, y = 2, z = 3 }, 0.5, 2 end
end
fresh(true)
H.noCampAt = {}
state[lead.id].questPick = true
answer = { [2] = true }
local z, c, ch, th = H.partyCampFor(lead, 22, 3, lead)
check(z == 100 and c.x == 1 and ch == 0.5 and th == 2, 'the zone, the camp, the chance and the parties come through')
check(#seen == 2 and seen[1] == 2 and seen[2] == 4, 'limit 2 first, then 4', table.concat(seen, ' '))
check(not H.noCamp(100, 22), 'no mark while it looks for a quiet one')
seen, answer = {}, {}
check(H.partyCampFor(lead, 22, 3, lead) == nil and #seen == 3 and seen[3] == 'any', '... then without a limit', #seen)
check(not H.noCamp(100, 22), '... no mark either: what a small group finds says nothing about a full party')
state[lead.id].questPick, state[lead.id].hunt.questGroup = nil, nil
H.partyCampFor(lead, 22, 6, lead)
check(H.noCamp(100, 22), 'a full party that finds no camp there marks the zone')
H.noCampAt = {}
state[lead.id].questPick, state[lead.id].hunt.questGroup = true, true
seen = {}
H.partyCampFor(lead, 22, 6, lead)
check(#seen == 1 and seen[1] == 'any', 'a quest group of 6: once, no limit')
state[lead.id].questPick, state[lead.id].hunt = nil, { leaderOf = true }
seen = {}
H.partyCampFor(lead, 22, 3, lead)
check(#seen == 1 and seen[1] == 'any', 'an exp party of 3: once, no limit')
state[lead.id].questPick = true
H.partyCamp = function() error('broken') end
check(pcall(H.partyCampFor, lead, 22, 3, lead) == false and H.quietMax == nil and not H.pickQuest, 'an error comes out, nothing left on')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
