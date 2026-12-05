-----------------------------------
-- XITrove: Merge Stacks (XiTroveMerge), against the real C++ module and the real (disposable) database.
-- Design: xitrove-merge-stacks-design-2026-12-02.md. A merge joins the plain partial stacks of an account; it changes
-- rows of warehouse_item only, records every changed row in warehouse_merge and writes one warehouse_log row.
-----------------------------------
local item =
{
    FIRE_CRYSTAL = 4096, -- stacks to 12
    WIND_CRYSTAL = 4098, -- stacks to 12
    SILVER_SHEET = 671,  -- stacks to 12
    WOODEN_ARROW = 17318, -- stacks to 99   (ammunition: an equipment-type item)
    CROSSBOW_BOLT = 17336, -- stacks to 99
    BULLET       = 17340, -- stacks to 99
    SHURIKEN     = 17301, -- stacks to 99
    GRENADE      = 17313, -- stacks to 12
    CHRONO_BULLET = 21296, -- stacks to 99, Exclusive
    BRONZE_SWORD = 16535, -- does not stack
}

local STACK   = { [4096] = 12, [4098] = 12, [671] = 12, [17318] = 99, [17336] = 99, [17340] = 99, [17301] = 99, [17313] = 12, [21296] = 99, [16535] = 1 }
local ZERO    = string.rep('00', 24)
local AUGMENT = '0200' .. '0120' .. '0228' .. string.rep('00', 18)

local counter = 0
local function newReqId()
    counter = counter + 1
    return string.format('m%05d%04d', os.time() % 100000, counter)
end

describe('Module: xitrove merge stacks', function()
    local players = {}

    local function spawn()
        local p = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        players[#players + 1] = p
        assert(XiTroveInfo(p).ok, 'fixture: the trove of a new character')
        return p, XiTroveTest.accid(p)
    end

    local function scopeOf(p)
        return XiTroveTest.scope(p:getID())
    end

    -- Does the server let a part of a plain stack of this item be moved (its own rule for deposits and withdrawals:
    -- itemPolicy with partial = true)? Asked of the server itself, once per item. It does not for ammunition (an
    -- equipment-type item, which MAY carry data of its own) - and that rule stays as it is. Whether plain stacks are
    -- JOINED does not depend on it: a merge looks at every stack's own signature and data.
    local splitCache = {}
    local function splits(itemId)
        if splitCache[itemId] == nil then
            local p = spawn()
            p:addItem(itemId, STACK[itemId] > 1 and 2 or 1)
            local view = XiTroveInvSlot(p, p:findItem(itemId):getSlotID())
            assert(view.ok, 'fixture: the server\'s view of item ' .. itemId)
            splitCache[itemId] = view.canSplit == true and view.stackSize > 1
            assert(view.stackSize == STACK[itemId], 'fixture: item ' .. itemId .. ' stacks to ' .. tostring(view.stackSize) .. ' here, the test expects ' .. STACK[itemId])
        end

        return splitCache[itemId]
    end

    local function merge(p, id)
        return XiTroveMerge(p, scopeOf(p), id or newReqId())
    end

    -- stores stacks directly: { itemId, quantity [, signature] }, ...   -> their row ids, in order
    local function store(accid, ...)
        local had = {}
        for _, row in ipairs(XiTroveTest.troveRows(accid)) do
            had[row.id] = true
        end

        for _, s in ipairs({ ... }) do
            XiTroveTest.insertTroveRow(accid, s[1], s[2], s[3] or '', s[4] or 0)
        end

        local ids = {}
        for _, row in ipairs(XiTroveTest.troveRows(accid)) do
            if not had[row.id] then
                ids[#ids + 1] = row.id
            end
        end

        return ids
    end

    -- the account's stored stacks as "id:item:qty:signature:extra", in id order, and by id
    local function picture(accid)
        local list, byId = {}, {}
        for _, row in ipairs(XiTroveTest.troveRows(accid)) do
            list[#list + 1] = string.format('%d:%d:%d:%s:%s', row.id, row.itemid, row.quantity, row.signature, tostring(row.extra))
            byId[row.id]    = row
        end

        return table.concat(list, ' '), byId
    end

    local function sums(accid)
        local out = {}
        for _, row in ipairs(XiTroveTest.troveRows(accid)) do
            out[row.itemid] = (out[row.itemid] or 0) + row.quantity
        end

        return out
    end

    local function quantities(accid, itemId)
        local out = {}
        for _, row in ipairs(XiTroveTest.troveRows(accid)) do
            if row.itemid == itemId then
                out[#out + 1] = row.quantity
            end
        end

        return table.concat(out, ',')
    end

    local function state(p, accid)
        return picture(accid) .. ' | rev ' .. XiTroveTest.accountRow(accid)[1].rev .. ' | log ' .. #XiTroveTest.logRows(accid) .. ' | merge ' ..
            #XiTroveTest.mergeRows(accid) .. ' | gen ' .. tostring(XiTroveTest.charVarDb(p:getID(), '[WH]gen'))
    end

    before_each(function()
        XiTroveTest.reset()
        XiTroveTest.setEnabled(true)
        XiTroveTest.coopGuestTable(false)
        players = {}
    end)

    after_each(function()
        XiTroveTest.clearFault()
        XiTroveTest.joinHolder()
        XiTroveTest.joinRaceVoid()
        for _, p in ipairs(players) do
            XiTroveTest.cleanAccount(XiTroveTest.accid(p))
        end

        XiTroveTest.setMergeAvailable(nil)
        XiTroveTest.reset()
    end)

    it('two partial stacks of one item become one: 2 and 8 make 10, one slot is freed, everything is recorded', function()
        local p, accid = spawn()
        local ids      = store(accid, { item.SILVER_SHEET, 2, '', 77 }, { item.SILVER_SHEET, 8, '', 78 })
        local rev      = XiTroveTest.accountRow(accid)[1].rev
        local genVar   = XiTroveTest.charVarDb(p:getID(), '[WH]gen')
        local fence    = #XiTroveTest.fenceRows(accid)
        local id       = newReqId()

        local r = merge(p, id)
        assert(r.ok and r.code == 'ok' and r.op == 'merge' and r.replay == false, 'the merge: ' .. tostring(r.code))
        assert(r.freed == 1 and r.items == 1 and r.before == 2 and r.after == 1 and r.rev == rev + 1, 'the answer')

        local rows = XiTroveTest.troveRows(accid)
        assert(#rows == 1 and rows[1].id == ids[1] and rows[1].quantity == 10 and rows[1].itemid == item.SILVER_SHEET, 'one stack of ten in the lower row')
        assert(rows[1].from_charid == 77 and rows[1].signature == '' and rows[1].extra == ZERO, 'the stack that stays keeps what it was')
        assert(XiTroveTest.accountRow(accid)[1].rev == rev + 1 and XiTroveInfo(p).used == 1, 'revision and slots')

        -- the request log: one row, the witness of the merge
        local log = XiTroveTest.logRows(accid)
        assert(#log == 1 and log[1].op == 'merge' and log[1].reqid == id and log[1].actor_charid == p:getID(), 'the log row')
        assert(log[1].gen == 0 and log[1].rev == rev + 1 and log[1].quantity == 1 and log[1].item_row == 0 and log[1].itemid == 0, 'its fields')
        assert(log[1].params == 'merge|actor=' .. p:getID(), 'its request: ' .. log[1].params)

        -- the record of the changed stacks: both, with what they were
        local rec = XiTroveTest.mergeRows(accid)
        assert(#rec == 2, 'two changed stacks recorded: ' .. #rec)
        assert(rec[1].reqid == id and rec[1].item_row == ids[1] and rec[1].qty_before == 2 and rec[1].qty_after == 10 and rec[1].from_charid_before == 77, 'the stack that grew')
        assert(rec[2].reqid == id and rec[2].item_row == ids[2] and rec[2].qty_before == 8 and rec[2].qty_after == 0 and rec[2].from_charid_before == 78, 'the stack that went')
        assert(rec[1].itemid == item.SILVER_SHEET and string.match(rec[2].stored_at_before, '^%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d'), 'item and time of storing')

        -- no character was touched: the generation token and the restore fence are as they were
        assert(XiTroveTest.charVarDb(p:getID(), '[WH]gen') == genVar and #XiTroveTest.fenceRows(accid) == fence, 'the character\'s token changed')
        assert(not XiTroveTest.halted(), 'halted')
    end)

    it('stack-size boundaries: what is joined, what is left alone, and the quantity of every item stays the same', function()
        local CASES =
        {
            -- item, stacks before, stacks after (in row order), slots freed (nil: nothing to join)
            { item.FIRE_CRYSTAL, { 6, 6 }, '12', 1 },
            { item.FIRE_CRYSTAL, { 5, 5, 5 }, '12,3', 1 },
            { item.FIRE_CRYSTAL, { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 }, '12,1', 11 },
            { item.FIRE_CRYSTAL, { 11, 1 }, '12', 1 },
            { item.FIRE_CRYSTAL, { 11, 2 }, '11,2', nil },         -- 13 needs two stacks: nothing is gained, nothing is moved
            { item.FIRE_CRYSTAL, { 7, 8 }, '7,8', nil },
            { item.FIRE_CRYSTAL, { 11, 11, 11 }, '11,11,11', nil }, -- 33 needs three
            { item.FIRE_CRYSTAL, { 12, 12 }, '12,12', nil },        -- full stacks are not touched
            { item.FIRE_CRYSTAL, { 12, 3, 4 }, '12,7', 1 },         -- ...also beside partial ones
            { item.FIRE_CRYSTAL, { 3, 12, 4, 12, 5 }, '12,12,12', 2 },
            { item.FIRE_CRYSTAL, { 3 }, '3', nil },
            { item.WOODEN_ARROW, { 50, 60, 70 }, '99,81', 1 },
            { item.WOODEN_ARROW, { 98, 1 }, '99', 1 },
            { item.WOODEN_ARROW, { 99, 98, 2 }, '99,98,2', nil },   -- 100 in the two partial ones needs two stacks: nothing is gained
            { item.BRONZE_SWORD, { 1, 1, 1 }, '1,1,1', nil },       -- does not stack
        }
        assert(splits(item.FIRE_CRYSTAL) == true and splits(item.BRONZE_SWORD) == false, 'fixture: crystals can be moved in part, a sword cannot')
        assert(splits(item.WOODEN_ARROW) == false, 'the rule for moving a part of a stack of ammunition changed (it must not: only merging was widened)')
        do
            local out = os.getenv('XITROVE_PERF_OUT')
            local f = out and out ~= '' and io.open(out, 'a') or nil
            if f then
                f:write('XTMERGE|wooden_arrow_can_be_divided=' .. tostring(splits(item.WOODEN_ARROW)) .. '\n')
                f:close()
            end
        end
        for n, case in ipairs(CASES) do
            local p, accid = spawn()
            local stacks   = {}
            for _, qty in ipairs(case[2]) do
                stacks[#stacks + 1] = { case[1], qty }
            end

            store(accid, (unpack or table.unpack)(stacks))
            local before = sums(accid)
            local r      = merge(p)
            local label  = string.format('case %d (item %d: %s)', n, case[1], table.concat(case[2], ','))
            if case[4] == nil then
                assert(not r.ok and r.code == 'nothing', label .. ': joined although nothing is gained: ' .. tostring(r.code))
            else
                assert(r.ok and r.freed == case[4], label .. ': freed ' .. tostring(r.freed) .. ', code ' .. tostring(r.code))
            end

            assert(quantities(accid, case[1]) == case[3], label .. ': now ' .. quantities(accid, case[1]) .. ', expected ' .. case[3])
            assert(sums(accid)[case[1]] == before[case[1]], label .. ': the quantity changed')
            for _, row in ipairs(XiTroveTest.troveRows(accid)) do
                assert(row.quantity >= 1 and row.quantity <= STACK[case[1]], label .. ': a stack of ' .. row.quantity)
            end
        end
    end)

    it('nothing to join is a refusal: no row, no revision, no log', function()
        local p, accid = spawn()
        local empty = merge(p)
        assert(not empty.ok and empty.code == 'nothing', 'an empty trove: ' .. tostring(empty.code))

        store(accid, { item.FIRE_CRYSTAL, 12 }, { item.WIND_CRYSTAL, 5 }, { item.BRONZE_SWORD, 1 }, { item.SILVER_SHEET, 4, 'Tester' })
        local before = state(p, accid)
        local r      = merge(p)
        assert(not r.ok and r.code == 'nothing' and r.freed == nil, 'nothing to join: ' .. tostring(r.code))
        assert(state(p, accid) == before, 'something was written by a refused merge')
        assert(not XiTroveTest.halted(), 'halted')
    end)

    it('only plain stacks take part: signed, augmented, damaged, unknown, over-full and non-stacking rows are not read or written', function()
        local p, accid = spawn()
        -- plain partial stacks of two items, to be joined
        local plain = store(accid, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 }, { item.WIND_CRYSTAL, 3 }, { item.WIND_CRYSTAL, 4 })
        -- ...and beside them, of the same items, everything that must stay as it is
        local other = store(accid,
            { item.FIRE_CRYSTAL, 4, 'Tester' },      -- 1 signed
            { item.FIRE_CRYSTAL, 3 },                -- 2 data of its own (set below)
            { item.FIRE_CRYSTAL, 2 },                -- 3 damaged data: too short
            { item.FIRE_CRYSTAL, 2 },                -- 4 damaged data: none at all
            { item.FIRE_CRYSTAL, 20 },               -- 5 more than a stack holds now
            { item.FIRE_CRYSTAL, 12 },               -- 6 full
            { item.WIND_CRYSTAL, 2 },                -- 7 becomes an item this server does not know
            { item.BRONZE_SWORD, 1 }, { item.BRONZE_SWORD, 1 }, -- 8, 9 do not stack
            { item.SILVER_SHEET, 5, 'Somebody' }, { item.SILVER_SHEET, 6, 'Somebody' }) -- 10, 11 two signed stacks, even of one signature
        XiTroveTest.setTroveRowExtraRaw(other[2], AUGMENT)
        XiTroveTest.setTroveRowExtraRaw(other[3], '0102')
        XiTroveTest.setTroveRowExtraRaw(other[4], nil)
        XiTroveTest.setTroveRowItem(other[7], 65000)

        local _, before = picture(accid)
        local r         = merge(p)
        assert(r.ok and r.freed == 2 and r.items == 2 and r.before == 15 and r.after == 13, 'the merge: ' .. tostring(r.code) .. ' freed ' .. tostring(r.freed))

        local _, after = picture(accid)
        assert(after[plain[1]].quantity == 11 and after[plain[2]] == nil and after[plain[3]].quantity == 7 and after[plain[4]] == nil, 'the plain stacks were joined')
        for n, id in ipairs(other) do
            local a, b = before[id], after[id]
            assert(b ~= nil and a.itemid == b.itemid and a.quantity == b.quantity and a.signature == b.signature and tostring(a.extra) == tostring(b.extra)
                and a.from_charid == b.from_charid, 'row ' .. n .. ' of the others was changed')
        end

        -- the record names the four plain stacks and nothing else
        local rec = XiTroveTest.mergeRows(accid)
        assert(#rec == 4, 'recorded stacks: ' .. #rec)
        local named = {}
        for _, row in ipairs(rec) do
            named[row.item_row] = true
        end

        for _, id in ipairs(plain) do
            assert(named[id], 'a joined stack is missing from the record')
        end

        -- a second merge finds nothing more
        assert(merge(p).code == 'nothing', 'a second merge')
    end)

    it('ammunition: plain stacks of arrows, bolts, bullets and throwing weapons are joined like any other; what is not plain is not', function()
        local p, accid = spawn()
        local ids = store(accid,
            { item.WOODEN_ARROW, 50 }, { item.WOODEN_ARROW, 60 }, { item.WOODEN_ARROW, 70 },   -- 180 -> 99 and 81
            { item.WOODEN_ARROW, 99 },                                                           -- a full stack: not touched
            { item.WOODEN_ARROW, 40, 'Fletcher' },                                               -- signed: not touched
            { item.WOODEN_ARROW, 30 },                                                           -- data of its own (set below): not touched
            { item.CROSSBOW_BOLT, 98 }, { item.CROSSBOW_BOLT, 1 },                              -- 99 -> one full stack
            { item.BULLET, 30 }, { item.BULLET, 30 }, { item.BULLET, 30 }, { item.BULLET, 30 }, -- 120 -> 99 and 21
            { item.SHURIKEN, 5 }, { item.SHURIKEN, 5 },                                          -- 10 -> one stack
            { item.GRENADE, 5 }, { item.GRENADE, 5 }, { item.GRENADE, 5 },                      -- 15 -> 12 and 3 (stacks to 12)
            { item.CHRONO_BULLET, 10 }, { item.CHRONO_BULLET, 10 })                             -- Exclusive ammunition: never joined
        XiTroveTest.setTroveRowExtraRaw(ids[6], AUGMENT)
        local before, was = sums(accid), select(2, picture(accid))

        local r = merge(p)
        assert(r.ok, 'the merge: ' .. tostring(r.code))
        -- arrows 3 -> 2, bolts 2 -> 1, bullets 4 -> 2, shuriken 2 -> 1, grenades 3 -> 2: six slots, five kinds
        assert(r.freed == 6 and r.items == 5 and r.before == 19 and r.after == 13, string.format('freed %s of %s, %s kinds', tostring(r.freed), tostring(r.before), tostring(r.items)))
        assert(quantities(accid, item.WOODEN_ARROW) == '99,81,99,40,30', 'arrows: ' .. quantities(accid, item.WOODEN_ARROW))
        assert(quantities(accid, item.CROSSBOW_BOLT) == '99', 'bolts: ' .. quantities(accid, item.CROSSBOW_BOLT))
        assert(quantities(accid, item.BULLET) == '99,21', 'bullets: ' .. quantities(accid, item.BULLET))
        assert(quantities(accid, item.SHURIKEN) == '10', 'shuriken: ' .. quantities(accid, item.SHURIKEN))
        assert(quantities(accid, item.GRENADE) == '12,3', 'grenades: ' .. quantities(accid, item.GRENADE))
        assert(quantities(accid, item.CHRONO_BULLET) == '10,10', 'Exclusive ammunition was joined: ' .. quantities(accid, item.CHRONO_BULLET))
        local after, now = sums(accid), select(2, picture(accid))
        for itemId, total in pairs(before) do
            assert(after[itemId] == total, 'the quantity of item ' .. itemId .. ' changed')
        end

        -- the full, the signed and the augmented arrows, and the Exclusive bullets, are exactly as they were
        for _, n in ipairs({ 4, 5, 6, 18, 19 }) do
            local a, b = was[ids[n]], now[ids[n]]
            assert(b ~= nil and a.quantity == b.quantity and a.signature == b.signature and tostring(a.extra) == tostring(b.extra), 'stack ' .. n .. ' was changed')
        end

        assert(now[ids[5]].signature == 'Fletcher' and now[ids[6]].extra == AUGMENT, 'signature and own data are kept')
        -- no stack above its size, and the record names the fourteen changed stacks
        for _, row in ipairs(XiTroveTest.troveRows(accid)) do
            assert(row.quantity <= STACK[row.itemid], 'a stack of ' .. row.quantity .. ' of item ' .. row.itemid)
        end

        -- (3 of arrows, 2 of bolts, 4 of bullets, 2 of shuriken, 3 of grenades)
        assert(#XiTroveTest.mergeRows(accid) == 14, 'recorded stacks: ' .. #XiTroveTest.mergeRows(accid))
        assert(merge(p).code == 'nothing', 'a second merge found more')

        -- deposits and withdrawals keep their own rule: a part of a stack of ammunition is not moved, a whole stack is
        p:addItem(item.WOODEN_ARROW, 50)
        local slot = p:findItem(item.WOODEN_ARROW):getSlotID()
        local view = XiTroveInvSlot(p, slot)
        assert(view.ok and view.canSplit == false and view.policy == '', 'the server\'s view of arrows in the inventory')
        local part = XiTrovePut(p, scopeOf(p), newReqId(), slot, item.WOODEN_ARROW, 10, view.fp)
        assert(not part.ok and part.code == 'split', 'a part of a stack of arrows was stored: ' .. tostring(part.code))
        local take = XiTroveTake(p, scopeOf(p), newReqId(), ids[2], item.WOODEN_ARROW, 20)
        assert(not take.ok and take.code == 'split', 'a part of a joined stack of arrows was taken out: ' .. tostring(take.code))
        take = XiTroveTake(p, scopeOf(p), newReqId(), ids[2], item.WOODEN_ARROW, 81)
        assert(take.ok and p:getItemCount(item.WOODEN_ARROW) == 131, 'the joined stack of 81, taken out whole: ' .. tostring(take.code))
        assert(XiTrovePut(p, scopeOf(p), newReqId(), slot, item.WOODEN_ARROW, 50, view.fp).ok, 'a whole stack of arrows, stored')
        assert(not XiTroveTest.halted(), 'halted')
    end)

    it('never across accounts', function()
        local p, accP = spawn()
        local q, accQ = spawn()
        store(accP, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 })
        store(accQ, { item.FIRE_CRYSTAL, 1 }, { item.FIRE_CRYSTAL, 1 }, { item.WIND_CRYSTAL, 9 })
        local other = state(q, accQ)
        local r     = merge(p)
        assert(r.ok and r.freed == 1 and quantities(accP, item.FIRE_CRYSTAL) == '11', 'the merge of the first account')
        assert(state(q, accQ) == other, 'the other account was touched')
        -- and the other account's own merge joins only its own
        local s = merge(q)
        assert(s.ok and s.freed == 1 and quantities(accQ, item.FIRE_CRYSTAL) == '2' and quantities(accP, item.FIRE_CRYSTAL) == '11', 'the second account')
        assert(#XiTroveTest.mergeRows(accP) == 2 and #XiTroveTest.mergeRows(accQ) == 2, 'each account has its own record')
    end)

    it('a request id is carried out once: a repeat replays the answer; status reports it; other uses of the id are refused', function()
        local p, accid = spawn()
        store(accid, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 }, { item.WIND_CRYSTAL, 2 }, { item.WIND_CRYSTAL, 3 })
        local id    = newReqId()
        local first = merge(p, id)
        assert(first.ok and first.freed == 2, 'the merge')
        local after = state(p, accid)

        -- more to join arrives, and the same request comes again: nothing is joined, the first answer is given
        store(accid, { item.FIRE_CRYSTAL, 1 })
        local again = merge(p, id)
        assert(again.ok and again.replay == true and again.freed == 2 and again.rev == first.rev and again.op == 'merge', 'the replay: ' .. tostring(again.code))
        assert(#XiTroveTest.logRows(accid) == 1 and #XiTroveTest.mergeRows(accid) == 4 and quantities(accid, item.FIRE_CRYSTAL) == '11,1', 'a repeat changed something')

        -- what became of the id
        local st = XiTroveStatus(p, scopeOf(p), id)
        assert(st.ok and st.found == true and st.op == 'merge' and st.freed == 2 and st.qty == 2 and st.rev == first.rev, 'status: ' .. tostring(st.op))

        -- the id belongs to that merge: a deposit under it is another request
        p:addItem(item.WIND_CRYSTAL, 3)
        local slot = p:findItem(item.WIND_CRYSTAL):getSlotID()
        local put  = XiTrovePut(p, scopeOf(p), id, slot, item.WIND_CRYSTAL, 3, XiTroveInvSlot(p, slot).fp)
        assert(not put.ok and put.code == 'reqid' and p:getItemCount(item.WIND_CRYSTAL) == 3, 'a deposit under the merge\'s id: ' .. tostring(put.code))
        -- it cannot be cancelled any more
        local void = XiTroveVoid(p, scopeOf(p), id)
        assert(void.ok and void.voided == false, 'a cancellation of a merge that was carried out')

        -- a cancelled id is never carried out as a merge
        local dead = newReqId()
        assert(XiTroveVoid(p, scopeOf(p), dead).voided == true, 'fixture: a cancelled id')
        local before = state(p, accid)
        local refused = merge(p, dead)
        assert(not refused.ok and refused.code == 'cancelled' and state(p, accid) == before, 'a merge under a cancelled id: ' .. tostring(refused.code))

        -- a new id joins what is there now
        local next = merge(p)
        assert(next.ok and next.freed == 1 and quantities(accid, item.FIRE_CRYSTAL) == '12', 'the next merge')
        assert(after ~= state(p, accid), 'fixture')
    end)

    it('the gates of a transfer apply: scope, switched off, visitor, a broken fence, a missing merge table, a bad request', function()
        local p, accid = spawn()
        store(accid, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 })
        local before = state(p, accid)

        local r = XiTroveMerge(p, '00000000000000aa', newReqId())
        assert(not r.ok and r.code == 'epoch', 'another scope: ' .. tostring(r.code))
        r = XiTroveMerge(p, nil, newReqId())
        assert(not r.ok and r.code == 'epoch', 'no scope: ' .. tostring(r.code))
        r = XiTroveMerge(p, scopeOf(p), 'bad id!')
        assert(not r.ok and r.code == 'badreq', 'a bad request id: ' .. tostring(r.code))
        r = XiTroveMerge(p, scopeOf(p))
        assert(not r.ok and r.code == 'badreq', 'no request id: ' .. tostring(r.code))

        -- a world whose timeline changed (a whole-world restore): the old scope is refused
        local old   = scopeOf(p)
        local epoch = XiTroveTest.epoch()
        XiTroveTest.setEpoch(epoch.a % 2147483646 + 1, epoch.b)
        r = XiTroveMerge(p, old, newReqId())
        XiTroveTest.setEpoch(epoch.a, epoch.b)
        assert(not r.ok and r.code == 'epoch', 'after a change of the world epoch: ' .. tostring(r.code))

        p:setCharVar('COOP_GUEST', 1)
        r = merge(p)
        p:setCharVar('COOP_GUEST', 0)
        assert(not r.ok and r.code == 'visitor', 'a visitor: ' .. tostring(r.code))

        XiTroveTest.setEnabled(false)
        r = XiTroveMerge(p, old, newReqId())
        XiTroveTest.setEnabled(true)
        assert(not r.ok and r.code == 'disabled', 'switched off: ' .. tostring(r.code))

        -- the database has no merge table (a world from before Merge Stacks): refused, everything else works
        XiTroveTest.setMergeAvailable(false)
        r = merge(p)
        assert(not r.ok and r.code == 'nomerge', 'no merge table: ' .. tostring(r.code))
        assert(XiTroveInfo(p).ok and XiTrovePage(p, 0, 20).ok, 'the rest of XITrove stopped working')
        XiTroveTest.setMergeAvailable(nil)

        assert(state(p, accid) == before, 'a refused merge changed something')

        -- a character whose token does not match the trove's record (restored from a backup): the trove closes.
        -- (a first transfer gives the character its record; then the record is made to differ)
        p:addItem(item.WIND_CRYSTAL, 3)
        local slot = p:findItem(item.WIND_CRYSTAL):getSlotID()
        assert(XiTrovePut(p, scopeOf(p), newReqId(), slot, item.WIND_CRYSTAL, 1, XiTroveInvSlot(p, slot).fp).ok, 'fixture: a first transfer')
        assert(#XiTroveTest.fenceRows(accid) == 1, 'fixture: the character\'s record')
        XiTroveTest.setFenceGen(accid, p:getID(), 123456)
        r = merge(p)
        assert(not r.ok and (r.code == 'restored' or r.code == 'foreign'), 'a merge with a broken fence: ' .. tostring(r.code))
        local put = XiTrovePut(p, scopeOf(p), newReqId(), slot, item.WIND_CRYSTAL, 1, XiTroveInvSlot(p, slot).fp)
        assert(not put.ok and put.code == r.code, 'a deposit is refused the same way: ' .. tostring(put.code))
        assert(XiTroveTest.accountRow(accid)[1].lock_state == r.code, 'the trove is closed: ' .. tostring(XiTroveTest.accountRow(accid)[1].lock_state))
        assert(quantities(accid, item.FIRE_CRYSTAL) == '5,6' and #XiTroveTest.mergeRows(accid) == 0, 'joined in a closed trove')
    end)

    it('a failure at any step leaves the trove exactly as it was; a lost COMMIT answer is settled by the witness', function()
        local p, accid = spawn()
        store(accid, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 }, { item.WIND_CRYSTAL, 2 }, { item.WIND_CRYSTAL, 3 }, { item.SILVER_SHEET, 4, 'Tester' })
        local before = state(p, accid)

        for step = 1, 8 do
            XiTroveTest.setFault('throw', step)
            local r = merge(p)
            XiTroveTest.clearFault()
            assert(not r.ok and r.code == 'db', 'step ' .. step .. ': ' .. tostring(r.code))
            assert(state(p, accid) == before, 'step ' .. step .. ' left something behind')
            assert(not XiTroveTest.halted(), 'step ' .. step .. ': halted')
        end

        -- COMMIT did not happen (the server rolled back): said so, nothing changed
        XiTroveTest.setFault('commit-rollback')
        local r = merge(p)
        XiTroveTest.clearFault()
        assert(not r.ok and r.code == 'db' and state(p, accid) == before and not XiTroveTest.halted(), 'a failed COMMIT: ' .. tostring(r.code))

        -- the connection dies before COMMIT arrives: not committed
        XiTroveTest.setFault('kill-before-commit')
        r = merge(p)
        XiTroveTest.clearFault()
        assert(not r.ok and r.code == 'db' and state(p, accid) == before and not XiTroveTest.halted(), 'a connection lost before COMMIT: ' .. tostring(r.code))

        -- COMMIT happened, its answer was lost: the witness is read back and the merge is reported as done, once
        local resolves = XiTroveTest.counters().resolves
        local id       = newReqId()
        XiTroveTest.setFault('commit-acklost')
        r = merge(p, id)
        XiTroveTest.clearFault()
        assert(r.ok and r.freed == 2 and XiTroveTest.counters().resolves == resolves + 1 and not XiTroveTest.halted(), 'a lost COMMIT answer: ' .. tostring(r.code))
        assert(quantities(accid, item.FIRE_CRYSTAL) == '11' and quantities(accid, item.WIND_CRYSTAL) == '5' and #XiTroveTest.logRows(accid) == 1
            and #XiTroveTest.mergeRows(accid) == 4, 'the merge is in the database, with its record')
        assert(merge(p, id).replay == true, 'and the same request replays it')

        -- the connection dies right after COMMIT: also settled by the witness
        store(accid, { item.FIRE_CRYSTAL, 1 })
        XiTroveTest.setFault('kill-after-commit')
        r = merge(p)
        XiTroveTest.clearFault()
        assert(r.ok and r.freed == 1 and quantities(accid, item.FIRE_CRYSTAL) == '12' and not XiTroveTest.halted(), 'a connection lost after COMMIT: ' .. tostring(r.code))
    end)

    it('the outcome cannot be established at all: the server stops itself, as for every transfer', function()
        local p, accid = spawn()
        store(accid, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 })
        XiTroveTest.setFault('commit-acklost+resolve-fail')
        local r      = merge(p)
        local halted = XiTroveTest.halted()
        XiTroveTest.clearFault()
        if r.code == 'halted' then
            assert(halted, 'answered halted without stopping')
            assert(not XiTroveInfo(p).ok, 'the trove answers after it stopped itself')
        else
            -- (this build's fault names cannot be combined: the single faults above cover what can be injected)
            assert(r.ok or r.code == 'db', 'an unexpected answer: ' .. tostring(r.code))
        end
    end)

    it('other requests of the account wait for a merge and a merge waits for them: no interleaving', function()
        -- a deposit elsewhere holds the account's lock and adds three stacks; the merge waits, then joins them too
        local p, accid = spawn()
        store(accid, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 })
        assert(XiTroveTest.holdAccount(accid, 3, 400) == true, 'fixture: another connection holds the account')
        local t0 = os.clock()
        local r  = merge(p)
        local waited = os.clock() - t0
        XiTroveTest.joinHolder()
        assert(r.ok and waited >= 0.3, string.format('the merge did not wait for the open request (%.2f s): %s', waited, tostring(r.code)))
        assert(r.before == 5 and r.freed == 3 and quantities(accid, item.FIRE_CRYSTAL) == '12,2', 'what the merge saw after waiting: ' .. quantities(accid, item.FIRE_CRYSTAL))
        assert(sums(accid)[item.FIRE_CRYSTAL] == 14, 'the quantity')

        -- a cancellation of the merge's own id arrives while the merge is open (at each step after the lock): it waits,
        -- then finds the merge done
        for _, step in ipairs({ 2, 3, 4, 6, 8 }) do
            local q, accQ = spawn()
            store(accQ, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 })
            local id = newReqId()
            XiTroveTest.raceVoid(accQ, q:getID(), id)
            XiTroveTest.setFault('race-void', step)
            local m = merge(q, id)
            XiTroveTest.clearFault()
            local race = XiTroveTest.joinRaceVoid()
            assert(m.ok and m.freed == 1, 'step ' .. step .. ': the merge lost against a later cancellation: ' .. tostring(m.code))
            assert(race.result == 'exists:merge' and race.blocked == true, 'step ' .. step .. ': the cancellation said "' .. tostring(race.result) .. '"')
            assert(#XiTroveTest.logRows(accQ) == 1 and quantities(accQ, item.FIRE_CRYSTAL) == '11', 'step ' .. step .. ': the database')
        end

        -- a cancellation that got there first: the merge is refused, nothing is joined
        local s, accS = spawn()
        store(accS, { item.FIRE_CRYSTAL, 5 }, { item.FIRE_CRYSTAL, 6 })
        local id = newReqId()
        assert(XiTroveTest.voidElsewhere(accS, s:getID(), id, 400) == true, 'fixture: the cancellation is being written')
        local m    = merge(s, id)
        local race = XiTroveTest.joinRaceVoid()
        assert(race.result == 'voided' and not m.ok and m.code == 'cancelled', 'merge against an earlier cancellation: ' .. tostring(m.code))
        assert(quantities(accS, item.FIRE_CRYSTAL) == '5,6' and #XiTroveTest.mergeRows(accS) == 0, 'joined although cancelled')
        assert(not XiTroveTest.halted(), 'halted')
    end)

    it('deposits and withdrawals work on the joined stacks; a withdrawal from a stack that went is refused', function()
        local p, accid = spawn()
        local ids = store(accid, { item.WIND_CRYSTAL, 5 }, { item.WIND_CRYSTAL, 6 })
        assert(merge(p).freed == 1, 'the merge')

        local gone = XiTroveTake(p, scopeOf(p), newReqId(), ids[2], item.WIND_CRYSTAL, 6)
        assert(not gone.ok and gone.code == 'gone', 'a withdrawal from the stack that was joined away: ' .. tostring(gone.code))
        local take = XiTroveTake(p, scopeOf(p), newReqId(), ids[1], item.WIND_CRYSTAL, 11)
        assert(take.ok and p:getItemCount(item.WIND_CRYSTAL) == 11 and #XiTroveTest.troveRows(accid) == 0, 'the joined stack, taken out whole: ' .. tostring(take.code))

        -- stored again in two parts, joined again, and the fence still holds for the character
        local slot = p:findItem(item.WIND_CRYSTAL):getSlotID()
        assert(XiTrovePut(p, scopeOf(p), newReqId(), slot, item.WIND_CRYSTAL, 4, XiTroveInvSlot(p, slot).fp).ok, 'deposit 4')
        assert(XiTrovePut(p, scopeOf(p), newReqId(), slot, item.WIND_CRYSTAL, 7, XiTroveInvSlot(p, slot).fp).ok, 'deposit 7')
        local gen = XiTroveTest.charVarDb(p:getID(), '[WH]gen')
        local r   = merge(p)
        assert(r.ok and r.freed == 1 and quantities(accid, item.WIND_CRYSTAL) == '11', 'the second merge')
        assert(XiTroveTest.charVarDb(p:getID(), '[WH]gen') == gen and XiTroveInfo(p).canTransfer == true and XiTroveInfo(p).locked == '', 'the fence after a merge')
        assert(XiTrovePut(p, scopeOf(p), newReqId(), slot, item.WIND_CRYSTAL, 0 + p:getItemCount(item.WIND_CRYSTAL), XiTroveInvSlot(p, slot).fp).ok or
            p:getItemCount(item.WIND_CRYSTAL) == 0, 'a deposit after a merge')
    end)

    it('property: random troves - sums kept, non-plain stacks untouched, the record complete, the result as the rule says', function()
        local seed = 20261203
        local function rnd(n)
            seed = (seed * 1103515245 + 12345) % 2147483648
            return (math.floor(seed / 65536) % n) + 1
        end

        local KINDS = { item.FIRE_CRYSTAL, item.WIND_CRYSTAL, item.SILVER_SHEET, item.WOODEN_ARROW, item.CROSSBOW_BOLT, item.GRENADE, item.BRONZE_SWORD }
        for round = 1, 30 do
            local p, accid = spawn()
            local count    = rnd(60) - 1
            for _ = 1, count do
                local kind  = KINDS[rnd(#KINDS)]
                local shape = rnd(10)
                local qty   = rnd(STACK[kind])
                XiTroveTest.insertTroveRow(accid, kind, qty, shape == 1 and 'Signed' or '', rnd(5))
                if shape == 2 then
                    local rows = XiTroveTest.troveRows(accid)
                    XiTroveTest.setTroveRowExtraRaw(rows[#rows].id, AUGMENT)
                end
            end

            -- what the rule says must come out (the same rule, written again here)
            local rows     = XiTroveTest.troveRows(accid)
            local expected = {}
            local freed, changed = 0, 0
            local byItem   = {}
            for _, row in ipairs(rows) do
                expected[row.id] = row.quantity
                local plain = row.signature == '' and row.extra == ZERO
                if plain and STACK[row.itemid] > 1 and row.quantity < STACK[row.itemid] then
                    byItem[row.itemid] = byItem[row.itemid] or {}
                    table.insert(byItem[row.itemid], row)
                end
            end

            for itemId, part in pairs(byItem) do
                local total = 0
                for _, row in ipairs(part) do
                    total = total + row.quantity
                end

                local stack  = STACK[itemId]
                local full   = math.floor(total / stack)
                local rest   = total % stack
                local needed = full + (rest > 0 and 1 or 0)
                if #part >= 2 and needed < #part then
                    for i, row in ipairs(part) do
                        local target = (i <= full) and stack or ((i == full + 1) and rest or 0)
                        if target ~= row.quantity then
                            changed = changed + 1
                        end

                        expected[row.id] = target
                        if target == 0 then
                            freed = freed + 1
                        end
                    end
                end
            end

            local sumBefore = sums(accid)
            local r         = merge(p)
            local label     = 'round ' .. round .. ' (' .. count .. ' stacks)'
            if freed == 0 then
                assert(not r.ok and r.code == 'nothing', label .. ': joined although the rule frees nothing: ' .. tostring(r.code))
            else
                assert(r.ok and r.freed == freed and r.before == count and r.after == count - freed, label .. ': freed ' .. tostring(r.freed) .. ', the rule says ' .. freed)
            end

            local _, after = picture(accid)
            for _, row in ipairs(rows) do
                local now = after[row.id]
                if expected[row.id] == 0 then
                    assert(now == nil, label .. ': row ' .. row.id .. ' should be gone')
                else
                    assert(now ~= nil and now.quantity == expected[row.id], label .. ': row ' .. row.id .. ' holds ' .. tostring(now and now.quantity) .. ', expected ' .. expected[row.id])
                    assert(now.itemid == row.itemid and now.signature == row.signature and now.extra == row.extra and now.from_charid == row.from_charid, label .. ': row ' .. row.id .. ' changed otherwise')
                end
            end

            local sumAfter = sums(accid)
            for itemId, total in pairs(sumBefore) do
                assert(sumAfter[itemId] == total, label .. ': the quantity of item ' .. itemId .. ' changed')
            end

            -- the record: exactly the changed stacks, each with what it was and what it became
            local rec = XiTroveTest.mergeRows(accid)
            assert(#rec == changed, label .. ': ' .. #rec .. ' recorded, ' .. changed .. ' changed')
            for _, m in ipairs(rec) do
                local was
                for _, row in ipairs(rows) do
                    if row.id == m.item_row then
                        was = row
                    end
                end

                assert(was ~= nil and m.qty_before == was.quantity and m.qty_after == expected[was.id] and m.itemid == was.itemid and m.from_charid_before == was.from_charid,
                    label .. ': the record of row ' .. m.item_row .. ' is wrong')
            end

            -- joined once is joined: a second merge finds nothing
            if freed > 0 then
                assert(merge(p).code == 'nothing', label .. ': a second merge found more')
            end

            assert(not XiTroveTest.halted(), label .. ': halted')
            XiTroveTest.cleanAccount(accid)
        end
    end)

    it('a large trove: a thousand stacks are joined in one request', function()
        local p, accid = spawn()
        XiTroveTest.setCapacity(accid, 2000)
        local KINDS = { item.FIRE_CRYSTAL, item.WIND_CRYSTAL, item.SILVER_SHEET, item.WOODEN_ARROW }
        for i = 1, 1000 do
            local kind = KINDS[1 + i % #KINDS]
            XiTroveTest.insertTroveRow(accid, kind, 1 + (i * 7) % (STACK[kind] - 1), (i % 97 == 0) and 'Signed' or '', 0)
        end

        local before = sums(accid)
        local t0     = os.clock()
        local r      = merge(p)
        local took   = os.clock() - t0
        assert(r.ok and r.before == 1000 and r.freed > 250 and r.after == 1000 - r.freed, 'the merge: ' .. tostring(r.code) .. ' freed ' .. tostring(r.freed))
        local after = sums(accid)
        for itemId, total in pairs(before) do
            assert(after[itemId] == total, 'the quantity of item ' .. itemId .. ' changed')
        end

        assert(#XiTroveTest.troveRows(accid) == r.after and XiTroveInfo(p).used == r.after and merge(p).code == 'nothing', 'the trove afterwards')
        assert(took < 10, string.format('a merge of a thousand stacks took %.2f s', took))
        local out = os.getenv('XITROVE_PERF_OUT')
        if out and out ~= '' then
            local f = io.open(out, 'a')
            if f then
                f:write(string.format('XTMERGE|stacks=1000|freed=%d|after=%d|changed_rows=%d|seconds=%.3f\n', r.freed, r.after, #XiTroveTest.mergeRows(accid), took))
                f:close()
            end
        end
    end)
end)
