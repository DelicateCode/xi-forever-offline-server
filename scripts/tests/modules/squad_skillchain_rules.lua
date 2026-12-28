-----------------------------------
-- XI: Forever Offline: "a skillchain is open" and "a partner is ready to close" in a Rule Set look at the weapon skills.
-- The mates are level 5 Monks with Cesti: their one weapon skill is Combo (impaction). Combo closes liquefaction (fusion), not
-- another Combo. The rule under test uses Boost: the use itself is counted, as the effect is gone with the mate's next swing.
-----------------------------------
describe('Squad skillchain conditions', function()
    local player
    local mob
    local squadSlot = 0

    local function spawnMate(job, level, weapon)
        squadSlot = squadSlot + 1
        local id = SaveSquadMate(player:getID(), squadSlot, { name = string.format('Chain%d', squadSlot), race = xi.race.HUME_M, face = 0, nation = 0, mjob = job, sjob = 0, template = 0 })
        assert(id ~= nil and id > 0, 'no squad record')

        local mate = SpawnSquadMate(player, { id = id, mjob = job, sjob = 0, mlevel = level, slevel = 0, template = 0, race = xi.race.HUME_M, face = 0, equip = { [xi.slot.MAIN] = weapon } })
        assert(mate ~= nil, 'the squad mate was not spawned')
        mate:setPos(mob:getXPos() - 1, mob:getYPos(), mob:getZPos())
        mate:removeAllGambits()

        return mate
    end

    -- the mate fights for a few seconds with that one rule: did it act?
    local function acts(mate, condition)
        local used = 0
        mate:addListener('ABILITY_USE', 'TEST_ABILITY', function()
            used = used + 1
        end)

        mate:addGambit(ai.t.SELF, { condition, 0 }, { ai.r.JA, ai.s.SPECIFIC, xi.jobAbility.BOOST })
        player:setCharVar('TrustEngageType', 1)
        mob:updateEnmity(player)
        player:engage(mob:getTargID())
        mate:engage(mob:getTargID())
        for _ = 1, 8 do
            xi.test.world:skipTime(1)
            xi.test.world:tick()
        end

        assert(mate:isEngaged(), 'precondition: the mate engaged')

        return used > 0
    end

    local function open(property)
        mob:addStatusEffect(xi.effect.SKILLCHAIN, { power = property, tier = 0, duration = 60, origin = player })
    end

    local skillchainOpen = ai.c.SC_AVAILABLE + ai.subject.ENEMY * ai.SUBJECT_STEP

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

    after_each(function()
        mob:delStatusEffect(xi.effect.SKILLCHAIN)
    end)

    it('an opening the mate cannot close is not an open skillchain', function()
        local mate = spawnMate(xi.job.MNK, 5, xi.item.CESTI)
        open(xi.skillchainType.IMPACTION)
        assert(not acts(mate, skillchainOpen), 'Combo does not close Combo')
    end)

    it('an opening the mate closes is an open skillchain', function()
        local mate = spawnMate(xi.job.MNK, 5, xi.item.CESTI)
        open(xi.skillchainType.LIQUEFACTION)
        assert(acts(mate, skillchainOpen), 'Combo closes liquefaction')
    end)

    for _, opener in ipairs({ xi.weaponskill.TACHI_ENPI, xi.weaponskill.TACHI_GEKKO }) do
        it('tests Dancing Edge as the only closer for opening skill ' .. opener, function()
            player:setLevel(75)
            -- Give each opener an independent target and claim.
            mob = player.entities:moveTo(opener == xi.weaponskill.TACHI_ENPI and 17186866 or 17186867)
            mob:spawn()
            mob:setMobMod(xi.mobMod.NO_MOVE, 1)
            mob:setUnkillable(true)
            xi.test.world:skipTime(2)
            xi.test.world:tick()
            mob:setMaxHP(6000)
            mob:setHP(6000)
            mob:updateClaim(player)
            player:setPos(mob:getXPos() + 1, mob:getYPos(), mob:getZPos())
            mob:setMagicCastingEnabled(false)
            mob:setMobAbilityEnabled(false)
            mob:setAutoAttackEnabled(false)
            player:lookAt(mob:getPos())
            local mate = spawnMate(xi.job.SAM, 75, xi.item.UCHIGATANA)
            local partner = spawnMate(xi.job.THF, 75, xi.item.BRONZE_KNIFE)
            xi.test.world:skipTime(2)
            xi.test.world:tick()
            local closer = xi.weaponskill.DANCING_EDGE
            assert(SquadPreferWeaponSkills(mate, { opener }) == 1, 'opening skill unavailable')
            assert(SquadPreferWeaponSkills(partner, { closer }) == 1, 'closing skill unavailable')
            local used = 0
            mate:addListener('WEAPONSKILL_USE', 'TEST_DANCING_EDGE_OPEN', function(_, _, action)
                used = action:getID()
            end)

            partner:addGambit(ai.t.SELF, { skillchainOpen, 0 }, { ai.r.WS, ai.s.SPECIFIC, closer })
            mate:addGambit(ai.t.SELF, { ai.c.SC_PARTNER_READY, 0 }, { ai.r.WS, ai.s.SPECIFIC, opener })
            mate:setTP(2000)
            partner:setTP(2000)
            player:setCharVar('TrustEngageType', 1)
            mob:updateEnmity(player)
            player:engage(mob:getTargID())
            mate:engage(mob:getTargID())
            partner:engage(mob:getTargID())
            for _ = 1, 11 do
                xi.test.world:skipTime(1)
                xi.test.world:tick()
            end

            assert(mate:isEngaged() and partner:isEngaged())
            mob:setAutoAttackEnabled(true)
            mob:setMagicCastingEnabled(true)
            mob:setMobAbilityEnabled(true)
            local expected = opener == xi.weaponskill.TACHI_ENPI and opener or 0
            assert(used == expected, string.format('opener %d expected %d used %d', opener, expected, used))
        end)
    end

    it('a partner whose weapon skill does not close this one is not ready', function()
        local mate    = spawnMate(xi.job.MNK, 5, xi.item.CESTI)
        local partner = spawnMate(xi.job.MNK, 5, xi.item.CESTI)
        partner:addGambit(ai.t.SELF, { skillchainOpen, 0 }, { ai.r.WS, ai.s.HIGHEST, 0 })
        partner:setTP(1000)
        assert(not acts(mate, ai.c.SC_PARTNER_READY), 'Combo does not close Combo')
    end)

    it('a partner whose weapon skill closes this one is ready', function()
        local mate    = spawnMate(xi.job.MNK, 5, xi.item.CESTI)
        local partner = spawnMate(xi.job.WAR, 15, xi.item.BRONZE_SWORD)
        partner:addGambit(ai.t.SELF, { skillchainOpen, 0 }, { ai.r.WS, ai.s.HIGHEST, 0 })
        partner:setTP(1000)
        assert(acts(mate, ai.c.SC_PARTNER_READY), 'Burning Blade (liquefaction) closes Combo')
    end)
end)
