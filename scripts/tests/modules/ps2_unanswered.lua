-----------------------------------
-- Process-level regression. Run xi_test with --file ps2_unanswered.
-- The process must release the menu before the Lua state is destroyed.
-----------------------------------
describe('Console menu at shutdown', function()
    it('allows logout with an unanswered menu', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.GM_HOME })
        player.packets:clear()
        xi.commands.ps2.onTrigger(player, '')
        xi.test.world:skipTime(1)
        xi.test.world:tick()
        local pending = false
        for _, packet in ipairs(player.packets:getIncoming()) do
            if packet.type == 0x017 and packet.data[4] == 12 then
                pending = true
            end
        end

        assert(pending, 'expected an unanswered console prompt at teardown')
    end)
end)
