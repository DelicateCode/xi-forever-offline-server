-----------------------------------
-- HELM skills: Pickett's shop near the auction house in Lower Jeuno (main.HELM_SKILLS, custom/late/helm_skills.lua)
--
-- Finds earn HELM points: 5 each where an area asks for 0, up to 25 where it asks for 80, and double for an unlocked item.
-- One skill brings in about 12000 on the way from 0 to 100.
--
-- The looks are only had here: nothing else on this server gives, sells or drops them. Keep it so when you add one
-- (hardcore_wardrobe.lua lets them into Mog Wardrobe 8 by itself). Each is bought once. The master's helm is not for sale:
-- it is for all four skills at 100.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('helm_shop')

xi = xi or {}
xi.helmSkills = xi.helmSkills or {}

local channel    = xi.msg.channel.NS_SAY
local keeperName = 'Pickett'
local masterVar  = 'HelmSkill[Master]' -- 1 = all four skills reached 100, 2 = and the helm is given
local masterHelm = 11485               -- Spelunker's Helm

-- women = the item women wear, where it is another one
xi.helmSkills.stock =
{
    {
        name  = 'Gathering gear',
        goods =
        {
            { item = 14374, name = 'Field Tunica',  price =  500 },
            { item = 14817, name = 'Field Gloves',  price =  500 },
            { item = 14297, name = 'Field Hose',    price =  500 },
            { item = 14176, name = 'Field Boots',   price =  500 },
            { item = 14375, name = 'Worker Tunica', price = 2500 },
            { item = 14818, name = 'Worker Gloves', price = 2500 },
            { item = 14298, name = 'Worker Hose',   price = 2500 },
            { item = 14177, name = 'Worker Boots',  price = 2500 },
        },
    },

    {
        name   = 'Gathering looks',
        isLook = true,
        goods  =
        {
            { item = 27733, name = 'Straw Hat',    price = 1500, women = 27734 },
            { item = 27879, name = 'Overalls',     price = 1500, women = 27880 },
            { item = 28023, name = 'Work Gloves',  price = 1000, women = 28024 },
            { item = 28302, name = 'Thatch Boots', price = 1000, women = 28303 },
            { item = 23754, name = 'Sandogasa +1', price = 1500 },
            { item = 20909, name = 'Hoe',          price = 2000 },
            { item = 21820, name = 'Lost Sickle',  price = 2000 },
        },
    },

    {
        name   = 'Crafting looks',
        isLook = true,
        goods  =
        {
            { item = 11329, name = 'Carpenter\'s Smock',  price = 3000 },
            { item = 11330, name = 'Blacksmith\'s Smock', price = 3000 },
            { item = 11331, name = 'Goldsmith\'s Smock',  price = 3000 },
            { item = 11332, name = 'Weaver\'s Smock',     price = 3000 },
            { item = 11333, name = 'Tanner\'s Smock',     price = 3000 },
            { item = 11334, name = 'Boneworker\'s Smock', price = 3000 },
            { item = 11335, name = 'Alchemist\'s Smock',  price = 3000 },
            { item = 11336, name = 'Culinarian\'s Smock', price = 3000 },
            { item = 11337, name = 'Fisherman\'s Smock',  price = 3000 },
            { item = 23801, name = 'Cancrine Apron +1',   price = 3000 },
            { item = 18502, name = 'Trainee Axe',         price = 1500 },
            { item = 18763, name = 'Trainee Scissors',    price = 1500 },
            { item = 19274, name = 'Trainee Burin',       price = 1500 },
        },
    },

    {
        name  = 'Tools',
        goods =
        {
            { item = xi.item.PICKAXE, name = 'Pickaxe x12', price = 60, count = 12 },
            { item = xi.item.HATCHET, name = 'Hatchet x12', price = 60, count = 12 },
            { item = xi.item.SICKLE,  name = 'Sickle x12',  price = 60, count = 12 },
        },
    },
}

-- Every look that is only had here, for Mog Wardrobe 8
xi.helmSkills.cosmetics = function()
    local list = { masterHelm }
    for _, shelf in ipairs(xi.helmSkills.stock) do
        if shelf.isLook then
            for _, row in ipairs(shelf.goods) do
                table.insert(list, row.item)
                if row.women then
                    table.insert(list, row.women)
                end
            end
        end
    end

    return list
end

-- Buys one row. The reason when it cannot, and then nothing is taken.
local function buy(player, shelf, row)
    local itemId = row.women and player:getGender() == 0 and row.women or row.item
    local points = player:getCharVar(xi.helmSkills.POINTS)
    if points < row.price then
        return string.format('That is %d points, and you have %d.', row.price, points)
    elseif shelf.isLook and player:hasItem(itemId) then
        return 'You already have one.'
    elseif player:getFreeSlotsCount() == 0 then
        return 'Your bag is full.'
    elseif not player:addItem({ id = itemId, quantity = row.count or 1 }) then
        return 'You cannot carry that.'
    end

    player:setCharVar(xi.helmSkills.POINTS, points - row.price)

    return nil
end

local function show(player, menu)
    -- One menu closes before the next opens.
    player:timer(100, function(playerArg)
        playerArg:customMenu(xi.pankration.fitMenu(playerArg, menu))
    end)
end

local openShelves
local openShelf

local function confirm(player, shelf, row)
    show(player,
    {
        title   = string.format('%s for %d points?', row.name, row.price),
        options =
        {
            {
                'Buy',
                function(buyer)
                    local problem = buy(buyer, shelf, row)
                    buyer:printToPlayer(problem or string.format('Here you go: %s. You have %d points left.', row.name, buyer:getCharVar(xi.helmSkills.POINTS)), channel, keeperName)
                    openShelf(buyer, shelf)
                end,
            },
            {
                'Back',
                function(buyer)
                    openShelf(buyer, shelf)
                end,
            },
        },
    })
end

openShelf = function(player, shelf)
    local options = {}
    for _, row in ipairs(shelf.goods) do
        table.insert(options,
        {
            string.format('%s: %d', row.name, row.price),
            function(chooser)
                confirm(chooser, shelf, row)
            end,
        })
    end

    table.insert(options, { 'Back', openShelves })
    show(player, { title = string.format('%s (you have %d)', shelf.name, player:getCharVar(xi.helmSkills.POINTS)), options = options })
end

openShelves = function(player)
    local options = {}
    for _, shelf in ipairs(xi.helmSkills.stock) do
        table.insert(options,
        {
            shelf.name,
            function(chooser)
                openShelf(chooser, shelf)
            end,
        })
    end

    table.insert(options,
    {
        'Nothing today',
        function(chooser)
            chooser:printToPlayer('Good digging out there.', channel, keeperName)
        end,
    })

    show(player, { title = string.format('HELM points: %d', player:getCharVar(xi.helmSkills.POINTS)), options = options })
end

local function onTrigger(player)
    if not xi.helmSkills.isFor(player) then
        player:printToPlayer('You gather the old way, and that earns no points here.', channel, keeperName)
        return
    end

    if player:getCharVar(masterVar) == 1 then
        if player:getFreeSlotsCount() == 0 or not player:addItem(masterHelm) then
            player:printToPlayer('All four trades mastered! I have a helm for you. Make some room in your bag and talk to me again.', channel, keeperName)
            return
        end

        player:setCharVar(masterVar, 2)
        player:messageSpecial(zones[player:getZoneID()].text.ITEM_OBTAINED, masterHelm)
        player:printToPlayer('All four trades mastered! This helm is yours. You will not find another like it.', channel, keeperName)
        return
    end

    player:printToPlayer('Every find earns you points. The deeper the area, the more it brings.', channel, keeperName)
    openShelves(player)
end

xi.helmSkills.openShop = function(zone)
    zone:insertDynamicEntity({
        objtype    = xi.objType.NPC,
        name       = 'HelmShop',
        packetName = keeperName,
        look       = '0x01000301EB106920693069406950006000700000', -- a Hume in Worker gear and the master's helm
        x          = -29.478,
        y          = 0.000,
        z          = -45.849,
        rotation   = 104,
        onTrigger  = onTrigger,
    })
end

m:addOverride('xi.zones.Lower_Jeuno.Zone.onInitialize', function(zone)
    super(zone)

    if xi.helmSkills.isOn() then
        xi.helmSkills.openShop(zone)
    end
end)

return m
