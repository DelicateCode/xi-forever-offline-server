-- What the ready-made Rule Sets (squad_default_sets.lua, made from the Gambits editor's Stock sets) do where a player saw them
-- do something else than they say. Both the party and the alliance sets.
--   luajit test_squad_stock_basics.lua <server folder>
local SERVER = assert(arg[1], 'usage: test_squad_stock_basics.lua <server folder>')
local passed, failed = 0, 0
local function check(ok, label)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        print(string.format('FAIL: %s', label))
    end
end

local function read(path)
    local f = assert(io.open(string.format('%s/%s', SERVER, path), 'rb'))
    local text = f:read('*a'):gsub('\r\n', '\n')
    f:close()
    return text
end

local data = assert(loadfile(string.format('%s/modules/custom/lua/squad_default_sets.lua', SERVER)))()

-- every condition of a rule: { name, value, of = subject }
local function conditions(rule)
    local out = {}
    for _, cond in ipairs(rule.conds or { rule.cond, rule.cond2 }) do
        out[#out + 1] = cond
    end

    return out
end

local function has(rule, name)
    for _, cond in ipairs(conditions(rule)) do
        if cond[1] == name then
            return cond
        end
    end

    return nil
end

local function find(set, kind, name)
    for _, rule in ipairs(set.rules) do
        if rule.action[1] == kind and (name == nil or rule.action[2] == name) then
            return rule
        end
    end

    return nil
end

-- the attack spells of the Blue Mage set at a level, in their order
local ATTACKS = { DISSEVERMENT = 72, HYSTERIC_BARRAGE = 69, FRENETIC_RIP = 63, JET_STREAM = 38, UPPERCUT = 38, SCREWDRIVER = 26, BLUDGEON = 18,
                  HEAD_BUTT = 12, BATTLE_DANCE = 12, POWER_ATTACK = 4, SPROUT_SMACK = 4 }
local function attacksAt(set, level)
    local out = {}
    for _, rule in ipairs(set.rules) do
        local below = has(rule, 'LVL_LT')
        if
            rule.action[1] == 'spell' and
            ATTACKS[rule.action[2]] ~= nil and
            rule.turn == nil and
            level >= (rule.level or 1) and
            (below == nil or level < below[2])
        then
            out[#out + 1] = rule.action[2]
        end
    end

    return table.concat(out, ' ')
end

for kind, sets in pairs({ party = data.sets, alliance = data.alliance }) do
    check(has(find(sets.BLM, 'nuke'), 'NOT_SC_AVAILABLE') == nil, string.format('%s: the Black Mage nukes also after somebody\'s weapon skill', kind))
    for _, rule in ipairs(sets.COR.rules) do
        if rule.action[2] == 'DOUBLE_UP' and has(rule, 'ROLL_BELOW') then
            check(has(rule, 'ROLL_NOT_LUCKY') ~= nil, string.format('%s: the Corsair stops on the lucky number', kind))
        end
    end

    check(find(sets.BST, 'pet', 'CALL').ooc == true, string.format('%s: the Beastmaster calls its pet before the fight', kind))
    check(find(sets.DRG, 'pet', 'CALL').ooc == true, string.format('%s: the Dragoon calls its wyvern before the fight', kind))
    check(find(sets.SMN, 'pact', 'HASTEGA').target == 'PARTY', string.format('%s: Hastega for any party member without Haste', kind))
    check(attacksAt(sets.BLU, 75) == 'DISSEVERMENT HYSTERIC_BARRAGE', string.format('%s: the Blue Mage at 75: %s', kind, attacksAt(sets.BLU, 75)))
    check(attacksAt(sets.BLU, 70) == 'HYSTERIC_BARRAGE FRENETIC_RIP', string.format('%s: ... at 70: %s', kind, attacksAt(sets.BLU, 70)))
    check(attacksAt(sets.BLU, 65) == 'FRENETIC_RIP JET_STREAM', string.format('%s: ... at 65: %s', kind, attacksAt(sets.BLU, 65)))
    check(attacksAt(sets.BLU, 50) == 'JET_STREAM UPPERCUT', string.format('%s: ... at 50: %s', kind, attacksAt(sets.BLU, 50)))
end

-- the spells of those rules are among the ones a Blue Mage sets by itself, before the weaker attack spells
for _, path in ipairs({ 'modules/custom/lua/bots_party.lua', 'modules/custom/lua/squad.lua' }) do
    local list = read(path):match('BLUE_PREFER = (%b{})') or ''
    for name, level in pairs(ATTACKS) do
        local at, weaker = list:find(string.format("'%s'", name), 1, true), list:find("'JET_STREAM'", 1, true) or 0
        check(at ~= nil and (level <= 38 or at < weaker), string.format('%s sets %s', path, name))
    end
end

print(string.format('squad_stock_basics: %d passed, %d failed', passed, failed))
os.exit(failed == 0 and 0 or 1)
