-----------------------------------
-- XI: Forever Offline (2026-12-08, Hurami): !use
-- Use an item straight from your Mog Wardrobes, without moving it to your inventory first: Exp rings and bands, warp
-- rings, teleport earrings, anything with an enchantment. Equipment that is not worn is put on from whichever wardrobe
-- holds it (in its own slot: a ring goes on your second ring finger), the command waits for the enchantment to be
-- ready, then uses it, as the item menu would. Items in your inventory work too.
--   !use <name>        e.g.  !use echad ring   !use empress   !use warp ring
--   !use <item id>
-- Works in macros. Not in your Mog House (the game does not let you use items there either).
-- Needs the map server built with findUsableItem / useItemAt (lua_base_entity.cpp: rebuild); without it the command
-- says so.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('use_command')

local BAGS = { [0] = 'inventory', [8] = 'Mog Wardrobe', [10] = 'Mog Wardrobe 2', [11] = 'Mog Wardrobe 3', [12] = 'Mog Wardrobe 4',
               [13] = 'Mog Wardrobe 5', [14] = 'Mog Wardrobe 6', [15] = 'Mog Wardrobe 7', [16] = 'Mog Wardrobe 8' }
local MAX_WAIT = 120          -- seconds the command keeps trying (an Exp ring's enchantment is ready a few seconds after it goes on)

local function say(player, text)
    player:printToPlayer('[Use] ' .. text, xi.msg.channel.SYSTEM_3)
end

local function pretty(name)
    return (string.gsub(string.lower(name), '_', ' '))
end

-- the items a text can mean: an id, an exact name, or every name that contains it (the player's usable ones first)
local function candidates(player, text)
    local id = tonumber(text)
    if id then
        return { { name = 'item ' .. id, id = id } }
    end

    local word = string.upper((string.gsub(text, '[%s%-%.\']+', '_')))
    if word == '' or type(xi.item) ~= 'table' then
        return {}
    end

    if type(xi.item[word]) == 'number' then
        return { { name = word, id = xi.item[word] } }
    end

    local hits = {}
    for name, itemId in pairs(xi.item) do
        if type(itemId) == 'number' and string.find(name, word, 1, true) then
            hits[#hits + 1] = { name = name, id = itemId }
        end
    end

    table.sort(hits, function(a, b)
        return a.name < b.name
    end)

    return hits
end

local function tryUse(player, name, place, tries)
    if not player then
        return
    end

    local info = player:findUsableItem(place.id)
    if info == nil then
        say(player, string.format('Your %s is gone from your bags.', pretty(name)))
        return
    end

    local result = player:useItemAt(info.container, info.slot)
    if result == 'used' then
        return
    elseif result == 'equipped' then
        local now = player:findUsableItem(place.id)
        local wait = now and now.wait or 0
        say(player, string.format('Put on your %s from your %s%s.', pretty(name), BAGS[info.container] or 'bags',
            wait > 0 and string.format('; using it in %d second%s', wait, wait == 1 and '' or 's') or ''))
    elseif result == 'wait' then
        if tries == 0 then
            say(player, string.format('Your %s is not ready yet: using it in %d second%s.', pretty(name), info.wait, info.wait == 1 and '' or 's'))
        end
    elseif result == 'busy' and tries < MAX_WAIT then
        -- (casting, another item, a cutscene: try again in a moment)
    else
        local why = {
            ['mog house']  = 'items cannot be used in your Mog House',
            ['no charges'] = 'it has no charges left',
            ['blocked']    = 'that equipment slot is locked right now',
            ['none']       = 'it cannot be used',
            ['busy']       = 'you are busy (try again in a moment)',
        }
        say(player, string.format('Your %s was not used: %s.', pretty(name), why[result] or result))
        return
    end

    if tries >= MAX_WAIT then
        say(player, string.format('Your %s was still not ready after %d seconds; try !use again later.', pretty(name), MAX_WAIT))
        return
    end

    player:timer(1000, function(p)
        tryUse(p, name, place, tries + 1)
    end)
end

local command = {}
command.cmdprops = { permission = 0, parameters = 's' } -- every player, on their own character

command.onTrigger = function(player, text)
    if type(player.findUsableItem) ~= 'function' or type(player.useItemAt) ~= 'function' then
        say(player, 'This needs the map server rebuilt with the !use support (findUsableItem).')
        return
    end

    text = string.match(text or '', '^%s*(.-)%s*$')
    if text == '' then
        say(player, 'Use an item from your inventory or any Mog Wardrobe: !use <name>, e.g. !use echad ring, !use empress band.')
        return
    end

    local hits   = candidates(player, text)
    local mine   = {}
    for _, hit in ipairs(hits) do
        if player:findUsableItem(hit.id) ~= nil then
            mine[#mine + 1] = hit
        end
    end

    if #mine == 0 then
        if #hits == 0 then
            say(player, string.format('No item called "%s".', text))
        else
            say(player, string.format('You have no usable "%s" in your inventory or Mog Wardrobes.', text))
        end

        return
    end

    if #mine > 1 then
        local shown = {}
        for i = 1, math.min(6, #mine) do
            shown[i] = pretty(mine[i].name)
        end

        say(player, 'Which one? ' .. table.concat(shown, ', ') .. (#mine > 6 and ' ...' or ''))
        return
    end

    tryUse(player, mine[1].name, mine[1], 0)
end

xi.module.registerCommand('use', command)

return m
