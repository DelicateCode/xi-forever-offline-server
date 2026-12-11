-----------------------------------
-- Bot battlefields: the plan for each orb battlefield (bots_bcnm.lua). (2026-12-11, Meli: "For the battlefields orbs, they
-- need a party, look at the logic of the BCNM, do they have a strategy? Look at strategy guides. Look at how many party
-- members can enter, and the level cap and stuff. Is the drop something good for the bot to sell or to equip?")
--
-- From the era strategy guides (BG-Wiki, HorizonXI wiki, Allakhazam; the research of 2026-12-11) and this server's own
-- battlefield scripts (scripts/battlefields/*: party size, level cap, time limit, monsters, the Armoury Crate's loot).
-- The party size and level cap are not here: they are the script's (maxPlayers, levelCap), read by bots_bcnm.lua.
--
-- A plan, by the battlefield's id name (xi.battlefield.id):
--   run    'yes': bots run it; 'no': not until the bots can do what it needs (why: in `skip`)
--   needs  jobs the party must hold besides a tank and a healer:
--            'sleeper' a BLM, BRD or RDM (adds put to sleep: the bots' own sleep rules)
--            'blm'     a Black Mage (elemental nukes)
--            'melee'   melee only besides the healer: no BLM, SMN, BRD (many fast hits beat its defense)
--            'ranged'  a RNG, BLM or SMN (it is fought from range)
--   first  kill order: monster names, the first ones first (letters and digits only, any case: 'helltail harry')
--   avoid  monsters never attacked (attacking them loses the fight, or brings more)
--   one    true: only one of its monsters is fought (the others leave, or stay asleep in their boxes)
--   value  'gil' the crate pays well for the orb; 'gear' gear players kept; 'low' little more than the gil
--   skip   why it is not run yet (run = 'no')
-- The Themis fights (18 players) need an alliance: never with bots.
-----------------------------------
return {
    -- Cloudy Orb (BCNM 20, 3 players)
    WINGS_OF_FURY          = { run = 'yes', first = { 'Furies', 'Colo-colo' }, value = 'low' },
    CRUSTACEAN_CONUNDRUM   = { run = 'yes', needs = { 'melee' }, first = { 'Heavy Metal Crab' }, value = 'low' },
    CHARMING_TRIO          = { run = 'yes', value = 'low' },
    SHOOTING_FISH          = { run = 'yes', first = { 'Sniper Pugil', 'Archer Pugil' }, value = 'low' },

    -- Sky Orb (BCNM 30, 3 or 6)
    BIRDS_OF_A_FEATHER     = { run = 'yes', first = { 'Macha', 'Neman' }, value = 'gear' },
    CREEPING_DOOM          = { run = 'yes', value = 'gear' },
    CARAPACE_COMBATANTS    = { run = 'yes', first = { 'Pilwiz', 'Bisan' }, value = 'gear' },
    PETRIFYING_PAIR        = { run = 'yes', first = { 'Kilioa', 'Kalamainu' }, value = 'gear' },
    TOADAL_RECALL          = { run = 'yes', value = 'gear' },
    GROVE_GUARDIANS        = { run = 'yes', first = { 'Metsanhaltija', 'Metsanneitsyt' }, value = 'gear' },
    HAREM_SCAREM           = { run = 'no', skip = 'the wives must be slept with dark Sleep and Nenaunir bound and gravitied' },
    DROPPING_LIKE_FLIES    = { run = 'no', skip = 'eight flies: area damage or one-by-one sleeps' },
    DIE_BY_THE_SWORD       = { run = 'no', skip = 'each weapon takes only one damage type, changing after its moves' },
    LET_SLEEPING_DOGS_DIE  = { run = 'no', skip = 'all four dogs must die within 30 s of each other (a dead one revives)' },

    -- Star Orb (BCNM 40, 3 or 6)
    STEAMED_SPROUTS        = { run = 'yes', needs = { 'sleeper' }, first = { 'Dvorovoi' }, value = 'gil' },
    TAILS_OF_WOE           = { run = 'yes', needs = { 'sleeper' }, first = { 'Helltail Harry' }, value = 'gil' },
    WORMS_TURN             = { run = 'yes', needs = { 'sleeper' }, first = { 'Flayer Franz' }, value = 'gil' },
    FACTORY_REJECTS        = { run = 'yes', avoid = { 'Doll Factory' }, value = 'gil' },
    UNDYING_PROMISE        = { run = 'yes', value = 'gil' },
    ROYAL_JELLY            = { run = 'yes', needs = { 'blm' }, first = { 'Princess Jelly', 'Queen Jelly' }, value = 'gil' },
    UNDER_OBSERVATION      = { run = 'no', skip = 'two tanks, the eyes kept apart, turning away from Petro Gaze' },
    ROYAL_SUCCESSION       = { run = 'no', skip = 'Monarch and Heir must die at the same moment (the one left goes immune)' },

    -- Comet Orb (BCNM 50, 3 or 6)
    TREASURE_AND_TRIBULATIONS = { run = 'yes', one = true, value = 'gil' },
    RAPID_RAPTORS          = { run = 'yes', value = 'gil' },
    AWFUL_AUTOPSY          = { run = 'yes', first = { 'Chahnameeds Stomach' }, value = 'gear' },
    THREE_TWO_ONE          = { run = 'yes', value = 'gear' },
    EYE_OF_THE_TIGER       = { run = 'yes', value = 'gear' },
    HOSTILE_HERBIVORES     = { run = 'no', skip = 'the other sheep must be kited with Gravity while one dies' },
    IDOL_THOUGHTS          = { run = 'no', skip = 'one golem at a time, the others kited with Gravity' },
    FINAL_BOUT             = { run = 'no', skip = 'three minutes, all-out burst from the first second' },

    -- Moon Orb (BCNM 60, 3 or 6)
    UP_IN_ARMS             = { run = 'yes', value = 'gil' },
    AMPHIBIAN_ASSAULT      = { run = 'yes', needs = { 'sleeper' }, first = { 'Rauu the Whaleswooner' }, value = 'gear' },
    LEGION_XI_COMITATENSIS = { run = 'yes', needs = { 'sleeper' }, value = 'gear' },
    SHOTS_IN_THE_DARK      = { run = 'yes', needs = { 'ranged' }, value = 'gil' },
    CELERY                 = { run = 'no', skip = 'one ghost, the one weak to the party\'s single damage type' },
    DISMEMBERMENT_BRIGADE  = { run = 'no', skip = 'six orc NMs: Sleepga on all and a strict kill order' },
    GRIMSHELL_SHOCKTROOPERS = { run = 'no', skip = 'six quadav NMs: Sleepga on all, silence the casters' },
    DEMOLITION_SQUAD       = { run = 'no', skip = 'Moatfiller charms a member at 40-60 percent' },
    DIVINE_PUNISHERS       = { run = 'no', skip = 'six yagudo NMs, a NIN that uses Mijin Gakure' },
    JUNGLE_BOOGYMEN        = { run = 'no', skip = 'four tonberry NMs, Mijin Gakure and Astral Flow' },
    KINDRED_SPIRITS        = { run = 'no', skip = 'four demon NMs kept apart with Gravity and Bind' },
    BROTHERS_D_AURPHE      = { run = 'no', skip = 'four NMs with constant TP moves, kept apart with Gravity and Bind' },
    WILD_WILD_WHISKERS     = { run = 'no', skip = 'a pet tank; interrupting its casts makes it stronger' },

    -- Clotho / Lachesis / Atropos Orbs (KSNM, no cap, 6)
    COME_INTO_MY_PARLOR    = { run = 'yes', first = { 'Anansi' }, value = 'gil' },
    CACTUAR_SUAVE          = { run = 'yes', first = { 'Sabotender Campeon' }, value = 'gil' },
    E_VASE_IVE_ACTION      = { run = 'yes', one = true, first = { 'Fire Pot', 'Water Pot' }, value = 'gil' },
    OPERATION_DESERT_SWARM = { run = 'yes', needs = { 'sleeper' }, value = 'gil' },
    MOA_CONSTRICTORS       = { run = 'yes', value = 'gil' },
    DOUBLE_DRAGONIAN       = { run = 'no', skip = 'the Minstrel kept asleep with Elemental Seal and Sleep II' },
    SEASONS_GREETINGS      = { run = 'no', skip = 'one tree at a time, a NIN tree that uses Mijin Gakure' },
    COPYCAT                = { run = 'no', skip = 'it charms a member about every 30 s' },
    EYE_OF_THE_STORM       = { run = 'no', skip = 'a Sleepga II and area nuke loop' },
    ROYALE_RAMBLE          = { run = 'no', skip = 'no magic on the cards, hate resets' },
    TODAYS_HOROSCOPE       = { run = 'no', skip = 'a kite fight: it regenerates asleep and wakes with 3000 TP' },
    INFERNAL_SWARM         = { run = 'no', skip = 'eight flies kept asleep while Beelzebub dies' },
    PREHISTORIC_PIGEONS    = { run = 'no', skip = 'four birds that grow stronger as the others die' },
    SCARLET_KING           = { run = 'no', skip = 'a shadow tank and hate resets' },
    CONTAMINATED_COLOSSEUM = { run = 'no', skip = 'an instant-death breath to step away from' },

    -- Themis Orb (18 players)
    EARLY_BIRD_CATCHES_THE_WYRM = { run = 'no', skip = 'an alliance of 18' },
    HORNS_OF_WAR           = { run = 'no', skip = 'an alliance of 18' },
    HILLS_ARE_ALIVE        = { run = 'no', skip = 'an alliance of 18' },
}
