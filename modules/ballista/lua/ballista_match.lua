-----------------------------------
-- XI: Forever Offline: Ballista on demand, one match from start to end (2026-12-21).
-- One match at a time, in Diorama Abdhaljs-Ghelsba, run on the engine's private match (scripts/globals/conflict/
-- diorama.lua). A player opens it with !pvp, bot players fill both sides, and any real player can take a bot's place.
--
--   forming  everyone is sent to the field and seated as they arrive
--   playing  the engine runs the briefing and the match
--   ended    rewards are paid, and everyone goes back where they came from
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('ballista_match')

xi = xi or {}
xi.ballista = xi.ballista or {}

local config = xi.ballista.config
local fieldZone = xi.ballista.ZONE

-- Where to send a player home to. Character variables, so a disconnect or a restart does not strand anyone.
local backVar =
{
    ZONE = '[Ballista]BackZone',
    X    = '[Ballista]BackX',
    Y    = '[Ballista]BackY',
    Z    = '[Ballista]BackZ',
    ROT  = '[Ballista]BackRot',
}

-- Real players online, so a new match can be told to them. Filled as they come in.
xi.ballista.online = xi.ballista.online or {}

local function say(player, text)
    player:printToPlayer(text, xi.msg.channel.SYSTEM_3)
end

xi.ballista.say = say

xi.ballista.isBot = function(id)
    return type(BotIsBot) == 'function' and BotIsBot(id) == true
end

local function announce(text, except)
    for id in pairs(xi.ballista.online) do
        local player = GetPlayerByID(id)
        if player and id ~= except then
            say(player, text)
        end
    end
end

local function conflictHere()
    local zone = GetZone(fieldZone)
    return zone and zone:getConflict() or nil
end

-----------------------------------
-- Travel
-----------------------------------
local function rememberPlace(player)
    -- The field itself is never the way home: a second match in a row keeps the first match's place.
    if player:getZoneID() == fieldZone then
        return
    end

    local pos = player:getPos()
    player:setCharVar(backVar.ZONE, player:getZoneID())
    -- Character variables are whole numbers, so the spot is kept in hundredths.
    player:setCharVar(backVar.X, math.floor(pos.x * 100))
    player:setCharVar(backVar.Y, math.floor(pos.y * 100))
    player:setCharVar(backVar.Z, math.floor(pos.z * 100))
    player:setCharVar(backVar.ROT, pos.rot)
end

local function sendHome(player)
    if player:getZoneID() ~= fieldZone then
        return
    end

    local zoneId = player:getCharVar(backVar.ZONE)
    if zoneId == 0 then
        -- No place kept: Ru'Lude Gardens, where the field's own Pursuivant sends you.
        player:setPos(0, 3, -9, 192, xi.zone.RULUDE_GARDENS)
        return
    end

    local x   = player:getCharVar(backVar.X) / 100
    local y   = player:getCharVar(backVar.Y) / 100
    local z   = player:getCharVar(backVar.Z) / 100
    local rot = player:getCharVar(backVar.ROT)
    for _, name in pairs(backVar) do
        player:setCharVar(name, 0)
    end

    player:setPos(x, y, z, rot, zoneId)
end

xi.ballista.sendHome = sendHome

-- Puts a character at its side's camp, spread out so nobody stands inside another.
xi.ballista.sendToCamp = function(entity, teamIdx, place)
    local camp  = xi.ballista.camps[teamIdx]
    local angle = place * 0.9
    local away  = 1 + place * 0.35
    local x     = camp.x + math.cos(angle) * away
    local z     = camp.z + math.sin(angle) * away

    if xi.navguard then
        xi.navguard.setPos(entity, x, camp.y, z, 0, fieldZone, camp)
    else
        entity:setPos(x, camp.y, z, 0, fieldZone)
    end
end

-----------------------------------
-- Who may play
-----------------------------------
-- nil, or why this player cannot go to a match now.
xi.ballista.whyNot = function(player)
    if player:isDead() then
        return 'you are knocked out'
    elseif player:isEngaged() or player:hasEnmity() then
        return 'you are in a fight'
    elseif player:getBattlefield() or player:getInstance() then
        return 'finish the battle you are in first'
    elseif player:getConflictEntry() then
        return 'you are already in a match'
    elseif player:inMogHouse() then
        return 'come out of your Mog House first'
    elseif player:hasStatusEffect(xi.effect.LEVEL_SYNC) then
        return 'leave the party\'s Level Sync first'
    end

    return nil
end

-----------------------------------
-- The match
-----------------------------------
xi.ballista.sideOf = function(id)
    local match = xi.ballista.match
    if not match then
        return nil
    end

    local member = match.bots[id] or match.players[id]
    return member and member.team or nil
end

local function countSide(members, teamIdx)
    local count = 0
    for _, member in pairs(members) do
        if member.team == teamIdx then
            count = count + 1
        end
    end

    return count
end

xi.ballista.counts = function(teamIdx)
    local match = xi.ballista.match
    return countSide(match.players, teamIdx), countSide(match.bots, teamIdx)
end

-- Every place is numbered, so campers do not share a spot.
local function nextPlace(match)
    match.placed = match.placed + 1
    return match.placed
end

local function addBot(match, bot, teamIdx)
    match.bots[bot:getID()] =
    {
        team  = teamIdx,
        place = nextPlace(match),
        role  = xi.ballista.bots.roleFor(bot, match, teamIdx),
    }
    xi.ballista.bots.enlist(bot, match.bots[bot:getID()])
end

local function addPlayer(match, player, teamIdx)
    rememberPlace(player)
    match.players[player:getID()] = { team = teamIdx, place = nextPlace(match), seen = GetSystemTime() }

    -- After the menu has closed: a menu still open would hold the player at the old place.
    player:timer(1500, function(timed)
        if xi.ballista.match == match and match.players[timed:getID()] then
            xi.ballista.sendToCamp(timed, teamIdx, match.players[timed:getID()].place)
        end
    end)
end

-- Opens a match for this player. options: { cap, size, minutes }. False and the reason when it cannot.
xi.ballista.open = function(player, options)
    if xi.ballista.match then
        return false, 'a match is already on'
    end

    local why = xi.ballista.whyNot(player)
    if why then
        return false, why
    end

    local zone = GetZone(fieldZone)
    if not zone then
        return false, 'the field is closed (Diorama Abdhaljs-Ghelsba is not running on this server)'
    end

    if zone:getConflict() and xi.conflict.isMatchUnderway(zone) then
        return false, 'another match is using the field'
    end

    -- Without a cap the bots are picked around your own level.
    local level = options.cap > 0 and options.cap or player:getMainLvl()
    local bots  = xi.ballista.bots.pick(options.size * 2 - 1, level, options.cap > 0)
    if #bots == 0 then
        return false, string.format('no bot player of about level %d is free right now', level)
    end

    -- Even sides: with too few bots free the match is smaller.
    if #bots % 2 == 0 then
        table.remove(bots)
    end

    local size = (#bots + 1) / 2

    local session = xi.conflict.diorama.openSession(zone, { mcId = player:getID(), levelCap = options.cap })
    local rules   = session.rules
    rules.briefingSeconds      = config.briefingSeconds
    rules.matchSeconds         = options.minutes * 60
    rules.midMatchEntry        = true
    rules.entryCancel          = true
    rules.tempItemDistribution = true
    rules.rooks                = config.rookMask

    if not xi.conflict.diorama.openEntries(session) then
        xi.conflict.diorama.sessions[fieldZone] = nil
        return false, 'the field could not be opened'
    end

    local match =
    {
        phase    = 'forming',
        session  = session,
        cap      = options.cap,
        level    = level,
        size     = size,
        asked    = options.size,
        minutes  = options.minutes,
        openedAt = GetSystemTime(),
        players  = {},
        bots     = {},
        placed   = 0,
    }
    xi.ballista.match = match

    addPlayer(match, player, 0)
    for index, bot in ipairs(bots) do
        -- 1, 0, 1, 0 ...: you are the first on side 0.
        addBot(match, bot, index % 2)
    end

    announce(string.format('[Ballista] %s opened a match: %d a side, %s, %d minutes. Type !pvp to join.', player:getName(), size,
        options.cap > 0 and string.format('level %d', options.cap) or 'no level cap', options.minutes), player:getID())

    return true
end

-- Takes a bot out of the match and sends it back to its own life.
local function releaseBot(match, id)
    match.bots[id] = nil

    local bot = GetPlayerByID(id)
    if bot then
        local entry = bot:getConflictEntry()
        if entry then
            entry:leave()
        end

        xi.ballista.bots.discharge(bot)
    end
end

-- A real player joins a side, in a bot's place when the side is full. False and the reason when it cannot.
xi.ballista.join = function(player, teamIdx)
    local match = xi.ballista.match
    if not match or match.phase == 'ended' then
        return false, 'there is no match to join'
    end

    local why = xi.ballista.whyNot(player)
    if why then
        return false, why
    end

    local conflict = conflictHere()
    if conflict and conflict:hasPlayerLeft(player) then
        return false, 'you left this match, so you can only join the next one'
    end

    local players, bots = xi.ballista.counts(teamIdx)
    if players + bots >= match.size then
        local out = xi.ballista.bots.leastUseful(match, teamIdx)
        if not out then
            return false, string.format('the %s have no place left', xi.ballista.teamName[teamIdx])
        end

        releaseBot(match, out)
    end

    addPlayer(match, player, teamIdx)
    announce(string.format('[Ballista] %s joins the %s.', player:getName(), xi.ballista.teamName[teamIdx]), player:getID())

    return true
end

local function finish(match)
    match.phase   = 'ended'
    match.homeAt  = GetSystemTime() + config.returnSeconds
end

-- Gives up a place. The match goes on while another real player is in it.
xi.ballista.leave = function(player)
    local match = xi.ballista.match
    if not match or not match.players[player:getID()] then
        return false, 'you are not in a match'
    end

    local entry = player:getConflictEntry()
    if entry then
        entry:leave()
    end

    match.players[player:getID()] = nil
    sendHome(player)

    return true
end

-----------------------------------
-- Rewards
-----------------------------------
xi.ballista.experienceFor = function(level, minutes)
    local amount = 0
    for _, row in ipairs(config.experience) do
        if level >= row.level then
            amount = row.exp
        end
    end

    return math.floor(amount * math.min(minutes, 30) / 30)
end

local function payRewards(match, conflict)
    local winner = conflict:getWinningTeam()

    for id, member in pairs(match.players) do
        local player = GetPlayerByID(id)
        local entry  = player and player:getConflictEntry() or nil
        if entry then
            local earned = entry:getPoints()
            local share  = (GetSystemTime() - (member.playingSince or GetSystemTime())) / (match.minutes * 60)

            local isIdle = earned < config.rewardMinimumPoints and share < config.rewardMinimumShare
            if isIdle then
                say(player, '[Ballista] You did not play long enough for a reward.')
            else
                local bonus  = config.points.draw
                local result = 'a draw'
                if winner ~= nil then
                    bonus  = winner == member.team and config.points.win or config.points.lose
                    result = winner == member.team and 'a win' or 'a loss'
                end

                local before = player:getCurrency('ballista_point')
                player:addCurrency('ballista_point', earned + bonus, xi.settings.main.CAP_CURRENCY_BALLISTA)
                local after = player:getCurrency('ballista_point')

                local experience = xi.ballista.experienceFor(player:getMainLvl(), match.minutes)

                say(player, string.format('[Ballista] %s: %d Ballista Points (%d in the match, %d for the result). You have %d.', result:gsub('^%l', string.upper),
                    after - before, earned, bonus, after))

                match.experience     = match.experience or {}
                match.experience[id] = experience
            end
        end
    end
end

-- Paid once the level cap is off, so it goes to the job at its real level.
local function payExperience(match, player)
    local amount = match.experience and match.experience[player:getID()] or 0
    if amount > 0 then
        match.experience[player:getID()] = nil
        player:addExp(amount)
    end
end

-----------------------------------
-- Once a second
-----------------------------------
-- Seats everyone who has reached the field. True when nobody is still on the way.
local function seat(match, conflict)
    local waiting = 0
    for _, members in ipairs({ match.players, match.bots }) do
        for id, member in pairs(members) do
            local character = GetPlayerByID(id)
            if
                character and
                character:getZoneID() == fieldZone and
                not character:isInEvent()
            then
                if not character:getConflictEntry() then
                    if conflict:addPlayer(character, member.team) then
                        member.seated = true
                    else
                        waiting = waiting + 1
                    end
                end
            else
                waiting = waiting + 1
            end
        end
    end

    return waiting == 0
end

-- Gone from the field for good: a warp, a log out. A bot takes over from the next one who wants in, not here.
local function dropAbsentPlayers(match, t)
    for id, member in pairs(match.players) do
        local player = GetPlayerByID(id)
        if player and player:getZoneID() == fieldZone then
            member.seen = t
        elseif t - member.seen > config.awaySeconds then
            match.players[id] = nil
        end
    end
end

-- A place a real player gave up goes to another bot, while there is enough of the match left to walk there.
local function refill(match, t)
    if
        t < (match.refillAt or 0) or
        next(match.players) == nil or
        not match.session.matchEnd or
        match.session.matchEnd - t < 60
    then
        return
    end

    match.refillAt = t + 10

    for teamIdx = 0, 1 do
        local players, bots = xi.ballista.counts(teamIdx)
        if players + bots < match.size then
            local bot = xi.ballista.bots.pick(1, match.level, match.cap > 0)[1]
            if bot then
                addBot(match, bot, teamIdx)
            end
        end
    end
end

local function closeMatch(match)
    -- Called off before the end: the engine's match goes too, or the field would stay taken.
    local conflict = conflictHere()
    if conflict and conflict:getState() <= xi.conflictState.ACTIVE then
        conflict:setCombatEnabled(false)
        conflict:setState(xi.conflictState.CANCELLED)
    end

    for id in pairs(match.bots) do
        releaseBot(match, id)
    end

    for id in pairs(match.players) do
        local player = GetPlayerByID(id)
        if player then
            local entry = player:getConflictEntry()
            if entry then
                entry:leave()
            end

            payExperience(match, player)
            sendHome(player)
        end
    end

    xi.conflict.diorama.sessions[fieldZone] = nil
    xi.ballista.match = nil
end

local function tickForming(match, conflict, t)
    local allHere = seat(match, conflict)
    local waited  = t - match.openedAt
    local present = false
    for id in pairs(match.players) do
        local player = GetPlayerByID(id)
        present = present or (player ~= nil and player:getConflictEntry() ~= nil)
    end

    if not present then
        if waited > config.cancelSeconds then
            closeMatch(match)
        end

        return
    end

    if not allHere and waited < config.arriveSeconds then
        return
    end

    if xi.conflict.diorama.startMatch(match.session) then
        match.phase = 'playing'
    else
        closeMatch(match)
    end
end

local function tickPlaying(match, conflict, t)
    if match.session.phase == xi.conflict.diorama.phase.ENDED then
        payRewards(match, conflict)
        finish(match)
        return
    end

    refill(match, t)
    seat(match, conflict)

    if match.session.phase == xi.conflict.diorama.phase.MATCH then
        for _, member in pairs(match.players) do
            member.playingSince = member.playingSince or t
        end
    end

    -- Bots do not play on for nobody.
    if next(match.players) == nil then
        xi.conflict.diorama.conclude(match.session, conflict)
        finish(match)
    end
end

xi.ballista.tick = function()
    -- A player left in the field with no match (a restart, a late log in) goes home.
    local t     = GetSystemTime()
    local match = xi.ballista.match
    for id in pairs(xi.ballista.online) do
        local player = GetPlayerByID(id)
        if
            player and
            player:getZoneID() == fieldZone and
            player:getCharVar(backVar.ZONE) ~= 0 and
            not (match and match.players[id]) and
            not player:isInEvent()
        then
            sendHome(player)
        end
    end

    if not match then
        return
    end

    -- The engine's match is gone (a GM ended it, or the reservation ran out).
    local conflict = conflictHere()
    if not conflict then
        closeMatch(match)
        return
    end

    dropAbsentPlayers(match, t)

    if match.phase == 'forming' then
        tickForming(match, conflict, t)
    elseif match.phase == 'playing' then
        tickPlaying(match, conflict, t)
    elseif t >= match.homeAt then
        closeMatch(match)
    end
end

-----------------------------------
-- Hooks
-----------------------------------
-- One team, one party: teammates near the kill get Gate Breach too. The engine gives it to the killer's own party,
-- and calls this for each of them.
local spreading = false

m:addOverride('xi.conflict.onConflictGateBreach', function(entry, timeline, shortGateBreach, alreadyHadGateBreach)
    super(entry, timeline, shortGateBreach, alreadyHadGateBreach)

    local player = entry:getPlayer()
    if
        spreading or
        alreadyHadGateBreach or
        config.teamBreachRange <= 0 or
        not player or
        not xi.ballista.sideOf(player:getID())
    then
        return
    end

    spreading = true
    for _, other in ipairs(entry:getConflict():getEntries()) do
        local teammate = other:getPlayer()
        if
            teammate and
            other:getTeamIndex() == entry:getTeamIndex() and
            teammate:getID() ~= player:getID() and
            teammate:isAlive() and
            not other:hasGateBreach() and
            teammate:checkDistance(player) <= config.teamBreachRange
        then
            other:addGateBreach()
        end
    end

    spreading = false
end)

-- The rook comes up halfway between the camps, not on any of its own spots.
m:addOverride('xi.conflict.rook.emerge', function(rook, rookInfo)
    if xi.ballista.match and config.rookSpot then
        super(rook, { pos = { config.rookSpot } })
        return
    end

    super(rook, rookInfo)
end)

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    super(player, firstLogin, zoning)

    if not xi.ballista.isBot(player:getID()) then
        xi.ballista.online[player:getID()] = true
    end
end)

return m
