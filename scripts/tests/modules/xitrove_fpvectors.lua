-----------------------------------
-- XITrove: fingerprint vectors (2026-12-02). Not a regression test: it writes what the SERVER's own fingerprint
-- function (xitrove.cpp, through the test-only XiTroveTest.fingerprint) gives for a fixed list of stacks, as a Lua
-- file the XITrove addon's tests read (kit: dev/xitrove-tests/fingerprint_vectors.lua). The addon computes the same
-- fingerprint for a direct deposit; its tests compare the two.
--
-- Runs only with XITROVE_FP_OUT=<file to write>.
-----------------------------------
local OUT = os.getenv('XITROVE_FP_OUT')
if OUT == nil or OUT == '' then
    describe('Module: xitrove fingerprint vectors', function()
        it('SKIPPED: set XITROVE_FP_OUT', function()
        end)
    end)

    return
end

describe('Module: xitrove fingerprint vectors', function()
    it('writes the vectors', function()
        local zero = string.rep('00', 24)
        local extras =
        {
            zero,
            '01' .. string.rep('00', 23),
            string.rep('00', 23) .. '01',
            string.rep('ff', 24),
            '0200' .. '0120' .. '0228' .. string.rep('00', 18),                  -- augments, as the addon tests use them
            '000102030405060708090a0b0c0d0e0f1011121314151617',
            '80' .. string.rep('7f', 22) .. 'fe',
            string.rep('a5', 12) .. string.rep('5a', 12),
        }
        local ids  = { 0, 1, 255, 256, 671, 4096, 4098, 16535, 32768, 65279, 65534, 65535 }
        local qtys = { 0, 1, 2, 12, 99, 127, 128, 255, 256, 65535, 65536, 16777215, 16777216, 2147483647, 2147483648, 4294967295 }
        local sigs = { '', 'A', 'Tester', 'Averylongsignature', 'Twentycharacterslong' }

        local rows = {}
        local function add(id, qty, sig, extra)
            local fp = XiTroveTest.fingerprint(id, qty, sig, extra)
            assert(type(fp) == 'string' and #fp == 16 and string.match(fp, '^[0-9a-f]+$'), 'the server gave no fingerprint')
            rows[#rows + 1] = string.format('    { %d, %d, %q, %q, %q },', id, qty, sig, extra, fp)
        end

        -- plain stacks: every id with a few quantities, every quantity with a few ids
        for i, id in ipairs(ids) do
            add(id, qtys[1 + i % #qtys], '', zero)
            add(id, 12, '', zero)
        end

        for i, qty in ipairs(qtys) do
            add(ids[1 + i % #ids], qty, '', zero)
            add(4096, qty, '', zero)
        end

        -- stacks with a signature and with data of their own
        for i, sig in ipairs(sigs) do
            for j, extra in ipairs(extras) do
                add(ids[1 + (i * 3 + j) % #ids], qtys[1 + (i + j * 5) % #qtys], sig, extra)
            end
        end

        -- a slot of a real character, as the server holds it: the fingerprint of XiTroveInvSlot is the function's
        local p = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        XiTroveTest.reset()
        XiTroveTest.setEnabled(true)
        p:addItem(4098, 7)
        local slot = p:findItem(4098):getSlotID()
        local mem  = XiTroveTest.memoryItem(p, slot)
        local view = XiTroveInvSlot(p, slot)
        assert(view.ok and mem.extra == zero, 'fixture: a plain stack in a slot')
        assert(view.fp == XiTroveTest.fingerprint(4098, 7, '', mem.extra), 'the slot fingerprint is not the function\'s')
        rows[#rows + 1] = string.format('    { %d, %d, %q, %q, %q }, -- a Wind Crystal stack in a character\'s inventory (XiTroveInvSlot)', 4098, 7, '', mem.extra, view.fp)
        XiTroveTest.cleanAccount(XiTroveTest.accid(p))
        XiTroveTest.reset()

        local f = assert(io.open(OUT, 'w'))
        f:write('-- Fingerprints as the SERVER computes them (xitrove.cpp, fingerprint), made by the server test file\n')
        f:write('-- scripts/tests/modules/xitrove_fpvectors.lua on 2026-12-02. Do not edit by hand.\n')
        f:write('-- { item id, quantity, signature, the 24 own-data bytes as hex, fingerprint }\n')
        f:write('return {\n', table.concat(rows, '\n'), '\n}\n')
        f:close()
    end)
end)
