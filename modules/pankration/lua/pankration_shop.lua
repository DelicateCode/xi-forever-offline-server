-----------------------------------
-- XI: Forever Offline: Pankration (2026-12-12). Zandjarl's own wares for jettons, beyond retail's 8.
-- The build plan's prizes (Hurami's choice, Dec 12): the three experience bands at about 25% more than their conquest
-- point prices (1,250, 1,375 and 1,500 jettons), under exp_band's rules (one band at a time, one purchase or recharge
-- a conquest period), and costume belts that turn you into a monster for an hour (Mandragora, Goblin, Quadav, Worm).
-- Not retail: retail's Zandjarl sold only the Soultrappers, soul plates and 4 beastman headpieces, which his own
-- shop scene (event 1900) still does. These come from a menu, !pitshop, said while standing by him. Phase 4 adds the
-- skill rings (pankration_rings.lua) to the same menu.
-- The belts' price is ours, set below.
-----------------------------------
require('modules/module_utils')
-----------------------------------
-- No Module:new here: this file adds no overrides, and the server logs a module without any as an error.

xi = xi or {}
xi.pankration = xi.pankration or {}

-- Experience bands, by exp_band's item key.
xi.pankration.bandPrices =
{
    empress_band = 1250,
    emperor_band = 1375,
    chariot_band = 1500,
}

-- Costume belts: each turns you into its monster for an hour (the items' own scripts). Rare ones are one per person.
xi.pankration.QUADAV_BELT = 10848 -- quadav_belt, which has no xi.item name
xi.pankration.belts =
{
    { itemId = xi.item.MANDRAGORA_BELT,   name = 'Mandragora Belt', monster = 'a Mandragora', price = 500, rare = true  },
    { itemId = xi.item.GOBLIN_BELT,       name = 'Goblin Belt',     monster = 'a Goblin',     price = 500, rare = true  },
    { itemId = xi.pankration.QUADAV_BELT, name = 'Quadav Belt',     monster = 'a Quadav',     price = 500, rare = false },
    { itemId = xi.item.WORM_BELT,         name = 'Worm Belt',       monster = 'a Worm',       price = 500, rare = true  },
}

local function system(player, text)
    player:printToPlayer(text, xi.msg.channel.SYSTEM_3)
end

-- True if the player stands by Zandjarl in The Colosseum.
local function byZandjarl(player)
    if player:getZoneID() ~= xi.zone.THE_COLOSSEUM then
        return false
    end

    local zandjarl = player:getZone():queryEntitiesByName('Zandjarl')[1]

    return zandjarl ~= nil and player:checkDistance(zandjarl) <= xi.pankration.BUY_BACK_DISTANCE
end

local function sendMenu(player, menu)
    player:timer(50, function(p)
        p:customMenu(menu)
    end)
end

-- True if the player can pay now (still by Zandjarl, with enough jettons); otherwise says why.
xi.pankration.canPay = function(player, price)
    if not byZandjarl(player) then
        system(player, 'Stand by Zandjarl in The Colosseum to shop.')
        return false
    end

    local owned = player:getCurrency('jetton')
    if owned < price then
        system(player, string.format('That costs %d jettons, and you have %d.', price, owned))
        return false
    end

    return true
end

local canPay = xi.pankration.canPay

-----------------------------------
-- Buying
-----------------------------------
xi.pankration.buyBand = function(player, band)
    local price = xi.pankration.bandPrices[band.key]
    if not canPay(player, price) then
        return false
    end

    local reason = xi.expBand.blockedReason(player)
    if reason then
        system(player, reason)
        return false
    end

    if not xi.expBand.handOver(player, band) then
        return false
    end

    player:delCurrency('jetton', price)
    system(player, string.format('Zandjarl took %d jettons for the %s. You have %d left.', price, band.name, player:getCurrency('jetton')))

    return true
end

xi.pankration.buyBelt = function(player, belt)
    if not canPay(player, belt.price) then
        return false
    end

    if belt.rare and player:hasItem(belt.itemId) then
        system(player, string.format('You already have a %s, and you can only hold one.', belt.name))
        return false
    end

    if not npcUtil.giveItem(player, belt.itemId) then
        return false
    end

    player:delCurrency('jetton', belt.price)
    system(player, string.format('Zandjarl took %d jettons for the %s. You have %d left.', belt.price, belt.name, player:getCurrency('jetton')))

    return true
end

-----------------------------------
-- !pitshop: the menu
-----------------------------------
xi.pankration.confirmBuy = function(player, question, buy)
    sendMenu(player,
    {
        title   = question,
        options =
        {
            { 'Buy it', buy },
            { 'No', function(p)
            end },
        },
    })
end

local confirm = xi.pankration.confirmBuy

local function bandsMenu(player)
    local options = {}

    for _, band in ipairs(xi.expBand.bands) do
        local price = xi.pankration.bandPrices[band.key]
        table.insert(options, { string.format('%s: +%d%%, %d jettons', band.name, band.power, price), function(p)
            confirm(p, string.format('Buy the %s for %d jettons?', band.name, price), function(buyer)
                xi.pankration.buyBand(buyer, band)
            end)
        end })
    end

    table.insert(options, { 'Back', function(p)
        xi.pankration.shopMenu(p)
    end })

    sendMenu(player, { title = 'Experience bands (one at a time, one a conquest period)', options = options })
end

local function beltsMenu(player)
    local options = {}

    for _, belt in ipairs(xi.pankration.belts) do
        table.insert(options, { string.format('%s: %d jettons', belt.name, belt.price), function(p)
            confirm(p, string.format('Buy the %s (become %s for an hour) for %d jettons?', belt.name, belt.monster, belt.price), function(buyer)
                xi.pankration.buyBelt(buyer, belt)
            end)
        end })
    end

    table.insert(options, { 'Back', function(p)
        xi.pankration.shopMenu(p)
    end })

    sendMenu(player, { title = 'Costume belts', options = options })
end

xi.pankration.shopMenu = function(player)
    local options = {}

    if xi.expBand then
        table.insert(options, { 'Experience bands', bandsMenu })
    end

    table.insert(options, { 'Costume belts', beltsMenu })

    if xi.pankration.ringsMenu then
        table.insert(options, { 'Skill rings', function(p)
            xi.pankration.ringsMenu(p, 1)
        end })
    end
    table.insert(options, { 'Never mind', function(p)
    end })

    sendMenu(player, { title = string.format('Zandjarl\'s Pit wares (you have %d jettons)', player:getCurrency('jetton')), options = options })
end

local shopCommand = {}
shopCommand.cmdprops = { permission = 0, parameters = '' }

shopCommand.onTrigger = function(player)
    if not byZandjarl(player) then
        system(player, 'Stand by Zandjarl in The Colosseum to shop.')
        return
    end

    xi.pankration.shopMenu(player)
end

xi.module.registerCommand('pitshop', shopCommand)
