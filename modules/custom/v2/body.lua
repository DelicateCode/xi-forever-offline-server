-----------------------------------
-- Squadmates V2: exp paid into the record (Squadmates V2 design, sections 5.1 and 9.1; step 3)
--
-- A squad mate's body is a character in its owner's party, so the game gives it its share of a kill like any party
-- member (charutils DistributeExperiencePoints). That share is NOT kept on the character any more: it is paid straight
-- into the squad mate's record (its squad row), by the squad's own rules, as a Classic squad mate's is (the owner,
-- 2026-12-11): the owner's exp rate, a module's cut of a monster's exp, the owner's level cap, and the squad's
-- level-up lines, new spells and Level Sync (xi.v2.party.grantExp = squad.lua grantSquadExp). The share itself is the
-- game's for a party member, with the squad's rule that below level 12 bots do not split it (squad.lua's override of
-- xi.experiencePoints.calculate, which runs first). The character gets 0 for the kill, and the body is built from the
-- record again at once when its level changed (xi.recruits.rebuild; else at its next pass).
--
-- At the top (its record at the level cap) the kill is the game's again: the body earns limit points for its own
-- merits (design 3.4: a squad mate always has merits of its own).
-- Fields and Grounds pages: B.page (fov_no_buffs.lua). Not yet: exp from other scripts (quests) still reaches only the
-- character, so it is not in the record (step 7).
-----------------------------------
require('modules/module_utils')
require('modules/custom/v2/party')
require('modules/custom/v2/member')
-----------------------------------
local m = Module:new('v2_body')

xi = xi or {}
xi.v2 = xi.v2 or {}
xi.v2.body = xi.v2.body or {}
local B = xi.v2.body

B.MAX_LEVEL = 75

-- the owner's exp rate, as the squad pays its mates (squad.lua awardSquadExp)
local function rateOf(owner)
    local rate = tonumber(xi.settings and xi.settings.map and xi.settings.map.EXP_RATE) or 1
    if xi.hardcore and type(xi.hardcore.rateFor) == 'function' then
        local ok, own = pcall(xi.hardcore.rateFor, owner, 'map.EXP_RATE')
        if ok and tonumber(own) then
            rate = tonumber(own)
        end
    end

    return rate
end

-- the highest level the record may reach: the owner's level cap (its limit breaks), at most B.MAX_LEVEL
local function capOf(owner)
    local ok, genkai = pcall(owner.getLevelCap, owner)
    genkai = ok and tonumber(genkai) or 0
    return (genkai > 0) and math.min(B.MAX_LEVEL, genkai) or B.MAX_LEVEL
end

-- (2026-12-12) pay exp into the record through fn (the squad's own payment), then build the body again when its level
-- changed. false, and nothing paid: it is at the top.
B.record = function(owner, member, fn)
    if (tonumber(member:getMainLvl()) or 0) >= capOf(owner) then
        return false
    end

    local before = member:getMainLvl()
    fn()
    local R = rawget(xi, 'recruits')
    if type(R) == 'table' and type(R.rebuild) == 'function' then
        pcall(R.rebuild, member, before)
    end

    return true
end

-- (2026-12-12, Discord blitz) a Fields or Grounds page its owner finished: gain is what a squad mate of its level gets. At the
-- top it goes to the body itself, for its limit points, as a kill does.
B.page = function(owner, member, mateId, gain)
    local grant = xi.v2.party.grantExp
    if gain <= 0 or type(grant) ~= 'function' then
        return false
    end

    if not B.record(owner, member, function()
        grant(owner, member, mateId, gain)
    end) then
        member:addExp(gain)
    end

    return true
end

-- -> the exp paid into the record (0 when nothing was paid and the game keeps the share)
B.pay = function(member, mob, result)
    local mateId, ownerId = xi.v2.member.cardOf(member)
    local grant = xi.v2.party.grantExp
    local owner = mateId and type(GetPlayerByID) == 'function' and GetPlayerByID(ownerId) or nil
    if not owner or type(grant) ~= 'function' then
        return 0
    end

    local gain = math.max(math.floor((tonumber(result.exp) or 0) * rateOf(owner)), 0)
    local sharePct = mob and mob:getLocalVar('EXP_SHARE_PCT') or 0
    if sharePct > 0 and not result.expShared then
        gain = math.floor(gain * sharePct / 100)
    end

    if gain <= 0 then
        return 0
    end

    -- (at the top: its own limit points, by the game's rules)
    return B.record(owner, member, function()
        grant(owner, member, mateId, gain)
    end) and gain or 0
end

m:addOverride('xi.experiencePoints.calculate', function(member, mob, data)
    local result = super(member, mob, data)
    if type(result) ~= 'table' or (tonumber(result.exp) or 0) <= 0 then
        return result
    end

    local ok, paid = pcall(B.pay, member, mob, result)
    if not ok then
        print('[v2] exp into the record: ' .. tostring(paid))
        return result
    end

    if (paid or 0) <= 0 then
        return result
    end

    local kept = {}
    for key, value in pairs(result) do
        kept[key] = value
    end

    kept.exp = 0 -- (the record has it; the chain goes on as for any member)
    return kept
end)

return m
