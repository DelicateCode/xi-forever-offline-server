-----------------------------------
-- XI: Forever Offline: linkpearls you give (2026-12-19, Hurami: "squad mates V2 and bots don't take linkpearls ... we want
-- them to take them, then react and talk to each other in the linkshell"). Used by bots.lua.
--
-- Trade a linkpearl to a bot player or to a squad mate's body and it puts the pearl on as linkshell 1 (its own bot
-- linkshell, when it has one, stays on linkshell 2), says hello on it, and the members already there welcome it.
-- From then on, while a real player wears that linkshell:
--   * now and then its members talk: a line, a little scene between two or three of them, or one says something and
--     another answers it (the chat AI when it is on, else a written line);
--   * what you say on it gets an answer: from the one you name, a question always, "hi all" from two, else now and then;
--   * something that happens to a member (a level, a win, a death) may be mentioned, and the others react;
--   * members say hi when you log in, and hello / bye when they log in or out.
-- A squad mate's body that takes your pearl also joins "your squad on your linkshell" (squad_shell.lua, !squad ls): the
-- squad side answers for it in its own voice, and keeps it on the linkshell while it is not out.
-- To take a pearl back: /tell <name> leave the ls   (also "take off the pearl", "quit the linkshell").
-- Ask one to join yours: /tell <name> want to join my ls?   (it asks you to trade it a pearl)
-- Needs the rebuilt map server (BotPearls, WornLinkshells, BotRemovePearl, BotEquipPearl's linkshell 1). Before that a
-- pearl you give stays in the bag; after the rebuild a bot that holds a pearl of a linkshell you wear puts it on when
-- it next logs in.
-- On the bot: [Bot]GivenLS (the linkshell's id), [Bot]GivenBy (who gave it).
-----------------------------------
local G = {}

G.TALK_EVERY    = { 120, 360 } -- seconds between two moments in a linkshell a real player wears
G.ANSWER_CHANCE = 0.5          -- a plain line of yours (no question, nobody named) gets an answer
G.PAIR_CHANCE   = 0.45         -- a moment is one member's line that another may answer (else a scene or a line, bots_dialogue.lua)
G.REPLY_CHANCE  = 0.55         -- after a member's line in a moment, another member answers it
G.OVERHEAR      = 0.3          -- a squad mate said something on it: a bot answers that now and then
G.MEMBERS_FOR   = 10           -- seconds a members list is kept

-- written lines ({giver}, {name}). Edit freely.
G.lines =
{
    joined   = { 'thanks for the pearl {giver}! o/ hi all', 'o/ hi everyone, {giver} gave me a pearl', 'hello hello :) thanks for the invite {giver}',
                 'yo! new here, be nice lol', 'hi all! glad to be here' },
    welcome  = { 'welcome {name}!', 'o/ {name}', 'hey {name}, welcome :)', 'welcome welcome', 'oh hi {name}! glad you joined', 'welcome aboard {name}' },
    bye      = { 'gotta take the pearl off, thanks for having me all o/', 'taking off the pearl, see you around!', 'bye all, it was fun' },
    byeBack  = { 'aw bye {name}', 'cya {name} o/', 'take care {name}!' },
    tellLeave = { 'ok, taking it off. thanks for having me!', 'sure, pearl off. see ya around o/' },
    tellAsk  = { 'sure! trade me a pearl and ill put it on', 'oh nice, yes! just trade me a pearl' },
    tellNone = { 'im not wearing a pearl of yours though', 'i dont have your pearl on atm' },
    already  = { 'lol im already in that one', 'already have that pearl on :)' },
}

local GROUP_WORDS = { "y'all", 'yall', 'you all', 'all of you', 'you guys', 'u guys', 'guys', 'everyone', 'everybody', 'all', 'folks', 'peeps', 'ls' }
local GREETINGS = { hey = true, hi = true, hello = true, heya = true, hiya = true, yo = true, sup = true, howdy = true, ['o/'] = true,
    morning = true, evening = true, gm = true, ge = true, greetings = true }

local env = {}           -- G.setup: linkshells (bots_ls.lua), dialogue (bots_dialogue.lua), talk (bots_chat.lua)
local queue = {}         -- written lines: { at, botId, ls, text }
local followUps = {}     -- a member's line another member may answer: { at, ls, speakerId, speakerName, text }
local nextTalk = {}      -- [ls id] = time of its next moment
local hello = {}         -- [player id] = time the members say hi
local names = {}         -- [ls id] = its name, as last seen
local membersAt = {}     -- [ls id] = { at, list }
local lastPlayers = {}   -- the real players of the last tick
local warned = false

local function now()
    return os.time()
end

local function rnd(a, b)
    return math.random(a, b)
end

local function pick(list)
    if type(list) ~= 'table' or #list == 0 then
        return nil
    end

    return list[math.random(1, #list)]
end

local function fill(text, vars)
    if not text then
        return nil
    end

    return (text:gsub('{(%w+)}', function(k)
        return tostring((vars or {})[k] or '')
    end))
end

local function note(text)
    print('[bots] ' .. text)
end

-- the rebuilt map server is there
function G.ready()
    return type(BotPearls) == 'function' and type(WornLinkshells) == 'function' and type(BotRemovePearl) == 'function' and
        type(BotChat) == 'function' and type(BotEquipPearl) == 'function'
end

local function worn(charId)
    if type(WornLinkshells) ~= 'function' then
        return nil
    end

    local ok, w = pcall(WornLinkshells, charId)
    return ok and type(w) == 'table' and w or nil
end

local function wears(charId, ls)
    local w = worn(charId)
    return w ~= nil and ls ~= 0 and (w.ls1 == ls or w.ls2 == ls)
end

local function online(id)
    return BotIsOnline and BotIsOnline(id)
end

local function botShellId(botId)
    local L = env.linkshells
    local e = GetPlayerByID and GetPlayerByID(botId)
    if L and type(L.idOf) == 'function' and e then
        local ok, id = pcall(L.idOf, e)
        return ok and id or nil
    end

    return nil
end

-- the squad side (squad_shell.lua through the shared party services): its own voice and its own answers for a squad
-- mate's body. Nil for any other bot.
local function shell()
    local party = rawget(xi, 'v2') and xi.v2.party
    local s = party and party.shell
    return type(s) == 'table' and s or nil
end

local function voiced(bot, kind, vars)
    local s = shell()
    if s and type(s.pearlLine) == 'function' then
        local ok, line = pcall(s.pearlLine, bot:getID(), kind, vars)
        if ok and type(line) == 'string' and line ~= '' then
            return line
        end
    end

    return fill(pick(G.lines[kind]), vars)
end

-----------------------------------
-- saying something on a linkshell
-----------------------------------
-- xi.bots.lsSay: the line on the slot that holds that linkshell. ls = nil: its own bot linkshell (bots_ls.lua).
function G.say(botId, ls, text)
    if not text or text == '' or type(BotChat) ~= 'function' or not online(botId) then
        return false
    end

    local w = worn(botId)
    if not w then
        -- the map server is not rebuilt yet: as before (both slots; the one without a shell is dropped)
        if ls == nil then
            BotChat(botId, 5, text)
            BotChat(botId, 27, text)
            return true
        end

        return false
    end

    local target = ls or botShellId(botId)
    if target == nil or target == 0 then
        -- its bot linkshell is not known: the slot that does not hold a pearl a player gave it
        local e = GetPlayerByID(botId)
        local given = e and e:getCharVar('[Bot]GivenLS') or 0
        if w.ls2 ~= 0 and w.ls2 ~= given then
            BotChat(botId, 27, text)
            return true
        elseif w.ls1 ~= 0 and w.ls1 ~= given then
            BotChat(botId, 5, text)
            return true
        end

        return false
    end

    if w.ls1 == target then
        BotChat(botId, 5, text)
        return true
    elseif w.ls2 == target then
        BotChat(botId, 27, text)
        return true
    end

    return false
end

-- a written line, after a short "typing" time; -> when it goes out
local function queueLine(bot, ls, text, delay)
    if not text or text == '' then
        return now()
    end

    local at = now() + (delay or 0) + math.max(2, math.floor(#text / 7))
    queue[#queue + 1] = { at = at, botId = bot:getID(), ls = ls, text = text }
    return at
end

-----------------------------------
-- who is on a linkshell
-----------------------------------
-- the bots online that wear the pearl a player gave them of this linkshell
function G.members(ls)
    local cached = membersAt[ls]
    if cached and now() - cached.at < G.MEMBERS_FOR then
        local out = {}
        for _, id in ipairs(cached.ids) do
            local e = online(id) and GetPlayerByID(id) or nil
            if e then
                out[#out + 1] = e
            end
        end

        return out
    end

    local out, ids = {}, {}
    for id, row in pairs(BotList and BotList() or {}) do
        if row.online then
            local e = GetPlayerByID(id)
            if e and e:getCharVar('[Bot]GivenLS') == ls and wears(id, ls) then
                out[#out + 1] = e
                ids[#ids + 1] = id
            end
        end
    end

    membersAt[ls] = { at = now(), ids = ids }
    return out
end

local function forget(ls)
    membersAt[ls] = nil
end

local function without(list, bot)
    local out = {}
    for _, m in ipairs(list) do
        if m:getID() ~= bot:getID() then
            out[#out + 1] = m
        end
    end

    return out
end

-- the real players wearing this linkshell now (of the last tick's list)
local function playersOn(ls)
    local out = {}
    for _, p in ipairs(lastPlayers) do
        if wears(p:getID(), ls) then
            out[#out + 1] = p
        end
    end

    return out
end

-- its name (for the chat AI's facts and the log)
function G.nameOf(bot)
    local ls = bot:getCharVar('[Bot]GivenLS')
    if ls == 0 then
        return nil
    end

    if names[ls] then
        return names[ls]
    end

    local w = worn(bot:getID())
    if w then
        names[ls] = (w.ls1 == ls and w.name1) or (w.ls2 == ls and w.name2) or nil
    end

    return names[ls]
end

-----------------------------------
-- taking a pearl, giving it back
-----------------------------------
local function announce(bot, ls, giverName)
    local members = without(G.members(ls), bot)
    local at = queueLine(bot, ls, voiced(bot, 'joined', { giver = giverName or 'you' }), rnd(3, 6))
    local count = math.min(#members, math.random() < 0.5 and 2 or 1)
    for _ = 1, count do
        local b = table.remove(members, rnd(1, #members))
        at = queueLine(b, ls, voiced(b, 'welcome', { name = bot:getName() }), at - now() + rnd(2, 5))
    end
end

-- it puts on a pearl from its bag (one of a linkshell its giver wears, else one that is not of its own bot linkshell).
-- loud = it says hello and the members welcome it. prefer = a linkshell id to take first. -> true when it wears one now
function G.adopt(bot, giverName, loud, prefer)
    if not G.ready() then
        if not warned then
            warned = true
            note('a linkpearl was given to a bot, but the map server is not rebuilt yet: it stays in the bag until then')
        end

        return false
    end

    local id = bot:getID()
    local okP, pearls = pcall(BotPearls, id)
    if not okP or type(pearls) ~= 'table' or #pearls == 0 then
        return false
    end

    local own = botShellId(id)
    local giver = giverName and GetPlayerByName and GetPlayerByName(giverName) or nil
    local gw = giver and worn(giver:getID()) or nil
    local current = bot:getCharVar('[Bot]GivenLS')
    local choice = nil
    for _, p in ipairs(pearls) do
        if p.ls ~= own and ((prefer and p.ls == prefer) or (not prefer and gw and (p.ls == gw.ls1 or p.ls == gw.ls2))) then
            choice = p
            break
        end
    end

    if not choice then
        for _, p in ipairs(pearls) do
            if p.ls ~= own and p.ls ~= current then
                choice = p
                break
            end
        end
    end

    if not choice then
        for _, p in ipairs(pearls) do
            if p.ls ~= own then
                choice = p
                break
            end
        end
    end

    if not choice then
        -- only pearls of its own bot linkshell
        if loud and giverName and BotTell then
            BotTell(id, giverName, voiced(bot, 'already', {}))
        end

        return false
    end

    if choice.ls == current and wears(id, current) then
        if loud and giverName and BotTell then
            BotTell(id, giverName, voiced(bot, 'already', {}))
        end

        return true
    end

    local okE, on = pcall(BotEquipPearl, id, choice.ls, 1)
    if not (okE and on) then
        note(string.format('%s could not put on the pearl of %s', bot:getName(), tostring(choice.name)))
        return false
    end

    -- a pearl of another linkshell a player gave it before: that one goes (one linkshell of yours at a time)
    if current ~= 0 and current ~= choice.ls then
        pcall(BotRemovePearl, id, current)
        forget(current)
        local s = shell()
        if s and type(s.bodyLeftPearl) == 'function' then
            pcall(s.bodyLeftPearl, id, current)
        end
    end

    bot:setCharVar('[Bot]GivenLS', choice.ls)
    bot:setCharVar('[Bot]GivenBy', giver and giver:getID() or 0)
    names[choice.ls] = choice.name ~= '' and choice.name or names[choice.ls]
    forget(choice.ls)
    note(string.format('%s wears a pearl of %s now%s', bot:getName(), tostring(choice.name), giverName and (' (from ' .. giverName .. ')') or ''))

    local s = shell()
    if s and type(s.bodyTookPearl) == 'function' then
        pcall(s.bodyTookPearl, id, choice.ls)
    end

    if xi.bots and xi.bots.diary and loud then
        pcall(xi.bots.diary, bot, 'joined the linkshell ' .. tostring(choice.name))
    end

    if loud then
        announce(bot, choice.ls, giverName)
    end

    return true
end

-- it takes the pearl off and throws it away, after a goodbye on the linkshell. -> true when it had one
function G.leave(bot)
    local id = bot:getID()
    local ls = bot:getCharVar('[Bot]GivenLS')
    if ls == 0 then
        return false
    end

    local members = without(G.members(ls), bot)
    G.say(id, ls, voiced(bot, 'bye', {}))
    if #members > 0 and math.random() < 0.7 then
        local b = pick(members)
        queueLine(b, ls, voiced(b, 'byeBack', { name = bot:getName() }), rnd(1, 3))
    end

    if type(BotRemovePearl) == 'function' then
        pcall(BotRemovePearl, id, ls)
    end

    bot:setCharVar('[Bot]GivenLS', 0)
    bot:setCharVar('[Bot]GivenBy', 0)
    forget(ls)
    local s = shell()
    if s and type(s.bodyLeftPearl) == 'function' then
        pcall(s.bodyLeftPearl, id, ls)
    end

    note(string.format('%s took off the pearl of %s', bot:getName(), tostring(names[ls] or ls)))
    return true
end

-- a player traded it something (bots.lua xi.bots.onGift): a linkpearl (or a pearlsack) is put on. -> true when there was one
function G.onGift(bot, info)
    if type(info) ~= 'table' or type(info.items) ~= 'table' then
        return false
    end

    local pearl = false
    for _, row in ipairs(info.items) do
        local itemId = tonumber(row.id)
        pearl = pearl or itemId == 514 or itemId == 515
    end

    if not pearl then
        return false
    end

    local from = info.from
    bot:timer(1200, function(b)
        local ok, err = pcall(G.adopt, b, from, true)
        if not ok then
            note('a linkpearl given to ' .. b:getName() .. ': ' .. tostring(err))
        end
    end)

    return true
end

-----------------------------------
-- tells: "leave the ls", "want to join my ls?"
-----------------------------------
local function lsWords(lower)
    return lower:find('%f[%a]ls%f[%A]') or lower:find('linkshell', 1, true) or lower:find('pearl', 1, true) or lower:find('%f[%a]shell%f[%A]')
end

-- -> true when the tell was about this and it answered
function G.onTell(bot, from, text)
    local lower = string.lower(text or '')
    if not lsWords(lower) or not BotTell then
        return false
    end

    local id = bot:getID()
    local leaveWords = lower:find('leave', 1, true) or lower:find('quit', 1, true) or lower:find('take off', 1, true) or
        lower:find('take it off', 1, true) or lower:find('remove', 1, true) or lower:find('drop', 1, true) or
        lower:find('give back', 1, true) or lower:find('give it back', 1, true)
    if leaveWords then
        local ls = bot:getCharVar('[Bot]GivenLS')
        local sender = GetPlayerByName and GetPlayerByName(from)
        if ls == 0 then
            -- not about a pearl you gave (maybe its own bot linkshell): only an answer when it wears none of yours
            if sender and not BotIsBot(sender:getID()) then
                BotTell(id, from, voiced(bot, 'tellNone', {}))
                return true
            end

            return false
        end

        -- whoever gave it, or anyone who wears that linkshell, may ask
        local allowed = sender ~= nil and (sender:getID() == bot:getCharVar('[Bot]GivenBy') or wears(sender:getID(), ls))
        if not allowed then
            return false
        end

        BotTell(id, from, voiced(bot, 'tellLeave', {}))
        G.leave(bot)
        return true
    end

    -- (whole words: "your ls" is its own linkshell, bots_ls.lua)
    local invited = lower:find('%f[%a]my%s+ls%f[%A]') or lower:find('%f[%a]my%s+linkshell') or lower:find('%f[%a]my%s+shell') or
        lower:find('%f[%a]our%s+ls%f[%A]') or lower:find('%f[%a]our%s+linkshell') or lower:find('%f[%a]my%s+pearl') or
        lower:find('a%s+pearl%s+from%s+me')
    if invited then
        BotTell(id, from, voiced(bot, 'tellAsk', {}))
        return true
    end

    return false
end

-----------------------------------
-- you said something on a linkshell (bots.lua xi.bots.lsChatOn)
-----------------------------------
local function isGroupLine(text)
    local lower = ' ' .. string.lower(text or '') .. ' '
    local padded = lower:gsub('[%p]', function(c) return c == "'" and c or ' ' end)
    for _, word in ipairs(GROUP_WORDS) do
        if padded:find(' ' .. word .. ' ', 1, true) then
            local first = padded:match('^%s*(%S+)')
            if first and GREETINGS[first] then
                return true
            end
        end
    end

    local only = lower:match('^%s*(%S+)%s*$')
    return only ~= nil and GREETINGS[only:gsub('[!%.]+$', '')] == true
end

function G.onPlayerChat(player, text, ls)
    ls = tonumber(ls) or 0
    if ls == 0 or not env.talk or type(env.talk.ask) ~= 'function' then
        return
    end

    -- members of your squad answer through the squad side (squad_shell.lua, in their own voice): not from here
    local s = shell()
    local members = {}
    for _, m in ipairs(G.members(ls)) do
        local theirs = false
        if s and type(s.speaksFor) == 'function' then
            local ok, yes = pcall(s.speaksFor, player, m:getID())
            theirs = ok and yes == true
        end

        if not theirs then
            members[#members + 1] = m
        end
    end

    if #members == 0 then
        return
    end

    nextTalk[ls] = math.max(nextTalk[ls] or 0, now() + 60) -- (no chatter of its own right on top of the answers)
    local lower = string.lower(text or '')
    local named = nil
    for _, b in ipairs(members) do
        if lower:find(string.lower(b:getName()), 1, true) then
            named = b
        end
    end

    local who = {}
    if named then
        who[1] = named
    elseif isGroupLine(text) then
        local pool = {}
        for _, m in ipairs(members) do
            pool[#pool + 1] = m
        end

        for _ = 1, math.min(#pool, math.random() < 0.6 and 2 or 1) do
            who[#who + 1] = table.remove(pool, rnd(1, #pool))
        end
    elseif (text or ''):find('?', 1, true) or math.random() < G.ANSWER_CHANCE then
        who[1] = pick(members)
    end

    for _, b in ipairs(who) do
        pcall(env.talk.ask, b, player:getName(), 'ls', text, ls)
    end
end

-- a squad mate's body said something on it (squad_shell.lua, an AI line of its own): a bot may answer that
function G.overheard(speakerId, ls, text)
    ls = tonumber(ls) or 0
    if ls == 0 or math.random() > G.OVERHEAR then
        return
    end

    local speaker = GetPlayerByID and GetPlayerByID(speakerId)
    if speaker then
        followUps[#followUps + 1] = { at = now() + rnd(3, 7), ls = ls, speakerId = speakerId, speakerName = speaker:getName(), text = text }
    end
end

-----------------------------------
-- the members talk among themselves
-----------------------------------
local function reply(f)
    if not env.talk or type(env.talk.ask) ~= 'function' then
        return
    end

    local speaker = GetPlayerByID(f.speakerId)
    local members = speaker and without(G.members(f.ls), speaker) or G.members(f.ls)
    if #members == 0 then
        return
    end

    pcall(env.talk.ask, pick(members), f.speakerName, 'ls', f.text, f.ls)
end

-- a moment on a linkshell a real player wears: a scene, a line from the dialogue (bots_dialogue.lua), or one member says
-- something and another answers it
local function moment(ls, player)
    local members = G.members(ls)
    if #members == 0 then
        return
    end

    local D = env.dialogue
    if #members >= 2 and D and type(D.pick) == 'function' and math.random() < G.PAIR_CHANCE then
        local a = pick(members)
        local other = without(members, a)
        local ctx = { player = player and player:getName(), member = pick(other):getName() }
        local text = nil
        if type(D.activityTag) == 'function' and math.random() < 0.5 then
            local okT, tag = pcall(D.activityTag, a)
            if okT and tag then
                local okL, line = pcall(D.pick, a, tag, ctx)
                text = okL and line or nil
            end
        end

        if not text then
            local okL, line = pcall(D.pick, a, 'ls', ctx)
            text = okL and line or nil
        end

        if text then
            local at = queueLine(a, ls, text, rnd(0, 5))
            if math.random() < G.REPLY_CHANCE then
                followUps[#followUps + 1] = { at = at + rnd(2, 6), ls = ls, speakerId = a:getID(), speakerName = a:getName(), text = text }
            end

            return
        end
    end

    if D and type(D.inShell) == 'function' and type(D.lsAmbient) == 'function' then
        D.inShell('ls:' .. ls, D.lsAmbient, members, player)
    elseif D and type(D.pick) == 'function' then
        local a = pick(members)
        local okL, line = pcall(D.pick, a, 'ls', { player = player and player:getName() })
        if okL and line then
            queueLine(a, ls, line, rnd(0, 5))
        end
    end
end

-----------------------------------
-- log in, log out, what happened
-----------------------------------
-- a bot logged in (bots.lua): it wears its pearl again (or finds it gone), and may say hello
function G.onLogin(bot)
    if not G.ready() then
        return
    end

    local id = bot:getID()
    local ls = bot:getCharVar('[Bot]GivenLS')
    if ls ~= 0 then
        local okH, has = pcall(BotHasPearl, id, ls)
        if okH and has then
            pcall(BotEquipPearl, id, ls, 1)
        else
            -- the pearl is gone or broken (the linkshell broke up, or its holder broke the pearl)
            bot:setCharVar('[Bot]GivenLS', 0)
            bot:setCharVar('[Bot]GivenBy', 0)
            local s = shell()
            if s and type(s.bodyLeftPearl) == 'function' then
                pcall(s.bodyLeftPearl, id, ls)
            end

            return
        end
    else
        -- a pearl given before the rebuilt server: in its bag still. Only one of a linkshell a real player wears now.
        local okP, pearls = pcall(BotPearls, id)
        local own = botShellId(id)
        for _, p in ipairs(okP and type(pearls) == 'table' and pearls or {}) do
            if p.ls ~= own and #playersOn(p.ls) > 0 then
                G.adopt(bot, nil, false, p.ls)
                break
            end
        end

        ls = bot:getCharVar('[Bot]GivenLS')
        if ls == 0 then
            return
        end
    end

    forget(ls)
    local players = playersOn(ls)
    local D = env.dialogue
    if #players > 0 and D and type(D.inShell) == 'function' and type(D.onBotLogin) == 'function' then
        D.inShell('ls:' .. ls, D.onBotLogin, bot, G.members(ls), players[1])
    end
end

-- a bot is about to log out (bots.lua xi.bots.beforeLogout)
function G.onBotLogout(bot)
    local ls = bot:getCharVar('[Bot]GivenLS')
    forget(ls)
    local players = ls ~= 0 and playersOn(ls) or {}
    local D = env.dialogue
    if #players > 0 and D and type(D.inShell) == 'function' and type(D.onBotLogout) == 'function' then
        D.inShell('ls:' .. ls, D.onBotLogout, bot, G.members(ls), players[1])
    end
end

-- something happened to it (bots.lua diary): on a linkshell a real player wears, it may say so and the others react
function G.onBotEvent(bot, text)
    local ls = bot:getCharVar('[Bot]GivenLS')
    if ls == 0 or #playersOn(ls) == 0 then
        return false
    end

    local D = env.dialogue
    if D and type(D.inShell) == 'function' and type(D.onBotEvent) == 'function' then
        return D.inShell('ls:' .. ls, D.onBotEvent, bot, text, G.members(ls), 'gls' .. ls)
    end

    return false
end

-- you logged in: the members of the linkshells you wear say hi once they are on
function G.onPlayerLogin(player)
    hello[player:getID()] = now() + rnd(12, 25)
end

-----------------------------------
-- once a second (bots.lua xi.bots.onTick)
-----------------------------------
function G.tick(players)
    lastPlayers = players or {}
    local t = now()
    for i = #queue, 1, -1 do
        local q = queue[i]
        if t >= q.at then
            table.remove(queue, i)
            pcall(G.say, q.botId, q.ls, q.text)
        end
    end

    for i = #followUps, 1, -1 do
        local f = followUps[i]
        if t >= f.at then
            table.remove(followUps, i)
            pcall(reply, f)
        end
    end

    -- (bots_ls.lua runs the dialogue's own queue; without it, this does)
    if not env.linkshells and env.dialogue and type(env.dialogue.tick) == 'function' then
        pcall(env.dialogue.tick)
    end

    if not G.ready() then
        return
    end

    local done = {}
    for _, player in ipairs(lastPlayers) do
        local w = worn(player:getID())
        local botShell = env.linkshells and type(env.linkshells.playerShellId) == 'function' and env.linkshells.playerShellId(player) or 0
        for _, ls in ipairs(w and { w.ls1, w.ls2 } or {}) do
            if ls ~= 0 and ls ~= botShell and not done[ls] then
                done[ls] = true
                local h = hello[player:getID()]
                if h and t >= h then
                    local members = G.members(ls)
                    local D = env.dialogue
                    if #members > 0 and D and type(D.inShell) == 'function' and type(D.onPlayerLogin) == 'function' then
                        D.inShell('ls:' .. ls, D.onPlayerLogin, player, members, 0)
                        nextTalk[ls] = math.max(nextTalk[ls] or 0, t + 90)
                    end
                end

                nextTalk[ls] = nextTalk[ls] or (t + rnd(30, 90))
                if t >= nextTalk[ls] then
                    nextTalk[ls] = t + rnd(G.TALK_EVERY[1], G.TALK_EVERY[2])
                    local ok, err = pcall(moment, ls, player)
                    if not ok then
                        note('a moment on a linkshell: ' .. tostring(err))
                    end
                end
            end
        end

        if hello[player:getID()] and t >= hello[player:getID()] then
            hello[player:getID()] = nil
        end
    end
end

function G.setup(t)
    env = t or {}
end

-- for the tests
G._reset = function()
    queue, followUps, nextTalk, hello, names, membersAt, lastPlayers, warned = {}, {}, {}, {}, {}, {}, {}, false
end
G._queue = function()
    return queue
end
G._followUps = function()
    return followUps
end

return G
