-----------------------------------
-- XITrove performance probe (investigation 2026-12-02; not a regression test: it asserts little and prints numbers).
--
-- The XITrove addon's own client code (client.lua, protocol.lua) against the real !trove adapter, the real C++ module
-- and the real (disposable) database, with a trove of 100, 500 and 1000 synthetic stacks.
--
-- Two kinds of numbers, never to be mixed up:
--   * "wall": real time this process spent inside the adapter for one request (Lua adapter + C++ + MariaDB).
--   * "sim":  time on the stand-in game client's clock. It moves only by the addon's own pacing rules and by the
--             delay this file gives each answer (RTT). It says how long the PROTOCOL makes a player wait; it is not a
--             measurement in the game (no real network, no game client, no chat rate limit of the game itself).
--
-- Set XITROVE_ADDON_DIR to <kit>/addons-src/XITrove and XITROVE_PERF=1. Output lines start with "XTPERF|".
-----------------------------------
local ADDON = os.getenv('XITROVE_ADDON_DIR')
if ADDON == nil or ADDON == '' or os.getenv('XITROVE_PERF') ~= '1' then
    describe('Module: xitrove performance probe', function()
        it('SKIPPED: set XITROVE_PERF=1 and XITROVE_ADDON_DIR', function()
        end)
    end)

    return
end

ADDON = string.gsub(ADDON, '\\', '/')
local X = require('modules/custom/lua/xitrove')
local P = dofile(ADDON .. '/protocol.lua')
local Client = dofile(ADDON .. '/client.lua')

local ITEMS = { 4096, 4097, 4098, 4099, 4100, 4101, 640, 643, 698, 912, 4148, 4151, 4376, 4509, 17318, 17336 } -- plain stackables
local WIND, FIRE = 4098, 4096
local TICK = 0.05

local function out(...)
    local parts = { 'XTPERF' }
    for _, v in ipairs({ ... }) do
        parts[#parts + 1] = tostring(v)
    end

    -- (the test runner does not show a test's print: the numbers go to the file XITROVE_PERF_OUT names)
    local f = io.open(os.getenv('XITROVE_PERF_OUT') or 'xitrove_perf.out', 'a')
    if f then
        f:write(table.concat(parts, '|'), '\n')
        f:close()
    end
end

local function harness(player, rtt)
    local h = { clock = 1000, wire = {}, inbox = {}, files = {}, seed = 7, wall = {}, bytes = {}, lines = {} }
    h.inventory =
    {
        max = function()
            return 30
        end,
        get = function(slot)
            local m = XiTroveTest.memoryItem(player, slot)
            if m == nil then
                return nil
            end

            return { id = m.itemId, count = m.qty, extra = m.extra, flags = 0 }
        end,
    }

    h.store =
    {
        has = function()
            return false
        end,
        load = function(char, scope)
            return h.files[char .. ':' .. tostring(scope)]
        end,
        save = function(char, record)
            h.files[char .. ':' .. tostring(record.scope)] = record
            return true
        end,
        clear = function(char, scope)
            h.files[char .. ':' .. tostring(scope)] = nil
        end,
    }

    h.client = Client.new({
        protocol = P,
        now = function()
            return h.clock
        end,
        time = function()
            return 1795000000 + math.floor(h.clock)
        end,
        random = function(n)
            h.seed = (h.seed * 1103515245 + 12345) % 2147483648
            return (h.seed % n) + 1
        end,
        send = function(line)
            local said = string.match(line, '^/say (.*)$')
            local body = string.sub(said, 8)
            local op = string.match(body, '^%d+ %w+ (%w+)') or '?'
            h.wire[#h.wire + 1] = op
            h.client.text_in(player:getName() .. ' : ' .. said)
            local lines, size = {}, 0
            local t0 = os.clock()
            X.handle(player, body, function(l)
                lines[#lines + 1] = l
                size = size + #l
            end)
            local spent = os.clock() - t0
            local w = h.wall[op] or { n = 0, sum = 0, max = 0 }
            w.n, w.sum, w.max = w.n + 1, w.sum + spent, math.max(w.max, spent)
            h.wall[op] = w
            h.bytes[op] = math.max(h.bytes[op] or 0, size)
            h.lines[op] = math.max(h.lines[op] or 0, #lines)
            h.reqBytes = math.max(h.reqBytes or 0, #line)
            for _, l in ipairs(lines) do
                h.inbox[#h.inbox + 1] = { at = h.clock + rtt, line = l }
            end
        end,
        input_open = function()
            return false
        end,
        character = function()
            return player:getName()
        end,
        inventory = h.inventory,
        store = h.store,
        item_name = function(id)
            return 'item' .. id
        end,
    })
    h.client.set_open(true)

    local function step()
        h.clock = h.clock + TICK
        local later = {}
        for _, m in ipairs(h.inbox) do
            if m.at <= h.clock then
                h.client.text_in(m.line)
            else
                later[#later + 1] = m
            end
        end

        h.inbox = later
        h.client.tick()
    end

    function h.run(seconds)
        for _ = 1, math.ceil(seconds / TICK) do
            step()
        end
    end

    -- runs until cond() holds; returns the simulated seconds that took (limit: 600 s)
    function h.till(cond)
        local t0 = h.clock
        while not cond() and h.clock - t0 < 600 do
            step()
        end

        return h.clock - t0
    end

    function h.idle()
        return not h.client.busy() and #h.inbox == 0
    end

    -- the requests sent since `mark` (a count of h.wire), as "info page page ..."
    function h.since(mark)
        local ops = {}
        for i = mark + 1, #h.wire do
            ops[#ops + 1] = h.wire[i]
        end

        return #ops, table.concat(ops, ' ')
    end

    return h
end

describe('Module: xitrove performance probe', function()
    local players = {}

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

        XiTroveTest.reset()
    end)

    local function slotOf(player, itemId)
        local found = player:findItem(itemId)
        return found and found:getSlotID() or nil
    end

    local function scenario(n, rtt)
        local p = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        players[#players + 1] = p
        local accid = XiTroveTest.accid(p)
        assert(XiTroveInfo(p).ok, 'fixture: the trove')
        XiTroveTest.setCapacity(accid, n + 200)
        local t0 = os.clock()
        for i = 1, n do
            XiTroveTest.insertTroveRow(accid, ITEMS[1 + i % #ITEMS], 1 + i % 11, '', 0)
        end

        out('seed', n, string.format('%.3f', os.clock() - t0))
        local tag = string.format('n=%d|rtt=%.2f', n, rtt)

        local h = harness(p, rtt)
        local S = function()
            return h.client.S
        end

        h.client.set_catalog(true)
        -- 1. the first full reading
        local mark = 0
        local t = h.till(function() return S().cat.loaded and h.idle() end)
        local count, ops = h.since(mark)
        assert(#S().cat.rows == n, 'the whole trove was not read: ' .. #S().cat.rows)
        out('load', tag, string.format('sim=%.2f', t), 'requests=' .. count)

        -- 2. the window closed and opened again, nothing changed
        h.client.set_open(false)
        h.run(3)
        mark = #h.wire
        h.client.set_open(true)
        t = h.till(h.idle)
        count, ops = h.since(mark)
        out('reopen', tag, string.format('sim=%.2f', t), 'requests=' .. count, ops)

        -- 2b. a change of area, nothing changed
        mark = #h.wire
        h.client.zone(true)
        h.run(1)
        h.client.zone(false)
        t = h.till(h.idle)
        count, ops = h.since(mark)
        out('zone', tag, string.format('sim=%.2f', t), 'requests=' .. count, ops)
        h.run(1.5) -- (the player does something else for a moment: the last line is more than a second ago)

        -- 3. one deposit: select, (the player presses Deposit at once), done, everything quiet again
        p:addItem(WIND, 12)
        mark = #h.wire
        h.client.select_inventory(slotOf(p, WIND))
        local tView = h.till(function() return S().sel ~= nil and S().sel.view ~= nil end)
        assert(h.client.deposit() == true, 'deposit: ' .. tostring(S().status.text))
        local tDone = h.till(function() return S().pending == nil end)
        assert(S().status.level == 'ok', 'deposit result: ' .. S().status.text)
        local tQuiet = h.till(h.idle)
        count, ops = h.since(mark)
        out('deposit', tag, string.format('select_to_ready=%.2f|press_to_done=%.2f|done_to_quiet=%.2f', tView, tDone, tQuiet), 'requests=' .. count,
            n <= 100 and ops or '')
        assert(#S().cat.rows == n + 1 and S().cat.loaded, 'after the deposit')

        -- 4. one withdrawal (the stack just stored: the last row)
        h.run(1.5)
        mark = #h.wire
        local row = S().cat.rows[#S().cat.rows]
        h.client.select_row(row)
        tView = h.till(function() return S().sel ~= nil and S().sel.view ~= nil end)
        assert(h.client.withdraw() == true, 'withdraw: ' .. tostring(S().status.text))
        tDone = h.till(function() return S().pending == nil end)
        assert(S().status.level == 'ok', 'withdraw result: ' .. S().status.text)
        tQuiet = h.till(h.idle)
        count, ops = h.since(mark)
        out('withdraw', tag, string.format('select_to_ready=%.2f|press_to_done=%.2f|done_to_quiet=%.2f', tView, tDone, tQuiet), 'requests=' .. count)

        -- 5. five deposits one after the other, each started the moment the one before is done (the next stack is
        --    selected at once; the player presses Deposit the moment the button is ready)
        for _ = 1, 5 do
            p:addItem(FIRE, 12)
        end

        h.run(1.5)
        mark = #h.wire
        local tAll, worstReady = h.clock, 0
        for i = 1, 5 do
            local slot
            for s = 1, 30 do
                local m = XiTroveTest.memoryItem(p, s)
                if m ~= nil and m.itemId == FIRE then
                    slot = s
                    break
                end
            end

            h.client.select_inventory(slot)
            local ready = h.till(function() return S().sel ~= nil and S().sel.view ~= nil end)
            worstReady = math.max(worstReady, ready)
            assert(h.client.deposit() == true, 'deposit ' .. i .. ': ' .. tostring(S().status.text))
            h.till(function() return S().pending == nil end)
            assert(S().status.level == 'ok', 'deposit ' .. i .. ' result: ' .. S().status.text)
        end

        tAll = h.clock - tAll
        count = h.since(mark)
        out('five_deposits', tag, string.format('total=%.2f|per_transfer=%.2f|longest_wait_for_ready=%.2f', tAll, tAll / 5, worstReady), 'requests=' .. count)
        tQuiet = h.till(h.idle)
        out('five_deposits_quiet', tag, string.format('sim=%.2f', tQuiet))

        -- 6. Refresh (what the addon also does when the trove's revision changed elsewhere: read everything again)
        h.run(1.5)
        mark = #h.wire
        h.client.refresh()
        t = h.till(function() return S().cat.loaded and h.idle() end)
        count = h.since(mark)
        out('refresh', tag, string.format('sim=%.2f', t), 'requests=' .. count)

        -- the real time spent in the adapter, per kind of request (first RTT only: the work is the same)
        if rtt == 0 then
            for _, op in ipairs({ 'info', 'rows', 'page', 'inv', 'item', 'put', 'take' }) do
                local w = h.wall[op]
                if w then
                    out('wall', 'n=' .. n, op, 'calls=' .. w.n, string.format('mean_ms=%.3f|max_ms=%.3f', 1000 * w.sum / w.n, 1000 * w.max),
                        'answer_lines=' .. h.lines[op], 'answer_bytes=' .. h.bytes[op])
                end
            end

            out('request_bytes_max', 'n=' .. n, h.reqBytes)
            -- the backend alone: the whole trove through XiTrovePage at the C++ module's own largest page (50)
            local c0, pages, rows, after = os.clock(), 0, 0, 0
            while true do
                local r = XiTrovePage(p, after, 50)
                assert(r.ok, 'XiTrovePage')
                pages, rows = pages + 1, rows + #r.rows
                if not r.more or #r.rows == 0 then
                    break
                end

                after = r.rows[#r.rows].id
            end

            out('backend_scan', 'n=' .. n, 'rows=' .. rows, 'calls=' .. pages, string.format('total_ms=%.3f', 1000 * (os.clock() - c0)))
        end
    end

    for _, n in ipairs({ 100, 500, 1000 }) do
        for _, rtt in ipairs({ 0, 0.3 }) do
            it(string.format('%d stacks, answers %.1f s after the request', n, rtt), function()
                scenario(n, rtt)
            end)
        end
    end
end)
