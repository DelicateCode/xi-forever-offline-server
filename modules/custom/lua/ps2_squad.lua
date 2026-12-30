-----------------------------------
-- Squad controls for the in-game menu. All orders go through !squad.
-----------------------------------
local squadMenu = {}

-- A menu can stay open across a command reload or a change in jail status.
local function available(player, ui)
    if player:isJailed() then
        ui.say(player, 'Squad commands are unavailable in jail.')
        return false
    end

    if
        not ui.command('squad') or
        type(xi.squad) ~= 'table' or
        type(xi.squad.command) ~= 'function' or
        type(GetSquad) ~= 'function'
    then
        ui.say(player, 'Squad controls are unavailable in this world.')
        return false
    end

    return true
end

function squadMenu.hints(player, ui)
    ui.say(player, 'Create a mate with !ps2 new Mira WHM. Change slot 1 with !ps2 job 1 WAR, !ps2 sub 1 MNK or !ps2 rename 1 Lio.')
end

-- Always look in this player's current roster. Never forward a party bot,
-- a name, an old slot assignment or an empty slot as a menu target.
function squadMenu.find(player, ui, slot, expected)
    if not available(player, ui) then
        return nil
    end

    for _, mate in ipairs(GetSquad(player:getID())) do
        if tostring(mate.slot) == slot and (not expected or mate.id == expected) then
            return mate
        end
    end

    ui.say(player, 'Check your squad slots with !ps2 squad. The roster may have changed.')
    return nil
end

local function validName(name)
    return #name >= 3 and #name <= 15 and name:match('^[A-Za-z]+$')
end

function squadMenu.edit(player, ui, action, words)
    if not available(player, ui) then
        return
    end

    local first = words[2] or ''
    local value = words[3] or ''
    local job = value:match('^[A-Za-z][A-Za-z][A-Za-z]$')
    if action == 'new' then
        local level = words[4]
        if
            #words > 4 or
            not validName(first) or
            not job or
            (level and (not level:match('^[1-9]%d?$') or tonumber(level) > 12))
        then
            ui.say(player, 'Use !ps2 new Mira WHM or !ps2 new Mira WHM 5. Names are 3-15 letters. Levels are 1-12.')
            return
        end

        xi.squad.command(player, 'new', first, job:upper(), level)
        return
    end

    if
        #words ~= 3 or
        not first:match('^[1-9]%d?$') or
        not (
            (action == 'rename' and validName(value)) or
            (action == 'job' and job) or
            (action == 'sub' and (job or value:lower() == 'none'))
        )
    then
        squadMenu.hints(player, ui)
        return
    end

    if squadMenu.find(player, ui, first) then
        xi.squad.command(player, action, first, job and action ~= 'rename' and job:upper() or value)
    end
end

local function order(ui, action, argument, mateId)
    return function(player)
        if mateId then
            if not squadMenu.find(player, ui, argument, mateId) then
                return
            end
        elseif not available(player, ui) then
            return
        end

        xi.squad.command(player, action, argument)
    end
end

function squadMenu.members(player, ui, back, gambitsOnly, selectedId, page)
    if not available(player, ui) then
        return
    end

    local roster = GetSquad(player:getID())
    if #roster == 0 then
        ui.say(player, 'No squad mates yet. Try /say !ps2 new Mira WHM.')
        back(player)
        return
    end

    local options = {}
    local selected
    for index, mate in ipairs(roster) do
        local id = mate.id
        if id == selectedId then
            selected = index
        end

        local function members(p)
            squadMenu.members(p, ui, back, gambitsOnly, id)
        end

        local slot = tostring(mate.slot)
        local originalName = mate.name
        local name = tostring(originalName):gsub('[^A-Za-z]', ''):sub(1, 15)
        local label = string.format('%s %s', slot, name)
        local function member(p)
            -- Never show actions under a stale name or silently drop a
            -- Gambits selection if the slot changed while the list was open.
            local current = squadMenu.find(p, ui, slot, id)
            if not current or current.name ~= originalName then
                members(p)
                return
            end

            if gambitsOnly then
                ui.gambits.member(p, ui, slot, id, members)
                return
            end

            local function gambits(target)
                ui.gambits.member(target, ui, slot, id, member)
            end

            ui.menu(p, label,
            {
                { 'Call', order(ui, 'call', slot, id) },
                { 'Dismiss', order(ui, 'dismiss', slot, id) },
                { 'Levels', order(ui, 'levels', slot, id) },
                { 'Gear', order(ui, 'gear', slot, id) },
                { 'Gambits', gambits },
                { 'Back', members },
            })
        end

        table.insert(options, { label, member })
    end

    local function refresh(p, nextPage)
        squadMenu.members(p, ui, back, gambitsOnly, nil, nextPage)
    end

    table.insert(options, { 'Back', back })
    ui.menu(player, 'Squad members', options, page, selected, refresh)
end

function squadMenu.open(player, ui)
    if not available(player, ui) then
        return
    end

    if #GetSquad(player:getID()) == 0 then
        ui.say(player, 'No squad mates yet. Try /say !ps2 new Mira WHM.')
        ui.home(player)
        return
    end

    squadMenu.hints(player, ui)
    local function back(p)
        squadMenu.open(p, ui)
    end

    local function members(p)
        squadMenu.members(p, ui, back)
    end

    local function orders(p)
        ui.menu(p, 'Squad orders',
        {
            { 'Attack target', order(ui, 'attack') },
            { 'Stop fighting', order(ui, 'stop') },
            { 'Follow close', order(ui, 'follow', 'close') },
            { 'Follow normal', order(ui, 'follow', 'normal') },
            { 'Follow far', order(ui, 'follow', 'far') },
            { 'Back', back },
        })
    end

    local function dismissAll(p)
        ui.menu(p, 'Dismiss all mates?',
        {
            { 'Confirm', order(ui, 'dismiss', 'all') },
            { 'Back', back },
        })
    end

    ui.menu(player, 'Squad',
    {
        { 'Members', members },
        { 'Call all', order(ui, 'call', 'all') },
        { 'Orders', orders },
        { 'Status', order(ui, 'list') },
        { 'Dismiss all', dismissAll },
        { 'Back', ui.home },
    })
end

return squadMenu
