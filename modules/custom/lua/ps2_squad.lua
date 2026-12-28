-----------------------------------
-- Squad controls for the in-game menu. All orders go through !squad.
-----------------------------------
local squadMenu = {}

-- A menu can stay open across a command reload or a change in jail status.
local function available(player, ui)
    local command = xi.commands and xi.commands.squad
    if player:isJailed() then
        ui.say(player, 'Squad commands are unavailable in jail.')
        return false
    end

    if
        type(command) ~= 'table' or
        type(command.cmdprops) ~= 'table' or
        command.cmdprops.permission ~= 0 or
        type(command.onTrigger) ~= 'function' or
        type(xi.squad) ~= 'table' or
        type(xi.squad.command) ~= 'function' or
        type(GetSquad) ~= 'function'
    then
        ui.say(player, 'Squad controls are unavailable in this world.')
        return false
    end

    return true
end

local function order(ui, action, argument, mateId)
    return function(player)
        if not available(player, ui) then
            return
        end

        -- A slot may have been given to someone else since the menu opened.
        if mateId then
            for _, mate in ipairs(GetSquad(player:getID())) do
                if mate.id == mateId and tostring(mate.slot) == argument then
                    xi.squad.command(player, action, argument)
                    return
                end
            end

            ui.say(player, 'Your roster changed. Open the Squad menu again.')
            return
        end

        xi.squad.command(player, action, argument)
    end
end

function squadMenu.open(player, ui)
    if not available(player, ui) then
        return
    end

    local roster = GetSquad(player:getID())
    if #roster == 0 then
        ui.say(player, 'No squad mates yet. Try /say !squad new Bob WAR to create a Warrior.')
        ui.home(player)
        return
    end

    local function back(p)
        squadMenu.open(p, ui)
    end

    local function members(p)
        local options = {}
        for _, mate in ipairs(roster) do
            local id = mate.id
            local slot = tostring(mate.slot)
            local name = tostring(mate.name):gsub('[^A-Za-z]', ''):sub(1, 15)
            local label = string.format('%s %s', slot, name)
            table.insert(options, { label, function(memberPlayer)
                ui.menu(memberPlayer, label,
                {
                    { 'Call', order(ui, 'call', slot, id) },
                    { 'Dismiss', order(ui, 'dismiss', slot, id) },
                    { 'Levels', order(ui, 'levels', slot, id) },
                    { 'Gear', order(ui, 'gear', slot, id) },
                    { 'Back', members },
                })
            end })
        end

        table.insert(options, { 'Back', back })
        ui.menu(p, 'Squad members', options)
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
