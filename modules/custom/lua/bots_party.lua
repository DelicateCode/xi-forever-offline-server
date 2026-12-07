-----------------------------------
-- FFXI Offline: bot players - playing their job in a party (step 4.3). Used by bots.lua and bots_hunt.lua.
--
-- A bot uses the same job profiles as your squad mates (squad.lua: the gambit lists for each job and level,
-- main job + sub job, including your own Gambits sheet rules), read through xi.squad.profileFor. Each line is
-- "target / condition / action": cure a party member under 75% HP, Protect whoever lacks it, Provoke when the
-- monster is not on the tank, Berserk when it is not up, Dia on the target, and so on. The bot checks them in
-- order (about every 2 seconds) and does the first one that fits, through the same packets a player sends
-- (spells it really knows, its MP, its job abilities). Weapon skills and skillchains stay with the fight brain.
-- (2026-11-28) Job abilities follow their own recast, spells that only go on their caster are cast on the bot, and the
-- targets know Ranged, lowest HP first and a Rule Set's include / exclude roles, as the squad mates' engine does.
-- Mages that do not melee (WHM, BLM, SMN, BRD) stay behind you instead of running to the monster.
-----------------------------------
local P = {}

local CHECK_EVERY = 2      -- seconds between two decisions
local CAST_WAIT   = 5      -- seconds after a spell before the next action
local JA_WAIT     = 2
local JA_RECAST   = 60     -- seconds before a job ability the server refused is tried again (or any, without a recast id)
local JA_RETRY    = 5      -- (2026-11-28) seconds after a use before its recast is looked at (it starts when the ability goes)
local RANGE       = 20     -- yalms: party members it helps

local NO_MELEE = { [3] = true, [4] = true, [10] = true, [15] = true } -- WHM, BLM, BRD, SMN
local TANKS = { [1] = true, [7] = true, [13] = true }                 -- WAR, PLD, NIN
local CASTERS = { [3] = true, [4] = true, [5] = true, [10] = true, [15] = true, [16] = true }

local profiles = {}        -- ['job:lvl:sub:sublvl'] = gambit list
local families             -- [family id] = { spell ids, best last }

local function now()
    return os.time()
end

local function dist2(a, b)
    local pa, pb = a:getPos(), b:getPos()
    return (pa.x - pb.x) ^ 2 + (pa.z - pb.z) ^ 2
end

function P.available()
    return xi.squad ~= nil and type(xi.squad.profileFor) == 'function' and ai ~= nil and ai.c ~= nil
end

-----------------------------------
-- (2026-11-27, the user: "when they're in your party they're just like a squad mate ... when you recruit one you can
-- customize it") Settings for a bot player while it is in your party, as a squad mate's card has them: its party role
-- (tank / melee / mage / ranged, the same SQUAD_ROLE the squad mates' engine reads: J.inRole) and its fighting range
-- (melee / mid 15 / far 20 yalms). Set from the Squads menu's Bots tab or !bots set. In memory only, like the Rule Set
-- (below): gone when the bot leaves the party of the player who set it, or at a server restart; it then plays as before.
-----------------------------------
local opts = {}  -- [bot id] = { owner = char id, role = 0-4, range = 0-3 }
P.ROLE_NAMES  = { [0] = 'auto', 'tank', 'melee', 'mage', 'ranged' }
P.RANGE_NAMES = { [0] = 'job', 'melee', 'mid', 'far' }
local STAND_OFF = { [2] = 15, [3] = 20 }

local inPartyOf -- (defined below, with the Rule Sets)

local function optsOf(bot)
    local o = opts[bot:getID()]
    if o and not inPartyOf(bot, o.owner) then
        opts[bot:getID()] = nil
        pcall(function()
            bot:setLocalVar('SQUAD_ROLE', 0)
        end)
        return nil
    end

    return o
end

function P.stayBack(bot)
    local o = optsOf(bot)
    if o and o.range == 1 then
        return false
    elseif o and STAND_OFF[o.range] then
        return true
    end

    return NO_MELEE[bot:getMainJob()] == true
end

-- yalms from the monster a bot set to mid or far range keeps (nil: its job's way)
function P.standOff(bot)
    local o = optsOf(bot)
    return o and STAND_OFF[o.range] or nil
end

-----------------------------------
-- (2026-11-30, Discord SprinklesAK B15: "bots I play with regularly should come back with the same Rule Set") what you
-- gave a bot is also saved on your character, per bot: [BotRS]<bot id> = set number * 100 + the bot's main job,
-- [BotOpt]<bot id> = role * 10 + range + 1 (0: nothing saved). When the bot plays in your party again (rejoins, after a
-- restart) it comes back, once per time it joins. "!bots gambit <Name> off" and auto/job settings forget them.
-----------------------------------
local restored = {} -- [bot id] = owner char id it was restored for (until it leaves that party)

local function remember(player, bot, key, value)
    pcall(function()
        player:setCharVar(key .. bot:getID(), value)
    end)
end

local function savedOpts(player, bot)
    local o = opts[bot:getID()]
    if o and o.owner == player:getID() and (o.role ~= 0 or o.range ~= 0) then
        remember(player, bot, '[BotOpt]', o.role * 10 + o.range + 1)
    else
        remember(player, bot, '[BotOpt]', 0)
    end
end

-- key 'role' (0-4) or 'range' (0-3); returns ok, text
function P.setOpt(player, bot, key, value)
    if not inPartyOf(bot, player:getID()) then
        return false, bot:getName() .. ' is not in your party.'
    end

    local names = key == 'role' and P.ROLE_NAMES or (key == 'range' and P.RANGE_NAMES) or nil
    if not names or names[value] == nil then
        return false, 'Usage: !bots set <Name> role auto|tank|melee|mage|ranged   or   !bots set <Name> range job|melee|mid|far'
    end

    local o = opts[bot:getID()]
    if not o or o.owner ~= player:getID() then
        o = { owner = player:getID(), role = 0, range = 0 }
        opts[bot:getID()] = o
    end

    o[key] = value
    if key == 'role' then
        pcall(function()
            bot:setLocalVar('SQUAD_ROLE', value)
        end)
    end
    savedOpts(player, bot)

    local what = key == 'role' and (value == 0 and 'its role by its job' or ('the ' .. names[value] .. ' role'))
        or (value == 0 and 'the range its job likes' or (names[value] .. ' range'))
    return true, string.format('%s takes %s while it is in your party.', bot:getName(), what)
end

-- role, range (0 = not set)
function P.optOf(bot)
    local o = optsOf(bot)
    return o and o.role or 0, o and o.range or 0
end

-- what a party member counts as: an explicit role (bots and squad mates, SQUAD_ROLE), else its main job
local function roleOf(m)
    local ok, r = pcall(function()
        return m:getLocalVar('SQUAD_ROLE')
    end)
    return (ok and tonumber(r)) or 0
end

-----------------------------------
-- (2026-11-27, the user) A Rule Set for a bot player while it is in your party: the Squads menu's Bots tab, or
-- !bots gambit <Name> <set number|off>. Any Rule Set of the bot's main job (the ones the Gambits editor makes for squad
-- mates). It lasts while the bot is in the party of the player who chose it and keeps the same main job; then the bot
-- is back on its job rules. Never saved: it is gone after a server restart too. The rules a bot cannot use at its level
-- are left out (as for squad mates); conditions a bot cannot judge make that rule never fire (see one() above).
-----------------------------------
local temp = {} -- [bot id] = { owner = char id, num, job, key, list, name }

local function rulesetsMod()
    local ok, R = pcall(require, 'modules/custom/lua/squad_rulesets')
    return (ok and type(R) == 'table') and R or nil
end

inPartyOf = function(bot, ownerId)
    local ok, party = pcall(function()
        return bot:getParty()
    end)
    if ok and type(party) == 'table' then
        for _, m in pairs(party) do
            if m:getID() == ownerId then
                return true
            end
        end
    end

    return false
end

local function buildFromSet(bot, set)
    local R = rulesetsMod()
    if not R or type(xi.squad) ~= 'table' or type(xi.squad.profileFromRules) ~= 'function' then
        return nil
    end

    local m = { job = bot:getMainJob(), level = bot:getMainLvl(), subJob = bot:getSubJob() or 0, subLevel = bot:getSubLvl() or 0,
                owner = bot }
    local ok, usable = pcall(R.usableRules, set, m)
    if not ok or type(usable) ~= 'table' or #usable == 0 then
        return nil
    end

    local list = xi.squad.profileFromRules(bot:getMainLvl(), usable)
    return #list > 0 and list or nil
end

-- the gambit list of the Rule Set chosen for this bot, or nil (none, or no longer valid: then it is dropped)
local function tempProfile(bot)
    local t = temp[bot:getID()]
    if not t then
        return nil
    end

    if bot:getMainJob() ~= t.job or not inPartyOf(bot, t.owner) then
        temp[bot:getID()] = nil
        return nil
    end

    local key = string.format('%d:%d:%d', bot:getMainLvl(), bot:getSubJob(), bot:getSubLvl())
    if t.key ~= key then
        t.key, t.list = key, buildFromSet(bot, t.set)
    end

    return t.list
end

-- (bots.lua, every think while it has no real player to follow) the Rule Set and the settings end with the party
function P.dropIfLeft(bot)
    local mark = restored[bot:getID()]
    if mark and not inPartyOf(bot, mark) then
        restored[bot:getID()] = nil      -- (2026-11-30) it left that party: restored again when it next joins
    end
    optsOf(bot)
    local t = temp[bot:getID()]
    if t and not inPartyOf(bot, t.owner) then
        temp[bot:getID()] = nil
    end
end

-- player chooses set number num (nil = off) for bot; returns ok, text
function P.setTemp(player, bot, num)
    if not inPartyOf(bot, player:getID()) then
        return false, bot:getName() .. ' is not in your party.'
    end

    if num == nil then
        temp[bot:getID()] = nil
        remember(player, bot, '[BotRS]', 0)
        return true, bot:getName() .. ' is back on its own job rules.'
    end

    local R = rulesetsMod()
    if not R then
        return false, 'Rule Sets are not available on this server.'
    end

    local set = R.load().byNum[num]
    local jobName = R.jobName(bot:getMainJob())
    if not set then
        return false, 'There is no Rule Set ' .. num .. '.'
    elseif set.job ~= jobName then
        return false, string.format('Rule Set %d is for %s; %s is a %s.', num, tostring(set.job), bot:getName(), jobName)
    end

    temp[bot:getID()] = { owner = player:getID(), num = num, job = bot:getMainJob(), set = set, name = set.name }
    if tempProfile(bot) == nil then
        temp[bot:getID()] = nil
        return false, string.format('%s can use none of the rules of Rule Set %d at level %d.', bot:getName(), num, bot:getMainLvl())
    end
    remember(player, bot, '[BotRS]', num * 100 + bot:getMainJob())

    local text = string.format('%s uses Rule Set %d (%s) while it is in your party.', bot:getName(), num, tostring(set.name))
    -- (2026-11-30, Discord SprinklesAK) say which rules a bot cannot use, instead of leaving them silently unused
    local ok, missed = pcall(P.unjudged, set, R.condList)
    if ok and #missed > 0 then
        local parts = {}
        for i, m in ipairs(missed) do
            if i > 5 then
                parts[#parts + 1] = '...'
                break
            end

            parts[#parts + 1] = string.format('%d (%s)', m.rule, m.cond)
        end

        text = text .. ' Bots cannot judge some conditions, so these rules never fire: ' .. table.concat(parts, ', ') .. '.'
    end

    return true, text
end

-- (bots.lua, while the bot plays with its real player) bring back what that player saved for it, once per joining.
-- Returns the text told to the player, or nil.
function P.restore(bot, player)
    local id = bot:getID()
    if restored[id] == player:getID() then
        return nil
    end
    restored[id] = player:getID()
    local said = {}
    local okOpt, packed = pcall(function()
        return player:getCharVar('[BotOpt]' .. id)
    end)
    packed = okOpt and tonumber(packed) or 0
    local o = opts[id]
    if packed > 0 and not (o and o.owner == player:getID()) then
        local v = packed - 1
        local role, range = math.floor(v / 10), v % 10
        if P.ROLE_NAMES[role] ~= nil and P.RANGE_NAMES[range] ~= nil then
            opts[id] = { owner = player:getID(), role = role, range = range }
            pcall(function()
                bot:setLocalVar('SQUAD_ROLE', role)
            end)
            if role ~= 0 then
                said[#said + 1] = 'the ' .. P.ROLE_NAMES[role] .. ' role'
            end
            if range ~= 0 then
                said[#said + 1] = P.RANGE_NAMES[range] .. ' range'
            end
        end
    end
    local okRs, rs = pcall(function()
        return player:getCharVar('[BotRS]' .. id)
    end)
    rs = okRs and tonumber(rs) or 0
    local t = temp[id]
    if rs > 0 and not (t and t.owner == player:getID()) then
        local num, job = math.floor(rs / 100), rs % 100
        local R = rulesetsMod()
        local set = R and R.load().byNum[num]
        -- only for the job it was chosen for, and only while that Rule Set still exists for that job
        if set and job == bot:getMainJob() and set.job == R.jobName(job) then
            temp[id] = { owner = player:getID(), num = num, job = job, set = set, name = set.name }
            if tempProfile(bot) ~= nil then
                said[#said + 1] = string.format('Rule Set %d (%s)', num, tostring(set.name))
            else
                temp[id] = nil
            end
        end
    end
    if #said > 0 then
        local text = string.format('%s is back on %s, as you set it last time. (!bots gambit %s off / !bots set to change it)',
            bot:getName(), table.concat(said, ', '), bot:getName())
        pcall(function()
            player:printToPlayer('[Bots] ' .. text, (xi.msg and xi.msg.channel and xi.msg.channel.SYSTEM_3) or 29)
        end)
        return text
    end
    return nil
end

-- the set chosen for bot now: number, name (or nil)
function P.tempOf(bot)
    local t = temp[bot:getID()]
    if t and tempProfile(bot) ~= nil then
        return t.num, t.name
    end

    return nil
end

-- every Rule Set for a job name ('WHM'): { { num, name }, ... }
function P.setsFor(jobName)
    local R = rulesetsMod()
    local out = {}
    if R then
        for _, set in ipairs(R.load().list) do
            if set.job == jobName then
                out[#out + 1] = { num = set.num, name = set.name }
            end
        end
    end

    table.sort(out, function(a, b)
        return a.num < b.num
    end)
    return out
end

local function profileOf(bot)
    local chosen = tempProfile(bot)
    if chosen then
        return chosen
    end

    local key = string.format('%d:%d:%d:%d', bot:getMainJob(), bot:getMainLvl(), bot:getSubJob(), bot:getSubLvl())
    if not profiles[key] then
        local ok, list = pcall(xi.squad.profileFor, bot:getMainJob(), bot:getMainLvl(), bot:getSubJob(), bot:getSubLvl())
        profiles[key] = (ok and type(list) == 'table') and list or {}
    end

    return profiles[key]
end

-- every spell of a family, lowest first (once)
local function familySpells(fam)
    if not families then
        families = {}
        for id = 1, 1023 do
            local ok, f = pcall(function()
                local s = GetSpell(id)
                return s and s:getSpellFamily() or nil
            end)
            if ok and f and f ~= 0 then
                families[f] = families[f] or {}
                table.insert(families[f], id)
            end
        end
    end

    return families[fam] or {}
end

local function mpCost(id)
    local ok, c = pcall(function()
        return GetSpell(id):getMPCost()
    end)
    return (ok and c) or 0
end

-- (2026-11-24, Mikoto: a healer bot stopped healing once level sync brought it down) knowing the spell is not enough:
-- its main or support job has to be high enough for it NOW. Synced down, it still knows Cure III and picked it every
-- time, the server refused it, and it never fell back to Cure II.
local function levelOk(bot, id)
    local ok, fit = pcall(function()
        local sp = GetSpell(id)
        if not sp then
            return true
        end

        local main = sp:getLevel(bot:getMainJob())
        if main ~= nil and main > 0 and main < 255 and main <= bot:getMainLvl() then
            return true
        end

        local subJob = bot:getSubJob()
        if subJob == nil or subJob == 0 then
            return false
        end

        local sub = sp:getLevel(subJob)
        return sub ~= nil and sub > 0 and sub < 255 and sub <= bot:getSubLvl()
    end)
    return not ok or fit
end

local function canCast(bot, id)
    return bot:hasSpell(id) and bot:getMP() >= mpCost(id) and levelOk(bot, id)
end

-----------------------------------
-- conditions
-----------------------------------
local function hasTop(entity, mob)
    if not mob then
        return false
    end

    local t = mob:getTarget()
    return t ~= nil and t:getID() == entity:getID()
end

local check -- forward

-- (2026-11-30, Discord SprinklesAK "Self: MP >= 50%" on a bot never fired) a condition with its own subject comes as
-- id + subject * ai.SUBJECT_STEP (squad.lua applyRules; 1 = the one acting, 2 = its enemy), as the squad engine reads it
-- (squad_cond_subject.h). Returns the plain id and who it is about (nil: an enemy subject with no enemy).
local function subjectOf(kind, who, ctx)
    local step = ai.SUBJECT_STEP or 0x1000
    if type(kind) ~= 'number' or kind < step then
        return kind, who, false
    end

    local subject = math.floor(kind / step)
    kind = kind % step
    if subject == 1 then
        return kind, ctx.self, true
    elseif subject == 2 then
        return kind, ctx.mob, true
    end

    return kind, who, true
end

local function one(c, who, ctx)
    local value = c[2] or 0
    local C = ai.c
    local kind, explicit
    kind, who, explicit = subjectOf(c[1], who, ctx)
    if who == nil then
        return false -- (about the enemy, and there is none)
    end

    -- MP checks on a line aimed at the monster ("nuke while I have MP") are about the caster, not the monster: a
    -- black mage's "MP 0% or more" was asked of the monster (no MP at all), so it never cast (2026-11-17).
    -- Not when the condition names its subject: "Self: MP" is the bot anyway, "Enemy: MP" means the monster.
    if not explicit and (kind == C.MPP_LT or kind == C.MPP_GTE) and ctx.self and ctx.mob and who == ctx.mob then
        who = ctx.self
    end
    if kind == C.ALWAYS then
        return true
    elseif kind == C.HPP_LT then
        return who:getHPP() < value
    elseif kind == C.HPP_GTE then
        return who:getHPP() >= value
    elseif kind == C.MPP_LT then
        return who:getMaxMP() > 0 and who:getMPP() < value
    elseif kind == C.MPP_GTE then
        return who:getMaxMP() > 0 and who:getMPP() >= value
    elseif kind == C.TP_LT then
        return who:getTP() < value
    elseif kind == C.TP_GTE then
        return who:getTP() >= value
    elseif kind == C.LVL_LT then
        return who:getMainLvl() < value
    elseif kind == C.LVL_GTE then
        return who:getMainLvl() >= value
    elseif kind == C.STATUS then
        return who:hasStatusEffect(value)
    elseif kind == C.NOT_STATUS then
        return not who:hasStatusEffect(value)
    elseif kind == C.HAS_TOP_ENMITY then
        return hasTop(who, ctx.mob)
    elseif kind == C.NOT_HAS_TOP_ENMITY then
        return ctx.mob ~= nil and not hasTop(who, ctx.mob)
    elseif kind == C.RANDOM then
        return math.random(100) <= value
    elseif kind == C.PT_HAS_TANK then
        return ctx.tank ~= nil
    elseif kind == C.NOT_PT_HAS_TANK then
        return ctx.tank == nil
    elseif kind == C.HP_MISSING then
        return (who:getMaxHP() - who:getHP()) >= value
    elseif C.STATUS_FLAG ~= nil and kind == C.STATUS_FLAG then
        return who:hasStatusEffectByFlag(value) -- (e.g. something Erase can remove)
    elseif C.IS_ECOSYSTEM ~= nil and kind == C.IS_ECOSYSTEM then
        return who.getEcosystem ~= nil and who:getEcosystem() == value
    elseif C.NOT_SC_AVAILABLE ~= nil and kind == C.NOT_SC_AVAILABLE then
        return true  -- (a bot can't see an open skillchain: treated as none, so a BLM's "nuke when no skillchain" works)
    -- (2026-11-30) conditions of the Gambits editor a bot can judge as the squad engine does (gambits_container.cpp CheckTrigger)
    elseif C.HAS_MP ~= nil and kind == C.HAS_MP then
        return who:getMaxMP() > 0
    elseif C.HAS_MP_MPP_LT ~= nil and kind == C.HAS_MP_MPP_LT then
        return who:getMaxMP() > 0 and who:getMPP() < value
    elseif C.HAS_MP_MPP_GTE ~= nil and kind == C.HAS_MP_MPP_GTE then
        return who:getMaxMP() > 0 and who:getMPP() >= value
    elseif C.MOD_LT ~= nil and kind == C.MOD_LT then
        return who:getMod(value % 65536) < math.floor(value / 65536) -- (mod id + number * 65536: Utsusemi shadows ...)
    elseif C.ERASABLE ~= nil and kind == C.ERASABLE then
        return xi.effectFlag ~= nil and xi.effectFlag.ERASABLE ~= nil and who:hasStatusEffectByFlag(xi.effectFlag.ERASABLE)
    elseif C.ENEMY_ECOSYSTEM ~= nil and kind == C.ENEMY_ECOSYSTEM then
        -- (as ENEMY_FAMILY in the engine: the rule's target when it is a monster, else the enemy the bot fights)
        local foe = (xi.objType ~= nil and who:getObjType() == xi.objType.MOB) and who or ctx.mob
        return foe ~= nil and foe.getEcosystem ~= nil and foe:getEcosystem() == value
    elseif C.NOT_ENEMY_ECOSYSTEM ~= nil and kind == C.NOT_ENEMY_ECOSYSTEM then
        -- (2026-12-06) the same enemy, of another ecosystem; no enemy = false, as in the engine
        local foe = (xi.objType ~= nil and who:getObjType() == xi.objType.MOB) and who or ctx.mob
        return foe ~= nil and foe.getEcosystem ~= nil and foe:getEcosystem() ~= value
    elseif C.WAKE ~= nil and kind == C.WAKE then
        return true -- (only a marker)
    elseif C.OUT_OF_COMBAT ~= nil and kind == C.OUT_OF_COMBAT then
        return not ctx.self:isEngaged() and (ctx.leader == nil or not ctx.leader:isEngaged())
    end

    return false -- (conditions a bot cannot judge: skipped; P.unjudged names them when a Rule Set is chosen)
end

-- (2026-11-30) the Rule Set conditions one() above cannot judge: a rule with one never fires for a bot
local JUDGED = { ALWAYS = true, HPP_LT = true, HPP_GTE = true, MPP_LT = true, MPP_GTE = true, TP_LT = true, TP_GTE = true,
                 LVL_LT = true, LVL_GTE = true, STATUS = true, NOT_STATUS = true, HAS_TOP_ENMITY = true, NOT_HAS_TOP_ENMITY = true,
                 RANDOM = true, PT_HAS_TANK = true, NOT_PT_HAS_TANK = true, HP_MISSING = true, STATUS_FLAG = true,
                 IS_ECOSYSTEM = true, NOT_SC_AVAILABLE = true, HAS_MP = true, HAS_MP_MPP_LT = true, HAS_MP_MPP_GTE = true,
                 MOD_LT = true, ERASABLE = true, ENEMY_ECOSYSTEM = true, WAKE = true, OUT_OF_COMBAT = true,
                 NOT_ENEMY_ECOSYSTEM = true }

-- set: a Rule Set (squad_rulesets.lua). Returns { { rule = n, cond = 'TIMER' }, ... } in rule order (empty: all judged)
function P.unjudged(set, condList)
    local out = {}
    for i, rule in ipairs(type(set) == 'table' and type(set.rules) == 'table' and set.rules or {}) do
        local conds = condList and condList(rule) or {}
        for _, cnd in ipairs(conds) do
            local name = type(cnd) == 'table' and cnd[1] or nil
            if type(name) == 'string' and not JUDGED[name] then
                out[#out + 1] = { rule = i, cond = name }
                break
            end
        end
    end

    return out
end

check = function(c, who, ctx)
    if type(c) ~= 'table' then
        return false
    end

    if c.logic ~= nil and c.conditions then -- ai.logic.OR(...)
        for _, sub in ipairs(c.conditions) do
            if check(sub, who, ctx) then
                return true
            end
        end

        return false
    end

    if type(c[1]) == 'table' then -- both(a, b)
        for _, sub in ipairs(c) do
            if not check(sub, who, ctx) then
                return false
            end
        end

        return true
    end

    return one(c, who, ctx)
end

-----------------------------------
-- targets and actions
-----------------------------------
-- (2026-11-28, Discord, SprinklesAK: "bots don't follow the gambits like squad mates") the roles as the squad engine counts
-- them (squad_jobs.lua J.inRole: an explicit party role decides, else the main job: Tank PLD/RUN, Ranged RNG/COR ...)
local okJobs, Jobs = pcall(require, 'modules/custom/lua/squad_jobs')
local ROLE_BIT = { 1, 2, 4, 8, 16 } -- tank, melee, caster, ranged, healer (squad_rulesets.lua R.ROLE_BITS; 16 since 2026-12-06)

local function inRole(m, role)
    if okJobs and type(Jobs) == 'table' and type(Jobs.inRole) == 'function' then
        local ok, yes = pcall(Jobs.inRole, m, role)
        if ok then
            return yes == true
        end
    end

    local own, job = roleOf(m), m:getMainJob() -- (without squad_jobs: the bots' own groups, as before)
    if own ~= 0 then
        return own == role
    end

    return (role == 1 and TANKS[job] == true) or (role == 2 and not CASTERS[job]) or (role == 3 and CASTERS[job] == true)
        or (role == 4 and (job == 11 or job == 17))
end

local function roleBits(m)
    local bits = 0
    for role = 1, #ROLE_BIT do
        if inRole(m, role) then
            bits = bits + ROLE_BIT[role]
        end
    end

    return bits
end

-- a Rule Set's include / exclude roles ride in the target's high bits (target | include << 8 | exclude << 12); (2026-12-06)
-- Healer included = bit 6, excluded = bit 7 (target ids stay below 64), as gambits_container.cpp AddGambit reads them
local function splitTarget(target)
    target = tonumber(target) or 0
    local low = target % 256
    local inc = math.floor(target / 256) % 16 + (math.floor(low / 64) % 2 == 1 and 16 or 0)
    local exc = math.floor(target / 4096) % 16 + (math.floor(low / 128) % 2 == 1 and 16 or 0)
    return low % 64, inc, exc
end

local function hasAnyBit(bits, mask)
    for _, b in ipairs(ROLE_BIT) do
        if mask % (b * 2) >= b and bits % (b * 2) >= b then
            return true
        end
    end

    return false
end

local candidates0 -- the members a plain target names (below)

local function candidates(bot, rawTarget, ctx)
    local target, include, exclude = splitTarget(rawTarget)
    local list = candidates0(bot, target, ctx)
    if include == 0 and exclude == 0 then
        return list
    end

    local out = {}
    for _, m in ipairs(list) do
        local bits = roleBits(m)
        if (include == 0 or hasAnyBit(bits, include)) and not hasAnyBit(bits, exclude) then
            out[#out + 1] = m
        end
    end

    return out
end

candidates0 = function(bot, target, ctx)
    local T = ai.t
    if target == T.SELF or target == T.TRIGGER_TARGET_ACTION_SELF then
        return { bot }
    elseif target == T.TARGET or target == T.TRIGGER_SELF_ACTION_TARGET then
        return ctx.mob and { ctx.mob } or {}
    elseif target == T.MASTER then
        return ctx.leader and { ctx.leader } or {}
    elseif target == T.TANK then
        return ctx.tank and { ctx.tank } or {}
    elseif target == T.TOP_ENMITY then
        local t = ctx.mob and ctx.mob:getTarget()
        return t and { t } or {}
    end

    -- (2026-11-28) PARTY_LOWEST_HPP is PARTY here (P.act tries the most hurt first anyway); RANGED as the squad engine has it
    local everyone = target == T.PARTY or target == T.PARTY_MULTI or (T.PARTY_LOWEST_HPP ~= nil and target == T.PARTY_LOWEST_HPP)
    local out = {}
    for _, m in ipairs(ctx.members) do
        if everyone or (target == T.MELEE and inRole(m, 2)) or (target == T.CASTER and inRole(m, 3))
            or (T.RANGED ~= nil and target == T.RANGED and inRole(m, 4)) then
            out[#out + 1] = m
        end
    end

    return out
end

-- elemental nukes, best tier first: for profile lines that say "the highest" or "the best against the target"
-- with no spell family (a black mage's nukes). A random element of the best tier the bot knows and has MP for.
local NUKE_ELEMENTS = { 'STONE', 'WATER', 'AERO', 'FIRE', 'BLIZZARD', 'THUNDER' }
local NUKE_TIERS = { '_IV', '_III', '_II', '' }
local function bestNuke(bot)
    for _, tier in ipairs(NUKE_TIERS) do
        local ok = {}
        for _, el in ipairs(NUKE_ELEMENTS) do
            local id = xi.magic.spell[el .. tier]
            if id and canCast(bot, id) then
                ok[#ok + 1] = id
            end
        end

        if #ok > 0 then
            return ok[math.random(1, #ok)]
        end
    end

    return nil
end

-- the recast id of a job ability (nil when unknown)
local recastIds = {}
local function abilityRecast(abilityId)
    if recastIds[abilityId] == nil then
        local ok, rid = pcall(function()
            local a = GetAbility(abilityId)
            return a and a:getRecastID() or nil
        end)
        recastIds[abilityId] = (ok and tonumber(rid)) or false
    end

    return recastIds[abilityId] or nil
end

-- does this spell go only on its caster? (squad.cpp SquadSpellOnCaster; an older xi_map: SquadSpellKind 'self', else no)
local casterOnly = {}
local function onCaster(spellId)
    if casterOnly[spellId] == nil then
        local yes = false
        if type(rawget(_G, 'SquadSpellOnCaster')) == 'function' then
            local ok, r = pcall(SquadSpellOnCaster, spellId)
            yes = ok and r == true
        elseif type(rawget(_G, 'SquadSpellKind')) == 'function' then
            local ok, r = pcall(SquadSpellKind, spellId)
            yes = ok and r == 'self'
        end

        casterOnly[spellId] = yes
    end

    return casterOnly[spellId]
end

local function doAction(bot, st, action, who)
    local R, S = ai.r, ai.s
    local id = bot:getID()
    if action[1] == R.MA then
        local spell
        if S.MB_ELEMENT ~= nil and action[2] == S.MB_ELEMENT then
            return false -- (magic bursts need the skillchain a bot can't see)
        elseif (action[2] == S.HIGHEST or (S.BEST_AGAINST_TARGET ~= nil and action[2] == S.BEST_AGAINST_TARGET))
            and (action[3] == nil or action[3] == 0 or (xi.magic.spellFamily and action[3] == xi.magic.spellFamily.NONE)
                or (S.BEST_AGAINST_TARGET ~= nil and action[2] == S.BEST_AGAINST_TARGET)) then
            spell = bestNuke(bot)
        elseif action[2] == S.SPECIFIC then
            spell = canCast(bot, action[3]) and action[3] or nil
        else
            local list = familySpells(action[3])
            for i = #list, 1, -1 do
                if canCast(bot, list[i]) then
                    spell = list[i]
                    break
                end
            end
        end

        if spell then
            -- (2026-11-28, SprinklesAK) a spell that only goes on its caster (Protectra, Shellra, Blink, Stoneskin, a song) is cast
            -- on the bot itself; aimed at the member the rule names, the server refused it and the lower rules waited for nothing
            if onCaster(spell) then
                who = bot
            end

            BotCast(id, spell, who)
            st.partyWait = now() + CAST_WAIT
            return true
        end
    elseif R.RATTACK ~= nil and action[1] == R.RATTACK then
        -- a ranged attack (RNG, COR, a thrower): only with a ranged weapon or throwing item on, and needs bots.cpp's
        -- BotShoot (server rebuild of 2026-11-17)
        if not BotShoot or not who or who == bot then
            return false
        end

        local okR, ranged = pcall(function()
            return bot:getEquipID(xi.slot.RANGED) ~= 0 or bot:getEquipID(xi.slot.AMMO) ~= 0
        end)
        if okR and ranged and BotShoot(id, who) then
            st.partyWait = now() + 4
            return true
        end
    elseif action[1] == R.JA and action[2] == S.SPECIFIC then
        -- (2026-11-28, SprinklesAK: "a bot uses an ability once a minute at most") the ability's own recast decides, as for a
        -- player: tried again as soon as its recast is over. One the server refused (no recast started: not learned, wrong
        -- target, too low) waits JA_RECAST, as every ability did before. Without a recast id: the old 60 s lock.
        local ja = action[3]
        st.jaUsed, st.jaTried = st.jaUsed or {}, st.jaTried or {}
        local recastId = abilityRecast(ja)
        if recastId ~= nil and xi.recast ~= nil and bot:hasRecast(xi.recast.ABILITY, recastId) then
            st.jaTried[ja] = nil -- (it went: its recast runs)
            return false
        end

        if now() < (st.jaUsed[ja] or 0) then
            return false
        end

        if st.jaTried[ja] then
            st.jaTried[ja] = nil
            st.jaUsed[ja] = now() + JA_RECAST -- (tried and no recast came: refused)
            return false
        end

        st.jaUsed[ja] = now() + (recastId ~= nil and JA_RETRY or JA_RECAST)
        st.jaTried[ja] = recastId ~= nil or nil
        BotAbility(id, ja, who)
        st.partyWait = now() + JA_WAIT
        return true
    end

    return false
end

-- "Spells from scrolls" (the launcher's option, squad_config.lua spell_scrolls; the same switch as for squad mates,
-- 2026-11-17): on = a bot gets the spells it learns below level 18 by itself, but the ones from 18 up it has to buy as
-- scrolls with its own gil (P.buyScrolls, in town), and a Blue Mage learns blue magic from 18 up from monsters it
-- defeats (P.hookBlue). Spells it already knows stay. Off = everything up to its level, as before.
local SCROLL_LEVEL = 18
local SCROLL_ITEM  = 4608   -- scroll item id = 4608 + spell id
local BLU          = 16
-- is there a scroll for this spell? (2026-11-19, Paturu: a level 9 white mage bot never cast Protectra) this used to ask
-- GetItemByID, which does not work from Lua on this server, so since 0.1.45 a bot learned no white/black magic, songs
-- or ninjutsu at all beyond what it already knew. SquadScrollSpell (squad.cpp) answers from the item table.
local function hasScroll(id)
    if SquadScrollSpell == nil then
        return true
    end

    local ok, found = pcall(SquadScrollSpell, SCROLL_ITEM + id)
    return ok and found ~= nil
end

local scrollsCache, scrollsAt = false, 0
function P.scrollsOn()
    if os.time() >= scrollsAt then
        scrollsAt = os.time() + 60
        local ok, on = pcall(function()
            return squadScrollsOn ~= nil and squadScrollsOn() or false
        end)
        scrollsCache = ok and on == true
    end

    return scrollsCache
end

xi.bots = xi.bots or {}
xi.bots.scrollsOn = P.scrollsOn

-- the level a job learns this spell at, or nil
local function learnLevel(sp, job)
    if not job or job == 0 then
        return nil
    end

    local l = sp:getLevel(job)
    if l and l > 0 and l < 255 then
        return l
    end

    return nil
end

-- the spells of its main and sub job up to their levels, as if it had bought the scrolls (once per job/level):
-- a bot that joined you straight from town only knew the few spells its field hunts had taught it, so a white mage
-- had no Protectra and a black mage could have no nuke at all (2026-11-17). White, black, songs, ninjutsu and
-- summoning (ids below 512), and blue magic (512-767) for a Blue Mage.
local learnedKey = {}
function P.learn(bot)
    local on = P.scrollsOn()
    local key = string.format('%d:%d:%d:%d:%s', bot:getMainJob(), bot:getMainLvl(), bot:getSubJob(), bot:getSubLvl(), tostring(on))
    if learnedKey[bot:getID()] == key then
        return
    end

    learnedKey[bot:getID()] = key
    local main, mlvl, sub, slvl = bot:getMainJob(), bot:getMainLvl(), bot:getSubJob(), bot:getSubLvl()
    local last = (main == BLU or sub == BLU) and 767 or 511
    for id = 1, last do
        local ok, need = pcall(function()
            local sp = GetSpell(id)
            if not sp then
                return false
            end

            -- (switch on) avatars other than Carbuncle come from their fights (bots_pets.lua), not by level
            if on and id >= 297 and id <= 307 then
                return false
            end

            -- a spell players learn comes on a scroll (item 4608 + id): one without is a monster's (Diaga II).
            -- Summons (288-310) and blue magic (512+) don't come on scrolls.
            if id < 288 or (id > 310 and id < 512) then
                if not hasScroll(id) then
                    return false
                end
            end

            local a, b = learnLevel(sp, main), learnLevel(sp, sub)
            return (a ~= nil and a <= mlvl and (not on or a < SCROLL_LEVEL))
                or (b ~= nil and b <= slvl and (not on or b < SCROLL_LEVEL))
        end)
        if ok and need and not bot:hasSpell(id) then
            pcall(function()
                bot:addSpell(id, { silentLog = true })
            end)
        end
    end
end

-- (2026-12-03, DelicateCode) a spell scroll in its bag (looted or bought): 'learn' = a spell of its main or sub job at
-- its level that it does not know yet, 'later' = one its job learns within SCROLL_LATER levels (kept), nil = of no
-- use to it: bots_craft.lua sells those like any loot. A bot learns its spells by itself (P.learn): all of them
-- with "Spells from scrolls" off, those below SCROLL_LEVEL with it on, so only a SCROLL_LEVEL+ spell with the switch
-- on is worth a scroll; any other scroll is of no use (it would know the spell anyway when it gets there)
local SCROLL_LATER = 10
function P.scrollUse(bot, itemId)
    local id = itemId - SCROLL_ITEM
    if id < 1 or id >= 512 or not P.scrollsOn() then
        return nil
    end

    local ok, use = pcall(function()
        local sp = GetSpell(id)
        if not sp or bot:hasSpell(id) then
            return nil
        end

        local a, b = learnLevel(sp, bot:getMainJob()), learnLevel(sp, bot:getSubJob())
        a = (a and a >= SCROLL_LEVEL) and a or nil -- (below that it learns the spell by itself)
        b = (b and b >= SCROLL_LEVEL) and b or nil
        local mlvl, slvl = bot:getMainLvl(), bot:getSubLvl()
        if (a and a <= mlvl) or (b and b <= slvl) then
            return 'learn'
        elseif (a and a <= mlvl + SCROLL_LATER) or (b and b <= slvl + SCROLL_LATER) then
            return 'later'
        end

        return nil
    end)
    return ok and use or nil
end

-- learns the spell of a scroll in its bag (the scroll is used up, as when a player uses it); true when it did
function P.learnScroll(bot, itemId)
    if P.scrollUse(bot, itemId) ~= 'learn' then
        return false
    end

    local ok, used = pcall(function()
        if bot:delItem(itemId, 1) == false then
            return false -- (the scroll was not there after all)
        end

        bot:addSpell(itemId - SCROLL_ITEM, { silentLog = true })
        return true
    end)
    return ok and used
end

xi.bots.scrollUse = P.scrollUse
xi.bots.learnScroll = P.learnScroll

-- (spells from scrolls) in town now and then: buys up to two scrolls it is missing (18+ for its jobs and levels,
-- lowest first) when it can spare the gil. Returns how many it learned.
function P.buyScrolls(bot)
    if not P.scrollsOn() then
        return 0
    end

    local main, mlvl, sub, slvl = bot:getMainJob(), bot:getMainLvl(), bot:getSubJob(), bot:getSubLvl()
    local want = {}
    for id = 1, 511 do
        pcall(function()
            local sp = GetSpell(id)
            if sp and not bot:hasSpell(id) then
                local a, b = learnLevel(sp, main), learnLevel(sp, sub)
                local lvl = (a and a >= SCROLL_LEVEL and a <= mlvl and a) or (b and b >= SCROLL_LEVEL and b <= slvl and b) or nil
                if lvl and hasScroll(id) then
                    want[#want + 1] = { id = id, lvl = lvl }
                end
            end
        end)
    end

    table.sort(want, function(x, y)
        return x.lvl < y.lvl
    end)

    local bought = 0
    for _, w in ipairs(want) do
        if bought >= 2 then
            break
        end

        local okP, price = pcall(function()
            return GetItemByID(SCROLL_ITEM + w.id):getBasePrice()
        end)
        price = (okP and tonumber(price) and price > 0) and price or (w.lvl * w.lvl * 15)
        price = math.floor(price * 1.5) -- (the auction house asks a bit more than the shop price)
        if bot:getGil() >= price * 2 then -- (keeps half its gil for gear and food)
            bot:delGil(price)
            bot:addSpell(w.id, { silentLog = true })
            bought = bought + 1
        end
    end

    return bought
end

-- A Blue Mage bot sets its blue magic the way a player does in the Set Spells menu (BotSetBlueSpells, bots.cpp):
-- the spells its job rules use first (heals, Cocoon, the physical damage spells), then the rest of what it knows,
-- strongest first, while it has the slots and points. Done again when its level, job or known spells change.
local BLUE_PREFER = { 'MAGIC_FRUIT', 'WILD_CARROT', 'HEALING_BREEZE', 'POLLEN', 'COCOON', 'METALLIC_BODY', 'JET_STREAM',
    'UPPERCUT', 'SCREWDRIVER', 'BLUDGEON', 'HEAD_BUTT', 'BATTLE_DANCE', 'POWER_ATTACK', 'SPROUT_SMACK', 'WILD_OATS' }
function P.setBlue(bot, st)
    if not BotSetBlueSpells or (bot:getMainJob() ~= BLU and bot:getSubJob() ~= BLU) or os.time() < (st.bluSetAt or 0) then
        return
    end

    st.bluSetAt = os.time() + 60
    local known = {}
    for id = 512, 767 do
        if bot:hasSpell(id) then
            known[#known + 1] = id
        end
    end

    local key = string.format('%d:%d:%d:%d:%d', bot:getMainJob(), bot:getMainLvl(), bot:getSubJob(), bot:getSubLvl(), #known)
    if st.bluSetKey == key then
        return
    end

    st.bluSetKey = key
    local order, seen = {}, {}
    for _, name in ipairs(BLUE_PREFER) do
        local id = xi.magic and xi.magic.spell and xi.magic.spell[name]
        if id and bot:hasSpell(id) and not seen[id] then
            order[#order + 1], seen[id] = id, true
        end
    end

    local rest = {}
    for _, id in ipairs(known) do
        if not seen[id] then
            local okL, l = pcall(function()
                return GetSpell(id):getLevel(BLU)
            end)
            l = (okL and tonumber(l)) or 255
            if l < 255 then
                rest[#rest + 1] = { id = id, l = l }
            end
        end
    end

    table.sort(rest, function(a, b)
        return a.l > b.l
    end)
    for _, r in ipairs(rest) do
        order[#order + 1] = r.id
    end

    pcall(BotSetBlueSpells, bot:getID(), order)
end

-- (spells from scrolls) a Blue Mage bot learns blue magic (18+) from what it defeats, 15% per spell, like a squad
-- Blue Mage. The listener is added again after each zone change (they do not follow the entity across areas).
function P.hookBlue(bot, st)
    if st.bluHookZone == bot:getZoneID() or not SquadBlueSpellsOf then
        return
    end

    st.bluHookZone = bot:getZoneID()
    bot:addListener('DEFEATED_MOB', 'BOT_BLU_LEARN', function(mob)
        if mob == nil or bot:getMainJob() ~= BLU or not P.scrollsOn() then
            return
        end

        for _, sp in ipairs(SquadBlueSpellsOf(mob) or {}) do
            if sp.level >= SCROLL_LEVEL and bot:getMainLvl() >= sp.level and not bot:hasSpell(sp.spell)
                and math.random(100) <= (SQUAD_BLUE_LEARN_CHANCE or 15) then
                bot:addSpell(sp.spell, { silentLog = true })
            end
        end
    end)
end

-- one decision for a bot in a party (with you or with other bots); mob = the monster being fought (or nil).
-- Returns true when it did something.
function P.act(bot, st, leader, mob)
    if not P.available() or bot:isDead() or now() < (st.partyWait or 0) or now() < (st.partyCheck or 0) then
        return false
    end

    st.partyCheck = now() + CHECK_EVERY
    P.learn(bot)
    local ctx = { self = bot, leader = leader, mob = (mob and mob:isAlive()) and mob or nil, members = {} }
    -- (2026-11-20, Sunie: a bot healer cured the player and ignored the squad mate at low HP next to it) the party as the
    -- bot sees it includes the squad mates of its members: they are trusts, which getParty() leaves out
    local okParty, party = pcall(function()
        return bot:getPartyWithTrusts()
    end)
    if not okParty or type(party) ~= 'table' or #party == 0 then
        party = bot:getParty() or {}
    end

    for _, m in pairs(party) do
        if m:getZoneID() == bot:getZoneID() and m:isAlive() and dist2(m, bot) <= RANGE * RANGE then
            ctx.members[#ctx.members + 1] = m
            -- (2026-12-01) a set role of 16 + mask holds several roles: bit 1 = tank; 16 alone = by job
            local r = roleOf(m)
            if r == 1 or (r > 16 and r <= 47 and (r - 16) % 2 == 1) then
                ctx.tank = m -- (a tank you named comes first)
            elseif not ctx.tank and (r == 0 or r == 16) and TANKS[m:getMainJob()] then
                ctx.tank = m
            end
        end
    end

    for _, g in ipairs(profileOf(bot)) do
        if type(g.action) == 'table' and (g.action[1] == ai.r.MA or g.action[1] == ai.r.JA or (ai.r.RATTACK ~= nil and g.action[1] == ai.r.RATTACK)) then
            local list = candidates(bot, g.target, ctx)
            -- for HP conditions: the most hurt first
            table.sort(list, function(a, b)
                return a:getHPP() < b:getHPP()
            end)
            for _, who in ipairs(list) do
                local subject = who
                if g.target == ai.t.TRIGGER_SELF_ACTION_TARGET then
                    subject = bot
                elseif g.target == ai.t.TRIGGER_TARGET_ACTION_SELF then
                    subject, who = ctx.mob, bot
                end

                if subject and check(g.condition, subject, ctx) and doAction(bot, st, g.action, who) then
                    return true
                end
            end
        end
    end

    return false
end

-- for the tests
P._check = check

return P
