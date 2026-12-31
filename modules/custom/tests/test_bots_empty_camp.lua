-- (2026-12-29) a party with nothing to fight for H.PARTY_EMPTY s leaves for another zone, whatever it waits for: a
-- camp with no other near, a strong monster on the road (H.partyEmpty). The real bots_hunt.lua, a second at a time on stand-ins.
--   luajit test_bots_empty_camp.lua <server root>
local root = assert(arg[1], 'usage: test_bots_empty_camp.lua <server root>')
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
function E:getCharVar() return 0 end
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
local human
BotIsBot = function(id) return id ~= human end
BotIsMoving = function() return false end
BotFoesOn = function(id) return foes[id] or 0 end
BotHeal = function(id, on) local e = ents[id]; if on and e.foe then return false end e.anim = on and 33 or 0 e.sat = on and (e.sat or 0) + 1 or e.sat return true end
BotAttackOff = function(id) ents[id].foe = nil end
BotAttack = function(id, target) ents[id].foe = target return true end
local none = function() return true end
BotStop, BotFollow, BotMoveTo, BotChat, BotLeaveParty, BotInvite, BotCast, BotAbility, BotWeaponSkill, BotShoot, BotHomepoint = none, none, none, none, none, none, none, none, none, none, none
xi.bots.attackTurn = function(b, _, target) b.fought = (b.fought or 0) + 1; b.foe = target; BotHeal(b.id, false) end
xi.bots.isCasting = function(b) return b.casting == true end

local H = dofile(root .. '/modules/custom/lua/bots_hunt.lua')
local state = {}
H.setup(state)
H.warmingUp = function() return false end
H.takeAlong = function(_, party, zoneId) for _, m in ipairs(party) do m.zone = zoneId end end
local a, st
local target = 101
local asked = 0
H.partyCampFor = function(_, _, _, _, avoid) asked = asked + 1; assert(avoid == a.zone, 'not the zone it leaves'); if target then return target, { x = 50, y = 0, z = 50 } end end

local function begin(left)
    for k in pairs(ents) do ents[k] = nil end
    for k in pairs(state) do state[k] = nil end
    said, target, asked, H.PARTY_EMPTY, human = {}, 101, 0, 480, nil
    local p = { bot('Lead', 'WAR', 20), bot('Heal', 'WHM', 20), bot('Monk', 'MNK', 20) }
    for _, m in ipairs(p) do m.party = p; state[m.id] = { hunt = { phase = 'member', zone = 100, camp = { x = 0, y = 0, z = 0 } } } end
    a, st = p[1], state[p[1].id]
    st.hunt = { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = 'find', untilT = clock + (left or 3600), scanAt = 0, lastHP = 100, leaderOf = true }
end
local function run(n, stop) local r; for k = 1, n do clock = clock + 1; r = H.think(a, st); if r and stop then return r, k end end return r end

begin(); H.PARTY_EMPTY = false; run(1500)
check(a.zone == 100 and asked == 0, 'the fault: switched off, it stands there 25 minutes')

begin()
local r, n = run(1500, true)
check(r == 'zoning' and a.zone == 101 and st.hunt.zone == 101, 'nothing to fight: the party leaves for another zone', r)
check(n and n >= 480 and n <= 500, '... after 8 minutes', n)
check(heard('no fight for 8 min: it leaves for'), '... and says so')
check(st.hunt.noFight.s == 0 and st.hunt.noFight.hops == 1, '... the count starts over there')

begin(); run(400)
local rock = bot('Rock', 'WAR', 20, { kind = 16 })
rock.foe, st.hunt.phase, st.hunt.target = a, 'fight', rock.id
run(3); rock.hpp = 0; run(1); run(400)
check(a.zone == 100, 'a fight in between: the count starts again')

begin(); run(400)
rock = bot('Rock', 'WAR', 20, { kind = 16 })
local stranger = bot('Other', 'WAR', 20)
rock.foe, st.hunt.phase, st.hunt.target = stranger, 'fight', rock.id
run(3); rock.hpp = 0; r = run(120, true)
check(r == 'zoning', 'a monster somebody else took is no fight of theirs')

begin(); human = a.party[3].id; run(1500)
check(a.zone == 100 and asked == 0, 'a real player in the party: nobody walks out on you')

begin(); run(400); st.hunt.zone, a.zone = 101, 101; target = 102; run(300)
check(a.zone == 101, 'another zone meanwhile for another reason: the count starts over there')

begin(9000); target = nil
local seenZones = 0
H.partyCampFor = function(_, _, _, _, avoid) seenZones = seenZones + 1; return avoid == 100 and 101 or 100, { x = 50, y = 0, z = 50 } end
for _, m in ipairs(a.party) do m.pos = { x = 50, y = 0, z = 50 } end
run(5000)
check(seenZones == 3, 'three other zones at most in one hunt', seenZones)
H.partyCampFor = function(_, _, _, _, avoid) asked = asked + 1; assert(avoid == a.zone); if target then return target, { x = 50, y = 0, z = 50 } end end

begin(); run(300)
local w = st.hunt.noFight
check(w and w.s >= 280 and w.s <= 300, 'it counts the looks', w and w.s)
clock = clock + 400; run(20) -- (rested, held the camp)
check(a.zone == 100 and st.hunt.noFight.s <= 325, 'a long rest in between is not counted', st.hunt.noFight and st.hunt.noFight.s)

begin(); target = nil; run(600)
check(a.zone == 100 and asked == 1 and heard('no other zone for it'), 'no other zone has a camp for it: it stays', asked)
run(200)
check(asked == 2, '... and asks again 4 minutes later', asked)
target = 102; run(260)
check(a.zone == 102, '... goes as soon as one has')

-- (2026-12-31) no zone for it at all: three camps here without a fight, then the party goes home
begin(); target = nil
for _ = 1, 1100 do if st.hunt and st.hunt.untilT > clock then run(1) end end
check(heard('no fight at 3 camps in a row and no other zone for it') and (st.hunt == nil or st.hunt.untilT <= clock), 'no zone for it at all: it calls it a day', asked)

begin(700); run(690)
check(a.zone == 100 and asked == 0, 'near the end of its hunt: it stays till its time is up')

begin(); a.pos = { x = 300, y = 0, z = 0 }
H.lookAhead = function(_, h) h.lookWaitUntil = (clock % 60 < 30) and clock + 30 or nil; return true end -- (waits 30 s, tries 30 s)
H.goHome = function() return false end
for _, m in ipairs(a.party) do m.pos = a.pos end
r, n = run(1500, true)
check(a.zone == 101 and n and n >= 480 and n <= 500, 'a strong monster on the only road: after 8 minutes it goes elsewhere', n)

begin(); a.pos = { x = 300, y = 0, z = 0 }
H.lookAhead = function() for _, m in ipairs(a.party) do m.pos = { x = m.pos.x - 0.4, y = 0, z = 0 } end return true end
for _, m in ipairs(a.party) do m.pos = a.pos end
run(690)
check(a.zone == 100, 'a walk that goes well is not counted')

begin(); run(400)
local w2 = st.hunt.noFight
a.pos = { x = 200, y = 0, z = 0 }
for _, m in ipairs(a.party) do m.pos = a.pos end
run(3)
rock = bot('Rock', 'WAR', 20, { kind = 16 })
local avatar = bot('Carbuncle', 'WAR', 20)
function avatar:getMaster() return a end
rock.foe, st.hunt.phase, st.hunt.target = avatar, 'fight', rock.id
run(2)
check(st.hunt.noFight.s == 0, "a member's avatar holds the monster: a fight of theirs", st.hunt.noFight.s)
rock.hpp = 0; run(30)
check(w2 == st.hunt.noFight and w2.s <= 40, 'a fight on the road: the time before it does not come back with the next steps', w2.s)

io.write(string.format('test_bots_empty_camp: %d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
