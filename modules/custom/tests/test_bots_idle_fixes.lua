-- (2026-12-28) after the 14:38 session: a quest group has a healer and a fighter, a bot alone leaves a place with nothing to
-- fight, a Black Mage under its nukes' MP sits down. The real bots_hunt.lua, run a second at a time on stand-ins.
--   luajit test_bots_idle_fixes.lua <server root>
local root = assert(arg[1], 'usage: test_bots_idle_fixes.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n') end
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
function E:isDead() return false end
function E:isAlive() return true end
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

local H = dofile(root .. '/modules/custom/lua/bots_hunt.lua')
local state = {}
H.setup(state)
H.warmingUp = function() return false end
local function names(l) local o = {} for _, b in ipairs(l) do o[#o + 1] = b.name end return table.concat(o, ' ') end

-- 1. quest groups
do
    local thf = bot('Thf', 'THF', 23)
    check(table.concat(H.questLacks(thf, {}), ' ') == 'healer', 'a Thief: no healer')
    check(table.concat(H.questLacks(bot('Blm', 'BLM', 22), {}), ' ') == 'healer fighter', 'a Black Mage: no healer, no fighter')
    check(table.concat(H.questLacks(bot('Rdm', 'RDM', 22), { bot('W', 'WHM', 22), bot('B', 'BLM', 22) }), ' ') == 'fighter', 'the group that fell to the Orcs: nobody in front')
    check(#H.questLacks(thf, { bot('W2', 'WHM', 23) }) == 0, 'a Thief and a White Mage: fine')
    check(table.concat(H.questLacks(bot('Rng', 'RNG', 22), { bot('W3', 'WHM', 22) }), ' ') == 'fighter', 'a Ranger is not in front')
    for k in pairs(ents) do ents[k] = nil end
    local lead = bot('Lead', 'THF', 23)
    for _, b in ipairs({ { 'War', 'WAR', 23 }, { 'Mnk', 'MNK', 23 }, { 'FarWhm', 'WHM', 26 }, { 'NearRdm', 'RDM', 24 }, { 'TooFar', 'WHM', 30 } }) do state[bot(b[1], b[2], b[3]).id] = {} end
    check(names(H.questHelpers(lead, 2, {})) == 'NearRdm War', 'two helpers: the nearest healer first, then the nearest', names(H.questHelpers(lead, 2, {})))
    check(names(H.questHelpers(lead, 2)) == 'War Mnk', 'asked without `joined`: as before')
    check(names(H.questHelpers(lead, 0, { ents[2], ents[3] })) == 'NearRdm', 'full of two on the same quest, no healer: one comes along all the same')
    local blm = bot('Mage', 'BLM', 23)
    local got = names(H.questHelpers(blm, 1, {}))
    check(got == 'NearRdm War' , 'a Black Mage that wanted one: a healer and a fighter', got)
    for _, st in pairs(state) do st.hunt = {} end
    check(#H.questHelpers(lead, 2, {}) == 0, 'nobody free: none')
end

-- the quest side: no healer around, everyone goes alone
do
    local f = assert(io.open(root .. '/modules/custom/lua/bots_quests.lua', 'rb'))
    local s = f:read('*a'):gsub('\r\n', '\n')
    f:close()
    local a, b = s:find('\nlocal function thinkGroup%(.-\nend\n')
    local st = { hunt = {} }
    local went, notes = 0, {}
    local hunt = { questHelpers = function() return { 'h' } end, questLacks = function() return st.lacks end, questParty = function() went = went + 1 return 'zoning' end }
    local leader = { getID = function() return 1 end, getName = function() return 'Lead' end, getMainLvl = function() return 20 end }
    local mate = { getID = function() return 2 end }
    local Q_state = { [1] = {}, [2] = { quest = { phase = 'with' } } }
    local fn = assert(loadstring('local Q, hunt, Q_state, note, pick, BotChat = ...\n' .. s:sub(a, b) .. '\nreturn thinkGroup'))(
        { joined = function() return { mate } end }, hunt, Q_state, function(x) notes[#notes + 1] = x end, function(l) return l[1] end, function() end)
    local function quest() return { quest = { item = { name = 'Lizard Skins' }, group = { want = 2, since = 0, wait = 180, hard = true } } } end
    check(fn(leader, quest(), 100, 20) == 'wait', 'it waits first')
    st.lacks = { 'healer' }
    check(fn(leader, quest(), 200, 20) == false and went == 0, 'no healer after the wait: no group')
    check(notes[1] and notes[1]:find('found no healer near Lv20: each goes alone', 1, true), 'and it says so', notes[1])
    check(Q_state[2].quest.phase == 'talk' and Q_state[2].quest.noGroup == true, 'the one that waited with it goes on alone too')
    st.lacks = {}
    Q_state[2].quest = { phase = 'with' }
    check(fn(leader, quest(), 200, 20) == 'zoning' and went == 1 and Q_state[2].quest.phase == 'errand', 'a healer and a fighter: out they go')
end

-- 2. a bot alone with nothing around: after 5 minutes its hunt ends, elsewhere next
do
    for k in pairs(ents) do ents[k] = nil end
    for k in pairs(state) do state[k] = nil end
    local s = bot('Lonely', 'WAR', 5)
    state[s.id] = { hunt = { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = 'find', untilT = clock + 3600, scanAt = 0, lastHP = 100 } }
    local since, r = clock, nil
    while clock < since + 900 and not r do clock = clock + 1; r = H.think(s, state[s.id]) end
    check(r == 'home' and state[s.id].hunt == nil, 'nothing to fight: the hunt ends', r)
    check(clock - since >= 300 and clock - since <= 310, '... after 5 minutes', clock - since)
    check(heard('Lonely found nothing to fight for 5 min around its camp'), '... and says so')
    check(state[s.id].emptyZone == 100 and state[s.id].emptyUntil == clock + 1800, 'the zone is remembered for half an hour')
    -- a fight in between starts the count again
    state[s.id] = { hunt = { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = 'find', untilT = clock + 3600, scanAt = 0, lastHP = 100 } }
    for _ = 1, 200 do clock = clock + 1; H.think(s, state[s.id]) end
    state[s.id].hunt.phase, state[s.id].hunt.target = 'fight', 999 -- (its monster is dead: the fight is over)
    clock = clock + 1
    H.think(s, state[s.id])
    check(state[s.id].hunt.emptySince == nil, 'a fight: the count starts again')
    for _ = 1, 250 do clock = clock + 1; H.think(s, state[s.id]) end
    check(state[s.id].hunt ~= nil, '... 250 s after it: still there')
    -- the next hunt (Lv5 of San d'Oria: West or East Ronfaure)
    local seen = {}
    state[s.id] = { emptyZone = 100, emptyUntil = clock + 1800 }
    for _ = 1, 60 do said = {}; H.start(s, state[s.id], 10); for _, l in ipairs(said) do local z = l:match('Zone(%d+)') or '?' seen[z] = (seen[z] or 0) + 1 end end
    -- (drawn, and drawn again up to 8 times when it is the empty one: once in 500 that is not enough)
    check((seen['101'] or 0) >= 55 and (seen['100'] or 0) <= 4, 'its next hunts are in the other zone', seen['100'])
    clock = clock + 1801
    for _ = 1, 60 do said = {}; H.start(s, state[s.id], 10); for _, l in ipairs(said) do seen[l:match('Zone(%d+)') or '?'] = true end end
    check(seen['100'], '... half an hour later: either again')
    -- a party is left as it was
    local a, b, c = bot('PA', 'WAR', 20), bot('PB', 'WHM', 20), bot('PC', 'MNK', 20)
    for _, m in ipairs({ a, b, c }) do m.party = { a, b, c } end
    state[a.id] = { hunt = { zone = 100, camp = { x = 0, y = 0, z = 0 }, phase = 'find', untilT = clock + 3600, scanAt = 0, lastHP = 100, leaderOf = true } }
    state[b.id], state[c.id] = { hunt = { phase = 'member', zone = 100 } }, { hunt = { phase = 'member', zone = 100 } }
    said = {}
    for _ = 1, 700 do clock = clock + 1; H.think(a, state[a.id]) end
    check(state[a.id].hunt ~= nil and not heard('found nothing to fight for'), 'a party: its own rules, as before')
end

-- 3. a Black Mage of a party under its nukes' MP
do
    for k in pairs(ents) do ents[k] = nil end
    for k in pairs(state) do state[k] = nil end
    local war, blm, whm = bot('War', 'WAR', 20), bot('Blm', 'BLM', 20), bot('Whm', 'WHM', 20)
    local crab = bot('Crab', 'WAR', 20, { kind = 16 })
    crab.pos = { x = 4, y = 0, z = 0 }
    for _, m in ipairs({ war, blm, whm }) do m.party = { war, blm, whm } end
    local camp = { x = 0, y = 0, z = 0 }
    local lh = { zone = 100, camp = camp, phase = 'fight', target = crab.id, untilT = clock + 3600, leaderOf = true }
    state[war.id], state[blm.id], state[whm.id] = { hunt = lh }, { hunt = { zone = 100, camp = camp, phase = 'member', untilT = clock + 3600 } },
        { hunt = { zone = 100, camp = camp, phase = 'member', untilT = clock + 3600 } }
    war.foe = crab
    local function run(m, n) for _ = 1, n or 1 do clock = clock + 1; H.think(m, state[m.id]) end end
    blm.mpp = 60
    run(blm, 3)
    check(blm.foe == crab and blm.anim == 0, '60 pct MP: it fights')
    blm.mpp = 49
    run(blm, 1)
    check(blm.foe == nil, '49 pct: it lets go of the monster')
    run(blm, 1)
    check(blm.anim == 33, '... and sits down')
    blm.mpp = 70
    local n = blm.fought
    run(blm, 5)
    check(blm.anim == 33 and blm.fought == n, '70 pct: it stays seated (no up and down)')
    blm.mpp = 76
    run(blm, 1)
    check(blm.anim == 0 and blm.foe == crab, '76 pct: up, and back to the fight')
    blm.mpp = 45
    run(blm, 2)
    check(blm.anim == 33, 'low again: down')
    lh.bad = true
    run(blm, 1)
    check(blm.anim == 0 and blm.foe == crab, 'the fight goes badly: it helps')
    lh.bad = nil
    run(blm, 2)
    foes[blm.id] = 1
    run(blm, 1)
    check(blm.anim == 0, 'a monster on it: up')
    foes[blm.id] = nil
    blm.casting = true
    local sat = blm.sat
    run(blm, 3)
    check(blm.sat == sat and blm.foe == crab, 'casting: left to finish')
    blm.casting = nil
    -- between two pulls
    war.foe, lh.phase, lh.target, crab.pos = nil, 'find', nil, { x = 400, y = 0, z = 0 }
    run(blm, 3)
    check(blm.anim == 33, 'between two pulls, at the camp: it rests while the others stand')
    war.pos = { x = 60, y = 0, z = 0 }
    run(blm, 2)
    check(blm.anim == 0, 'the party leaves: up, it follows')
    war.pos = { x = 0, y = 0, z = 0 }
    -- others are not changed
    war.foe, lh.phase, lh.target, crab.pos = crab, 'fight', crab.id, { x = 4, y = 0, z = 0 }
    whm.mpp = 45
    run(whm, 3)
    check(whm.anim == 0, 'a White Mage at 45 pct: as before')
    local lib = require('modules/custom/lua/bots_gambit_library')
    local keep = lib.NUKE_MIN_MPP
    lib.NUKE_MIN_MPP = nil
    run(blm, 3)
    check(blm.anim == 0 and blm.foe == crab, 'no nuke floor set: no rest of its own')
    lib.NUKE_MIN_MPP = keep
end

io.write(string.format('%d passed, %d failed\n', passed, failed))
if failed > 0 then os.exit(1) end
