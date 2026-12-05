-----------------------------------
-- XITrove: cancelling a request id (XiTroveVoid), at the level of the C++ module.
--
-- The invariant under test: once a request id has been cancelled, that exact id is never carried out - however many
-- cancellations follow, whichever character of the account sends it, and after a restart of the server (the restart
-- itself is the two-process test at the end of this file: run-xi-test --filter 'void restart phase 1' / 'phase 2').
-- And the other way round: a transfer that was carried out is never reported as cancelled.
--
-- Disposable test database only (XiTroveTest exists only in the xi_test binary).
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

local item =
{
    FIRE_CRYSTAL = 4096,
    WIND_CRYSTAL = 4098,
    BRONZE_SWORD = 16535,
}

local counter = 0
local function newReqId()
    counter = counter + 1
    return string.format('v%05d%04d', os.time() % 100000, counter)
end

local function accidOf(player)
    return XiTroveTest.accid(player)
end

local function slotOf(player, itemId)
    local found = player:findItem(itemId)
    return found and found:getSlotID() or nil
end

local function put(player, slot, qty, reqid)
    local view = XiTroveInvSlot(player, slot)
    assert(view.ok, 'slot view refused: ' .. tostring(view.code))
    return XiTrovePut(player, reqid or newReqId(), slot, view.itemId, qty or view.qty, view.fp), view
end

local function voids(accid)
    local n = 0
    for _, row in ipairs(XiTroveTest.logRows(accid)) do
        if row.op == 'void' then
            n = n + 1
        end
    end

    return n
end

local function statePath()
    return XiTroveTest.scratchDir() .. '/xitrove-void-restart-state.txt'
end

local CREATED = '2026-11-22 03:04:05'
local phase1InThisProcess = false -- phase 2 only means something in another process

describe('Module: xitrove void', function()
    local players = {}
    local keepAccounts = false -- the restart test leaves its rows for the second process

    local function spawn(zone)
        local p = xi.test.world:spawnPlayer({ zone = zone or xi.zone.GM_HOME })
        players[#players + 1] = p
        return p
    end

    before_each(function()
        XiTroveTest.reset()
        XiTroveTest.setEnabled(true)
        XiTroveTest.coopGuestTable(false)
        players = {}
        keepAccounts = false
    end)

    after_each(function()
        XiTroveTest.clearFault()
        XiTroveTest.joinRaceVoid()
        for _, p in ipairs(players) do
            if not keepAccounts then
                XiTroveTest.cleanAccount(accidOf(p))
            end
        end

        XiTroveTest.reset()
    end)

    it('a cancelled request id is refused for good; nothing else changes', function()
        local p = spawn()
        local accid = accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local revBefore = XiTroveInfo(p).rev
        local id = newReqId()

        local v = XiTroveVoid(p, id)
        assert(v.ok and v.voided == true and v.op == 'void', 'void: ' .. tostring(v.code))
        local log = XiTroveTest.logRows(accid)
        assert(#log == 1 and log[1].reqid == id and log[1].op == 'void' and log[1].actor_charid == p:getID() and log[1].quantity == 0
            and log[1].itemid == 0, 'the cancellation row')
        assert(XiTroveInfo(p).rev == revBefore and XiTroveInfo(p).used == 0 and p:getItemCount(item.WIND_CRYSTAL) == 9, 'a cancellation changed the trove')

        -- the transfer, with the very parameters it would have had, and with others
        local r = put(p, slot, 4, id)
        assert(not r.ok and r.code == 'cancelled', 'deposit under a cancelled id: ' .. tostring(r.code))
        local view = XiTroveInvSlot(p, slot)
        assert(XiTrovePut(p, id, slot, view.itemId, 9, view.fp).code == 'cancelled', 'other parameters')
        assert(XiTroveTake(p, id, 1, item.WIND_CRYSTAL, 1).code == 'cancelled', 'a withdrawal under that id')
        assert(p:getItemCount(item.WIND_CRYSTAL) == 9 and #XiTroveTest.troveRows(accid) == 0 and #XiTroveTest.logRows(accid) == 1, 'something moved')
        assert(XiTroveTest.memoryItem(p, slot).qty == 9 and XiTroveInfo(p).rev == revBefore, 'memory or revision changed')

        -- status: no transfer under this id, and there never will be
        local s = XiTroveStatus(p, id)
        assert(s.ok and s.found == false and s.cancelled == true, 'status of a cancelled id')
        local unknown = XiTroveStatus(p, newReqId())
        assert(unknown.ok and unknown.found == false and unknown.cancelled == false, 'status of an unknown id')

        -- cancelling again is the same answer and no second row
        for _ = 1, 3 do
            local again = XiTroveVoid(p, id)
            assert(again.ok and again.voided == true, 'a repeated cancellation')
        end

        assert(#XiTroveTest.logRows(accid) == 1, 'a repeated cancellation wrote a row')

        -- the item is free: the same stack goes in under a new id
        local fresh = put(p, slot, 4)
        assert(fresh.ok and p:getItemCount(item.WIND_CRYSTAL) == 5, 'a new deposit after a cancellation: ' .. tostring(fresh.code))
    end)

    it('a transfer that was carried out is never reported as cancelled, and is not changed by the attempt', function()
        local p = spawn()
        local accid = accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local id = newReqId()
        local done, view = put(p, slot, 4, id)
        assert(done.ok, 'fixture: deposit')
        local before = XiTroveTest.logRows(accid)

        local v = XiTroveVoid(p, id)
        assert(v.ok and v.voided == false and v.op == 'put', 'void of a completed deposit: voided=' .. tostring(v.voided) .. ' op=' .. tostring(v.op))
        local after = XiTroveTest.logRows(accid)
        assert(#after == 1 and after[1].op == 'put' and after[1].result == before[1].result and after[1].params == before[1].params, 'the transfer\'s row changed')
        local s = XiTroveStatus(p, id)
        assert(s.found == true and s.op == 'put' and s.qty == 4 and s.cancelled == nil, 'status after the attempt')
        local replay = XiTrovePut(p, id, slot, view.itemId, 4, view.fp)
        assert(replay.ok and replay.replay == true and replay.row == done.row, 'the replay after the attempt')
        assert(p:getItemCount(item.WIND_CRYSTAL) == 5 and #XiTroveTest.troveRows(accid) == 1, 'items')

        -- the same for a withdrawal
        local tid = newReqId()
        local t = XiTroveTake(p, tid, done.row, item.WIND_CRYSTAL, 4)
        assert(t.ok, 'fixture: withdrawal')
        local tv = XiTroveVoid(p, tid)
        assert(tv.ok and tv.voided == false and tv.op == 'take', 'void of a completed withdrawal')
        assert(XiTroveTake(p, tid, done.row, item.WIND_CRYSTAL, 4).replay == true and p:getItemCount(item.WIND_CRYSTAL) == 9, 'replay of the withdrawal')
    end)

    it('many cancellations: none is forgotten (the oldest of 40 is still refused)', function()
        local p = spawn()
        local accid = accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local ids = {}
        for i = 1, 40 do
            ids[i] = newReqId()
            assert(XiTroveVoid(p, ids[i]).voided == true, 'cancellation ' .. i)
        end

        assert(voids(accid) == 40 and #XiTroveTest.logRows(accid) == 40, 'cancellation rows: ' .. voids(accid))
        -- a late copy of the oldest, of one in the middle (the ninth: the first the old list of eight would have lost
        -- its predecessor for) and of the newest
        for _, i in ipairs({ 1, 2, 9, 20, 40 }) do
            local r = put(p, slot, 1, ids[i])
            assert(not r.ok and r.code == 'cancelled', 'cancellation ' .. i .. ' of 40 was forgotten: ' .. tostring(r.code))
            assert(XiTroveStatus(p, ids[i]).cancelled == true, 'status ' .. i)
        end

        assert(p:getItemCount(item.WIND_CRYSTAL) == 9 and #XiTroveTest.troveRows(accid) == 0 and #XiTroveTest.logRows(accid) == 40, 'something moved')
        -- transfers in between do not disturb them either
        for _ = 1, 3 do
            assert(put(p, slot, 1).ok, 'a deposit between cancellations')
        end

        assert(put(p, slot, 1, ids[1]).code == 'cancelled' and voids(accid) == 40, 'the oldest after later transfers')
    end)

    it('a cancellation holds for the account: another character of it cannot carry the request out; other accounts are separate', function()
        local p, q, other = spawn(), spawn(), spawn()
        local accid = accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 5)
        local id = newReqId()
        assert(put(p, slotOf(p, item.WIND_CRYSTAL), 2).ok, 'fixture: a stored stack')
        local row = XiTroveTest.troveRows(accid)[1].id
        assert(XiTroveVoid(p, id).voided == true, 'void')

        -- the character is loaded again from the database (a change of area): the cancellation is not in its memory
        p:gotoZone(xi.zone.GM_HOME)
        assert(put(p, slotOf(p, item.WIND_CRYSTAL), 1, id).code == 'cancelled', 'after reloading the character')

        -- another character of the same account
        XiTroveTest.joinAccount(q, accid)
        assert(accidOf(q) == accid, 'fixture: same account')
        local t = XiTroveTake(q, id, row, item.WIND_CRYSTAL, 2)
        assert(not t.ok and t.code == 'cancelled', 'another character of the account carried a cancelled request out: ' .. tostring(t.code))
        assert(XiTroveVoid(q, id).voided == true and voids(accid) == 1, 'the same cancellation seen by the other character')

        -- another account: its request ids are its own
        local otherAcc = accidOf(other)
        assert(otherAcc ~= accid, 'fixture: another account')
        other:addItem(item.WIND_CRYSTAL, 4)
        local r = put(other, slotOf(other, item.WIND_CRYSTAL), 2, id)
        assert(r.ok, 'another account was refused for this account\'s cancellation: ' .. tostring(r.code))
        local ov = XiTroveVoid(other, id)
        assert(ov.voided == false and ov.op == 'put', 'the other account\'s own transfer under that id')
        -- and it cannot cancel anything in the first account
        local pid = newReqId()
        assert(XiTroveVoid(other, pid).voided == true, 'the other account cancels an id of its own')
        assert(voids(accid) == 1 and XiTroveStatus(p, pid).cancelled == false, 'a cancellation crossed accounts')
        p:addItem(item.FIRE_CRYSTAL, 2)
        assert(put(p, slotOf(p, item.FIRE_CRYSTAL), 1, pid).ok, 'the first account was refused for the other account\'s cancellation')
    end)

    it('who may not use the trove cannot cancel; a locked trove is not written to', function()
        local p = spawn()
        local accid = accidOf(p)
        assert(XiTroveVoid(p, 'bad id').code == 'badreq' and XiTroveVoid(p, '').code == 'badreq' and XiTroveVoid(p, string.rep('a', 33)).code == 'badreq'
            and XiTroveVoid(p).code == 'badreq' and XiTroveVoid(p, 'a|b').code == 'badreq' and XiTroveVoid(p, {}).code == 'badreq', 'bad request ids')

        -- a missing argument is a bad request for every function, not a crash (it used to end the process)
        assert(XiTroveStatus(p).code == 'badreq' and XiTrovePut(p).code == 'badreq' and XiTrovePut(p, 'x1', 1).code == 'badreq'
            and XiTroveTake(p).code == 'badreq' and XiTroveTake(p, 'x1', 1, 4096).code == 'badreq', 'missing arguments')
        assert(XiTroveItem(p).ok ~= true and XiTroveInvSlot(p).ok ~= true and XiTrovePage(p).ok ~= nil, 'missing arguments of the reading functions')

        XiTroveTest.setEnabled(false)
        assert(XiTroveVoid(p, newReqId()).code == 'disabled', 'switched off')
        XiTroveTest.setEnabled(true)

        local g = spawn()
        g:setCharVar('COOP_GUEST', 1)
        assert(XiTroveVoid(g, newReqId()).code == 'visitor' and #XiTroveTest.logRows(accidOf(g)) == 0, 'a visitor')

        -- a restored character locks the trove: no cancellation is written either
        p:addItem(item.WIND_CRYSTAL, 5)
        assert(put(p, slotOf(p, item.WIND_CRYSTAL), 2).ok, 'fixture: a transfer')
        XiTroveTest.setCharVarDb(p:getID(), '[WH]gen', nil)
        assert(XiTroveInfo(p).locked == 'restored', 'fixture: locked')
        local before = #XiTroveTest.logRows(accid)
        local v = XiTroveVoid(p, newReqId())
        assert(not v.ok and v.code == 'restored' and #XiTroveTest.logRows(accid) == before, 'a cancellation in a locked trove: ' .. tostring(v.code))
    end)

    it('the cancellation is all or nothing: a lost COMMIT answer is read back, a failed COMMIT cancels nothing', function()
        local p = spawn()
        local accid = accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)

        -- COMMIT happened, its answer was lost: the row is read back under the account lock
        local id = newReqId()
        XiTroveTest.setFault('commit-acklost')
        local v = XiTroveVoid(p, id)
        XiTroveTest.clearFault()
        assert(v.ok and v.voided == true, 'void with a lost COMMIT answer: ' .. tostring(v.code))
        assert(voids(accid) == 1 and put(p, slot, 1, id).code == 'cancelled' and not XiTroveTest.halted(), 'after the lost answer')

        -- COMMIT failed and the server rolled back: not cancelled, and the answer says so
        local id2 = newReqId()
        XiTroveTest.setFault('commit-rollback')
        local v2 = XiTroveVoid(p, id2)
        XiTroveTest.clearFault()
        assert(not v2.ok and v2.code == 'db', 'void with a failed COMMIT: ' .. tostring(v2.code) .. ' voided=' .. tostring(v2.voided))
        assert(voids(accid) == 1 and XiTroveStatus(p, id2).cancelled == false, 'a failed cancellation left a row')
        local r = put(p, slot, 2, id2)
        assert(r.ok and p:getItemCount(item.WIND_CRYSTAL) == 7, 'the request is still usable after a failed cancellation: ' .. tostring(r.code))

        -- the statement itself fails (the unique key refuses a second row of the id): nothing is half done
        local v3 = XiTroveVoid(p, id2)
        assert(v3.ok and v3.voided == false and v3.op == 'put' and #XiTroveTest.logRows(accid) == 2, 'void after that transfer')
    end)

    -----------------------------------------------------------------------------------------------------------------
    -- two requests at the same time, on two database connections
    -----------------------------------------------------------------------------------------------------------------
    it('concurrent, the transfer first: the cancellation waits for it and reports the transfer', function()
        for _, case in ipairs({ { op = 'put', step = 8 }, { op = 'put', step = 4 }, { op = 'put', step = 2 }, { op = 'take', step = 8 }, { op = 'take', step = 3 } }) do
            local p = spawn()
            local accid = accidOf(p)
            p:addItem(item.WIND_CRYSTAL, 9)
            local slot = slotOf(p, item.WIND_CRYSTAL)
            local stored = put(p, slot, 3)
            assert(stored.ok, 'fixture')
            local id = newReqId()
            XiTroveTest.raceVoid(accid, p:getID(), id)

            -- the cancellation starts on a second connection while the transfer's transaction holds the account lock
            -- (every step from 2 on is after the lock was taken), and is given 400 ms to get past it
            XiTroveTest.setFault('race-void', case.step)
            local r
            if case.op == 'put' then
                r = put(p, slot, 2, id)
            else
                r = XiTroveTake(p, id, stored.row, item.WIND_CRYSTAL, 2)
            end

            XiTroveTest.clearFault()
            local race = XiTroveTest.joinRaceVoid()
            assert(r.ok, case.op .. ' step ' .. case.step .. ': the transfer lost against a later cancellation: ' .. tostring(r.code))
            assert(race.result == 'exists:' .. case.op, case.op .. ' step ' .. case.step .. ': the cancellation said "' .. tostring(race.result) .. '"')
            assert(race.blocked == true, case.op .. ' step ' .. case.step .. ': the cancellation did not wait for the open transfer')

            local rows = 0
            for _, row in ipairs(XiTroveTest.logRows(accid)) do
                if row.reqid == id then
                    rows = rows + 1
                    assert(row.op == case.op, 'the id belongs to "' .. row.op .. '"')
                end
            end

            assert(rows == 1, rows .. ' rows for one request id')
            local v = XiTroveVoid(p, id)
            assert(v.ok and v.voided == false and v.op == case.op, 'a completed transfer reported as cancelled afterwards')
            assert(XiTroveStatus(p, id).found == true, 'status')
            XiTroveTest.cleanAccount(accid)
        end
    end)

    it('concurrent, the transfer\'s transaction is open but has not locked yet: the cancellation wins and the transfer is refused', function()
        local p = spawn()
        local accid = accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local id = newReqId()
        XiTroveTest.raceVoid(accid, p:getID(), id)
        -- step 1 is before the deposit takes the account lock (its own check of the id, made earlier, found nothing)
        XiTroveTest.setFault('race-void', 1)
        local r = put(p, slot, 2, id)
        XiTroveTest.clearFault()
        local race = XiTroveTest.joinRaceVoid()
        assert(race.result == 'voided' and race.blocked == false, 'the cancellation: ' .. tostring(race.result))
        assert(not r.ok and r.code == 'cancelled', 'the deposit was carried out after its id was cancelled: ' .. tostring(r.code))
        assert(p:getItemCount(item.WIND_CRYSTAL) == 9 and XiTroveTest.memoryItem(p, slot).qty == 9 and #XiTroveTest.troveRows(accid) == 0, 'items moved')
        assert(voids(accid) == 1 and #XiTroveTest.logRows(accid) == 1 and not XiTroveTest.halted(), 'log')
        -- the stack is not left claimed: it can be deposited under a new id
        assert(put(p, slot, 2).ok, 'the stack stayed reserved after the refused deposit')
    end)

    it('concurrent, the cancellation first: the transfer waits for it and is refused', function()
        for _, op in ipairs({ 'put', 'take' }) do
            local p = spawn()
            local accid = accidOf(p)
            p:addItem(item.WIND_CRYSTAL, 9)
            local slot = slotOf(p, item.WIND_CRYSTAL)
            local stored = put(p, slot, 3)
            assert(stored.ok, 'fixture')
            local before = { inv = p:getItemCount(item.WIND_CRYSTAL), rows = #XiTroveTest.troveRows(accid), rev = XiTroveInfo(p).rev }
            local id = newReqId()

            -- the cancellation's row is written but not committed; its connection holds the account lock for 700 ms
            assert(XiTroveTest.voidElsewhere(accid, p:getID(), id, 700) == true, 'fixture: the cancellation is in progress')
            local r
            if op == 'put' then
                r = put(p, slot, 2, id)
            else
                r = XiTroveTake(p, id, stored.row, item.WIND_CRYSTAL, 2)
            end

            local race = XiTroveTest.joinRaceVoid()
            assert(race.result == 'voided', op .. ': the cancellation said "' .. tostring(race.result) .. '"')
            assert(not r.ok and r.code == 'cancelled', op .. ': carried out although its cancellation was already being written: ' .. tostring(r.code))
            assert(p:getItemCount(item.WIND_CRYSTAL) == before.inv and #XiTroveTest.troveRows(accid) == before.rows and XiTroveInfo(p).rev == before.rev,
                op .. ': something moved')
            assert(voids(accid) == 1 and not XiTroveTest.halted(), op .. ': log')
            assert(XiTroveStatus(p, id).cancelled == true, op .. ': status')
            -- nothing is left reserved
            assert(put(p, slot, 1).ok and XiTroveTake(p, newReqId(), stored.row, item.WIND_CRYSTAL, 1).ok, op .. ': the items are still usable')
            XiTroveTest.cleanAccount(accid)
        end
    end)

    it('two cancellations of one id at the same time: one row', function()
        local p = spawn()
        local accid = accidOf(p)
        XiTroveInfo(p)
        local id = newReqId()
        assert(XiTroveTest.voidElsewhere(accid, p:getID(), id, 400) == true, 'fixture')
        local v = XiTroveVoid(p, id)
        local race = XiTroveTest.joinRaceVoid()
        assert(race.result == 'voided' and v.ok and v.voided == true, 'both: ' .. tostring(race.result) .. ' / ' .. tostring(v.code))
        assert(voids(accid) == 1 and #XiTroveTest.logRows(accid) == 1, 'rows: ' .. #XiTroveTest.logRows(accid))
    end)

    -----------------------------------------------------------------------------------------------------------------
    -- restart: two xi_test processes
    -----------------------------------------------------------------------------------------------------------------
    it('void restart phase 1: cancel, carry one out, remember', function()
        keepAccounts = true
        local p = spawn()
        local accid = accidOf(p)
        XiTroveTest.setAccountCreated(accid, CREATED)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local ids = {}
        for i = 1, 12 do
            ids[i] = 'vrestart' .. i
            assert(XiTroveVoid(p, ids[i]).voided == true, 'cancellation ' .. i)
        end

        local done = put(p, slot, 4, 'vrestartdone')
        assert(done.ok, 'deposit')
        local out = assert(io.open(statePath(), 'w'))
        out:write(string.format('%d %d %d\n', accid, done.row, XiTroveInfo(p).rev))
        out:close()
        phase1InThisProcess = true
    end)

    it('void restart phase 2: in a new process the cancellations still hold and the transfer is still a transfer', function()
        local file = assert(io.open(statePath(), 'r'), 'phase 1 did not run (no ' .. statePath() .. ')')
        local accid, row, rev = file:read('*n', '*n', '*n')
        file:close()
        if phase1InThisProcess then
            -- the whole file was run at once: no restart happened, so there is nothing to show here (and the test world
            -- reuses the first phase's character id). Leave nothing behind and say so.
            print('[xitrove_void] restart phase 2 skipped: phase 1 ran in this same process (run the two phases separately)')
            XiTroveTest.cleanAccount(accid)
            os.remove(statePath())
            return
        end

        assert(voids(accid) == 12, 'cancellation rows after the restart: ' .. voids(accid))
        keepAccounts = true
        local q = spawn()
        if accidOf(q) == accid then
            XiTroveTest.setAccountCreated(accid, CREATED)
        else
            XiTroveTest.recreateAccount(accid, 'TEST_' .. accid, CREATED)
            XiTroveTest.joinAccount(q, accid)
        end

        local info = XiTroveInfo(q)
        assert(info.ok and info.locked == '' and info.rev == rev and info.used == 1, 'info after the restart: ' .. tostring(info.code) .. ' ' .. tostring(info.locked))
        q:addItem(item.WIND_CRYSTAL, 5)
        local slot = slotOf(q, item.WIND_CRYSTAL)
        for i = 1, 12 do
            local id = 'vrestart' .. i
            assert(XiTroveStatus(q, id).cancelled == true, 'status of cancellation ' .. i .. ' after the restart')
            local r = (i % 2 == 0) and put(q, slot, 1, id) or XiTroveTake(q, id, row, item.WIND_CRYSTAL, 1)
            assert(not r.ok and r.code == 'cancelled', 'cancellation ' .. i .. ' did not survive the restart: ' .. tostring(r.code))
        end

        assert(q:getItemCount(item.WIND_CRYSTAL) == 5 and XiTroveTest.troveRows(accid)[1].quantity == 4, 'something moved after the restart')
        local v = XiTroveVoid(q, 'vrestartdone')
        assert(v.ok and v.voided == false and v.op == 'put', 'the completed deposit is reported as cancelled after the restart')
        assert(XiTroveVoid(q, 'vrestart1').voided == true and voids(accid) == 12, 'a repeated cancellation after the restart')
        XiTroveTest.cleanAccount(accid)
        os.remove(statePath())
    end)
end)
