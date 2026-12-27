-----------------------------------
-- A new citizen must finish the district's whole opening before it is marked seen.
-----------------------------------
describe('Bastok opening cutscenes', function()
    -- The test engine disables openings in Lua only. Preserve that override
    -- even when the C++ settings map defaults to showing them.
    local previous
    before_each(function()
        previous = xi.settings.main.NEW_CHARACTER_CUTSCENE
        xi.settings.main.NEW_CHARACTER_CUTSCENE = 1
    end)

    after_each(function()
        xi.settings.main.NEW_CHARACTER_CUTSCENE = previous
    end)

    local function newCitizen(zone)
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.SOUTH_GUSTABERG })
        player:setNation(xi.nation.BASTOK)
        player:setCharVar('HQuest[newCharacterCS]nations', 0)
        player:setCharVar('HQuest[newCharacterCS]notSeen', 1)
        player:gotoZone(zone)
        return player
    end

    local function completed(player)
        player.events:expectNotInEvent()
        assert(player:getCharVar('HQuest[newCharacterCS]notSeen') == 0)
        assert(utils.mask.getBit(player:getCharVar('HQuest[newCharacterCS]nations'), xi.nation.BASTOK))
        assert(player:hasItem(xi.item.ADVENTURER_COUPON))
    end

    it('chains Markets event zero into seven before returning control', function()
        local player = newCitizen(xi.zone.BASTOK_MARKETS)
        player.events:expect({ eventId = 0, finishOption = 0 })
        assert(player:getCharVar('HQuest[newCharacterCS]notSeen') == 1)
        player.events:expect({ eventId = 7, finishOption = 0 })
        completed(player)
    end)

    it('finishes Mines event one', function()
        local player = newCitizen(xi.zone.BASTOK_MINES)
        player.events:expect({ eventId = 1, finishOption = 0 })
        completed(player)
    end)

    it('finishes Port Bastok event one', function()
        local player = newCitizen(xi.zone.PORT_BASTOK)
        player.events:expect({ eventId = 1, finishOption = 0 })
        completed(player)
    end)
end)
