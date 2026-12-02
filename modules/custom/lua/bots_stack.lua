-- Bot players stack their bags (2026-12-01). AddItem always takes a new slot; a real player's game then asks the server
-- to sort (packet 0x03A). A bot has no game window, so nothing ever asked and its bag filled with loose singles.
-- This does it from Lua: the loose stacks of an item are taken out and put back as full ones.
-- Left alone: worn, in a bazaar, in a trade or synthesis (anything not FREE), signed or otherwise special (exdata),
-- Rare, and full stacks. If the counts ever do not add up it says so and turns itself off until the next start.
local S = {}

local EVERY = { 5 * 60, 10 * 60 } -- seconds between two looks at one bot's bag (a new random wait each time)
local PER_SECOND = 5              -- bags looked at in one second, all bots together (the others wait their turn)
local MAX_MOVES = 40              -- about how many loose stacks one look puts together (the rest at its next look)
local second, looked = 0, 0
local nextAt = {}
local off = false

local function plain(item)
    if item:state() ~= xi.itemState.FREE or bit.band(item:getFlag(), xi.itemFlag.RARE) ~= 0 then
        return false
    end

    for _, byte in pairs(item:getExDataRaw() or {}) do
        if byte ~= 0 then
            return false
        end
    end

    return true
end

local function give(bot, id, qty)
    local ok, item = pcall(bot.addItem, bot, id, qty)
    return ok and item ~= nil and item ~= false
end

-- what is in the bag: { [item id] = how many }, and whether any stack is larger than it may be
local function contents(bot)
    local sum, tooBig = {}, false
    for _, r in ipairs(BotInventory(bot:getID()) or {}) do
        sum[r.id] = (sum[r.id] or 0) + r.qty
        tooBig = tooBig or r.qty > r.stack
    end

    return sum, tooBig
end

-- the bag places its gear points at
local function wornSlots(bot)
    local worn = {}
    for equipSlot = 0, 15 do
        local item = bot:getStorageItem(0, 0, equipSlot)
        if item and item:getLocationID() == xi.inv.INVENTORY then
            worn[item:getSlotID()] = true
        end
    end

    return worn
end

-- one item id; true when its loose stacks were put together
local function merge(bot, id, stacks, size)
    local before, taken, whole = bot:getItemCount(id), 0, true
    for _, s in ipairs(stacks) do
        local ok, done = pcall(bot.delItemAt, bot, id, s.qty, xi.inv.INVENTORY, s.slot)
        if not ok or not done then
            whole = false
            break -- (what was taken so far goes back below)
        end

        taken = taken + s.qty
    end

    local left = taken
    while left > 0 do
        local n = math.min(left, size)
        if not give(bot, id, n) then
            break
        end

        left = left - n
    end

    local after = bot:getItemCount(id)
    if left > 0 or after ~= before then
        off = true
        print(string.format('[bots] bag stacking is off until restart: %s had %d of item %d, now %d (%d not put back)',
            bot:getName(), before, id, after, left))
        return false
    end

    return whole
end

-- stacks a bot's bag now; returns the slots it freed
function S.stack(bot)
    -- (bot players only: never a real player's bag)
    if off or type(BotInventory) ~= 'function' or type(BotIsBot) ~= 'function' or not BotIsBot(bot:getID()) then
        return 0
    end

    local sizes = {}
    for _, r in ipairs(BotInventory(bot:getID()) or {}) do
        sizes[r.slot] = { id = r.id, size = r.stack }
    end

    local worn = wornSlots(bot)
    local had, bigBefore = contents(bot)
    local loose = {}
    for _, item in ipairs(bot:getItems(xi.inv.INVENTORY) or {}) do
        local id, slot, qty = item:getID(), item:getSlotID(), item:getQuantity()
        local row = sizes[slot]
        if row and row.id == id and not worn[slot] and row.size > 1 and qty > 0 and qty < row.size and plain(item) then
            local g = loose[id] or { size = row.size, total = 0 }
            g[#g + 1] = { slot = slot, qty = qty }
            g.total = g.total + qty
            loose[id] = g
        end
    end

    local freed, moves, log = 0, 0, {}
    for id, g in pairs(loose) do
        local need = math.ceil(g.total / g.size)
        if not off and need < #g and (moves == 0 or moves + #g <= MAX_MOVES) then
            moves = moves + #g
            if merge(bot, id, g, g.size) then
                freed = freed + #g - need
                local was = {}
                for i, x in ipairs(g) do
                    was[i] = x.qty
                end

                log[#log + 1] = string.format('item %d: %s -> %d stack%s, %d in all', id, table.concat(was, '+'), need, need > 1 and 's' or '', g.total)
            end
        end
    end

    -- the whole bag against what it was: the same items, the same amounts, nothing new, nothing gone
    if moves > 0 and not off then
        local has, big = contents(bot)
        local same = bigBefore or not big
        for id, n in pairs(had) do
            same = same and has[id] == n
        end

        for id in pairs(has) do
            same = same and had[id] ~= nil
        end

        if not same then
            off = true
            print('[bots] bag stacking is off until restart: the bag of ' .. bot:getName() .. ' is not what it was')
        elseif #log > 0 then
            print(string.format('[bots] %s stacked its bag, contents checked: %s', bot:getName(), table.concat(log, '; ')))
        end
    end

    return freed
end

-- called every think: looks now and then, never in a fight, while casting, or dead
function S.check(bot)
    local id, t = bot:getID(), os.time()
    if off then
        return 0
    end

    if not nextAt[id] then
        nextAt[id] = t + math.random(5, EVERY[2]) -- (spread out: not every bot at once)
        return 0
    end

    if t < nextAt[id] or bot:isEngaged() or bot:isDead()
        or (xi.bots and xi.bots.isCasting and xi.bots.isCasting(bot)) then
        return 0
    end

    if t ~= second then
        second, looked = t, 0
    end

    if looked >= PER_SECOND then
        return 0 -- (busy second: it tries again at its next think)
    end

    looked = looked + 1
    nextAt[id] = t + math.random(EVERY[1], EVERY[2])
    return S.stack(bot)
end

return S
