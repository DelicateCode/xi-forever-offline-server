-----------------------------------
-- XI: Forever Offline: the condition "Timer: every n seconds" counts from the last time the rule acted, for each party member
-- the rule looks at.
-----------------------------------
describe('Squad rule timer', function()
    local player
    local mob
    local squadSlot = 0

    local function spawnMate(job, level)
        squadSlot = squadSlot + 1
        local id = SaveSquadMate(player:getID(), squadSlot, { name = string.format('Timer%d', squadSlot), race = xi.race.HUME_M, face = 0, nation = 0, mjob = job, sjob = 0, template = 0 })
        assert(id ~= nil and id > 0, 'no squad record')

        local mate = SpawnSquadMate(player, { id = id, mjob = job, sjob = 0, mlevel = level, slevel = 0, template = 0, race = xi.race.HUME_M, face = 0, equip = {} })
        assert(mate ~= nil, 'the squad mate was not spawned')
        mate:setPos(mob:getXPos() - 1, mob:getYPos(), mob:getZPos())
        mate:removeAllGambits()

        return mate
    end

    local function fight(mate, seconds)
        player:setCharVar('TrustEngageType', 1)
        mob:updateEnmity(player)
        player:engage(mob:getTargID())
        mate:engage(mob:getTargID())
        for _ = 1, seconds do
            xi.test.world:skipTime(1)
            xi.test.world:tick()
        end

        assert(mate:isEngaged(), 'precondition: the mate engaged')
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 10 })
        player:setUnkillable(true)
        mob = player.entities:moveTo('Carrion_Worm')
        mob:spawn()
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setUnkillable(true)
        xi.test.world:skipTime(1)
        xi.test.world:tick()
        mob:updateClaim(player)
        player:setPos(mob:getXPos() + 1, mob:getYPos(), mob:getZPos())
    end)

    it('is not used up while another condition keeps the rule from acting', function()
        local mate = spawnMate(xi.job.MNK, 5)
        mate:addGambit(ai.t.SELF, { { ai.c.TIMER, 600 }, { ai.c.TP_GTE, 500 } }, { ai.r.JA, ai.s.SPECIFIC, xi.jobAbility.BOOST })
        mate:setTP(0)
        fight(mate, 4)
        assert(not mate:hasStatusEffect(xi.effect.BOOST), 'precondition: not enough TP yet')

        mate:setTP(900)
        fight(mate, 6)
        assert(mate:hasStatusEffect(xi.effect.BOOST), 'the first use does not wait for the timer')
    end)

    it('counts for each party member', function()
        local mate = spawnMate(xi.job.WHM, 10)
        mate:addGambit(ai.t.PARTY, { ai.c.TIMER, 600 }, { ai.r.MA, ai.s.SPECIFIC, xi.magic.spell.PROTECT })
        fight(mate, 40)
        assert(player:hasStatusEffect(xi.effect.PROTECT), 'the first member')
        assert(mate:hasStatusEffect(xi.effect.PROTECT), 'the second member')
    end)
end)
