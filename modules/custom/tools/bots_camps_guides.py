"""The bot parties' camps by the era leveling guides (read by gen_bots_camps_data.py), party camps for about Lv10-31.

Sources (read 2026-12-09 and 2026-12-10):
  H  = HorizonXI wiki, EXP Camps (https://horizonffxi.wiki/EXP_Camps), Level 10-20 and 20-30
  F  = FFXIclopedia, Experience Points: Guide for Levels 1-37 (party camps, era notes up to 2007)
  C  = Campsitarus (https://campsitarus.blogspot.com/): Standard / Alternate camps of old retail
Kept from the guides: which camps there are, how many parties each holds, the zone line it sits by, chain fillers,
and the guides' party levels (written to the table for the log only). NOT kept: their monster levels and map
squares: the levels, spots and dangers come from our zone data (the generator).
Left out: [S] past zones (Wings of the Goddess, after Phoenix's base); Horizon's own monsters (Mineral Eater,
Yellow Jacket, Canyon Wasp, Cape Coney, Cactus Bee ...); zones needing Chains of Promathia (Lufaise, Misareaux,
Attohwa, Oldton Movalpolos); roaming camps (Ghelsba, Castle Oztroja); burn-only camps (Korroloka astral burn);
pets; Lv32+ camps (step 6, after reading the rest of the guides).

A camp:
  zone     data/zones folder
  name     short name for the log
  mobs     the monsters it is camped for (names as in mobs.yaml: the spawn's script, else the template name)
  fill     chain fillers: pulled when the main ones are down (optional)
  parties  how many parties it holds (the guides'; each spot holds one)
  kind     'standard' (the classic, busy camps: drawn often) or 'alternate' (quieter ones: now and then)
  near     a zone line (the zone it leads to): the spots nearest it come first (optional)
  guide    the guides' party levels (for the log)
  src      which guides list it
  note     what the guides warn about (for the log; the dangers the bots check come from our data)
"""

CAMPS = [
    # ---------------------------------------------------------------- Valkurm Dunes
    dict(zone='valkurm_dunes', name='Valkurm Dunes: Hill Lizards', mobs=['Hill_Lizard'], fill=['Sand_Hare'],
         parties=3, kind='standard', near='konschtat_highlands', guide=(10, 14), src='H F C',
         note='2 parties by the Konschtat zone, 1 by the La Theine zone; lizards petrify with their gaze'),
    dict(zone='valkurm_dunes', name='Valkurm Dunes: Snippers and Star Bats', mobs=['Snipper', 'Star_Bat'],
         fill=['Night_Bats'], parties=3, kind='standard', guide=(12, 16), src='H F C',
         note='Snippers from Lv13; bats fill chains at night; Bogy at night'),
    dict(zone='valkurm_dunes', name='Valkurm Dunes: Damselflies and Brutal Sheep', mobs=['Damselfly', 'Brutal_Sheep'],
         parties=3, kind='standard', guide=(15, 18), src='H F',
         note='Sheep Song (area sleep); Damselfly Cursed Sphere and poison'),
    dict(zone='valkurm_dunes', name='Valkurm Dunes: Beach Pugils', mobs=['Beach_Pugil', 'Snipper'],
         fill=['Damselfly'], parties=3, kind='standard', guide=(17, 20), src='H F C',
         note='one party per beach; since 28 March 2007 Goblin Bounty Hunters spawn on the beaches: camp just north'),

    # ---------------------------------------------------------------- Buburimu Peninsula
    dict(zone='buburimu_peninsula', name='Buburimu Peninsula: Sylvestres and Mighty Rarabs',
         mobs=['Sylvestre', 'Mighty_Rarab'], parties=3, kind='standard', guide=(10, 14), src='H F',
         note='by the outpost; avoid monsters 7+ levels over the party'),
    dict(zone='buburimu_peninsula', name='Buburimu Peninsula: Dhalmels, Zu and Crawlers',
         mobs=['Bull_Dhalmel', 'Zu', 'Carnivorous_Crawler'], parties=3, kind='standard', guide=(15, 18), src='H F',
         note='Air Elemental on the eastern shore in wind weather; dhalmels link'),
    dict(zone='buburimu_peninsula', name='Buburimu Peninsula: beaches (Snippers, Leeches, Shoal Pugils)',
         mobs=['Snipper', 'Poison_Leech', 'Shoal_Pugil'], parties=2, kind='standard', guide=(17, 22), src='H F',
         note='Bogy at night; Water Elemental in rain; camp off the sand'),

    # ---------------------------------------------------------------- the fields (Lv10-12 parties: our own levels there)
    dict(zone='la_theine_plateau', name='La Theine Plateau: Akbaba and Mad Sheep', mobs=['Akbaba', 'Mad_Sheep'],
         fill=['Huge_Wasp'], parties=2, kind='alternate', guide=(10, 12), src='our data',
         note='the guides\' La Theine camps are Horizon monsters; these are ours at Lv11-13'),
    dict(zone='konschtat_highlands', name='Konschtat Highlands: Mist Lizards and Mad Sheep',
         mobs=['Mist_Lizard', 'Mad_Sheep'], fill=['Huge_Wasp'], parties=2, kind='alternate', guide=(10, 12),
         src='our data', note='the guides\' Konschtat camps are Horizon monsters; Quadav aggro near Gustaberg'),
    dict(zone='tahrongi_canyon', name='Tahrongi Canyon: Wild Dhalmels and Canyon Crawlers',
         mobs=['Wild_Dhalmel', 'Canyon_Crawler'], fill=['Akbaba'], parties=2, kind='alternate', guide=(10, 13),
         src='our data', note='the guides\' Tahrongi camps are Horizon monsters'),

    # ---------------------------------------------------------------- the first dungeons
    dict(zone='king_ranperres_tomb', name="King Ranperre's Tomb: Rock Eaters", mobs=['Rock_Eater'], parties=1,
         kind='alternate', guide=(10, 12), src='F',
         note='one party only; aggressive Grave Bats and goblins on the way'),
    dict(zone='maze_of_shakhrami', name='Maze of Shakhrami: Maze Makers', mobs=['Maze_Maker'], fill=['Stink_Bats'],
         parties=1, kind='alternate', guide=(11, 15), src='H F', note='bats link by sound; goblins near'),
    dict(zone='maze_of_shakhrami', name='Maze of Shakhrami: Crawlers', mobs=['Carnivorous_Crawler'], parties=1,
         kind='alternate', guide=(17, 20), src='H', note='sight and sound aggro on the way'),
    dict(zone='ordelles_caves', name="Ordelle's Caves: Blood Bunnies", mobs=['Blood_Bunny'], parties=1,
         kind='alternate', guide=(12, 15), src='H', note='goblins near'),
    dict(zone='ordelles_caves', name="Ordelle's Caves: entrance (Stink Bats, Thread Leeches)",
         mobs=['Stink_Bats', 'Thread_Leech'], parties=1, kind='alternate', guide=(13, 15), src='H',
         note='bats link by sound; aggressive Hognosed Bats near'),
    dict(zone='ordelles_caves', name="Ordelle's Caves: Dung Beetles and Vorpal Bunnies",
         mobs=['Dung_Beetle', 'Vorpal_Bunny'], parties=1, kind='alternate', guide=(17, 19), src='H',
         note='aggressive goblins and Seeker Bats on the way'),
    dict(zone='inner_horutoto_ruins', name='Inner Horutoto Ruins: Battle Bats', mobs=['Battle_Bat'], parties=1,
         kind='alternate', guide=(14, 17), src='H F', note='everything aggressive; bats link by sound, goblins by sight'),
    dict(zone='gusgen_mines', name='Gusgen Mines: Skeletons', mobs=['Skeleton_Warrior'], parties=1,
         kind='alternate', guide=(11, 13), src='F', note='by the Konschtat zone; undead: Monk or magic'),
    dict(zone='dangruf_wadi', name='Dangruf Wadi: goblins and Steam Lizards',
         mobs=['Goblin_Ambusher', 'Goblin_Tinkerer', 'Goblin_Butcher', 'Steam_Lizard'], parties=1,
         kind='alternate', guide=(12, 15), src='H', note='goblins aggressive and link'),

    # ---------------------------------------------------------------- Carpenters' Landing (in all three guides)
    dict(zone='carpenters_landing', name="Carpenters' Landing: San d'Oria docks (beetles, wasps, funguars)",
         mobs=['Beady_Beetle', 'Digger_Wasp', 'Poison_Funguar'], fill=['Land_Pugil', 'Flytrap'], parties=2,
         kind='alternate', near='northern_san_doria', guide=(10, 15), src='H F C',
         note="from Northern San d'Oria; bats, bombs, elementals and orcs aggro"),
    dict(zone='carpenters_landing', name="Carpenters' Landing: Stag Beetles", mobs=['Stag_Beetle'],
         fill=['Fosse_Pugil'], parties=2, kind='alternate', guide=(15, 18), src='H F',
         note='Marsh Funguars aggro and link by sound'),
    dict(zone='carpenters_landing', name="Carpenters' Landing: caves (Diving Beetles, Shriekers)",
         mobs=['Diving_Beetle', 'Shrieker'], parties=2, kind='alternate', guide=(20, 24), src='H F',
         note='one party at each end of the caves; Shriekers aggro by sound'),
    dict(zone='carpenters_landing', name="Carpenters' Landing: south docks (Birdtraps, tigers, pugils)",
         mobs=['Birdtrap', 'Sabertooth_Tiger', 'Spinous_Pugil'], parties=2, kind='alternate', guide=(24, 29),
         src='H F', note='Water Elemental at the docks in rain; tigers aggro'),

    # ---------------------------------------------------------------- Jugner, Pashhow, Meriphataud
    # (2026-12-10, the 14:21 session: dropped) Meriphataud's Saplings and Jubjubs (F 11-13): our Meriphataud has Lv24-27
    # aggressive Boggarts, Raptors, Coeurls and Axe Beaks roaming it; Lv11-13 parties there lost 96 members in 80 minutes
    dict(zone='meriphataud_mountains', name='Meriphataud Mountains: Crane Flies and Hill Lizards',
         mobs=['Crane_Fly', 'Hill_Lizard'], fill=['Stag_Beetle'], parties=2, kind='standard', guide=(14, 18),
         src='H F', note='several spots without goblins; Fire Elemental in heat'),
    dict(zone='jugner_forest', name='Jugner Forest: Snippers and Land Pugils', mobs=['Snipper', 'Land_Pugil'],
         fill=['Screamer'], parties=2, kind='alternate', guide=(15, 17), src='H F',
         note='aggressive orcs and goblins on the way'),
    dict(zone='jugner_forest', name='Jugner Forest: Stag Beetles', mobs=['Stag_Beetle'], parties=1,
         kind='alternate', guide=(15, 17), src='H', note='beetles boost defense and evasion'),
    dict(zone='jugner_forest', name='Jugner Forest: Spore Hollow (Funguars)', mobs=['Jugner_Funguar'], parties=2,
         kind='alternate', guide=(17, 19), src='H', note='funguars link by sound'),
    dict(zone='pashhow_marshlands', name='Pashhow Marshlands: Gadflies, Snippers and Pugils',
         mobs=['Gadfly', 'Snipper', 'Land_Pugil'], parties=2, kind='alternate', guide=(15, 17), src='H',
         note='right at the outpost'),
    dict(zone='pashhow_marshlands', name='Pashhow Marshlands: Funguars and Crawlers',
         mobs=['Marsh_Funguar', 'Carnivorous_Crawler'], parties=2, kind='alternate', guide=(15, 19), src='H',
         note='funguars link by sound; Water Elemental in rain'),
    dict(zone='korroloka_tunnel', name='Korroloka Tunnel: Land Worms and Seeker Bats',
         mobs=['Land_Worm', 'Seeker_Bats'], parties=2, kind='alternate', guide=(15, 19), src='H',
         note='aggressive Jellies; worms cast area spells'),
    dict(zone='korroloka_tunnel', name='Korroloka Tunnel: Clippers and Greater Pugils',
         mobs=['Clipper', 'Greater_Pugil'], parties=1, kind='alternate', guide=(24, 27), src='H F',
         note='pugils aggro by sound but do not link'),

    # ---------------------------------------------------------------- the Jeuno fields and Qufim
    dict(zone='sauromugue_champaign', name='Sauromugue Champaign: Hill Lizards and Moon Bats',
         mobs=['Hill_Lizard', 'Moon_Bat', 'Midnight_Wings'], parties=2, kind='standard', guide=(17, 21),
         src='H F', note='both sides of the fort'),
    dict(zone='sauromugue_champaign', name='Sauromugue Champaign: Diving Beetles', mobs=['Diving_Beetle'],
         parties=1, kind='alternate', guide=(24, 27), src='H F', note='one party; Yagudo near'),
    dict(zone='rolanberry_fields', name='Rolanberry Fields: Clippers and Poison Leeches',
         mobs=['Clipper', 'Poison_Leech'], parties=2, kind='alternate', guide=(17, 19), src='H', note=''),
    dict(zone='rolanberry_fields', name='Rolanberry Fields: Death Wasps and Berry Grubs',
         mobs=['Death_Wasp', 'Berry_Grub'], fill=['Moon_Bat'], parties=3, kind='standard', guide=(18, 22),
         src='H F', note='Quadav and Ochu aggro by sound; bats at night'),
    dict(zone='batallia_downs', name='Batallia Downs: Saplings, May Flies and Clippers',
         mobs=['Stalking_Sapling', 'May_Fly', 'Clipper'], fill=['Ba'], parties=2, kind='alternate',
         guide=(18, 24), src='F', note='stronger aggressive monsters around; goblins on the shores since March 2007'),
    dict(zone='qufim_island', name='Qufim Island: the lake (Clippers, Land Worms)', mobs=['Clipper', 'Land_Worm'],
         fill=['Dark_Bats'], parties=2, kind='standard', guide=(19, 21), src='H F C',
         note='Banshee at the lake at night; a goblin walks around the lake; Thunder Elemental'),
    dict(zone='qufim_island', name='Qufim Island: Greater Pugils and Gigas', mobs=['Greater_Pugil', 'Clipper'],
         fill=['Giant_Ascetic', 'Giant_Hunter', 'Giant_Ranger', 'Giant_Trapper'], parties=3, kind='standard',
         guide=(22, 24), src='H F', note='Gigas hit hard (the Hunter throws rocks); Thunder Elemental in thunder'),

    # ---------------------------------------------------------------- beastmen strongholds and towers
    dict(zone='beadeaux', name='Beadeaux: Land Pugils and Quadav', mobs=['Land_Pugil', 'Old_Quadav', 'Copper_Quadav'],
         parties=1, kind='alternate', guide=(18, 21), src='H F', note='all of the monsters aggro'),
    dict(zone='davoi', name='Davoi: orcs at the entrance', mobs=['Orcish_Fighter', 'Orcish_Cursemaker',
         'Orcish_Serjeant'], fill=['Davoi_Hornet'], parties=1, kind='alternate', near='jugner_forest',
         guide=(19, 22), src='H F', note='bats that pop at night aggro'),
    dict(zone='yughott_grotto', name='Yughott Grotto: orcs', mobs=['Orcish_Fighter', 'Orcish_Cursemaker'],
         parties=2, kind='alternate', guide=(19, 22), src='H F', note='orcs link by sight'),
    dict(zone='outer_horutoto_ruins', name='Outer Horutoto Ruins: Ghouls', mobs=['Ghoul'], parties=1,
         kind='alternate', guide=(20, 23), src='F', note='undead: Monk or magic'),
    dict(zone='gusgen_mines', name='Gusgen Mines: Ghouls', mobs=['Ghoul', 'Bandersnatch'], parties=1,
         kind='alternate', guide=(19, 22), src='F', note='undead: Monk or magic'),
    dict(zone='lower_delkfutts_tower', name="Lower Delkfutt's Tower: bats, goblins and Gigas",
         mobs=['Seeker_Bats', 'Ancient_Bat', 'Goblin_Mugger', 'Goblin_Leecher', 'Goblin_Gambler'],
         fill=['Giant_Gatekeeper', 'Giant_Guard', 'Giant_Sentry'], parties=2, kind='alternate',
         near='qufim_island', guide=(22, 24), src='H F', note='Giant Lobbers hurt; all aggressive'),
    dict(zone='ranguemont_pass', name='Ranguemont Pass: Seeker Bats and goblins',
         mobs=['Seeker_Bats', 'Goblin_Mugger', 'Goblin_Leecher', 'Goblin_Gambler'], parties=1, kind='alternate',
         guide=(21, 24), src='H F', note='an Ooze sits between the goblin spawns'),
    dict(zone='the_sanctuary_of_zitah', name="Sanctuary of Zi'Tah: Ancient Bats and goblins",
         mobs=['Ancient_Bat', 'Goblin_Mugger', 'Goblin_Gambler', 'Goblin_Leecher'], parties=1, kind='alternate',
         near='meriphataud_mountains', guide=(21, 24), src='H F',
         note='one party; all aggressive; the Rock Golem senses magic'),
    dict(zone='gusgen_mines', name='Gusgen Mines: Gallinippers', mobs=['Gallinipper'], parties=1,
         kind='alternate', guide=(26, 30), src='F', note='Feu Follets on the way'),

    # ---------------------------------------------------------------- Kazham's jungles, Bibiki, Altepa
    dict(zone='yuhtunga_jungle', name='Yuhtunga Jungle: Mandragoras', mobs=['Yuhtunga_Mandragora'], parties=2,
         kind='standard', guide=(24, 28), src='H F', note='a Goblin Smithy walks by'),
    dict(zone='yuhtunga_jungle', name='Yuhtunga Jungle: Ivory Lizards', mobs=['Ivory_Lizard'],
         fill=['Jungle_Coeurl'], parties=1, kind='alternate', guide=(26, 30), src='H', note='Coeurls from Lv28'),
    dict(zone='yuhtunga_jungle', name='Yuhtunga Jungle: the bee log (Death Jackets)', mobs=['Death_Jacket'],
         parties=1, kind='alternate', guide=(27, 31), src='H', note='camp inside the tunnel'),
    dict(zone='yhoator_jungle', name='Yhoator Jungle: Mandragoras', mobs=['Yhoator_Mandragora'], parties=3,
         kind='standard', guide=(28, 32), src='H F', note='melees at the top of the range for the goblins'),
    dict(zone='bibiki_bay', name='Bibiki Bay: docks (Efts, Dhalmels, Ravens)',
         mobs=['Eft', 'Marine_Dhalmel', 'Island_Rarab', 'Raven'], parties=2, kind='alternate', guide=(27, 31),
         src='H F', note='Efts link by sound, Ravens by sight; Ravens from Lv29'),
    dict(zone='eastern_altepa_desert', name='Eastern Altepa Desert: Giant Spiders', mobs=['Giant_Spider'],
         parties=2, kind='alternate', near='korroloka_tunnel', guide=(27, 30), src='F',
         note='Earth Elemental in sandstorms'),

    # ---------------------------------------------------------------- (2026-12-11) more of each zone's monsters
    # Meli: "Other monsters in a zone should be fought as well and not also the lowest ... sheeps and damselfly ... We
    # want zones to be diversified". Camps from our own spawn data (the guides name few camps per zone): families parties
    # of the era fought there, at this server's levels.
    dict(zone='valkurm_dunes', name='Valkurm Dunes: Thread Leeches and Snippers', mobs=['Thread_Leech', 'Snipper'],
         parties=2, kind='alternate', guide=(17, 20), src='our data', note='leeches drain HP; Bogy at night on the sand'),
    dict(zone='la_theine_plateau', name='La Theine Plateau: Rock Eaters and Huge Wasps', mobs=['Rock_Eater', 'Huge_Wasp'],
         parties=2, kind='alternate', guide=(10, 11), src='our data', note='orcs and goblins walk the plateau'),
    dict(zone='la_theine_plateau', name='La Theine Plateau: Grass Funguars and Thickshells',
         mobs=['Grass_Funguar', 'Thickshell'], parties=2, kind='alternate', guide=(10, 12), src='our data',
         note='funguar spores put to sleep'),
    dict(zone='konschtat_highlands', name='Konschtat Highlands: Rock Eaters', mobs=['Rock_Eater'], fill=['Mist_Lizard'],
         parties=2, kind='alternate', guide=(10, 11), src='our data', note='Quadav near the Gustaberg side'),
    dict(zone='tahrongi_canyon', name='Tahrongi Canyon: Killer Bees and Akbaba', mobs=['Killer_Bee', 'Akbaba'],
         parties=2, kind='alternate', guide=(10, 12), src='our data', note='bees poison; Yagudo near the Meriphataud side'),
    dict(zone='jugner_forest', name='Jugner Forest: Wandering Saplings and Screamers',
         mobs=['Wandering_Sapling', 'Screamer'], parties=2, kind='alternate', guide=(12, 15), src='our data',
         note='orcs patrol the south of the forest'),
    dict(zone='jugner_forest', name='Jugner Forest: Brutal Sheep and Forest Leeches', mobs=['Brutal_Sheep', 'Forest_Leech'],
         parties=2, kind='alternate', guide=(16, 19), src='our data', note='Sheep Song (area sleep); Forest Tigers roam'),
    dict(zone='pashhow_marshlands', name='Pashhow Marshlands: Bog Bunnies and Water Wasps',
         mobs=['Water_Wasp', 'Bog_Bunny'], parties=2, kind='alternate', guide=(12, 15), src='our data',
         note='Quadav by Beadeaux; bats come out in the evening'),
    dict(zone='meriphataud_mountains', name='Meriphataud Mountains: Saplings and Jubjubs',
         mobs=['Wandering_Sapling', 'Jubjub'], parties=2, kind='alternate', guide=(12, 15), src='our data',
         note='Yagudo patrols near Castle Oztroja'),
    dict(zone='meriphataud_mountains', name='Meriphataud Mountains: Stag Beetles', mobs=['Stag_Beetle'],
         fill=['Crane_Fly'], parties=1, kind='alternate', guide=(18, 20), src='our data', note='Raptors roam the south'),
]
