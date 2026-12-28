-----------------------------------
-- Storage depends on actual furniture. Exercise both whole and split moves.
-----------------------------------
describe('Furnished Storage merge', function()
    local player
    local inv = xi.inv.INVENTORY
    local store = xi.inv.STORAGE
    local safe = xi.inv.MOG_SAFE
    local crystal = xi.item.FIRE_CRYSTAL

    local function move(id, from, to, count)
        local item = assert(player:findItem(id, from), 'source missing')
        player.actions:moveItem(from, item:getSlotID(), to, count)
        local moved = assert(player:findItem(id, to), 'destination missing')
        assert(moved:getQuantity() == count, 'quantity changed')
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.SOUTH_GUSTABERG })
        if player:isInEvent() then
            player.events:finish()
        end

        player:gotoMogHouse(xi.zone.BASTOK_MINES)
        if player:isInEvent() then
            player.events:finish()
        end

        local box = xi.item.ARMOR_BOX
        player:addItem(box)
        move(box, inv, safe, 1)
        local placed = player:findItem(box, safe)
        player.actions:placeFurniture(safe, placed:getSlotID(), 0, 0)
        player.actions:finishFurnishing()
        assert(placed:isInstalled() and player:getFreeSlotsCount(store) > 0, 'no Storage from Armor Box')
    end)


    it('merges a withdrawn stack into its original slot even with every slot occupied', function()
        local free = player:getFreeSlotsCount(store)
        player:addItem(crystal, 12)
        move(crystal, inv, store, 12)
        local slot = player:findItem(crystal, store):getSlotID()
        for _ = 2, free do
            player:addItem(xi.item.BRONZE_DAGGER)
            move(xi.item.BRONZE_DAGGER, inv, store, 1)
        end

        assert(player:getFreeSlotsCount(store) == 0)
        move(crystal, store, inv, 3)
        local source = player:findItem(crystal, inv):getSlotID()
        assert(player:findItem(crystal, store):getQuantity() == 9)
        player.packets:clear()
        player.actions:moveItem(inv, source, store, 3, slot)
        assert(player:findItem(crystal, store):getQuantity() == 12)
        assert(not player:findItem(crystal, inv))
        local complete = false
        for _, packet in ipairs(player.packets:getIncoming()) do
            if packet.type == 0x01D then
                complete = true
            end
        end

        assert(complete, 'no completion after a merge')
    end)

    it('keeps a second deposit possible after zoning home with furniture', function()
        player:addItem(crystal, 12)
        move(crystal, inv, store, 12)
        local free = player:getFreeSlotsCount(store)
        player:gotoZone(xi.zone.SOUTH_GUSTABERG)
        player:gotoMogHouse(xi.zone.BASTOK_MINES)
        if player:isInEvent() then
            player.events:finish()
        end

        assert(player:getFreeSlotsCount(store) == free, 'Storage size changed after returning')
        move(crystal, store, inv, 12)
        move(crystal, inv, store, 12)
        assert(player:getFreeSlotsCount(store) == free, 'capacity changed after reuse')
    end)
end)
