-----------------------------------
-- Quest rewards from legacy NPC handlers, across real zone changes.
-----------------------------------
describe('Second quest scroll on zoning', function()
    local log = xi.questLog.SANDORIA
    local quest = xi.quest.id.sandoria.HEALING_THE_LAND
    local scroll = xi.item.SCROLL_OF_TELEPORT_HOLLA
    local marker = '[HCScroll]' .. scroll

    local function settle()
        for _ = 1, 7 do
            xi.test.world:skipTime(1)
            xi.test.world:tick()
        end
    end

    local function fresh(mode)
        local p = xi.test.world:spawnPlayer({ zone = xi.zone.NORTHERN_SAN_DORIA, job = xi.job.WHM, level = 50 })
        settle()
        p:setCharVar('[HC]Mode', mode)
        return p
    end

    local function zone(p, destination)
        p:gotoZone(destination)
        settle()
    end

    it('awards a Silver WHM one extra Holla after Eperdur event 683', function()
        local p = fresh(xi.hardcore.SILVER)
        p:addQuest(log, quest)
        p.entities:gotoAndTrigger('Eperdur', { eventId = 683 })
        assert(p:hasCompletedQuest(log, quest))
        assert(p:getItemCount(scroll) == 1 and p:getCharVar(marker) == 0)
        zone(p, xi.zone.WEST_RONFAURE)
        assert(p:getCharVar('[HC]Mode') == xi.hardcore.SILVER)
        assert(p:getItemCount(scroll) == 2, 'missing second Holla scroll')
        assert(p:getCharVar(marker) == 1)
        zone(p, xi.zone.EAST_RONFAURE)
        assert(p:getItemCount(scroll) == 2, 'duplicate Holla scroll')
    end)

    for _, mode in ipairs({ xi.hardcore.IRON, xi.hardcore.STEEL, xi.hardcore.SILVER, 0, xi.hardcore.RANDOM }) do
        it(string.format('checks three prior completions and a repeat zone in mode %d', mode), function()
            local p = fresh(mode)
            p:completeQuest(log, quest)
            p:completeQuest(log, xi.quest.id.sandoria.SORCERY_OF_THE_NORTH)
            p:completeQuest(xi.questLog.OUTLANDS, xi.quest.id.outlands.MISSIONARY_MAN)
            local expected = (mode == 0 or mode == xi.hardcore.RANDOM) and 0 or 1
            for _, dest in ipairs({ xi.zone.WEST_RONFAURE, xi.zone.EAST_RONFAURE }) do
                zone(p, dest)
                for _, item in ipairs({ scroll, xi.item.SCROLL_OF_TELEPORT_VAHZL, xi.item.SCROLL_OF_TELEPORT_YHOAT }) do
                    assert(p:getItemCount(item) == expected, 'wrong count for ' .. item)
                    assert(p:getCharVar('[HCScroll]' .. item) == expected, 'wrong claim flag for ' .. item)
                end
            end
        end)
    end

    it('skips an unfinished quest on Silver', function()
        local p = fresh(xi.hardcore.SILVER)
        p:addQuest(log, quest)
        zone(p, xi.zone.WEST_RONFAURE)
        assert(p:getItemCount(scroll) == 0 and p:getCharVar(marker) == 0)
    end)

    it('offers Healing the Land on the first eligible interaction', function()
        local p = fresh(0)
        p:setFame(xi.fameArea.SANDORIA, xi.data.fame.rankPoints[4])
        p.entities:gotoAndTrigger('Eperdur', { eventId = 681, finishOption = 0 })
        p.assert:hasQuest(log, quest)
        assert(p:hasKeyItem(xi.keyItem.SEAL_OF_BANISHING))
        p.entities:gotoAndTrigger('Eperdur', { eventId = 682 })
    end)

    it('still gives the normal greeting when no quest applies', function()
        local p = fresh(0)
        p:setFame(xi.fameArea.SANDORIA, 0)
        p.entities:gotoAndTrigger('Eperdur', { eventId = 678 })
    end)

    it('keeps a pending Dem hand-in ahead of Holla at the same NPC', function()
        local p = fresh(0)
        p:addQuest(log, quest)
        p:addQuest(xi.questLog.BASTOK, xi.quest.id.bastok.ALTANAS_SORROW)
        p:addKeyItem(xi.keyItem.LETTER_FROM_VIRNAGE)
        p.entities:gotoAndTrigger('Eperdur', { eventId = 679 })
        assert(p:hasItem(xi.item.SCROLL_OF_TELEPORT_DEM))
        p.entities:gotoAndTrigger('Eperdur', { eventId = 683 })
        assert(p:hasItem(scroll))
    end)

    it('grants Vahzl on the first visit with the tome', function()
        local p = fresh(xi.hardcore.SILVER)
        p:completeQuest(log, quest)
        p:addQuest(log, xi.quest.id.sandoria.SORCERY_OF_THE_NORTH)
        p:addKeyItem(xi.keyItem.FEIYIN_MAGIC_TOME)
        p.entities:gotoAndTrigger('Eperdur', { eventId = 687 })
        assert(p:getItemCount(xi.item.SCROLL_OF_TELEPORT_VAHZL) == 1)
        zone(p, xi.zone.WEST_RONFAURE)
        assert(p:getItemCount(xi.item.SCROLL_OF_TELEPORT_VAHZL) == 2)
    end)

    it('keeps an owed personal Holla scroll pending after trading the first and filling the bag', function()
        local p = fresh(xi.hardcore.SILVER)
        p:completeQuest(log, quest)
        local spell = xi.magic.spell.TELEPORT_HOLLA
        local key = 60000 + spell
        assert(not p:hasSpell(spell))
        UnlockSquadItem(p:getID(), key)
        assert(GetSquadUnlocks(p:getID())[key])
        for _ = 1, p:getFreeSlotsCount() do
            assert(p:addItem(xi.item.BRONZE_DAGGER))
        end

        assert(p:getFreeSlotsCount() == 0)
        zone(p, xi.zone.WEST_RONFAURE)
        assert(p:getCharVar(marker) == 0 and p:getItemCount(scroll) == 0)
        p:delItem(xi.item.BRONZE_DAGGER, 1)
        zone(p, xi.zone.EAST_RONFAURE)
        assert(p:getCharVar(marker) == 1 and p:getItemCount(scroll) == 1)
    end)
end)
