-- (2026-12-19) the 13:41 session: the camp table drew its spots from every zone at once (Jugner 25 parties, Buburimu
-- 21, Valkurm 20 for 10 each; the Lv20+ zones empty), and quest groups took in bots looking for an exp party.
--  * bots_hunt_camps.lua H.zoneWeights: each zone's share for a level, as partyArea draws it (full zones: 0)
--  * bots_camps.lua C.byZone: the table's spots share their zone's weight; C.anyZone draws with it
--  * bots_hunt_parties.lua: quest and mission groups take in no bot looking for a party
--  * bots_hunt_pull.lua handOff: the new leader keeps the party's start and its kind
-- (2026-12-19, the 14:56 session: no more least-crowded full zone; a zone with no camp for a level is no room for it)
--   luajit test_bots_zone_share.lua <server root>
local root = assert(arg[1], 'usage: test_bots_zone_share.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n')
    end
end

local function read(name)
    local f = assert(io.open(root .. '/modules/custom/lua/' .. name, 'rb'))
    local s = f:read('*a'):gsub('\r\n', '\n')
    f:close()
    return s
end

local HT = dofile(root .. '/modules/custom/tests/bots_hunt_text.lua')
local hunt, campsSrc = HT.text(root), read('bots_camps.lua')
check(HT.compiles(root), 'the hunting parts compile')
check((loadstring or load)(campsSrc, '=bots_camps.lua') ~= nil, 'bots_camps.lua compiles')

-- H.zoneWeights, from the camps part
local a = assert(hunt:find('\nlocal function areaRows(', 1, true))
local _, b = assert(hunt:find('\nfunction H%.zoneWeights%(.-\n        return H%.prefer%(zoneId, other%(zoneId%), lvl%)[^\n]*\n    end\nend\n', a))
local H = { SPREAD_NEAR = 2, prefer = function(_, w) return w end } -- (prefer: nobody picking)
local count, noCamp = {}, {}
H.noCamp = function(z) return noCamp[z] == true end
local AREAS = {
    { 15, 19, 103, 45 }, { 15, 19, 118, 25 }, { 15, 19, 104, 6 },
    { 20, 27, 126, 50 }, { 20, 27, 120, 8 }, { 20, 27, 110, 6 },
}
H.zoneCap = function(z, lvl)
    local cap = 4
    for _, a in ipairs(AREAS) do
        if a[3] == z and a[4] >= 25 and lvl >= a[1] - 2 and lvl <= a[2] + 2 then
            cap = 10
        end
    end
    return cap
end -- (2026-12-19: the old rule here; the real caps: below)
local chunk = assert((loadstring or load)('local H, PARTY_AREAS, ZONE_FULL_BIG, ZONE_FULL_SMALL, partiesIn = ...\n' ..
    hunt:sub(a, b), '=zoneWeights'))
chunk(H, AREAS, 10, 4, function(z) return count[z] or 0 end)
check(type(H.partyArea) == 'function' and type(H.zoneWeights) == 'function', 'partyArea and zoneWeights are there')

local w = H.zoneWeights(22)
check(w(126) == 50 and w(120) == 8 and w(110) == 6, 'Lv22: its band at full weight', w(126))
check(w(103) == H.OTHER_W, 'Valkurm (no Lv22 row): a small share', w(103))
count[103] = 2
check(math.abs(H.zoneWeights(22)(103) - H.OTHER_W / 2) < 1e-9, '... cut down as it fills')
count[103] = 20
check(H.zoneWeights(22)(103) == 0, '... none once it holds ZONE_FULL_SMALL')
count[126] = 5
check(H.zoneWeights(22)(126) == 25, 'Qufim half full: half its weight')
count[126] = 10
check(H.zoneWeights(22)(126) == 0, 'Qufim full: none')
check(H.zoneWeights(22, 120)(120) == 0, 'the zone it leaves: none')
count = { [126] = 10, [120] = 4, [110] = 4 }
w = H.zoneWeights(22)
check(w(999) == 0, 'its band full: no unlisted zone either', w(999))
check(w(126) == 0 and w(120) == 0 and w(110) == 0, '... and none of its full zones (2026-12-19: no least crowded one)', w(126))
check(H.partyArea(22) == nil and H.partyArea(22, nil, {}) == nil, 'partyArea: every zone full, no zone')
-- (2026-12-31) ... but a quest group takes the least crowded one, not without end
H.pickQuest = true
count = { [126] = 12, [120] = 4, [110] = 5 }
check(H.partyArea(22) == 120, 'a quest group, every zone full: the least crowded one', H.partyArea(22))
check(H.partyArea(22, nil, { [120] = true }) == 126, '... then the next', H.partyArea(22, nil, { [120] = true }))
count = { [126] = 15, [120] = 6, [110] = 6 }
check(H.partyArea(22) == nil, '... none half as full again', H.partyArea(22))
count = { [126] = 15, [120] = 5, [110] = 6 }
check(H.partyArea(22) == 120, '... the last place in it counts itself', H.partyArea(22))
H.pickQuest = nil
count = { [126] = 10, [120] = 4, [110] = 4 }

-- (2026-12-19) a zone with no camp for the level: out of the draw, and the unlisted zones get no share through it
count, noCamp = { [126] = 10, [120] = 4 }, { [110] = true }
w = H.zoneWeights(22)
check(w(110) == 0, 'a zone with no camp for it: no share', w(110))
check(w(999) == 0, '... and it is no room for the unlisted zones either', w(999))
noCamp = {}
check(H.zoneWeights(22)(110) == 6 and H.zoneWeights(22)(999) > 0, 'the mark gone: its share back')

-- partyArea still draws as before
count = { [103] = 10 }
local seen = {}
for _ = 1, 200 do
    seen[H.partyArea(16)] = true
end
check(not seen[103] and seen[118] and seen[104], 'partyArea: a full Valkurm left out')

-- C.byZone
local C = assert((loadstring or load)(campsSrc, '=bots_camps.lua'))()
count = {}
local function e(zone, wt) return { camp = { zone = zone }, w = wt } end
local list = { e(103, 2), e(103, 2), e(103, 2), e(103, 2), e(103, 4), e(126, 2), e(120, 1), e(120, 3) }
local out = C.byZone(H, list, 22, nil)
local per = {}
for _, x in ipairs(out) do
    per[x.camp.zone] = (per[x.camp.zone] or 0) + x.w
end
check(math.abs(per[126] - 50) < 1e-9 and math.abs(per[120] - 8) < 1e-9, 'each zone weighs its share, not its number of spots', per[126])
check(math.abs(per[103] - H.OTHER_W) < 1e-9, 'Valkurm with 5 spots: still only its small share', per[103])
check(math.abs(out[#out].w / out[#out - 1].w - 3) < 1e-9, 'inside a zone the spots keep their own weights')
count[103] = 4
local z103 = false
for _, x in ipairs(C.byZone(H, { e(103, 2), e(126, 2) }, 22, nil)) do
    z103 = z103 or x.camp.zone == 103
end
check(not z103, 'a full zone: its spots are left out')
check(#C.byZone({}, { e(103, 2) }, 22, nil) == 1, 'without H.zoneWeights: the list as it is')
check(campsSrc:find('local list = C.choices(H, nil, huntLvl, size, levels, nil, avoid)\n    list = C.byZone(H, list, huntLvl, avoid)', 1, true) ~= nil,
    'anyZone draws with the zone shares')

-- quest and mission groups, and the hand-over
check(hunt:find('local short = lh.questGroup or lh.mission', 1, true) ~= nil and
    hunt:find('and not (short and state[b:getID()].seek) then', 1, true) ~= nil, 'topUp: a quest or mission group takes in no seeker')
check(hunt:find('st.quest or st.bf or st.errand or st.trip or st.seek) and weaponOn(b)', 1, true) ~= nil, 'questHelpers: no seeker')
check(hunt:find('startedAt = h.startedAt, questGroup = h.questGroup, mission = h.mission,', 1, true) ~= nil,
    'handOff: the new leader keeps the start and the kind')

-- (2026-12-19, the 14:56 session) the no-camp mark, the zone caps and H.bandFull, on the real code
do
    local m1 = assert(hunt:find('\nH.NO_CAMP_FOR = ', 1, true))
    local _, m2 = assert(hunt:find('\nH.zoneCap = zoneCap\n', m1, true))
    local r1 = assert(hunt:find('\nH.ROOM_EVERY, H.ROOM_WAIT = ', 1, true))
    local _, r2 = assert(hunt:find('\n    return full, n, zones\nend\n', r1, true))
    local H2, t, crowd = { SPREAD_NEAR = 2, zoneCapsData = false }, 1000, {}
    local areas = { { 13, 14, 103, 50 }, { 10, 14, 102, 7 }, { 15, 19, 147, 2 } }
    local f = assert((loadstring or load)('local H, PARTY_AREAS, ZONE_FULL_BIG, ZONE_FULL_SMALL, partiesIn, now = ...\n' ..
        hunt:sub(m1, m2) .. hunt:sub(r1, r2), '=noCamp'))
    f(H2, areas, 10, 4, function(z) return crowd[z] or 0 end, function() return t end)
    check(H2.zoneCap(103, 14) == 10 and H2.zoneCap(102, 14) == 4 and H2.zoneCap(999, 14) == 4, 'zoneCap: 10 for a main camp, 4 else')
    check(not H2.noCamp(147, 14), 'no mark: a camp may be there')
    crowd = { [103] = 10, [102] = 4 }
    check(H2.bandFull(14, t) == false, 'Lv14: Beadeaux (Lv15-19 row) empty: room', H2.bandFull(14, t))
    H2.markNoCamp(147, 14, t)
    check(H2.noCamp(147, 14, t) and not H2.noCamp(147, 15, t), 'marked for its level only')
    check(H2.bandFull(14, t) == true, 'no camp for Lv14 in Beadeaux: the band is full (the cache cleared by the mark)')
    t = t + H2.NO_CAMP_FOR + H2.ROOM_EVERY + 1
    check(not H2.noCamp(147, 14, t) and H2.bandFull(14, t) == false, 'the mark wears off after NO_CAMP_FOR')
end
check(hunt:find('            H.markNoCamp(zoneId, huntLvl)\n        end', 1, true) ~= nil, 'partyCamp marks a zone it found no camp in')
check(hunt:find('if not tried[main] and partiesIn(main) < zoneCap(main, huntLvl) and not H.noCamp(main, huntLvl) and not H.tooStrongFor(main, huntLvl, size) then', 1, true) ~= nil,
    'partyCamp: its usual zone only while it has room')
check(hunt:find('row[2] = (least and row[5] <= least + 1e-9) and row[6] or 0', 1, true) == nil, 'no least-crowded fallback any more')

-- (2026-12-19) the caps from our spawn data (bots_zone_caps_data.lua, gen_bots_zone_caps.py)
do
    local f = assert(io.open(root .. '/modules/custom/lua/bots_zone_caps_data.lua', 'rb'))
    local src = f:read('*a')
    f:close()
    local caps = assert((loadstring or load)(src, '=bots_zone_caps_data'))()
    check(type(caps) == 'table' and #caps[103] == 66, 'the caps file: Lv10 to Lv75 for each zone', caps[103] and #caps[103])
    local function at(z, lvl) return caps[z][lvl - 9] end
    check(at(103, 16) >= 10 and at(118, 18) >= 10, 'Valkurm Lv16, Buburimu Lv18: 10+ parties', at(103, 16))
    check(at(119, 14) > 4 and at(110, 22) > 4, 'Meriphataud Lv14, Rolanberry Lv22: more than the old 4', at(110, 22))
    check(at(192, 12) == 0 and at(120, 18) == 0, 'no camp: Inner Horutoto at Lv12, Sauromugue at Lv18', at(120, 18))
    check(at(126, 21) == 0 and at(126, 26) >= 10, 'Qufim: none at Lv21, 10+ at Lv26', at(126, 26))
    check(at(102, 10) >= 15 and at(102, 13) <= 2, 'La Theine: 15+ at Lv10 (wide and sparse), little at Lv13 (its monsters too weak)', at(102, 10))
    local all = true
    for _, byLvl in pairs(caps) do
        for _, c in ipairs(byLvl) do
            all = all and c >= 0 and c <= 30 and c % 1 == 0
        end
    end
    check(all, 'every cap a whole number, 0 to 30')

    -- zoneCap reads it, by the party's level; a zone it does not hold: the old rule
    local m1 = assert(hunt:find('\nH.NO_CAMP_FOR = ', 1, true))
    local _, m2 = assert(hunt:find('\nH.zoneCap = zoneCap\n', m1, true))
    local H3 = { SPREAD_NEAR = 2, zoneCapsData = caps }
    assert((loadstring or load)('local H, PARTY_AREAS, ZONE_FULL_BIG, ZONE_FULL_SMALL, partiesIn, now = ...\n' .. hunt:sub(m1, m2), '=zoneCap'))(
        H3, { { 20, 27, 9999, 50 } }, 10, 4, function() return 0 end, function() return 0 end)
    check(H3.zoneCap(103, 16) == at(103, 16) and H3.zoneCap(126, 21) == 0, 'zoneCap: the file, at the party level')
    check(H3.zoneCap(103, 5) == at(103, 10) and H3.zoneCap(103, 90) == at(103, 75), 'zoneCap: out of Lv10-75, the nearest')
    check(H3.zoneCap(9999, 22) == 10 and H3.zoneCap(9998, 22) == 4, 'zoneCap: a zone not in the file, the old rule')
end
check(hunt:find("local full = H.zoneCap(a[3], lvl)", 1, true) ~= nil and hunt:find("if full <= 0 then\n            return\n        end", 1, true) ~= nil,
    'areaRows: each zone its own cap, a row with none left out')
check(hunt:find("local cap = H.zoneCap(a[3], lvl)", 1, true) ~= nil, 'bandFull: each zone its own cap')
check(hunt:find("local n, cap = partiesIn(zoneId), H.zoneCap(zoneId, lvl)", 1, true) ~= nil, 'zoneWeights: an unlisted zone, its own cap')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
