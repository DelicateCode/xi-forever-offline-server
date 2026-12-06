-----------------------------------
-- FFXI Offline: bot players - gear. Used by bots.lua (and bots_growth.lua).
--
-- Like players of the era, a bot upgrades its gear as it levels: now and then in town (after a level up, a job change,
-- or every hour or so) it looks at what it wears against what its job wants at its level (bots_gear_data.lua, built by
-- build_bots_gear.py from the server's item tables and the HorizonXI market prices), wears the best it already owns,
-- and buys the upgrades it can afford: a weapon of its job's usual type, a shield (or a second katana for a Ninja),
-- armor, neck, waist, two earrings, two rings and a back piece. Real items, real gil (spent), worn for real (/check).
-- It only buys a piece that is a clear step up, and spends at most part of its gil: a thrifty or poor bot wears
-- older gear for longer, a rich one shines.
-----------------------------------
local GR = {}

local DATA_PATH   = 'modules/custom/lua/bots_gear_data'
local JOBS        = { 'WAR', 'MNK', 'WHM', 'BLM', 'RDM', 'THF', 'PLD', 'DRK', 'BST', 'BRD', 'RNG', 'SAM', 'NIN', 'DRG', 'SMN', 'BLU', 'COR', 'PUP' }
local SLOT_ORDER  = { 0, 1, 5, 4, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 }
local PAIR        = { [12] = 11, [14] = 13 } -- the second earring / ring: a different piece than the first
local SPEND_SHARE = 0.45      -- of its gil, at most, on one shopping trip
local KEEP_GIL    = 500       -- never below this
local STEP_UP     = 1.15      -- a new piece must be this much better (and at least +1 score) to be worth buying
local KEEP_AHEAD  = 15        -- (2026-12-03, DelicateCode) gear it keeps for later: up to this many levels above its own
local EVERY       = 3600      -- seconds between two looks at the auction house (sooner after a level up / job change)

local data -- false when the file is missing

local function gearData()
    if data == nil then
        local ok, d = pcall(require, DATA_PATH)
        data = (ok and type(d) == 'table') and d or false
        if not data then
            print('[bots] bot gear is off: bots_gear_data.lua is missing (run build_bots_gear.py): ' .. tostring(d))
        end
    end

    return data or nil
end

function GR.available()
    return gearData() ~= nil
end

local function note(text)
    print('[bots] ' .. text)
end

local function listFor(bot, slot)
    local d = gearData()
    local job = JOBS[bot:getMainJob()]
    return d and job and d[job] and d[job][slot] or nil
end

local function entryOf(list, id)
    if not list or not id or id == 0 then
        return nil
    end

    for _, e in ipairs(list) do
        if e[1] == id then
            return e
        end
    end

    return nil
end

local function equipped(bot, slot)
    local ok, id = pcall(function()
        return bot:getEquipID(slot)
    end)
    return (ok and id) or 0
end

-- Gear lives in the bag or in Mog Wardrobes 1-7 (an inventory routine may put kept gear there). Wardrobe 8 is left to
-- the cosmetic modules.
local function gearBags()
    if not (xi and xi.inv) then
        return { 0 } -- (no enums loaded, as in the kit's stand-in tests: the bag only, as before)
    end

    return {
        xi.inv.INVENTORY, xi.inv.WARDROBE, xi.inv.WARDROBE_2, xi.inv.WARDROBE_3,
        xi.inv.WARDROBE_4, xi.inv.WARDROBE_5, xi.inv.WARDROBE_6, xi.inv.WARDROBE_7,
    }
end

-- the container to equip it from: one holding an unworn copy (so a second ring or dagger is found), else one where it
-- is worn, or nil. findItems returns every copy in every bag at once.
local function containerOf(bot, id)
    local inGearBag = {}
    for _, c in ipairs(gearBags()) do
        inGearBag[c] = true
    end

    local ok, items = pcall(function()
        return bot:findItems(id)
    end)

    local worn
    for _, it in ipairs((ok and items) or {}) do
        local c = it:getLocationID()
        if inGearBag[c] then
            if it:state() ~= xi.itemState.EQUIPPED then
                return c
            end

            worn = worn or c
        end
    end

    return worn
end

-- (the Mog Case counts too: a module may store gear there when the wardrobes are full, so it is not bought again; that
-- module takes it out to wear it)
local function owns(bot, id)
    local bags = gearBags()
    if xi and xi.inv and xi.inv.MOG_CASE then
        bags[#bags + 1] = xi.inv.MOG_CASE
    end

    for _, c in ipairs(bags) do -- (hasItem only: GR.plan asks for many items; it is cheap)
        local ok, has = pcall(function()
            return bot:hasItem(id, c)
        end)
        if ok and has then
            return true
        end
    end

    return false
end

-- tells an inventory routine that gear may leave the bag (this file finds and equips it in the wardrobes)
GR.WARDROBES = true

local function canDualWield(bot)
    return JOBS[bot:getMainJob()] == 'NIN' and bot:getMainLvl() >= 10
end

-- the plan for every slot: { slot, id, buy (true when it has to be bought), price, score }
-- budget: gil it may spend (0: only what it owns)
function GR.plan(bot, budget)
    local lvl = bot:getMainLvl()
    local left = budget or 0
    local out, chosen = {}, {}
    local twoHanded = false
    for _, slot in ipairs(SLOT_ORDER) do
        local list = listFor(bot, slot)
        local skip = not list or (slot == 1 and (twoHanded or (JOBS[bot:getMainJob()] == 'NIN' and not canDualWield(bot))))
        if not skip then
            local except = PAIR[slot] and chosen[PAIR[slot]] or nil
            local current = equipped(bot, slot)
            local curEntry = entryOf(list, current)
            local curScore = curEntry and current ~= except and curEntry[3] or 0
            local owned, buy = nil, nil
            for _, e in ipairs(list) do
                if e[2] <= lvl and e[1] ~= except and not (slot == 1 and e[1] == chosen[0]) then
                    if (not owned or e[3] > owned[3]) and (e[1] == current or owns(bot, e[1])) then
                        owned = e
                    end

                    if e[4] <= left and (not buy or e[3] > buy[3]) then
                        buy = e
                    end
                end
            end

            -- (nearly as good for much less: a player takes the cheaper one)
            if buy then
                local top = buy[3]
                for _, e in ipairs(list) do
                    if e[2] <= lvl and e[1] ~= except and e[4] < buy[4] and e[3] >= top * 0.9 and not (slot == 1 and e[1] == chosen[0]) then
                        buy = e
                    end
                end
            end

            local have = math.max(curScore, owned and owned[3] or 0)
            local pick, buying = nil, false
            if buy and not (owned and owned[1] == buy[1]) and buy[3] >= have * STEP_UP and buy[3] >= have + 1 then
                pick, buying = buy, true
                left = left - buy[4]
            elseif owned and owned[3] > curScore then
                pick = owned
            elseif curEntry and current ~= except then
                pick = curEntry
            end

            if pick then
                chosen[slot] = pick[1]
                if slot == 0 then
                    twoHanded = pick[5] == 1
                end

                if buying or pick[1] ~= current then
                    out[#out + 1] = { slot = slot, id = pick[1], buy = buying, price = pick[4], score = pick[3], two = pick[5] == 1 }
                end
            elseif slot == 0 and curEntry == nil and current ~= 0 then
                twoHanded = false -- (a weapon we do not know: leave it be)
            end
        end
    end

    return out
end

local function wear(bot, slot, id, two)
    pcall(function()
        if slot == 0 and two then
            bot:unequipItem(1) -- (a shield cannot stay with a two-handed weapon)
        end

        bot:equipItem(id, containerOf(bot, id) or 0, slot)
    end)
end

-- (2026-11-27, Yenkei and Mikoto: bots that never got past level 1-3 gear) A bot with a full bag could never buy
-- anything, and nothing ever emptied it: its gear stopped where its bag filled up. Now it makes room the way a player
-- does, at a shop: first gear it doesn't wear and has no use for (outgrown pieces, other jobs' gear it won't need),
-- then the cheapest stack of ordinary loot. Never crystals, seals, orbs, linkpearls, gathering and fishing tools, or
-- anything that can't go on the auction house (Rare/Ex: quest items and the like). It gets the shop's price.
local NEVER_SELL = {
    [513] = true, [514] = true, [515] = true,                                 -- linkshell, linkpearls
    [605] = true, [1020] = true, [1021] = true, [17391] = true, [17396] = true, -- tools, rods
    [1126] = true, [1127] = true, [2955] = true, [2956] = true, [2957] = true,  -- seals and crests
    [1551] = true, [1552] = true, [1131] = true, [1177] = true, [1130] = true,  -- orbs
    [1175] = true, [1178] = true, [1180] = true, [1553] = true,
}

local function sellToShop(bot, r)
    local item = type(GetReadOnlyItem) == 'function' and GetReadOnlyItem(r.id) or nil
    local price = 0
    if item then
        local ok, p = pcall(function()
            return item:getBasePrice()
        end)
        price = (ok and tonumber(p)) or 0
    end

    -- pay only when the item really left the bag: delItem returns false (no error) when the first stack
    -- holds fewer or is listed in the bazaar, and the bot used to get the gil and keep the item
    local ok, removed = pcall(function()
        return bot:delItem(r.id, r.qty)
    end)
    removed = ok and removed == true
    if removed and price > 0 then
        pcall(function()
            bot:addGil(price * r.qty)
        end)
    end

    return removed
end

local function makeRoom(bot, keep)
    if type(BotInventory) ~= 'function' then
        return false
    end

    local worn = {}
    for slot = 0, 15 do
        worn[equipped(bot, slot)] = true
    end

    -- another module's keep rule (xi.bots.keepAmount(bot, id, default), as the market's seller asks it): an item it
    -- keeps any of is not sold here
    local keepAmount = xi and xi.bots and xi.bots.keepAmount
    local gearPick, junkPick, junkValue = nil, nil, nil
    for _, r in ipairs(BotInventory(bot:getID()) or {}) do
        local id = r.id
        local kept = false
        if keepAmount then
            local ok, n = pcall(keepAmount, bot, id, 0)
            kept = ok and (tonumber(n) or 0) > 0
        end

        if
            r.ah and not kept and not worn[id] and not keep[id] and
            not NEVER_SELL[id] and not (id >= 4096 and id <= 4111)
        then
            local item = type(GetReadOnlyItem) == 'function' and GetReadOnlyItem(id) or nil
            local isGear = false
            local value = 0
            if item then
                pcall(function()
                    isGear = item:isType(xi.itemType.ARMOR) or item:isType(xi.itemType.WEAPON)
                    value = (tonumber(item:getBasePrice()) or 0) * (r.qty or 1)
                end)
            end

            if isGear and not GR.useful(bot, id) then
                gearPick = gearPick or r
            elseif not isGear and (not junkValue or value < junkValue) then
                junkPick, junkValue = r, value
            end
        end
    end

    local pick = gearPick or junkPick
    if pick and sellToShop(bot, pick) then
        note(string.format('%s sold %d x item %d to a shop to make room for gear', bot:getName(), pick.qty or 1, pick.id))
        return bot:getFreeSlotsCount() > 0
    end

    return false
end

-- the gil it keeps back from gear, and the share of its gil one trip may spend: 500 and 45% here; another module may
-- set them per bot (bots_live_market.lua: what its job needs next, the rest for gear)
function GR.reserve(bot)
    return KEEP_GIL
end

function GR.spendShare(bot)
    return SPEND_SHARE
end

-- wears what the plan says, buying what it must (gil spent, the item bought "at the auction house")
local function carryOut(bot, plan, quiet)
    local spent, bought, names = 0, 0, {}
    for _, p in ipairs(plan) do
        if p.buy then
            if bot:getFreeSlotsCount() < 1 and bot:getGil() >= p.price + GR.reserve(bot) then
                local keep = {}
                for _, q in ipairs(plan) do
                    keep[q.id] = true -- (never what this trip buys or puts on)
                end

                makeRoom(bot, keep)
            end

            if bot:getFreeSlotsCount() < 1 or bot:getGil() < p.price + GR.reserve(bot) then
                break
            end

            local ok = pcall(function()
                bot:delGil(p.price)
                bot:addItem(p.id, 1)
            end)
            if ok then
                spent, bought = spent + p.price, bought + 1
                names[#names + 1] = tostring(p.id)
            end
        end

        if not p.buy or owns(bot, p.id) then
            wear(bot, p.slot, p.id, p.two)
        end
    end

    if bought > 0 and not quiet then
        note(string.format('%s bought %d piece%s of gear for %d gil (Lv%d %s): items %s', bot:getName(), bought, bought > 1 and 's' or '',
            spent, bot:getMainLvl(), JOBS[bot:getMainJob()] or '?', table.concat(names, ', ')))
    end

    return bought, spent
end

-- wears the best it owns (after a job change, at log in)
function GR.equipOwned(bot)
    if not gearData() then
        return 0
    end

    return select(1, carryOut(bot, GR.plan(bot, 0), true))
end

-- in town: time for new gear? (level up, job change, or a while since the last look); true when it bought something
function GR.check(bot, force)
    if not gearData() then
        return false
    end

    local now = os.time()
    local key = bot:getMainJob() * 100 + bot:getMainLvl()
    local fresh = bot:getCharVar('[Bot]GearKey') ~= key
    if not force and not fresh and bot:getCharVar('[Bot]GearAt') + EVERY > now then
        return false
    end

    bot:setCharVar('[Bot]GearKey', key)
    bot:setCharVar('[Bot]GearAt', now)
    local budget = math.max(0, math.floor(math.min(bot:getGil() - GR.reserve(bot), bot:getGil() * GR.spendShare(bot))))
    local bought = carryOut(bot, GR.plan(bot, budget), false)
    if bought > 0 and math.random() < 0.35 and BotChat then
        local lines = { 'finally upgraded my gear :)', 'new gear!! feels good', 'spent all my gil on gear again lol', 'got some upgrades at the ah' }
        BotChat(bot:getID(), 0, lines[math.random(1, #lines)])
    end

    return bought > 0
end

-- for bots_growth.lua: shopping it did while you were away (quiet, no chat)
function GR.catchUp(bot)
    if not gearData() then
        return 0
    end

    local budget = math.max(0, math.floor(math.min(bot:getGil() - GR.reserve(bot), bot:getGil() * GR.spendShare(bot))))
    bot:setCharVar('[Bot]GearKey', bot:getMainJob() * 100 + bot:getMainLvl())
    bot:setCharVar('[Bot]GearAt', os.time())
    return select(1, carryOut(bot, GR.plan(bot, budget), true))
end

-- gear worth keeping: a piece of its job's list it can wear within KEEP_AHEAD levels and that beats what it has there
-- now (a level 15 bot keeps the level 30 drop it will wear in 15 levels; it sells what its job never wears)
function GR.useful(bot, id)
    if not gearData() then
        return false
    end

    local lvl = bot:getMainLvl()
    for _, slot in ipairs(SLOT_ORDER) do
        local list = listFor(bot, slot)
        local e = entryOf(list, id)
        if e and e[2] <= lvl + KEEP_AHEAD then
            local cur = entryOf(list, equipped(bot, slot))
            if not cur or e[3] > cur[3] then
                return true
            end
        end
    end

    return false
end

-- how well geared it is for its level (for !bots where and its chat): 'well geared', 'ok gear', 'old gear'
function GR.describe(bot)
    if not gearData() then
        return nil
    end

    local have, best = 0, 0
    for _, slot in ipairs({ 0, 4, 5, 6, 7, 8 }) do
        local list = listFor(bot, slot)
        if list then
            local e = entryOf(list, equipped(bot, slot))
            have = have + (e and e[3] or 0)
            local top = 0
            for _, x in ipairs(list) do
                if x[2] <= bot:getMainLvl() and x[3] > top then
                    top = x[3]
                end
            end

            best = best + top
        end
    end

    if best <= 0 then
        return nil
    end

    local r = have / best
    return r >= 0.8 and 'well geared' or (r >= 0.5 and 'ok gear' or 'old gear')
end

-- for the tests
GR._setData = function(d)
    data = d
end

return GR
