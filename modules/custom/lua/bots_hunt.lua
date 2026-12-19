-----------------------------------
-- FFXI Offline: bot players, step 4.4a - out in the field: fighting monsters for real exp. Used by bots.lua.
--
-- A bot that is not with you sometimes goes hunting (more often the lower its level):
--   alone (any level): monsters "easy prey" to "decent challenge" for its level, in its nation's starting areas,
--     then the next areas out (La Theine / Konschtat / Tahrongi, Valkurm, Jugner, Buburimu, Qufim ...).
--   in a bot party (level 10+): 3-6 bots of about the same level team up (a real party: one invites the others),
--     meet at a camp, the leader pulls, everyone attacks its target, the healer cures, they rest together.
--     From level 10 a bot that wants exp looks for a party, more often with its level (always from 25). It does not
--     wait for one: it hunts alone (or crafts, fishes ...) meanwhile and is invited when a party forms. Every party has
--     a tank, a healer and a damage dealer, and the fewest that set out grows with the level: 3, then 4 at 30, 5 at
--     35, 6 at 40 (one less after 15 minutes of looking; after 30 it stops looking until it next wants exp).
--     (2026-12-04) The best puller leads and pulls from range: a bow, crossbow or gun with its ammunition, a
--     boomerang, chakram or throwing items (bots_gear.lua buys them), a mage with a spell; the pull passes on when
--     the puller runs low.
--     (2026-12-04) A bot that falls in a party waits for a Raise when someone there knows one, else it goes to its
--     Home Point and runs back to the party. A fallen leader lends the lead to a stand-in and gets it back once it
--     is up again at camp. While someone is down, the party pulls on only with a healer and a tank standing.
--     (2026-12-04) A White Mage or Red Mage in the party raises a fallen member between fights (Raise from 25 / 35).
-- Real fights through the same packets a game client sends: real exp, level ups, real deaths (then Home Point).
-- They learn their job's spells as they level (as if they bought the scrolls) and use weapon skills at 100% TP.
-- Same rules as the field parties: never a monster within 40 yalms of you or Kurami (unless you stand at its
-- camp and watch), never a monster someone is fighting, never camps near you, never NMs.
-----------------------------------
local H = {}

local DATA_PATH = 'modules/custom/lua/crowds_data'

local PLAYER_SPACE  = 40    -- yalms: monsters this close to a real player are left alone ...
local WATCH_RANGE   = 30    -- ... unless that player stands this close to the bot (watching it)
local CAMP_SPACE    = 60    -- yalms: no camp this close to a real player
local CAMP_RADIUS   = 45    -- yalms: a bot hunts this far around its camp
local SCAN_EVERY    = 4     -- seconds between two looks for a monster
local HUNT_MINUTES  = { 30, 90 }
local REST_BELOW_HP = 55    -- %: rest after a fight below this
local REST_BELOW_MP = 40
local REST_UNTIL_HP = 95
local REST_UNTIL_MP = 90
local CURE_BELOW    = 50    -- %: a healer cures a party member (or itself) below this
local MELEE_STOP    = 1.5   -- yalms: a melee bot stops this far from the mob's centre
                            -- (2.5 left it outside real hit range on anything bigger
                            --  than a small mob, which showed up as missed swings)
local HOME_AFTER_DEATH = { 15, 40 } -- seconds dead before "return to Home Point"
local PULL_IN       = 12    -- yalms: a monster this close to the camp is "at camp" (the party takes it)
local SHOOT_RANGE   = 18    -- yalms: a ranged puller shoots from this far (closer than the game's limit, to be sure)
local SHOOT_TRIES   = 4     -- shots that do not land before it walks in and pulls by hand
local PULL_STALL    = 12    -- s: out to pull and no nearer for this long: no way there (2026-12-05)
local NO_WAY_MOVE   = 3     -- pulls in a row it could not get to: the party takes a camp elsewhere (2026-12-05)
local STUCK_PLACE   = 3     -- camps in a row it could not walk to: boxed in, put at a new camp (2026-12-05)
local PARTY_MIN_LVL = 10
local GR_AMMO_LOW   = 8     -- rounds: under this a puller hands the pull on (bots_gear.lua AMMO_LOW)
local PARTY_SPAN    = 3     -- levels: a bot party (no Level Sync) takes bots this close to the first one picked
-- (2026-12-09) PARTY_SPAN let
-- the members be 3 under and 3 over the first one: 6 apart (the 12:01 session: half the party kills by parties 4-7 levels
-- apart). Now its highest and lowest members are PARTY_SPREAD apart at most; after SPREAD_WAIT s of looking,
-- PARTY_SPREAD_WIDE (still better than Level Sync, which comes after SYNC_AFTER). (Fields of H: this file's main chunk
-- is at Lua's 200 locals.)
H.PARTY_SPREAD      = 3
H.PARTY_SPREAD_WIDE = 5
H.SPREAD_WAIT       = 90
local PARTY_CHECK   = 20    -- seconds between two "does anyone form a party?" checks
-- Level Sync (Phoenix rules: the levels in the party within 10 of each other, the target 10+, gear is not synced):
-- about this share of bot parties are formed that way, synced to their lowest member, as players did
local SYNC_AFTER    = 150   -- s of looking before a party uses Level Sync: after FILL_WAIT, when not even 3 within PARTY_SPAN came (2026-12-05: was a 30% draw)
local SYNC_SPAN     = 10
-- (2026-12-04) parties as in the era (2004-2007): past level 10 soloing grew slow, past 20 it was hardly worth it,
-- and from the 30s a full party was the way to level. A bot that wants exp looks for a party ("seeking"), this share of
-- the time from these levels; a Beastmaster (it soloed with its pets) much less. (2026-12-04: "I don't want them
-- to be idle for no reason") it never waits in town for one: it hunts alone or does its own things, and the party that
-- forms invites it from there, as players soloed with their seek flag up.
-- (2026-12-05: "keeping the encouraging parties of 6 most of the time after level 10 or 11": was 0.35 at 10-14, 0.65 at 15-19)
-- (2026-12-11) from 15 every bot that
-- wants exp seeks a party (a Beastmaster still seldom), and it does not hunt alone meanwhile (H.soloBlocked)
local PARTY_WANT    = { { 15, 1.0 }, { PARTY_MIN_LVL, 0.75 } }
local SOLO_JOBS     = { BST = 0.25 }
-- the fewest bots a party sets out with, by the first one's level (always a tank, a healer and a damage dealer)
-- (2026-12-05: "bots are encouraged to be a party of 6 members in priority, and only 5 and lower if no other bots
-- are available and that they don't wait forever") a party sets out with 6 when 6 of its level are free; after
-- FILL_WAIT of looking it starts with whoever is there (3 at least: a tank, a healer, a damage dealer), and takes in
-- free bots of its level between fights until it is 6 (H.tick, topUp)
local PARTY_FULL    = 6
local FILL_WAIT     = 2 * 60   -- seconds a bot seeks a party before a smaller one will do
local SEEK_GIVE_UP  = 30 * 60  -- ... after this it stops looking, until the next time it wants exp
-- (2026-12-04) a fallen bot in a party: how long it waits for a Raise when someone alive there can cast one, and
-- how long its run back from its Home Point to the party takes when nobody raised it (2026-12-04: 1-2 minutes at
-- first, but that kept the fallen standing in town, idle, far too long: half a minute to a minute now)
local RAISE_WAIT    = 180
local BACK_RUN      = { 30, 60 }
local RAISE_AGAIN   = 30     -- seconds before a healer tries again a Raise that was not taken
local TANK_JOBS     = { PLD = 1, NIN = 1, WAR = 2 } -- who tanks (lower first)
local HEAL_JOBS     = { WHM = 1, RDM = 2 }          -- who heals

-- where to hunt, by level and nation (0 San d'Oria, 1 Bastok, 2 Windurst)
local AREAS = {
    { 1, 7,   { [0] = { 100, 101 }, [1] = { 106, 107 }, [2] = { 115, 116 } } },        -- Ronfaure, Gustaberg, Sarutabaruta
    { 8, 15,  { [0] = { 102, 101 }, [1] = { 108, 107 }, [2] = { 117, 116 } } },        -- La Theine, Konschtat, Tahrongi
    { 13, 20, { [0] = { 103, 104 }, [1] = { 103, 108 }, [2] = { 103, 118 } } },        -- Valkurm, Jugner, Buburimu
    { 19, 28, { [0] = { 126, 104, 196 }, [1] = { 126, 173, 196 }, [2] = { 126, 118, 120 } } }, -- Qufim, Gusgen, Korroloka, Sauromugue
    { 27, 40, { [0] = { 197, 120, 200 }, [1] = { 197, 200, 173 }, [2] = { 197, 120, 200 } } }, -- Crawlers' Nest, Garlaige
    { 38, 55, { [0] = { 174, 151, 149 }, [1] = { 174, 213, 205 }, [2] = { 174, 151, 213 } } }, -- Kuftal, Oztroja, Onzozo
    { 50, 75, { [0] = { 153, 205, 195 }, [1] = { 153, 212, 205 }, [2] = { 153, 160, 128 } } }, -- Boyahda, Gustav, Den of Rancor
}
-- where bot parties go (any nation): the classic exp camps of the era, by the party's lowest member (its hunting level)
-- (2026-12-05: "level 10-20 is usually Valkurm dunes, and 20-28 is usually Qufim, and 28-37 Khazam zones in jungles,
-- and 37-42 garlaige citadel, and 42-50 crawler's nest") those stay the usual ones. (2026-12-05, later: "there are
-- other big zones with the same level monsters around ... 60% of the time Valkurm and 30% Buburimu, and 10% other areas
-- ... level 10-14 La Theine, Konschtat, Tahrongi for like 20% of the time ... 12-15 sometimes Maze of Shakhrami, 12-14
-- Meriphataud ... The goal is to make the world feel alive") so each band is a weighted draw: the classic camp most of
-- the time, the other camps of the era now and then. Camps from the era leveling guides and forums, each checked against data/zones/*/mobs.yaml for monsters of those levels.
-- { lowest level, highest level, zone id, weight }: every row whose levels hold the party's level takes part.
local PARTY_AREAS = {
    -- 10-14: Valkurm, Buburimu; the fields of the three nations; the first dungeons
    -- (2026-12-05: "Yes, lower Valkurm's share for level 10-12 parties": its roaming goblins Lv17-25 were the main
    -- killer of the Lv10-15 parties there) half the share at 12. (2026-12-05, 21:20: 64 bot deaths there for 86 kills, its
    -- hares and lizards Lv15-19: nothing a Lv10-11 party can pull, all that walks by kills it: Valkurm from Lv12)
    -- Valkurm from Lv12
    { 12, 12, 103, 25 }, { 13, 14, 103, 50 }, { 10, 14, 118, 25 }, -- Valkurm Dunes, Buburimu Peninsula
    { 10, 14, 102, 7 }, { 10, 14, 108, 7 }, { 10, 14, 117, 6 }, -- La Theine Plateau, Konschtat Highlands, Tahrongi Canyon
    { 12, 15, 198, 5 }, { 12, 14, 119, 5 },                -- Maze of Shakhrami, Meriphataud Mountains
    -- (2026-12-06, 16:05: Lv20 bats killed three bots of a Lv10 party in Ordelle's) Ordelle's from Lv12
    { 12, 14, 193, 4 }, { 11, 14, 192, 3 },                -- Ordelle's Caves, Inner Horutoto Ruins
    -- 15-19: Valkurm, Buburimu; Jugner, Pashhow, Meriphataud and the rest
    { 15, 19, 103, 45 }, { 15, 19, 118, 25 },
    { 15, 19, 104, 6 }, { 15, 19, 109, 6 }, { 15, 19, 119, 6 }, -- Jugner Forest, Pashhow Marshlands, Meriphataud
    -- (2026-12-06, 16:05: a Lv15 party wiped twice by Korroloka's aggressive Lv24-25 jellies; its Lv20 worms link with
    -- Lv24 ones) Korroloka from Lv18
    { 18, 19, 173, 4 }, { 17, 19, 120, 3 }, { 16, 19, 110, 3 }, -- Korroloka Tunnel, Sauromugue Champaign, Rolanberry
    { 15, 19, 198, 3 }, { 15, 19, 191, 2 }, { 15, 19, 147, 2 }, { 15, 19, 151, 2 }, -- Shakhrami, Dangruf, Beadeaux, Oztroja
    { 15, 19, 193, 4 }, { 15, 19, 192, 3 },                -- Ordelle's Caves, Inner Horutoto Ruins
    -- 20-27: Qufim
    { 20, 27, 126, 50 },                                   -- Qufim Island
    { 20, 27, 119, 8 }, { 20, 27, 120, 8 }, { 20, 27, 110, 6 }, { 20, 27, 166, 6 }, -- Meriphataud, Sauromugue, Rolanberry, Ranguemont
    { 20, 27, 184, 5 }, { 20, 27, 173, 5 }, { 20, 27, 198, 5 }, { 20, 27, 193, 4 }, -- Lower Delkfutt's, Korroloka, Shakhrami, Ordelle's
    { 20, 27, 121, 4 }, { 20, 27, 149, 3 }, { 20, 26, 142, 3 },   -- Zi'Tah, Davoi, Yughott Grotto
    -- 28-36: the jungles of Kazham
    { 28, 36, 123, 25 }, { 29, 36, 124, 25 },              -- Yuhtunga Jungle, Yhoator Jungle
    { 29, 36, 176, 8 }, { 28, 36, 111, 5 }, { 28, 36, 151, 4 }, { 28, 36, 105, 4 }, -- Sea Serpent Grotto, Beaucedine, Oztroja, Batallia
    { 28, 36, 4, 5 }, { 28, 36, 24, 4 }, { 28, 36, 25, 3 }, { 28, 36, 7, 4 },       -- Bibiki Bay, Lufaise, Misareaux, Attohwa
    { 28, 36, 114, 5 }, { 28, 36, 120, 4 }, { 28, 36, 11, 3 },    -- Eastern Altepa, Sauromugue, Oldton Movalpolos
    -- 37-41: Garlaige Citadel
    { 37, 41, 200, 45 },
    { 37, 41, 197, 15 }, { 37, 41, 124, 10 }, { 37, 41, 176, 8 }, { 37, 41, 125, 8 }, -- Crawlers' Nest, Yhoator, SSG, W. Altepa
    { 37, 41, 121, 6 }, { 37, 41, 204, 4 }, { 37, 41, 25, 4 },    -- Zi'Tah, Fei'Yin, Misareaux
    -- 42-49: Crawlers' Nest
    { 42, 49, 197, 45 },
    { 45, 49, 208, 10 }, { 42, 49, 125, 6 }, { 42, 49, 212, 6 }, { 42, 49, 200, 5 }, -- Quicksand, W. Altepa, Gustav, Garlaige
    { 42, 49, 112, 5 }, { 42, 48, 111, 5 }, { 42, 49, 124, 5 }, { 42, 49, 169, 4 }, -- Xarcabard, Beaucedine, Yhoator, Toraimarai
    { 42, 49, 24, 4 }, { 42, 49, 25, 3 },                  -- Lufaise, Misareaux
    -- 50-59: Kuftal, Sea Serpent Grotto
    { 54, 59, 174, 20 }, { 50, 59, 176, 15 },
    { 50, 59, 200, 5 }, { 50, 59, 197, 6 }, { 50, 59, 169, 4 }, -- Garlaige, Crawlers', Toraimarai
    { 52, 59, 5, 4 }, { 54, 59, 153, 6 }, { 54, 59, 205, 6 }, { 56, 59, 113, 4 },   -- Uleguerand, Boyahda, Ifrit's, Teriggan
    { 54, 59, 122, 3 }, { 56, 59, 51, 3 }, { 55, 59, 79, 3 },     -- Ro'Maeve, Wajaom, Caedarva
    -- 60-67: Boyahda Tree, Ifrit's Cauldron, Aydeewa
    { 60, 67, 153, 20 }, { 60, 67, 205, 15 }, { 60, 67, 68, 15 },
    { 60, 67, 113, 8 }, { 60, 67, 174, 8 }, { 60, 67, 79, 6 }, { 60, 67, 5, 6 }, -- Teriggan, Kuftal, Caedarva, Uleguerand
    { 60, 67, 7, 5 }, { 60, 67, 51, 5 }, { 60, 67, 52, 5 }, { 60, 67, 128, 5 },    -- Attohwa, Wajaom, Bhaflau, Valley of Sorrows
    { 60, 67, 169, 4 }, { 60, 67, 12, 4 },                 -- Toraimarai, Newton Movalpolos
    -- 68-75: Valley of Sorrows, Uleguerand, Den of Rancor, the Aht Urhgan wilds
    { 68, 72, 128, 12 }, { 68, 75, 5, 10 }, { 68, 75, 160, 10 },
    { 68, 75, 61, 8 }, { 68, 75, 52, 8 }, { 68, 75, 68, 8 }, { 68, 75, 79, 8 }, { 68, 75, 153, 8 }, -- Zhayolm, Bhaflau, Aydeewa, Caedarva, Boyahda
    { 68, 75, 54, 6 }, { 68, 75, 51, 6 }, { 68, 75, 113, 6 }, { 68, 75, 213, 5 }, { 68, 75, 174, 5 }, -- Arrapago, Wajaom, Teriggan, Onzozo, Kuftal
    { 68, 75, 65, 5 }, { 68, 75, 62, 4 }, { 68, 75, 4, 4 }, { 68, 75, 7, 4 }, { 68, 75, 122, 4 }, { 68, 75, 12, 4 }, -- Mamook, Halvung, Bibiki, Attohwa, Ro'Maeve, Newton
    -- (2026-12-05: "Those are fun places too. I want the bots to use them but at their leveling range monsters
    -- there") the dungeons: at the levels of this server's own monsters there, now and then
    { 10, 21, 190, 3 },   -- King Ranperre's Tomb
    { 24, 27, 123, 5 },   -- Yuhtunga Jungle (beside its 28-36 row)
    { 37, 51, 123, 4 },
    { 34, 36, 200, 5 },   -- Garlaige Citadel (beside its 37-59 rows)
    { 35, 67, 195, 4 },   -- The Eldieme Necropolis
    { 44, 67, 213, 4 },   -- Labyrinth of Onzozo (beside its 68-75 row)
    { 46, 68, 167, 4 },   -- Bostaunieux Oubliette
    { 39, 41, 212, 4 },   -- Gustav Tunnel (beside its 42-49 row)
    { 50, 52, 212, 4 }, { 59, 59, 212, 4 },
    { 62, 68, 212, 4 },
    { 70, 75, 212, 4 },
    { 60, 63, 200, 4 },
}
-- (2026-12-05: "If a zone becomes too full") a zone with parties camping in it already is drawn less: a main camp
-- (weight 25+) holds ZONE_FULL_BIG parties, any other ZONE_FULL_SMALL; full: left out while the band has room (see partyArea)
-- (2026-12-11) 10 and 4 as before; the parties spread inside the zone instead (findCamp: H.roomyPick)
local ZONE_FULL_BIG, ZONE_FULL_SMALL = 10, 4

local HOME_NATION = { [230] = 0, [231] = 0, [232] = 0, [100] = 0, [101] = 0, [102] = 0, [234] = 1, [235] = 1, [236] = 1, [106] = 1, [107] = 1, [108] = 1,
                      [238] = 2, [239] = 2, [240] = 2, [241] = 2, [115] = 2, [116] = 2, [117] = 2 }

local JOB_NAMES = { 'WAR', 'MNK', 'WHM', 'BLM', 'RDM', 'THF', 'PLD', 'DRK', 'BST', 'BRD', 'RNG', 'SAM', 'NIN', 'DRG', 'SMN', 'BLU', 'COR', 'PUP' }
local HEALERS = { WHM = true, RDM = true }
local NUKERS = { BLM = true, RDM = true }
-- the job's starting weapon (xi.player.charCreate gives it but does not equip it)
local START_WEAPON = { WAR = 'ONION_SWORD', WHM = 'ONION_ROD', BLM = 'ONION_STAFF', RDM = 'ONION_DAGGER', THF = 'ONION_KNIFE' }
-- weapon skill ids by weapon type: skill type 1-12 (hand-to-hand ... staff) use ids (type-1)*16 + 1..16
local function wsFitsWeapon(wsId, skillType)
    if not skillType or skillType < 1 or skillType > 12 then
        return false
    end

    local lo = (skillType - 1) * 16
    return wsId >= lo and wsId <= lo + 15
end

local NUKES = { 'thunder', 'blizzard', 'fire', 'aero', 'water', 'stone' }   -- best first
local CURES = { 'cure_iv', 'cure_iii', 'cure_ii', 'cure' }

-- (2026-12-05: "they know when to pull while looking at the monster if it will chain or aggro") what the bots
-- see of the monsters: links and aggro by the server's own rules (bots_senses.lua). Without it they hunt as before.
local sensesOk, senses = pcall(require, 'modules/custom/lua/bots_senses')
if not sensesOk or type(senses) ~= 'table' then
    print('[bots] bots_senses.lua could not be loaded (bots pull without looking for links): ' .. tostring(senses))
    senses = nil
end

-- (2026-12-05, stage 3) adds are put to sleep (bots_sleep.lua). Without it they are fought as before.
local sleepOk, sleeper = pcall(require, 'modules/custom/lua/bots_sleep')
if not sleepOk or type(sleeper) ~= 'table' then
    print('[bots] bots_sleep.lua could not be loaded (adds are not slept): ' .. tostring(sleeper))
    sleeper = nil
end

-- (2026-12-05, stage 4) skillchains, magic bursts, 2-hours (bots_chain.lua). Without it: weapon skills at 1000 TP.
local chainOk, chain = pcall(require, 'modules/custom/lua/bots_chain')
if not chainOk or type(chain) ~= 'table' then
    print('[bots] bots_chain.lua could not be loaded (no skillchains): ' .. tostring(chain))
    chain = nil
end

local PULL_LOOKS = 8       -- nearest candidates looked at for links / adds per scan (the rest wait for the next)
local RISKY_KEEP = 20        -- seconds a monster that would link or bring adds is passed over before a new look

local data
local state                  -- the brains' state table from bots.lua ([bot id] = st)
local mobCache = {}          -- [zone id] = { at = os.time(), list = mobs }
local claimed = {}           -- [mob id] = bot id that went for it (so two bots do not run at the same monster)
local nextPartyCheck = 0

local function rnd(a, b)
    return math.random(a, b)
end

local function now()
    return os.time()
end

-- (2026-12-05, 16:56-17:12: a bot sat down and stood up 49 times in 2 minutes, four others the same) a damage-over-time
-- effect (a monster's Poison, Dia, Bio ...) wakes a resting character at each tick, so a bot under one sat, was woken,
-- sat again every 3 s. As a player does, it does not sit while one is on it: it waits it out standing. (BotHeal is
-- wrapped once for every caller.)
-- (2026-12-05, 17:53: a bot still sat 9 times under poison: at server start this file loads before bots.cpp registers
-- BotHeal, so there was nothing to wrap; it is wrapped again from H.tick, once BotHeal is there)
local DOT_NAMES = { 'POISON', 'BIO', 'DIA', 'BURN', 'FROST', 'CHOKE', 'RASP', 'SHOCK', 'DROWN', 'HELIX' }
local function guardHeal()
    if type(BotHeal) ~= 'function' or rawget(_G, 'BotHealRaw') then
        return
    end

    BotHealRaw = BotHeal
    BotHeal = function(id, on, ...)
        if on and xi and xi.effect then
            local ok, dot = pcall(function()
                local p = GetPlayerByID(id)
                if not p then
                    return false
                end

                for _, n in ipairs(DOT_NAMES) do
                    if xi.effect[n] and p:hasStatusEffect(xi.effect[n]) then
                        return true
                    end
                end

                return false
            end)
            if ok and dot then
                return false
            end
        end

        return BotHealRaw(id, on, ...)
    end
end

guardHeal()

local function d2(a, b)
    return (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2
end

local function pick(list)
    return list[rnd(1, #list)]
end

local function gameData()
    if data == nil then
        local ok, d = pcall(require, DATA_PATH)
        data = (ok and type(d) == 'table') and d or {}
        data.spells, data.ws = data.spells or {}, data.ws or {}
        -- (2026-12-04) Raise, which crowds_data.lua does not list: learnt like the other spells (prepare)
        data.spells.raise = data.spells.raise or { 12, { WHM = 25, RDM = 35 } }
        data.spells.raise_ii = data.spells.raise_ii or { 13, { WHM = 56 } }
        data.spells.raise_iii = data.spells.raise_iii or { 140, { WHM = 70 } }
        -- (2026-12-05, stage 3) the area sleeps, for adds (bots_sleep.lua; Sleep, Sleep II, Foe Lullaby are listed)
        data.spells.sleepga = data.spells.sleepga or { 273, { BLM = 31 } }
        data.spells.sleepga_ii = data.spells.sleepga_ii or { 274, { BLM = 56 } }
        data.spells.horde_lullaby = data.spells.horde_lullaby or { 376, { BRD = 25 } }
        -- (2026-12-05: "Also add that whitemage casts poisona if the bot is poisoned")
        data.spells.poisona = data.spells.poisona or { 14, { WHM = 6 } }
    end

    return data
end

-- (2026-12-05: "the bots wait for the server to be online for at least 5 minutes before starting the sequence of
-- getting into parties because when I start the servers, not enough bots are loaded in. In the meantime, they can check
-- the shops, craft, mining, logging, fishing") WARMUP s after the server came up (this file loaded; kept across a
-- reload of the file) no party forms or tops up, no bot looks for one or sets out to level (bots.lua); a player's
-- "!bots hunt" still works at once
local WARMUP = 300
BotsServerUp = rawget(_G, 'BotsServerUp') or os.time()
function H.warmingUp()
    return os.time() - BotsServerUp < WARMUP
end

function H.setup(brainState)
    state = brainState
end

-----------------------------------
-- (2026-12-03, DelicateCode) a market errand: a bag full in the middle of a hunt
-- Its hunt is not over: it goes to the auction house (bots_craft.lua sells until it has room again), then back to
-- the same camp, with the time it had left when it went (the timer waits for it).
-- (2026-12-05) only a bot hunting ALONE does this. A bot in a party stays with it, full bag or not (the others
-- would stand and wait): it sells once the party is over (bots_craft.lua C.choose: a full bag goes to market first).
-- Gathering and fishing stop on a full bag the same way (bots_craft.lua).
-- Once per hunt (no back and forth), only with something to sell, never in a fight or on a quest hunt.
-----------------------------------
local ERRAND_CHECK = 5 * 60 -- seconds between two looks at its bag while hunting (a full bag waits at most this long)
local craftMod          -- bots_craft.lua (the market)

function H.setCraft(c)
    craftMod = c
end

local function wantsErrand(bot, st, h, t)
    if h.errandDone or st.quest or not craftMod or not craftMod.start or not craftMod.hasSellables then
        return false
    end

    -- its bag is looked at once every ERRAND_CHECK (in between: only this time comparison); a look that falls in a fight
    -- waits for the end of that fight, not for the next ERRAND_CHECK
    if t < (h.bagCheckAt or 0) or h.phase == 'fight' or bot:isEngaged() then
        return false
    end

    h.bagCheckAt = t + ERRAND_CHECK
    if bot:getFreeSlotsCount() > 0 then
        return false
    end
    -- a real player in its party (a bot party that asked you along): it stays, full bag or not - nobody walks out on you
    for _, m in pairs(bot:getParty() or {}) do
        if m:getObjType() == xi.objType.PC and not BotIsBot(m:getID()) then
            return false
        end
    end

    local ok, has = pcall(craftMod.hasSellables, bot)
    return ok and has == true
end

-- forward: H.resume (below) is used here when no market can be reached
local function startErrand(bot, st, h, role, leaderId)
    local t = now()
    if h.target and claimed then
        claimed[h.target] = nil
    end

    h.target, h.attacking, h.phase, h.errandDone = nil, nil, 'find', true
    st.errand = { role = role, leaderId = leaderId, remaining = math.max(0, h.untilT - t), h = h }
    st.hunt = nil
    BotStop(bot:getID())
    BotHeal(bot:getID(), false)
    print(string.format('[bots] %s has a full bag: off to the auction house, then back to its hunt (%s, %d min left)', bot:getName(),
        role == 'solo' and 'alone' or 'its party', math.floor(st.errand.remaining / 60)))
    local ok, r = pcall(craftMod.start, bot, st, 'market')
    if ok and r == 'zoning' then
        return 'zoning'
    elseif ok and r then
        return nil
    end

    return H.resume(bot, st) -- (no auction house it can reach: straight back)
end

local function jobOf(bot)
    return JOB_NAMES[bot:getMainJob()] or 'WAR'
end

local function isBot(e)
    return e and BotIsBot(e:getID())
end

local function realPlayersIn(zone)
    local out = {}
    for _, p in ipairs(zone:getPlayers()) do
        if not isBot(p) then
            out[#out + 1] = p
        end
    end

    return out
end

local function mobsOf(zone)
    local zid = zone:getID()
    local c = mobCache[zid]
    if not c or now() - c.at >= 3 then
        c = { at = now(), list = zone:getMobs() }
        mobCache[zid] = c
    end

    return c.list
end

-- (2026-12-05, the 13:10 session: a dozen parties in Valkurm Dunes announced pull after pull for 15 minutes and never
-- touched a monster) in a zone where a real player is, the server walks bots by its strict rule (bots.cpp planPath): a
-- bot more than 0.75 yalm beside the walking map, or 1.5 above or below it, gets no way at all and waits for good; so
-- does a monster that far off it (one that flies). The camp was the spot 12-22 yalms from a monster, at the monster's
-- height, and the members came to its side (+1, +1), unchecked: on the dunes that is often off the ground.
-- groundPoint: the walking map's spot right there (nil: none near, or only another floor / a cave below).
local function groundPoint(zone, p)
    if not zone or not p then
        return nil
    end

    local ok, q = pcall(function()
        return zone:findClosestNavPoint({ x = p.x, y = p.y or 0, z = p.z })
    end)
    if not ok or type(q) ~= 'table' or type(q.x) ~= 'number' then
        return nil
    end

    if (q.x - p.x) ^ 2 + (q.z - p.z) ^ 2 > 8 * 8 or math.abs((q.y or 0) - (p.y or 0)) > 10 then
        return nil
    end

    return q
end

H.groundPoint = groundPoint

-- is the spot on the walking map as the strict rule wants it (a little inside its limits)? true when unknown
local function onWalkingMap(zone, p, up)
    local q = groundPoint(zone, p)
    if not q then
        return zone == nil or type(zone.findClosestNavPoint) ~= 'function' -- (no answer from the server: as before)
    end

    return (q.x - p.x) ^ 2 + (q.z - p.z) ^ 2 <= 0.6 * 0.6 and math.abs(q.y - (p.y or 0)) <= (up or 1.3)
end

H.onWalkingMap = onWalkingMap

-- a spot put on the ground (for a teleport): the walking map's spot there, else the spot itself
local function grounded(zone, p)
    local q = groundPoint(zone, p)
    return q and { x = q.x, y = q.y, z = q.z } or p
end

-- (2026-12-06, the 13:20 session: a real player in Valkurm Dunes, four members stood 45 s twice on a 21-yalm walk to their camp,
-- then were put there; a puller "came 0 nearer" twice) with a real player in the zone the strict walk (bots.cpp
-- planPath) also refuses a GOAL more than 0.75 yalm beside the walking map or 2.0 above / below it, and our goals (camp
-- slots, the points of a way around monsters, a spot beside a monster) were sent at whatever height they had. Every walk
-- of a hunting bot goes through here: in a zone with a real player, the goal is put on the walking map first (elsewhere
-- the server's own walk does that). Real players per zone are looked up once a second.
H.playerSeen = {}
function H.playerHere(zone)
    local zid = zone:getID()
    local c = H.playerSeen[zid]
    local t = now()
    if not c or c.at ~= t then
        c = { at = t, yes = #realPlayersIn(zone) > 0 }
        H.playerSeen[zid] = c
    end

    return c.yes
end

function H.moveTo(id, x, y, z)
    local bot = GetPlayerByID(id)
    local zone = bot and bot:getZone()
    if zone then
        local okP, here = pcall(H.playerHere, zone)
        if okP and here then
            local q = groundPoint(zone, { x = x, y = y, z = z })
            if q then
                x, y, z = q.x, q.y, q.z
            end
        end
    end

    return BotMoveTo(id, x, y, z)
end

-- (2026-12-06) a walk that has not come nearer for a few seconds, in a zone with a real player: the bot is put on the
-- walking map under it once (the strict walk refuses to start more than 0.75 yalm beside it), and its next turn sends
-- the walk again. True when it was moved.
function H.nudge(bot, why)
    local zone = bot:getZone()
    if not zone or not H.playerHere(zone) then
        return false
    end

    local p = bot:getPos()
    local q = groundPoint(zone, p)
    if not q or ((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2 <= 0.1 * 0.1 and math.abs(q.y - p.y) <= 0.3) then
        return false
    end

    local ok = pcall(function()
        bot:setPos(q.x, q.y, q.z, p.rot or 0)
    end)
    if ok then
        print(string.format('[bots] %s stalls on its walk (%s): put on the walking map, on its way again', bot:getName(), why))
    end

    return ok
end

-- a hunting bot standing still just off the walking map (the walls guard, nav_guard.lua, lets 1.5 yalm beside it and
-- 2.5 above or below it pass; the strict walk does not) is put on the ground under it. One look per GROUND_EVERY s
-- while it stands still (a walking bot is on the map); nothing when the server cannot tell.
local GROUND_EVERY = 5
local function onGround(bot, h, t)
    if t < (h.groundAt or 0) or (BotIsMoving and BotIsMoving(bot:getID())) then
        return
    end

    h.groundAt = t + GROUND_EVERY
    local zone = bot:getZone()
    local p = bot:getPos()
    local q = groundPoint(zone, p)
    -- (2026-12-06, 16:05: 942 in 2 hours, a quarter of them 1.3-1.5 above or below, which the strict walk takes) 1.5
    if not q or ((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2 <= 0.6 * 0.6 and math.abs(q.y - p.y) <= 1.5) then
        return
    end

    local ok = pcall(function()
        bot:setPos(q.x, q.y, q.z, p.rot or 0)
    end)
    if ok then
        h.grounded = (h.grounded or 0) + 1
        print(string.format('[bots] %s stood off the walking map (%.1f yalms beside it, %.1f above / below): put back on the ground',
            bot:getName(), math.sqrt((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2), math.abs(q.y - p.y)))
    end
end

H.onGround = onGround

local function isEnemy(mob)
    local ok, a = pcall(function()
        return mob:getAllegiance()
    end)
    return ok and a == ((xi.allegiance and xi.allegiance.MOB) or 0)
end

-- a monster this bot (or its party) may take
local function freeMob(mob, bot, players, partyIds)
    if not isEnemy(mob) or not mob:isAlive() then
        return false
    end

    local ok, busy = pcall(function()
        -- (2026-11-26, Art-Machine) the monsters that grow into an NM when left alone (custom/late/grow_nms.lua) are
        -- left alone by bots: a fight begins the monster's count again, and Vilma never came
        return mob:isNM() or mob:isEngaged() or mob:getTarget() ~= nil or
            (xi.growNm ~= nil and xi.growNm.leave ~= nil and xi.growNm.leave[mob:getID()] == true)
    end)
    if not ok or busy then
        return false
    end

    local owner = claimed[mob:getID()]
    if owner and not (partyIds and partyIds[owner]) and owner ~= bot:getID() then
        local e = GetPlayerByID(owner)
        if e and e:isAlive() then
            return false
        end
    end

    local mp, bp = mob:getPos(), bot:getPos()
    for _, p in ipairs(players) do
        local pp = p:getPos()
        if d2(pp, mp) <= PLAYER_SPACE * PLAYER_SPACE and d2(pp, bp) > WATCH_RANGE * WATCH_RANGE then
            return false
        end
    end

    return true
end

-----------------------------------
-- spells, weapon, weapon skills
-----------------------------------
-- learns its job's spells up to its level (as if it bought the scrolls) and equips its weapon
local function prepare(bot)
    local job, lvl = jobOf(bot), bot:getMainLvl()
    -- (2026-12-04) out to fight: the fishing rod comes off, and a pulling job puts on its bow / throwing items
    -- (bought if it has none: bots_gear.lua)
    local okG, gearMod = pcall(require, 'modules/custom/lua/bots_gear')
    if okG and type(gearMod) == 'table' and gearMod.offRod then
        gearMod.offRod(bot)
        pcall(gearMod.pullKit, bot)
    end

    for _, s in pairs(gameData().spells) do
        local need = s[2] and s[2][job]
        -- (spells from scrolls on: 18+ only bought as scrolls, bots_party.lua)
        local scrolls = xi.bots and xi.bots.scrollsOn and xi.bots.scrollsOn(bot)
        if need and need <= lvl and (need < 18 or not scrolls) and not bot:hasSpell(s[1]) then
            pcall(function()
                bot:addSpell(s[1], { silentLog = true })
            end)
        end
    end

    local weapon = START_WEAPON[job]
    if weapon and xi.item and xi.item[weapon] and xi.slot and bot:getEquipID(xi.slot.MAIN) == 0 then
        pcall(function()
            bot:equipItem(xi.item[weapon])
        end)
    end
end

local function bestSpell(bot, names)
    local job, lvl = jobOf(bot), bot:getMainLvl()
    for _, name in ipairs(names) do
        local s = gameData().spells[name]
        if s and s[2][job] and s[2][job] <= lvl and bot:hasSpell(s[1]) then
            return s[1]
        end
    end

    return nil
end

-- the weapon skills it can use now with its weapon (ids, lowest level first)
local function weaponSkills(bot)
    local skillType = xi.slot and bot:getWeaponSkillType(xi.slot.MAIN) or nil
    if skillType == 0 then
        skillType = 1 -- no weapon: hand-to-hand
    end

    local out = {}
    for _, w in ipairs(gameData().ws[jobOf(bot)] or {}) do
        if w[1] <= bot:getMainLvl() and wsFitsWeapon(w[2], skillType) then
            out[#out + 1] = w[2]
        end
    end

    return out
end

local function weaponSkill(bot, h)
    if bot:getTP() < 1000 or now() < (h.wsWait or 0) then
        return nil
    end

    local list = weaponSkills(bot)
    return list[#list]
end

-----------------------------------
-- choosing where to hunt
-----------------------------------
local function nationOf(bot)
    local ok, n = pcall(function()
        return bot:getNation()
    end)
    return (ok and n) or HOME_NATION[bot:getZoneID()] or 0
end

-- monster levels a bot hunts: alone "easy prey" to "decent challenge"; a party of 3+ "even match" to "tough";
-- (2026-12-04) a party of 5-6 (a number: its size) from level 30 up to "very tough", the monsters full parties
-- chained in the era. (Below 30 too, at first: in one evening the level 10-14 parties of 5-6 in Valkurm Dunes met
-- monsters 5 levels up, and 133 bots fell 209 times in 35 minutes. Low parties stay at "tough".)
-- (2026-12-05: "I'm tired of seeing dead bots because they're 3 fighting a monster higher than what they can
-- take ... prioritize 6 members when going to level up on VT or INC monsters") how tough, by the party's size, as the
-- game's /check says it to its weakest member (EMobDifficulty: 3 decent challenge, 4 even match, 5 tough,
-- 6 very tough, 7 incredibly tough):
local CHECK_FLOOR   = 3 -- a party never hunts easier than "decent challenge" (little exp)
-- (2026-12-05, after the 13:10 session: level 10 parties of six went for Lv16-20 Snippers and were wiped by them
-- and the goblins around) "a group of 6 party members can tackle up to 5 or 6 levels over their lowest party members,
-- a group of 5, 4 or 5 levels over, a group of 4, 3-4 levels over", and "focusing on the lowest level monsters first".
-- So: never more than LEVEL_CAP levels over the weakest member, never easier than decent challenge (its /check), and
-- among those the lowest monsters first, then the nearest. (Was: very tough / incredibly tough first for six.)
local LEVEL_CAP = { [6] = 6, [5] = 5, [4] = 4, [3] = 2 }
-- (2026-12-09) the server gives a party its exp by its HIGHEST member's level
-- (charutils DistributeExperiencePoints: a monster "too weak" to that member gives nobody exp), and the 12:01 session's
-- parties took 66% of their kills under their highest member's level. So a party of 3+ (no Level Sync) takes:
--  * exp: decent challenge or harder to its HIGHEST member (CHECK_FLOOR, its /check);
--  * safety: at most GUARD_CAP over its GUARD, the lower of its tank and its healer (they take the hits and the hate),
--    and at most LOW_CAP over its weakest member (it stays back). LEVEL_CAP over the weakest member was the rule before.
-- (2026-12-09, the 14:44 session, with the guard +6 / weakest +8 of the first try: 20.7 kills and 12.2 deaths an hour per
-- party, was 27.2 and 7.7; bot deaths per 10 pulls 1-5 up to the guard +2, 9.7 at +3, 12.5 at +4, 19.3 at +5, and 14-23
-- at the weakest +5 and over; Warrior tanks 67% of the party deaths) for six: guard +3, weakest +5.
-- A party so spread out that nothing fits both (its cap under its highest member's level - 2): the weakest member's
-- /check again, as before (`relax`).
H.GUARD_CAP = { [6] = 3, [5] = 2, [4] = 1, [3] = 0 } -- (fields: the main chunk is at 200 locals)
H.LOW_CAP   = { [6] = 5, [5] = 4, [4] = 3, [3] = 2 }
local function levelRange(lvl, party, pl)
    if party then
        local n = math.max(3, math.min(6, type(party) == 'number' and party or 3))
        if pl then
            return math.max(1, lvl - 3), pl.cap
        end

        return math.max(1, lvl - 3), lvl + LEVEL_CAP[n]
    end

    return math.max(1, lvl - (lvl <= 10 and 3 or 5)), lvl + (lvl <= 5 and 1 or 0)
end

H.levelRange = levelRange

-- (2026-12-11) a pull that would link ONE more monster: taken now and then (LINK_CHANCE a look, once per LINK_EVERY s at
-- most) by a party of LINK_SIZE+ whose members all stand at LINK_HP+ HP, a healer with LINK_MP+ MP, when the monster
-- that would come along is one it would pull anyway (fits). Two or more links, adds from elsewhere, no way: never.
H.LINK_CHANCE, H.LINK_EVERY, H.LINK_SIZE, H.LINK_HP, H.LINK_MP = 0.15, 600, 5, 85, 60
-- (2026-12-16, the 18:09 session: parties gave a camp up 480 times because every pull there would link - Yagudo,
-- sheep, bats, goblins - and moved camp every 7 minutes, 61% of camps after 2 pulls or fewer
-- to "a full, healthy party pulls a monster that brings one more of the same kind, if that one is its level or
-- lower") a link at or under the party's highest level: taken every time, once per LINK_EVERY_EASY s at most (the
-- party fights two, rests, pulls again), as the era's parties did; a stronger link: the old chance above.
H.LINK_EVERY_EASY = 120
H.NEW_CAMP_WAIT, H.RISKY_WATCH = 300, 300
function H.takesChance(bot, h, party, link, t, fits)
    if #party < H.LINK_SIZE or not fits(link) then
        return false
    end

    local healer, high = false, 0
    for _, m in ipairs(party) do
        if not m:isAlive() or m:getHPP() < H.LINK_HP then
            return false
        end

        if HEAL_JOBS[jobOf(m)] and m:getMPP() >= H.LINK_MP then
            healer = true
        end

        high = math.max(high, m:getMainLvl() or 0)
    end

    local okL, ll = pcall(function()
        return link:getMainLvl()
    end)
    local easy = okL and type(ll) == 'number' and ll <= high
    if not healer or t - (h.chanceAt or -1e9) < (easy and H.LINK_EVERY_EASY or H.LINK_EVERY) then
        return false
    end

    if not easy and math.random() >= H.LINK_CHANCE then
        return false
    end

    h.chanceAt = t
    return true
end

-- (2026-12-11) a bot alone (or two) takes what its own /check calls
-- "decent challenge" at most (was: up to its own level, "even match", one over under Lv6: the 13:40 and 15:22 sessions'
-- Lv1-4 bots alone died 3-3.6 times an hour, 80 of 88 to a monster one level over them, a third Black Mages); a job that
-- does not melee (WHM, BLM, BRD, SMN) "easy prey" at most from Lv5. Never "too weak" (no exp). The fit: the toughest
-- allowed first (decent challenge, then easy prey, ...), the nearest among them.
-- /check (EMobDifficulty): 0 too weak, 1 incredibly easy prey, 2 easy prey, 3 decent challenge, 4 even match, 5 tough
H.SOLO_CHECK = 3
H.SOLO_CHECK_WEAK = 2
H.SOLO_WEAK_JOBS = { [3] = true, [4] = true, [10] = true, [15] = true }
-- (2026-12-11 evening session: 60 of 464 hunts alone were Lv15+ bots on a quest errand, which the party rule above does
-- not stop; 9 of them died) from SOLO_STOP (not a Beastmaster): "easy prey" at most, a job that does not melee
-- "incredibly easy prey"
function H.soloCheckCap(bot)
    local lvl, job = bot:getMainLvl(), bot:getMainJob()
    local weak = H.SOLO_WEAK_JOBS[job] and lvl >= 5
    if lvl >= H.SOLO_STOP and job ~= 9 then
        return weak and 1 or H.SOLO_CHECK_WEAK
    end

    return weak and H.SOLO_CHECK_WEAK or H.SOLO_CHECK
end

function H.soloFit(bot, mob)
    local ok, c = pcall(function()
        return bot:checkDifficulty(mob)
    end)
    if not ok or type(c) ~= 'number' then
        return 0 -- (cannot tell: as before, its level window)
    end

    local cap = H.soloCheckCap(bot)
    if c < 1 or c > cap then
        return nil
    end

    return cap - c
end

-- (2026-12-11) the evening session: 43 of 97 bots that died alone were gatherers, Lv15-20
-- miners among Lv25 bats. A gathering point is unsafe for a bot of `lvl` alone when an aggressive monster that would
-- attack it (not "too weak" for it) can reach it: where it stands now, or where it spawns (a dead one comes back while
-- the bot is there; roamers wander NODE_ROAM yalms from their spawn), within its notice range. Unsafe: one of them at
-- the bot's level or over (even match and up), or NODE_GANG of them within NODE_GANG_UNDER levels under it (gangs:
-- three Lv14 Quadav killed Lv17 miners). Returns nil (safe) or the reason ('Seeker_Bats Lv25').
-- (2026-12-12, the 15:58 session: Bogy Lv28-29, a night ghost, killed 27 bots at the camps of Lv17-22 parties that
-- chose them in the day; a hunt lasts 30-90 min, more than a Vana'diel day) the monsters that spawn only at night or in the evening (bots_night_data.lua, from the zone files:
-- where they spawn, their levels). They count from NIGHT_AHEAD Vana'diel hours before their time (2.4 min each): the
-- camp choice leaves their spots out, the camp watch moves a party away before they come, a gatherer leaves its point.
-- NIGHT_NEAR: their spawn area's middle to the spot (they roam their area, and notice from there).
H.NIGHT_AHEAD = 2
H.NIGHT_NEAR = 80
function H.nightNow(ahead)
    local ok, hour = pcall(VanadielHour)
    if not ok or type(hour) ~= 'number' then
        return { at_night = false, at_evening = false }
    end

    local a = ahead or H.NIGHT_AHEAD
    local function within(from, to) -- [from, to) around midnight, from `a` hours earlier
        local h = (hour + a) % 24
        return hour >= from - a or hour < to or h >= from or h < to
    end

    return { at_night = within(20, 4), at_evening = within(18, 6) }
end

-- the night / evening monsters of `zoneId` up now (or within NIGHT_AHEAD) of level `minLvl` and over: { {x, z, lo, hi, name, when} }
function H.nightStrong(zoneId, minLvl, time)
    if H.nightData == nil then
        local ok, d = pcall(require, 'modules/custom/lua/bots_night_data')
        H.nightData = (ok and type(d) == 'table') and d or false
    end

    local out = {}
    local list = H.nightData and H.nightData[zoneId]
    if not list then
        return out
    end

    time = time or H.nightNow()
    for _, n in ipairs(list) do
        if time[n[6]] and n[4] >= minLvl then
            out[#out + 1] = n
        end
    end

    return out
end

-- one of them near `pos` (nil: none): 'Bogy Lv28-29 (at night)'
function H.nightRisk(zoneId, pos, minLvl, time)
    for _, n in ipairs(H.nightStrong(zoneId, minLvl, time)) do
        if (n[1] - pos.x) ^ 2 + (n[2] - pos.z) ^ 2 <= H.NIGHT_NEAR * H.NIGHT_NEAR then
            return string.format('%s Lv%d-%d (%s)', n[5], n[3], n[4], n[6] == 'at_night' and 'at night' or 'in the evening')
        end
    end

    return nil
end

H.NODE_ROAM = 15
H.NODE_GANG = 3
H.NODE_GANG_UNDER = 3
-- (2026-12-12, the 15:58 session: a Lv13 Black Mage digging in Tahrongi fought off a goblin with two Fire spells; 30 s
-- later a Lv19 Poltergeist, an evil weapon that notices by hearing AND by spells, came from far off its spawn area and
-- killed it) opts.caster: a bot that fights back with spells, so monsters that notice spells count
-- with their magic range too (MAGIC_RANGE, 20 by default); opts.watch (the half-minute watch at its point): a monster up
-- and about counts from NODE_WATCH yalms beyond its notice range (roamers wander in from afar).
H.NODE_WATCH = 30
H.DETECT_MAGIC = 0x20
function H.nodeRisk(zone, pos, lvl, opts)
    opts = opts or {}
    if not senses or not zone or not pos then
        return nil
    end

    local okN, night = pcall(function()
        return H.nightRisk(zone:getID(), pos, lvl)
    end)
    if okN and night then
        return night
    end

    local okM, mobs = pcall(mobsOf, zone)
    if not okM or type(mobs) ~= 'table' then
        return nil
    end

    -- (2026-12-12, the 17:32 session: two White Mages alone, Lv20-21, killed by Lv18-19 Poltergeists at their points)
    -- opts.cap with opts.bot: a weak job alone (H.SOLO_WEAK_JOBS) counts any of
    -- them tougher than that /check (H.SOLO_CHECK_WEAK: "easy prey") as unsafe, the rule it hunts alone by
    local tough = nil
    local gang, worst, worstLvl = 0, nil, -1
    for _, m in ipairs(mobs) do
        local okR, near, ml = pcall(function()
            if not isEnemy(m) then
                return false
            end

            local info = senses.info(m)
            local r = senses.noticeRange(info)
            if opts.caster and info and info.aggressive and not info.noAggro and bit.band(info.detects or 0, H.DETECT_MAGIC) ~= 0 then
                r = math.max(r, info.magic or 20)
            end

            local gap = (lvl <= 20 and 4) or (lvl <= 40 and 6) or 8 -- ("too weak": it leaves the bot alone, as bots_senses.lua)
            if r <= 0 or m:getMainLvl() <= lvl - gap then
                return false
            end

            local close = false
            if m:isAlive() then
                local r2 = (r + (opts.watch and H.NODE_WATCH or 5)) ^ 2
                close = d2(m:getPos(), pos) <= r2
            end

            if not close then
                local sp = m:getSpawnPos()
                local r2 = (r + H.NODE_ROAM) ^ 2
                close = type(sp) == 'table' and sp.x ~= nil and d2(sp, pos) <= r2
            end

            return close, m:getMainLvl()
        end)
        if okR and near and type(ml) == 'number' then
            if opts.cap and opts.bot and not tough then
                local okC, c = pcall(function()
                    return opts.bot:checkDifficulty(m)
                end)
                if not okC or type(c) ~= 'number' then
                    c = (ml >= lvl - 3) and 3 or 2 -- (cannot tell: "decent challenge" from 3 levels under it)
                end

                if c > opts.cap then
                    tough = { m, ml }
                end
            end

            if ml >= lvl - H.NODE_GANG_UNDER then
                gang = gang + 1
            end

            if ml > worstLvl then
                worst, worstLvl = m, ml
            end
        end
    end

    if worst and (worstLvl >= lvl or gang >= H.NODE_GANG) then
        local okN, name = pcall(function()
            return worst:getName()
        end)
        return string.format('%s Lv%d%s', okN and name or '?', worstLvl, gang >= H.NODE_GANG and string.format(', %d aggressive ones near', gang) or '')
    end

    if tough then
        local okN, name = pcall(function()
            return tough[1]:getName()
        end)
        return string.format('%s Lv%d, too tough for its job alone', okN and name or '?', tough[2])
    end

    return nil
end

-- (2026-12-11) from SOLO_STOP a bot seeking a party does not hunt alone meanwhile: it crafts, gathers, fishes, sells
-- or stays in town (a party can take it from any of those, freeForParty) - a Beastmaster still hunts alone
H.SOLO_STOP = 15
function H.soloBlocked(bot, st)
    return st ~= nil and st.seek ~= nil and bot:getMainLvl() >= H.SOLO_STOP and bot:getMainJob() ~= 9
end

-- (2026-12-17) a bot that waits for a party (H.soloBlocked) or finds no room for one (H.noRoom) may go farming instead,
-- as players did while they looked for a group: alone, on easy prey under its level (H.soloCheckCap), for the drops and
-- the gil they sell for, FARM_MINUTES at most. A party that forms still takes a bot that seeks one from its farm.
H.FARM_CHANCE, H.FARM_MINUTES = 0.4, { 20, 40 }
function H.farmPick(bot)
    return bot:getMainLvl() >= PARTY_MIN_LVL and math.random() < H.FARM_CHANCE
end

function H.farm(bot, st)
    print(string.format('[bots] %s (Lv%d %s) goes farming: easy prey alone for drops and gil, until a party wants it',
        bot:getName(), bot:getMainLvl(), jobOf(bot)))
    local zoning = H.start(bot, st, rnd(H.FARM_MINUTES[1], H.FARM_MINUTES[2]))
    if st.hunt then
        st.hunt.farm = true
    end

    return zoning
end

-- how well a monster fits a party of `size` (`lvl`: its lowest member's level): nil too tough or too easy, else its
-- levels over the weakest member (lower first: the lowest monsters are taken first)
local function partyFit(probe, mob, size, lvl, levels)
    local n = math.max(3, math.min(6, size))
    local okL, pl = pcall(function()
        return probe:getMainLvl()
    end)
    local low = (okL and type(pl) == 'number') and math.min(lvl, pl) or lvl
    local d = mob:getMainLvl() - low
    if levels then
        -- (2026-12-09) exp by the highest member, safety by the guard and the weakest member (H.partyLevels)
        if mob:getMainLvl() > levels.cap then
            return nil
        end

        local okH, ch = pcall(function()
            return levels.highE:checkDifficulty(mob)
        end)
        if okH and type(ch) == 'number' then
            if ch >= CHECK_FLOOR then
                return d
            elseif not levels.relax then
                return nil
            end
        end
    elseif d > LEVEL_CAP[n] then
        return nil
    end

    local ok, c = pcall(function()
        return probe:checkDifficulty(mob)
    end)
    if ok and type(c) == 'number' then
        if c < CHECK_FLOOR then
            return nil
        end
    elseif d < -2 then
        return nil -- (no /check: about decent challenge and up)
    end

    return d
end

-- (2026-12-16, the 13:15 session: parties gave a camp up 266 times because "nothing to pull here", about every 4
-- minutes; a party then walked through other monsters to a camp it knew nothing about, where the era's parties sat and
-- waited for the respawns) how long after its last pull a party waits at its camp
-- for its monsters to come back: the respawn time (the zone files, mob:getRespawnTime) of the dead monsters that fit it
-- whose spawn is around the camp, the shortest of them, + RESPAWN_MARGIN s; RESPAWN_MIN to RESPAWN_MAX. 0: none of its
-- monsters is down around here (nothing will come back): it moves on.
H.RESPAWN_MARGIN, H.RESPAWN_MIN, H.RESPAWN_MAX, H.RESPAWN_DEFAULT = 90, 300, 660, 300
H.deadSeen = H.deadSeen or {} -- [mob id] = when it was first seen dead (the respawn counts from its death)

function H.respawnOf(mob)
    local ok, r = pcall(function()
        return mob:getRespawnTime()
    end)
    r = ok and tonumber(r) or nil
    if r and r > 36000 then
        r = r / 1000 -- (milliseconds)
    end

    return (r and r > 0) and r or H.RESPAWN_DEFAULT
end

function H.campWait(h, party, probe, lvl, t)
    h.respawnWhy = nil
    local zone = party[1] and party[1]:getZone()
    if not zone or not h.camp then
        return 0
    end

    local levels = H.partyLevels(party, h)
    local reach = (CAMP_RADIUS + 10) ^ 2
    local shortest, soonest, n = nil, nil, 0
    for _, m in ipairs(mobsOf(zone)) do
        local ok, dead, sp = pcall(function()
            return not m:isAlive(), m:getSpawnPos()
        end)
        if ok and dead and type(sp) == 'table' and sp.x and d2(sp, h.camp) <= reach and isEnemy(m) then
            local okF, fit = pcall(partyFit, probe or party[1], m, #party, lvl, levels)
            if okF and fit then
                local id = m:getID()
                H.deadSeen[id] = H.deadSeen[id] or t
                local r = H.respawnOf(m)
                local left = r - (t - H.deadSeen[id])
                n = n + 1
                shortest = shortest and math.min(shortest, r) or r
                soonest = soonest and math.min(soonest, left) or left
            end
        end
    end

    -- (alive again: forget when it fell)
    for id, at in pairs(H.deadSeen) do
        if t - at > 2 * H.RESPAWN_MAX then
            H.deadSeen[id] = nil
        end
    end

    if n == 0 then
        return 0
    end

    h.respawnWhy = string.format('%d of its monsters down here, they respawn every %d min, the first in about %d min', n,
        math.floor(shortest / 60 + 0.5), math.max(0, math.floor((soonest or 0) / 60 + 0.5)))
    return math.max(H.RESPAWN_MIN, math.min(H.RESPAWN_MAX, shortest + H.RESPAWN_MARGIN))
end

H.partyFit = partyFit

-- (2026-12-09) a party's levels for partyFit / levelRange: nil for fewer than 3 standing, or a Level Sync party (it
-- fights at its synced level, as before). { low, high, highE, guard, cap, relax }
function H.partyLevels(party, h)
    if not party or (h and h.sync) then
        return nil
    end

    local low, high, highE, tank, tankRank, heal, healRank
    local n = 0
    for _, m in ipairs(party) do
        local ok, alive, lv = pcall(function()
            return m:isAlive(), m:getMainLvl()
        end)
        if ok and alive and type(lv) == 'number' then
            n = n + 1
            low = math.min(low or lv, lv)
            if not high or lv > high then
                high, highE = lv, m
            end

            local okJ, j = pcall(jobOf, m)
            local tr = okJ and TANK_JOBS[j]
            if tr and (not tank or tr < tankRank or (tr == tankRank and lv > tank)) then
                tank, tankRank = lv, tr
            end

            local hr = okJ and HEAL_JOBS[j]
            if hr and (not heal or hr < healRank or (hr == healRank and lv > heal)) then
                heal, healRank = lv, hr
            end
        end
    end

    if n < 3 then
        return nil
    end

    local size = math.min(6, n)
    local guard = math.min(tank or low, heal or tank or low)
    local cap = math.min(guard + H.GUARD_CAP[size], low + H.LOW_CAP[size])
    return { low = low, high = high, highE = highE, guard = guard, cap = cap, relax = cap < high - 2 }
end

local function partiesIn(zoneId)
    local n = 0
    for _, st in pairs(state or {}) do
        local h = st.hunt
        if h and h.leaderOf and h.phase ~= 'member' and h.zone == zoneId then
            n = n + 1
        end
    end

    return n
end

-- the band's usual camp (its heaviest row): where a party goes when the drawn zone has no camp for it
local function mainArea(lvl)
    local best
    for _, a in ipairs(PARTY_AREAS) do
        if lvl >= a[1] and lvl <= a[2] and (not best or a[4] > best[4]) then
            best = a
        end
    end

    return best and best[3] or 103
end

H.mainArea = mainArea

-- a weighted draw among the rows for this level, each weight cut down by the parties already there
-- (2026-12-06: "if Valkurm had max parties ... they go to another zone in the list from their leveling range
-- zones") a full zone is left out while the band has one with room (all full: the least crowded ones, see below);
-- `skip`: zones already tried ([zone id] = true) - nil when every zone of the band was tried
local function partyArea(lvl, crowd, skip)
    crowd = crowd or partiesIn
    local rows, seen = {}, {}
    -- (2026-12-11) a zone's share goes down to nothing as it fills (it went down to half: a full Valkurm kept half its
    -- 50 against a 6 of an empty La Theine)
    local function add(a, scale)
        local full = a[4] >= 25 and ZONE_FULL_BIG or ZONE_FULL_SMALL
        local n = crowd(a[3])
        rows[#rows + 1] = { a[3], n >= full and 0 or a[4] * scale * (1 - n / full), n, n >= full, n / full, a[4] }
        seen[a[3]] = true
    end

    for _, a in ipairs(PARTY_AREAS) do
        if lvl >= a[1] and lvl <= a[2] and not (skip and skip[a[3]]) and not seen[a[3]] then
            add(a, 1)
        end
    end

    local function roomy()
        for _, row in ipairs(rows) do
            if not row[4] then
                return true
            end
        end

        return false
    end

    -- (2026-12-11) every zone of its band full: the zones of the bands next to it (their levels within SPREAD_NEAR of
    -- the party's; the camp finder still picks monsters for the party's own levels there), at half their weight
    if not roomy() then
        for _, a in ipairs(PARTY_AREAS) do
            if lvl >= a[1] - H.SPREAD_NEAR and lvl <= a[2] + H.SPREAD_NEAR and not (skip and skip[a[3]]) and not seen[a[3]] then
                add(a, 0.5)
            end
        end
    end

    if skip and #rows == 0 then
        return nil, 0
    end

    -- (2026-12-06, 16:05: every zone of the 10-14 band full, the draw kept its weights: Valkurm and Buburimu went to
    -- 15-16 parties each for 10, their camps emptied, about 50 camp moves in 10 minutes) every zone full, the bands
    -- next to it too: only the zones with the most room left (the fewest parties for what they hold), by their weights
    if not roomy() then
        local least
        for _, row in ipairs(rows) do
            least = math.min(least or row[5], row[5])
        end

        for _, row in ipairs(rows) do
            row[2] = (least and row[5] <= least + 1e-9) and row[6] or 0
        end
    end

    local total = 0
    for _, row in ipairs(rows) do
        total = total + row[2]
    end

    if total <= 0 then
        return 103, 0
    end

    local r = math.random() * total
    for _, row in ipairs(rows) do
        r = r - row[2]
        if r <= 0 and row[2] > 0 then
            return row[1], row[2] / total, row[3]
        end
    end

    local last = rows[#rows]
    return last[1], last[2] / total, last[3]
end

H.SPREAD_NEAR = 2 -- levels (partyArea)
H.partyArea = partyArea

-- (2026-12-17) the 16:11 session had 25 parties in Jugner (it holds 4) and 18-20
-- in La Theine, Konschtat, Buburimu and Valkurm: with every zone full partyArea still sends a party to the least full.
-- Now: every zone a party of `lvl` may go to (its band and the bands next to it, as partyArea draws them) holds its
-- full count of parties: no new party forms for it (formParty), and a bot that would look for one goes on with its
-- day instead for ROOM_WAIT (H.lookForParty, bots.lua H.noRoom). Returns full, the parties there, the zones
H.ROOM_EVERY, H.ROOM_WAIT = 30, 20 * 60
H.roomCache = H.roomCache or {}
function H.bandFull(lvl, t)
    t = t or now()
    local c = H.roomCache[lvl]
    if c and t < c[1] then
        return c[2], c[3], c[4]
    end

    local caps = {}
    for _, a in ipairs(PARTY_AREAS) do
        if lvl >= a[1] - H.SPREAD_NEAR and lvl <= a[2] + H.SPREAD_NEAR then
            local cap = a[4] >= 25 and ZONE_FULL_BIG or ZONE_FULL_SMALL
            caps[a[3]] = math.max(caps[a[3]] or 0, cap)
        end
    end

    local full, n, zones = true, 0, 0
    for zoneId, cap in pairs(caps) do
        local p = partiesIn(zoneId)
        n, zones = n + p, zones + 1
        if p < cap then
            full = false
        end
    end

    if zones == 0 then
        full = false
    end

    H.roomCache[lvl] = { t + H.ROOM_EVERY, full, n, zones }
    return full, n, zones
end

-- a bot told "no room" lately (H.lookForParty, formParty): it does something else than hunting (bots.lua)
function H.noRoom(bot, st)
    return st ~= nil and st.noRoomUntil ~= nil and now() < st.noRoomUntil and bot:getMainLvl() >= PARTY_MIN_LVL
end

-- (2026-12-17) a bot party's end, so a session shows how long parties last
function H.partyEndSay(bot, h, party, t, why)
    local okZ, zName = pcall(function()
        return GetZone(h.zone):getName()
    end)
    print(string.format("[bots] %s's party ends after %d min in %s (%d members, %s): everyone goes back to town",
        bot:getName(), math.floor((t - (h.startedAt or t)) / 60 + 0.5), okZ and zName or ('zone ' .. tostring(h.zone)), #party, why))
end

-- (2026-12-06) a zone and a camp for a party: the drawn zone; no camp there (none safe from strong roamers, no
-- monsters it would pull, no room): the next draw among the band's zones not tried yet; then its usual zone.
-- Returns zoneId, camp, chance, parties there (chance nil: its usual camp) - camp nil: nowhere
function H.partyCamp(huntLvl, size, probe, avoid, levels)
    local tried = {}
    if avoid then
        tried[avoid] = true -- (2026-12-06: a party leaving a zone it could not pull in goes to another one)
    end

    for _ = 1, 12 do
        local zoneId, chance, there = partyArea(huntLvl, nil, tried)
        if not zoneId then
            break
        end

        tried[zoneId] = true
        local camp = H.findCamp(zoneId, huntLvl, size, probe, nil, nil, levels)
        if camp then
            return zoneId, camp, chance, there
        end
    end

    local main = mainArea(huntLvl)
    if not tried[main] then
        local camp = H.findCamp(main, huntLvl, size, probe, nil, nil, levels)
        if camp then
            return main, camp, nil, nil
        end
    end

    return nil, nil
end

local function areaFor(lvl, nation)
    local options = {}
    for _, a in ipairs(AREAS) do
        if lvl >= a[1] and lvl <= a[2] then
            for _, z in ipairs(a[3][nation] or a[3][0]) do
                options[#options + 1] = z
            end
        end
    end

    if #options == 0 then
        options = AREAS[#AREAS][3][nation] or AREAS[#AREAS][3][0]
    end

    return pick(options)
end

-- a camp: next to a monster of the right level, far from real players, on walkable ground.
-- (2026-12-05) and out of reach of the aggressive monsters around (where they stand and where they spawn), as players
-- chose a camp: the spot with the fewest of them when none is clear. `probe`: the party's weakest member (or a level).
-- (2026-12-05: "Bots should also be dispersed around the map ... not camp near each others ... and also not camp
-- near the player party") a party camps PARTY_SPACE yalms or more from every other party's camp (their hunting
-- circles, CAMP_RADIUS each, do not overlap), a bot alone SOLO_SPACE from a party's camp; both stay CAMP_SPACE + 20
-- from you and your party. A party's camp goes by the lowest monsters it may hunt ("a level 10 party should be focusing
-- on the lowest level monsters in the map first"). No spot that far from everyone: the one farthest from the others.
local PARTY_SPACE = 80
local SOLO_SPACE  = 45

local function campsIn(zoneId)
    local out = {}
    for _, st in pairs(state or {}) do
        local h = st.hunt
        if h and h.leaderOf and h.phase ~= 'member' and h.zone == zoneId and h.camp then
            out[#out + 1] = h.camp
        end
    end

    return out
end

-- (2026-12-16) the far look before a party gives its camp up (see the pull scan): yalms out, once per camp
H.PULL_FAR = 90
function H.farLook(bot, h, party)
    if #party < 2 or not h.camp or h.far == h.camp then
        return false
    end

    local foe = H.farDanger(bot, h, party, os.time())
    if foe then
        print(string.format("[bots] %s's party does not send its puller far out: %s Lv%d roams near its camp",
            bot:getName(), foe:getName(), foe:getMainLvl()))
        return false
    end

    h.far = h.camp
    print(string.format("[bots] %s's party looks farther out for a pull (up to %d yalms) before it gives its camp up",
        bot:getName(), H.PULL_FAR))
    return true
end

-- the far look on: the other parties' camps in the zone (nil: it looks as usual)
function H.farCamps(bot, h, party)
    if #party < 2 or not h.camp or h.far ~= h.camp or (h.empty or 0) < 3 then
        return nil
    end

    if H.farDanger(bot, h, party, os.time()) then
        return nil -- (it looks as usual meanwhile)
    end

    local others = {}
    for _, c in ipairs(campsIn(bot:getZoneID())) do
        if c ~= h.camp then
            others[#others + 1] = c
        end
    end

    return others
end

-- (2026-12-17, the 11:35 session: far pulls (60+ yalms) ended with a party death 2.9% of the time, near ones about
-- 1%: Lv12-15 parties' pullers ran out through Jugner's Lv24-25 Forest Tigers, 29 bots killed) no far look while an aggressive monster FAR_SAFE_OVER+ levels over the party's guard is alive within
-- PULL_FAR + FAR_SAFE_MARGIN yalms of its camp, as a player checks for the tiger before running out. Looked at once per
-- FAR_SAFE_EVERY s.
H.FAR_SAFE_OVER, H.FAR_SAFE_MARGIN, H.FAR_SAFE_EVERY = 6, 30, 10
function H.farDanger(bot, h, party, t)
    if h.farDangerAt and t < h.farDangerAt and h.farDangerOf == h.camp then
        local m = h.farDangerId and GetMobByID(h.farDangerId) or nil
        return (m and m:isAlive()) and m or nil
    end

    h.farDangerAt, h.farDangerOf, h.farDangerId = t + H.FAR_SAFE_EVERY, h.camp, nil
    local levels = H.partyLevels(party, h)
    local low = nil
    for _, m in ipairs(party) do
        local ok, lv = pcall(function()
            return m:getMainLvl()
        end)
        if ok and type(lv) == 'number' then
            low = math.min(low or lv, lv)
        end
    end

    local guard = (levels and levels.guard) or low
    if not guard or not h.camp then
        return nil
    end

    local okZ, zone = pcall(function()
        return bot:getZone()
    end)
    if not okZ or not zone then
        return nil
    end

    local r = H.PULL_FAR + H.FAR_SAFE_MARGIN
    for _, m in ipairs(mobsOf(zone)) do
        local ok, hit = pcall(function()
            return m:isAlive() and isEnemy(m) and m:getMainLvl() >= guard + H.FAR_SAFE_OVER and
                d2(m:getPos(), h.camp) <= r * r and (not senses or senses.aggroesOn(m, low))
        end)
        if ok and hit then
            h.farDangerId = m:getID()
            return m
        end
    end

    return nil
end

-- (2026-12-17, the 11:35 session: 16 bots killed again by the monster that had just killed them, Beneaine 3 times in
-- 3 minutes: a bot back from its Home Point is set down at its party's camp, and the Forest Tiger was still there) its
-- killer is noted when it falls; back from its Home Point it waits there while that monster, BACK_OVER+ levels over it,
-- is alive within BACK_NEAR yalms of the camp, BACK_WAIT_MAX s at most, looking again every BACK_LOOK s
H.BACK_OVER, H.BACK_NEAR, H.BACK_WAIT_MAX, H.BACK_LOOK = 2, 60, 300, 15
function H.noteKiller(bot, st)
    st.killer = nil
    local k = xi.bots and type(xi.bots.killerOf) == 'function' and xi.bots.killerOf(bot, st.lastFoe) or nil
    if k then
        local ok, id, lv = pcall(function()
            return k:getID(), k:getMainLvl()
        end)
        if ok and id and lv then
            st.killer = { id = id, lvl = lv }
        end
    end
end

-- the killer still at the camp (in its zone): the monster, else nil
function H.killerAtCamp(bot, st, zoneId, camp)
    local k = st.killer
    if not k or not camp or k.lvl < bot:getMainLvl() + H.BACK_OVER then
        return nil
    end

    local m = GetMobByID(k.id)
    local ok, there = pcall(function()
        return m and m:isAlive() and m:getZoneID() == zoneId and d2(m:getPos(), camp) <= H.BACK_NEAR * H.BACK_NEAR
    end)
    return (ok and there) and m or nil
end

-- a monster at mp (dc: its squared distance to our camp) inside another party's hunting circle and nearer to that camp
function H.inOtherCamp(mp, dc, others)
    for _, c in ipairs(others) do
        local d = d2(mp, c)
        if d <= CAMP_RADIUS * CAMP_RADIUS and d < dc then
            return true
        end
    end

    return false
end

-- (2026-12-05, 14:34: a party of bots "all standing there doing nothing": its camp moved 8
-- times in 3 minutes, anywhere in the zone, a pull was tried 608 yalms from it) `near`: a spot ({x, y, z}): monsters
-- within NEAR_CAMP of it first (a camp a party can walk to); none there: anywhere, as before
local NEAR_CAMP = 120 -- (2026-12-05: was 200; a party walked across half of Valkurm to it)

-- (2026-12-10, camp step 4) `only`: a camp table spot (bots_camps.lua): only its monsters ([mob id] = true, .name);
-- without it a party's camp comes from the camp table first (H.tableCamp), this finder when the table has none
local function findCamp(zoneId, lvl, partyLvl, probe, otherCamps, near, levels, only)
    if partyLvl and not only and H.tableCamp then
        local okT, tableCamp = pcall(H.tableCamp, zoneId, lvl, partyLvl, probe, otherCamps, near, levels)
        if okT and tableCamp then
            return tableCamp
        end
    end

    local zone = GetZone(zoneId)
    if not zone then
        return nil
    end

    local players = realPlayersIn(zone)
    local lo, hi = levelRange(lvl, partyLvl, partyLvl and levels or nil)
    local others = otherCamps or campsIn(zoneId)
    local space = partyLvl and PARTY_SPACE or SOLO_SPACE

    local candidates = {}
    for _, mob in ipairs(mobsOf(zone)) do
        local ml = mob:getMainLvl()
        if
            (not only or only[mob:getID()]) and
            ml >= lo and ml <= hi and isEnemy(mob) and mob:isAlive() and not mob:isNM() and
            not (xi.growNm ~= nil and xi.growNm.leave ~= nil and xi.growNm.leave[mob:getID()] == true) -- (see freeMob)
        then
            local mp = mob:getPos()
            local far = true
            for _, p in ipairs(players) do
                if d2(p:getPos(), mp) <= (CAMP_SPACE + 20) ^ 2 then
                    far = false
                    break
                end
            end

            if far then
                candidates[#candidates + 1] = mob
            end
        end
    end

    if near and #candidates > 0 then
        local close = {}
        for _, m in ipairs(candidates) do
            if d2(m:getPos(), near) <= NEAR_CAMP * NEAR_CAMP then
                close[#close + 1] = m
            end
        end

        if #close > 0 then
            candidates = close
        end
    end

    -- (2026-12-11) a bot alone camps only by monsters it would fight (H.soloFit: decent challenge at most)
    if not partyLvl and probe ~= nil and type(probe) ~= 'number' and #candidates > 0 then
        local fit = {}
        for _, m in ipairs(candidates) do
            if H.soloFit(probe, m) ~= nil then
                fit[#fit + 1] = m
            end
        end

        candidates = fit
    end

    -- (2026-12-05, 17:06: a party in Tahrongi Canyon pulled nothing for 5 minutes: its camp was by the lowest
    -- monsters there, Lv9-11, easier than "decent challenge" to its Lv12, which it never pulls) a party camps only by
    -- monsters it would pull (partyFit by its weakest member)
    if partyLvl and type(probe) ~= 'number' and probe ~= nil and #candidates > 0 then
        local fit = {}
        for _, m in ipairs(candidates) do
            local okF, f = pcall(partyFit, probe, m, type(partyLvl) == 'number' and partyLvl or 3, lvl, levels)
            if okF and f ~= nil then
                fit[#fit + 1] = m
            end
        end

        candidates = fit
    end

    -- (2026-12-11) a party camped by
    -- the lowest monsters it fits 6 times in 10 (the 13:40 and 15:22 sessions: 58 of 151 Valkurm camps in its east end,
    -- 36 "beside Hill_Lizard"). Now any monster it fits can be the camp's, drawn by room (H.roomyPick below): the
    -- farther its spawn is from the other camps, the likelier. (Was: the lowest group, or 4 in 10 a tougher one.)
    local why = { fit = #candidates, camp = only and only.name, draw = (partyLvl and not only) and 'room' or nil }
    -- how far a spot is from the nearest other camp (and real player): big is good
    local function room(camp)
        local near = math.huge
        for _, c in ipairs(others) do
            near = math.min(near, d2(c, camp))
        end

        for _, p in ipairs(players) do
            near = math.min(near, d2(p:getPos(), camp))
        end

        return math.sqrt(near)
    end

    local mobs = mobsOf(zone)
    -- (2026-12-06: "a bot shouldn't be near a camp with high level strong roaming monsters ... They could go
    -- somewhere else") the morning's log: 17 of 59 bots that fell were killed by three Lv34 monsters roaming through the
    -- camps of Lv16-21 parties (Korroloka, Beadeaux, Ordelles). An aggressive monster far above the weakest member (the
    -- camp watch's levels: 7 for six, 6 for five, else 5) where it stands or where it spawns keeps every camp 50 yalms
    -- beyond its notice range; no such spot here: no camp (the party tries another zone of its band)
    local strong = {}
    if senses then
        local over = ({ [6] = 7, [5] = 6 })[type(partyLvl) == 'number' and partyLvl or 0] or 5
        for _, m in ipairs(mobs) do
            local okS, yes = pcall(function()
                return isEnemy(m) and m:isAlive() and m:getMainLvl() >= lvl + over and senses.aggroesOn(m, probe or lvl)
            end)
            if okS and yes then
                local r = senses.noticeRange(senses.info(m)) + 50
                local okP, sp = pcall(function()
                    return m:getSpawnPos()
                end)
                strong[#strong + 1] = { p = m:getPos(), sp = okP and type(sp) == 'table' and sp.x ~= nil and sp or nil, r2 = r * r }
            end
        end

        -- (2026-12-12) and the night ones, from NIGHT_AHEAD before their time (H.nightStrong)
        for _, n in ipairs(H.nightStrong(zoneId, lvl + over)) do
            strong[#strong + 1] = { p = { x = n[1], y = 0, z = n[2] }, r2 = H.NIGHT_NEAR * H.NIGHT_NEAR }
        end

        -- (2026-12-16) where a member of a party fell on its way to camp to a monster far above it (H.onWayDeath)
        for _, d in ipairs(H.wayDangerFor(zoneId, lvl, now())) do
            strong[#strong + 1] = { p = { x = d.x, y = 0, z = d.z }, r2 = H.WAY_NEAR * H.WAY_NEAR }
        end
    end

    local function nearStrong(camp)
        for _, s in ipairs(strong) do
            if d2(s.p, camp) <= s.r2 or (s.sp and d2(s.sp, camp) <= s.r2) then
                return true
            end
        end

        return false
    end

    local weights = H.roomWeights(candidates, room)
    local best, bestScore
    -- (2026-12-05: 24 tries, was 12 - with half the monsters by another party's camp, all 12 picks fell there about once
    -- in 4000 camp choices, and the party camped beside it; a spaced spot found returns at once, so this costs nothing then)
    for _ = 1, 24 do
        if #candidates == 0 then
            return nil
        end

        local anchor = H.roomyPick(candidates, weights)
        local mp = H.spawnOf(anchor) -- (2026-12-11: where it spawns, not where it roamed to)
        why.tries = (why.tries or 0) + 1
        for _ = 1, 6 do
            local a = math.random() * 2 * math.pi
            local r = 12 + math.random() * 10
            local camp = { x = mp.x + r * math.cos(a), y = mp.y, z = mp.z + r * math.sin(a) }
            if zone:isNavigablePoint(camp) and not nearStrong(camp) then
                camp = grounded(zone, camp) -- (2026-12-05: at the ground's own height, not the monster's)
                local gap = room(camp)
                local risk = senses and #senses.campRisk(camp, mobs, probe or lvl) or 0
                if risk == 0 and gap >= space then
                    H.noteCamp(zoneId, camp, why, anchor, gap, risk, space, true)
                    return camp
                end

                -- (spaced first, then the fewest aggressive ones near, then the most room)
                local score = (gap >= space and 0 or 1000) + risk * 100 - math.min(gap, space)
                if not best or score < bestScore then
                    best, bestScore = camp, score
                    why.bestAnchor, why.bestGap, why.bestRisk = anchor, gap, risk
                end
            end
        end
    end

    if best then
        H.noteCamp(zoneId, best, why, why.bestAnchor, why.bestGap, why.bestRisk, space, false)
    end

    return best
end

H.findCamp = findCamp

-- (2026-12-11) a monster's spawn point (its position when the server cannot say)
function H.spawnOf(mob)
    local ok, sp = pcall(function()
        return mob:getSpawnPos()
    end)
    if ok and type(sp) == 'table' and sp.x ~= nil and sp.z ~= nil then
        return { x = sp.x, y = sp.y or mob:getPos().y, z = sp.z }
    end

    return mob:getPos()
end

-- (2026-12-11) each candidate's weight in the camp draw: its spawn's room (yalms to the nearest other camp or real
-- player, up to ROOM_CAP) squared, so the empty parts of a zone fill first; with no other camp, all the same
H.ROOM_CAP = 400
function H.roomWeights(candidates, room)
    local w = {}
    for i, m in ipairs(candidates) do
        local r = math.min(H.ROOM_CAP, room(H.spawnOf(m)))
        w[i] = 1 + r * r
    end

    return w
end

function H.roomyPick(candidates, weights)
    local total = 0
    for i = 1, #candidates do
        total = total + (weights[i] or 1)
    end

    local r = math.random() * total
    for i, m in ipairs(candidates) do
        r = r - (weights[i] or 1)
        if r <= 0 then
            return m
        end
    end

    return candidates[#candidates]
end
H.campsIn = campsIn
H.realPlayersIn = realPlayersIn

-- (2026-12-09) the last camps findCamp chose, with why, for the combat log's
-- CAMP line (it matches a camp by its spot). Steps 3-4 (the camp table) replace this with the camp's own name and reasons.
-- Cost: one small record per camp chosen.
H.campWhy = {}
function H.noteCamp(zoneId, camp, why, anchor, gap, risk, space, clean)
    pcall(function()
        local parts = {}
        if why.camp then
            parts[#parts + 1] = 'the camp table: ' .. why.camp
        end

        if anchor then
            parts[#parts + 1] = string.format('beside %s Lv%d', anchor:getName(), anchor:getMainLvl())
        end

        if why.draw == 'room' then
            parts[#parts + 1] = 'drawn by room (the farther from the other camps, the likelier)'
        elseif why.draw == 'higher' then
            parts[#parts + 1] = string.format('the 4-in-10 draw for tougher ones: Lv%d-%d (the lowest it fits: Lv%d)', why.from, why.to, why.low)
        elseif why.draw == 'lowest' then
            parts[#parts + 1] = string.format('the lowest it fits: Lv%d-%d', why.from, why.to)
        end

        parts[#parts + 1] = string.format('%d monsters fit it in the zone', why.fit or 0)
        parts[#parts + 1] = string.format('%d %s', why.tries or 1, (why.tries or 1) == 1 and 'try' or 'tries')
        if clean then
            parts[#parts + 1] = string.format('%d+ yalms from other camps, no aggressive monster near', space)
        else
            parts[#parts + 1] = string.format('no clear spot: the best one, %d yalms from the nearest camp (wanted %d), %d aggressive near',
                math.floor(gap or 0), space, risk or 0)
        end

        local list = H.campWhy
        list[#list + 1] = { at = os.time(), zone = zoneId, x = camp.x, z = camp.z, text = table.concat(parts, ', ') }
        if #list > 60 then
            table.remove(list, 1)
        end
    end)
end

-- goes out hunting now (alone); returns true when it is on its way (it zones)
function H.start(bot, st, minutes)
    local lvl = bot:getMainLvl()
    local zoneId = areaFor(lvl, nationOf(bot))
    local extras = xi.bots and xi.bots.extras or nil
    -- (2026-11-21) an area it died in lately is passed over when its level has another one (bots_memory.lua)
    if extras and extras.chooseArea then
        local okArea, z = pcall(extras.chooseArea, bot, zoneId, function()
            return areaFor(lvl, nationOf(bot))
        end)
        if okArea and type(z) == 'number' then
            zoneId = z
        end
    end

    local camp = findCamp(zoneId, lvl, nil, bot)
    -- ... and not a camp next to where it died within the hour
    if camp and extras and extras.campOk then
        for _ = 1, 3 do
            local okCamp, fine = pcall(extras.campOk, bot, zoneId, camp)
            if not okCamp or fine ~= false then
                break
            end

            camp = findCamp(zoneId, lvl, nil, bot) or camp
        end
    end

    local okZ, zName = pcall(function()
        return GetZone(zoneId):getName()
    end)
    zName = okZ and zName or ('zone ' .. tostring(zoneId))
    if not camp then
        -- (2026-12-11: every decision in the log) no monster there it would fight alone (H.soloFit)
        print(string.format('[bots] %s (Lv%d %s) would hunt alone in %s, but finds no camp with monsters it can take', bot:getName(),
            lvl, jobOf(bot), zName))
        return false
    end

    prepare(bot)
    BotHeal(bot:getID(), false)
    st.life = nil
    st.hunt = { zone = zoneId, camp = camp, phase = 'find', untilT = now() + (minutes or rnd(HUNT_MINUTES[1], HUNT_MINUTES[2])) * 60, scanAt = 0, lastHP = 0 }
    print(string.format('[bots] %s (Lv%d %s) goes hunting alone in %s for %d min (alone it takes up to %s)', bot:getName(), lvl,
        jobOf(bot), zName, math.floor((st.hunt.untilT - now()) / 60), ({ 'incredibly easy prey', 'easy prey', 'decent challenge' })[H.soloCheckCap(bot)] or '?'))
    if bot:getZoneID() == zoneId then
        H.moveTo(bot:getID(), camp.x, camp.y, camp.z)
        return false
    end

    -- (2026-11-21) it runs to the town gate first and leaves from there (bots_gates.lua). The walk takes a
    -- while: if someone stands at that camp by then, it takes another one.
    if extras and extras.leave then
        local h = st.hunt
        local function go(b)
            local zone = GetZone(zoneId)
            for _, p in ipairs(zone and realPlayersIn(zone) or {}) do
                if d2(p:getPos(), h.camp) <= (CAMP_SPACE + 20) ^ 2 then
                    h.camp = findCamp(zoneId, lvl, nil, bot) or h.camp
                    break
                end
            end

            local g = grounded(GetZone(zoneId), h.camp)
            b:setPos(g.x, g.y, g.z, 0, zoneId)
        end

        local okLeave, walking = pcall(extras.leave, bot, st, zoneId, go)
        if okLeave and walking == true then
            return false -- (not zoning yet: bots.lua walks it to the gate, st.trip; st.hunt marks it as busy)
        end

        st.trip = nil -- (no gate walk: it leaves at once, as before)
    end

    local g = grounded(GetZone(zoneId), camp)
    bot:setPos(g.x, g.y, g.z, 0, zoneId)
    return true
end

-- how keen it is to go hunting (lower levels more: new characters want exp)
function H.wantsToHunt(bot)
    if H.warmingUp() then
        return false -- (the server just came up: town things first)
    end

    local lvl = bot:getMainLvl()
    local chance = lvl < 10 and 0.6 or (lvl < 30 and 0.45 or 0.3)
    return math.random() < chance
end

-- (2026-12-04) the bot wants exp: does it look for a party? true: it is seeking (H.tick invites it into a party
-- that forms). Either way it goes on with its day (bots.lua sends it hunting alone meanwhile): nobody waits in town.
-- After SEEK_GIVE_UP of looking it stops, until the next time it wants exp.
-- (2026-12-05: "If a bot goes to level, they have to have all of their gear equipped, especially a weapon ... If
-- they have no money, they start can craft or train on easy monsters for drops and sells the drops in auction house
-- until they acquire the gear they need") no weapon (a Monk has its fists): it buys one now if it has the gil; else it
-- does not look for a party, and goes on with its day (it hunts alone at its level, crafts, sells on the auction
-- house) until it buys one in town (bots_gear.lua check: a weapon first)
local function weaponOn(bot)
    local ok, yes = pcall(function()
        return bot:getMainJob() == 2 or bot:getEquipID(0) ~= 0
    end)
    return not ok or yes == true -- (cannot tell: as before)
end

local function armed(bot, st)
    local okG, gearMod = pcall(require, 'modules/custom/lua/bots_gear')
    local ok, has
    if okG and type(gearMod) == 'table' and gearMod.weaponFirst then
        ok, has = pcall(gearMod.weaponFirst, bot)
    else
        ok, has = true, weaponOn(bot) -- (no gear module: nothing to buy one with)
    end

    if ok and has == false then
        if not st.noWeaponSaid or now() - st.noWeaponSaid > 1800 then
            st.noWeaponSaid = now()
            local okN, name, gil = pcall(function()
                return bot:getName(), bot:getGil()
            end)
            if okN then
                print(string.format('[bots] %s has no weapon and not the gil for one: no party until it buys one (%d gil)', name, gil))
            end
        end

        return false
    end

    return true
end

H.armed = armed

function H.lookForParty(bot, st)
    local t = now()
    if H.warmingUp() then
        return false
    end
    if not st.seek and not armed(bot, st) then
        return false
    end
    if st.seek then
        if t - st.seek.since < SEEK_GIVE_UP then
            return true
        end

        st.seek = nil
        print(string.format('[bots] %s found no party in %d min: it stops looking for now', bot:getName(), math.floor(SEEK_GIVE_UP / 60)))
        return false
    end

    local lvl, want = bot:getMainLvl(), 0
    for _, w in ipairs(PARTY_WANT) do
        if lvl >= w[1] then
            want = w[2]
            break
        end
    end

    want = want * (SOLO_JOBS[jobOf(bot)] or 1)
    if want <= 0 or math.random() >= want then
        return false
    end

    if st.noRoomUntil and t < st.noRoomUntil then
        return false
    end

    local full, n, zones = H.bandFull(lvl, t)
    if full then
        st.noRoomUntil = t + H.ROOM_WAIT
        print(string.format('[bots] %s (Lv%d %s) would look for a party, but every zone for its level is full (%d parties in %d zones): it does something else',
            bot:getName(), lvl, jobOf(bot), n, zones))
        return false
    end

    st.seek = { since = t }
    print(string.format('[bots] %s (Lv%d %s) looks for a party', bot:getName(), lvl, jobOf(bot)))
    return true
end

-- the fewest bots a party of this level sets out with; waited: seconds its first one has been seeking
-- (2026-12-05: "parties level 10 and 11 can be 4 bots members, up to 6 if they want. There's no hard 6 members
-- for level 10 and 11") under Lv12 a party sets out with 4 at once (3 after FILL_WAIT), and wants 4 to 6 (partySize)
local function partyNeed(lvl, waited)
    if lvl < PARTY_MIN_LVL + 2 then
        return (waited or 0) >= FILL_WAIT and 3 or 4
    end

    return (waited or 0) >= FILL_WAIT and 3 or PARTY_FULL
end

-- the size a party wants to be: 6, or 4 to 6 under Lv12 (H.partyNeed)
function H.partySize(lvl)
    return lvl < PARTY_MIN_LVL + 2 and rnd(4, PARTY_FULL) or PARTY_FULL
end

H.partyNeed = partyNeed

function H.active(st)
    return st.hunt ~= nil
end

-- (2026-12-03) back from its market errand (bots.lua calls this once the market is done): back to its hunt
function H.resume(bot, st)
    local e = st.errand
    st.errand = nil
    if not e or bot:isDead() then
        return nil
    end

    local t = now()
    if e.role == 'solo' then
        if e.remaining < 60 then
            return nil -- (its time was up anyway: it stays in town)
        end

        local h = e.h
        h.untilT, h.phase, h.scanAt, h.lastHP, h.errandDone = t + e.remaining, 'find', t + 5, 0, true
        st.hunt = h
        print(string.format('[bots] %s goes back to its hunt (%d min left)', bot:getName(), math.floor(e.remaining / 60)))
        if bot:getZoneID() ~= h.zone then
            local g = grounded(GetZone(h.zone), h.camp)
            bot:setPos(g.x, g.y, g.z, 0, h.zone)
            return 'zoning'
        end

        H.moveTo(bot:getID(), h.camp.x, h.camp.y, h.camp.z)
        return nil
    end

    -- it was in a party: back only if that party still hunts, has room, and has time left
    local leader = GetPlayerByID(e.leaderId)
    local ls = state[e.leaderId]
    local lh = ls and ls.hunt or nil
    if not (leader and lh and lh.leaderOf and lh.untilT - t >= 60 and leader:getPartySize() < 6 and not leader:isDead()) then
        print(string.format('[bots] %s stays in town: its party has finished', bot:getName()))
        return nil
    end

    st.hunt = { zone = lh.zone, camp = lh.camp, phase = 'member', untilT = lh.untilT, errandDone = true, rejoin = e.leaderId, waitUntil = t + 90 }
    print(string.format('[bots] %s goes back to its party (%d min left on the party\'s timer)', bot:getName(), math.floor((lh.untilT - t) / 60)))
    if bot:getZoneID() ~= lh.zone then
        local g = grounded(GetZone(lh.zone), { x = lh.camp.x + 1, y = lh.camp.y, z = lh.camp.z + 1 })
        bot:setPos(g.x, g.y, g.z, 0, lh.zone)
        return 'zoning'
    end

    H.moveTo(bot:getID(), lh.camp.x + 1, lh.camp.y, lh.camp.z + 1)
    return nil
end

local function stopHunt(bot, st, goHome)
    local h = st.hunt
    st.hunt = nil
    if h and h.target then
        claimed[h.target] = nil
    end

    if bot:isEngaged() then
        BotAttackOff(bot:getID())
    end

    BotStop(bot:getID())
    if h and h.leaderOf then
        BotLeaveParty(bot:getID())
    end

    if goHome then
        return 'home'
    end
end

-----------------------------------
-- one second of hunting (alone or in a bot party)
-----------------------------------
local function partyBots(bot)
    local list = {}
    for _, m in pairs(bot:getParty() or {}) do
        if m:getObjType() == xi.objType.PC then
            list[#list + 1] = m
        end
    end

    return list
end

-- (2026-12-04) someone alive in this bot's party, in its area, who knows a Raise (Raise, Raise II, Raise III; the MP
-- comes back with a rest)
local RAISE_IDS = { 12, 13, 140 }
local function partyCanRaise(bot)
    for _, m in ipairs(partyBots(bot)) do
        if m:getID() ~= bot:getID() and m:isAlive() and m:getZoneID() == bot:getZoneID() then
            for _, sid in ipairs(RAISE_IDS) do
                if m:hasSpell(sid) then
                    return true
                end
            end
        end
    end

    return false
end
H.partyCanRaise = partyCanRaise

-- (2026-12-04) Raise: the best one it knows and has the MP for (nil: none)
local RAISES = { 'raise_iii', 'raise_ii', 'raise' }
local function raiseSpell(bot)
    for _, name in ipairs(RAISES) do
        local sid = bestSpell(bot, { name })
        local okC, cost = pcall(function()
            return GetSpell(sid):getMPCost()
        end)
        if sid and okC and cost and cost <= bot:getMP() then
            return sid
        end
    end

    return nil
end
H.raiseSpell = raiseSpell

-- (2026-12-04: "when the bot dies, and a whitemage is present, the whitemage will raise the bot") a healer with
-- nobody to cure raises a fallen party member in its area: it walks up to the body and casts. Between fights only
-- (healTurn runs when nothing is being fought), once every RAISE_AGAIN per member while the Raise is not taken.
-- (2026-12-05: "Only in their camp the whitemage will try to raise if they have it") the party's camp (its
-- leader's), and whether a spot is in it
local RAISE_CAMP = 25 -- yalms around the camp
local function partyCamp(bot, h)
    local lead = bot:getPartySize() > 1 and bot:getPartyLeader() or nil
    local lst = lead and state and state[lead:getID()]
    return (lst and lst.hunt and lst.hunt.camp) or (h and h.camp) or nil
end

local function inCamp(bot, h, p)
    local camp = partyCamp(bot, h)
    return camp == nil or d2(p, camp) <= RAISE_CAMP * RAISE_CAMP
end

-- (2026-12-05, 16:52: a party "stuck at that spot": a Giant Bat Lv21 (night) at the camp of a party whose
-- weakest is Lv10 killed its members 7 times in 7 minutes; each came back from its Home Point to the same camp and fell
-- again) deaths are counted per camp: DEATH_LOOP of them within DEATH_WINDOW s and the camp is given up for one at least
-- DEATH_AWAY yalms off (the members on their way back from their Home Point go to the new one)
-- (2026-12-10, the 17:07 session: slow loops, two members falling every 7 minutes at one camp for 40 minutes, 15 deaths
-- and 1 kill, never 4 in 5 minutes) the window is 15 minutes
local DEATH_LOOP, DEATH_WINDOW, DEATH_AWAY = 4, 900, 150
local campDeaths = {}
local function campKey(zoneId, camp)
    return camp and string.format('%d:%d:%d', zoneId, math.floor(camp.x + 0.5), math.floor(camp.z + 0.5)) or nil
end

local function deathAtCamp(bot, h, t)
    local key = campKey(bot:getZoneID(), partyCamp(bot, h))
    if key then
        campDeaths[key] = campDeaths[key] or {}
        table.insert(campDeaths[key], t)
    end

    if H.onCampDeath then
        pcall(H.onCampDeath, bot:getZoneID(), partyCamp(bot, h), t) -- (2026-12-10: deaths per camp table spot, bots_camps.lua)
    end

    pcall(H.onWayDeath, bot, partyCamp(bot, h), t)
end

-- (2026-12-16, the 13:15 session: one Malboro Lv27 in Pashhow killed 11 bots of two Lv13-19 parties, 13 minutes apart,
-- both on their way to the same camp) a party member killed WAY_FAR+ yalms from its camp by a monster
-- WAY_OVER+ levels above it: for WAY_BLOCK s no party up to that monster's level camps within WAY_NEAR yalms of where it
-- fell (findCamp), nor at the camp it was walking to when that is a camp table spot (bots_camps.lua H.onWayBlockSpot)
H.WAY_FAR, H.WAY_OVER, H.WAY_BLOCK, H.WAY_NEAR = 60, 2, 3600, 100
H.wayDanger = H.wayDanger or {} -- [zone id] = { { x, z, lvl, untilT, name } }
function H.onWayDeath(bot, camp, t)
    local pos = bot:getPos()
    if not camp or d2(pos, camp) <= H.WAY_FAR * H.WAY_FAR then
        return
    end

    local killer = xi.bots and type(xi.bots.killerOf) == 'function' and xi.bots.killerOf(bot) or nil
    if not killer or killer:getMainLvl() < bot:getMainLvl() + H.WAY_OVER then
        return
    end

    local zoneId, kl = bot:getZoneID(), killer:getMainLvl()
    local list = H.wayDanger[zoneId] or {}
    H.wayDanger[zoneId] = list
    list[#list + 1] = { x = pos.x, z = pos.z, lvl = kl, untilT = t + H.WAY_BLOCK, name = killer:getName() }
    if H.onWayBlockSpot then
        pcall(H.onWayBlockSpot, zoneId, camp, kl, t + H.WAY_BLOCK)
    end

    print(string.format('[bots] %s fell %d yalms from its camp to %s Lv%d on its way: no party up to Lv%d camps near there for %d minutes',
        bot:getName(), math.sqrt(d2(pos, camp)), killer:getName(), kl, kl, math.floor(H.WAY_BLOCK / 60)))
end

-- the places closed to a party of `lvl` in a zone now: { { x, z, lvl, untilT, name } }
function H.wayDangerFor(zoneId, lvl, t)
    local out, list = {}, H.wayDanger[zoneId]
    if not list then
        return out
    end

    for i = #list, 1, -1 do
        local d = list[i]
        if d.untilT <= t then
            table.remove(list, i)
        elseif lvl <= d.lvl then
            out[#out + 1] = d
        end
    end

    return out
end

local function deathsAtCamp(zoneId, camp, t)
    local list, n = campDeaths[campKey(zoneId, camp) or ''] or {}, 0
    for _, at in ipairs(list) do
        if t - at <= DEATH_WINDOW then
            n = n + 1
        end
    end

    return n
end

local function raiseTurn(bot, h, sitting)
    local fallen
    for _, m in ipairs(partyBots(bot)) do
        if m:getID() ~= bot:getID() and m:isDead() and m:getZoneID() == bot:getZoneID()
                and now() >= ((h.raiseAt or {})[m:getID()] or 0) and inCamp(bot, h, m:getPos()) then
            local okR, offered = pcall(function() return m:hasRaiseTractorMenu() end)
            if not (okR and offered) then
                fallen = m
                break
            end
        end
    end

    local spell = fallen and raiseSpell(bot)
    if not spell then
        return false
    end

    local id = bot:getID()
    if d2(fallen:getPos(), bot:getPos()) > 15 * 15 then
        if sitting then
            BotHeal(id, false)
        end

        if not BotIsMoving(id) then
            local fp = fallen:getPos()
            H.moveTo(id, fp.x, fp.y, fp.z)
        end

        return true
    end

    if sitting then
        BotHeal(id, false)
        h.healBusy = now() + 2
        return true
    end

    if BotIsMoving(id) then
        BotStop(id)
    end

    h.raiseAt = h.raiseAt or {}
    h.raiseAt[fallen:getID()] = now() + RAISE_AGAIN
    BotCast(id, spell, fallen)
    h.castWait = now() + 6
    h.healBusy = now() + 2
    h.castSent = true
    print(string.format('[bots] %s raises %s', bot:getName(), fallen:getName()))
    return true
end
H.raiseTurn = raiseTurn

-- (2026-12-05: "Also add that whitemage casts poisona if the bot is poisoned") nobody to cure: a poisoned member
-- in reach gets Poisona (a poisoned bot cannot rest: each tick wakes it)
local function poisonaTurn(bot, h, sitting)
    if not (xi.effect and xi.effect.POISON) then
        return false
    end

    local spell = bestSpell(bot, { 'poisona' })
    local okC, cost = pcall(function()
        return GetSpell(spell):getMPCost()
    end)
    if not spell or not okC or not cost or cost > bot:getMP() then
        return false
    end

    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() and d2(m:getPos(), bot:getPos()) <= 20 * 20 and
            m:hasStatusEffect(xi.effect.POISON) then
            if sitting then
                BotHeal(bot:getID(), false) -- (up first: cast on the next turn)
                h.healBusy = now() + 2
                return true
            end

            BotCast(bot:getID(), spell, m)
            h.castWait = now() + 4
            h.healBusy = now() + 2
            h.castSent = true
            print(string.format('[bots] %s casts Poisona on %s', bot:getName(), m:getName()))
            return true
        end
    end

    return false
end

H.poisonaTurn = poisonaTurn

local function healTurn(bot, h)
    -- a bot that is casting (or has just started a cure) is busy: returning false here let the rest step sit it down,
    -- which interrupted the cure, so a hurt healer stood up, cast, sat, cast... forever (wildthing, 2026-11-16)
    local casting = xi.bots.isCasting and xi.bots.isCasting(bot)
    if casting then
        h.castSeen = true
    end

    if now() < (h.healBusy or 0) or casting then
        return true
    end

    -- (2026-11-23, K-Andy, Hasuko: a world party's healer in West Sarutabaruta stood up, sat down, stood up... forever)
    -- a cure that never started (refused: still sitting when it was sent, out of sight...) used to be tried again
    -- every 4 seconds, with the rest step sitting the bot down in between. Two in a row that never showed up as a
    -- cast: no cures for 30 seconds, so the party rests and the bot gets its MP and footing back.
    if h.castSent and not h.castSeen then
        h.castMissed = (h.castMissed or 0) + 1
        if h.castMissed >= 2 then
            h.castMissed = 0
            h.castWait = now() + 30
        end
    elseif h.castSent then
        h.castMissed = 0
    end
    h.castSent, h.castSeen = nil, nil

    local job = jobOf(bot)
    if not HEALERS[job] or now() < (h.castWait or 0) then
        return false
    end

    -- sitting (the party rests): only a real emergency gets it up; resting brings the rest back
    local sitting = bot:getAnimation() == 33
    -- (unified gambits) a bot the gambit engine runs cures and casts -na through its rules (also between fights, "Also
    -- out of combat"): here it only raises a fallen member at the camp, the party's job
    if bot:getGambitsEnabled() then
        return raiseTurn(bot, h, sitting)
    end

    local worst, worstHP = nil, sitting and 30 or CURE_BELOW
    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() and m:getHPP() < worstHP and d2(m:getPos(), bot:getPos()) <= 20 * 20 then
            worst, worstHP = m, m:getHPP()
        end
    end

    if not worst then
        -- (nobody to cure: a poisoned member? a fallen member to raise?)
        return poisonaTurn(bot, h, sitting) or raiseTurn(bot, h, sitting)
    end

    -- the best cure it has the MP for: with too little MP for its best one it stood up, the cast was refused, it sat
    -- down, stood up again ... (the party "resting and standing, up and down" in the Dunes, 2026-11-17)
    local spell
    for _, name in ipairs(CURES) do
        local id = bestSpell(bot, { name })
        local okC, cost = pcall(function()
            return GetSpell(id):getMPCost()
        end)
        if id and okC and cost and cost <= bot:getMP() then
            spell = id
            break
        end
    end

    if spell then
        if sitting then
            -- stand up now and cast on the next turn: a spell sent in the same moment as standing up was refused, as
            -- the bot was still resting when it arrived
            BotHeal(bot:getID(), false)
            h.healBusy = now() + 2
            return true
        end

        BotCast(bot:getID(), spell, worst)
        h.castWait = now() + 4
        h.healBusy = now() + 2   -- until the cast shows up as the bot's current action
        h.castSent = true
        return true
    end

    return false
end

-- pets of the pet jobs (bots_pets.lua)
local okPets, pets = pcall(require, 'modules/custom/lua/bots_pets')
if not okPets or type(pets) ~= 'table' then
    print('[bots] pets are off: bots_pets.lua could not be loaded: ' .. tostring(pets))
    pets = nil
end

local partyPlay -- bots_party.lua (the squad mates' job profiles), when a bot hunts in a party

function H.setParty(p)
    partyPlay = p
end

local BACK_LINE = 14 -- yalms: where a mage that does not melee stands in a party (inside casting range)

-----------------------------------
-- (2026-12-05, stage 4) teamwork: skillchains, magic bursts, 2-hours (bots_chain.lua)
-----------------------------------
-- the party's shared hunt state (its leader's), or its own when alone
local function partyHunt(bot, h)
    if bot:getPartySize() <= 1 then
        return h
    end

    local lead = bot:getPartyLeader()
    local lst = lead and state and state[lead:getID()]
    return (lst and lst.hunt) or h
end

local function staysBack(m)
    if not partyPlay or not partyPlay.stayBack then
        return false
    end

    local ok, back = pcall(partyPlay.stayBack, m)
    return ok and back == true
end

-- the weapon skill to use now (nil: none, or it holds its TP for a skillchain)
local function teamWeaponSkill(bot, h, target)
    local t = now()
    if bot:getTP() < 1000 or t < (h.wsWait or 0) then
        return nil
    end

    local list = weaponSkills(bot)
    local fallback = list[#list]
    if not fallback or not chain then
        return fallback
    end

    local lh = partyHunt(bot, h)
    local partners, any = {}, false
    for _, m in ipairs(partyBots(bot)) do
        if m:getID() ~= bot:getID() and state[m:getID()] and m:isAlive() and m:getZoneID() == bot:getZoneID() and not staysBack(m) then
            local mws = chain.wsOptions(weaponSkills(m))
            if #mws > 0 then
                any = true
                if m:getTP() >= 1000 then
                    partners[#partners + 1] = { bot = m, ws = mws }
                end
            end
        end
    end

    local ok, ws, how, formed = pcall(chain.decide, bot, target, h, lh, chain.wsOptions(list), fallback, partners, any, lh.bad == true, t)
    if not ok then
        print('[bots] skillchain choice failed: ' .. tostring(ws))
        return fallback
    end

    if ws then
        chain.used(bot, lh, t)
        if how == 'close' then
            print(string.format('[bots] %s closes a skillchain on %s: %s', bot:getName(), target:getName(), chain.name(formed)))
        end
    end

    return ws
end

-- a Black Mage / Red Mage: the nuke of a skillchain's element right after it forms
local function burstTurn(bot, h, target)
    if not chain or not NUKERS[jobOf(bot)] or bot:getMPP() < 10 or (xi.bots.isCasting and xi.bots.isCasting(bot)) then
        return false
    end

    local elements, key = chain.burst(target, h)
    if not elements then
        return false
    end

    h.mbKey = key
    local spell = bestSpell(bot, chain.nukesFor(elements))
    if not spell then
        return false
    end

    BotCast(bot:getID(), spell, target)
    h.castWait = now() + rnd(4, 8)
    print(string.format('[bots] %s magic bursts on %s (%s)', bot:getName(), target:getName(), table.concat(elements, '/')))
    return true
end

-- the party's tank: a Paladin or Ninja first, then a Warrior (TANK_JOBS), the highest level of them; nil: none here
local function partyTank(bot)
    local best, rank, lvl
    for _, m in ipairs(partyBots(bot)) do
        local r = TANK_JOBS[jobOf(m)]
        if r and m:isAlive() and m:getZoneID() == bot:getZoneID() and
            (not best or r < rank or (r == rank and m:getMainLvl() > lvl)) then
            best, rank, lvl = m, r, m:getMainLvl()
        end
    end

    return best
end

local walkSafe -- (forward: defined with the pull walks below)

-- the camp given up after DEATH_LOOP deaths (party: nil = one of its members fell: count it)
local function deathLoopTurn(bot, h, party, t)
    if party == nil then
        deathAtCamp(bot, h, t)
        return false
    end

    -- (2026-12-05) a camp where the party keeps falling (DEATH_LOOP deaths in DEATH_WINDOW s): one well away from it
    -- (2026-12-10, the 14:21 session: a party fell 229 times at Gusgen's Skeletons: each step aside made a new camp and the
    -- count started over, and no camp 150 yalms away in that small zone) also a camp table spot blocked for its deaths;
    -- no camp far enough here: the party leaves the zone (H.noWayEscape's last step)
    local blocked = H.campBlocked and h.camp and h.zone and H.campBlocked(h.zone, h.camp)
    if h.phase ~= 'fight' and #party > 1 and h.camp and bot:getZoneID() == h.zone and (blocked or deathsAtCamp(h.zone, h.camp, t) >= DEATH_LOOP) then
        local old, n = h.camp, deathsAtCamp(h.zone, h.camp, t)
        local probe = senses and senses.probe(party)
        local lvl = math.min(bot:getMainLvl(), h.huntLvl or 99)
        local camp
        for _ = 1, 8 do
            local c = findCamp(h.zone, lvl, #party >= 3 and #party, probe, nil, nil, H.partyLevels(party, h))
            if c and d2(c, old) >= DEATH_AWAY * DEATH_AWAY then
                camp = c
                break
            end
        end

        campDeaths[campKey(h.zone, old)] = nil
        if camp then
            print(string.format("[bots] %s's party lost %d members at its camp in %d minutes: a camp elsewhere", bot:getName(), n,
                math.floor(DEATH_WINDOW / 60)))
            h.camp, h.phase, h.safeWalk, h.safeWalkAt, h.campMovedAt = camp, 'find', nil, 0, t
            BotHeal(bot:getID(), false)
            walkSafe(bot, h, camp)
            return true
        end

        h.noWayMoves = 2
        if H.noWayEscape(bot, nil, h, string.format('lost %d members at its camp in %d minutes, no camp far enough in the zone', n,
                math.floor(DEATH_WINDOW / 60))) == 'zoning' then
            return true
        end
    end

    return false
end

-- the camp watch: true when the camp moved (it walks there now)
local DANGER_EVERY = 4    -- seconds between two looks
-- levels over the party's weakest member: far too strong, by party size (solo / 2 members: 5).
-- (2026-12-05, 20:36: a party of 6 stepped away from a Goblin Bounty Hunter Lv17, its weakest Lv12, and pulled a
-- Lv18 one 6 s later: a party of 6 pulls up to 6 over (LEVEL_CAP); far too strong is one more than it would pull)
local DANGER_LEVELS = { [6] = 7, [5] = 6, [4] = 5, [3] = 5 }
local DANGER_MARGIN = 12  -- yalms beyond the monster's notice range: it is coming close
-- (2026-12-05, a party: 8 moves in 3 minutes, never at a camp) after a move the camp stays CAMP_MOVE_WAIT s, and
-- it is watched only once the party is there (a camp it is walking to is not one it is in danger at)
local CAMP_MOVE_WAIT = 90

-- (2026-12-05: "when you saw a high level monster, you tried to stay away from it in your camp or you moved
-- camp just a bit so you wouldn't aggro the monster") the first answer to a monster far too strong roaming close is a
-- step aside: a spot STEP_DIST yalms from the camp, away from it (straight away, else a little to either side), on
-- the walking map, that the camp can walk to, where that monster and any other far too strong one would not notice
-- the party. Nil when there is none: then a camp elsewhere (findCamp), as before.
-- (no new main-chunk locals here: that chunk is at Lua's 200-local limit, so it lives in H)
H.STEP_WAIT = 20 -- seconds after a step before the camp is watched again (a whole move: CAMP_MOVE_WAIT)
function H.stepAside(bot, h, threat, probe, plvl, over)
    local STEP_DIST = { 15, 20, 25, 30 }
    local STEP_TURN = { 0, 35, -35, 70, -70 } -- degrees off "straight away"
    local zone = bot:getZone()
    local camp, tp = h.camp, threat:getPos()
    local dx, dz = camp.x - tp.x, camp.z - tp.z
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.5 then
        dx, dz, len = 1, 0, 1
    end

    local base = math.atan2(dz / len, dx / len)
    -- (2026-12-05, the performance check: with no quiet spot, 20 spots x every monster of the zone took 7 ms) only the
    -- monsters that could notice a spot: within the farthest step (30) + a wide notice range (30) + DANGER_MARGIN
    local mobs = {}
    local reach = 30 + 30 + DANGER_MARGIN
    for _, m in ipairs(mobsOf(zone)) do
        if d2(m:getPos(), camp) <= reach * reach then
            mobs[#mobs + 1] = m
        end
    end

    local now = d2(camp, tp)
    for _, dist in ipairs(STEP_DIST) do
        for _, turn in ipairs(STEP_TURN) do
            local a = base + math.rad(turn)
            local q = groundPoint(zone, { x = camp.x + math.cos(a) * dist, y = camp.y, z = camp.z + math.sin(a) * dist })
            if q and d2(q, tp) > now + 100 then
                local okW, near = pcall(senses.watchers, q, mobs, probe, nil, DANGER_MARGIN)
                local quiet = okW
                for _, m in ipairs(okW and near or {}) do
                    if m:getMainLvl() >= plvl + (over or 5) then
                        quiet = false
                        break
                    end
                end

                if quiet then
                    local okR, reach = pcall(function()
                        return zone:canReach(camp, q)
                    end)
                    if not okR or reach ~= false then
                        return { x = q.x, y = q.y, z = q.z }, dist
                    end
                end
            end
        end
    end

    return nil
end

local function campDanger(bot, h, party, t)
    if not senses or not h.camp or bot:getZoneID() ~= h.zone or t < (h.dangerAt or 0) or t < (h.campMovedAt or 0) + CAMP_MOVE_WAIT then
        return false
    end

    if d2(bot:getPos(), h.camp) > 20 * 20 then
        return false
    end

    h.dangerAt = t + DANGER_EVERY
    local probe = senses.probe(party) or bot
    local plvl = probe:getMainLvl()
    local zone = bot:getZone()
    -- (2026-12-12) night monsters far too strong about to spawn by the camp: a camp away from them, before they come
    if t >= (h.nightAt or 0) then
        h.nightAt = t + 30
        local night = H.nightRisk(bot:getZoneID(), h.camp, plvl + (DANGER_LEVELS[#party] or 5))
        if night then
            local lvlN = math.min(bot:getMainLvl(), h.huntLvl or 99)
            local campN = findCamp(bot:getZoneID(), lvlN, #party >= 3 and #party or nil, probe, nil, bot:getPos(), H.partyLevels(party, h))
            if campN and not H.nightRisk(bot:getZoneID(), campN, plvl + (DANGER_LEVELS[#party] or 5)) then
                print(string.format("[bots] %s%s moves camp before nightfall: %s spawns near it (the party's weakest is Lv%d)",
                    bot:getName(), #party > 1 and "'s party" or '', night, plvl))
                h.camp, h.phase, h.safeWalk, h.safeWalkAt, h.campMovedAt = campN, 'find', nil, 0, t
                BotHeal(bot:getID(), false)
                walkSafe(bot, h, campN)
                return true
            end

            if not h.nightNoted then
                h.nightNoted = true
                print(string.format("[bots] %s%s would move camp before nightfall (%s), but finds no camp clear of it here",
                    bot:getName(), #party > 1 and "'s party" or '', night))
            end
        end
    end

    local ok, near = pcall(senses.watchers, h.camp, mobsOf(zone), probe, nil, DANGER_MARGIN)
    if not ok then
        return false
    end

    local threat
    for _, m in ipairs(near or {}) do
        if m:getMainLvl() >= plvl + (DANGER_LEVELS[#party] or 5) and (not threat or m:getMainLvl() > threat:getMainLvl()) then
            threat = m
        end
    end

    if not threat then
        return false
    end

    local step, dist = H.stepAside(bot, h, threat, probe, plvl, DANGER_LEVELS[#party] or 5)
    if step then
        print(string.format("[bots] %s%s steps its camp %d yalms away from %s Lv%d (the party's weakest is Lv%d)", bot:getName(),
            #party > 1 and "'s party" or '', dist, threat:getName(), threat:getMainLvl(), plvl))
        h.camp, h.phase, h.safeWalk, h.safeWalkAt = step, 'find', nil, 0
        h.campMovedAt, h.directTo = t - CAMP_MOVE_WAIT + H.STEP_WAIT, step
        BotHeal(bot:getID(), false)
        H.moveTo(bot:getID(), step.x, step.y, step.z)
        return true
    end

    local lvl = math.min(bot:getMainLvl(), h.huntLvl or 99)
    local camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party or nil, probe, nil, bot:getPos(), H.partyLevels(party, h))
    if not camp or d2(camp, threat:getPos()) <= d2(h.camp, threat:getPos()) then
        return false -- (nowhere better: it stays, and fights what comes)
    end

    print(string.format("[bots] %s%s moves camp: %s Lv%d roams too close (the party's weakest is Lv%d)", bot:getName(),
        #party > 1 and "'s party" or '', threat:getName(), threat:getMainLvl(), plvl))
    h.camp, h.phase, h.safeWalk, h.safeWalkAt, h.campMovedAt = camp, 'find', nil, 0, t
    BotHeal(bot:getID(), false)
    walkSafe(bot, h, camp)
    return true
end

-- (2026-12-05: "a monster 5+ levels over its weakest member roaming near its camp AND that the monster is an aggro
-- monster or can chain with the current fighting monster, it steps aside first") in a fight, a far too strong monster
-- of the fought one's link group roaming within its link range: the party steps its camp away from it (H.stepAside),
-- and the member the monster is on walks it there (dragTo), out of that one's link range. Twice a fight at most.
function H.chainWatch(bot, h, party, target, t)
    if not senses or not target or t < (h.chainAt or 0) then
        return false
    end

    h.chainAt = t + DANGER_EVERY
    h.chainDrags = h.chainDrags or {}
    local tid = target:getID()
    if (h.chainDrags[tid] or 0) >= 2 then
        return false
    end

    local probe = senses.probe(party) or bot
    local plvl = probe:getMainLvl()
    local mobs = mobsOf(bot:getZone())
    local function strong(list)
        local best
        for _, m in ipairs(list or {}) do
            if m:getMainLvl() >= plvl + (DANGER_LEVELS[#party] or 5) and (not best or m:getMainLvl() > best:getMainLvl()) then
                best = m
            end
        end
        return best
    end

    local ok, near = pcall(senses.linkers, target, mobs, target:getPos())
    local threat = ok and strong(near)
    if not threat then
        return false
    end

    local okH, holder = pcall(function() return target:getTarget() end)
    local hs = okH and holder and state and state[holder:getID()] and state[holder:getID()].hunt
    if not hs then
        return false
    end

    local step = h.camp and H.stepAside(bot, h, threat, probe, plvl, DANGER_LEVELS[#party] or 5)
    local okS, still = pcall(senses.linkers, target, mobs, step or h.camp)
    if not step or not okS or strong(still) then
        return false -- (nowhere out of its reach close by: the fight goes on where it is)
    end

    h.chainDrags[tid] = (h.chainDrags[tid] or 0) + 1
    h.camp = step
    hs.dragTo, hs.dragUntil = step, t + 25
    print(string.format("[bots] %s%s drags %s away from %s Lv%d (it would link; the party's weakest is Lv%d)", bot:getName(),
        #party > 1 and "'s party" or '', target:getName(), threat:getName(), threat:getMainLvl(), plvl))
    return true
end

-- (2026-12-05, 20:37: a bot "still alone doing nothing standing at the same spot") a member far from its party
-- (back from its Home Point while the party moved camp twice; it only followed the leader 4 yalms, and rested
-- wherever it stood whenever the leader rested): it walks to the leader's camp. No nearer by 5 yalms in CATCH_STUCK
-- seconds (no way on the walking map): it is put at the camp, as a boxed-in party is.
function H.memberCatchUp(bot, h, leader, lh, t)
    local CATCH_FAR, CATCH_STUCK = 20, 45 -- (in here: the main chunk is at Lua's 200-local limit)
    local camp = lh and lh.camp
    if not camp or leader:getZoneID() ~= bot:getZoneID() then
        return false
    end

    local id, p = bot:getID(), bot:getPos()
    if d2(p, camp) <= CATCH_FAR * CATCH_FAR or d2(p, leader:getPos()) <= CATCH_FAR * CATCH_FAR then
        h.catchFrom, h.catchBest = nil, nil
        return false
    end

    local d = math.sqrt(d2(p, camp))
    if not h.catchFrom or d < h.catchBest - 5 then
        h.catchFrom, h.catchBest, h.catchNudged = t, d, nil
    elseif not h.catchNudged and t - h.catchFrom >= 8 then
        h.catchNudged = true -- (2026-12-06: once, before it is put at the camp after CATCH_STUCK s)
        H.nudge(bot, 'to its camp')
    end

    local a = (id % 8) * math.pi / 4
    local slot = { x = camp.x + 2.5 * math.cos(a), y = camp.y, z = camp.z + 2.5 * math.sin(a) }
    if t - h.catchFrom >= CATCH_STUCK then
        h.catchFrom, h.catchBest = nil, nil
        print(string.format("[bots] %s cannot get to its party's camp (%d yalms off): it is put back with it", bot:getName(), d))
        local g = grounded(bot:getZone(), slot)
        if xi.navguard then xi.navguard.setPos(bot, g.x, g.y, g.z, 0, bot:getZoneID(), camp) else bot:setPos(g.x, g.y, g.z, 0, bot:getZoneID()) end
        return true
    end

    if not h.catchSaid then
        h.catchSaid = true
        print(string.format("[bots] %s walks to its party's camp (%d yalms off)", bot:getName(), d))
    end

    BotHeal(id, false)
    walkSafe(bot, h, slot)
    return true
end

-- (2026-12-05) a job ability for a tense moment (bots_chain.lua tactic), once a second in a fight
-- (2026-12-05: "Does the bot tank always provoke when possible as soon as the ability is available?" - 16:56-17:12:
-- no: 16 s from "Provoke ready, a monster on someone else" to Provoke at the median, 44 s at 1 in 10, many never. The
-- tank only looked at its own monster (an add chewing on the healer was not its business), and Provoke kept its own
-- 30 s count from each try, also a pull's Provoke or one out of range that the server refused) the tank asks the server
-- whether Provoke is back (recast id 5), and Provokes its own monster when it is on someone else, else any monster on
-- another member within its reach (16 yalms), the one on a healer first; one asleep is left asleep
local PROVOKE_ID, PROVOKE_RECAST_ID, PROVOKE_REACH = 35, 5, 15.5
local function provokeTurn(bot, h, target, lh, t)
    local ok, ready = pcall(function()
        local war = (bot:getMainJob() == 1 and bot:getMainLvl() >= 5) or (bot:getSubJob() == 1 and (bot:getSubLvl() or 0) >= 5)
        return war and not bot:hasRecast(xi.recast.ABILITY, PROVOKE_RECAST_ID)
    end)
    if not ok or not ready then
        return false
    end

    local id, members = bot:getID(), {}
    for _, m in ipairs(partyBots(bot)) do
        members[m:getID()] = m
    end

    local function onOther(mob)
        local okT, tg = pcall(function()
            return mob:getTarget()
        end)
        return okT and tg ~= nil and tg:getID() ~= id and members[tg:getID()] ~= nil and tg or nil
    end

    local pick, pickScore
    local function consider(mob)
        local victim = mob and mob:isAlive() and onOther(mob)
        if not victim or d2(mob:getPos(), bot:getPos()) > PROVOKE_REACH * PROVOKE_REACH then
            return
        end

        if sleeper and lh and target and mob:getID() ~= target:getID() and sleeper.held(lh, mob, t) then
            return -- (asleep, or being put to sleep: left alone)
        end

        local score = (HEALERS[jobOf(victim)] and 0 or 10) + (target and mob:getID() == target:getID() and 0 or 1)
        if not pick or score < pickScore then
            pick, pickScore = mob, score
        end
    end

    consider(target)
    for _, mob in ipairs(mobsOf(bot:getZone())) do
        if isEnemy(mob) and (not target or mob:getID() ~= target:getID()) then
            consider(mob)
        end
    end

    if not pick then
        return false
    end

    BotAbility(id, PROVOKE_ID, pick)
    local victim = onOther(pick)
    print(string.format('[bots] %s uses Provoke on %s: it was on %s', bot:getName(), pick:getName(), victim and victim:getName() or 'another member'))
    return true
end

H.provokeTurn = function(...) return provokeTurn(...) end

local function tacticTurn(bot, h, target)
    if not chain or not chain.tactic or not BotAbility then
        return false
    end

    local t = now()
    if t < (h.tacticLook or 0) then
        return false
    end

    h.tacticLook = t + 1
    local lh = partyHunt(bot, h)
    local low = 0
    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() and m:getHPP() < 35 then
            low = low + 1
        end
    end

    local tank = bot:getPartySize() > 1 and partyTank(bot) or nil
    local isTank = tank ~= nil and tank:getID() == bot:getID()
    local onOther = false
    if isTank and target then
        local ok, tg = pcall(function()
            return target:getTarget()
        end)
        onOther = ok and tg ~= nil and tg:getID() ~= bot:getID() and tg:getObjType() == xi.objType.PC
    end

    if isTank and provokeTurn(bot, h, target, lh, t) then
        return true
    end

    -- (Provoke is provokeTurn's now: the tactic table does the rest)
    local ok, id, name = pcall(chain.tactic, bot, h, { low = low, isTank = isTank, onOther = false, bad = lh.bad == true }, t)
    if not ok or not id then
        return false
    end

    -- Divine Seal / Defender / Sentinel / Convert / Elemental Seal on itself; Provoke on the monster
    BotAbility(bot:getID(), id, id == 35 and target or bot)
    print(string.format('[bots] %s uses %s%s', bot:getName(), name, id == 35 and (' on ' .. target:getName() .. ': it was on another member') or ''))
    return true
end

-- its 2-hour, when the fight goes badly
local function twoHourTurn(bot, h)
    if not chain or not BotAbility then
        return false
    end

    local lh = partyHunt(bot, h)
    if lh.bad ~= true then
        return false -- (the usual case: nothing to count)
    end

    local low = 0
    for _, m in ipairs(partyBots(bot)) do
        if m:isAlive() and m:getZoneID() == bot:getZoneID() and m:getHPP() < 40 then
            low = low + 1
        end
    end

    local t = now()
    local ok, ability = pcall(chain.twoHour, bot, h, lh.bad == true, low, t)
    if not ok or not ability then
        return false
    end

    chain.twoHourUsed(h, t)
    BotAbility(bot:getID(), ability, bot)
    print(string.format('[bots] %s uses its 2-hour: the fight goes badly', bot:getName()))
    return true
end

-- (2026-12-05: a party died to a Hill Lizard in Valkurm: "The lizard started attacking the white mage. The
-- white mage keeps moving more and more ... the party follows the lizard, and now 4 lizards and 2 sand bats are killing
-- them all") a mage at the back followed the monster at BACK_LINE: with a real player in the zone the server holds such a
-- follower exactly that far from the monster (bots.cpp reserveCombatPosition), so a monster that turned on it pushed it
-- back and back, through the other monsters, and the melee ran after. Now, as players did and as the bots in your party
-- and the squad mates do (bots.lua casterTurn): a monster on it, or within its casting reach: it stands where it is and
-- casts; farther: it walks in once, to BACK_LINE on its own line, and stops.
local CAST_REACH = 19 -- yalms: a little inside the game's 20.4 for spells
local LEASH      = 25 -- yalms from the camp a member follows a monster that is on someone else

local function backLineTurn(bot, h, target)
    local id = bot:getID()
    local onMe = false
    pcall(function()
        local t = target:getTarget()
        onMe = t ~= nil and t:getID() == id
    end)
    if not onMe and type(BotFoesOn) == 'function' then
        local ok, n = pcall(BotFoesOn, id)
        onMe = ok and type(n) == 'number' and n > 0
    end

    local d = math.sqrt(d2(target:getPos(), bot:getPos()))
    if onMe or d <= CAST_REACH then
        if BotIsMoving(id) and (onMe or not h.walkIn or d <= BACK_LINE + 1) then
            BotStop(id) -- (also ends a follow of the monster left from before)
        end

        if not BotIsMoving(id) then
            h.walkIn = nil
        end

        return
    end

    if not BotIsMoving(id) then
        local tp, bp = target:getPos(), bot:getPos()
        local k = BACK_LINE / math.max(d, 0.1)
        h.walkIn = H.moveTo(id, tp.x + (bp.x - tp.x) * k, tp.y, tp.z + (bp.z - tp.z) * k) or nil
        if not h.walkIn then
            BotFollow(id, target, BACK_LINE) -- (no way along its own line: as before)
        end
    end
end

H.backLineTurn = function(...) return backLineTurn(...) end

local function fightTurn(bot, h, target)
    local id = bot:getID()
    -- (2026-12-05) H.chainWatch: the monster is on it, a linking one close: it walks it to the new spot first
    if h.dragTo then
        local okT, onMe = pcall(function()
            local tg = target:getTarget()
            return tg ~= nil and tg:getID() == id
        end)
        if now() > (h.dragUntil or 0) or not (okT and onMe) or d2(bot:getPos(), h.dragTo) <= 2 * 2 then
            h.dragTo, h.dragSent = nil, nil
        else
            if h.dragSent ~= h.dragTo or not BotIsMoving(id) then
                h.dragSent = h.dragTo
                H.moveTo(id, h.dragTo.x, h.dragTo.y, h.dragTo.z)
            end

            return
        end
    end

    local inParty = bot:getPartySize() > 1
    -- in a party a WHM / BLM / BRD / SMN stays back and casts, as it does in your party (it used to run into melee)
    local back = inParty and partyPlay and partyPlay.stayBack(bot) or false
    if back then
        -- (2026-12-16, the 14:42 session: Black Mages in bot parties never nuked - a Lv17 one stood a whole hour at full MP
        -- and cast nothing) one that
        -- stays back engages too, as it does in your party and as a squad mate does (bots.lua: "a mage that does not melee
        -- engages too ... the gambit engine runs its fight rules, with the monster as its target, only while it is engaged"):
        -- not engaged, the engine ran only its support rules (cures, -na), never a nuke, Dia or Paralyze. It keeps its place
        -- at the back (backLineTurn) and does not melee.
        -- The shared attack (xi.bots.attackTurn) is used when the server has it, as for the bots that melee.
        if partyPlay and partyPlay.ENGINE and bot:getGambitsEnabled() then
            if xi.bots.attackTurn then
                xi.bots.attackTurn(bot, h, target)
            elseif not (xi.bots.isCasting and xi.bots.isCasting(bot)) and
                (h.attacking ~= target:getID() or (not bot:isEngaged() and now() >= (h.attackAt or 0))) then
                h.attackAt = now() + 3
                h.attacking = BotAttack(id, target) and target:getID() or nil
            end
        end

        backLineTurn(bot, h, target)
    else
        -- the attack is sent again (every 3 s) until the server really has the bot engaged: a refused packet
        -- (it was resting, stunned, asleep ...) used to leave it next to the monster doing nothing for the whole fight
        xi.bots.attackTurn(bot, h, target)

        -- (2026-12-05: "when the tank loses enmity and while waiting for provoke to recharge, other members don't
        -- move at all and stay within their camp") a monster LEASH yalms or more from the camp, on someone else: the
        -- member holds the camp instead of running after it (no chase through the other monsters). On it: it fights.
        local leashed = false
        if inParty and h.camp and not h.pullPhase and d2(target:getPos(), h.camp) > LEASH * LEASH then
            local okT, onMe = pcall(function()
                local t = target:getTarget()
                return t ~= nil and t:getID() == id
            end)
            leashed = not (okT and onMe)
        end

        if leashed then
            if BotIsMoving(id) then
                BotStop(id)
            end
        elseif not (xi.bots.thiefTurn and xi.bots.thiefTurn(bot, target)) then
            BotFollow(id, target, MELEE_STOP)
        end
    end

    -- the server only lets a character swing at, weapon skill or cast on something it faces
    if not BotIsMoving(id) then
        pcall(function()
            bot:lookAt(target:getPos())
        end)
    end

    -- a pet job: its pet is out and goes for the same monster (wyvern, jug pet, avatar + Blood Pact, automaton)
    if pets then
        pcall(pets.fight, bot, h, target)
    end

    -- (2026-12-05, stage 4) a skillchain just formed: a mage bursts it; the fight goes badly: its 2-hour; a tense
    -- moment: Divine Seal, Provoke by the tank, Defender, Sentinel, Convert, Elemental Seal
    -- (unified gambits) a bot the gambit engine runs bursts through its rules ("Magic burst"): only the party's tactics
    -- (2-hours, Provoke by the tank, Defender, Sentinel ...) stay here, as abilities a recast keeps from doubling
    local engineOn = bot:getGambitsEnabled()
    if
        (not engineOn and burstTurn(bot, h, target)) or twoHourTurn(bot, h) or tacticTurn(bot, h, target)
    then
        return
    end

    -- its job abilities and spells, from the same job profiles the squad mates use. (This used to run only in a
    -- party: a bot hunting alone never used Berserk, Boost, Provoke, its buffs ... at all.)
    -- (unified gambits) a bot hunting alone runs the gambit engine too, as its own leader (P.ENGINE_SOLO = false: the
    -- old Lua job profile, as before)
    local soloLeader = (partyPlay and partyPlay.ENGINE_SOLO ~= false) and bot or nil
    if
        partyPlay and partyPlay.act(bot, h, inParty and bot:getPartyLeader() or soloLeader, target)
    then
        return
    end

    if healTurn(bot, h) then
        return
    end

    -- (2026-12-05, stage 4) with a party: open or close a skillchain, or hold its TP for one
    local ws = (not back) and teamWeaponSkill(bot, h, target) or nil
    if ws then
        BotWeaponSkill(id, ws, target)
        h.wsWait = now() + 5
        return
    end

    -- a mage nukes now and then (not every chance: MP for cures and the next fight)
    if NUKERS[jobOf(bot)] and now() >= (h.castWait or 0) and bot:getMPP() >= 45 and math.random() < 0.35 then
        local spell = bestSpell(bot, NUKES)
        if spell then
            BotCast(id, spell, target)
            h.castWait = now() + rnd(8, 14)
        end
    end
end

-- a monster attacking this bot (it has to fight back, even when resting)
local function attacker(bot, zone)
    for _, mob in ipairs(mobsOf(zone)) do
        local ok, t = pcall(function()
            return mob:isEngaged() and mob:getTarget()
        end)
        if ok and t and t:getID() == bot:getID() and mob:isAlive() then
            return mob
        end
    end

    return nil
end

-- (2026-12-05: "a goblin aggroed them and they still went to pull a bat") the party's fight: a monster on any
-- member of the party (or a member's pet), not only on this bot. The leader looks once every THREAT_EVERY seconds (or at
-- once when it is hurt) and keeps the answer in its hunt state, where the members read it: one look per party, not one
-- per bot. SquadPartyFoes (squad.cpp, the squad camp's own rule) does it in one call; without it, one pass over the
-- area's monsters (cached for 3 s by mobsOf). Returns the monster, nearest to `anchor` first, or nil.
local THREAT_EVERY = 2
-- (2026-12-05: "while they walk towards their camp place, if they pull even one aggro monster, they will try to fight
-- it if it's in their level range, maybe max 6-7 levels higher, and if the monster is too high, they keep walking
-- towards the camp, sacrificing one member that will have to come back") on its way to its camp (the leader 20+ yalms
-- from it), a monster more than TRAVEL_FIGHT levels over the weakest member is not the party's fight: the member it is on
-- fights it alone, the others walk on. (On the leader: the party fights, it follows its leader.)
local TRAVEL_FIGHT = 6
local function passBy(leader, lh, mob)
    if not lh or not lh.camp or not mob or lh.phase == 'fight' or d2(leader:getPos(), lh.camp) <= 20 * 20 then
        return false
    end

    local ok, onLeader = pcall(function()
        local t = mob:getTarget()
        return t ~= nil and t:getID() == leader:getID()
    end)
    if ok and onLeader then
        return false
    end

    local weakest = senses and senses.probe(partyBots(leader)) or leader
    return mob:getMainLvl() > weakest:getMainLvl() + TRAVEL_FIGHT
end

H.passBy = passBy
local function partyThreat(bot, h, t, anchor)
    local THREAT_REACH = 50 -- yalms around the camp: as far as a puller goes out (CAMP_RADIUS) and a bit (in here: the
                            -- main chunk is at Lua's 200-local limit)
    if t < (h.threatAt or 0) then
        local m = h.threatId and GetMobByID(h.threatId) or nil
        return (m and m:isAlive()) and m or nil
    end

    h.threatAt, h.threatId = t + THREAT_EVERY, nil
    local a = anchor or bot:getPos()
    local mob
    local f = rawget(_G, 'SquadPartyFoes')
    if type(f) == 'function' then
        local ok, n, _, targ = pcall(f, bot, a.x, a.y or 0, a.z, THREAT_REACH)
        if ok and type(n) == 'number' and n > 0 and type(targ) == 'number' and targ > 0 then
            mob = GetMobByID(0x1000000 + bot:getZoneID() * 4096 + targ)
        end
    else
        local ids = {}
        for _, m in pairs(bot:getParty() or {}) do
            ids[m:getID()] = true
        end

        local bestD
        for _, m in ipairs(mobsOf(bot:getZone())) do
            local ok, tg = pcall(function()
                return m:isEngaged() and m:getTarget()
            end)
            if ok and tg and ids[tg:getID()] and m:isAlive() and isEnemy(m) then
                local d = d2(m:getPos(), a)
                if d <= THREAT_REACH * THREAT_REACH and (not bestD or d < bestD) then
                    mob, bestD = m, d
                end
            end
        end
    end

    if mob and mob:isAlive() then
        h.threatId = mob:getID()
        return mob
    end

    return nil
end

-- a monster on this bot itself. BotFoesOn (bots.cpp) counts them cheaply; the pass over the area's monsters that finds
-- which one only runs when there is one. (A party member used to make that pass every second, fight or no fight.)
local function foeOn(bot, zone)
    if type(BotFoesOn) == 'function' then
        local ok, n = pcall(BotFoesOn, bot:getID())
        if ok and n == 0 then
            return nil
        end
    end

    return attacker(bot, zone)
end

-- MP counts for resting only when the main or support job casts (and with some MP to speak of). A Monk/Thief with
-- 2 MP from its Bastokan Knuckles stood at 1 of 2, which resting never refills for those jobs: its party waited for
-- 90% and sat for good.
function H.usesMP(m)
    -- WHM, BLM, RDM, PLD, DRK, SMN, BLU, SCH
    local casters = { [3] = true, [4] = true, [5] = true, [7] = true, [8] = true, [15] = true, [16] = true, [20] = true }
    local ok, yes = pcall(function()
        local main = casters[m:getMainJob()]
        local sub  = casters[m:getSubJob()] and (m:getSubLvl() or 0) > 0

        return m:getMaxMP() >= 10 and (main or sub) and true or false
    end)

    return ok and yes
end

local REST_MAX = 5 * 60 -- seconds: a party rest never lasts longer (a member that cannot get there does not hold it)

-- (2026-12-12) the 12:12 session: Lv5-9
-- bots alone pulled again 2-3 s after a kill at 57-67% HP (the party rule below: rest only under 55%), two of them won
-- against a Forest Funguar and died to its poison right after; 87 of the 132 deaths of bots alone were Lv5-9. Alone (a
-- party of one, its pet aside): it rests under SOLO_REST_BELOW of its HP or MP, up to full, and while it is poisoned (no
-- pull before the poison wears off: resting outheals it).
H.SOLO_REST_BELOW = 95
H.SOLO_REST_UNTIL = 100
function H.poisoned(m)
    local ok, yes = pcall(function()
        return m:hasStatusEffect(xi.effect.POISON)
    end)
    return ok and yes == true
end

local function needsRest(bot, list)
    if #list == 1 then
        local m = list[1]
        return m:getHPP() < H.SOLO_REST_BELOW or (H.usesMP(m) and m:getMPP() < H.SOLO_REST_BELOW) or H.poisoned(m)
    end

    for _, m in ipairs(list) do
        if
            m:getHPP() < REST_BELOW_HP or
            (H.usesMP(m) and m:getMPP() < REST_BELOW_MP)
        then
            return true
        end
    end

    return false
end

local function rested(list)
    if #list == 1 then
        local m = list[1]
        return m:getHPP() >= H.SOLO_REST_UNTIL and (not H.usesMP(m) or m:getMPP() >= H.SOLO_REST_UNTIL) and not H.poisoned(m)
    end

    for _, m in ipairs(list) do
        if
            m:getHPP() < REST_UNTIL_HP or
            (H.usesMP(m) and m:getMPP() < REST_UNTIL_MP)
        then
            return false
        end
    end

    return true
end

H.needsRest, H.rested = needsRest, rested

-- (2026-12-04) a mage with nothing to shoot pulls with a spell from range, as players did (Dia, Stone, Banish)
local PULL_SPELLS = { 'dia', 'stone', 'banish' }

local function pullSpell(bot)
    if bot:getMP() < 10 then
        return nil
    end

    return bestSpell(bot, PULL_SPELLS)
end

H.pullSpell = pullSpell

-- (2026-12-05, stage 2) a Warrior, or a tank with Warrior as its support job, with nothing to shoot pulls with
-- Provoke (no MP, a 30 s recast), as players did
local PROVOKE_RANGE  = 15
local PROVOKE_RECAST = 30
local JOB_WAR, PROVOKE_LVL = 1, 5

local function canProvoke(bot, h)
    if not BotAbility or (h and now() < (h.provokeAt or 0)) then
        return false
    end

    local ok, yes = pcall(function()
        return (bot:getMainJob() == JOB_WAR and bot:getMainLvl() >= PROVOKE_LVL) or
            (bot:getSubJob() == JOB_WAR and (bot:getSubLvl() or 0) >= PROVOKE_LVL)
    end)
    return ok and yes == true
end

H.canProvoke = canProvoke

-- (2026-12-04) who pulls for a bot party: a ranged weapon it can shoot (a bow or a gun with ammunition, a throwing
-- weapon) first, then the jobs players pulled with, mages last. Lower is better.
local SKILL_ARCHERY, SKILL_MARKSMANSHIP, SKILL_THROWING = 25, 26, 27
local PULL_JOB = { THF = 1, RNG = 1, NIN = 1, WAR = 2, PLD = 2, COR = 2, DRK = 3, SAM = 3, MNK = 3, DRG = 3, BST = 3, BLU = 4, PUP = 4,
                   RDM = 5, BRD = 5, SMN = 6, BLM = 6, WHM = 7 }

local function canShoot(bot)
    if not BotShoot or not xi.slot or xi.slot.RANGED == nil or xi.slot.AMMO == nil then
        return false
    end

    local ok, yes = pcall(function()
        local ranged, ammo = bot:getEquipID(xi.slot.RANGED), bot:getEquipID(xi.slot.AMMO)
        if ranged ~= 0 then
            local skill = bot:getWeaponSkillType(xi.slot.RANGED)
            if skill == SKILL_ARCHERY or skill == SKILL_MARKSMANSHIP then
                return ammo ~= 0 -- (a bow or a gun shoots only with arrows / bullets on)
            end

            return skill == SKILL_THROWING
        end

        return ammo ~= 0 and bot:getWeaponSkillType(xi.slot.AMMO) == SKILL_THROWING -- (shuriken, pebbles ...)
    end)
    return ok and yes == true
end

H.canShoot = canShoot

local function pullScore(bot)
    local s = PULL_JOB[jobOf(bot)] or 5
    if canShoot(bot) then
        return s - 10
    end

    return s - ((pullSpell(bot) or canProvoke(bot)) and 4 or 0)
end

-- the best puller of a party being formed (the first one picked when it is a tie: nothing changes then)
local function bestPuller(first, others)
    local best, bestScore = first, pullScore(first)
    for _, m in ipairs(others) do
        local s = pullScore(m)
        if s < bestScore then
            best, bestScore = m, s
        end
    end

    return best
end

H.bestPuller = bestPuller

-----------------------------------
-- (2026-12-04) the pull passes on, as in a player party. Between two fights the leader looks at who pulls best now
-- and hands the party lead (camp, timer, level) to that member; it stays on as a member:
--   * it has nothing left to pull with at range (out of arrows, no MP for its spell): to the best one that can, and
--     when nobody can shoot any more, to a mage that pulls with a spell
--   * it pulls with a spell and a member can shoot: to that member
--   * its rounds run low (under AMMO_LOW): to a member with more
--   * two or more with a boomerang or a chakram (no rounds to run out): they take turns, every few pulls
-- Never in a Level Sync party (the sync is its leader's own) and never with a real player in the party.
-----------------------------------
local PASS_CHECK = 20       -- seconds between two looks
local TURN_PULLS = { 3, 6 } -- pulls before a boomerang thrower lets the next one pull
local gearModule

local function rounds(bot)
    if not canShoot(bot) then
        return 0
    end

    if gearModule == nil then
        local ok, g = pcall(require, 'modules/custom/lua/bots_gear')
        gearModule = (ok and type(g) == 'table' and g.pullRounds) and g or false
    end

    if not gearModule then
        return math.huge -- (no gear module: anything it can shoot with counts as enough)
    end

    local ok, n = pcall(gearModule.pullRounds, bot)
    return (ok and n) or 0
end

H.rounds = rounds

local function handOff(bot, st, h, heir, why)
    local id, t = bot:getID(), now()
    local hst = state[heir:getID()]
    if not hst or not BotMakeLeader or not BotMakeLeader(id, heir:getName()) then
        return false
    end

    local nl = bot:getPartyLeader()
    if not nl or nl:getID() ~= heir:getID() then
        return false
    end

    if h.target then
        claimed[h.target] = nil
    end

    hst.hunt = { zone = h.zone, camp = h.camp, phase = 'find', untilT = h.untilT, scanAt = t + 5, lastHP = 0, leaderOf = true,
                 huntLvl = h.huntLvl, size = h.size, passAt = t + PASS_CHECK * 3, turnPulls = rnd(TURN_PULLS[1], TURN_PULLS[2]),
                 errandDone = hst.hunt and hst.hunt.errandDone or nil,
                 -- (a lent lead stays lent when it passes on: the fallen leader still gets it back)
                 tempFor = h.tempFor ~= heir:getID() and h.tempFor or nil }
    st.hunt = { zone = h.zone, camp = h.camp, phase = 'find', untilT = h.untilT, errandDone = h.errandDone }
    print(string.format('[bots] %s hands the pull to %s (%s)', bot:getName(), heir:getName(), why))
    return true
end

-- between two fights: true when it handed the lead on (it is a member from now on)
local function maybePass(bot, st, h, party, t)
    if #party < 2 or h.sync or bot:isEngaged() or t < (h.passAt or 0) then
        return false
    end

    h.passAt = t + PASS_CHECK
    for _, m in pairs(bot:getParty() or {}) do
        if m:getObjType() == xi.objType.PC and not BotIsBot(m:getID()) then
            return false
        end
    end

    local mine = rounds(bot)
    local mySpell = pullSpell(bot) ~= nil
    local shooters, spellers = {}, {}
    for _, m in ipairs(party) do
        if m:getID() ~= bot:getID() and state[m:getID()] and m:isAlive() and m:getZoneID() == bot:getZoneID() then
            local r = rounds(m)
            if r > 0 then
                shooters[#shooters + 1] = { m = m, r = r }
            elseif pullSpell(m) then
                spellers[#spellers + 1] = m
            end
        end
    end

    table.sort(shooters, function(a, b)
        if a.r ~= b.r then
            return a.r > b.r
        end

        return pullScore(a.m) < pullScore(b.m)
    end)

    local best = shooters[1]
    if mine == 0 and not mySpell then
        if best then
            return handOff(bot, st, h, best.m, 'nothing left to pull with')
        elseif spellers[1] then
            return handOff(bot, st, h, spellers[1], 'nobody can shoot any more: a spell pull')
        end
    elseif mine == 0 and best and best.r >= GR_AMMO_LOW then
        return handOff(bot, st, h, best.m, 'it can shoot')
    elseif mine > 0 and mine < GR_AMMO_LOW and best and best.r > mine then
        return handOff(bot, st, h, best.m, string.format('low on ammunition: %d left', mine))
    elseif mine == math.huge and (h.pulls or 0) >= (h.turnPulls or TURN_PULLS[2]) then
        local turn = {}
        for _, s in ipairs(shooters) do
            if s.r == math.huge then
                turn[#turn + 1] = s.m
            end
        end

        if #turn > 0 then
            return handOff(bot, st, h, pick(turn), 'taking turns')
        end

        h.pulls = 0
    end

    return false
end

H.maybePass = maybePass

-- a ranged pull: walks up to SHOOT_RANGE, then shoots (or Provokes, or casts its pull spell) until the monster comes.
-- Returns false when it gives up (nothing lands: no line of sight, out of ammo or MP ...) and pulls by hand instead.
local function rangedPullTurn(bot, h, target, t)
    local id = bot:getID()
    local shoot = canShoot(bot)
    local provoke = not shoot and canProvoke(bot, h)
    local range = (provoke and PROVOKE_RANGE) or SHOOT_RANGE
    if d2(target:getPos(), bot:getPos()) > range * range then
        if not BotIsMoving(id) then
            BotFollow(id, target, range - 3)
        end

        return true
    end

    if t < (h.shotAt or 0) then
        return true
    end

    local spell = not shoot and not provoke and pullSpell(bot) or nil
    if (h.shots or 0) >= SHOOT_TRIES or not (shoot or provoke or spell) then
        h.pullRanged = nil
        return false
    end

    BotStop(id)
    h.shots, h.shotAt = (h.shots or 0) + 1, t + (spell and 6 or 4)
    if spell then
        BotCast(id, spell, target)
    elseif provoke then
        h.provokeAt = t + PROVOKE_RECAST
        BotAbility(id, (xi.jobAbility and xi.jobAbility.PROVOKE) or 35, target)
    else
        BotShoot(id, target)
    end

    return true
end

-- (2026-12-05, stage 2) walks the next point of a way around aggressive monsters (bots_senses.lua route): true while
-- there is a point left to walk to. A point it cannot reach (it stops short, again and again) is left out.
local ROUTE_REACHED = 3
local ROUTE_TRIES   = 6

local function walkRoute(bot, list)
    if not list then
        return false
    end

    local id = bot:getID()
    while list[1] and d2(bot:getPos(), list[1]) <= ROUTE_REACHED * ROUTE_REACHED do
        table.remove(list, 1)
        list.tries = 0
    end

    local p = list[1]
    if not p then
        return false
    end

    if not BotIsMoving(id) then
        list.tries = (list.tries or 0) + 1
        if list.tries > ROUTE_TRIES then
            table.remove(list, 1)
            list.tries = 0
            return walkRoute(bot, list)
        end

        H.moveTo(id, p.x, p.y, p.z)
    end

    return true
end

-- (2026-12-05, after the first evening with the combat log: 17 of 51 bots that fell were attacked while walking or
-- resting, mostly by goblins 5+ levels up) a walk to its camp goes around the aggressive monsters too, as the pulls
-- do. The way is planned once (again after WALK_REPLAN s, monsters roam); no way around: straight, as before.
local WALK_REPLAN = 10

-- (2026-12-16, the 13:15 session: 33 bots fell 200+ yalms from their camp, twice as many as the session before: a
-- Malboro Lv27 in Pashhow killed 11 of two Lv13-19 parties walking 800 yalms to their camp, and White Mages walking back
-- alone from their Home Point fell to goblins and a Bogy on the way. The way around was planned once at the start of a
-- walk, from where the monsters stood then, or not at all on a long one) on every walk it looks ahead as
-- a player does: every LOOK_EVERY s, the next LOOK_AHEAD yalms of its way; an aggressive monster that would attack it
-- there (bots_senses.lua watchers: its notice range, "too weak" left out) and it walks around it (a short way past it,
-- S.route); no way around, it stops and waits up to LOOK_WAIT s for the monster to move on, then goes on.
H.LOOK_EVERY = 2
H.LOOK_AHEAD = 40
H.LOOK_PAST  = 15
H.LOOK_WAIT  = 30
H.LOOK_STEP  = 5

-- the first aggressive monster that would notice it on the next LOOK_AHEAD yalms from `pos` towards `toward`: mob, the
-- distance along the way to it
function H.lookAheadFoe(bot, pos, toward, mobs)
    local dx, dz = toward.x - pos.x, toward.z - pos.z
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 1 then
        return nil
    end

    local reach = math.min(len, H.LOOK_AHEAD)
    -- (only the monsters near enough to matter: one distance check each, the senses only for those)
    local near, far2 = {}, (reach + 60) ^ 2
    for _, m in ipairs(mobs) do
        local okP, mp = pcall(function()
            return m:getPos()
        end)
        if okP and mp and d2(mp, pos) <= far2 then
            near[#near + 1] = m
        end
    end

    if #near == 0 then
        return nil
    end

    mobs = near
    for k = 0, math.ceil(reach / H.LOOK_STEP) do
        local f = math.min(k * H.LOOK_STEP, reach) / len
        local p = { x = pos.x + dx * f, y = pos.y, z = pos.z + dz * f }
        local ok, list = pcall(senses.watchers, p, mobs, bot)
        if ok and list and list[1] then
            return list[1], f * len
        end
    end

    return nil
end

-- true: it waits this turn (a monster in the way, no way around yet)
function H.lookAhead(bot, h, dest)
    if not senses or type(senses.watchers) ~= 'function' then
        return false
    end

    local t = now()
    if h.lookWaitUntil and t >= h.lookWaitUntil then
        h.lookWaitUntil, h.lookSkipUntil = nil, t + H.LOOK_WAIT -- (waited long enough: it goes on, and looks again later)
        return false
    end

    if t < (h.lookAt or 0) or t < (h.lookSkipUntil or 0) then
        return h.lookWaitUntil ~= nil
    end

    h.lookAt = t + H.LOOK_EVERY
    local zone = bot:getZone()
    if not zone then
        return false
    end

    local mobs = mobsOf(zone)
    local pos = bot:getPos()
    local w = h.safeWalk
    local toward = (w and w.route and w.route[1]) or dest
    local foe, along = H.lookAheadFoe(bot, pos, toward, mobs)
    if not foe then
        if h.lookWaitUntil then
            h.lookWaitUntil = nil -- (it moved on: the way is clear)
        end

        return false
    end

    -- a short way around it: to a point LOOK_PAST yalms beyond it on the way (or the destination, if nearer)
    local dx, dz = dest.x - pos.x, dest.z - pos.z
    local len = math.sqrt(dx * dx + dz * dz)
    local r = 15
    pcall(function()
        r = senses.noticeRange(senses.info(foe))
    end)
    local past = math.min(len, along + r + H.LOOK_PAST)
    local goal = len > 0 and { x = pos.x + dx * past / len, y = dest.y, z = pos.z + dz * past / len } or dest
    local nav = function(p)
        local okN, yes = pcall(function()
            return zone:isNavigablePoint(p)
        end)
        return okN and yes == true
    end
    local ok, way = pcall(senses.route, pos, goal, mobs, bot, nil, nav)
    local name = foe:getName()
    if ok and way and #way > 0 then
        h.directTo = nil
        h.safeWalk = { dest = { x = dest.x, y = dest.y, z = dest.z }, route = way }
        h.lookWaitUntil = nil
        if h.lookSaid ~= foe:getID() then
            h.lookSaid = foe:getID()
            print(string.format('[bots] %s walks around %s Lv%d on its way', bot:getName(), name, foe:getMainLvl()))
        end

        BotStop(bot:getID())
        return false
    end

    if not h.lookWaitUntil then
        h.lookWaitUntil = t + H.LOOK_WAIT
        print(string.format('[bots] %s stops: %s Lv%d is in its way and there is no way around; it waits for it to move on',
            bot:getName(), name, foe:getMainLvl()))
    end

    BotStop(bot:getID())
    return true
end

walkSafe = function(bot, h, dest)
    local id = bot:getID()
    if H.lookAhead(bot, h, dest) then
        return
    end
    -- (2026-12-05, 17:09: a party "running around trying to find a camp": the way around the aggressive
    -- monsters was planned again every WALK_REPLAN s, each time another way through Valkurm's roaming goblins, so it
    -- zigzagged and never got nearer) one plan per destination, walked to its end, then straight on; a camp the
    -- server's path finder already said it can walk to (h.directTo) is walked to on that way, no detours
    if h.directTo and d2(h.directTo, dest) < 1 then
        if not BotIsMoving(id) then
            H.moveTo(id, dest.x, dest.y, dest.z)
        end

        return
    end

    local w = h.safeWalk
    if w and d2(w.dest, dest) < 1 then
        if not walkRoute(bot, w.route) and not BotIsMoving(id) then
            H.moveTo(id, dest.x, dest.y, dest.z) -- (the way around walked, or given up: straight on)
        end

        return
    end

    if senses and now() >= (h.safeWalkAt or 0) then
        h.safeWalkAt = now() + WALK_REPLAN
        local zone = bot:getZone()
        local ok, way = pcall(senses.route, bot:getPos(), dest, zone and mobsOf(zone) or {}, bot, nil, function(p)
            local okN, yes = pcall(function()
                return zone:isNavigablePoint(p)
            end)
            return okN and yes == true
        end)
        if ok and way and #way > 1 then
            local route = {}
            for k = 1, #way - 1 do
                route[k] = way[k]
            end

            h.safeWalk = { dest = { x = dest.x, y = dest.y, z = dest.z }, route = route }
            if walkRoute(bot, route) then
                return
            end
        end
    end

    h.safeWalk = nil
    if not BotIsMoving(id) then
        H.moveTo(id, dest.x, dest.y, dest.z)
    end
end

-----------------------------------
-- (2026-12-05, stage 3) the monsters on the party (one pass over the area's monsters, cached 3 s), and the adds
-----------------------------------
local function foesOnParty(bot, party)
    local ids, out = {}, {}
    for _, m in ipairs(party) do
        ids[m:getID()] = true
    end

    for _, m in ipairs(mobsOf(bot:getZone())) do
        local ok, tg = pcall(function()
            return m:isAlive() and m:isEngaged() and m:getTarget()
        end)
        if ok and tg and ids[tg:getID()] and isEnemy(m) then
            out[#out + 1] = m
        end
    end

    return out
end

-- once a second in a fight: an add on the party is put to sleep while the party fights `target`
local function sleepTurn(bot, h, party, target, t)
    if (not sleeper and not chain) or t < (h.sleepAt or 0) then
        return
    end

    h.sleepAt = t + 1
    local foes = foesOnParty(bot, party)
    -- (2026-12-05, stage 4) does the fight go badly? (the members read it: weapon skills at once, 2-hours)
    if chain then
        local here, held = {}, 0
        for _, m in ipairs(party) do
            if m:getZoneID() == bot:getZoneID() then
                here[#here + 1] = m
            end
        end

        for _, m in ipairs(foes) do
            if m:getID() ~= target:getID() and sleeper and sleeper.held(h, m, t) then
                held = held + 1
            end
        end

        local ok, bad = pcall(chain.badFight, here, foes, held, target, #party)
        local was = h.bad
        h.bad = ok and bad == true or nil
        if h.bad and not was then
            print(string.format('[bots] %s%s: the fight goes badly (weapon skills at once, 2-hours)', bot:getName(), #party > 1 and '\'s party' or ''))
        end
    end

    if not sleeper or (#foes < 2 and not h.cc) then
        return
    end

    local ok, err = pcall(sleeper.turn, h, party, foes, target, t, function(line)
        print('[bots] ' .. line)
    end)
    if not ok then
        print('[bots] sleeping adds failed: ' .. tostring(err))
    end
end

-- a monster the party leaves alone for now: asleep (or being slept) while the party's target lives
local function heldAdd(lh, mob, t)
    if not sleeper or not lh or not mob or lh.target == mob:getID() then
        return false
    end

    local main = lh.target and GetMobByID(lh.target)
    return main ~= nil and main:isAlive() and sleeper.held(lh, mob, t)
end

H.heldAdd = heldAdd

-----------------------------------
-- (2026-12-04) a bot falls in a party
-----------------------------------
-- who leads while the leader is down: the best puller standing (bots-smart-pullranged), else anyone but a healer
local function standIn(list)
    if H.bestPuller then
        return H.bestPuller(list[1], list)
    end

    for _, m in ipairs(list) do
        if not HEALERS[jobOf(m)] then
            return m
        end
    end

    return list[1]
end

-- a member is down or away (on its run back from its Home Point): the party pulls on only while those standing here
-- still have a puller (the leader itself), a healer and a tank - each one the party set out with. Else it holds the
-- camp (it rests, and fights what comes at it) until the missing ones are back.
local function canCarryOn(bot, party)
    local had, have, short = {}, {}, false
    for _, m in ipairs(party) do
        local j = jobOf(m)
        local role = TANK_JOBS[j] and 'tank' or (HEAL_JOBS[j] and 'healer') or nil
        local ms = state[m:getID()]
        local here = m:isAlive() and m:getZoneID() == bot:getZoneID() and not (ms and ms.hunt and ms.hunt.backAt)
        if role then
            had[role] = true
            have[role] = have[role] or here
        end

        short = short or not here
    end

    return not short or ((not had.tank or have.tank) and (not had.healer or have.healer))
end
H.canCarryOn = canCarryOn

-- returns 'zoning' when the bot changes area, 'home' when it stopped hunting and should go home
-- (2026-12-06: "a safeguard for 'a way does NOT exist' ... if it happens x amount of time, choose any camping
-- spot, or change zone completely") NO_WAY_MOVE pulls in a row it could not get to (Ordelles Caves: monsters on another
-- level of the cave, a few yalms away). Each time, one step further: 1) a new camp near where it stands, 2) a camp
-- anywhere in the zone, 3) another zone of its band (a bot alone ends this hunt). A pull that lands starts it over.
-- Returns 'zoning' when the party left the zone, else nil.
function H.noWayEscape(bot, st, h, why)
    local party = partyBots(bot)
    local lvl = math.min(bot:getMainLvl(), h.huntLvl or 99)
    local probe = senses and senses.probe(party)
    local who = bot:getName() .. (#party > 1 and "'s party" or '')
    h.noWayMoves = (h.noWayMoves or 0) + 1
    local camp
    if h.noWayMoves == 1 then
        camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party, probe, nil, bot:getPos(), H.partyLevels(party, h))
    elseif h.noWayMoves == 2 then
        camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party, probe, nil, nil, H.partyLevels(party, h))
    end

    if camp then
        h.camp = camp
        print(string.format('[bots] %s: %d pulls in a row it could not get to: a new camp%s', who, NO_WAY_MOVE,
            h.noWayMoves == 2 and ' elsewhere in the zone' or ''))
        return nil
    end

    if #party <= 1 then
        print(string.format('[bots] %s: pulls it could not get to, camp after camp: it ends this hunt', who))
        stopHunt(bot, st, true)
        return nil
    end

    local zoneId, newCamp = H.partyCamp(lvl, #party, probe, bot:getZoneID(), H.partyLevels(party, h))
    if not zoneId then
        -- (no other zone of its band has a camp for it: a camp anywhere here, and the count starts over)
        camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party, probe, nil, nil, H.partyLevels(party, h))
        if camp then
            h.camp = camp
        end

        h.noWayMoves = 0
        print(string.format('[bots] %s: pulls it could not get to, camp after camp, and no other zone for it: a camp elsewhere in the zone', who))
        return nil
    end

    local okZ, zName = pcall(function()
        return GetZone(zoneId):getName()
    end)
    print(string.format('[bots] %s: %s: it leaves for %s', who, why or 'pulls it could not get to, camp after camp', okZ and zName or ('zone ' .. zoneId)))
    h.zone, h.camp, h.noWayMoves, h.skip, h.risky, h.riskyWhy = zoneId, newCamp, 0, {}, nil, nil
    for _, m in ipairs(party) do
        local mst = m:getID() ~= bot:getID() and state[m:getID()]
        if mst and mst.hunt then
            mst.hunt.zone, mst.hunt.camp = zoneId, newCamp -- (the members follow their leader into the zone)
        end
    end

    BotStop(bot:getID())
    local g = grounded(GetZone(zoneId), newCamp)
    bot:setPos(g.x, g.y, g.z, 0, zoneId)
    return 'zoning'
end

-----------------------------------
-- (2026-12-18) a player asks a bot party to move: "go away", "this is my spot", "I'm camping here", "scram" ... in a tell
-- to any member (bots.lua xi.bots.onTell -> H.onMoveAsk). Words, not the chat AI: it works the same with AI chatter on
-- or off. Only near its camp (MOVE_NEAR yalms), once per MOVE_EVERY s. The party finishes its fight, then (H.moveAway)
-- takes another camp in the zone (the camp finder keeps 80 yalms from you), else another zone of its levels with room,
-- else it ends (its bots go on with their day). The camp it left stays closed to bot parties for MOVE_CLOSE s.
-----------------------------------
H.MOVE_NEAR, H.MOVE_EVERY, H.MOVE_CLOSE = 100, 180, 3600
H.MOVE_PHRASES = {
    'go away', 'move away', 'get lost', 'move now', 'move please', 'please move', 'pls move', 'plz move', 'can you move',
    'could you move', 'would you move', 'can u move', 'can you guys move', 'can you all move', 'move it', 'move along',
    'move camp', 'move your camp', 'move ur camp', 'change camp', 'find another camp', 'find another spot',
    'find a new camp', 'find a new spot', 'find your own camp', 'find your own spot', 'go somewhere else', 'go elsewhere',
    'camp somewhere else', 'camp elsewhere', 'somewhere else', 'another camp', 'another spot', 'this is my spot',
    'this is my camp', 'this is our spot', 'this is our camp', 'this spot is mine', 'this spot is ours',
    'this camp is mine', 'this camp is ours', "i'm camping here",
    'im camping here', 'i am camping here', "we're camping here", 'were camping here', 'we are camping here',
    'i was here first', 'we were here first', "you're in my spot", 'youre in my spot', "you're in my camp",
    'youre in my camp', "you're in our spot", "you're in our camp", 'stealing my camp', 'stealing my spot',
    'stealing our camp', 'camp stealer', 'beat it', 'buzz off', 'back off', 'get out', 'get outta here',
    'take a hike', 'bugger off', 'piss off', 'leave now', 'leave please', 'please leave', 'pls leave', 'go home',
}
H.MOVE_WORDS = { move = true, leave = true, scram = true, shoo = true, begone = true, away = true, out = true,
    vamoose = true, skedaddle = true, git = true, mine = true }
H.MOVE_NOT = { "don't move", 'dont move', 'do not move', "don't leave", 'dont leave', 'do not leave', "don't go", 'dont go' }
H.MOVE_SAY = {
    ok = { "Oh, sorry! We'll find another spot.", "No problem, we'll move once this fight is done.",
        'Sorry about that! Moving on after this one.', "Ah, didn't see you there. We'll go somewhere else.",
        "Okay okay, we're moving.", "Fair enough, it's all yours. We'll head out." },
    alone = { "Oh, sorry! I'll move.", "Sure, I'll go somewhere else.", 'My bad, moving after this one.' },
    far = { "We're not camping near you, though.", "Hm, we're not anywhere near you, I think?" },
    busy = { "We're already on our way, just finishing this fight.", 'Moving already, give us a sec!' },
    idle = { "We're not camping anywhere right now.", "I'm not camping anywhere right now." },
}

-- true when the line asks to move away
function H.isMoveAsk(text)
    local s = string.lower(tostring(text or '')):gsub('\226\128\153', "'"):gsub('`', "'"):gsub("[^%w' ]", ' ')
    s = ' ' .. s:gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', '') .. ' '
    for _, n in ipairs(H.MOVE_NOT) do
        if s:find(' ' .. n .. ' ', 1, true) then
            return false
        end
    end

    for _, p in ipairs(H.MOVE_PHRASES) do
        if s:find(' ' .. p .. ' ', 1, true) then
            return true
        end
    end

    local bare = s:gsub(' please ', ' '):gsub(' pls ', ' '):gsub(' plz ', ' '):gsub(' now ', ' '):gsub(' you ', ' ')
    bare = bare:gsub(' u ', ' '):gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', '')
    return H.MOVE_WORDS[bare] == true
end

function H.moveSay(bot, to, kind)
    local list = H.MOVE_SAY[kind] or H.MOVE_SAY.ok
    local text = list[math.random(#list)]
    if type(BotTell) == 'function' then
        pcall(BotTell, bot:getID(), to, text)
    end

    return text
end

-- a tell to `bot` from player `from` (a name): true when it was a move request (answered), false: not one
function H.onMoveAsk(bot, from, text)
    if not H.isMoveAsk(text) then
        return false
    end

    local player = type(from) == 'string' and type(GetPlayerByName) == 'function' and GetPlayerByName(from) or nil
    if player == nil or isBot(player) then
        return false
    end

    local leader = bot
    local st = state[bot:getID()]
    if not (st and st.hunt and st.hunt.leaderOf) and bot:getPartySize() > 1 then
        leader = bot:getPartyLeader() or bot
    end

    local party = partyBots(leader)
    for _, m in ipairs(party) do
        if not isBot(m) then
            return false -- (a party with a real player in it: not a bot party, the other answers take it)
        end
    end

    local lst = state[leader:getID()]
    local h = lst and lst.hunt
    local t = now()
    if not h or not h.camp then
        print(string.format('[bots] %s asks %s to move: it is not camping anywhere', from, bot:getName()))
        H.moveSay(bot, from, 'idle')
        return true
    end

    local okP, pp = pcall(function()
        return player:getPos()
    end)
    if player:getZoneID() ~= h.zone or not okP or d2(pp, h.camp) > H.MOVE_NEAR * H.MOVE_NEAR then
        print(string.format("[bots] %s asks %s to move: its party's camp is not near them", from, bot:getName()))
        H.moveSay(bot, from, 'far')
        return true
    end

    if h.moveAsk or t < (h.moveAskAt or -1e9) + H.MOVE_EVERY then
        H.moveSay(bot, from, 'busy')
        return true
    end

    h.moveAsk, h.moveAskAt = { by = player:getName(), at = t }, t
    local zoneId = h.zone
    local list = H.wayDanger[zoneId] or {}
    H.wayDanger[zoneId] = list
    list[#list + 1] = { x = h.camp.x, z = h.camp.z, lvl = 99, untilT = t + H.MOVE_CLOSE, name = "a player's camp" }
    if H.onWayBlockSpot then
        pcall(H.onWayBlockSpot, zoneId, h.camp, 99, t + H.MOVE_CLOSE)
    end

    print(string.format("[bots] %s asks %s to move (%d yalms from its camp): it moves after this fight, and its camp stays closed for %d minutes",
        from, #party > 1 and (leader:getName() .. "'s party") or leader:getName(), math.floor(math.sqrt(d2(pp, h.camp))),
        math.floor(H.MOVE_CLOSE / 60)))
    H.moveSay(bot, from, #party > 1 and 'ok' or 'alone')
    return true
end

-- the party leaves no bot behind: its members go home and look for something else to do (ROOM_WAIT)
function H.endPartyNow(bot, st, h, party, why)
    local t = now()
    if #party > 1 then
        pcall(H.partyEndSay, bot, h, party, t, why)
    end

    for _, m in ipairs(party) do
        local ms = m:getID() ~= bot:getID() and state[m:getID()]
        if ms then
            ms.hunt, ms.goHome, ms.noRoomUntil = nil, true, t + H.ROOM_WAIT
            BotLeaveParty(m:getID())
        end
    end

    st.noRoomUntil = t + H.ROOM_WAIT
    return stopHunt(bot, st, true)
end

-- (in H.think) asked to move: nothing while any member fights; then another camp here, another zone, or the end.
-- Returns 'zoning' / 'home' as H.think does, nil when it stays in the zone.
function H.moveAway(bot, st, h, party)
    for _, m in ipairs(party) do
        if m:isEngaged() then
            return nil
        end
    end

    local by = h.moveAsk and h.moveAsk.by or 'a player'
    h.moveAsk = nil
    local who = bot:getName() .. (#party > 1 and "'s party" or '')
    local lvl = math.min(bot:getMainLvl(), h.huntLvl or 99)
    local probe = senses and senses.probe(party)
    local levels = #party > 1 and H.partyLevels(party, h) or nil
    local camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party, probe, nil, nil, levels)
    if camp then
        h.camp, h.skip, h.risky, h.riskyWhy, h.empty = camp, {}, nil, nil, 0
        print(string.format('[bots] %s moves away, as %s asked: a camp elsewhere in the zone', who, by))
        return nil
    end

    if #party <= 1 then
        print(string.format('[bots] %s moves away, as %s asked: no other camp for it here, it ends this hunt', who, by))
        return stopHunt(bot, st, true)
    end

    local zoneId, newCamp
    if not H.bandFull(lvl) then
        zoneId, newCamp = H.partyCamp(lvl, #party, probe, bot:getZoneID(), levels)
    end

    if not zoneId or zoneId == bot:getZoneID() then
        return H.endPartyNow(bot, st, h, party, string.format('asked to move by %s, no room for it anywhere', by))
    end

    local okZ, zName = pcall(function()
        return GetZone(zoneId):getName()
    end)
    print(string.format('[bots] %s moves away, as %s asked: no other camp here, it leaves for %s', who, by,
        okZ and zName or ('zone ' .. zoneId)))
    h.zone, h.camp, h.noWayMoves, h.skip, h.risky, h.riskyWhy = zoneId, newCamp, 0, {}, nil, nil
    for _, m in ipairs(party) do
        local mst = m:getID() ~= bot:getID() and state[m:getID()]
        if mst and mst.hunt then
            mst.hunt.zone, mst.hunt.camp = zoneId, newCamp
        end
    end

    BotStop(bot:getID())
    local g = grounded(GetZone(zoneId), newCamp)
    bot:setPos(g.x, g.y, g.z, 0, zoneId)
    return 'zoning'
end

-- (2026-12-11, the 11:22 session: with a real player in Valkurm, a party pulled a flying Night_Bats with a spell; at its camp the
-- melee could not walk to it (bots.cpp's strict walk near a real player) and never hit it, the leader stood, and the RDM
-- and WHM fell 23 times in 70 minutes: Home Point, back, fall again. The pull give-up never saw it: the pull had landed.)
-- A fight whose monster has lost no HP for H.FIGHT_STALL s is one this party cannot win. It lets the monster be and
-- leaves for a camp in another zone (H.noWayEscape's last step): the only sure way to shake off a monster that keeps
-- hitting it, since partyThreat takes such a monster up again at any camp in its reach. A bot alone ends its hunt.
-- (A function of H, not a local: the main chunk is at Lua's 200-local limit, H.think at the 60-upvalue limit.)
-- Returns true when it gave the fight up.
-- (2026-12-11, the 15:22 session: 45 of 57 pull give-ups came after 13-18 s, the puller "0 nearer", a way there:
-- the monster had walked off as the puller went for it, e.g. a Stink_Bats picked at 54 yalms was at 86. Each counted
-- as "no way to it" (h.noWay, a camp given up after NO_WAY_MOVE of them) and was skipped 10 minutes.) The puller
-- walked, and the monster is WANDER_FAR yalms or more from where it stood when it was picked: it wandered off. It is
-- let go for WANDER_SKIP s only, and it says nothing about the camp.
H.WANDER_FAR = 10
H.WANDER_SKIP = 60
function H.pullWandered(bot, h, target)
    if not (h.pullMobAt and h.pullStartAt) then
        return false
    end

    local m, b = target:getPos(), bot:getPos()
    local function far(p, q, r)
        local dx, dz = p.x - q.x, p.z - q.z
        return dx * dx + dz * dz >= r * r
    end

    return far(m, h.pullMobAt, H.WANDER_FAR) and far(b, h.pullStartAt, 3)
end

-- (2026-12-11, the 13:40 session: Lorin's party gave up 9 fights in an hour with no kill) the monster the leader
-- fights, once the pull landed (it is on someone). Members took the leader's target only when the leader was engaged,
-- and a leader that stays back to cast (WHM, BLM, BRD, SMN, a RDM set to range) never is: the melee stood at camp
-- while the monster chewed on the healer. (Still out pulling, far from camp: the member code holds the camp.)
function H.leaderFight(lh)
    if not (lh and lh.phase == 'fight' and lh.target) then
        return nil
    end

    local mob = GetMobByID(lh.target)
    if mob and mob:isAlive() and mob:getTarget() ~= nil then
        return mob
    end

    return nil
end

H.FIGHT_STALL = 120 -- s
function H.fightStall(bot, st, h, party, target, t)
    local tid = target:getID()
    local hpp = target:getHPP()
    if h.stallId ~= tid or hpp < (h.stallHPP or 101) then
        h.stallId, h.stallHPP, h.stallAt = tid, hpp, t -- (a new fight, or it lost HP: the wait starts over)
        return false
    end

    if t - (h.stallAt or t) < H.FIGHT_STALL then
        return false
    end

    -- (no percent sign in a print: the server's logger takes it for a format and the whole line is lost)
    print(string.format('[bots] %s%s gives up its fight with %s Lv%d: it lost no HP in %d s (still at %d of 100), nobody can get at it',
        bot:getName(), #party > 1 and "'s party" or '', target:getName(), target:getMainLvl(), t - h.stallAt, hpp))
    h.skip = h.skip or {}
    h.skip[tid] = t + 600
    claimed[tid] = nil
    for _, m in ipairs(party) do
        if m:isEngaged() then
            BotAttackOff(m:getID())
        end

        BotStop(m:getID())
    end

    h.target, h.attacking, h.fightAt, h.pullPhase, h.pullRanged = nil, nil, nil, nil, nil
    h.stallId, h.stallHPP, h.stallAt = nil, nil, nil
    h.bad, h.holdSince = nil, nil
    h.phase = 'find'
    h.noWayMoves = 2 -- (straight to the last step: another zone)
    H.noWayEscape(bot, st, h, string.format('a fight with %s it could not win', target:getName()))
    return true
end

function H.think(bot, st)
    local h = st.hunt
    local id = bot:getID()
    local t = now()
    if not bot:isDead() and bot:getZoneID() == h.zone then
        onGround(bot, h, t) -- (2026-12-05: the strict walk gives a bot off the ground no way at all)
    end

    if bot:isDead() then
        if not h.deadAt and bot:getPartySize() > 1 then
            deathLoopTurn(bot, h, nil, t) -- (2026-12-05: counted, a camp where the party keeps falling is given up)
        end

        if not h.deadAt then
            H.noteKiller(bot, st)
        end

        h.deadAt = h.deadAt or t
        if h.target then
            claimed[h.target] = nil
            h.target = nil
        end

        local others = {}
        for _, m in ipairs(partyBots(bot)) do
            if m:getID() ~= id and m:isAlive() and state[m:getID()] and state[m:getID()].hunt then
                others[#others + 1] = m
            end
        end

        -- (2026-12-04: "if leader dies, another bot takes the lead temporary and the leader comes back") a fallen
        -- leader hands the lead (camp, timer) to the best puller still standing; it gets it back once it is up again at
        -- camp. (The party used to stand at its body, then follow it to its Home Point.) Not in a Level Sync party:
        -- the sync is its leader's own, so the party holds the camp until it is back.
        if h.leaderOf and not h.sync and #others > 0 then
            local here = {}
            for _, m in ipairs(others) do
                if m:getZoneID() == bot:getZoneID() then
                    here[#here + 1] = m
                end
            end

            local heir = #here > 0 and standIn(here) or nil
            local deadAt = h.deadAt
            if heir and handOff(bot, st, h, heir, 'it fell: the lead is theirs until it is back') then
                -- (a stand-in leader that falls in turn: the lead stays owed to the first one)
                state[heir:getID()].hunt.tempFor = state[heir:getID()].hunt.tempFor or id
                st.hunt.deadAt = deadAt
                h = st.hunt
            end
        end

        -- (2026-12-04) a Raise offered: taken after a short pause, as a player does
        local okR, offered = pcall(function() return bot:hasRaiseTractorMenu() end)
        if okR and offered and BotAcceptRaise then
            h.raiseSeen = h.raiseSeen or (t + rnd(3, 8))
            if t >= h.raiseSeen then
                h.raiseSeen = nil
                if BotAcceptRaise(id) then
                    h.deadAt, h.deadWait = nil, nil
                    print(string.format('[bots] %s is raised', bot:getName()))
                end
            end

            return
        end

        h.raiseSeen = nil

        -- it waits for a Raise when someone in the party can cast one; else (or after RAISE_WAIT) to its Home Point
        -- (2026-12-05) fallen away from the camp (on the way to it): nobody comes to raise it there
        h.deadWait = h.deadWait or ((#others > 0 and partyCanRaise(bot) and inCamp(bot, h, bot:getPos())) and RAISE_WAIT or rnd(HOME_AFTER_DEATH[1], HOME_AFTER_DEATH[2]))
        if t - h.deadAt >= h.deadWait then
            h.deadAt, h.deadWait = nil, nil
            if #others > 0 and bot:getPartySize() > 1 then
                -- the party still hunts: it runs back to it from its Home Point (bots.lua keeps its hunt)
                h.backAt = t + rnd(BACK_RUN[1], BACK_RUN[2])
                print(string.format('[bots] %s goes to its Home Point and runs back to its party', bot:getName()))
            else
                st.hunt = nil
            end

            BotHomepoint(id)
            return 'zoning'
        end

        return
    end

    -- (2026-12-04) back from its Home Point: the run to its party's camp (it comes back as a member)
    if h.backAt then
        if t < h.backAt then
            return
        end

        local lead = bot:getPartyLeader()
        local lh = lead and lead:getID() ~= id and state[lead:getID()] and state[lead:getID()].hunt or nil
        local zoneId, camp = (lh and lh.zone) or h.zone, (lh and lh.camp) or h.camp
        local foe = H.killerAtCamp(bot, st, zoneId, camp)
        h.backSince = h.backSince or t
        if foe and t - h.backSince < H.BACK_WAIT_MAX then
            if not h.backSaid then
                h.backSaid = true
                print(string.format('[bots] %s waits at its Home Point: %s Lv%d that killed it is still at its party\'s camp',
                    bot:getName(), foe:getName(), foe:getMainLvl()))
            end

            h.backAt = t + H.BACK_LOOK
            return
        end

        h.backAt, h.backSince, h.backSaid, st.killer = nil, nil, nil, nil
        if bot:getPartySize() <= 1 or not camp or t >= (h.untilT or 0) then
            st.hunt = nil -- (its party has finished meanwhile: it stays in town)
            if bot:getPartySize() > 1 then
                BotLeaveParty(id)
            end

            return
        end

        print(string.format('[bots] %s is back with its party', bot:getName()))
        if bot:getZoneID() ~= zoneId then
            local g = grounded(GetZone(zoneId), { x = camp.x + 1, y = camp.y, z = camp.z + 1 }) -- (2026-12-05: on the ground, as the strict walk wants it)
            if xi.navguard then xi.navguard.setPos(bot, g.x, g.y, g.z, 0, zoneId, camp) else bot:setPos(g.x, g.y, g.z, 0, zoneId) end
            return 'zoning'
        end

        H.moveTo(id, camp.x + 1, camp.y, camp.z + 1)
        return
    end

    local zone = bot:getZone()
    if not zone then
        return
    end

    -- in a bot party, not the leader: go where the leader is, help it
    local leader = bot:getPartyLeader()
    if leader and leader:getID() ~= id and isBot(leader) then
        -- (2026-12-04: "if a leader dies, they won't follow them forever") the leader is down, or on its run back
        -- from its Home Point: the party does not follow it. It holds the camp, fights what comes at it, raises the
        -- fallen and rests, until the leader is back (or the party's time is up).
        local lst = state[leader:getID()]
        local lhunt = lst and lst.hunt or nil
        if leader:isDead() or (lhunt and lhunt.backAt) then
            h.awaySince = nil
            if t >= (h.untilT or 0) then
                BotLeaveParty(id)
                return stopHunt(bot, st, true)
            end

            -- (2026-12-05) a monster on itself, else one on anyone in the party (with its leader down, nobody looks for
            -- the party: each member does, once every THREAT_EVERY seconds)
            local campZone0, camp0 = (lhunt and lhunt.zone) or h.zone, (lhunt and lhunt.camp) or h.camp
            local mob = foeOn(bot, zone) or partyThreat(bot, h, t,
                (bot:getZoneID() == campZone0 and camp0 and d2(bot:getPos(), camp0) <= 30 * 30) and camp0 or nil)
            if mob and mob:isAlive() then
                BotHeal(id, false)
                fightTurn(bot, h, mob)
                return
            end

            h.attacking = nil
            if healTurn(bot, h) then
                return
            end

            local campZone, camp = (lhunt and lhunt.zone) or h.zone, (lhunt and lhunt.camp) or h.camp
            if camp and bot:getZoneID() == campZone and d2(bot:getPos(), camp) > 6 * 6 then
                BotHeal(id, false)
                local a = (id % 8) * math.pi / 4
                walkSafe(bot, h, { x = camp.x + 2.5 * math.cos(a), y = camp.y, z = camp.z + 2.5 * math.sin(a) })
            elseif not BotIsMoving(id) then
                BotHeal(id, true)
            end

            return
        end

        if leader:getZoneID() ~= bot:getZoneID() then
            h.awaySince = h.awaySince or t
            if t - h.awaySince >= 5 then
                h.awaySince = nil
                local lp = leader:getPos()
                local g = grounded(leader:getZone(), { x = lp.x + 1, y = lp.y, z = lp.z + 1 }) -- (2026-12-05: on the ground)
                if xi.navguard then xi.navguard.setPos(bot, g.x, g.y, g.z, 0, leader:getZoneID(), lp) else bot:setPos(g.x, g.y, g.z, 0, leader:getZoneID()) end
                return 'zoning'
            end

            return
        end

        h.awaySince = nil
        -- what it fights: a monster on itself first, else the leader's, else (2026-12-05) one the leader saw on the
        -- party (its partyThreat look: the members read it, they do not look themselves)
        local mob = foeOn(bot, zone)
        local lh = state[leader:getID()] and state[leader:getID()].hunt or nil
        -- (2026-12-05, stage 3) an add asleep (or being slept) on itself: left alone, the party's target first
        if mob and heldAdd(lh, mob, t) then
            mob = nil
        end

        local partyFoe = not mob and lh and lh.threatId and GetMobByID(lh.threatId) or nil
        if partyFoe and (not partyFoe:isAlive() or passBy(leader, lh, partyFoe)) then
            partyFoe = nil -- (2026-12-05: too strong on the way to camp: the party walks on)
        end

        local target = mob or (leader:isEngaged() and leader:getTarget()) or H.leaderFight(lh) or partyFoe or nil
        local camp = (lh and lh.camp) or h.camp
        if target and target:isAlive() then
            BotHeal(id, false)
            -- the leader is out pulling: the party holds the camp (each at its own place around it) and takes the
            -- monster when it is brought in. (Everyone used to run out with the leader and fight wherever it was.)
            if not mob and lh and lh.pullPhase and camp and d2(target:getPos(), camp) > PULL_IN * PULL_IN then
                h.attacking = nil
                local a = (id % 8) * math.pi / 4
                local px, pz = camp.x + 2.5 * math.cos(a), camp.z + 2.5 * math.sin(a)
                if d2(bot:getPos(), { x = px, z = pz }) > 2 * 2 and not BotIsMoving(id) then
                    H.moveTo(id, px, camp.y, pz)
                end

                return
            end

            h.camp = camp -- (2026-12-05: the leader's camp of now, for the leash; it was the one at joining)
            fightTurn(bot, h, target)
            return
        end

        h.attacking = nil
        if healTurn(bot, h) then
            return
        end

        -- (2026-12-05) no market trip from a party: a full bag stays with the party until its time is up (the
        -- auction house comes first back in town, bots_craft.lua C.choose)

        if H.memberCatchUp(bot, h, leader, lh, t) then
            return
        end

        h.catchSaid = nil
        -- resting when the leader rests
        if leader:getAnimation() == 33 then
            if pets then
                pcall(pets.rest, bot, h)
            end

            BotHeal(id, true)
        else
            BotHeal(id, false)
            BotFollow(id, leader, 4)
        end

        return
    end

    -- asked to join a bot party: wait (where it is: in town, or out where it hunted alone) for the invite, a minute at most
    if h.phase == 'member' then
        h.waitUntil = h.waitUntil or (t + 60)
        -- (2026-12-03) back from its market errand: its leader invites it again once it is in the party's area
        if h.rejoin and not h.invited and bot:getZoneID() == h.zone then
            local leader = GetPlayerByID(h.rejoin)
            if leader and leader:getZoneID() == h.zone then
                h.invited = true
                BotInvite(h.rejoin, bot)
            end
        end

        if t >= h.waitUntil then
            st.hunt = nil
        end

        return
    end

    -- alone, or leading a bot party
    local party = partyBots(bot)

    -- a new party leader at its camp: now it invites the others
    if h.invite and bot:getZoneID() == h.zone then
        for _, mid in ipairs(h.invite) do
            local m = GetPlayerByID(mid)
            if m and m:getPartySize() <= 1 then
                BotInvite(id, m)
            end
        end

        h.invite = nil
        h.scanAt = t + 25
        BotChat(id, 0, pick(h.syncTo and { 'sync party forming for exp, come along', 'lets go exp, ill sync us', 'inviting for xp, level sync' }
                                      or { 'party forming for exp, come along', 'lets go exp', 'inviting for xp' }))
        if h.syncTo then
            h.syncAt = t + 15
        end
    end

    -- Level Sync on its lowest member, once that member is here (tried again until it holds, a few minutes at most)
    if h.syncTo and t >= (h.syncAt or 0) and BotLevelSync then
        local target = GetPlayerByID(h.syncTo)
        local holds = BotSyncTarget and target and BotSyncTarget(id) == target:getName()
        if holds or not target or (h.syncTries or 0) >= 3 then -- (the server refused it 3 times: they hunt without it)
            h.syncTo, h.syncTries = nil, nil
        elseif target:getZoneID() == bot:getZoneID() and not bot:isEngaged() then
            h.syncTries = (h.syncTries or 0) + 1
            h.syncAt = t + 20
            if BotLevelSync(id, target:getName()) then
                print(string.format('[bots] %s puts Level Sync on %s (level %d)', bot:getName(), target:getName(), target:getMainLvl()))
            end
        else
            h.syncAt = t + 10
        end
    end
    local partyIds = {}
    for _, m in ipairs(party) do
        partyIds[m:getID()] = true
    end

    -- (2026-12-18) a player asked it to move (H.onMoveAsk): after the fight, another camp, another zone, or the end
    if h.moveAsk then
        local moved = H.moveAway(bot, st, h, party)
        if moved then
            return moved
        end
    end

    -- time is up: back to town (the party breaks up)
    if t >= h.untilT and not bot:isEngaged() then
        if #party > 1 then
            pcall(H.partyEndSay, bot, h, party, t, 'its time is up')
        end
        for _, m in ipairs(party) do
            if m:getID() ~= id and state[m:getID()] then
                state[m:getID()].hunt = nil
                state[m:getID()].goHome = true
                BotLeaveParty(m:getID())
            end
        end

        return stopHunt(bot, st, true)
    end

    -- (2026-12-03) its bag is full, no fight going on: a market errand, then back to its camp. Alone only (2026-12-05,
    -- a party does not stand and wait for it; a party bot sells once the party is over)
    if #party <= 1 and wantsErrand(bot, st, h, t) then
        return startErrand(bot, st, h, 'solo')
    end

    -- someone in the party is attacked: the party fights it first, before any rest or new pull (2026-12-05: it used to
    -- notice only a monster on the leader itself, and pulled the next one while a goblin chewed on its healer)
    local hp = bot:getHPP()
    -- (2026-12-05, 16:46: a party "aggro'd a Goblin Tinkerer ... now all bots are just standing there":
    -- stuck 187 yalms from its camp, it looked for monsters on the party within THREAT_REACH of the camp, so a goblin
    -- hitting the leader was nobody's fight; the party rested, the leader sat, stood to defend itself, sat ... each
    -- second) away from its camp, the party looks around itself
    local campHere = bot:getZoneID() == h.zone and h.camp and d2(bot:getPos(), h.camp) <= 30 * 30 and h.camp or nil
    if h.phase ~= 'fight' and (hp < (h.lastHP or 100) or t >= (h.threatAt or 0)) then
        if hp < (h.lastHP or 100) then
            h.threatAt = 0 -- (hurt: look now)
        end

        local mob = partyThreat(bot, h, t, campHere)
        if mob and #party > 1 and passBy(bot, h, mob) then
            h.passed = h.passed or {}
            if not h.passed[mob:getID()] then
                h.passed[mob:getID()] = true
                print(string.format("[bots] %s's party walks on to its camp: %s Lv%d is too strong to stop for", bot:getName(),
                    mob:getName(), mob:getMainLvl()))
            end

            mob = nil
        end

        if mob and h.target ~= mob:getID() then
            if h.target then
                claimed[h.target] = nil
            end

            h.target, h.phase = mob:getID(), 'fight'
            h.fightAt, h.pullPhase, h.pullRanged, h.shots, h.shotAt = t, nil, nil, nil, nil
            h.route, h.routeBack = nil, nil
            claimed[h.target] = id
            BotHeal(id, false)
            if #party > 1 then
                print(string.format('[bots] %s\'s party is attacked by %s: it fights it before anything else', bot:getName(), mob:getName()))
            end
        end
    end

    h.lastHP = hp

    -- (2026-12-05, the evening's log: 50 of 72 bots that fell were caught outside their own fight, most by goblins 10+
    -- levels up roaming through a level 10-14 camp; one Goblin Leecher Lv25 killed a whole party of six) between two
    -- fights the camp is watched: an aggressive monster far too strong for the party coming close, the camp moves away
    -- before it gets there (not a run from a fight: the party is not fighting it)
    if deathLoopTurn(bot, h, party, t) then
        return
    end

    if h.phase ~= 'fight' and campDanger(bot, h, party, t) then
        return
    end

    if h.phase == 'fight' then
        local target = h.target and GetMobByID(h.target)
        if target and target:isAlive() then
            h.fightAt = h.fightAt or t
            sleepTurn(bot, h, party, target, t) -- (2026-12-05, stage 3: an add is put to sleep)
            local untouched = target:getHPP() >= 100 and target:getTarget() == nil
            -- (2026-12-11) the pull landed, but nobody takes HP off it: a fight this party cannot win (H.fightStall)
            if not untouched and H.fightStall(bot, st, h, party, target, t) then
                return
            end

            -- (2026-12-05, the 13:10 session: 12 parties sent their puller out 10 to 19 times each and never touched a
            -- monster, 40 s a try) out to pull and no nearer after PULL_STALL s, not in range yet: no way there
            local stalled, dNow = false, nil
            if untouched and h.pullPhase == 'out' then
                dNow = math.sqrt(d2(target:getPos(), bot:getPos()))
                local reach = (h.pullRanged and SHOOT_RANGE or MELEE_STOP) + 3
                if dNow <= reach or not h.pullBest or dNow < h.pullBest - 2 then
                    h.pullBest, h.pullBestAt, h.pullNudged = math.min(dNow, h.pullBest or dNow), t, nil
                elseif not h.pullNudged and t - (h.pullBestAt or t) >= 5 then
                    h.pullNudged = true -- (2026-12-06: once, before the give-up at PULL_STALL)
                    H.nudge(bot, 'its pull')
                elseif t - (h.pullBestAt or t) >= PULL_STALL then
                    stalled = true
                end
            end

            -- 40 s and it has not even been touched: no way to it (a ledge, a wall, water). Another one.
            if untouched and (stalled or t - h.fightAt >= 40) then
                -- (2026-12-05) why, for the log: how far it got, and what the server says about the ground on each end
                local wandered = h.pullPhase == 'out' and H.pullWandered(bot, h, target)
                if wandered then
                    print(string.format('[bots] %s lets its pull of %s go after %d s: it wandered off (%.0f yalms away now, %.0f when picked)',
                        bot:getName(), target:getName(), t - h.fightAt, dNow or 0, h.pullFrom or 0))
                elseif h.pullPhase == 'out' then
                    local zone = bot:getZone()
                    local okR, reach = pcall(function()
                        return zone:canReach(bot:getPos(), target:getPos())
                    end)
                    print(string.format('[bots] %s gives up its pull of %s after %d s: %.0f yalms away (it came %.0f nearer), %s, the monster %s, a way %s',
                        bot:getName(), target:getName(), t - h.fightAt, dNow or 0, math.max(0, (h.pullFrom or dNow or 0) - (dNow or 0)),
                        onWalkingMap(zone, bot:getPos()) and 'it stands on the ground' or 'it stands OFF the ground',
                        onWalkingMap(zone, target:getPos(), 2.0) and 'on the ground' or 'OFF the ground (it flies?)',
                        okR and (reach and 'exists' or 'does NOT exist') or 'unknown'))
                    h.noWay = (h.noWay or 0) + 1
                end

                h.pullBest, h.pullBestAt = nil, nil
                h.skip = h.skip or {}
                h.skip[h.target] = t + (wandered and H.WANDER_SKIP or 600)
                claimed[h.target] = nil
                if bot:isEngaged() then
                    BotAttackOff(id)
                end

                BotStop(id)
                h.target, h.attacking, h.fightAt, h.pullPhase, h.pullRanged = nil, nil, nil, nil, nil
                h.pullMobAt, h.pullStartAt = nil, nil
                h.phase = 'find'
                -- (2026-12-05) NO_WAY_MOVE pulls in a row it could not get to: this camp is cut off, a camp elsewhere
                -- (2026-12-06: and then further, H.noWayEscape)
                if (h.noWay or 0) >= NO_WAY_MOVE then
                    h.noWay = 0
                    return H.noWayEscape(bot, st, h)
                end

                return
            end

            -- (2026-12-05) out to pull, and something attacks the party meanwhile: the pull is called off, that one first
            if h.pullPhase == 'out' and untouched then
                local foe = partyThreat(bot, h, t, h.camp)
                if foe and foe:getID() ~= h.target then
                    claimed[h.target] = nil
                    BotStop(id)
                    print(string.format('[bots] %s calls off its pull: %s is on the party', bot:getName(), foe:getName()))
                    h.target, target = foe:getID(), foe
                    claimed[h.target] = id
                    h.fightAt, h.pullPhase, h.pullRanged, h.shots, h.shotAt = t, nil, nil, nil, nil
                    untouched = false
                elseif #party > 1 and not canCarryOn(bot, party) then
                    -- (its healer or tank fell while it was on its way: it has not touched the monster yet, so no pull)
                    claimed[h.target] = nil
                    BotStop(id)
                    print(string.format('[bots] %s calls off its pull: its healer or tank is down', bot:getName()))
                    h.target, h.attacking, h.fightAt, h.pullPhase, h.pullRanged, h.shots, h.shotAt = nil, nil, nil, nil, nil, nil, nil
                    h.phase = 'find'
                    return
                end
            end

            -- (2026-12-05, stage 2) out to the monster around the aggressive ones on the way, until it is in pull range
            if h.pullPhase ~= 'back' and untouched and h.route then
                local reach = h.pullRanged and SHOOT_RANGE or 0
                if reach > 0 and d2(target:getPos(), bot:getPos()) <= reach * reach then
                    h.route = nil
                elseif walkRoute(bot, h.route) then
                    return
                else
                    h.route = nil
                end
            end

            -- (2026-12-04) a puller with a ranged weapon shoots it from a distance instead of walking up to it
            if h.pullPhase == 'out' and untouched and h.pullRanged and rangedPullTurn(bot, h, target, t) then
                return
            end

            -- a party leader pulls: out to the monster, and once it is on someone it runs back so the fight is at camp
            if h.pullPhase == 'out' and not untouched then
                h.noWay, h.pullBest, h.pullBestAt, h.stuckTries, h.noWayMoves = 0, nil, nil, nil, nil -- (it got there: a pull landed)
                if d2(target:getPos(), h.camp) > PULL_IN * PULL_IN then
                    h.pullPhase, h.pullUntil = 'back', t + 25 + 6 * #(h.routeBack or {})
                else
                    h.pullPhase = nil
                end
            end

            if h.pullPhase == 'back' then
                if d2(bot:getPos(), h.camp) <= 4 * 4 or t >= (h.pullUntil or 0) or bot:getHPP() < 45 then
                    h.pullPhase, h.routeBack = nil, nil
                elseif h.routeBack and walkRoute(bot, h.routeBack) then
                    return -- (back the way it came, around the aggressive ones)
                else
                    h.routeBack = nil
                    if not BotIsMoving(id) then
                        H.moveTo(id, h.camp.x, h.camp.y, h.camp.z)
                    end

                    return
                end
            end

            H.chainWatch(bot, h, party, target, t)
            fightTurn(bot, h, target)
            return
        end

        claimed[h.target or 0] = nil
        h.target, h.attacking = nil, nil
        h.fightAt, h.pullPhase, h.pullRanged = nil, nil, nil
        h.threatAt = 0 -- (a link or an add still on the party: the next turn takes it, before resting)
        h.bad, h.holdSince = nil, nil -- (stage 4: the next fight is looked at afresh)
        h.phase, h.restSince = needsRest(bot, party) and 'rest' or 'find', nil
        if h.phase == 'rest' then
            BotStop(id)
        end

        return
    end

    if healTurn(bot, h) then
        return
    end

    if h.phase == 'rest' then
        h.restSince = h.restSince or t
        local long = t - h.restSince >= 300 -- (REST_MAX: as a number here, this turn is at LuaJIT's 60-upvalue limit)
        if long and not rested(party) then
            print(string.format("[bots] %s's party has rested 5 minutes: it goes on", bot:getName()))
        end

        if long or rested(party) then
            BotHeal(id, false)
            h.phase, h.restSince = 'find', nil
        else
            if pets then
                pcall(pets.rest, bot, h) -- (a Summoner lets its avatar go: it costs MP)
            end

            BotHeal(id, true)
        end

        return
    end

    -- find: a monster near the camp (a party leader waits until everyone is there)
    if needsRest(bot, party) then
        h.phase, h.restSince = 'rest', nil
        return
    end

    -- (2026-12-04) the lead was only lent while its leader was down: it goes back once that one is up again,
    -- here at camp and not too hurt (between two fights)
    if h.tempFor then
        local back = GetPlayerByID(h.tempFor)
        local bs = back and state[h.tempFor]
        local bl = back and back:getPartyLeader()
        if not (back and bs and bs.hunt and bl and bl:getID() == id) then
            h.tempFor = nil -- (it left the party, or the party is no longer the same)
        elseif back:isAlive() and not bs.hunt.backAt and back:getZoneID() == bot:getZoneID()
                and d2(back:getPos(), h.camp) <= 15 * 15 and back:getHPP() >= 50 then
            local keep = h.pulls
            if handOff(bot, st, h, back, 'it is back: the lead goes back to it') then
                state[back:getID()].hunt.pulls = keep
                return
            end

            h.tempFor = nil
        end
    end

    -- (2026-12-04) someone is down: no new pull without a healer and a tank standing (it holds the camp)
    if #party > 1 and not canCarryOn(bot, party) then
        if not h.holding then
            h.holding = true
            print(string.format('[bots] %s\'s party holds its camp: its healer or tank is down', bot:getName()))
        end

        if d2(bot:getPos(), h.camp) > 3 * 3 then
            BotHeal(id, false)
            walkSafe(bot, h, h.camp)
        elseif not BotIsMoving(id) then
            BotHeal(id, true)
        end

        return
    end

    h.holding = nil
    if #party > 1 then
        local missing = false
        for _, m in ipairs(party) do
            if m:getZoneID() ~= bot:getZoneID() or d2(m:getPos(), bot:getPos()) > 15 * 15 then
                missing = true
            end
        end

        -- (a member that never arrives - dead, stuck, gone home - held the whole party up for good: 90 s at most)
        h.waitSince = missing and (h.waitSince or t) or nil
        if missing and t - h.waitSince < 90 then
            if d2(bot:getPos(), h.camp) > 3 * 3 then
                walkSafe(bot, h, h.camp)
            end

            return
        end
    end

    -- (2026-12-05, a party: a pull 608 yalms off, from a camp it had not reached) a party leader pulls from its camp:
    -- away from it, it walks there first
    if #party > 1 and d2(bot:getPos(), h.camp) > 15 * 15 then
        -- (no nearer for 30 s: no way there; a camp near where it stands)
        local dc = math.sqrt(d2(bot:getPos(), h.camp))
        if not h.toCampBest or dc < h.toCampBest - 2 then
            h.toCampBest, h.toCampAt = dc, t
        elseif t - (h.toCampAt or t) >= 40 then
            -- (2026-12-05, 16:40, a party: three camps "nearby" in a row and it never moved: with a real player in
            -- the zone the server walks bots without the one-way drops of the walking map, so a hollow of the dunes it
            -- got into (pulled, chased) can have no way out at all) a camp the server's own path finder walks it to (a
            -- BotMoveTo that plans a way: it is on its way at once); none after STUCK_PLACE tries: it is boxed in, and
            -- the party is put at a new camp as when it formed (better than standing there for good)
            h.toCampBest, h.toCampAt = nil, nil
            h.stuckTries = (h.stuckTries or 0) + 1
            local lvl = math.min(bot:getMainLvl(), h.huntLvl or 99)
            local probe = senses and senses.probe(party)
            local walkable
            for _ = 1, 6 do
                local camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party, probe, nil, bot:getPos(), H.partyLevels(party, h))
                if camp and H.moveTo(bot:getID(), camp.x, camp.y, camp.z) then
                    walkable = camp
                    break
                end
            end

            if walkable and h.stuckTries < STUCK_PLACE then
                print(string.format("[bots] %s's party cannot get to its camp (%.0f yalms off): a camp it can walk to", bot:getName(), dc))
                h.camp, h.safeWalk, h.safeWalkAt, h.directTo = walkable, nil, t + 10, walkable
                return
            end

            -- (2026-12-05, on a screenshot of a party in a gully of east Valkurm: "This is a good camp but
            -- they're just not doing anything ... The first group should have start pulling and fight") no camp it can
            -- walk to: where it stands is its camp, and it pulls from there (the "no way" pulls still move it on)
            if h.stuckTries < STUCK_PLACE then
                local here = grounded(bot:getZone(), bot:getPos())
                print(string.format("[bots] %s's party cannot get to its camp (%.0f yalms off): it camps where it stands", bot:getName(), dc))
                h.camp, h.safeWalk, h.safeWalkAt = { x = here.x, y = here.y, z = here.z }, nil, 0
                BotStop(bot:getID())
                return
            end

            local camp = walkable or findCamp(bot:getZoneID(), lvl, #party >= 3 and #party, probe, nil, bot:getPos(), H.partyLevels(party, h)) or h.camp
            camp = grounded(bot:getZone(), camp)
            print(string.format("[bots] %s's party is boxed in (no way out on the walking map, %d tries): it is put at a new camp",
                bot:getName(), h.stuckTries))
            h.camp, h.safeWalk, h.safeWalkAt, h.stuckTries = camp, nil, 0, nil
            for k, m in ipairs(party) do
                if m:isAlive() and m:getZoneID() == bot:getZoneID() then
                    local a = k * math.pi / 3
                    local g = grounded(bot:getZone(), { x = camp.x + 2 * math.cos(a), y = camp.y, z = camp.z + 2 * math.sin(a) })
                    BotStop(m:getID())
                    pcall(function()
                        m:setPos(g.x, g.y, g.z, 0)
                    end)
                end
            end

            return
        end

        walkSafe(bot, h, h.camp)
        return
    end

    h.toCampBest, h.toCampAt = nil, nil

    -- (2026-12-04) between two fights: someone else pulls better now (out of ammunition, taking turns ...)
    if maybePass(bot, st, h, party, t) then
        return
    end

    if t < (h.scanAt or 0) then
        return
    end

    h.scanAt = t + SCAN_EVERY
    local lvl = math.min(bot:getMainLvl(), h.huntLvl or 99) -- (a sync party hunts at its lowest member's level)
    -- (2026-12-05) a party takes the monsters its size can handle (partyFit: levels over its weakest member, /check by
    -- it): the lowest first, then the nearest
    local sizeProbe = #party >= 3 and senses and senses.probe(party) or (#party >= 3 and bot) or nil
    if sizeProbe then
        lvl = math.min(lvl, sizeProbe:getMainLvl())
    end

    local levels = sizeProbe and H.partyLevels(party, h) or nil
    local lo, hi = levelRange(lvl, #party >= 3 and #party, levels)

    local players = realPlayersIn(zone)
    local mobs = mobsOf(zone)
    local free = {}
    -- (2026-12-06: "fix camp hopping") a party that found nothing for 3 looks in a row looks 15 yalms farther
    -- out before it thinks of a new camp
    local reach = CAMP_RADIUS + (((h.empty or 0) >= 3 and #party > 1) and 15 or 0)
    -- (2026-12-16, the 20:35 session: 219 camps given up for "nothing to pull here", 170 of them right after the
    -- respawn wait: the monsters here respawn anywhere in their area - 130 to 240 yalms wide in Valkurm, Jugner,
    -- Konschtat, La Theine - out of the 45-60 yalms a party looked) a party about to give its
    -- camp up looks out to PULL_FAR first (H.farLook), as the era's pullers ran out for one; from then on at this camp
    -- every quiet spell ends with a look that far. A monster in another party's hunting circle stays theirs.
    local others = H.farCamps(bot, h, party)
    if others then
        reach = H.PULL_FAR
    end

    for _, mob in ipairs(mobs) do
        local ml = mob:getMainLvl()
        if ml >= lo and ml <= hi then
            local mp = mob:getPos()
            local dc = d2(mp, h.camp)
            if dc <= reach * reach and not (h.skip and (h.skip[mob:getID()] or 0) > t) and
                not (others and H.inOtherCamp(mp, dc, others)) and freeMob(mob, bot, players, partyIds) then
                local fit = 0
                if sizeProbe then
                    fit = partyFit(sizeProbe, mob, #party, lvl, levels)
                elseif #party <= 2 then
                    fit = H.soloFit(bot, mob) -- (2026-12-11: alone, easy prey to decent challenge at most)
                end

                if fit then
                    free[#free + 1] = { mob = mob, d = d2(mp, bot:getPos()), fit = fit }
                end
            end
        end
    end

    table.sort(free, function(a, b)
        if a.fit ~= b.fit then
            return a.fit < b.fit
        end

        return a.d < b.d
    end)

    -- (2026-12-05) the nearest monster that comes alone: none that would link on the way (its kin around it), none
    -- whose pull walks the puller past an aggressive monster that would add. A risky one is passed over for a while.
    -- (2026-12-05, stage 2) one with an aggressive monster near the straight way is still fine when there is a way
    -- around it: the puller walks that way out and back (h.route, h.routeBack)
    local best, bestWay
    local probe = senses and senses.probe(party)
    local nav = function(p)
        local ok, yes = pcall(function()
            return zone:isNavigablePoint(p)
        end)
        return ok and yes == true
    end
    for k, c in ipairs(free) do
        if not senses then
            best = c.mob
            break
        end

        if k > PULL_LOOKS then
            break
        end

        local from = (#party >= 2) and h.camp or bot:getPos()
        -- (2026-12-05) with a real player in the zone the server walks bots by its strict rule: a monster off the
        -- walking map (one that flies) or with no way to it on the map is never reached. Passed over for a while.
        -- (2026-12-05, 17:59, a bot in the Valkurm tunnel: every bat there "no way to it", a new camp every 24 s, no
        -- fight at all: a monster that flies is fought from the ground beside it - the server walks a bot to a spot on
        -- the ground there, not to the monster - so the way is checked to the ground under it, and a flier is fine)
        local cut = false
        if #players > 0 then
            local under = groundPoint(zone, c.mob:getPos())
            local okR, reach = pcall(function()
                return zone:canReach(bot:getPos(), under or c.mob:getPos())
            end)
            cut = (okR and reach == false)
        end

        local links, adds, way = {}, {}, nil
        if cut then
            links = { c.mob } -- (counted as risky below: skipped for RISKY_KEEP s)
        else
            links, adds, way = senses.pullRisk(c.mob, mobs, from, probe, nav)
        end

        if #links == 0 and #adds == 0 then
            best, bestWay = c.mob, way
            break
        end

        -- (2026-12-11) a full, healthy party takes a pull that brings one more of
        -- the same kind now and then (H.takesChance)
        if not cut and #adds == 0 and #links == 1 and sizeProbe and H.takesChance(bot, h, party, links[1], t, function(m)
            return partyFit(sizeProbe, m, #party, lvl, levels) ~= nil
        end) then
            print(string.format("[bots] %s's party takes a chance: %s Lv%d may bring %s Lv%d along (a full, healthy party)",
                bot:getName(), c.mob:getName(), c.mob:getMainLvl(), links[1]:getName(), links[1]:getMainLvl()))
            best, bestWay = c.mob, way
            break
        end

        h.skip = h.skip or {}
        h.skip[c.mob:getID()] = t + RISKY_KEEP
        h.risky = (h.risky or 0) + 1
        if h.riskyOf ~= h.camp then
            h.riskyOf, h.riskySince = h.camp, t -- (the first risky pull seen at this camp)
        end
        -- (2026-12-05) why, for the log: the monster, and the first one that would link or add
        h.riskyWhy = h.riskyWhy or {}
        if #h.riskyWhy < 3 then
            local other = links[1] or adds[1]
            h.riskyWhy[#h.riskyWhy + 1] = cut and string.format('%s Lv%d: no way to it', c.mob:getName(), c.mob:getMainLvl()) or
                string.format('%s Lv%d: %s%s', c.mob:getName(), c.mob:getMainLvl(),
                #links > 0 and (#links .. ' link') or (#adds .. ' add'),
                other and (' (' .. other:getName() .. ' Lv' .. other:getMainLvl() .. ')') or '')
        end
    end

    if best then
        h.risky, h.riskyWhy, h.emptyMoves, h.riskyOf, h.riskySince = nil, nil, nil, nil, nil
        -- (2026-12-06, the morning's log: 183 new camps in 39 min, one pull per camp, most deaths on the walks between
        -- them) the empty looks count in a row: they used to add up over the whole camp, so 6 looks between fights
        -- moved it right after a kill. The camp remembers its last pull: the monsters killed here come back
        h.empty, h.waitSaid = 0, nil
        h.campPullAt, h.campOf = t, h.camp
        -- (2026-12-05) one line per pull, for the combat log: what, how tough to the weakest member, the party's size
        if #party >= 2 then
            local okC, c = pcall(function()
                return (sizeProbe or bot):checkDifficulty(best)
            end)
            local CHECK = { [0] = 'too weak', 'incredibly easy prey', 'easy prey', 'decent challenge', 'even match', 'tough', 'very tough', 'incredibly tough' }
            local hiText = ''
            if levels and levels.highE ~= (sizeProbe or bot) then
                local okH, ch = pcall(function()
                    return levels.highE:checkDifficulty(best)
                end)
                hiText = okH and CHECK[ch] and string.format(', %s to its highest Lv%d', CHECK[ch], levels.high) or ''
            end

            print(string.format('[bots] %s pulls %s Lv%d (%s, party of %d%s%s)', bot:getName(), best:getName(), best:getMainLvl(),
                okC and CHECK[c] or '?', #party, hiText, bestWay and #bestWay > 1 and ', around an aggressive one' or ''))
        end
        -- the detours of its way (not the monster's own spot, the way's last point): out in order, back the other way
        h.route, h.routeBack = nil, nil
        if bestWay and #bestWay > 1 then
            h.route, h.routeBack = {}, {}
            for k = 1, #bestWay - 1 do
                h.route[#h.route + 1] = bestWay[k]
                table.insert(h.routeBack, 1, bestWay[k])
            end
        end

        h.target, h.phase = best:getID(), 'fight'
        h.fightAt = t
        h.pullBest, h.pullBestAt = nil, nil
        h.pullFrom = math.sqrt(d2(best:getPos(), bot:getPos()))
        h.pullMobAt, h.pullStartAt = best:getPos(), bot:getPos() -- (H.pullWandered)
        h.pullPhase = (#party >= 2) and 'out' or nil
        h.pulls = (h.pulls or 0) + (h.pullPhase and 1 or 0)
        h.pullRanged = (h.pullPhase and (canShoot(bot) or canProvoke(bot, h) or pullSpell(bot) ~= nil)) or nil
        h.shots, h.shotAt = nil, nil
        claimed[h.target] = id
        if not h.pullPhase then
            h.routeBack = nil -- (alone: it fights where the monster is, after walking around what is on the way)
        end

        if h.pullRanged or h.route then
            return -- (the next turn walks it into range and shoots, or out along its way)
        end

        fightTurn(bot, h, best)
        return
    end

    -- nothing here: a new camp sometimes, or walk back to the camp
    h.empty = (h.empty or 0) + 1
    -- (2026-12-06) a party that pulled here in the last 4 minutes waits for its monsters to come back (they respawn
    -- where they were) instead of walking off through other monsters to a camp it knows nothing about. Not when every
    -- monster here would link or bring adds: that camp is no good.
    -- (2026-12-16, the 18:09 session: 393 times a party left a camp it had just come to, "nothing to pull here",
    -- without a kill there) a camp the party has not pulled at yet: it waits too, from when it first found nothing
    -- there, for the monsters around it that are down to come back, NEW_CAMP_WAIT s at most (none down: it moves on)
    if h.arrivedOf ~= h.camp then
        h.arrivedOf, h.arrivedAt = h.camp, t
    end

    local waits = false
    if #party > 1 and (h.risky or 0) == 0 then
        if h.campOf == h.camp then
            waits = t - (h.campPullAt or -1e9) < H.campWait(h, party, probe, lvl, t)
        else
            waits = h.camp ~= nil and t - (h.arrivedAt or t) < math.min(H.NEW_CAMP_WAIT, H.campWait(h, party, probe, lvl, t))
        end
    end
    -- (2026-12-06: "a lot of monsters in this game chains and links. That is normal stuff") monsters that would
    -- link or bring adds right now roam: a party watches its camp up to RISKY_WATCH s for one to come clear (each is
    -- looked at again after RISKY_KEEP s) before it gives the camp up (2026-12-16: was 2 minutes, see LINK_EVERY_EASY)
    local watches = #party > 1 and (h.risky or 0) > 0 and h.riskyOf == h.camp and t - (h.riskySince or t) < H.RISKY_WATCH
    if h.empty >= 6 and (waits or watches) then
        h.empty = 3 -- (keeps looking at the wider reach)
        if not h.waitSaid then
            h.waitSaid = true
            if waits and h.campOf ~= h.camp then
                print(string.format("[bots] %s's party waits at its new camp for the monsters to come back (no pull here yet; %s)",
                    bot:getName(), h.respawnWhy or 'its monsters respawn here'))
            elseif waits then
                print(string.format("[bots] %s's party waits at its camp for the monsters to come back (last pull %d s ago; %s)",
                    bot:getName(), t - h.campPullAt, h.respawnWhy or 'its monsters respawn here'))
            else
                print(string.format("[bots] %s's party waits at its camp for a monster to come clear of its kin (%d would link or bring adds now)",
                    bot:getName(), h.risky))
            end
        end
    elseif h.empty >= 6 and H.farLook(bot, h, party) then
        h.empty, h.waitSaid = 3, nil -- (3 more looks, PULL_FAR out)
    elseif h.empty >= 6 then
        h.empty, h.waitSaid = 0, nil
        local wasRisky = (h.risky or 0) > 0
        -- (2026-12-05) monsters here, but every one would link or bring adds: a camp elsewhere
        if wasRisky then
            print(string.format('[bots] %s: %d pulls here would have linked, brought adds or had no way: a new camp (%s)', bot:getName(), h.risky,
                table.concat(h.riskyWhy or {}, '; ')))
            h.riskyWhy = nil
            h.risky = nil
        end

        local camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party, probe, nil, bot:getPos(), H.partyLevels(party, h))
        -- (2026-12-05, 18:00: two bots, each hunting alone, "standing in tunnel without doing anything":
        -- a new camp nearby every 24 s, the same corner, the same monsters that link) 3 camps in a row whose monsters
        -- would all link or bring adds: a party takes a camp anywhere in the zone; a bot alone ends this hunt (its next one may be elsewhere)
        -- (only camps with monsters it would not take: one simply empty - all killed, waiting for them to come back - is not)
        h.emptyMoves = wasRisky and (h.emptyMoves or 0) + 1 or 0
        if h.emptyMoves >= 3 then
            h.emptyMoves = 0
            if #party <= 1 then
                print(string.format('[bots] %s finds nothing it can fight around here: it ends this hunt', bot:getName()))
                return stopHunt(bot, st, true)
            end

            camp = findCamp(bot:getZoneID(), lvl, #party >= 3 and #party, probe, nil, nil, H.partyLevels(party, h)) or camp
            print(string.format("[bots] %s's party finds nothing to fight around here: a camp elsewhere in the zone", bot:getName()))
            wasRisky = true -- (said: no second line below)
        end

        if camp then
            if #party > 1 and not wasRisky then
                print(string.format("[bots] %s's party finds nothing to pull here: a new camp", bot:getName())) -- (2026-12-05: it moved silently)
            end

            h.camp = camp
        end
    end

    if d2(bot:getPos(), h.camp) > 10 * 10 then
        walkSafe(bot, h, h.camp)
    end
end

-----------------------------------
-- bot parties (level 10+), formed once in a while from bots that are free (xi.bots.onTick)
-----------------------------------
local function freeForParty(id)
    local bot = GetPlayerByID(id)
    if not bot or not bot:isAlive() or bot:getMainLvl() < PARTY_MIN_LVL or bot:getPartySize() > 1 then
        return nil
    end

    -- only a bot with nothing else going on. (Any bot not fighting at that very second used to count as free:
    -- a party being formed, its leader, a bot at the auction house or on a quest was picked again by the next
    -- party 20 seconds later, so the same bots were pulled from party to party and from job to job.)
    local st = state[id]
    if not st or st.quest or st.bf or st.errand or bot:isEngaged() then
        return nil
    end

    -- (2026-12-05) never without a weapon (a Monk has its fists)
    if not weaponOn(bot) then
        return nil
    end

    -- (2026-12-04) a bot seeking a party hunts alone or does its own things meanwhile (it does not wait in town):
    -- a party may take it from its solo hunt or its craft, gathering or fishing, between two fights
    local busy = st.hunt or st.task
    if busy and not (st.seek and (not st.hunt or (not st.hunt.leaderOf and st.hunt.phase ~= 'member'))
                     and (not st.task or (craftMod and craftMod.drop))) then
        return nil
    end

    return bot
end

-- (2026-12-04) a seeking bot picked for a party: its solo hunt or its task ends here
local function freeUp(bot, st)
    if st.hunt then
        if st.hunt.target then
            claimed[st.hunt.target] = nil
        end

        st.hunt, st.trip = nil, nil
        BotStop(bot:getID())
    end

    if st.task and craftMod and craftMod.drop then
        pcall(craftMod.drop, bot, st)
    end
end
H.freeUp = freeUp

-- (2026-12-04) the members for a party around its first bot: a tank, a healer and a damage dealer at least (the
-- first bot fills its own role), then anyone up to target. pool: the others in its level window, best first.
-- Returns the members (without the first bot), or nil when a role cannot be filled or fewer than need would go.
local function roleOf(b)
    local j = jobOf(b)
    return TANK_JOBS[j] and 'tank' or (HEAL_JOBS[j] and 'healer' or 'damage')
end

local function chooseMembers(first, pool, need, target)
    local members, used = {}, { [first:getID()] = true }
    local function bestFor(role)
        local found, rank
        for _, b in ipairs(pool) do
            if not used[b:getID()] then
                local j = jobOf(b)
                local r = (role == 'tank' and TANK_JOBS[j]) or (role == 'healer' and HEAL_JOBS[j]) or (role == 'damage' and roleOf(b) == 'damage' and 1)
                -- (2026-12-09) the same job for the tank or the healer: the higher level (the monsters go by them)
                if r and (not rank or r < rank or (r == rank and role ~= 'damage' and b:getMainLvl() > found:getMainLvl())) then
                    found, rank = b, r
                end
            end
        end

        if not found and role == 'damage' then
            -- (no pure damage job around: a second Warrior, Ninja or Red Mage deals the damage)
            for _, b in ipairs(pool) do
                if not used[b:getID()] then
                    return b
                end
            end
        end

        return found
    end

    local mine = roleOf(first)
    for _, role in ipairs({ 'tank', 'healer', 'damage' }) do
        if role ~= mine then
            local b = bestFor(role)
            if not b then
                return nil
            end

            members[#members + 1], used[b:getID()] = b, true
        end
    end

    -- (2026-12-05, the evening's parties: three White Mages, four Thieves) the other places: different jobs first (two
    -- of a job at most, two healers at most), then anyone, so a party is not three of the same
    local jobs, healers = {}, 0
    local function count(b)
        local j = jobOf(b)
        jobs[j] = (jobs[j] or 0) + 1
        if HEAL_JOBS[j] then
            healers = healers + 1
        end
    end

    count(first)
    for _, b in ipairs(members) do
        count(b)
    end

    for pass = 1, 2 do
        for _, b in ipairs(pool) do
            if #members + 1 >= target then
                break
            end

            local j = jobOf(b)
            local fits = pass == 2 or ((jobs[j] or 0) < 2 and not (HEAL_JOBS[j] and healers >= 2))
            if fits and not used[b:getID()] then
                members[#members + 1], used[b:getID()] = b, true
                count(b)
            end
        end
    end

    return #members + 1 >= need and members or nil
end

H.chooseMembers = chooseMembers

local formParty

-- (2026-12-05: parties of 6 first) a bot party that set out with fewer than six takes in free bots of its level
-- as they come (bots seeking a party first), until it is six. Not a party with a real player in it, not one that is
-- about to go home. Returns the free bots left.
local TOP_UP_LEFT = 10 * 60 -- seconds of hunting it must have left

local function realPlayerIn(party)
    for _, m in ipairs(party) do
        if not BotIsBot(m:getID()) then
            return true
        end
    end

    return false
end

local function topUp(free, t)
    local taken = {}
    for id, st in pairs(state) do
        local lh = st.hunt
        local leader = lh and lh.leaderOf and lh.phase ~= 'member' and GetPlayerByID(id) or nil
        if leader and leader:isAlive() and (lh.untilT or 0) - t >= TOP_UP_LEFT then
            local party = partyBots(leader)
            local size = #party + #(lh.invite or {})
            local full = lh.size or PARTY_FULL
            if size < full and not realPlayerIn(party) then
                local base = lh.huntLvl or leader:getMainLvl()
                local lo, hi = base - PARTY_SPAN, base + PARTY_SPAN
                -- (2026-12-09) not wider than PARTY_SPREAD_WIDE with the members it has (was: 3 under to 3 over its hunting level)
                local pLo, pHi
                for _, m in ipairs(party) do
                    pLo, pHi = math.min(pLo or m:getMainLvl(), m:getMainLvl()), math.max(pHi or m:getMainLvl(), m:getMainLvl())
                end

                if pLo then
                    lo, hi = pHi - H.PARTY_SPREAD, pLo + H.PARTY_SPREAD
                end

                if lh.sync then
                    lo, hi = base, base + SYNC_SPAN -- (a sync party: anyone from its synced level up)
                end

                -- seekers first, the longest waiting first
                local pool = {}
                for _, b in ipairs(free) do
                    local bl = b:getMainLvl()
                    if not taken[b:getID()] and bl >= lo and bl <= hi then
                        pool[#pool + 1] = b
                    end
                end

                table.sort(pool, function(x, y)
                    local sx, sy = state[x:getID()].seek, state[y:getID()].seek
                    if (sx ~= nil) ~= (sy ~= nil) then
                        return sx ~= nil
                    end

                    return (sx and sx.since or 0) < (sy and sy.since or 0)
                end)

                local names = {}
                for _, b in ipairs(pool) do
                    if size >= full then
                        break
                    end

                    local mst = state[b:getID()]
                    freeUp(b, mst)
                    prepare(b)
                    BotHeal(b:getID(), false)
                    mst.life, mst.seek = nil, nil
                    mst.hunt = { zone = lh.zone, camp = lh.camp, phase = 'member', untilT = lh.untilT }
                    lh.invite = lh.invite or {}
                    lh.invite[#lh.invite + 1] = b:getID()
                    taken[b:getID()] = true
                    size = size + 1
                    names[#names + 1] = jobOf(b) .. b:getMainLvl() .. ' ' .. b:getName()
                end

                if #names > 0 then
                    print(string.format("[bots] %s's party takes in %s (now %d)", leader:getName(), table.concat(names, ', '), size))
                end
            end
        end
    end

    local left = {}
    for _, b in ipairs(free) do
        if not taken[b:getID()] then
            left[#left + 1] = b
        end
    end

    return left
end

H.topUp = topUp

function H.tick(onlineIds)
    guardHeal()
    local t = now()
    if t < nextPartyCheck or H.warmingUp() then
        return
    end

    nextPartyCheck = t + PARTY_CHECK
    local free, seekers = {}, {}
    for _, id in ipairs(onlineIds) do
        local bot = freeForParty(id)
        if bot then
            free[#free + 1] = bot
            if state[id].seek then
                seekers[#seekers + 1] = bot
            end
        end
    end

    -- (2026-12-05) the parties that are not full take in free bots first: six in one party before a new party of three
    free = topUp(free, t)
    if #free < 3 then
        return
    end

    seekers = {}
    for _, bot in ipairs(free) do
        if state[bot:getID()].seek then
            seekers[#seekers + 1] = bot -- (the ones taken in are no longer seeking)
        end
    end

    -- (2026-12-04) the bots seeking a party go first, the longest waiting first (a few tries: the first one may
    -- have no healer around). With nobody seeking, a party still forms now and then around anyone free, as before.
    if #seekers == 0 then
        if math.random() > 0.5 then
            return
        end

        seekers = { pick(free) }
    else
        table.sort(seekers, function(x, y)
            return state[x:getID()].seek.since < state[y:getID()].seek.since
        end)
    end

    for i = 1, math.min(#seekers, 3) do
        if formParty(seekers[i], free, t) then
            return
        end
    end
end

formParty = function(leader, free, t)
    local lvl = leader:getMainLvl()
    local lst0 = state[leader:getID()]
    local waited = lst0.seek and (t - lst0.seek.since) or 0

    -- most parties: about the same level (within PARTY_SPAN, so they all fight the same monsters).
    -- (2026-12-05: "Level sync should be the lowest priority because when they form a party, they should always be
    -- plus or minus 3 levels differences anyway, so levelsync is last resort if they can't find a bot to level with
    -- them") Level Sync used to be a draw (30% of parties); now only when the leader has looked for SYNC_AFTER s and the
    -- bots within PARTY_SPAN are not enough: anyone in a window of 10 levels (all 10+), synced to the lowest
    local lsOf = leader:getCharVar('[Bot]LS')
    local function poolIn(lo, hi)
        -- the others in that window: bots seeking a party first (longest waiting), linkshell mates next (an exp shell
        -- parties together), then anyone free
        local pool, score = {}, {}
        for _, b in ipairs(free) do
            local bl = b:getMainLvl()
            if b:getID() ~= leader:getID() and bl >= lo and bl <= hi then
                local bs = state[b:getID()]
                pool[#pool + 1] = b
                score[b:getID()] = { (bs.seek and 1 or 0) * 2 + ((lsOf > 0 and b:getCharVar('[Bot]LS') == lsOf) and 1 or 0), bs.seek and bs.seek.since or t }
            end
        end

        table.sort(pool, function(x, y)
            local a, b = score[x:getID()], score[y:getID()]
            if a[1] ~= b[1] then
                return a[1] > b[1]
            end

            if a[2] ~= b[2] then
                return a[2] < b[2]
            end

            return x:getID() < y:getID()
        end)
        return pool
    end

    -- how many: six whenever six are free; fewer (3 at least) only after FILL_WAIT of looking
    local need = partyNeed(lvl, waited)
    local target = H.partySize(lvl)
    local sync = false
    -- (2026-12-09) a window of PARTY_SPREAD levels around the first bot (it a level from the bottom first, then the others);
    -- after SPREAD_WAIT s of looking, PARTY_SPREAD_WIDE
    local members
    local spread = waited >= H.SPREAD_WAIT and H.PARTY_SPREAD_WIDE or H.PARTY_SPREAD
    local offsets = spread == H.PARTY_SPREAD and { 1, 2, 0, 3 } or { 2, 3, 1, 4, 0, 5 }
    for _, off in ipairs(offsets) do
        local lo = lvl - off
        members = chooseMembers(leader, poolIn(lo, lo + spread), need, target)
        if members then
            break
        end
    end
    if not members and BotLevelSync ~= nil and lvl >= PARTY_MIN_LVL and waited >= SYNC_AFTER then
        -- (no party at all within PARTY_SPAN: a smaller one there still takes in more between fights, topUp)
        local lo = math.max(PARTY_MIN_LVL, lvl - rnd(0, SYNC_SPAN))
        members = chooseMembers(leader, poolIn(lo, lo + SYNC_SPAN), need, target)
        sync = members ~= nil
    end

    if not members then
        return false
    end

    -- the level they hunt at: always the lowest member's (it used to be the leader's without Level Sync, so a member
    -- 3 levels under the leader met monsters up to 7 levels above it)
    local lowest = leader
    for _, m in ipairs(members) do
        if m:getMainLvl() < lowest:getMainLvl() then
            lowest = m
        end
    end

    if sync and lowest:getMainLvl() == lvl then
        local spread = false
        for _, m in ipairs(members) do
            spread = spread or m:getMainLvl() ~= lvl
        end
        sync = spread -- (all the same level after all: no need for it)
    end

    local huntLvl = lowest:getMainLvl()
    local all = { leader }
    for _, m in ipairs(members) do
        all[#all + 1] = m
    end

    -- (2026-12-17) no room for one more party of these levels anywhere: it does not form (H.bandFull); the one who
    -- led it stops looking and goes on with its day
    local full, nIn, zonesIn = H.bandFull(huntLvl, t)
    if full then
        lst0.seek, lst0.noRoomUntil = nil, t + H.ROOM_WAIT
        if t >= (H.roomSaid or 0) then
            H.roomSaid = t + 60
            print(string.format('[bots] a Lv%d party does not form: every zone for its level is full (%d parties in %d zones): its bots go on with their day',
                huntLvl, nIn, zonesIn))
        end

        return false
    end

    local zoneId, camp, chance, there = H.partyCamp(huntLvl, #members + 1, lowest, nil, not sync and H.partyLevels(all) or nil)

    if not camp then
        return false
    end

    local okZ, zName = pcall(function()
        return GetZone(zoneId):getName()
    end)
    print(string.format('[bots] a Lv%d party heads for %s%s', huntLvl, okZ and zName or ('zone ' .. zoneId),
        chance and string.format(' (a %d in 100 draw, %d parties there)', math.floor(chance * 100 + 0.5), there or 0) or ' (its usual camp)'))
    -- (2026-12-05: no percent sign in a printed line: the server's log reads the line as a printf format, and "22% draw" was
    -- a placeholder with no value, so the line was dropped with "Encountered logging exception")

    -- (2026-12-04) the party leader pulls, so the one best at pulling leads: a ranged weapon first, then the
    -- jobs players pulled with. (A random member used to lead, and a White Mage ran in with its rod.)
    -- (2026-12-05) each member's weapons for its role: the tank (the party's best tank job, the higher level first,
    -- as partyTank picks it) a one-handed weapon and a shield, the others their best; a weapon it can wear at the synced
    -- level bought into its bag for a Level Sync party (bots_gear.lua forRole)
    local tankOf, tankRank, tankLvl
    for _, m in ipairs({ leader, unpack(members) }) do
        local r = TANK_JOBS[jobOf(m)]
        if r and (not tankOf or r < tankRank or (r == tankRank and m:getMainLvl() > tankLvl)) then
            tankOf, tankRank, tankLvl = m, r, m:getMainLvl()
        end
    end

    local okG, gearMod = pcall(require, 'modules/custom/lua/bots_gear')
    for _, m in ipairs({ leader, unpack(members) }) do
        if okG and type(gearMod) == 'table' and gearMod.forRole then
            pcall(gearMod.forRole, m, m == tankOf and 'tank' or 'damage', sync and huntLvl or nil)
        end
    end

    prepare(leader) -- (its spells, and its pull gear on: who pulls depends on it)
    for _, m in ipairs(members) do
        prepare(m)
    end

    local puller = bestPuller(leader, members)
    if puller ~= leader then
        for i, m in ipairs(members) do
            if m == puller then
                members[i] = leader
                break
            end
        end

        leader = puller
    end

    local lst = state[leader:getID()]
    freeUp(leader, lst)
    for _, m in ipairs(members) do
        freeUp(m, state[m:getID()])
    end

    prepare(leader)
    BotHeal(leader:getID(), false)
    lst.life = nil
    lst.hunt = { zone = zoneId, camp = camp, phase = 'find', untilT = t + rnd(45, 120) * 60, startedAt = t, scanAt = t + 30, leaderOf = true, invite = {},
                 syncTo = sync and lowest:getID() or nil, sync = sync or nil, huntLvl = huntLvl,
                 size = target < PARTY_FULL and target or nil } -- (2026-12-05: under Lv12 it may want fewer than 6)
    for _, m in ipairs(members) do
        prepare(m)
        BotHeal(m:getID(), false)
        local mst = state[m:getID()]
        mst.life = nil
        mst.hunt = { zone = zoneId, camp = camp, phase = 'member', untilT = lst.hunt.untilT }
        lst.hunt.invite[#lst.hunt.invite + 1] = m:getID()
    end

    -- (they found their party: nobody of them is seeking any more)
    lst.seek = nil
    lst0.seek = nil
    for _, m in ipairs(members) do
        state[m:getID()].seek = nil
    end

    local roles = { jobOf(leader) .. leader:getMainLvl() }
    for _, b in ipairs(members) do
        roles[#roles + 1] = jobOf(b) .. b:getMainLvl()
    end

    print(string.format('[bots] party of %d forms (Lv%d, at least %d%s): %s', #members + 1, huntLvl, need,
        #members + 1 < target and ', not full: it takes in more as they come' or '', table.concat(roles, ' ')))
    if leader:getZoneID() ~= zoneId then
        local g = grounded(GetZone(zoneId), camp)
        leader:setPos(g.x, g.y, g.z, 0, zoneId)
    end

    return true
end

-----------------------------------
-- (2026-12-05) a mission with a boss fight in it (bots_quests.lua: its script has a battlefield) is not done
-- alone: the bot asks lonely bots for help. Lonely = nothing going on: no hunt, not looking for an exp party, no craft,
-- gathering, fishing, quest, battlefield or market trip; alive, armed, in no party; from MISSION_HELP_UNDER levels
-- under it up (the high levels who help a friend out). A tank, a healer and a damage dealer at least, up to 6. The
-- mission bot leads (when the party's time is up its quest goes on: back to its questgiver, bots.lua Q.afterHunt);
-- the helpers get no mission credit, as in the era. Returns 'zoning' / true when the party set out, false when not
-- enough help is around.
-----------------------------------
local MISSION_HELP_UNDER = 3

local function lonely(id)
    local b = GetPlayerByID(id)
    local st = state[id]
    if not b or not st or not b:isAlive() or b:getPartySize() > 1 or b:isEngaged() then
        return nil
    end

    if st.hunt or st.task or st.quest or st.bf or st.errand or st.trip or st.seek or not weaponOn(b) then
        return nil
    end

    return b
end

function H.missionParty(leader, minutes, what)
    if H.warmingUp() then
        return false
    end

    local t, id, lvl = now(), leader:getID(), leader:getMainLvl()
    local pool = {}
    for bid in pairs(state) do
        if bid ~= id then
            local b = lonely(bid)
            if b and b:getMainLvl() >= lvl - MISSION_HELP_UNDER then
                pool[#pool + 1] = b
            end
        end
    end

    -- the nearest to its level first
    table.sort(pool, function(x, y)
        local dx, dy = math.abs(x:getMainLvl() - lvl), math.abs(y:getMainLvl() - lvl)
        if dx ~= dy then
            return dx < dy
        end

        return x:getID() < y:getID()
    end)

    local members = chooseMembers(leader, pool, 3, PARTY_FULL)
    if not members then
        return false
    end

    local huntLvl = lvl
    for _, m in ipairs(members) do
        huntLvl = math.min(huntLvl, m:getMainLvl())
    end

    local zoneId, camp = H.partyCamp(huntLvl, #members + 1, leader)

    if not camp then
        return false
    end

    local tankOf, tankRank
    for _, m in ipairs({ leader, unpack(members) }) do
        local r = TANK_JOBS[jobOf(m)]
        if r and (not tankOf or r < tankRank) then
            tankOf, tankRank = m, r
        end
    end

    local okG, gearMod = pcall(require, 'modules/custom/lua/bots_gear')
    local lst = state[id]
    local roles = { jobOf(leader) .. lvl }
    for _, m in ipairs({ leader, unpack(members) }) do
        if okG and type(gearMod) == 'table' and gearMod.forRole then
            pcall(gearMod.forRole, m, m == tankOf and 'tank' or 'damage', nil)
        end

        prepare(m)
        BotHeal(m:getID(), false)
    end

    lst.life = nil
    lst.hunt = { zone = zoneId, camp = camp, phase = 'find', untilT = t + minutes * 60, startedAt = t, scanAt = t + 30, leaderOf = true, invite = {},
                 huntLvl = huntLvl, mission = true }
    for _, m in ipairs(members) do
        local mst = state[m:getID()]
        freeUp(m, mst)
        mst.life, mst.seek = nil, nil
        mst.hunt = { zone = zoneId, camp = camp, phase = 'member', untilT = lst.hunt.untilT }
        lst.hunt.invite[#lst.hunt.invite + 1] = m:getID()
        roles[#roles + 1] = jobOf(m) .. m:getMainLvl()
    end

    print(string.format('[bots] %s gets help for %s: a party of %d (%d min): %s', leader:getName(), what or 'its mission',
        #members + 1, minutes, table.concat(roles, ' ')))
    if leader:getZoneID() ~= zoneId then
        local g = grounded(GetZone(zoneId), camp)
        leader:setPos(g.x, g.y, g.z, 0, zoneId)
        return 'zoning'
    end

    H.moveTo(id, camp.x, camp.y, camp.z)
    return true
end

-----------------------------------
-- (2026-12-11) a quest group: the quest bot, the bots on the same quest that waited
-- with it at the questgiver (bots_quests.lua), and up to `extra` idle bots of its level (QUEST_HELP_LEVELS) that tag
-- along. They go out as one small party for the errand: the camp for its size, its lowest level. The quest bots keep
-- their quest (back to the questgiver after it, credit for each); the helpers go home.
-----------------------------------
H.QUEST_HELP_LEVELS = 4

-- idle bots that could tag along (as lonely, but one looking for an exp party may come too), nearest level first
function H.questHelpers(leader, n)
    local out, lvl, id = {}, leader:getMainLvl(), leader:getID()
    if n <= 0 or H.warmingUp() then
        return out
    end

    for bid, st in pairs(state) do
        if bid ~= id then
            local b = GetPlayerByID(bid)
            local ok = b and st and b:isAlive() and b:getPartySize() <= 1 and not b:isEngaged() and not (st.hunt or st.task or
                st.quest or st.bf or st.errand or st.trip) and weaponOn(b) and math.abs(b:getMainLvl() - lvl) <= H.QUEST_HELP_LEVELS
            if ok then
                out[#out + 1] = b
            end
        end
    end

    table.sort(out, function(x, y)
        local dx, dy = math.abs(x:getMainLvl() - lvl), math.abs(y:getMainLvl() - lvl)
        if dx ~= dy then
            return dx < dy
        end

        return x:getID() < y:getID()
    end)
    while #out > n do
        table.remove(out)
    end

    return out
end

-- out together: 'zoning' / true, or false (no camp for them: each goes on alone)
function H.questParty(leader, members, minutes, what)
    if #members == 0 then
        return false
    end

    local t, id = now(), leader:getID()
    local huntLvl = leader:getMainLvl()
    for _, m in ipairs(members) do
        huntLvl = math.min(huntLvl, m:getMainLvl())
    end

    local zoneId, camp = H.partyCamp(huntLvl, #members + 1, leader)
    if not camp then
        print(string.format('[bots] %s\'s quest group for %s finds no camp for %d at Lv%d', leader:getName(), what or '?', #members + 1, huntLvl))
        return false
    end

    local lst = state[id]
    local roles = { jobOf(leader) .. leader:getMainLvl() }
    for _, m in ipairs({ leader, unpack(members) }) do
        prepare(m)
        BotHeal(m:getID(), false)
    end

    lst.life, lst.seek = nil, nil
    lst.hunt = { zone = zoneId, camp = camp, phase = 'find', untilT = t + minutes * 60, startedAt = t, scanAt = t + 30, leaderOf = true, invite = {},
                 huntLvl = huntLvl, questGroup = true }
    for _, m in ipairs(members) do
        local mst = state[m:getID()]
        freeUp(m, mst)
        mst.life, mst.seek = nil, nil
        mst.hunt = { zone = zoneId, camp = camp, phase = 'member', untilT = lst.hunt.untilT }
        lst.hunt.invite[#lst.hunt.invite + 1] = m:getID()
        roles[#roles + 1] = jobOf(m) .. m:getMainLvl() .. (mst.quest and ' (same quest)' or ' (tags along)')
    end

    local okZ, zName = pcall(function()
        return GetZone(zoneId):getName()
    end)
    print(string.format('[bots] %s goes out for %s with a group of %d in %s (%d min, camp for Lv%d): %s', leader:getName(), what or '?',
        #members + 1, okZ and zName or tostring(zoneId), minutes, huntLvl, table.concat(roles, ', ')))
    if leader:getZoneID() ~= zoneId then
        local g = grounded(GetZone(zoneId), camp)
        leader:setPos(g.x, g.y, g.z, 0, zoneId)
        return 'zoning'
    end

    H.moveTo(id, camp.x, camp.y, camp.z)
    return true
end

-- a party member that joined later is lower than the synced level: the leader syncs to it instead (bots_invite.lua)
function H.resync(leader, member)
    local st = state[leader:getID()]
    if st and st.hunt and st.hunt.sync then
        st.hunt.syncTo, st.hunt.syncAt, st.hunt.syncTries = member:getID(), now() + 5, 0
    end
end

-- attacked while doing something else (gathering): fight back; returns true while fighting
function H.defend(bot, st)
    local zone = bot:getZone()
    if not zone then
        return false
    end

    st.defend = st.defend or {}
    local h = st.defend
    local target = h.target and GetMobByID(h.target) or nil
    if not (target and target:isAlive()) then
        h.target, h.attacking = nil, nil
        local mob = attacker(bot, zone)
        if not mob then
            st.defend = nil
            return false
        end

        h.target = mob:getID()
        target = mob
        BotHeal(bot:getID(), false)
    end

    fightTurn(bot, h, target)
    return true
end

-- a weapon skill at 100% TP that fits its weapon (for a bot in your party)
-- one fighting turn against a target (attack, follow, cures, weapon skill, nukes): bots_bcnm.lua uses it inside battlefields
function H.fight(bot, h, target)
    fightTurn(bot, h, target)
end

function H.weaponSkillTurn(bot, st, target)
    st.ws = st.ws or {}
    local ws = weaponSkill(bot, st.ws)
    if ws then
        BotWeaponSkill(bot:getID(), ws, target)
        st.ws.wsWait = now() + 5
        return true
    end

    return false
end

-- for !bots: how many are out hunting
function H.count()
    local n = 0
    for _, st in pairs(state or {}) do
        if st.hunt then
            n = n + 1
        end
    end

    return n
end

-- (2026-12-10, camp step 4) a party's camp from the camp table (bots_camps.lua: H.tableCamp, and H.partyCamp wrapped)
pcall(function()
    require('modules/custom/lua/bots_camps').hook(H)
end)

return H
