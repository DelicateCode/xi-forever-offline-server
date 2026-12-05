-----------------------------------
-- XITrove M3: the REAL backend on both sides of a REAL whole-world restore made by the launcher.
--
-- Four phases, each in its own xi_test process, with the launcher's backup and restore between them
-- (C:\xifo-dev\xitrove-m3\scripts\run-real-world-dir.ps1 runs the sequence with the directory restore; this file
-- alone only runs one phase):
--
--   phase A   the backend stores items and records a cancellation                      -> the launcher makes a backup
--   phase B   the backend stores and withdraws more, and cancels another request       -> the launcher restores the backup
--   phase C   the backend, on the restored database: the trove is what it was at the backup, the fence holds, the
--             scope is another one although world place, account, character id and creation time are the same (so
--             only the epoch differs), and every request that carries the scope from before the restore is refused
--             ("epoch") - the transfer that was carried out after the backup and the request that was cancelled
--             after it included. History from before the backup is still history. An augmented weapon and a signed
--             stack stored before the backup come out as they went in.
--   phase D   the backend started once more on the restored world: what phase C did is there; another account sees
--             nothing of it; an account whose identity does not fit (owner) and a character whose token does not fit
--             the trove's history (restored) are refused and nothing moves.
--
-- The test engine removes its character when a process ends, so each phase has a new character on the SAME account;
-- phases B and C give it the same creation time (and the engine gives it the same id), which makes the scope depend
-- on the epoch alone. Disposable test database only (XiTroveTest exists only in the xi_test binary).
-----------------------------------

local WIND_CRYSTAL, FIRE_CRYSTAL, BRONZE_SWORD, SILVER_SHEET = 4098, 4096, 16535, 671
local AUGMENTS = '0200' .. '0120' .. '0228' .. string.rep('00', 18) -- kind, augment 1 (id 1 +4), augment 2 (id 2 +5)
local ACCOUNT_CREATED = '2026-11-23 01:02:03'
local CHAR_CREATED    = '2026-11-23 04:05:06' -- the character of phases B and C (the same one, as far as the server can tell)
local CHAR_CREATED_A  = '2026-11-23 03:03:03' -- phase A's character: an earlier one that had the same id

local function statePath()
    return XiTroveTest.scratchDir() .. '/xitrove-world-state.txt'
end

local function readState()
    local file = assert(io.open(statePath(), 'r'), 'the earlier phase did not run (no ' .. statePath() .. ')')
    local state = {}
    for line in file:lines() do
        local key, value = string.match(line, '^(%S+)%s+(.*)$')
        if key then
            state[key] = value
        end
    end

    file:close()
    return state
end

local function writeState(state)
    local file = assert(io.open(statePath(), 'w'))
    local keys = {}
    for key in pairs(state) do
        keys[#keys + 1] = key
    end

    table.sort(keys)
    for _, key in ipairs(keys) do
        file:write(key .. ' ' .. tostring(state[key]) .. '\n')
    end

    file:close()
end

local function slotOf(player, itemId)
    local found = player:findItem(itemId)
    return found and found:getSlotID() or nil
end

-- a character of the world's account, as every phase needs it
local function character(accid, created)
    local p = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
    if accid == nil then
        accid = XiTroveTest.accid(p)
        XiTroveTest.setAccountCreated(accid, ACCOUNT_CREATED)
    elseif XiTroveTest.accid(p) == accid then
        XiTroveTest.setAccountCreated(accid, ACCOUNT_CREATED)
    else
        XiTroveTest.recreateAccount(accid, 'TEST_' .. accid, ACCOUNT_CREATED)
        XiTroveTest.joinAccount(p, accid)
    end

    XiTroveTest.setCharCreated(p:getID(), created or CHAR_CREATED)
    return p, accid
end

local function rowsText(accid)
    local parts = {}
    for _, row in ipairs(XiTroveTest.troveRows(accid)) do
        parts[#parts + 1] = string.format('%d:%d:%d:%s:%s', row.id, row.itemid, row.quantity, tostring(row.extra), tostring(row.signature))
    end

    return table.concat(parts, ',')
end

describe('Module: xitrove world restore (M3, real backend)', function()
    before_each(function()
        XiTroveTest.reset()
        XiTroveTest.setEnabled(true)
        XiTroveTest.coopGuestTable(false)
    end)

    it('world phase A: transfers and a cancellation before the backup', function()
        local p, accid = character(nil, CHAR_CREATED_A)
        -- an augmented weapon (the augments are applied when the inventory is loaded from the database) ...
        p:addItem(BRONZE_SWORD)
        XiTroveTest.setInventoryExtraDb(p:getID(), slotOf(p, BRONZE_SWORD), AUGMENTS)
        p:gotoZone(xi.zone.GM_HOME)
        local sword = XiTroveTest.memoryItem(p, slotOf(p, BRONZE_SWORD))
        assert(sword.subAugmented and #sword.mods > 0, 'fixture: the sword is not augmented')
        -- ... and a signed stack
        p:addItem({ id = SILVER_SHEET, quantity = 6, signature = 'Tester' })
        assert(XiTroveTest.memoryItem(p, slotOf(p, SILVER_SHEET)).signature == 'Tester', 'fixture: signature')
        local scope = XiTroveScope(p)
        p:addItem(WIND_CRYSTAL, 9)
        for _, pair in ipairs({ { WIND_CRYSTAL, 4, 'worldA-crystal' }, { BRONZE_SWORD, 1, 'worldA-sword' }, { SILVER_SHEET, 4, 'worldA-sheet' } }) do
            local slot = slotOf(p, pair[1])
            local view = XiTroveInvSlot(p, slot)
            local r = XiTrovePut(p, scope, pair[3], slot, pair[1], pair[2], view.fp)
            assert(r.ok, 'phase A put ' .. pair[1] .. ': ' .. tostring(r.code))
        end

        assert(XiTroveVoid(p, scope, 'worldA-cancelled').voided == true, 'phase A cancellation')
        local info = XiTroveInfo(p)
        assert(info.ok and info.used == 3 and info.locked == '', 'phase A info')
        local acct = XiTroveTest.accountRow(accid)[1]
        assert(acct.owner_login ~= '' and acct.lock_state == '', 'phase A: the trove is not bound to its account')
        local epoch = XiTroveTest.epoch()
        writeState({ accid = accid, revA = info.rev, rowsA = rowsText(accid), logA = #XiTroveTest.logRows(accid), epochA = epoch.a .. '/' .. epoch.b,
            swordExtra = sword.extra, ownerA = acct.owner_login })
    end)

    it('world phase B: more transfers and a cancellation after the backup', function()
        local state = readState()
        local p, accid = character(tonumber(state.accid))
        local scope = XiTroveScope(p)
        assert(#scope == 16, 'phase B scope')
        local info = XiTroveInfo(p)
        assert(info.ok and info.rev == tonumber(state.revA) and info.locked == '', 'phase B starts from phase A: ' .. tostring(info.code) .. ' ' .. tostring(info.locked))

        p:addItem(FIRE_CRYSTAL, 6)
        local slot = slotOf(p, FIRE_CRYSTAL)
        local view = XiTroveInvSlot(p, slot)
        local done = XiTrovePut(p, scope, 'worldB-fire', slot, FIRE_CRYSTAL, 5, view.fp)
        assert(done.ok, 'phase B put: ' .. tostring(done.code))
        local crystalRow = tonumber(string.match(state.rowsA, '^(%d+):' .. WIND_CRYSTAL)) or tonumber(string.match(state.rowsA, ',(%d+):' .. WIND_CRYSTAL))
        assert(crystalRow, 'phase A crystal row not found in ' .. state.rowsA)
        assert(XiTroveTake(p, scope, 'worldB-take', crystalRow, WIND_CRYSTAL, 2).ok, 'phase B take')
        assert(XiTroveVoid(p, scope, 'worldB-cancelled').voided == true, 'phase B cancellation')
        assert(XiTrovePut(p, scope, 'worldB-cancelled', slot, FIRE_CRYSTAL, 1, XiTroveInvSlot(p, slot).fp).code == 'cancelled', 'phase B: the cancelled request is refused')
        assert(XiTroveStatus(p, scope, 'worldA-cancelled').cancelled == true, 'phase B: the cancellation of phase A')

        state.scopeB   = scope
        state.charidB  = p:getID()
        state.fireFp   = view.fp
        state.fireSlot = slot
        state.revB     = XiTroveInfo(p).rev
        local epoch    = XiTroveTest.epoch()
        state.epochB   = epoch.a .. '/' .. epoch.b
        assert(state.epochB == state.epochA, 'the epoch changed without a restore')
        assert(tonumber(state.revB) == tonumber(state.revA) + 2, 'phase B revision')
        writeState(state)
    end)

    it('world phase C: the backend on the restored world', function()
        local state = readState()
        local p, accid = character(tonumber(state.accid))
        local charid = p:getID()
        local old = state.scopeB
        local new = XiTroveScope(p)

        -- the restored world: the trove of phase A, nothing of phase B
        local info = XiTroveInfo(p)
        assert(info.ok and info.locked == '', 'the restored trove is locked or refused: ' .. tostring(info.code) .. ' / ' .. tostring(info.locked))
        assert(info.rev == tonumber(state.revA) and info.used == 3, 'revision ' .. tostring(info.rev) .. ' (phase A: ' .. state.revA .. ', phase B: ' .. state.revB .. ')')
        local acct = XiTroveTest.accountRow(accid)[1]
        assert(acct.owner_login == state.ownerA and acct.lock_state == '', 'the binding to the account is not that of the backup: ' .. tostring(acct.owner_login))
        assert(rowsText(accid) == state.rowsA, 'the stored rows are not those of the backup: ' .. rowsText(accid) .. ' vs ' .. state.rowsA)
        assert(#XiTroveTest.logRows(accid) == tonumber(state.logA), 'the request log is not that of the backup')

        -- the epoch is another one, and with it the scope - everything else in the scope is as it was in phase B
        local epoch = XiTroveTest.epoch()
        assert(epoch.a .. '/' .. epoch.b ~= state.epochB, 'the restore did not change the world epoch')
        assert(charid == tonumber(state.charidB), 'fixture: the character id differs from phase B (' .. charid .. ' vs ' .. state.charidB .. '), so the scope comparison would not isolate the epoch')
        assert(#new == 16 and new ~= old, 'the scope is the one from before the restore')

        -- requests of the earlier timeline: refused, whatever they are, and nothing moves
        p:addItem(FIRE_CRYSTAL, 6)
        local slot = slotOf(p, FIRE_CRYSTAL)
        local view = XiTroveInvSlot(p, slot)
        local before = { p:getItemCount(FIRE_CRYSTAL), rowsText(accid), #XiTroveTest.logRows(accid) }
        local r = XiTrovePut(p, old, 'worldB-fire', slot, FIRE_CRYSTAL, 5, view.fp)
        assert(r.ok ~= true and r.code == 'epoch', 'the transfer made after the backup, sent again under the old scope: ' .. tostring(r.code))
        r = XiTrovePut(p, old, 'worldB-cancelled', slot, FIRE_CRYSTAL, 1, view.fp)
        assert(r.ok ~= true and r.code == 'epoch', 'the request cancelled after the backup, under the old scope: ' .. tostring(r.code))
        assert(XiTroveVoid(p, old, 'worldC-new').code == 'epoch' and XiTroveStatus(p, old, 'worldB-fire').code == 'epoch', 'void / status under the old scope')
        local row = tonumber(string.match(state.rowsA, '^(%d+):')) or 1
        assert(XiTroveTake(p, old, 'worldC-take', row, WIND_CRYSTAL, 1).code == 'epoch', 'a withdrawal under the old scope')
        assert(p:getItemCount(FIRE_CRYSTAL) == before[1] and rowsText(accid) == before[2] and #XiTroveTest.logRows(accid) == before[3],
            'a request of the earlier timeline changed something')

        -- under the new scope: what was before the backup is still history; what came after it never happened here
        assert(XiTroveStatus(p, new, 'worldA-cancelled').cancelled == true, 'the cancellation from before the backup was lost')
        assert(XiTroveStatus(p, new, 'worldA-crystal').found == true, 'a transfer from before the backup was lost')
        local late = XiTroveStatus(p, new, 'worldB-fire')
        assert(late.found == false and late.cancelled == false, 'a transfer from after the backup is in the restored log')
        local lateVoid = XiTroveStatus(p, new, 'worldB-cancelled')
        assert(lateVoid.found == false and lateVoid.cancelled == false, 'a cancellation from after the backup is in the restored log')

        -- and the trove works: a new deposit, a withdrawal of a phase A row with its instance intact
        assert(XiTrovePut(p, new, 'worldC-fire', slot, FIRE_CRYSTAL, 2, view.fp).ok, 'a new deposit in the restored world')
        local swordRow, swordExtra
        for _, row2 in ipairs(XiTroveTest.troveRows(accid)) do
            if row2.itemid == BRONZE_SWORD then
                swordRow, swordExtra = row2.id, row2.extra
            end
        end

        assert(swordRow and XiTroveTake(p, new, 'worldC-sword', swordRow, BRONZE_SWORD, 1).ok, 'the sword of phase A comes out')
        assert(p:getItemCount(BRONZE_SWORD) == 1 and XiTroveInfo(p).locked == '', 'after the withdrawal')
        -- what was stored before the backup comes out as it went in: the augments, the signature
        assert(swordExtra == state.swordExtra, 'the stored sword is not the one of phase A')
        local back = XiTroveTest.memoryItem(p, slotOf(p, BRONZE_SWORD))
        assert(back.extra == state.swordExtra and back.subAugmented and #back.mods > 0, 'the sword lost its augments in the restore')
        local sheetRow
        for _, row2 in ipairs(XiTroveTest.troveRows(accid)) do
            if row2.itemid == SILVER_SHEET then
                assert(row2.signature == 'Tester' and row2.quantity == 4, 'the signed stack in the restored trove')
                sheetRow = row2.id
            end
        end

        assert(sheetRow and XiTroveTake(p, new, 'worldC-sheet', sheetRow, SILVER_SHEET, 2).ok, 'two signed sheets come out')
        assert(XiTroveTest.memoryItem(p, slotOf(p, SILVER_SHEET)).signature == 'Tester', 'the signature was lost')

        state.scopeC = new
        state.revC   = XiTroveInfo(p).rev
        state.rowsC  = rowsText(accid)
        state.logC   = #XiTroveTest.logRows(accid)
        state.tokenC = XiTroveTest.charVarDb(charid, '[WH]gen')
        state.epochC = epoch.a .. '/' .. epoch.b
        assert(tonumber(state.tokenC), 'phase C left no token on its character')
        writeState(state)
    end)

    it('world phase D: another restart; isolation; identity and history that do not fit are refused', function()
        local state = readState()
        local p, accid = character(tonumber(state.accid))
        local charid = p:getID()
        assert(charid == tonumber(state.charidB), 'fixture: the character id differs from phase C')
        -- (the test engine removed phase C's character with its variables when that process ended; the same character
        -- comes back with the token it had - as a real character does, whose variables stay in the database)
        XiTroveTest.setCharVarDb(charid, '[WH]gen', tonumber(state.tokenC))

        -- the backend, started again: the restored world as phase C left it
        local scope = XiTroveScope(p)
        local epoch = XiTroveTest.epoch()
        assert(epoch.a .. '/' .. epoch.b == state.epochC and scope == state.scopeC, 'epoch or scope changed over a restart')
        local info = XiTroveInfo(p)
        assert(info.ok and info.locked == '' and info.canTransfer == true, 'after the restart: ' .. tostring(info.code) .. ' / ' .. tostring(info.locked))
        assert(info.rev == tonumber(state.revC) and rowsText(accid) == state.rowsC and #XiTroveTest.logRows(accid) == tonumber(state.logC),
            'what phase C did is not there after the restart')
        assert(XiTroveStatus(p, scope, 'worldC-fire').found == true and XiTroveStatus(p, scope, 'worldA-cancelled').cancelled == true, 'history after the restart')

        -- a deposit and a withdrawal
        p:addItem(WIND_CRYSTAL, 3)
        local slot = slotOf(p, WIND_CRYSTAL)
        local put  = XiTrovePut(p, scope, 'worldD-crystal', slot, WIND_CRYSTAL, 3, XiTroveInvSlot(p, slot).fp)
        assert(put.ok, 'phase D put: ' .. tostring(put.code))
        local fireRow
        for _, row in ipairs(XiTroveTest.troveRows(accid)) do
            if row.itemid == FIRE_CRYSTAL then
                fireRow = row.id
            end
        end

        assert(fireRow and XiTroveTake(p, scope, 'worldD-fire', fireRow, FIRE_CRYSTAL, 1).ok and p:getItemCount(FIRE_CRYSTAL) == 1, 'phase D take')
        assert(XiTroveInfo(p).rev == tonumber(state.revC) + 2, 'phase D revision')

        -- another account: sees nothing of this trove and cannot reach into it; its own trove is its own
        local d     = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        local other = XiTroveTest.accid(d)
        assert(other ~= accid, 'fixture: the second character is on the same account')
        XiTroveTest.cleanAccount(other)
        local theirs = XiTroveScope(d)
        assert(XiTrovePage(d, 0, 10).count == 0, 'another account sees stacks of this trove')
        assert(XiTroveItem(d, fireRow).code == 'gone', 'another account reads a row')
        assert(XiTroveTake(d, theirs, 'worldD-foreign', fireRow, FIRE_CRYSTAL, 1).code == 'gone', 'another account takes a row')
        d:addItem(WIND_CRYSTAL, 2)
        local dslot = slotOf(d, WIND_CRYSTAL)
        assert(XiTrovePut(d, theirs, 'worldD-theirs', dslot, WIND_CRYSTAL, 2, XiTroveInvSlot(d, dslot).fp).ok, 'the other account\'s own deposit')
        assert(#XiTroveTest.troveRows(other) == 1 and XiTrovePage(p, 0, 10).count == #XiTroveTest.troveRows(accid), 'the two troves are not apart')

        -- identity that does not fit: the other account's id now belongs to an account made at another time
        local before = { rowsText(other), #XiTroveTest.logRows(other), d:getItemCount(WIND_CRYSTAL) }
        XiTroveTest.setAccountCreated(other, '2030-01-01 00:00:00')
        local owner = XiTroveInfo(d)
        assert(owner.locked == 'owner' and owner.canTransfer == false, 'an account of another identity opens the trove: ' .. tostring(owner.locked))
        d:addItem(FIRE_CRYSTAL, 2)
        local fslot = slotOf(d, FIRE_CRYSTAL)
        assert(XiTrovePut(d, theirs, 'worldD-owner', fslot, FIRE_CRYSTAL, 2, XiTroveInvSlot(d, fslot).fp).code == 'owner', 'a deposit under another identity')
        local theirRow = XiTroveTest.troveRows(other)[1].id
        assert(XiTroveTake(d, theirs, 'worldD-owner-take', theirRow, WIND_CRYSTAL, 1).code == 'owner', 'a withdrawal under another identity')
        assert(rowsText(other) == before[1] and #XiTroveTest.logRows(other) == before[2] and d:getItemCount(WIND_CRYSTAL) == before[3],
            'something moved under another identity')
        assert(XiTroveTest.accountRow(other)[1].lock_state == 'owner', 'the owner lock is not kept')
        assert(XiTroveInfo(p).locked == '', 'the first account was locked with the other')

        -- history that does not fit: the character comes back without the token of its last transfer (an older copy of it)
        before = { rowsText(accid), #XiTroveTest.logRows(accid), p:getItemCount(WIND_CRYSTAL), p:getItemCount(FIRE_CRYSTAL) }
        XiTroveTest.setCharVarDb(charid, '[WH]gen', tonumber(state.tokenC))
        p:addItem(WIND_CRYSTAL, 1)
        slot = slotOf(p, WIND_CRYSTAL)
        local stale = XiTrovePut(p, scope, 'worldD-stale', slot, WIND_CRYSTAL, 1, XiTroveInvSlot(p, slot).fp)
        assert(stale.ok ~= true and stale.code == 'restored', 'a character with an older token still transfers: ' .. tostring(stale.code))
        assert(XiTroveTake(p, scope, 'worldD-stale-take', fireRow, FIRE_CRYSTAL, 1).code == 'restored', 'a withdrawal with an older token')
        local locked = XiTroveInfo(p)
        assert(locked.locked == 'restored' and locked.canTransfer == false and XiTrovePage(p, 0, 10).ok, 'the lock, and reading a locked trove')
        assert(rowsText(accid) == before[1] and #XiTroveTest.logRows(accid) == before[2] and p:getItemCount(WIND_CRYSTAL) == before[3] + 1
            and p:getItemCount(FIRE_CRYSTAL) == before[4], 'something moved with an older token')
        assert(XiTroveTest.accountRow(accid)[1].lock_state == 'restored' and XiTroveTest.accountRow(accid)[1].lock_detail ~= '', 'the lock is not kept')

        XiTroveTest.cleanAccount(other)
        XiTroveTest.cleanAccount(accid)
        os.remove(statePath())
    end)
end)
