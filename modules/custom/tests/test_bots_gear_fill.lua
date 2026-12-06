-- (2026-12-05: the map server crashed when a bot's bag was searched for gear: getReqLvl on a non-gear item reads memory
-- that is not there, in C++, where no pcall helps) bots_gear.lua fillEmpty: only armor and weapons are asked for their
-- level; empty slots get the best wearable piece; a refusal is not asked again.
--   luajit test_bots_gear_fill.lua <server root>
local ROOT = assert(arg[1], 'usage: test_bots_gear_fill.lua <server root>')
local passed, failed = 0, 0
local function check(c, l, d) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, d ~= nil and ('  -- ' .. tostring(d)) or '', '\n') end end

xi = { itemType = { ARMOR = 0x08, WEAPON = 0x10 } }
local GR = dofile(ROOT .. '/modules/custom/lua/bots_gear.lua')
local notes = {}
print = function(s) notes[#notes + 1] = s end

local crashed = false
local function item(id, typ, req)
    return {
        getID = function() return id end,
        isType = function(_, t) return t == typ end,
        getReqLvl = function()
            if typ ~= 0x08 and typ ~= 0x10 then crashed = true; error('getReqLvl on a non-gear item') end
            return req
        end,
    }
end

-- slot rules the "server" applies: item -> slot it fits; level 13
local fits = { [101] = 0, [102] = 5, [103] = 5, [104] = 7 }
local tries = 0
local bot = { equip = {}, lvl = 13 }
function bot:getEquipID(s) return self.equip[s] or 0 end
function bot:getMainLvl() return self.lvl end
function bot:getMainJob() return 6 end
function bot:getName() return 'Filler' end
function bot:getItems() return {
    item(4096, 0x01, 0),      -- a crystal (not gear)
    item(4509, 0x02, 0),      -- food (not gear)
    item(101, 0x10, 12),      -- Dagger +1 (main)
    item(102, 0x08, 1),       -- Hume Vest (body, level 1)
    item(103, 0x08, 10),      -- a level 10 body: better
    item(104, 0x08, 1),       -- Hume Pants (legs)
    item(105, 0x08, 30),      -- level 30: too high now
} end
function bot:equipItem(id, _, slot)
    tries = tries + 1
    if fits[id] == slot then self.equip[slot] = id end
end

local n = GR.fillEmpty(bot)
check(not crashed, 'no non-gear item is asked for its level (that crashed the server)')
check(bot.equip[0] == 101 and bot.equip[5] == 103 and bot.equip[7] == 104, 'empty slots get the best wearable piece (level 10 body over the level 1)', n)
check(n == 3, 'three pieces put on', n)

local before = tries
bot.equip = { [0] = 101, [5] = 103 } -- (legs empty again)
GR.fillEmpty(bot)
check(bot.equip[7] == 104, 'the legs again')
local second = tries - before
check(second <= 2, 'pieces the server refused in a slot are not tried there again (no warning flood)', second)

-- (2026-12-05, 17:12: Warriors fought bare-handed: a shield put in the empty off hand pushed their great axe off)
local war = { equip = { [0] = 201 }, lvl = 12 }
function war:getEquipID(s) return self.equip[s] or 0 end
function war:getMainLvl() return self.lvl end
function war:getMainJob() return 1 end
function war:getName() return 'Axeman' end
function war:getWeaponSkillType(s) return (s == 0 and self.equip[0] == 201) and 6 or 0 end -- (a great axe)
function war:getItems() return { item(202, 0x08, 1) } end -- (a Lauan Shield in the bag)
function war:equipItem(id, _, slot) if id == 202 and slot == 1 then self.equip[0] = nil; self.equip[1] = 202 end end
GR.fillEmpty(war)
check(war.equip[0] == 201 and war.equip[1] == nil, 'a great axe in the main hand: the shield stays in the bag (the axe stays on)')
war.equip = { [0] = 203 }
function war:getWeaponSkillType(s) return (s == 0 and self.equip[0] == 203) and 5 or 0 end -- (a one-handed axe)
GR.fillEmpty(war)
check(war.equip[1] == 202, '... a one-handed axe: the shield goes on')

-- (2026-12-05: "A warrior should prioritize randomly either one handed axe or one handed sword with a shield if
-- they are the tank role. If they are a damage dealer, they can equip a two handed axe ... If they level sync and they
-- don't have a weapon that they can equip, they go get one ... If they have no money ... until they acquire the gear")
package.loaded['modules/custom/lua/bots_gear_data'] = {
    WAR = {
        -- { id, level, score, price, two-handed }
        [0] = { { 301, 1, 20, 100, 0 }, { 302, 1, 21, 120, 0 }, { 303, 5, 40, 900, 1 }, { 304, 12, 30, 1500, 0 } },
        [1] = { { 310, 1, 5, 200, 0 } },
    },
}
local skills = { [301] = 5, [302] = 3, [303] = 6, [304] = 3 }
GetReadOnlyItem = function(id) return { getSkillType = function() return skills[id] or 0 end } end
local function warBot(id, lvl, gil, has)
    local b = { id = id, lvl = lvl, gil = gil, equip = {}, bag = {}, vars = {} }
    for _, i in ipairs(has or {}) do b.bag[i] = true end
    function b:getID() return self.id end
    function b:getMainJob() return 1 end
    function b:getMainLvl() return self.lvl end
    function b:getName() return 'War' .. self.id end
    function b:getGil() return self.gil end
    function b:delGil(n) self.gil = self.gil - n end
    function b:addItem(i) self.bag[i] = true end
    function b:hasItem(i) return self.bag[i] == true or self.equip[0] == i or self.equip[1] == i end
    function b:getEquipID(s) return self.equip[s] or 0 end
    function b:equipItem(i, _, s) self.equip[s] = i end
    function b:unequipItem(s) self.equip[s] = nil end
    function b:getFreeSlotsCount() return 10 end
    function b:setLocalVar(k, v) self.vars[k] = v end
    function b:getLocalVar(k) return self.vars[k] or 0 end
    function b:getItems() return {} end
    function b:getWeaponSkillType() return 0 end
    return b
end
local tankA = warBot(1000, 14, 500, { 301, 302, 303, 310 })   -- (an even id: likes axes)
GR.forRole(tankA, 'tank')
check(tankA.equip[0] == 301 and tankA.equip[1] == 310, 'a Warrior tank: a one-handed axe and its shield (not its great axe)', tostring(tankA.equip[0]))
local tankS = warBot(1001, 14, 500, { 301, 302, 303, 310 })   -- (an odd id: likes swords)
GR.forRole(tankS, 'tank')
check(tankS.equip[0] == 302 and tankS.equip[1] == 310, '... another tank: a one-handed sword', tostring(tankS.equip[0]))
local dd = warBot(1002, 14, 500, { 301, 302, 303, 310 })
GR.forRole(dd, 'damage')
check(dd.equip[0] == 303 and dd.equip[1] == nil, 'a Warrior dealing damage: its great axe, no shield', tostring(dd.equip[0]))
local tankRich = warBot(1010, 14, 5000, { 301, 303, 310 })
GR.forRole(tankRich, 'tank')
check(tankRich.equip[0] == 304 and tankRich.equip[1] == 310, '... a tank with gil: it buys a better one-handed one (never a great axe)', tostring(tankRich.equip[0]))
local poor = warBot(1004, 14, 300, {})
check(GR.weaponFirst(poor) == false and poor.equip[0] == nil, 'no weapon and no gil to spare: still none (it earns some first)')
local rich = warBot(1006, 14, 2000, {})
check(GR.weaponFirst(rich) == true and rich.equip[0] ~= nil, '... with the gil: it buys one at once', tostring(rich.equip[0]))
local synced = warBot(1008, 14, 3000, { 304 })
GR.forRole(synced, 'damage', 8)
check(synced.bag[301] or synced.bag[302] or synced.bag[303], 'a Level Sync party to Lv8: it buys a weapon it can wear at 8 (its Lv12 one comes off at the sync)')

-- (2026-12-06) a great axe its lists do not know (bot-live dresses bots from a much bigger gear index): the plan takes
-- it for two-handed by its weapon skill, so no shield is planned next to it (one used to be, and the server took the
-- great axe off for it)
local unknownAxe = warBot(1012, 14, 5000, { 310 })
unknownAxe.equip[0] = 399 -- (not in its lists)
function unknownAxe:getWeaponSkillType(slot) return (slot == 0 and self.equip[0] == 399) and 6 or 0 end
local offHand = false
for _, p in ipairs(GR.plan(unknownAxe, 0)) do offHand = offHand or p.slot == 1 end
check(not offHand, 'a great axe its lists do not know: no shield planned next to it')
unknownAxe.equip[0] = 398 -- (a one-handed one it does not know: a shield is fine)
local offHand1 = false
for _, p in ipairs(GR.plan(unknownAxe, 0)) do offHand1 = offHand1 or (p.slot == 1 and p.id == 310) end
check(offHand1, '... a one-handed weapon it does not know: its shield goes on')

io.write(string.format('%d passed, %d failed\n', passed, failed))
if failed > 0 then os.exit(1) end
