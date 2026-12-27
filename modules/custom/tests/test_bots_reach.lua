-- (2026-12-19) a party's hunting reach at its camp (bots_hunt_camps.lua H.campReach): wider where its monsters are
-- sparse, never into another party's circle, CAMP_RADIUS while a dangerous roamer is near; the pull scan uses it
-- (bots_hunt_think.lua), nearby monsters first.
--   luajit test_bots_reach.lua <server root>
local root = assert(arg[1], 'usage: test_bots_reach.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n')
    end
end

local HT = dofile(root .. '/modules/custom/tests/bots_hunt_text.lua')
local hunt = HT.text(root)
check(HT.compiles(root), 'the hunting parts compile')

local a = assert(hunt:find('\nfunction H.inOtherCamp(', 1, true))
local _, b = assert(hunt:find('\n    return r\nend\n', a, true))
local H, said, danger = { PULL_FAR = 90 }, {}, nil
local mobs, others = {}, {}
local function mob(x, z, fits)
    return { getSpawnPos = function() return { x = x, y = 0, z = z } end, fits = fits }
end
local chunk = assert((loadstring or load)(
    'local H, CAMP_RADIUS, mobsOf, d2, isEnemy, partyFit, print = ...\n' .. hunt:sub(a, b), '=campReach'))
chunk(H, 45, function() return mobs end,
    function(p, q) return (p.x - q.x) ^ 2 + ((p.y or 0) - (q.y or 0)) ^ 2 + (p.z - q.z) ^ 2 end,
    function() return true end,
    function(_, m) return m.fits and 0 or nil end,
    function(s) said[#said + 1] = s end)
H.otherCamps = function() return others end
H.farDanger = function() return danger end

local camp = { x = 0, y = 0, z = 0 }
local bot = { getName = function() return 'Leader' end, getZone = function() return {} end }
local party = { 1, 2, 3, 4, 5, 6 }
local function reach(t)
    local h = { camp = camp }
    return H.campReach(bot, h, party, {}, 20, nil, t or 0), h
end

-- dense: 5 fitting monsters within 45
mobs = { mob(10, 0, true), mob(20, 0, true), mob(30, 0, true), mob(0, 30, true), mob(0, 40, true), mob(80, 0, true) }
check(reach() == 45, 'dense: the usual 45 yalms', reach())
-- the crab camp: 4 close, the rest farther out
mobs = { mob(10, 0, true), mob(20, 0, true), mob(0, 20, true), mob(0, 25, true), mob(70, 0, true), mob(0, 72, true) }
check(reach() == 75, 'four near, the 5th at 70: out to 75', reach())
check(said[#said]:find('hunts out to 75 yalms', 1, true) ~= nil and said[#said]:find('4 of its monsters spawn within 45', 1, true) ~= nil,
    'it says so, with why', said[#said])
-- monsters that do not fit do not count
mobs = { mob(10, 0, true), mob(20, 0, false), mob(30, 0, false), mob(0, 30, false), mob(0, 40, false) }
check(reach() == 90, 'too few that fit: PULL_FAR', reach())
-- another party's circle: its monsters are theirs
mobs = { mob(10, 0, true), mob(20, 0, true), mob(0, 20, true), mob(0, 25, true), mob(60, 0, true), mob(0, 85, true) }
others = { { x = 90, y = 0, z = 0 } }
check(reach() == 90, 'the one nearer another camp is not counted: out to 90', reach())
H.reachOf[others[1]] = 20
check(reach() == 60, 'that camp hunts only 20 out: the monster at 60 is ours again', reach())
others = {}
-- a dangerous roamer near: no wider reach
danger = { getName = function() return 'Forest_Tiger' end, getMainLvl = function() return 25 end }
check(reach() == 45 and said[#said - 0] ~= nil, 'a tiger near: 45', reach())
danger = nil
-- small parties and no probe: 45
check(H.campReach(bot, { camp = camp }, { 1, 2 }, {}, 20, nil, 0) == 45, 'two bots: 45')
-- looked at again every REACH_EVERY s, and for a new camp
mobs = { mob(10, 0, true), mob(20, 0, true), mob(0, 20, true), mob(0, 25, true), mob(70, 0, true) }
local r1, h = reach(0)
mobs = { mob(10, 0, true), mob(20, 0, true), mob(0, 20, true), mob(0, 25, true), mob(0, 30, true) }
check(H.campReach(bot, h, party, {}, 20, nil, 10) == r1, 'kept for REACH_EVERY s')
check(H.campReach(bot, h, party, {}, 20, nil, H.REACH_EVERY + 1) == 45, 'looked at again after it')
check(H.reachOf[camp] == 45, 'other parties see it (H.reachOf)')

-- the pull scan
check(hunt:find('local wide = sizeProbe and H.campReach(bot, h, party, sizeProbe, lvl, levels, t) or CAMP_RADIUS', 1, true) ~= nil,
    'the pull scan asks the reach')
check(hunt:find('others = others or H.otherCamps(bot, h)', 1, true) ~= nil, '... and keeps out of other camps then')
check(hunt:find('return not a.far -- (2026-12-19: within CAMP_RADIUS first, then the wider reach)', 1, true) ~= nil, 'nearby monsters first')
check(hunt:find('local reach = (math.max(CAMP_RADIUS, h.reach or 0) + 10) ^ 2', 1, true) ~= nil, 'the respawn wait looks as far')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
