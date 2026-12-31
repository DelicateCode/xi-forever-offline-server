-- (2026-12-11) bots_hunt.lua: a bot alone takes easy prey to decent challenge at most (H.soloFit), and from Lv15 a bot
-- seeking a party does not hunt alone meanwhile (H.soloBlocked, bots.lua)
--   luajit test_bots_solo.lua <server root>
local root = assert(arg[1], 'usage: test_bots_solo.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n')
    end
end

local function readAll(path)
    local f = assert(io.open(path, 'rb'))
    local text = f:read('*a')
    f:close()
    return (text:gsub('\r\n', '\n'))
end

local HT = dofile(root .. '/modules/custom/tests/bots_hunt_text.lua') -- bots_hunt.lua and its parts
local hunt = HT.text(root)
local bots = readAll(root .. '/modules/custom/lua/bots.lua')
check(HT.compiles(root), 'bots_hunt.lua compiles')
check((loadstring or load)(bots, '=bots.lua') ~= nil, 'bots.lua compiles')

check(hunt:find('local PARTY_WANT    = { { 15, 1.0 }, { PARTY_MIN_LVL, 0.75 } }', 1, true) ~= nil,
    'from Lv15 every bot that wants exp seeks a party')
check(hunt:find('fit = H.soloFit(bot, mob)', 1, true) ~= nil, 'a bot alone picks its monster with H.soloFit')
check(hunt:find('if H.soloFit(probe, m) ~= nil then', 1, true) ~= nil, 'a bot alone camps only by monsters it would fight')
check(select(2, hunt:gsub('findCamp%(zoneId, lvl, nil, bot%)', '')) == 3, 'H.start passes the bot to findCamp (3 calls)')
check(bots:find('if hunt.soloBlocked and hunt.soloBlocked(bot, st) then', 1, true) ~= nil, 'bots.lua asks H.soloBlocked')
check(bots:find("if p ~= 'hunt' and p ~= 'quest' then", 1, true) ~= nil, 'meanwhile: no hunt, no quest')

local a = assert(hunt:find('\nH.SOLO_CHECK = ', 1, true))
local _, b = assert(hunt:find('\nfunction H%.soloBlocked%(.-\nend\n', a))
local H = {}
assert((loadstring or load)('local H = ...\n' .. hunt:sub(a, b), '=solo'))(H)

local function bot(job, lvl, check)
    return {
        getMainJob = function() return job end,
        getMainLvl = function() return lvl end,
        checkDifficulty = function() return check end,
    }
end

local WAR, WHM, BLM, BST = 1, 3, 4, 9
-- the /check cap (under Lv15)
check(H.soloFit(bot(WAR, 12, 3), {}) == 0, 'a Lv12 Warrior alone: decent challenge, the best fit')
check(H.soloFit(bot(WAR, 12, 2), {}) == 1, '... easy prey next')
check(H.soloFit(bot(WAR, 12, 4), {}) == nil, '... even match: no')
check(H.soloFit(bot(WAR, 12, 0), {}) == nil, '... too weak (no exp): no')
check(H.soloFit(bot(BLM, 12, 3), {}) == nil, 'a Black Mage alone: decent challenge is too much')
check(H.soloFit(bot(BLM, 12, 2), {}) == 0, '... easy prey')
check(H.soloFit(bot(WHM, 3, 3), {}) == 0, 'a Lv3 White Mage: decent challenge still (little else gives exp)')
check(H.soloFit(bot(BLM, 3, 5), {}) == nil, 'the Lv1-4 deaths: a monster one over ("tough") is never taken')
-- from Lv15 (a quest errand: the party rule does not stop it)
check(H.soloFit(bot(WAR, 20, 3), {}) == nil, 'a Lv20 Warrior alone: decent challenge no more')
check(H.soloFit(bot(WAR, 20, 2), {}) == 0, '... easy prey, the best fit')
check(H.soloFit(bot(WAR, 20, 1), {}) == 1, '... incredibly easy prey next')
check(H.soloFit(bot(BLM, 20, 2), {}) == nil, 'a Lv20 Black Mage alone: easy prey is too much')
check(H.soloFit(bot(BLM, 20, 1), {}) == 0, '... incredibly easy prey')
check(H.soloFit(bot(BST, 30, 3), {}) == 0, 'a Beastmaster (its pet): decent challenge still')
local broken = { getMainJob = function() return WAR end, getMainLvl = function() return 9 end,
    checkDifficulty = function() error('no') end }
check(H.soloFit(broken, {}) == 0, 'no /check: as before (its level window)')

-- (2026-12-27) two: one rule for their camp and their pulls (H.pairFit)
local MNK, RDM = 2, 5
local function two(jobA, lvlA, jobB, lvlB, o)
    o = o or {}
    local function one(id, job, lvl, zone, up)
        return {
            getID = function() return id end, getMainJob = function() return job end, getMainLvl = function() return lvl end,
            isAlive = function() return up ~= false end, getZoneID = function() return zone or 1 end,
            checkDifficulty = function(_, m) -- (by level: what the 27th's log shows around Lv15-25)
                local d = m.lvl - lvl
                return d >= 1 and 5 or d == 0 and 4 or d >= -2 and 3 or d >= -5 and 2 or d >= -7 and 1 or 0
            end,
        }
    end
    H.pairPicked = { one(1, jobA, lvlA, 1), one(2, jobB, lvlB, o.zone, o.up) }
    return H.pairPicked[1]
end

local function takes(b)
    local out = {}
    for l = 1, 40 do
        if H.soloFit(b, { lvl = l }) ~= nil then
            out[#out + 1] = l
        end
    end
    return (out[1] or '-') .. '-' .. (out[#out] or '-')
end

check(takes(two(BLM, 24, MNK, 24)) == '17-23', 'BLM24 and MNK24: up to decent challenge (it stood by Lv21-24 for 19 min)', takes(two(BLM, 24, MNK, 24)))
check(takes(two(BLM, 24, RDM, 24)) == '17-21', 'two mages: easy prey at most', takes(two(BLM, 24, RDM, 24)))
check(takes(two(WAR, 24, WHM, 20)) == '17-19', 'WAR24 and WHM20: by the lower one, and exp for the higher', takes(two(WAR, 24, WHM, 20)))
check(takes(two(WHM, 20, WAR, 24)) == '17-19', '... whoever leads')
check(H.soloFit(two(WAR, 20, MNK, 20), { lvl = 19 }) < H.soloFit(two(WAR, 20, MNK, 20), { lvl = 16 }), 'the best exp first')
check(takes(two(WAR, 20, MNK, 20, { up = false })) == '13-17', 'the other one down: as a bot alone, easy prey', takes(two(WAR, 20, MNK, 20, { up = false })))
H.pairPicked = nil
check(hunt:find('H.pairPicked = #members == 1 and { leader, members[1] } or nil', 1, true) ~= nil and
    hunt:find('state[id].questPick, H.pairPicked = nil, nil', 1, true) ~= nil, 'their first camp is chosen by it, and only theirs')
check(hunt:find('if size == 2 then\n        return H.soloFit(probe, mob)', 1, true) ~= nil, 'a camp for two fits what two pull')
do
    local pa, pb = two(WAR, 20, MNK, 20), H.pairPicked[2]
    H.pairPicked = nil
    local far = { getID = pb.getID, isAlive = pb.isAlive, getMainLvl = pb.getMainLvl, getZoneID = function() return 9 end }
    local G = setmetatable({ P = { partyBots = function() return H.testParty end } }, { __index = _G })
    local fn = assert((loadstring or load)('local H = ...\n' .. hunt:sub(a, b), '=solo2'))
    setfenv(fn, G)
    local H2 = {}
    fn(H2)
    H.testParty = { pa, pb }
    check(H2.pairOf(pa) ~= nil and H2.soloFit(pa, { lvl = 19 }) == 0, 'at camp: the bot and its one companion')
    H.testParty = { pa, far }
    check(H2.pairOf(pa) == nil and H2.soloFit(pa, { lvl = 19 }) == nil, '... in another area: alone')
    H.testParty = { pa, pb, pb }
    check(H2.pairOf(pa) == nil, 'three: not two')
end

-- no hunting alone from Lv15 while it seeks a party
check(H.soloBlocked(bot(WAR, 15, 3), { seek = { since = 0 } }) == true, 'Lv15 seeking: no solo hunt')
check(H.soloBlocked(bot(WAR, 14, 3), { seek = { since = 0 } }) == false, 'Lv14 seeking: it may hunt alone meanwhile')
check(H.soloBlocked(bot(WAR, 30, 3), {}) == false, 'not seeking (it gave up looking): it may hunt alone')
check(H.soloBlocked(bot(BST, 30, 3), { seek = { since = 0 } }) == false, 'a Beastmaster still hunts alone')

print(string.format('%d passed, %d failed', passed, failed))
if failed > 0 then
    os.exit(1)
end
