-----------------------------------
-- XI: Forever Offline: Ballista on demand, the way in (2026-12-21): the !pvp command, and "Play now" at the city
-- Pursuivants (Ru'Lude Gardens, Port Bastok, Windurst Waters, Northern San d'Oria, Aht Urhgan Whitegate).
-- !ballista stays the GM command of the match engine.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('ballista_menu')

xi = xi or {}
xi.ballista = xi.ballista or {}

local config = xi.ballista.config

-- What each player picked last, so the menu opens on it.
local picks = {}

local function picksOf(player)
    local id = player:getID()
    picks[id] = picks[id] or { cap = 0, size = 4, minutes = 15 }
    return picks[id]
end

local function show(player, menu)
    -- One menu closes before the next opens.
    player:timer(100, function(timed)
        timed:customMenu(xi.pankration and xi.pankration.fitMenu and xi.pankration.fitMenu(timed, menu) or menu)
    end)
end

local function capName(cap)
    return cap == 0 and 'No cap' or string.format('Level %d', cap)
end

local openMain

-- A list of values to pick one from, then back to the main menu.
local function choose(player, title, values, name, onPick)
    local options = {}
    for _, value in ipairs(values) do
        local function pick(chooser)
            onPick(picksOf(chooser), value)
            openMain(chooser)
        end

        table.insert(options, { name(value), pick })
    end

    show(player, { title = title, options = options })
end

local function close()
end

local function start(player)
    local isOpen, why = xi.ballista.open(player, picksOf(player))
    if not isOpen then
        xi.ballista.say(player, string.format('[Ballista] Not now: %s.', why))
        return
    end

    local match = xi.ballista.match
    if match.size < match.asked then
        xi.ballista.say(player, string.format('[Ballista] Only %d a side: too few bots of this level are free.', match.size))
    end

    xi.ballista.say(player, '[Ballista] Off to the field. Your squad waits here. /quarry digs, a kill opens the rook, then throw your petras at it.')
end

local function chooseSize(player)
    choose(player, 'Players a side', config.teamSizes, tostring, function(pick, value)
        pick.size = value
    end)
end

local function chooseCap(player)
    choose(player, 'Level cap', config.levelCaps, capName, function(pick, value)
        pick.cap = value
    end)
end

local function minutesName(value)
    return string.format('%d min', value)
end

local function chooseMinutes(player)
    choose(player, 'Match length', config.minutes, minutesName, function(pick, value)
        pick.minutes = value
    end)
end

local function openOffer(player)
    local pick = picksOf(player)
    show(player,
    {
        title   = 'Ballista: a match against bots',
        options =
        {
            { 'Start', start },
            { string.format('Side: %d players', pick.size), chooseSize },
            { string.format('Cap: %s', capName(pick.cap)), chooseCap },
            { string.format('Time: %s', minutesName(pick.minutes)), chooseMinutes },
            { 'Close', close },
        },
    })
end

local function leave(player)
    local hasLeft, why = xi.ballista.leave(player)
    if not hasLeft then
        xi.ballista.say(player, string.format('[Ballista] Not now: %s.', why))
    end
end

local function openRunning(player, match)
    local options = {}
    if match.players[player:getID()] then
        table.insert(options, { 'Leave the match', leave })
    elseif match.phase ~= 'ended' then
        for teamIdx = 0, 1 do
            local function join(chooser)
                local hasJoined, why = xi.ballista.join(chooser, teamIdx)
                if not hasJoined then
                    xi.ballista.say(chooser, string.format('[Ballista] Not now: %s.', why))
                end
            end

            local players, bots = xi.ballista.counts(teamIdx)
            table.insert(options, { string.format('Join %s (%d+%d bots)', xi.ballista.teamName[teamIdx], players, bots), join })
        end
    end

    table.insert(options, { 'Close', close })

    show(player, { title = string.format('Ballista: %d a side, %s', match.size, capName(match.cap)), options = options })
end

openMain = function(player)
    local match = xi.ballista.match
    if match then
        openRunning(player, match)
    else
        openOffer(player)
    end
end

xi.ballista.openMenu = openMain

xi.module.registerCommand('pvp',
{
    cmdprops =
    {
        permission = 0,
        parameters = 's',
    },

    onTrigger = function(player)
        openMain(player)
    end,
})

m:addOverride('xi.conflict.pursuivant.onTrigger', function(player, npc)
    local schedule = super

    -- No bot players on this server: there is nothing to offer beside the schedule.
    if not xi.ballista.match and not xi.ballista.bots.isAnyOnline() then
        schedule(player, npc)
        return
    end

    local function openSchedule(chooser)
        schedule(chooser, npc)
    end

    show(player,
    {
        title   = 'Ballista',
        options =
        {
            { 'Play now with bots', openMain },
            { 'Scheduled matches', openSchedule },
            { 'Close', close },
        },
    })
end)

return m
