-----------------------------------
-- V2 gambits use the character's own job, skill, equipment and learned weapon skills.
-----------------------------------
describe('Named Corsair and Samurai weapon skills', function()
    local player
    local mob
    local ws = xi.weaponskill
    local rabbitId = 17186822

    local function equip(slot, id, count)
        player:addItem(id, count or 1)
        player:equipItem(id, nil, slot)
        assert(player:getEquipID(slot) == id, string.format('could not equip item %d', id))
    end

    local function prepare(job)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = job, level = 75 })
        player:setUnkillable(true)
        -- Use a separate Wild Rabbit for each owner so an old claim cannot interfere.
        rabbitId = rabbitId + 1
        mob = player.entities:moveTo(rabbitId)
        mob:spawn()
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setUnkillable(true)
        xi.test.world:skipTime(1)
        xi.test.world:tick()
        mob:updateClaim(player)
        player:setPos(mob:getXPos() + 1, mob:getYPos(), mob:getZPos())
        player:lookAt(mob:getPos())
        player:setGambitsEnabled(true)
        player:removeAllGambits()
    end

    after_each(function()
        mob:delStatusEffect(xi.effect.SKILLCHAIN)
    end)

    local function fight(skill, chain)
        local first
        player:addListener('WEAPONSKILL_USE', 'TEST_REPORTED_WS', function(_, _, action)
            first = first or action:getID()
        end)

        local condition = { ai.c.TP_GTE, 1000 }
        if chain then
            -- Gravitation followed by Gekko's Distortion can make Darkness.
            mob:addStatusEffect(xi.effect.SKILLCHAIN, { power = xi.skillchainType.GRAVITATION, tier = 0, duration = 10, origin = player })
            condition = { ai.c.SC_AVAILABLE + ai.subject.ENEMY * ai.SUBJECT_STEP, 0 }
        end

        player:addGambit(ai.t.SELF, condition, { ai.r.WS, ai.s.SPECIFIC, skill })
        player:setTP(3000)
        mob:updateEnmity(player)
        player:engage(mob:getTargID())
        for _ = 1, 8 do
            xi.test.world:skipTime(1)
            xi.test.world:tick()
        end

        assert(player:isEngaged(), 'character did not engage')
        return first
    end

    local function corsair()
        prepare(xi.job.COR)
        player:setSkillLevel(xi.skill.DAGGER, 1000)
        player:setSkillLevel(xi.skill.MARKSMANSHIP, 2000)
        equip(xi.slot.MAIN, xi.item.BRONZE_KNIFE)
        equip(xi.slot.RANGED, xi.item.TRUMP_GUN)
        equip(xi.slot.AMMO, xi.item.BULLET, 12)
    end

    it('COR cannot use Leaden Salute without the learned unlock', function()
        corsair()
        assert(not player:hasLearnedWeaponskill(xi.wsUnlock.LEADEN_SALUTE))
        assert(fight(ws.LEADEN_SALUTE) == nil, 'used a locked skill')
    end)

    for _, count in ipairs({ 0, 6 }) do
        it(string.format('COR uses learned Leaden Salute with %d alternate preferences', count), function()
            corsair()
            player:addLearnedWeaponskill(xi.wsUnlock.LEADEN_SALUTE)
            assert(player:hasLearnedWeaponskill(xi.wsUnlock.LEADEN_SALUTE))
            assert(SquadPreferWeaponSkills(player, { ws.LEADEN_SALUTE }) == 1, 'Leaden Salute unavailable after unlock')
            local list = {}
            if count == 6 then
                list = { ws.HOT_SHOT, ws.SPLIT_SHOT, ws.SNIPER_SHOT, ws.SLUG_SHOT, ws.WASP_STING, ws.GUST_SLASH }
            end

            assert(SquadPreferWeaponSkills(player, list) == count, 'expected the full preference list to be usable')
            assert(fight(ws.LEADEN_SALUTE) == ws.LEADEN_SALUTE, 'Leaden Salute did not fire')
        end)
    end

    local function samurai(skill)
        prepare(xi.job.SAM)
        player:setSkillLevel(xi.skill.GREAT_KATANA, skill * 10)
        equip(xi.slot.MAIN, xi.item.UCHIGATANA)
        assert(player:getSkillLevel(xi.skill.GREAT_KATANA) == skill)
    end

    it('SAM cannot use Tachi Gekko at skill 224', function()
        samurai(224)
        assert(fight(ws.TACHI_GEKKO) == nil, 'used Gekko below the skill threshold')
    end)

    it('SAM uses Tachi Gekko at skill 225 with no preferences', function()
        samurai(225)
        assert(fight(ws.TACHI_GEKKO) == ws.TACHI_GEKKO, 'Gekko did not fire')
    end)

    it('SAM uses Tachi Gekko on a Gravitation opening with Enpi preferred', function()
        samurai(225)
        assert(SquadPreferWeaponSkills(player, { ws.TACHI_ENPI }) == 1)
        assert(fight(ws.TACHI_GEKKO, true) == ws.TACHI_GEKKO, 'Gekko did not fire as a closer')
    end)
end)
