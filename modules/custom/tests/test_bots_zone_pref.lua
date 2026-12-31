-- (2026-12-19) a party's zone draw leans by who picks it (bots_hunt_camps.lua H.prefer / H.zonePref / H.partyCampFor:
-- home nation fading by Lv30, a taste of its own, close by, its last hunts there), and a party's exp an hour from the
-- server's own reckoning (H.onExp / H.hookExp / H.noteExpLoss / H.expRate / H.rememberHunt).
--   luajit test_bots_zone_pref.lua <server root>
local root = assert(arg[1], 'usage: test_bots_zone_pref.lua <server root>')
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

local a = assert(hunt:find('\nH.PREF_POW, H.HOME_BONUS', 1, true))
local _, b = assert(hunt:find('\n    return rate, ratio\nend\n', a, true))
local H, state, T = {}, {}, 1000
_G.xi = { settings = { map = { EXP_LOSS_LEVEL = 31 } } }
assert((loadstring or load)('local H, state, now = ...\n' .. hunt:sub(a, b), '=prefs'))(H, state, function() return T end)

-- taste: its own, the same every time, in range
local t1, t2 = H.taste('Ayame', 103), H.taste('Ayame', 103)
check(t1 == t2 and t1 >= 0.7 and t1 <= 1.4, 'taste: the same every time, 0.7 to 1.4', t1)
local lo, hi = 9, 0
for z = 100, 200 do
    local v = H.taste('Ayame', z)
    lo, hi = math.min(lo, v), math.max(hi, v)
end
check(lo < 0.8 and hi > 1.3, 'taste: likes some zones, not others', lo .. '/' .. hi)
check(H.taste('Ayame', 103) ~= H.taste('Kurami', 103), 'taste: each bot its own')

-- home nation: strong low, gone by HOME_GONE
local sandy = { name = 'X', nation = 0, here = 230 }
local f12 = H.zonePref(sandy, 102, 12) / H.taste('X', 102)
local f21 = H.zonePref(sandy, 102, 21) / H.taste('X', 102)
local f30 = H.zonePref(sandy, 102, 30) / H.taste('X', 102)
check(math.abs(f12 - 2) < 1e-9, 'home nation at Lv12: x2', f12)
check(f21 > 1.4 and f21 < 1.6, '... half of it at Lv21', f21)
check(math.abs(f30 - 1) < 1e-9, '... none at Lv30 (Jeuno)', f30)
check(math.abs(H.zonePref({ name = 'X', nation = 1 }, 102, 12) - H.taste('X', 102)) < 1e-9, 'a Bastok bot: no home lean in La Theine')
local _, why = H.zonePref(sandy, 102, 12)
check(why[1] == 'home nation', 'it says why', why[1])
check(math.abs(H.zonePref({ name = 'X', nation = 1, here = 103 }, 103, 20) - H.taste('X', 103) * 1.3) < 1e-9, 'close by: x1.3')

-- memory
local p = { name = 'X', nation = 2, mem = { [104] = { f = 1.4, untilT = T + 10 }, [109] = { f = 0.5, untilT = T - 1 } } }
check(math.abs(H.zonePref(p, 104, 20) - H.taste('X', 104) * 1.4) < 1e-9, 'good exp there last time: x1.4')
check(math.abs(H.zonePref(p, 109, 20) - H.taste('X', 109)) < 1e-9, 'a memory that ran out: nothing')

-- prefer: nobody picking, nothing changes; full zones stay full
check(H.prefer(103, 45, 17) == 45, 'no picker: the plain weight')
H.pickFor = { name = 'X', nation = 1 }
check(H.prefer(103, 0, 17) == 0, 'a full zone stays out')
local w45, w6 = H.prefer(103, 45, 17) / H.taste('X', 103), H.prefer(104, 6, 17) / H.taste('X', 104)
check(math.abs(w45 / w6 - (45 / 6) ^ 0.75) < 1e-9, 'big camps still lead, the small ones come up more (power 0.75)', w45 / w6)
H.pickFor = nil

-- partyCampFor: the picker only around the draw, even when it fails
local seen
H.pickerOf = function(bot) return { name = bot.name, nation = 0 } end
H.partyCamp = function(...) seen = H.pickFor; return 103, { x = 1 }, 0.5, 2 end
local z, camp, ch, n = H.partyCampFor({ name = 'Leader', getID = function() return 1 end }, 17, 6)
check(z == 103 and camp.x == 1 and ch == 0.5 and n == 2 and seen and seen.name == 'Leader' and H.pickFor == nil,
    'partyCampFor: the draw sees who picks, the answers pass through')
H.partyCamp = function() error('boom') end
check(not pcall(H.partyCampFor, { name = 'L', getID = function() return 2 end }, 17, 6) and H.pickFor == nil, '... cleared after an error too')

-- exp: each bot's share to its leader's hunt, a fall's loss off it
local function bot(id, lvl, leader, lost)
    return { getID = function() return id end, getMainLvl = function() return lvl end,
             getPartyLeader = function() return leader end, getCharVar = function() return lost or 0 end }
end
local L = bot(1, 40)
state[1] = { hunt = { leaderOf = true, startedAt = T - 3600 } }
state[2] = { hunt = { phase = 'member' } }
H.onExp(L, { exp = 200 })
H.onExp(bot(2, 40, L), { exp = 180 })
H.onExp(bot(3, 40, L), { exp = 999 }) -- (not hunting: nothing)
H.onExp(bot(2, 40, L), { exp = 0 })
check(state[1].hunt.expSum == 380, 'onExp: the members\' exp adds up on the leader', state[1].hunt.expSum)
H.noteExpLoss(bot(2, 40, L, 300), state[2])
H.noteExpLoss(bot(2, 25, L, 300), state[2]) -- (under EXP_LOSS_LEVEL: no loss)
check(state[1].hunt.expLoss == 300, 'a fall at Lv31+ takes its loss off', state[1].hunt.expLoss)
check(math.abs(H.expRate(state[1].hunt, 2, T) - 40) < 1e-9, 'expRate: net exp an hour each', H.expRate(state[1].hunt, 2, T))
check(H.expRate({ startedAt = T - 60, expSum = 99 }, 2, T) == nil, 'too short to tell: nil')

-- the exp hook wraps the server's reckoning once, and passes its answer on
xi.experiencePoints = { calculate = function() return { exp = 77 } end }
state[1].hunt.expSum = 0
H.hookExp()
local w1 = xi.experiencePoints.calculate
H.hookExp()
check(xi.experiencePoints.calculate == w1, 'hooked once')
check(xi.experiencePoints.calculate(L, {}, {}).exp == 77 and state[1].hunt.expSum == 77, 'the answer passes on, the exp is counted')

-- rememberHunt: learns the usual, then remembers good and poor zones
H.expUsual = {}
local party = { bot(11, 20), bot(12, 20) }
state[11], state[12] = {}, {}
local function huntWith(rate, zone)
    return { zone = zone, startedAt = T - 3600, expSum = rate * 2 }
end
for _ = 1, 3 do
    H.rememberHunt(huntWith(1000, 104), party, T, 20)
end
check(state[11].zoneMem == nil, 'nothing remembered before the usual is known')
local r, ratio = H.rememberHunt(huntWith(1500, 109), party, T, 20)
check(r == 1500 and ratio and ratio > 1.4 and state[11].zoneMem[109].f == H.MEM_GOOD and state[12].zoneMem[109], 'good exp: every member remembers', ratio)
H.rememberHunt(huntWith(300, 110), party, T, 20)
check(state[11].zoneMem[110] and state[11].zoneMem[110].f == H.MEM_BAD, 'poor exp: remembered as poor')
check(H.rememberHunt({ zone = 1, startedAt = T - 3600, questGroup = true, expSum = 9e9 }, party, T, 20) == nil, 'quest groups teach nothing')
check(H.rememberHunt({ zone = 1, startedAt = T - 600, expSum = 9e9 }, party, T, 20) == nil, 'nor hunts under 20 minutes')

-- the call sites
local _, nFor = hunt:gsub('H%.partyCampFor[%(,]', '')
local _, nPlain = hunt:gsub('[^%w]H%.partyCamp%(', '')
check(nFor >= 6 and nPlain == 1, 'every party zone choice goes through partyCampFor', nFor .. '/' .. nPlain)
check(hunt:find("H.prefWhy(leader, zoneId, huntLvl)", 1, true) ~= nil, 'the heads-for line says why')
check(hunt:find("expSum = h.expSum, expLoss = h.expLoss,", 1, true) ~= nil, 'handOff keeps the exp')
check(hunt:find("pcall(H.noteExpLoss, bot, st)", 1, true) ~= nil, 'a fall counts its exp loss')
check(hunt:find("ws[i] = H.prefer(row[1], row[2], lvl)", 1, true) ~= nil, 'partyArea draws with the leanings')
check(hunt:find("return H.prefer(zoneId, other(zoneId), lvl)", 1, true) ~= nil, 'zoneWeights too (the camp table)')
check(hunt:find("exp an hour each%s", 1, true) ~= nil, 'the end line says the exp an hour')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
