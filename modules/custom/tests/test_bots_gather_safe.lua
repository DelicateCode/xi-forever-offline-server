-- Gathering points checked for the monsters around them (bots_hunt.lua H.nodeRisk). Meli (2026-12-11): "Gatherers
-- shouldn't be able to go in a zone if monsters are too high level compared to their range, that's why they die. Before
-- going to gather, the bot should check if they can survive at the nodes and cross reference the monsters levels spawns
-- around it."
local root = arg and arg[1] or '.'
local passed, failed = 0, 0
local function check(ok, label)
    if ok then passed = passed + 1 else failed = failed + 1; print('FAIL: ' .. label) end
end

local f = assert(io.open(root .. '/modules/custom/lua/bots_hunt.lua', 'r'))
local hunt = f:read('*a')
f:close()
local a = hunt:find('H.NODE_ROAM = 15', 1, true)
local b = hunt:find('\n-- (2026-12-11) from SOLO_STOP', a, true)
assert(a and b, 'nodeRisk not found')
local H = {}
local senses = {
    aggroesOn = function(m, lvl) return m.aggro and m.lv > lvl - 4 end,
    noticeRange = function(i) return i.r end,
    info = function(m) return { r = m.aggro and (m.magicOnly and 0 or 15) or 0, aggressive = m.aggro, detects = m.magic and 0x20 or 0x02, magic = 20 } end,
}
local mobs = {}
local function mobsOf() return mobs end
local function isEnemy() return true end
local function d2(p, q) return (p.x - q.x) ^ 2 + (p.z - q.z) ^ 2 end
assert((loadstring or load)('local H, senses, mobsOf, isEnemy, d2 = ...\n' .. hunt:sub(a, b), '=node'))(H, senses, mobsOf, isEnemy, d2)

local function mob(name, lv, x, alive, aggro)
    return { lv = lv, aggro = aggro ~= false, getName = function() return name end, getMainLvl = function() return lv end,
             isAlive = function() return alive ~= false end, getPos = function() return { x = x, y = 0, z = 0 } end,
             getSpawnPos = function() return { x = x, y = 0, z = 0 } end }
end
local zone, node = {}, { x = 0, y = 0, z = 0 }

mobs = { mob('Seeker_Bats', 25, 20) }
check(H.nodeRisk(zone, node, 16) ~= nil, 'a Lv16 miner, a Lv25 bat 20 yalms off: unsafe')
check(H.nodeRisk(zone, node, 30) == nil, '... a Lv30 one: the bat checks too weak, safe')
mobs = { mob('Seeker_Bats', 25, 80) }
check(H.nodeRisk(zone, node, 16) == nil, 'the bat 80 yalms off (beyond notice + roaming): safe')
mobs = { mob('Seeker_Bats', 25, 25, false) }
check(H.nodeRisk(zone, node, 16) ~= nil, 'a dead bat whose spawn is 25 yalms off: unsafe (it comes back)')
mobs = { mob('Mandragora', 25, 10, true, false) }
check(H.nodeRisk(zone, node, 16) == nil, 'not aggressive: safe')
mobs = { mob('Veteran_Quadav', 14, 10), mob('Veteran_Quadav', 14, 20), mob('Veteran_Quadav', 15, 25) }
check(H.nodeRisk(zone, node, 17) ~= nil, 'three Lv14-15 Quadav for a Lv17: a gang, unsafe')
mobs = { mob('Veteran_Quadav', 14, 10), mob('Veteran_Quadav', 15, 25) }
check(H.nodeRisk(zone, node, 17) == nil, 'two of them: safe (it fights back)')
mobs = { mob('Goblin_Thug', 17, 10) }
check(H.nodeRisk(zone, node, 17) ~= nil, 'one at its own level (even match): unsafe')

-- (evening fix) spells and roamers: the Poltergeist that came to a Black Mage casting Fire
local polter = mob('Poltergeist', 19, 30)
polter.magic, polter.magicOnly = true, true
mobs = { polter }
check(H.nodeRisk(zone, node, 13) == nil, 'a monster that notices only spells, 30 yalms off: a Warrior is safe')
check(H.nodeRisk(zone, node, 13, { caster = true }) ~= nil, '... a Black Mage (it fights back with spells): unsafe')
mobs = { mob('Poltergeist', 19, 45) }
check(H.nodeRisk(zone, node, 13) == nil, 'a roamer up and about 45 yalms off: fine when choosing')
check(H.nodeRisk(zone, node, 13, { watch = true }) ~= nil, '... the watch at its point: it leaves before it comes')

print(string.format('%d passed, %d failed', passed, failed))
if failed > 0 then
    os.exit(1)
end
