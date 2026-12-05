-----------------------------------
-- XITrove T17: stored items and the account's revision survive a restart of the server process.
-- Phase 1 and phase 2 run in two separate xi_test processes (run-xi-test.ps1 --filter 'phase 1' / 'phase 2').
-- Phase 1 leaves its rows behind on purpose; phase 2 checks and removes them. Disposable test database only.
-- The state file between the two processes lives in XITROVE_TEST_DIR (else the system temp folder).
-----------------------------------

-- M3 (protocol 2): the backend takes the caller's scope first; these tests call it as the adapter does for a current
-- client (xitrove_epoch.lua tests the scope itself).
local function XiTrovePut(p, ...)
    return rawget(_G, 'XiTrovePut')(p, XiTroveScope(p), ...)
end

local function XiTroveTake(p, ...)
    return rawget(_G, 'XiTroveTake')(p, XiTroveScope(p), ...)
end

local function XiTroveStatus(p, ...)
    return rawget(_G, 'XiTroveStatus')(p, XiTroveScope(p), ...)
end

local function XiTroveVoid(p, ...)
    return rawget(_G, 'XiTroveVoid')(p, XiTroveScope(p), ...)
end

local function statePath()
    return XiTroveTest.scratchDir() .. '/xitrove-restart-state.txt'
end

local CREATED = '2026-11-22 01:02:03'
local AUGMENTS = '0200' .. '0120' .. '0228' .. string.rep('00', 18) -- 24 bytes; loading sets the sub-kind byte itself

local function slotOf(player, itemId)
    local found = player:findItem(itemId)
    return found and found:getSlotID() or nil
end

describe('Module: xitrove restart', function()
    before_each(function()
        XiTroveTest.reset()
        XiTroveTest.setEnabled(true)
    end)

    it('phase 1: deposit and remember', function()
        local p      = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        local accid  = XiTroveTest.accid(p)
        local charid = p:getID()
        XiTroveTest.setAccountCreated(accid, CREATED)

        p:addItem(16535)
        XiTroveTest.setInventoryExtraDb(charid, slotOf(p, 16535), AUGMENTS)
        p:gotoZone(xi.zone.GM_HOME)
        p:addItem(4098, 9)

        for _, id in ipairs({ 16535, 4098 }) do
            local slot = slotOf(p, id)
            local view = XiTroveInvSlot(p, slot)
            local qty  = id == 4098 and 4 or 1
            local r    = XiTrovePut(p, 'restart' .. id, slot, id, qty, view.fp)
            assert(r.ok, 'put ' .. id .. ': ' .. tostring(r.code))
        end

        local info = XiTroveInfo(p)
        local rows = XiTroveTest.troveRows(accid)
        assert(#rows == 2 and info.used == 2, 'rows')
        local out = assert(io.open(statePath(), 'w'))
        out:write(string.format('%d %d %d\n', accid, info.rev, #rows))
        for _, row in ipairs(rows) do
            out:write(string.format('%d %d %d %s\n', row.id, row.itemid, row.quantity, row.extra))
        end

        out:close()
    end)

    it('phase 2: everything is still there in a new process', function()
        local file = assert(io.open(statePath(), 'r'), 'phase 1 did not run (no ' .. statePath() .. ')')
        local accid, rev, n = file:read('*n', '*n', '*n')
        local saved = {}
        for _ = 1, n do
            local id, itemid, qty = file:read('*n', '*n', '*n')
            local extra = file:read('*l'):match('%x+')
            saved[#saved + 1] = { id = id, itemid = itemid, quantity = qty, extra = extra }
        end

        file:close()

        -- the stored rows, straight from the database
        local rows = XiTroveTest.troveRows(accid)
        assert(#rows == n, 'stored rows after the restart: ' .. #rows .. ' of ' .. n)
        for i, row in ipairs(rows) do
            assert(row.id == saved[i].id and row.itemid == saved[i].itemid and row.quantity == saved[i].quantity and row.extra == saved[i].extra,
                'row ' .. i .. ' changed across the restart')
        end

        -- a character of the same account (the first one was removed with its test account) sees and takes them
        local q = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        if XiTroveTest.accid(q) == accid then
            XiTroveTest.setAccountCreated(accid, CREATED)
        else
            XiTroveTest.recreateAccount(accid, 'TEST_' .. accid, CREATED)
            XiTroveTest.joinAccount(q, accid)
        end

        local info = XiTroveInfo(q)
        assert(info.ok and info.used == n and info.rev == rev and info.locked == '', 'info after restart: ' .. tostring(info.code) .. ' ' .. tostring(info.locked))
        for _, row in ipairs(saved) do
            local t = XiTroveTake(q, 'back' .. row.id, row.id, row.itemid, row.quantity)
            assert(t.ok, 'take after restart: ' .. tostring(t.code))
        end

        local stored
        for _, row in ipairs(saved) do
            if row.itemid == 16535 then
                stored = row.extra
            end
        end

        local sword = XiTroveTest.memoryItem(q, slotOf(q, 16535))
        assert(sword.subAugmented and #sword.mods > 0, 'the withdrawn sword has no augments')
        assert(sword.extra == stored, 'the augmented sword changed across the restart: ' .. sword.extra .. ' vs ' .. tostring(stored))
        assert(q:getItemCount(4098) == 4, 'crystals')
        XiTroveTest.cleanAccount(accid)
        os.remove(statePath())
    end)
end)
