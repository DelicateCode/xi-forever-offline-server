-- (2026-12-16) bots_hunt.lua: a party about to give its camp up looks farther out for a pull first (H.PULL_FAR).
-- The 20:35 session: monsters respawn anywhere in their area (130-240 yalms wide), out of the 45-60 yalms a party
-- looked, and 219 camps were given up for "nothing to pull here". Meli: "Yes, pull farther".
--   luajit test_bots_pull_far.lua <server root>
local root = assert(arg[1], 'usage: test_bots_pull_far.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, detail ~= nil and ('  -- ' .. tostring(detail)) or '', '\n')
    end
end

local f = assert(io.open(root .. '/modules/custom/lua/bots_hunt.lua', 'rb'))
local hunt = f:read('*a'):gsub('\r\n', '\n')
f:close()
check((loadstring or load)(hunt, '=bots_hunt.lua') ~= nil, 'bots_hunt.lua compiles (60 upvalues, 200 locals)')

-- the scan and the move use it
check(hunt:find('local others = H.farCamps(bot, h, party)\n    if others then\n        reach = H.PULL_FAR', 1, true) ~= nil,
    'the pull scan looks PULL_FAR out when the far look is on')
check(hunt:find('not (others and H.inOtherCamp(mp, dc, others))', 1, true) ~= nil,
    'and leaves the monsters of another party\'s hunting circle alone')
local farAt = hunt:find('elseif h.empty >= 6 and H.farLook(bot, h, party) then', 1, true)
local moveAt = hunt:find('\n    elseif h.empty >= 6 then\n        h.empty, h.waitSaid = 0, nil', 1, true)
local waitAt = hunt:find('if h.empty >= 6 and (waits or watches) then', 1, true)
check(farAt ~= nil and moveAt ~= nil and waitAt ~= nil and waitAt < farAt and farAt < moveAt,
    'the far look comes after the waits and before a new camp')
check(hunt:find('h.empty, h.waitSaid = 3, nil -- (3 more looks, PULL_FAR out)', 1, true) ~= nil, 'it gives 3 more looks that far')

-- the helpers
local a = assert(hunt:find('\n-- (2026-12-16) the far look before a party gives its camp up', 1, true))
local _, b = assert(hunt:find('\nfunction H%.inOtherCamp%(.-\nend\n', a))
local H, said = {}, {}
local camps = {}
local function d2(p, q)
    local dx, dz = p.x - q.x, p.z - q.z
    return dx * dx + dz * dz
end
local chunk = assert((loadstring or load)('local H, d2, CAMP_RADIUS, campsIn, print = ...\n' .. hunt:sub(a, b), '=far'))
chunk(H, d2, 45, function() return camps end, function(s) said[#said + 1] = s end)
check(H.PULL_FAR == 90, 'PULL_FAR is 90 yalms', H.PULL_FAR)

local bot = { getName = function() return 'Belley' end, getZoneID = function() return 103 end }
local camp = { x = 0, z = 0 }
local h = { camp = camp, empty = 6 }
local six = { 1, 2, 3, 4, 5, 6 }
check(H.farLook(bot, h, six) == true, 'a party about to move looks farther first')
check(said[1] and said[1]:find('looks farther out for a pull (up to 90 yalms)', 1, true) ~= nil, 'and says so', said[1])
check(H.farLook(bot, h, six) == false, 'once per camp: then it moves')
check(H.farLook(bot, { camp = camp }, { 1 }) == false, 'a bot alone: no far look')
local h2 = { camp = { x = 5, z = 5 }, far = camp }
check(H.farLook(bot, h2, six) == true, 'a new camp: a new far look')

-- the scan's switch
check(H.farCamps(bot, { camp = camp, far = camp, empty = 3 }, six) ~= nil, 'far look on after 3 quiet looks at this camp')
check(H.farCamps(bot, { camp = camp, far = camp, empty = 2 }, six) == nil, 'not right after a pull (fewer than 3 quiet looks)')
check(H.farCamps(bot, { camp = camp, empty = 5 }, six) == nil, 'not before the far look was called')
check(H.farCamps(bot, { camp = camp, far = camp, empty = 4 }, { 1 }) == nil, 'not for a bot alone')
local other = { x = 100, z = 0 }
camps = { camp, other }
local list = H.farCamps(bot, { camp = camp, far = camp, empty = 3 }, six)
check(list and #list == 1 and list[1] == other, 'its own camp is not an "other" camp')

-- another party's circle
local function at(x) return { x = x, z = 0 } end
check(H.inOtherCamp(at(70), 70 * 70, { other }) == true, 'a monster 30 yalms from another camp, 70 from ours: theirs')
check(H.inOtherCamp(at(50), 50 * 50, { other }) == false, 'one 50 yalms from both (outside their 45): free')
check(H.inOtherCamp(at(-80), 80 * 80, { other }) == false, 'one on the far side: free')
check(H.inOtherCamp(at(20), 20 * 20, { at(60) }) == false, 'in both circles, nearer to ours: ours')

print(string.format('%d passed, %d failed', passed, failed))
if failed > 0 then
    os.exit(1)
end
