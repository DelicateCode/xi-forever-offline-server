-----------------------------------
-- XITrove: a hardcore character's own trove (2026-12-04).
-- Hardcore characters ([HC]Mode 1 Iron, 2 Steel, 3 Silver, 4 Randomized: "no trades or deliveries from other
-- characters") do not share their account's trove. Each keeps its own: warehouse_item rows whose `owner` is that
-- character. The account row, lock, revision, log and restore fence stay per account.
-- Runs against the disposable test database only (XiTroveTest exists only in the xi_test binary).
-----------------------------------
local WIND_CRYSTAL = 4098 -- stacks to 12
local FIRE_CRYSTAL = 4096 -- stacks to 12

local counter = 0
local function newReqId()
    counter = counter + 1
    return string.format('h%05d%04d', os.time() % 100000, counter)
end

local function put(p, itemId, qty)
    local found = p:findItem(itemId)
    assert(found, 'fixture: the item is in the inventory')
    local view = XiTroveInvSlot(p, found:getSlotID())
    assert(view.ok, 'slot view refused: ' .. tostring(view.code))
    return XiTrovePut(p, XiTroveScope(p), newReqId(), found:getSlotID(), view.itemId, qty or view.qty, view.fp)
end

local function take(p, rowId, itemId, qty)
    return XiTroveTake(p, XiTroveScope(p), newReqId(), rowId, itemId, qty)
end

describe('Module: xitrove hardcore own trove', function()
    local players = {}

    local function spawn()
        local p = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        players[#players + 1] = p
        assert(XiTroveInfo(p).ok, 'fixture: the trove of a new character')
        return p
    end

    -- two characters of one account: a regular one and a hardcore one
    local function pair(mode)
        local regular = spawn()
        local hardcore = spawn()
        XiTroveTest.joinAccount(hardcore, XiTroveTest.accid(regular))
        assert(XiTroveTest.accid(hardcore) == XiTroveTest.accid(regular), 'fixture: same account')
        hardcore:setCharVar('[HC]Mode', mode or 1)
        return regular, hardcore
    end

    before_each(function()
        XiTroveTest.reset()
        XiTroveTest.setEnabled(true)
        XiTroveTest.coopGuestTable(false)
        players = {}
    end)

    after_each(function()
        XiTroveTest.clearFault()
        for _, p in ipairs(players) do
            XiTroveTest.cleanAccount(XiTroveTest.accid(p))
        end
    end)

    it('a hardcore character does not see or take the account trove, and the account does not see its own', function()
        for mode = 1, 4 do
            local regular, hardcore = pair(mode)

            regular:addItem(WIND_CRYSTAL, 5)
            local shared = put(regular, WIND_CRYSTAL)
            assert(shared.ok, 'the regular character stores: ' .. tostring(shared.code))

            local info = XiTroveInfo(hardcore)
            assert(info.ok and info.own == true and info.used == 0, 'mode ' .. mode .. ': the hardcore character sees an empty trove of its own')
            assert(XiTroveInfo(regular).own == false, 'the regular character uses the account trove')
            assert(XiTrovePage(hardcore, 0, 10).count == 0, 'mode ' .. mode .. ': the account stack is listed to the hardcore character')
            assert(XiTroveItem(hardcore, shared.row).code == 'gone', 'mode ' .. mode .. ': the hardcore character reads an account row')
            assert(take(hardcore, shared.row, WIND_CRYSTAL, 5).code == 'gone', 'mode ' .. mode .. ': the hardcore character takes an account row')
            assert(hardcore:getItemCount(WIND_CRYSTAL) == 0, 'nothing received')

            hardcore:addItem(FIRE_CRYSTAL, 3)
            local own = put(hardcore, FIRE_CRYSTAL)
            assert(own.ok, 'mode ' .. mode .. ': the hardcore character stores in its own trove: ' .. tostring(own.code))
            assert(XiTroveInfo(hardcore).used == 1 and XiTroveInfo(regular).used == 1, 'each counts its own stacks only')
            assert(XiTrovePage(regular, 0, 10).count == 1, 'the regular character sees only the account stack')
            assert(take(regular, own.row, FIRE_CRYSTAL, 3).code == 'gone', 'the regular character takes from the own trove')

            local back = take(hardcore, own.row, FIRE_CRYSTAL, 3)
            assert(back.ok and hardcore:getItemCount(FIRE_CRYSTAL) == 3, 'the hardcore character takes its own stack back')
            assert(take(regular, shared.row, WIND_CRYSTAL, 5).ok, 'the account stack is still the account\'s')
        end
    end)

    it('two hardcore characters of one account do not share either', function()
        local a = spawn()
        local b = spawn()
        XiTroveTest.joinAccount(b, XiTroveTest.accid(a))
        a:setCharVar('[HC]Mode', 2)
        b:setCharVar('[HC]Mode', 3)

        a:addItem(WIND_CRYSTAL, 4)
        local r = put(a, WIND_CRYSTAL)
        assert(r.ok, 'stored')
        assert(XiTrovePage(b, 0, 10).count == 0 and take(b, r.row, WIND_CRYSTAL, 4).code == 'gone', 'another hardcore character reaches it')
    end)

    it('Merge Stacks joins a hardcore character\'s own stacks only', function()
        local regular, hardcore = pair(1)
        regular:addItem(WIND_CRYSTAL, 5)
        assert(put(regular, WIND_CRYSTAL).ok, 'account stack')
        hardcore:addItem(WIND_CRYSTAL, 4)
        assert(put(hardcore, WIND_CRYSTAL).ok, 'own stack 1')
        hardcore:addItem(WIND_CRYSTAL, 3)
        assert(put(hardcore, WIND_CRYSTAL).ok, 'own stack 2')

        local m = XiTroveMerge(hardcore, XiTroveScope(hardcore), newReqId())
        assert(m.ok, 'merge: ' .. tostring(m.code))
        local own = XiTrovePage(hardcore, 0, 10)
        assert(own.count == 1 and own.rows[1].qty == 7, 'the own stacks are one stack of 7')
        local shared = XiTrovePage(regular, 0, 10)
        assert(shared.count == 1 and shared.rows[1].qty == 5, 'the account stack is untouched')
    end)
end)
