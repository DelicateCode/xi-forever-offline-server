-- (2026-12-11) bots_bcnm.lua with its plans (bots_bcnm_plans.lua): which orb battlefields bots run, at what level, with
-- whom (the script's party size, a tank, a healer, the plan's needs), and what they fight first. Meli: "For the
-- battlefields orbs, they need a party, look at the logic of the BCNM, do they have a strategy?"
--   luajit test_bots_bcnm.lua <server root>
local root = assert(arg[1], 'usage: test_bots_bcnm.lua <server root>')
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
local plans = dofile(root .. '/modules/custom/lua/bots_bcnm_plans.lua')

-- every plan names a battlefield of this server, and every orb battlefield has a plan
local okL, scripts = pcall(function()
    local out = {}
    local p = io.popen('ls "' .. root .. '/scripts/battlefields"/*/*.lua 2>/dev/null')
    for f in p:lines() do
        local h = io.open(f, 'rb')
        local text = h:read('*a')
        h:close()
        local key = text:match('battlefieldId%s*=%s*xi%.battlefield%.id%.([%w_]+)')
        if key and text:match('xi%.item%.(%u+)_ORB') then
            local orb = text:match('xi%.item%.(%u+)_ORB')
            if ({ CLOUDY = 1, SKY = 1, STAR = 1, COMET = 1, MOON = 1, CLOTHO = 1, LACHESIS = 1, ATROPOS = 1, THEMIS = 1 })[orb] then
                out[key] = tonumber(text:match('maxPlayers%s*=%s*(%d+)'))
            end
        end
    end
    p:close()
    return out
end)
if okL and next(scripts) then
    local n = 0
    for key in pairs(scripts) do
        n = n + 1
        check(plans[key] ~= nil, 'a plan for ' .. key)
    end
    for key in pairs(plans) do
        check(scripts[key] ~= nil, 'the plan ' .. key .. ' is a battlefield of this server')
    end
    check(n == 61, '61 orb battlefields on this server', n)
    for key, max in pairs(scripts) do
        if max > 6 then
            check(plans[key].run == 'no', key .. ' (' .. max .. ' players) is not run by bots')
        end
    end
else
    io.write('(no shell listing: the plan/script cross-check is skipped)\n')
end

for key, p in pairs(plans) do
    check(p.run == 'yes' or (p.run == 'no' and type(p.skip) == 'string'), key .. ': run yes, or no with a reason')
end

-- the module, in a small stub world
local CLOUDY, SKY, CLOTHO = 1551, 1552, 1557
xi = {
    battlefield = {
        id = { WINGS_OF_FURY = 1, HAREM_SCAREM = 2, TOADAL_RECALL = 3, CRUSTACEAN_CONUNDRUM = 4, COME_INTO_MY_PARLOR = 5,
               FACTORY_REJECTS = 6, TREASURE_AND_TRIBULATIONS = 7 },
        contents = {},
        status = { WON = 2, LOST = 3 },
    },
}
local function content(id, orb, cap, max)
    xi.battlefield.contents[id] = { battlefieldId = id, requiredItems = { orb }, levelCap = cap, maxPlayers = max,
        entryNpcs = { 'BC_Entrance' }, zoneId = 140, timeLimit = max == 3 and 900 or 1800 }
end
content(1, CLOUDY, 20, 3)
content(2, SKY, 30, 6)
content(3, SKY, 30, 6)
content(4, CLOUDY, 20, 3)
content(5, CLOTHO, 0, 6)
BotChat, BotInvite = function() end, function() end
local printed = {}
print = function(s) printed[#printed + 1] = s end
local BF = dofile(root .. '/modules/custom/lua/bots_bcnm.lua')
print = _G.io and function(s) io.write(tostring(s), '\n') end or print

local cat = BF.catalog()
local byKey = {}
for _, b in ipairs(cat) do
    byKey[b.key] = b
end
check(byKey.WINGS_OF_FURY and byKey.TOADAL_RECALL and byKey.CRUSTACEAN_CONUNDRUM and byKey.COME_INTO_MY_PARLOR,
    'the catalog holds the battlefields whose plan says run')
check(byKey.HAREM_SCAREM == nil, 'Harem Scarem (plan: not yet) is held back')
check(byKey.WINGS_OF_FURY.name == 'Wings Of Fury' and byKey.WINGS_OF_FURY.max == 3, 'its name and size from the script')

-- levels: at the cap up to 12 over; a KSNM at 75
local wof = byKey.WINGS_OF_FURY
check(not BF.fits(wof, 19), 'BCNM 20: not at Lv19')
check(BF.fits(wof, 20) and BF.fits(wof, 32), 'BCNM 20: Lv20 to 32')
check(not BF.fits(wof, 33), 'BCNM 20: not at 33')
check(not BF.fits(byKey.COME_INTO_MY_PARLOR, 74) and BF.fits(byKey.COME_INTO_MY_PARLOR, 75), 'a KSNM: Lv75 only')

-- recruiting
local WAR, MNK, WHM, BLM, RDM, THF, PLD, BRD, NIN = 1, 2, 3, 4, 5, 6, 7, 10, 13
local nextId = 100
local function bot(job, lvl)
    nextId = nextId + 1
    local id = nextId
    return { getID = function() return id end, getMainJob = function() return job end, getMainLvl = function() return lvl end,
             getName = function() return 'Bot' .. id end, getCharVar = function() return 0 end }
end
local leader = bot(THF, 22)
local m, why = BF.recruit(leader, wof, { bot(WAR, 21), bot(MNK, 22), bot(THF, 22) })
check(m == nil and why:find('healer'), 'no healer free: no run', why)
m = BF.recruit(leader, wof, { bot(MNK, 22), bot(WHM, 21), bot(WAR, 23), bot(BLM, 22) })
check(m and #m == 2, 'a 3-player battlefield: the leader and exactly 2', m and #m)
local jobs = {}
for _, x in ipairs(m or {}) do
    jobs[x:getMainJob()] = true
end
check(jobs[WAR] and jobs[WHM], '... a tank and a healer first')
m, why = BF.recruit(leader, wof, { bot(WAR, 21), bot(WHM, 30) })
check(m == nil, 'a healer 8 levels over the leader: not taken (3 at most)', why)
m = BF.recruit(leader, wof, { bot(WAR, 19), bot(WHM, 21), bot(PLD, 22) })
check(m and m[1]:getMainLvl() >= 20 and m[2]:getMainLvl() >= 20, 'a member under the cap is not taken')

local crab = byKey.CRUSTACEAN_CONUNDRUM
m = BF.recruit(leader, crab, { bot(BLM, 22), bot(WHM, 22), bot(WAR, 22) })
check(m and #m == 2, 'Crustacean Conundrum: a tank and a healer', m and #m)
for _, x in ipairs(m or {}) do
    check(x:getMainJob() ~= BLM, 'Crustacean Conundrum: no Black Mage (melee only)')
end
m, why = BF.recruit(bot(BLM, 22), crab, { bot(WAR, 22), bot(WHM, 22) })
check(m == nil, 'Crustacean Conundrum: a caster does not lead it', why)

local toad = byKey.TOADAL_RECALL
local l2 = bot(PLD, 31)
m, why = BF.recruit(l2, toad, { bot(WHM, 30), bot(MNK, 31), bot(THF, 32) })
check(m == nil, 'a 6-player battlefield with 4: no run', why)
m = BF.recruit(l2, toad, { bot(WHM, 30), bot(MNK, 31), bot(THF, 32), bot(BLM, 31) })
check(m and #m == 4, 'a 6-player battlefield: 5 will do', m and #m)
m = BF.recruit(l2, toad, { bot(WHM, 30), bot(MNK, 31), bot(THF, 32), bot(BLM, 31), bot(WAR, 30), bot(RDM, 31) })
check(m and #m == 5, '... 6 when there are 6', m and #m)

-- targets: never the avoided one, the kill order, a "one monster" fight keeps its monster
local function mob(id, name, x, onUs)
    return { getID = function() return id end, getName = function() return name end, isAlive = function() return true end,
             getZoneID = function() return 140 end, getPos = function() return { x = x, y = 0, z = 0 } end,
             getTarget = function() return onUs and { getID = function() return 7 end } or nil end }
end
local arena = {}
local field = { getMobs = function() return arena end }
local me = { getPos = function() return { x = 0, y = 0, z = 0 } end, getZoneID = function() return 140 end,
             getParty = function() return { { getID = function() return 7 end } } end }
arena = { mob(1, 'Colo-colo', 2, true), mob(2, 'Furies', 30, false) }
check(BF.target(me, field, plans.WINGS_OF_FURY, {}):getName() == 'Furies', 'Wings of Fury: the Furies first, even farther away')
arena = { mob(3, 'Doll_Factory', 1, false), mob(4, 'Generic_Doll', 40, false) }
check(BF.target(me, field, plans.FACTORY_REJECTS, {}):getName() == 'Generic_Doll', 'Factory Rejects: never the Doll Factory')
arena = { mob(5, 'Small_Box', 5, false), mob(6, 'Large_Box', 9, false) }
local run = {}
local first = BF.target(me, field, plans.TREASURE_AND_TRIBULATIONS, run)
arena = { mob(5, 'Small_Box', 50, false), mob(6, 'Large_Box', 1, true) }
GetMobByID = function(id) for _, x in ipairs(arena) do if x:getID() == id then return x end end end
check(BF.target(me, field, plans.TREASURE_AND_TRIBULATIONS, run):getID() == first:getID(), 'one monster only: it keeps to the box it took')
-- (evening session) the party keeps the leader's monster until it falls, even when another of the kill order is nearer
arena = { mob(11, 'Furies', 5, false), mob(12, 'Furies', 40, true), mob(13, 'Colo-colo', 1, true) }
check(BF.target(me, field, plans.WINGS_OF_FURY, { lastTarget = 12 }):getID() == 12, 'members fight the leader\'s Furies, not the nearer one')
arena = { mob(11, 'Furies', 5, false), mob(13, 'Colo-colo', 1, true) }
check(BF.target(me, field, plans.WINGS_OF_FURY, { lastTarget = 12 }):getID() == 11, '... once it fell: the kill order again')
-- resting at the circle: below 90 of HP, or of MP when it has MP
local function body(hp, mp, maxMp)
    return { getHPP = function() return hp end, getMPP = function() return mp end, getMaxMP = function() return maxMp end,
             getName = function() return 'X' end }
end
check(BF.low(body(100, 100, 200)) == false, 'full: ready')
check(BF.low(body(74, 100, 200)) == true, 'HP 74: it rests first (Rana went in at 74 and fell in 25 s)')
check(BF.low(body(100, 60, 200)) == true, 'MP 60: it rests first (Garikric went in at 60 and ran dry in 30 s)')
check(BF.low(body(95, 0, 0)) == false, 'a Warrior (no MP) at 95 HP: ready')
check(BF.flat("Chahnameed's Stomach") == BF.flat('Chahnameeds_Stomach'), 'names compared letters and digits only')

print(string.format('%d passed, %d failed', passed, failed))
if failed > 0 then
    os.exit(1)
end
