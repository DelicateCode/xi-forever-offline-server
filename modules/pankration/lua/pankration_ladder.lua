-----------------------------------
-- XI: Forever Offline: Pankration, phase 5 part 3 (2026-12-12). The Pit ladders, the Diablo champion, and bots that
-- visit the Pit.
-- Retail had no ladder; the build plan's Pit ladders section (Dec 12) sets these out, with all numbers starting values:
--   Four ladders of rising difficulty, one per cage: Novice (Annihilation, monsters level 1-15, 10 ranks), Veteran
--   (Bloodlust, 15-30, 15 ranks), Master (Carnage, 30-45, 20 ranks) and Champion (Diablo, 45-50, 10 ranks). Bot
--   trainers fill every rank, each with a ladder monster of its own: higher ranks have higher levels, more discipline,
--   more feral skills and trainers who give better orders (Novice bots mostly say "You're on your own!", Master and
--   Champion bots answer your orders). A bot keeps its own style (bots_craft.lua) on every ladder.
--   Joining: talk to the ladder's cage registrar with your official reflector's monster within the ladder's levels.
--   Novice is open to any; Veteran needs a top 3 Novice rank or 10 Pit wins; Master a top 3 Veteran rank; Champion a
--   top 3 Master rank. Your monster sits on one ladder at a time, and joining another moves it.
--   Challenges: book a trainer up to 2 ranks above you at the registrar, then the cage's official starts the match.
--   A win swaps your places, a loss keeps your rank, and you wait one match before challenging the same trainer
--   again. A monster above the ladder's top level can't climb above rank 3 there.
--   Rewards: jettons the first time you reach each rank; reaching rank 1 the first time pays gil and opens the next
--   ladder; each week ranks 1-3 get jettons and gil (the tables below).
--   The Diablo champion: Champion rank 1 can challenge the champion in the Diablo cage. Beat them and you hold the
--   title, paid each week, until whoever reaches Champion rank 1 next beats you.
--   While you're away: every LADDER_STEP_SECONDS, on each ladder a bot challenges the trainer just above it, and the
--   steps you were offline for are caught up (at most LADDER_CATCH_UP) when the server next runs one. A bot may
--   challenge you too: your monster defends on its own, as strong as when you last booked a challenge, and you drop at
--   most one rank (or lose the title) a day this way. The registrar and !pitladder say what changed since you last
--   looked.
--   Visits: now and then an online bot with a Pit monster, idle in town, goes to The Colosseum and stands by a
--   platform for a few minutes (bots_life.lua sends it home again); exhibitions pick visiting bots first.
-- Not retail and not yet: the bots don't sign up through the Pit's NPCs; no ladder titles or Mog House trophy yet
-- (they need client text); the rotating weekly ladders, the weekly tournament and co-op fights are part 4. The weekly
-- reset is Monday 00:00 UTC and pays one week's standings however long the server was off.
-- Kept in server variables ([PitLadder]...: each rank's trainer, the champion, the week, the last step) and character
-- variables (a bot's ladder monster as [PitLadder<n>]...; your ladder, best ranks and the rest as [Pankration]...).
-----------------------------------
require('modules/module_utils')
-----------------------------------
-- No Module:new here: this file adds no overrides, and the server logs a module without any as an error.

xi = xi or {}
xi.pankration = xi.pankration or {}

xi.pankration.LADDER_STEP_SECONDS = 600 -- a bot challenge on each ladder this often
xi.pankration.LADDER_CATCH_UP     = 144 -- most missed steps run at once (a day of them)
xi.pankration.LADDER_REACH        = 2   -- ranks above you that you can challenge
xi.pankration.LADDER_OVER_TOP     = 3   -- the best rank for a monster above the ladder's top level
xi.pankration.LADDER_LADDER_SLOTS = 6   -- a ladder monster's feral skills: its innate one and up to 5 more
xi.pankration.LADDER_WEEK_OFFSET  = 4 * 24 * 60 * 60 -- Unix time 0 was a Thursday; weeks start on Monday 00:00 UTC
xi.pankration.LADDER_VISIT_SECONDS = 300 -- a bot visit to the Pit this often
xi.pankration.LADDER_VISITS_MOST   = 6   -- bots in The Colosseum at most before no more are sent
xi.pankration.CHAMPION_BOUT        = 5   -- the ladder number a booked challenge for the Diablo title carries

-- The ladders, easiest first. skills: feral skills a rank's monster has (a range); discipline: its range;
-- orderChance and ownPercent: how often the trainer gives an order and how many are "You're on your own!";
-- counter: the trainer answers your orders; plans: Champion monsters are built as a tank or a striker.
-- rankJettons: paid the first time you reach each rank; clearGil: the first time you reach rank 1;
-- weeklyGil and weeklyJettons: ranks 1, 2 and 3 at the weekly reset; enter: what opens the ladder.
xi.pankration.ladders =
{
    {
        key           = 'novice',
        name          = 'Novice',
        cage          = 'annihilation',
        low           = 1,
        high          = 15,
        ranks         = 10,
        skills        = { 1, 2 },
        discipline    = { 0, 20 },
        orderChance   = 15,
        ownPercent    = 70,
        counter       = false,
        rankJettons   = 25,
        clearGil      = 5000,
        weeklyGil     = { 1000, 500, 250 },
        weeklyJettons = { 300, 200, 100 },
    },
    {
        key           = 'veteran',
        name          = 'Veteran',
        cage          = 'bloodlust',
        low           = 15,
        high          = 30,
        ranks         = 15,
        skills        = { 3, 3 },
        discipline    = { 30, 60 },
        orderChance   = 45,
        ownPercent    = 10,
        counter       = false,
        rankJettons   = 50,
        clearGil      = 15000,
        weeklyGil     = { 3000, 1500, 750 },
        weeklyJettons = { 600, 400, 200 },
        enter         = { top3 = 1, wins = 10 },
    },
    {
        key           = 'master',
        name          = 'Master',
        cage          = 'carnage',
        low           = 30,
        high          = 45,
        ranks         = 20,
        skills        = { 5, 5 },
        discipline    = { 60, 100 },
        orderChance   = 70,
        ownPercent    = 5,
        counter       = true,
        rankJettons   = 100,
        clearGil      = 40000,
        weeklyGil     = { 8000, 4000, 2000 },
        weeklyJettons = { 1200, 800, 400 },
        enter         = { top3 = 2 },
    },
    {
        key           = 'champion',
        name          = 'Champion',
        cage          = 'diablo',
        low           = 45,
        high          = 50,
        ranks         = 10,
        skills        = { 5, 5 },
        discipline    = { 100, 127 },
        orderChance   = 80,
        ownPercent    = 0,
        counter       = true,
        plans         = true,
        rankJettons   = 200,
        clearGil      = 75000,
        weeklyGil     = { 20000, 10000, 5000 },
        weeklyJettons = { 2400, 1600, 800 },
        enter         = { top3 = 3 },
    },
}

-- The Diablo title: paid each week it's held.
xi.pankration.CHAMPION_WEEKLY_GIL     = 25000
xi.pankration.CHAMPION_WEEKLY_JETTONS = 3000

-- The kinds of feral skill effect (pankration_skills.lua) a Champion monster's plan prefers.
xi.pankration.ladderPlans =
{
    { name = 'tank',    kinds = { mods = true, buff = true } },
    { name = 'striker', kinds = { damage = true, status = true, dispel = true } },
}

-- Where a visiting bot stands: by the four command platforms. { x, y, z, rotation }
xi.pankration.visitSpots =
{
    { -551.0, -5.6,  40.0, 128 },
    { -551.0, -5.6, -40.0, 128 },
    { -505.0, -5.6,  40.0,   0 },
    { -505.0, -5.6, -40.0,   0 },
}

-- The towns a bot is idle in (bots_life.lua's HOME): only bots there are sent on a visit.
xi.pankration.visitFromZones =
{
    [230] = true, [231] = true, [232] = true,
    [234] = true, [235] = true, [236] = true,
    [238] = true, [239] = true, [240] = true, [241] = true,
}

xi.pankration.ladderVars =
{
    LADDER      = '[Pankration]Ladder',      -- the ladder your monster is on (0: none)
    BEST        = '[Pankration]LadderBest',  -- [Pankration]LadderBest1..4: the best rank you reached
    SEEN        = '[Pankration]LadderSeen',  -- your rank (or 99 for the title) when you last looked
    BLOCK       = '[Pankration]LadderBlock', -- the trainer who beat you last; cleared after your next match
    DROP_DAY    = '[Pankration]LadderDrop',  -- the day a bot last beat you while you were away
    POWER       = '[Pankration]LadderPower', -- your monster's strength when you last booked a challenge
    TARGET      = '[Pankration]ChallengeWho',
    OWED_GIL    = '[Pankration]OwedGil',     -- weekly pay waiting for you to come online
    OWED_JETTON = '[Pankration]OwedJettons',
}

local seenChampion = 99

local function system(player, text)
    player:printToPlayer(text, xi.msg.channel.SYSTEM_3)
end

local function sendMenu(player, menu)
    player:timer(50, function(p)
        p:customMenu(menu)
    end)
end

local function now()
    return os.time()
end

local function randomIn(range)
    return math.randomInt(range[1], range[2])
end

-----------------------------------
-- Character variables, online or not
-----------------------------------
local function getVar(id, name)
    local player = GetPlayerByID(id)
    if player then
        return player:getCharVar(name)
    end

    return GetCharVar(id, name) or 0
end

local function setVar(id, name, value)
    local player = GetPlayerByID(id)
    if player then
        player:setCharVar(name, value)
        return
    end

    SetCharVar(id, name, value)
end

local function isBot(id)
    return BotIsBot ~= nil and BotIsBot(id) == true
end

-----------------------------------
-- The ranks, in server variables
-----------------------------------
local function rankVar(index, rank)
    return string.format('[PitLadder]%s:%d', xi.pankration.ladders[index].key, rank)
end

local championVar = '[PitLadder]Champion'
local weekVar     = '[PitLadder]Week'
local stepVar     = '[PitLadder]LastStep'

xi.pankration.ladderIndex = function(key)
    for index, ladder in ipairs(xi.pankration.ladders) do
        if ladder.key == key then
            return index
        end
    end

    return nil
end

-- The ladder whose matches run in this cage, and its number.
xi.pankration.ladderOfCage = function(cageKey)
    for index, ladder in ipairs(xi.pankration.ladders) do
        if ladder.cage == cageKey then
            return ladder, index
        end
    end

    return nil, nil
end

-- The trainers by rank (a list of character IDs, rank 1 first). A player who joined sits one place below the last
-- rank until they win.
xi.pankration.ladderRanks = function(index)
    local list = {}
    for rank = 1, xi.pankration.ladders[index].ranks + 1 do
        local id = GetServerVariable(rankVar(index, rank)) or 0
        if id > 0 then
            table.insert(list, id)
        end
    end

    return list
end

xi.pankration.saveLadderRanks = function(index, list)
    for rank = 1, xi.pankration.ladders[index].ranks + 1 do
        SetServerVariable(rankVar(index, rank), list[rank] or 0)
    end
end

-- The rank of this trainer on the ladder, or nil.
xi.pankration.ladderRankOf = function(index, id)
    for rank, who in ipairs(xi.pankration.ladderRanks(index)) do
        if who == id then
            return rank
        end
    end

    return nil
end

xi.pankration.champion = function()
    return GetServerVariable(championVar) or 0
end

-----------------------------------
-- A bot's ladder monster, in its character variables
-----------------------------------
local function monsterVars(index)
    local prefix = string.format('[PitLadder%d]', index)
    return
    {
        MONSTER = prefix .. 'Monster',
        NAME    = prefix .. 'Name',
        EXP     = prefix .. 'Exp',
        RECORD  = prefix .. 'Record',
        SKILL   = prefix .. 'Skill',
    }
end

-- Ladder monsters read so far: ladderCache[index][bot ID] (false: none).
xi.pankration.ladderCache = xi.pankration.ladderCache or {}

xi.pankration.ladderMonster = function(index, botId)
    xi.pankration.ladderCache[index] = xi.pankration.ladderCache[index] or {}
    local cached = xi.pankration.ladderCache[index][botId]
    if cached == nil then
        local function get(name)
            return GetCharVar(botId, name) or 0
        end

        cached = xi.pankration.unpackBotMonster(get, monsterVars(index), xi.pankration.LADDER_LADDER_SLOTS) or false
        xi.pankration.ladderCache[index][botId] = cached
    end

    return cached or nil
end

xi.pankration.saveLadderMonster = function(index, botId, mon)
    local packed = xi.pankration.packBotMonster(mon, monsterVars(index), xi.pankration.LADDER_LADDER_SLOTS)
    for name, value in pairs(packed) do
        SetCharVar(botId, name, value)
    end

    xi.pankration.ladderCache[index] = xi.pankration.ladderCache[index] or {}
    xi.pankration.ladderCache[index][botId] = mon
end

-- The level a monster fights at on this rank: the ladder's top level at rank 1, its bottom one at the last rank.
xi.pankration.rankLevel = function(index, rank)
    local ladder = xi.pankration.ladders[index]
    local spread = ladder.high - ladder.low
    local steps  = math.max(1, ladder.ranks - 1)
    local place  = math.min(math.max(rank, 1), ladder.ranks)

    return ladder.high - math.floor((place - 1) * spread / steps + 0.5)
end

-- Feral skills for a ladder monster of this level: up to count, within its FP, preferring the plan's kinds.
xi.pankration.ladderSkills = function(level, count, plan)
    local chosen = {}
    local known  = {}
    local free   = xi.pankration.fpCapacity(level)

    local ids = {}
    for skillId in pairs(xi.data.pankration.feralSkills) do
        table.insert(ids, skillId)
    end

    table.sort(ids)

    while #chosen < count do
        local liked = {}
        local other = {}
        for _, skillId in ipairs(ids) do
            local cost   = xi.pankration.skillCost(skillId)
            local effect = xi.pankration.skillEffect(skillId, 1)
            if
                cost and
                effect and
                not known[skillId] and
                (#chosen == 0 or cost <= free)
            then
                if plan and plan.kinds[effect.kind] then
                    table.insert(liked, skillId)
                else
                    table.insert(other, skillId)
                end
            end
        end

        local pool = #liked > 0 and liked or other
        if #pool == 0 then
            break
        end

        local skillId = pool[math.randomInt(1, #pool)]
        known[skillId] = true
        -- The first one stands for the innate skill, which costs no FP.
        if #chosen > 0 then
            free = free - xi.pankration.skillCost(skillId)
        end

        local level1 = xi.pankration.skillLevels(skillId) and math.min(level, xi.pankration.SKILL_LEVEL_CAP) or 0
        table.insert(chosen, { skillId = skillId, level = level1 })
    end

    return chosen
end

-- A new ladder monster for the bot, in its style's temperament and the ladder's discipline and skills.
xi.pankration.newLadderMonster = function(index, botId)
    local ladder = xi.pankration.ladders[index]
    local style  = xi.pankration.botStyle(botId)
    local pools  = xi.pankration.opponentPools or {}
    if #pools == 0 then
        return nil
    end

    local plan
    if ladder.plans then
        plan = xi.pankration.ladderPlans[math.randomInt(1, #xi.pankration.ladderPlans)]
    end

    local mon =
    {
        poolId         = pools[math.randomInt(1, #pools)],
        level          = ladder.high,
        exp            = 0,
        discipline     = randomIn(ladder.discipline),
        temperament    = randomIn(style.temper),
        aggressiveness = randomIn(style.aggro),
        nameFirst      = math.randomInt(0, xi.pankration.ENGLISH_NAMES),
        nameLast       = math.randomInt(0, xi.pankration.ENGLISH_NAMES),
        wins           = 0,
        losses         = 0,
    }
    mon.feralSkills = xi.pankration.ladderSkills(ladder.high, randomIn(ladder.skills), plan)

    return mon
end

-----------------------------------
-- Filling the ladders with bot trainers
-----------------------------------
-- Every trainer on any ladder, and the champion.
local function trainersInUse()
    local used = {}
    for index = 1, #xi.pankration.ladders do
        for _, id in ipairs(xi.pankration.ladderRanks(index)) do
            used[id] = true
        end
    end

    local champion = xi.pankration.champion()
    if champion > 0 then
        used[champion] = true
    end

    return used
end

local function botIds()
    local ids = {}
    if not BotList then
        return ids, {}
    end

    local bots = BotList()
    for id in pairs(bots) do
        table.insert(ids, id)
    end

    table.sort(ids)
    return ids, bots
end

-- Makes sure the bot has a monster for this ladder. Returns false if none can be made.
local function readyBot(index, botId)
    if xi.pankration.ladderMonster(index, botId) then
        return true
    end

    local mon = xi.pankration.newLadderMonster(index, botId)
    if not mon then
        return false
    end

    xi.pankration.saveLadderMonster(index, botId, mon)
    return true
end

-- Fills the ladder's empty ranks with bots that aren't on a ladder yet, and drops trainers that are gone (a bot that
-- left the roster). Players keep their places.
xi.pankration.fillLadder = function(index)
    local ladder   = xi.pankration.ladders[index]
    local ids, bots = botIds()
    local list     = {}
    for _, id in ipairs(xi.pankration.ladderRanks(index)) do
        -- A player who joined has the ladder's number in [Pankration]Ladder; a bot never does.
        if
            bots[id] or
            (GetCharVar(id, xi.pankration.ladderVars.LADDER) or 0) == index
        then
            table.insert(list, id)
        end
    end

    local bottomPlayer = nil
    if #list > ladder.ranks then
        bottomPlayer = table.remove(list)
    end

    local used = trainersInUse()
    local free = {}
    for _, id in ipairs(ids) do
        if not used[id] then
            table.insert(free, id)
        end
    end

    while #list < ladder.ranks and #free > 0 do
        local botId = table.remove(free, math.randomInt(1, #free))
        if readyBot(index, botId) then
            table.insert(list, botId)
        end
    end

    if bottomPlayer then
        table.insert(list, bottomPlayer)
    end

    xi.pankration.saveLadderRanks(index, list)
    return list
end

-- A bot holds the Diablo title until someone takes it.
xi.pankration.fillChampion = function()
    if xi.pankration.champion() > 0 then
        return xi.pankration.champion()
    end

    local index = xi.pankration.ladderIndex('champion')
    local ids   = botIds()
    local used  = trainersInUse()
    local free  = {}
    for _, id in ipairs(ids) do
        if not used[id] then
            table.insert(free, id)
        end
    end

    while #free > 0 do
        local botId = table.remove(free, math.randomInt(1, #free))
        if readyBot(index, botId) then
            SetServerVariable(championVar, botId)
            return botId
        end
    end

    return 0
end

xi.pankration.fillLadders = function()
    for index = 1, #xi.pankration.ladders do
        xi.pankration.fillLadder(index)
    end

    xi.pankration.fillChampion()
end

-----------------------------------
-- Names and strength
-----------------------------------
local function trainerName(id)
    if BotList then
        local row = BotList()[id]
        if row and row.name then
            return row.name
        end
    end

    local player = GetPlayerByID(id)
    if player then
        return player:getName()
    end

    return 'a trainer'
end

-- How strong a monster is when a challenge is played out away from the cage.
xi.pankration.ladderPower = function(level, discipline, skills)
    return level * 10 + math.floor((discipline or 0) / 4) + (skills or 0) * 8
end

local function botPower(index, botId, rank)
    local mon = xi.pankration.ladderMonster(index, botId)
    if not mon then
        return xi.pankration.ladderPower(xi.pankration.rankLevel(index, rank), 0, 0)
    end

    return xi.pankration.ladderPower(xi.pankration.rankLevel(index, rank), mon.discipline, #mon.feralSkills)
end

local function trainerPower(index, id, rank)
    if isBot(id) then
        return botPower(index, id, rank)
    end

    return getVar(id, xi.pankration.ladderVars.POWER)
end

-- The challenger's chance to win, in percent, from the two strengths.
xi.pankration.challengeChance = function(challenger, holder)
    return math.max(10, math.min(90, 50 + math.floor((challenger - holder) / 2)))
end

-----------------------------------
-- Your place
-----------------------------------
local function playerLadder(id)
    local index = getVar(id, xi.pankration.ladderVars.LADDER)
    if xi.pankration.ladders[index] and xi.pankration.ladderRankOf(index, id) then
        return index, xi.pankration.ladderRankOf(index, id)
    end

    return nil, nil
end

xi.pankration.playerLadder = playerLadder

local function bestVar(index)
    return xi.pankration.ladderVars.BEST .. index
end

-- Whether the ladder is open to you, and if not, why.
xi.pankration.ladderOpenTo = function(player, index)
    local ladder = xi.pankration.ladders[index]
    local enter  = ladder.enter
    if not enter then
        return true, nil
    end

    local best = player:getCharVar(bestVar(enter.top3))
    if best > 0 and best <= 3 then
        return true, nil
    end

    if enter.wins and player:getCharVar(xi.pankration.vars.WINS) >= enter.wins then
        return true, nil
    end

    local before = xi.pankration.ladders[enter.top3].name
    if enter.wins then
        return false, string.format('The %s ladder opens once you reach the top 3 of the %s ladder or have %d Pit wins.', ladder.name, before, enter.wins)
    end

    return false, string.format('The %s ladder opens once you reach the top 3 of the %s ladder.', ladder.name, before)
end

-- The ranks you may challenge now on your ladder (the trainers' ranks), best first.
xi.pankration.challengeTargets = function(index, myRank, myLevel, blocked)
    local ladder  = xi.pankration.ladders[index]
    local list    = xi.pankration.ladderRanks(index)
    local targets = {}
    local best    = math.max(1, myRank - xi.pankration.LADDER_REACH)
    if myLevel > ladder.high then
        best = math.max(best, xi.pankration.LADDER_OVER_TOP)
    end

    for rank = best, myRank - 1 do
        local id = list[rank]
        if id and id ~= blocked then
            table.insert(targets, rank)
        end
    end

    return targets
end

-- Moves the trainer from one rank to another, the trainers between shifting one place.
local function moveTrainer(list, from, to)
    local id = table.remove(list, from)
    table.insert(list, to, id)
end

-- Swaps two trainers' places.
local function swapRanks(index, a, b)
    local list = xi.pankration.ladderRanks(index)
    list[a], list[b] = list[b], list[a]
    xi.pankration.saveLadderRanks(index, list)
end

local function addJettons(player, amount)
    local room  = math.max(0, xi.pankration.JETTON_LIMIT - player:getCurrency('jetton'))
    local given = math.min(amount, room)
    if given > 0 then
        player:addCurrency('jetton', given)
    end

    return given
end

-- Pays now if you're online, otherwise the next time the ladders see you online.
local function pay(id, gil, jettons)
    local player = GetPlayerByID(id)
    if player then
        if gil > 0 then
            player:addGil(gil)
        end

        addJettons(player, jettons)
        return true
    end

    local vars = xi.pankration.ladderVars
    SetCharVar(id, vars.OWED_GIL, (GetCharVar(id, vars.OWED_GIL) or 0) + gil)
    SetCharVar(id, vars.OWED_JETTON, (GetCharVar(id, vars.OWED_JETTON) or 0) + jettons)
    return false
end

-- Pays what waited for you. Returns the line to show, or nil.
xi.pankration.payOwed = function(player)
    local vars    = xi.pankration.ladderVars
    local gil     = player:getCharVar(vars.OWED_GIL)
    local jettons = player:getCharVar(vars.OWED_JETTON)
    if gil <= 0 and jettons <= 0 then
        return nil
    end

    player:setCharVar(vars.OWED_GIL, 0)
    player:setCharVar(vars.OWED_JETTON, 0)
    if gil > 0 then
        player:addGil(gil)
    end

    local given = addJettons(player, jettons)
    return string.format('Pit ladder pay that waited for you: %d gil and %d jettons.', gil, given)
end

-- The rewards for reaching a rank: jettons the first time, and gil the first time at rank 1. Returns lines.
local function reachRank(player, index, rank)
    local ladder = xi.pankration.ladders[index]
    local lines  = {}
    local best   = player:getCharVar(bestVar(index))
    if best ~= 0 and best <= rank then
        return lines
    end

    player:setCharVar(bestVar(index), rank)
    local given = addJettons(player, ladder.rankJettons)
    table.insert(lines, string.format('First time at rank %d of the %s ladder: %d jettons.', rank, ladder.name, given))

    if rank == 1 then
        player:addGil(ladder.clearGil)
        local nextLadder = xi.pankration.ladders[index + 1]
        if nextLadder then
            table.insert(lines, string.format('You cleared the %s ladder: %d gil, and the %s ladder is open to you.', ladder.name, ladder.clearGil, nextLadder.name))
        else
            table.insert(lines, string.format('You cleared the %s ladder: %d gil. You may challenge the Diablo champion with Salyadh.', ladder.name, ladder.clearGil))
        end
    elseif rank <= 3 and xi.pankration.ladders[index + 1] then
        table.insert(lines, string.format('A top 3 rank: the %s ladder is open to you.', xi.pankration.ladders[index + 1].name))
    end

    return lines
end

local function markSeen(player)
    local id = player:getID()
    if xi.pankration.champion() == id then
        player:setCharVar(xi.pankration.ladderVars.SEEN, seenChampion)
        return
    end

    local _, rank = playerLadder(id)
    player:setCharVar(xi.pankration.ladderVars.SEEN, rank or 0)
end

-- What changed for you while you weren't looking, as a line, or nil.
xi.pankration.ladderNews = function(player)
    local id   = player:getID()
    local seen = player:getCharVar(xi.pankration.ladderVars.SEEN)
    if seen == 0 then
        return nil
    end

    local line
    if seen == seenChampion then
        if xi.pankration.champion() ~= id then
            line = string.format('While you were away, %s took the Diablo title from you.', trainerName(xi.pankration.champion()))
        end
    else
        local index, rank = playerLadder(id)
        if index and rank > seen then
            line = string.format('While you were away, bot trainers beat you on the %s ladder: you\'re rank %d now (you were %d).', xi.pankration.ladders[index].name, rank, seen)
        end
    end

    markSeen(player)
    return line
end

-----------------------------------
-- Joining, leaving and booking a challenge
-----------------------------------
local function officialData(player)
    local item = player:findItem(xi.item.OFFICIAL_SOUL_REFLECTOR)
    local data = item and item:getExData()
    if not data or (data.poolId or 0) == 0 then
        return nil
    end

    return data
end

local function skillCount(data)
    local count = 0
    for _, skill in ipairs(data.feralSkills or {}) do
        if (skill.skillId or 0) > 0 then
            count = count + 1
        end
    end

    return count
end

local function leaveLadder(id)
    local index = getVar(id, xi.pankration.ladderVars.LADDER)
    if xi.pankration.ladders[index] then
        local list = xi.pankration.ladderRanks(index)
        for rank, who in ipairs(list) do
            if who == id then
                table.remove(list, rank)
                break
            end
        end

        xi.pankration.saveLadderRanks(index, list)
        xi.pankration.fillLadder(index)
    end

    setVar(id, xi.pankration.ladderVars.LADDER, 0)
end

xi.pankration.joinLadder = function(player, index)
    local ladder = xi.pankration.ladders[index]
    local data   = officialData(player)
    if not data then
        system(player, 'Bring your official soul reflector with a monster in it to join a ladder.')
        return false
    end

    if xi.pankration.champion() == player:getID() then
        system(player, 'You hold the Diablo title. Your monster defends it instead of climbing a ladder.')
        return false
    end

    if data.level < ladder.low or data.level > ladder.high then
        system(player, string.format('The %s ladder is for monsters of level %d to %d, and yours is level %d.', ladder.name, ladder.low, ladder.high, data.level))
        return false
    end

    local open, why = xi.pankration.ladderOpenTo(player, index)
    if not open then
        system(player, why)
        return false
    end

    local id = player:getID()
    leaveLadder(id)
    local list = xi.pankration.fillLadder(index)
    while #list > ladder.ranks do
        table.remove(list)
    end

    table.insert(list, id)
    xi.pankration.saveLadderRanks(index, list)
    player:setCharVar(xi.pankration.ladderVars.LADDER, index)
    player:setCharVar(xi.pankration.ladderVars.POWER, xi.pankration.ladderPower(data.level, data.discipline, skillCount(data)))
    markSeen(player)
    system(player, string.format('You joined the %s ladder, below rank %d. Challenge a trainer up to %d ranks above you here.', ladder.name, ladder.ranks, xi.pankration.LADDER_REACH))
    return true
end

xi.pankration.leaveLadder = function(player)
    local index = playerLadder(player:getID())
    leaveLadder(player:getID())
    if index then
        system(player, string.format('You left the %s ladder.', xi.pankration.ladders[index].name))
    end
end

-- A trainer's monster as the other side of your match (the shape botOpponent gives).
xi.pankration.ladderBotOpponent = function(index, botId, rank)
    local ladder = xi.pankration.ladders[index]
    local mon    = xi.pankration.ladderMonster(index, botId)
    if not mon then
        return nil
    end

    local skills = {}
    for _, skill in ipairs(mon.feralSkills) do
        table.insert(skills, { skillId = skill.skillId, level = skill.level })
    end

    return
    {
        poolId         = mon.poolId,
        level          = rank and xi.pankration.rankLevel(index, rank) or ladder.high,
        nameFirst      = mon.nameFirst,
        nameLast       = mon.nameLast,
        temperament    = mon.temperament,
        aggressiveness = mon.aggressiveness,
        discipline     = mon.discipline,
        feralSkills    = skills,
        trainerId      = botId,
        trainerName    = trainerName(botId),
        orderChance    = ladder.orderChance,
        ownPercent     = ladder.ownPercent,
        counter        = ladder.counter,
        ladderKey      = ladder.key,
    }
end

local function canBook(player)
    if player:getCharVar(xi.pankration.vars.RESULT) ~= xi.pankration.result.NONE then
        system(player, 'Confirm your last result with a registrar first.')
        return nil
    end

    local data = officialData(player)
    if not data then
        system(player, 'Bring your official soul reflector with a monster in it.')
        return nil
    end

    if not xi.pankration.pools[data.poolId] then
        system(player, 'This monster\'s image can\'t come onto the field yet.')
        return nil
    end

    return data
end

local function book(player, cage, ladderNumber, rank, targetId, data)
    player:setCharVar(xi.pankration.vars.BOOKED, cage.number)
    player:setCharVar(xi.pankration.vars.CHALLENGE, ladderNumber * 100 + rank)
    player:setCharVar(xi.pankration.ladderVars.TARGET, targetId)
    player:setCharVar(xi.pankration.ladderVars.POWER, xi.pankration.ladderPower(data.level, data.discipline, skillCount(data)))
end

xi.pankration.bookChallenge = function(player, index, rank)
    local data = canBook(player)
    if not data then
        return false
    end

    local id       = player:getID()
    local myIndex, myRank = playerLadder(id)
    if myIndex ~= index then
        system(player, 'Join this ladder first.')
        return false
    end

    local blocked = player:getCharVar(xi.pankration.ladderVars.BLOCK)
    local allowed = false
    for _, target in ipairs(xi.pankration.challengeTargets(index, myRank, data.level, blocked)) do
        if target == rank then
            allowed = true
        end
    end

    if not allowed then
        system(player, 'You can\'t challenge that rank now. Look at the ladder again.')
        return false
    end

    local cage     = xi.pankration.cages[xi.pankration.ladders[index].cage]
    local targetId = xi.pankration.ladderRanks(index)[rank]
    book(player, cage, index, rank, targetId, data)
    system(player, string.format('Your challenge against %s (rank %d) is booked. %s will take you to the %s cage\'s command platform.',
        trainerName(targetId), rank, cage.official, cage.name))
    return true
end

xi.pankration.bookChampionBout = function(player)
    local data = canBook(player)
    if not data then
        return false
    end

    local index           = xi.pankration.ladderIndex('champion')
    local myIndex, myRank = playerLadder(player:getID())
    if myIndex ~= index or myRank ~= 1 then
        system(player, 'Only the Champion ladder\'s rank 1 may challenge for the Diablo title.')
        return false
    end

    local champion = xi.pankration.fillChampion()
    if champion == 0 then
        system(player, 'Nobody holds the Diablo title yet.')
        return false
    end

    local cage = xi.pankration.cages.diablo
    book(player, cage, xi.pankration.CHAMPION_BOUT, 1, champion, data)
    system(player, string.format('Your bout for the Diablo title against %s is booked. %s will take you to the Diablo cage\'s command platform.', trainerName(champion), cage.official))
    return true
end

-- pankration_match.lua asks for the other side of a booked challenge: the opponent, the challenge, or nil and why.
xi.pankration.ladderOpponent = function(player, cage, data)
    local code     = player:getCharVar(xi.pankration.vars.CHALLENGE)
    local number   = math.floor(code / 100)
    local rank     = code % 100
    local targetId = player:getCharVar(xi.pankration.ladderVars.TARGET)

    if number == xi.pankration.CHAMPION_BOUT then
        local index = xi.pankration.ladderIndex('champion')
        if xi.pankration.champion() ~= targetId or cage.key ~= 'diablo' then
            return nil, nil, 'The Diablo title changed hands. Book again with Salyadh.'
        end

        if xi.pankration.isBotBusy(targetId) then
            return nil, nil, 'The champion is in another match right now. Ask me again after its gong.'
        end

        local opponent = isBot(targetId) and xi.pankration.ladderBotOpponent(index, targetId, 1)
        if not opponent then
            return nil, nil, 'The champion\'s monster isn\'t here. Book again later.'
        end

        return opponent, { ladder = xi.pankration.CHAMPION_BOUT, rank = 1, targetId = targetId, title = 'Diablo title bout' }
    end

    local ladder = xi.pankration.ladders[number]
    if not ladder or ladder.cage ~= cage.key then
        return nil, nil, 'That challenge is booked in another cage.'
    end

    if xi.pankration.ladderRanks(number)[rank] ~= targetId then
        return nil, nil, 'The ranks changed since you booked. Look at the ladder again with the registrar.'
    end

    if not isBot(targetId) then
        return nil, nil, 'Challenges between players come with co-op fights, later.'
    end

    if xi.pankration.isBotBusy(targetId) then
        return nil, nil, 'That trainer is in another match right now. Ask me again after its gong.'
    end

    local opponent = xi.pankration.ladderBotOpponent(number, targetId, rank)
    if not opponent then
        return nil, nil, 'That trainer\'s monster isn\'t here. Book again later.'
    end

    return opponent, { ladder = number, rank = rank, targetId = targetId, title = string.format('%s ladder, rank %d', ladder.name, rank) }
end

local function recordBot(index, botId, won)
    local mon = xi.pankration.ladderMonster(index, botId)
    if not mon then
        return
    end

    if won then
        mon.wins = mon.wins + 1
    else
        mon.losses = mon.losses + 1
    end

    xi.pankration.saveLadderMonster(index, botId, mon)
end

-- The title changes hands: the new holder leaves the Champion ladder, and the old one takes their place on it.
local function takeTitle(newId, oldId)
    local index = xi.pankration.ladderIndex('champion')
    local list  = xi.pankration.ladderRanks(index)
    for rank, who in ipairs(list) do
        if who == newId then
            list[rank] = oldId
        end
    end

    xi.pankration.saveLadderRanks(index, list)
    SetServerVariable(championVar, newId)
    if not isBot(newId) then
        setVar(newId, xi.pankration.ladderVars.LADDER, 0)
    end

    if not isBot(oldId) then
        setVar(oldId, xi.pankration.ladderVars.LADDER, index)
    elseif not xi.pankration.ladderMonster(index, oldId) then
        readyBot(index, oldId)
    end
end

-- pankration_match.lua calls this after every match of yours (online or not). A challenge moves the ranks; any
-- match clears the wait on the trainer who last beat you. Returns lines for you.
xi.pankration.onLadderMatchEnd = function(match, result, playerId, player)
    local vars      = xi.pankration.ladderVars
    local challenge = match.challenge
    local lines     = {}
    setVar(playerId, vars.BLOCK, 0)
    if not challenge then
        return lines
    end

    setVar(playerId, xi.pankration.vars.CHALLENGE, 0)
    setVar(playerId, vars.TARGET, 0)
    local results = xi.pankration.result
    local won     = result == results.WIN

    if challenge.ladder == xi.pankration.CHAMPION_BOUT then
        local index = xi.pankration.ladderIndex('champion')
        recordBot(index, challenge.targetId, not won and result ~= results.DRAW)
        if won and xi.pankration.champion() == challenge.targetId then
            takeTitle(playerId, challenge.targetId)
            table.insert(lines, string.format('You beat %s and hold the Diablo title! It pays %d gil and %d jettons each week you keep it.',
                trainerName(challenge.targetId), xi.pankration.CHAMPION_WEEKLY_GIL, xi.pankration.CHAMPION_WEEKLY_JETTONS))
        elseif result == results.LOSS then
            setVar(playerId, vars.BLOCK, challenge.targetId)
            table.insert(lines, string.format('%s keeps the Diablo title.', trainerName(challenge.targetId)))
        else
            table.insert(lines, 'A draw: the champion keeps the Diablo title.')
        end

        if player then
            markSeen(player)
        end

        return lines
    end

    local index  = challenge.ladder
    local ladder = xi.pankration.ladders[index]
    recordBot(index, challenge.targetId, not won and result ~= results.DRAW)

    if won then
        local myRank = xi.pankration.ladderRankOf(index, playerId)
        local list   = xi.pankration.ladderRanks(index)
        if myRank and list[challenge.rank] == challenge.targetId then
            swapRanks(index, challenge.rank, myRank)
            -- A bot that fell below the last rank leaves the ladder.
            if myRank > ladder.ranks then
                list = xi.pankration.ladderRanks(index)
                table.remove(list, myRank)
                xi.pankration.saveLadderRanks(index, list)
            end

            table.insert(lines, string.format('You took rank %d of the %s ladder from %s.', challenge.rank, ladder.name, trainerName(challenge.targetId)))
            if player then
                for _, line in ipairs(reachRank(player, index, challenge.rank)) do
                    table.insert(lines, line)
                end
            else
                local best = GetCharVar(playerId, bestVar(index)) or 0
                if best == 0 or best > challenge.rank then
                    SetCharVar(playerId, bestVar(index), challenge.rank)
                end
            end
        else
            table.insert(lines, 'The ranks changed during the match, so they stay as they are.')
        end
    elseif result == results.LOSS then
        setVar(playerId, vars.BLOCK, challenge.targetId)
        table.insert(lines, string.format('%s keeps rank %d. You can challenge them again after one more match.', trainerName(challenge.targetId), challenge.rank))
    else
        table.insert(lines, string.format('A draw: %s keeps rank %d.', trainerName(challenge.targetId), challenge.rank))
    end

    if player then
        markSeen(player)
    end

    return lines
end

-----------------------------------
-- While you're away: bots challenge each other and you
-----------------------------------
local function dayOf(t)
    return math.floor(t / 86400)
end

local function playerBusy(id)
    return xi.pankration.matches[id] ~= nil or getVar(id, xi.pankration.vars.BOOKED) ~= 0
end

-- One challenge on the ladder: a trainer below challenges the one just above it (a bot two above, now and then).
-- at is the time it happens. Returns true if the ranks changed.
xi.pankration.ladderStep = function(index, at)
    local list = xi.pankration.ladderRanks(index)
    local last = math.min(#list, xi.pankration.ladders[index].ranks)
    if last < 2 then
        return false
    end

    local challenger = math.randomInt(2, last)
    local id         = list[challenger]
    if not isBot(id) then
        return false
    end

    local target = challenger - math.randomInt(1, xi.pankration.LADDER_REACH)
    target       = math.max(1, target)
    local holder = list[target]
    if xi.pankration.isBotBusy(id) or xi.pankration.isBotBusy(holder) then
        return false
    end

    if not isBot(holder) then
        -- You defend from directly above only, and drop at most once a day.
        if
            target ~= challenger - 1 or
            playerBusy(holder) or
            getVar(holder, xi.pankration.ladderVars.DROP_DAY) == dayOf(at)
        then
            return false
        end
    end

    local chance = xi.pankration.challengeChance(trainerPower(index, id, target), trainerPower(index, holder, target))
    local won    = math.randomInt(1, 100) <= chance
    if isBot(id) then
        recordBot(index, id, won)
    end

    if isBot(holder) then
        recordBot(index, holder, not won)
    end

    if not won then
        return false
    end

    swapRanks(index, target, challenger)
    if not isBot(holder) then
        setVar(holder, xi.pankration.ladderVars.DROP_DAY, dayOf(at))
    end

    return true
end

-- The Champion ladder's rank 1 bot challenges the champion. You lose the title at most once a day this way.
xi.pankration.championStep = function(at)
    local index      = xi.pankration.ladderIndex('champion')
    local champion   = xi.pankration.champion()
    local challenger = xi.pankration.ladderRanks(index)[1]
    if
        champion == 0 or
        not challenger or
        not isBot(challenger) or
        xi.pankration.isBotBusy(challenger) or
        xi.pankration.isBotBusy(champion)
    then
        return false
    end

    if not isBot(champion) then
        if
            playerBusy(champion) or
            getVar(champion, xi.pankration.ladderVars.DROP_DAY) == dayOf(at)
        then
            return false
        end
    end

    local chance = xi.pankration.challengeChance(trainerPower(index, challenger, 1), trainerPower(index, champion, 1) + 10)
    if math.randomInt(1, 100) > chance then
        return false
    end

    takeTitle(challenger, champion)
    if not isBot(champion) then
        setVar(champion, xi.pankration.ladderVars.DROP_DAY, dayOf(at))
    end

    return true
end

-----------------------------------
-- The weekly reset
-----------------------------------
xi.pankration.weekOf = function(t)
    return math.floor((t - xi.pankration.LADDER_WEEK_OFFSET) / (7 * 86400))
end

-- Pays ranks 1-3 of every ladder and the champion, if they're players. Returns how many were paid.
xi.pankration.payWeek = function()
    local paid = 0
    for index, ladder in ipairs(xi.pankration.ladders) do
        local list = xi.pankration.ladderRanks(index)
        for rank = 1, 3 do
            local id = list[rank]
            if id and not isBot(id) then
                pay(id, ladder.weeklyGil[rank], ladder.weeklyJettons[rank])
                local player = GetPlayerByID(id)
                if player then
                    system(player, string.format('Weekly Pit standings: rank %d of the %s ladder pays %d gil and %d jettons.',
                        rank, ladder.name, ladder.weeklyGil[rank], ladder.weeklyJettons[rank]))
                end

                paid = paid + 1
            end
        end
    end

    local champion = xi.pankration.champion()
    if champion > 0 and not isBot(champion) then
        pay(champion, xi.pankration.CHAMPION_WEEKLY_GIL, xi.pankration.CHAMPION_WEEKLY_JETTONS)
        local player = GetPlayerByID(champion)
        if player then
            system(player, string.format('Weekly Pit standings: the Diablo title pays %d gil and %d jettons.', xi.pankration.CHAMPION_WEEKLY_GIL, xi.pankration.CHAMPION_WEEKLY_JETTONS))
        end

        paid = paid + 1
    end

    return paid
end

-----------------------------------
-- Bots visiting the Pit
-----------------------------------
xi.pankration.nextVisit = xi.pankration.nextVisit or 0

-- Sends one idle town bot with a Pit monster to The Colosseum. Returns its ID, or nil.
xi.pankration.sendVisitor = function()
    local zone = GetZone(xi.zone.THE_COLOSSEUM)
    local here = 0
    for _, who in ipairs(zone and zone:getPlayers() or {}) do
        if isBot(who:getID()) then
            here = here + 1
        end
    end

    if here >= xi.pankration.LADDER_VISITS_MOST then
        return nil
    end

    local ids     = xi.pankration.freeBotTrainers()
    local choices = {}
    for _, id in ipairs(ids) do
        local bot = GetPlayerByID(id)
        if
            bot and
            xi.pankration.visitFromZones[bot:getZoneID()] and
            bot:getPartySize() <= 1 and
            not bot:isEngaged()
        then
            table.insert(choices, bot)
        end
    end

    if #choices == 0 then
        return nil
    end

    local bot  = choices[math.randomInt(1, #choices)]
    local spot = xi.pankration.visitSpots[math.randomInt(1, #xi.pankration.visitSpots)]
    local x    = spot[1] + math.randomInt(-20, 20) / 10
    local z    = spot[3] + math.randomInt(-20, 20) / 10
    if xi.navguard and xi.navguard.setPos then
        xi.navguard.setPos(bot, x, spot[2], z, spot[4], xi.zone.THE_COLOSSEUM, nil)
    else
        bot:setPos(x, spot[2], z, spot[4], xi.zone.THE_COLOSSEUM)
    end

    return bot:getID()
end

-----------------------------------
-- The tick (pankration_bots.lua's, every second while a real player is online)
-----------------------------------
xi.pankration.ladderFilled = xi.pankration.ladderFilled or false

xi.pankration.ladderTick = function()
    local t = now()

    if not xi.pankration.ladderFilled then
        xi.pankration.ladderFilled = true
        xi.pankration.fillLadders()
    end

    -- Challenges, with the ones missed while the server was off caught up.
    local last = GetServerVariable(stepVar) or 0
    if last == 0 then
        SetServerVariable(stepVar, t)
    elseif t - last >= xi.pankration.LADDER_STEP_SECONDS then
        local steps = math.min(math.floor((t - last) / xi.pankration.LADDER_STEP_SECONDS), xi.pankration.LADDER_CATCH_UP)
        local first = t - (steps - 1) * xi.pankration.LADDER_STEP_SECONDS
        for step = 0, steps - 1 do
            local at = first + step * xi.pankration.LADDER_STEP_SECONDS
            for index = 1, #xi.pankration.ladders do
                xi.pankration.ladderStep(index, at)
            end

            xi.pankration.championStep(at)
        end

        SetServerVariable(stepVar, t)
    end

    -- The weekly reset.
    local week   = xi.pankration.weekOf(t)
    local stored = GetServerVariable(weekVar) or 0
    if stored == 0 then
        SetServerVariable(weekVar, week)
    elseif week > stored then
        SetServerVariable(weekVar, week)
        xi.pankration.payWeek()
    end

    if t >= xi.pankration.nextVisit then
        xi.pankration.nextVisit = t + xi.pankration.LADDER_VISIT_SECONDS
        xi.pankration.sendVisitor()
    end
end

-----------------------------------
-- The registrars' menu and !pitladder
-----------------------------------
local function standingLines(index, myId)
    local ladder = xi.pankration.ladders[index]
    local lines  = {}
    local list   = xi.pankration.ladderRanks(index)
    for rank = 1, math.min(5, #list) do
        local id  = list[rank]
        local you = id == myId and ' (you)' or ''
        table.insert(lines, string.format('%d. %s%s, level %d', rank, trainerName(id), you, xi.pankration.rankLevel(index, rank)))
    end

    local mine = xi.pankration.ladderRankOf(index, myId)
    if mine and mine > 5 then
        if mine > ladder.ranks then
            table.insert(lines, string.format('You: below rank %d, challenging upward.', ladder.ranks))
        else
            table.insert(lines, string.format('You: rank %d of %d.', mine, ladder.ranks))
        end
    end

    return lines
end

xi.pankration.showStandings = function(player, index)
    local ladder = xi.pankration.ladders[index]
    system(player, string.format('%s ladder (%s cage, monsters level %d to %d):', ladder.name, xi.pankration.cages[ladder.cage].name, ladder.low, ladder.high))
    for _, line in ipairs(standingLines(index, player:getID())) do
        system(player, line)
    end
end

local function championLine()
    local champion = xi.pankration.champion()
    if champion == 0 then
        return 'Nobody holds the Diablo title yet.'
    end

    return string.format('Diablo champion: %s.', trainerName(champion))
end

xi.pankration.registrarMenu = function(player, cage)
    local ladder, index = xi.pankration.ladderOfCage(cage.key)
    if not ladder then
        return
    end

    local owed = xi.pankration.payOwed(player)
    if owed then
        system(player, owed)
    end

    local news = xi.pankration.ladderNews(player)
    if news then
        system(player, news)
    end

    local id              = player:getID()
    local myIndex, myRank = playerLadder(id)
    local options         = {}

    if myIndex == index then
        local data    = officialData(player)
        local level   = data and data.level or 0
        local list    = xi.pankration.ladderRanks(index)
        local blocked = player:getCharVar(xi.pankration.ladderVars.BLOCK)
        for _, rank in ipairs(xi.pankration.challengeTargets(index, myRank, level, blocked)) do
            local target = list[rank]
            table.insert(options, { string.format('Challenge rank %d: %s (level %d)', rank, trainerName(target), xi.pankration.rankLevel(index, rank)), function(p)
                xi.pankration.bookChallenge(p, index, rank)
            end })
        end

        if cage.key == 'diablo' and myRank == 1 then
            table.insert(options, { 'Challenge for the Diablo title', xi.pankration.bookChampionBout })
        end
    elseif xi.pankration.champion() ~= id then
        table.insert(options, { string.format('Join the %s ladder', ladder.name), function(p)
            xi.pankration.joinLadder(p, index)
        end })
    end

    table.insert(options, { 'Standings', function(p)
        xi.pankration.showStandings(p, index)
        if cage.key == 'diablo' then
            system(p, championLine())
        end
    end })

    if myIndex == index then
        table.insert(options, { 'Leave the ladder', xi.pankration.leaveLadder })
    end

    table.insert(options, { 'Never mind', function(p)
    end })

    local title = string.format('%s ladder, levels %d to %d', ladder.name, ladder.low, ladder.high)
    if myIndex == index then
        if myRank > ladder.ranks then
            title = string.format('%s: you\'re below rank %d', title, ladder.ranks)
        else
            title = string.format('%s: you\'re rank %d', title, myRank)
        end
    end

    sendMenu(player, { title = title, options = options })
end

local ladderCommand = {}
ladderCommand.cmdprops = { permission = 0, parameters = 's' }

ladderCommand.onTrigger = function(player, which)
    local owed = xi.pankration.payOwed(player)
    if owed then
        system(player, owed)
    end

    local news = xi.pankration.ladderNews(player)
    if news then
        system(player, news)
    end

    local index = which and xi.pankration.ladderIndex(string.lower(which))
    if index then
        xi.pankration.showStandings(player, index)
        return
    end

    local id = player:getID()
    for i, ladder in ipairs(xi.pankration.ladders) do
        local list = xi.pankration.ladderRanks(i)
        local top  = {}
        for rank = 1, math.min(3, #list) do
            table.insert(top, string.format('%d. %s', rank, trainerName(list[rank])))
        end

        local mine = xi.pankration.ladderRankOf(i, id)
        local you  = ''
        if mine then
            you = mine > ladder.ranks and ' You: below the last rank.' or string.format(' You: rank %d.', mine)
        end

        system(player, string.format('%s (%s cage): %s.%s', ladder.name, xi.pankration.cages[ladder.cage].name, table.concat(top, ', '), you))
    end

    system(player, championLine())
    system(player, '!pitladder <novice, veteran, master or champion> shows a ladder\'s top 5. Its cage\'s registrar books challenges.')
end

xi.module.registerCommand('pitladder', ladderCommand)
