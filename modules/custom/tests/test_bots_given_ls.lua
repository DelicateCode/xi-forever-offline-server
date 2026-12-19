-- Linkpearls a player gives a bot or a squad mate's body (modules/custom/lua/bots_given_ls.lua), and the linkshell lines
-- of bots_dialogue.lua going to the right linkshell. Stand-ins for the map server; run with the kit's run_lua.py:
--   python dev/coop-tests/run_lua.py modules/custom/tests/test_bots_given_ls.lua <server folder>
local root = (arg and arg[1]) or '.'
package.path = root .. '/?.lua;' .. package.path
local checks, failed = 0, 0
local function check(ok, what)
    checks = checks + 1
    if ok then
        print('ok   ' .. what)
    else
        failed = failed + 1
        print('FAIL ' .. what)
    end
end

-- the clock ----------------------------------------------------------------------
local clock = 1800000000
os.time = function() return clock end
math.randomseed(7)

-- the server: characters, pearls, linkshells ----------------------------------------
local chars = {}        -- [id] = entity
local online = {}       -- [id] = true for bots online
local bots = {}         -- [id] = true for bots
local pearls = {}       -- [id] = { { slot, ls, item, name } }
local wornLs = {}       -- [id] = { ls1, ls2 }
local NAMES = { [501] = 'Hurashell', [502] = 'OtherShell', [900] = 'AzureWolves' }
local chat = {}         -- { id, kind, text }
local tells = {}        -- { id, to, text }
local removed = {}      -- { id, ls }

local function entity(id, name, isBot)
    local e = { id = id, name = name, vars = {}, timers = {} }
    function e:getID() return self.id end
    function e:getName() return self.name end
    function e:getCharVar(k) return self.vars[k] or 0 end
    function e:setCharVar(k, v) self.vars[k] = v end
    function e:getMainJob() return 1 end
    function e:getMainLvl() return 30 end
    function e:getSubJob() return 0 end
    function e:getZoneID() return 230 end
    function e:getNation() return 0 end
    function e:getRace() return 1 end
    function e:getGender() return 1 end
    function e:timer(ms, fn) self.timers[#self.timers + 1] = fn end
    chars[id] = e
    if isBot then
        bots[id] = true
        online[id] = true
    end

    wornLs[id] = { 0, 0 }
    pearls[id] = {}
    return e
end

function GetPlayerByID(id) return (not bots[id] or online[id]) and chars[id] or nil end
function GetPlayerByName(name)
    for _, e in pairs(chars) do
        if e.name == name then return e end
    end
end
function BotIsBot(id) return bots[id] == true end
function BotIsOnline(id) return online[id] == true end
function BotList()
    local t = {}
    for id in pairs(bots) do t[id] = { online = online[id] == true, name = chars[id].name } end
    return t
end
function BotChat(id, kind, text) chat[#chat + 1] = { id = id, kind = kind, text = text } return true end
function BotTell(id, to, text) tells[#tells + 1] = { id = id, to = to, text = text } return true end
function BotPearls(id) return pearls[id] or {} end
function BotHasPearl(id, ls)
    for _, p in ipairs(pearls[id] or {}) do if p.ls == ls then return true end end
    return false
end
function BotEquipPearl(id, ls, link)
    if not BotHasPearl(id, ls) then return false end
    wornLs[id][(link == 1) and 1 or 2] = ls
    return true
end
function BotRemovePearl(id, ls)
    removed[#removed + 1] = { id = id, ls = ls }
    for k = 1, 2 do if wornLs[id][k] == ls then wornLs[id][k] = 0 end end
    local keep = {}
    for _, p in ipairs(pearls[id]) do if p.ls ~= ls then keep[#keep + 1] = p end end
    pearls[id] = keep
    return 1
end
function WornLinkshells(id)
    if not chars[id] or (bots[id] and not online[id]) then return nil end
    local w = wornLs[id]
    return { ls1 = w[1], ls2 = w[2], name1 = NAMES[w[1]] or '', name2 = NAMES[w[2]] or '' }
end
local function givePearl(id, ls, item)
    table.insert(pearls[id], { slot = #pearls[id] + 1, ls = ls, item = item or 515, name = NAMES[ls] or '' })
end

-- the bot linkshell module (bots_ls.lua), the chat (bots_chat.lua) and the squad side (squad_shell.lua) ----------
local botShell = {}     -- [bot id] = its bot linkshell id
local linkshells = {
    idOf = function(bot) return botShell[bot:getID()] end,
    playerShellId = function() return 0 end,
}
local asked = {}        -- { bot, to, kind, text, shell }
local talk = { ask = function(bot, to, kind, text, shell) asked[#asked + 1] = { bot = bot:getName(), to = to, kind = kind, text = text, shell = shell } end }
local bodies = {}       -- [bot id] = owner id
local tookPearl, leftPearl = {}, {}
local shellSide = {
    bodyTookPearl = function(botId, ls) tookPearl[#tookPearl + 1] = { botId, ls } return bodies[botId] ~= nil end,
    bodyLeftPearl = function(botId, ls) leftPearl[#leftPearl + 1] = { botId, ls } end,
    speaksFor = function(player, botId) return bodies[botId] == player:getID() end,
    pearlLine = function(botId, kind) return bodies[botId] and ('[mate] ' .. kind) or nil end,
}
xi = { v2 = { party = { shell = shellSide } }, bots = {} }
local diaries = {}
xi.bots.diary = function(bot, text) diaries[#diaries + 1] = bot:getName() .. ': ' .. text end

local G = dofile(root .. '/modules/custom/lua/bots_given_ls.lua')
local dialogueCalls = {}
local fakeDialogue = {
    pick = function(bot, tag) return 'a line of ' .. bot:getName() .. ' (' .. tag .. ')' end,
    activityTag = function() return nil end,
    inShell = function(kind, fn, ...) dialogueCalls[#dialogueCalls + 1] = kind return fn(...) end,
    lsAmbient = function() return true end,
    onBotLogin = function() return true end,
    onBotLogout = function() return true end,
    onBotEvent = function() return true end,
    onPlayerLogin = function() return true end,
}
G.setup({ linkshells = linkshells, dialogue = fakeDialogue, talk = talk })
xi.bots.lsSay = function(id, ls, text) return G.say(id, ls, text) end

local function runTimers(e)
    local list = e.timers
    e.timers = {}
    for _, fn in ipairs(list) do fn(e) end
end
local function advance(seconds, players)
    for _ = 1, seconds do
        clock = clock + 1
        G.tick(players)
    end
end
local function said(id, kind)
    local out = {}
    for _, c in ipairs(chat) do
        if c.id == id and (kind == nil or c.kind == kind) then out[#out + 1] = c.text end
    end
    return out
end

-- the cast ------------------------------------------------------------------------
local hurami = entity(1, 'Hurami', false)
wornLs[1] = { 501, 0 }                 -- Hurami wears her own linkshell (501) as linkshell 1
local aldric = entity(101, 'Aldric', true)
botShell[101] = 900                    -- Aldric is in a bot linkshell, worn as linkshell 2
givePearl(101, 900)
wornLs[101][2] = 900
local brina = entity(102, 'Brina', true)
local cael = entity(103, 'Cael', true)
local mira = entity(104, 'Mira', true) -- a squad mate's body of Hurami
bodies[104] = 1
local stranger = entity(2, 'Stranger', false)
wornLs[2] = { 502, 0 }

-- 1. a pearl given to a bot -------------------------------------------------------------------
givePearl(101, 501)
check(G.onGift(aldric, { from = 'Hurami', items = { { id = 515, qty = 1 } } }) == true, 'a linkpearl in a trade is noticed')
check(G.onGift(brina, { from = 'Hurami', items = { { id = 4096, qty = 3 } } }) == false, 'a trade without a pearl is not')
runTimers(aldric)
check(wornLs[101][1] == 501 and wornLs[101][2] == 900, 'it wears your pearl as linkshell 1, its bot linkshell stays on linkshell 2')
check(aldric:getCharVar('[Bot]GivenLS') == 501 and aldric:getCharVar('[Bot]GivenBy') == 1, 'it keeps whose linkshell and who gave it')
check(#tookPearl == 1 and tookPearl[1][1] == 101, 'the squad side is told (it decides whether this is a squad mate)')
advance(20, { hurami })
local hello = said(101, 5)
check(#hello >= 1, 'it says hello on your linkshell (linkshell 1): ' .. tostring(hello[1]))
check(#said(101, 27) == 0, 'nothing of that goes to its bot linkshell')
check(G.nameOf(aldric) == 'Hurashell', 'the linkshell name for the chat AI')

-- 2. a second bot joins: the first welcomes it ---------------------------------------------------------
chat = {}
givePearl(102, 501)
G.onGift(brina, { from = 'Hurami', items = { { id = 515, qty = 1 } } })
runTimers(brina)
advance(30, { hurami })
check(#said(102, 5) >= 1, 'the new member says hello')
local welcome = said(101, 5)
check(#welcome >= 1 and (welcome[1]:find('welcome', 1, true) ~= nil or welcome[1]:find('Brina', 1, true) ~= nil or welcome[1]:find('o/', 1, true) ~= nil),
    'a member already there welcomes it: ' .. tostring(welcome[1]))

-- 3. a squad mate's body takes one too ---------------------------------------------------------------
chat = {}
givePearl(104, 501)
G.onGift(mira, { from = 'Hurami', items = { { id = 515, qty = 1 } } })
runTimers(mira)
advance(30, { hurami })
local m = said(104, 5)
check(#m >= 1 and m[1] == '[mate] joined', 'a squad mate\'s body speaks in the squad\'s voice (squad_shell.lua)')
check(wornLs[104][1] == 501, 'and wears the pearl for real')

-- 4. only a pearl of its own bot linkshell ----------------------------------------------------------
tells = {}
local olaf = entity(105, 'Olaf', true)
botShell[105] = 900
givePearl(105, 900)
wornLs[105][2] = 900
G.onGift(olaf, { from = 'Hurami', items = { { id = 515, qty = 1 } } })
runTimers(olaf)
check(olaf:getCharVar('[Bot]GivenLS') == 0 and wornLs[105][1] == 0, 'a pearl of the bot linkshell it is already in is not worn twice')
check(#tells == 1 and tells[1].to == 'Hurami', 'it says so in a tell')

-- 5. where lines go -----------------------------------------------------------------------------
chat = {}
G.say(101, nil, 'bot linkshell line')
G.say(101, 501, 'your linkshell line')
G.say(101, 777, 'a linkshell it does not wear')
check(#said(101, 27) == 1 and said(101, 27)[1] == 'bot linkshell line', 'its bot linkshell line goes on linkshell 2 only')
check(#said(101, 5) == 1 and said(101, 5)[1] == 'your linkshell line', 'your linkshell\'s line goes on linkshell 1 only')
chat = {}
G.say(102, nil, 'no bot linkshell')
check(#said(102) == 0, 'a bot with no bot linkshell never says a bot-linkshell line on your linkshell')

-- 6. you talk on your linkshell -------------------------------------------------------------------
asked = {}
G.onPlayerChat(hurami, 'Brina did you get that sword?', 501)
check(#asked == 1 and asked[1].bot == 'Brina' and asked[1].shell == 501 and asked[1].kind == 'ls', 'the member you name answers, on that linkshell')
asked = {}
G.onPlayerChat(hurami, 'anyone know where the crab camp is?', 501)
check(#asked == 1 and asked[1].bot ~= 'Mira', 'a question gets one answer, never from your own squad mate (the squad side answers for it)')
asked = {}
G.onPlayerChat(hurami, 'hi all', 501)
check(#asked >= 1 and #asked <= 2, '"hi all" gets one or two answers (' .. #asked .. ')')
asked = {}
G.onPlayerChat(hurami, 'Mira you there?', 501)
check(#asked == 1 and asked[1].bot ~= 'Mira', 'naming your squad mate is left to the squad side')
asked = {}
G.onPlayerChat(hurami, 'hello?', 502)
check(#asked == 0, 'a linkshell none of them wears: no answer')

-- 7. the members talk among themselves ---------------------------------------------------------------
chat, asked, dialogueCalls = {}, {}, {}
G.PAIR_CHANCE = 0 -- (first the dialogue's own moments: scenes and lines, bots_dialogue.lua)
advance(800, { hurami })
check(#dialogueCalls >= 2, 'in 13 minutes there were several moments on your linkshell (' .. #dialogueCalls .. ')')
local allThere = #dialogueCalls > 0
for _, k in ipairs(dialogueCalls) do allThere = allThere and k == 'ls:501' end
check(allThere, 'the dialogue is told which linkshell each time')
chat, asked = {}, {}
G.PAIR_CHANCE, G.REPLY_CHANCE = 1, 1 -- (then one member's line that another answers)
advance(800, { hurami })
local lines, elsewhere = 0, 0
for _, c in ipairs(chat) do
    if c.kind == 5 then lines = lines + 1 else elsewhere = elsewhere + 1 end
end
local replies = 0
for _, a in ipairs(asked) do
    if a.shell == 501 and a.kind == 'ls' and a.to ~= 'Hurami' then replies = replies + 1 end
end
check(lines >= 2 and elsewhere == 0, 'members said lines on your linkshell and nowhere else (' .. lines .. ', ' .. elsewhere .. ')')
check(replies >= 2, 'and another member answered them (' .. replies .. ')')
G.PAIR_CHANCE, G.REPLY_CHANCE = 0.45, 0.55
chat, dialogueCalls = {}, {}
wornLs[1] = { 0, 0 }
advance(800, { hurami })
check(#chat == 0 and #dialogueCalls == 0, 'nobody talks on it while no real player wears it')
wornLs[1] = { 501, 0 }

-- 8. a squad mate's line overheard ---------------------------------------------------------------
advance(30, { hurami }) -- (answers still waiting from the minutes before)
asked = {}
G.OVERHEAR = 1
G.overheard(104, 501, 'Shall we go to Valkurm?')
advance(10, { hurami })
local heardMira = nil
for _, a in ipairs(asked) do
    if a.to == 'Mira' then heardMira = a end
end
check(heardMira ~= nil and heardMira.shell == 501 and heardMira.bot ~= 'Mira' and heardMira.text == 'Shall we go to Valkurm?',
    'a bot answers what a squad mate said there')

-- 9. tells -----------------------------------------------------------------------------------
tells = {}
check(G.onTell(cael, 'Hurami', 'hey want to join my ls?') == true and tells[1].to == 'Hurami', 'asked to join: it asks for a pearl')
tells = {}
check(G.onTell(brina, 'Stranger', 'leave the ls') == false and brina:getCharVar('[Bot]GivenLS') == 501, 'someone not on that linkshell cannot make it leave')
chat = {}
check(G.onTell(brina, 'Hurami', 'please leave the linkshell') == true, 'the one who gave it can')
check(brina:getCharVar('[Bot]GivenLS') == 0 and wornLs[102][1] == 0, 'the pearl is off and the record cleared')
check(removed[#removed].id == 102 and removed[#removed].ls == 501, 'that pearl alone is thrown away')
check(#said(102, 5) == 1, 'it said goodbye on the linkshell first')
check(G.onTell(cael, 'Hurami', 'can i join your ls?') == false, '"can I join your ls" is left to its bot linkshell (bots_ls.lua)')

-- 10. log in ---------------------------------------------------------------------------------
-- a pearl given before the rebuilt server, still in the bag: put on at log in when a real player wears that linkshell
givePearl(103, 501)
G.onLogin(cael)
check(cael:getCharVar('[Bot]GivenLS') == 501 and wornLs[103][1] == 501, 'a pearl from before the rebuild is put on at log in')
-- a pearl of a linkshell nobody here wears is left alone
local dag = entity(106, 'Dag', true)
givePearl(106, 502)
G.onLogin(dag)
check(dag:getCharVar('[Bot]GivenLS') == 0, 'a pearl of a linkshell no real player wears now is left in the bag')
-- the pearl is gone (broken)
pearls[103] = {}
wornLs[103][1] = 0
G.onLogin(cael)
check(cael:getCharVar('[Bot]GivenLS') == 0, 'a broken or lost pearl clears the record')

-- 11. a map server that is not rebuilt ------------------------------------------------------------
local saved = WornLinkshells
WornLinkshells = nil
chat = {}
G.say(101, nil, 'old way')
check(#said(101, 5) == 1 and #said(101, 27) == 1, 'without the rebuild a bot linkshell line goes out as before (both slots)')
G.say(101, 501, 'nothing')
check(#said(101, 5) == 1, 'and a line for your linkshell is not sent at all')
local eve = entity(107, 'Eve', true)
givePearl(107, 501)
check(G.adopt(eve, 'Hurami', true) == false and wornLs[107][1] == 0, 'without the rebuild the pearl stays in the bag')
WornLinkshells = saved

-- 12. bots_dialogue.lua: 'ls:<id>' lines go to xi.bots.lsSay with that id -------------------------------------
local sent = {}
xi.bots.lsSay = function(id, ls, text) sent[#sent + 1] = { id = id, ls = ls, text = text } return true end
local okD, D = pcall(dofile, root .. '/modules/custom/lua/bots_dialogue.lua')
check(okD and type(D) == 'table' and type(D.inShell) == 'function', 'bots_dialogue.lua loads and has inShell')
if okD and type(D) == 'table' then
    D.sendNow(aldric, 'ls:501', 'hello there')
    D.sendNow(aldric, 'ls', 'bot shell')
    check(sent[1] and sent[1].ls == 501 and sent[1].text == 'hello there', 'a line for linkshell 501 is said there')
    check(sent[2] and sent[2].ls == nil, 'an \'ls\' line is for its bot linkshell')
    sent = {}
    D.setup({})
    D.inShell('ls:501', D.onPlayerJoined, hurami, { aldric, cael })
    clock = clock + 120
    D.tick()
    local good = #sent > 0
    for _, s in ipairs(sent) do good = good and s.ls == 501 end
    check(good, 'a whole dialogue moment run in that linkshell goes there (' .. #sent .. ' lines)')
    sent = {}
    D.onPlayerJoined(hurami, { aldric, cael })
    clock = clock + 120
    D.tick()
    local plain = #sent > 0
    for _, s in ipairs(sent) do plain = plain and s.ls == nil end
    check(plain, 'outside inShell it is the bot linkshell, as before (' .. #sent .. ' lines)')
end

print(string.format('%d checks, %d failed', checks, failed))
if failed > 0 then
    error('test_bots_given_ls failed')
end
