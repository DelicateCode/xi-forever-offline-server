-- (2026-12-27) the camp leash of a bot party's melee (bots_hunt_fight.lua fightTurn): a member does not run after a monster
-- far from the camp that is on someone else, but it does go to one that never moves (a worm).
--   luajit test_bots_leash.lua <server root>
local root = assert(arg[1], 'usage: test_bots_leash.lua <server root>')
local passed, failed = 0, 0
local function check(ok, label)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        io.write('FAIL: ', label, '\n')
    end
end

local HT = dofile(root .. '/modules/custom/tests/bots_hunt_text.lua')
local hunt = HT.text(root)
check(HT.compiles(root), 'the hunting parts compile')
local function cut(from, to)
    local a = assert(hunt:find(from, 1, true), from)
    local b = assert(hunt:find(to, a, true), to)
    return hunt:sub(a, b - 1)
end

local followed, stopped, moving
local env = setmetatable({
    H = {}, MELEE_STOP = 1.5, now = os.time,
    LEASH = assert(tonumber(hunt:match('\nlocal LEASH%s*=%s*(%d+)'))),
    d2 = function(a, b) return (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 end,
    xi = { bots = { attackTurn = function() end } },
    BotFollow = function(_, t) followed = t end,
    BotStop = function() stopped = true end,
    BotIsMoving = function() return moving end,
}, { __index = _G })
local chunk = cut('function H.neverMoves(', 'local function fightTurn(') .. cut('local function fightTurn(', '    -- the server only lets a character swing at')
local turn = setfenv(assert(loadstring(chunk .. '\nend\nreturn fightTurn')), env)()

local bot = { getID = function() return 1 end, getPartySize = function() return 6 end, getPartyLeader = function() return nil end, getPos = function() return { x = 0, y = 0, z = 0 } end }
local mate = { getID = function() return 2 end }
local function mob(x, base, speed, on)
    return { getID = function() return 9 end, getPos = function() return { x = x, y = 0, z = 0 } end,
             getTarget = function() return on end, getBaseSpeed = function() return base end, getSpeed = function() return speed end }
end

local function goes(target, h)
    followed, stopped, moving = nil, false, false
    h = h or {}
    h.camp = { x = 0, y = 0, z = 0 }
    turn(bot, h, target)
    return followed == target
end

check(goes(mob(43, 0, 0, mate)), 'a worm 43 yalms out, on someone else: it goes there')
check(goes(mob(53, 0, 0, nil)), '... on nobody too')
check(not goes(mob(43, 40, 40, mate)), 'a monster that walks, 43 yalms out, on someone else: it holds the camp')
check(not goes(mob(43, 40, 0, mate)), '... also while it is bound (speed 0 now, not for good)')
check(goes(mob(43, 40, 40, bot)), '... but fights it when it is on itself')
check(goes(mob(20, 40, 40, mate)), 'a monster 20 yalms from the camp: it goes, as before')
local odd = mob(43, 40, 40, mate)
odd.getBaseSpeed = nil
check(not goes(odd), 'no base speed to read: the leash holds')

-- the puller, the monster just touched: run home with it, or stay (bots_hunt_think.lua)
local think = cut("            if h.pullPhase == 'out' and not untouched then", "            if h.pullPhase == 'back' then")
local function touched(target)
    local h = { pullPhase = 'out', camp = { x = 0, y = 0, z = 0 } }
    env.PULL_IN = 12
    setfenv(assert(loadstring('local h, target, untouched, t = ...\n' .. think)), env)(h, target, false, 100)
    return h.pullPhase
end

check(touched(mob(43, 0, 0, bot)) == nil, 'a worm pulled 43 yalms out: the puller stays there (the pull is over, the party comes)')
check(touched(mob(43, 40, 40, bot)) == 'back', 'a monster that walks: the puller runs home with it, as before')
check(touched(mob(43, 40, 0, bot)) == 'back', '... also one bound for a moment')
check(touched(mob(8, 40, 40, bot)) == nil, '... at camp already: the pull is over')

-- no dragging a worm away from its kin
local asked = false
env.senses, env.DANGER_EVERY = { probe = function() asked = true; error('asked') end }, 5
setfenv(assert(loadstring(cut('function H.chainWatch(', '-- (2026-12-05, 20:37: a bot'))), env)()
check(env.H.chainWatch(bot, {}, {}, mob(43, 0, 0, bot), 100) == false and not asked, 'a worm is not dragged away from a linking one')
pcall(env.H.chainWatch, bot, {}, {}, mob(43, 40, 40, bot), 100)
check(asked, '... a monster that walks: looked at, as before')

print(string.format('%d passed, %d failed', passed, failed))
if failed > 0 then
    os.exit(1)
end
