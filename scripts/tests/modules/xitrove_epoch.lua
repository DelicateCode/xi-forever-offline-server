-----------------------------------
-- XITrove M3, batch 0, at the level of the C++ module (modules/custom/cpp/xitrove.cpp):
--   * the scope every put, take, void and status must carry, and its check against the server's own value;
--   * the world epoch: made once (also when several map servers start together), replaced by a whole-world restore;
--   * generation tokens: random, never the value they replace;
--   * a character id that returns with a new character; two copies of one world.
--
-- What stands for what here (nothing below restores a real database or starts a second server process):
--   XiTroveTest.setEpoch(a, b)        the launcher's last step of a verified whole-world restore
--   XiTroveTest.forgetRequest(...)    "the restore went back to before this request": its log row is gone
--   XiTroveTest.placeSalt(text)       the same database content running somewhere else
--   XiTroveTest.epochRace(n)          n map servers reaching the epoch check at the same moment (n connections)
--   XiTroveTest.setCharCreated(...)   the character id now belongs to a character created at another time
-- Disposable test database only (XiTroveTest exists only in the xi_test binary).
-----------------------------------

local item =
{
    FIRE_CRYSTAL = 4096,
    WIND_CRYSTAL = 4098,
}

local counter = 0
local function newReqId()
    counter = counter + 1
    return string.format('e%05d%04d', os.time() % 100000, counter)
end

local function accidOf(player)
    return XiTroveTest.accid(player)
end

local function slotOf(player, itemId)
    local found = player:findItem(itemId)
    return found and found:getSlotID() or nil
end

-- the backend exactly as the adapter calls it: the scope is whatever the caller gives
local function put(player, scope, slot, qty, reqid)
    local view = XiTroveInvSlot(player, slot)
    assert(view.ok, 'slot view refused: ' .. tostring(view.code))
    return XiTrovePut(player, scope, reqid or newReqId(), slot, view.itemId, qty or view.qty, view.fp), view
end

local function flat(value, out, path)
    if type(value) ~= 'table' then
        out[#out + 1] = path .. '=' .. tostring(value)
        return
    end

    local keys = {}
    for k in pairs(value) do
        keys[#keys + 1] = tostring(k)
    end

    table.sort(keys)
    for _, k in ipairs(keys) do
        local v = value[k]
        if v == nil then
            v = value[tonumber(k)]
        end

        flat(v, out, path .. '.' .. k)
    end
end

-- everything a refused request must leave exactly as it was
local function state(player)
    XiTroveInfo(player) -- the account row is made on first use: a comparison starts after it
    local charid, accid = player:getID(), accidOf(player)
    local out = {}
    flat({
        inv   = XiTroveTest.inventoryRows(charid),
        trove = XiTroveTest.troveRows(accid),
        log   = XiTroveTest.logRows(accid),
        fence = XiTroveTest.fenceRows(accid),
        gen   = XiTroveTest.charVarDb(charid, '[WH]gen') or 'none',
        acct  = XiTroveTest.accountRow(accid),
        count = player:getItemCount(item.WIND_CRYSTAL),
    }, out, 's')
    return table.concat(out, '\n')
end

describe('Module: xitrove epoch, scope and tokens (M3)', function()
    local players = {}
    local saved

    local function spawn(zone)
        local p = xi.test.world:spawnPlayer({ zone = zone or xi.zone.GM_HOME })
        players[#players + 1] = p
        return p
    end

    before_each(function()
        XiTroveTest.reset()
        XiTroveTest.setEnabled(true)
        XiTroveTest.coopGuestTable(false)
        saved   = XiTroveTest.epoch()
        players = {}
    end)

    after_each(function()
        XiTroveTest.clearFault()
        XiTroveTest.placeSalt(nil)
        XiTroveTest.nextTokens({})
        if saved and saved.a and saved.b then
            XiTroveTest.setEpoch(saved.a, saved.b)
        end

        for _, p in ipairs(players) do
            XiTroveTest.cleanAccount(accidOf(p))
        end

        XiTroveTest.reset()
    end)

    ---------------------------------------------------------------------------------------------------------------
    -- T-E1
    ---------------------------------------------------------------------------------------------------------------
    it('T-E1: put, take, void and status are refused without the current scope and change nothing', function()
        local p = spawn()
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot  = slotOf(p, item.WIND_CRYSTAL)
        local scope = XiTroveScope(p)
        assert(type(scope) == 'string' and #scope == 16 and string.match(scope, '^[0-9a-f]+$'), 'the scope: ' .. tostring(scope))
        assert(scope == XiTroveScope(p) and scope == XiTroveTest.scope(p:getID()), 'the scope is not stable between two calls')

        local stored = put(p, scope, slot, 3)
        assert(stored.ok, 'fixture: a deposit with the current scope: ' .. tostring(stored.code))
        local doneId = XiTroveTest.logRows(accidOf(p))[1].reqid
        local before = state(p)

        local other = string.sub(scope, 1, 15) .. (string.sub(scope, 16) == '0' and '1' or '0')
        local bad =
        {
            { 'nil',              nil },
            { 'empty',            '' },
            { 'one bit off',      other },
            { 'upper case',       string.upper(scope) },
            { 'too short',        string.sub(scope, 1, 15) },
            { 'too long',         scope .. '0' },
            { 'with a space',     string.sub(scope, 1, 15) .. ' ' },
            { 'not hex',          'zzzzzzzzzzzzzzzz' },
            { 'a number',         12345 },
            { 'a table',          {} },
            { 'true',             true },
            { 'sql',              "' OR '1'='1'----" },
        }
        for _, case in ipairs(bad) do
            local name, s = case[1], case[2]
            local view = XiTroveInvSlot(p, slot)
            local r = XiTrovePut(p, s, newReqId(), slot, view.itemId, 2, view.fp)
            assert(r.ok ~= true and r.code == 'epoch', name .. ': put answered ' .. tostring(r.code))
            r = XiTroveTake(p, s, newReqId(), stored.row, item.WIND_CRYSTAL, 1)
            assert(r.ok ~= true and r.code == 'epoch', name .. ': take answered ' .. tostring(r.code))
            r = XiTroveVoid(p, s, newReqId())
            assert(r.ok ~= true and r.code == 'epoch', name .. ': void answered ' .. tostring(r.code))
            r = XiTroveStatus(p, s, doneId)
            assert(r.ok ~= true and r.code == 'epoch' and r.found == nil, name .. ': status answered ' .. tostring(r.code))
            -- a replay of a completed request is refused too: nothing of this account's history is given out
            r = XiTrovePut(p, s, doneId, slot, view.itemId, 3, view.fp)
            assert(r.ok ~= true and r.code == 'epoch' and r.replay == nil, name .. ': replay answered ' .. tostring(r.code))
            assert(state(p) == before, name .. ': a refused request changed something')
        end

        -- the request id is still judged first (a malformed request is a malformed request)
        assert(XiTroveVoid(p, other, 'bad id').code == 'badreq' and XiTroveStatus(p, other).code == 'badreq', 'badreq before epoch')
        -- and with the scope everything works as before
        assert(XiTroveStatus(p, scope, doneId).found == true, 'status with the scope')
        assert(XiTroveTake(p, scope, newReqId(), stored.row, item.WIND_CRYSTAL, 3).ok, 'take with the scope')
    end)

    it('T-E1b: the scope is compared again inside the transaction, under the account lock', function()
        local p = spawn()
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot  = slotOf(p, item.WIND_CRYSTAL)
        local scope = XiTroveScope(p)
        local stored = put(p, scope, slot, 3)
        assert(stored.ok, 'fixture')
        local before = state(p)
        local epoch  = XiTroveTest.epoch()

        -- the epoch changes after the check before the transaction (the test build does it inside the transaction)
        XiTroveTest.setFault('epoch-rotate', 0)
        local r = put(p, scope, slot, 2)
        assert(r.ok ~= true and r.code == 'epoch', 'put: ' .. tostring(r.code))
        r = XiTroveTake(p, scope, newReqId(), stored.row, item.WIND_CRYSTAL, 1)
        assert(r.ok ~= true and r.code == 'epoch', 'take: ' .. tostring(r.code))
        XiTroveTest.clearFault()

        local after = XiTroveTest.epoch()
        assert(after.a == epoch.a and after.b == epoch.b, 'the refused transaction left its epoch change behind')
        assert(state(p) == before and XiTroveTest.halted() == false, 'a transfer refused in the transaction changed something')
        assert(put(p, scope, slot, 2).ok, 'the next transfer')
    end)

    ---------------------------------------------------------------------------------------------------------------
    -- T-E2, T-E3
    ---------------------------------------------------------------------------------------------------------------
    it('T-E2: after the epoch is replaced every earlier scope is refused; T-E3: replay works inside the new epoch', function()
        local p = spawn()
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local old  = XiTroveScope(p)
        local id   = newReqId()
        local done, first = put(p, old, slot, 4, id)
        assert(done.ok and done.replay == false, 'fixture: a deposit')
        -- the same request again: the same id and the same parameters (the fingerprint it was sent with)
        local again = XiTrovePut(p, old, id, slot, first.itemId, 4, first.fp)
        assert(again.ok and again.replay == true and #XiTroveTest.logRows(accidOf(p)) == 1, 'T-E3: replay inside the epoch: ' .. tostring(again.code))
        assert(XiTrovePut(p, old, id, slot, first.itemId, 3, first.fp).code == 'reqid', 'T-E3: the id with other parameters')

        -- what the launcher does at the end of a whole-world restore
        XiTroveTest.setEpoch(saved.a % 2147483646 + 1, saved.b)
        local new = XiTroveScope(p)
        assert(#new == 16 and new ~= old, 'the scope did not change with the epoch')

        local before = state(p)
        local view   = XiTroveInvSlot(p, slot)
        assert(XiTrovePut(p, old, newReqId(), slot, view.itemId, 1, view.fp).code == 'epoch', 'a new deposit under the old scope')
        assert(XiTrovePut(p, old, id, slot, first.itemId, 4, first.fp).code == 'epoch', 'the completed deposit again under the old scope')
        assert(XiTroveTake(p, old, newReqId(), done.row, item.WIND_CRYSTAL, 1).code == 'epoch', 'a withdrawal under the old scope')
        assert(XiTroveVoid(p, old, newReqId()).code == 'epoch', 'a cancellation under the old scope')
        assert(XiTroveStatus(p, old, id).code == 'epoch', 'a status question under the old scope')
        assert(state(p) == before, 'requests of the old epoch changed something')

        -- the same world under its new epoch: history that is in the database is still history
        local replay = XiTrovePut(p, new, id, slot, first.itemId, 4, first.fp)
        assert(replay.ok and replay.replay == true and #XiTroveTest.logRows(accidOf(p)) == 1, 'T-E3: replay of a logged request under the new scope')
        assert(XiTroveStatus(p, new, id).found == true, 'status under the new scope')
        assert(XiTroveTake(p, new, newReqId(), done.row, item.WIND_CRYSTAL, 4).ok, 'a new transfer under the new scope')

        -- the epoch only: changing b alone, or back to the first values, behaves the same way
        XiTroveTest.setEpoch(saved.a % 2147483646 + 1, saved.b % 2147483646 + 1)
        assert(XiTroveScope(p) ~= new and XiTroveScope(p) ~= old, 'the second number is not part of the scope')
        XiTroveTest.setEpoch(saved.a, saved.b)
        assert(XiTroveScope(p) == old, 'the same epoch does not give the same scope')
    end)

    ---------------------------------------------------------------------------------------------------------------
    -- T-E4, T-E5
    ---------------------------------------------------------------------------------------------------------------
    it('T-E4: a cancelled request whose row a restore removed is refused under the old scope', function()
        local p = spawn()
        local accid = accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local old  = XiTroveScope(p)
        local view = XiTroveInvSlot(p, slot)
        local id   = newReqId()
        assert(XiTroveVoid(p, old, id).voided == true, 'fixture: the cancellation')
        assert(XiTrovePut(p, old, id, slot, view.itemId, 5, view.fp).code == 'cancelled', 'fixture: refused while the row is there')

        -- the whole world is restored to a time before the cancellation: the row is gone, the epoch is another
        XiTroveTest.forgetRequest(accid, id)
        XiTroveTest.setEpoch(saved.a % 2147483646 + 1, saved.b % 2147483646 + 1)
        assert(#XiTroveTest.logRows(accid) == 0, 'fixture: the log has no row')
        local before = state(p)

        -- the original line arrives (typed, a macro, a line held somewhere): same id, same parameters, old scope
        local r = XiTrovePut(p, old, id, slot, view.itemId, 5, view.fp)
        assert(r.ok ~= true and r.code == 'epoch', 'the cancelled request under the old scope: ' .. tostring(r.code))
        assert(XiTroveVoid(p, old, id).code == 'epoch' and XiTroveStatus(p, old, id).code == 'epoch', 'void / status of it')
        assert(state(p) == before and p:getItemCount(item.WIND_CRYSTAL) == 9 and #XiTroveTest.troveRows(accid) == 0, 'it moved an item')
    end)

    it('T-E5: without a new epoch the same lost row lets the request run (the limit of an import done by hand)', function()
        -- This is the documented limit, not a guarantee: a database rolled back by hand, without the launcher's
        -- restore, keeps its epoch, and the server cannot know that a cancellation existed.
        local p = spawn()
        local accid = accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot  = slotOf(p, item.WIND_CRYSTAL)
        local scope = XiTroveScope(p)
        local view  = XiTroveInvSlot(p, slot)
        local id    = newReqId()
        assert(XiTroveVoid(p, scope, id).voided == true, 'fixture: the cancellation')
        XiTroveTest.forgetRequest(accid, id)
        local r = XiTrovePut(p, scope, id, slot, view.itemId, 5, view.fp)
        assert(r.ok == true and p:getItemCount(item.WIND_CRYSTAL) == 4, 'the request did not run: the scope check is not what refused it in T-E4')
    end)

    ---------------------------------------------------------------------------------------------------------------
    -- T-E8 and the epoch itself
    ---------------------------------------------------------------------------------------------------------------
    it('T-E8: map servers that start together make one epoch; an existing epoch is kept', function()
        local p = spawn()
        for round = 1, 6 do
            local race = XiTroveTest.epochRace(8) -- (it removes the epoch first)
            assert(race.succeeded == 8, 'round ' .. round .. ': ' .. tostring(race.succeeded) .. ' of 8 starters succeeded')
            assert(race.pairs == 1, 'round ' .. round .. ': the starters read ' .. tostring(race.pairs) .. ' different epochs')
            local e = XiTroveTest.epoch()
            assert(e.a >= 1 and e.a <= 2147483646 and e.b >= 1 and e.b <= 2147483646, 'the epoch is out of range')
            assert(race.pair == e.a .. '/' .. e.b, 'what the starters read is not what the database holds')
        end

        local e = XiTroveTest.epoch()
        local s = XiTroveScope(p)
        assert(XiTroveTest.ensureEpoch() == true, 'ensure with an epoch present')
        local same = XiTroveTest.epoch()
        assert(same.a == e.a and same.b == e.b and XiTroveScope(p) == s, 'an existing epoch was replaced')

        -- a damaged half (0) is made anew; the other half stays
        XiTroveTest.setEpoch(0, e.b)
        assert(XiTroveScope(p) == '', 'a scope without a whole epoch')
        assert(XiTroveTest.ensureEpoch() == true, 'ensure with half an epoch')
        local mended = XiTroveTest.epoch()
        assert(mended.a >= 1 and mended.b == e.b, 'half an epoch was not mended')
    end)

    it('no epoch, no scope: nothing can be transferred, and nothing is cached in the process', function()
        local p = spawn()
        p:addItem(item.WIND_CRYSTAL, 5)
        local slot  = slotOf(p, item.WIND_CRYSTAL)
        local scope = XiTroveScope(p)
        XiTroveTest.setEpoch(nil, nil)
        assert(XiTroveScope(p) == '', 'a scope without an epoch')
        local before = state(p)
        local view = XiTroveInvSlot(p, slot)
        assert(XiTrovePut(p, scope, newReqId(), slot, view.itemId, 1, view.fp).code == 'epoch', 'put with the scope from before')
        assert(XiTrovePut(p, '', newReqId(), slot, view.itemId, 1, view.fp).code == 'epoch', 'put with an empty scope')
        assert(XiTroveVoid(p, scope, newReqId()).code == 'epoch' and XiTroveStatus(p, scope, newReqId()).code == 'epoch', 'void / status')
        assert(state(p) == before, 'something changed without an epoch')
        XiTroveTest.setEpoch(saved.a, saved.b)
        assert(XiTroveScope(p) == scope and put(p, scope, slot, 1).ok, 'the epoch back: the same scope works again (read from the database each time)')
    end)

    it('the scope names the place, the character and the account\'s other characters apart', function()
        local p, q, other = spawn(), spawn(), spawn()
        XiTroveTest.joinAccount(q, accidOf(p))
        p:addItem(item.WIND_CRYSTAL, 6)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local sp, sq, so = XiTroveScope(p), XiTroveScope(q), XiTroveScope(other)
        assert(sp ~= sq and sp ~= so and sq ~= so, 'two characters share a scope')

        -- cross-account and cross-character: another character's scope is not this character's
        local before = state(p)
        local view = XiTroveInvSlot(p, slot)
        assert(XiTrovePut(p, sq, newReqId(), slot, view.itemId, 1, view.fp).code == 'epoch', 'the scope of another character of the account')
        assert(XiTrovePut(p, so, newReqId(), slot, view.itemId, 1, view.fp).code == 'epoch', 'the scope of another account\'s character')
        assert(XiTroveVoid(p, so, newReqId()).code == 'epoch', 'void with another account\'s scope')
        assert(state(p) == before and #XiTroveTest.logRows(accidOf(other)) == 0, 'a request with a foreign scope changed something')

        -- the same database running elsewhere (a copied world): requests issued by the original are refused there
        XiTroveTest.placeSalt('another folder')
        local elsewhere = XiTroveScope(p)
        assert(#elsewhere == 16 and elsewhere ~= sp, 'a copy elsewhere has the scope of the original')
        assert(XiTrovePut(p, sp, newReqId(), slot, view.itemId, 1, view.fp).code == 'epoch', 'the original\'s scope in the copy')
        assert(put(p, elsewhere, slot, 1).ok, 'the copy\'s own scope in the copy')
        XiTroveTest.placeSalt(nil)
        assert(XiTroveScope(p) == sp, 'the original\'s scope changed')
    end)

    it('who may not use the trove gets no scope and the same refusals as before', function()
        local g = spawn()
        local scope = XiTroveScope(g)
        g:setCharVar('COOP_GUEST', 1)
        assert(XiTroveScope(g) == '', 'a visitor got a scope')
        assert(XiTroveVoid(g, scope, newReqId()).code == 'visitor' and XiTroveStatus(g, scope, newReqId()).code == 'visitor', 'a visitor')
        g:setCharVar('COOP_GUEST', 0)
        XiTroveTest.setEnabled(false)
        assert(XiTroveScope(g) == '' and XiTroveVoid(g, scope, newReqId()).code == 'disabled', 'switched off')
    end)

    ---------------------------------------------------------------------------------------------------------------
    -- T-H1: tokens
    ---------------------------------------------------------------------------------------------------------------
    it('T-H1: every transfer gives the character another random token; var and record always agree', function()
        local p = spawn()
        local charid, accid = p:getID(), accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 12)
        p:addItem(item.FIRE_CRYSTAL, 12)
        p:addItem(item.WIND_CRYSTAL, 12)
        local scope = XiTroveScope(p)
        local seen, last, distinct = {}, nil, 0
        local rows = {}
        for i = 1, 24 do
            local r = put(p, scope, slotOf(p, (i % 2 == 0) and item.FIRE_CRYSTAL or item.WIND_CRYSTAL), 1)
            assert(r.ok, 'transfer ' .. i .. ': ' .. tostring(r.code))
            rows[#rows + 1] = r.row
            local token = XiTroveTest.charVarDb(charid, '[WH]gen')
            local fence = XiTroveTest.fenceRows(accid)
            assert(type(token) == 'number' and token >= 1 and token <= 2000000000, 'token out of range: ' .. tostring(token))
            assert(#fence == 1 and fence[1].gen == token and fence[1].value == token and p:getCharVar('[WH]gen') == token, 'var, record and cache differ after transfer ' .. i)
            assert(token ~= last, 'transfer ' .. i .. ' kept the token it replaced')
            if not seen[token] then
                seen[token] = true
                distinct = distinct + 1
            end

            last = token
        end

        -- not a counter: 24 draws from two thousand million; a repeat among them has a chance of about 1 in 7 million
        assert(distinct == 24, 'only ' .. distinct .. ' different tokens in 24 transfers')
        local log = XiTroveTest.logRows(accid)
        local rising = true
        for i = 2, #log do
            assert(log[i].id > log[i - 1].id, 'the request log is not in order of its ids')
            rising = rising and log[i].gen > log[i - 1].gen
        end

        assert(#log == 24 and rising == false, 'the tokens rise like a counter')
        -- withdrawals and cancellations: a withdrawal gives a new token, a cancellation none
        local before = XiTroveTest.charVarDb(charid, '[WH]gen')
        assert(XiTroveVoid(p, scope, newReqId()).voided == true and XiTroveTest.charVarDb(charid, '[WH]gen') == before, 'a cancellation changed the token')
        assert(XiTroveTake(p, scope, newReqId(), rows[1], item.WIND_CRYSTAL, 1).ok and XiTroveTest.charVarDb(charid, '[WH]gen') ~= before, 'a withdrawal kept the token')
        assert(XiTroveInfo(p).locked == '', 'the fence after all of it')
    end)

    it('T-H1b: the token is never the one it replaces, even when the draw gives it', function()
        -- (the test build hands out staged tokens; the real draw repeats until the value differs - see nextToken)
        local p = spawn()
        local charid = p:getID()
        p:addItem(item.WIND_CRYSTAL, 6)
        local slot, scope = slotOf(p, item.WIND_CRYSTAL), XiTroveScope(p)
        XiTroveTest.nextTokens({ 777, 1999999999 })
        assert(put(p, scope, slot, 1).ok and XiTroveTest.charVarDb(charid, '[WH]gen') == 777, 'a staged token')
        assert(put(p, scope, slot, 1).ok and XiTroveTest.charVarDb(charid, '[WH]gen') == 1999999999, 'the top of the range')
        assert(put(p, scope, slot, 1).ok and XiTroveTest.charVarDb(charid, '[WH]gen') ~= 1999999999, 'drawn again')
        assert(XiTroveInfo(p).locked == '', 'the fence')
    end)

    ---------------------------------------------------------------------------------------------------------------
    -- T-H2: a character id that returns
    ---------------------------------------------------------------------------------------------------------------
    it('T-H2: a recycled character id has another scope; requests issued for the earlier character are refused', function()
        local p = spawn()
        local charid, accid = p:getID(), accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot = slotOf(p, item.WIND_CRYSTAL)
        local old  = XiTroveScope(p)
        local id   = newReqId()
        assert(put(p, old, slot, 2, id).ok, 'fixture: the earlier character deposits')
        local pendingId = newReqId() -- a request the earlier character's addon still has a note about

        -- the id now belongs to a character created at another time (the delete trigger took the old one's variables)
        XiTroveTest.setCharCreated(charid, '2031-02-03 04:05:06')
        XiTroveTest.setCharVarDb(charid, '[WH]gen', nil)
        local new = XiTroveScope(p)
        assert(#new == 16 and new ~= old, 'a new character with the old id has the old scope')

        local before = state(p)
        local view = XiTroveInvSlot(p, slot)
        assert(XiTrovePut(p, old, pendingId, slot, view.itemId, 1, view.fp).code == 'epoch', 'the old note sent again')
        assert(XiTroveStatus(p, old, id).code == 'epoch' and XiTroveVoid(p, old, pendingId).code == 'epoch', 'status / void from the old note')
        assert(state(p) == before, 'a request of the earlier character changed something')
        assert(XiTroveInfo(p).locked == '' and put(p, new, slot, 1).ok, 'the new character under its own scope')
        local fence = XiTroveTest.fenceRows(accid)
        assert(#fence == 1 and fence[1].gen == fence[1].value, 'the record did not start over for the new character')
    end)

    ---------------------------------------------------------------------------------------------------------------
    -- T-H3 / T-H4 at the level of the fence: two copies of one world, one transfer in each
    ---------------------------------------------------------------------------------------------------------------
    it('T-H3/T-H4: two copies of a world end up with different tokens, so one\'s character is detected in the other', function()
        local p = spawn()
        local charid, accid = p:getID(), accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot, scope = slotOf(p, item.WIND_CRYSTAL), XiTroveScope(p)
        assert(put(p, scope, slot, 1).ok, 'the world before it is copied')
        local common = XiTroveTest.charVarDb(charid, '[WH]gen')

        -- world A: one more transfer
        assert(put(p, scope, slot, 1).ok, 'world A')
        local tokenA = XiTroveTest.charVarDb(charid, '[WH]gen')
        -- world B: the copy, as it was when it was made (record and variable at the common token), one transfer there
        XiTroveTest.setFenceGen(accid, charid, common)
        XiTroveTest.setCharVarDb(charid, '[WH]gen', common)
        assert(XiTroveInfo(p).locked == '', 'fixture: world B as copied')
        assert(put(p, scope, slot, 1).ok, 'world B')
        local tokenB = XiTroveTest.charVarDb(charid, '[WH]gen')
        assert(tokenA ~= tokenB and tokenA ~= common and tokenB ~= common, 'both worlds made the same token (a counter would)')

        -- world A's copy of the character is loaded into world B: its variable is A's
        XiTroveTest.setCharVarDb(charid, '[WH]gen', tokenA)
        assert(XiTroveInfo(p).locked == 'restored', 'world A\'s character passed world B\'s fence')
    end)

    it('T-H3/T-H4 (why they are random): with equal values the fence cannot tell the two worlds apart', function()
        -- What a counter did. Shown with staged values; it documents the remaining chance (1 in 2,000,000,000 per
        -- comparison), it is not behaviour to rely on.
        local p = spawn()
        local charid, accid = p:getID(), accidOf(p)
        p:addItem(item.WIND_CRYSTAL, 9)
        local slot, scope = slotOf(p, item.WIND_CRYSTAL), XiTroveScope(p)
        XiTroveTest.nextTokens({ 1, 2, 2 })
        assert(put(p, scope, slot, 1).ok, 'before the copy (1)')
        assert(put(p, scope, slot, 1).ok, 'world A (2)')
        XiTroveTest.setFenceGen(accid, charid, 1)
        XiTroveTest.setCharVarDb(charid, '[WH]gen', 1)
        assert(put(p, scope, slot, 1).ok, 'world B (2 as well)')
        XiTroveTest.setCharVarDb(charid, '[WH]gen', 2) -- world A's character, loaded into world B
        assert(XiTroveInfo(p).locked == '', 'fixture: equal values are told apart after all')
    end)
end)
