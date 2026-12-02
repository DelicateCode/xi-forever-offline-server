-----------------------------------
-- XI: Forever Offline (2026-12-01, the user: "lets see if theres any other spare icons so perma randomized can have
-- their own icon"): GM test command. Shows one candidate name mark at a time on your own character, in place of its
-- mode mark, so we can see which marks the game draws (and which picture of its icon sheet each one uses).
--   !marktest 1-9   one candidate (the list below)
--   !marktest 0     off: your usual marks again
-- Look at your own name (and the party list) after each one. Only a test: nothing is saved (a local variable).
-- A command and nothing else, so there is no Module:new here (a module without overrides is an error line at start).
-----------------------------------

local CANDIDATES =
{
    'Monstrosity sword and shield (team bit 0x08)',
    'team value 0x10',
    'team value 0x20',
    'team value 0x40',
    'team value 0x80',
    'team value 2 (San d\'Oria allegiance)',
    'team value 3 (Bastok allegiance)',
    'team value 4 (Windurst allegiance)',
    'auto-party flag',
}

local command = {}
command.cmdprops = { permission = 1, parameters = 'i' } -- GMs

command.onTrigger = function(player, n)
    n = tonumber(n) or -1
    if n < 0 or n > #CANDIDATES then
        player:printToPlayer('!marktest 1-' .. #CANDIDATES .. ' shows one candidate name mark on you; !marktest 0 turns it off.',
            xi.msg.channel.SYSTEM_3)
        return
    end

    player:setLocalVar('[HC]MarkTest', n)
    -- send your status again now (as hardcore.lua does when a mode starts), so the mark changes at once
    pcall(function()
        player:setCostume(player:getCostume())
    end)
    if n == 0 then
        player:printToPlayer('Mark test off: your usual marks are back.', xi.msg.channel.SYSTEM_3)
    else
        player:printToPlayer(string.format('Mark test %d of %d: %s. What shows beside your name?', n, #CANDIDATES,
            CANDIDATES[n]), xi.msg.channel.SYSTEM_3)
    end
end

xi.module.registerCommand('marktest', command)
