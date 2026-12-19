-- (2026-12-14, Era mode step P1) an Era character ([HC]Mode 6, "Era rules"): 1x rates in every world,
-- level cap 75, no Trust magic, no milestone rewards, its shield for the hcicons add-on. Stand-ins only: nothing here
-- was run in the game. Run from a folder holding hardcore.lua and the harness (see run.sh):  luajit hardcore_era_test.lua
dofile('hardcore_harness.lua')
bit = bit or require('bit')
local function check(c, msg) if not c then error('FAIL: ' .. msg, 2) end; print('ok  ' .. msg) end
local function write(name, text) local f = io.open('modules/custom/lua/' .. name, 'w'); f:write(text); f:close() end

-- a profile file that tries to raise Era's rates, and a session started from an Era card
write('hardcore_profiles.lua', "return { [6] = { ['map.EXP_RATE'] = 9, ['main.GIL_RATE'] = 9 } }\n")
write('hardcore_world.lua', "return { world = 'Test World', share = true, session = 6 }\n")
write('hardcore_pending.lua', "return { { name = 'Eraline', mode = 6 }, { name = 'Fivey', mode = 5 } }\n")
dofile('hardcore.lua')
applyAll()
local H = xi.hardcore

check(H.ERA == 6 and H.modeName(6) == 'Era' and H.ERA_LABEL == 'Era rules', 'Era is mode 6 and its label')
check(H.rates[6]['map.EXP_RATE'] == 1 and H.rates[6]['main.GIL_RATE'] == 1 and H.rates[6]['map.DROP_RATE_MULTIPLIER'] == 1 and
    H.rates[6]['map.CRYSTAL_DROP_RATE'] == 1 and H.rates[5]['map.EXP_RATE'] == 3,
    'Era rates are 1x whatever the profile file says; row 5 is still Randomized permadeath')

local era = newPlayer(1, 'Eraline')
xi.player.onGameIn(era, true, false)
runTimers()
check(H.mode(era) == 6 and not kicked[1], 'a waiting character becomes Era at its first log in, in an Era session')
local said = table.concat(era.msgs, '\n')
check(said:find('Era rules', 1, true) and not said:lower():find('verified', 1, true) and
    said:find('Keeper of the Bygone Age', 1, true),
    'it is told "Era rules", never "verified", and its title (2026-12-15)')
check(era:getTitle() == 1082 and #sent == 0, 'the Era title on and nothing in the delivery box')
check(H.rateFor(era, 'map.EXP_RATE') == 1 and H.rateFor(era, 'main.HOMEPOINT_TELEPORT') == nil and not H.noFastTravel(era),
    'its own 1x rates; Home Points follow the world')
xi.settings.main.GIL_RATE = 5
check(npcUtil.giveReward(era) == 1 and xi.settings.main.GIL_RATE == 5, 'quest gil at 1x in a 5x world, and the world keeps its own')
xi.settings.main.GIL_RATE = 1

local five = newPlayer(2, 'Fivey')
xi.player.onGameIn(five, true, false)
runTimers()
check(H.mode(five) == 0, 'mode 5 is not a mode')

check(xi.trust.canCast(era, {}) == xi.msg.basic.TRUST_NO_CAST_TRUST, 'an Era character casts no Trust magic')
local plain = newPlayer(3, 'Plain')
check(xi.trust.canCast(plain, {}) == 0, 'anyone else still does')

era.cap = 80
xi.player.onGameIn(era, false, true)
runTimers()
check(era:getLevelCap() == 75, 'a level cap above 75 is taken back at the next area change')
era.cap = 60
xi.player.onGameIn(era, false, true)
check(era:getLevelCap() == 60, 'a level cap below 75 is left alone')

era.jobs[1] = 70
xi.player.onPlayerLevelUp(era)
check(#sent == 0 and (era.vars['[HC]GiftsDue'] or 0) == 0, 'no milestone rewards')
xi.player.onPlayerDeath(era)
runTimers()
check(era.vars['[HC]Deaths'] == 1 and (era.vars['[HC]Dead'] or 0) == 0 and (era.vars['[HC]Reset'] or 0) == 0 and not kicked[1],
    'a normal death: counted, nothing else')

local looker = newPlayer(4, 'Looker')
function looker:getZone() return { getPlayers = function() return { era, looker } end } end
xi.module.commands.hcicons.onTrigger(looker)
check(looker.msgs[#looker.msgs] == '[HC-ICONS] !~own~Eraline=6', 'the hcicons add-on is told of the Era shield, and that the shields have letters of their own')
-- (2026-12-18) a Randomized character with permadeath is listed as 5 (its own shield), without it as 4
local cursed, lucky = newPlayer(5, 'Cursed'), newPlayer(6, 'Lucky')
cursed.vars['[HC]Mode'], cursed.vars['[HC]Perma'] = 4, 1
lucky.vars['[HC]Mode'] = 4
function looker:getZone() return { getPlayers = function() return { cursed, lucky, looker } end } end
xi.module.commands.hcicons.onTrigger(looker)
check(looker.msgs[#looker.msgs] == '[HC-ICONS] !~own~Cursed=5,Lucky=4', 'Randomized with permadeath is listed as 5: ' .. tostring(looker.msgs[#looker.msgs]))
looker.lv = { HC_ICONS = 1 }
function looker:getLocalVar(k) return self.lv[k] or 0 end
function cursed:getZone() return { getPlayers = function() return { cursed, looker } end } end
looker.msgs = {}
H.tellIcons(cursed)
check(looker.msgs[#looker.msgs] == '[HC-ICONS] Cursed=5', 'and told as 5 when it arrives later')
check(H.TITLES[H.ERA] == 1082 and H.TITLE_NAMES[H.ERA] == 'Keeper of the Bygone Age', 'Era has its own title')
era.msgs = {}
xi.module.commands.hardcore.onTrigger(era, '', nil)
check(era.msgs[1]:find('Era rules for', 1, true) ~= nil, '!hardcore names the mode by its label')
-- (2026-12-15) the character editor takes Era away
local edited = newPlayer(7, 'Edited')
edited.vars['[HC]Mode'] = 6
edited.vars['[HC]Edited'] = 1
xi.player.onGameIn(edited, false, false)
runTimers()
check(H.mode(edited) == 0 and table.concat(edited.msgs, '\n'):find('no longer plays by Era rules', 1, true) ~= nil,
    'an Era character changed with the character editor is a regular character now, and is told so')
print('ERA PASSED')
