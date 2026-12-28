-----------------------------------
-- Existing character mechanics on isolated test players.
-----------------------------------
describe('Squad jobs and recall boundaries', function()
    local function fresh(job, zone)
        return xi.test.world:spawnPlayer({ zone = zone or xi.zone.WEST_RONFAURE, job = job, level = 75 })
    end

    for _, job in ipairs({ xi.job.MNK, xi.job.THF, xi.job.WHM }) do
        it('exposes Max MP on the merit sheet for job ' .. job, function()
            local player = fresh(job)
            local merits = xi.recruits.merits
            local row = merits.find('MP')
            assert(row and row.id == xi.merit.MAX_MP and merits.groupOf(row.cat, job) == 'hp')
            local upgrade = player:getMeritUpgrade(row.id)
            assert(type(upgrade) == 'table' and upgrade.max > 0, 'no MP upgrade data')
        end)
    end

    for _, full in ipairs({ false, true }) do
        it('swaps HP for MP on an actual RDM, capped = ' .. tostring(full), function()
            local player = fresh(xi.job.RDM)
            local hp = full and player:getMaxHP() or 93
            local mp = 25
            assert(player:getMaxMP() > 93 and player:getMaxHP() > player:getMaxMP())
            player:setMP(mp)
            player:setHP(hp)
            player:useJobAbility(xi.jobAbility.CONVERT, player)
            xi.test.world:tickEntity(player)
            xi.test.world:skipTime(2)
            assert(player:getHP() == mp, 'Convert HP ' .. player:getHP())
            assert(player:getMP() == math.min(hp, player:getMaxMP()), 'Convert MP ' .. player:getMP())
        end)
    end

    it('allows a one minute recall exactly at the boundary in the Spire', function()
        local player = fresh(xi.job.WAR, xi.zone.SPIRE_OF_HOLLA)
        local timer = xi.callTimer
        local key = { mate = 772 }
        stub('xi.callTimer.baseSeconds', function() return 60 end)
        assert(timer.seconds(player) == 60 and not timer.hardcore(player))
        timer.noteFall(player, key, os.time() - 30)
        local remaining, why = timer.left(player, key)
        assert(remaining > 0 and remaining <= 30 and why == 'wait')
        timer.raised(player, key)
        assert(timer.left(player, key) == 0, 'Raise should end the fall wait')
        timer.noteFall(player, key, os.time() - 60)
        assert(timer.left(player, key) == 0 and timer.fell(player, key) == 0, 'fall wait expired')
        timer.noteCall(player, key, os.time() - 60)
        assert(timer.left(player, key) == 0, 'call wait expired')
    end)

    it('applies the Silver floor only to a fall', function()
        local player = fresh(xi.job.WAR)
        local timer = xi.callTimer
        local key = { mate = 773 }
        stub('xi.callTimer.baseSeconds', function() return 60 end)
        player:setCharVar('[HC]Mode', 3)
        timer.noteCall(player, key, os.time() - 60)
        assert(timer.left(player, key) == 0)
        timer.noteFall(player, key, os.time() - 60)
        local remaining, why = timer.left(player, key)
        assert(remaining >= 58 and remaining <= 60 and why == 'wait')
        timer.raised(player, key)
        player:setCharVar('[HC]Mode', 0)
        assert(timer.left(player, key) == 0)
    end)
end)
