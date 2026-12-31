-----------------------------------
-- Synthetic local Status requests, before legacy packet conversion.
-- Console rendering and the PlayOnline profile are outside this test.
-----------------------------------
local ffi = require('ffi')
local reader = require('scripts.tests.helpers.packet_reader')

describe('Status request for console diagnostics', function()
    for _, level in ipairs({ 1, 75 }) do
        it(string.format('returns the player job and skills repeatedly at level %d', level), function()
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME, job = xi.job.WAR, level = level })
            for _ = 1, 3 do
                player.packets:clear()
                local request = ffi.new('uint8_t[8]')
                player.packets:send(0x061, request, ffi.sizeof(request))
                local status = false
                local skills = false
                for _, packet in ipairs(player.packets:getIncoming()) do
                    if packet.type == 0x061 then
                        assert(packet.size >= 0x54, 'status shorter than the legacy prefix')
                        assert(reader.readU32(packet.data, 4) == player:getMaxHP())
                        assert(packet.data[12] == xi.job.WAR and packet.data[13] == level)
                        status = true
                    elseif packet.type == 0x062 then
                        skills = true
                    end
                end

                assert(status and skills, 'missing Status or skill reply')
            end
        end)
    end
end)
