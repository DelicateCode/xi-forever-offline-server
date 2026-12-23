-----------------------------------
-- HELM skills (modules/custom/late/helm_skills.lua, helm_areas.lua and helm_shop.lua) on the real server: on by default, the
-- skill gate, a find through the game's own scene, a point that holds four finds, the points in an area that has none of its own,
-- the head start, the shop and !helmspots.
--
-- The chances and the tables have their own test: luajit modules/custom/tests/test_helm_skills.lua
-----------------------------------
describe('Module: helm_skills', function()
    local player

    -- The text of every CHAT_STD (0x017) message the server sent the player, as in test_npcs_in_gm_home.lua
    local function said(text)
        for _, pkt in pairs(player.packets:getIncoming()) do
            if pkt.type == 0x017 then
                local line = {}
                for i = 23, pkt.size - 1 do
                    local byte = pkt.data[i]
                    if byte == nil or byte == 0 then
                        break
                    end

                    table.insert(line, string.char(byte))
                end

                if string.find(table.concat(line), text, 1, true) then
                    return true
                end
            end
        end

        return false
    end

    -- one swing with a pickaxe at a point, through the trade packet
    local function swing(point, event)
        if not player:hasItem(xi.item.PICKAXE) then
            player:addItem(xi.item.PICKAXE, 12)
        end

        player:setLocalVar('HelmNextSwing', 0) -- skipTime does not move the clock that GetSystemTime reads
        player.actions:tradeNpc(point:getID(), { xi.item.PICKAXE }, event)
        xi.test.world:skipTime(4)
        xi.test.world:tick()
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.ZERUHN_MINES, job = xi.job.WAR, level = 75 })
    end)

    it('is on by default', function()
        assert(xi.settings.main.HELM_SKILLS == 1, 'the default')
        assert(xi.helmSkills.isFor(player), 'a character gathers by skill')
        xi.test.world:spawnPlayer({ zone = xi.zone.GUSTAV_TUNNEL, job = xi.job.WAR, level = 75 }) -- an area opens when its zone loads
        assert(xi.helm.dataTable[xi.helmType.MINING].zone[xi.zone.GUSTAV_TUNNEL] ~= nil, 'the new areas are open')
    end)

    it('keeps the era\'s gathering with the switch off', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 0)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.ZERUHN_MINES, job = xi.job.WAR, level = 75 })
        local point = player.entities:get(zones[xi.zone.ZERUHN_MINES].npc.MINING[1])
        for _ = 1, 5 do
            point:setStatus(xi.status.NORMAL)
            swing(point, { eventId = 165 })
        end

        assert(not xi.helmSkills.isFor(player), 'no character gathers by skill')
        assert(player:getCharVar('HelmSkill[Mining]') == 0, 'no skill')
        assert(player:getCharVar('HelmSkill[Points]') == 0, 'no points')
    end)

    it('turns a low skill away and keeps the tool', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 1)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.PALBOROUGH_MINES, job = xi.job.WAR, level = 75 })
        local point = player.entities:get(zones[xi.zone.PALBOROUGH_MINES].npc.MINING[1])
        point:setStatus(xi.status.NORMAL)
        player.packets:clear()
        swing(point)
        assert(not player:isInEvent(), 'no scene')
        assert(said('You need Mining 20 to gather in Palborough Mines. Yours is 0.0.'), 'the reason')
        assert(player:hasItem(xi.item.PICKAXE), 'the pickaxe')
    end)

    it('finds items, raises the skill and moves an empty point', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 1)
        local points = zones[xi.zone.ZERUHN_MINES].npc.MINING
        local point  = player.entities:get(points[1])
        for _, npcId in ipairs(points) do
            player.entities:get(npcId):setStatus(xi.status.NORMAL)
        end

        local before = point:getPos()
        local swings = 0
        while point:getStatus() == xi.status.NORMAL and swings < 60 do
            swing(point, { eventId = 165 })
            swings = swings + 1
        end

        assert(swings >= 4 and point:getStatus() == xi.status.DISAPPEAR, string.format('the point is used up after four finds (%d swings)', swings))
        assert(player:getCharVar('HelmSkill[Points]') >= 20, string.format('5 HELM points for each find (got %d)', player:getCharVar('HelmSkill[Points]')))
        xi.test.world:skipTime(61)
        xi.test.world:tick()
        xi.test.world:tick()
        local after = point:getPos()
        assert(point:getStatus() == xi.status.NORMAL, 'it is back after a minute')
        assert(before.x ~= after.x or before.z ~= after.z, 'somewhere else')

        -- a point with no end, for the skill
        for _ = 1, 120 do
            point:setStatus(xi.status.NORMAL)
            point:setLocalVar('[HELM]PositionIndex', point:getLocalVar('[HELM]PositionIndex') % 18 + 1)
            player:delContainerItems(xi.inv.INVENTORY)
            swing(point, { eventId = 165 })
        end

        assert(player:getCharVar('HelmSkill[Mining]') > 20, string.format('the skill rises (got %d)', player:getCharVar('HelmSkill[Mining]')))
        assert(said('Your Mining skill rises'), 'and the chat says so')
        assert(player:getCharVar('HelmSkill[Logging]') == 0, 'one skill at a time')
    end)

    it('gives an area without points its own', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 1)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.GUSTAV_TUNNEL, job = xi.job.WAR, level = 75 })
        xi.helmSkills.openArea(player:getZone())
        local placed = xi.helmSkills.placed[xi.helmType.MINING][xi.zone.GUSTAV_TUNNEL]
        assert(#placed == 5, 'five points stand')
        local point = player.entities:get(placed[1])
        assert(point:getPacketName() == 'Mining Spot', 'with a name')

        player.packets:clear()
        player.entities:gotoAndTrigger(point:getID())
        assert(said('Gustav Tunnel asks for Mining 40. Yours is 0.0.'), 'it says what it needs')

        player:setCharVar('HelmSkill[Mining]', 400)
        local finds = 0
        for _ = 1, 40 do
            point:setStatus(xi.status.NORMAL)
            point:setLocalVar('[HELM]PositionIndex', point:getLocalVar('[HELM]PositionIndex') % 15 + 1)
            player:delContainerItems(xi.inv.INVENTORY)
            player:addItem(xi.item.PICKAXE, 12)
            swing(point)
            assert(not player:isInEvent(), 'no scene holds the player')
            for _, drop in ipairs(xi.helm.dataTable[xi.helmType.MINING].zone[xi.zone.GUSTAV_TUNNEL].drops) do
                if player:hasItem(drop[2]) then
                    finds = finds + 1
                    break
                end
            end
        end

        assert(finds > 5, string.format('ore goes into the bag (%d finds in 40 swings)', finds))
        assert(said('You find nothing'), 'and an empty swing is told')
        assert(player:getCharVar('HelmSkill[Points]') >= finds * 15, '15 HELM points a find')
    end)

    it('leaves a Hardcore, Randomized or Era character the era\'s rules', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 1)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.PALBOROUGH_MINES, job = xi.job.WAR, level = 75 })
        player:setCharVar('[HC]Mode', 1)
        local point = player.entities:get(zones[xi.zone.PALBOROUGH_MINES].npc.MINING[1])
        point:setStatus(xi.status.NORMAL)
        swing(point, { eventId = 120 })
        assert(player:getCharVar('HelmSkill[Mining]') == 0 and player:getCharVar('HelmSkill[Points]') == 0, 'no skill and no points')
        player:setCharVar('[HC]Mode', 0)
    end)

    it('gives an older character a head start, once', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 1)
        player:setCharVar('HelmSkill[Start]', 0)
        xi.player.onGameIn(player, false, false)
        assert(player:getCharVar('HelmSkill[Mining]') == 600 and player:getCharVar('HelmSkill[Logging]') == 600, 'level 75 starts at 60')
        player:setCharVar('HelmSkill[Mining]', 100)
        xi.player.onGameIn(player, false, false)
        assert(player:getCharVar('HelmSkill[Mining]') == 100, 'once')
    end)

    it('sells gear and looks in Lower Jeuno', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 1)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.LOWER_JEUNO, job = xi.job.WAR, level = 75 })
        xi.helmSkills.openShop(player:getZone())
        player.packets:clear()
        player.entities:gotoAndTrigger('DE_HelmShop')
        assert(said('Every find earns you points.'), 'Pickett talks')

        -- every item on the shelves exists and fits a bag, and the looks can be worn
        for _, shelf in ipairs(xi.helmSkills.stock) do
            for _, row in ipairs(shelf.goods) do
                player:delContainerItems(xi.inv.INVENTORY)
                for _, itemId in pairs({ row.item, row.women }) do
                    assert(player:addItem({ id = itemId, quantity = row.count or 1 }), string.format('%s (%d)', row.name, itemId))
                end
            end
        end

        for _, itemId in ipairs(xi.helmSkills.cosmetics()) do
            assert(GetReadOnlyItem(itemId):getReqLvl() == 1, string.format('look %d is for every level', itemId))
        end
    end)

    it('gives the helm for all four skills at 100', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 1)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.LOWER_JEUNO, job = xi.job.WAR, level = 75, gmLevel = 1 })
        xi.helmSkills.openShop(player:getZone())
        player:setGMLevel(1)
        for _, name in ipairs({ 'mining', 'logging', 'harvesting', 'excavation' }) do
            xi.commands.helm.onTrigger(player, 'set', name, 100)
        end

        assert(player:getCharVar('HelmSkill[Master]') == 1, 'a master')
        player.entities:gotoAndTrigger('DE_HelmShop')
        assert(player:hasItem(11485) and player:getCharVar('HelmSkill[Master]') == 2, 'with the helm')
    end)

    it('walks a GM through the places', function()
        xi.test.world:setSetting('main.HELM_SKILLS', 1)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.CRAWLERS_NEST, job = xi.job.WAR, level = 75 })
        player.packets:clear()
        xi.commands.helmspots.onTrigger(player, 'logging', 2)
        assert(said('Crawlers\' Nest, logging 2.'), 'it names the place')
        local place  = require('modules/custom/lua/helm_spots_data')[xi.helmType.LOGGING][xi.zone.CRAWLERS_NEST][2]
        local marker = player.entities:get('DE_HelmSpotCheck3')
        assert(math.abs(marker:getXPos() - place[1]) < 0.01 and math.abs(marker:getZPos() - place[3]) < 0.01, 'a point stands there')
        assert(player:checkDistance(marker) < 4, 'and the GM next to it')
    end)
end)
