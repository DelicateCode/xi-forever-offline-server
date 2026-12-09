-- Craftzilla's data (made by dev/craftzilla/build_craft_data.py: do not edit by hand).
-- items[id] = { name, stack, flags (1 Rare, 2 Ex), shop price, auction price, NPC sell price }
-- recipes[n] = { id, key item, { { craft 0-7, level }, ... }, crystal, { ingredients }, { NQ, HQ1, HQ2, HQ3 }, { quantities }, tag }
local items, recipes = {}, {}
local function R(r) recipes[#recipes + 1] = r end
items[2]={"Simple Bed",1,0,0,6000,400}
items[3]={"Oak Bed",1,0,0,36667,5000}
items[4]={"Mahogany Bed",1,0,0,36000,10212}
items[5]={"Bronze Bed",1,0,0,4000,1557}
items[6]={"Nobles Bed",1,0,0,32000,12500}
items[8]={"Royal Bed",1,0,0,137133,18700}
items[21]={"Desk",1,0,0,10000,158}
items[22]={"Workbench",1,0,0,1200,91}
items[23]={"Maple Table",1,0,0,900,158}
items[24]={"Oak Table",1,0,93600,10000,3120}
items[26]={"Tarutaru Desk",1,0,0,2000,1500}
items[29]={"Secretaire",1,0,0,17732,2418}
items[30]={"Bureau",1,0,0,32000,7010}
items[32]={"Dresser",1,0,164160,34000,9120}
items[33]={"Millionaire Desk",1,0,0,115506,24500}
items[43]={"Wicker Box",1,0,0,6000,750}
items[49]={"Coffer",1,0,25560,10000,1278}
items[51]={"Chest",1,0,0,2000,195}
items[55]={"Cabinet",1,0,67200,7900,3200}
items[56]={"Commode",1,0,0,9000,4900}
items[59]={"Chiffonier",1,0,55128,20000,4594}
items[61]={"Armoire",1,0,0,25000,12750}
items[76]={"Royal Bookshelf",1,0,0,37000,14625}
items[77]={"Bookshelf",1,0,0,84000,14600}
items[92]={"Tarutaru Stool",1,0,984,984,246}
items[95]={"Water Barrel",1,0,0,15000,2500}
items[96]={"Beverage Barrel",1,0,0,367,50}
items[97]={"Book Holder",1,0,0,1000,204}
items[98]={"Scimitar Cactus",1,0,0,2933,400}
items[99]={"Elshimo Palm",1,0,0,15000,400}
items[102]={"Flower Stand",1,0,0,1000,97}
items[103]={"Goldfish Bowl",1,1,0,50000,0}
items[104]={"Taru F. Screen",1,0,3843,3843,427}
items[120]={"F. Aquarium",1,0,0,100000,0}
items[121]={"S. Aquarium",1,0,0,27280,3720}
items[122]={"Amir Bed",1,0,0,15334,2091}
items[123]={"Athenienne",1,0,0,10025,1367}
items[124]={"Wardrobe",1,0,0,17732,2418}
items[125]={"Reliquary",1,0,0,14667,2000}
items[126]={"Falsiam Vase",1,0,0,11924,1626}
items[127]={"Coffee Table",1,0,0,69667,9500}
items[128]={"Console",1,0,0,10340,1410}
items[130]={"Marble Bed",1,0,0,73333,10000}
items[139]={"Star Globe",1,0,0,47500,13430}
items[143]={"Ngoma",1,0,0,31240,4260}
items[144]={"Caisson",1,0,0,7000,607}
items[145]={"Thurible",1,0,0,14065,1918}
items[146]={"Walahra Burner",1,0,0,102667,14000}
items[147]={"Imperial Tapestry",1,0,0,28131,3836}
items[148]={"Cartonnier",1,0,0,78000,6800}
items[149]={"Alchemists Tools",1,0,0,85067,11600}
items[150]={"Leather Pot",1,0,0,8866,1209}
items[185]={"Rook Banner",1,0,0,60500,8250}
items[186]={"Shield Plaque",1,0,0,58667,8000}
items[187]={"Buckler Plaque",1,0,0,73333,10000}
items[195]={"The Big One",1,0,0,79500,19500}
items[200]={"Tsahyan Mask",1,0,0,50000,8250}
items[201]={"Totem Pole",1,0,0,28131,3836}
items[207]={"Fire Lamp",1,0,0,58667,8000}
items[208]={"Ice Lamp",1,0,0,1000,0}
items[209]={"Wind Lamp",1,0,0,58667,8000}
items[210]={"Earth Lamp",1,0,0,58667,8000}
items[211]={"Lightning Lamp",1,0,0,58667,8000}
items[212]={"Water Lamp",1,0,0,58667,8000}
items[213]={"Light Lamp",1,0,0,58667,8000}
items[214]={"Dark Lamp",1,0,0,58667,8000}
items[216]={"Porc. Flowerpot",1,0,0,8000,200}
items[217]={"Brass Flowerpot",1,0,1000,1000,200}
items[222]={"Fighting Fish Tank",1,0,0,201100,1662}
items[223]={"River Aquarium",1,0,0,28131,3836}
items[224]={"Bay Aquarium",1,0,0,28131,3836}
items[225]={"Reef Aquarium",1,0,0,28131,3836}
items[314]={"9-drawer Almirah",1,0,0,80000,6800}
items[315]={"6-drawer Almirah",1,0,0,42000,5202}
items[316]={"3-drawer Almirah",1,0,0,30000,4800}
items[317]={"Bronze Rose",1,0,0,32267,4400}
items[318]={"Crystal Rose",1,0,0,35200,4800}
items[319]={"Shell Lamp",1,0,0,8866,1209}
items[321]={"Mythril Bell",1,0,0,19411,2647}
items[322]={"Horn Trophy",1,0,0,15525,2117}
items[326]={"Yellow Hobby Bo",1,0,0,7612,1038}
items[327]={"Red Hobby Bo",1,0,0,7612,1038}
items[328]={"Black Hobby Bo",1,0,0,7612,1038}
items[329]={"Blue Hobby Bo",1,0,0,7612,1038}
items[330]={"Green Hobby Bo",1,0,0,7612,1038}
items[331]={"Winged Altar",1,0,0,149637,20405}
items[332]={"Winged Plaque",1,0,0,145141,19792}
items[333]={"Winged Balance",1,0,0,144019,19639}
items[343]={"Harp Stool",1,0,0,14065,1918}
items[349]={"Ryl. Sqr. Bunk",1,0,0,33367,4550}
items[350]={"Rep. Lgn. Bedding",1,0,0,33367,4550}
items[351]={"Fed. Mrc. Hammock",1,0,0,50505,6887}
items[352]={"Half Partition",1,0,0,36667,5000}
items[353]={"Spence",1,0,0,30800,4200}
items[354]={"Bookstack",1,0,0,34100,4650}
items[355]={"Bread Crock",1,0,0,30250,4125}
items[357]={"Partition",1,0,0,30800,4200}
items[358]={"Credenza",1,0,0,51847,7070}
items[359]={"Bahut",1,0,0,3806,519}
items[360]={"Matka",1,0,0,3681,502}
items[361]={"Gallipot",1,0,0,14065,1918}
items[362]={"Fluoro-flora",1,0,0,44000,6000}
items[363]={"Amigo Cactus",1,0,0,1907,260}
items[364]={"Amiga Cactus",1,0,0,1907,260}
items[368]={"San. Tea Set",1,0,0,38133,5200}
items[369]={"Bas. Tea Set",1,0,0,35200,4800}
items[370]={"Win. Tea Set",1,0,0,14065,1918}
items[371]={"Butterfly Cage",1,1,0,19000,0}
items[372]={"Cricket Cage",1,1,0,30000,0}
items[373]={"Glowfly Cage",1,1,0,20000,0}
items[374]={"Parclose",1,0,0,71500,9750}
items[378]={"Blue 9d Almirah",1,0,0,63580,8670}
items[379]={"Blue 6d Almirah",1,0,0,41067,5600}
items[380]={"Blue 3d Almirah",1,0,0,38133,5200}
items[381]={"Green 9d Almirah",1,0,0,53167,7250}
items[382]={"Green 6d Almirah",1,0,0,41067,5600}
items[383]={"Green 3d Almirah",1,0,0,38133,5200}
items[384]={"Yellow 9d Almirah",1,0,0,53167,7250}
items[385]={"Yellow 6d Almirah",1,0,0,41067,5600}
items[386]={"Yellow 3d Almirah",1,0,0,35757,4876}
items[387]={"White 9d Almirah",1,0,0,53167,7250}
items[388]={"White 6d Almirah",1,0,0,41067,5600}
items[389]={"White 3d Almirah",1,0,0,38133,5200}
items[390]={"Carmine Desk",1,0,0,29333,4000}
items[391]={"Cerulean Desk",1,0,0,7700,1050}
items[392]={"Myrtle Desk",1,0,0,7700,1050}
items[393]={"Ecru Desk",1,0,0,7700,1050}
items[394]={"B. Tarutaru Desk",1,0,0,11000,1500}
items[395]={"G. Tarutaru Desk",1,0,0,11000,1500}
items[396]={"Y. Tarutaru Desk",1,0,0,1000,0}
items[397]={"W. Tarutaru Desk",1,0,0,11000,1500}
items[402]={"Blue Nobles Bed",1,0,0,92033,12550}
items[403]={"Green Nobles Bed",1,0,0,92033,12550}
items[404]={"Yel. Nobles Bed",1,0,0,92033,12550}
items[405]={"White Nobles Bed",1,0,0,92033,12550}
items[406]={"B. Tarutaru Screen",1,0,0,3131,427}
items[407]={"G. Tarutaru Screen",1,0,0,3131,427}
items[408]={"Y. Tarutaru Screen",1,0,0,1000,0}
items[409]={"W. Tarutaru Screen",1,0,0,3131,427}
items[410]={"Red Round Table",1,0,0,36256,4944}
items[411]={"Blue Round Table",1,0,0,36256,4944}
items[412]={"Green Rnd. Table",1,0,0,36256,4944}
items[413]={"Yellow Rnd. Table",1,0,0,36256,4944}
items[414]={"White Rnd. Table",1,0,0,36256,4944}
items[423]={"Tavern Bench",1,0,0,28417,3875}
items[424]={"Feasting Table",1,0,0,1000,0}
items[425]={"Girandola",1,0,0,50013,6820}
items[429]={"R. Storm Lantern",1,0,0,23467,3200}
items[430]={"B. Storm Lantern",1,0,0,23467,3200}
items[431]={"G. Storm Lantern",1,0,0,23467,3200}
items[432]={"Y. Storm Lantern",1,0,0,23467,3200}
items[433]={"W. Storm Lantern",1,0,0,1000,0}
items[450]={"Candelabrum",1,0,0,68200,9300}
items[459]={"Candle Holder",1,0,0,36373,4960}
items[472]={"Bkn. S.h. Rod",1,0,0,1000,0}
items[473]={"Broken Comp. Rod",1,0,0,11000,0}
items[482]={"Bkn. Clothespole",1,0,0,1000,0}
items[483]={"Bkn. Mithran Rod",1,0,0,32500,0}
items[484]={"Bkn. Taru. Rod",1,0,0,1000,0}
items[485]={"Bkn. Willow Rod",1,0,0,6,0}
items[486]={"Bkn. Yew Rod",1,0,0,100,0}
items[487]={"Bkn. Bamboo Rod",1,0,0,450,0}
items[488]={"Bkn. Fast. Rod",1,0,0,500,0}
items[489]={"Bkn. Lu Rod",1,0,0,1750000,0}
items[490]={"Bkn. Carbon Rod",1,0,0,1500,0}
items[491]={"Bkn. Glass Rod",1,0,0,1000,0}
items[505]={"Sheepskin",12,0,100,100,19}
items[506]={"Coeurl Leather",12,0,0,2200,1287}
items[529]={"Luminicloth",12,0,0,400,241}
items[534]={"Gausebit Grass",12,0,0,500,200}
items[541]={"Dhalmel Saliva",1,3,0,0,0}
items[557]={"Ahriman Lens",12,2,0,0,150}
items[582]={"Meteorite",12,2,0,0,37}
items[605]={"Pickaxe",99,0,200,200,50}
items[610]={"San Dor. Flour",12,0,45,45,15}
items[611]={"Rye Flour",12,0,30,30,10}
items[612]={"Kazham Peppers",12,0,45,45,15}
items[614]={"Mhaura Garlic",12,0,60,60,20}
items[615]={"Selbina Butter",12,0,60,60,15}
items[616]={"Pie Dough",12,0,60,60,20}
items[617]={"Ginger",12,0,161,161,31}
items[618]={"Blue Peas",12,0,21,21,7}
items[619]={"Popoto",12,0,36,36,12}
items[620]={"Tarutaru Rice",12,0,45,45,15}
items[621]={"Crying Mustard",12,0,21,21,7}
items[622]={"Dried Marjoram",12,0,36,36,12}
items[623]={"Bay Leaves",12,0,130,130,26}
items[624]={"Pamtam Kelp",12,0,24,24,8}
items[625]={"Apple Vinegar",12,0,66,66,22}
items[626]={"Black Pepper",12,0,255,255,51}
items[627]={"Maple Sugar",12,0,40,40,10}
items[628]={"Cinnamon",12,0,195,195,52}
items[629]={"Millioncorn",12,0,36,36,12}
items[630]={"Ogre Pumpkin",12,0,96,96,24}
items[631]={"Horo Flour",12,0,40,40,10}
items[632]={"Kukuru Bean",12,0,120,120,30}
items[633]={"Olive Oil",12,0,15,15,4}
items[635]={"Win. Tea Leaves",12,0,20,20,5}
items[636]={"Chamomile",12,0,97,97,26}
items[637]={"Slime Oil",12,0,1500,817,250}
items[638]={"Sage",12,0,138,138,37}
items[639]={"Chestnut",12,0,124,109,30}
items[640]={"Copper Ore",12,0,9,9,3}
items[641]={"Tin Ore",12,0,30,20,10}
items[642]={"Zinc Ore",12,0,200,111,25}
items[643]={"Iron Ore",12,0,675,500,150}
items[644]={"Mythril Ore",12,0,1500,575,250}
items[645]={"Darksteel Ore",12,0,7000,3500,475}
items[646]={"Adaman Ore",12,0,0,7000,725}
items[647]={"Molybdenum Ore",12,0,0,8000,5000}
items[648]={"Copper Ingot",12,0,0,466,30}
items[649]={"Bronze Ingot",12,0,57,57,19}
items[650]={"Brass Ingot",12,0,0,400,50}
items[651]={"Iron Ingot",12,0,2700,1834,600}
items[652]={"Steel Ingot",12,0,3517,3517,750}
items[653]={"Mythril Ingot",12,0,0,3200,1250}
items[654]={"Darksteel Ingot",12,0,0,6900,2375}
items[655]={"Adaman Ingot",12,0,0,30000,3625}
items[656]={"Beastcoin",12,0,0,11,10}
items[657]={"Tama-hagane",12,0,4690,4100,1000}
items[658]={"Damascus Ingot",12,0,0,400000,10000}
items[659]={"Tin Ingot",12,0,0,105,45}
items[660]={"Bronze Sheet",12,0,61,61,23}
items[661]={"Brass Sheet",12,0,300,300,60}
items[662]={"Iron Sheet",12,0,4050,3166,900}
items[663]={"Mythril Sheet",12,0,12000,4300,1500}
items[664]={"Darksteel Sheet",12,0,28000,6800,2850}
items[665]={"Adaman Sheet",12,0,0,34000,3915}
items[666]={"Steel Sheet",12,0,10000,5000,1200}
items[667]={"Blsd. Mtl. Sheet",12,0,0,15000,1600}
items[668]={"Ocl. Sheet",12,0,0,50000,16000}
items[669]={"Mlbd. Sheet",12,0,0,33000,8100}
items[670]={"Aluminum Sheet",12,0,0,1201,1200}
items[671]={"Silver Sheet",12,0,0,1900,341}
items[672]={"Bronze Scales",12,0,0,55,27}
items[673]={"Brass Scales",12,0,210,210,70}
items[674]={"Iron Scales",12,0,0,2200,1050}
items[675]={"Adaman Scales",12,0,0,11088,1512}
items[676]={"Steel Scales",12,0,0,3084,1400}
items[677]={"White Steel",12,0,0,0,0}
items[678]={"Aluminum Ore",12,0,5000,2800,204}
items[679]={"Aluminum Ingot",12,0,0,25000,1000}
items[680]={"Iron Chain",12,0,0,4500,1050}
items[681]={"Mythril Chain",12,0,10500,6000,1750}
items[682]={"Darksteel Chain",12,0,0,12800,3325}
items[683]={"Adaman Chain",12,0,0,48000,7250}
items[684]={"Aluminum Chain",12,0,0,6989,953}
items[685]={"Khroma Ore",12,0,0,287000,725}
items[686]={"Im. Wootz Ingot",12,0,0,1000000,3770}
items[688]={"Arrowwood Log",12,0,12,12,5}
items[689]={"Lauan Log",12,0,27,22,9}
items[690]={"Elm Log",12,0,1378,1378,383}
items[691]={"Maple Log",12,0,45,33,15}
items[693]={"Walnut Log",12,0,640,222,122}
items[694]={"Chestnut Log",12,0,2119,584,471}
items[695]={"Willow Log",12,0,120,100,40}
items[696]={"Yew Log",12,0,330,144,88}
items[697]={"Holly Log",12,0,528,142,141}
items[698]={"Ash Log",12,0,60,60,24}
items[699]={"Oak Log",12,0,4000,2000,790}
items[700]={"Mahogany Log",12,0,4500,4500,1100}
items[701]={"Rosewood Log",12,0,4500,1400,980}
items[702]={"Ebony Log",12,0,5000,2300,1280}
items[703]={"Petrified Log",12,0,0,2800,2150}
items[704]={"Bamboo Stick",12,0,96,96,36}
items[705]={"Arrowwood Lbr.",12,0,3,3,1}
items[706]={"Lauan Lumber",12,0,27,27,9}
items[707]={"Elm Lumber",12,0,1723,1723,383}
items[708]={"Maple Lumber",12,0,45,45,15}
items[710]={"Chestnut Lumber",12,0,2119,1000,471}
items[711]={"Walnut Lumber",12,0,0,222,122}
items[712]={"Willow Lumber",12,0,120,55,40}
items[713]={"Yew Lumber",12,0,330,330,88}
items[714]={"Holly Lumber",12,0,607,222,162}
items[715]={"Ash Lumber",12,0,72,72,24}
items[716]={"Oak Lumber",12,0,4740,2122,790}
items[717]={"Mahogany Lbr.",12,0,0,5800,1100}
items[718]={"Rosewood Lbr.",12,0,0,2700,980}
items[719]={"Ebony Lumber",12,0,0,2900,1280}
items[720]={"Ancient Lumber",12,0,0,3900,2150}
items[721]={"Rattan Lumber",12,0,168,111,40}
items[722]={"Divine Log",12,0,0,548000,2900}
items[723]={"Divine Lumber",12,0,0,500000,2900}
items[724]={"Magnolia Lumber",12,0,0,0,0}
items[725]={"Hickory Lumber",12,0,0,0,0}
items[726]={"Stl. Wal. Lumber",12,0,0,3333,60}
items[727]={"Dogwood Log",12,0,2000,1000,5}
items[728]={"Dogwd. Lumber",12,0,0,2000,5}
items[729]={"Bloodwood Log",12,0,0,13500,1400}
items[730]={"Bldwd. Lumber",12,0,0,20000,1360}
items[736]={"Silver Ore",12,0,315,300,70}
items[737]={"Gold Ore",12,0,3000,1375,420}
items[738]={"Platinum Ore",12,0,6000,5667,780}
items[739]={"Orichalcum Ore",12,0,0,10000,850}
items[744]={"Silver Ingot",12,0,0,1500,350}
items[745]={"Gold Ingot",12,0,0,5800,2100}
items[746]={"Platinum Ingot",12,0,0,23000,3900}
items[747]={"Ocl. Ingot",12,0,0,38000,16000}
items[748]={"Gold Beastcoin",12,0,0,1000,420}
items[749]={"Mtl. Beastcoin",12,0,0,500,47}
items[750]={"Silver Beastcoin",12,0,0,220,28}
items[751]={"Plt. Beastcoin",12,0,0,5000,840}
items[752]={"Gold Sheet",12,0,32000,6000,2065}
items[754]={"Platinum Sheet",12,0,0,27000,3750}
items[760]={"Silver Chain",12,0,23000,3000,1560}
items[761]={"Gold Chain",12,0,58000,13000,3433}
items[762]={"Platinum Chain",12,0,0,40000,4650}
items[763]={"Ocl. Chain",12,0,0,90000,13800}
items[764]={"Brass Chain",12,0,0,777,55}
items[768]={"Flint Stone",12,0,0,25,5}
items[769]={"Red Rock",12,0,1288,1288,200}
items[770]={"Blue Rock",12,0,1288,500,200}
items[771]={"Yellow Rock",12,0,1288,1000,200}
items[772]={"Green Rock",12,0,1288,500,200}
items[773]={"Translucent Rock",12,0,1288,417,200}
items[774]={"Purple Rock",12,0,1288,584,200}
items[775]={"Black Rock",12,0,1288,500,200}
items[776]={"White Rock",12,0,1288,201,200}
items[784]={"Jadeite",12,0,0,2401,2400}
items[785]={"Emerald",12,0,0,4000,3800}
items[786]={"Ruby",12,0,0,48100,3800}
items[787]={"Diamond",12,0,0,5000,3800}
items[788]={"Peridot",12,0,8000,1700,1200}
items[789]={"Topaz",12,0,0,20000,3800}
items[790]={"Garnet",12,0,8000,2000,1200}
items[791]={"Aquamarine",12,0,0,2401,2400}
items[792]={"Pearl",12,0,11000,1201,1200}
items[793]={"Black Pearl",12,0,12000,2000,1200}
items[794]={"Sapphire",12,0,0,13500,3800}
items[795]={"Lapis Lazuli",12,0,1397,1000,207}
items[796]={"Light Opal",12,0,1397,250,207}
items[797]={"Painite",12,0,0,3000,2400}
items[798]={"Turquoise",12,0,8000,2000,1200}
items[799]={"Onyx",12,0,1397,208,207}
items[800]={"Amethyst",12,0,1397,500,207}
items[801]={"Chrysoberyl",12,0,0,2401,2400}
items[802]={"Moonstone",12,0,0,2401,2400}
items[803]={"Sunstone",12,0,0,2401,2400}
items[804]={"Spinel",12,0,0,15000,3800}
items[805]={"Zircon",12,0,0,2401,2400}
items[806]={"Tourmaline",12,0,1397,300,207}
items[807]={"Sardonyx",12,0,1397,246,207}
items[808]={"Goshenite",12,0,8000,2000,1200}
items[809]={"Clear Topaz",12,0,1397,275,207}
items[810]={"Fluorite",12,0,0,2401,2400}
items[811]={"Ametrine",12,0,8000,1201,1200}
items[812]={"Deathstone",12,0,0,33000,3800}
items[813]={"Angelstone",12,0,0,5000,3800}
items[814]={"Amber",12,0,1397,417,207}
items[815]={"Sphene",12,0,8000,1400,1224}
items[816]={"Silk Thread",12,0,475,475,203}
items[817]={"Grass Thread",12,0,45,45,15}
items[818]={"Cotton Thread",12,0,120,120,40}
items[819]={"Linen Thread",12,0,150,150,100}
items[820]={"Wool Thread",12,0,2700,1000,600}
items[821]={"Rainbow Thread",12,0,0,4700,1320}
items[822]={"Silver Thread",12,0,585,585,200}
items[823]={"Gold Thread",12,0,13338,4300,1140}
items[824]={"Grass Cloth",12,0,240,240,80}
items[825]={"Cotton Cloth",12,0,480,420,160}
items[826]={"Linen Cloth",12,0,0,2900,600}
items[827]={"Wool Cloth",12,0,0,3100,1800}
items[828]={"Velvet Cloth",12,0,0,2600,550}
items[829]={"Silk Cloth",12,0,21000,3700,1050}
items[830]={"Rainbow Cloth",12,0,0,6900,3915}
items[831]={"Shining Cloth",12,0,0,34000,9750}
items[832]={"Sheep Wool",12,0,675,300,150}
items[833]={"Moko Grass",12,0,15,15,5}
items[834]={"Saruta Cotton",12,0,30,30,10}
items[835]={"Flax Flower",12,0,187,187,50}
items[836]={"Damascene Cloth",12,0,0,100000,5000}
items[837]={"Malboro Fiber",12,0,0,5001,5000}
items[838]={"Spider Web",12,0,0,1150,660}
items[839]={"Crawler Cocoon",12,0,139,139,31}
items[840]={"Chocobo Fthr.",12,0,8,8,2}
items[841]={"Yagudo Feather",12,0,41,17,10}
items[842]={"Giant Bird Fthr.",12,0,0,1000,153}
items[843]={"G. Bird Plume",12,0,0,1100,528}
items[844]={"Phoenix Feather",12,0,0,2000,1560}
items[845]={"Black C. Feather",12,0,1239,500,250}
items[846]={"Insect Wing",12,0,0,21,20}
items[847]={"Bird Feather",12,0,0,30,2}
items[848]={"Dhalmel Leather",12,0,0,1800,466}
items[849]={"Undead Skin",12,0,0,2000,800}
items[850]={"Sheep Leather",12,0,0,1000,50}
items[851]={"Ram Leather",12,0,0,1388,604}
items[852]={"Lizard Skin",12,0,600,310,65}
items[853]={"Raptor Skin",12,0,2155,1900,479}
items[854]={"Cockatrice Skin",12,0,2650,600,589}
items[855]={"Tiger Leather",12,0,0,2222,768}
items[856]={"Rabbit Hide",12,0,80,80,15}
items[857]={"Dhalmel Hide",12,0,2400,400,200}
items[858]={"Wolf Hide",12,0,483,483,129}
items[859]={"Ram Skin",12,0,937,517,250}
items[860]={"Behemoth Hide",12,0,0,700000,750}
items[861]={"Tiger Hide",12,0,1312,792,350}
items[862]={"Behem. Leather",12,0,0,900000,1500}
items[863]={"Coeurl Hide",12,0,2700,1000,600}
items[864]={"Fish Scales",12,0,96,59,24}
items[865]={"Nidhogg Scales",12,0,0,2523,344}
items[866]={"Wyvern Scales",12,0,0,3334,1040}
items[867]={"Dragon Scales",12,0,0,310000,4450}
items[868]={"Pugil Scales",12,0,0,25,24}
items[869]={"Lizard Molt",12,0,0,33,5}
items[870]={"Smth. Shp. Lth.",12,0,0,367,50}
items[871]={"Calig. Wolf Hide",12,0,0,946,129}
items[872]={"Tgh. Dhal. Lth.",12,0,0,3417,466}
items[873]={"Light Ram Lth.",12,0,0,1833,250}
items[874]={"Amaltheia Hide",12,0,0,100000,1325}
items[875]={"Amaltheia Lth.",12,0,0,19433,2650}
items[876]={"Manta Skin",12,0,0,1051,1050}
items[877]={"Manta Leather",12,0,0,20000,1085}
items[878]={"Karakul Skin",12,0,600,600,19}
items[879]={"Karakul Leather",12,0,0,11500,50}
items[880]={"Bone Chip",12,0,150,55,19}
items[881]={"Crab Shell",12,0,2500,384,383}
items[882]={"Sheep Tooth",12,0,150,150,50}
items[883]={"Behemoth Horn",12,0,0,27000,4375}
items[884]={"Blk. Tiger Fang",12,0,2000,684,430}
items[885]={"Turtle Shell",12,0,6000,1300,1200}
items[886]={"Demon Skull",12,0,0,39000,3562}
items[887]={"Coral Fragment",12,0,0,2250,1750}
items[888]={"Seashell",12,0,90,42,30}
items[889]={"Beetle Shell",12,0,500,117,65}
items[891]={"Bat Fang",12,0,0,25,8}
items[893]={"Giant Femur",12,0,1400,317,203}
items[894]={"Beetle Jaw",12,0,1000,620,121}
items[895]={"Ram Horn",12,0,1800,1000,600}
items[896]={"Scorpion Shell",12,0,3000,817,426}
items[897]={"Scorpion Claw",12,0,2400,492,273}
items[898]={"Chicken Bone",12,0,30,30,10}
items[900]={"Fish Bones",12,0,0,73,10}
items[901]={"Venomous Claw",12,0,0,176000,5000}
items[902]={"Demon Horn",12,0,0,900,666}
items[903]={"Dragon Talon",12,0,0,90000,1900}
items[905]={"Wyvern Skull",12,0,0,5339,728}
items[908]={"Adamantoise Shell",12,0,0,20000,14500}
items[909]={"Guivres Skull",12,0,0,180000,6978}
items[912]={"Beehive Chip",12,0,40,40,10}
items[913]={"Beeswax",12,0,0,1300,30}
items[914]={"Mercury",12,0,1125,675,300}
items[915]={"Toad Oil",12,0,2700,2700,600}
items[917]={"Parchment",12,0,1980,1200,103}
items[918]={"Mistletoe",12,0,0,1000,471}
items[919]={"Boyahda Moss",12,0,0,750,307}
items[920]={"Malboro Vine",12,0,1084,400,241}
items[921]={"Ahriman Tears",12,0,1000,1000,16}
items[922]={"Bat Wing",12,0,0,96,15}
items[923]={"Dryad Root",12,0,1800,300,241}
items[924]={"Fiend Blood",12,0,605,210,121}
items[925]={"Giant Stinger",12,0,0,163,162}
items[926]={"Lizard Tail",12,0,0,31,30}
items[927]={"Coeurl Whisker",12,0,0,917,210}
items[928]={"Bomb Ash",12,0,515,515,103}
items[929]={"Black Ink",12,0,0,433,299}
items[930]={"Beastman Blood",12,0,0,2200,383}
items[931]={"Cermet Chunk",12,0,5000,5000,500}
items[932]={"Carbon Fiber",12,0,1900,888,200}
items[933]={"Glass Fiber",12,0,600,409,160}
items[934]={"Yuhtunga Sulfur",1,3,0,0,24}
items[935]={"Ahriman Wing",12,0,0,3000,344}
items[936]={"Rock Salt",12,0,15,15,4}
items[937]={"Animal Glue",12,0,300,300,30}
items[939]={"Hecteyes Eye",12,0,2100,300,150}
items[940]={"Revival Root",12,0,0,150,52}
items[941]={"Red Rose",12,0,80,80,20}
items[942]={"Phil. Stone",12,0,0,14000,3900}
items[943]={"Poison Dust",12,0,320,81,80}
items[944]={"Venom Dust",12,0,1035,833,207}
items[945]={"Paralysis Dust",12,0,2000,834,400}
items[947]={"Firesand",12,0,5000,888,320}
items[949]={"Rain Lily",12,0,96,96,24}
items[950]={"Tahrongi Cactus",12,2,0,0,0}
items[951]={"Wijnruit",12,0,90,90,30}
items[952]={"Poison Flour",12,0,515,515,104}
items[953]={"Treant Bulb",12,0,0,334,40}
items[954]={"Magic Pot Shard",12,0,4704,1000,640}
items[955]={"Golem Shard",12,0,0,2250,1040}
items[956]={"Lilac",12,0,120,120,30}
items[957]={"Amaryllis",12,0,120,120,30}
items[1020]={"Sickle",99,0,300,188,75}
items[1021]={"Hatchet",99,0,312,312,125}
items[1022]={"Thiefs Tools",12,0,3960,2000,180}
items[1023]={"Living Key",12,0,5258,1500,300}
items[1108]={"Sulfur",12,0,573,333,45}
items[1109]={"Artificial Lens",12,0,0,1555,310}
items[1110]={"Beetle Blood",12,0,0,20000,10000}
items[1111]={"Gelatin",12,0,900,222,150}
items[1115]={"Skeleton Key",12,0,0,3700,500}
items[1116]={"Manticore Hide",12,0,0,1000,760}
items[1117]={"Manticore Lth.",12,0,0,3600,860}
items[1118]={"Antican Pauldron",12,0,0,1417,100}
items[1120]={"Casablanca",12,0,1890,1890,300}
items[1121]={"Antican Robe",12,0,0,400,162}
items[1122]={"Wyvern Skin",12,0,0,10000,960}
items[1123]={"Manticore Fang",12,0,0,631,630}
items[1124]={"Wyvern Wing",12,0,0,2700,1987}
items[1132]={"Raxa",12,0,0,9000,8700}
items[1133]={"Dragon Blood",12,0,0,70000,1900}
items[1134]={"Bast Parchment",12,0,810,500,30}
items[1155]={"Iron Sand",12,0,436,200,79}
items[1156]={"Crawler Calculus",12,0,0,200,3}
items[1161]={"Uchitake",99,0,30,30,10}
items[1163]={"Manticore Hair",12,0,0,3500,210}
items[1164]={"Tsurara",99,0,30,30,10}
items[1165]={"Doll Shard",12,0,0,2000,1040}
items[1167]={"Kawahori-ogi",99,0,30,30,10}
items[1170]={"Makibishi",99,0,30,30,10}
items[1173]={"Hiraishin",99,0,30,30,10}
items[1176]={"Mizu-deppo",99,0,30,30,10}
items[1179]={"Shihei",99,0,124,41,25}
items[1182]={"Jusatsu",99,0,124,111,25}
items[1185]={"Kaginawa",99,0,124,124,25}
items[1188]={"Sairui-ran",99,0,124,63,25}
items[1191]={"Kodoku",99,0,124,38,25}
items[1193]={"H.q. Crab Shell",12,0,0,4000,3325}
items[1194]={"Shinobi-tabi",99,0,124,65,25}
items[1196]={"Qiqirn Cape",12,0,0,10000,0}
items[1211]={"Brz. Bolt Heads",99,0,0,9,1}
items[1212]={"Mtl. Bolt Heads",99,0,0,181,102}
items[1213]={"Dst. Bolt Heads",99,0,0,202,114}
items[1214]={"Stone Arrowhd.",99,0,0,10,1}
items[1215]={"Bone Arrowhd.",99,0,0,3,2}
items[1216]={"Iron Arrowheads",99,0,0,101,5}
items[1217]={"Slv. Arrowheads",99,0,0,232,23}
items[1218]={"Fire Arrowheads",99,0,0,447,61}
items[1219]={"Ice Arrowheads",99,0,0,447,61}
items[1220]={"Ltng. Arrowhd.",99,0,0,447,61}
items[1221]={"Chocobo Fltchg.",99,0,0,60,1}
items[1222]={"Yagudo Fltchg.",99,0,0,40,4}
items[1223]={"Bird Fletchings",99,0,0,40,3}
items[1224]={"Insect Fltchg.",99,0,0,60,5}
items[1225]={"Gold Nugget",12,0,0,567,175}
items[1226]={"Mythril Nugget",12,0,0,833,125}
items[1227]={"Platinum Nugget",12,0,0,3000,270}
items[1228]={"Dst. Nugget",12,0,2700,500,213}
items[1229]={"Adaman Nugget",12,0,0,1542,326}
items[1230]={"Copper Nugget",12,0,105,83,1}
items[1231]={"Brass Nugget",12,0,40,40,5}
items[1232]={"Bronze Nugget",12,0,70,70,12}
items[1233]={"Silver Nugget",12,0,200,200,25}
items[1234]={"Iron Nugget",12,0,500,334,75}
items[1235]={"Steel Nugget",12,0,800,800,90}
items[1239]={"Goblin Doll",12,0,490,220,30}
items[1240]={"Koma",12,0,210,210,44}
items[1241]={"Twinkle Powder",12,0,375,375,77}
items[1242]={"Bln. Bolt Heads",99,0,0,68,35}
items[1243]={"Acid Bolt Heads",99,0,0,296,40}
items[1244]={"Holy Bolt Heads",99,0,0,51,50}
items[1245]={"Vnm. Bolt Heads",99,0,0,41,40}
items[1246]={"Bld. Bolt Heads",99,0,0,228,50}
items[1247]={"Slp. Bolt Heads",99,0,0,202,40}
items[1248]={"Beetle Arrowhd.",99,0,0,70,10}
items[1249]={"Horn Arrowheads",99,0,0,242,20}
items[1250]={"Scp. Arrowhd.",99,0,0,146,30}
items[1251]={"Demon Arrowhd.",99,0,0,202,47}
items[1252]={"Poison Arrowhd.",99,0,0,330,45}
items[1253]={"Sleep Arrowhd.",99,0,0,404,52}
items[1254]={"Blk. Chc. Fltchg.",99,0,0,217,20}
items[1255]={"Fire Ore",12,0,0,74000,3625}
items[1256]={"Ice Ore",12,0,0,49000,3625}
items[1257]={"Wind Ore",12,0,0,75000,3625}
items[1258]={"Earth Ore",12,0,0,68000,3625}
items[1259]={"Lightning Ore",12,0,0,64000,3625}
items[1260]={"Water Ore",12,0,0,73000,3625}
items[1261]={"Light Ore",12,0,0,68000,3625}
items[1262]={"Dark Ore",12,0,0,60000,3625}
items[1263]={"Leshonki Bulb",12,0,0,31900,4350}
items[1264]={"Grt. Boyahda Moss",12,0,0,40000,4024}
items[1265]={"4lf. Korrin Bud",12,0,0,50000,2000}
items[1269]={"Mana Barrel",12,0,0,249,34}
items[1270]={"Arachne Web",12,0,0,8000,1150}
items[1271]={"Pigeons Blood",12,0,0,60000,350}
items[1272]={"Arioch Fang",12,0,0,10000,502}
items[1273]={"Namtar Bone",12,0,0,12500,571}
items[1274]={"Southern Pearl",12,0,0,100000,1000}
items[1275]={"Amemet Skin",12,0,0,60000,1210}
items[1276]={"Tarasque Skin",12,0,0,95000,2900}
items[1277]={"Lindwurm Skin",12,0,0,70000,1987}
items[1278]={"Twinthread",12,0,0,20000,810}
items[1279]={"Taffeta Cloth",12,0,0,11000,1500}
items[1280]={"Sarcenet Cloth",12,0,0,19050,194}
items[1281]={"Cheviot Cloth",12,0,0,300000,2900}
items[1282]={"Flauros Whisker",12,0,0,70000,924}
items[1283]={"Ose Whisker",12,0,0,1392,1391}
items[1284]={"Inferno Core",12,0,0,14960,2040}
items[1285]={"Luminous Core",12,0,0,15253,2080}
items[1286]={"Spirit Core",12,0,0,15253,2080}
items[1287]={"Frigid Core",12,0,0,15253,2080}
items[1288]={"Wooden Hktk. Eye",12,0,0,0,0}
items[1289]={"Burning Hktk. Eye",12,0,0,0,0}
items[1290]={"Earthen Hktk. Eye",12,0,0,0,0}
items[1291]={"Golden Hktk. Eye",12,0,0,0,0}
items[1292]={"Damp Hktk. Eye",12,0,0,0,0}
items[1293]={"Narasimha Hide",12,0,0,6000,1485}
items[1294]={"Arachne Thread",12,0,0,8850,1150}
items[1295]={"Twincoon",12,0,0,10000,720}
items[1296]={"Yowie Skin",12,0,0,56000,1200}
items[1297]={"Narasimha Lth.",12,0,0,5661,772}
items[1298]={"Hktk. Eye Cluster",1,0,0,0,0}
items[1299]={"Fire Bead",12,0,0,90000,3987}
items[1300]={"Ice Bead",12,0,0,68000,3987}
items[1301]={"Wind Bead",12,0,0,98000,3987}
items[1302]={"Earth Bead",12,0,0,85000,3987}
items[1303]={"Lightning Bead",12,0,0,77000,3987}
items[1304]={"Water Bead",12,0,0,96000,3987}
items[1305]={"Light Bead",12,0,0,90000,3987}
items[1306]={"Dark Bead",12,0,0,69000,3987}
items[1307]={"Silver Leaf",12,0,0,266,250}
items[1308]={"Mythril Leaf",12,0,0,851,850}
items[1309]={"Gold Leaf",12,0,0,1251,1250}
items[1310]={"Platinum Leaf",12,0,0,3000,1750}
items[1311]={"Oxblood",12,0,0,13251,13250}
items[1312]={"Angel Skin",12,0,0,447500,10750}
items[1313]={"Sirens Hair",12,0,0,140000,6000}
items[1344]={"Cursed Kabuto",1,0,0,570000,11262}
items[1345]={"Cursed Kabuto -1",1,0,0,2850000,12901}
items[1346]={"Cursed Togi",1,0,0,1140000,19212}
items[1347]={"Cursed Togi -1",1,0,0,5700000,21050}
items[1348]={"Cursed Kote",1,0,0,551000,11130}
items[1349]={"Cursed Kote -1",1,0,0,2755000,12766}
items[1350]={"Cursed Haidate",1,0,0,285000,10467}
items[1351]={"Cursed Haidate -1",1,0,0,5000000,12086}
items[1352]={"Cursed Sune-ate",1,0,0,290000,9010}
items[1353]={"C. Sune-ate -1",1,0,0,2000000,10593}
items[1354]={"Cursed Celata",1,0,0,60000,9937}
items[1355]={"Cursed Celata -1",1,0,0,1500000,10185}
items[1356]={"Cursed Hauberk",1,0,0,60000,27030}
items[1357]={"Cursed Hauberk -1",1,0,0,60000000,27705}
items[1358]={"Cursed Mufflers",1,0,0,15000,8353}
items[1359]={"C. Mufflers -1",1,0,0,1010000,10185}
items[1360]={"Cursed Breeches",1,0,0,10000,9010}
items[1361]={"C. Breeches -1",1,0,0,1100000,9235}
items[1362]={"Cursed Sollerets",1,0,0,19001,15767}
items[1363]={"C. Sollerets -1",1,0,0,1900000,15767}
items[1364]={"Cursed Crown",1,0,0,154000,6625}
items[1365]={"Cursed Crown -1",1,0,0,1400000,6757}
items[1366]={"Cursed Dalmatica",1,0,0,500000,25804}
items[1367]={"C. Dalmatica -1",1,0,0,2500000,25804}
items[1368]={"Cursed Mitts",1,0,0,20000,10865}
items[1369]={"Cursed Mitts -1",1,0,0,15000000,10457}
items[1370]={"Cursed Slacks",1,0,0,400000,19875}
items[1371]={"Cursed Slacks -1",1,0,0,25000000,20371}
items[1372]={"Cursed Pumps",1,0,0,470000,20007}
items[1373]={"Cursed Pumps -1",1,0,0,2350000,21865}
items[1374]={"Cursed Schaller",1,0,0,30000,10750}
items[1375]={"Cursed Schaller -1",1,0,0,2000000,10427}
items[1376]={"Cursed Cuirass",1,0,0,120000,39150}
items[1377]={"Cursed Cuirass -1",1,0,0,2000000,39150}
items[1378]={"C. Handschuhs",1,0,0,39000,11000}
items[1379]={"C. Handschuhs -1",1,0,0,6000000,11275}
items[1380]={"Cursed Diechlings",1,0,0,50000,11500}
items[1381]={"C. Diechlings -1",1,0,0,1500000,11500}
items[1382]={"Cursed Schuhs",1,0,0,82500,11250}
items[1383]={"Cursed Schuhs -1",1,0,0,1800000,11250}
items[1384]={"Cursed Mask",1,0,0,20000,8347}
items[1385]={"Cursed Mask -1",1,0,0,2000000,9913}
items[1386]={"Cursed Mail",1,0,0,30000,15237}
items[1387]={"Cursed Mail -1",1,0,0,2000000,15237}
items[1388]={"Cursed Fng. Gnt.",1,0,0,9000,7420}
items[1389]={"Cursed F. Gnt. -1",1,0,0,1385000,7420}
items[1390]={"Cursed Cuisses",1,0,0,17500,10202}
items[1391]={"Cursed Cuisses -1",1,0,0,1090000,11181}
items[1392]={"Cursed Greaves",1,0,0,20000,6625}
items[1393]={"Cursed Greaves -1",1,0,0,1700000,8148}
items[1394]={"Cursed Cap",1,0,0,20001,16488}
items[1395]={"Cursed Cap -1",1,0,0,2000000,16488}
items[1396]={"Cursed Harness",1,0,0,172000,26482}
items[1397]={"Cursed Harness -1",1,0,0,2000000,26482}
items[1398]={"Cursed Gloves",1,0,0,80000,11130}
items[1399]={"Cursed Gloves -1",1,0,0,5400000,11130}
items[1400]={"Cursed Subligar",1,0,0,60000,10629}
items[1401]={"Cursed Subligar -1",1,0,0,2000000,10629}
items[1402]={"Cursed Leggings",1,0,0,41500,11925}
items[1403]={"C. Leggings -1",1,0,0,5400000,11388}
items[1409]={"Sirens Macrame",12,0,0,500000,15300}
items[1410]={"Sweet William",12,0,1872,1872,300}
items[1411]={"Phalaenopsis",12,0,1872,1872,300}
items[1412]={"Olive Flower",12,0,1872,1872,306}
items[1413]={"Cattleya",12,0,1890,1890,300}
items[1414]={"Wisteria Lumber",12,0,0,6625,6624}
items[1415]={"Urushi",12,0,55147,5000,4085}
items[1416]={"Kari. Arrowhd.",99,0,0,505,171}
items[1417]={"G. Bird Fltchg.",99,0,0,212,153}
items[1443]={"Dried Mugwort",12,0,0,5084,700}
items[1444]={"Divine Sap",12,0,0,5317,725}
items[1445]={"Freyas Tear",12,0,0,10000,5375}
items[1446]={"Lacquer Tree Log",12,0,50000,5000,3500}
items[1447]={"Lqr. Tree Lbr.",12,0,0,25667,3500}
items[1448]={"Lqr. Tree Sap",12,0,0,1600,875}
items[1458]={"Mammoth Tusk",12,0,0,6000,265}
items[1459]={"Griffon Leather",12,0,0,4000,2650}
items[1460]={"Koh-i-noor",12,0,0,13000,9937}
items[1461]={"Wootz Ingot",12,0,0,7500,3975}
items[1462]={"Lancewood Lbr.",12,0,0,5000,1987}
items[1463]={"Chronos Tooth",12,0,0,20000,2650}
items[1464]={"Lancewood Log",12,0,0,2900,2650}
items[1465]={"Granite",12,0,0,2651,2650}
items[1466]={"Relic Iron",12,0,0,6000,2650}
items[1467]={"Relic Steel",12,0,0,10000,5300}
items[1468]={"Marksmans Oil",12,0,0,10000,3312}
items[1469]={"Wootz Ore",12,0,0,6000,2650}
items[1470]={"Sparkling Stone",12,0,0,2651,2650}
items[1471]={"Sticky Rice",12,0,316,316,79}
items[1472]={"Gardenia Seed",12,0,369,369,123}
items[1473]={"H.q. Scp. Shell",12,0,0,3500,3420}
items[1475]={"Curry Powder",12,0,579,579,165}
items[1515]={"Fang Arrowhd.",99,0,0,25,16}
items[1516]={"Griffon Hide",12,0,0,2651,2650}
items[1517]={"Giant Frozen Head",12,0,0,3000,2650}
items[1518]={"Colossal Skull",12,0,0,2651,2650}
items[1519]={"Fresh Orc Liver",12,0,0,2651,2650}
items[1520]={"Goblin Grease",12,0,0,2651,2650}
items[1521]={"Slime Juice",12,0,0,2651,2650}
items[1522]={"Fresh Marjoram",12,0,0,33,1}
items[1523]={"Apple Mint",12,0,316,316,79}
items[1524]={"Fresh Mugwort",12,0,0,1250,79}
items[1554]={"Turmeric",12,0,432,432,129}
items[1555]={"Coriander",12,0,1061,1061,317}
items[1586]={"Titanictus Shell",12,0,0,500,350}
items[1587]={"H.q. Pugil Scls.",12,0,0,917,255}
items[1588]={"Tufa",12,0,20400,20400,3400}
items[1590]={"Holy Basil",12,0,536,536,200}
items[1591]={"H.q. Coeurl Hide",12,0,0,4000,860}
items[1592]={"Cactuar Root",12,0,0,50000,1060}
items[1606]={"Burning Memory",12,0,0,10,0}
items[1607]={"Bitter Memory",12,0,0,700,0}
items[1608]={"Fleeting Memory",12,0,0,8500,0}
items[1609]={"Profane Memory",12,0,0,10,0}
items[1610]={"Strtlng. Memory",12,0,0,1000,0}
items[1611]={"Somber Memory",12,0,0,1550,0}
items[1612]={"Radiant Memory",12,0,0,1500,0}
items[1613]={"Malevolent Mem.",12,0,0,900,0}
items[1615]={"Buffalo Horn",12,0,0,2688,2687}
items[1616]={"Antlion Jaw",12,0,0,3000,2687}
items[1617]={"Flytrap Leaf",12,0,0,1351,1350}
items[1618]={"Uragnite Shell",12,0,0,1501,1500}
items[1619]={"Hippogryph Fthr.",12,0,0,81000,1400}
items[1620]={"Taurus Horn",12,0,0,578,577}
items[1621]={"Taurus Wing",12,0,0,1238,1237}
items[1622]={"Bugard Tusk",12,0,4000,4000,742}
items[1623]={"Eft Skin",12,0,0,251,250}
items[1626]={"Avatar Blood",12,0,0,4000,3600}
items[1627]={"Arm. Arrowhd.",99,0,0,1188,162}
items[1628]={"Buffalo Hide",12,0,16000,2000,1900}
items[1629]={"Buffalo Leather",12,0,0,4444,1900}
items[1630]={"Cluster Ash",12,0,0,900,311}
items[1633]={"Clot Plasma",12,0,0,9100,300}
items[1634]={"Rhodonite",12,0,0,7000,600}
items[1635]={"Paktong Ingot",12,0,0,3200,600}
items[1636]={"Moblinweave",12,0,0,16000,600}
items[1637]={"Bugard Leather",12,0,0,1000,450}
items[1640]={"Bugard Skin",12,0,2500,449,448}
items[1641]={"Fire Anima",99,0,0,1800,0}
items[1642]={"Ice Anima",99,0,0,2500,0}
items[1643]={"Wind Anima",99,0,0,7300,0}
items[1644]={"Earth Anima",99,0,0,1000,0}
items[1645]={"Lightning Anima",99,0,0,1200,0}
items[1646]={"Water Anima",99,0,0,2200,0}
items[1647]={"Light Anima",99,0,0,3000,0}
items[1648]={"Dark Anima",99,0,0,2900,0}
items[1649]={"Scarlet Stone",12,0,0,2000,200}
items[1650]={"Kopparnickel Ore",12,0,800,433,200}
items[1651]={"Moblin Thread",12,0,0,2000,200}
items[1652]={"Rice Vinegar",12,0,150,150,50}
items[1654]={"Igneous Rock",12,0,0,181,180}
items[1655]={"Leather Pouch",12,0,0,1305,178}
items[1656]={"Brass Tank",12,0,0,2000,210}
items[1657]={"Bundling Twine",99,0,75,75,25}
items[1670]={"Sprt. Orichalcum",12,0,0,24567,3350}
items[1671]={"Bwtch. Ash Lbr.",12,0,0,176,24}
items[1672]={"Exor. Oak Lbr.",12,0,0,5793,790}
items[1673]={"Ether. Oak Lbr.",12,0,0,5793,790}
items[1674]={"Indurated Gold",12,0,0,15781,2152}
items[1675]={"Neutralizing Slv.",12,0,0,28600,3900}
items[1676]={"Frgd. Orichalcum",12,0,0,24567,3350}
items[1677]={"Aqueous Ocl.",12,0,0,117333,16000}
items[1678]={"Rogues Silver",12,0,0,28600,3900}
items[1679]={"Bewitched Gold",12,0,0,15400,2100}
items[1680]={"H.q. Bugard Skin",12,0,0,2000,1649}
items[1681]={"Light Steel",12,0,0,6350,750}
items[1683]={"Attohwa Ginseng",1,3,0,0,750}
items[1699]={"Scarlet Linen",12,0,0,6700,450}
items[1700]={"Bloodthread",12,0,0,3800,150}
items[1701]={"Fine Linen Cloth",12,0,0,4400,600}
items[1702]={"Smooth Velvet",12,0,0,27000,550}
items[1703]={"Kunwu Ore",12,0,0,25000,350}
items[1704]={"Kunwu Iron",12,0,0,60000,1400}
items[1705]={"Kunwu Sheet",12,0,0,100000,1400}
items[1711]={"Molybden. Ingot",12,0,0,57200,7800}
items[1712]={"Cashmere Wool",12,0,0,100000,540}
items[1713]={"Cashmere Thrd.",12,0,0,300000,1800}
items[1714]={"Cashmere Cloth",12,0,0,999999,5400}
items[1715]={"Vivified Coral",12,0,0,12833,1750}
items[1716]={"Smth. Btl. Jaw",12,0,0,887,121}
items[1717]={"Photoanima",99,0,0,18000,200}
items[1718]={"M-bugard Tusk",12,0,0,790000,1485}
items[1719]={"Harajnite Shell",12,0,0,250000,2000}
items[1762]={"Cassia Lumber",12,0,0,8000,1000}
items[1763]={"Viridian Urushi",12,0,0,2000,1000}
items[1764]={"Kejusu Satin",12,0,0,35000,1000}
items[1765]={"Habu Skin",12,0,0,520,519}
items[1766]={"Tiger Eye",12,0,0,520,519}
items[1767]={"Eltoro Leather",12,0,0,3910,1000}
items[1768]={"Rheiyoh Leather",12,0,0,520,519}
items[1769]={"Galateia",12,0,0,95000,1000}
items[1770]={"Oversized Fang",12,0,0,520,519}
items[1771]={"Dragon Bone",12,0,0,10000,1000}
items[1772]={"Super Cermet",12,0,0,2800,519}
items[1773]={"Dark Scales",12,0,0,3777,2862}
items[1774]={"Red Gravel",12,0,2205,2205,632}
items[1775]={"Brimsand",12,0,0,2347,320}
items[1776]={"Spaghetti",12,0,3000,2222,200}
items[1813]={"Vrml. Lacquer",12,0,0,1760,240}
items[1814]={"Ethrl. Vermilion",12,0,0,1760,240}
items[1815]={"Sanctified Lbr.",12,0,0,8800,1200}
items[1816]={"Wyrm Horn",12,0,0,43100,5000}
items[1817]={"Cactus Arm",12,0,800,201,200}
items[1823]={"Shrimp Lantern",1,0,0,0,0}
items[1824]={"Haunted Muleta",1,0,0,0,0}
items[1825]={"Antlion Trap",1,0,0,0,0}
items[1827]={"Premium Bag",1,0,0,0,0}
items[1828]={"Red Grs. Thread",12,0,0,1666,62}
items[1829]={"Red Grass Cloth",12,0,0,8000,187}
items[1830]={"Lugworm Sand",12,0,0,201,200}
items[1831]={"Worm Mulch",12,0,0,201,200}
items[1832]={"Bkn. Hume Rod",1,0,0,1000,0}
items[1833]={"Bkn. Halcyon Rod",1,0,0,11000,0}
items[1834]={"Ardent Jadeite",12,0,0,17600,2400}
items[1835]={"Vivified Mythril",12,0,0,9167,1250}
items[1836]={"Marble",12,0,0,7333,1000}
items[1840]={"Semolina",12,0,1500,1500,400}
items[1841]={"Unicorn Horn",12,0,0,1193,1192}
items[1843]={"Spectral Crimson",12,0,0,0,0}
items[1844]={"Spect. Goldenrod",12,0,0,0,0}
items[1845]={"Red Moko Grass",12,0,200,200,30}
items[1858]={"Moblumin Ingot",12,0,0,0,0}
items[1859]={"Moblumin Sheet",12,0,0,0,0}
items[1860]={"Moblin Putty",12,0,0,0,0}
items[1861]={"Moblin Sheepskin",12,0,0,0,0}
items[1862]={"M. Sheep Lth.",12,0,0,0,0}
items[1863]={"M. Sheep Wool",12,0,0,0,0}
items[1864]={"H.q. Antlion Jaw",12,0,0,0,0}
items[1865]={"Orc Cutting",1,1,0,0,0}
items[1866]={"Quadav Parts",1,1,0,0,0}
items[1867]={"Yagudo Cutting",1,1,0,0,0}
items[1868]={"Goblin Cutting",1,1,0,0,0}
items[1869]={"Lamia Skin",12,0,0,500,383}
items[1879]={"Vivio Platinum",12,0,0,22550,3075}
items[1882]={"Flaxseed Oil",12,0,0,1000,93}
items[1883]={"Shell Powder",12,0,0,666,348}
items[1884]={"Zinc Oxide",12,0,0,400,80}
items[1885]={"Zincite",1,0,0,1000,191}
items[1886]={"Sieglinde Putty",12,0,4000,4000,914}
items[1887]={"Glass Sheet",12,0,0,4800,836}
items[1888]={"Silica",12,0,0,667,258}
items[1889]={"White Sand",12,0,0,259,258}
items[1890]={"River Foliage",12,0,640,640,160}
items[1891]={"Sea Foliage",12,0,640,640,113}
items[1892]={"Desalinator",12,0,4400,4400,880}
items[1893]={"Salinator",12,0,4400,2900,160}
items[1894]={"Goldfish Set",12,2,0,0,0}
items[1895]={"Freshwater Set",12,0,0,10721,1462}
items[1896]={"Saltwater Set",12,0,0,10721,1462}
items[1961]={"Gold Arrowheads",99,0,0,505,190}
items[1962]={"Plt. Arrowheads",99,0,0,2640,360}
items[1963]={"Mag. Ctn. Cloth",12,0,0,1445,197}
items[1964]={"Mag. Lin. Cloth",12,0,0,2647,361}
items[1965]={"Mag. Silk Cloth",12,0,0,4547,620}
items[1966]={"Brl. Gold Thread",12,0,0,3630,495}
items[1967]={"Dull Gold Thread",12,0,0,3630,495}
items[1968]={"Sh. Gold Thread",12,0,0,3630,495}
items[1969]={"R. Bgd. Leather",12,0,0,3241,442}
items[1970]={"T. Bgd. Leather",12,0,0,3300,450}
items[1971]={"S. Bgd. Leather",12,0,0,3241,442}
items[1972]={"G. Bgd. Leather",12,0,0,2347,320}
items[1973]={"Vivio Femur",12,0,0,1804,246}
items[1974]={"Vivio Crab Shell",12,0,0,2860,390}
items[1975]={"Vi. Scorpion Claw",12,0,0,2310,315}
items[1976]={"Vi. Wyv. Scale",12,0,0,7480,1020}
items[1977]={"Vi. Sh. Leather",12,0,0,513,70}
items[1978]={"Bld. Ram Lthr.",12,0,0,2347,320}
items[1979]={"Leech Saliva",12,0,0,350,349}
items[1980]={"Antican Acid",12,0,0,701,700}
items[1981]={"Skull Locust",12,0,0,100,99}
items[1982]={"King Locust",12,0,0,201,200}
items[1983]={"Mushrm. Locust",12,0,0,500,299}
items[1984]={"Snapping Mole",12,0,0,415,414}
items[1985]={"Helmet Mole",12,0,0,750,699}
items[1989]={"Dark Bronze",12,0,0,2860,390}
items[1990]={"Drk. Brz. Sheet",12,0,0,7600,397}
items[1991]={"Silver Brocade",12,0,0,19995,2700}
items[1992]={"Holy Leather",12,0,0,2000,812}
items[1993]={"Ether Leather",12,0,0,12000,948}
items[1994]={"Ether Cotton",12,0,0,10000,517}
items[1995]={"Ether Holly",12,0,0,10000,517}
items[1996]={"Rainbow Velvet",12,0,0,4000,2422}
items[1997]={"Sailcloth",12,0,0,6000,1233}
items[1998]={"Sheep Chammy",12,0,0,27000,322}
items[1999]={"Gold Brocade",12,0,0,30000,1414}
items[2000]={"Dark Adaman",12,0,0,11733,1600}
items[2001]={"Drk. Adm. Sheet",12,0,0,9999,1675}
items[2002]={"Beast Horn",12,0,0,5000,1057}
items[2003]={"White Mouton",12,0,0,5000,843}
items[2004]={"Carap. Powder",12,0,0,125,108}
items[2005]={"Hunters Cotton",12,0,0,2000,205}
items[2006]={"Iyo Scale",12,0,0,4635,4634}
items[2007]={"Lm. Bf. Leather",12,0,0,14000,1705}
items[2008]={"Lt. Steel Sheet",12,0,0,14000,704}
items[2009]={"Coral Horn",12,0,0,30000,11400}
items[2010]={"Wolf Felt",12,0,0,13000,1457}
items[2011]={"Wolf Fur",12,0,0,2000,354}
items[2012]={"Lm. Rm. Leather",12,0,0,7000,587}
items[2013]={"Lizard Blood",12,0,0,397,396}
items[2014]={"Bird Blood",12,0,0,334,333}
items[2015]={"Beast Blood",12,0,0,546,545}
items[2016]={"Loam",12,0,0,542,379}
items[2109]={"Bittern",12,0,0,748,102}
items[2110]={"Fish Stock",12,0,457,457,122}
items[2111]={"Soy Stock",12,0,525,525,140}
items[2112]={"Vanilla",12,0,540,250,120}
items[2113]={"Baking Soda",12,0,0,1250,68}
items[2121]={"Ovinnik Hide",12,0,0,25000,250}
items[2122]={"Ovinnik Leather",12,0,0,34000,600}
items[2123]={"Catoblepas Hide",12,0,2500,2000,324}
items[2124]={"Catobl. Leather",12,0,0,5000,729}
items[2125]={"Yellow Mouton",12,0,0,30000,1237}
items[2126]={"Orpiment",12,0,0,211,210}
items[2128]={"Spindle",99,0,75,75,25}
items[2129]={"Tanning Vat",99,0,75,75,25}
items[2130]={"Shagreen File",99,0,75,75,27}
items[2131]={"Triturator",99,0,75,75,25}
items[2132]={"M. Will. Lumber",12,0,0,10000,111}
items[2133]={"M. Ches. Lumber",12,0,0,3623,494}
items[2134]={"Lucent Iron",12,0,0,2405,328}
items[2135]={"Lucent Steel",12,0,0,2405,328}
items[2136]={"Mighty Sardonyx",12,0,0,1833,250}
items[2137]={"Vision Amethyst",12,0,0,1833,250}
items[2138]={"Al. Cotton Cloth",12,0,0,1144,156}
items[2139]={"Fr. Dhalmel Hide",12,0,0,2530,345}
items[2140]={"Fragrant Ram Skin",12,0,0,2933,400}
items[2141]={"Wail. Bone Chip",12,0,0,117,16}
items[2142]={"Wailing Ram Horn",12,0,0,3256,444}
items[2143]={"Mandrel",99,0,75,75,25}
items[2144]={"Workshop Anvil",99,0,75,75,25}
items[2145]={"Zephyr Thread",99,0,75,75,25}
items[2146]={"Merrow Scale",12,0,0,251,250}
items[2147]={"Marid Tusk",12,0,4500,1100,742}
items[2148]={"Puk Wing",12,0,0,154,153}
items[2149]={"Apkallu Feather",12,0,0,900,153}
items[2150]={"Colibri Feather",12,0,0,154,153}
items[2151]={"Marid Hide",12,0,0,5000,1900}
items[2152]={"Marid Leather",12,0,0,11500,1900}
items[2154]={"Orobon Lure",12,0,0,19000,180}
items[2155]={"Lesser Chigoe",12,0,0,777,320}
items[2156]={"Im. Tea Leaves",12,0,0,1000,5}
items[2157]={"Imp Horn",12,0,0,1400,519}
items[2158]={"Hydra Fang",12,0,0,20900,2850}
items[2159]={"Qutrub Bandage",12,0,0,900,0}
items[2162]={"Mamool Ja Helmet",12,0,0,1000,0}
items[2163]={"Imp Wing",12,0,0,300,16}
items[2164]={"Peph. Hive Chip",12,0,0,834,16}
items[2166]={"Marid Hair",12,0,0,29950,280}
items[2168]={"Cerberus Claw",12,0,0,1500000,2850}
items[2169]={"Cerberus Hide",12,0,0,757146,780}
items[2170]={"Cerber. Leather",12,0,0,11000,1500}
items[2171]={"Colibri Beak",12,0,0,251,250}
items[2172]={"Hydra Scale",12,0,0,900000,1900}
items[2173]={"Wam. Cocoon",12,0,117,117,39}
items[2175]={"Flan Meat",12,0,0,1300,35}
items[2176]={"Fire Card",99,0,48,48,12}
items[2177]={"Ice Card",99,0,36,36,12}
items[2178]={"Wind Card",99,0,48,48,12}
items[2179]={"Earth Card",99,0,48,48,12}
items[2180]={"Thunder Card",99,0,36,36,12}
items[2181]={"Water Card",99,0,48,48,12}
items[2182]={"Light Card",99,0,36,36,12}
items[2183]={"Dark Card",99,0,36,36,12}
items[2197]={"Chocotonic",12,0,0,257,35}
items[2201]={"Toko. Wildgrass",12,0,0,442,441}
items[2203]={"Cupid Worm",12,0,0,4451,607}
items[2206]={"Chocolixir",12,0,0,9064,1236}
items[2207]={"Celerity Salad",12,0,0,21406,2919}
items[2208]={"Herb Paste",12,0,0,5962,813}
items[2209]={"Worm Paste",12,0,0,6842,933}
items[2210]={"Vegetable Paste",12,0,0,1907,260}
items[2211]={"Carrot Paste",12,0,0,6908,942}
items[2213]={"Pine Nuts",12,0,0,7,3}
items[2214]={"Imperial Rice",12,0,0,110,15}
items[2215]={"Cornstarch",12,0,0,84,20}
items[2216]={"Lamp Marimo",12,0,0,2000,31}
items[2228]={"Luminium Ore",12,0,0,210000,990}
items[2229]={"Chimera Blood",12,0,0,600,240}
items[2230]={"Lam. Fire Cell",12,0,0,1000,0}
items[2231]={"Lam. Water Cell",12,0,0,1000,0}
items[2232]={"Lam. Earth Cell",12,0,0,1000,0}
items[2233]={"Lam. Wind Cell",12,0,0,1000,0}
items[2234]={"Wailing Shell",12,0,0,227,31}
items[2235]={"Wildgrass Seeds",12,0,320,320,80}
items[2236]={"Simsim",12,0,0,1000,79}
items[2237]={"Imperial Flour",12,0,0,110,15}
items[2238]={"Strobe",12,0,19890,4488,585}
items[2239]={"Tension Spring",12,0,4940,2969,260}
items[2240]={"Inhibitor",12,0,9925,1371,397}
items[2241]={"Ten. Spring Ii",12,0,29640,3152,530}
items[2242]={"Mana Booster",12,0,9925,9925,397}
items[2243]={"Loudspeaker",12,0,4940,2822,260}
items[2244]={"Scanner",12,0,29640,1488,585}
items[2245]={"Loudspeaker Ii",12,0,29640,3086,530}
items[2246]={"Accelerator",12,0,4940,4940,260}
items[2247]={"Scope",12,0,9925,1986,397}
items[2248]={"Pattern Reader",12,0,19890,2288,585}
items[2249]={"Accelerator Ii",12,0,29640,10000,530}
items[2250]={"Shock Absorber",12,0,9925,4694,397}
items[2251]={"Armor Plate",12,0,4940,4940,260}
items[2252]={"Analyzer",12,0,19890,1238,585}
items[2253]={"Armor Plate Ii",12,0,29640,6048,530}
items[2254]={"Stabilizer",12,0,4940,4940,260}
items[2255]={"Volt Gun",12,0,9925,9925,397}
items[2256]={"Heat Seeker",12,0,19890,1271,585}
items[2257]={"Stabilizer Ii",12,0,29640,5233,530}
items[2258]={"Mana Jammer",12,0,4940,4940,260}
items[2259]={"Heatsink",12,0,19890,19890,585}
items[2260]={"Stealth Screen",12,0,9925,1438,397}
items[2261]={"Mana Jammer Ii",12,0,29640,29640,530}
items[2262]={"Auto-repair Kit",12,0,4940,4940,260}
items[2263]={"Flashbulb",12,0,19890,3584,585}
items[2264]={"Damage Gauge",12,0,9925,1571,397}
items[2265]={"Auto-rep. Kit Ii",12,0,41496,41496,530}
items[2266]={"Mana Tank",12,0,4940,4940,260}
items[2267]={"Mana Converter",12,0,19890,3732,585}
items[2268]={"Mana Conserver",12,0,9925,1555,397}
items[2269]={"Mana Tank Ii",12,0,41496,41496,530}
items[2270]={"Coffee Cherries",12,0,0,83,79}
items[2271]={"Coffee Beans",12,0,0,579,79}
items[2272]={"Rst. Coff. Beans",12,0,0,579,79}
items[2273]={"Coffee Powder",12,0,0,579,79}
items[2274]={"Mohbwa Cloth",12,0,0,10000,98}
items[2275]={"Scintillant Ingot",12,0,0,700000,4312}
items[2287]={"Karakul Thread",12,0,2700,2700,600}
items[2288]={"Karakul Cloth",12,0,0,22000,1830}
items[2289]={"Wamoura Cloth",12,0,0,2400,1087}
items[2290]={"Imperial Cermet",12,0,0,16500,182}
items[2291]={"Puk Fletching",99,0,0,50,4}
items[2292]={"Apkal. Fletching",99,0,0,29,4}
items[2293]={"M. Tusk Arwhds.",99,0,0,337,46}
items[2294]={"Par. Arrowheads",99,0,0,345,47}
items[2295]={"Mohbwa Grass",12,0,800,800,6}
items[2296]={"Mohbwa Thread",12,0,0,2222,18}
items[2297]={"Water Arrowhds.",99,0,0,660,90}
items[2298]={"Wind Arrowhds.",99,0,0,250,90}
items[2299]={"Earth Arrowhds.",99,0,0,660,90}
items[2300]={"Ebonite",12,0,0,9000,112}
items[2301]={"Polyflan",12,0,0,700,112}
items[2302]={"Tr. Brz. Ingot",12,0,0,20000,19}
items[2303]={"Tr. Brz. Sheet",12,0,0,5611,23}
items[2304]={"Wamoura Silk",12,0,0,4800,233}
items[2305]={"Auric Sand",12,0,0,5000,35}
items[2308]={"Mythril Coil",12,0,0,1000,707}
items[2309]={"Homncl. Nerves",12,0,963,800,257}
items[2310]={"Plasma Oil",99,0,0,230,2}
items[2311]={"Myth.gear Mach.",12,0,0,8000,396}
items[2315]={"Karakul Wool",12,0,1400,1400,150}
items[2316]={"Polyflan Paper",99,0,6,6,2}
items[2330]={"Yoichis Sash",12,0,0,70000,761}
items[2335]={"Soulfl. Tentacle",12,0,0,934,933}
items[2337]={"Wamoura Hair",12,0,0,1100,150}
items[2338]={"Wamoura Scale",12,0,0,2288,312}
items[2340]={"Imp. Silk Cloth",12,0,0,3250,1050}
items[2343]={"La Theine Millet",12,0,2205,2205,441}
items[2345]={"Hi-chocolixir",12,0,0,9885,1348}
items[2346]={"Tornado Salad",12,0,0,23467,3200}
items[2358]={"Lithic W. Scale",12,0,0,8800,1200}
items[2359]={"Star Sapphire",12,0,0,3000000,3680}
items[2360]={"Golden Gear",12,0,0,9100,906}
items[2361]={"Ameretat Vine",12,0,0,1000,750}
items[2362]={"High Ebonite",12,0,0,7800,62}
items[2364]={"Yellow Ginseng",12,0,0,1100,150}
items[2365]={"Demon Blood",12,0,0,3000,334}
items[2371]={"Khimaira Horn",12,0,0,300000,2100}
items[2372]={"Khimaira Mane",12,0,0,200000,780}
items[2373]={"Khimaira Tail",12,0,0,900000,1400}
items[2374]={"Viper Dust",12,0,0,10677,1456}
items[2379]={"Ylw. Chocobo Dye",12,0,0,1320,180}
items[2380]={"Red Chocobo Dye",12,0,0,1320,180}
items[2381]={"Blue Chocobo Dye",12,0,0,1320,180}
items[2382]={"Grn. Chocobo Dye",12,0,0,1320,180}
items[2383]={"Blk. Chocobo Dye",12,0,0,1320,180}
items[2389]={"Speed Apple",12,0,750,176,24}
items[2390]={"Stamina Apple",12,0,750,352,48}
items[2391]={"Shadow Apple",12,0,750,550,75}
items[2392]={"Pepper Biscuit",12,0,750,147,20}
items[2393]={"Fire Biscuit",12,0,750,249,34}
items[2394]={"Gysahl Bomb",12,0,0,697,95}
items[2395]={"Spore Bomb",12,0,0,909,124}
items[2396]={"Fairwth. Fetish",12,0,0,257,35}
items[2397]={"Foulwth. Frog",12,0,0,88,12}
items[2398]={"Chocobo Taping",12,0,0,374,51}
items[2399]={"Chocobo Blnk.",12,0,0,3300,450}
items[2400]={"Shadow Roll",12,0,0,616,84}
items[2401]={"Chocobo Hood",12,0,0,381,52}
items[2409]={"Flame Holder",12,0,19890,5722,123}
items[2410]={"Ice Maker",12,0,19890,19890,123}
items[2411]={"Replicator",12,0,19890,19890,79}
items[2412]={"Hammermill",12,0,41496,41496,312}
items[2417]={"Aht Urhgan Brass",12,0,0,300,82}
items[2418]={"A.u. Brass Ingot",12,0,0,4000,441}
items[2419]={"A.u Brass Sheet",12,0,0,3615,493}
items[2420]={"Luminous Shell",12,0,0,2860,390}
items[2421]={"Spirit Shell",12,0,0,20000,1188}
items[2422]={"Mtl. Mesh Sheet",12,0,0,4943,674}
items[2423]={"Frigid Skin",12,0,0,6145,838}
items[2424]={"Incomb. Wool",12,0,0,14080,1920}
items[2425]={"Humid. Velvet",12,0,0,4195,572}
items[2426]={"Wivre Horn",12,0,0,1334,742}
items[2427]={"Wivre Maul",12,0,0,3900,850}
items[2428]={"Wivre Hide",12,0,0,30000,1050}
items[2439]={"Cursed Helm",1,0,0,100078,13647}
items[2440]={"Cursed Helm -1",1,0,0,2000000,0}
items[2441]={"C. Breastplate",1,0,0,1000,0}
items[2442]={"C. Breastplate -1",1,0,0,2000000,0}
items[2443]={"Cursed Gauntlets",1,0,0,102997,14045}
items[2444]={"C. Gauntlets -1",1,0,0,2000000,0}
items[2445]={"Cursed Cuishes",1,0,0,97167,13250}
items[2446]={"Cursed Cuishes -1",1,0,0,2000000,0}
items[2447]={"Cursed Sabatons",1,0,0,1000,0}
items[2448]={"C. Sabatons -1",1,0,0,2000000,0}
items[2449]={"Cursed Hat",1,0,0,100078,13647}
items[2450]={"Cursed Hat -1",1,0,0,2000000,0}
items[2451]={"Cursed Coat",1,0,0,104940,14310}
items[2452]={"Cursed Coat -1",1,0,0,2000000,0}
items[2453]={"Cursed Cuffs",1,0,0,102997,14045}
items[2454]={"Cursed Cuffs -1",1,0,0,2000000,0}
items[2455]={"Cursed Trews",1,0,0,97167,13250}
items[2456]={"Cursed Trews -1",1,0,0,2000000,0}
items[2457]={"Cursed Clogs",1,0,0,1000,0}
items[2458]={"Cursed Clogs -1",1,0,0,2000000,0}
items[2459]={"Minium",12,0,68062,60500,8250}
items[2460]={"F. Glass Sheet",12,0,0,78833,10750}
items[2464]={"Carbon Dioxide",12,0,0,733,100}
items[2465]={"Rubber Cap",12,0,0,36667,5000}
items[2466]={"Rubber Harness",12,0,0,36667,5000}
items[2467]={"Rubber Gloves",12,0,0,36667,5000}
items[2468]={"Rubber Chausses",12,0,0,36667,5000}
items[2469]={"Rubber Soles",12,0,0,36667,5000}
items[2470]={"Nethereye Chain",12,0,0,36667,5000}
items[2471]={"Netherfield Chain",12,0,0,36667,5000}
items[2472]={"Netherspirit Chain",12,0,0,36667,5000}
items[2473]={"Nethercant Chain",12,0,0,36667,5000}
items[2474]={"Netherpact Chain",12,0,0,36667,5000}
items[2475]={"Kaolin",12,0,0,10000,519}
items[2476]={"Platinum Silk",12,0,0,24933,3400}
items[2501]={"B. Puppet Turban",1,0,29950,6453,880}
items[2502]={"W. Puppet Turban",1,0,29950,6453,880}
items[2503]={"Almond",12,0,0,55,35}
items[2506]={"Ladybug Wing",12,0,0,645,88}
items[2507]={"Lycopodium Flower",12,0,0,880,120}
items[2508]={"Gold Dust",12,0,0,440,60}
items[2512]={"Lynx Hide",12,0,0,5280,720}
items[2513]={"Rafflesia Vine",12,0,0,3432,468}
items[2518]={"Smilodon Hide",12,0,3000,3000,480}
items[2521]={"Gnole Claw",12,0,0,3813,520}
items[2522]={"Gnat Wing",12,0,0,543,74}
items[2523]={"Peiste Skin",12,0,0,3755,512}
items[2524]={"Peiste Stinger",12,0,0,2816,384}
items[2529]={"Smildn. Leather",12,0,0,4987,680}
items[2530]={"Lynx Leather",12,0,0,6380,870}
items[2531]={"Obsidian",12,0,0,1371,187}
items[2532]={"Teak Log",12,0,0,15011,2047}
items[2533]={"Teak Lumber",12,0,0,15011,2047}
items[2534]={"Jacaranda Log",12,0,0,21171,2887}
items[2535]={"Jacaranda Lbr.",12,0,0,21171,2887}
items[2536]={"Electrum Ingot",12,0,0,6732,918}
items[2537]={"Cilice",12,0,0,8081,1102}
items[2538]={"Peiste Leather",12,0,0,5405,737}
items[2539]={"Dhalmel Hair",12,0,0,4686,639}
items[2546]={"Blk. Bolt Heads",99,0,0,345,47}
items[2547]={"Obsid. Arrowhd.",99,0,0,447,61}
items[2548]={"Gnat Fletchings",99,0,0,440,60}
items[2549]={"Djinn Ash",12,0,0,5647,770}
items[2550]={"Vellum",12,0,0,1467,200}
items[2551]={"Electrum Chain",12,0,0,12320,1680}
items[2553]={"Sanjaku-tenugui",99,0,0,88,12}
items[2554]={"Asphodel",12,0,100,100,25}
items[2561]={"Pizza Dough",12,0,3000,1467,200}
items[2563]={"Karugo Clay",12,0,3035,3035,607}
items[2568]={"Lthe. Consomme",12,0,0,352,48}
items[2569]={"Lethe Potage",12,0,0,345,47}
items[2645]={"Eastern Ginger",12,0,0,271,37}
items[2654]={"Dark Ixion Horn",12,0,0,1217,166}
items[2655]={"Dark Ixion Tail",12,0,0,1217,166}
items[2702]={"Buckwheat Flour",12,0,5000,2933,400}
items[2703]={"Khrom. Leather",12,0,0,17000,229}
items[2704]={"Oil-soaked Clth.",12,0,0,39500,1590}
items[2705]={"Foulard",12,0,0,18500,3838}
items[2706]={"Blue Text. Dye",12,0,0,7,1}
items[2707]={"Green Text. Dye",12,0,0,7,1}
items[2708]={"Yellow Txt. Dye",12,0,0,7,1}
items[2709]={"White Text. Dye",12,0,0,29,4}
items[2710]={"Soba Noodles",12,0,0,1423,194}
items[2711]={"Khroma Nugget",12,0,0,3000,275}
items[2712]={"Red Textile Dye",12,0,0,374,51}
items[2713]={"Dyers Woad",12,0,0,388,182}
items[2733]={"S. Smil. Leather",12,0,0,2039,278}
items[2735]={"Dk. Ixion Ferrule",12,0,0,31827,4340}
items[2737]={"Silky Suede",12,0,0,14065,1918}
items[2743]={"Oxblood Orb",12,0,0,6842,933}
items[2744]={"Angel Skin Orb",12,0,0,5170,705}
items[2747]={"Gargouille Horn",12,0,0,6967,950}
items[2748]={"Garglle. Shank",12,0,0,5573,760}
items[2749]={"Gargouille Eye",12,0,0,8521,1162}
items[2750]={"Amphiptere Hide",12,0,0,8947,1220}
items[2751]={"Amph. Leather",12,0,0,11183,1525}
items[2755]={"Ruszor Hide",12,0,0,7883,1075}
items[2756]={"Ruszor Leather",12,0,0,11821,1612}
items[2761]={"Feyweald Log",12,0,5500,5500,770}
items[2762]={"Feywld. Lumber",12,0,0,3593,490}
items[2763]={"Swamp Ore",12,0,5000,3520,480}
items[2764]={"Dweomer Steel",12,0,0,7627,1040}
items[2765]={"Fools Gold Ore",12,0,0,5133,700}
items[2766]={"Oberons Gold",12,0,0,7333,1000}
items[2767]={"Ob. Gold Sheet",12,0,0,13860,1890}
items[2769]={"Buggane Horn",12,0,0,6600,900}
items[2770]={"White Butterfly",12,0,0,1000,44}
items[2771]={"Bell Cricket",12,0,0,900,44}
items[2772]={"Glowfly",12,0,0,5000,44}
items[2773]={"Fine Parchment",1,0,0,286,39}
items[2774]={"Enchanted Ink",1,0,0,286,39}
items[2775]={"Padded Box",1,0,0,403,55}
items[2776]={"Pumice Stone",1,0,0,286,39}
items[2777]={"Magicked Blood",1,0,0,286,39}
items[2778]={"Inferior Cocoon",1,0,0,286,39}
items[2779]={"Enfeeb. Kit Poison",1,2,0,0,0}
items[2780]={"Enfeeb. Kit Blind",1,2,0,0,0}
items[2781]={"Enfeeb. Kit Sleep",1,2,0,0,0}
items[2782]={"Enfeeb. Kit Silence",1,2,0,0,0}
items[2784]={"Fire Fewell",99,0,0,0,25}
items[2785]={"Ice Fewell",99,0,0,0,25}
items[2786]={"Wind Fewell",99,0,0,0,25}
items[2787]={"Earth Fewell",99,0,0,0,25}
items[2788]={"Lightning Fewell",99,0,0,0,25}
items[2789]={"Water Fewell",99,0,0,0,25}
items[2790]={"Light Fewell",99,0,0,0,25}
items[2791]={"Dark Fewell",99,0,0,0,25}
items[2792]={"Catalytic Oil",12,0,100,100,25}
items[2823]={"Iridium",12,0,0,10003,1364}
items[2824]={"Shagreen",12,0,0,9093,1240}
items[2825]={"Cambric",12,0,0,9548,1302}
items[2826]={"Mandra Scale",12,0,0,1000,0}
items[2827]={"Rgd. Gld. Thread",12,0,0,1000,0}
items[2828]={"Herensugue Skin",12,0,0,1000,0}
items[2829]={"Radiant Velvet",12,0,0,1000,0}
items[2830]={"Bastet Fang",12,0,0,1000,0}
items[2831]={"Yel. Brass Chain",12,0,0,1000,0}
items[2832]={"Samwells Shank",12,0,0,1000,0}
items[2833]={"Thunder Coral",12,0,0,1000,0}
items[2834]={"Immortal Molt",12,0,0,1000,0}
items[2835]={"Dahu Hair",12,0,0,1000,0}
items[2836]={"Woolly Pelage",12,0,0,1000,0}
items[2837]={"Ratatoskr Pelt",12,0,0,1000,0}
items[2838]={"Ephemeral Cloth",12,0,0,1000,0}
items[2839]={"Coquecigr. Skin",12,0,0,1000,0}
items[2840]={"Imperial Topaz",12,0,0,1000,0}
items[2841]={"Qdv. Silv. Ingot",12,0,0,1000,0}
items[2842]={"Flawed Garnet",12,0,0,1000,0}
items[2843]={"Lineadach",12,0,0,1000,0}
items[2844]={"Penumbral Brass",12,0,0,1000,0}
items[2845]={"Aramid Fiber",12,0,0,1000,0}
items[2846]={"Hefty Oak Lbr.",12,0,0,1000,0}
items[2847]={"Blue Jasper",12,0,0,1000,0}
items[2848]={"Grimy Brz. Sheet",12,0,0,1000,0}
items[2849]={"Likho Talon",12,0,0,1000,0}
items[2850]={"Sahagin Gold",12,0,0,1000,0}
items[2851]={"Bukktooth",12,0,0,1000,0}
items[2852]={"Tenebrium",12,0,0,1000,0}
items[2853]={"Malebolge Mand.",12,0,0,1000,0}
items[2854]={"Stately Crab Sh.",12,0,0,1000,0}
items[2855]={"Mahogany Htwd.",12,0,0,1000,0}
items[2856]={"Ensang. Cloth",12,0,0,1000,0}
items[2857]={"T. Tama-hagane",12,0,0,1000,0}
items[3586]={"Red Viola Pot",1,0,0,18458,2517}
items[3587]={"Blue Viola Pot",1,0,0,18458,2517}
items[3588]={"Yellow Viola Pot",1,0,0,14901,2032}
items[3589]={"White Viola Pot",1,0,0,14901,2032}
items[3609]={"Stepping Stool",1,0,0,12005,1637}
items[4096]={"Fire Crystal",12,0,0,300,15}
items[4097]={"Ice Crystal",12,0,0,155,30}
items[4098]={"Wind Crystal",12,0,0,100,15}
items[4099]={"Earth Crystal",12,0,0,100,15}
items[4100]={"Lightng. Crystal",12,0,0,211,30}
items[4101]={"Water Crystal",12,0,0,60,15}
items[4102]={"Light Crystal",12,0,0,477,80}
items[4103]={"Dark Crystal",12,0,0,200,80}
items[4104]={"Fire Cluster",12,0,0,3500,200}
items[4105]={"Ice Cluster",12,0,0,1300,400}
items[4106]={"Wind Cluster",12,0,0,1200,200}
items[4107]={"Earth Cluster",12,0,0,1400,200}
items[4108]={"Lightning Cluster",12,0,0,1800,400}
items[4109]={"Water Cluster",12,0,0,600,200}
items[4110]={"Light Cluster",12,0,0,4500,1000}
items[4111]={"Dark Cluster",12,0,0,3000,1000}
items[4112]={"Potion",1,0,910,475,130}
items[4113]={"Potion +1",1,0,0,1000,156}
items[4114]={"Potion +2",1,0,0,1353,182}
items[4115]={"Potion +3",1,0,0,2706,208}
items[4116]={"Hi-potion",1,0,4500,900,250}
items[4117]={"Hi-potion +1",1,0,0,4000,300}
items[4118]={"Hi-potion +2",1,0,0,5412,350}
items[4119]={"Hi-potion +3",1,0,0,7323,400}
items[4120]={"X-potion",1,0,0,3000,362}
items[4121]={"X-potion +1",1,0,0,9000,435}
items[4122]={"X-potion +2",1,0,0,12177,507}
items[4123]={"X-potion +3",1,0,0,24354,580}
items[4124]={"Max-potion",1,0,0,108159,14749}
items[4125]={"Max-potion +1",1,0,0,216318,18436}
items[4126]={"Max-potion +2",1,0,0,432636,22016}
items[4127]={"Max-potion +3",1,0,0,865272,29356}
items[4128]={"Ether",1,0,4786,900,604}
items[4129]={"Ether +1",1,0,0,2000,725}
items[4130]={"Ether +2",1,0,0,3900,846}
items[4131]={"Ether +3",1,0,0,6000,967}
items[4132]={"Hi-ether",1,0,28000,2000,1000}
items[4133]={"Hi-ether +1",1,0,0,5000,1050}
items[4134]={"Hi-ether +2",1,0,0,6765,1100}
items[4135]={"Hi-ether +3",1,0,0,10000,1150}
items[4136]={"Super Ether",1,0,0,4400,1325}
items[4137]={"Super Ether +1",1,0,0,12000,1457}
items[4138]={"Super Ether +2",1,0,0,24000,1590}
items[4139]={"Super Ether +3",1,0,0,32471,1722}
items[4140]={"Pro-ether",1,0,0,9000,1450}
items[4141]={"Pro-ether +1",1,0,0,30000,2175}
items[4142]={"Pro-ether +2",1,0,0,60000,2900}
items[4143]={"Pro-ether +3",1,0,0,120000,3625}
items[4144]={"Hi-elixir",1,0,0,69667,9500}
items[4145]={"Elixir",1,0,0,51333,7000}
items[4148]={"Antidote",12,0,290,290,79}
items[4149]={"Panacea",12,0,0,20000,3900}
items[4150]={"Eye Drops",12,0,2595,722,519}
items[4151]={"Echo Drops",12,0,800,650,200}
items[4153]={"Antacid",12,0,0,11000,355}
items[4154]={"Holy Water",12,0,3016,444,349}
items[4155]={"Remedy",12,0,3360,3201,3200}
items[4156]={"Mulsum",12,0,0,600,200}
items[4157]={"Poison Potion",12,0,0,222,100}
items[4158]={"Venom Potion",12,0,0,520,519}
items[4159]={"Paralyze Potion",12,0,0,1250,750}
items[4161]={"Sleeping Potion",12,0,0,1000,120}
items[4162]={"Silencing Potion",12,0,0,1000,150}
items[4163]={"Blinding Potion",12,0,1200,277,200}
items[4164]={"Prism Powder",12,0,0,544,350}
items[4165]={"Silent Oil",12,0,0,700,300}
items[4166]={"Deodorizer",12,0,0,584,249}
items[4167]={"Cracker",99,0,25,25,20}
items[4168]={"Twinkle Shower",99,0,25,25,24}
items[4169]={"Little Comet",99,0,25,25,24}
items[4171]={"Vitriol",12,0,700,500,120}
items[4183]={"Konron Hassen",99,0,100,100,21}
items[4184]={"Kongou Inaho",99,0,50,50,24}
items[4185]={"Meifu Goma",99,0,50,50,36}
items[4186]={"Airborne",99,0,100,100,76}
items[4199]={"Strength Potion",1,0,0,1000,900}
items[4201]={"Dexterity Potion",1,0,0,950,900}
items[4203]={"Vitality Potion",1,0,0,751,750}
items[4205]={"Agility Potion",1,0,0,811,810}
items[4207]={"Int. Potion",1,0,0,841,840}
items[4209]={"Mind Potion",1,0,0,901,900}
items[4211]={"Charisma Potion",1,0,0,751,750}
items[4213]={"Icarus Wing",12,0,0,6000,900}
items[4215]={"Popstar",99,0,50,50,40}
items[4216]={"Brilliant Snow",99,0,50,50,17}
items[4217]={"Sparkling Hand",99,0,0,198,27}
items[4218]={"Air Rider",99,0,100,100,40}
items[4234]={"Cursed Beverage",1,0,0,15400,2100}
items[4235]={"Cursed Soup",1,0,0,7000,1500}
items[4238]={"Inferno Crystal",12,2,3000,0,0}
items[4239]={"Glacier Crystal",12,2,0,0,0}
items[4240]={"Cyclone Crystal",12,2,3000,0,0}
items[4241]={"Terra Crystal",12,2,3000,0,0}
items[4242]={"Plasma Crystal",12,2,0,0,0}
items[4243]={"Torrent Crystal",12,2,0,0,0}
items[4244]={"Aurora Crystal",12,2,0,0,0}
items[4245]={"Twilight Crystal",12,2,0,0,0}
items[4246]={"Cantarella",12,0,0,9000,2915}
items[4256]={"Ouka Ranman",99,0,0,27,26}
items[4257]={"Papillion",99,0,300,101,61}
items[4266]={"Fulm-long Sub",12,0,0,6000,293}
items[4267]={"Btr. Nebimonite",12,0,0,1400,459}
items[4268]={"Sea Spray Risotto",1,0,0,4000,1792}
items[4269]={"Bijou Glace",1,0,0,10000,1120}
items[4270]={"Swt. Rice Cake",12,0,0,244,98}
items[4271]={"Rice Dumpling",12,0,0,690,135}
items[4272]={"Dragon Meat",12,0,0,45000,6000}
items[4273]={"Kitron",12,0,0,351,350}
items[4274]={"Persikos",12,0,0,1000,475}
items[4275]={"Emperor Roe",12,0,0,315,300}
items[4276]={"Flint Caviar",12,0,0,555,175}
items[4277]={"Tonosama R.ball",12,0,0,666,360}
items[4278]={"Shogun R.ball",12,0,0,5000,540}
items[4279]={"Tavnazian Salad",1,0,0,6000,4375}
items[4280]={"G. Cracker +1",99,0,0,15,2}
items[4281]={"Red Hot Cracker",99,0,0,15,2}
items[4282]={"Pipin Popoto",12,0,0,638,87}
items[4283]={"Choco-delight",1,0,0,6000,997}
items[4284]={"Tender Navarin",1,0,0,3850,525}
items[4285]={"Ocean Soup",1,0,0,10267,1400}
items[4286]={"Healing Tea",1,0,0,704,96}
items[4287]={"Opo-opo Tart",12,0,0,6000,612}
items[4289]={"Forest Carp",12,0,0,300,15}
items[4290]={"Elshimo Frog",12,0,0,500,52}
items[4291]={"Sandfish",12,0,0,1000,26}
items[4292]={"Pain De Neige",12,0,0,411,56}
items[4293]={"Monastic Saute",1,0,0,4000,533}
items[4294]={"Medicinal Quus",1,0,0,513,70}
items[4295]={"Royal Saute",1,0,0,5000,70}
items[4296]={"Green Curry",1,0,0,1943,265}
items[4297]={"Black Curry",1,0,0,8000,730}
items[4298]={"Red Curry",1,0,0,40000,790}
items[4299]={"Orange Au Lait",1,0,0,800,72}
items[4300]={"Apple Au Lait",1,0,0,700,97}
items[4301]={"Pear Au Lait",1,0,0,1500,122}
items[4302]={"Pamama Au Lait",1,0,0,1400,147}
items[4303]={"Persikos Au Lait",1,0,0,3900,1035}
items[4304]={"Grimmonite",1,0,0,1400,700}
items[4310]={"Tiny Goldfish",12,0,0,100,6}
items[4311]={"Blk. Bubble-eye",12,0,0,200,9}
items[4313]={"Blindfish",12,0,0,1900,225}
items[4314]={"Bibikibo",12,0,300,300,100}
items[4316]={"Armored Pisces",1,0,0,2800,950}
items[4317]={"Trilobite",12,0,120,120,40}
items[4318]={"Bibiki Urchin",12,0,3375,751,750}
items[4320]={"Apple Pie +1",12,0,0,1000,85}
items[4321]={"T. Timbers Salad",1,0,0,4100,409}
items[4322]={"Dhalmel Pie +1",12,0,0,1750,163}
items[4323]={"Vegetable Broth",1,0,0,5000,443}
items[4324]={"Hob. Chocolate",99,0,0,59,8}
items[4325]={"Hobgoblin Pie",12,0,0,222,156}
items[4326]={"Frog Flambe",12,0,0,2222,525}
items[4327]={"Emerald Soup",1,0,0,3250,361}
items[4328]={"Hobgoblin Bread",12,0,0,100,90}
items[4329]={"Newt Flambe",1,0,0,1342,183}
items[4330]={"Witch Risotto",1,0,0,4000,1100}
items[4331]={"Imperial Omelette",1,0,0,23000,2516}
items[4332]={"Orange Kuchen +1",1,0,0,1114,95}
items[4333]={"Witch Soup",1,0,0,7000,1160}
items[4334]={"Grilled Corn",12,0,0,1000,37}
items[4335]={"Juicy Mutton",1,0,0,3600,204}
items[4336]={"Swt. Bkd. Apple",12,0,0,953,130}
items[4337]={"Stamina Soup",1,0,0,9000,1400}
items[4338]={"Stmd. Crayfish",12,0,0,900,120}
items[4339]={"Rolan. Pie +1",12,0,0,7000,175}
items[4340]={"Optical Soup",1,0,0,8800,1200}
items[4341]={"Sunset Soup",1,0,0,4000,894}
items[4342]={"Steamed Crab",12,0,0,3000,550}
items[4343]={"Witch Kabob",12,0,0,2222,94}
items[4344]={"Witch Stew",1,0,0,10000,1680}
items[4345]={"Flnd. Meuniere +1",1,0,0,19000,2130}
items[4346]={"Bass Meuniere +1",1,0,0,5600,610}
items[4347]={"Slmn. Meuniere +1",1,0,0,3740,510}
items[4348]={"Mttn. Enchilada",12,0,0,7000,587}
items[4349]={"Bunny Ball",1,0,0,3960,540}
items[4350]={"Dragon Steak",1,0,0,53533,7300}
items[4352]={"Derfland Pear",12,0,145,145,35}
items[4353]={"Sea Bass Croute",12,0,0,9000,1818}
items[4354]={"Shining Trout",12,0,0,288,26}
items[4355]={"Salmon Sub",12,0,0,2800,278}
items[4356]={"White Bread",12,0,150,150,50}
items[4357]={"Crawler Egg",12,0,0,36,35}
items[4358]={"Hare Meat",12,0,0,409,8}
items[4359]={"Dhalmel Meat",12,0,252,61,60}
items[4360]={"Bastore Sardine",12,0,0,300,8}
items[4361]={"Nebimonite",12,0,0,300,52}
items[4362]={"Lizard Egg",12,0,100,100,15}
items[4363]={"Faerie Apple",12,0,33,33,11}
items[4364]={"Black Bread",12,0,90,90,30}
items[4365]={"Rolanberry",12,0,120,120,30}
items[4366]={"La Theine Cbg.",12,0,18,18,6}
items[4367]={"Batagreens",12,0,36,36,12}
items[4368]={"2leaf Mandra Bud",12,2,0,0,11}
items[4370]={"Honey",12,0,200,200,30}
items[4371]={"Grilled Hare",1,0,0,800,46}
items[4372]={"G. Sheep Meat",12,0,50,50,12}
items[4373]={"Woozyshroom",12,0,0,242,241}
items[4374]={"Sleepshroom",12,0,0,98,25}
items[4375]={"Danceshroom",12,0,4704,641,640}
items[4376]={"Meat Jerky",12,0,120,120,30}
items[4377]={"Coeurl Meat",12,0,0,290,240}
items[4378]={"Selbina Milk",12,0,45,45,15}
items[4379]={"Cheval Salmon",12,0,0,400,20}
items[4380]={"Smoked Salmon",12,0,165,165,55}
items[4381]={"Meat Mithkabob",12,0,0,444,120}
items[4382]={"Frost Turnip",12,0,33,33,8}
items[4383]={"Gold Lobster",12,0,0,1111,192}
items[4384]={"Black Sole",12,0,0,900,700}
items[4385]={"Zafmlug Bass",12,0,115,115,31}
items[4386]={"King Truffle",12,0,0,3110,1500}
items[4387]={"Wild Onion",12,0,0,700,78}
items[4388]={"Eggplant",12,0,46,46,11}
items[4389]={"San Dor. Carrot",12,0,24,24,8}
items[4390]={"Mithran Tomato",12,0,30,30,8}
items[4391]={"Bretzel",99,0,24,24,6}
items[4392]={"Saruta Orange",12,0,32,32,8}
items[4393]={"Orange Kuchen",1,0,975,557,76}
items[4394]={"Ginger Cookie",99,0,12,12,3}
items[4396]={"Sausage Roll",12,0,278,278,70}
items[4397]={"Cinna-cookie",99,0,15,15,4}
items[4398]={"Fish Mithkabob",12,0,1080,666,180}
items[4399]={"Bluetail",12,0,1350,444,300}
items[4400]={"Land Crab Meat",12,0,0,281,280}
items[4401]={"Moat Carp",12,0,0,248,10}
items[4402]={"Red Terrapin",12,0,0,1000,300}
items[4403]={"Yellow Globe",12,0,0,44,20}
items[4404]={"Roast Trout",12,0,600,600,150}
items[4405]={"Rice Ball",12,0,160,160,40}
items[4406]={"Baked Apple",12,0,440,440,110}
items[4407]={"Carp Sushi",12,0,720,444,180}
items[4408]={"Tortilla",12,0,140,140,35}
items[4409]={"Hard-boiled Egg",12,0,80,80,20}
items[4410]={"Roast Mushroom",12,0,344,344,86}
items[4411]={"Dhalmel Pie",12,0,840,777,120}
items[4412]={"Thundermelon",12,0,243,243,65}
items[4413]={"Apple Pie",12,0,0,233,80}
items[4414]={"Rolanberry Pie",12,0,0,388,140}
items[4415]={"Roasted Corn",12,0,128,128,31}
items[4416]={"Pea Soup",1,0,1400,1400,280}
items[4417]={"Egg Soup",1,0,3269,1000,300}
items[4418]={"Turtle Soup",1,0,0,8000,1200}
items[4419]={"Mushroom Soup",1,0,7000,6000,1000}
items[4420]={"Tomato Soup",1,0,0,4000,294}
items[4421]={"Melon Pie",12,0,0,222,120}
items[4422]={"Orange Juice",1,0,200,200,50}
items[4423]={"Apple Juice",1,0,300,300,75}
items[4424]={"Melon Juice",1,0,1100,900,220}
items[4425]={"Tomato Juice",1,0,320,320,80}
items[4428]={"Dark Bass",12,0,0,450,20}
items[4429]={"Black Eel",12,0,0,300,192}
items[4430]={"Pumpkin Soup",1,0,0,1100,519}
items[4431]={"San Dor. Grape",12,0,76,76,19}
items[4432]={"Kazham Pineapl.",12,0,45,45,15}
items[4433]={"Dhalmel Stew",1,0,2595,2595,519}
items[4434]={"Mushroom Risotto",1,0,5000,1700,1000}
items[4435]={"Cockatrice Meat",12,0,0,1000,200}
items[4436]={"Baked Popoto",12,0,320,94,80}
items[4437]={"Roast Mutton",1,0,720,720,180}
items[4438]={"Dhalmel Steak",1,0,1440,1440,360}
items[4439]={"Navarin",1,0,0,4000,175}
items[4440]={"Whitefish Stew",1,0,6592,5000,419}
items[4441]={"Grape Juice",1,0,930,800,186}
items[4442]={"Pineapple Juice",1,0,397,397,100}
items[4443]={"Cobalt Jellyfish",12,0,24,24,8}
items[4444]={"Rarab Tail",12,0,24,24,6}
items[4445]={"Yagudo Cherry",12,0,46,46,11}
items[4446]={"Pumpkin Pie",12,0,0,800,140}
items[4447]={"Scream Fungus",12,0,0,222,203}
items[4448]={"Puffball",12,0,0,500,302}
items[4449]={"Reishi Mushroom",12,0,0,1301,1300}
items[4450]={"Coral Fungus",12,0,755,211,151}
items[4451]={"Silver Shark",12,0,0,1000,500}
items[4452]={"Shark Fin Soup",1,0,0,5000,1150}
items[4453]={"Eyeball Soup",1,0,0,4000,590}
items[4454]={"Emperor Fish",1,0,0,2700,600}
items[4455]={"Pebble Soup",1,0,200,51,50}
items[4456]={"Boiled Crab",12,0,2250,2000,450}
items[4457]={"Eel Kabob",12,0,3000,1500,500}
items[4458]={"Goblin Bread",12,0,300,300,75}
items[4459]={"Nebimonite Bake",12,0,1800,1000,300}
items[4460]={"Stone Cheese",12,0,0,211,68}
items[4461]={"Bastore Bream",12,0,0,1500,600}
items[4462]={"Monke-onke",1,0,0,3050,300}
items[4464]={"Pipira",12,0,0,555,46}
items[4465]={"Goblin Stew",1,0,0,3901,532}
items[4466]={"Spicy Cracker",99,0,0,20,1}
items[4467]={"Garlic Cracker",99,0,4,4,1}
items[4468]={"Pamamas",12,0,60,60,20}
items[4469]={"Giant Catfish",1,0,0,2000,100}
items[4470]={"Icefish",12,0,0,1500,153}
items[4472]={"Crayfish",12,0,30,30,10}
items[4474]={"Gigant Squid",1,0,0,3300,600}
items[4476]={"Titanictus",1,0,0,4500,700}
items[4477]={"Gavial Fish",1,0,0,3100,500}
items[4478]={"Three-eyed Fish",1,0,0,1300,500}
items[4480]={"Gugru Tuna",1,0,0,2500,100}
items[4481]={"Ogre Eel",12,0,0,300,32}
items[4482]={"Nosteau Herring",12,0,0,300,80}
items[4483]={"Tiger Cod",12,0,0,200,52}
items[4484]={"Shall Shell",12,0,1350,500,300}
items[4485]={"Noble Lady",12,0,2100,777,400}
items[4486]={"Dragon Heart",12,0,0,290000,5600}
items[4487]={"Colored Egg",12,0,0,222,104}
items[4488]={"Jack-o-lantern",1,0,0,3000,200}
items[4489]={"Vegetable Gruel",1,0,0,5000,200}
items[4490]={"Pickled Herring",12,0,480,222,120}
items[4491]={"Watermelon",12,0,150,150,50}
items[4492]={"Puls",1,0,600,600,150}
items[4494]={"San Dorian Tea",1,0,2772,1408,192}
items[4495]={"Gob. Chocolate",99,0,35,35,7}
items[4496]={"Bbl. Chocolate",12,0,0,300,40}
items[4497]={"Heart Chocolate",12,0,0,3000,480}
items[4498]={"Chocomilk",1,0,0,3000,285}
items[4499]={"Iron Bread",12,0,100,100,25}
items[4502]={"Marron Glace",1,0,0,1100,320}
items[4503]={"Buburimu Grape",12,0,210,210,50}
items[4504]={"Acorn",12,0,0,33,2}
items[4505]={"Sunflower Seeds",12,0,104,83,25}
items[4506]={"Mutton Tortilla",12,0,5670,5000,405}
items[4507]={"Rarab Meatball",1,0,0,1500,326}
items[4508]={"Royal Jelly",12,2,0,0,150}
items[4509]={"Distilled Water",12,0,9,9,3}
items[4510]={"Acorn Cookie",99,0,24,24,6}
items[4512]={"Vampire Juice",1,0,0,1200,650}
items[4514]={"Quus",12,0,0,90,20}
items[4515]={"Copper Frog",12,0,0,722,20}
items[4516]={"Grilled Black Hare",1,0,0,1000,49}
items[4517]={"Yellow Curry",1,0,0,6000,472}
items[4518]={"Sheep Jerky",12,0,0,400,42}
items[4519]={"Wild Steak",1,0,0,2400,390}
items[4520]={"Coin Cookie",99,0,0,101,4}
items[4521]={"Humpty Soup",1,0,0,4000,350}
items[4522]={"Jack-o-soup",1,0,0,4033,550}
items[4523]={"Melon Pie +1",12,0,0,1744,150}
items[4524]={"Royal Tea",1,0,0,5000,240}
items[4525]={"Pumpkin Pie +1",12,0,0,1600,163}
items[4532]={"Soft-boiled Egg",12,0,0,400,40}
items[4533]={"Delicious Puls",1,0,1200,1200,300}
items[4534]={"Medicinal Gruel",1,0,0,2933,400}
items[4535]={"Boiled Crayfish",12,0,400,400,96}
items[4536]={"Blackened Frog",12,0,3406,1000,262}
items[4537]={"Roast Carp",12,0,520,500,130}
items[4538]={"Roast Pipira",12,0,920,417,230}
items[4539]={"Goblin Pie",12,0,650,650,130}
items[4540]={"Boiled Tuna Head",1,0,0,4400,600}
items[4541]={"Goblin Drink",1,0,0,7000,147}
items[4542]={"Brain Stew",1,0,0,8000,2220}
items[4543]={"Goblin Mushpot",1,0,1140,1140,95}
items[4544]={"Mushroom Stew",1,0,0,4300,1120}
items[4545]={"Gysahl Greens",99,0,67,67,17}
items[4546]={"Raisin Bread",12,0,0,3000,344}
items[4547]={"Boiled Cockatrice",1,0,0,7000,462}
items[4548]={"Coeurl Saute",1,0,0,7600,616}
items[4549]={"Dragon Soup",1,0,0,55733,7600}
items[4550]={"Bream Risotto",1,0,0,1473,1472}
items[4551]={"Salmon Croute",12,0,0,757,756}
items[4552]={"Herb Crawler Eggs",1,0,0,3000,425}
items[4553]={"Batagreen Saute",1,0,0,1000,120}
items[4554]={"Shallops Tropicale",1,0,12636,5000,1404}
items[4555]={"Windurst Salad",1,0,1860,1860,372}
items[4556]={"Icecap Rolanberry",1,0,5544,4000,504}
items[4557]={"Steamed Catfish",1,0,0,6000,522}
items[4558]={"Yagudo Drink",1,0,0,1300,350}
items[4559]={"Herb Quus",1,0,4984,4000,356}
items[4560]={"Vegetable Soup",1,0,1506,1506,251}
items[4561]={"Seafood Stew",1,0,0,5900,1320}
items[4563]={"Pamama Tart",12,0,0,3000,256}
items[4564]={"Royal Omelette",1,0,0,15000,1836}
items[4565]={"Sobbing Fungus",12,0,0,367,15}
items[4566]={"Deathball",12,0,0,167,20}
items[4570]={"Bird Egg",12,0,42,42,14}
items[4571]={"Beaugreens",12,0,75,75,25}
items[4572]={"Beaugr. Saute",1,0,1815,1000,165}
items[4573]={"Steel Bread",12,0,0,250,67}
items[4574]={"Meat Chiefkabob",12,0,0,1550,150}
items[4575]={"Fish Chiefkabob",12,0,0,1500,204}
items[4576]={"Wizard Cookie",99,0,0,95,4}
items[4577]={"Wild Cookie",99,0,0,230,6}
items[4578]={"Sausage",12,0,156,156,12}
items[4579]={"Elshimo Newt",1,0,0,1000,175}
items[4580]={"Coral Butterfly",1,0,0,2000,125}
items[4581]={"Blackened Newt",1,0,0,1300,271}
items[4582]={"Bass Meuniere",1,0,0,2800,305}
items[4583]={"Salmon Meuniere",1,0,0,1800,255}
items[4584]={"Flounder Meuniere",1,0,0,4000,1597}
items[4585]={"Broiled Pipira",12,0,0,2000,307}
items[4586]={"Broiled Carp",12,0,0,833,158}
items[4587]={"Broiled Trout",12,0,0,2000,169}
items[4588]={"Broiled Eel",12,0,0,1500,550}
items[4589]={"Wild Stew",1,0,0,6000,570}
items[4590]={"Salmon Rice Ball",12,0,0,763,104}
items[4591]={"Pumpernickel",12,0,159,159,41}
items[4592]={"Wisdom Soup",1,0,0,403,55}
items[4593]={"Rock Cheese",12,0,0,711,97}
items[4594]={"Snowy Rolanberry",1,0,0,4150,560}
items[4595]={"Party Egg",12,0,0,2000,235}
items[4601]={"Sopa Pez Blanco",1,0,0,8067,1100}
items[4603]={"Chamomile Tea",1,0,0,1000,93}
items[4604]={"Rogue Rice Ball",12,0,0,587,80}
items[4605]={"Naval Rice Ball",12,0,0,1122,153}
items[5120]={"Titanic Sawfish",1,0,0,6000,1620}
items[5121]={"Moorish Idol",12,0,2142,1345,238}
items[5123]={"Jacknife",12,0,0,300,55}
items[5125]={"Phanauet Newt",1,0,0,29,4}
items[5128]={"Cone Calamary",12,0,0,200,165}
items[5129]={"Lik",1,0,0,4500,1760}
items[5131]={"Vongola Clam",12,0,0,195,194}
items[5135]={"Rhinochimera",1,0,0,3000,600}
items[5136]={"Istavrit",1,0,0,3000,100}
items[5138]={"Black Ghost",12,0,0,5000,600}
items[5139]={"Betta",12,0,0,2000,400}
items[5140]={"Kalkanbaligi",1,0,0,900,780}
items[5142]={"Bison Steak",1,0,0,7000,415}
items[5143]={"Goblin Stir-fry",1,0,0,3520,480}
items[5144]={"Crimson Jelly",1,0,0,11000,564}
items[5145]={"Fish & Chips",1,0,0,3000,560}
items[5146]={"Hedgehog Pie",1,0,0,10500,2040}
items[5147]={"Snoll Gelato",12,0,0,1333,375}
items[5148]={"Squid Sushi",12,0,0,1200,301}
items[5149]={"Sole Sushi",12,0,0,2444,950}
items[5150]={"Tuna Sushi",12,0,0,1433,206}
items[5151]={"Urchin Sushi",12,0,0,2083,1700}
items[5152]={"Buffalo Meat",12,0,1280,1280,320}
items[5153]={"Fty. Tuna Sushi",12,0,0,8000,825}
items[5155]={"Sub-zero Gelato",12,0,0,2222,875}
items[5156]={"Porcupine Pie",1,0,0,18000,400}
items[5157]={"Marbled Steak",1,0,0,8000,306}
items[5158]={"Vermillion Jelly",1,0,0,30000,1680}
items[5159]={"Friture Misareaux",1,0,0,2845,388}
items[5160]={"Urchin Sushi +1",12,0,0,14960,2040}
items[5162]={"Squid Sushi +1",12,0,0,2866,322}
items[5163]={"Sole Sushi +1",12,0,0,7000,1092}
items[5164]={"Ground Wasabi",12,0,1945,1945,519}
items[5165]={"Moval. Water",12,0,800,800,200}
items[5166]={"Coeurl Sub",12,0,0,1222,100}
items[5167]={"Coeurl Sub +1",12,0,0,10000,150}
items[5168]={"Bataquiche",12,0,0,1000,123}
items[5169]={"Bataquiche +1",12,0,0,2000,148}
items[5170]={"Green Quiche",12,0,0,902,123}
items[5171]={"Emerald Quiche",12,0,0,2530,345}
items[5172]={"Windurst Taco",12,0,0,2493,340}
items[5173]={"T. Timbers Taco",12,0,0,682,93}
items[5174]={"Tavnazian Taco",12,0,0,1433,519}
items[5175]={"Leremieu Taco",12,0,0,6444,778}
items[5176]={"Bream Sushi",12,0,0,1200,150}
items[5177]={"Bream Sushi +1",12,0,0,6000,225}
items[5178]={"Dorado Sushi",12,0,0,2166,441}
items[5179]={"Dorado Sushi +1",12,0,0,6000,661}
items[5180]={"Sophic Stew",1,0,0,25000,3330}
items[5181]={"Tortilla Buena",12,0,0,250,52}
items[5182]={"Salty Bretzel",99,0,0,66,9}
items[5183]={"Viking Herring",12,0,0,417,180}
items[5184]={"Vegan Saute",1,0,0,1320,180}
items[5185]={"Leremieu Salad",1,0,0,8000,6475}
items[5186]={"Yahata Sushi",12,0,0,1980,270}
items[5187]={"Elshimo Coconut",12,0,172,44,43}
items[5188]={"Peperoncino",12,0,0,3373,460}
items[5189]={"Vongole Rosso",12,0,0,4547,620}
items[5190]={"Carbonara",12,0,0,3255,595}
items[5191]={"Pescatora",12,0,0,9000,915}
items[5192]={"Boscaiola",12,0,0,5243,715}
items[5193]={"Nero Di Seppia",12,0,0,2500,660}
items[5194]={"Pomodoro Sauce",12,0,0,833,85}
items[5195]={"Misx. Parsley",12,0,331,250,79}
items[5196]={"Buffalo Jerky",12,0,0,3333,168}
items[5197]={"Peperoncino +1",12,0,0,6746,575}
items[5198]={"Vongole Rosso +1",12,0,0,9093,1240}
items[5199]={"Carbonara +1",12,0,0,9444,1445}
items[5200]={"Pescatora +1",12,0,0,25000,2440}
items[5201]={"Boscaiola +1",12,0,0,19947,2720}
items[5202]={"Nero Seppia +1",12,0,0,12907,1760}
items[5207]={"Bison Jerky",12,0,0,2700,377}
items[5208]={"Tav. Ram Meat",12,0,0,0,0}
items[5209]={"Diatryma Meat",12,0,0,0,0}
items[5210]={"Adamantoise Soup",1,0,0,0,0}
items[5211]={"Arrabbiata",12,0,0,35000,798}
items[5212]={"Arrabbiata +1",12,0,0,70000,2775}
items[5213]={"Melanzane",12,0,0,1467,200}
items[5214]={"Melanzane +1",12,0,0,3300,450}
items[5215]={"Tentacle Sushi",12,0,0,2222,225}
items[5216]={"Tentacle Sushi +1",12,0,0,3007,273}
items[5217]={"Salmon Eggs",12,0,0,105,12}
items[5218]={"Salmon Roe",12,0,0,83,13}
items[5219]={"Ikra Gunkan",12,0,0,1900,67}
items[5220]={"Ikra Gunkan +1",12,0,0,4000,123}
items[5230]={"Love Chocolate",1,0,0,8000,600}
items[5231]={"Truelove Choco.",1,0,0,4767,650}
items[5232]={"Soy Milk",12,0,0,220,30}
items[5233]={"Cotton Tofu",12,0,0,557,76}
items[5234]={"Cibol",12,0,220,220,44}
items[5235]={"Napa",12,0,187,187,50}
items[5236]={"Shungiku",12,0,224,224,56}
items[5237]={"Shirataki",12,0,492,492,82}
items[5238]={"Seafood Stewpot",1,0,0,11440,1560}
items[5239]={"Prm. Sfd. Stewpot",1,0,0,14872,2028}
items[5240]={"Prz. Sfd. Stewpot",1,0,0,18304,2496}
items[5253]={"Hermes Quencher",1,0,0,8000,2319}
items[5254]={"Hyper Potion",1,0,0,10000,1774}
items[5255]={"Hyper Ether",1,0,0,20000,2738}
items[5298]={"Muting Potion",12,0,0,484,66}
items[5299]={"Salsa",12,0,148,148,37}
items[5306]={"Hallowed Water",12,0,0,15000,350}
items[5307]={"Invitriol",12,0,0,953,130}
items[5327]={"Potion Drop",12,0,0,833,50}
items[5328]={"Hi-potion Drop",12,0,0,1000,285}
items[5350]={"Volant Serum",12,0,0,572,78}
items[5351]={"Osseous Serum",12,0,0,748,102}
items[5352]={"Spectral Serum",12,0,0,821,112}
items[5355]={"Elixir Vitae",1,0,0,4000,737}
items[5356]={"Rmdy. Ointment",12,0,0,816,60}
items[5357]={"Ether Drop",12,0,0,1569,214}
items[5358]={"Hi-ether Drop",12,0,0,3000,307}
items[5362]={"Rainbow Powder",12,0,0,2000,590}
items[5412]={"Scapegoat",1,0,0,10000,1918}
items[5430]={"Viper Potion",12,0,0,10677,1456}
items[5447]={"Denizanasi",12,0,26,26,7}
items[5448]={"Kalamar",12,0,0,1247,170}
items[5449]={"Hamsi",12,0,0,84,7}
items[5450]={"Lakerda",1,0,0,1000,103}
items[5451]={"Kilicbaligi",1,0,0,2200,300}
items[5452]={"Uskumru",12,0,0,1000,300}
items[5453]={"Istakoz",12,0,0,400,200}
items[5454]={"Mercanbaligi",12,0,0,1500,600}
items[5455]={"Ahtapot",1,0,0,999,700}
items[5456]={"Istiridye",12,0,0,2995,300}
items[5457]={"Dil",12,0,0,5133,700}
items[5458]={"Yilanbaligi",12,0,0,1467,200}
items[5460]={"Kayabaligi",12,0,0,2273,310}
items[5461]={"Alabaligi",12,0,0,191,26}
items[5462]={"Morinabaligi",1,0,0,4400,600}
items[5464]={"Kaplumbaga",12,0,0,2200,300}
items[5465]={"Caedarva Frog",12,0,0,400,20}
items[5466]={"Trumpet Shell",12,0,0,3755,512}
items[5469]={"Brass Loach",12,0,0,1980,270}
items[5473]={"Bastore Sweeper",12,0,0,682,93}
items[5474]={"Ca Cuong",12,0,0,4107,560}
items[5475]={"Gigant Octopus",1,0,0,1745,238}
items[5541]={"Royal Grape",12,0,1400,1027,140}
items[5542]={"Gat. Aux Fraises",1,0,0,588,587}
items[5543]={"Midwinter Dream",1,0,0,8617,1175}
items[5544]={"Crab Stewpot",1,0,0,5390,735}
items[5545]={"Prm. Crab Stewpot",1,0,0,8529,1163}
items[5546]={"Prz. Crab Stewpot",1,0,0,11675,1592}
items[5547]={"Beef Stewpot",1,0,0,10000,600}
items[5548]={"Prm. Beef Stewpot",1,0,0,8800,1200}
items[5549]={"Prz. Beef Stewpot",1,0,0,7795,1063}
items[5550]={"Buche Au Choco.",1,0,0,4000,560}
items[5551]={"Sylvan Excursion",1,0,0,8727,1190}
items[5552]={"Black Pudding",1,0,0,2000,1038}
items[5553]={"Dusky Indulgence",1,0,0,9511,1297}
items[5554]={"Squirrels Delight",1,0,0,2933,400}
items[5555]={"Flurry Courante",1,0,0,4517,616}
items[5556]={"Seraphs Kiss",12,0,0,6600,900}
items[5557]={"Mont Blanc",1,0,0,939,128}
items[5558]={"Golden Royale",1,0,0,968,132}
items[5559]={"Mille-feuille",1,0,0,939,128}
items[5560]={"Elysian Eclair",1,0,0,968,132}
items[5562]={"White Honey",12,0,0,359,30}
items[5563]={"Orobon Meat",12,0,0,281,280}
items[5564]={"Hydra Meat",12,0,0,50000,6000}
items[5565]={"Cerberus Meat",12,0,0,100000,6000}
items[5566]={"Date",12,0,0,333,65}
items[5567]={"Dried Date",12,0,200,200,50}
items[5568]={"Apkallu Egg",12,0,0,251,250}
items[5569]={"Puk Egg",12,0,0,251,250}
items[5570]={"Chai",1,0,68,68,17}
items[5571]={"Karakul Meat",12,0,0,500,320}
items[5572]={"Irmik Helvasi",1,0,2075,2075,415}
items[5573]={"Irmik Helvasi +1",1,0,0,4150,441}
items[5574]={"Dried Date +1",12,0,0,477,65}
items[5575]={"Yogurt",12,0,0,1496,204}
items[5576]={"Ayran",1,0,800,800,200}
items[5577]={"Sutlac",1,0,1500,1000,300}
items[5578]={"Sutlac +1",1,0,0,2750,375}
items[5579]={"Yayla Corbasi",1,0,0,2662,363}
items[5580]={"Yayla Corbasi +1",1,0,0,5324,415}
items[5581]={"Ziz Meat",12,0,0,910,200}
items[5582]={"Patlican Salata",1,0,0,733,100}
items[5583]={"Patlican Salata +1",1,0,0,1466,140}
items[5584]={"Ic Pilav",1,0,0,2200,300}
items[5585]={"Ic Pilav +1",1,0,0,4400,382}
items[5586]={"Menemen",1,0,0,2559,349}
items[5587]={"Menemen +1",1,0,0,5133,700}
items[5588]={"Karni Yarik",12,0,0,3300,450}
items[5589]={"Karni Yarik +1",12,0,0,6600,500}
items[5590]={"Balik Sandvici",12,0,3750,3750,750}
items[5591]={"Blk. Sandvici +1",12,0,0,7500,750}
items[5592]={"Imperial Coffee",1,0,450,450,90}
items[5593]={"Imperial Coffee +1",1,0,0,10000,100}
items[5594]={"Chai +1",1,0,0,154,21}
items[5596]={"Simit",12,0,0,359,49}
items[5597]={"Simit +1",12,0,0,718,61}
items[5598]={"Sis Kebabi",12,0,0,3000,400}
items[5599]={"Sis Kebabi +1",12,0,0,4166,500}
items[5600]={"Balik Sis",12,0,0,4400,600}
items[5601]={"Balik Sis +1",12,0,0,8800,650}
items[5602]={"Hydra Kofte",1,0,0,50417,6875}
items[5603]={"Hydra Kofte +1",1,0,0,100834,7250}
items[5607]={"Vomp Carrot",12,0,0,3234,441}
items[5609]={"Hellsteak",1,0,0,48583,6625}
items[5610]={"Hellsteak +1",1,0,0,97166,882}
items[5611]={"Angler Stewpot",1,0,0,10000,942}
items[5612]={"Prm. Ang. Stewpot",1,0,0,7480,1020}
items[5613]={"Prz. Ang. Stewpot",1,0,0,9130,1245}
items[5614]={"Konigskuchen",1,0,0,3960,540}
items[5615]={"Uberkuchen",1,0,0,733,100}
items[5616]={"Lebkuchen House",1,0,0,2000,180}
items[5617]={"Lebkuchen Manse",1,0,0,1467,200}
items[5618]={"Zoni",1,0,0,1643,224}
items[5619]={"Zesty Zoni",1,0,0,5962,813}
items[5623]={"Tonno Rosso",12,0,0,2845,388}
items[5624]={"Tonno Rosso +1",12,0,0,5690,392}
items[5625]={"Maple Cake",1,0,0,1467,200}
items[5626]={"Silken Siesta",1,0,0,1907,260}
items[5627]={"Yogurt Cake",1,0,0,6000,312}
items[5628]={"Silken Smile",1,0,0,10000,397}
items[5629]={"Orange Cake",1,0,0,1943,265}
items[5630]={"Silken Squeeze",1,0,0,2288,312}
items[5631]={"Pumpkin Cake",1,0,0,1863,254}
items[5633]={"Chocolate Cake",1,0,0,3806,519}
items[5634]={"Silken Spirit",1,0,0,4752,648}
items[5635]={"Shrimp Cracker",99,0,0,7,1}
items[5636]={"Shr. Cracker +1",99,0,0,22,3}
items[5637]={"Pogaca",99,0,0,7,1}
items[5638]={"Pogaca +1",99,0,0,15,2}
items[5642]={"Cilbir",1,0,0,1767,241}
items[5643]={"Cibarious Cilbir",1,0,0,5962,813}
items[5644]={"Jack-o-pie",12,0,0,1467,200}
items[5645]={"Witch Nougat",12,0,0,555,80}
items[5646]={"Bld. Chocolate",12,0,0,4500,200}
items[5647]={"Lik Kabob",12,0,0,1093,149}
items[5648]={"Grilled Lik",12,0,0,1364,186}
items[5649]={"Roasted Almonds",12,0,0,345,47}
items[5650]={"Nopales",12,0,0,953,130}
items[5651]={"Burdock",12,0,0,5346,729}
items[5652]={"Anchovy",12,0,0,1775,242}
items[5653]={"Cherry Muffin",12,0,0,1203,164}
items[5654]={"Cherry Muffin +1",12,0,0,2853,389}
items[5655]={"Coffee Muffin",12,0,0,1687,230}
items[5656]={"Coff. Muffin +1",12,0,0,3374,30}
items[5657]={"Army Biscuit",99,0,0,220,30}
items[5658]={"Ortolana",12,0,0,2009,274}
items[5659]={"Ortolana +1",12,0,0,4018,342}
items[5660]={"Pepperoni",12,0,0,1115,152}
items[5661]={"Walnut",12,0,0,2273,310}
items[5663]={"Salmon Sushi",12,0,0,3835,523}
items[5664]={"Salmon Sushi +1",12,0,0,7670,615}
items[5665]={"Fin Sushi",12,0,0,3681,502}
items[5666]={"Fin Sushi +1",12,0,0,7370,1005}
items[5667]={"Lynx Meat",12,0,0,2200,300}
items[5669]={"Loach Slop",1,0,0,3887,530}
items[5670]={"Loach Gruel",1,0,0,3109,424}
items[5671]={"Loach Soup",1,0,0,19140,2610}
items[5672]={"Dried Berry",12,0,0,513,70}
items[5673]={"Rolsin",12,0,0,616,84}
items[5676]={"Mushroom Saute",1,0,0,29517,4025}
items[5677]={"Patriarch Saute",1,0,0,34855,4753}
items[5678]={"Mushroom Salad",1,0,0,25300,3450}
items[5679]={"Cathedral Salad",1,0,0,30800,4200}
items[5680]={"Agaricus",12,0,0,9071,1237}
items[5683]={"Humpty Dumpty",1,0,0,13919,1898}
items[5684]={"Chalaimbille",12,0,1901,1430,195}
items[5685]={"Rabbit Pie",12,0,0,1452,198}
items[5686]={"Cheese Sandwich",12,0,800,800,204}
items[5687]={"Cheese Sand. +1",12,0,0,1907,260}
items[5688]={"Graubg. Lettuce",12,0,0,579,79}
items[5689]={"Meatloaf",1,0,0,3513,479}
items[5690]={"Meatloaf +1",1,0,0,7026,479}
items[5691]={"Shrimp Sushi",12,0,0,3351,457}
items[5692]={"Shrimp Sushi +1",12,0,0,6702,745}
items[5693]={"Octopus Sushi",12,0,0,3901,532}
items[5694]={"Octopus Sushi +1",12,0,0,7802,341}
items[5695]={"Margherita Pizza",1,0,0,1452,198}
items[5696]={"Marg. Pizza +1",1,0,0,2904,257}
items[5697]={"Pepperoni Pizza",1,0,0,3652,498}
items[5698]={"Pepp. Pizza +1",1,0,0,7304,622}
items[5699]={"Anchovy Pizza",1,0,0,1943,265}
items[5700]={"Anch. Pizza +1",1,0,0,5177,706}
items[5701]={"Nopales Salad",1,0,0,10017,1366}
items[5702]={"Nopales Salad +1",1,0,0,20034,1707}
items[5703]={"Uleguerand Milk",12,0,0,209,82}
items[5718]={"Cream Puff",12,0,1300,1300,260}
items[5719]={"Marinara",12,0,0,10978,1497}
items[5720]={"Marinara +1",12,0,0,21956,519}
items[5721]={"Crab Sushi",12,0,0,3799,518}
items[5722]={"Crab Sushi +1",12,0,0,7598,811}
items[5726]={"Zucchini",12,0,492,492,126}
items[5727]={"Zaru Soba",12,0,0,2933,400}
items[5728]={"Zaru Soba +1",12,0,0,5866,500}
items[5729]={"Bavarois",1,0,3360,3080,420}
items[5730]={"Bavarois +1",1,0,0,6160,440}
items[5731]={"Ratatouille",1,0,0,2772,378}
items[5732]={"Ratatouille +1",1,0,0,5544,396}
items[5737]={"Salted Hare",1,0,0,20,1}
items[5738]={"Sweet Lizard",1,0,0,100,1}
items[5739]={"Honeyed Egg",1,0,0,100,1}
items[5740]={"Paprika",12,0,568,568,142}
items[5743]={"Marinara Pizza",1,0,0,3806,519}
items[5744]={"Marinara Pizza +1",1,0,0,7612,648}
items[5745]={"Cherry Bavarois",1,0,0,1467,200}
items[5746]={"Cherry Bavarois +1",1,0,0,6930,945}
items[5747]={"Marinara Sauce",12,0,0,2288,312}
items[5750]={"Goulash",1,0,0,2728,372}
items[5751]={"Goulash +1",1,0,0,5771,787}
items[5752]={"Pot-au-feu",12,0,0,675,92}
items[5753]={"Pot-au-feu +1",12,0,0,1350,98}
items[5755]={"Ruszor Meat",12,0,0,3153,430}
items[5756]={"Green Curry Bun",12,0,0,484,66}
items[5757]={"Ylw. Curry Bun",12,0,0,865,118}
items[5758]={"Black Curry Bun",12,0,0,1335,182}
items[5759]={"Red Curry Bun",12,0,0,2897,395}
items[5760]={"Kohlrouladen",1,0,0,829,113}
items[5761]={"Kohlrouladen +1",1,0,0,13860,1890}
items[5762]={"G. Curry Bun +1",12,0,0,968,72}
items[5763]={"Y. Curry Bun +1",12,0,0,1730,126}
items[5764]={"B. Curry Bun +1",12,0,0,2670,200}
items[5765]={"R. Curry Bun +1",12,0,0,5794,404}
items[5766]={"Butter Crepe",12,0,0,73,10}
items[5767]={"Crepe Delice",12,0,0,110,15}
items[5771]={"Ham & Ch. Crepe",12,0,0,249,34}
items[5772]={"Crepe Paysanne",12,0,0,374,51}
items[5773]={"Mushroom Crepe",12,0,0,477,65}
items[5774]={"Crepe Forestiere",12,0,0,704,96}
items[5775]={"Chocolate Crepe",12,0,0,117,16}
items[5776]={"Crepe Caprice",12,0,0,176,24}
items[5777]={"Pear Crepe",12,0,0,381,52}
items[5778]={"Crepe B. Helene",12,0,0,572,78}
items[5779]={"Cherry Macaron",12,0,0,110,15}
items[5780]={"Coffee Macaron",12,0,0,418,57}
items[5781]={"Kitron Macaron",12,0,0,880,120}
items[5782]={"Sugar Rusk",12,0,0,220,30}
items[5783]={"Chocolate Rusk",12,0,0,660,90}
items[5784]={"Coconut Rusk",12,0,0,1100,150}
items[5963]={"Senroh Sardine",12,0,0,0,7}
items[9032]={"Strobe Ii",12,0,53352,0,585}
items[11310]={"Argent Coat",1,0,0,0,6160}
items[11311]={"Platino Coat",1,0,0,0,6609}
items[11320]={"Skeleton Robe",1,0,0,0,820}
items[11340]={"Salutary Robe",1,0,0,0,2500}
items[11341]={"Vivacity Coat",1,0,0,0,0}
items[11344]={"Styrne Byrnie",1,0,0,0,0}
items[11345]={"Alacer Aketon",1,0,0,0,5000}
items[11346]={"Vela Justaucorps",1,0,0,0,0}
items[11347]={"Menetriers Alb",1,0,0,0,0}
items[11348]={"Salutary Robe +1",1,0,0,0,0}
items[11349]={"Vivacity Coat +1",1,0,0,0,0}
items[11350]={"Styrne Byrnie +1",1,0,0,0,0}
items[11351]={"Alacer Aketon +1",1,0,0,0,0}
items[11352]={"Vela Jstcorps +1",1,0,0,0,0}
items[11353]={"Menetriers Alb +1",1,0,0,0,0}
items[11370]={"Junkenshi Habaki",1,0,0,0,2341}
items[11372]={"Junrenshi Habaki",1,0,0,0,3420}
items[11373]={"Seirenshi Habaki",1,0,0,0,3949}
items[11374]={"Junhanshi Habaki",1,0,0,0,5750}
items[11375]={"Seihanshi Habaki",1,0,0,0,4475}
items[11379]={"Hermes Sandals",1,0,0,0,4607}
items[11380]={"Hermes Sandals +1",1,0,0,0,5758}
items[11407]={"Mettle Leggings",1,0,0,0,505}
items[11412]={"Mtt. Leggings +1",1,0,0,0,564}
items[11495]={"Zeal Cap",1,0,0,0,4625}
items[11498]={"Zeal Cap +1",1,0,0,0,1531}
items[11530]={"Exactitude Mantle",1,0,0,0,1278}
items[11532]={"Accura Cape",1,0,0,0,3625}
items[11535]={"Fowlers Mantle",1,0,0,0,6375}
items[11537]={"Kinesis Mantle",1,0,0,0,3875}
items[11539]={"Exact. Mantle +1",1,0,0,0,1427}
items[11540]={"Accura Cape +1",1,0,0,0,3853}
items[11541]={"Fowlers Mantle +1",1,0,0,0,3620}
items[11542]={"Kinesis Mantle +1",1,0,0,0,3210}
items[12117]={"Ebon Armet",1,0,0,37636,6125}
items[12120]={"Ebon Mask",1,0,0,37636,6125}
items[12141]={"Ebon Beret",1,0,0,7100,0}
items[12153]={"Ebon Breastplate",1,0,0,37636,6125}
items[12156]={"Ebon Harness",1,0,0,7100,0}
items[12177]={"Ebon Frock",1,0,0,7100,0}
items[12189]={"Ebon Gauntlets",1,0,0,36505,5941}
items[12192]={"Ebon Gloves",1,0,0,7100,0}
items[12213]={"Ebon Mitts",1,0,0,37636,6125}
items[12225]={"Ebon Hose",1,0,0,37636,6125}
items[12228]={"Ebon Brais",1,0,0,7100,0}
items[12249]={"Ebon Slops",1,0,0,7100,0}
items[12261]={"Ebon Leggings",1,0,0,37636,6125}
items[12264]={"Ebon Boots",1,0,0,37636,6125}
items[12285]={"Ebon Clogs",1,0,0,7100,0}
items[12289]={"Lauan Shield",1,0,120,120,30}
items[12290]={"Maple Shield",1,0,605,300,121}
items[12291]={"Elm Shield",1,0,0,3230,363}
items[12292]={"Mahogany Shield",1,0,4980,2000,830}
items[12293]={"Oak Shield",1,0,0,8000,1950}
items[12294]={"Leather Shield",1,0,0,12000,1280}
items[12295]={"Round Shield",1,0,64791,30000,2817}
items[12299]={"Aspis",1,0,0,1000,189}
items[12300]={"Targe",1,0,12040,5000,1711}
items[12301]={"Buckler",1,0,33960,30000,3117}
items[12302]={"Darksteel Buckler",1,0,66220,20000,4730}
items[12303]={"Gold Buckler",1,0,0,7000,4080}
items[12305]={"Ice Shield",1,0,0,80000,5565}
items[12306]={"Kite Shield",1,0,11424,2000,1631}
items[12307]={"Heater Shield",1,0,0,11000,3168}
items[12308]={"Darksteel Shield",1,0,0,35294,5400}
items[12309]={"Ritter Shield",1,0,0,39571,6440}
items[12310]={"Diamond Shield",1,0,0,36863,5640}
items[12311]={"Hoplon",1,0,0,7564,1155}
items[12312]={"R.k. Army Shield",1,0,0,10000,4080}
items[12313]={"T.k. Army Shield",1,0,0,9000,3642}
items[12319]={"Elm Shield +1",1,0,0,15000,457}
items[12323]={"Scutum",1,0,0,29862,4560}
items[12324]={"Tower Shield",1,0,0,30000,3952}
items[12325]={"Aspis +1",1,0,0,6000,241}
items[12326]={"Kite Shield +1",1,0,0,28000,1971}
items[12327]={"Buckler +1",1,0,0,60000,3842}
items[12328]={"Heater Shield +1",1,0,0,40000,3692}
items[12329]={"Leather Shield +1",1,0,0,24000,1600}
items[12330]={"Maple Shield +1",1,0,0,9000,152}
items[12331]={"Oak Shield +1",1,0,0,10824,2491}
items[12333]={"Lauan Shield +1",1,0,0,4000,37}
items[12334]={"Strong Shield",1,0,0,10000,1043}
items[12335]={"Targe +1",1,0,0,6765,1000}
items[12336]={"Ryl.sqr. Shield",1,0,0,15000,2940}
items[12337]={"Decurions Shield",1,0,0,4000,1016}
items[12339]={"Scutum +1",1,0,0,59724,4917}
items[12343]={"Faerie Shield",1,0,0,160000,2304}
items[12346]={"Dst. Shield +1",1,0,0,70588,5463}
items[12347]={"Spiked Buckler",1,0,0,40000,4298}
items[12352]={"Round Shield +1",1,0,0,40589,5555}
items[12353]={"Gilt Buckler",1,0,0,20000,4735}
items[12354]={"Tower Shield +1",1,0,0,60000,5918}
items[12355]={"Diamond Shield +1",1,0,0,180000,6010}
items[12357]={"Ice Shield +1",1,0,0,160000,6890}
items[12358]={"Ritter Shield +1",1,0,0,79142,8050}
items[12359]={"Hickory Shield",1,0,0,0,0}
items[12364]={"Nymph Shield",1,0,0,13964,2560}
items[12365]={"Nymph Shield +1",1,0,0,27928,3280}
items[12366]={"Ryl.sqr. Shield +1",1,0,0,25000,3540}
items[12367]={"Ryl.sqr. Shield +2",1,0,0,50000,4446}
items[12368]={"R.k. Shield +1",1,0,0,13530,5227}
items[12369]={"R.k. Shield +2",1,0,0,50000,6533}
items[12370]={"Picaroons Shield",1,0,0,0,0}
items[12372]={"Bastokan Targe",1,0,0,9000,1208}
items[12373]={"Republic Targe",1,0,0,15000,1821}
items[12376]={"T.k. Shield +1",1,0,0,15000,4250}
items[12377]={"T.k. Shield +2",1,0,0,37263,5690}
items[12378]={"Hard Shield",1,0,0,1400,660}
items[12379]={"Holy Shield",1,0,0,40000,700}
items[12380]={"Divine Shield",1,0,0,100000,717}
items[12383]={"Generals Shield",1,0,0,100000,15600}
items[12384]={"Admirals Shield",1,0,0,32850,5026}
items[12385]={"Acheron Shield",1,0,0,38000,27550}
items[12386]={"Acheron Shield +1",1,0,0,215835,35126}
items[12387]={"Koenig Shield",1,0,0,115000,22312}
items[12388]={"Kaiser Shield",1,0,0,32677,5318}
items[12406]={"Coated Shield",1,0,0,15000,2750}
items[12409]={"Numinous Shield",1,0,0,10000,6462}
items[12410]={"Nms. Shield +1",1,0,0,300000,8077}
items[12411]={"Dominus Shield",1,0,0,50000,5026}
items[12412]={"Hoplon +1",1,0,0,32790,5007}
items[12413]={"Turtle Shield +1",1,0,0,8000,735}
items[12414]={"Turtle Shield",1,0,0,3000,1887}
items[12416]={"Sallet",1,0,31860,14000,3540}
items[12417]={"Mythril Sallet",1,0,56295,6000,4372}
items[12418]={"Gold Armet",1,0,0,10000,3502}
items[12419]={"Darksteel Armet",1,0,0,39742,7522}
items[12420]={"Adaman Barbuta",1,0,0,20000,9243}
items[12422]={"Irn.msk. Armet",1,0,0,8000,3540}
items[12423]={"Dst. Armet +1",1,0,0,79484,4742}
items[12424]={"Iron Mask",1,0,10162,1711,1710}
items[12425]={"Silver Mask",1,0,22800,7500,2850}
items[12426]={"Banded Helm",1,0,47025,27000,4275}
items[12427]={"Bascinet",1,0,0,41061,6270}
items[12428]={"Celata",1,0,0,29000,7695}
items[12431]={"Ryl. Squires Helm",1,0,0,2400,2209}
items[12432]={"Faceguard",1,0,1450,500,290}
items[12433]={"Brass Mask",1,0,12800,2950,800}
items[12435]={"Coral Visor",1,0,0,9000,3000}
items[12436]={"Dragon Mask",1,0,0,11000,7840}
items[12437]={"Gavial Mask",1,0,0,14000,662}
items[12438]={"Centurions Visor",1,0,0,3900,2128}
items[12439]={"Bascinet +1",1,0,0,82122,4303}
items[12440]={"Leather Bandana",1,0,439,110,109}
items[12441]={"Lizard Helm",1,0,0,700,177}
items[12442]={"Studded Bandana",1,0,14326,4000,1102}
items[12443]={"Cuir Bandana",1,0,0,1000,840}
items[12444]={"Raptor Helm",1,0,0,10000,2240}
items[12445]={"Dusk Mask",1,0,0,300000,4202}
items[12446]={"Tiger Helm",1,0,0,11667,1785}
items[12447]={"Coeurl Mask",1,0,0,20000,3421}
items[12448]={"Bronze Cap",1,0,168,100,42}
items[12449]={"Brass Cap",1,0,1635,700,327}
items[12450]={"Padded Cap",1,0,20206,1000,850}
items[12451]={"Scorpion Mask",1,0,0,4000,1050}
items[12452]={"Darksteel Cap",1,0,0,14000,7020}
items[12453]={"Coral Cap",1,0,0,17000,2992}
items[12454]={"Bone Mask",1,0,3912,2000,652}
items[12455]={"Beetle Mask",1,0,7638,1950,1273}
items[12456]={"Hachimaki",1,0,552,500,165}
items[12457]={"Cotton Hachimaki",1,0,3272,815,814}
items[12458]={"Soil Hachimaki",1,0,10044,1117,1116}
items[12459]={"Zunari Kabuto",1,0,0,60000,3604}
items[12460]={"Shinobi Hachigane",1,0,0,17949,4372}
items[12461]={"Scorpion Helm +1",1,0,0,27059,4815}
items[12463]={"Bronze Cap +1",1,0,0,1000,50}
items[12464]={"Headgear",1,0,1936,400,193}
items[12465]={"Cotton Headgear",1,0,8918,400,343}
items[12466]={"Red Cap",1,0,20000,4500,1250}
items[12467]={"Wool Cap",1,0,39270,10000,4130}
items[12468]={"Green Beret",1,0,0,10000,3055}
items[12469]={"War Beret",1,0,0,20000,8060}
items[12470]={"Mrc.cpt. Headgear",1,0,0,9000,1946}
items[12471]={"Headgear +1",1,0,0,5000,247}
items[12472]={"Circlet",1,0,160,100,40}
items[12473]={"Poets Circlet",1,0,2070,415,414}
items[12474]={"Wool Hat",1,0,12138,12138,1734}
items[12475]={"Velvet Hat",1,0,0,10000,2856}
items[12476]={"Silk Hat",1,0,0,30891,4717}
items[12477]={"Nobles Crown",1,0,0,38000,7650}
items[12478]={"Tct.mgc. Hat",1,0,0,15000,3437}
items[12479]={"Wool Hat +1",1,0,0,24276,2167}
items[12480]={"Lizard Helm +1",1,0,0,6000,222}
items[12481]={"Cuir Bandana +1",1,0,0,5547,1017}
items[12482]={"Scorpion Mask +1",1,0,0,5900,1345}
items[12483]={"Aristocrats Crown",1,0,0,61000,9333}
items[12484]={"Mrc. Hachimaki",1,0,0,2000,1016}
items[12487]={"Faceguard +1",1,0,0,7000,342}
items[12490]={"Yasha Jinpachi",1,0,0,10000,4144}
items[12494]={"Gold Hairpin",1,0,0,4000,2040}
items[12495]={"Silver Hairpin",1,0,0,3000,351}
items[12496]={"Copper Hairpin",1,0,0,100,39}
items[12497]={"Brass Hairpin",1,0,0,745,259}
items[12498]={"Cotton Headband",1,0,2000,2000,400}
items[12499]={"Flax Headband",1,0,16000,5500,800}
items[12503]={"Silk Headband",1,0,0,5000,2280}
items[12504]={"Rainbow Headband",1,0,0,34641,5300}
items[12505]={"Bone Hairpin",1,0,0,113,112}
items[12506]={"Shell Hairpin",1,0,0,4000,750}
items[12507]={"Horn Hairpin",1,0,0,4000,950}
items[12508]={"Coral Hairpin",1,0,0,8000,3262}
items[12509]={"Legionnaires Cap",1,0,0,600,280}
items[12510]={"Ryl.ftm. Bandana",1,0,0,800,285}
items[12522]={"Rusty Cap",1,0,0,1000,97}
items[12524]={"Iron Mask +1",1,0,0,3000,2137}
items[12525]={"Strong Cap",1,0,0,11138,2042}
items[12526]={"Copper Hairpin +1",1,0,0,4000,79}
items[12527]={"Circlet +1",1,0,0,5000,50}
items[12528]={"Brass Cap +1",1,0,0,1950,388}
items[12529]={"Brass Hairpin +1",1,0,0,2800,270}
items[12530]={"Sages Circlet",1,0,0,6000,700}
items[12531]={"Silver Hairpin +1",1,0,0,4300,364}
items[12532]={"Brass Mask +1",1,0,0,6000,832}
items[12533]={"Silver Mask +1",1,0,0,20000,3615}
items[12534]={"Hachimaki +1",1,0,0,4000,200}
items[12535]={"Great Headgear",1,0,0,2389,372}
items[12536]={"Erd. Headband",1,0,0,13000,497}
items[12537]={"Ctn. Hachimaki +1",1,0,0,3000,988}
items[12538]={"Red Cap +1",1,0,0,9000,1570}
items[12539]={"Soil Hachimaki +1",1,0,0,7398,1152}
items[12540]={"Alluring Headband",1,0,0,7000,850}
items[12541]={"Wool Cap +1",1,0,0,13530,4935}
items[12542]={"Lth. Bandana +1",1,0,0,5000,126}
items[12544]={"Breastplate",1,0,48672,8000,5460}
items[12545]={"Mtl. Breastplate",1,0,0,30000,7507}
items[12546]={"Gold Cuirass",1,0,0,36026,5512}
items[12547]={"Darksteel Cuirass",1,0,0,70000,10904}
items[12548]={"Adaman Cuirass",1,0,0,50000,17467}
items[12550]={"Irn.msk. Cuirass",1,0,0,12000,7735}
items[12552]={"Chainmail",1,0,15840,15840,2640}
items[12553]={"Silver Mail",1,0,35200,27500,4400}
items[12554]={"Banded Mail",1,0,72600,25000,6600}
items[12555]={"Haubergeon",1,0,0,390000,9680}
items[12556]={"Hauberk",1,0,0,350000,11660}
items[12559]={"Ryl.sqr. Chainmail",1,0,0,8000,5280}
items[12560]={"Scale Mail",1,0,2230,2230,446}
items[12561]={"Brass Scale Mail",1,0,19488,9000,928}
items[12563]={"Coral Scale Mail",1,0,0,15000,9100}
items[12564]={"Dragon Mail",1,0,0,460000,12900}
items[12565]={"Gavial Mail",1,0,0,9000,2818}
items[12566]={"Ctr. Scale Mail",1,0,0,4700,3333}
items[12568]={"Leather Vest",1,0,671,671,163}
items[12569]={"Lizard Jerkin",1,0,0,4000,245}
items[12570]={"Studded Vest",1,0,22800,12000,2280}
items[12571]={"Cuir Bouilli",1,0,0,12000,1960}
items[12572]={"Raptor Jerkin",1,0,0,5550,1520}
items[12573]={"Dusk Jerkin",1,0,0,600000,5500}
items[12574]={"Tiger Jerkin",1,0,0,12497,1912}
items[12575]={"Coeurl Jerkin",1,0,0,10000,2900}
items[12576]={"Bronze Harness",1,0,256,256,64}
items[12577]={"Brass Harness",1,0,2485,2000,497}
items[12578]={"Padded Armor",1,0,31188,10000,3936}
items[12579]={"Scorpion Harness",1,0,0,24000,6825}
items[12580]={"Darksteel Harness",1,0,0,20000,10455}
items[12581]={"Coral Harness",1,0,0,39216,6000}
items[12582]={"Bone Harness",1,0,0,1700,362}
items[12583]={"Beetle Harness",1,0,11775,2000,471}
items[12584]={"Kenpogi",1,0,834,834,249}
items[12585]={"Cotton Dogi",1,0,4931,4931,460}
items[12586]={"Soil Gi",1,0,14850,7000,1800}
items[12587]={"Hara-ate",1,0,0,60000,6000}
items[12588]={"Shinobi Gi",1,0,0,25000,6600}
items[12589]={"Scp. Brstplate +1",1,0,0,113235,17325}
items[12591]={"Doublet +1",1,0,0,10000,148}
items[12592]={"Doublet",1,0,2745,2745,548}
items[12593]={"Cotton Doublet",1,0,13728,7000,858}
items[12594]={"Gambison",1,0,32500,16000,2500}
items[12595]={"Wool Gambison",1,0,68640,27500,6240}
items[12596]={"Battle Jupon",1,0,0,70190,10739}
items[12597]={"War Aketon",1,0,0,60000,10920}
items[12598]={"Mrc.cpt. Doublet",1,0,0,5000,2964}
items[12599]={"Leather Vest +1",1,0,0,14500,241}
items[12600]={"Robe",1,0,240,240,60}
items[12601]={"Linen Robe",1,0,3085,3085,617}
items[12602]={"Wool Robe",1,0,18088,18088,2584}
items[12603]={"Velvet Robe",1,0,0,29000,4256}
items[12604]={"Silk Coat",1,0,0,19000,7030}
items[12605]={"Nobles Tunic",1,0,0,12000,9880}
items[12606]={"Tct.mgc. Coat",1,0,0,9000,6460}
items[12607]={"Bronze Harness +1",1,0,0,5500,64}
items[12608]={"Tunic",1,0,1400,1400,280}
items[12609]={"Black Tunic",1,0,10356,10356,1726}
items[12610]={"Cloak",1,0,33212,9000,1748}
items[12611]={"White Cloak",1,0,0,9000,7650}
items[12612]={"Silk Cloak",1,0,0,30000,6375}
items[12614]={"Cmb.cst. Cloak",1,0,0,9000,5400}
items[12615]={"Robe +1",1,0,0,1069,60}
items[12616]={"Tunic +1",1,0,0,9500,350}
items[12617]={"War Shinobi Gi",1,0,0,30000,10600}
items[12618]={"Yasha Samue",1,0,0,80000,9187}
items[12621]={"Scp. Breastplate",1,0,0,30000,13860}
items[12624]={"Cotton Dogi +1",1,0,0,9862,587}
items[12625]={"Gambison +1",1,0,0,21648,7435}
items[12626]={"Linen Robe +1",1,0,0,15000,617}
items[12627]={"Wool Robe +1",1,0,0,37131,5782}
items[12628]={"Battle Jupon +1",1,0,0,140380,13423}
items[12629]={"Lgn. Harness",1,0,0,1800,433}
items[12630]={"Ryl.ftm. Vest",1,0,0,1400,444}
items[12651]={"White Cloak +1",1,0,0,25000,9753}
items[12652]={"Silk Coat +1",1,0,0,71683,10946}
items[12653]={"Mercenarys Gi",1,0,0,4000,1534}
items[12661]={"Solid Mail",1,0,0,10000,498}
items[12662]={"Chainmail +1",1,0,0,40000,3300}
items[12663]={"Strong Harness",1,0,0,24087,4416}
items[12664]={"Brass Harness +1",1,0,0,6000,558}
items[12665]={"Brs. Scale Mail +1",1,0,0,18000,1182}
items[12666]={"Silver Mail +1",1,0,0,37206,5500}
items[12667]={"Banded Mail +1",1,0,0,50000,9500}
items[12668]={"Kenpogi +1",1,0,0,8000,280}
items[12669]={"Great Doublet",1,0,0,9000,3800}
items[12670]={"Cloak +1",1,0,0,18000,1829}
items[12671]={"Soil Gi +1",1,0,0,38454,5988}
items[12672]={"Gauntlets",1,0,25673,4000,2880}
items[12673]={"Mythril Gauntlets",1,0,0,8000,3960}
items[12674]={"Gold Gauntlets",1,0,0,22791,3487}
items[12675]={"Dst. Gauntlets",1,0,0,45000,6360}
items[12676]={"Adaman Gauntlets",1,0,0,15000,9371}
items[12678]={"Irn.msk. Gauntlets",1,0,0,10000,2880}
items[12680]={"Chain Mittens",1,0,8460,6000,1410}
items[12681]={"Silver Mittens",1,0,18800,5050,2350}
items[12682]={"Mufflers",1,0,38775,14472,3525}
items[12683]={"Darksteel Mufflers",1,0,0,33857,5170}
items[12684]={"Thick Mufflers",1,0,0,20000,6345}
items[12686]={"Ryl.kgt. Mufflers",1,0,0,8000,3875}
items[12687]={"Ryl.sqr. Mufflers",1,0,0,3000,1786}
items[12688]={"Scale Fng. Gnt.",1,0,1190,250,238}
items[12689]={"Brass Fng. Gnt.",1,0,10368,4000,735}
items[12691]={"Coral Fng. Gnt.",1,0,0,39085,5980}
items[12692]={"Dragon Fng. Gnt.",1,0,0,12111,6900}
items[12693]={"Gavial Fng. Gnt.",1,0,0,20000,4928}
items[12694]={"Ctr. F. Gauntlets",1,0,0,3800,1748}
items[12695]={"Bronze Mittens +1",1,0,0,1000,40}
items[12696]={"Leather Gloves",1,0,360,360,90}
items[12697]={"Lizard Gloves",1,0,0,400,150}
items[12698]={"Studded Gloves",1,0,11970,1711,1710}
items[12699]={"Cuir Gloves",1,0,0,12000,1624}
items[12700]={"Raptor Gloves",1,0,0,7000,3600}
items[12701]={"Dusk Gloves",1,0,0,14000,2125}
items[12702]={"Tiger Gloves",1,0,0,8000,1912}
items[12703]={"Coeurl Gloves",1,0,0,18301,2800}
items[12704]={"Bronze Mittens",1,0,140,50,35}
items[12705]={"Brass Mittens",1,0,1365,274,273}
items[12706]={"Iron Mittens",1,0,17116,2161,2160}
items[12707]={"Scorpion Mittens",1,0,0,10000,1050}
items[12708]={"Darksteel Mittens",1,0,0,7000,5400}
items[12709]={"Coral Mittens",1,0,0,20000,6412}
items[12710]={"Bone Mittens",1,0,0,2900,544}
items[12711]={"Beetle Mittens",1,0,6204,1500,282}
items[12712]={"Tekko",1,0,458,300,137}
items[12713]={"Cotton Tekko",1,0,2713,800,675}
items[12714]={"Soil Tekko",1,0,8316,1585,1584}
items[12715]={"Kote",1,0,0,55000,3300}
items[12716]={"Shinobi Tekko",1,0,0,14903,3630}
items[12717]={"Scp. Gnt. +1",1,0,0,50000,7040}
items[12718]={"Iron Mittens +1",1,0,0,10000,2618}
items[12719]={"Mrc. Tekko",1,0,0,7000,1368}
items[12720]={"Gloves",1,0,1515,400,303}
items[12721]={"Cotton Gloves",1,0,7440,800,372}
items[12722]={"Bracers",1,0,10080,2000,315}
items[12723]={"Wool Bracers",1,0,0,13000,3440}
items[12724]={"Battle Bracers",1,0,0,27497,4207}
items[12725]={"War Gloves",1,0,0,9900,6020}
items[12726]={"Mrc.cpt. Gloves",1,0,0,15000,1634}
items[12728]={"Cuffs",1,0,132,100,33}
items[12729]={"Linen Cuffs",1,0,1745,800,349}
items[12730]={"Wool Cuffs",1,0,10234,2000,1462}
items[12731]={"Velvet Cuffs",1,0,0,10000,2408}
items[12732]={"Silk Cuffs",1,0,0,17367,2652}
items[12733]={"Nobles Mitts",1,0,0,30000,5590}
items[12734]={"Tct.mgc. Cuffs",1,0,0,30000,3655}
items[12736]={"Mitts",1,0,655,400,131}
items[12737]={"White Mitts",1,0,4830,806,805}
items[12738]={"Linen Mitts",1,0,15732,4516,828}
items[12739]={"Black Mitts",1,0,0,5000,2720}
items[12740]={"Silk Mitts",1,0,0,31569,4830}
items[12743]={"Cmb.cst. Mitts",1,0,0,15000,2520}
items[12744]={"Cuffs +1",1,0,0,731,41}
items[12751]={"Scp. Gauntlets",1,0,0,15000,4517}
items[12752]={"Lgn. Mittens",1,0,0,1000,233}
items[12753]={"Ryl.ftm. Gloves",1,0,0,700,233}
items[12768]={"Solid Fng. Gnt.",1,0,0,6000,684}
items[12769]={"Chain Mittens +1",1,0,0,8118,1710}
items[12770]={"Brass Mittens +1",1,0,0,7000,320}
items[12771]={"Brass Fng. Gnt. +1",1,0,0,5412,942}
items[12772]={"Silver Mittens +1",1,0,0,15545,2850}
items[12773]={"Gloves +1",1,0,0,4000,387}
items[12774]={"Tekko +1",1,0,0,3048,171}
items[12775]={"Mitts +1",1,0,0,15000,163}
items[12776]={"Great Gloves",1,0,0,10108,1574}
items[12777]={"Cotton Tekko +1",1,0,0,5000,860}
items[12778]={"Linen Cuffs +1",1,0,0,20000,436}
items[12779]={"Bracers +1",1,0,0,16800,3080}
items[12780]={"Linen Mitts +1",1,0,0,15862,2908}
items[12781]={"Soil Tekko +1",1,0,0,12715,1980}
items[12782]={"Wool Cuffs +1",1,0,0,12000,1802}
items[12783]={"Wool Bracers +1",1,0,0,26000,4300}
items[12784]={"Leather Gloves +1",1,0,0,4000,110}
items[12785]={"Fine Gloves",1,0,0,1477,166}
items[12786]={"Strong Gloves",1,0,0,11400,2090}
items[12787]={"Cuir Gloves +1",1,0,0,16236,1680}
items[12788]={"Bone Mittens +1",1,0,0,6000,644}
items[12789]={"Beetle Mittens +1",1,0,0,4000,352}
items[12790]={"Cpc. Mittens +1",1,0,0,10000,1312}
items[12791]={"Gauntlets +1",1,0,0,10000,3690}
items[12792]={"Mufflers +1",1,0,0,28944,3935}
items[12793]={"Mages Cuffs",1,0,0,47000,2601}
items[12794]={"Mages Mitts",1,0,0,18500,3422}
items[12795]={"Dino Gloves",1,0,0,13487,3285}
items[12798]={"Zealots Mitts",1,0,0,80000,406}
items[12800]={"Cuisses",1,0,37800,2000,1800}
items[12801]={"Mythril Cuisses",1,0,63238,6000,3547}
items[12802]={"Gold Cuisses",1,0,0,40000,3937}
items[12803]={"Darksteel Cuisses",1,0,0,26000,6500}
items[12804]={"Adaman Cuisses",1,0,0,30000,9945}
items[12806]={"Irn.msk. Cuisses",1,0,0,13000,6120}
items[12808]={"Chain Hose",1,0,12600,2999,2100}
items[12809]={"Silver Hose",1,0,0,4000,3500}
items[12810]={"Breeches",1,0,57750,9000,5250}
items[12811]={"Dst. Breeches",1,0,0,50426,7700}
items[12812]={"Thick Breeches",1,0,0,30000,9450}
items[12815]={"Ryl.sqr. Breeches",1,0,0,7750,4200}
items[12816]={"Scale Cuisses",1,0,1790,1000,358}
items[12817]={"Brass Cuisses",1,0,15456,5000,763}
items[12819]={"Coral Cuisses",1,0,0,10000,6248}
items[12820]={"Dragon Cuisses",1,0,0,12000,9676}
items[12821]={"Gavial Cuisses",1,0,0,9900,2000}
items[12822]={"Ctr. Cuisses",1,0,0,6000,2622}
items[12823]={"Brz. Subligar +1",1,0,0,7000,60}
items[12824]={"Leather Trousers",1,0,536,536,134}
items[12825]={"Lizard Trousers",1,0,5387,800,259}
items[12826]={"Studded Trousers",1,0,18392,3000,1671}
items[12827]={"Cuir Trousers",1,0,0,8900,2345}
items[12828]={"Raptor Trousers",1,0,0,5500,5174}
items[12829]={"Beak Trousers",1,0,0,15000,3225}
items[12830]={"Tiger Trousers",1,0,0,30000,2040}
items[12831]={"Coeurl Trousers",1,0,0,20000,4185}
items[12832]={"Bronze Subligar",1,0,208,53,52}
items[12833]={"Brass Subligar",1,0,2000,500,400}
items[12834]={"Bone Subligar",1,0,0,1750,362}
items[12835]={"Beetle Subligar",1,0,9420,2100,471}
items[12836]={"Iron Subligar",1,0,25102,4000,3168}
items[12837]={"Carapace Subligar",1,0,0,9000,1540}
items[12838]={"Scorpion Subligar",1,0,0,5000,1527}
items[12839]={"Darksteel Subligar",1,0,0,12000,6345}
items[12840]={"Sitabaki",1,0,666,400,199}
items[12841]={"Cotton Sitabaki",1,0,3951,1000,983}
items[12842]={"Soil Sitabaki",1,0,12096,2305,2304}
items[12843]={"Haidate",1,0,0,27000,4352}
items[12844]={"Shinobi Hakama",1,0,0,24000,3465}
items[12847]={"Yasha Hakama",1,0,0,10000,5512}
items[12848]={"Brais",1,0,2110,2110,211}
items[12849]={"Cotton Brais",1,0,10800,5000,400}
items[12850]={"Hose",1,0,24500,15000,1750}
items[12851]={"Wool Hose",1,0,57600,10000,4800}
items[12852]={"Battle Hose",1,0,0,30000,3680}
items[12853]={"War Brais",1,0,0,12000,9765}
items[12854]={"Mrc.cpt. Hose",1,0,0,12000,2928}
items[12855]={"Mrc. Sitabaki",1,0,0,6000,1227}
items[12856]={"Slops",1,0,192,192,48}
items[12857]={"Linen Slops",1,0,2520,900,504}
items[12858]={"Wool Slops",1,0,14756,9500,2108}
items[12859]={"Velvet Slops",1,0,0,13000,3472}
items[12860]={"Silk Slops",1,0,0,40000,5174}
items[12861]={"Nobles Slacks",1,0,0,50654,7750}
items[12862]={"Tct.mgc. Slops",1,0,0,34512,5270}
items[12863]={"Solid Cuisses",1,0,0,5000,410}
items[12864]={"Slacks",1,0,935,800,187}
items[12865]={"Black Slacks",1,0,6900,3250,1150}
items[12866]={"Linen Slacks",1,0,22632,8000,1886}
items[12867]={"White Slacks",1,0,0,5101,5100}
items[12868]={"Silk Slacks",1,0,0,47059,7200}
items[12870]={"Cmb.cst. Slacks",1,0,0,9500,3600}
items[12878]={"Coral Subligar",1,0,0,15000,3335}
items[12879]={"Dusk Trousers",1,0,0,635000,2250}
items[12880]={"Ogre Trousers",1,0,0,29494,4800}
items[12881]={"Lgn. Subligar",1,0,0,5000,1952}
items[12882]={"Ryl.ftm. Trousers",1,0,0,3000,1285}
items[12890]={"Chain Hose +1",1,0,0,16857,2625}
items[12891]={"Iron Subligar +1",1,0,0,6000,3811}
items[12892]={"Brass Subligar +1",1,0,0,9000,461}
items[12893]={"Brass Cuisses +1",1,0,0,10000,752}
items[12894]={"Silver Hose +1",1,0,0,10000,4462}
items[12895]={"Breeches +1",1,0,0,26941,6562}
items[12896]={"Brais +1",1,0,0,13500,282}
items[12897]={"Slops +1",1,0,0,980,55}
items[12898]={"Slacks +1",1,0,0,9000,233}
items[12899]={"Sitabaki +1",1,0,0,15000,235}
items[12900]={"Great Brais",1,0,0,2755,429}
items[12901]={"Linen Slops +1",1,0,0,10000,598}
items[12902]={"Ctn. Sitabaki +1",1,0,0,11060,1243}
items[12903]={"Hose +1",1,0,0,30000,4392}
items[12904]={"Linen Slacks +1",1,0,0,16000,1874}
items[12905]={"Soil Sitabaki +1",1,0,0,18951,2951}
items[12906]={"Wool Slops +1",1,0,0,12853,2595}
items[12907]={"Wool Hose +1",1,0,0,24633,6000}
items[12908]={"Lth. Trousers +1",1,0,0,13000,165}
items[12909]={"Fine Trousers",1,0,0,5000,279}
items[12910]={"Strong Trousers",1,0,0,15971,2928}
items[12911]={"Cuir Trousers +1",1,0,0,12042,2100}
items[12912]={"Bone Subligar +1",1,0,0,4800,374}
items[12913]={"Beetle Subligar +1",1,0,0,5650,495}
items[12914]={"Cpc. Subligar +1",1,0,0,15000,1610}
items[12915]={"Freeswords Slops",1,0,0,3500,373}
items[12916]={"Cuisses +1",1,0,0,8934,2176}
items[12917]={"Mages Slacks",1,0,0,18000,1342}
items[12918]={"Mages Slops",1,0,0,20000,3709}
items[12919]={"Dino Trousers",1,0,0,20000,4686}
items[12923]={"Jujitsu Sitabaki",1,0,0,4807,4806}
items[12925]={"Shn. Hakama +1",1,0,0,48000,5978}
items[12926]={"White Slacks +1",1,0,0,41749,6375}
items[12927]={"Silk Slops +1",1,0,0,80000,6467}
items[12928]={"Plate Leggings",1,0,23760,3000,2640}
items[12929]={"Mythril Leggings",1,0,39550,9000,3630}
items[12930]={"Gold Sabatons",1,0,0,30000,4950}
items[12931]={"Dst. Sabatons",1,0,0,50000,5720}
items[12932]={"Adaman Sabatons",1,0,0,60000,4805}
items[12934]={"Irn.msk. Sabatons",1,0,0,8000,2640}
items[12936]={"Greaves",1,0,7740,6000,1290}
items[12937]={"Silver Greaves",1,0,0,3000,1290}
items[12938]={"Sollerets",1,0,35475,30000,3225}
items[12939]={"Dst. Sollerets",1,0,0,30976,4730}
items[12940]={"Thick Sollerets",1,0,0,35000,5912}
items[12942]={"Ryl.kgt. Sollerets",1,0,0,10000,3291}
items[12943]={"Ryl.sqr. Sollerets",1,0,0,3000,1634}
items[12944]={"Scale Greaves",1,0,1085,300,217}
items[12945]={"Brass Greaves",1,0,9152,1000,718}
items[12947]={"Coral Greaves",1,0,0,10000,4212}
items[12948]={"Dragon Greaves",1,0,0,13000,6090}
items[12949]={"Gavial Greaves",1,0,0,12000,2000}
items[12950]={"Ctr. Greaves",1,0,0,4000,1572}
items[12951]={"Brz. Leggings +1",1,0,0,200,40}
items[12952]={"Leather Highboots",1,0,336,200,84}
items[12953]={"Lizard Ledelsens",1,0,3405,700,573}
items[12954]={"Studded Boots",1,0,11172,1597,1596}
items[12955]={"Cuir Highboots",1,0,20532,8000,1736}
items[12956]={"Raptor Ledelsens",1,0,0,10000,3360}
items[12957]={"Dusk Ledelsens",1,0,0,260000,2250}
items[12958]={"Tiger Ledelsens",1,0,0,38000,2040}
items[12959]={"Coeurl Ledelsens",1,0,0,29680,4541}
items[12960]={"Bronze Leggings",1,0,128,100,32}
items[12961]={"Brass Leggings",1,0,1240,500,248}
items[12962]={"Leggings",1,0,15594,1969,1968}
items[12963]={"Scorpion Leggings",1,0,0,10000,1527}
items[12964]={"Dst. Leggings",1,0,0,9000,5227}
items[12965]={"Coral Leggings",1,0,0,15000,4344}
items[12966]={"Bone Leggings",1,0,0,1801,495}
items[12967]={"Beetle Leggings",1,0,5796,2850,966}
items[12968]={"Kyahan",1,0,425,400,127}
items[12969]={"Cotton Kyahan",1,0,2528,800,629}
items[12970]={"Soil Kyahan",1,0,12393,3000,1836}
items[12971]={"Lth. Highboots +1",1,0,0,10000,104}
items[12972]={"Shinobi Kyahan",1,0,0,25000,3382}
items[12974]={"Sune-ate",1,0,0,45000,3225}
items[12975]={"Mrc. Kyahan",1,0,0,7000,1316}
items[12976]={"Gaiters",1,0,1410,1410,282}
items[12977]={"Cotton Gaiters",1,0,7208,3307,515}
items[12978]={"Socks",1,0,16000,10909,2000}
items[12979]={"Wool Socks",1,0,35200,13138,3200}
items[12980]={"Battle Boots",1,0,0,13000,3883}
items[12981]={"War Boots",1,0,0,20500,5700}
items[12982]={"Mrc.cpt. Gaiters",1,0,0,10000,1520}
items[12983]={"Ash Clogs +1",1,0,0,2000,38}
items[12984]={"Ash Clogs",1,0,124,50,31}
items[12985]={"Holly Clogs",1,0,1625,1000,325}
items[12986]={"Chestnut Sabots",1,0,9180,2000,627}
items[12987]={"Ebony Sabots",1,0,0,8000,1344}
items[12988]={"Pigaches",1,0,0,24231,3700}
items[12989]={"Nobles Pumps",1,0,0,28824,4410}
items[12990]={"Tct.mgc. Pigaches",1,0,0,28000,3291}
items[12991]={"Holly Clogs +1",1,0,0,3900,406}
items[12992]={"Solea",1,0,605,605,121}
items[12993]={"Sandals",1,0,4488,749,748}
items[12994]={"Shoes",1,0,14352,8000,1104}
items[12995]={"Moccasins",1,0,0,15000,1700}
items[12996]={"Silk Pumps",1,0,0,30000,4485}
items[12998]={"Cmb.cst. Shoes",1,0,0,20000,2340}
items[13002]={"Yasha Sune-ate",1,0,0,44000,6125}
items[13003]={"Lgn. Leggings",1,0,0,800,212}
items[13004]={"Ryl.ftm. Boots",1,0,0,1500,217}
items[13014]={"Leaping Boots",1,1,0,280500,109}
items[13022]={"Chs. Sabots +1",1,0,0,3000,783}
items[13023]={"Ebony Sabots +1",1,0,0,10824,1687}
items[13024]={"Solid Greaves",1,0,0,11000,658}
items[13025]={"Greaves +1",1,0,0,8118,1623}
items[13026]={"Leggings +1",1,0,0,13751,2521}
items[13027]={"Brass Leggings +1",1,0,0,9000,280}
items[13028]={"Brass Greaves +1",1,0,0,5760,897}
items[13029]={"Silver Greaves +1",1,0,0,15016,2753}
items[13030]={"Gaiters +1",1,0,0,10000,352}
items[13031]={"Kyahan +1",1,0,0,6000,161}
items[13032]={"Great Gaiters",1,0,0,4000,1513}
items[13033]={"Cotton Kyahan +1",1,0,0,5000,798}
items[13034]={"Socks +1",1,0,0,21818,2562}
items[13035]={"Soil Kyahan +1",1,0,0,5000,2340}
items[13036]={"Wool Socks +1",1,0,0,26276,3948}
items[13037]={"Solea +1",1,0,0,9000,155}
items[13038]={"Fine Ledelsens",1,0,0,9948,1118}
items[13039]={"Strong Boots",1,0,0,10767,1974}
items[13040]={"Shoes +1",1,0,0,16000,1380}
items[13041]={"Cuir Highboots +1",1,0,0,10824,2212}
items[13042]={"Bone Leggings +1",1,0,0,5000,616}
items[13043]={"Btl. Leggings +1",1,0,0,3856,1183}
items[13044]={"Cpc. Leggings +1",1,0,0,20000,1873}
items[13045]={"Ryl.ftm. Clogs",1,0,0,8000,959}
items[13046]={"Plate Leggings +1",1,0,0,13815,3365}
items[13047]={"Sollerets +1",1,0,0,60000,3783}
items[13048]={"Mages Sandals",1,0,0,7000,939}
items[13049]={"Dino Ledelsens",1,0,0,12969,3159}
items[13050]={"Moccasins +1",1,0,0,20295,1785}
items[13052]={"Light Soleas",1,0,0,19000,597}
items[13059]={"Fine Gorget",1,0,0,8477,1320}
items[13060]={"Feather Collar +1",1,0,0,16000,109}
items[13061]={"Spike Necklace",1,0,0,4900,930}
items[13062]={"Green Gorget",1,0,0,5000,958}
items[13063]={"Blue Gorget",1,0,0,9000,2919}
items[13065]={"Gorget +1",1,0,0,12177,2640}
items[13066]={"Red Choker",1,0,0,7128,1110}
items[13067]={"Nobles Gorget",1,0,0,14903,3630}
items[13068]={"Hemp Gorget +1",1,0,0,2160,225}
items[13069]={"Leather Gorget +1",1,0,0,15000,80}
items[13070]={"Wolf Gorget +1",1,0,0,5000,701}
items[13075]={"Feather Collar",1,0,0,400,83}
items[13076]={"Fang Necklace",1,0,3816,2000,635}
items[13079]={"Darksteel Gorget",1,0,0,10000,3577}
items[13080]={"Gorget",1,0,18360,9000,2040}
items[13081]={"Leather Gorget",1,0,0,2050,66}
items[13082]={"Chain Gorget",1,0,0,11000,1042}
items[13083]={"Chain Choker",1,0,0,1000,810}
items[13084]={"Mythril Gorget",1,0,0,49900,2805}
items[13085]={"Hemp Gorget",1,0,1080,1080,180}
items[13087]={"Jeweled Collar",1,0,0,70000,3780}
items[13088]={"Darksteel Nodowa",1,0,0,19608,3000}
items[13089]={"Wolf Gorget",1,0,0,2000,608}
items[13090]={"Beetle Gorget",1,0,4668,2000,773}
items[13091]={"Carapace Gorget",1,0,0,10000,2310}
items[13092]={"Coeurl Gorget",1,0,31280,6013,920}
items[13097]={"Brisingamen",1,0,0,129682,21105}
items[13108]={"Coral Gorget",1,0,0,4000,1560}
items[13111]={"Nodowa",1,0,22456,6000,2722}
items[13123]={"Mermans Gorget",1,0,0,12500,3283}
items[13124]={"Nodowa +1",1,0,0,14123,3440}
items[13125]={"Torque",1,0,0,35000,2902}
items[13126]={"Torque +1",1,0,0,47353,4251}
items[13130]={"Jeweled Collar +1",1,0,0,2500000,5130}
items[13131]={"Dst. Gorget +1",1,0,0,21052,3221}
items[13132]={"Torama Gorget",1,0,0,23379,3577}
items[13133]={"Dst. Nodowa +1",1,0,0,39216,3825}
items[13144]={"Wing Gorget",1,0,0,21497,5236}
items[13162]={"Brisingamen +1",1,0,0,259364,26908}
items[13170]={"Stoneskin Torque",1,0,0,90000,5004}
items[13171]={"Reraise Gorget",1,0,0,15000,3315}
items[13185]={"Muscle Belt",1,0,0,4400,1800}
items[13188]={"Star Sash",1,0,0,27884,4538}
items[13189]={"Speed Belt",1,1,0,16000000,8300}
items[13190]={"Heko Obi +1",1,0,0,7000,131}
items[13191]={"Lizard Belt +1",1,0,0,4900,548}
items[13192]={"Leather Belt",1,0,425,425,85}
items[13193]={"Lizard Belt",1,0,2700,2700,439}
items[13194]={"Warriors Belt",1,0,0,2900,330}
items[13195]={"Magic Belt",1,0,0,7000,506}
items[13196]={"Silver Belt",1,0,11171,10000,357}
items[13197]={"Koenigs Belt",1,0,0,20000,4344}
items[13198]={"Swordbelt",1,0,21573,5000,2178}
items[13199]={"Blood Stone",1,0,104,104,26}
items[13200]={"Waistbelt",1,0,0,8000,1680}
items[13203]={"Barbarians Belt",1,0,0,4500,506}
items[13204]={"Heko Obi",1,0,0,300,99}
items[13205]={"Silver Obi",1,0,3643,3643,613}
items[13206]={"Gold Obi",1,0,0,8029,1472}
items[13207]={"Brocade Obi",1,0,0,9853,2400}
items[13208]={"Rainbow Obi",1,0,0,25098,3840}
items[13209]={"Chain Belt",1,0,0,6550,1020}
items[13210]={"Leather Belt +1",1,0,0,20000,106}
items[13212]={"Tarutaru Sash",1,0,0,30000,3600}
items[13213]={"Chain Belt +1",1,0,0,25000,1320}
items[13214]={"Waistbelt +1",1,0,0,10824,1740}
items[13219]={"Magic Belt +1",1,0,0,9471,669}
items[13220]={"Ryl.kgt. Belt",1,0,0,23000,3655}
items[13223]={"Silver Belt +1",1,0,0,13530,441}
items[13224]={"Silver Obi +1",1,0,0,5000,824}
items[13225]={"Brave Belt",1,0,0,8900,660}
items[13226]={"Blood Stone +1",1,0,0,30000,31}
items[13232]={"Swordbelt +1",1,0,0,24750,2838}
items[13233]={"Gold Obi +1",1,0,0,16058,1932}
items[13234]={"Brocade Obi +1",1,0,0,19706,3727}
items[13235]={"Prism Obi",1,0,0,26693,4084}
items[13239]={"Kaiser Belt",1,0,0,100000,4344}
items[13240]={"Warriors Belt +1",1,0,0,9000,400}
items[13249]={"Sonic Belt",1,0,0,16500000,8200}
items[13250]={"Sonic Belt +1",1,0,0,33000000,5267}
items[13271]={"Corsette",1,0,0,5600,3250}
items[13272]={"Corsette +1",1,0,0,31000,3750}
items[13273]={"Twinthread Obi",1,0,0,20000,1500}
items[13274]={"Twinthread Obi +1",1,0,0,40000,4213}
items[13275]={"Arachne Obi",1,0,0,14000,4950}
items[13276]={"Arachne Obi +1",1,0,0,250000,5348}
items[13277]={"R.k. Belt +1",1,0,0,31118,3825}
items[13278]={"R.k. Belt +2",1,0,0,54000,4250}
items[13279]={"Muscle Belt +1",1,0,0,155000,2250}
items[13280]={"Snipers Ring",1,0,0,9000,2400}
items[13281]={"Snipers Ring +1",1,0,0,855000,2600}
items[13282]={"Saintly Ring",1,0,0,2000,67}
items[13283]={"Saintly Ring +1",1,0,0,45000,67}
items[13284]={"Eremites Ring",1,0,0,2000,80}
items[13285]={"Eremites Ring +1",1,0,0,49000,88}
items[13304]={"Nimble Ring",1,0,0,600000,4427}
items[13305]={"Triumph Ring",1,0,0,780000,8694}
items[13306]={"Omniscient Ring",1,0,0,440000,4427}
items[13307]={"Adroit Ring",1,0,0,755000,4427}
items[13308]={"Communion Ring",1,0,0,700000,4427}
items[13309]={"Robust Ring",1,0,0,27202,4427}
items[13310]={"Hades Ring",1,0,0,27202,4427}
items[13311]={"Heavens Ring",1,0,0,690000,4427}
items[13312]={"Coral Earring",1,0,0,4900,3750}
items[13313]={"Shell Earring",1,0,0,195,151}
items[13314]={"Shell Earring +1",1,0,0,1500,205}
items[13315]={"Gold Earring",1,0,0,14000,1750}
items[13316]={"Platinum Earring",1,0,0,40000,5700}
items[13317]={"Pearl Earring",1,0,0,4000,1000}
items[13318]={"Topaz Earring",1,0,0,24000,3312}
items[13319]={"Peridot Earring",1,0,0,5455,1000}
items[13320]={"Black Earring",1,0,0,5000,1000}
items[13321]={"Bone Earring",1,0,1812,303,302}
items[13322]={"Wing Earring",1,0,0,2900,384}
items[13323]={"Beetle Earring",1,0,0,800,589}
items[13324]={"Tortoise Earring",1,0,0,8000,1750}
items[13325]={"Fang Earring",1,0,0,4000,2500}
items[13326]={"Beetle Earring +1",1,0,0,6000,825}
items[13327]={"Silver Earring",1,0,1250,1200,250}
items[13328]={"Mythril Earring",1,0,4500,4500,750}
items[13329]={"Ocl. Earring",1,0,0,182802,29750}
items[13330]={"Tml. Earring",1,0,0,800,129}
items[13331]={"Sardonyx Earring",1,0,0,1000,129}
items[13332]={"Clear Earring",1,0,0,1000,129}
items[13333]={"Amethyst Earring",1,0,0,1000,129}
items[13334]={"Lapis Laz. Earring",1,0,0,1900,129}
items[13335]={"Amber Earring",1,0,0,400,129}
items[13336]={"Onyx Earring",1,0,0,2000,129}
items[13337]={"Opal Earring",1,0,0,2500,131}
items[13338]={"Blood Earring",1,0,0,5455,1000}
items[13339]={"Goshenite Earring",1,0,0,6835,1253}
items[13340]={"Ametrine Earring",1,0,0,5455,1000}
items[13341]={"Turquoise Earring",1,0,0,6835,1253}
items[13342]={"Sphene Earring",1,0,0,15000,1000}
items[13343]={"Green Earring",1,0,0,8466,2062}
items[13344]={"Sun Earring",1,0,0,8466,2062}
items[13345]={"Zircon Earring",1,0,0,8133,1981}
items[13346]={"Purple Earring",1,0,0,8466,2062}
items[13347]={"Aquamrne. Earring",1,0,0,8133,1981}
items[13348]={"Yellow Earring",1,0,0,8133,1981}
items[13349]={"Night Earring",1,0,0,5000,1981}
items[13350]={"Moon Earring",1,0,0,8466,2062}
items[13351]={"Emerald Earring",1,0,0,17706,2709}
items[13352]={"Ruby Earring",1,0,0,30000,3312}
items[13353]={"Diamond Earring",1,0,0,20000,2709}
items[13354]={"Spinel Earring",1,0,0,37000,2709}
items[13355]={"Sapphire Earring",1,0,0,32000,2709}
items[13356]={"Death Earring",1,0,0,20000,3312}
items[13357]={"Angels Earring",1,0,0,17706,2709}
items[13361]={"Drone Earring",1,0,0,17000,432}
items[13362]={"Bone Earring +1",1,0,0,3950,423}
items[13363]={"Tor. Earring +1",1,0,0,35000,2450}
items[13369]={"Spike Earring",1,0,0,14000,3500}
items[13370]={"Silver Earring +1",1,0,0,10000,351}
items[13371]={"Mythril Earring +1",1,0,0,12000,1050}
items[13372]={"Gold Earring +1",1,0,0,20000,2187}
items[13373]={"Reflex Earring",1,0,0,3595,404}
items[13374]={"Courage Earring",1,0,0,3595,404}
items[13375]={"Knowledge Earring",1,0,0,3595,404}
items[13376]={"Balance Earring",1,0,0,3000,404}
items[13377]={"Tranquility Earring",1,0,0,3595,404}
items[13378]={"Stamina Earring",1,0,0,3595,404}
items[13379]={"Energy Earring",1,0,0,6000,184}
items[13380]={"Hope Earring",1,0,0,5000,176}
items[13381]={"Alacrity Earring",1,0,0,6835,1253}
items[13382]={"Puissance Earring",1,0,0,6835,1253}
items[13383]={"Wisdom Earring",1,0,0,6835,1253}
items[13384]={"Deft Earring",1,0,0,6835,1253}
items[13385]={"Solace Earring",1,0,0,6835,1253}
items[13386]={"Verve Earring",1,0,0,20000,1253}
items[13387]={"Aura Earring",1,0,0,7636,1400}
items[13388]={"Loyalty Earring",1,0,0,6835,1253}
items[13389]={"Celerity Earring",1,0,0,8133,1981}
items[13390]={"Victory Earring",1,0,0,8133,1981}
items[13391]={"Genius Earring",1,0,0,8133,1981}
items[13392]={"Grace Earring",1,0,0,8133,1981}
items[13393]={"Serenity Earring",1,0,0,8133,1981}
items[13394]={"Vigor Earring",1,0,0,8133,1981}
items[13395]={"Mana Earring",1,0,0,43000,1981}
items[13396]={"Allure Earring",1,0,0,8133,1981}
items[13397]={"Ptm. Earring +1",1,0,0,82000,7900}
items[13404]={"Nemesis Earring",1,1,0,400000,1577}
items[13406]={"Mermans Earring",1,0,0,80000,5250}
items[13407]={"Nimble Earring",1,0,0,17706,2709}
items[13408]={"Triumph Earring",1,0,0,800000,4637}
items[13409]={"Omn. Earring",1,0,0,500000,2709}
items[13410]={"Adroit Earring",1,0,0,600000,4637}
items[13411]={"Cmn. Earring",1,0,0,620000,4583}
items[13412]={"Robust Earring",1,0,0,705000,2709}
items[13413]={"Hades Earring",1,0,0,250000,2709}
items[13414]={"Heavens Earring",1,0,0,17706,2709}
items[13417]={"Eris Earring",1,0,0,441000,2480}
items[13418]={"Eris Earring +1",1,0,0,882000,2728}
items[13434]={"Triton Earring",1,0,0,220000,3032}
items[13440]={"Ascetics Ring",1,0,0,2500,39}
items[13441]={"Bone Ring",1,0,0,500,302}
items[13442]={"Shell Ring",1,0,0,200,151}
items[13443]={"Opal Ring",1,0,0,900,250}
items[13444]={"Sardonyx Ring",1,0,0,700,250}
items[13445]={"Gold Ring",1,0,0,14000,1750}
items[13446]={"Mythril Ring",1,0,0,5000,750}
items[13447]={"Platinum Ring",1,0,0,48000,6200}
items[13448]={"Emerald Ring",1,0,0,27056,8410}
items[13449]={"Ruby Ring",1,0,0,29000,8410}
items[13450]={"Diamond Ring",1,0,0,13000,8410}
items[13451]={"Spinel Ring",1,0,0,23000,8410}
items[13452]={"Sapphire Ring",1,0,0,25000,8410}
items[13453]={"Topaz Ring",1,0,0,29000,8410}
items[13454]={"Copper Ring",1,0,76,50,19}
items[13455]={"Coral Ring",1,0,0,5000,3500}
items[13456]={"Silver Ring",1,0,1250,1000,250}
items[13457]={"Beetle Ring",1,0,0,1950,645}
items[13458]={"Scorpion Ring",1,0,0,800,450}
items[13459]={"Horn Ring",1,0,0,2000,1200}
items[13460]={"Behemoth Ring",1,0,0,6800,3750}
items[13461]={"Carapace Ring",1,0,0,5000,1812}
items[13462]={"Death Ring",1,0,0,51676,8410}
items[13463]={"Angels Ring",1,0,0,13000,8410}
items[13464]={"Demons Ring",1,0,0,4000,1125}
items[13465]={"Brass Ring",1,0,200,200,50}
items[13466]={"Orichalcum Ring",1,0,0,99500,29750}
items[13467]={"Dragon Ring",1,0,0,23503,3825}
items[13468]={"Tourmaline Ring",1,0,0,1000,250}
items[13469]={"Leather Ring",1,0,1250,300,242}
items[13470]={"Clear Ring",1,0,0,1000,250}
items[13471]={"Amethyst Ring",1,0,0,1000,250}
items[13472]={"Lapis Lazuli Ring",1,0,0,1000,250}
items[13473]={"Amber Ring",1,0,0,550,250}
items[13474]={"Onyx Ring",1,0,0,2000,250}
items[13475]={"Hermits Ring",1,0,0,3600,39}
items[13476]={"Peridot Ring",1,0,0,4000,1281}
items[13477]={"Garnet Ring",1,0,0,2000,1250}
items[13478]={"Goshenite Ring",1,0,0,3000,1234}
items[13479]={"Ametrine Ring",1,0,0,3000,1250}
items[13480]={"Turquoise Ring",1,0,0,5000,1250}
items[13481]={"Sphene Ring",1,0,0,3000,1234}
items[13482]={"Black Ring",1,0,0,4000,1250}
items[13483]={"Pearl Ring",1,0,0,5000,1250}
items[13484]={"Jadeite Ring",1,0,0,9000,2422}
items[13485]={"Sun Ring",1,0,0,7000,2375}
items[13486]={"Zircon Ring",1,0,0,10000,2375}
items[13487]={"Fluorite Ring",1,0,0,6000,2375}
items[13488]={"Aquamarine Ring",1,0,0,11000,2375}
items[13489]={"Chrysoberyl Ring",1,0,0,10500,2375}
items[13490]={"Painite Ring",1,0,0,21742,3320}
items[13491]={"Moon Ring",1,0,0,14000,2375}
items[13492]={"Copper Ring +1",1,0,0,2000,23}
items[13493]={"Brass Ring +1",1,0,0,5000,63}
items[13494]={"Shell Ring +1",1,0,0,1000,212}
items[13498]={"Platinum Ring +1",1,0,0,75000,8800}
items[13499]={"Leather Ring +1",1,0,0,2687,302}
items[13500]={"Bone Ring +1",1,0,0,1000,377}
items[13501]={"Beetle Ring +1",1,0,0,2639,820}
items[13502]={"Horn Ring +1",1,0,0,2706,1680}
items[13503]={"Carapace Ring +1",1,0,0,13000,2537}
items[13504]={"Mermans Ring",1,0,0,17000,4900}
items[13513]={"Scorpion Ring +1",1,0,0,4600,600}
items[13514]={"Archers Ring",1,0,0,99000,1844}
items[13518]={"Silver Ring +1",1,0,0,4000,320}
items[13519]={"Mythril Ring +1",1,0,0,10000,916}
items[13520]={"Gold Ring +1",1,0,0,18942,3458}
items[13521]={"Reflex Ring",1,0,0,5000,350}
items[13522]={"Courage Ring",1,0,0,4000,350}
items[13523]={"Knowledge Ring",1,0,0,7500,350}
items[13524]={"Balance Ring",1,0,0,7000,350}
items[13525]={"Tranquility Ring",1,0,0,6000,350}
items[13526]={"Stamina Ring",1,0,0,3100,357}
items[13527]={"Energy Ring",1,0,0,5000,357}
items[13528]={"Hope Ring",1,0,0,10000,350}
items[13529]={"Alacrity Ring",1,0,0,18000,1793}
items[13530]={"Puissance Ring",1,0,0,16000,1750}
items[13531]={"Wisdom Ring",1,0,0,20000,1750}
items[13532]={"Deft Ring",1,0,0,18000,1750}
items[13533]={"Solace Ring",1,0,0,19000,1793}
items[13534]={"Verve Ring",1,0,0,26000,1793}
items[13535]={"Aura Ring",1,0,0,9545,1750}
items[13536]={"Loyalty Ring",1,0,0,28000,1793}
items[13537]={"Celerity Ring",1,0,0,72000,3320}
items[13538]={"Victory Ring",1,0,0,52000,3325}
items[13539]={"Genius Ring",1,0,0,53000,3325}
items[13540]={"Grace Ring",1,0,0,56000,3320}
items[13541]={"Serenity Ring",1,0,0,65000,3325}
items[13542]={"Vigor Ring",1,0,0,49000,3320}
items[13543]={"Mystic Ring",1,0,0,21742,3320}
items[13544]={"Allure Ring",1,0,0,70000,3391}
items[13545]={"Demons Ring +1",1,0,0,9999,1441}
items[13546]={"Hard Leather Ring",1,0,0,5043,770}
items[13547]={"Tiger Ring",1,0,0,15000,897}
items[13556]={"Behemoth Ring +1",1,0,0,950000,4687}
items[13568]={"Scarlet Ribbon",1,0,1250,1250,250}
items[13570]={"Ram Mantle",1,0,0,2000,900}
items[13571]={"Wolf Mantle",1,0,0,3000,1224}
items[13575]={"Ram Mantle +1",1,0,0,3000,1091}
items[13577]={"Black Cape",1,0,11088,6750,1386}
items[13578]={"Blue Cape",1,0,0,5000,3960}
items[13579]={"Jesters Cape",1,0,0,5000,3217}
items[13583]={"Cape",1,0,0,500,85}
items[13584]={"Cotton Cape",1,0,0,2000,506}
items[13585]={"White Cape",1,0,0,8780,1386}
items[13586]={"Red Cape",1,0,0,11000,2178}
items[13587]={"Rainbow Cape",1,0,0,6626,6625}
items[13588]={"Dhalmel Mantle",1,0,0,1000,552}
items[13589]={"Tiger Mantle",1,0,0,8170,1250}
items[13590]={"Green Ribbon",1,0,0,4600,2025}
items[13591]={"Behemoth Mantle",1,0,0,26340,4030}
items[13592]={"Lizard Mantle",1,0,0,776,82}
items[13593]={"Raptor Mantle",1,0,0,9000,1280}
items[13594]={"Rabbit Mantle",1,0,0,300,44}
items[13595]={"Coeurl Mantle",1,0,0,10000,2152}
items[13597]={"Beak Mantle",1,0,0,9000,1612}
items[13599]={"Rabbit Mantle +1",1,0,0,3900,56}
items[13600]={"Dhalmel Mantle +1",1,0,0,3000,706}
items[13601]={"Cotton Cape +1",1,0,0,2706,674}
items[13602]={"Feral Mantle",1,0,0,10000,8421}
items[13603]={"Torama Mantle",1,0,0,15000,9210}
items[13604]={"Behem. Mantle +1",1,0,0,52680,3825}
items[13605]={"Cape +1",1,0,0,7000,111}
items[13608]={"Lizard Mantle +1",1,0,0,1050,95}
items[13609]={"Wolf Mantle +1",1,0,0,7500,1564}
items[13610]={"Black Cape +1",1,0,0,20000,1751}
items[13611]={"Red Cape +1",1,0,0,39000,2838}
items[13612]={"Dino Mantle",1,0,0,18500,1440}
items[13613]={"Travelers Mantle",1,0,0,32000,495}
items[13615]={"Sentinels Mantle",1,0,0,75000,2613}
items[13618]={"White Cape +1",1,0,0,30000,1806}
items[13620]={"Jesters Cape +1",1,0,0,44000,4192}
items[13621]={"Beak Mantle +1",1,0,0,20000,2055}
items[13622]={"Amity Cape",1,1,0,720000,5075}
items[13623]={"Earth Mantle",1,1,0,110000,2677}
items[13624]={"Enhancing Mantle",1,1,0,5061,5060}
items[13625]={"Tundra Mantle",1,1,0,35000,2494}
items[13626]={"Blue Cape +1",1,0,0,279000,5048}
items[13627]={"Prism Cape",1,0,0,155000,9342}
items[13629]={"Peace Cape",1,0,0,186201,4950}
items[13630]={"Peace Cape +1",1,0,0,251919,10855}
items[13631]={"Nomads Mantle",1,0,0,19000,650}
items[13632]={"Nomads Mantle +1",1,0,0,315000,700}
items[13633]={"Empwr. Mantle",1,0,0,15000,5175}
items[13634]={"Empwr. Mantle +1",1,0,0,90000,11020}
items[13635]={"Cvl. Mantle",1,0,0,50000,2990}
items[13636]={"Cvl. Mantle +1",1,0,0,150000,6085}
items[13637]={"Gaia Mantle",1,0,0,90000,3200}
items[13638]={"Gaia Mantle +1",1,0,0,180000,8387}
items[13639]={"Aurora Mantle",1,0,0,40000,2976}
items[13640]={"Aurora Mantle +1",1,0,0,130000,3247}
items[13641]={"Black Mantle",1,0,0,14379,2200}
items[13642]={"Black Mantle +1",1,0,0,28758,2818}
items[13643]={"Sarcenet Cape",1,0,0,45000,300}
items[13644]={"Midnight Cape",1,0,0,130000,3947}
items[13645]={"Amemet Mantle",1,0,0,2000,975}
items[13646]={"Amemet Mantle +1",1,0,0,215000,1950}
items[13649]={"Taffeta Cape",1,0,0,14052,2150}
items[13650]={"Taffeta Cape +1",1,0,0,69869,10690}
items[13651]={"Cheviot Cape",1,0,0,155000,5750}
items[13652]={"Umbra Cape",1,0,0,1600000,6900}
items[13653]={"Desert Mantle",1,0,0,53320,8158}
items[13654]={"Desert Mantle +1",1,0,0,106640,10197}
items[13656]={"Errant Cape",1,0,0,400000,9605}
items[13657]={"Mahatma Cape",1,0,0,1234567,9605}
items[13682]={"Ether Tank",1,0,0,3814,214}
items[13683]={"Water Tank",1,0,0,10000,210}
items[13684]={"Potion Tank",1,0,0,6000,210}
items[13685]={"Invisible Mantle",1,0,0,9440,1470}
items[13688]={"Hi-potion Tank",1,0,0,4910,1237}
items[13689]={"Hi-ether Tank",1,0,0,34000,1650}
items[13696]={"Wool Gambison +1",1,0,0,55000,9912}
items[13697]={"Fine Jerkin",1,0,0,3000,259}
items[13698]={"Beak Helm",1,0,0,17597,2687}
items[13699]={"Beak Jerkin",1,0,0,11500,2150}
items[13700]={"Beak Gloves",1,0,0,22528,3440}
items[13701]={"Beak Helm +1",1,0,0,35194,4231}
items[13702]={"Beak Ledelsens",1,0,0,24997,3817}
items[13703]={"Brigandine",1,0,0,7925,5880}
items[13704]={"Ogre Mask",1,0,0,7000,4105}
items[13705]={"Ogre Jerkin",1,0,0,15000,4560}
items[13706]={"Ogre Gloves",1,0,0,10000,3600}
items[13707]={"Strong Vest",1,0,0,27033,4956}
items[13708]={"Ogre Ledelsens",1,0,0,12000,5040}
items[13709]={"Cuir Bouilli +1",1,0,0,16236,2498}
items[13710]={"Brigandine +1",1,0,0,250000,6580}
items[13711]={"Carapace Mask",1,0,0,3000,1050}
items[13712]={"Carapace Harness",1,0,0,7750,1750}
items[13713]={"Carapace Mittens",1,0,0,4000,1050}
items[13714]={"Cpc. Harness +1",1,0,0,20000,2213}
items[13715]={"Cpc. Leggings",1,0,0,6000,1470}
items[13716]={"Bone Harness +1",1,0,0,3000,374}
items[13717]={"Beetle Harness +1",1,0,0,6250,480}
items[13718]={"Ryl.ftm. Tunic",1,0,0,8000,519}
items[13719]={"Ryl.sqr. Robe",1,0,0,15000,5160}
items[13720]={"Ryl.kgt. Cloak",1,0,0,15000,8500}
items[13721]={"Irn.msk. Gambison",1,0,0,7000,5280}
items[13724]={"Breastplate +1",1,0,0,40000,6961}
items[13725]={"Mages Tunic",1,0,0,30000,3304}
items[13726]={"Mages Robe",1,0,0,25000,4816}
items[13727]={"Dino Jerkin",1,0,0,9000,7930}
items[13728]={"Jujitsu Gi",1,0,0,385000,6300}
items[13729]={"Priests Robe",1,0,0,46000,1737}
items[13732]={"Earth Doublet",1,0,0,100000,6592}
items[13733]={"Shinobi Gi +1",1,0,0,50000,10120}
items[13734]={"Scp. Harness +1",1,0,0,550000,6930}
items[13735]={"Haubergeon +1",1,0,0,2880000,10780}
items[13737]={"Mtl. Brstplate +1",1,0,0,60000,9571}
items[13738]={"Gilt Cuirass",1,0,0,64791,9913}
items[13739]={"Beak Jerkin +1",1,0,0,15559,2753}
items[13740]={"Byrnie",1,0,0,80000,9900}
items[13741]={"Byrnie +1",1,0,0,4000000,12391}
items[13742]={"Aketon",1,0,0,25000,8775}
items[13743]={"Aketon +1",1,0,0,580000,12391}
items[13744]={"Justaucorps",1,0,0,9200,5375}
items[13745]={"Justaucorps +1",1,0,0,50000,6718}
items[13746]={"Gem Cuirass",1,0,0,74110,12061}
items[13747]={"Gavial Mail +1",1,0,0,450000,3522}
items[13748]={"Vermillion Cloak",1,0,0,340000,9900}
items[13749]={"Royal Cloak",1,0,0,460000,9748}
items[13750]={"Linen Doublet",1,0,0,7000,2508}
items[13751]={"Linen Doublet +1",1,0,0,55000,2609}
items[13752]={"Wool Doublet",1,0,0,16000,4992}
items[13753]={"Wool Doublet +1",1,0,0,40000,8673}
items[13754]={"Black Cotehardie",1,0,0,18000,8360}
items[13755]={"Flora Cotehardie",1,0,0,370000,9748}
items[13756]={"Dst. Cuirass +1",1,0,0,94706,13630}
items[13757]={"Lords Cuirass",1,0,0,150000,12740}
items[13758]={"Kings Cuirass",1,0,0,71062,11565}
items[13761]={"Cor. Scale Mail +1",1,0,0,128500,13423}
items[13762]={"Dragon Mail +1",1,0,0,622353,14456}
items[13763]={"Feral Jerkin",1,0,0,70190,10739}
items[13764]={"Torama Jerkin",1,0,0,20000,11565}
items[13765]={"Dst. Harness +1",1,0,0,300000,11730}
items[13766]={"Mermans Harness",1,0,0,89000,11070}
items[13767]={"Demons Harness",1,0,0,65133,10600}
items[13768]={"Dmn. Harness +1",1,0,0,130266,14456}
items[13769]={"Hara-ate +1",1,0,0,81177,9500}
items[13770]={"War Shinobi Gi +1",1,0,0,81416,13250}
items[13771]={"War Aketon +1",1,0,0,120000,14456}
items[13772]={"Bloody Aketon",1,0,0,100000,10530}
items[13773]={"Carnage Aketon",1,0,0,71062,11565}
items[13774]={"Aristocrats Coat",1,0,0,650000,11180}
items[13775]={"Blue Cotehardie",1,0,0,16500,10450}
items[13776]={"Blue Cotehard. +1",1,0,0,1320000,13356}
items[13777]={"Silk Cloak +1",1,0,0,86386,13217}
items[13779]={"Black Cloak",1,0,0,24000,12375}
items[13780]={"Demons Cloak",1,0,0,380000,11235}
items[13783]={"Iron Scale Mail",1,0,0,24000,4644}
items[13784]={"Iron Scale Mail +1",1,0,0,40000,5300}
items[13785]={"Steel Scale Mail",1,0,0,10000,6880}
items[13786]={"Stl. Scale Mail +1",1,0,0,36088,8790}
items[13789]={"Cpc. Breastplate",1,0,0,25000,13455}
items[13790]={"Cpc. Brstplate +1",1,0,0,112667,17238}
items[13793]={"Hauberk +1",1,0,0,1815000,14575}
items[13795]={"Arhats Gi",1,0,0,5376,5375}
items[13796]={"Bishops Robe",1,0,0,36000,2194}
items[13797]={"Bishops Robe +1",1,0,0,72000,2189}
items[13798]={"Gaia Doublet",1,0,0,60000,8591}
items[13799]={"Gaia Doublet +1",1,0,0,120000,10738}
items[13800]={"Masters Gi",1,0,0,41912,6400}
items[13801]={"Masters Gi +1",1,0,0,83824,11358}
items[13802]={"Arhats Gi +1",1,0,0,300000,5912}
items[13806]={"Vgd. Tunica",1,0,0,7000,118}
items[13807]={"Nomads Tunica",1,0,0,15000,2478}
items[13808]={"Fsh. Tunica",1,0,0,9000,300}
items[13809]={"Anglers Tunica",1,0,0,20000,830}
items[13810]={"Choc. Jack Coat",1,0,0,9000,1297}
items[13811]={"Riders Jack Coat",1,0,0,15000,2478}
items[13812]={"Holy Breastplate",1,0,0,57000,8865}
items[13813]={"Divine Breastplate",1,0,0,400000,9666}
items[13814]={"Austere Robe",1,0,0,70000,16800}
items[13815]={"Penance Robe",1,0,0,15000000,8261}
items[13816]={"Narasimhas Vest",1,0,0,50000,5980}
items[13817]={"Vishnus Vest",1,0,0,75124,12226}
items[13823]={"Regen Cuirass",1,0,0,88482,14400}
items[13824]={"Strong Bandana",1,0,0,9551,1751}
items[13825]={"Bone Hairpin +1",1,0,0,1000,181}
items[13826]={"Bone Mask +1",1,0,0,4000,792}
items[13827]={"Beetle Mask +1",1,0,0,3000,1509}
items[13828]={"Horn Hairpin +1",1,0,0,5412,988}
items[13829]={"Carapace Mask +1",1,0,0,5000,1295}
items[13830]={"Lgn. Circlet",1,0,0,9000,2318}
items[13831]={"Sallet +1",1,0,0,28000,4425}
items[13832]={"Banded Helm +1",1,0,0,54000,3356}
items[13833]={"Nobles Ribbon",1,0,0,20000,350}
items[13834]={"Mages Hat",1,0,0,12098,2218}
items[13835]={"Dino Helm",1,0,0,11500,2801}
items[13836]={"Shell Hairpin +1",1,0,0,10000,937}
items[13838]={"Dodge Headband",1,0,0,2000,1950}
items[13839]={"Marine Hat",1,0,0,3497,3496}
items[13843]={"Silk Hat +1",1,0,0,61782,3866}
items[13844]={"Shn. Hachigane +1",1,0,0,35898,3575}
items[13845]={"Celata +1",1,0,0,100000,4961}
items[13846]={"Scorpion Helm",1,0,0,20000,3852}
items[13847]={"Mythril Sallet +1",1,0,0,22995,5601}
items[13848]={"Gilt Armet",1,0,0,22889,3502}
items[13849]={"Gold Hairpin +1",1,0,0,11000,2125}
items[13850]={"Mermans Hairpin",1,0,0,7000,3375}
items[13851]={"Silk Headband +1",1,0,0,15000,2399}
items[13854]={"Green Ribbon +1",1,0,0,18000,2511}
items[13858]={"Prism Headband",1,0,0,11000,3910}
items[13859]={"Coral Visor +1",1,0,0,100000,4596}
items[13860]={"Dragon Mask +1",1,0,0,53072,8120}
items[13861]={"Feral Helm",1,0,0,24797,3794}
items[13862]={"Torama Mask",1,0,0,28000,4284}
items[13863]={"Darksteel Cap +1",1,0,0,94000,8971}
items[13864]={"Mermans Cap",1,0,0,25176,3852}
items[13865]={"Zunari Kabuto +1",1,0,0,120000,4606}
items[13866]={"Green Beret +1",1,0,0,24954,3818}
items[13867]={"War Beret +1",1,0,0,140000,10075}
items[13871]={"Iron Visor",1,0,0,5000,3024}
items[13872]={"Iron Visor +1",1,0,0,21125,3873}
items[13873]={"Steel Visor",1,0,0,5000,4480}
items[13874]={"Steel Visor +1",1,0,0,22991,5600}
items[13878]={"Carapace Helm",1,0,0,13000,6337}
items[13879]={"Carapace Helm +1",1,0,0,40000,8118}
items[13881]={"Arhats Jinpachi",1,0,0,7000,3225}
items[13882]={"Corsairs Hat",1,0,0,10000,3750}
items[13883]={"Corsairs Hat +1",1,0,0,20000,3210}
items[13884]={"Jesters Headband",1,0,0,10000,2210}
items[13885]={"Jgl. Headband",1,0,0,11023,2685}
items[13886]={"Arh. Jinpachi +1",1,0,0,310000,4031}
items[13887]={"Black Sallet",1,0,0,128964,20090}
items[13888]={"Onyx Sallet",1,0,0,25463,4144}
items[13889]={"Bastokan Cap",1,0,0,1000,332}
items[13890]={"Republic Cap",1,0,0,5000,393}
items[13891]={"San Dorian Helm",1,0,0,6000,2546}
items[13892]={"Kingdom Helm",1,0,0,10822,1984}
items[13893]={"Irn.msk. Armet +1",1,0,0,10824,4140}
items[13894]={"Irn.msk. Armet +2",1,0,0,21772,5303}
items[13895]={"San. Bandana",1,0,0,3000,337}
items[13896]={"Kingdom Bandana",1,0,0,8000,389}
items[13897]={"Bastokan Visor",1,0,0,13000,2508}
items[13898]={"Republic Visor",1,0,0,10822,1984}
items[13899]={"Bastokan Circlet",1,0,0,9500,2698}
items[13900]={"Republic Circlet",1,0,0,30000,2985}
items[13901]={"Win. Hachimaki",1,0,0,11000,1208}
items[13902]={"Fed. Hachimaki",1,0,0,16500,1823}
items[13903]={"Win. Headgear",1,0,0,14110,1984}
items[13904]={"Fed. Headgear",1,0,0,40000,2480}
items[13905]={"T.m. Hat +1",1,0,0,30000,4505}
items[13906]={"T.m. Hat +2",1,0,0,60000,5728}
items[13907]={"Ogre Mask +1",1,0,0,31528,5131}
items[13910]={"Roshi Jinpachi",1,0,0,30000,4526}
items[13918]={"Tiger Mask",1,0,0,20000,1080}
items[13919]={"Feral Mask",1,0,0,140000,2280}
items[13920]={"Wyvern Helm",1,0,0,25000,6625}
items[13921]={"Wyvern Helm +1",1,0,0,52026,8467}
items[13922]={"Demon Helm",1,0,0,10000,3570}
items[13923]={"Demon Helm +1",1,0,0,350000,4845}
items[13925]={"Rst. Jinpachi",1,0,0,25000,13750}
items[13926]={"Rst. Jinpachi +1",1,0,0,450000,5252}
items[13929]={"Errant Hat",1,0,0,20000,4500}
items[13930]={"Mahatma Hat",1,0,0,200000,4202}
items[13931]={"Lilac Corsage",1,0,0,10000,1044}
items[13932]={"Gala Corsage",1,0,0,30000,1624}
items[13936]={"Dragon Cap",1,0,0,20000,7650}
items[13937]={"Dragon Cap +1",1,0,0,58755,9562}
items[13938]={"Dusk Mask +1",1,0,0,3000000,5252}
items[13939]={"Austere Hat",1,0,0,44000,5950}
items[13940]={"Penance Hat",1,0,0,490000,2918}
items[13941]={"Gem Barbuta",1,0,0,200000,4261}
items[13942]={"Panther Mask",1,0,0,8000,3375}
items[13943]={"Panther Mask +1",1,0,0,1350000,4218}
items[13944]={"Gavial Mask +1",1,0,0,39000,843}
items[13949]={"Roshi Jinpachi +1",1,0,0,60000,5326}
items[13950]={"Elite Beret",1,0,0,25000,9620}
items[13951]={"Elite Beret +1",1,0,0,61206,9961}
items[13953]={"White Mitts +1",1,0,0,6505,1013}
items[13954]={"Silk Cuffs +1",1,0,0,40000,4533}
items[13955]={"Shinobi Tekko +1",1,0,0,29806,4191}
items[13956]={"Scp. Mittens +1",1,0,0,20000,1280}
items[13957]={"Yasha Tekko",1,0,0,50000,9187}
items[13958]={"Mythril Gnt. +1",1,0,0,20725,5048}
items[13959]={"Gilt Gauntlets",1,0,0,26837,4106}
items[13960]={"Beak Gloves +1",1,0,0,45056,4961}
items[13976]={"Dst. Mufflers +1",1,0,0,45807,173}
items[13979]={"Silver Bangles",1,0,26784,4000,992}
items[13980]={"Silver Bangles +1",1,0,0,5412,1376}
items[13981]={"Turtle Bangles",1,0,0,5000,3332}
items[13982]={"Turtle Bangles +1",1,0,0,10000,4021}
items[13983]={"Gold Bangles",1,0,0,30000,3870}
items[13984]={"Gold Bangles +1",1,0,0,60000,4448}
items[13985]={"Platinum Bangles",1,0,0,29439,4791}
items[13986]={"Ptm. Bangles +1",1,0,0,58878,5988}
items[13987]={"Coral Bangles",1,0,0,10000,3600}
items[13988]={"Mermans Bangles",1,0,0,42000,4106}
items[13989]={"Dst. Gauntlets +1",1,0,0,60883,5732}
items[13990]={"Coral Fng. Gnt. +1",1,0,0,52880,5561}
items[13991]={"Dragon F. Gnt. +1",1,0,0,48000,7344}
items[13992]={"Feral Gloves",1,0,0,135000,1994}
items[13993]={"Torama Gloves",1,0,0,10000,4722}
items[13994]={"Dst. Mittens +1",1,0,0,85000,6600}
items[13995]={"Mermans Mittens",1,0,0,80000,8013}
items[13996]={"Kote +1",1,0,0,110000,3935}
items[13997]={"Battle Bracers +1",1,0,0,37202,5258}
items[13998]={"War Gloves +1",1,0,0,55000,7675}
items[13999]={"Aristocrats Mitts",1,0,0,29974,4586}
items[14000]={"Silk Mitts +1",1,0,0,63138,6037}
items[14001]={"Iron Fng. Gnt.",1,0,0,6000,2484}
items[14002]={"Iron Fng. Gnt. +1",1,0,0,17264,3165}
items[14003]={"Steel Fng. Gnt.",1,0,0,5000,3680}
items[14004]={"Steel Fng. Gnt. +1",1,0,0,16956,4130}
items[14005]={"Monsoon Tekko",1,0,0,25000,2943}
items[14008]={"Cpc. Gauntlets",1,0,0,10000,5850}
items[14009]={"Cpc. Gauntlets +1",1,0,0,20000,7312}
items[14010]={"Black Gadlings",1,0,0,70000,4859}
items[14011]={"Onyx Gadlings",1,0,0,1500000,4859}
items[14012]={"Thick Mufflers +1",1,0,0,45000,7931}
items[14023]={"Arhats Tekko",1,0,0,17000,3305}
items[14024]={"Devotees Mitts",1,0,0,6500,569}
items[14025]={"Dvt. Mitts +1",1,0,0,1000000,609}
items[14026]={"Hailstorm Tekko",1,0,0,19168,2927}
items[14027]={"Hailst. Tekko +1",1,0,0,38336,3658}
items[14028]={"Arhats Tekko +1",1,0,0,300000,5390}
items[14029]={"R.k. Mufflers +1",1,0,0,24000,4843}
items[14030]={"R.k. Mufflers +2",1,0,0,60000,6053}
items[14031]={"Bastokan Mittens",1,0,0,4000,285}
items[14032]={"Republic Mittens",1,0,0,6000,337}
items[14033]={"San. Mufflers",1,0,0,6000,2209}
items[14034]={"Kingdom Mufflers",1,0,0,22000,2327}
items[14035]={"Irn.msk. Gnt. +1",1,0,0,13530,3480}
items[14036]={"Irn.msk. Gnt. +2",1,0,0,50000,4566}
items[14037]={"San. Gloves",1,0,0,3000,290}
items[14038]={"Kingdom Gloves",1,0,0,7000,345}
items[14039]={"Bas. F. Gauntlets",1,0,0,12000,2128}
items[14040]={"Rep. F. Gauntlets",1,0,0,15862,2908}
items[14043]={"Windurstian Tekko",1,0,0,4000,1035}
items[14044]={"Federation Tekko",1,0,0,16500,1227}
items[14045]={"Win. Gloves",1,0,0,7550,2327}
items[14046]={"Federation Gloves",1,0,0,36500,2908}
items[14047]={"C.c. Mitts +1",1,0,0,20295,3174}
items[14048]={"C.c. Mitts +2",1,0,0,40590,3967}
items[14049]={"T.m. Cuffs +1",1,0,0,60000,3710}
items[14050]={"T.m. Cuffs +2",1,0,0,120000,4637}
items[14051]={"Alumine Moufles",1,0,0,7000,5400}
items[14052]={"Luisant Moufles",1,0,0,55000,6000}
items[14053]={"Traders Cuffs",1,0,0,5000,588}
items[14054]={"Barons Cuffs",1,0,0,40000,688}
items[14055]={"Unicorn Mittens",1,0,0,400000,4680}
items[14056]={"Ucn. Mittens +1",1,0,0,1500000,6331}
items[14057]={"Ogre Gloves +1",1,0,0,200000,4500}
items[14065]={"Garden Bangles",1,0,0,135000,630}
items[14066]={"Feronias Bangles",1,0,0,28183,4312}
items[14067]={"Tarasque Mitts",1,0,0,110000,4791}
items[14068]={"Vgd. Gloves",1,0,0,4000,63}
items[14069]={"Nomads Gloves",1,0,0,6000,1026}
items[14070]={"Fsh. Gloves",1,0,0,2500,360}
items[14071]={"Anglers Gloves",1,0,0,9000,1026}
items[14072]={"Chocobo Gloves",1,0,0,2000,519}
items[14073]={"Riders Gloves",1,0,0,2000,570}
items[14074]={"Tarasque Mitts +1",1,0,0,250000,5988}
items[14078]={"Errant Cuffs",1,0,0,18000,6875}
items[14079]={"Mahatma Cuffs",1,0,0,30281,4928}
items[14081]={"Pigaches +1",1,0,0,48462,4360}
items[14082]={"Shn. Kyahan +1",1,0,0,50000,4031}
items[14083]={"Scp. Leggings +1",1,0,0,30000,1629}
items[14084]={"Dst. Sollerets +1",1,0,0,61952,5912}
items[14086]={"Mtl. Leggings +1",1,0,0,18656,4544}
items[14087]={"Gilt Sabatons",1,0,0,25810,3949}
items[14088]={"Bk. Ledelsens +1",1,0,0,33820,4771}
items[14104]={"Battle Boots +1",1,0,0,20000,4853}
items[14105]={"Dst. Sabatons +1",1,0,0,100000,5430}
items[14106]={"Coral Greaves +1",1,0,0,100000,2400}
items[14107]={"Drg. Greaves +1",1,0,0,20000,7383}
items[14108]={"Feral Ledelsens",1,0,0,17000,4146}
items[14109]={"Torama Ledelsens",1,0,0,40000,4541}
items[14110]={"Dst. Leggings +1",1,0,0,150000,5347}
items[14111]={"Mmn. Leggings",1,0,0,150000,4344}
items[14112]={"Sune-ate +1",1,0,0,90000,4031}
items[14113]={"War Boots +1",1,0,0,300000,5758}
items[14114]={"Aristo. Pumps",1,0,0,28824,4410}
items[14115]={"Silk Pumps +1",1,0,0,60000,5268}
items[14116]={"Opaline Boots",1,0,0,81004,2775}
items[14117]={"Rusty Leggings",1,0,0,200,10}
items[14118]={"Iron Greaves",1,0,0,5000,2268}
items[14119]={"Iron Greaves +1",1,0,0,15464,2835}
items[14120]={"Steel Greaves",1,0,0,5000,3255}
items[14121]={"Steel Greaves +1",1,0,0,15461,3766}
items[14125]={"Ceremonial Boots",1,0,0,230000,2632}
items[14127]={"Thick Sollerets +1",1,0,0,50000,6490}
items[14128]={"Kung Fu Shoes",1,0,0,370000,3356}
items[14129]={"Arhats Sune-ate",1,0,0,20000,4146}
items[14130]={"Wulong Shoes",1,0,0,200000,775}
items[14131]={"Wulong Shoes +1",1,0,0,400000,5430}
items[14132]={"Winged Boots",1,0,0,1194,186}
items[14133]={"Winged Boots +1",1,0,0,2388,237}
items[14134]={"Air Solea",1,0,0,20000,1843}
items[14135]={"Air Solea +1",1,0,0,40000,2303}
items[14136]={"Arh. Sune-ate +1",1,0,0,40000,5182}
items[14137]={"R.k. Sollerets +1",1,0,0,30000,3825}
items[14138]={"R.k. Sollerets +2",1,0,0,60000,5141}
items[14139]={"Bas. Leggings",1,0,0,3000,264}
items[14140]={"Republic Leggings",1,0,0,12000,316}
items[14141]={"San. Sollerets",1,0,0,5000,2237}
items[14142]={"Kingdom Sollerets",1,0,0,12202,2237}
items[14143]={"Irn.msk. Sbtn. +1",1,0,0,10824,3240}
items[14144]={"Irn.msk. Sbtn. +2",1,0,0,21648,4112}
items[14145]={"San Dorian Boots",1,0,0,8000,269}
items[14146]={"Kingdom Boots",1,0,0,8000,1233}
items[14147]={"Bastokan Greaves",1,0,0,7000,1976}
items[14148]={"Republic Greaves",1,0,0,50000,2796}
items[14149]={"San Dorian Clogs",1,0,0,8000,1150}
items[14150]={"Kingdom Clogs",1,0,0,16500,2056}
items[14151]={"Win. Kyahan",1,0,0,3500,978}
items[14152]={"Fed. Kyahan",1,0,0,28000,1169}
items[14153]={"Win. Gaiters",1,0,0,13200,2237}
items[14154]={"Federation Gaiters",1,0,0,30000,2796}
items[14155]={"C.c. Shoes +1",1,0,0,38000,2940}
items[14156]={"C.c. Shoes +2",1,0,0,76000,4112}
items[14157]={"T.m. Pigaches +1",1,0,0,37883,3570}
items[14158]={"T.m. Pigaches +2",1,0,0,75766,5141}
items[14159]={"Ogre Ledelsens +1",1,0,0,190000,6300}
items[14164]={"Inferno Sabots",1,0,0,25000,2698}
items[14165]={"Inferno Sabots +1",1,0,0,50000,3372}
items[14166]={"Desert Boots",1,0,0,100000,1000}
items[14167]={"Desert Boots +1",1,0,0,150000,1250}
items[14169]={"Vagabonds Boots",1,0,0,5000,63}
items[14170]={"Nomads Boots",1,0,0,8000,987}
items[14171]={"Fishermans Boots",1,0,0,6950,180}
items[14172]={"Anglers Boots",1,0,0,4000,519}
items[14173]={"Chocobo Boots",1,0,0,4000,519}
items[14174]={"Riders Boots",1,0,0,5000,987}
items[14176]={"Field Boots",1,0,0,4000,665}
items[14177]={"Worker Boots",1,0,0,14000,1168}
items[14178]={"Rasetsu Sune-ate",1,0,0,23000,12000}
items[14179]={"Rst. Sune-ate +1",1,0,0,280000,15375}
items[14182]={"Errant Pigaches",1,0,0,5000,2500}
items[14183]={"Mahatma Pigaches",1,0,0,245000,3750}
items[14186]={"Dragon Leggings",1,0,0,11556,5100}
items[14187]={"Drn. Leggings +1",1,0,0,1100000,6375}
items[14188]={"Dusk Ledelsens +1",1,0,0,11000000,2812}
items[14189]={"Austere Sabots",1,0,0,89500,5320}
items[14190]={"Penance Sabots",1,0,0,300000,3291}
items[14191]={"Heroic Boots",1,0,0,50000,3049}
items[14192]={"Heroic Boots +1",1,0,0,100000,3811}
items[14193]={"Gem Sabatons",1,0,0,29525,4805}
items[14194]={"Gavial Greaves +1",1,0,0,250000,5923}
items[14196]={"Dance Shoes",1,0,0,20000,5900}
items[14197]={"Dance Shoes +1",1,0,0,720000,7375}
items[14207]={"Noct Gaiters +1",1,0,0,37000,2264}
items[14208]={"Scp. Subligar +1",1,0,0,10668,1629}
items[14209]={"Dst. Breeches +1",1,0,0,100852,7200}
items[14211]={"Mythril Cuisses +1",1,0,0,18561,4521}
items[14212]={"Gilt Cuisses",1,0,0,38281,5857}
items[14213]={"Beak Trousers +1",1,0,0,50000,4131}
items[14229]={"Dst. Cuisses +1",1,0,0,35177,8125}
items[14230]={"Coral Cuisses +1",1,0,0,45000,7810}
items[14231]={"Dragon Cuisses +1",1,0,0,30000,9762}
items[14232]={"Feral Trousers",1,0,0,17000,6150}
items[14233]={"Torama Trousers",1,0,0,41986,6833}
items[14234]={"Dst. Subligar +1",1,0,0,95000,7931}
items[14235]={"Mermans Subligar",1,0,0,70000,6541}
items[14236]={"Haidate +1",1,0,0,54000,5145}
items[14237]={"Battle Hose +1",1,0,0,60000,7443}
items[14238]={"War Brais +1",1,0,0,20000,11569}
items[14239]={"Aristo. Slacks",1,0,0,43386,6638}
items[14240]={"Silk Slacks +1",1,0,0,80000,9202}
items[14242]={"Rusty Subligar",1,0,0,150,15}
items[14243]={"Iron Cuisses",1,0,0,5000,4140}
items[14244]={"Iron Cuisses +1",1,0,0,20000,5018}
items[14245]={"Steel Cuisses",1,0,0,10000,5865}
items[14246]={"Steel Cuisses +1",1,0,0,44407,6781}
items[14249]={"Opaline Hose",1,0,0,50000,3905}
items[14250]={"Ceremonial Hose",1,0,0,100000,3905}
items[14252]={"Thick Breeches +1",1,0,0,78745,12048}
items[14253]={"Arhats Hakama",1,0,0,10000,4300}
items[14254]={"Masters Sitabaki",1,0,0,7000,4930}
items[14255]={"Mst. Sitabaki +1",1,0,0,29000,6316}
items[14256]={"Arhats Hakama +1",1,0,0,70000,5375}
items[14259]={"Bastokan Subligar",1,0,0,2000,1457}
items[14260]={"Republic Subligar",1,0,0,14000,1649}
items[14261]={"Ryl.sqr. Brch. +1",1,0,0,20000,4800}
items[14262]={"Ryl.sqr. Brch. +2",1,0,0,39000,6562}
items[14263]={"I.m. Cuisses +1",1,0,0,17589,6290}
items[14264]={"I.m. Cuisses +2",1,0,0,49941,7626}
items[14265]={"San. Trousers",1,0,0,3000,1476}
items[14266]={"Kingdom Trousers",1,0,0,12000,1668}
items[14267]={"Bastokan Cuisses",1,0,0,8000,3002}
items[14268]={"Republic Cuisses",1,0,0,23000,4148}
items[14269]={"Win. Sitabaki",1,0,0,11000,1419}
items[14270]={"Fed. Sitabaki",1,0,0,20000,3050}
items[14271]={"Windurstian Brais",1,0,0,9000,3319}
items[14272]={"Federation Brais",1,0,0,22625,4148}
items[14273]={"Windurstian Slops",1,0,0,8000,425}
items[14274]={"Federation Slops",1,0,0,22000,479}
items[14275]={"C.c. Slacks +1",1,0,0,35500,4500}
items[14276]={"C.c. Slacks +2",1,0,0,80000,5625}
items[14277]={"T.m. Slops +1",1,0,0,69024,5440}
items[14278]={"T.m. Slops +2",1,0,0,138048,6800}
items[14279]={"Ogre Trousers +1",1,0,0,58988,6150}
items[14284]={"Northern Jerkin",1,0,0,14706,2250}
items[14285]={"Tundra Jerkin",1,0,0,14706,2250}
items[14288]={"Clowns Subligar",1,0,0,11798,1920}
items[14289]={"Cln. Subligar +1",1,0,0,52481,8541}
items[14290]={"Vagabonds Hose",1,0,0,8000,110}
items[14291]={"Nomads Hose",1,0,0,15000,1464}
items[14292]={"Fishermans Hose",1,0,0,8000,180}
items[14293]={"Anglers Hose",1,0,0,18000,525}
items[14294]={"Chocobo Hose",1,0,0,7000,934}
items[14295]={"Riders Hose",1,0,0,23000,1464}
items[14297]={"Field Hose",1,0,0,3801,3800}
items[14298]={"Worker Hose",1,0,0,38600,1464}
items[14299]={"Rst. Hakama",1,0,0,25000,12684}
items[14300]={"Rst. Hakama +1",1,0,0,500000,15855}
items[14301]={"Errant Slops",1,0,0,10000,3750}
items[14302]={"Mahatma Slops",1,0,0,150000,7029}
items[14305]={"Dragon Subligar",1,0,0,9400,2805}
items[14306]={"Drn. Subligar +1",1,0,0,380100,3476}
items[14307]={"Dusk Trousers +1",1,0,0,4000000,2812}
items[14310]={"Austere Slops",1,0,0,112000,4881}
items[14311]={"Penance Slops",1,0,0,31965,4881}
items[14312]={"Gem Cuisses",1,0,0,43786,7126}
items[14313]={"Gavial Cuisses +1",1,0,0,135556,2562}
items[14315]={"Shair Seraweels",1,0,0,57550,4500}
items[14316]={"Sheikh Seraweels",1,0,0,43190,7029}
items[14317]={"Barone Cosciales",1,0,101055,8000,6737}
items[14318]={"Conte Cosciales",1,0,0,500000,6833}
items[14319]={"Bison Kecks",1,0,0,20000,6247}
items[14320]={"Braves Kecks",1,0,0,42588,6931}
items[14321]={"Igqira Lappas",1,0,0,750000,6999}
items[14322]={"Genie Lappas",1,0,0,43786,7126}
items[14323]={"Noct Brais",1,0,0,6000,1350}
items[14324]={"Mist Slacks",1,0,0,13418,2460}
items[14325]={"Seers Slacks",1,0,0,8000,1373}
items[14326]={"Garish Slacks",1,0,0,10391,1905}
items[14327]={"Shade Tights",1,0,0,16000,3548}
items[14328]={"Seers Slacks +1",1,0,0,20000,1634}
items[14329]={"Eisendiechlings",1,0,0,7000,1400}
items[14330]={"Rubious Slacks",1,0,0,15971,2928}
items[14331]={"Shade Tights +1",1,0,0,57000,3833}
items[14332]={"Kampfdiechlings",1,0,0,15000,1455}
items[14333]={"Noct Brais +1",1,0,0,22000,1650}
items[14338]={"Bastokan Harness",1,0,0,2000,477}
items[14339]={"Republic Harness",1,0,0,9000,2478}
items[14340]={"Ryl.sqr. Chnml. +1",1,0,0,10824,5880}
items[14341]={"Ryl.sqr. Chnml. +2",1,0,0,20000,7350}
items[14342]={"I.m. Cuirass +1",1,0,0,18000,7905}
items[14343]={"I.m. Cuirass +2",1,0,0,80720,12326}
items[14344]={"San Dorian Vest",1,0,0,3000,2478}
items[14345]={"Kingdom Vest",1,0,0,8000,2478}
items[14346]={"Bas. Scale Mail",1,0,0,10000,3648}
items[14347]={"Rep. Scale Mail",1,0,0,30638,5617}
items[14348]={"San Dorian Tunic",1,0,0,9000,570}
items[14349]={"Kingdom Tunic",1,0,0,14000,622}
items[14350]={"Windurstian Gi",1,0,0,6000,1764}
items[14351]={"Federation Gi",1,0,0,17000,1918}
items[14352]={"Win. Doublet",1,0,0,11000,3427}
items[14353]={"Fed. Doublet",1,0,0,46000,7021}
items[14354]={"C.c. Cloak +1",1,0,0,24633,6000}
items[14355]={"C.c. Cloak +2",1,0,0,49266,10326}
items[14356]={"Irn.msk.gmbsn. +1",1,0,0,19000,5880}
items[14357]={"Irn.msk.gmbsn. +2",1,0,0,50000,8250}
items[14358]={"Ryl.sqr. Robe +1",1,0,0,20295,5760}
items[14359]={"Ryl.sqr. Robe +2",1,0,0,38000,6519}
items[14360]={"R.k. Cloak +1",1,0,0,56778,8670}
items[14361]={"R.k. Cloak +2",1,0,0,113556,12907}
items[14362]={"T.m. Coat +1",1,0,0,43418,6630}
items[14363]={"T.m. Coat +2",1,0,0,86836,10093}
items[14366]={"Ogre Jerkin +1",1,0,0,35393,5760}
items[14372]={"Cardinal Vest",1,0,0,29494,4800}
items[14373]={"Bachelor Vest",1,0,0,74110,12061}
items[14374]={"Field Tunica",1,0,0,17000,4465}
items[14375]={"Worker Tunica",1,0,0,100000,2478}
items[14376]={"Rasetsu Samue",1,0,0,20000,11896}
items[14377]={"Rasetsu Samue +1",1,0,0,600000,14870}
items[14380]={"Errant Hpl.",1,0,0,13751,13750}
items[14381]={"Mahatma Hpl.",1,0,0,1899900,15000}
items[14382]={"Plastron",1,0,0,100000,29400}
items[14383]={"Plastron +1",1,0,0,200000,19972}
items[14384]={"Opaline Dress",1,0,0,67000,10037}
items[14385]={"Ceremonial Dress",1,0,0,200000,6609}
items[14389]={"Dragon Harness",1,0,0,15000,8925}
items[14390]={"Dragon Harness +1",1,0,0,4000000,11156}
items[14391]={"Dusk Jerkin +1",1,0,0,4000000,6875}
items[14414]={"Shair Manteel",1,0,0,900000,18500}
items[14415]={"Sheikh Manteel",1,0,0,73096,11896}
items[14416]={"Barone Corazza",1,0,0,260000,33901}
items[14417]={"Conte Corazza",1,0,0,71062,11565}
items[14418]={"Bison Jacket",1,0,0,60000,8820}
items[14419]={"Braves Jacket",1,0,0,72082,11731}
items[14420]={"Igqira Weskit",1,0,0,13000,10072}
items[14421]={"Genie Weskit",1,0,0,8000000,12061}
items[14422]={"Noct Doublet",1,0,0,3000,1980}
items[14423]={"Mist Tunic",1,0,0,17509,3210}
items[14424]={"Seers Tunic",1,0,0,9000,2346}
items[14425]={"Garish Tunic",1,0,0,14482,2655}
items[14426]={"Shade Harness",1,0,0,19000,5255}
items[14427]={"Seers Tunic +1",1,0,0,16000,2593}
items[14431]={"Eisenbrust",1,0,0,10000,2500}
items[14432]={"Rubious Tunic",1,0,0,27033,4956}
items[14433]={"Shade Harness +1",1,0,0,65000,5583}
items[14434]={"Noct Doublet +1",1,0,0,20000,2280}
items[14435]={"Kampfbrust",1,0,0,22000,2522}
items[14436]={"Blessed Bliaut",1,0,0,132000,8760}
items[14437]={"Hachiman Domaru",1,0,0,18601,18600}
items[14438]={"Blessed Bliaut +1",1,0,0,264000,10837}
items[14439]={"Hmn. Domaru +1",1,0,0,4000000,14456}
items[14440]={"Chasuble",1,0,0,60000,7500}
items[14441]={"Chasuble +1",1,0,0,120000,14870}
items[14442]={"Yasha Samue +1",1,0,0,160000,11483}
items[14444]={"Alumine Haubert",1,0,0,30500,16200}
items[14445]={"Luisant Haubert",1,0,0,218000,16800}
items[14446]={"Traders Saio",1,0,0,10000,710}
items[14447]={"Barons Saio",1,0,0,40000,785}
items[14448]={"Unicorn Harness",1,0,0,300000,12226}
items[14449]={"Ucn. Harness +1",1,0,0,1500000,15282}
items[14490]={"Mana Tunic",1,0,0,2727,153}
items[14491]={"Mana Cloak",1,0,0,10778,1976}
items[14492]={"High Mana Cloak",1,0,0,54100,8261}
items[14493]={"Healing Vest",1,0,0,11455,2100}
items[14494]={"Healing Mail",1,0,0,71062,11565}
items[14495]={"Healing Harness",1,0,0,5072,570}
items[14496]={"Healing Jstcorps",1,0,0,30648,4680}
items[14497]={"High Heal. Harness",1,0,0,8129,1980}
items[14498]={"Crow Jupon",1,0,0,19000,3080}
items[14499]={"Raven Jupon",1,0,0,60000,8261}
items[14524]={"Sipahi Jawshan",1,0,0,104900,9748}
items[14526]={"Jaridah Peti",1,0,0,46000,5912}
items[14528]={"Abtal Jawshan",1,0,0,1100000,9748}
items[14529]={"Akinji Peti",1,0,0,440000,9087}
items[14531]={"Bannaret Mail",1,0,0,25463,3965}
items[14537]={"Hydra Mail",1,0,0,1500000,11896}
items[14538]={"Hydra Mail +1",1,0,0,4500000,14870}
items[14539]={"Kyudogi",1,0,0,79542,12945}
items[14540]={"Kyudogi +1",1,0,0,159084,16181}
items[14541]={"Taikyoku Kenpogi",1,0,0,5561,312}
items[14542]={"Silken Coat",1,0,0,50000,4228}
items[14543]={"Magi Coat",1,0,0,57348,8757}
items[14544]={"Corselet",1,0,0,82952,13500}
items[14545]={"Corselet +1",1,0,0,165904,14663}
items[14566]={"Khimaira Jacket",1,0,0,56450,9187}
items[14567]={"Stout Jacket",1,0,0,72082,11731}
items[14571]={"Tabin Jupon",1,0,0,31000,5590}
items[14572]={"Tabin Jupon +1",1,0,0,420000,6987}
items[14592]={"Reflex Ring +1",1,0,0,15000,461}
items[14593]={"Courage Ring +1",1,0,0,24000,450}
items[14594]={"Kldg. Ring +1",1,0,0,25000,461}
items[14595]={"Balance Ring +1",1,0,0,16000,461}
items[14596]={"Trq. Ring +1",1,0,0,20000,461}
items[14597]={"Stamina Ring +1",1,0,0,18000,461}
items[14598]={"Energy Ring +1",1,0,0,25000,423}
items[14599]={"Hope Ring +1",1,0,0,20000,450}
items[14600]={"Alacrity Ring +1",1,0,0,55000,2241}
items[14601]={"Puissance Ring +1",1,0,0,49000,2250}
items[14602]={"Wisdom Ring +1",1,0,0,40000,2250}
items[14603]={"Deft Ring +1",1,0,0,50000,2250}
items[14604]={"Solace Ring +1",1,0,0,38000,2182}
items[14605]={"Verve Ring +1",1,0,0,50000,2250}
items[14606]={"Aura Ring +1",1,0,0,19090,2766}
items[14607]={"Loyalty Ring +1",1,0,0,42000,2241}
items[14608]={"Celerity Ring +1",1,0,0,200000,4150}
items[14609]={"Victory Ring +1",1,0,0,200000,4381}
items[14610]={"Genius Ring +1",1,0,0,200000,4260}
items[14611]={"Grace Ring +1",1,0,0,100000,4150}
items[14612]={"Serenity Ring +1",1,0,0,130000,4156}
items[14613]={"Vigor Ring +1",1,0,0,200000,4150}
items[14614]={"Mystic Ring +1",1,0,0,43484,4150}
items[14615]={"Allure Ring +1",1,0,0,140000,4238}
items[14616]={"Triton Ring",1,0,0,205556,31450}
items[14617]={"Nimble Ring +1",1,0,0,1200000,5533}
items[14618]={"Triumph Ring +1",1,0,0,1560000,11592}
items[14619]={"Omn. Ring +1",1,0,0,880000,5533}
items[14620]={"Adroit Ring +1",1,0,0,1510000,5533}
items[14621]={"Cmn. Ring +1",1,0,0,1400000,5533}
items[14622]={"Robust Ring +1",1,0,0,54404,5533}
items[14623]={"Hades Ring +1",1,0,0,54404,5533}
items[14624]={"Heavens Ring +1",1,0,0,1380000,5533}
items[14627]={"Dragon Ring +1",1,0,0,47006,5611}
items[14630]={"Flame Ring",1,0,0,180000,33800}
items[14632]={"Aqua Ring",1,0,0,185000,33800}
items[14634]={"Soil Ring",1,0,0,190000,33800}
items[14636]={"Breeze Ring",1,0,0,185000,33800}
items[14638]={"Thunder Ring",1,0,0,135000,4550}
items[14640]={"Snow Ring",1,0,0,129000,33800}
items[14642]={"Light Ring",1,0,0,205000,32786}
items[14644]={"Dark Ring",1,0,0,100000,33800}
items[14654]={"Poisona Ring",1,0,0,35279,3965}
items[14656]={"Poseidons Ring",1,0,0,299314,45795}
items[14688]={"Reflex Earring +1",1,0,0,7190,505}
items[14689]={"Crg. Earring +1",1,0,0,7190,505}
items[14690]={"Kldg. Earring +1",1,0,0,7190,505}
items[14691]={"Blc. Earring +1",1,0,0,6000,505}
items[14692]={"Trq. Earring +1",1,0,0,7190,505}
items[14693]={"Stm. Earring +1",1,0,0,7190,505}
items[14694]={"Energy Earring +1",1,0,0,19000,219}
items[14695]={"Hope Earring +1",1,0,0,20000,233}
items[14697]={"Puis. Earring +1",1,0,0,13670,1566}
items[14698]={"Wisdom Earring +1",1,0,0,13670,1566}
items[14699]={"Deft Earring +1",1,0,0,13670,1566}
items[14700]={"Solace Earring +1",1,0,0,13670,1566}
items[14701]={"Verve Earring +1",1,0,0,40000,1566}
items[14702]={"Aura Earring +1",1,0,0,15272,1845}
items[14703]={"Lyt. Earring +1",1,0,0,13670,1566}
items[14704]={"Cel. Earring +1",1,0,0,16266,2476}
items[14705]={"Victory Earring +1",1,0,0,16266,2476}
items[14706]={"Genius Earring +1",1,0,0,16266,2476}
items[14707]={"Grace Earring +1",1,0,0,16266,2476}
items[14708]={"Ser. Earring +1",1,0,0,16266,2476}
items[14709]={"Vigor Earring +1",1,0,0,16266,2476}
items[14710]={"Mana Earring +1",1,0,0,75000,2476}
items[14711]={"Allure Earring +1",1,0,0,16266,2476}
items[14712]={"Nimble Earring +1",1,0,0,35412,3386}
items[14713]={"Tmph. Earring +1",1,0,0,1082353,6111}
items[14714]={"Omn. Earring +1",1,0,0,1250000,3386}
items[14715]={"Adroit Earring +1",1,0,0,1200000,5796}
items[14716]={"Cmn. Earring +1",1,0,0,1100000,6111}
items[14717]={"Robust Earring +1",1,0,0,1150000,3386}
items[14718]={"Hades Earring +1",1,0,0,1200000,3386}
items[14719]={"Hvn. Earring +1",1,0,0,35412,3386}
items[14720]={"Morion Earring",1,0,0,10000,1500}
items[14721]={"Morion Earring +1",1,0,0,450000,1800}
items[14722]={"Pigeon Earring",1,0,0,48000,5760}
items[14723]={"Pigeon Earring +1",1,0,0,200000,1943}
items[14725]={"Melody Earring",1,0,0,50000,5250}
items[14726]={"Melody Earring +1",1,0,0,300000,6000}
items[14727]={"Phantom Earring",1,0,0,25000,6650}
items[14728]={"Phtm. Earring +1",1,0,0,600000,8312}
items[14790]={"Reraise Earring",1,0,0,11410,2064}
items[14817]={"Field Gloves",1,0,0,4000,760}
items[14818]={"Worker Gloves",1,0,0,17000,1026}
items[14819]={"Rasetsu Tekko",1,0,0,30000,15000}
items[14820]={"Rasetsu Tekko +1",1,0,0,585000,18750}
items[14823]={"Dragon Mittens",1,0,0,24000,2677}
items[14824]={"Dragon Mittens +1",1,0,0,600000,3343}
items[14825]={"Dusk Gloves +1",1,0,0,6000000,3375}
items[14826]={"Austere Cuffs",1,0,0,140000,3422}
items[14827]={"Penance Cuffs",1,0,0,1000000,3422}
items[14828]={"Gem Gauntlets",1,0,0,30698,4996}
items[14829]={"Gavial Fng.gnt. +1",1,0,0,200000,6160}
items[14846]={"Shair Gages",1,0,0,13800,7000}
items[14847]={"Sheikh Gages",1,0,0,750000,4928}
items[14848]={"Barone Manopolas",1,0,0,74516,12127}
items[14849]={"Conte Manopolas",1,0,0,29439,4791}
items[14850]={"Bison Wristbands",1,0,0,12000,4042}
items[14851]={"Brv. Wristbands",1,0,0,100000,4859}
items[14852]={"Igqira Manillas",1,0,0,28000,7254}
items[14853]={"Genie Manillas",1,0,0,207000,4996}
items[14854]={"Noct Gloves",1,0,0,2000,1365}
items[14855]={"Mist Mitts",1,0,0,7609,1395}
items[14856]={"Seers Mitts",1,0,0,3600,973}
items[14857]={"Garish Mitts",1,0,0,4582,840}
items[14858]={"Shade Mittens",1,0,181905,19336,3011}
items[14859]={"Seers Mitts +1",1,0,0,25500,1259}
items[14860]={"Eisenhentzes",1,0,0,7733,1700}
items[14861]={"Rubious Mitts",1,0,0,11198,2053}
items[14862]={"Shade Mittens +1",1,0,0,70000,2138}
items[14863]={"Kampfhentzes",1,0,0,18000,1845}
items[14864]={"Palmers Bangles",1,0,0,20109,4898}
items[14865]={"Noct Gloves +1",1,0,0,19000,1665}
items[14875]={"Blessed Mitts",1,0,0,7000,3360}
items[14876]={"Hachiman Kote",1,0,0,19000,13200}
items[14877]={"Blessed Mitts +1",1,0,0,31706,5160}
items[14878]={"Hachiman Kote +1",1,0,0,349000,16830}
items[14879]={"Lords Gauntlets",1,0,0,55000,8400}
items[14880]={"Wise Gloves",1,0,0,18000,1125}
items[14881]={"Wise Gloves +1",1,0,0,37851,6160}
items[14882]={"Yasha Tekko +1",1,0,0,100000,11483}
items[14883]={"Kings Gauntlets",1,0,0,29439,4791}
items[14907]={"Crow Bracers",1,0,0,9000,1820}
items[14908]={"Raven Bracers",1,0,0,60000,3422}
items[14932]={"Sipahi Dastanas",1,0,0,70000,2910}
items[14934]={"Jaridah Bazubands",1,0,0,59250,1918}
items[14938]={"Abtal Dastanas",1,0,0,26444,4038}
items[14939]={"Akinji Bazubands",1,0,0,221000,3764}
items[14941]={"Marid Mittens",1,0,0,4876,746}
items[14942]={"Marid Mittens +1",1,0,0,36346,5561}
items[14949]={"Hydra Fng. Gnt.",1,0,0,650000,2040}
items[14950]={"Hydra Fng. Gnt. +1",1,0,0,2000000,6160}
items[14955]={"Silken Cuffs",1,0,0,23752,3627}
items[14956]={"Magi Cuffs",1,0,0,23752,3627}
items[14957]={"Aiming Gloves",1,0,0,11198,2053}
items[14981]={"Khimaira Wrist.",1,0,0,26342,4287}
items[14982]={"Stout Wristbands",1,0,0,29857,4859}
items[14987]={"Thunder Mittens",1,0,0,39950,2880}
items[14988]={"Stone Bangles",1,0,0,30000,3217}
items[14989]={"Aero Mufflers",1,0,0,12501,3045}
items[14990]={"Blizzard Gloves",1,0,0,55000,3760}
items[14991]={"Fire Bracers",1,0,0,30000,3600}
items[14992]={"Water Mitts",1,0,0,18861,2880}
items[14993]={"Tabin Bracers",1,0,0,10000,4397}
items[14994]={"Tabin Bracers +1",1,0,0,125001,5496}
items[15053]={"Combat Mittens",1,0,0,9818,1800}
items[15055]={"Finesse Gloves",1,0,0,35131,5375}
items[15058]={"Combat Mittens +1",1,0,0,19636,2140}
items[15059]={"Finesse Gloves +1",1,0,0,70262,3104}
items[15071]={"Spartan Hoplon",1,0,0,10806,1650}
items[15153]={"Shair Turban",1,0,0,130000,4537}
items[15154]={"Sheikh Turban",1,0,0,25820,4202}
items[15155]={"Barone Zucchetto",1,0,0,49000,25112}
items[15156]={"Conte Zucchetto",1,0,0,25101,4085}
items[15157]={"Bison Warbonnet",1,0,0,170000,6247}
items[15158]={"Brv. Warbonnet",1,0,0,1000000,4144}
items[15159]={"Igqira Tiara",1,0,0,15000,7943}
items[15160]={"Genie Tiara",1,0,0,170000,4261}
items[15161]={"Noct Beret",1,0,0,3000,750}
items[15162]={"Mist Crown",1,0,0,3273,600}
items[15163]={"Seers Crown",1,0,0,1500,343}
items[15164]={"Garish Crown",1,0,0,2618,480}
items[15165]={"Shade Tiara",1,0,0,10500,1956}
items[15166]={"Seers Crown +1",1,0,0,12000,629}
items[15167]={"Eisenschaller",1,0,0,8000,2500}
items[15168]={"Rubious Crown",1,0,0,9551,1751}
items[15169]={"Shade Tiara +1",1,0,0,40000,1823}
items[15170]={"Blink Band",1,0,0,31500,1407}
items[15171]={"Kampfschaller",1,0,0,18000,2600}
items[15172]={"Noct Beret +1",1,0,0,20000,1050}
items[15187]={"Hmn. Jinpachi +1",1,0,0,84000,5106}
items[15188]={"Hachiman Jinpachi",1,0,0,42000,11400}
items[15189]={"Lords Armet",1,0,0,50000,9000}
items[15190]={"Wise Cap",1,0,0,19000,4202}
items[15191]={"Wise Cap +1",1,0,0,38000,5252}
items[15192]={"Yasha Jinpachi +1",1,0,0,10000000,5180}
items[15193]={"Kings Armet",1,0,0,25101,4085}
items[15200]={"Orc Helm",1,0,0,0,0}
items[15201]={"Quadav Barbut",1,0,0,0,0}
items[15202]={"Yagudo Headgear",1,0,0,0,0}
items[15203]={"Goblin Coif",1,0,0,0,0}
items[15205]={"Alumine Salade",1,0,0,8000,7500}
items[15206]={"Luisant Salade",1,0,0,79000,2626}
items[15207]={"Traders Chapeau",1,0,0,8000,548}
items[15208]={"Barons Chapeau",1,0,0,27000,628}
items[15209]={"Unicorn Cap",1,0,0,400000,4319}
items[15210]={"Unicorn Cap +1",1,0,0,1500000,5398}
items[15211]={"Reraise Hairpin",1,0,0,13400,5035}
items[15242]={"Crow Beret",1,0,0,9250,2100}
items[15243]={"Raven Beret",1,0,0,50000,2918}
items[15268]={"Eld. Bone Hairpin",1,0,0,9000,123}
items[15269]={"Eld. Horn Hairpin",1,0,0,16000,1005}
items[15288]={"Pellet Belt",1,0,0,30000,64}
items[15289]={"Bolt Belt",1,0,0,11086,622}
items[15290]={"Haste Belt",1,0,0,7903,1925}
items[15303]={"Shair Crackows",1,0,0,47000,21125}
items[15304]={"Sheikh Crackows",1,0,0,29119,4739}
items[15305]={"Barone Gambieras",1,0,630255,210000,42017}
items[15306]={"Conte Gambieras",1,0,0,28308,4607}
items[15307]={"Bison Gamashes",1,0,0,28714,4673}
items[15308]={"Braves Gamashes",1,0,0,28714,4673}
items[15309]={"Igqira Huaraches",1,0,0,240000,5890}
items[15310]={"Genie Huaraches",1,0,0,29525,4805}
items[15311]={"Noct Gaiters",1,0,0,9000,1920}
items[15312]={"Mist Pumps",1,0,0,7118,1305}
items[15313]={"Seers Pumps",1,0,0,7000,1574}
items[15314]={"Garish Pumps",1,0,0,50000,1245}
items[15315]={"Shade Leggings",1,0,0,25000,3797}
items[15316]={"Seers Pumps +1",1,0,0,15000,1860}
items[15317]={"Eisenschuhs",1,0,0,5000,2900}
items[15318]={"Rubious Pumps",1,0,0,10767,1974}
items[15319]={"Shade Leggings +1",1,0,0,100000,2056}
items[15320]={"Powder Boots",1,0,0,16800,2208}
items[15321]={"Kampfschuhs",1,0,0,23000,3075}
items[15329]={"Blessed Pumps",1,0,0,7000,3000}
items[15330]={"Hmn. Sune-ate",1,0,0,22000,11400}
items[15331]={"Blessed Pumps +1",1,0,0,1200000,3750}
items[15332]={"Hmn. Sune-ate +1",1,0,0,4000000,5758}
items[15333]={"Lords Sabatons",1,0,0,40000,6600}
items[15334]={"Wise Pigaches",1,0,0,6000,2500}
items[15335]={"Wise Pigaches +1",1,0,0,19202,3125}
items[15336]={"Ysh. Sune-ate +1",1,0,0,88000,5841}
items[15337]={"Kings Sabatons",1,0,0,28308,4607}
items[15339]={"Black Sollerets",1,0,0,20000,9065}
items[15340]={"Onyx Sollerets",1,0,0,2400000,4673}
items[15341]={"Alumine Sollerets",1,0,0,15000,5340}
items[15342]={"Luisant Sollerets",1,0,0,60000,5940}
items[15343]={"Traders Pigaches",1,0,0,18000,337}
items[15344]={"Barons Pigaches",1,0,0,8451,1316}
items[15345]={"Unicorn Leggings",1,0,0,700000,5200}
items[15346]={"Ucn. Leggings +1",1,0,0,2500000,6087}
items[15391]={"Blessed Trousers",1,0,0,19000,7200}
items[15392]={"Hachiman Hakama",1,0,0,24000,6833}
items[15393]={"Bls. Trousers +1",1,0,0,55301,9000}
items[15394]={"Hmn. Hakama +1",1,0,0,500000,8541}
items[15395]={"Lords Cuisses",1,0,0,30000,8640}
items[15396]={"Wise Braconi",1,0,0,15000,1875}
items[15397]={"Wise Braconi +1",1,0,0,30000,2343}
items[15398]={"Yasha Hakama +1",1,0,0,42336,6890}
items[15399]={"Kings Cuisses",1,0,0,41986,6833}
items[15400]={"Black Cuisses",1,0,0,15000,5635}
items[15401]={"Onyx Cuisses",1,0,0,42588,6931}
items[15402]={"Alumine Brayettes",1,0,0,35250,6540}
items[15403]={"Luisant Brayettes",1,0,0,197000,4393}
items[15404]={"Traders Slops",1,0,0,4000,667}
items[15405]={"Barons Slops",1,0,0,25000,767}
items[15406]={"Unicorn Subligar",1,0,0,400000,7224}
items[15407]={"Ucn. Subligar +1",1,0,0,1500000,9030}
items[15453]={"Lugworm Belt",1,0,0,7628,428}
items[15454]={"Little Worm Belt",1,0,0,7628,428}
items[15459]={"Sagac. Gold Obi",1,0,0,11193,2052}
items[15460]={"Deduct. Gold Obi",1,0,0,12022,2204}
items[15461]={"Enthrall. Gold Obi",1,0,0,12022,2204}
items[15462]={"Sagac. Broc. Obi",1,0,0,17418,2665}
items[15485]={"Talisman Cape",1,0,0,25000,519}
items[15486]={"Breath Mantle",1,0,0,20000,607}
items[15487]={"High Brth. Mantle",1,0,0,15500,933}
items[15526]={"Regen Collar",1,0,0,1141,64}
items[15539]={"Orochi Nodowa",1,0,0,880000,1918}
items[15540]={"Orochi Nodowa +1",1,0,0,1760000,5497}
items[15558]={"Mighty Ring",1,0,0,11000,264}
items[15559]={"Vision Ring",1,0,0,10000,264}
items[15578]={"Crow Hose",1,0,0,9000,2870}
items[15579]={"Raven Hose",1,0,0,180000,4881}
items[15603]={"Sipahi Zerehs",1,0,0,280000,5760}
items[15605]={"Jaridah Salvars",1,0,0,75000,1520}
items[15607]={"Abtal Zerehs",1,0,0,37721,5760}
items[15608]={"Akinji Salvars",1,0,0,480000,5369}
items[15610]={"Sturdy Trousers",1,0,0,2460,138}
items[15611]={"Sturdy Slacks",1,0,0,3297,185}
items[15615]={"Hydra Cuisses",1,0,0,800000,7029}
items[15616]={"Hydra Cuisses +1",1,0,0,2500000,8786}
items[15618]={"Vendors Slops",1,0,0,19000,2400}
items[15619]={"Princes Slops",1,0,0,120000,6931}
items[15620]={"Silken Slops",1,0,0,25540,3900}
items[15621]={"Magi Slops",1,0,0,33883,5174}
items[15645]={"Khimaira Kecks",1,0,0,39891,6492}
items[15646]={"Stout Kecks",1,0,0,42588,6931}
items[15650]={"Shock Subligar",1,0,0,30000,4393}
items[15651]={"Ice Trousers",1,0,0,21677,5280}
items[15652]={"Blaze Hose",1,0,0,20322,4950}
items[15653]={"Tabin Hose",1,0,0,24575,3760}
items[15654]={"Tabin Hose +1",1,0,0,49150,3877}
items[15663]={"Crow Gaiters",1,0,0,7000,3850}
items[15664]={"Raven Gaiters",1,0,0,200000,3291}
items[15687]={"Sipahi Boots",1,0,0,52718,8050}
items[15689]={"Jaridah Nails",1,0,0,150000,3620}
items[15693]={"Abtal Boots",1,0,0,25429,3883}
items[15694]={"Akinji Nails",1,0,0,23707,3620}
items[15696]={"Marid Leggings",1,0,0,5621,860}
items[15697]={"Marid Leggings +1",1,0,0,34948,5347}
items[15703]={"Hydra Greaves",1,0,0,700000,4739}
items[15704]={"Hydra Greaves +1",1,0,0,2000000,5923}
items[15706]={"Silken Pigaches",1,0,0,22842,3488}
items[15707]={"Magi Pigaches",1,0,0,22842,3488}
items[15708]={"Earth Greaves",1,0,0,41830,6400}
items[15731]={"Khimaira Gamash.",1,0,0,38693,6297}
items[15732]={"Stout Gamashes",1,0,0,28714,4673}
items[15738]={"Tabin Boots",1,0,0,15500,3375}
items[15739]={"Tabin Boots +1",1,0,0,170000,3487}
items[15771]={"Shining Ring",1,0,0,26827,4366}
items[15772]={"Scintillant Ring",1,0,0,26827,4366}
items[15780]={"Cerberus Ring",1,0,0,23890,3888}
items[15781]={"Cerberus Ring +1",1,0,0,47780,5765}
items[15782]={"Manashell Ring",1,0,0,988,111}
items[15783]={"Armored Ring",1,0,0,7652,860}
items[15788]={"Marid Ring",1,0,0,4000,1209}
items[15789]={"Marid Ring +1",1,0,0,35000,1545}
items[15801]={"Tigereye Ring",1,0,0,612,611}
items[15802]={"Feral Ring",1,0,0,20000,1042}
items[15803]={"Crimson Ring",1,0,0,60000,1400}
items[15804]={"Harmonius Ring",1,0,0,27202,4427}
items[15805]={"Star Ring",1,0,0,2900000,1400}
items[15806]={"Celestial Ring",1,0,0,27202,4427}
items[15811]={"Wivre Ring",1,0,0,4000,1000}
items[15812]={"Wivre Ring +1",1,0,0,60000,4688}
items[15813]={"Trumpet Ring",1,0,0,21709,3315}
items[15814]={"Nereid Ring",1,0,0,31500,4810}
items[15815]={"Ladybug Ring",1,0,0,1405,215}
items[15816]={"Ladybug Ring +1",1,0,0,2810,268}
items[15836]={"Smilodon Ring",1,0,0,3376,619}
items[15837]={"Smilodon Ring +1",1,0,0,6752,792}
items[15838]={"Protect Ring",1,0,0,3764,690}
items[15849]={"Krousis Ring",1,0,0,35948,5500}
items[15855]={"Krousis Ring +1",1,0,0,71896,6000}
items[15861]={"Deduct. Broc. Obi",1,0,0,26693,4084}
items[15862]={"Enthrall. Broc. Obi",1,0,0,17418,2665}
items[15863]={"Samsonian Belt",1,0,0,6647,747}
items[15864]={"Tough Belt",1,0,0,6647,747}
items[15865]={"Runners Belt",1,0,0,6647,747}
items[15866]={"Acrobats Belt",1,0,0,6647,747}
items[15867]={"Sultans Belt",1,0,0,40000,4500}
items[15868]={"Czars Belt",1,0,0,29412,4500}
items[15869]={"Pendragons Belt",1,0,0,29412,4500}
items[15870]={"Maharajas Belt",1,0,0,29412,4500}
items[15881]={"Talisman Obi",1,0,0,11000,225}
items[15889]={"Augmenting Belt",1,0,0,1533,86}
items[15890]={"Marid Belt",1,0,0,30000,6534}
items[15891]={"Al Zahbi Sash",1,0,0,200000,3724}
items[15892]={"Moon Sash",1,0,0,28284,4603}
items[15893]={"Marid Belt +1",1,0,0,60000,5753}
items[15905]={"Mohbwa Sash",1,0,0,3700,260}
items[15906]={"Mohbwa Sash +1",1,0,0,29950,307}
items[15907]={"Qiqirn Sash",1,0,0,5000,1918}
items[15908]={"Qiqirn Sash +1",1,0,0,180000,2130}
items[15913]={"Peiste Belt",1,0,0,11984,1830}
items[15914]={"Peiste Belt +1",1,0,0,31310,4781}
items[15933]={"Stirge Belt",1,0,0,11051,620}
items[15939]={"Griot Belt",1,0,0,10025,1561}
items[15947]={"Griot Belt +1",1,0,0,20050,1786}
items[15991]={"Star Earring",1,0,0,47386,7250}
items[15992]={"Celestial Earring",1,0,0,17706,2709}
items[15993]={"Crimson Earring",1,0,0,40000,7250}
items[15994]={"Harmonius Earring",1,0,0,2400000,2709}
items[15996]={"Ladybug Earring",1,0,0,6059,927}
items[15997]={"L.bug Earring +1",1,0,0,21471,3285}
items[16009]={"Pennon Earring",1,0,0,6098,933}
items[16010]={"Pennon Earring +1",1,0,0,20144,3082}
items[16061]={"Sipahi Turban",1,0,0,35000,3332}
items[16063]={"Jaridah Khud",1,0,0,80000,1536}
items[16067]={"Abtal Turban",1,0,0,590000,3443}
items[16068]={"Akinji Khud",1,0,0,300000,3210}
items[16073]={"Hydra Mask",1,0,0,700000,4202}
items[16074]={"Hydra Mask +1",1,0,0,2000000,1313}
items[16078]={"Blissful Chapeau",1,0,0,4264,664}
items[16079]={"Silken Hat",1,0,0,26588,4060}
items[16080]={"Magi Hat",1,0,0,20255,3093}
items[16104]={"Khimaira Bonnet",1,0,0,200000,6492}
items[16105]={"Stout Bonnet",1,0,0,25463,4144}
items[16110]={"Plain Cap",1,0,0,1400,1}
items[16111]={"Tabin Beret",1,0,0,24797,3794}
items[16112]={"Tabin Beret +1",1,0,0,49594,4742}
items[16121]={"Mamool Ja Helm",1,0,0,90290,1366}
items[16122]={"Troll Coif",1,0,0,190000,2130}
items[16123]={"Lamia Garland",1,0,0,110000,2862}
items[16124]={"Qiqirn Hood",1,0,0,40000,3200}
items[16128]={"Wivre Hairpin",1,0,0,5314,813}
items[16129]={"Wivre Hairpin +1",1,0,0,10628,1016}
items[16130]={"Wivre Mask",1,0,0,32000,3794}
items[16131]={"Wivre Mask +1",1,0,0,400000,4742}
items[16132]={"Dandy Spectacles",1,0,0,136,25}
items[16133]={"Fancy Spectacles",1,0,0,136,25}
items[16161]={"Januwiyah",1,0,0,10000,2108}
items[16162]={"Tariqah",1,0,0,55000,1802}
items[16163]={"Januwiyah +1",1,0,0,1000000,2151}
items[16164]={"Tariqah +1",1,0,0,500000,1841}
items[16166]={"Januwiyah -1",1,0,0,7000,2130}
items[16167]={"Tariqah -1",1,0,0,3000,1822}
items[16170]={"Wivre Shield",1,0,0,180000,8250}
items[16171]={"Wivre Shield +1",1,0,0,360000,5281}
items[16211]={"Marid Mantle",1,0,0,10000,2066}
items[16212]={"Cerberus Mantle",1,0,0,1520000,7475}
items[16213]={"Lamia Mantle",1,0,0,4000,1258}
items[16214]={"Lamia Mantle +1",1,0,0,30000,1459}
items[16215]={"Marid Mantle +1",1,0,0,20000,2582}
items[16216]={"Cerb. Mantle +1",1,0,0,3040000,8050}
items[16223]={"Orange Tank",1,0,0,3725,209}
items[16224]={"Apple Tank",1,0,0,4616,259}
items[16225]={"Pear Tank",1,0,0,5507,309}
items[16226]={"Pamama Tank",1,0,0,6220,349}
items[16227]={"Persikos Tank",1,0,0,6755,379}
items[16231]={"Smilodon Mantle",1,0,0,8660,1325}
items[16232]={"Smilod. Mantle +1",1,0,0,17320,1987}
items[16233]={"Peiste Mantle",1,0,0,50838,7763}
items[16234]={"Peiste Mantle +1",1,0,0,101676,1825}
items[16235]={"Lynx Mantle",1,0,0,9678,1575}
items[16236]={"Lynx Mantle +1",1,0,0,70737,11512}
items[16249]={"Elixir Tank",1,0,0,124765,7000}
items[16257]={"Ghost Cape",1,0,0,16398,920}
items[16261]={"Mohbwa Scarf",1,0,0,9000,607}
items[16262]={"Mohbwa Scarf +1",1,0,0,65000,722}
items[16263]={"Beak Necklace",1,0,0,5000,3500}
items[16264]={"Beak Necklace +1",1,0,0,123000,3516}
items[16265]={"Wivre Gorget",1,0,0,9000,731}
items[16266]={"Wivre Gorget +1",1,0,0,200000,967}
items[16281]={"Buffoons Collar",1,0,0,46377,2602}
items[16282]={"Bfn. Collar +1",1,0,0,92754,2929}
items[16301]={"Focus Collar",1,0,0,5063,569}
items[16304]={"Focus Collar +1",1,0,0,10126,650}
items[16365]={"Argent Hose",1,0,0,29765,7250}
items[16366]={"Platino Hose",1,0,0,31559,7687}
items[16373]={"Kyoshu Sitabaki",1,0,0,27688,4228}
items[16377]={"Kyo. Sitabaki +1",1,0,0,55376,0}
items[16385]={"Cesti",1,0,144,144,24}
items[16386]={"Lizard Cesti",1,0,0,4000,252}
items[16387]={"Poison Cesti",1,0,0,4000,992}
items[16388]={"Himantes",1,0,0,7000,1140}
items[16389]={"Coeurl Cesti",1,0,0,7000,1980}
items[16390]={"Bronze Knuckles",1,0,244,244,61}
items[16391]={"Brass Knuckles",1,0,900,900,180}
items[16392]={"Metal Knuckles",1,0,5188,5188,873}
items[16393]={"Mythril Knuckles",1,0,0,14000,2296}
items[16394]={"Dst. Knuckles",1,0,0,25508,3895}
items[16395]={"Diamond Knuckles",1,0,0,90000,5637}
items[16396]={"Koenigs Knuckles",1,0,0,27411,4461}
items[16397]={"Behemoth Cesti",1,0,0,25580,4163}
items[16398]={"Burning Cesti",1,0,0,2111,333}
items[16399]={"Katars",1,0,15488,6000,1936}
items[16400]={"Darksteel Katars",1,0,67760,10000,4840}
items[16401]={"Jamadhars",1,0,114070,34000,3628}
items[16403]={"Poison Katars",1,0,0,23000,2464}
items[16404]={"Venom Katars",1,0,0,35229,5390}
items[16405]={"Cat Baghnakhs",1,0,116,116,29}
items[16406]={"Baghnakhs",1,0,31795,7000,1440}
items[16407]={"Brass Baghnakhs",1,0,1690,1690,338}
items[16410]={"Psn. Baghnakhs",1,0,0,15000,2101}
items[16411]={"Claws",1,0,12768,6000,1824}
items[16412]={"Mythril Claws",1,0,29760,3900,2976}
items[16413]={"Darksteel Claws",1,0,0,7000,4320}
items[16414]={"Cermet Claws",1,0,0,17000,5280}
items[16416]={"Dragon Claws",1,0,0,25046,3832}
items[16417]={"Poison Claws",1,0,0,17000,2400}
items[16418]={"Venom Claws",1,0,0,20000,3390}
items[16419]={"Patas",1,0,45760,22000,4160}
items[16420]={"Bone Patas",1,0,0,7000,1230}
items[16421]={"Gold Patas",1,0,0,28000,6370}
items[16422]={"Tigerfangs",1,0,0,7500,3625}
items[16423]={"Manoples",1,0,0,63504,10335}
items[16425]={"Venom Claws +1",1,0,0,40000,4237}
items[16429]={"Slc. Baghnakhs",1,0,0,5100,825}
items[16430]={"Acid Claws",1,0,0,20000,2976}
items[16431]={"Stun Claws",1,0,0,25000,6480}
items[16432]={"Stun Jamadhars",1,0,0,47000,5793}
items[16433]={"Lgn. Knuckles",1,0,0,1000,212}
items[16437]={"Metal Knuckles +1",1,0,0,20000,873}
items[16438]={"Slc. Baghnakhs +1",1,0,0,6900,1056}
items[16439]={"Poison Claws +1",1,0,0,23000,2400}
items[16440]={"Brz. Knuckles +1",1,0,0,6000,77}
items[16441]={"Brs. Baghnakhs +1",1,0,0,2287,344}
items[16442]={"Fsd. Baghnakhs",1,0,0,4000,249}
items[16443]={"Fruit Punches",1,1,0,10000,12}
items[16444]={"Baghnakhs +1",1,0,0,9471,1800}
items[16445]={"Claws +1",1,0,0,27000,2248}
items[16446]={"Mtl. Knuckles +1",1,0,0,40000,2825}
items[16447]={"Rusty Dagger",1,0,0,1000,12}
items[16448]={"Bronze Dagger",1,0,156,156,39}
items[16449]={"Brass Dagger",1,0,930,930,186}
items[16450]={"Dagger",1,0,2030,2030,406}
items[16451]={"Mythril Dagger",1,0,8586,1432,1431}
items[16452]={"Misericorde",1,0,0,17000,4637}
items[16453]={"Orichalcum Dagger",1,0,0,136410,22200}
items[16454]={"Blind Dagger",1,0,0,2100,100}
items[16455]={"Baselard",1,0,4788,4788,798}
items[16456]={"Mythril Baselard",1,0,0,12000,1976}
items[16457]={"Dst. Baselard",1,0,0,12000,5200}
items[16458]={"Poison Baselard",1,0,0,12000,1106}
items[16459]={"Acid Baselard",1,0,0,20000,3720}
items[16460]={"Kris",1,0,12096,11097,1728}
items[16461]={"Adaman Kris",1,0,0,55301,9000}
items[16463]={"Cmb.cst. Dagger",1,0,0,13302,3240}
items[16465]={"Bronze Knife",1,0,164,164,41}
items[16466]={"Knife",1,0,2425,2425,485}
items[16467]={"Mythril Knife",1,0,14560,6000,2080}
items[16468]={"Darksteel Knife",1,0,0,10000,4810}
items[16469]={"Cermet Knife",1,0,0,10000,5850}
items[16470]={"Gully",1,0,0,22000,2890}
items[16471]={"Blind Knife",1,0,0,1500,135}
items[16472]={"Poison Knife",1,0,0,5000,1226}
items[16473]={"Kukri",1,0,6151,6151,1035}
items[16475]={"Mythril Kukri",1,0,0,21500,2484}
items[16476]={"Darksteel Kukri",1,0,0,12000,5940}
items[16477]={"Cermet Kukri",1,0,0,25000,8910}
items[16478]={"Poison Kukri",1,0,0,10000,1620}
items[16479]={"Acid Kukri",1,0,0,27000,2944}
items[16489]={"Poison Kukri +1",1,0,0,13530,1620}
items[16490]={"Blind Knife +1",1,0,0,8000,162}
items[16491]={"Bronze Knife +1",1,0,0,3000,48}
items[16492]={"Bronze Dagger +1",1,0,0,3000,47}
items[16493]={"Blind Dagger +1",1,0,0,7000,127}
items[16494]={"Corrosive Kukri",1,0,0,30000,3404}
items[16495]={"Silence Dagger",1,0,0,5000,406}
items[16496]={"Poison Dagger",1,0,0,7000,959}
items[16499]={"Venom Kris",1,0,0,37132,5670}
items[16501]={"Acid Knife",1,0,0,7000,2480}
items[16502]={"Venom Knife",1,0,0,37557,5735}
items[16503]={"Stun Knife",1,0,0,12000,8450}
items[16505]={"Venom Kukri",1,0,0,40000,7290}
items[16506]={"Stun Kukri",1,0,0,25000,9585}
items[16507]={"Venom Baselard",1,0,0,40000,4204}
items[16508]={"Silence Dagger +1",1,0,0,6765,517}
items[16510]={"Vnm. Baselard +1",1,0,0,80000,5255}
items[16512]={"Bilbo",1,0,3495,3495,699}
items[16513]={"Tuck",1,0,12754,7000,2146}
items[16514]={"Mailbreaker",1,0,0,14000,3037}
items[16515]={"Colichemarde",1,0,0,70915,10850}
items[16516]={"Jr.msk. Tuck",1,0,0,7000,4500}
items[16517]={"Degen",1,0,10224,10224,1704}
items[16518]={"Mythril Degen",1,0,31000,19000,3100}
items[16519]={"Schlaeger",1,0,0,19000,8600}
items[16520]={"Verdun",1,0,0,20000,17340}
items[16521]={"Rapier",1,0,0,10000,6500}
items[16522]={"Flame Degen",1,0,0,4801,4800}
items[16523]={"Holy Degen",1,0,0,29000,5600}
items[16524]={"Fleuret",1,0,14896,14896,2128}
items[16525]={"Hornet Fleuret",1,0,0,25098,3840}
items[16526]={"Schwert",1,0,0,59477,9100}
items[16527]={"Epee",1,0,0,71373,10920}
items[16528]={"Bloody Rapier",1,0,0,30000,7600}
items[16529]={"Musketeers Sword",1,0,0,6801,6800}
items[16530]={"Xiphos",1,0,672,672,168}
items[16531]={"Brass Xiphos",1,0,3915,2000,783}
items[16532]={"Gladius",1,0,18816,5000,2688}
items[16535]={"Bronze Sword",1,0,268,200,67}
items[16536]={"Iron Sword",1,0,7920,7920,1320}
items[16537]={"Mythril Sword",1,0,34073,6900,4300}
items[16538]={"Darksteel Sword",1,0,0,14000,7525}
items[16539]={"Cermet Sword",1,0,0,19500,9460}
items[16541]={"Jagdplaute",1,0,0,140000,13545}
items[16542]={"Wing Sword",1,0,0,99500,9673}
items[16543]={"Fire Sword",1,0,0,9000,1320}
items[16544]={"Ryl.arc. Sword",1,0,0,2500,435}
items[16545]={"Broadsword",1,0,23185,17500,3344}
items[16546]={"Katzbalger",1,0,0,40000,10340}
items[16547]={"Anelace",1,0,0,62024,10094}
items[16548]={"Coral Sword",1,0,0,40000,9253}
items[16549]={"Divine Sword",1,0,0,25000,4928}
items[16550]={"Hallowed Sword",1,0,0,12796,2346}
items[16551]={"Sapara",1,0,776,600,194}
items[16552]={"Scimitar",1,0,4525,4525,905}
items[16553]={"Tulwar",1,0,38800,20000,4850}
items[16554]={"Hanger",1,0,0,40000,10185}
items[16556]={"Bloody Blade",1,0,0,18000,9675}
items[16558]={"Falchion",1,0,67353,26000,6800}
items[16559]={"Darksteel Falchion",1,0,0,14000,9250}
items[16560]={"Cutlass",1,0,0,40000,12250}
items[16562]={"Platinum Cutlass",1,0,0,124183,19000}
items[16564]={"Flame Blade",1,0,0,15000,7750}
items[16565]={"Spatha",1,0,1860,373,372}
items[16566]={"Longsword",1,0,9216,9000,1536}
items[16567]={"Knights Sword",1,0,85250,20000,7750}
items[16568]={"Saber",1,0,0,30000,10378}
items[16569]={"Gold Sword",1,0,0,40000,14640}
items[16571]={"T.k. Army Sword",1,0,0,15000,8500}
items[16572]={"Bee Spatha",1,0,0,3000,705}
items[16576]={"Hunting Sword",1,0,39744,11000,4968}
items[16577]={"Bastard Sword",1,0,0,30000,11785}
items[16578]={"Espadon",1,0,0,10000,2610}
items[16579]={"Kaskara",1,0,0,67744,11025}
items[16581]={"Holy Sword",1,0,0,9000,4300}
items[16583]={"Claymore",1,0,2720,2720,544}
items[16584]={"Mythril Claymore",1,0,42000,15000,5250}
items[16585]={"Dst. Claymore",1,0,0,65324,9975}
items[16587]={"Gold Algol",1,0,0,75886,12350}
items[16588]={"Flame Claymore",1,0,0,11000,979}
items[16589]={"Two-hand. Sword",1,0,13926,13926,2321}
items[16590]={"Greatsword",1,0,0,27745,6758}
items[16591]={"Zweihander",1,0,0,8000,7810}
items[16593]={"Plain Sword",1,0,0,300,1}
items[16594]={"Inferno Sword",1,0,0,27000,3488}
items[16595]={"Ram-dao",1,0,166320,77800,11880}
items[16596]={"Flamberge",1,0,0,97059,14850}
items[16597]={"Nagan",1,0,0,137510,22379}
items[16598]={"Gold Algol +1",1,0,0,151772,11878}
items[16600]={"Wax Sword",1,0,0,500,67}
items[16601]={"Ryl.swd. Blade",1,0,0,8000,6480}
items[16603]={"Halo Claymore",1,0,0,25560,4686}
items[16606]={"Rusty Greatsword",1,0,0,1000,86}
items[16608]={"Gladiator",1,0,0,9000,3785}
items[16609]={"Bloody Sword",1,0,0,50000,12375}
items[16610]={"Wax Sword +1",1,0,0,10000,75}
items[16611]={"Bee Spatha +1",1,0,0,7000,790}
items[16612]={"Saber +1",1,0,0,40589,12972}
items[16613]={"Spirit Sword",1,0,0,24000,4400}
items[16614]={"Knife +1",1,0,0,15000,617}
items[16615]={"Falchion +1",1,0,0,35177,8625}
items[16616]={"Zweihander +1",1,0,0,195000,9762}
items[16617]={"Tuck +1",1,0,0,17000,2735}
items[16618]={"Mailbreaker +1",1,0,0,28000,3213}
items[16619]={"Epee +1",1,0,0,142746,11916}
items[16620]={"Mermans Sword",1,0,0,60477,9253}
items[16621]={"Flame Sword",1,0,0,11000,1320}
items[16623]={"Bronze Sword +1",1,0,0,4000,80}
items[16624]={"Xiphos +1",1,0,0,5000,188}
items[16625]={"Scimitar +1",1,0,0,10000,1153}
items[16626]={"Iron Sword +1",1,0,0,10716,1481}
items[16627]={"Spatha +1",1,0,0,5400,447}
items[16628]={"Longsword +1",1,0,0,17000,1689}
items[16632]={"Bilbo +1",1,0,0,6200,793}
items[16633]={"Degen +1",1,0,0,20000,3503}
items[16634]={"Broadsword +1",1,0,0,25000,5256}
items[16635]={"Mythril Sword +1",1,0,0,27955,5125}
items[16636]={"Tulwar +1",1,0,0,27059,6308}
items[16638]={"Claymore +1",1,0,0,6050,680}
items[16639]={"Fine Claymore",1,0,0,40000,4686}
items[16640]={"Bronze Axe",1,0,316,316,79}
items[16641]={"Brass Axe",1,0,1560,900,312}
items[16642]={"Bone Axe",1,0,4665,2000,882}
items[16643]={"Battleaxe",1,0,12150,7000,1363}
items[16644]={"Mythril Axe",1,0,48600,10000,5400}
items[16645]={"Darksteel Axe",1,0,0,20000,10250}
items[16646]={"Bronze Axe +1",1,0,0,3700,96}
items[16648]={"Legionnaires Axe",1,0,0,1300,519}
items[16649]={"Bone Pick",1,0,6516,2000,362}
items[16650]={"War Pick",1,0,0,5000,3480}
items[16651]={"Mythril Pick",1,0,0,8000,7395}
items[16652]={"Darksteel Pick",1,0,0,13000,12180}
items[16653]={"Nadziak",1,0,0,48711,5565}
items[16655]={"Rusty Pick",1,0,0,1000,115}
items[16657]={"Tabar",1,0,66000,6601,6600}
items[16658]={"Darksteel Tabar",1,0,124305,15000,8287}
items[16659]={"Tabarzin",1,0,0,38000,7664}
items[16661]={"Brass Axe +1",1,0,0,3000,377}
items[16663]={"Battleaxe +1",1,0,0,14000,1384}
items[16664]={"War Pick +1",1,0,0,7000,4218}
items[16665]={"Mythril Axe +1",1,0,0,16000,6496}
items[16666]={"Bone Axe +1",1,0,0,6500,1025}
items[16668]={"Bone Pick +1",1,0,0,5000,428}
items[16669]={"Cmb.cst. Axe",1,0,0,31000,6600}
items[16670]={"Mythril Pick +1",1,0,0,10824,9350}
items[16671]={"Tabar +1",1,0,0,33871,8250}
items[16677]={"Darksteel Axe +1",1,0,0,44055,12812}
items[16682]={"Darksteel Pick +1",1,0,0,20000,12320}
items[16683]={"Dst. Tabar +1",1,0,0,120000,8925}
items[16685]={"Nadziak +1",1,0,0,100000,9175}
items[16688]={"Mythril Claws +1",1,0,0,39950,3618}
items[16689]={"Brass Knuckles +1",1,0,0,5000,222}
items[16690]={"Cesti +1",1,0,0,19500,32}
items[16691]={"Ryl.arc. Cesti",1,0,0,950,210}
items[16692]={"Psn. Baghnakhs +1",1,0,0,20295,2692}
items[16693]={"Poison Katars +1",1,0,0,46000,2825}
items[16694]={"Tct.mag. Hooks",1,0,0,83000,4590}
items[16695]={"Katars +1",1,0,0,28000,2346}
items[16696]={"Patas +1",1,0,0,32000,3568}
items[16697]={"Dst. Claws +1",1,0,0,45000,3866}
items[16698]={"Dst. Knuckles +1",1,0,0,51016,4015}
items[16699]={"Himantes +1",1,0,0,20000,1302}
items[16700]={"Poison Cesti +1",1,0,0,9000,1192}
items[16704]={"Butterfly Axe",1,0,672,672,168}
items[16705]={"Greataxe",1,0,4550,4000,910}
items[16706]={"Heavy Axe",1,0,0,7000,5152}
items[16707]={"Bhuj",1,0,0,20000,7901}
items[16709]={"Inferno Axe",1,0,0,9000,349}
items[16710]={"Gigant Axe",1,0,0,11303,11302}
items[16712]={"Centurions Axe",1,0,0,8000,4256}
items[16713]={"Hellfire Axe",1,0,0,15000,1087}
items[16716]={"Butterfly Axe +1",1,0,0,8000,183}
items[16717]={"Greataxe +1",1,0,0,19000,1160}
items[16718]={"Heavy Axe +1",1,0,0,25000,6471}
items[16724]={"Heavy Dst. Axe",1,0,0,12000,8800}
items[16725]={"Massive Dst. Axe",1,0,0,52528,8021}
items[16730]={"Colossal Axe",1,0,0,11551,11550}
items[16731]={"Colossal Axe +1",1,0,0,77725,11892}
items[16732]={"Bas. Greataxe",1,0,0,6000,4636}
items[16733]={"Republic Greataxe",1,0,0,24500,5777}
items[16736]={"Dagger +1",1,0,0,3000,484}
items[16737]={"Baselard +1",1,0,0,8000,1000}
items[16738]={"Mythril Dagger +1",1,0,0,5000,1918}
items[16739]={"Mythril Knife +1",1,0,0,10000,2466}
items[16740]={"Brass Dagger +1",1,0,0,5000,232}
items[16741]={"Poison Dagger +1",1,0,0,9471,1170}
items[16742]={"Poison Knife +1",1,0,0,7000,1500}
items[16743]={"Python Baselard",1,0,0,11000,1334}
items[16744]={"Ryl.sqr. Dagger",1,0,0,3900,2341}
items[16745]={"Decurions Dagger",1,0,0,3000,1142}
items[16746]={"Mercenarys Knife",1,0,0,5000,1182}
items[16747]={"Mrc.cpt. Kukri",1,0,0,7000,2425}
items[16748]={"Kukri +1",1,0,0,16000,1667}
items[16749]={"Kris +1",1,0,0,22194,2252}
items[16750]={"Mythril Kukri +1",1,0,0,29089,3002}
items[16751]={"Dst. Knife +1",1,0,0,59057,9018}
items[16752]={"Fine Baselard",1,0,0,10000,2402}
items[16755]={"Archers Knife",1,0,0,38000,2618}
items[16758]={"Dst. Baselard +1",1,0,0,25000,4587}
items[16759]={"Darksteel Kris",1,0,0,40000,5670}
items[16760]={"Darksteel Kris +1",1,0,0,80000,4755}
items[16761]={"Venom Kris +1",1,0,0,74264,4755}
items[16762]={"Venom Knife +1",1,0,0,75114,4421}
items[16763]={"Darksteel Kukri +1",1,0,0,26000,7198}
items[16768]={"Bronze Zaghnal",1,0,344,344,86}
items[16769]={"Brass Zaghnal",1,0,2825,1800,564}
items[16770]={"Zaghnal",1,0,12540,4800,2090}
items[16772]={"Brass Zaghnal +1",1,0,0,6800,579}
items[16774]={"Scythe",1,0,10596,7000,1766}
items[16775]={"Mythril Scythe",1,0,0,20000,6900}
items[16776]={"Mrc.cpt. Scythe",1,0,0,5000,4370}
items[16777]={"Death Scythe",1,0,0,18000,6757}
items[16778]={"Brz. Zaghnal +1",1,0,0,3700,108}
items[16779]={"Zaghnal +1",1,0,0,14950,2958}
items[16780]={"Lgn. Scythe",1,0,0,1900,615}
items[16781]={"Scythe +1",1,0,0,16000,2207}
items[16782]={"Mythril Scythe +1",1,0,0,30000,5918}
items[16789]={"Darksteel Scythe",1,0,0,14000,12535}
items[16790]={"Dst. Scythe +1",1,0,0,140000,9617}
items[16791]={"Death Scythe +1",1,0,0,52936,8615}
items[16794]={"Bone Scythe",1,0,0,5000,825}
items[16795]={"Bone Scythe +1",1,0,0,20000,1043}
items[16796]={"Mythril Zaghnal",1,0,0,9000,6976}
items[16797]={"Mythril Zaghnal +1",1,0,0,20000,8065}
items[16800]={"Knights Sword +1",1,0,0,27059,8236}
items[16801]={"Sapara +1",1,0,0,3000,247}
items[16802]={"Brass Xiphos +1",1,0,0,10500,877}
items[16803]={"Fleuret +1",1,0,0,20154,5256}
items[16804]={"Flame Blade +1",1,0,0,60000,8236}
items[16806]={"Centurions Sword",1,0,0,5000,3648}
items[16807]={"Cmb.cst. Scimitar",1,0,0,6421,6420}
items[16810]={"Tct.mag. Espadon",1,0,0,12000,10030}
items[16811]={"Dst. Sword +1",1,0,0,45000,8937}
items[16812]={"War Sword",1,0,0,50000,4766}
items[16813]={"Schlaeger +1",1,0,0,30000,9637}
items[16814]={"Crescent Sword",1,0,0,70000,10175}
items[16815]={"Mythril Degen +1",1,0,0,25706,6308}
items[16816]={"Holy Sword +1",1,0,0,26000,6308}
items[16817]={"Holy Degen +1",1,0,0,39236,7885}
items[16823]={"Flame Degen +1",1,0,0,13000,6045}
items[16824]={"Carnage Rapier",1,0,0,100000,7710}
items[16825]={"Cermet Sword +1",1,0,0,26383,10771}
items[16826]={"Divine Sword +1",1,0,0,33824,6658}
items[16827]={"Carnage Blade",1,0,0,135000,8131}
items[16828]={"Bastard Sword +1",1,0,0,64000,14731}
items[16832]={"Harpoon",1,0,108,108,27}
items[16833]={"Bronze Spear",1,0,880,880,220}
items[16834]={"Brass Spear",1,0,5200,4000,400}
items[16835]={"Spear",1,0,17640,6000,840}
items[16836]={"Halberd",1,0,44550,10000,1350}
items[16837]={"Trident",1,0,0,17000,7700}
items[16839]={"Partisan",1,0,82110,15815,2415}
items[16840]={"Ox Tongue",1,0,0,50000,7950}
items[16841]={"Wyvern Spear",1,0,0,52268,4420}
items[16842]={"Golden Spear",1,0,0,25000,5460}
items[16844]={"Ryl.sqr. Halberd",1,0,0,5000,4183}
items[16845]={"Lance",1,0,18420,13000,1535}
items[16846]={"Bloody Lance",1,0,0,30000,5625}
items[16847]={"Mythril Lance",1,0,0,8000,2580}
items[16848]={"Darksteel Lance",1,0,0,20000,4837}
items[16849]={"Cermet Lance",1,0,0,22000,2650}
items[16851]={"R.k. Army Lance",1,0,0,9963,9545}
items[16852]={"Ryl.spr. Spear",1,0,0,2000,1691}
items[16856]={"Obelisk",1,0,0,4500,110}
items[16858]={"Sacred Lance",1,0,0,20301,3100}
items[16859]={"Bronze Spear +1",1,0,0,4500,240}
items[16860]={"Holy Lance",1,0,0,7000,3150}
items[16861]={"Ice Lance",1,0,0,20000,1325}
items[16862]={"Harpoon +1",1,0,0,4900,27}
items[16864]={"Brass Spear +1",1,0,0,6000,410}
items[16865]={"Spear +1",1,0,0,10000,870}
items[16866]={"Halberd +1",1,0,0,15000,1400}
items[16871]={"Kamayari",1,0,404395,20000,4070}
items[16872]={"Kamayari +1",1,0,0,40000,5201}
items[16873]={"Wyvern Spear +1",1,0,0,104536,5525}
items[16874]={"Partisan +1",1,0,0,21397,6717}
items[16875]={"Golden Spear +1",1,0,0,40000,7660}
items[16876]={"Lance +1",1,0,0,27000,4006}
items[16877]={"Mythril Lance +1",1,0,0,13000,2560}
items[16878]={"Dst. Lance +1",1,0,0,44761,6835}
items[16879]={"Cermet Lance +1",1,0,0,44000,3395}
items[16880]={"Holy Lance +1",1,0,0,70000,4146}
items[16881]={"Carnage Lance",1,0,0,38817,5939}
items[16888]={"Battle Fork",1,0,0,20000,7350}
items[16889]={"Battle Fork +1",1,0,0,98000,9371}
items[16890]={"Obelisk Lance",1,0,0,18000,1200}
items[16891]={"Obelisk Lance +1",1,0,0,70000,4477}
items[16894]={"Ox Tongue +1",1,0,0,100000,8367}
items[16895]={"Ice Lance +1",1,0,0,40000,1656}
items[16896]={"Kunai",1,0,517,500,221}
items[16900]={"Wakizashi",1,0,1404,1000,300}
items[16901]={"Kodachi",1,0,0,12000,1680}
items[16902]={"Sakurafubuki",1,0,0,50000,2310}
items[16903]={"Kabutowari",1,0,0,10000,4025}
items[16905]={"Bokuto",1,0,0,6000,1240}
items[16906]={"Mokuto",1,0,0,7500,894}
items[16907]={"Busuto",1,0,0,6000,1200}
items[16908]={"Yoto",1,0,0,8000,1200}
items[16909]={"Kororito",1,0,0,6000,2600}
items[16910]={"Mamushito",1,0,0,4000,1050}
items[16914]={"Kunai +1",1,0,0,14000,263}
items[16915]={"Hien",1,0,0,5000,2325}
items[16916]={"Hien +1",1,0,0,11000,2971}
items[16918]={"Wakizashi +1",1,0,0,6702,376}
items[16919]={"Shinobi-gatana",1,0,2728,2728,933}
items[16920]={"Shinobi-gatana +1",1,0,0,34000,1113}
items[16921]={"Kodachi +1",1,0,0,25000,1760}
items[16922]={"Sakurafubuki +1",1,0,0,100000,3741}
items[16923]={"Kabutowari +1",1,0,0,170000,4140}
items[16925]={"Mokuto +1",1,0,0,10148,1117}
items[16926]={"Bokuto +1",1,0,0,8118,1426}
items[16927]={"Busuto +1",1,0,0,10000,1230}
items[16928]={"Hellfire Sword",1,0,0,27000,3566}
items[16929]={"Burning Claymore",1,0,0,12000,979}
items[16930]={"Mrc. Greatsword",1,0,0,4800,2013}
items[16931]={"2-hand. Sword +1",1,0,0,27852,1}
items[16932]={"Greatsword +1",1,0,0,60000,8447}
items[16933]={"Dst. Claymore +1",1,0,0,88380,8786}
items[16939]={"Ram-dao +1",1,0,0,155600,9600}
items[16941]={"Flamberge +1",1,0,0,194118,11227}
items[16944]={"Lockheart",1,0,0,250000,13912}
items[16946]={"Windurstian Sword",1,0,0,13000,2205}
items[16947]={"Federation Sword",1,0,0,23000,4067}
items[16948]={"Ryl.swd. Blade +1",1,0,0,10824,7080}
items[16949]={"Ryl.swd. Blade +2",1,0,0,33399,8135}
items[16950]={"Mythril Heart",1,0,0,200000,14575}
items[16951]={"Mythril Heart +1",1,0,0,400000,10740}
items[16954]={"Pealing Nagan",1,0,0,56788,9242}
items[16955]={"Nagan +1",1,0,0,275020,27973}
items[16957]={"Faussar",1,0,0,25000,6688}
items[16958]={"Faussar +1",1,0,0,50000,8360}
items[16960]={"Uchigatana",1,0,3121,3121,667}
items[16962]={"Ashura",1,0,0,8000,3250}
items[16964]={"Zanbato",1,0,0,13500,6325}
items[16966]={"Tachi",1,0,1836,1836,349}
items[16967]={"Mikazuki",1,0,0,30000,3740}
items[16970]={"Hosodachi",1,0,0,40000,3240}
items[16972]={"Kazaridachi",1,0,0,100000,7950}
items[16973]={"Homura",1,0,0,20000,2300}
items[16975]={"Kanesada",1,0,11583,8000,3300}
items[16978]={"Uchigatana +1",1,0,0,4223,728}
items[16979]={"Ashura +1",1,0,0,30000,4143}
items[16981]={"Tachi +1",1,0,0,30000,436}
items[16982]={"Nodachi",1,0,4752,4752,1354}
items[16983]={"Nodachi +1",1,0,0,50000,1730}
items[16984]={"Jindachi",1,0,0,24885,3800}
items[16985]={"Jindachi +1",1,0,0,70000,3895}
items[16986]={"Homura +1",1,0,0,32000,2392}
items[16988]={"Kotetsu",1,0,14676,7500,3584}
items[16989]={"Mikazuki +1",1,0,0,100000,4791}
items[16992]={"Slice of Bluetail",99,0,52,52,10}
items[16993]={"Peeled Crayfish",99,0,52,52,10}
items[16994]={"Slice of Carp",99,0,52,52,10}
items[16995]={"Rotten Meat",12,0,0,25,10}
items[16996]={"Sardine Ball",99,0,52,52,10}
items[16997]={"Crayfish Ball",99,0,52,51,10}
items[16998]={"Insect Ball",99,0,30,30,5}
items[16999]={"Trout Ball",99,0,52,50,10}
items[17000]={"Meatball",99,0,52,52,10}
items[17014]={"Hume Fishing Rod",1,0,0,4000,1114}
items[17015]={"Halcyon Rod",1,0,0,14000,1114}
items[17016]={"Pet Food Alpha",12,0,11,11,3}
items[17017]={"Pet Food Beta",12,0,82,82,18}
items[17018]={"Pet Fd. Gamma",12,0,350,277,57}
items[17019]={"Pet Food Delta",12,0,500,322,96}
items[17020]={"Pet Fd. Epsilon",12,0,750,625,136}
items[17021]={"Pet Food Zeta",12,0,1000,322,150}
items[17024]={"Ash Club",1,0,71,71,18}
items[17025]={"Chestnut Club",1,0,1740,1740,290}
items[17026]={"Bone Cudgel",1,0,5376,3000,768}
items[17027]={"Oak Cudgel",1,0,11232,3000,1248}
items[17028]={"Freeswords Club",1,0,0,1500,124}
items[17030]={"Great Club",1,0,0,4300,1102}
items[17033]={"Bone Cudgel +1",1,0,0,4059,1055}
items[17034]={"Bronze Mace",1,0,188,188,47}
items[17035]={"Mace",1,0,4848,4000,808}
items[17036]={"Mythril Mace",1,0,18048,18048,2256}
items[17037]={"Darksteel Mace",1,0,0,15000,4935}
items[17038]={"Buzdygan",1,0,0,19730,3211}
items[17039]={"Platinum Mace",1,0,0,54523,8342}
items[17040]={"Warp Cudgel",1,0,0,15000,2040}
items[17041]={"Holy Mace",1,0,0,21000,3102}
items[17042]={"Bronze Hammer",1,0,340,340,85}
items[17043]={"Brass Hammer",1,0,2315,2000,463}
items[17044]={"Warhammer",1,0,6496,6496,1093}
items[17045]={"Maul",1,0,0,4000,2280}
items[17046]={"Darksteel Maul",1,0,0,19000,5880}
items[17048]={"Decurions Hammer",1,0,0,2300,875}
items[17049]={"Maple Wand",1,0,51,51,13}
items[17050]={"Willow Wand",1,0,370,370,74}
items[17051]={"Yew Wand",1,0,1566,800,261}
items[17052]={"Chestnut Wand",1,0,5712,1000,714}
items[17053]={"Rose Wand",1,0,0,4000,1360}
items[17054]={"Ebony Wand",1,0,0,6000,1912}
items[17056]={"Mythic Wand",1,0,0,5001,2847}
items[17059]={"Bronze Rod",1,0,100,100,25}
items[17060]={"Rod",1,0,2652,2652,442}
items[17061]={"Mythril Rod",1,0,6256,6256,782}
items[17062]={"Bone Rod",1,0,0,4606,1122}
items[17063]={"Darksteel Rod",1,0,0,12778,1955}
items[17064]={"Scepter",1,0,0,20007,3256}
items[17065]={"Platinum Rod",1,0,0,18016,2932}
items[17080]={"Holy Maul",1,0,0,11500,3192}
items[17081]={"Brass Rod",1,0,690,200,138}
items[17082]={"Tct.mag. Wand",1,0,0,6000,0}
items[17085]={"Holy Wand",1,0,0,20000,3060}
items[17086]={"Bronze Mace +1",1,0,0,2800,60}
items[17087]={"Maple Wand +1",1,0,0,4000,20}
items[17088]={"Ash Staff",1,0,63,63,16}
items[17089]={"Holly Staff",1,0,635,635,127}
items[17090]={"Elm Staff",1,0,3606,3606,601}
items[17091]={"Oak Staff",1,0,0,5000,1218}
items[17092]={"Mahogany Staff",1,0,32340,18000,2356}
items[17095]={"Ash Pole",1,0,420,420,105}
items[17096]={"Holly Pole",1,0,5076,900,423}
items[17097]={"Elm Pole",1,0,18240,5000,760}
items[17098]={"Oak Pole",1,0,37440,2800,1560}
items[17099]={"Mahogany Pole",1,0,107800,50426,7700}
items[17100]={"Ebony Pole",1,0,0,6000,4350}
items[17101]={"Mythic Pole",1,0,0,10000,4858}
items[17102]={"Eight-sided Pole",1,0,0,6000,1200}
items[17103]={"Mercenarys Pole",1,0,0,4000,1075}
items[17111]={"Bronze Rod +1",1,0,0,446,25}
items[17114]={"Holy Maul +1",1,0,0,29500,3639}
items[17115]={"Warhammer +1",1,0,0,9000,1392}
items[17119]={"Elm Pole +1",1,0,0,10000,817}
items[17120]={"Oak Pole +1",1,0,0,3789,1620}
items[17121]={"Maul +1",1,0,0,20000,2850}
items[17122]={"Ash Pole +1",1,0,0,2000,120}
items[17123]={"Ash Staff +1",1,0,0,4000,20}
items[17124]={"Holly Pole +1",1,0,0,2000,538}
items[17125]={"Holly Staff +1",1,0,0,3000,156}
items[17126]={"Elm Staff +1",1,0,0,10000,1078}
items[17127]={"Oak Staff +1",1,0,0,8000,1798}
items[17128]={"Lgn. Staff",1,0,0,2000,160}
items[17129]={"Musketeers Pole",1,0,0,44532,6800}
items[17130]={"Freeswords Staff",1,0,0,5000,160}
items[17134]={"Dolphin Staff",1,0,0,10000,4004}
items[17137]={"Ash Club +1",1,0,0,4000,26}
items[17138]={"Willow Wand +1",1,0,0,1000,121}
items[17139]={"Solid Club",1,0,0,4000,447}
items[17140]={"Yew Wand +1",1,0,0,1800,414}
items[17141]={"Solid Wand",1,0,0,2000,1099}
items[17142]={"Oak Cudgel +1",1,0,0,4059,1768}
items[17143]={"Rose Wand +1",1,0,0,5412,2160}
items[17144]={"Bronze Hammer +1",1,0,0,5000,102}
items[17145]={"Mace +1",1,0,0,10000,1030}
items[17146]={"Rod +1",1,0,0,5304,180}
items[17147]={"Mythril Mace +1",1,0,0,24418,1978}
items[17148]={"Brass Rod +1",1,0,0,1993,224}
items[17149]={"Brass Hammer +1",1,0,0,3100,586}
items[17150]={"Ryl.sqr. Mace",1,0,0,6000,1178}
items[17152]={"Shortbow",1,0,43,43,11}
items[17153]={"Self Bow",1,0,536,536,134}
items[17154]={"Wrapped Bow",1,0,7920,1321,1320}
items[17155]={"Composite Bow",1,0,26250,10000,1250}
items[17156]={"Kaman",1,0,0,15000,2465}
items[17157]={"Rapid Bow",1,0,0,20000,3655}
items[17159]={"Freeswords Bow",1,0,0,4000,228}
items[17160]={"Longbow",1,0,492,400,123}
items[17161]={"Power Bow",1,0,0,15000,991}
items[17162]={"Great Bow",1,0,21812,9000,3116}
items[17163]={"Battle Bow",1,0,43200,4000,3600}
items[17164]={"War Bow",1,0,0,9000,4080}
items[17166]={"Lamian Kaman",1,0,0,3800,2186}
items[17167]={"Ryl.arc. Longbow",1,0,0,1000,425}
items[17172]={"Wrapped Bow +1",1,0,0,20000,1678}
items[17173]={"War Bow +1",1,0,0,29000,4248}
items[17175]={"Shortbow +1",1,0,0,4000,13}
items[17176]={"Self Bow +1",1,0,0,5000,167}
items[17177]={"Longbow +1",1,0,0,542,81}
items[17178]={"Power Bow +1",1,0,0,20295,652}
items[17179]={"Composite Bow +1",1,0,0,13530,1332}
items[17180]={"Great Bow +1",1,0,0,12177,3496}
items[17181]={"Battle Bow +1",1,0,0,9000,3660}
items[17182]={"Kaman +1",1,0,0,20295,2550}
items[17184]={"Assassins Bow",1,0,0,3900,2484}
items[17189]={"Rapid Bow +1",1,0,0,27059,4511}
items[17193]={"Shadow Bow",1,0,0,9600,1760}
items[17194]={"Shadow Bow +1",1,0,0,19200,2068}
items[17195]={"Windurstian Bow",1,0,0,4500,280}
items[17196]={"Federation Bow",1,0,0,10000,332}
items[17197]={"San Dorian Bow",1,0,0,2000,529}
items[17198]={"Kingdom Bow",1,0,0,8000,912}
items[17200]={"Rosenbogen",1,0,0,20000,7800}
items[17201]={"Rosenbogen +1",1,0,0,40000,4261}
items[17205]={"Gendawa",1,0,0,40000,11305}
items[17206]={"Gendawa +1",1,0,0,80000,4261}
items[17213]={"Staurobow",1,0,0,25000,6500}
items[17214]={"Staurobow +1",1,0,0,50920,8287}
items[17216]={"Light Crossbow",1,0,179,179,45}
items[17217]={"Crossbow",1,0,2355,2355,471}
items[17218]={"Zamburak",1,0,15243,12000,1710}
items[17219]={"Arbalest",1,0,0,15000,2550}
items[17220]={"Heavy Crossbow",1,0,0,9000,5175}
items[17221]={"Rpt. Crossbow",1,0,0,34000,5425}
items[17222]={"Hexagun",1,0,0,10000,3842}
items[17223]={"Lgn. Crossbow",1,0,0,1350,301}
items[17225]={"Crossbow +1",1,0,0,3187,471}
items[17226]={"Arbalest +1",1,0,0,40000,2635}
items[17227]={"Heavy Crossbow+1",1,0,0,155000,4433}
items[17228]={"Light Crossbow +1",1,0,0,2400,56}
items[17229]={"Zamburak +1",1,0,0,25000,1748}
items[17232]={"Lion Crossbow",1,0,0,71000,7885}
items[17233]={"Machine Crossbow",1,0,0,315000,4079}
items[17236]={"Leo Crossbow",1,0,0,13000,6235}
items[17237]={"Leo Crossbow +1",1,0,0,51035,7793}
items[17238]={"Bas. Crossbow",1,0,0,3000,352}
items[17239]={"Rep. Crossbow",1,0,0,8000,1107}
items[17240]={"Lightning Bow",1,0,0,5000,3300}
items[17241]={"Lightning Bow +1",1,0,0,31550,4125}
items[17242]={"Velocity Bow",1,0,0,17000,5330}
items[17243]={"Velocity Bow +1",1,0,0,43542,6662}
items[17248]={"Arquebus",1,0,52040,14000,5204}
items[17250]={"Matchlock Gun",1,0,0,4000,3310}
items[17251]={"Hellfire",1,0,0,15000,4138}
items[17252]={"Culverin",1,0,0,23000,8082}
items[17253]={"Musketeer Gun",1,0,0,16363,16362}
items[17254]={"Arquebus +1",1,0,0,28000,1625}
items[17257]={"Bandits Gun",1,0,0,3000,2000}
items[17258]={"Bandits Gun +1",1,0,0,98000,2100}
items[17259]={"Pirates Gun",1,0,158976,4900,4320}
items[17260]={"Pirates Gun +1",1,0,0,90000,1995}
items[17261]={"Matchlock Gun +1",1,0,0,100000,4137}
items[17262]={"Corsairs Gun",1,0,0,10000,5300}
items[17263]={"Corsairs Gun +1",1,0,0,440000,5542}
items[17264]={"Hellfire +1",1,0,0,397210,5172}
items[17265]={"Tanegashima",1,0,13062,13062,1866}
items[17266]={"Tanegashima +1",1,0,0,30000,1403}
items[17267]={"Negoroshiki",1,0,0,30000,12000}
items[17268]={"Negoroshiki +1",1,0,0,60000,3103}
items[17269]={"Musketeer Gun +1",1,0,0,22139,3695}
items[17270]={"Musketeer Gun +2",1,0,0,220000,4618}
items[17278]={"Gold Bullet",99,0,0,229,35}
items[17279]={"Moonring Blade +1",1,0,0,30000,4095}
items[17280]={"Boomerang",1,0,1750,1150,350}
items[17281]={"Wingedge",1,0,0,9000,1260}
items[17282]={"Cmb.cst. Bmerang",1,0,0,9000,2520}
items[17283]={"Jr.msk. Chakram",1,0,0,12000,3120}
items[17284]={"Chakram",1,0,9996,9996,1428}
items[17285]={"Moonring Blade",1,0,220248,15000,3990}
items[17286]={"Rising Sun",1,0,0,10000,3723}
items[17287]={"Boomerang +1",1,0,0,5500,450}
items[17288]={"Wingedge +1",1,0,0,12177,1582}
items[17289]={"Chakram +1",1,0,0,19992,1828}
items[17295]={"Rising Sun +1",1,0,0,30412,4653}
items[17298]={"Tathlum",99,0,319,76,14}
items[17299]={"Astragalos",99,0,0,2700,42}
items[17300]={"Platinum Bullet",99,0,0,341,52}
items[17301]={"Shuriken",99,0,29,29,10}
items[17302]={"Juji Shuriken",99,0,0,94,82}
items[17303]={"Manji Shuriken",99,0,0,184,183}
items[17304]={"Fuma Shuriken",99,0,1472,151,50}
items[17305]={"Cluster Arm",12,0,0,19000,459}
items[17306]={"Snoll Arm",12,0,0,1000,300}
items[17307]={"Dart",99,0,10,10,2}
items[17308]={"Hawkeye",99,0,60,60,10}
items[17309]={"Pinwheel",99,0,0,193,30}
items[17310]={"Hyo",99,0,0,278,51}
items[17312]={"Iron Bullet",99,0,0,70,36}
items[17313]={"Grenade",12,0,1204,1204,172}
items[17314]={"Quake Grenade",12,0,0,6111,420}
items[17315]={"Riot Grenade",12,0,6000,2463,600}
items[17316]={"Bomb Arm",12,0,750,200,150}
items[17317]={"Gold Arrow",99,0,0,30,5}
items[17318]={"Wooden Arrow",99,0,4,4,1}
items[17319]={"Bone Arrow",99,0,3,3,1}
items[17320]={"Iron Arrow",99,0,8,8,2}
items[17321]={"Silver Arrow",99,0,17,17,3}
items[17322]={"Fire Arrow",99,0,81,40,14}
items[17323]={"Ice Arrow",99,0,140,30,14}
items[17324]={"Lightning Arrow",99,0,140,40,14}
items[17325]={"Kabura Arrow",99,0,0,144,96}
items[17330]={"Stone Arrow",99,0,0,20,1}
items[17332]={"Fang Arrow",99,0,0,15,7}
items[17334]={"Platinum Arrow",99,0,0,101,10}
items[17336]={"Crossbow Bolt",99,0,6,6,1}
items[17337]={"Mythril Bolt",99,0,24,20,6}
items[17338]={"Darksteel Bolt",99,0,0,38,9}
items[17339]={"Bronze Bolt",99,0,0,6,1}
items[17340]={"Bullet",99,0,58,42,10}
items[17341]={"Silver Bullet",99,0,0,64,31}
items[17342]={"Cannon Shell",12,0,0,500,100}
items[17343]={"Bronze Bullet",99,0,0,80,3}
items[17344]={"Cornette",1,0,244,244,61}
items[17345]={"Flute",1,0,49,49,12}
items[17347]={"Piccolo",1,0,1090,1090,220}
items[17348]={"Traversiere",1,0,0,3100,2100}
items[17350]={"Angels Flute",1,0,0,5000,1200}
items[17351]={"Gemshorn",1,0,5159,3000,860}
items[17352]={"Horn",1,0,0,2000,780}
items[17353]={"Maple Harp",1,0,49,49,12}
items[17354]={"Harp",1,0,0,4000,500}
items[17355]={"Rose Harp",1,0,0,6000,2500}
items[17357]={"Ebony Harp",1,0,0,16908,2587}
items[17359]={"Mythic Harp",1,0,0,10000,7000}
items[17361]={"Crumhorn",1,0,0,5000,1845}
items[17362]={"Shofar",1,0,0,20000,4425}
items[17364]={"Cythara Anglica",1,0,0,9000,5697}
items[17367]={"Ryl.spr. Horn",1,0,0,10000,959}
items[17368]={"Piccolo +1",1,0,0,4000,264}
items[17369]={"Cornette +1",1,0,0,6000,74}
items[17370]={"Gemshorn +1",1,0,0,8000,1001}
items[17371]={"Horn +1",1,0,0,14000,840}
items[17372]={"Flute +1",1,0,0,8000,15}
items[17373]={"Maple Harp +1",1,0,0,6000,15}
items[17374]={"Harp +1",1,0,0,7000,638}
items[17375]={"Traversiere +1",1,0,0,10000,2444}
items[17376]={"Rose Harp +1",1,0,0,10000,3000}
items[17377]={"Crumhorn +1",1,0,0,7000,1947}
items[17378]={"Angels Flute +1",1,0,0,10000,1537}
items[17380]={"Mithran Fish. Rod",1,0,25740,4000,1560}
items[17381]={"Comp. Fishing Rod",1,0,0,10000,1892}
items[17382]={"S.h. Fishing Rod",1,0,7081,7081,2146}
items[17383]={"Clothespole",1,0,1980,1000,528}
items[17384]={"Carbon Fish. Rod",1,0,0,3000,2146}
items[17385]={"Glass Fiber F. Rod",1,0,0,1439,1438}
items[17386]={"Lu Shangs F. Rod",1,0,0,1950000,4500}
items[17387]={"Tarutaru F. Rod",1,0,4077,1999,906}
items[17388]={"Fastwater F. Rod",1,0,767,280,279}
items[17389]={"Bamboo Fish. Rod",1,0,332,332,135}
items[17390]={"Yew Fishing Rod",1,0,145,145,59}
items[17391]={"Willow Fish. Rod",1,0,44,44,18}
items[17392]={"Sliced Sardine",99,0,213,58,57}
items[17393]={"Sliced Cod",99,0,213,60,57}
items[17394]={"Peeled Lobster",99,0,221,221,59}
items[17395]={"Lugworm",99,0,9,9,3}
items[17396]={"Little Worm",99,0,3,3,1}
items[17397]={"Shell Bug",12,0,0,559,18}
items[17398]={"Rogue Rig",1,0,0,18000,589}
items[17399]={"Sabiki Rig",1,0,2394,2394,532}
items[17400]={"Sinking Minnow",1,0,691,691,172}
items[17401]={"Lizard Lure",1,0,0,4082,229}
items[17402]={"Shrimp Lure",1,0,0,5000,191}
items[17403]={"Frog Lure",1,0,0,5000,100}
items[17404]={"Worm Lure",1,0,540,540,120}
items[17405]={"Fly Lure",1,0,540,540,120}
items[17407]={"Minnow",1,0,271,271,81}
items[17408]={"Great Club +1",1,0,0,15000,1407}
items[17409]={"Mythril Rod +1",1,0,0,12512,996}
items[17410]={"Bone Rod +1",1,0,0,6232,1402}
items[17411]={"Holy Mace +1",1,0,0,28412,3877}
items[17413]={"Hermits Wand",1,0,0,24000,391}
items[17424]={"Spiked Club",1,0,0,3000,300}
items[17425]={"Spiked Club +1",1,0,0,4059,330}
items[17427]={"Ebony Wand +1",1,0,0,8118,3391}
items[17428]={"Darksteel Mace +1",1,0,0,50000,6168}
items[17431]={"Platinum Mace +1",1,0,0,109046,3787}
items[17432]={"Darksteel Maul +1",1,0,0,200000,7515}
items[17433]={"Mythic Wand +1",1,0,0,15000,3108}
items[17434]={"Holy Wand +1",1,0,0,40000,3240}
items[17435]={"Darksteel Rod +1",1,0,0,25556,3447}
items[17436]={"Platinum Rod +1",1,0,0,36032,3957}
items[17441]={"Eremites Wand",1,0,0,44000,600}
items[17442]={"Eremites Wand +1",1,0,0,100000,705}
items[17444]={"Windurstian Club",1,0,0,5000,678}
items[17445]={"Federation Club",1,0,0,10000,678}
items[17446]={"T.m. Wand +1",1,0,0,16143,2465}
items[17447]={"T.m. Wand +2",1,0,0,21841,3081}
items[17448]={"San Dorian Mace",1,0,0,4500,1558}
items[17449]={"Kingdom Mace",1,0,0,23000,1537}
items[17452]={"Bastokan Hammer",1,0,0,6000,1029}
items[17453]={"Republic Hammer",1,0,0,16000,1040}
items[17459]={"Scepter +1",1,0,0,40014,4070}
items[17460]={"Buzdygan +1",1,0,0,39460,4013}
items[17470]={"Pealing Buzdygan",1,0,0,19730,3211}
items[17473]={"Torama Cesti",1,0,0,20000,3093}
items[17475]={"Dst. Katars +1",1,0,0,28723,4386}
items[17476]={"Cat Baghnakhs +1",1,0,0,6000,35}
items[17477]={"Bone Patas +1",1,0,0,17500,1562}
items[17479]={"Behem. Cesti +1",1,0,0,51160,5203}
items[17480]={"Dmd. Knuckles +1",1,0,0,200000,5278}
items[17481]={"Kaiser Knuckles",1,0,0,27411,4461}
items[17482]={"Jamadhars +1",1,0,0,46000,4535}
items[17483]={"Venom Katars +1",1,0,0,70458,4683}
items[17484]={"Stun Jamadhars +1",1,0,0,63589,7725}
items[17485]={"Dragon Claws +1",1,0,0,50092,4885}
items[17486]={"Stun Claws +1",1,0,0,52941,8100}
items[17487]={"Corrosive Claws",1,0,0,20500,3667}
items[17488]={"Cermet Claws +1",1,0,0,23000,6380}
items[17489]={"Gold Patas +1",1,0,0,56000,7962}
items[17490]={"Feral Fangs",1,0,0,9000,3770}
items[17493]={"Tropical Punches",1,0,0,3000,100}
items[17494]={"Trp. Punches +1",1,0,0,150000,110}
items[17495]={"San Dorian Cesti",1,0,0,2000,262}
items[17496]={"Kingdom Cesti",1,0,0,10000,321}
items[17497]={"Win. Baghnakhs",1,0,0,2000,301}
items[17498]={"Fed. Baghnakhs",1,0,0,13900,359}
items[17499]={"Bas. Knuckles",1,0,0,2000,264}
items[17500]={"Republic Knuckles",1,0,0,9000,316}
items[17501]={"T.m. Hooks +1",1,0,0,112295,4760}
items[17502]={"T.m. Hooks +2",1,0,0,290000,5185}
items[17505]={"Narasimhas Cesti",1,0,0,36765,5625}
items[17506]={"Vishnus Cesti",1,0,0,30000,3985}
items[17512]={"Hydro Baghnakhs",1,0,0,11000,1794}
items[17513]={"Hyd.baghnakhs +1",1,0,0,22000,1872}
items[17514]={"Hydro Claws",1,0,0,5000,3150}
items[17515]={"Hydro Claws +1",1,0,0,20000,4160}
items[17516]={"Hydro Patas",1,0,0,10000,2550}
items[17517]={"Hydro Patas +1",1,0,0,13530,3251}
items[17518]={"Manoples +1",1,0,0,127008,5501}
items[17520]={"Heavy Staff",1,0,0,15128,2310}
items[17521]={"Mahogany Pole +1",1,0,0,100852,7700}
items[17523]={"Quarterstaff",1,0,0,5000,1050}
items[17524]={"Footmans Staff",1,0,0,27400,6674}
items[17525]={"Ebony Pole +1",1,0,0,35431,5421}
items[17526]={"Mythic Pole +1",1,0,0,37310,6072}
items[17533]={"Whale Staff",1,0,0,20000,1920}
items[17534]={"Whale Staff +1",1,0,0,40000,2327}
items[17535]={"Windurstian Pole",1,0,0,4500,1228}
items[17536]={"Federation Pole",1,0,0,17900,4263}
items[17537]={"Windurstian Staff",1,0,0,10500,212}
items[17538]={"Federation Staff",1,0,0,20000,2780}
items[17539]={"Msk. Pole +1",1,0,0,89064,6970}
items[17540]={"Msk. Pole +2",1,0,0,178128,10625}
items[17541]={"Bastokan Staff",1,0,0,10000,212}
items[17542]={"Republic Staff",1,0,0,21000,270}
items[17543]={"Battle Staff",1,0,0,4438,679}
items[17544]={"Battle Staff +1",1,0,0,8876,848}
items[17545]={"Fire Staff",1,0,0,9000,7250}
items[17546]={"Vulcans Staff",1,0,0,385000,7975}
items[17547]={"Ice Staff",1,0,0,8000,7250}
items[17548]={"Aquilos Staff",1,0,0,252000,7975}
items[17549]={"Wind Staff",1,0,0,8500,7250}
items[17550]={"Austers Staff",1,0,0,363000,7975}
items[17551]={"Earth Staff",1,0,0,9000,7250}
items[17552]={"Terras Staff",1,0,0,347000,7975}
items[17553]={"Thunder Staff",1,0,0,9000,7250}
items[17554]={"Jupiters Staff",1,0,0,270000,7975}
items[17555]={"Water Staff",1,0,0,9500,7250}
items[17556]={"Neptunes Staff",1,0,0,360000,7975}
items[17557]={"Light Staff",1,0,0,8000,7250}
items[17558]={"Apollos Staff",1,0,0,355500,7975}
items[17559]={"Dark Staff",1,0,0,10000,7250}
items[17560]={"Plutos Staff",1,0,0,300000,7975}
items[17561]={"Revenging Staff",1,0,0,25783,3937}
items[17562]={"Rvg. Staff +1",1,0,0,51566,5250}
items[17568]={"Eight-sd. Pole +1",1,0,0,12000,1455}
items[17569]={"Iron-splitter",1,0,0,15000,3853}
items[17570]={"Iron-splitter +1",1,0,0,30000,4816}
items[17590]={"Primate Staff",1,0,0,40000,5737}
items[17591]={"Primate Staff +1",1,0,0,83167,13535}
items[17592]={"Kinkobo",1,0,0,35252,5737}
items[17596]={"Steel-splitter",1,0,0,23503,3825}
items[17600]={"Stun Knife +1",1,0,0,28000,10562}
items[17601]={"Demons Knife",1,0,0,3000,1900}
items[17602]={"Demons Knife +1",1,0,0,8000,2338}
items[17603]={"Cermet Kukri +1",1,0,0,57000,9256}
items[17604]={"Venom Kukri +1",1,0,0,54118,11570}
items[17605]={"Acid Dagger",1,0,0,6000,1717}
items[17606]={"Corrosive Dagger",1,0,0,10000,2003}
items[17607]={"Corrosive Baselard",1,0,0,33000,2669}
items[17608]={"Corrosive Knife",1,0,0,10000,2069}
items[17609]={"Cermet Knife +1",1,0,0,13530,7458}
items[17610]={"Bone Knife",1,0,0,1000,750}
items[17611]={"Bone Knife +1",1,0,0,4000,825}
items[17612]={"Beetle Knife",1,0,0,4000,1025}
items[17613]={"Beetle Knife +1",1,0,0,10000,1310}
items[17614]={"Stun Kukri +1",1,0,0,120000,5756}
items[17620]={"Misericorde +1",1,0,0,36413,5926}
items[17621]={"Gully +1",1,0,0,44000,2890}
items[17625]={"Ponderous Gully",1,0,0,29525,4805}
items[17628]={"Behemoth Knife",1,0,0,21000,4800}
items[17629]={"Behem. Knife +1",1,0,0,1000000,6000}
items[17630]={"Hawkers Knife",1,0,0,43000,4750}
items[17631]={"Hawkers Knife +1",1,0,0,570000,2502}
items[17632]={"Colichemarde +1",1,0,0,95944,11390}
items[17633]={"Rapier +1",1,0,0,30000,8307}
items[17634]={"Wasp Fleuret",1,0,0,55895,8552}
items[17635]={"Schwert +1",1,0,0,118954,11566}
items[17636]={"Jagdplaute +1",1,0,0,280000,11215}
items[17637]={"Wing Sword +1",1,0,0,199000,12091}
items[17638]={"Katzbalger +1",1,0,0,80000,10865}
items[17639]={"Cutlass +1",1,0,0,100000,15312}
items[17640]={"Ptm. Cutlass +1",1,0,0,248366,11741}
items[17641]={"Gold Sword +1",1,0,0,80000,10865}
items[17642]={"Hanger +1",1,0,0,80000,9988}
items[17645]={"Espadon +1",1,0,0,200000,3480}
items[17646]={"Carnage Sword",1,0,0,80000,8832}
items[17656]={"Verdun +1",1,0,0,78602,12792}
items[17657]={"Anelace +1",1,0,0,124048,12617}
items[17660]={"Kilij",1,0,0,16000,9975}
items[17663]={"Kilij +1",1,0,0,440000,9637}
items[17666]={"Jr.msk. Tuck +1",1,0,0,15000,5100}
items[17667]={"Jr.msk. Tuck +2",1,0,0,30000,5400}
items[17670]={"T.k. Sword +1",1,0,0,20295,8670}
items[17671]={"T.k. Sword +2",1,0,0,35000,10951}
items[17672]={"Bastokan Sword",1,0,0,4029,4028}
items[17673]={"Republic Sword",1,0,0,7000,4408}
items[17674]={"Cmb.cst.scmtr. +1",1,0,0,8688,7020}
items[17675]={"Cmb.cst.scmtr. +2",1,0,0,23500,10031}
items[17676]={"T.m. Espadon +1",1,0,0,16236,10200}
items[17677]={"T.m. Espadon +2",1,0,0,58050,12750}
items[17678]={"San Dorian Sword",1,0,0,1800,487}
items[17679]={"Kingdom Sword",1,0,0,11000,804}
items[17680]={"Msk. Sword +1",1,0,0,20000,6970}
items[17681]={"Msk. Sword +2",1,0,0,71716,10951}
items[17682]={"Sacred Sword",1,0,0,27529,5047}
items[17683]={"Sacred Degen",1,0,0,22663,5520}
items[17686]={"Spark Bilbo",1,0,0,10000,669}
items[17687]={"Spark Bilbo +1",1,0,0,20000,706}
items[17688]={"Spark Degen",1,0,0,34000,3024}
items[17689]={"Spark Degen +1",1,0,0,68000,6308}
items[17690]={"Spark Rapier",1,0,0,43235,6615}
items[17691]={"Spark Rapier +1",1,0,0,86470,11215}
items[17701]={"Shotel",1,0,0,9000,5888}
items[17702]={"Shotel +1",1,0,0,151000,7360}
items[17703]={"Pealing Anelace",1,0,0,62024,10094}
items[17704]={"Vulcan Sword",1,0,0,40000,1219}
items[17705]={"Vulcan Degen",1,0,0,13343,3250}
items[17706]={"Vulcan Blade",1,0,0,27051,6589}
items[17712]={"Kaskara +1",1,0,0,135488,12442}
items[17713]={"Macuahuitl",1,0,0,3000,2081}
items[17714]={"Macuahuitl +1",1,0,0,135000,2211}
items[17716]={"Macuahuitl -1",1,0,0,13000,2081}
items[17724]={"Darksteel Kilij",1,0,0,160000,13250}
items[17725]={"Darksteel Kilij +1",1,0,0,500000,11390}
items[17727]={"Adaman Kilij",1,0,0,1500000,10234}
items[17728]={"Adaman Kilij +1",1,0,0,3000000,12792}
items[17729]={"Vermin Slayer",1,0,0,144500,13500}
items[17730]={"Insect Slayer",1,0,0,380000,9112}
items[17731]={"Aquan Slayer",1,0,0,150000,9112}
items[17732]={"Marine Slayer",1,0,0,392000,9112}
items[17733]={"Dragon Slayer",1,0,0,1620000,10234}
items[17734]={"Wyrm Slayer",1,0,0,62884,10234}
items[17735]={"Demon Slayer",1,0,0,1670000,18750}
items[17736]={"Devil Slayer",1,0,0,62884,10234}
items[17739]={"Steel Kilij",1,0,0,40000,5775}
items[17740]={"Steel Kilij +1",1,0,0,300000,5256}
items[17746]={"Cermet Kilij",1,0,0,45842,7000}
items[17747]={"Cermet Kilij +1",1,0,0,91684,9813}
items[17761]={"Oberons Rapier",1,0,0,28492,4637}
items[17762]={"Erlkings Sword",1,0,0,28492,4637}
items[17763]={"Erlkings Blade",1,0,0,28880,4700}
items[17768]={"Yoto +1",1,0,0,12000,1350}
items[17769]={"Kororito +1",1,0,0,70000,3250}
items[17770]={"Mamushito +1",1,0,0,60000,1750}
items[17776]={"Hibari",1,0,0,4000,1032}
items[17777]={"Hibari +1",1,0,0,13000,1143}
items[17778]={"Muketsu",1,0,0,20000,2920}
items[17779]={"Muketsu +1",1,0,0,120000,3650}
items[17780]={"Kyofu",1,0,0,3500,1871}
items[17781]={"Kyofu +1",1,0,0,30000,2338}
items[17782]={"Reppu",1,0,0,10000,2958}
items[17783]={"Reppu +1",1,0,0,20165,3697}
items[17784]={"Keppu",1,0,0,37983,5800}
items[17785]={"Keppu +1",1,0,0,75966,4697}
items[17795]={"Sai",1,0,0,5000,2029}
items[17796]={"Sai +1",1,0,0,95000,2310}
items[17797]={"Seito",1,0,0,5401,607}
items[17800]={"Hosodachi +1",1,0,0,80000,4130}
items[17803]={"Zanbato +1",1,0,0,110000,6930}
items[17805]={"Kazaridachi +1",1,0,0,200000,9937}
items[17816]={"Kotetsu +1",1,0,0,30723,5000}
items[17817]={"Shinkotetsu",1,0,0,40204,6543}
items[17818]={"Kanesada +1",1,0,0,34163,5227}
items[17819]={"Shinkanesada",1,0,0,37418,5725}
items[17826]={"Messhikimaru",1,0,0,39797,6089}
items[17828]={"Koen",1,0,0,16582,3040}
items[17832]={"Shofar +1",1,0,0,40000,5162}
items[17833]={"Ebony Harp +1",1,0,0,22876,5941}
items[17834]={"Mythic Harp +1",1,0,0,13530,7318}
items[17835]={"San Dorian Horn",1,0,0,6000,1126}
items[17836]={"Kingdom Horn",1,0,0,15000,1407}
items[17837]={"Cyt. Anglica +1",1,0,0,25000,7022}
items[17844]={"Flute +2",1,0,0,10824,15}
items[17845]={"Traversiere +2",1,0,0,13530,2520}
items[17846]={"Cornette +2",1,0,0,57000,92}
items[17847]={"Crumhorn +2",1,0,0,40000,1947}
items[17848]={"Ebony Harp +2",1,0,0,30950,7426}
items[17849]={"Hellish Bugle",1,0,0,4902,750}
items[17850]={"Hellish Bugle +1",1,0,0,50000,957}
items[17860]={"Carrot Broth",12,0,60,44,14}
items[17861]={"F. Carrot Broth",12,0,0,444,46}
items[17862]={"Bug Broth",12,0,0,177,107}
items[17863]={"Qdv. Bug Broth",12,0,0,1000,231}
items[17864]={"Herbal Broth",12,0,108,55,22}
items[17865]={"S. Herbal Broth",12,0,0,544,111}
items[17866]={"Carrion Broth",12,0,301,301,107}
items[17867]={"C. Carrion Broth",12,0,0,834,231}
items[17868]={"Humus",12,0,0,500,77}
items[17869]={"Rich Humus",12,0,0,14000,97}
items[17870]={"Meat Broth",12,0,0,388,77}
items[17871]={"W. Meat Broth",12,0,0,888,215}
items[17872]={"Tree Sap",12,0,0,777,92}
items[17873]={"Scarlet Sap",12,0,0,4000,123}
items[17876]={"Fish Broth",12,0,90,55,29}
items[17877]={"Fish Oil Broth",12,0,0,744,109}
items[17882]={"Alchemist Water",12,0,0,5000,341}
items[17884]={"Sun Water",12,0,0,80000,1324}
items[17885]={"Grass. Broth",12,0,0,500,167}
items[17886]={"N. Grass. Broth",12,0,0,4500,308}
items[17887]={"Mole Broth",12,0,0,2000,412}
items[17888]={"L. Mole Broth",12,0,0,6500,40}
items[17889]={"Blood Broth",12,0,0,352,351}
items[17890]={"C. Blood Broth",12,0,0,5900,450}
items[17891]={"Antica Broth",12,0,0,1111,306}
items[17892]={"F. Antica Broth",12,0,0,4444,499}
items[17929]={"Bastokan Axe",1,0,0,6300,570}
items[17930]={"Republic Axe",1,0,0,19000,730}
items[17931]={"Cmb.cst. Axe +1",1,0,0,41942,7200}
items[17932]={"Cmb.cst. Axe +2",1,0,0,65000,7500}
items[17935]={"Tabarzin +1",1,0,0,76000,9580}
items[17942]={"Tomahawk",1,0,0,6000,825}
items[17943]={"Tomahawk +1",1,0,0,10000,1125}
items[17949]={"Furnace Tabarzin",1,0,0,74516,12127}
items[17954]={"Jolt Axe",1,0,0,8382,942}
items[17955]={"Plain Pick",1,0,0,1000,1}
items[17957]={"Navy Axe",1,0,0,21785,3994}
items[17966]={"Erlkings Tabar",1,0,0,28492,4637}
items[17968]={"Veldt Axe",1,0,0,11085,2700}
items[17972]={"San. Dagger",1,0,0,4950,2721}
items[17973]={"Kingdom Dagger",1,0,0,23000,2836}
items[17974]={"Bastokan Dagger",1,0,0,7000,1334}
items[17975]={"Republic Dagger",1,0,0,14000,1700}
items[17976]={"Windurstian Knife",1,0,0,6000,1366}
items[17977]={"Federation Knife",1,0,0,21600,1558}
items[17978]={"Windurstian Kukri",1,0,0,5000,2805}
items[17979]={"Federation Kukri",1,0,0,18000,3181}
items[17984]={"Spark Dagger",1,0,0,450,402}
items[17985]={"Spark Dagger +1",1,0,0,4387,493}
items[17986]={"Spark Baselard",1,0,0,13102,2402}
items[17987]={"Spark Baselard +1",1,0,0,26204,3002}
items[17988]={"Spark Kris",1,0,0,60000,6037}
items[17989]={"Spark Kris +1",1,0,0,120000,4755}
items[17990]={"Cmb.cst.dagger +1",1,0,0,26604,3840}
items[17991]={"Cmb.cst.dagger +2",1,0,0,53208,4170}
items[17992]={"Tritons Dagger",1,0,0,28708,4672}
items[18008]={"Hushed Dagger",1,0,0,2000,312}
items[18010]={"Melt Dagger",1,0,0,11836,1843}
items[18011]={"Melt Knife",1,0,0,11285,2069}
items[18012]={"Melt Baselard",1,0,0,15601,3800}
items[18013]={"Melt Kukri",1,0,0,12376,2269}
items[18014]={"Odorous Knife",1,0,0,0,0}
items[18016]={"Odorous Knife +1",1,0,0,0,0}
items[18022]={"Adaman Kris +1",1,0,0,110602,5840}
items[18023]={"Jambiya",1,0,0,29936,4872}
items[18024]={"Jambiya +1",1,0,0,59872,6090}
items[18029]={"Piercing Dagger",1,0,0,4295,241}
items[18030]={"Khimaira Jambiya",1,0,0,37636,6125}
items[18031]={"Amir Jambiya",1,0,0,29525,4805}
items[18032]={"Adder Jambiya",1,0,0,29525,4805}
items[18033]={"Adder Jambiya +1",1,0,0,59050,6006}
items[18035]={"Deathbone Knife",1,0,0,3387,825}
items[18036]={"Win. Scythe",1,0,0,12000,4750}
items[18037]={"Federation Scythe",1,0,0,35000,5030}
items[18038]={"Bastokan Scythe",1,0,0,3000,666}
items[18039]={"Republic Scythe",1,0,0,9750,2218}
items[18050]={"Mandibular Sickle",1,0,0,39000,10168}
items[18051]={"Antlion Sickle",1,0,0,22355,5445}
items[18054]={"Ivory Sickle",1,0,0,16000,5355}
items[18055]={"Ivory Sickle +1",1,0,0,350000,6693}
items[18058]={"Orichalcum Scythe",1,0,0,80000,22312}
items[18059]={"Tritons Scythe",1,0,0,53095,8641}
items[18060]={"Blizzard Scythe",1,0,0,53095,8641}
items[18062]={"Lucent Scythe",1,0,0,18080,2032}
items[18067]={"Keen Zaghnal",1,0,0,5534,622}
items[18068]={"San Dorian Spear",1,0,0,2500,1843}
items[18069]={"Kingdom Spear",1,0,0,8800,2316}
items[18070]={"San. Halberd",1,0,0,5000,4563}
items[18071]={"Kingdom Halberd",1,0,0,11000,5703}
items[18072]={"R.k. Lance +1",1,0,0,15000,9520}
items[18073]={"R.k. Lance +2",1,0,0,30000,14913}
items[18076]={"Spark Spear",1,0,0,1000,240}
items[18077]={"Spark Spear +1",1,0,0,9000,300}
items[18078]={"Spark Lance",1,0,0,7000,1444}
items[18079]={"Spark Lance +1",1,0,0,21851,4006}
items[18080]={"Spark Fork",1,0,0,10000,7755}
items[18081]={"Spark Fork +1",1,0,0,61572,9402}
items[18082]={"Barchha",1,0,0,46843,7167}
items[18083]={"Barchha +1",1,0,0,93686,8131}
items[18093]={"Couse",1,0,0,19000,4826}
items[18094]={"Couse +1",1,0,0,60000,6152}
items[18095]={"Dispel Couse",1,0,0,40000,4854}
items[18105]={"Orichalcum Lance",1,0,0,67500,20140}
items[18106]={"Tritons Lance",1,0,0,43448,7071}
items[18107]={"Ponderous Lance",1,0,0,43448,7071}
items[18108]={"Lucent Lance",1,0,0,17482,3205}
items[18110]={"Mezraq",1,0,0,1700166,10800}
items[18111]={"Mezraq +1",1,0,0,3400332,13770}
items[18115]={"Engetsuto",1,0,0,44548,7250}
items[18116]={"Engetsuto +1",1,0,0,89096,8248}
items[18117]={"Gimlet Spear",1,0,0,4456,250}
items[18118]={"Dark Mezraq",1,0,0,44000,9750}
items[18119]={"Dark Mezraq +1",1,0,0,800000,7071}
items[18122]={"Broach Lance",1,0,0,7091,1300}
items[18123]={"Thalassocrat",1,0,0,50693,8250}
items[18124]={"Thalassocrat +1",1,0,0,101386,10312}
items[18129]={"Dabo",1,0,0,58374,9500}
items[18130]={"Dabo +1",1,0,0,116748,8838}
items[18132]={"Cmb.cst.bmrng +1",1,0,0,20000,3120}
items[18133]={"Cmb.cst.bmrng +2",1,0,0,100000,3900}
items[18134]={"Jr.msk.chakram +1",1,0,0,16236,3720}
items[18135]={"Jr.msk.chakram +2",1,0,0,130000,4983}
items[18136]={"Morion Tathlum",12,0,0,30000,95}
items[18140]={"Phtm. Tathlum",12,0,0,60000,550}
items[18142]={"Shigeto Bow",1,0,0,32000,18550}
items[18143]={"Shigeto Bow +1",1,0,0,100000,19875}
items[18147]={"Culverin +1",1,0,0,1000000,5393}
items[18148]={"Acid Bolt",99,0,0,26,5}
items[18149]={"Sleep Bolt",99,0,0,40,5}
items[18150]={"Blind Bolt",99,0,0,28,5}
items[18151]={"Bloody Bolt",99,0,0,20,5}
items[18152]={"Venom Bolt",99,0,0,19,5}
items[18153]={"Holy Bolt",99,0,0,12,5}
items[18154]={"Beetle Arrow",99,0,0,10,1}
items[18155]={"Scorpion Arrow",99,0,0,10,5}
items[18156]={"Horn Arrow",99,0,0,10,9}
items[18157]={"Poison Arrow",99,0,0,30,7}
items[18158]={"Sleep Arrow",99,0,0,50,7}
items[18159]={"Demon Arrow",99,0,0,30,7}
items[18160]={"Spartan Bullet",99,0,0,82,15}
items[18168]={"Imperial Egg",1,0,0,190000,31500}
items[18169]={"Tsars Egg",1,0,0,25230,4106}
items[18178]={"Bodkin Arrow",99,0,0,50,7}
items[18197]={"Bhuj +1",1,0,0,30000,12066}
items[18200]={"Hydro Axe",1,0,0,0,2402}
items[18201]={"Hydro Axe +1",1,0,0,0,3055}
items[18202]={"Hydro Cutter",1,0,0,0,4622}
items[18203]={"Hydro Cutter +1",1,0,0,0,5777}
items[18204]={"Hydro Chopper",1,0,0,0,10175}
items[18205]={"Hydro Chopper +1",1,0,0,0,10026}
items[18207]={"Kheten",1,0,0,14000,4814}
items[18208]={"Kheten +1",1,0,0,85000,6042}
items[18214]={"Voulge",1,0,20762,15000,2966}
items[18215]={"Voulge +1",1,0,0,25000,3286}
items[18216]={"Twicer",1,0,0,25000,3712}
items[18218]={"Leucous Voulge",1,0,0,16000,6798}
items[18219]={"Lcs. Voulge +1",1,0,0,148000,8497}
items[18220]={"Prominence Axe",1,0,0,10000,900}
items[18223]={"Toporok",1,0,0,0,9925}
items[18224]={"Toporok +1",1,0,0,0,12406}
items[18225]={"Blizzard Toporok",1,0,0,0,18105}
items[18226]={"Darksteel Voulge",1,0,0,27000,7837}
items[18227]={"Dst. Voulge +1",1,0,0,0,9346}
items[18228]={"Battery",99,0,114,114,38}
items[18229]={"Kilo Battery",99,0,0,0,40}
items[18230]={"Mega Battery",99,0,0,10000,50}
items[18232]={"Hydro Pump",99,0,114,114,38}
items[18233]={"Kilo Pump",99,0,0,2000,40}
items[18234]={"Mega Pump",99,0,0,3000,50}
items[18236]={"Wind Fan",99,0,21,21,7}
items[18237]={"Kilo Fan",99,0,0,134,11}
items[18238]={"Mega Fan",99,0,0,0,13}
items[18258]={"Thr. Tomahawk",99,0,248,248,62}
items[18259]={"Angon",99,0,238,238,62}
items[18353]={"Adargas",1,0,0,67500,4160}
items[18354]={"Adargas +1",1,0,0,320000,3493}
items[18355]={"Hushed Baghnakhs",1,0,0,0,1130}
items[18357]={"Melt Claws",1,0,0,0,3068}
items[18361]={"Ponder. Manoples",1,0,0,0,10400}
items[18362]={"Sainti",1,0,0,70000,3271}
items[18363]={"Sainti +1",1,0,0,180012,4088}
items[18366]={"Gust Claymore",1,0,0,2000,1500}
items[18367]={"Gust Claymore +1",1,0,0,0,1912}
items[18368]={"Gust Sword",1,0,0,0,8060}
items[18369]={"Gust Sword +1",1,0,0,0,6671}
items[18370]={"Gust Tongue",1,0,0,0,17742}
items[18371]={"Gust Tongue +1",1,0,0,0,11227}
items[18375]={"Falx",1,0,37296,25000,5328}
items[18376]={"Falx +1",1,0,0,50000,5688}
items[18379]={"Vulcan Claymore",1,0,0,0,1116}
items[18381]={"Prominence Sword",1,0,0,0,3772}
items[18382]={"Darksteel Falx",1,0,0,35000,10937}
items[18383]={"Darksteel Falx +1",1,0,0,0,9275}
items[18384]={"Lucent Sword",1,0,0,0,2603}
items[18391]={"Sacred Mace",1,0,0,0,1944}
items[18392]={"Sacred Maul",1,0,0,0,1718}
items[18393]={"Sacred Wand",1,0,0,0,3037}
items[18402]={"Mana Wand",1,0,0,30000,180}
items[18403]={"High Mana Wand",1,0,0,40000,850}
items[18405]={"Jadagna",1,0,0,5000,1918}
items[18406]={"Jadagna +1",1,0,0,15667,2397}
items[18409]={"Jadagna -1",1,0,0,3000,1918}
items[18410]={"Melt Katana",1,0,0,0,1240}
items[18413]={"Hirenjaku",1,0,0,100000,5081}
items[18414]={"Hirenjaku +1",1,0,0,0,6351}
items[18415]={"Tojaku",1,0,0,0,5081}
items[18420]={"Hayabusa",1,0,0,0,9262}
items[18421]={"Hayabusa +1",1,0,0,0,6177}
items[18423]={"Izayoi",1,0,0,0,7000}
items[18424]={"Izayoi +1",1,0,0,0,6351}
items[18427]={"Hanafubuki",1,0,0,0,2993}
items[18431]={"Butachi",1,0,0,0,6634}
items[18432]={"Butachi +1",1,0,0,0,8292}
items[18439]={"Shirogatana",1,0,0,0,6453}
items[18440]={"Shirogatana +1",1,0,0,0,8066}
items[18444]={"Tsurugitachi",1,0,0,0,3362}
items[18452]={"Rindomaru",1,0,0,0,4700}
items[18481]={"Lucent Axe",1,0,0,0,4940}
items[18482]={"Amood",1,0,0,0,14355}
items[18483]={"Amood +1",1,0,0,0,12746}
items[18488]={"Assailants Axe",1,0,0,0,225}
items[18489]={"Dark Amood",1,0,0,200000,9157}
items[18490]={"Dark Amood +1",1,0,0,0,11446}
items[18493]={"Regiment Kheten",1,0,0,0,5104}
items[18495]={"Wootz Amood",1,0,0,0,12000}
items[18496]={"Wootz Amood +1",1,0,0,0,12746}
items[18505]={"Erlkings Kheten",1,0,0,0,4700}
items[18506]={"Tewhatewha",1,0,0,0,3000}
items[18509]={"Tewhatewha+1",1,0,0,0,0}
items[18531]={"Veldt Axe +1",1,0,0,0,0}
items[18586]={"Flexible Pole",1,0,0,0,447}
items[18591]={"Pastoral Staff",1,0,0,0,1087}
items[18601]={"Fay Crozier",1,0,0,0,4637}
items[18602]={"Fay Staff",1,0,0,0,4637}
items[18606]={"Passaddhi Staff",1,0,0,0,2937}
items[18611]={"Qi Staff",1,0,0,0,3524}
items[18615]={"Passaddhi Staff +1",1,0,0,0,3280}
items[18616]={"Qi Staff +1",1,0,0,0,3724}
items[18681]={"Aht Urhgan Dart",99,0,0,50,10}
items[18682]={"Lamian Kaman +1",1,0,0,760000,2732}
items[18687]={"Hexagun +1",1,0,0,740000,4802}
items[18688]={"Lamian Kaman -1",1,0,0,43000,2254}
items[18695]={"Cerberus Bow",1,0,0,0,5168}
items[18696]={"Paralysis Arrow",99,0,0,0,7}
items[18697]={"Marid Arrow",99,0,0,0,7}
items[18698]={"Water Arrow",99,0,0,0,21}
items[18699]={"Earth Arrow",99,0,0,0,21}
items[18700]={"Wind Arrow",99,0,0,0,21}
items[18701]={"Cerberus Bow +1",1,0,0,0,6588}
items[18704]={"Darksteel Hexagun",1,0,0,9000,1848}
items[18705]={"Dst. Hexagun +1",1,0,0,120000,2660}
items[18708]={"Snakeeye",1,0,0,0,5830}
items[18709]={"Snakeeye +1",1,0,0,0,5132}
items[18710]={"Seadog Gun",1,0,0,20000,3080}
items[18711]={"Seadog Gun +1",1,0,0,0,3695}
items[18713]={"Copper Bullet",99,0,0,19,5}
items[18715]={"Marss Hexagun",1,0,0,5000,3400}
items[18716]={"Marss Hexagun +1",1,0,0,45000,4250}
items[18723]={"Steel Bullet",99,0,0,122,36}
items[18726]={"Peiste Dart",99,0,0,0,38}
items[18730]={"Obsidian Arrow",99,0,0,0,24}
items[18731]={"Automaton Oil",12,0,50,50,10}
items[18732]={"Automat. Oil +1",12,0,250,250,50}
items[18733]={"Automat. Oil +2",12,0,500,500,100}
items[18736]={"Fay Gendawa",1,0,0,0,4700}
items[18737]={"Fane Hexagun",1,0,0,0,4637}
items[18743]={"Darksteel Sainti",1,0,0,90000,4407}
items[18744]={"Dst. Sainti +1",1,0,0,0,4832}
items[18745]={"Adaman Sainti",1,0,0,10000,4163}
items[18746]={"Gem Sainti",1,0,0,700000,4163}
items[18747]={"Smash Cesti",1,0,0,0,252}
items[18748]={"Hades Sainti",1,0,0,3500000,7837}
items[18749]={"Hades Sainti +1",1,0,0,0,9796}
items[18750]={"Black Adargas",1,0,0,59500,8002}
items[18751]={"Black Adargas +1",1,0,0,0,4461}
items[18755]={"Noble Himantes",1,0,0,0,1200}
items[18757]={"Gnole Sainti",1,0,0,0,2862}
items[18758]={"Gnole Sainti +1",1,0,0,0,4386}
items[18764]={"Oberons Knuckles",1,0,0,0,4637}
items[18765]={"Oberons Sainti",1,0,0,0,4637}
items[18766]={"Tyro Katars",1,0,0,0,1920}
items[18769]={"Severus Claws",1,0,0,0,0}
items[18772]={"Tyro Katars +1",1,0,0,0,0}
items[18773]={"Severus Claws +1",1,0,0,0,0}
items[18848]={"Brass Jadagna",1,0,0,40000,2358}
items[18849]={"Brass Jadagna +1",1,0,0,300000,3020}
items[18853]={"Spirit Maul",1,0,0,0,1718}
items[18858]={"Flanged Mace",1,0,0,0,5075}
items[18860]={"Flanged Mace +1",1,0,0,0,3900}
items[18868]={"Lady Bell",1,0,0,0,47}
items[18869]={"Lady Bell +1",1,0,0,0,56}
items[18870]={"Dweomer Maul",1,0,0,0,4637}
items[18873]={"Brise-os",1,0,0,0,0}
items[18874]={"Brise-os +1",1,0,0,0,0}
items[18941]={"Naigama",1,0,0,0,8286}
items[18942]={"Naigama +1",1,0,0,0,10357}
items[18945]={"Jet Sickle",1,0,0,0,10230}
items[18954]={"Ogre Sickle",1,0,0,0,4637}
items[18955]={"Dweomer Scythe",1,0,0,0,4637}
items[18956]={"Serpette",1,0,0,0,218}
items[18957]={"Smiting Scythe",1,0,0,0,4000}
items[18959]={"Serpette +1",1,0,0,0,253}
items[18960]={"Smiting Scythe +1",1,0,0,0,4400}
items[19009]={"Brass Grip",1,0,0,1000,75}
items[19010]={"Brass Grip +1",1,0,0,8000,100}
items[19011]={"Lizard Strap",1,0,0,500,123}
items[19012]={"Lizard Strap +1",1,0,0,8000,145}
items[19013]={"Mythril Grip",1,0,0,1210,1209}
items[19014]={"Mythril Grip +1",1,0,0,19000,1400}
items[19015]={"Raptor Strap",1,0,0,1000,519}
items[19016]={"Raptor Strap +1",1,0,0,15000,607}
items[19017]={"Bugard Strap",1,0,0,2000,705}
items[19018]={"Bugard Strap +1",1,0,0,14000,813}
items[19019]={"Platinum Grip",1,0,0,3900,1536}
items[19020]={"Platinum Grip +1",1,0,0,190000,1235}
items[19046]={"Reaver Grip",1,0,0,0,0}
items[19047]={"Reaver Grip +1",1,0,0,0,4262}
items[19103]={"Darksteel Jambiya",1,0,0,0,5200}
items[19104]={"Dst. Jambiya +1",1,0,0,0,4505}
items[19105]={"Thugs Jambiya",1,0,0,0,3168}
items[19106]={"Thugs Jambiya +1",1,0,0,0,2502}
items[19115]={"Fane Baselard",1,0,0,0,4637}
items[19116]={"Dweomer Knife",1,0,0,0,4700}
items[19117]={"Ogre Jambiya",1,0,0,0,4700}
items[19119]={"Ranging Knife",1,0,0,0,1032}
items[19127]={"Ranging Knife +1",1,0,0,0,1152}
items[19151]={"Bahadur",1,0,0,0,16250}
items[19152]={"Bahadur +1",1,0,0,0,11878}
items[19185]={"Automat. Oil +3",12,0,1000,0,200}
items[19200]={"Black Bolt",99,0,0,0,10}
items[19201]={"Electrum Bullet",99,0,0,0,25}
items[19206]={"Silver Cassandra",1,0,0,2500000,26500}
items[19207]={"Great Cassandra",1,0,0,0,4197}
items[19224]={"Musketoon",1,0,0,0,100}
items[19225]={"Musketoon +1",1,0,0,0,442}
items[19226]={"Blunderbuss",1,0,0,0,3606}
items[19227]={"Blunderbuss +1",1,0,0,0,4507}
items[19228]={"Paktong Bullet",99,0,0,0,10}
items[19229]={"Tin Bullet",99,0,0,0,5}
items[19231]={"Trackers Bow",1,0,0,0,3000}
items[19240]={"Aumoniere",1,0,0,0,6375}
items[19241]={"Trackers Bow +1",1,0,0,0,0}
items[19242]={"Aumoniere +1",1,0,0,0,0}
items[19251]={"Pet Roborant",99,0,300,0,44}
items[19252]={"Pet Poultice",99,0,250,0,38}
items[19275]={"Tsukumo",1,0,0,0,4637}
items[19276]={"Midare",1,0,0,0,2520}
items[19281]={"Midare +1",1,0,0,0,2570}
items[19303]={"Fay Lance",1,0,0,0,4700}
R{10001,0,{{1,1}},4096,{656,656,656,656},{649,649,649,649},{1,1,1,1},0}
R{20001,0,{{2,1}},4096,{642,642,642},{1884,1884,1884,1884},{1,1,1,1},2}
R{30001,0,{{3,1},{4,1},{7,1}},4099,{917,4497,13568},{5230,5231,5231,5231},{1,1,1,1},2}
R{40001,0,{{4,1}},4103,{917,2776},{2773,2773,2773,2773},{1,1,1,1},4}
R{50001,0,{{5,1}},4098,{888,888,888},{1883,1883,1883,1883},{1,2,3,4},2}
R{70001,0,{{7,1}},4101,{2203,2203,2343,4362,4509},{2209,2209,2209,2209},{2,4,6,8},3}
R{70002,0,{{7,1}},4103,{727,4378},{5575,5575,5575,5575},{4,6,9,12},3}
R{70003,0,{{7,1}},4101,{5465},{2397,2397,2397,2397},{1,1,1,1},3}
R{70004,0,{{7,1}},4101,{4290},{2397,2397,2397,2397},{1,1,1,1},3}
R{2,0,{{0,2}},4098,{688},{705,705,705,705},{1,2,3,4},0}
R{3,1986,{{0,2}},4098,{688,688,688,1657},{705,705,705,705},{3,6,9,12},2}
R{4,0,{{0,2}},4098,{708,917},{17345,17372,17844,17844},{1,1,1,1},0}
R{10002,0,{{1,2}},4096,{640,640,640,641},{649,649,649,649},{1,1,1,1},0}
R{10003,0,{{1,2}},4102,{14117},{12960,12951,12951,12951},{1,1,1,1},0}
R{20003,0,{{2,2}},4098,{768,768},{1214,1214,1214,1214},{6,8,10,12},0}
R{30003,2011,{{3,2}},4098,{840,840,840,840,840,840,2145},{1221,1221,1221,1221},{18,24,30,36},2}
R{30004,0,{{3,2}},4098,{840,840},{1221,1221,1221,1221},{6,8,10,12},0}
R{40002,2018,{{4,2}},4103,{505,505,505,635,635,635,2129,4509},{850,850,850,850},{3,3,3,3},2}
R{40003,0,{{4,2}},4103,{505,635,4509},{850,850,850,850},{1,1,1,1},0}
R{40004,0,{{4,2}},4103,{505,695,4509},{850,850,850,850},{1,1,1,1},0}
R{40006,2016,{{4,2}},4103,{505,635,1643,1643,1647,4509},{870,870,870,870},{1,1,1,1},2}
R{40007,2016,{{4,2}},4103,{505,695,1643,1646,1647,4509},{1977,1977,1977,1977},{1,1,1,1},2}
R{40008,2016,{{4,2}},4103,{505,635,1643,1646,1647,4509},{1977,1977,1977,1977},{1,1,1,1},2}
R{40009,2016,{{4,2}},4103,{505,695,1643,1643,1647,4509},{870,870,870,870},{1,1,1,1},2}
R{50002,2025,{{5,2}},4098,{880,1642,1644,1648},{2141,2141,2141,2141},{1,1,1,1},2}
R{60004,0,{{6,2}},4100,{950},{4509,4509,4509,4509},{3,6,9,12},0}
R{70005,0,{{7,2}},4096,{629},{4415,4334,4334,4334},{1,1,1,1},0}
R{70006,0,{{7,2}},4097,{4365,4365,4365},{5672,5673,5673,5673},{3,3,3,3},4}
R{5,0,{{0,3}},4099,{705,1214,1221},{17330,17330,17330,17330},{33,66,99,99},0}
R{6,0,{{0,3}},4098,{689},{706,706,706,706},{1,2,3,4},0}
R{7,1986,{{0,3}},4098,{689,689,689,1657},{706,706,706,706},{3,6,9,12},2}
R{10004,0,{{1,3}},4096,{648,649},{16448,16492,16492,16492},{1,1,1,1},0}
R{10005,0,{{1,3}},4096,{641,1232,1232,1232,1232,1232,1232},{649,649,649,649},{1,1,1,1},0}
R{20004,0,{{2,3}},4096,{640,640,640,640},{648,648,648,648},{1,1,1,1},0}
R{30005,2010,{{3,3}},4100,{833,833,833,833,833,833,2128},{817,817,817,817},{3,3,3,3},2}
R{30006,0,{{3,3}},4100,{833,833},{817,817,817,817},{1,1,1,1},0}
R{40010,0,{{4,3}},4099,{825,850,850},{14068,14069,14069,14069},{1,1,1,1},0}
R{40011,0,{{4,3}},4099,{715,850,850},{16385,16690,16690,16690},{1,1,1,1},0}
R{50003,0,{{5,3}},4098,{888,888},{13313,13314,13314,13314},{1,1,1,1},0}
R{60005,0,{{6,3}},4101,{951,4431,4509},{4148,4148,4148,4148},{1,2,3,4},0}
R{60006,2035,{{6,3}},4101,{951,951,951,2131,4431,4431,4431,4509},{4148,4148,4148,4148},{3,6,9,12},2}
R{70007,0,{{7,3}},4101,{4389,4389,4389,4389},{17860,17861,17861,17861},{4,2,4,8},1}
R{70008,0,{{7,3}},4098,{4472},{16993,16993,16993,16993},{1,1,1,1},0}
R{70009,0,{{7,3}},4096,{936,4358},{5737,5737,5737,5737},{1,1,1,1},0}
R{70010,0,{{7,3}},4096,{926,4370},{5738,5738,5738,5738},{1,1,1,1},0}
R{70011,0,{{7,3}},4101,{4370,4570},{5739,5739,5739,5739},{1,1,1,1},0}
R{8,0,{{0,4}},4098,{705,768,840,840},{17318,17318,17318,17318},{33,66,99,99},0}
R{10006,0,{{1,4},{4,3}},4099,{660,850,850},{12448,12463,12463,12463},{1,1,1,1},0}
R{10007,0,{{1,4}},4102,{14242},{12832,12823,12823,12823},{1,1,1,1},0}
R{10008,0,{{1,4}},4096,{649},{660,660,660,660},{1,1,1,1},0}
R{10009,1995,{{1,4}},4096,{649,649,649,649,649,649,2144},{660,660,660,660},{6,6,6,6},2}
R{20005,0,{{2,4}},4096,{640,1230,1230,1230,1230,1230,1230},{648,648,648,648},{1,1,1,1},0}
R{30007,0,{{3,4}},4099,{817,817,817},{824,824,824,824},{1,1,1,1},0}
R{40012,0,{{4,4}},4098,{505,505},{832,832,832,832},{1,1,1,1},0}
R{50006,0,{{5,4}},4098,{880},{12505,13825,13825,13825},{1,1,1,1},0}
R{60007,0,{{6,4}},4103,{635,635,4361,4509},{929,929,929,929},{2,4,6,8},0}
R{60008,0,{{6,4}},4103,{695,4361,4509},{929,929,929,929},{1,2,4,6},0}
R{60009,0,{{6,4}},4103,{695,4509,5128,5128},{929,929,929,929},{2,4,6,8},0}
R{60010,0,{{6,4}},4103,{635,4509,5128,5128},{929,929,929,929},{2,4,6,8},0}
R{60011,0,{{6,4}},4103,{2156,4509,5448,5448},{929,929,929,929},{2,4,6,8},3}
R{60012,0,{{6,4}},4103,{695,4509,5448,5448},{929,929,929,929},{2,4,6,8},3}
R{70012,0,{{7,4}},4096,{4362,4509},{4409,4532,4532,4532},{1,1,1,1},0}
R{9,0,{{0,5}},4098,{691},{708,708,708,708},{1,2,3,4},0}
R{10,1986,{{0,5}},4098,{691,691,691,1657},{708,708,708,708},{3,6,9,12},2}
R{11,0,{{0,5}},4099,{1134,1134,2778},{2775,2775,2775,2775},{1,1,1,1},4}
R{10010,0,{{1,5}},4096,{649,715},{16465,16491,16491,16491},{1,1,1,1},0}
R{10011,0,{{0,2},{1,5}},4096,{649,708},{605,605,605,605},{1,2,3,4},0}
R{10012,0,{{0,2},{1,5}},4096,{649,715,824},{1020,1020,1020,1020},{1,2,3,4},0}
R{10013,0,{{1,5},{4,3}},4099,{660,850},{12704,12695,12695,12695},{1,1,1,1},0}
R{20007,0,{{2,5}},4096,{648,648},{13454,13492,13492,13492},{1,1,1,1},0}
R{30009,0,{{3,5}},4098,{817,824,824},{12464,12471,12471,12471},{1,1,1,1},0}
R{40014,0,{{4,5}},4098,{850},{12440,12542,12542,12542},{1,1,1,1},0}
R{40015,0,{{4,5}},4099,{672,824,850,850},{14169,14170,14170,14170},{1,1,1,1},0}
R{50005,0,{{5,5}},4098,{5131,5131},{1883,1883,1883,1883},{1,2,3,4},2}
R{60013,0,{{6,5}},4103,{635,635,4304,4509},{929,929,929,929},{2,4,6,8},0}
R{60014,0,{{6,5}},4103,{2156,2156,4509,5455},{929,929,929,929},{2,4,6,8},3}
R{60015,2035,{{6,5}},4096,{2131,2164,2164,2164,2164,4509},{913,913,913,913},{4,6,8,10},3}
R{60017,2035,{{6,5}},4096,{912,912,912,912,912,912,2131,4509},{913,913,913,913},{2,4,6,8},2}
R{60018,0,{{6,5}},4096,{2164,2164,4509},{913,913,913,913},{2,3,4,5},3}
R{60019,0,{{6,5}},4096,{912,912,912,4509},{913,913,913,913},{1,2,3,4},0}
R{70013,0,{{7,5}},4096,{768,768,768,4509},{4455,4592,4592,4592},{1,1,1,1},0}
R{13,0,{{0,6}},4098,{708,840},{17049,17087,17087,17087},{1,1,1,1},0}
R{10015,0,{{1,6}},4096,{649,649,850},{16535,16623,16623,16623},{1,1,1,1},0}
R{10016,0,{{0,2},{1,6}},4096,{649,660,715},{16390,16440,16440,16440},{1,1,1,1},0}
R{20009,0,{{2,6}},4098,{2531},{2546,2546,2546,2546},{6,8,10,12},4}
R{30011,0,{{3,6}},4099,{817,824,824,834,834},{12720,12773,12773,12773},{1,1,1,1},0}
R{40016,0,{{4,6}},4099,{672,850,850,850},{12952,12971,12971,12971},{1,1,1,1},0}
R{50509,0,{{5,6}},4100,{4477},{864,1587,1587,1587},{12,1,2,4},0}
R{60020,0,{{4,1},{6,6}},4099,{879,1656,4109},{13683,13683,13683,13683},{1,1,1,1},3}
R{60021,0,{{6,6}},4097,{936,4509,4509},{1164,1164,1164,1164},{10,20,50,99},1}
R{60022,0,{{4,1},{6,6}},4099,{850,1656,4109},{13683,13683,13683,13683},{1,1,1,1},2}
R{70015,0,{{7,6}},4096,{622,4358},{4371,4516,4516,4516},{1,1,1,1},0}
R{70016,0,{{7,6}},4096,{4509,4570},{4409,4532,4532,4532},{1,1,1,1},0}
R{75527,0,{{6,6}},4103,{929,2777},{2774,2774,2774,2774},{1,1,1,1},4}
R{14,0,{{0,7},{1,2}},4099,{660,706,706},{12289,12333,12333,12333},{1,1,1,1},0}
R{15,0,{{0,7}},4099,{706,706,706,706},{22,22,22,22},{1,1,1,1},0}
R{10017,0,{{0,2},{1,7}},4096,{649,649,715},{16640,16646,16646,16646},{1,1,1,1},0}
R{10019,0,{{1,7},{4,3}},4099,{660,660,850,850},{12960,12951,12951,12951},{1,1,1,1},0}
R{20010,0,{{2,7}},4098,{648},{12496,12526,12526,12526},{1,1,1,1},0}
R{30013,0,{{3,7}},4099,{818,824,824,824},{12976,13030,13030,13030},{1,1,1,1},0}
R{40017,0,{{4,7}},4099,{817,856,856,856,856,856},{13594,13599,13599,13599},{1,1,1,1},0}
R{50008,0,{{5,7}},4098,{2141,12505},{15268,15268,15268,15268},{1,1,1,1},2}
R{50009,0,{{5,7}},4098,{864,888},{13442,13494,13494,13494},{1,1,1,1},0}
R{60023,0,{{6,7}},4096,{856,880,880,4509},{937,937,937,937},{1,2,3,4},0}
R{60024,2035,{{6,7}},4096,{856,856,880,880,880,880,2131,4509},{937,937,937,937},{2,4,6,8},2}
R{60025,0,{{6,7}},4101,{612,4368,4447},{4162,4162,4162,4162},{1,2,3,4},0}
R{60026,2034,{{6,7}},4101,{612,1643,1646,1648,4368,4447},{5298,5298,5298,5298},{1,2,3,4},2}
R{60027,0,{{6,7}},4101,{612,2507,4447},{4162,4162,4162,4162},{1,2,3,4},0}
R{70017,0,{{7,7}},4101,{4382,4382,4571,4571},{17864,17865,17865,17865},{4,2,4,8},1}
R{70018,0,{{7,7}},4096,{621,626,4356,4390,5684,5688},{5686,5687,5687,5687},{1,1,1,1},4}
R{70019,0,{{7,7}},4098,{4383},{17394,17394,17394,17394},{1,1,1,1},0}
R{70020,0,{{7,7}},4098,{5453},{17394,17394,17394,17394},{1,1,1,1},0}
R{17,0,{{0,8}},4098,{715,715},{17095,17122,17122,17122},{1,1,1,1},0}
R{18,1986,{{0,8}},4098,{698,698,698,1657},{715,715,715,715},{3,6,9,12},2}
R{19,1984,{{0,8}},4098,{698,1641,1642,1647},{1671,1671,1671,1671},{1,1,1,1},2}
R{21,0,{{0,8}},4098,{698},{715,715,715,715},{1,2,3,4},0}
R{10020,0,{{0,3},{1,8}},4096,{649,649,708},{1021,1021,1021,1021},{1,2,3,4},0}
R{10021,0,{{1,8},{5,2}},4096,{649,649,893},{16530,16624,16624,16624},{1,1,1,1},0}
R{10022,0,{{0,6},{1,8}},4096,{649,649,715,824},{16768,16778,16778,16778},{1,1,1,1},0}
R{20011,0,{{2,8}},4096,{650,650,744},{16551,16801,16801,16801},{1,1,1,1},0}
R{20013,0,{{2,8}},4096,{2417,2417,2417,2417},{2418,2418,2418,2418},{1,1,1,1},3}
R{30015,0,{{3,8}},4099,{817,824,824},{13583,13605,13605,13605},{1,1,1,1},0}
R{40018,0,{{4,8}},4099,{850,16691},{17495,17496,17496,17496},{1,1,1,1},1}
R{40019,0,{{4,8}},4099,{824,850,850},{12696,12784,12784,12784},{1,1,1,1},0}
R{50010,2025,{{5,8}},4098,{888,1642,1644,1648},{2234,2234,2234,2234},{1,1,1,1},3}
R{60028,0,{{6,8}},4100,{4509,4565,4565},{4162,4162,4162,4162},{1,2,3,4},0}
R{60029,2034,{{6,8}},4100,{1643,1646,1648,4509,4565,4565},{5298,5298,5298,5298},{1,2,3,4},2}
R{60030,0,{{6,8}},4100,{914,4443},{4162,4162,4162,4162},{2,4,6,8},0}
R{60031,0,{{6,8}},4100,{914,5447},{4162,4162,4162,4162},{2,4,6,8},3}
R{70021,0,{{7,8}},4099,{621,625,4364,4366,4380,4390},{4355,4266,4266,4266},{1,1,1,1},0}
R{70022,0,{{7,8}},4101,{4363,4370},{2389,2389,2389,2389},{1,1,1,1},3}
R{70023,0,{{7,8}},4101,{4363,5575},{2390,2390,2390,2390},{1,1,1,1},3}
R{70024,0,{{7,8}},4101,{2273,4363},{2391,2391,2391,2391},{1,1,1,1},3}
R{22,0,{{0,9}},4103,{623,690},{17868,17869,17869,17869},{2,1,1,1},0}
R{23,0,{{0,9}},4098,{715},{17024,17137,17137,17137},{1,1,1,1},0}
R{25,0,{{0,9}},4099,{705,1215,1222},{17319,17319,17319,17319},{33,66,99,99},0}
R{10023,0,{{1,9}},4098,{660,850},{12432,12487,12487,12487},{1,1,1,1},0}
R{10024,0,{{1,9},{4,3}},4099,{660,824,850},{12832,12823,12823,12823},{1,1,1,1},0}
R{20014,0,{{2,9}},4096,{648,650},{12472,12527,12527,12527},{1,1,1,1},0}
R{20015,0,{{2,9}},4096,{640,640,640,642},{650,650,650,650},{1,1,1,1},0}
R{30018,0,{{3,9}},4099,{817,824,824,850},{12848,12896,12896,12896},{1,1,1,1},0}
R{40020,0,{{4,9}},4099,{824,824,850,850},{12824,12908,12908,12908},{1,1,1,1},0}
R{50012,0,{{1,3},{5,9}},4099,{660,856,880,880,880},{16405,17476,17476,17476},{1,1,1,1},0}
R{60032,0,{{6,9}},4100,{4566,4566},{943,943,943,943},{1,2,3,4},0}
R{60033,0,{{6,9}},4101,{913,16535},{16600,16610,16610,16610},{1,1,1,1},0}
R{60034,0,{{6,9}},4100,{629,629},{2215,2215,2215,2215},{1,2,3,4},3}
R{70025,0,{{7,9}},4096,{936,4472,4509},{4535,4338,4338,4338},{1,1,1,1},0}
R{70026,0,{{7,9}},4099,{631,4358,4509,4570},{17016,17016,17016,17016},{12,12,12,12},0}
R{26,0,{{0,10}},4102,{485},{17391,17391,17391,17391},{1,1,1,1},0}
R{27,0,{{0,10},{5,2}},4098,{715,817,882},{16832,16862,16862,16862},{1,1,1,1},0}
R{28,0,{{0,10},{1,4},{2,6},{6,7}},4102,{649,706,1156,1886,1887,1894,4310,4311},{103,103,103,103},{1,1,1,1},2}
R{30,0,{{0,10}},4098,{715,891},{17088,17123,17123,17123},{1,1,1,1},0}
R{10025,0,{{1,10}},4096,{649,649,649},{17034,17086,17086,17086},{1,1,1,1},0}
R{10026,0,{{1,10}},4098,{660},{672,672,672,672},{1,1,1,1},0}
R{20016,0,{{2,10}},4096,{642,1231,1231,1231,1231,1231,1231},{650,650,650,650},{1,1,1,1},0}
R{20017,1995,{{2,10}},4096,{2144,2418,2418,2418,2418,2418,2418},{2419,2419,2419,2419},{6,6,6,6},3}
R{20018,0,{{2,10}},4099,{650,12448},{12449,12528,12528,12528},{1,1,1,1},0}
R{20019,0,{{2,10}},4096,{2418},{2419,2419,2419,2419},{1,1,1,1},3}
R{30020,0,{{3,10}},4099,{817,824,824,824,824,834,834,834},{12592,12591,12591,12591},{1,1,1,1},0}
R{30021,0,{{3,10}},4099,{817,824,825,825},{14290,14291,14291,14291},{1,1,1,1},0}
R{40022,0,{{4,10}},4099,{850,850,850,852},{12568,12599,12599,12599},{1,1,1,1},0}
R{40501,0,{{4,10}},4103,{878,878,878,2129,2156,2156,2156,4509},{879,879,879,879},{3,3,3,3},3}
R{50011,2026,{{5,10}},4098,{880,880,880,880,880,880,2130},{1215,1215,1215,1215},{18,24,30,36},2}
R{50013,0,{{5,10}},4098,{880,880},{1215,1215,1215,1215},{6,8,10,12},0}
R{50014,0,{{0,2},{5,10}},4098,{705,841,841,880,880,880},{17319,17319,17319,17319},{33,66,99,99},0}
R{50016,0,{{5,10}},4098,{2234,13442},{15782,15782,15782,15782},{1,1,1,1},3}
R{60035,0,{{6,10}},4098,{633,636,638},{4166,4166,4166,4166},{1,2,3,4},0}
R{60036,2035,{{6,10}},4098,{633,633,636,636,638,638,2131},{4166,4166,4166,4166},{2,4,6,8},2}
R{60037,0,{{6,10}},4103,{635,635,4474,4509},{929,929,929,929},{6,8,10,12},2}
R{70027,0,{{7,10}},4101,{4392,4392,4392,4392},{4422,4422,4422,4422},{1,1,1,1},0}
R{70029,0,{{7,10}},4097,{612,936,4509,5575},{5576,5576,5576,5576},{1,1,1,1},3}
R{75528,0,{{6,10}},4099,{2773,2773,2774,2774,2775,4162},{2782,2782,2782,2782},{1,1,1,1},4}
R{75529,0,{{6,10}},4099,{2773,2773,2774,2774,2775,4157},{2779,2779,2779,2779},{1,1,1,1},4}
R{75530,0,{{6,10}},4099,{2773,2773,2774,2774,2775,4163},{2780,2780,2780,2780},{1,1,1,1},4}
R{75531,0,{{6,10}},4099,{2773,2773,2774,2774,2775,4161},{2781,2781,2781,2781},{1,1,1,1},4}
R{502,0,{{0,11}},4102,{487},{17389,17389,17389,17389},{1,1,1,1},0}
R{503,0,{{0,11}},4098,{715,850},{12984,12983,12983,12983},{1,1,1,1},0}
R{504,0,{{0,11},{2,2}},4099,{661,708,708},{12290,12330,12330,12330},{1,1,1,1},0}
R{10501,0,{{1,11},{4,3}},4099,{660,660,660,850,850},{12576,12607,12607,12607},{1,1,1,1},0}
R{10502,0,{{1,11}},4099,{672,672,818,12696},{12688,12768,12768,12768},{1,1,1,1},0}
R{20501,0,{{2,11}},4096,{650},{661,661,661,661},{1,1,1,1},0}
R{20502,1995,{{2,11}},4096,{650,650,650,650,650,650,2144},{661,661,661,661},{6,6,6,6},2}
R{30502,2010,{{3,11}},4100,{834,834,834,834,834,834,2128},{818,818,818,818},{3,3,3,3},2}
R{30503,0,{{3,11}},4100,{834,834},{818,818,818,818},{1,1,1,1},0}
R{30504,0,{{3,11}},4098,{824,824},{12456,12534,12534,12534},{1,1,1,1},0}
R{40502,0,{{4,11}},4098,{850,850},{12992,13037,13037,13037},{1,1,1,1},0}
R{40503,0,{{1,4},{4,11}},4099,{672,850,850,856},{1655,1655,1655,1655},{1,1,1,1},2}
R{60501,0,{{6,11}},4098,{2270},{2271,2271,2271,2271},{1,1,1,1},3}
R{60502,0,{{6,11}},4096,{582,4149},{1230,1234,1233,1225},{12,9,6,3},1}
R{60503,0,{{6,11}},4100,{925,925},{943,943,943,943},{1,2,3,4},0}
R{70501,0,{{7,11}},4101,{1111,4358,4358,16995},{17866,17867,17867,17867},{4,2,4,8},1}
R{70502,0,{{7,11}},4097,{5566},{5567,5574,5574,5574},{1,1,1,1},3}
R{70503,0,{{7,11}},4101,{2201,2201,2343,4362,4509},{2208,2208,2208,2208},{2,4,6,8},3}
R{70504,0,{{7,11}},4098,{4360},{17392,17392,17392,17392},{2,2,2,2},0}
R{70505,0,{{7,11}},4098,{5449},{17392,17392,17392,17392},{2,2,2,2},0}
R{70506,0,{{7,11}},4098,{5963},{17392,17392,17392,17392},{2,2,2,2},0}
R{506,1986,{{0,12}},4098,{697,697,697,1657},{714,714,714,714},{3,6,9,12},2}
R{507,0,{{0,12}},4100,{627,694},{17872,17873,17873,17873},{2,1,1,1},1}
R{508,0,{{0,12}},4098,{697},{714,714,714,714},{1,2,3,4},0}
R{509,0,{{0,12},{1,3}},4099,{649,715,817},{17216,17228,17228,17228},{1,1,1,1},0}
R{10503,0,{{1,12}},4096,{648,649,649},{17059,17111,17111,17111},{1,1,1,1},0}
R{20503,0,{{2,12}},4099,{650,12704},{12705,12770,12770,12770},{1,1,1,1},0}
R{20504,0,{{2,12}},4096,{650,16640},{16641,16661,16661,16661},{1,1,1,1},0}
R{30505,0,{{3,12}},4099,{768,768,818,824,825},{12728,12744,12744,12744},{1,1,1,1},0}
R{30506,0,{{0,3},{3,12}},4099,{706,817,824,824},{12712,12774,12774,12774},{1,1,1,1},0}
R{30507,0,{{3,12}},4099,{818,818,818},{825,825,825,825},{1,1,1,1},0}
R{30508,2009,{{3,12}},4099,{818,818,818,1644,1646,1648},{2138,2138,2138,2138},{1,1,1,1},2}
R{30509,2008,{{3,12}},4099,{818,818,818,1644,1646,1647},{1963,1963,1963,1963},{1,1,1,1},2}
R{40504,0,{{4,12}},4103,{878,2156,4509},{879,879,879,879},{1,1,1,1},3}
R{40505,0,{{4,12}},4098,{680,852},{13193,13191,13191,13191},{1,1,1,1},0}
R{40506,2016,{{4,12}},4099,{2230,2232,12824},{15610,15610,15610,15610},{1,1,1,1},3}
R{40507,0,{{4,12}},4098,{852,852},{19011,19012,19012,19012},{1,1,1,1},3}
R{50501,0,{{2,3},{5,12}},4098,{650,880,880},{13321,13362,13362,13362},{1,1,1,1},0}
R{60504,0,{{6,12}},4100,{4403,4403},{943,943,943,943},{1,2,3,4},0}
R{70507,0,{{7,12}},4098,{912,912,912,912},{4370,4370,4370,4370},{4,6,9,12},0}
R{510,1986,{{0,13}},4098,{695,695,695,1657},{712,712,712,712},{3,6,9,12},2}
R{511,1984,{{0,13}},4098,{695,1644,1646,1647},{2132,2132,2132,2132},{1,1,1,1},2}
R{512,0,{{0,13}},4098,{714,714},{17096,17124,17124,17124},{1,1,1,1},0}
R{513,0,{{0,13}},4098,{695},{712,712,712,712},{1,2,3,4},0}
R{514,0,{{0,13}},4099,{715,17103},{17535,17536,17536,17536},{1,1,1,1},1}
R{10504,0,{{1,13}},4099,{672,672,818,12952},{12944,13024,13024,13024},{1,1,1,1},0}
R{20505,0,{{2,13}},4098,{661},{673,673,673,673},{1,1,1,1},0}
R{20506,0,{{2,13}},4096,{650,16448},{16449,16740,16740,16740},{1,1,1,1},0}
R{30510,0,{{3,13}},4098,{840,840,891,937},{17307,17307,17307,17307},{8,16,20,24},0}
R{30512,0,{{3,13}},4099,{818,824,825,834},{12736,12775,12775,12775},{1,1,1,1},0}
R{40508,0,{{4,13}},4098,{680,850},{13192,13210,13210,13210},{1,1,1,1},0}
R{50503,0,{{5,13}},4096,{898,898,4509},{1111,1111,1111,1111},{1,2,3,4},0}
R{60505,0,{{6,13}},4101,{937,4162,16449},{16495,16508,16508,16508},{1,1,1,1},0}
R{70508,0,{{6,5},{7,13}},4097,{1522,1522,1522,1522,1522,1522,1522,1522},{622,622,622,622},{9,12,12,12},0}
R{70509,0,{{7,13}},4098,{4483},{17393,17393,17393,17393},{6,6,6,6},0}
R{515,0,{{0,14}},4098,{712,817},{17391,17391,17391,17391},{1,1,1,1},0}
R{516,0,{{0,14}},4098,{712,846},{17050,17138,17138,17138},{1,1,1,1},0}
R{517,0,{{0,14}},4098,{715,17028},{17444,17445,17445,17445},{1,1,1,1},1}
R{518,0,{{0,14},{1,3}},4099,{649,721,721,728,2771},{372,372,372,372},{1,1,1,1},4}
R{519,0,{{0,14},{1,3}},4099,{649,721,721,728,2772},{373,373,373,373},{1,1,1,1},4}
R{520,0,{{0,14},{1,3}},4099,{649,721,721,728,2770},{371,371,371,371},{1,1,1,1},4}
R{10505,0,{{1,14}},4098,{649},{1211,1211,1211,1211},{6,8,10,12},0}
R{10506,0,{{1,14}},4096,{649,649,710},{17042,17144,17144,17144},{1,1,1,1},0}
R{20507,0,{{2,14}},4099,{661,12960},{12961,13027,13027,13027},{1,1,1,1},0}
R{20508,0,{{2,14}},4096,{650,16390},{16391,16689,16689,16689},{1,1,1,1},0}
R{20509,0,{{2,14}},4098,{2531,2531},{2547,2547,2547,2547},{6,8,10,12},4}
R{30513,0,{{3,14}},4099,{818,824,824,824,825,850},{13806,13807,13807,13807},{1,1,1,1},0}
R{30515,0,{{3,14}},4099,{818,824,825,825},{12856,12897,12897,12897},{1,1,1,1},0}
R{30516,0,{{3,14}},4098,{824,824,824,850},{12968,13031,13031,13031},{1,1,1,1},0}
R{40509,0,{{4,14}},4099,{825,852,852},{14070,14071,14071,14071},{1,1,1,1},0}
R{40510,0,{{4,14}},4098,{878,878},{2315,2315,2315,2315},{1,1,1,1},3}
R{40511,0,{{4,14}},4099,{817,852,869},{13592,13608,13608,13608},{1,1,1,1},0}
R{50504,0,{{5,14}},4099,{880,16442},{17497,17498,17498,17498},{1,1,1,1},1}
R{50505,0,{{2,14},{5,14}},4098,{650,880},{17344,17369,17369,17846},{1,1,1,1},0}
R{60506,0,{{6,14}},4101,{913,913,16565},{16572,16611,16611,16611},{1,1,1,1},0}
R{60508,0,{{6,14}},4098,{2464,4509,4509,4509,4509},{5165,5165,5165,5165},{1,2,3,4},4}
R{70510,0,{{7,14}},4096,{610,629,633,936},{4408,5181,5181,5181},{4,6,9,12},0}
R{70511,0,{{7,14}},4096,{610,611,615,936,2236,4370,5575},{5657,5657,5657,5657},{33,33,66,99},4}
R{521,0,{{0,15}},4098,{712,817,824},{17152,17175,17175,17175},{1,1,1,1},0}
R{522,0,{{0,15}},4099,{715,1211},{17339,17339,17339,17339},{33,66,99,99},0}
R{523,1987,{{0,15}},4099,{715,715,715,1211,1211,1211,1657},{17339,17339,17339,17339},{99,99,99,99},2}
R{524,0,{{0,15}},4098,{704,817},{17389,17389,17389,17389},{1,1,1,1},0}
R{10507,0,{{1,15}},4102,{16447},{16450,16736,16736,16736},{1,1,1,1},0}
R{10508,0,{{1,15},{4,5}},4099,{672,672,818,12824},{12816,12863,12863,12863},{1,1,1,1},0}
R{10509,0,{{1,15}},4096,{641,641,641,641},{659,659,659,659},{1,1,1,1},0}
R{20511,0,{{2,15}},4096,{650,16768},{16769,16772,16772,16772},{1,1,1,1},0}
R{20512,0,{{2,15}},4096,{650,650},{13465,13493,13493,13493},{1,1,1,1},0}
R{20513,0,{{2,15}},4096,{650,12509},{13889,13890,13890,13890},{1,1,1,1},1}
R{30518,2010,{{3,15}},4100,{1845,1845,1845,1845,1845,1845,2128},{1828,1828,1828,1828},{3,3,3,3},2}
R{30519,0,{{3,15}},4100,{1845,1845},{1828,1828,1828,1828},{1,1,1,1},2}
R{30521,0,{{3,15}},4099,{818,825,825,825},{12864,12898,12898,12898},{1,1,1,1},0}
R{30522,0,{{3,15}},4098,{818,825,825},{12465,12535,12535,12535},{1,1,1,1},0}
R{40512,0,{{4,15}},4099,{850,852,852},{12441,12480,12480,12480},{1,1,1,1},0}
R{50506,0,{{5,15}},4099,{817,880,880,884,891,891,891,891},{13076,13061,13061,13061},{1,1,1,1},0}
R{60509,0,{{6,15}},4101,{1683,4509,4545},{2197,2197,2197,2197},{3,6,9,12},3}
R{60511,0,{{6,15}},4099,{947,1134,1134},{4167,4167,4167,4167},{33,66,99,99},1}
R{60512,0,{{6,15}},4099,{947,1134,4545},{2394,2394,2394,2394},{3,6,9,12},3}
R{60514,0,{{6,15}},4099,{947,1134,4375},{2395,2395,2395,2395},{3,6,9,12},3}
R{70512,0,{{7,15}},4101,{17395,17395,17397,17397},{17862,17863,17863,17863},{4,2,4,8},1}
R{70514,0,{{7,15}},4098,{4399},{16992,16992,16992,16992},{4,4,4,4},0}
R{526,1987,{{0,16}},4099,{715,715,715,1242,1242,1242,1657},{18150,18150,18150,18150},{99,99,99,99},2}
R{527,0,{{0,16}},4099,{715,1246},{18151,18151,18151,18151},{33,66,99,99},1}
R{528,1985,{{0,16}},4098,{2231,2232,17096},{18586,18586,18586,18586},{1,1,1,1},3}
R{529,0,{{0,16}},4099,{715,1243},{18148,18148,18148,18148},{33,66,99,99},1}
R{530,0,{{0,16}},4099,{715,1244},{18153,18153,18153,18153},{33,66,99,99},1}
R{531,1987,{{0,16}},4099,{715,715,715,1243,1243,1243,1657},{18148,18148,18148,18148},{99,99,99,99},2}
R{532,0,{{0,16}},4099,{715,1242},{18150,18150,18150,18150},{33,66,99,99},1}
R{533,1987,{{0,16}},4099,{715,715,715,1246,1246,1246,1657},{18151,18151,18151,18151},{99,99,99,99},2}
R{534,0,{{0,16}},4099,{715,1247},{18149,18149,18149,18149},{33,66,99,99},1}
R{535,1987,{{0,16}},4099,{715,715,715,1245,1245,1245,1657},{18152,18152,18152,18152},{99,99,99,99},2}
R{536,0,{{0,16}},4099,{715,1245},{18152,18152,18152,18152},{33,66,99,99},1}
R{537,1987,{{0,16}},4099,{715,715,715,1244,1244,1244,1657},{18153,18153,18153,18153},{99,99,99,99},2}
R{538,1987,{{0,16}},4099,{715,715,715,1247,1247,1247,1657},{18149,18149,18149,18149},{99,99,99,99},2}
R{539,0,{{0,16}},4099,{708,708,708,708},{23,23,23,23},{1,1,1,1},0}
R{540,0,{{0,16},{5,5}},4098,{712,817,825,893},{17153,17176,17176,17176},{1,1,1,1},0}
R{10512,0,{{0,4},{1,16}},4098,{649,715},{17336,17336,17336,17336},{33,66,99,99},0}
R{20514,0,{{2,16}},4099,{661,12832},{12833,12892,12892,12892},{1,1,1,1},0}
R{20515,0,{{2,16}},4096,{661,661,661},{217,217,217,217},{1,1,1,1},0}
R{20516,2001,{{2,16}},4096,{2231,2233,16449},{18029,18029,18029,18029},{1,1,1,1},3}
R{20517,1994,{{2,16}},4096,{650,650,2143},{19009,19010,19010,19010},{1,1,1,1},3}
R{30525,0,{{3,16}},4099,{818,825,825,834,834},{12721,12776,12776,12776},{1,1,1,1},0}
R{30526,0,{{3,16}},4099,{1828,1828,1828},{1829,1829,1829,1829},{1,1,1,1},2}
R{30527,0,{{3,16}},4099,{817,824,824,825},{12840,12899,12899,12899},{1,1,1,1},0}
R{30528,0,{{3,16}},4099,{817,824,12484},{13901,13902,13902,13902},{1,1,1,1},1}
R{30531,0,{{3,16}},4099,{817,824,824,825,825},{12600,12615,12615,12615},{1,1,1,1},0}
R{40514,2016,{{4,16}},4098,{2230,2232,13192},{15889,15889,15889,15889},{1,1,1,1},3}
R{40515,0,{{4,16}},4099,{852,12696},{12697,12785,12785,12785},{1,1,1,1},0}
R{50507,2024,{{5,16}},4098,{893,1643,1646,1647},{1973,1973,1973,1973},{1,1,1,1},2}
R{50510,0,{{5,16}},4096,{880,880,880,880,4509},{1111,1111,1111,1111},{1,2,3,4},0}
R{60515,0,{{6,16}},4100,{4443,4443,4443,4443},{914,914,914,914},{1,2,3,4},0}
R{60517,0,{{6,16}},4101,{937,5298,16495},{18008,18008,18008,18008},{1,1,1,1},2}
R{60519,0,{{6,16}},4100,{5447,5447,5447,5447},{914,914,914,914},{1,2,3,4},3}
R{70517,0,{{7,16}},4096,{936,4375,4375},{4410,4343,4343,4343},{1,1,1,1},0}
R{70518,0,{{7,16}},4096,{936,4373,4373},{4410,4343,4343,4343},{1,1,1,1},0}
R{70519,0,{{7,16}},4096,{936,4374,4374},{4410,4343,4343,4343},{1,1,1,1},0}
R{541,0,{{0,17},{5,1}},4098,{713,713,826,895,927},{17160,17177,17177,17177},{1,1,1,1},0}
R{542,0,{{0,17}},4099,{715,17223},{17238,17239,17239,17239},{1,1,1,1},1}
R{543,0,{{0,17}},4098,{708,818},{17280,17287,17287,17287},{1,1,1,1},0}
R{544,0,{{0,17}},4098,{2132,17050},{18402,18402,18402,18402},{1,1,1,1},2}
R{10513,0,{{1,17}},4099,{672,672,672,672,818,850,12568},{12560,12661,12661,12661},{1,1,1,1},0}
R{20518,0,{{2,17}},4098,{650},{12497,12529,12529,12529},{1,1,1,1},0}
R{20519,0,{{2,17}},4096,{650,16405},{16407,16441,16441,16441},{1,1,1,1},0}
R{20520,0,{{2,17}},4096,{650,12752},{14031,14032,14032,14032},{1,1,1,1},1}
R{30532,0,{{3,17}},4099,{817,824,12719},{14043,14044,14044,14044},{1,1,1,1},1}
R{30533,0,{{3,17}},4099,{818,824,824,824,825,825},{12608,12616,12616,12616},{1,1,1,1},0}
R{30535,0,{{3,17}},4099,{825,825,825,850},{12977,13032,13032,13032},{1,1,1,1},0}
R{40516,0,{{4,17}},4099,{852,16385},{16386,16398,16398,16398},{1,1,1,1},0}
R{40517,0,{{4,17}},4099,{817,852,2834},{11530,11539,11539,11539},{1,1,1,1},4}
R{50511,0,{{5,17}},4098,{880,882},{13441,13500,13500,13500},{1,1,1,1},0}
R{60516,0,{{6,17}},4102,{914,2316,4104},{2176,2176,2176,2176},{33,66,99,99},3}
R{60518,0,{{6,17}},4101,{937,4162,16407},{16429,16438,16438,16438},{1,1,1,1},0}
R{60520,0,{{6,17}},4102,{914,2316,4105},{2177,2177,2177,2177},{33,66,99,99},3}
R{60521,0,{{6,17}},4102,{914,2316,4106},{2178,2178,2178,2178},{33,66,99,99},3}
R{60522,0,{{6,17}},4102,{914,2316,4110},{2182,2182,2182,2182},{33,66,99,99},3}
R{60523,0,{{6,17}},4102,{914,2316,4111},{2183,2183,2183,2183},{33,66,99,99},3}
R{60524,0,{{6,17}},4102,{914,2316,4107},{2179,2179,2179,2179},{33,66,99,99},3}
R{60525,0,{{6,17}},4102,{914,2316,4108},{2180,2180,2180,2180},{33,66,99,99},3}
R{60526,0,{{6,17}},4102,{914,2316,4109},{2181,2181,2181,2181},{33,66,99,99},3}
R{70521,0,{{7,17}},4098,{4289},{16994,16994,16994,16994},{2,2,2,2},0}
R{70522,0,{{7,17}},4096,{614,622,4372},{4437,4335,4335,4335},{1,1,1,1},0}
R{70523,0,{{7,17}},4098,{4401},{16994,16994,16994,16994},{2,2,2,2},0}
R{546,0,{{0,18},{1,9}},4098,{649,715,817},{16833,16859,16859,16859},{1,1,1,1},0}
R{547,0,{{0,18}},4098,{714,850},{12985,12991,12991,12991},{1,1,1,1},0}
R{10515,0,{{1,18}},4096,{660,660,715},{12299,12325,12325,12325},{1,1,1,1},0}
R{20521,0,{{2,18}},4099,{650,661,12576},{12577,12664,12664,12664},{1,1,1,1},0}
R{20522,0,{{2,18}},4096,{750,750,750,750},{744,744,744,744},{1,1,1,1},0}
R{20523,2001,{{2,18}},4096,{2230,2232,16769},{18067,18067,18067,18067},{1,1,1,1},3}
R{30537,2009,{{3,18}},4099,{2230,2231,12864},{15611,15611,15611,15611},{1,1,1,1},3}
R{30538,0,{{3,18}},4099,{817,824,824,824},{12584,12668,12668,12668},{1,1,1,1},0}
R{30539,0,{{3,18}},4099,{818,825,825},{13584,13601,13601,13601},{1,1,1,1},0}
R{40518,0,{{2,5},{4,18}},4099,{661,852,12952},{12953,13038,13038,13038},{1,1,1,1},0}
R{40519,0,{{4,18}},4099,{852,852,12824},{12825,12909,12909,12909},{1,1,1,1},0}
R{50513,0,{{5,18}},4099,{850,880,893},{12454,13826,13826,13826},{1,1,1,1},0}
R{60527,0,{{6,18}},4101,{914,943},{4157,4157,4157,4157},{1,1,1,1},0}
R{60528,2035,{{6,18}},4101,{914,914,914,943,943,943,2131},{4157,4157,4157,4157},{3,3,3,3},2}
R{60529,0,{{6,18}},4096,{2563,2563,2563,2563,2563},{360,360,360,360},{1,1,1,1},4}
R{70524,0,{{7,18}},4096,{618,618,618,622,4387,4509},{4416,4327,4327,4327},{1,1,1,1},0}
R{70525,0,{{7,18}},4096,{5129,17316},{5647,5648,5648,5648},{1,1,1,1},3}
R{548,1986,{{0,19}},4098,{693,693,693,1657},{711,711,711,711},{3,6,9,12},2}
R{549,0,{{0,19}},4098,{693},{711,711,711,711},{1,2,3,4},0}
R{550,0,{{0,19}},4098,{714,882},{17089,17125,17125,17125},{1,1,1,1},0}
R{551,1985,{{0,19}},4098,{693,1644,1644,1648},{726,726,726,726},{3,6,9,12},2}
R{10517,0,{{1,19},{3,19}},4096,{649,649,649,649,817,825,825,834},{5,5,5,5},{1,1,1,1},0}
R{20524,0,{{2,19}},4096,{650,16530},{16531,16802,16802,16802},{1,1,1,1},0}
R{20525,0,{{2,19}},4099,{650,650},{764,764,764,764},{1,2,3,4},2}
R{20526,1994,{{2,19}},4099,{650,650,650,650,650,650,2143},{764,764,764,764},{3,6,9,12},2}
R{20527,0,{{2,19}},4096,{650,16433},{17499,17500,17500,17500},{1,1,1,1},1}
R{20528,0,{{2,19}},4096,{650,13003},{14139,14140,14140,14140},{1,1,1,1},1}
R{30540,0,{{3,19}},4100,{835,835},{819,819,819,819},{1,1,1,1},0}
R{30541,2010,{{3,19}},4100,{835,835,835,835,835,835,2128},{819,819,819,819},{3,3,3,3},2}
R{30542,0,{{3,19}},4099,{817,824,12975},{14151,14152,14152,14152},{1,1,1,1},1}
R{30543,0,{{3,19}},4099,{818,825,825,850},{12849,12900,12900,12900},{1,1,1,1},0}
R{30544,0,{{3,19}},4101,{835,835},{1882,1882,1882,1882},{1,2,3,4},2}
R{40520,0,{{4,19}},4099,{850,852,852,852},{12569,13697,13697,13697},{1,1,1,1},0}
R{40521,0,{{4,19}},4098,{858,858,858},{2011,2011,2011,2011},{1,1,1,1},2}
R{50514,0,{{5,19}},4098,{4484},{792,793,793,793},{1,1,1,1},0}
R{50516,0,{{5,19}},4098,{5456},{792,793,793,793},{1,1,1,1},3}
R{60530,0,{{6,19}},4103,{4290,17395,17397},{1191,1191,1191,1191},{33,66,99,99},1}
R{60531,0,{{6,19}},4098,{2272},{2273,2273,2273,2273},{1,2,3,4},3}
R{60532,0,{{6,19}},4103,{5465,17395,17397},{1191,1191,1191,1191},{33,66,99,99},3}
R{70526,0,{{7,19}},4099,{631,4372,4509,4570},{17017,17017,17017,17017},{12,12,12,12},0}
R{70527,0,{{7,19}},4096,{936,4289},{4537,4586,4586,4586},{1,1,1,1},0}
R{70528,0,{{7,19}},4096,{936,4401},{4537,4586,4586,4586},{1,1,1,1},0}
R{70529,0,{{7,19}},4099,{631,4509,5568,5571},{17017,17017,17017,17017},{12,12,12,12},0}
R{77634,0,{{6,19}},4100,{629,629,629,629,629,629,629,629},{2215,2215,2215,2215},{4,8,12,12},3}
R{553,0,{{0,20}},4099,{712,17159},{17195,17196,17196,17196},{1,1,1,1},1}
R{554,0,{{0,20}},4098,{714,917},{17347,17368,17368,17368},{1,1,1,1},0}
R{555,0,{{0,20},{1,4},{6,7}},4102,{649,706,1156,1886,1887,1894,2216,5139},{222,222,222,222},{1,1,1,1},3}
R{556,0,{{0,20}},4102,{486},{17390,17390,17390,17390},{1,1,1,1},0}
R{560,0,{{0,20},{3,5}},4099,{706,706,714,714,817,824,824,824},{2,2,2,2},{1,1,1,1},0}
R{10519,0,{{1,20}},4098,{648,651},{1216,1216,1216,1216},{6,8,10,12},0}
R{10520,1992,{{1,20}},4096,{643,643,643,643,1644,1645,1647},{2134,2134,2134,2134},{1,1,1,1},2}
R{10521,1992,{{1,20}},4096,{643,643,643,643,1642,1645,1647},{1681,1681,1681,1681},{1,1,1,1},2}
R{10523,0,{{1,20}},4096,{640,640,642,1650},{1635,1635,1635,1635},{1,1,1,1},2}
R{10524,0,{{1,20}},4096,{643,643,643,643},{651,652,652,652},{1,1,1,1},0}
R{10525,0,{{1,20}},4096,{649,651},{16450,16736,16736,16736},{1,1,1,1},0}
R{20529,0,{{2,20}},4099,{661,661,661,937},{1656,1656,1656,1656},{1,1,1,1},2}
R{20530,0,{{2,20}},4096,{736,736,736,736},{744,744,744,744},{1,1,1,1},0}
R{20531,2001,{{2,20}},4096,{736,736,736,736,1642,1645,1648},{1678,1678,1678,1678},{1,1,1,1},2}
R{20532,0,{{2,20}},4098,{774},{800,811,810,804},{1,1,1,1},0}
R{20533,0,{{2,20}},4098,{771},{814,815,801,789},{1,1,1,1},0}
R{20534,0,{{2,20}},4098,{769},{807,790,803,786},{1,1,1,1},0}
R{20535,0,{{2,20}},4098,{770},{795,798,791,794},{1,1,1,1},0}
R{20536,2000,{{2,20}},4096,{736,736,736,736,1641,1646,1647},{1675,1675,1675,1675},{1,1,1,1},2}
R{20537,0,{{2,20}},4098,{772},{806,788,784,785},{1,1,1,1},0}
R{20538,0,{{2,20}},4098,{773},{809,808,805,787},{1,1,1,1},0}
R{20539,2001,{{2,20}},4098,{800,1644,1645,1648},{2137,2137,2137,2137},{1,1,1,1},2}
R{20540,0,{{2,20}},4098,{776},{796,796,802,813},{1,1,1,1},0}
R{20541,0,{{2,20}},4098,{1649},{1634,1634,1634,1634},{1,1,1,1},2}
R{20542,2001,{{2,20}},4098,{784,1641,1646,1648},{1834,1834,1834,1834},{1,1,1,1},2}
R{20545,0,{{2,20}},4096,{650,16780},{18038,18039,18039,18039},{1,1,1,1},1}
R{20546,0,{{2,20}},4098,{775},{799,799,797,812},{1,1,1,1},0}
R{20547,2001,{{2,20}},4098,{807,1641,1644,1648},{2136,2136,2136,2136},{1,1,1,1},2}
R{30545,0,{{3,20}},4099,{825,932},{12498,12536,12536,12536},{1,1,1,1},0}
R{30546,0,{{3,20}},4099,{1963,12608},{14490,14490,14490,14490},{1,1,1,1},2}
R{30547,0,{{3,20}},4099,{818,825,12470},{13903,13904,13904,13904},{1,1,1,1},1}
R{30548,0,{{3,20}},4099,{818,825,825,825,825,834,834,834},{12593,12669,12669,12669},{1,1,1,1},0}
R{40522,0,{{4,20}},4099,{672,824,852,852},{14171,14172,14172,14172},{1,1,1,1},0}
R{40523,0,{{4,20}},4099,{850,937,1655,1831},{15454,15454,15454,15454},{1,1,1,1},2}
R{40524,0,{{4,20}},4099,{850,937,1655,1830},{15453,15453,15453,15453},{1,1,1,1},2}
R{40525,2017,{{4,20}},4099,{2232,2233,16386},{18747,18747,18747,18747},{1,1,1,1},3}
R{50518,0,{{4,5},{5,20}},4099,{850,850,880,880},{12710,12788,12788,12788},{1,1,1,1},0}
R{50520,0,{{5,20}},4098,{893,895,895},{16642,16666,16666,16666},{1,1,1,1},0}
R{60533,2035,{{6,20}},4101,{638,638,638,2131,4370,4370,4370,4509},{4151,4151,4151,4151},{3,6,9,12},2}
R{60534,0,{{6,20}},4101,{638,4370,4509},{4151,4151,4151,4151},{1,2,3,4},0}
R{60535,0,{{6,20}},4101,{937,5298,16429},{18355,18355,18355,18355},{1,1,1,1},2}
R{60537,0,{{6,20}},4096,{1893,4509},{2109,2109,2109,2109},{6,8,10,12},2}
R{70530,0,{{7,20}},4101,{4363,4363,4363,4363},{4423,4423,4423,4423},{1,1,1,1},0}
R{70531,0,{{7,20}},4097,{936,4378},{615,615,615,615},{4,6,9,12},0}
R{1001,0,{{0,21}},4098,{710},{17025,17139,17139,17139},{1,1,1,1},0}
R{1002,1985,{{0,21}},4098,{2230,2233,16833},{18117,18117,18117,18117},{1,1,1,1},3}
R{1003,0,{{0,21}},4100,{691},{627,627,627,627},{3,6,9,12},0}
R{11002,0,{{1,21}},4096,{651,707},{16466,16614,16614,16614},{1,1,1,1},0}
R{11003,0,{{0,6},{1,21}},4096,{651,662,714},{16392,16437,16437,16437},{1,1,1,1},0}
R{11005,0,{{1,21}},4096,{643,1234,1234,1234,1234,1234,1234},{651,652,652,652},{1,1,1,1},0}
R{11006,0,{{1,21},{4,10}},4099,{850,1654,1654,1655},{15288,15288,15288,15288},{1,1,1,1},2}
R{21002,0,{{2,21}},4096,{648,653},{12473,12530,12530,12530},{1,1,1,1},0}
R{21003,0,{{2,21}},4099,{661,12881},{14259,14260,14260,14260},{1,1,1,1},1}
R{21004,0,{{2,21},{3,6}},4099,{648,648,818,818,818},{17399,17398,17398,17398},{1,1,1,1},0}
R{21005,0,{{2,21}},4096,{736,1233,1233,1233,1233,1233,1233},{744,744,744,744},{1,1,1,1},0}
R{31001,0,{{3,21}},4098,{825,825},{12457,12537,12537,12537},{1,1,1,1},0}
R{31002,0,{{3,21}},4099,{818,825,12726},{14045,14046,14046,14046},{1,1,1,1},1}
R{31003,0,{{3,21}},4099,{817,824,12855},{14269,14270,14270,14270},{1,1,1,1},1}
R{31005,2009,{{3,21}},4099,{2232,2233,12584},{14541,14541,14541,14541},{1,1,1,1},3}
R{31006,0,{{3,21}},4099,{2138,13584},{15485,15485,15485,15485},{1,1,1,1},2}
R{41001,0,{{4,21}},4103,{635,857,4509},{848,848,848,848},{1,1,1,1},0}
R{41002,2018,{{4,21}},4103,{635,635,635,857,857,857,2129,4509},{848,848,848,848},{3,3,3,3},2}
R{41003,0,{{4,21}},4103,{695,857,4509},{848,848,848,848},{1,1,1,1},0}
R{41004,2017,{{4,21}},4101,{857,1643,1644,1648},{2139,2139,2139,2139},{1,1,1,1},2}
R{41005,2017,{{4,21}},4103,{635,857,1643,1643,1648,4509},{872,872,872,872},{1,1,1,1},2}
R{41006,2017,{{4,21}},4103,{695,857,1643,1643,1648,4509},{872,872,872,872},{1,1,1,1},2}
R{51001,0,{{5,21}},4098,{889,889},{2004,2004,2004,2004},{1,1,1,1},2}
R{61001,0,{{1,20},{6,21}},4098,{648,651,937,4157},{1252,1252,1252,1252},{6,8,10,12},0}
R{61003,0,{{6,21}},4096,{5466},{2464,2464,2464,2464},{6,8,10,12},4}
R{71001,0,{{7,21}},4096,{936,4464},{4538,4585,4585,4585},{1,1,1,1},0}
R{71002,0,{{7,21}},4096,{618,618,4509},{5232,5232,5232,5232},{1,2,3,4},2}
R{71003,0,{{7,21}},4101,{2343,4362,4509,4545,4545},{2210,2210,2210,2210},{2,4,6,8},3}
R{1004,0,{{0,22},{2,5}},4098,{650,715,819},{16834,16864,16864,16864},{1,1,1,1},0}
R{1005,0,{{0,22}},4099,{713,17167},{17197,17198,17198,17198},{1,1,1,1},1}
R{1006,0,{{0,22}},4098,{696},{713,713,713,713},{1,2,3,4},0}
R{1007,1986,{{0,22}},4098,{696,696,696,1657},{713,713,713,713},{3,6,9,12},2}
R{11007,0,{{1,22}},4098,{652,818},{17301,17301,17301,17301},{33,66,99,99},0}
R{11008,1995,{{1,22}},4096,{651,651,651,651,651,651,2144},{662,662,662,662},{6,6,6,6},2}
R{11009,0,{{1,22}},4096,{651},{662,662,662,662},{1,1,1,1},0}
R{21006,0,{{2,22}},4098,{1470},{809,808,805,1460},{1,1,1,1},0}
R{21007,0,{{2,22}},4098,{744,744},{13327,13370,13370,13370},{1,1,1,1},0}
R{21008,0,{{2,22}},4096,{744},{671,671,671,671},{1,1,1,1},2}
R{21009,1995,{{2,22}},4096,{744,744,744,744,744,744,2144},{671,671,671,671},{6,6,6,6},2}
R{31008,0,{{3,22}},4099,{818,824,13718},{14348,14349,14349,14349},{1,1,1,1},1}
R{31009,2008,{{3,22}},4099,{819,819,819,1643,1644,1647},{1701,1701,1701,1701},{1,1,1,1},2}
R{31010,0,{{3,22}},4099,{818,825,12982},{14153,14154,14154,14154},{1,1,1,1},1}
R{31011,2008,{{3,22}},4099,{819,819,819,1644,1646,1647},{1964,1964,1964,1964},{1,1,1,1},2}
R{31012,0,{{0,6},{3,22}},4099,{706,817,825,825},{12713,12777,12777,12777},{1,1,1,1},0}
R{31013,2011,{{3,22}},4098,{841,841,841,841,841,841,2145},{1222,1222,1222,1222},{18,24,30,36},2}
R{31014,0,{{3,22}},4098,{841,841},{1222,1222,1222,1222},{6,8,10,12},0}
R{31015,0,{{3,22}},4099,{819,819,819},{826,826,826,826},{1,1,1,1},0}
R{31016,0,{{3,22},{4,9}},4099,{825,850,913,1828,1829,1829},{15207,15208,15208,15208},{1,1,1,1},2}
R{41007,0,{{4,22}},4098,{848},{13469,13499,13499,13499},{1,1,1,1},0}
R{41008,0,{{3,17},{4,22}},4099,{826,829,879},{2399,2399,2399,2399},{3,6,9,12},3}
R{51002,0,{{4,5},{5,22}},4099,{850,850,880,893},{12966,13042,13042,13042},{1,1,1,1},0}
R{61004,0,{{6,22}},4100,{936,5165},{2113,2113,2113,2113},{6,8,10,12},2}
R{61005,0,{{6,22}},4101,{937,4157,16450},{16496,16741,16741,16741},{1,1,1,1},0}
R{71004,0,{{7,22}},4096,{615,619},{4436,4282,4282,4282},{1,1,1,1},0}
R{71005,0,{{7,22}},4098,{2164,2164,2164,2164},{5562,5562,5562,5562},{4,6,9,12},3}
R{1008,0,{{0,23}},4099,{708,708,927},{17353,17373,17373,17373},{1,1,1,1},0}
R{1009,0,{{0,23}},4098,{714,13045},{14149,14150,14150,14150},{1,1,1,1},1}
R{1010,0,{{0,23}},4099,{715,16852},{18068,18069,18069,18069},{1,1,1,1},1}
R{1011,0,{{0,23}},4098,{713,841},{17051,17140,17140,17140},{1,1,1,1},0}
R{11010,0,{{0,6},{1,23}},4096,{649,649,651,708},{16704,16716,16716,16716},{1,1,1,1},0}
R{11011,0,{{1,23}},4098,{674},{1170,1170,1170,1170},{33,66,99,99},1}
R{11012,0,{{1,23}},4096,{651,662},{16406,16444,16444,16444},{1,1,1,1},0}
R{21010,0,{{2,23}},4099,{661,12629},{14338,14339,14339,14339},{1,1,1,1},1}
R{21011,0,{{2,23}},4096,{650,17059},{17081,17148,17148,17148},{1,1,1,1},0}
R{31017,0,{{3,23}},4099,{1651,1651,1651},{1636,1636,1636,1636},{1,1,1,1},2}
R{31018,0,{{3,23},{4,9}},4099,{825,850,850,1828,1829},{14053,14054,14054,14054},{1,1,1,1},2}
R{31019,0,{{2,6},{3,23}},4099,{807,807,819,825,826},{12729,12778,12778,12778},{1,1,1,1},0}
R{31020,0,{{3,23}},4099,{818,825,826,826},{14292,14293,14293,14293},{1,1,1,1},0}
R{31021,0,{{3,23}},4099,{817,824,12653},{14350,14351,14351,14351},{1,1,1,1},1}
R{41009,0,{{4,23}},4099,{825,848,852},{14072,14073,14073,14073},{1,1,1,1},0}
R{51003,0,{{0,6},{5,23}},4098,{715,893},{16649,16668,16668,16668},{1,1,1,1},0}
R{61006,0,{{6,23}},4101,{937,4162,16919},{16906,16925,16925,16925},{1,1,1,1},1}
R{61008,0,{{6,23}},4101,{937,4157,16466},{16472,16742,16742,16742},{1,1,1,1},0}
R{71006,2041,{{7,23}},4096,{612,614,633,936,1776,5195},{5188,5188,5197,5197},{2,4,2,4},2}
R{71007,0,{{7,23}},4096,{615,627,628,4363},{4406,4336,4336,4336},{1,1,1,1},0}
R{71008,0,{{7,23}},4103,{632,632,632,951,4370,4378,4443,4505},{4495,4324,4324,4324},{33,33,66,99},0}
R{1012,0,{{0,24}},4099,{714,17130},{17537,17538,17538,17538},{1,1,1,1},1}
R{1013,0,{{0,24},{4,6}},4098,{713,820,850},{17154,17172,17172,17172},{1,1,1,1},0}
R{1014,0,{{0,24}},4098,{713,819},{17390,17390,17390,17390},{1,1,1,1},0}
R{11013,0,{{1,24},{2,6}},4096,{650,652,652},{16552,16625,16625,16625},{1,1,1,1},0}
R{11014,0,{{1,24}},4096,{651,651,651},{17035,17145,17145,17145},{1,1,1,1},0}
R{21013,0,{{2,24}},4096,{650,17042},{17043,17149,17149,17149},{1,1,1,1},0}
R{21014,0,{{2,24}},4096,{650,16544},{17678,17679,17679,17679},{1,1,1,1},1}
R{31022,0,{{3,24},{4,20}},4099,{819,826,840,840,850},{15161,15172,15172,15172},{1,1,1,1},2}
R{31023,0,{{3,24}},4099,{818,825,12854},{14271,14272,14272,14272},{1,1,1,1},1}
R{31024,0,{{3,24}},4098,{819,825,825,825},{12969,13033,13033,13033},{1,1,1,1},0}
R{31025,0,{{3,24},{4,9}},4099,{825,825,850,1828,1829},{15404,15405,15405,15405},{1,1,1,1},2}
R{31026,0,{{3,24}},4099,{819,826,826,840},{12466,12538,12538,12538},{1,1,1,1},0}
R{31027,0,{{3,24},{4,19}},4099,{820,825,825,834,850},{14856,14859,14859,14859},{1,1,1,1},2}
R{41010,2016,{{4,24}},4103,{635,1640,1643,1643,1647,4509},{1972,1972,1972,1972},{1,1,1,1},2}
R{41011,2016,{{4,24}},4103,{695,1640,1643,1643,1647,4509},{1972,1972,1972,1972},{1,1,1,1},2}
R{41012,0,{{4,24}},4103,{635,1640,4509},{1637,1637,1637,1637},{1,1,1,1},2}
R{41013,0,{{4,24}},4103,{695,1640,4509},{1637,1637,1637,1637},{1,1,1,1},2}
R{41014,2016,{{4,24}},4103,{635,1640,1641,1641,1647,4509},{1969,1969,1969,1969},{1,1,1,1},2}
R{41015,2016,{{4,24}},4103,{695,1640,1641,1641,1647,4509},{1969,1969,1969,1969},{1,1,1,1},2}
R{41016,0,{{4,24}},4099,{680,12440},{12442,13824,13824,13824},{1,1,1,1},0}
R{41017,2016,{{4,24}},4103,{635,1640,1644,1644,1647,4509},{1970,1970,1970,1970},{1,1,1,1},2}
R{41018,2016,{{4,24}},4103,{695,1640,1645,1645,1647,4509},{1971,1971,1971,1971},{1,1,1,1},2}
R{41019,2016,{{4,24}},4103,{695,1640,1644,1644,1647,4509},{1970,1970,1970,1970},{1,1,1,1},2}
R{41020,2018,{{4,24}},4103,{635,635,635,1640,1640,1640,2129,4509},{1637,1637,1637,1637},{3,3,3,3},2}
R{41021,2016,{{4,24}},4103,{635,1640,1645,1645,1647,4509},{1971,1971,1971,1971},{1,1,1,1},2}
R{51005,2025,{{5,24}},4098,{2230,2233,16642},{17954,17954,17954,17954},{1,1,1,1},3}
R{51006,0,{{4,6},{5,24}},4099,{824,850,850,880},{12834,12912,12912,12912},{1,1,1,1},0}
R{51007,0,{{5,24}},4098,{893,894},{17351,17370,17370,17370},{1,1,1,1},0}
R{61009,0,{{6,24}},4096,{914,1108},{1813,1813,1813,1813},{1,1,1,1},2}
R{61011,0,{{6,24}},4101,{637,913,913},{4165,4165,4165,4165},{4,8,10,12},0}
R{61016,2034,{{6,24}},4096,{914,1108,1645,1646,1647},{1814,1814,1814,1814},{1,1,1,1},2}
R{71009,0,{{7,24}},4096,{611,631,4370,4509},{4492,4533,4533,4533},{1,1,1,1},0}
R{71010,0,{{7,24}},4101,{612,936,4387,4390,4545},{5299,5299,5299,5299},{12,12,12,12},2}
R{1017,1986,{{0,25}},4098,{690,690,690,1657},{707,707,707,707},{3,6,9,12},2}
R{1018,0,{{0,25}},4098,{690},{707,707,707,707},{1,2,3,4},0}
R{1019,0,{{0,25}},4099,{706,707},{92,92,92,92},{1,1,1,1},0}
R{1026,0,{{0,25},{4,10}},4099,{715,715,850,1211,1211,1655},{15289,15289,15289,15289},{1,1,1,1},2}
R{11017,0,{{1,25}},4096,{651,652},{16455,16737,16737,16737},{1,1,1,1},0}
R{11018,0,{{1,25}},4096,{649,649,649,852},{16565,16627,16627,16627},{1,1,1,1},0}
R{11019,0,{{1,25}},4096,{651,651,852},{16536,16626,16626,16626},{1,1,1,1},0}
R{21017,0,{{2,25}},4099,{796,13327},{13337,13380,13380,13380},{1,1,1,1},0}
R{21018,0,{{2,25}},4099,{799,13327},{13336,13379,13379,13379},{1,1,1,1},0}
R{21019,0,{{2,25}},4099,{809,13327},{13332,13375,13375,13375},{1,1,1,1},0}
R{21020,0,{{2,25}},4099,{806,13327},{13330,13373,13373,13373},{1,1,1,1},0}
R{21021,0,{{2,25}},4099,{807,13327},{13331,13374,13374,13374},{1,1,1,1},0}
R{21022,0,{{2,25}},4099,{800,13327},{13333,13376,13376,13376},{1,1,1,1},0}
R{21023,0,{{2,25}},4099,{814,13327},{13335,13378,13378,13378},{1,1,1,1},0}
R{21024,0,{{2,25}},4099,{795,13327},{13334,13377,13377,13377},{1,1,1,1},0}
R{21026,0,{{2,25}},4099,{744,13193},{13196,13223,13223,13223},{1,1,1,1},0}
R{31029,0,{{3,25},{4,20}},4099,{819,826,826,834,834,850},{14854,14865,14865,14865},{1,1,1,1},2}
R{31030,0,{{3,25},{4,9}},4099,{764,825,850,851,913,1828,1829,1829},{14446,14447,14447,14447},{1,1,1,1},2}
R{31031,2008,{{3,25}},4099,{2231,2232,15207},{16078,16078,16078,16078},{1,1,1,1},3}
R{31033,0,{{3,25}},4099,{819,825,826,826},{12857,12901,12901,12901},{1,1,1,1},0}
R{31034,0,{{3,25},{4,20}},4099,{820,825,825,826,850},{14325,14328,14328,14328},{1,1,1,1},2}
R{31035,0,{{3,25}},4099,{818,825,12598},{14352,14353,14353,14353},{1,1,1,1},1}
R{31036,0,{{3,25}},4099,{819,826,826,834,834},{12722,12779,12779,12779},{1,1,1,1},0}
R{41022,0,{{4,25}},4098,{872,13469},{15783,15783,15783,15783},{1,1,1,1},3}
R{41023,0,{{3,20},{4,25}},4099,{820,820,825,825,850},{15313,15316,15316,15316},{1,1,1,1},2}
R{41024,0,{{4,25}},4098,{680,848},{13194,13240,13240,13240},{1,1,1,1},0}
R{51009,0,{{5,25}},4098,{894},{13457,13501,13501,13501},{1,1,1,1},0}
R{51010,2024,{{5,25}},4098,{894,1643,1643,1647},{1716,1716,1716,1716},{1,1,1,1},2}
R{61012,0,{{6,25}},4102,{491},{17385,17385,17385,17385},{1,1,1,1},0}
R{61013,0,{{6,25}},4099,{947,1134,1241},{4168,4168,4168,4168},{33,66,99,99},1}
R{61015,0,{{6,25}},4101,{937,4157,16455},{16458,16743,16743,16743},{1,1,1,1},0}
R{71011,0,{{7,25}},4096,{2271},{2272,2272,2272,2272},{2,4,6,8},3}
R{71012,0,{{7,25}},4096,{2503},{5649,5649,5649,5649},{2,6,8,8},3}
R{71013,0,{{7,25}},4096,{623,936,4366,4382,4387,4388,4389,4509},{4560,4323,4323,4323},{1,1,1,1},0}
R{1020,0,{{0,26}},4099,{704,824,915},{1161,1161,1161,1161},{33,66,99,99},1}
R{1021,0,{{0,26},{1,6}},4099,{662,707,707},{12291,12319,12319,12319},{1,1,1,1},0}
R{11020,1993,{{1,26}},4096,{2231,2233,16704},{18488,18488,18488,18488},{1,1,1,1},3}
R{11021,0,{{1,26}},4096,{651,16746},{17976,17977,17977,17977},{1,1,1,1},1}
R{11022,0,{{0,4},{1,26}},4096,{651,651,714},{16643,16663,16663,16663},{1,1,1,1},0}
R{11023,0,{{1,26}},4098,{662},{674,674,674,674},{1,1,1,1},0}
R{31038,0,{{3,26},{4,20}},4099,{819,826,826,826,834,834,834,850},{14422,14434,14434,14434},{1,1,1,1},2}
R{31039,0,{{3,26}},4099,{819,826,826,826,848},{12978,13034,13034,13034},{1,1,1,1},0}
R{31040,0,{{3,26}},4099,{817,825,825,826},{12841,12902,12902,12902},{1,1,1,1},0}
R{31041,0,{{3,26},{4,20}},4099,{820,825,825,825,826,826,850},{14424,14427,14427,14427},{1,1,1,1},2}
R{41026,0,{{4,26}},4099,{680,848,12696},{12698,12786,12786,12786},{1,1,1,1},0}
R{51011,0,{{4,7},{5,26}},4099,{850,850,868,880,893},{12582,13716,13716,13716},{1,1,1,1},0}
R{51012,0,{{4,11},{5,26}},4099,{850,850,880,2832},{11407,11412,11412,11412},{1,1,1,1},4}
R{61018,0,{{2,10},{6,26}},4096,{650,933},{17407,17400,17400,17400},{1,1,1,1},0}
R{61019,0,{{2,6},{6,26}},4096,{648,947},{18713,18713,18713,18713},{33,99,99,99},3}
R{61020,0,{{6,26}},4101,{937,5298,16906},{17797,17797,17797,17797},{1,1,1,1},2}
R{71015,0,{{7,26}},4097,{622,936,4372},{4376,4518,4518,4518},{2,2,2,2},0}
R{71016,0,{{7,26}},4096,{610,636,4382,4444,4509,4571},{4489,4534,4534,4534},{1,1,1,1},0}
R{1022,0,{{0,27}},4099,{710,710,927},{17354,17374,17374,17374},{1,1,1,1},0}
R{1023,0,{{0,27},{1,6}},4098,{651,715,840,840},{17320,17320,17320,17320},{33,66,99,99},0}
R{1024,0,{{0,27}},4099,{705,1216,1221},{17320,17320,17320,17320},{33,66,99,99},0}
R{11024,0,{{0,9},{1,27},{2,26}},4096,{651,662,708,2418},{123,123,123,123},{1,1,1,1},3}
R{11025,0,{{1,27}},4096,{651,651,651,848},{16566,16628,16628,16628},{1,1,1,1},0}
R{21027,0,{{2,27}},4098,{744},{12495,12531,12531,12531},{1,1,1,1},0}
R{21028,0,{{2,27}},4098,{648,744},{1217,1217,1217,1217},{6,8,10,12},0}
R{31042,0,{{3,27}},4099,{817,825,825},{13204,13190,13190,13190},{1,1,1,1},0}
R{31043,0,{{3,27},{4,20}},4099,{826,826,826,850,850},{15311,14207,14207,14207},{1,1,1,1},2}
R{31044,0,{{3,27}},4099,{818,825,825,826,826},{12601,12626,12626,12626},{1,1,1,1},0}
R{41027,0,{{3,21},{4,27}},4099,{848,850,1828,1829,1829},{15343,15344,15344,15344},{1,1,1,1},2}
R{41028,0,{{4,27}},4097,{820,857},{13588,13600,13600,13600},{1,1,1,1},0}
R{51013,0,{{5,27}},4099,{894,13327},{13323,13326,13326,13326},{1,1,1,1},0}
R{51014,2025,{{5,27}},4098,{895,1642,1644,1648},{2142,2142,2142,2142},{1,1,1,1},2}
R{61021,2035,{{6,27}},4101,{621,621,952,952,2131,4374,4374},{4163,4163,4163,4163},{2,4,6,8},2}
R{61022,0,{{6,27}},4101,{621,952,4374},{4163,4163,4163,4163},{1,2,3,4},0}
R{71017,0,{{7,27}},4096,{623,936,4400,4509},{4456,4342,4342,4342},{1,1,1,1},0}
R{71018,0,{{7,27}},4096,{936,1471,2201,4389,4483,4509,5450,5581},{5618,5619,5619,5619},{1,1,1,1},3}
R{1027,1984,{{0,28}},4098,{694,1644,1646,1647},{2133,2133,2133,2133},{1,1,1,1},2}
R{1028,0,{{0,28},{5,7}},4098,{707,707,827,897,927},{17161,17178,17178,17178},{1,1,1,1},0}
R{1029,1986,{{0,28}},4098,{694,694,694,1657},{710,710,710,710},{3,6,9,12},2}
R{1030,0,{{0,28}},4099,{705,1221,1252},{18157,18157,18157,18157},{33,66,99,99},0}
R{1031,0,{{0,28}},4098,{694},{710,710,710,710},{1,2,3,4},0}
R{11026,0,{{1,28},{2,7}},4096,{652,652,744},{16517,16633,16633,16633},{1,1,1,1},0}
R{11027,0,{{0,7},{1,28}},4096,{651,651,714,824},{16770,16779,16779,16779},{1,1,1,1},0}
R{11028,0,{{1,28},{2,7}},4096,{651,744},{16512,16632,16632,16632},{1,1,1,1},0}
R{21029,0,{{2,28}},4096,{653,13830},{13899,13900,13900,13900},{1,1,1,1},1}
R{21030,0,{{0,13},{1,19},{2,28}},4096,{648,651,713},{1022,1022,1022,1022},{4,4,4,4},0}
R{31045,0,{{3,28}},4099,{817,825,825,825},{12585,12624,12624,12624},{1,1,1,1},0}
R{31046,0,{{3,28}},4098,{825,826,826,826},{2398,2398,2398,2398},{3,6,9,12},3}
R{31047,0,{{3,28}},4099,{819,826,826,848},{12850,12903,12903,12903},{1,1,1,1},0}
R{41029,0,{{3,27},{4,28}},4099,{819,826,826,850},{14323,14333,14333,14333},{1,1,1,1},2}
R{41030,0,{{4,28}},4099,{680,848,12952},{12954,13039,13039,13039},{1,1,1,1},0}
R{51016,0,{{5,28}},4096,{893,4509},{1111,1111,1111,1111},{4,6,8,10},0}
R{61023,0,{{6,28}},4100,{914,4361},{4163,4163,4163,4163},{2,4,6,8},0}
R{61024,0,{{6,28},{7,11}},4099,{612,928,1134,4570},{1188,1188,1188,1188},{33,66,99,99},1}
R{61025,0,{{6,28}},4101,{633,2310,2316},{18731,18732,18733,19185},{6,6,6,6},3}
R{61026,0,{{6,28}},4101,{919,939,2015,4447,5474},{19251,19251,19251,19251},{33,66,66,99},4}
R{61029,0,{{6,28},{7,11}},4099,{612,1134,2549,4357},{1188,1188,1188,1188},{33,66,99,99},4}
R{71019,0,{{7,28}},4101,{1111,4358,4359,4372},{17870,17871,17871,17871},{4,2,4,8},1}
R{71020,0,{{7,28}},4101,{623,626,633,936,1590,4387,4390,5195},{5194,5194,5194,5194},{4,4,4,4},2}
R{71021,0,{{7,28}},4096,{620,636,4367,4382,4444,4509},{4489,4534,4534,4534},{1,1,1,1},0}
R{1032,0,{{0,29}},4098,{707,895},{17090,17126,17126,17126},{1,1,1,1},0}
R{1033,0,{{0,29}},4098,{929,1134,1134},{1179,1179,1179,1179},{33,66,99,99},1}
R{11029,0,{{1,29}},4098,{662,674,850},{13871,13872,13872,13872},{1,1,1,1},0}
R{11030,0,{{1,29}},4099,{661,662},{12424,12524,12524,12524},{1,1,1,1},0}
R{11031,0,{{1,29},{5,8}},4096,{651,651,895},{16532,16608,16608,16608},{1,1,1,1},0}
R{21031,0,{{2,29}},4099,{661,848,12432},{12433,12532,12532,12532},{1,1,1,1},0}
R{31048,0,{{2,13},{3,29}},4099,{673,819,826,826,826,826,834,834},{12594,12625,12625,12625},{1,1,1,1},0}
R{31049,0,{{1,15},{3,29}},4099,{649,817,1163},{1185,1185,1185,1185},{33,66,99,99},1}
R{41031,0,{{4,29}},4098,{857,857,857},{2539,2539,2539,2539},{1,2,3,4},4}
R{41032,0,{{4,29}},4098,{848,850},{12993,13048,13048,13048},{1,1,1,1},0}
R{41033,0,{{4,29}},4099,{850,12510},{13895,13896,13896,13896},{1,1,1,1},1}
R{41034,2017,{{4,29}},4099,{2231,2233,12698},{14957,14957,14957,14957},{1,1,1,1},3}
R{51017,0,{{5,29}},4098,{895},{12507,13828,13828,13828},{1,1,1,1},0}
R{51018,0,{{5,29}},4098,{893,17367},{17835,17836,17836,17836},{1,1,1,1},1}
R{51019,0,{{4,20},{5,29}},4099,{819,869,880,927},{15163,15166,15166,15166},{1,1,1,1},2}
R{51020,0,{{5,29}},4099,{1973,12582},{14495,14495,14495,14495},{1,1,1,1},2}
R{61027,0,{{6,29}},4101,{633,913,913},{4165,4165,4165,4165},{2,4,6,8},0}
R{61028,0,{{6,29}},4101,{2713},{2706,2706,2706,2706},{12,12,12,12},4}
R{61031,0,{{6,29}},4101,{5650},{2712,2712,2712,2712},{12,12,12,12},4}
R{61032,0,{{6,29}},4101,{2156},{2707,2707,2707,2707},{12,12,12,12},4}
R{61033,0,{{6,29}},4101,{1554},{2708,2708,2708,2708},{12,12,12,12},4}
R{61034,0,{{6,29}},4096,{818,933,933,933,933},{17385,17385,17385,17385},{1,1,1,1},0}
R{61035,0,{{6,29}},4101,{2113},{2709,2709,2709,2709},{12,12,12,12},4}
R{71022,0,{{7,29}},4096,{626,633,4359},{4438,4519,4519,4519},{1,1,1,1},0}
R{71023,0,{{7,29}},4099,{629,4509,17396},{16998,16998,16998,16998},{12,12,12,12},0}
R{71024,0,{{7,29}},4099,{631,4359,4509,4570},{17018,17018,17018,17018},{6,8,10,12},1}
R{71025,0,{{0,8},{7,29}},4096,{693,936,4379},{4380,4380,4380,4380},{4,4,4,4},0}
R{1037,0,{{0,30}},4099,{715,1217,1222},{17321,17321,17321,17321},{33,66,99,99},0}
R{1038,0,{{0,30},{2,7}},4098,{705,744,841,841},{17321,17321,17321,17321},{33,66,99,99},0}
R{11032,0,{{1,30}},4096,{651,653},{16451,16738,16738,16738},{1,1,1,1},0}
R{11033,0,{{1,30}},4098,{652},{17298,17298,17298,17298},{8,16,20,24},0}
R{11034,0,{{1,30}},4096,{652,852},{16896,16914,16914,16914},{1,1,1,1},0}
R{11035,0,{{1,30}},4099,{651,651},{680,680,680,680},{1,2,3,4},0}
R{11037,1994,{{1,30}},4099,{651,651,651,651,651,651,2143},{680,680,680,680},{3,6,9,12},2}
R{21033,0,{{2,30}},4099,{799,13370},{13336,14694,14694,14694},{1,1,1,1},0}
R{21034,0,{{2,30}},4099,{807,13370},{13331,14689,14689,14689},{1,1,1,1},0}
R{21035,0,{{2,30}},4099,{795,13370},{13334,14692,14692,14692},{1,1,1,1},0}
R{21036,0,{{2,30}},4099,{796,13370},{13337,14695,14695,14695},{1,1,1,1},0}
R{21037,0,{{2,30}},4099,{673,673,818,848,12696},{12689,12771,12771,12771},{1,1,1,1},0}
R{21038,0,{{2,30}},4099,{814,13370},{13335,14693,14693,14693},{1,1,1,1},0}
R{21039,0,{{2,30}},4099,{800,13370},{13333,14691,14691,14691},{1,1,1,1},0}
R{21040,0,{{2,30}},4099,{806,13370},{13330,14688,14688,14688},{1,1,1,1},0}
R{21041,0,{{2,30}},4099,{809,13370},{13332,14690,14690,14690},{1,1,1,1},0}
R{31050,0,{{3,30}},4099,{819,825,825,825,826,850},{13808,13809,13809,13809},{1,1,1,1},0}
R{31051,0,{{3,30}},4099,{819,826,12915},{14273,14274,14274,14274},{1,1,1,1},1}
R{31053,0,{{3,30},{5,8}},4099,{840,891,937},{17405,17405,17405,17405},{1,1,1,1},0}
R{31054,0,{{3,30}},4099,{2138,13204},{15881,15881,15881,15881},{1,1,1,1},2}
R{41035,0,{{4,30}},4097,{2139,13588},{15486,15486,15486,15486},{1,1,1,1},2}
R{41036,2016,{{4,30}},4097,{858,1644,1646,1647},{871,871,871,871},{1,1,1,1},2}
R{41037,0,{{4,30}},4099,{672,824,848,848},{14173,14174,14174,14174},{1,1,1,1},0}
R{41038,0,{{4,30}},4099,{680,848,12824},{12826,12910,12910,12910},{1,1,1,1},0}
R{51015,0,{{5,30}},4099,{852,894},{12455,13827,13827,13827},{1,1,1,1},0}
R{51022,0,{{4,8},{5,30}},4099,{852,852,889},{12711,12789,12789,12789},{1,1,1,1},0}
R{61036,0,{{6,30}},4099,{1882,1882,1883,1883,1884},{1886,1886,1886,1886},{1,1,1,1},2}
R{61037,0,{{6,30}},4101,{636,921,4509},{4150,4150,4150,4150},{2,4,6,8},0}
R{61038,2035,{{6,30}},4101,{636,636,921,921,2131,4509},{4150,4150,4150,4150},{4,8,12,12},2}
R{71026,0,{{7,30}},4101,{4432,4432},{4442,4442,4442,4442},{1,1,1,1},0}
R{71027,0,{{7,30}},4096,{615,936,1523,2214,2237,4509,5568,5575},{5579,5580,5580,5580},{1,1,1,1},3}
R{1501,0,{{0,31}},4099,{706,714},{97,97,97,97},{1,1,1,1},1}
R{1503,1986,{{0,31}},4098,{727,727,727,1657},{728,728,728,728},{3,6,9,12},3}
R{1504,0,{{0,31}},4098,{727},{728,728,728,728},{1,2,3,4},3}
R{1505,0,{{0,31},{1,7}},4098,{651,715,819},{16835,16865,16865,16865},{1,1,1,1},0}
R{11501,0,{{1,31},{4,5}},4099,{680,680,851},{12680,12769,12769,12769},{1,1,1,1},0}
R{11502,0,{{1,31}},4099,{674,674,818,12696},{14001,14002,14002,14002},{1,1,1,1},0}
R{11503,0,{{0,8},{1,31}},4096,{651,651,653,714},{16705,16717,16717,16717},{1,1,1,1},0}
R{11505,0,{{1,31}},4096,{649,651,651},{17060,17146,17146,17146},{1,1,1,1},0}
R{11506,0,{{1,31},{2,8}},4096,{653,744},{16513,16617,16617,16617},{1,1,1,1},0}
R{11518,0,{{1,31}},4102,{16606},{16593,16593,16593,16593},{1,1,1,1},3}
R{21501,0,{{2,31}},4096,{648,744},{1173,1173,1173,1173},{33,66,99,99},1}
R{21503,0,{{0,3},{2,31}},4096,{650,706},{18868,18869,18869,18869},{1,1,1,1},4}
R{31501,0,{{3,31}},4099,{819,825,826,834},{12738,12780,12780,12780},{1,1,1,1},0}
R{31503,0,{{3,31}},4098,{826,826},{12458,12539,12539,12539},{1,1,1,1},0}
R{41501,0,{{4,31}},4103,{879,4365},{917,917,917,917},{1,1,1,1},3}
R{41502,0,{{4,31}},4103,{850,2508,4365},{2550,2550,2550,2550},{1,2,3,4},4}
R{41503,0,{{4,31}},4103,{850,4365},{917,917,917,917},{1,2,3,4},0}
R{41504,0,{{4,31}},4099,{850,12753},{14037,14038,14038,14038},{1,1,1,1},1}
R{51501,0,{{5,31}},4099,{889,894,894},{13090,13062,13062,13062},{1,1,1,1},0}
R{61501,0,{{2,11},{6,31}},4096,{648,933},{17407,17400,17400,17400},{1,1,1,1},0}
R{61502,0,{{1,14},{6,31}},4098,{649,937,4163},{1242,1242,1242,1242},{6,8,10,12},1}
R{61503,0,{{6,31}},4101,{937,4157,16473},{16478,16489,16489,16489},{1,1,1,1},0}
R{71031,0,{{7,31}},4103,{623,633,936,4291,4291,4291,4291},{5652,5652,5652,5652},{4,4,4,4},4}
R{71032,0,{{7,31}},4103,{623,633,936,4470,4470,4470,4470},{5652,5652,5652,5652},{4,4,4,4},4}
R{71501,0,{{7,31}},4100,{4379},{5217,5217,5217,5217},{3,6,9,12},2}
R{71502,0,{{7,31}},4101,{2343,4362,4509,5607,5607},{2211,2211,2211,2211},{2,4,6,8},3}
R{71503,0,{{7,31}},4096,{620,624,936,4509},{4405,4604,4604,4604},{4,2,3,4},0}
R{71504,0,{{7,31}},4099,{631,4360,4509},{16996,16996,16996,16996},{12,12,12,12},0}
R{71505,0,{{7,31}},4099,{631,4509,5449},{16996,16996,16996,16996},{12,12,12,12},0}
R{71506,0,{{7,31}},4099,{631,4509,5963},{16996,16996,16996,16996},{12,12,12,12},0}
R{1506,0,{{0,32}},4098,{710,847},{17052,17141,17141,17141},{1,1,1,1},0}
R{1508,0,{{0,32}},4098,{710,850},{12986,13022,13022,13022},{1,1,1,1},0}
R{11507,0,{{0,6},{1,32},{4,7}},4096,{652,652,652,652,715,852},{16583,16638,16638,16638},{1,1,1,1},0}
R{11508,0,{{0,3},{1,32},{2,6}},4096,{650,652,715},{17942,17943,17943,17943},{1,1,1,1},2}
R{11510,0,{{1,32}},4096,{651,16571},{17670,17671,17671,17671},{1,1,1,1},1}
R{11511,0,{{1,32},{5,8}},4096,{652,894},{16411,16445,16445,16445},{1,1,1,1},0}
R{11512,0,{{0,7},{1,32}},4096,{651,651,651,714,824},{16774,16781,16781,16781},{1,1,1,1},0}
R{21505,0,{{2,32}},4096,{744,744},{13456,13518,13518,13518},{1,1,1,1},0}
R{21506,0,{{2,32}},4099,{673,673,818,848,12952},{12945,13028,13028,13028},{1,1,1,1},0}
R{31504,0,{{3,32}},4099,{819,826,826,826},{12866,12904,12904,12904},{1,1,1,1},0}
R{31505,0,{{3,32}},4099,{819,826,834,2838},{15053,15058,15058,15058},{1,1,1,1},4}
R{31506,0,{{0,8},{3,32}},4099,{706,817,826,826},{12714,12781,12781,12781},{1,1,1,1},0}
R{41505,0,{{4,32}},4099,{680,848,851,12568},{12570,13707,13707,13707},{1,1,1,1},0}
R{51503,0,{{4,8},{5,32}},4099,{852,852,889,894},{12967,13043,13043,13043},{1,1,1,1},0}
R{51504,0,{{5,32}},4098,{2142,12507},{15269,15269,15269,15269},{1,1,1,1},2}
R{61504,0,{{6,32}},4101,{937,4163,16448},{16454,16493,16493,16493},{1,1,1,1},0}
R{61507,0,{{6,32}},4101,{937,4157,16919},{16907,16927,16927,16927},{1,1,1,1},1}
R{71507,0,{{7,32}},4096,{610,615,4357,4370,4504,4504,4504,4504},{4510,4577,4577,4577},{33,33,33,99},0}
R{71508,0,{{7,32}},4096,{610,612,615,4357,4370,4504,4504,4504},{2393,2393,2393,2393},{3,6,9,12},3}
R{71509,0,{{7,32}},4096,{936,4354},{4404,4587,4587,4587},{1,1,1,1},0}
R{71510,0,{{7,32}},4096,{610,615,626,4357,4370,4504,4504,4504},{2392,2392,2392,2392},{3,6,9,12},3}
R{71511,0,{{7,32}},4096,{936,5461},{4404,4587,4587,4587},{1,1,1,1},0}
R{77629,0,{{0,6},{1,32},{4,7}},4096,{651,651,652,652,715,852},{16583,16638,16638,16638},{1,1,1,1},0}
R{1509,0,{{0,33},{1,8}},4098,{651,710,933},{17217,17225,17225,17225},{1,1,1,1},0}
R{1510,0,{{0,33},{1,5}},4098,{649,711,711},{17424,17425,17425,17425},{1,1,1,1},0}
R{11513,0,{{1,33}},4096,{652,710,852},{16473,16748,16748,16748},{1,1,1,1},0}
R{11514,0,{{1,33}},4096,{651,16516},{17666,17667,17667,17667},{1,1,1,1},1}
R{11515,0,{{1,33}},4102,{16655},{17955,17955,17955,17955},{1,1,1,1},3}
R{11516,0,{{1,33},{4,6}},4099,{662,680,851},{12936,13025,13025,13025},{1,1,1,1},0}
R{11517,0,{{0,4},{1,33},{4,7}},4096,{648,651,651,651,657,715,818,852},{16966,16981,16981,16981},{1,1,1,1},1}
R{21507,1994,{{2,33}},4099,{744,744,744,744,744,744,2143},{760,760,760,760},{3,6,9,12},2}
R{21508,0,{{2,33}},4099,{744,744},{760,760,760,760},{1,2,3,4},0}
R{21511,0,{{2,33}},4099,{648,16834},{18076,18077,18077,18077},{1,1,1,1},1}
R{31507,0,{{3,33}},4099,{819,825,825,825,826,826},{12610,12670,12670,12670},{1,1,1,1},0}
R{31509,0,{{3,33},{5,14}},4098,{937,2150,2150,2171},{18681,18681,18681,18681},{8,16,20,24},3}
R{41506,0,{{4,33}},4099,{825,848,851},{14817,14818,14818,14818},{1,1,1,1},0}
R{41507,0,{{4,33}},4099,{850,13004},{14145,14146,14146,14146},{1,1,1,1},1}
R{41508,0,{{4,33}},4097,{820,858},{13571,13609,13609,13609},{1,1,1,1},0}
R{51505,2026,{{5,33}},4098,{880,880,880,894,894,894,2130},{1248,1248,1248,1248},{18,24,30,36},2}
R{51506,0,{{5,33}},4098,{880,894},{1248,1248,1248,1248},{6,8,10,12},1}
R{61505,0,{{5,27},{6,33}},4101,{891,891,914},{5350,5350,5350,5350},{3,6,9,12},4}
R{61506,0,{{6,33}},4101,{937,4157,16386},{16387,16700,16700,16700},{1,1,1,1},0}
R{61508,0,{{6,33}},4099,{1882,1882,1883,1883,1885,1885,1885},{1860,1860,1860,1860},{1,1,1,1},2}
R{71512,0,{{7,33}},4099,{611,4354,4509},{16999,16999,16999,16999},{12,12,12,12},0}
R{71513,0,{{7,33}},4096,{614,615,4361},{4459,4267,4267,4267},{1,1,1,1},0}
R{71515,2041,{{7,33}},4096,{612,614,633,936,1776,4382,4388,5650},{5658,5658,5659,5659},{2,4,2,4},4}
R{71516,0,{{7,33}},4099,{611,4509,5461},{16999,16999,16999,16999},{12,12,12,12},0}
R{1511,0,{{0,34},{1,7}},4099,{660,710,4509},{1176,1176,1176,1176},{33,66,99,99},1}
R{1512,0,{{0,34},{1,6}},4099,{662,717,717},{12292,12334,12334,12334},{1,1,1,1},0}
R{11520,0,{{1,34}},4096,{653,710},{16467,16739,16739,16739},{1,1,1,1},0}
R{11521,0,{{1,34}},4102,{12522},{16110,16110,16110,16110},{1,1,1,1},3}
R{11522,0,{{1,34}},4096,{651,651,707},{17044,17115,17115,17115},{1,1,1,1},0}
R{21509,0,{{2,34}},4099,{673,673,818,848,12824},{12817,12893,12893,12893},{1,1,1,1},0}
R{21510,0,{{2,34}},4099,{744,760,760,760},{13209,13213,13213,13213},{1,1,1,1},0}
R{31510,0,{{3,34}},4099,{817,825,825,834},{1194,1194,1194,1194},{33,66,99,99},1}
R{31511,0,{{3,34},{4,20}},4099,{825,834,850,1699,1700},{14857,14861,14861,14861},{1,1,1,1},2}
R{31512,0,{{3,34}},4098,{818,826,826,826},{12970,13035,13035,13035},{1,1,1,1},0}
R{41510,0,{{3,8},{4,34}},4099,{825,848,848},{12994,13040,13040,13040},{1,1,1,1},0}
R{51507,0,{{4,9},{5,34}},4099,{825,852,894},{12835,12913,12913,12913},{1,1,1,1},0}
R{61509,0,{{6,34}},4101,{937,4163,16465},{16471,16490,16490,16490},{1,1,1,1},0}
R{61510,0,{{6,34}},4096,{933,933},{1109,1109,1109,1109},{1,1,1,1},0}
R{71517,0,{{7,34}},4096,{611,936,4509},{4364,4591,4591,4591},{4,4,4,4},0}
R{71518,0,{{7,34}},4096,{610,936,4509},{4499,4573,4573,4573},{4,4,4,4},0}
R{1513,1984,{{0,35}},4098,{699,1642,1644,1647},{1672,1672,1672,1672},{1,1,1,1},2}
R{1514,0,{{0,35}},4098,{2133,17052},{18403,18403,18403,18403},{1,1,1,1},2}
R{1515,1986,{{0,35}},4098,{699,699,699,1657},{716,716,716,716},{3,6,9,12},2}
R{1516,0,{{0,35}},4099,{2533,2546},{19200,19200,19200,19200},{33,66,99,99},4}
R{1518,0,{{0,35},{4,30}},4099,{712,721,721,721,851},{43,43,43,43},{1,1,1,1},1}
R{1520,1987,{{0,35}},4099,{1657,2533,2533,2533,2546,2546,2546},{19200,19200,19200,19200},{99,99,99,99},4}
R{1521,1985,{{0,35}},4098,{699,1642,1643,1648},{1673,1673,1673,1673},{1,1,1,1},2}
R{1522,0,{{0,35}},4098,{699},{716,716,716,716},{1,2,3,4},0}
R{11523,0,{{1,35},{4,7}},4099,{680,680,826,851,851},{12808,12890,12890,12890},{1,1,1,1},0}
R{11524,0,{{1,35}},4096,{2134,16774},{18062,18062,18062,18062},{1,1,1,1},2}
R{11525,0,{{1,35},{4,5}},4099,{674,674,818,12824},{14243,14244,14244,14244},{1,1,1,1},0}
R{11526,0,{{1,35}},4096,{653,16745},{17974,17975,17975,17975},{1,1,1,1},1}
R{11531,0,{{1,35}},4096,{662,662,714},{12300,12335,12335,12335},{1,1,1,1},0}
R{21512,0,{{2,35}},4099,{800,13456},{13471,13524,13524,13524},{1,1,1,1},0}
R{21514,0,{{2,35}},4099,{814,13456},{13473,13526,13526,13526},{1,1,1,1},0}
R{21515,0,{{2,35}},4099,{809,13456},{13470,13523,13523,13523},{1,1,1,1},0}
R{21516,0,{{2,35}},4099,{807,13456},{13444,13522,13522,13522},{1,1,1,1},0}
R{21517,0,{{2,35}},4099,{1766,13456},{15801,15802,15802,15802},{1,1,1,1},3}
R{21518,0,{{2,35}},4096,{1675,13456},{14654,14654,14654,14654},{1,1,1,1},2}
R{21519,0,{{2,35}},4099,{795,13456},{13472,13525,13525,13525},{1,1,1,1},0}
R{21520,0,{{2,35}},4099,{799,13456},{13474,13527,13527,13527},{1,1,1,1},0}
R{21521,0,{{2,35}},4099,{796,13456},{13443,13528,13528,13528},{1,1,1,1},0}
R{21522,0,{{2,35}},4099,{806,13456},{13468,13521,13521,13521},{1,1,1,1},0}
R{31515,0,{{3,35},{4,20}},4099,{826,828,828,850,1700},{14326,14330,14330,14330},{1,1,1,1},2}
R{31516,0,{{2,9},{3,35}},4098,{744,841,841,937},{17308,17308,17308,17308},{8,12,16,20},0}
R{31517,0,{{3,35}},4100,{832,832},{820,820,820,820},{1,1,1,1},0}
R{31518,2010,{{3,35}},4100,{832,832,832,832,832,832,2128},{820,820,820,820},{3,3,3,3},2}
R{41511,0,{{4,35}},4099,{1977,12570},{14493,14493,14493,14493},{1,1,1,1},2}
R{41512,2016,{{4,35}},4103,{635,859,1642,1645,1647,4509},{873,873,873,873},{1,1,1,1},2}
R{41513,2016,{{4,35}},4103,{635,859,1644,1645,1647,4509},{1978,1978,1978,1978},{1,1,1,1},2}
R{41514,2018,{{4,35}},4103,{635,635,635,859,859,859,2129,4509},{851,851,851,851},{3,3,3,3},2}
R{41515,0,{{4,35}},4103,{635,859,4509},{851,851,851,851},{1,1,1,1},0}
R{41516,0,{{4,35}},4099,{850,12882},{14265,14266,14266,14266},{1,1,1,1},1}
R{41523,2017,{{4,35}},4101,{859,1643,1644,1648},{2140,2140,2140,2140},{1,1,1,1},2}
R{51509,0,{{5,35}},4099,{885,889},{12414,12413,12413,12413},{1,1,1,1},0}
R{61511,0,{{6,35}},4103,{637,775,2792},{2791,2791,2791,2791},{3,6,9,12},4}
R{61513,0,{{6,35}},4098,{637,772,2792},{2786,2786,2786,2786},{3,6,9,12},4}
R{61514,0,{{6,35}},4101,{637,770,2792},{2789,2789,2789,2789},{3,6,9,12},4}
R{61515,0,{{6,35}},4100,{637,774,2792},{2788,2788,2788,2788},{3,6,9,12},4}
R{61516,0,{{6,35}},4097,{637,773,2792},{2785,2785,2785,2785},{3,6,9,12},4}
R{61517,0,{{6,35}},4099,{947,949,1134,1134},{4169,4169,4169,4169},{33,66,99,99},1}
R{61518,0,{{6,35}},4096,{637,769,2792},{2784,2784,2784,2784},{3,6,9,12},4}
R{61519,0,{{6,35}},4101,{937,4157,16406},{16410,16692,16692,16692},{1,1,1,1},0}
R{61520,0,{{6,35}},4099,{637,771,2792},{2787,2787,2787,2787},{3,6,9,12},4}
R{61521,0,{{6,35}},4102,{637,776,2792},{2790,2790,2790,2790},{3,6,9,12},4}
R{71519,2042,{{7,35}},4096,{610,627,633,4378,4570,5568},{5625,5626,5626,5626},{1,1,1,1},3}
R{71521,0,{{7,35}},4096,{936,4375,4447,4450,4509},{4419,4333,4333,4333},{1,1,1,1},0}
R{71522,0,{{7,35}},4099,{610,4358,4509},{17000,17000,17000,17000},{12,12,12,12},0}
R{71523,0,{{7,35}},4096,{610,615,627,4570,5703},{5766,5766,5767,5767},{2,4,2,4},4}
R{71524,2042,{{7,35}},4096,{627,2503,4362,4445},{5779,5779,5779,5779},{2,4,6,8},4}
R{1523,0,{{0,36}},4099,{834,1134},{2396,2396,2396,2396},{1,1,1,1},3}
R{1524,0,{{0,36}},4099,{706,706,706,706,706,826,826},{26,26,26,26},{1,1,1,1},0}
R{1525,0,{{0,36},{1,8}},4098,{2855,17217},{19231,19241,19241,19241},{1,1,1,1},4}
R{11528,0,{{1,36},{4,2}},4099,{674,674,818,12952},{14118,14119,14119,14119},{1,1,1,1},0}
R{11529,0,{{1,36}},4096,{1681},{2008,2008,2008,2008},{1,1,1,1},2}
R{11530,0,{{1,36}},4096,{652},{666,666,666,666},{1,1,1,1},0}
R{11532,0,{{0,8},{1,36},{2,25}},4096,{650,652,652,653,714},{18214,18215,18215,18215},{1,1,1,1},2}
R{11533,1995,{{1,36}},4096,{652,652,652,652,652,652,2144},{666,666,666,666},{6,6,6,6},2}
R{11535,0,{{0,11},{1,36},{4,7}},4096,{648,651,657,707,816,852},{16900,16918,16918,16918},{1,1,1,1},1}
R{12012,0,{{0,6},{1,36},{4,7}},4096,{652,652,652,652,652,715,852},{16589,16931,16931,16931},{1,1,1,1},0}
R{21523,0,{{2,36}},4099,{760,760,760,2841},{15939,15947,15947,15947},{1,1,1,1},4}
R{21524,0,{{2,36}},4099,{673,673,673,673,818,848,12568},{12561,12665,12665,12665},{1,1,1,1},0}
R{21525,0,{{2,36}},4099,{648,16512},{17686,17687,17687,17687},{1,1,1,1},1}
R{31519,0,{{3,36},{4,20}},4099,{828,828,850,1699,1699,1699,1700},{14425,14432,14432,14432},{1,1,1,1},2}
R{31520,0,{{3,36}},4099,{819,826,12743},{14047,14048,14048,14048},{1,1,1,1},1}
R{31521,0,{{3,36}},4099,{1964,12610},{14491,14491,14491,14491},{1,1,1,1},2}
R{31522,0,{{3,36}},4099,{817,826,826,827},{12842,12905,12905,12905},{1,1,1,1},0}
R{41519,0,{{4,36}},4103,{695,859,4509},{851,851,851,851},{1,1,1,1},0}
R{41520,2016,{{4,36}},4103,{695,859,1644,1645,1647,4509},{1978,1978,1978,1978},{1,1,1,1},2}
R{41521,0,{{4,36}},4097,{871,13571},{13685,13685,13685,13685},{1,1,1,1},2}
R{41524,2016,{{4,36}},4103,{695,859,1642,1645,1647,4509},{873,873,873,873},{1,1,1,1},2}
R{51510,0,{{4,9},{5,36}},4099,{852,852,852,889,889},{12583,13717,13717,13717},{1,1,1,1},0}
R{61522,0,{{6,36}},4102,{557,933,933},{4164,4164,4164,4164},{8,10,11,12},0}
R{61523,0,{{6,36}},4099,{2301},{2316,2316,2316,2316},{33,66,99,99},3}
R{71525,0,{{7,36}},4097,{622,936,5152},{5196,5207,5207,5207},{2,2,2,2},2}
R{71526,0,{{7,36}},4098,{625,4365,4366,4389,4390,4432,4445,4468},{4555,4321,4321,4321},{1,1,1,1},0}
R{1526,0,{{0,37}},4098,{716,917},{17348,17375,17845,17845},{1,1,1,1},0}
R{1527,0,{{0,37}},4098,{710,17082},{17446,17447,17447,17447},{1,1,1,1},1}
R{11536,0,{{1,37}},4096,{652,652,660,851},{16399,16695,16695,16695},{1,1,1,1},0}
R{11538,0,{{1,37},{4,14}},4096,{660,662,848,850},{14329,14332,14332,14332},{1,1,1,1},2}
R{11539,0,{{1,37}},4096,{651,16930},{16946,16947,16947,16947},{1,1,1,1},1}
R{11540,0,{{1,37}},4099,{674,674,674,674,818,850,12568},{13783,13784,13784,13784},{1,1,1,1},0}
R{11541,0,{{1,37}},4096,{652,652,851,2848},{18766,18772,18772,18772},{1,1,1,1},4}
R{11542,0,{{1,37},{4,8}},4099,{662,680,680,680,680,851},{12552,12662,12662,12662},{1,1,1,1},0}
R{21526,0,{{2,37}},4099,{760,760,760},{13082,13059,13059,13059},{1,1,1,1},0}
R{31523,2009,{{3,37}},4099,{820,820,820,1641,1642,1648},{2424,2424,2424,2424},{1,1,1,1},3}
R{31524,0,{{3,37}},4099,{1702,14857},{14855,14855,14855,14855},{1,1,1,1},2}
R{31525,0,{{3,37}},4099,{820,820,820},{827,827,827,827},{1,1,1,1},0}
R{31526,0,{{3,37}},4099,{819,826,12870},{14275,14276,14276,14276},{1,1,1,1},1}
R{41525,0,{{4,37}},4098,{851,914,915},{13195,13219,13219,13219},{1,1,1,1},0}
R{41526,0,{{4,37}},4099,{817,851},{13081,13069,13069,13069},{1,1,1,1},0}
R{41527,0,{{3,28},{4,37}},4099,{850,1699,1699,1700,1700},{15314,15318,15318,15318},{1,1,1,1},2}
R{41528,0,{{4,37}},4099,{850,12630},{14344,14345,14345,14345},{1,1,1,1},1}
R{51511,0,{{5,37}},4098,{864,895},{13459,13502,13502,13502},{1,1,1,1},0}
R{51512,0,{{4,24},{5,37}},4099,{1618,1623,1717},{15165,15169,15169,15169},{1,1,1,1},2}
R{61524,0,{{6,37}},4103,{929,930,1134},{1182,1182,1182,1182},{33,66,99,99},1}
R{61526,2035,{{6,37}},4100,{2131,2155,2155,2155},{2229,2229,2229,2229},{3,6,9,12},3}
R{61528,0,{{6,37}},4100,{2155},{2229,2229,2229,2229},{1,2,3,4},3}
R{71527,0,{{7,37}},4096,{627,632,632,632,632,4378},{4496,4497,4497,4497},{12,1,1,1},0}
R{71528,2042,{{7,37}},4096,{627,632,632,632,632,1617,4378},{5646,5646,5646,5646},{3,6,9,12},2}
R{71529,0,{{7,37}},4101,{4360,4360,4360,4360},{17876,17877,17877,17877},{2,1,2,3},1}
R{71530,0,{{7,37}},4101,{5449,5449,5449,5449},{17876,17877,17877,17877},{2,1,2,3},3}
R{1528,0,{{0,38},{5,15}},4098,{710,710,828,897,927},{17162,17180,17180,17180},{1,1,1,1},0}
R{1529,0,{{0,38},{1,30}},4099,{660,660,710,710},{144,144,144,144},{1,1,1,1},3}
R{11543,0,{{1,38},{2,15}},4096,{651,652,793},{16460,16749,16749,16749},{1,1,1,1},0}
R{11544,0,{{1,38},{2,12}},4096,{648,662,662,744,850,914},{15167,15171,15171,15171},{1,1,1,1},2}
R{11545,0,{{0,6},{1,38}},4096,{652,715},{16650,16664,16664,16664},{1,1,1,1},0}
R{11547,0,{{1,38}},4096,{652,16747},{17978,17979,17979,17979},{1,1,1,1},1}
R{21527,0,{{2,38}},4096,{749,749,749,749},{653,653,653,653},{1,1,1,1},0}
R{21528,0,{{2,38}},4099,{2136,13444},{15558,15558,15558,15558},{1,1,1,1},2}
R{21529,0,{{2,38}},4099,{648,16450},{17984,17985,17985,17985},{1,1,1,1},1}
R{21530,0,{{2,38}},4099,{2137,13471},{15559,15559,15559,15559},{1,1,1,1},2}
R{31527,0,{{3,38}},4099,{819,826,12614},{14354,14355,14355,14355},{1,1,1,1},1}
R{31528,0,{{3,38}},4099,{817,826,826,826},{12586,12671,12671,12671},{1,1,1,1},0}
R{31529,0,{{3,38}},4099,{2150,2150,2150,2150,2150,2150,2150,2288},{16281,16282,16282,16282},{1,1,1,1},4}
R{31530,0,{{3,38}},4099,{827,847,847,847,847,847,847,847},{13075,13060,13060,13060},{1,1,1,1},0}
R{31531,0,{{3,38}},4099,{1702,14326},{14324,14324,14324,14324},{1,1,1,1},2}
R{41529,0,{{4,38}},4101,{851,913,12440},{12443,12481,12481,12481},{1,1,1,1},0}
R{51513,2026,{{5,38}},4098,{880,880,880,884,884,884,2130},{1515,1515,1515,1515},{18,24,30,36},2}
R{51514,0,{{3,21},{4,24},{5,38}},4099,{529,850,855,1618,1623,1717},{14858,14862,14862,14862},{1,1,1,1},2}
R{51515,0,{{5,38}},4098,{880,884},{1515,1515,1515,1515},{6,8,10,12},1}
R{61525,0,{{6,38}},4101,{937,4157,16411},{16417,16439,16439,16439},{1,1,1,1},0}
R{61527,0,{{1,13},{6,38}},4096,{649,947},{17343,17343,17343,17343},{33,99,99,99},0}
R{61529,0,{{0,31},{6,38}},4099,{704,947,1230},{4184,4184,4184,4184},{33,99,99,99},1}
R{61530,0,{{6,38}},4101,{633,633,2310,2316},{18732,18732,18733,19185},{6,9,9,9},3}
R{71533,0,{{7,38}},4096,{630,913},{4488,4488,4488,4488},{1,1,1,1},0}
R{71534,0,{{7,38}},4096,{612,614,4387,5581},{4381,4381,4574,4574},{6,12,6,12},0}
R{71535,0,{{7,38}},4096,{612,614,4387,4435},{4381,4381,4574,4574},{6,12,6,12},0}
R{1530,0,{{0,39}},4098,{712,715,820,826},{17155,17179,17179,17179},{1,1,1,1},0}
R{1531,0,{{0,39}},4099,{704,937,1134},{1167,1167,1167,1167},{33,66,99,99},1}
R{1532,0,{{0,39}},4099,{705,1221,1248},{18154,18154,18154,18154},{33,66,99,99},1}
R{11548,0,{{1,39}},4096,{1681,18214},{18216,18216,18216,18216},{1,1,1,1},2}
R{11549,0,{{0,4},{1,39},{4,7}},4096,{648,653,715,818,852,2857},{19276,19281,19281,19281},{1,1,1,1},4}
R{11550,0,{{1,39},{2,25},{4,20}},4096,{652,652,652,653,714,792,848},{18375,18376,18376,18376},{1,1,1,1},2}
R{11551,0,{{1,39},{4,9}},4099,{662,852,852},{12450,12525,12525,12525},{1,1,1,1},0}
R{11552,0,{{1,39},{2,19}},4096,{652,652,744,796},{16524,16803,16803,16803},{1,1,1,1},0}
R{21531,1994,{{2,39}},4096,{653,653,2143},{19013,19014,19014,19014},{1,1,1,1},3}
R{21532,0,{{2,39}},4096,{744,914,12424},{12425,12533,12533,12533},{1,1,1,1},0}
R{21533,0,{{2,39}},4099,{760,760,2842},{16301,16304,16304,16304},{1,1,1,1},4}
R{21534,0,{{2,39}},4099,{760,760,790},{13083,13066,13066,13066},{1,1,1,1},0}
R{31532,0,{{3,39}},4099,{1702,14425},{14423,14423,14423,14423},{1,1,1,1},2}
R{31533,0,{{3,39}},4099,{1828,1829,2274},{15905,15906,15906,15906},{1,1,1,1},3}
R{31534,0,{{3,39}},4099,{826,932},{12499,12540,12540,12540},{1,1,1,1},0}
R{41530,0,{{4,39},{6,10}},4099,{851,937,4509},{2012,2012,2012,2012},{1,1,1,1},2}
R{41531,0,{{4,39}},4099,{818,858},{13089,13070,13070,13070},{1,1,1,1},0}
R{41532,0,{{4,39}},4099,{848,12998},{14155,14156,14156,14156},{1,1,1,1},1}
R{51516,0,{{3,23},{4,24},{5,39}},4099,{529,828,855,1618,1623,1717},{14327,14331,14331,14331},{1,1,1,1},2}
R{61531,0,{{6,39}},4099,{928,928,934},{947,947,947,947},{3,6,9,12},0}
R{61532,0,{{6,39}},4101,{637,913,2513},{1023,1023,1023,1023},{3,6,9,12},4}
R{61533,0,{{6,39}},4099,{637,947,16589},{16594,16928,16928,16928},{1,1,1,1},0}
R{61534,2037,{{6,39}},4101,{914,2175,2175},{2310,2310,2310,2310},{33,66,99,99},3}
R{61535,0,{{6,39}},4101,{637,913,920},{1023,1023,1023,1023},{2,4,6,8},0}
R{71537,0,{{7,39}},4096,{633,936,4273,4356,4387,4390,5452},{5590,5591,5591,5591},{1,1,1,1},3}
R{71538,0,{{3,2},{7,39}},4099,{825,2109,5232},{5233,5233,5233,5233},{4,6,9,12},2}
R{71539,0,{{7,39}},4099,{611,4400,4509,4570},{17019,17019,17019,17019},{6,8,10,12},1}
R{1539,0,{{0,40}},4099,{711,711,711,711,711,721,721,721},{359,359,359,359},{1,1,1,1},4}
R{1540,0,{{0,40}},4099,{716,716,716,716},{24,24,24,24},{1,1,1,1},0}
R{11553,1993,{{1,40}},4099,{2230,2233,12552},{14531,14531,14531,14531},{1,1,1,1},3}
R{11554,0,{{1,40}},4096,{653,653,848},{16537,16635,16635,16635},{1,1,1,1},0}
R{11556,0,{{1,40}},4098,{666},{676,676,676,676},{1,1,1,1},0}
R{11557,0,{{1,40}},4096,{653,653,653},{17036,17147,17147,17147},{1,1,1,1},0}
R{21535,0,{{2,40}},4099,{800,13518},{13471,14595,14595,14595},{1,1,1,1},0}
R{21536,0,{{2,40}},4099,{796,13518},{13443,14599,14599,14599},{1,1,1,1},0}
R{21538,0,{{2,40}},4099,{814,13518},{13473,14597,14597,14597},{1,1,1,1},0}
R{21539,0,{{2,40}},4099,{807,13518},{13444,14593,14593,14593},{1,1,1,1},0}
R{21540,0,{{2,40}},4099,{760,12680},{12681,12772,12772,12772},{1,1,1,1},0}
R{21541,0,{{2,40}},4099,{806,13518},{13468,14592,14592,14592},{1,1,1,1},0}
R{21542,0,{{2,40}},4099,{799,13518},{13474,14598,14598,14598},{1,1,1,1},0}
R{21543,2000,{{2,40}},4096,{644,644,644,644,1645,1646,1647},{1835,1835,1835,1835},{1,1,1,1},2}
R{21544,0,{{2,40}},4099,{795,13518},{13472,14596,14596,14596},{1,1,1,1},0}
R{21545,0,{{2,40}},4099,{809,13518},{13470,14594,14594,14594},{1,1,1,1},0}
R{21547,0,{{2,40}},4096,{644,644,644,644},{653,653,653,653},{1,1,1,1},0}
R{31536,0,{{3,40}},4099,{820,820,827,850},{2400,2400,2400,2400},{3,3,3,3},3}
R{31537,0,{{3,40},{6,36}},4101,{825,826,1882,2507,4154},{19252,19252,19252,19252},{33,66,99,99},4}
R{31538,0,{{2,8},{3,40}},4099,{661,819,826,827,827},{12474,12479,12479,12479},{1,1,1,1},0}
R{41533,0,{{4,40}},4099,{870,15314},{15312,15312,15312,15312},{1,1,1,1},2}
R{41535,0,{{4,40}},4101,{851,851,913,12696},{12699,12787,12787,12787},{1,1,1,1},0}
R{41536,0,{{4,40}},4099,{672,824,851,851},{14176,14177,14177,14177},{1,1,1,1},0}
R{51517,0,{{5,40}},4098,{824,880,880,880,880,880,880,893},{17026,17033,17033,17033},{1,1,1,1},0}
R{51519,0,{{5,40}},4100,{4476},{1586,1586,1586,1586},{1,2,3,4},2}
R{51520,0,{{5,40}},4100,{4316},{1586,1586,1586,1586},{1,1,1,1},2}
R{51521,0,{{3,22},{4,24},{5,40}},4099,{529,852,855,855,1618,1623,1717},{15315,15319,15319,15319},{1,1,1,1},2}
R{61536,2036,{{6,40}},4096,{638,926,4509},{5327,5327,5327,5327},{1,2,3,4},2}
R{61537,0,{{6,40}},4099,{928,928,1108},{947,947,947,947},{2,4,6,8},0}
R{61538,2034,{{6,40}},4099,{928,928,1108,1641,1646,1648},{1775,1775,1775,1775},{2,4,6,8},2}
R{61539,0,{{6,40}},4101,{638,926,4509},{4112,4113,4114,4115},{1,1,1,1},0}
R{61540,2035,{{6,40}},4099,{928,928,928,928,1108,1108,2131},{947,947,947,947},{4,8,12,12},2}
R{71540,2041,{{7,40}},4096,{612,614,633,936,1776,4387,4388,5194},{5213,5213,5213,5214},{2,4,6,2},2}
R{71541,0,{{7,40}},4101,{4412,4491},{4424,4424,4424,4424},{1,1,1,1},0}
R{71542,0,{{7,40}},4096,{614,622,1590,2561,5684,5747},{5743,5744,5744,5744},{1,1,1,1},4}
R{71547,2042,{{7,40}},4096,{627,936,2214,2215,4378,5568},{5577,5578,5578,5578},{1,1,1,1},3}
R{2003,0,{{0,41},{1,38}},4096,{652,652,715,715},{16845,16876,16876,16876},{1,1,1,1},0}
R{2004,0,{{0,41}},4098,{716},{17027,17142,17142,17142},{1,1,1,1},0}
R{12001,0,{{1,41},{4,10}},4099,{662,852},{12706,12718,12718,12718},{1,1,1,1},0}
R{12002,0,{{0,9},{1,41},{4,11}},4096,{653,653,653,653,714,848},{16584,16639,16639,16639},{1,1,1,1},0}
R{12003,0,{{1,41},{2,11}},4096,{653,653,744},{16553,16636,16636,16636},{1,1,1,1},0}
R{12004,0,{{0,14},{1,41}},4096,{652,652,652,716},{16706,16718,16718,16718},{1,1,1,1},0}
R{12005,0,{{1,41},{2,9},{4,15}},4096,{662,662,744,848,850,914},{15317,15321,15321,15321},{1,1,1,1},2}
R{12006,0,{{1,41}},4096,{2135,16845},{18108,18108,18108,18108},{1,1,1,1},2}
R{12007,0,{{1,41}},4099,{662,12337},{12372,12373,12373,12373},{1,1,1,1},1}
R{22001,0,{{2,41}},4096,{644,1226,1226,1226,1226,1226,1226},{653,653,653,653},{1,1,1,1},0}
R{22002,0,{{2,41}},4096,{653},{663,663,663,663},{1,1,1,1},0}
R{22003,1995,{{2,41}},4096,{653,653,653,653,653,653,2144},{663,663,663,663},{6,6,6,6},2}
R{22004,2000,{{2,41}},4096,{653,1643,1643,1647},{2422,2422,2422,2422},{1,1,1,1},3}
R{32001,0,{{3,41}},4100,{2295,2295},{2296,2296,2296,2296},{1,1,1,1},3}
R{32002,0,{{2,9},{3,41}},4099,{806,806,820,826,827},{12730,12782,12782,12782},{1,1,1,1},0}
R{32003,2010,{{3,41}},4100,{2128,2295,2295,2295,2295,2295,2295},{2296,2296,2296,2296},{3,3,3,3},3}
R{32004,0,{{3,41}},4099,{818,818,825,825},{2553,2553,2553,2553},{33,66,99,99},4}
R{32005,2008,{{3,41}},4099,{2231,2232,13075},{15526,15526,15526,15526},{1,1,1,1},3}
R{42001,0,{{4,41}},4101,{924,930,13192},{13203,13225,13225,13225},{1,1,1,1},0}
R{52001,0,{{5,41}},4098,{711,893},{17610,17611,17611,17611},{1,1,1,1},0}
R{52002,2024,{{5,41}},4098,{881,1643,1646,1647},{1974,1974,1974,1974},{1,1,1,1},2}
R{52003,0,{{4,13},{5,41}},4099,{869,894,927,1700},{15164,15168,15168,15168},{1,1,1,1},2}
R{52004,2025,{{5,41}},4098,{881,1645,1645,1648},{2420,2420,2420,2420},{1,1,1,1},3}
R{62001,0,{{2,18},{6,41}},4096,{650,947},{17340,17340,17340,17340},{33,99,99,99},0}
R{62002,0,{{6,41}},4102,{933,933,1109},{4164,4164,4164,4164},{6,8,10,12},0}
R{62003,2035,{{6,41}},4102,{933,933,933,933,1109,1109,2131},{4164,4164,4164,4164},{12,12,12,12},2}
R{62004,0,{{6,41}},4099,{1108,1630},{947,947,947,947},{2,4,6,8},2}
R{62005,2034,{{6,41}},4099,{1108,1630,1641,1646,1648},{1775,1775,1775,1775},{2,4,6,8},2}
R{72001,0,{{7,41}},4103,{4363,4363,4363,4370},{625,625,625,625},{4,6,9,12},0}
R{72002,0,{{7,41}},4096,{4358,4387,4408,4408,4460,4555,5299},{5172,5172,5173,5173},{6,12,6,12},2}
R{72003,0,{{7,41}},4096,{620,624,936,4380,4509},{4590,4605,4605,4605},{4,2,2,2},1}
R{72005,0,{{7,41}},4103,{936,5217},{5218,5218,5218,5218},{3,3,6,9},2}
R{2005,0,{{0,42},{1,11}},4099,{652,715,820},{16836,16866,16866,16866},{1,1,1,1},0}
R{2006,0,{{0,42}},4099,{705,1222,1515},{17332,17332,17332,17332},{33,66,99,99},1}
R{12008,0,{{1,42},{2,14}},4096,{660,662,744,914,12696,12696},{14860,14863,14863,14863},{1,1,1,1},2}
R{12009,0,{{0,11},{1,42}},4096,{653,653,710},{16644,16665,16665,16665},{1,1,1,1},0}
R{12010,0,{{1,42}},4096,{653,16463},{17990,17991,17991,17991},{1,1,1,1},1}
R{12011,0,{{0,27},{1,42}},4096,{652,652,710,710},{18258,18258,18258,18258},{33,66,99,99},3}
R{12013,0,{{1,42}},4096,{653,716,853},{16475,16750,16750,16750},{1,1,1,1},0}
R{22005,0,{{2,42}},4098,{653,653},{13328,13371,13371,13371},{1,1,1,1},0}
R{22006,0,{{2,42}},4096,{744,914,12936},{12937,13029,13029,13029},{1,1,1,1},0}
R{22008,0,{{2,42}},4096,{736,737,737,737},{2536,2536,2536,2536},{1,1,1,1},4}
R{32006,0,{{2,9},{3,42}},4099,{661,820,826,827,827},{12858,12906,12906,12906},{1,1,1,1},0}
R{32007,2011,{{3,42}},4098,{847,847,847,847,847,847,2145},{1223,1223,1223,1223},{18,24,30,36},2}
R{32008,0,{{3,42}},4098,{847,847},{1223,1223,1223,1223},{6,8,10,12},0}
R{39951,0,{{3,42}},4099,{2296,2296,2296},{2274,2274,2274,2274},{1,1,1,1},3}
R{42002,0,{{4,42}},4101,{851,851,913,12952},{12955,13041,13041,13041},{1,1,1,1},0}
R{52005,0,{{2,11},{5,42}},4098,{653,881},{13461,13503,13503,13503},{1,1,1,1},0}
R{52006,0,{{3,24},{4,25},{5,42}},4099,{529,828,855,1618,1618,1623,1623,1717},{14426,14433,14433,14433},{1,1,1,1},2}
R{62006,0,{{6,42}},4099,{637,947,16704},{16709,16713,16713,16713},{1,1,1,1},0}
R{62007,0,{{6,42}},4101,{937,4163,16919},{16905,16926,16926,16926},{1,1,1,1},0}
R{62008,0,{{6,42}},4099,{637,1775,16594},{18381,18381,18381,18381},{1,1,1,1},2}
R{62009,0,{{6,42}},4099,{1108,2549},{947,947,947,947},{4,8,12,12},4}
R{62010,0,{{6,42}},4101,{541},{4171,4171,4171,4171},{1,2,3,4},0}
R{72004,0,{{7,42}},4101,{615,633,936,1840},{2561,2561,2561,2561},{4,6,9,12},4}
R{72007,0,{{7,42}},4101,{610,615,936},{616,616,616,616},{4,6,9,12},0}
R{72008,0,{{7,42}},4096,{627,936,2236,2237,4378,4503,4509,5562},{5596,5597,5597,5597},{4,4,4,4},3}
R{77630,0,{{0,6},{1,42},{4,7}},4096,{651,651,652,652,652,715,852},{16589,16931,16931,16931},{1,1,1,1},0}
R{2007,0,{{0,43},{1,19}},4098,{652,716,927},{17218,17229,17229,17229},{1,1,1,1},0}
R{2009,0,{{0,43}},4098,{719,850},{12987,13023,13023,13023},{1,1,1,1},0}
R{12014,0,{{1,43},{2,15},{4,5}},4096,{660,660,662,662,744,850,914},{14431,14435,14435,14435},{1,1,1,1},2}
R{12015,0,{{1,43}},4096,{651,652,652,652},{16558,16615,16615,16615},{1,1,1,1},0}
R{12016,0,{{1,43},{4,11}},4099,{662,662,852,852},{12962,13026,13026,13026},{1,1,1,1},0}
R{12017,0,{{0,21},{1,43},{2,19}},4096,{649,649,650,712},{19224,19225,19225,19225},{1,1,1,1},4}
R{12018,0,{{0,11},{1,43},{4,7}},4096,{648,651,657,707,818,852},{16919,16920,16920,16920},{1,1,1,1},1}
R{22009,1994,{{2,43}},4099,{653,653,653,653,653,653,2143},{681,681,681,681},{3,6,9,12},2}
R{22010,1994,{{2,43}},4098,{653,653,2143},{2308,2308,2308,2308},{3,6,9,12},3}
R{22011,0,{{2,43}},4096,{2844,16641},{17968,18531,18531,18531},{1,1,1,1},4}
R{22012,0,{{2,43}},4099,{653,653},{681,681,681,681},{1,2,3,4},0}
R{32009,0,{{3,43}},4099,{817,817,817,817,817,817,817,817},{13085,13068,13068,13068},{1,1,1,1},0}
R{32011,0,{{2,9},{3,43}},4099,{673,819,826,826,827,827},{12602,12627,12627,12627},{1,1,1,1},0}
R{42003,0,{{4,43}},4098,{817,851,851},{13200,13214,13214,13214},{1,1,1,1},0}
R{52007,0,{{5,43}},4098,{880,895},{1249,1249,1249,1249},{6,8,10,12},1}
R{52008,2026,{{5,43}},4098,{880,880,880,895,895,895,2130},{1249,1249,1249,1249},{18,24,30,36},2}
R{52009,0,{{5,43},{6,31}},4099,{882,891,891,898,932,933,937,939},{1115,1115,1115,1115},{2,4,6,8},0}
R{62011,0,{{1,16},{6,43}},4096,{659,947},{19229,19229,19229,19229},{33,99,99,99},4}
R{62012,2035,{{6,43}},4101,{953,953,953,953,953,953,2131},{4171,4171,4171,4171},{3,6,9,12},2}
R{62013,2034,{{6,43}},4101,{953,953,1641,1646,1648},{5307,5307,5307,5307},{1,2,3,4},2}
R{62014,0,{{6,43}},4101,{937,4157,16399},{16403,16693,16693,16693},{1,1,1,1},0}
R{62015,0,{{6,43}},4101,{953,953},{4171,4171,4171,4171},{1,2,3,4},0}
R{62016,0,{{2,19},{6,43}},4102,{744,917,1241,4164},{4217,4217,4217,4217},{33,66,66,99},1}
R{62017,0,{{5,27},{6,43}},4101,{880,880,880,880,914},{5351,5351,5351,5351},{3,6,9,9},4}
R{72009,0,{{7,43}},4101,{5452,5452},{17876,17877,17877,17877},{12,4,8,12},3}
R{72010,0,{{7,43}},4101,{936,4390,4390,4390},{4425,4425,4425,4425},{1,1,1,1},0}
R{72011,2042,{{7,43}},4096,{610,615,627,4378,4445,4570},{5653,5654,5654,5654},{4,4,4,4},4}
R{2010,0,{{0,44}},4098,{716,884},{17091,17127,17127,17127},{1,1,1,1},0}
R{2011,0,{{0,44}},4098,{1673,17027},{17040,17040,17040,17040},{1,1,1,1},2}
R{2012,0,{{0,44}},4099,{706,713},{102,102,102,102},{1,1,1,1},1}
R{12019,0,{{1,44}},4098,{652,662},{17302,17302,17302,17302},{33,66,99,99},1}
R{12020,0,{{1,44}},4096,{2135,16706},{18481,18481,18481,18481},{1,1,1,1},2}
R{12021,0,{{0,12},{1,44}},4096,{652,663,710},{16393,16446,16446,16446},{1,1,1,1},0}
R{12022,0,{{1,44}},4098,{653},{1212,1212,1212,1212},{6,8,10,12},0}
R{12023,1993,{{1,44}},4096,{2230,2233,16584},{16603,16603,16603,16603},{1,1,1,1},3}
R{22013,2002,{{2,44}},4096,{653,663},{2311,2311,2311,2311},{1,2,3,4},3}
R{22014,0,{{2,44}},4099,{744,16845},{18078,18079,18079,18079},{1,1,1,1},1}
R{22015,0,{{2,44}},4096,{652,653},{16456,16752,16752,16752},{1,1,1,1},0}
R{22016,0,{{2,44}},4099,{760,12808},{12809,12894,12894,12894},{1,1,1,1},0}
R{32012,0,{{2,11},{3,44}},4099,{744,846,846},{13322,13361,13361,13361},{1,1,1,1},0}
R{32013,0,{{3,44}},4098,{829,838,956,1278},{13931,13932,13932,13932},{1,1,1,1},1}
R{42004,0,{{4,44}},4099,{1972,13203},{15866,15866,15866,15866},{1,1,1,1},2}
R{42005,0,{{4,44}},4099,{1970,13203},{15864,15864,15864,15864},{1,1,1,1},2}
R{42006,0,{{4,44}},4099,{1971,13203},{15865,15865,15865,15865},{1,1,1,1},2}
R{42007,0,{{4,44}},4099,{1969,13203},{15863,15863,15863,15863},{1,1,1,1},2}
R{52010,0,{{4,11},{5,44}},4099,{848,864,881},{13713,12790,12790,12790},{1,1,1,1},0}
R{52011,0,{{5,44}},4099,{1716,15164},{15162,15162,15162,15162},{1,1,1,1},2}
R{52012,2025,{{5,44}},4098,{2230,2233,17610},{18035,18035,18035,18035},{1,1,1,1},3}
R{62019,0,{{1,23},{6,44}},4096,{637,651,824},{1218,1218,1218,1218},{6,8,10,12},0}
R{62020,0,{{6,44}},4099,{637,947,16583},{16588,16929,16929,16929},{1,1,1,1},0}
R{62021,0,{{4,1},{6,44}},4099,{850,1656,4112,4112,4112,4112},{13684,13684,13684,13684},{1,1,1,1},2}
R{62022,2037,{{2,4},{6,44}},4096,{671,1887,2154,2301,2310},{2238,2238,2238,2238},{12,12,12,12},3}
R{72013,2042,{{7,44}},4097,{627,1111,1523,2112,4570,5703},{5729,5730,5730,5730},{1,1,1,1},4}
R{72014,2041,{{7,44}},4101,{936,1840},{1776,1776,1776,1776},{1,2,3,4},2}
R{72015,0,{{7,44}},4096,{610,615,936,4370,4509},{4356,4292,4292,4292},{4,4,4,4},0}
R{72018,0,{{7,44}},4096,{619,4377,4390,4509,5740},{5750,5751,5751,5751},{1,1,1,1},4}
R{72019,0,{{7,44}},4096,{619,4390,4509,5667,5740},{5750,5751,5751,5751},{1,1,1,1},4}
R{72027,2041,{{7,44}},4101,{2702},{2710,2710,2710,2710},{1,2,3,4},4}
R{2013,0,{{0,45}},4098,{701},{718,718,718,718},{1,2,3,4},0}
R{2015,0,{{0,45},{6,29}},4100,{690,833,4509},{1134,1134,1134,1134},{12,12,12,12},1}
R{2017,1986,{{0,45}},4098,{701,701,701,1657},{718,718,718,718},{3,6,9,12},2}
R{12024,0,{{1,45},{4,12}},4099,{662,825,852},{12836,12891,12891,12891},{1,1,1,1},0}
R{12025,0,{{1,45}},4096,{2134,16589},{18384,18384,18384,18384},{1,1,1,1},2}
R{12026,0,{{1,45}},4096,{653,16806},{17672,17673,17673,17673},{1,1,1,1},1}
R{12027,1993,{{1,45}},4096,{2230,2233,16644},{17957,17957,17957,17957},{1,1,1,1},3}
R{12029,0,{{1,45}},4096,{652,653,653},{17061,17409,17409,17409},{1,1,1,1},0}
R{12030,0,{{1,45}},4096,{653,17150},{17448,17449,17449,17449},{1,1,1,1},1}
R{22018,0,{{2,45}},4099,{793,13328},{13320,13387,13387,13387},{1,1,1,1},0}
R{22020,0,{{2,45}},4099,{792,13328},{13317,13388,13388,13388},{1,1,1,1},0}
R{22021,0,{{2,45}},4098,{1835,13328},{14790,14790,14790,14790},{1,1,1,1},2}
R{22022,0,{{2,45}},4099,{2536,2536},{2551,2551,2551,2551},{1,2,3,4},4}
R{22023,0,{{2,45}},4099,{790,13328},{13338,13382,13382,13382},{1,1,1,1},0}
R{22024,1994,{{2,45}},4099,{2143,2536,2536,2536,2536,2536,2536},{2551,2551,2551,2551},{3,6,9,12},4}
R{22025,0,{{2,45}},4099,{811,13328},{13340,13384,13384,13384},{1,1,1,1},0}
R{22026,0,{{2,45}},4099,{788,13328},{13319,13381,13381,13381},{1,1,1,1},0}
R{22027,0,{{2,45}},4099,{815,13328},{13342,13386,13386,13386},{1,1,1,1},0}
R{22028,0,{{2,45}},4099,{808,13328},{13339,13383,13383,13383},{1,1,1,1},0}
R{22029,0,{{2,45}},4099,{798,13328},{13341,13385,13385,13385},{1,1,1,1},0}
R{32014,2009,{{3,45}},4099,{816,820,820,1644,1646,1648},{2425,2425,2425,2425},{1,1,1,1},3}
R{32016,0,{{3,45}},4099,{816,820,820},{828,828,828,828},{1,1,1,1},0}
R{32017,0,{{3,45}},4099,{820,827,827,840},{12467,12541,12541,12541},{1,1,1,1},0}
R{32018,2008,{{3,45}},4099,{816,820,820,1643,1643,1647},{1702,1702,1702,1702},{1,1,1,1},2}
R{42008,0,{{4,45}},4101,{851,851,913,12824},{12827,12911,12911,12911},{1,1,1,1},0}
R{42009,0,{{3,27},{4,45}},4099,{820,826,827,850,851,851},{13810,13811,13811,13811},{1,1,1,1},0}
R{42010,0,{{4,45}},4099,{872,12955},{15320,15320,15320,15320},{1,1,1,1},2}
R{42011,0,{{3,4},{4,45}},4099,{817,817,834,1276,1276},{14067,14074,14074,14074},{1,1,1,1},1}
R{52013,0,{{5,45}},4099,{848,881},{13711,13829,13829,13829},{1,1,1,1},0}
R{52014,0,{{0,6},{5,45}},4098,{715,824,893,893,2851},{18956,18959,18959,18959},{1,1,1,1},4}
R{62023,0,{{1,14},{6,45}},4098,{649,937,4171},{1243,1243,1243,1243},{6,8,10,12},1}
R{62025,0,{{6,45}},4101,{937,4171,16451},{17605,17606,17606,17606},{1,1,1,1},0}
R{62026,0,{{6,45}},4099,{637,1775,16709},{18220,18220,18220,18220},{1,1,1,1},2}
R{62027,0,{{6,45}},4100,{928,928,928,928},{932,932,932,932},{3,6,9,12},0}
R{62028,0,{{1,22},{6,45}},4096,{651,947},{17312,17312,17312,17312},{33,99,99,99},3}
R{72016,0,{{7,45}},4096,{612,615,626,936,4387,4390,5569,5569},{5586,5587,5587,5587},{1,1,1,1},3}
R{72017,0,{{7,45}},4101,{5450},{17876,17877,17877,17877},{4,2,4,6},3}
R{72020,0,{{7,45}},4101,{4399,4399},{17876,17877,17877,17877},{12,4,8,12},1}
R{72022,0,{{7,45}},4096,{622,4368,4387,4425,4509},{4420,4341,4341,4341},{1,1,1,1},0}
R{72023,0,{{7,45}},4101,{4480},{17876,17877,17877,17877},{4,2,4,6},1}
R{72025,2042,{{7,45}},4096,{615,627,4499,4570},{5782,5782,5782,5782},{2,4,6,8},4}
R{72026,2042,{{7,45}},4096,{610,627,633,4378,4392,4570,5568},{5629,5630,5630,5630},{1,1,1,1},3}
R{2018,0,{{0,46}},4098,{707,707},{17097,17119,17119,17119},{1,1,1,1},0}
R{2019,1987,{{0,46}},4099,{711,711,711,1212,1212,1212,1657},{17337,17337,17337,17337},{99,99,99,99},2}
R{2020,0,{{0,46}},4099,{711,1212},{17337,17337,17337,17337},{33,66,99,99},0}
R{2021,0,{{0,46}},4099,{715,16851},{18072,18073,18073,18073},{1,1,1,1},1}
R{12031,0,{{0,12},{1,46}},4098,{653,710},{17337,17337,17337,17337},{33,66,99,99},0}
R{12032,0,{{1,46}},4096,{653,16807},{17674,17675,17675,17675},{1,1,1,1},1}
R{12033,0,{{1,46}},4096,{652,16712},{16732,16733,16733,16733},{1,1,1,1},1}
R{12034,0,{{1,46}},4096,{657,852},{17776,17777,17777,17777},{1,1,1,1},1}
R{12035,0,{{1,46}},4096,{653,653,716},{17045,17121,17121,17121},{1,1,1,1},0}
R{22030,0,{{2,46}},4096,{663,937,16705},{18200,18201,18201,18201},{1,1,1,1},1}
R{22031,0,{{2,46}},4099,{760,760,12552},{12553,12666,12666,12666},{1,1,1,1},0}
R{22033,0,{{2,46}},4099,{663,663,12936},{12938,13047,13047,13047},{1,1,1,1},0}
R{32019,0,{{3,46}},4099,{820,827,827,834,834},{12723,12783,12783,12783},{1,1,1,1},0}
R{32020,0,{{3,46}},4099,{1701,12499},{15170,15170,15170,15170},{1,1,1,1},2}
R{42013,0,{{4,46}},4101,{851,851,913,12568},{12571,13709,13709,13709},{1,1,1,1},0}
R{42014,0,{{4,46}},4099,{873,13200},{15290,15290,15290,15290},{1,1,1,1},2}
R{42015,0,{{4,46}},4099,{851,13220},{13277,13278,13278,13278},{1,1,1,1},1}
R{42016,0,{{4,46}},4103,{635,1293,4509},{1297,1297,1297,1297},{1,1,1,1},1}
R{52016,0,{{4,12},{5,46}},4099,{848,848,864,881},{13715,13044,13044,13044},{1,1,1,1},0}
R{62029,0,{{2,12},{6,46}},4096,{650,933,17396},{17404,17404,17404,17404},{1,1,1,1},0}
R{62030,0,{{6,46}},4099,{637,947,16536},{16543,16621,16621,16621},{1,1,1,1},0}
R{62031,0,{{6,46}},4100,{928,1630},{932,932,932,932},{3,6,9,12},2}
R{62032,2037,{{2,25},{6,46}},4096,{663,1886,2300,5138,13683},{2254,2254,2254,2254},{12,12,12,12},3}
R{62033,0,{{1,9},{6,46}},4096,{651,933,937},{17404,17403,17402,17401},{1,1,1,1},0}
R{72030,0,{{7,46}},4097,{622,936,4482},{4490,4490,5183,5183},{4,4,4,4},0}
R{72031,2041,{{7,46}},4096,{612,614,626,633,1776,4387,5131,5194},{5189,5189,5198,5198},{2,4,2,4},2}
R{72032,0,{{7,46}},4096,{610,633,4296,4570},{5756,5756,5762,5762},{6,8,6,8},4}
R{2022,0,{{0,47}},4098,{718,845},{17053,17143,17143,17143},{1,1,1,1},0}
R{2023,0,{{0,47}},4099,{715,16844},{18070,18071,18071,18071},{1,1,1,1},1}
R{2024,0,{{0,47}},4099,{715,1218,1223},{17322,17322,17322,17322},{33,66,99,99},0}
R{12036,0,{{1,47}},4096,{653,16648},{17929,17930,17930,17930},{1,1,1,1},1}
R{12037,0,{{1,47},{4,13}},4099,{662,662,662,852,852},{12578,12663,12663,12663},{1,1,1,1},0}
R{12038,0,{{0,8},{1,47}},4096,{653,707},{16651,16670,16670,16670},{1,1,1,1},0}
R{22034,2002,{{2,47},{6,11}},4099,{661,933,1109,1109,2311},{2247,2247,2247,2247},{12,12,12,12},3}
R{22035,0,{{2,47}},4099,{663,663,12680},{12682,12792,12792,12792},{1,1,1,1},0}
R{22036,0,{{2,47}},4096,{653,653},{13446,13519,13519,13519},{1,1,1,1},0}
R{22037,0,{{2,47}},4098,{648,650},{2508,2508,2508,2508},{12,12,12,12},4}
R{32021,0,{{3,47},{6,7}},4101,{26,2708},{396,396,396,396},{1,1,1,1},4}
R{32022,0,{{3,47},{6,7}},4101,{26,2709},{397,397,397,397},{1,1,1,1},4}
R{32023,0,{{2,12},{3,47}},4099,{744,816},{822,822,822,822},{2,4,6,8},0}
R{32024,0,{{3,47},{6,7}},4101,{26,2706},{394,394,394,394},{1,1,1,1},4}
R{32025,2010,{{2,12},{3,47}},4099,{744,744,744,816,816,816,2128},{822,822,822,822},{6,8,12,12},2}
R{32026,0,{{3,47},{6,7}},4101,{26,2707},{395,395,395,395},{1,1,1,1},4}
R{42017,0,{{4,47}},4103,{695,1293,4509},{1297,1297,1297,1297},{1,1,1,1},1}
R{52017,0,{{5,47}},4098,{894,895},{17352,17371,17371,17371},{1,1,1,1},0}
R{52018,0,{{0,33},{1,45},{5,47}},4098,{654,719,851,1616},{18050,18051,18051,18051},{1,1,1,1},2}
R{52019,0,{{5,47}},4099,{2420,13713},{14987,14987,14987,14987},{1,1,1,1},3}
R{62034,0,{{6,47}},4101,{937,4171,16467},{16501,17608,17608,17608},{1,1,1,1},0}
R{62035,0,{{2,12},{6,47}},4096,{650,933,4515},{17403,17403,17403,17403},{1,1,1,1},0}
R{62036,0,{{6,47}},4099,{637,947,16517},{16522,16823,16823,16823},{1,1,1,1},0}
R{62038,0,{{6,47}},4099,{637,1775,16588},{18379,18379,18379,18379},{1,1,1,1},2}
R{62039,0,{{6,47}},4100,{2549},{932,932,932,932},{3,6,9,12},4}
R{72034,0,{{7,47}},4096,{610,615,627,628,4362,4509},{4397,4520,4520,4520},{33,33,33,99},0}
R{72035,2042,{{7,47}},4096,{610,615,627,639,639,4378,4509,4570},{5557,5558,5558,5558},{1,1,1,1},2}
R{72036,0,{{7,47}},4096,{610,2503,4370,4468,4496,4570,5703},{5775,5775,5776,5776},{2,4,2,4},4}
R{2025,0,{{0,48},{1,12}},4099,{662,716,716},{12293,12331,12331,12331},{1,1,1,1},0}
R{2026,0,{{0,48},{5,15}},4098,{710,710,829,897,927},{17163,17181,17181,17181},{1,1,1,1},0}
R{2027,0,{{0,48}},4098,{884,2846},{18606,18615,18615,18615},{1,1,1,1},4}
R{12039,0,{{0,19},{1,48}},4096,{653,653,653,713,824},{16775,16782,16782,16782},{1,1,1,1},0}
R{12040,0,{{1,48},{3,37}},4099,{651,652,662,662,710,826,826,834},{350,350,350,350},{1,1,1,1},4}
R{12041,0,{{0,4},{1,48},{4,7}},4096,{648,651,651,657,657,715,818,852},{16982,16983,16983,16983},{1,1,1,1},1}
R{12042,0,{{1,48},{5,13}},4096,{653,894},{16412,16688,16688,16688},{1,1,1,1},0}
R{22039,0,{{1,19},{2,48}},4096,{648,662,663,681,850},{12426,13832,13832,13832},{1,1,1,1},0}
R{22040,0,{{2,48}},4096,{678,678,678,678},{679,679,679,679},{1,1,1,1},2}
R{22041,0,{{2,48},{4,9}},4099,{681,681,826,851,851},{12810,12895,12895,12895},{1,1,1,1},0}
R{32027,0,{{3,48}},4099,{820,827,827,827,851},{12979,13036,13036,13036},{1,1,1,1},0}
R{42018,0,{{4,48}},4099,{829,848,927,13200,13568},{13271,13272,13272,13272},{1,1,1,1},0}
R{52020,0,{{4,12},{5,48}},4099,{826,848,881},{12837,12914,12914,12914},{1,1,1,1},0}
R{62037,0,{{6,48}},4101,{5307,17605},{18010,18010,18010,18010},{1,1,1,1},2}
R{62040,0,{{2,21},{6,48}},4096,{744,933,4472},{17402,17402,17402,17402},{1,1,1,1},0}
R{62041,0,{{0,8},{1,12},{6,48}},4098,{637,651,715,824,847,847},{17322,17322,17322,17322},{33,66,99,99},0}
R{62042,0,{{1,30},{6,48}},4096,{652,947},{18723,18723,18723,18723},{33,99,99,99},3}
R{62043,2037,{{6,48}},4096,{933,1886,1887,2216,13683},{2263,2263,2263,2263},{12,12,12,12},3}
R{62044,2037,{{5,22},{6,48}},4096,{953,1887,2113,2171,13683},{2243,2243,2243,2243},{12,12,12,12},3}
R{62045,0,{{3,33},{6,48}},4101,{529,529,914},{5352,5352,5352,5352},{3,6,9,12},4}
R{62046,0,{{6,48}},4101,{633,633,633,2310,2316},{18733,18733,18733,19185},{6,9,12,12},3}
R{72037,0,{{7,48}},4096,{616,627,628,4362,4363},{4413,4320,4320,4320},{4,4,4,4},0}
R{72038,0,{{7,48}},4096,{622,623,4387,4425,4509},{4420,4341,4341,4341},{1,1,1,1},0}
R{2028,0,{{0,49},{3,49}},4099,{716,716,716,716,819,826,826,826},{3,3,3,3},{1,1,1,1},0}
R{2029,0,{{0,49}},4099,{705,1223,1249},{18156,18156,18156,18156},{33,66,99,99},1}
R{12044,0,{{1,49}},4096,{653,653,653,851},{16567,16800,16800,16800},{1,1,1,1},0}
R{12046,0,{{1,49}},4098,{666,674,850},{13873,13874,13874,13874},{1,1,1,1},0}
R{12047,0,{{1,49}},4099,{659,662,16583},{18366,18367,18367,18367},{1,1,1,1},1}
R{22042,0,{{2,49}},4099,{663,663,12300},{12301,12327,12327,12327},{1,1,1,1},0}
R{22043,0,{{2,49}},4099,{744,16518},{17688,17689,17689,17689},{1,1,1,1},1}
R{22044,0,{{2,49}},4096,{744,744,744},{13979,13980,13980,13980},{1,1,1,1},0}
R{22045,2002,{{2,49}},4099,{663,1886,2311,13683,18232},{2259,2259,2259,2259},{12,12,12,12},3}
R{22046,0,{{2,49}},4096,{653,16744},{17972,17973,17973,17973},{1,1,1,1},1}
R{32028,0,{{3,49}},4098,{821,825,825,825,877},{11370,11370,11370,11370},{1,1,1,1},4}
R{32029,0,{{3,49}},4099,{820,827,827,851},{12851,12907,12907,12907},{1,1,1,1},0}
R{32030,0,{{3,49}},4099,{2424,12723},{14991,14991,14991,14991},{1,1,1,1},3}
R{42019,0,{{4,49}},4103,{695,1628,4509},{1629,1629,1629,1629},{1,1,1,1},2}
R{42020,0,{{4,49}},4103,{635,1628,4509},{1629,1629,1629,1629},{1,1,1,1},2}
R{42021,2018,{{4,49}},4103,{635,635,635,1628,1628,1628,2129,4509},{1629,1629,1629,1629},{3,3,3,3},2}
R{42022,0,{{4,49}},4097,{820,859},{13570,13575,13575,13575},{1,1,1,1},0}
R{52021,0,{{5,49}},4099,{680,881,881},{13091,13063,13063,13063},{1,1,1,1},0}
R{52022,0,{{1,42},{2,28},{5,49}},4096,{650,653,798,2426},{19105,19106,19106,19106},{1,1,1,1},4}
R{62047,0,{{6,49}},4102,{490},{17384,17384,17384,17384},{1,1,1,1},0}
R{62048,0,{{6,49}},4099,{637,947,16558},{16564,16804,16804,16804},{1,1,1,1},0}
R{62049,0,{{6,49}},4099,{637,1775,16543},{17704,17704,17704,17704},{1,1,1,1},2}
R{62050,2037,{{2,6},{6,49}},4096,{914,927,1656,1656,2290},{2267,2267,2267,2267},{12,12,12,12},3}
R{62051,2037,{{2,3},{6,49}},4099,{914,924,1656,2290,18402},{2242,2242,2242,2242},{12,12,12,12},3}
R{62052,2037,{{2,4},{6,49}},4096,{752,2154,2301,2310,2460},{9032,9032,9032,9032},{12,12,12,12},3}
R{72039,0,{{7,49}},4096,{610,615,627,628,4509,4570},{4397,4520,4520,4520},{33,33,33,99},0}
R{72040,0,{{7,49}},4099,{611,4362,4509,5581},{17020,17020,17020,17020},{4,6,8,10},3}
R{72041,0,{{7,49}},4099,{611,4362,4435,4509},{17020,17020,17020,17020},{4,6,8,10},1}
R{72042,0,{{7,49}},4096,{612,617,633,4317,4358,4366,4388,4444},{5143,5143,5143,5143},{1,1,1,1},2}
R{72043,2040,{{7,49}},4099,{620,1652,4400,4509},{5721,5721,5722,5722},{4,6,2,4},4}
R{72044,0,{{7,49}},4096,{5449,5452,5455,5456,5456},{4398,4398,4575,4575},{6,12,6,12},3}
R{72045,0,{{7,49}},4096,{614,620,936,4509},{4467,4467,4280,4280},{33,99,33,99},0}
R{72046,0,{{7,49}},4096,{4360,4361,4399,4484,4484},{4398,4398,4575,4575},{6,12,6,12},0}
R{2030,0,{{0,50}},4099,{705,1223,1253},{18158,18158,18158,18158},{33,66,99,99},1}
R{2032,0,{{0,50},{1,11}},4098,{651,711,711},{17523,17524,17524,17524},{1,1,1,1},0}
R{2033,0,{{0,50}},4099,{1672,12293},{12406,12406,12406,12406},{1,1,1,1},2}
R{12049,0,{{0,40},{1,50},{4,12}},4096,{652,652,652,652,653,653,717,852},{16957,16958,16958,16958},{1,1,1,1},1}
R{12050,0,{{1,50}},4099,{662,662,664,715},{12306,12326,12326,12326},{1,1,1,1},0}
R{12051,0,{{0,38},{1,50},{2,19}},4096,{650,652,652,717},{17248,17254,17254,17254},{1,1,1,1},0}
R{22047,0,{{2,50}},4099,{815,13371},{13342,14701,14701,14701},{1,1,1,1},0}
R{22049,0,{{2,50}},4099,{811,13371},{13340,14699,14699,14699},{1,1,1,1},0}
R{22050,0,{{2,50}},4099,{793,13371},{13320,14702,14702,14702},{1,1,1,1},0}
R{22051,0,{{2,50}},4099,{792,13371},{13317,14703,14703,14703},{1,1,1,1},0}
R{22052,0,{{2,50}},4099,{790,13371},{13338,14697,14697,14697},{1,1,1,1},0}
R{22053,0,{{2,50}},4096,{679},{670,670,670,670},{1,1,1,1},2}
R{22054,0,{{2,50}},4099,{2422,12682},{14989,14989,14989,14989},{1,1,1,1},3}
R{22056,0,{{2,50}},4099,{808,13371},{13339,14698,14698,14698},{1,1,1,1},0}
R{22057,0,{{2,50}},4099,{744,16456},{17986,17987,17987,17987},{1,1,1,1},1}
R{22058,0,{{2,50},{3,13}},4099,{663,663,681,681,681,681,826},{12554,12667,12667,12667},{1,1,1,1},0}
R{22059,1995,{{2,50}},4096,{679,679,679,679,679,679,2144},{670,670,670,670},{6,6,6,6},2}
R{22060,0,{{2,50}},4099,{798,13371},{13341,14700,14700,14700},{1,1,1,1},0}
R{32031,0,{{3,50}},4099,{822,827,13719},{14358,14359,14359,14359},{1,1,1,1},1}
R{32032,0,{{2,13},{3,50}},4099,{673,820,827,827,827,827,834,834},{12595,13696,13696,13696},{1,1,1,1},0}
R{32033,0,{{3,50}},4099,{819,826,827,850},{14294,14295,14295,14295},{1,1,1,1},0}
R{32035,0,{{3,50}},4099,{816,818,818},{828,828,828,828},{1,1,1,1},0}
R{32036,2008,{{3,50}},4099,{816,818,818,1643,1643,1647},{1702,1702,1702,1702},{1,1,1,1},2}
R{42023,0,{{4,50}},4099,{1297,16385},{17505,17506,17506,17506},{1,1,1,1},1}
R{42025,0,{{4,50}},4099,{851,853,12289},{12294,12329,12329,12329},{1,1,1,1},0}
R{52024,0,{{4,13},{5,50}},4099,{848,848,881,881},{13712,13714,13714,13714},{1,1,1,1},0}
R{52025,2024,{{5,50}},4098,{897,1643,1646,1647},{1975,1975,1975,1975},{1,1,1,1},2}
R{52026,2025,{{5,50}},4098,{2230,2233,18050},{18945,18945,18945,18945},{1,1,1,1},3}
R{52027,0,{{5,50}},4096,{893,895,895},{17062,17410,17410,17410},{1,1,1,1},0}
R{62053,0,{{6,50}},4101,{5307,16501},{18011,18011,18011,18011},{1,1,1,1},2}
R{62055,0,{{6,50}},4099,{637,1775,16522},{17705,17705,17705,17705},{1,1,1,1},2}
R{62056,0,{{6,50}},4101,{622,922,922,923,4509},{4128,4129,4130,4131},{1,1,1,1},0}
R{62057,2036,{{6,50}},4096,{622,922,922,923,4509},{5357,5357,5357,5357},{1,2,3,4},2}
R{72048,0,{{7,50}},4096,{616,627,628,4363,4570},{4413,4320,4320,4320},{4,4,4,4},0}
R{72049,0,{{7,50}},4096,{1590,2561,4390,5194,5684},{5695,5696,5696,5696},{1,1,1,1},4}
R{72052,0,{{7,50}},4103,{4431,4431,4431,4431},{4441,4441,4441,4441},{1,1,1,1},0}
R{2501,0,{{0,51},{3,26}},4099,{706,707,826},{21,21,21,21},{1,1,1,1},1}
R{2502,1986,{{0,51}},4098,{700,700,700,1657},{717,717,717,717},{3,6,9,12},2}
R{2503,0,{{0,51}},4098,{700},{717,717,717,717},{1,2,3,4},0}
R{12501,0,{{1,51}},4096,{654,17048},{17452,17453,17453,17453},{1,1,1,1},1}
R{12502,0,{{1,51}},4096,{652,652,662,932},{16419,16696,16696,16696},{1,1,1,1},0}
R{12503,0,{{0,11},{1,51}},4096,{653,653,653,710},{16657,16671,16671,16671},{1,1,1,1},0}
R{12506,0,{{1,51}},4099,{676,676,818,12696},{14003,14004,14004,14004},{1,1,1,1},0}
R{12507,0,{{1,51}},4096,{653,653,852},{16545,16634,16634,16634},{1,1,1,1},0}
R{22501,0,{{2,51}},4099,{681,12943},{14141,14142,14142,14142},{1,1,1,1},1}
R{22503,2002,{{2,51}},4099,{637,654,2308,2308,2311},{2239,2239,2239,2239},{12,12,12,12},3}
R{22504,0,{{2,51}},4096,{748,748,748,748},{745,745,745,745},{1,1,1,1},0}
R{22506,0,{{2,51}},4096,{663,937,16407},{17512,17513,17513,17513},{1,1,1,1},1}
R{22510,0,{{2,51}},4098,{653,744,818},{17281,17288,17288,17288},{1,1,1,1},0}
R{22511,2002,{{2,51},{6,29}},4096,{663,933,1887,13688,18232},{2262,2262,2262,2262},{12,12,12,12},3}
R{32501,0,{{3,51}},4100,{839,839},{816,816,816,816},{1,1,1,1},0}
R{32502,2009,{{3,51}},4099,{816,818,818,1644,1646,1648},{2425,2425,2425,2425},{1,1,1,1},3}
R{32503,2010,{{3,51}},4100,{839,839,839,839,839,839,2128},{816,816,816,816},{3,3,3,3},2}
R{32504,0,{{3,51}},4099,{822,822,822},{13205,13224,13224,13224},{1,1,1,1},0}
R{42501,2017,{{4,51}},4103,{853,1642,1642,1648},{2423,2423,2423,2423},{1,1,1,1},3}
R{52501,0,{{5,51}},4099,{2420,12837},{15650,15650,15650,15650},{1,1,1,1},3}
R{62501,0,{{6,51}},4102,{4509},{4154,4154,4154,4154},{1,2,3,4},0}
R{62503,2033,{{6,51}},4102,{1641,1642,1647,4509},{5306,5306,5306,5306},{1,2,3,4},2}
R{62504,0,{{6,51}},4101,{937,4171,16412},{16430,17487,17487,17487},{1,1,1,1},0}
R{72501,0,{{7,51}},4096,{610,615,936,4362,4509},{4391,4391,5182,5182},{33,99,33,99},0}
R{72502,0,{{7,51}},4101,{4370,4378,4392,4392},{4299,4299,4299,4299},{1,1,1,1},1}
R{72503,2043,{{7,51}},4096,{2111,4368,4509,4570,5234,5469,5469,5651},{5669,5670,5671,5671},{1,1,1,1},4}
R{2504,0,{{0,52}},4102,{488},{17388,17388,17388,17388},{1,1,1,1},0}
R{2505,0,{{0,52},{1,41}},4099,{651,657,716,816},{16871,16872,16872,16872},{1,1,1,1},1}
R{2506,0,{{0,52}},4099,{728,2292,2294},{18696,18696,18696,18696},{33,66,99,99},3}
R{12508,0,{{0,19},{1,52}},4096,{2852,16775},{18957,18960,18960,18960},{1,1,1,1},4}
R{12509,0,{{1,52}},4096,{643,643,643,645},{654,654,654,654},{1,1,1,1},0}
R{12510,0,{{0,9},{1,52},{4,11}},4096,{653,653,653,653,653,714,848},{16590,16932,16932,16932},{1,1,1,1},0}
R{22515,0,{{2,52}},4096,{663,937,16706},{18202,18203,18203,18203},{1,1,1,1},1}
R{22516,0,{{2,52}},4096,{1678,13979},{14864,14864,14864,14864},{1,1,1,1},2}
R{22517,0,{{1,21},{2,52}},4096,{651,653,653},{16518,16815,16815,16815},{1,1,1,1},0}
R{22520,0,{{2,52}},4099,{681,12687},{14033,14034,14034,14034},{1,1,1,1},1}
R{22521,2002,{{1,30},{2,52},{6,19}},4096,{662,664,928,932,2290},{2250,2250,2250,2250},{12,12,12,12},3}
R{32505,0,{{3,52}},4099,{822,826,826,828},{12865,12917,12917,12917},{1,1,1,1},0}
R{32506,0,{{3,52}},4099,{2424,12851},{15652,15652,15652,15652},{1,1,1,1},2}
R{32507,0,{{3,52}},4098,{846,846},{1224,1224,1224,1224},{6,8,10,12},0}
R{32508,2011,{{3,52}},4098,{846,846,846,846,846,846,2145},{1224,1224,1224,1224},{18,24,30,36},2}
R{32509,0,{{3,52}},4098,{828},{13568,13833,13833,13833},{1,1,1,1},0}
R{42502,0,{{4,52}},4097,{2140,13570},{15487,15487,15487,15487},{1,1,1,1},2}
R{42503,0,{{4,52}},4099,{853,16386},{16388,16699,16699,16699},{1,1,1,1},0}
R{42504,0,{{4,52}},4103,{695,1861,4509},{1862,1862,1862,1862},{1,1,1,1},2}
R{42505,0,{{4,52}},4103,{635,1861,4509},{1862,1862,1862,1862},{1,1,1,1},2}
R{42506,2018,{{4,52}},4103,{635,635,635,1861,1861,1861,2129,4509},{1862,1862,1862,1862},{3,3,3,3},2}
R{52502,0,{{1,47},{5,52}},4096,{652,652,893},{17257,17258,17258,17258},{1,1,1,1},0}
R{52503,2025,{{5,52}},4098,{885,1644,1644,1648},{2421,2421,2421,2421},{1,1,1,1},3}
R{62506,0,{{6,52}},4102,{663,4154},{667,667,667,667},{1,1,1,1},1}
R{62507,0,{{2,24},{6,52}},4096,{744,947},{17341,17341,17341,17341},{33,99,99,99},0}
R{62508,0,{{6,52}},4099,{637,1775,16564},{17706,17706,17706,17706},{1,1,1,1},2}
R{72504,0,{{7,52}},4096,{615,4367},{4553,5184,5184,5184},{1,1,1,1},0}
R{72505,0,{{7,52}},4099,{610,4472,4472,4472,4509},{16997,16997,16997,16997},{12,12,12,12},0}
R{72506,0,{{7,52}},4101,{2645,4389,4483,4509},{2568,2568,2568,2568},{4,6,8,10},4}
R{72507,0,{{7,52}},4099,{610,4509,5453},{16997,16997,16997,16997},{12,12,12,12},0}
R{72508,0,{{7,52}},4099,{610,4383,4509},{16997,16997,16997,16997},{12,12,12,12},0}
R{72509,2042,{{7,52}},4096,{616,616,616,627,4365,4378,4509,4570},{5559,5560,5560,5560},{1,1,1,1},2}
R{72510,0,{{7,52}},4101,{1981,1981,1982,1983,4366,4545},{17885,17886,17886,17886},{4,2,4,6},2}
R{2509,0,{{0,53},{3,11},{6,46}},4099,{705,818,947,1240},{4185,4185,4185,4185},{33,66,99,99},1}
R{2510,0,{{0,53}},4099,{718,718,927},{17355,17376,17376,17376},{1,1,1,1},0}
R{2511,1985,{{0,53}},4098,{2230,2233,17523},{18591,18591,18591,18591},{1,1,1,1},3}
R{2512,0,{{0,53}},4099,{717,717,718,718},{423,423,423,423},{1,1,1,1},4}
R{12511,0,{{1,53}},4096,{645,1228,1228,1228,1228,1228,1228},{654,654,654,654},{1,1,1,1},0}
R{12512,0,{{1,53}},4096,{662,850},{13080,13065,13065,13065},{1,1,1,1},0}
R{12514,0,{{1,53}},4096,{654,716},{16468,16751,16751,16751},{1,1,1,1},0}
R{12515,0,{{0,11},{1,53},{4,7}},4096,{648,651,651,657,707,816,852},{16960,16978,16978,16978},{1,1,1,1},1}
R{12516,0,{{0,7},{1,53},{4,4}},4096,{648,653,657,715,818,852},{16901,16921,16921,16921},{1,1,1,1},1}
R{22522,2000,{{2,53}},4096,{737,737,737,737,1641,1642,1647},{1679,1679,1679,1679},{1,1,1,1},2}
R{22523,0,{{2,53}},4096,{737,737,737,737},{745,745,745,745},{1,1,1,1},0}
R{22524,2000,{{2,53}},4096,{737,737,737,737,1644,1644,1647},{1674,1674,1674,1674},{1,1,1,1},2}
R{22525,0,{{2,53}},4099,{681,12815},{14261,14262,14262,14262},{1,1,1,1},1}
R{22527,0,{{2,53}},4099,{653,16888},{18080,18081,18081,18081},{1,1,1,1},1}
R{22529,0,{{2,53}},4099,{663,12431},{13891,13892,13892,13892},{1,1,1,1},1}
R{32510,0,{{3,53}},4099,{822,826,826,826,828,828},{12609,13725,13725,13725},{1,1,1,1},0}
R{32511,2008,{{3,53}},4099,{816,816,816,1644,1646,1647},{1965,1965,1965,1965},{1,1,1,1},2}
R{32512,0,{{3,53}},4099,{816,816,816},{829,829,829,829},{1,1,1,1},0}
R{32513,0,{{3,53},{5,47}},4098,{937,2522,2522,2524},{18726,18726,18726,18726},{8,12,16,20},4}
R{42507,0,{{4,53},{6,10}},4099,{937,1629,4509},{2007,2007,2007,2007},{1,1,1,1},2}
R{42508,0,{{4,53}},4098,{853,853},{19015,19016,19016,19016},{1,1,1,1},3}
R{42509,0,{{4,53}},4099,{817,853,853},{13593,13612,13612,13612},{1,1,1,1},0}
R{52504,0,{{5,53}},4099,{1974,13712},{14497,14497,14497,14497},{1,1,1,1},2}
R{52505,0,{{5,53}},4098,{880,897},{1250,1250,1250,1250},{6,8,10,12},1}
R{52506,2026,{{5,53}},4098,{880,880,880,897,897,897,2130},{1250,1250,1250,1250},{18,24,30,36},2}
R{52507,0,{{5,53}},4098,{885},{12506,13836,13836,13836},{1,1,1,1},0}
R{62509,0,{{1,14},{6,53}},4098,{649,4154,4154},{1244,1244,1244,1244},{6,8,10,12},1}
R{62510,0,{{0,3},{1,24},{6,53}},4099,{651,715,928,928,928,934,947,947},{17313,17313,17313,17313},{4,6,9,12},0}
R{62511,0,{{0,3},{1,24},{6,53}},4099,{651,715,928,928,928,947,947,1108},{17313,17313,17313,17313},{4,6,9,12},0}
R{62512,0,{{6,53}},4096,{932,932,932,932,933},{17384,17384,17384,17384},{1,1,1,1},0}
R{72512,0,{{7,53}},4096,{610,615,936,4509,4570},{4391,4391,5182,5182},{33,99,33,99},0}
R{72513,0,{{7,53}},4096,{633,4429},{4457,4588,4588,4588},{1,1,1,1},0}
R{72514,0,{{7,53}},4096,{633,5458},{4457,4588,4588,4588},{1,1,1,1},0}
R{72515,2042,{{7,53}},4096,{610,615,627,2273,4378,4570},{5655,5656,5656,5656},{4,4,4,4},4}
R{2513,0,{{0,54},{6,16}},4101,{769,1774,1817,2563,17868},{364,364,364,364},{1,1,1,1},4}
R{2514,0,{{0,54},{1,14}},4098,{649,717},{17030,17408,17408,17408},{1,1,1,1},0}
R{2515,0,{{0,54},{6,16}},4101,{771,1774,1817,2563,17868},{363,363,363,363},{1,1,1,1},4}
R{12517,0,{{0,30},{1,54},{2,9}},4096,{648,652,652,716},{17265,17266,17266,17266},{1,1,1,1},0}
R{12518,0,{{1,54}},4096,{928,928,928,928,1155,1155,1155,1155},{652,657,657,657},{1,1,1,1},1}
R{12519,0,{{1,54}},4096,{662,662,850},{12800,12916,12916,12916},{1,1,1,1},0}
R{22530,0,{{2,54}},4096,{2305,2305,2305,2305},{1225,1225,1225,1225},{1,1,1,1},3}
R{22531,0,{{2,54}},4096,{737,1225,1225,1225,1225,1225,1225},{745,745,745,745},{1,1,1,1},0}
R{22532,0,{{2,54}},4096,{745},{752,752,752,752},{1,1,1,1},0}
R{22533,1995,{{2,54}},4096,{745,745,745,745,745,745,2144},{752,752,752,752},{6,6,6,6},2}
R{22534,0,{{2,54},{6,5}},4096,{650,650,650,745,913},{459,459,459,459},{1,1,1,1},4}
R{22535,2002,{{2,54}},4096,{653,752},{2360,2360,2360,2360},{1,2,3,4},3}
R{22536,2002,{{2,54},{6,27}},4096,{752,1173,2300,2311,18228},{2255,2255,2255,2255},{12,12,12,12},3}
R{32514,0,{{3,54}},4099,{822,828,828},{13577,13610,13610,13610},{1,1,1,1},0}
R{32515,0,{{3,54}},4099,{819,819,1700},{1699,1699,1699,1699},{1,1,1,1},2}
R{32516,0,{{2,32},{3,54}},4099,{2522,2522,2536},{16009,16010,16010,16010},{1,1,1,1},4}
R{32517,0,{{3,54}},4099,{817,825,825,2843},{16373,16377,16377,16377},{1,1,1,1},4}
R{42510,0,{{4,54}},4098,{1861,1861},{1863,1863,1863,1863},{1,1,1,1},2}
R{42511,0,{{4,54}},4099,{853,853,12827},{12828,12919,12919,12919},{1,1,1,1},0}
R{52508,0,{{5,54}},4098,{885,885,893},{13981,13982,13982,13982},{1,1,1,1},0}
R{62513,0,{{6,54}},4101,{5307,16430},{18357,18357,18357,18357},{1,1,1,1},2}
R{62514,0,{{6,54}},4102,{4154,16537},{16581,16816,16816,16816},{1,1,1,1},0}
R{62515,0,{{6,54}},4102,{947,1134,1241,1241,4164},{4215,4215,4215,4215},{33,66,99,99},1}
R{62516,0,{{4,1},{6,54}},4099,{850,1656,4128,4128,4128,4128},{13682,13682,13682,13682},{1,1,1,1},2}
R{62517,0,{{0,3},{1,24},{6,54}},4099,{651,715,947,947,1108,1630},{17313,17313,17313,17313},{4,6,9,12},2}
R{72516,0,{{7,54}},4103,{620,936,4289},{4407,5186,5186,5186},{1,1,1,1},0}
R{72517,0,{{7,54}},4103,{620,936,4401},{4407,5186,5186,5186},{1,1,1,1},0}
R{72518,2042,{{7,54}},4096,{615,627,1111,2112,4357,4365,4378,4509},{4556,5555,5555,5555},{1,1,1,1},2}
R{72519,0,{{7,54}},4096,{615,627,1111,4357,4365,4378,4509},{4556,4594,4594,4594},{1,1,1,1},0}
R{72520,2040,{{7,54}},4099,{620,1652,4509,5164,5473},{5691,5692,5692,5692},{2,2,3,4},4}
R{72521,2042,{{7,54}},4097,{627,1111,2112,4445,4570,5703},{5745,5746,5746,5746},{1,1,1,1},4}
R{72522,0,{{7,54}},4096,{610,633,4517,4570},{5757,5757,5763,5763},{6,8,6,8},4}
R{2516,0,{{0,55}},4098,{716,716},{17098,17120,17120,17120},{1,1,1,1},0}
R{2517,0,{{0,55}},4099,{2533,2547,2548},{18730,18730,18730,18730},{33,66,99,99},4}
R{12520,0,{{1,55}},4096,{648,662,662,850},{12416,13831,13831,13831},{1,1,1,1},0}
R{12521,1995,{{1,55}},4096,{654,654,654,654,654,654,2144},{664,664,664,664},{6,6,6,6},2}
R{12522,0,{{1,55},{4,5}},4099,{676,676,818,12824},{14245,14246,14246,14246},{1,1,1,1},0}
R{12524,0,{{1,55}},4096,{928,1155,1155,1155,1155,1630},{652,657,657,657},{1,1,1,1},2}
R{12525,0,{{1,55}},4096,{654},{664,664,664,664},{1,1,1,1},0}
R{12526,0,{{1,55}},4096,{654,654,853},{16538,16811,16811,16811},{1,1,1,1},0}
R{12527,0,{{1,55}},4096,{643,1235,1235,1235,1235,1235,1235},{652,657,657,657},{1,1,1,1},0}
R{22537,0,{{2,55}},4099,{793,13446},{13482,13535,13535,13535},{1,1,1,1},0}
R{22538,0,{{2,55}},4099,{811,13446},{13479,13532,13532,13532},{1,1,1,1},0}
R{22539,0,{{2,55}},4099,{790,13446},{13477,13530,13530,13530},{1,1,1,1},0}
R{22540,0,{{2,55}},4099,{792,13446},{13483,13536,13536,13536},{1,1,1,1},0}
R{22541,0,{{2,55}},4099,{788,13446},{13476,13529,13529,13529},{1,1,1,1},0}
R{22542,0,{{2,55}},4099,{808,13446},{13478,13531,13531,13531},{1,1,1,1},0}
R{22543,0,{{2,55}},4099,{815,13446},{13481,13534,13534,13534},{1,1,1,1},0}
R{22545,0,{{2,55}},4099,{798,13446},{13480,13533,13533,13533},{1,1,1,1},0}
R{22546,0,{{2,55}},4099,{745,745},{761,761,761,761},{1,2,3,4},0}
R{22547,1994,{{2,55}},4099,{745,745,745,745,745,745,2143},{761,761,761,761},{3,6,9,12},2}
R{22548,0,{{2,55}},4099,{681,12559},{14340,14341,14341,14341},{1,1,1,1},1}
R{32518,0,{{3,55}},4099,{820,827,13721},{14356,14357,14357,14357},{1,1,1,1},1}
R{32520,2010,{{3,55}},4100,{2128,2315,2315,2315,2315,2315,2315},{2287,2287,2287,2287},{3,3,3,3},3}
R{32521,0,{{3,55}},4099,{826,2274,2296},{16261,16262,16262,16262},{1,1,1,1},3}
R{32522,0,{{3,55}},4100,{2315,2315},{2287,2287,2287,2287},{1,1,1,1},3}
R{32523,0,{{2,8},{3,55}},4099,{661,816,827,828,828},{12475,13834,13834,13834},{1,1,1,1},0}
R{42512,0,{{2,28},{4,55}},4099,{663,853,12955},{12956,13049,13049,13049},{1,1,1,1},0}
R{42513,2017,{{4,55}},4099,{2230,2233,16388},{18755,18755,18755,18755},{1,1,1,1},3}
R{52509,0,{{5,55}},4098,{761,885},{13324,13363,13363,13363},{1,1,1,1},0}
R{62519,2037,{{6,55}},4096,{939,1641,1887,2309,2310},{2240,2240,2240,2240},{12,12,12,12},3}
R{62520,0,{{6,55}},4102,{4154,17036},{17041,17411,17411,17411},{1,1,1,1},0}
R{62521,0,{{6,55}},4101,{937,4171,16919},{16908,17768,17768,17768},{1,1,1,1},1}
R{62522,2037,{{6,55}},4096,{939,1642,1887,2309,2310},{2244,2244,2244,2244},{12,12,12,12},3}
R{62523,2037,{{6,55}},4096,{939,1643,1887,2309,2310},{2248,2248,2248,2248},{12,12,12,12},3}
R{62524,2037,{{6,55}},4096,{939,1644,1887,2309,2310},{2252,2252,2252,2252},{12,12,12,12},3}
R{62525,2037,{{6,55}},4096,{939,1645,1887,2309,2310},{2256,2256,2256,2256},{12,12,12,12},3}
R{62526,2037,{{6,55}},4096,{939,1647,1887,2309,2310},{2264,2264,2264,2264},{12,12,12,12},3}
R{62527,2037,{{6,55}},4096,{939,1648,1887,2309,2310},{2268,2268,2268,2268},{12,12,12,12},3}
R{62528,2037,{{6,55}},4096,{939,1646,1887,2309,2310},{2260,2260,2260,2260},{12,12,12,12},3}
R{72523,0,{{7,55}},4096,{615,4571},{4572,4293,4293,4293},{1,1,1,1},0}
R{72524,0,{{7,55}},4096,{626,936,4362,4509},{4417,4521,4521,4521},{1,1,1,1},0}
R{72525,0,{{4,1},{7,55}},4099,{879,1656,4299,4299,4299,4299},{16223,16223,16223,16223},{1,1,1,1},3}
R{72526,2042,{{7,55}},4096,{610,627,630,633,4378,4570,5568},{5631,5631,5631,5631},{1,1,1,1},3}
R{72527,2042,{{7,55}},4096,{627,2271,2503,4362},{5780,5780,5780,5780},{2,4,6,8},4}
R{2520,0,{{0,56}},4098,{707,820},{17388,17388,17388,17388},{1,1,1,1},0}
R{2521,0,{{0,56}},4099,{716,716,716,719,719},{3609,3609,3609,3609},{1,1,1,1},4}
R{12528,0,{{1,56}},4096,{1155,1155,1155,1155,2549},{652,657,657,657},{1,1,1,1},4}
R{12529,0,{{1,56},{5,14}},4096,{654,894},{16413,16697,16697,16697},{1,1,1,1},0}
R{12530,0,{{1,56}},4096,{653,16669},{17931,17932,17932,17932},{1,1,1,1},1}
R{12531,0,{{1,56}},4096,{662,662,662,850,850},{12928,13046,13046,13046},{1,1,1,1},0}
R{12532,0,{{1,56}},4099,{676,676,818,12952},{14120,14121,14121,14121},{1,1,1,1},0}
R{22551,0,{{2,56}},4096,{653,17282},{18132,18133,18133,18133},{1,1,1,1},1}
R{22552,0,{{2,56}},4099,{663,663,12306},{12307,12328,12328,12328},{1,1,1,1},0}
R{22553,2002,{{2,56},{6,29}},4096,{914,1886,1887,13689,18232},{2266,2266,2266,2266},{12,12,12,12},3}
R{22554,0,{{2,56}},4096,{663,681,745,784,914},{13084,13067,13067,13067},{1,1,1,1},0}
R{32524,0,{{3,56}},4100,{1295,1295},{1278,1278,1278,1278},{1,2,3,4},1}
R{32525,0,{{3,56}},4099,{816,826,828,828},{2401,2401,2401,2401},{3,3,3,3},3}
R{32536,0,{{2,15},{3,56}},4099,{788,788,822,827,828},{12731,12793,12793,12793},{1,1,1,1},0}
R{42515,0,{{3,49},{4,56}},4099,{823,828,828,828,850,851,855},{15663,15664,15664,15664},{1,1,1,1},2}
R{42516,0,{{1,28},{4,56}},4099,{662,850,853,853},{12444,13835,13835,13835},{1,1,1,1},0}
R{42517,0,{{4,56}},4099,{851,12336},{12366,12367,12367,12367},{1,1,1,1},1}
R{52511,0,{{3,26},{5,56}},4099,{823,889,897,897,12602},{13744,13745,13745,13745},{1,1,1,1},0}
R{62530,0,{{6,56}},4096,{954,954,954,954},{931,931,931,931},{1,2,3,4},0}
R{62531,0,{{6,56}},4096,{936,1883,1888,1888,1888,1888,1888,1888},{1887,1887,1887,1887},{1,2,3,4},2}
R{62532,0,{{6,56}},4101,{636,952,4374},{4161,4161,4161,4161},{1,2,3,4},0}
R{62533,2035,{{6,56}},4101,{636,636,952,952,2131,4374,4374},{4161,4161,4161,4161},{2,4,6,8},2}
R{62534,2037,{{2,23},{6,56}},4096,{663,1886,2362,5138,13683},{2257,2257,2257,2257},{12,12,12,12},3}
R{72529,0,{{7,56}},4096,{610,615,627,4468,4496,4496,4509,4570},{4563,4287,4287,4287},{1,1,1,1},1}
R{72530,2041,{{7,56}},4096,{614,626,1590,1776,4378,4460,4570,5196},{5190,5190,5199,5199},{2,4,2,4},2}
R{72531,0,{{7,56}},4097,{4370,4441,4509},{4156,4156,4156,4156},{1,1,1,1},1}
R{72532,2041,{{7,56}},4096,{624,2110,2710,4509,5164,5234,5569},{5727,5728,5728,5728},{1,1,1,1},4}
R{72533,0,{{7,56}},4096,{619,893,4358,4382,4389},{5752,5752,5753,5753},{2,4,2,4},4}
R{2522,0,{{0,57}},4098,{704,707,816,827},{17156,17182,17182,17182},{1,1,1,1},0}
R{2523,0,{{0,57}},4099,{728,2291,2299},{18699,18699,18699,18699},{33,66,99,99},3}
R{2524,0,{{0,57}},4099,{705,1219,1224},{17323,17323,17323,17323},{33,66,99,99},0}
R{2525,0,{{0,57}},4099,{705,1220,1224},{17324,17324,17324,17324},{33,66,99,99},0}
R{2526,0,{{0,57}},4099,{728,2291,2297},{18698,18698,18698,18698},{33,66,99,99},3}
R{2527,0,{{0,57}},4099,{728,2291,2298},{18700,18700,18700,18700},{33,66,99,99},3}
R{12534,0,{{0,33},{1,57},{2,16}},4096,{652,652,718,718,744},{18715,18716,18716,18716},{1,1,1,1},3}
R{12535,0,{{1,57}},4096,{653,653,653,848},{16576,16812,16812,16812},{1,1,1,1},0}
R{12536,0,{{1,57},{5,14}},4096,{654,2849},{18769,18773,18773,18773},{1,1,1,1},4}
R{12537,0,{{1,57}},4096,{653,16601},{16948,16949,16949,16949},{1,1,1,1},1}
R{12538,0,{{1,57}},4099,{676,676,676,676,818,850,12568},{13785,13786,13786,13786},{1,1,1,1},0}
R{12539,0,{{1,57}},4096,{662,662,12696,12696},{12672,12791,12791,12791},{1,1,1,1},0}
R{12540,0,{{1,57}},4099,{664,670,12936},{15341,15342,15342,15342},{1,1,1,1},2}
R{22555,1994,{{2,57}},4096,{653,653,2853},{19046,19047,19047,19047},{1,1,1,1},4}
R{22556,0,{{2,57}},4099,{1274,13328},{14725,14726,14726,14726},{1,1,1,1},0}
R{22558,0,{{2,57}},4098,{745,745},{13315,13372,13372,13372},{1,1,1,1},0}
R{32526,0,{{3,57}},4099,{2287,2287,2287},{2288,2288,2288,2288},{1,1,1,1},3}
R{32527,0,{{2,9},{3,57}},4099,{661,822,827,828,828},{12859,12918,12918,12918},{1,1,1,1},0}
R{32531,0,{{3,57}},4099,{819,826,826,826,826,834,834,834},{13750,13751,13751,13751},{1,1,1,1},0}
R{42518,0,{{2,50},{3,48},{4,57}},4099,{663,673,752,828,828,851,12569},{13703,13710,13710,13710},{1,1,1,1},0}
R{42519,0,{{4,57}},4099,{672,850,850,1296},{14166,14167,14167,14167},{1,1,1,1},1}
R{42520,0,{{4,57}},4099,{2423,12828},{15651,15651,15651,15651},{1,1,1,1},3}
R{42521,0,{{4,57}},4099,{853,12699},{12700,12795,12795,12795},{1,1,1,1},0}
R{52512,0,{{5,57}},4098,{817,893,924},{13199,13226,13226,13226},{1,1,1,1},0}
R{52513,0,{{5,57}},4099,{2421,13981},{14988,14988,14988,14988},{1,1,1,1},3}
R{52514,0,{{0,19},{5,57}},4098,{713,824,882,893,893},{16794,16795,16795,16795},{1,1,1,1},0}
R{62535,0,{{6,57}},4102,{5306,16581},{17682,17682,17682,17682},{1,1,1,1},2}
R{62536,0,{{1,33},{6,57}},4100,{648,652},{1220,1220,1220,1220},{6,8,10,12},0}
R{62537,0,{{6,57}},4097,{648,931},{1219,1219,1219,1219},{6,8,10,12},0}
R{62538,0,{{5,33},{6,57}},4101,{648,2146},{2297,2297,2297,2297},{6,8,10,12},3}
R{62539,0,{{5,35},{6,57}},4098,{648,2171},{2298,2298,2298,2298},{6,8,10,12},3}
R{62540,0,{{5,44},{6,57}},4099,{648,2147},{2299,2299,2299,2299},{6,8,10,12},3}
R{62541,2034,{{6,57}},4102,{2230,2233,16581},{16613,16613,16613,16613},{1,1,1,1},3}
R{72534,0,{{7,57}},4096,{616,626,936,4375,4378,4460,4553,4570},{5168,5168,5169,5169},{6,12,6,12},2}
R{72535,0,{{7,57}},4096,{627,2156,4509},{5570,5594,5594,5594},{1,1,1,1},3}
R{72536,0,{{7,57}},4096,{626,936,4509,4570},{4417,4521,4521,4521},{1,1,1,1},0}
R{72537,0,{{7,57}},4101,{1984,1984,1985,2016,17395,17397},{17887,17888,17888,17888},{4,2,4,8},2}
R{2528,0,{{0,58},{6,25}},4098,{716,716,829,932,933},{17164,17173,17173,17173},{1,1,1,1},0}
R{12541,0,{{0,4},{1,58},{4,30}},4096,{648,651,651,657,657,715,818,853},{16984,16985,16985,16985},{1,1,1,1},1}
R{12542,0,{{1,58}},4096,{662,662,662,662,850,850},{12544,13724,13724,13724},{1,1,1,1},0}
R{12543,0,{{1,58}},4099,{659,662,16919},{17780,17781,17781,17781},{1,1,1,1},1}
R{12544,0,{{1,58},{6,34}},4096,{662,664,666,932,2290},{2251,2251,2251,2251},{12,12,12,12},3}
R{12545,0,{{0,20},{1,58},{2,17}},4096,{650,652,652,707,744},{19226,19227,19227,19227},{1,1,1,1},4}
R{22560,0,{{2,58}},4099,{679,679},{684,684,684,684},{1,2,3,4},2}
R{22561,2002,{{2,58},{6,29}},4096,{927,1520,2290,2311,18236},{2246,2246,2246,2246},{12,12,12,12},3}
R{22562,1994,{{2,58}},4099,{679,679,679,679,679,679,2143},{684,684,684,684},{3,6,9,12},2}
R{22564,0,{{2,58}},4098,{745},{12494,13849,13849,13849},{1,1,1,1},0}
R{22565,0,{{2,58}},4099,{653,16521},{17690,17691,17691,17691},{1,1,1,1},1}
R{32528,0,{{2,9},{3,58}},4099,{673,822,827,827,828,828},{12603,13726,13726,13726},{1,1,1,1},0}
R{32529,2010,{{2,41},{3,58}},4099,{745,745,745,816,816,816,2128},{823,823,823,823},{6,8,12,12},2}
R{32530,0,{{2,41},{3,58}},4099,{745,816},{823,823,823,823},{2,4,6,8},0}
R{32532,2008,{{2,41},{3,58}},4099,{745,816,1646,1646,1647},{1966,1966,1966,1966},{2,4,6,8},2}
R{32533,2008,{{2,41},{3,58}},4099,{745,816,1647,1647,1647},{1968,1968,1968,1968},{2,4,6,8},2}
R{32534,2008,{{2,41},{3,58}},4099,{745,816,1642,1642,1647},{1967,1967,1967,1967},{2,4,6,8},2}
R{32535,0,{{3,58}},4099,{1278,1278,1278},{13273,13274,13274,13274},{1,1,1,1},0}
R{32537,0,{{2,9},{3,58}},4099,{822,827,827,828,828,2826},{11340,11348,11348,11348},{1,1,1,1},4}
R{42522,0,{{4,58}},4103,{695,2123,4509},{2124,2124,2124,2124},{1,1,1,1},2}
R{42523,0,{{4,58}},4103,{635,2123,4509},{2124,2124,2124,2124},{1,1,1,1},2}
R{42524,2018,{{4,58}},4103,{635,635,635,2123,2123,2123,2129,4509},{2124,2124,2124,2124},{3,3,3,3},2}
R{42525,0,{{4,58}},4099,{850,853,853},{12572,13727,13727,13727},{1,1,1,1},0}
R{52515,0,{{5,58}},4098,{893,929,930},{17299,17299,17299,17299},{8,12,16,20},0}
R{52516,0,{{1,55},{5,58}},4098,{652,1620},{1627,1627,1627,1627},{6,8,10,12},2}
R{52517,2026,{{1,55},{5,58}},4098,{652,652,652,1620,1620,1620,2130},{1627,1627,1627,1627},{18,24,30,36},2}
R{62542,0,{{6,58}},4102,{5306,17041},{18391,18391,18391,18391},{1,1,1,1},2}
R{62543,0,{{6,58}},4101,{5307,16908},{18410,18410,18410,18410},{1,1,1,1},2}
R{62544,0,{{1,29},{6,58}},4099,{651,651,928,928,928,934,947,947},{17314,17314,17314,17314},{4,6,9,12},0}
R{62545,0,{{1,29},{6,58}},4099,{651,651,928,928,928,947,947,1108},{17314,17314,17314,17314},{4,6,9,12},0}
R{62546,0,{{6,58}},4102,{4154,16518},{16523,16817,16817,16817},{1,1,1,1},0}
R{62547,0,{{1,29},{6,58}},4099,{651,651,947,947,1108,1630},{17314,17314,17314,17314},{4,6,9,12},2}
R{62551,2037,{{5,22},{6,58}},4096,{953,953,1887,2113,2113,2171,13683},{2245,2245,2245,2245},{12,12,12,12},3}
R{72539,0,{{7,58}},4096,{610,615,617,627,4362,4509},{4394,4576,4576,4576},{33,33,33,99},0}
R{72540,0,{{7,58}},4096,{615,626,936,2213,2214,4503,4509,5581},{5584,5585,5585,5585},{1,1,1,1},3}
R{72541,2040,{{7,58}},4099,{617,620,1652,4509,5448},{5215,5215,5216,5216},{1,2,1,2},3}
R{72542,2040,{{7,58}},4099,{617,620,1652,4509,5128},{5215,5215,5216,5216},{1,2,1,2},2}
R{2529,0,{{0,59},{1,28}},4098,{653,717,932},{17219,17226,17226,17226},{1,1,1,1},0}
R{2530,0,{{0,59}},4099,{705,1224,1250},{18155,18155,18155,18155},{33,66,99,99},1}
R{2531,0,{{0,59}},4099,{704,706,714,714,721,721,721,1414},{351,351,351,351},{1,1,1,1},4}
R{12533,0,{{1,59}},4099,{664,670,12680},{14051,14052,14052,14052},{1,1,1,1},2}
R{12546,0,{{1,59}},4099,{659,666,16590},{18368,18369,18369,18369},{1,1,1,1},1}
R{12547,0,{{1,59}},4099,{662,662,664,664,716},{12323,12339,12339,12339},{1,1,1,1},0}
R{12548,0,{{1,59}},4098,{664},{1773,1773,1773,1773},{1,1,1,1},0}
R{12549,0,{{1,59},{2,14}},4096,{654,654,744},{16519,16813,16813,16813},{1,1,1,1},0}
R{22566,0,{{1,39},{2,59}},4098,{652,745,914},{17284,17289,17289,17289},{1,1,1,1},0}
R{22567,0,{{2,59}},4099,{1834,13084},{13144,13144,13144,13144},{1,1,1,1},2}
R{22568,0,{{2,59}},4096,{663,937,16411},{17514,17515,17515,17515},{1,1,1,1},1}
R{22569,2002,{{2,59},{6,12}},4096,{667,1109,1886,13683,18232},{2258,2258,2258,2258},{12,12,12,12},3}
R{32538,0,{{3,59}},4099,{816,823,2304},{2340,2340,2340,2340},{1,1,1,1},3}
R{32539,0,{{3,59}},4099,{823,828,828},{13586,13611,13611,13611},{1,1,1,1},0}
R{32541,0,{{3,59}},4099,{1699,1828,2288},{15907,15908,15908,15908},{1,1,1,1},3}
R{42526,0,{{1,50},{3,38},{4,59}},4099,{664,664,680,820,826,828,850,855},{13703,13710,13710,13710},{1,1,1,1},0}
R{42527,0,{{3,8},{4,59}},4099,{826,848,853},{12995,13050,13050,13050},{1,1,1,1},0}
R{52518,0,{{5,59}},4098,{716,894},{17612,17613,17613,17613},{1,1,1,1},0}
R{52519,0,{{5,59}},4099,{1975,13744},{14496,14496,14496,14496},{1,1,1,1},2}
R{52520,0,{{5,59}},4098,{1622,5135,17716},{17713,17714,17714,17714},{1,1,1,1},3}
R{62549,0,{{6,59}},4096,{931,12438},{13897,13898,13898,13898},{1,1,1,1},1}
R{62550,0,{{6,59}},4096,{955,955},{931,931,931,931},{1,2,3,4},0}
R{62552,0,{{6,59}},4099,{637,915,947,16982},{16973,16986,16986,16986},{1,1,1,1},1}
R{62553,0,{{0,7},{2,48},{6,59}},4096,{714,746,931,1772,1772},{18218,18219,18219,18219},{1,1,1,1},2}
R{72544,0,{{7,59}},4096,{610,615,627,936,4460,4509,5568,5575},{5637,5638,5638,5638},{33,33,33,99},3}
R{72545,0,{{7,59}},4096,{612,936,4374,4375,4447,4509,4565,4566},{4543,4543,4543,4543},{1,1,1,1},1}
R{72546,0,{{7,59}},4099,{610,4362,4377,4509},{17021,17021,17021,17021},{4,6,8,10},2}
R{72547,0,{{6,40},{7,59}},4097,{1524,1524,1524,1524,1524,1524,1524,1524},{1443,1443,1443,1443},{1,2,3,4},1}
R{72548,0,{{7,59}},4096,{612,620,936,4509},{4466,4281,4281,4281},{33,33,33,99},0}
R{72549,0,{{7,59}},4096,{2561,5194,5195,5660,5680,5684},{5697,5698,5698,5698},{1,1,1,1},4}
R{72550,0,{{7,59}},4096,{610,614,4390,4570,4578,5684,5703},{5771,5771,5772,5772},{2,4,2,4},4}
R{2532,0,{{0,60},{1,42}},4096,{653,653,715,715},{16847,16877,16877,16877},{1,1,1,1},0}
R{2533,0,{{0,60}},4101,{769,1465,1774,2235,17868},{3586,3586,3586,3586},{1,1,1,1},4}
R{2534,0,{{0,60},{3,53}},4099,{717,717,717,717,820,827,827,827},{4,4,4,4},{1,1,1,1},0}
R{2535,0,{{0,60}},4101,{770,1465,1774,2235,17868},{3587,3587,3587,3587},{1,1,1,1},4}
R{2536,0,{{0,60}},4101,{776,1465,1774,2235,17868},{3589,3589,3589,3589},{1,1,1,1},4}
R{2538,0,{{0,60}},4101,{771,1465,1774,2235,17868},{3588,3588,3588,3588},{1,1,1,1},4}
R{12550,0,{{0,23},{1,60}},4096,{654,664,716},{16394,16698,16698,16698},{1,1,1,1},0}
R{12551,0,{{1,60}},4098,{664,664},{2006,2006,2006,2006},{1,1,1,1},2}
R{12552,0,{{1,60}},4096,{652,654,654,654},{16559,16814,16814,16814},{1,1,1,1},0}
R{12553,0,{{1,60}},4096,{652,654,654,2764},{17763,17763,17763,17763},{1,1,1,1},4}
R{12555,0,{{0,8},{1,60},{2,25}},4096,{651,652,652,714,2845},{18506,18509,18509,18509},{1,1,1,1},4}
R{12556,0,{{0,14},{1,60},{4,18}},4096,{654,654,654,654,710,851},{16585,16933,16933,16933},{1,1,1,1},0}
R{22570,0,{{2,60}},4099,{811,13519},{13479,14603,14603,14603},{1,1,1,1},0}
R{22571,0,{{2,60}},4099,{793,13519},{13482,14606,14606,14606},{1,1,1,1},0}
R{22572,0,{{2,60}},4098,{648,745},{1961,1961,1961,1961},{6,8,10,12},2}
R{22573,0,{{2,60}},4099,{808,13519},{13478,14602,14602,14602},{1,1,1,1},0}
R{22575,0,{{2,60}},4099,{790,13519},{13477,14601,14601,14601},{1,1,1,1},0}
R{22577,0,{{2,60}},4096,{745,745},{13445,13520,13520,13520},{1,1,1,1},0}
R{22579,0,{{2,60}},4099,{815,13519},{13481,14605,14605,14605},{1,1,1,1},0}
R{22580,0,{{2,60}},4099,{798,13519},{13480,14604,14604,14604},{1,1,1,1},0}
R{22581,0,{{2,60}},4099,{653,16759},{17988,17989,17989,17989},{1,1,1,1},1}
R{22582,0,{{2,60}},4099,{788,13519},{13476,14600,14600,14600},{1,1,1,1},0}
R{22583,0,{{2,60}},4099,{792,13519},{13483,14607,14607,14607},{1,1,1,1},0}
R{32542,0,{{3,60}},4099,{822,826,828,834},{12739,12794,12794,12794},{1,1,1,1},0}
R{32543,0,{{3,60},{6,7}},4101,{104,2708},{408,408,408,408},{1,1,1,1},4}
R{32544,0,{{3,60},{6,7}},4101,{104,2706},{406,406,406,406},{1,1,1,1},4}
R{32545,0,{{3,60},{6,7}},4101,{104,2707},{407,407,407,407},{1,1,1,1},4}
R{32547,0,{{3,60},{6,7}},4101,{104,2709},{409,409,409,409},{1,1,1,1},4}
R{32548,0,{{3,60}},4099,{820,826,827,827},{14297,14298,14298,14298},{1,1,1,1},0}
R{42528,0,{{4,60}},4099,{817,869,1275},{13645,13646,13646,13646},{1,1,1,1},1}
R{42529,0,{{4,60}},4099,{2423,12700},{14990,14990,14990,14990},{1,1,1,1},3}
R{52522,0,{{5,60}},4098,{711,2854},{19119,19127,19127,19127},{1,1,1,1},4}
R{52523,0,{{5,60}},4098,{896},{13458,13513,13513,13513},{1,1,1,1},0}
R{52526,0,{{5,60}},4099,{1193,1311,2171,2171,2171,2171,2296,2427},{16263,16264,16264,16264},{1,1,1,1},3}
R{62555,2036,{{6,60}},4096,{638,638,2513,4509},{5328,5328,5328,5328},{1,2,3,4},4}
R{62557,2036,{{6,60}},4096,{638,638,2361,4509},{5328,5328,5328,5328},{1,2,3,4},4}
R{62558,0,{{6,60}},4101,{638,638,2513,4509},{4116,4117,4118,4119},{1,1,1,1},4}
R{62559,2036,{{6,60}},4096,{638,638,920,4509},{5328,5328,5328,5328},{1,2,3,4},2}
R{62560,0,{{6,60}},4096,{1165,1165},{931,931,931,931},{1,2,3,4},0}
R{62562,0,{{1,11},{6,60}},4099,{660,928,928,928,934,945,947,947},{17315,17315,17315,17315},{4,6,9,12},0}
R{62563,0,{{6,60}},4101,{638,638,920,4509},{4116,4117,4118,4119},{1,1,1,1},0}
R{62564,0,{{6,60}},4101,{638,638,2361,4509},{4116,4117,4118,4119},{1,1,1,1},4}
R{72552,0,{{7,60}},4096,{610,615,617,627,4509,4570},{4394,4576,4576,4576},{33,33,33,99},0}
R{72553,0,{{7,60}},4096,{616,626,936,4375,4378,4460,4570,4572},{5170,5170,5171,5171},{6,12,6,12},2}
R{72557,0,{{7,60}},4103,{4445,4503,4503,4503},{4558,4558,4558,4558},{1,1,1,1},0}
R{3001,0,{{0,61}},4099,{706,706,721,721,721},{51,51,51,51},{1,1,1,1},1}
R{3002,0,{{0,61}},4098,{702},{719,719,719,719},{1,2,3,4},0}
R{3003,1986,{{0,61}},4098,{702,702,702,1657},{719,719,719,719},{3,6,9,12},2}
R{13002,0,{{1,61}},4096,{654,654,654},{17037,17428,17428,17428},{1,1,1,1},0}
R{13003,0,{{1,61},{4,22}},4099,{682,684,826,851,851},{15402,15403,15403,15403},{1,1,1,1},2}
R{13004,0,{{1,61},{4,37}},4096,{652,652,822,1765},{17795,17796,17796,17796},{1,1,1,1},2}
R{13005,0,{{0,19},{1,61},{6,59}},4096,{652,654,654,713,824,924,2764},{18955,18955,18955,18955},{1,1,1,1},4}
R{13006,0,{{0,19},{1,61}},4096,{653,653,711,824},{16796,16797,16797,16797},{1,1,1,1},0}
R{23001,2002,{{2,61},{6,29}},4096,{752,933,1887,13688,18233},{2265,2265,2265,2265},{12,12,12,12},3}
R{23002,0,{{2,61}},4096,{663,663,851},{12801,14211,14211,14211},{1,1,1,1},0}
R{23003,2002,{{2,61}},4099,{637,654,2308,2308,2360},{2241,2241,2241,2241},{12,12,12,12},3}
R{23004,0,{{2,61}},4096,{751,751,751,751},{746,746,746,746},{1,1,1,1},0}
R{33001,0,{{2,15},{3,61}},4099,{806,806,822,827,828},{12731,12793,12793,12793},{1,1,1,1},0}
R{33002,0,{{3,61}},4099,{823,828,828,829},{12867,12926,12926,12926},{1,1,1,1},0}
R{33003,0,{{1,35},{3,61},{4,34}},4099,{666,879,2166,2288,2288},{15605,15608,15608,15608},{1,1,1,1},3}
R{43001,0,{{4,61}},4103,{695,861,4509},{855,855,855,855},{1,1,1,1},0}
R{43002,0,{{4,61}},4103,{635,861,4509},{855,855,855,855},{1,1,1,1},0}
R{43003,2018,{{4,61}},4103,{635,635,635,861,861,861,2129,4509},{855,855,855,855},{3,3,3,3},2}
R{43004,0,{{4,61}},4103,{695,2518,4509},{2529,2529,2529,2529},{1,1,1,1},4}
R{43005,0,{{4,61}},4103,{635,2518,4509},{2529,2529,2529,2529},{1,1,1,1},4}
R{43006,2018,{{4,61}},4103,{635,635,635,2129,2518,2518,2518,4509},{2529,2529,2529,2529},{3,3,3,3},4}
R{43007,2016,{{4,61}},4103,{635,1644,1644,1648,2518,4509},{2733,2733,2733,2733},{1,1,1,1},4}
R{43008,2016,{{4,61}},4103,{695,1644,1644,1648,2518,4509},{2733,2733,2733,2733},{1,1,1,1},4}
R{53001,0,{{5,61}},4098,{760,884,884},{13325,13369,13369,13369},{1,1,1,1},0}
R{53002,0,{{5,61}},4099,{889,893,913,922,4106},{18236,18236,18236,18236},{66,99,99,99},1}
R{63001,0,{{6,61}},4096,{931,12694},{14039,14040,14040,14040},{1,1,1,1},1}
R{63002,0,{{6,61}},4096,{768,768,768,768,768,768,768,768},{933,933,933,933},{1,2,3,4},0}
R{63003,0,{{6,61}},4102,{5306,16523},{17683,17683,17683,17683},{1,1,1,1},2}
R{63005,0,{{6,61}},4096,{931},{216,216,216,216},{1,1,1,1},0}
R{63006,0,{{6,61}},4100,{897,897},{944,944,944,944},{1,2,3,4},0}
R{72558,0,{{7,61}},4096,{614,626,936,4387,4390,5571},{5598,5599,5599,5599},{1,1,1,1},3}
R{73001,0,{{7,61}},4096,{612,614,615,936,5568,5568,5575},{5642,5643,5643,5643},{1,1,1,1},3}
R{73002,0,{{7,61}},4096,{631,880,936,952,4357,4448,4509},{4458,4328,4328,4328},{4,4,4,4},1}
R{73003,2043,{{7,61}},4096,{2110,4375,4383,4461,4509,5233,5234,5235},{5238,5239,5240,5240},{1,1,1,1},2}
R{73004,0,{{7,61}},4103,{936,4378},{4460,4593,4593,4593},{4,4,4,4},0}
R{73005,0,{{7,61}},4101,{612,626,633,936,4390,5652},{5747,5747,5747,5747},{4,4,4,4},4}
R{3005,0,{{0,62}},4099,{713,1213},{17338,17338,17338,17338},{33,66,99,99},0}
R{3007,1987,{{0,62}},4099,{713,713,713,1213,1213,1213,1657},{17338,17338,17338,17338},{99,99,99,99},2}
R{3008,0,{{0,62}},4098,{798,2747,2762},{18602,18602,18602,18602},{1,1,1,1},4}
R{3013,0,{{0,62}},4098,{717,798,902},{17092,17520,17520,17520},{1,1,1,1},0}
R{13007,0,{{0,29},{1,62}},4096,{654,654,716},{16645,16677,16677,16677},{1,1,1,1},0}
R{13008,0,{{1,62}},4098,{654},{1213,1213,1213,1213},{6,8,10,12},0}
R{13009,0,{{1,62},{2,21}},4096,{648,664,670,682,850},{15205,15206,15206,15206},{1,1,1,1},2}
R{13010,0,{{1,62}},4099,{664,664,12936},{12939,14084,14084,14084},{1,1,1,1},0}
R{13011,0,{{0,33},{1,62},{2,50}},4096,{652,652,679,679,718,800,811,879},{17739,17740,17740,17740},{1,1,1,1},3}
R{13012,0,{{1,62}},4096,{653,16810},{17676,17677,17677,17677},{1,1,1,1},1}
R{13013,0,{{1,62},{3,44}},4099,{662,662,816,829,850},{12843,14236,14236,14236},{1,1,1,1},1}
R{23005,0,{{2,62}},4096,{648,663,664,850},{12417,13847,13847,13847},{1,1,1,1},0}
R{23006,0,{{2,62}},4096,{663,937,16724},{18204,18205,18205,18205},{1,1,1,1},1}
R{23009,1994,{{2,62}},4096,{746,746,2143},{19019,19020,19020,19020},{1,1,1,1},3}
R{33004,0,{{3,62},{4,20}},4099,{823,828,828,834,834,850},{14907,14908,14908,14908},{1,1,1,1},2}
R{33005,0,{{3,62}},4098,{2522,2522},{2548,2548,2548,2548},{6,8,10,12},4}
R{33006,2011,{{3,62}},4098,{2145,2522,2522,2522,2522,2522,2522},{2548,2548,2548,2548},{18,24,30,36},4}
R{33007,0,{{3,62}},4098,{829},{13590,13854,13854,13854},{1,1,1,1},0}
R{43009,0,{{4,62}},4098,{855},{13546,13547,13547,13547},{1,1,1,1},0}
R{43010,0,{{2,57},{3,54},{4,62}},4099,{746,821,823,830,1637,1862,1863},{1827,1827,1827,1827},{1,1,1,1},2}
R{43011,0,{{4,62}},4098,{2529},{15836,15837,15837,15837},{1,1,1,1},4}
R{53004,0,{{5,62}},4098,{1311},{2009,2009,2009,2009},{1,1,1,1},2}
R{53005,0,{{1,50},{2,33},{5,62}},4096,{654,744,803,914,2506},{19103,19104,19104,19104},{1,1,1,1},4}
R{53006,0,{{1,50},{2,33},{5,62}},4096,{654,744,803,914,2769},{19117,19117,19117,19117},{1,1,1,1},4}
R{53007,0,{{1,49},{5,62}},4096,{652,654,885},{17259,17260,17260,17260},{1,1,1,1},0}
R{63007,0,{{6,62}},4096,{716,931},{16469,17609,17609,17609},{1,1,1,1},0}
R{63008,0,{{6,62}},4101,{937,4171,16456},{16459,17607,17607,17607},{1,1,1,1},0}
R{63009,0,{{6,62}},4099,{637,915,1775,16973},{17828,17828,17828,17828},{1,1,1,1},2}
R{63010,0,{{6,62}},4096,{582},{933,933,933,933},{3,6,9,12},0}
R{63011,0,{{6,62}},4100,{5136},{944,944,944,944},{1,2,3,4},3}
R{63012,0,{{6,62}},4100,{4481,4481},{944,944,944,944},{1,2,3,4},0}
R{63013,0,{{6,62}},4100,{4462},{944,944,944,944},{2,4,6,8},0}
R{73006,0,{{6,11},{7,62}},4097,{610,615,627,633,4378,4570,17306},{5147,5155,5155,5155},{4,4,6,8},2}
R{73007,0,{{7,62}},4101,{4363,4363,4370,4378},{4300,4300,4300,4300},{1,1,1,1},1}
R{73008,0,{{7,62}},4096,{616,627,628,4362,4412},{4421,4523,4523,4523},{4,4,4,4},0}
R{73010,2042,{{6,11},{7,62}},4097,{610,615,627,633,2112,4378,4570,17306},{5147,5556,5556,5556},{4,4,6,8},2}
R{73011,0,{{7,62}},4101,{924,1979,2013,2014,2015},{17889,17890,17890,17890},{4,2,4,8},2}
R{77641,0,{{6,62}},4100,{2524},{944,944,944,944},{2,4,6,8},4}
R{3009,0,{{0,63},{2,11}},4099,{661,713,713,713,713,713,718},{49,49,49,49},{1,1,1,1},1}
R{3010,0,{{0,63}},4102,{484},{17387,17387,17387,17387},{1,1,1,1},0}
R{3011,0,{{0,63},{6,54}},4099,{704,710,927,932,937,4109},{18232,18232,18232,18232},{66,99,99,99},1}
R{3012,0,{{0,63}},4098,{2749,2762},{18601,18601,18601,18601},{1,1,1,1},4}
R{13014,0,{{0,11},{1,63},{6,51}},4096,{648,657,707,816,853,931},{16902,16922,16922,16922},{1,1,1,1},1}
R{13015,0,{{1,63}},4096,{653,654},{16457,16758,16758,16758},{1,1,1,1},0}
R{13016,0,{{1,63}},4099,{654,654},{682,682,682,682},{1,2,3,4},0}
R{13017,1994,{{1,63}},4099,{654,654,654,654,654,654,2143},{682,682,682,682},{3,6,9,12},2}
R{13018,0,{{1,63}},4096,{2535,2764},{19116,19116,19116,19116},{1,1,1,1},4}
R{23010,0,{{2,63}},4096,{738,738,738,738},{746,746,746,746},{1,1,1,1},0}
R{23011,0,{{0,31},{1,53},{2,63}},4096,{664,717,2749,2749,2767},{18764,18764,18764,18764},{1,1,1,1},4}
R{23012,2000,{{2,63}},4096,{738,738,738,738,1643,1646,1647},{1879,1879,1879,1879},{1,1,1,1},2}
R{23014,0,{{0,31},{1,45},{2,63}},4096,{652,654,719,746,914,2766},{18765,18765,18765,18765},{1,1,1,1},4}
R{33008,0,{{3,63}},4099,{818,818,818,2004,4509},{2005,2005,2005,2005},{1,1,1,1},2}
R{33009,0,{{3,63}},4099,{2425,12739},{14992,14992,14992,14992},{1,1,1,1},3}
R{33010,0,{{3,63}},4099,{823,828,828,828,829,829},{12611,12651,12651,12651},{1,1,1,1},0}
R{33011,0,{{3,63}},4098,{821,826,826,826,877},{11372,11373,11373,11373},{1,1,1,1},4}
R{43012,0,{{4,63}},4099,{817,854,854},{13597,13621,13621,13621},{1,1,1,1},0}
R{43013,0,{{4,63}},4098,{1637,1637},{19017,19018,19018,19018},{1,1,1,1},3}
R{43014,0,{{3,46},{4,63}},4099,{823,828,850,855,855},{15578,15579,15579,15579},{1,1,1,1},2}
R{53008,0,{{5,63}},4098,{880,902},{1251,1251,1251,1251},{6,8,10,12},1}
R{53009,2026,{{5,63}},4098,{880,880,880,902,902,902,2130},{1251,1251,1251,1251},{18,24,30,36},2}
R{53010,0,{{4,31},{5,63}},4099,{851,868,896},{12707,13956,13956,13956},{1,1,1,1},0}
R{63015,0,{{1,11},{6,63}},4099,{660,928,928,928,945,947,947,1108},{17315,17315,17315,17315},{4,6,9,12},0}
R{63016,0,{{5,16},{6,63}},4096,{894,931},{16414,17488,17488,17488},{1,1,1,1},0}
R{63017,0,{{6,63}},4100,{1108,2175,2175},{2300,2300,2300,2300},{2,2,2,2},3}
R{73012,0,{{7,63}},4096,{612,614,626,936,4390,5451},{5600,5601,5601,5601},{1,1,1,1},3}
R{73013,0,{{0,9},{7,63}},4096,{626,638,691,936,4372},{4578,4578,4578,4578},{12,12,12,12},0}
R{73014,0,{{7,63}},4101,{1984,1984,1985,2016,17396,17397},{17887,17888,17888,17888},{4,2,4,6},2}
R{73015,2040,{{7,63}},4099,{620,1652,4379,4509,5164},{5663,5663,5664,5664},{4,6,2,4},4}
R{73016,0,{{7,63}},4101,{619,2645,4461,4509},{2569,2569,2569,2569},{4,6,8,10},4}
R{3014,0,{{0,64}},4098,{718,917},{17350,17378,17378,17378},{1,1,1,1},0}
R{3015,0,{{0,64}},4099,{1283,17156},{17240,17241,17241,17241},{1,1,1,1},1}
R{3016,0,{{0,64},{1,15},{3,51}},4099,{662,710,711,715,715,827,827,832},{349,349,349,349},{1,1,1,1},4}
R{3017,0,{{0,64}},4098,{717,902,2847},{18611,18616,18616,18616},{1,1,1,1},4}
R{13019,0,{{1,64}},4096,{654,717,2764},{18870,18870,18870,18870},{1,1,1,1},4}
R{13020,0,{{1,64},{3,41}},4096,{662,662,816,829,850},{12974,14112,14112,14112},{1,1,1,1},1}
R{13021,0,{{1,64}},4099,{664,664,12680},{12683,13976,13976,13976},{1,1,1,1},0}
R{13022,0,{{1,64},{2,28},{3,25}},4099,{664,670,679,682,682,682,828,829},{14444,14445,14445,14445},{1,1,1,1},2}
R{13024,0,{{0,26},{1,64}},4098,{654,718},{17338,17338,17338,17338},{33,66,99,99},0}
R{23016,1995,{{2,64}},4096,{746,746,746,746,746,746,2144},{754,754,754,754},{6,6,6,6},2}
R{23018,0,{{2,64}},4096,{746},{754,754,754,754},{1,1,1,1},0}
R{23019,0,{{2,64}},4096,{663,663,664,851,851},{12929,14086,14086,14086},{1,1,1,1},0}
R{23020,0,{{2,64}},4096,{738,1227,1227,1227,1227,1227,1227},{746,746,746,746},{1,1,1,1},0}
R{23021,0,{{2,64},{4,40},{6,57}},4096,{651,651,657,715,744,822,853,931},{16970,17800,17800,17800},{1,1,1,1},1}
R{33012,0,{{3,64},{6,7}},4101,{21,2706},{391,391,391,391},{1,1,1,1},4}
R{33013,0,{{3,64}},4099,{823,828,829,834},{12737,13953,13953,13953},{1,1,1,1},0}
R{33014,0,{{3,64}},4099,{820,829,829},{13585,13618,13618,13618},{1,1,1,1},0}
R{33015,0,{{3,64},{6,7}},4101,{21,2712},{390,390,390,390},{1,1,1,1},4}
R{33017,0,{{3,64},{6,7}},4101,{21,2707},{392,392,392,392},{1,1,1,1},4}
R{33018,0,{{3,64},{4,19}},4099,{825,850,851,913,1828,1829,1829,2831},{11347,11353,11353,11353},{1,1,1,1},4}
R{33019,0,{{3,64},{6,7}},4101,{21,2709},{393,393,393,393},{1,1,1,1},4}
R{43015,0,{{4,64}},4099,{854,854,12827},{12829,14213,14213,14213},{1,1,1,1},0}
R{43016,0,{{3,25},{4,64}},4099,{879,2152,2166,2288},{16063,16068,16068,16068},{1,1,1,1},3}
R{43017,0,{{4,64}},4098,{851,914,915,5350},{15933,15933,15933,15933},{1,1,1,1},4}
R{53011,0,{{4,21},{5,64}},4099,{879,2146,2147},{14941,14942,14942,14942},{1,1,1,1},3}
R{53012,0,{{5,64}},4099,{851,896},{12451,12482,12482,12482},{1,1,1,1},0}
R{63019,0,{{5,43},{6,64}},4098,{880,895,937,4161},{1253,1253,1253,1253},{6,8,10,12},1}
R{63020,0,{{6,64}},4102,{4154,4154,16545},{16549,16826,16826,16826},{1,1,1,1},0}
R{63021,0,{{1,11},{6,64}},4099,{660,945,947,947,1108,1630},{17315,17315,17315,17315},{4,6,9,12},2}
R{63022,2037,{{4,37},{6,64}},4096,{637,818,913,1122,1772,17305},{2409,2409,2409,2409},{12,12,12,12},3}
R{63023,2037,{{3,25},{6,64}},4096,{663,1772,2175,2315,17306,18230},{2410,2410,2410,2410},{12,12,12,12},3}
R{73019,0,{{7,64}},4096,{622,936,4515},{4536,4326,4326,4326},{1,1,1,1},0}
R{73020,0,{{7,64}},4096,{616,627,628,4412,4570},{4421,4523,4523,4523},{4,4,4,4},0}
R{73021,2040,{{7,64}},4099,{620,1652,4509,5164,5475},{5693,5694,5694,5694},{4,2,4,6},4}
R{73022,0,{{7,64}},4096,{610,633,4297,4570},{5758,5758,5764,5764},{6,8,6,8},4}
R{77660,0,{{7,64}},4101,{612,626,633,936,4390,4390,5652,5652},{5747,5747,5747,5747},{8,8,8,8},4}
R{3023,0,{{0,65}},4099,{717,717,717,717},{29,29,29,29},{1,1,1,1},0}
R{3024,0,{{0,65}},4098,{711,816},{17387,17387,17387,17387},{1,1,1,1},0}
R{3025,0,{{0,65}},4099,{715,1222,1961},{17317,17317,17317,17317},{33,66,99,99},2}
R{13023,0,{{1,65}},4099,{659,666,16901},{17782,17783,17783,17783},{1,1,1,1},1}
R{13025,0,{{1,65}},4096,{654,717,854},{16476,16763,16763,16763},{1,1,1,1},0}
R{13026,0,{{1,65}},4098,{657,664},{17303,17303,17303,17303},{33,66,99,99},0}
R{13027,0,{{0,23},{1,65}},4096,{654,654,716,2764},{17966,17966,17966,17966},{1,1,1,1},4}
R{13028,0,{{1,65}},4096,{2000,2764},{19115,19115,19115,19115},{1,1,1,1},4}
R{23022,0,{{2,65}},4099,{797,13315},{13349,13395,13395,13395},{1,1,1,1},0}
R{23023,1994,{{2,65}},4099,{746,746,746,746,746,746,2143},{762,762,762,762},{3,6,9,12},2}
R{23025,0,{{2,65}},4096,{745,914,17283},{18134,18135,18135,18135},{1,1,1,1},1}
R{23026,0,{{2,65}},4099,{784,13315},{13343,13389,13389,13389},{1,1,1,1},0}
R{23027,0,{{2,65}},4099,{805,13315},{13345,13391,13391,13391},{1,1,1,1},0}
R{23028,0,{{2,65}},4099,{803,13315},{13344,13390,13390,13390},{1,1,1,1},0}
R{23029,0,{{2,65}},4099,{791,13315},{13347,13393,13393,13393},{1,1,1,1},0}
R{23030,0,{{2,65}},4099,{746,746},{762,762,762,762},{1,2,3,4},0}
R{23031,0,{{2,65}},4099,{802,13315},{13350,13396,13396,13396},{1,1,1,1},0}
R{23032,0,{{2,65}},4099,{801,13315},{13348,13394,13394,13394},{1,1,1,1},0}
R{23033,0,{{2,65}},4099,{810,13315},{13346,13392,13392,13392},{1,1,1,1},0}
R{33020,0,{{2,22},{3,65},{6,24}},4099,{746,823,823,828,829,834,834,1110},{13742,13743,13743,13743},{1,1,1,1},0}
R{33022,0,{{2,52},{3,65}},4099,{752,822,828,829,829},{12476,13843,13843,13843},{1,1,1,1},0}
R{33023,0,{{2,52},{3,65}},4099,{752,822,828,2340,2340},{16079,16080,16080,16080},{1,1,1,1},3}
R{33024,0,{{2,9},{3,65}},4099,{673,819,826,826,827,827,5351},{11320,11320,11320,11320},{1,1,1,1},4}
R{43018,0,{{2,28},{4,65}},4099,{663,854,12955},{13702,14088,14088,14088},{1,1,1,1},0}
R{43019,0,{{4,65},{6,43}},4103,{505,635,1633,4509},{1998,1998,1998,1998},{1,1,1,1},2}
R{43020,0,{{4,65}},4099,{2733,15836},{15838,15838,15838,15838},{1,1,1,1},4}
R{43024,0,{{4,65},{6,43}},4103,{505,695,1633,4509},{1998,1998,1998,1998},{1,1,1,1},2}
R{53013,0,{{5,65}},4098,{844,2147},{5412,5412,5412,5412},{1,1,1,1},3}
R{53014,0,{{5,65}},4098,{2506,2506},{15815,15816,15816,15816},{1,1,1,1},4}
R{53015,0,{{4,32},{5,65}},4099,{851,851,868,896},{12963,14083,14083,14083},{1,1,1,1},0}
R{63025,0,{{6,65}},4101,{5307,16459},{18012,18012,18012,18012},{1,1,1,1},2}
R{63026,0,{{0,8},{6,65}},4100,{652,705,846,846},{17324,17324,17324,17324},{33,66,99,99},0}
R{63027,0,{{6,65}},4096,{931,12822},{14267,14268,14268,14268},{1,1,1,1},1}
R{63028,0,{{6,65}},4096,{1307,4149},{1233,1233,1233,1233},{9,12,12,12},1}
R{63029,0,{{0,28},{6,65}},4099,{928,947,1134,1230},{4183,4183,4183,4183},{33,66,99,99},1}
R{63030,0,{{0,8},{6,65}},4097,{708,846,846,931},{17323,17323,17323,17323},{33,66,99,99},0}
R{63032,0,{{6,65}},4101,{2364,4509,4545},{2197,2197,2197,2197},{3,6,9,12},3}
R{63034,0,{{0,8},{6,65}},4100,{652,708,846,846},{17324,17324,17324,17324},{33,66,99,99},0}
R{63036,0,{{6,65}},4102,{472},{17382,17382,17382,17382},{1,1,1,1},0}
R{73027,2042,{{7,65}},4096,{615,4496,4496,4499,4570},{5783,5783,5783,5783},{2,4,6,8},4}
R{73030,2042,{{7,65}},4096,{610,616,627,4378,4431,4445,4509,4570},{5614,5615,5615,5615},{1,1,1,1},3}
R{73031,0,{{7,65}},4096,{614,623,633,4387,4388,4390,5726,5740},{5731,5732,5732,5732},{1,1,1,1},4}
R{73032,2042,{{7,65}},4096,{615,1840,2213,4378,5562,5562,5562},{5572,5573,5573,5573},{1,1,1,1},3}
R{73033,0,{{7,65}},4096,{630,638,936,4378,4509},{4430,4522,4522,4522},{1,1,1,1},0}
R{73034,0,{{7,65}},4096,{623,626,633,936,4444,5152},{5142,5157,5157,5157},{1,1,1,1},2}
R{3026,0,{{0,66}},4098,{719,842},{17054,17427,17427,17427},{1,1,1,1},0}
R{3027,0,{{0,66}},4098,{716,1272},{17561,17562,17562,17562},{1,1,1,1},1}
R{3028,0,{{0,66},{1,52}},4096,{654,654,715,2762},{19303,19303,19303,19303},{1,1,1,1},4}
R{3029,0,{{0,66}},4098,{2761},{2762,2762,2762,2762},{1,2,3,4},4}
R{13029,0,{{1,66},{3,28},{4,39}},4099,{666,879,2152,2166,2288},{15689,15694,15694,15694},{1,1,1,1},3}
R{13031,0,{{1,66}},4099,{662,816},{13111,13124,13124,13124},{1,1,1,1},0}
R{13032,0,{{1,66},{4,27}},4099,{682,682,826,851,851},{12811,14209,14209,14209},{1,1,1,1},0}
R{13033,1993,{{1,66}},4096,{2230,2233,16902},{18427,18427,18427,18427},{1,1,1,1},3}
R{13034,0,{{0,30},{1,66},{2,9}},4096,{648,652,654,716},{17267,17268,17268,17268},{1,1,1,1},1}
R{23034,0,{{0,32},{2,66}},4096,{650,652,718,745,745,914},{18362,18363,18363,18363},{1,1,1,1},3}
R{23035,0,{{2,66}},4096,{663,664,12696,12696},{12673,13958,13958,13958},{1,1,1,1},0}
R{23036,2002,{{2,66},{6,29}},4096,{914,1886,1887,13689,18233},{2269,2269,2269,2269},{12,12,12,12},3}
R{23037,0,{{2,66},{6,10}},4096,{745,745,913,913},{425,425,425,425},{1,1,1,1},4}
R{33021,0,{{1,19},{3,66}},4098,{651,818,828},{17310,17310,17310,17310},{8,16,20,24},1}
R{33025,0,{{3,66},{4,20}},4099,{823,828,828,845,847,850},{15242,15243,15243,15243},{1,1,1,1},2}
R{33026,0,{{3,66}},4099,{1965,12611},{14492,14492,14492,14492},{1,1,1,1},2}
R{33027,0,{{3,66}},4102,{816,816,816,828,828,1278,1278},{14249,14250,14250,14250},{1,1,1,1},1}
R{33028,0,{{3,66}},4099,{820,1280,1280},{13643,13644,13644,13644},{1,1,1,1},0}
R{33029,0,{{2,19},{3,66}},4099,{791,791,823,828,829},{12732,13954,13954,13954},{1,1,1,1},0}
R{33030,0,{{3,66},{4,50},{6,20}},4102,{760,828,828,850,850,1767,2113,2476},{16365,16366,16366,16366},{1,1,1,1},4}
R{43022,0,{{1,43},{3,39},{4,66}},4099,{652,666,682,764,828,879,2152,2288},{14526,14529,14529,14529},{1,1,1,1},3}
R{43023,0,{{4,66}},4099,{674,851,851,855},{12980,14104,14104,14104},{1,1,1,1},0}
R{53017,0,{{5,66}},4098,{894,902},{17361,17377,17377,17847},{1,1,1,1},0}
R{53018,0,{{4,22},{5,66}},4099,{879,879,2146,2147},{15696,15697,15697,15697},{1,1,1,1},3}
R{53019,0,{{0,33},{1,45},{5,66}},4098,{654,719,2756,2769},{18954,18954,18954,18954},{1,1,1,1},4}
R{63037,0,{{6,66}},4096,{931,12950},{14147,14148,14148,14148},{1,1,1,1},1}
R{63038,0,{{6,66}},4096,{622,2159,4509,5562},{5356,5356,5356,5356},{3,6,9,12},3}
R{63039,0,{{1,6},{6,66}},4101,{648,659,931,936,4108,4509},{18228,18228,18228,18228},{99,99,99,99},1}
R{63040,0,{{2,39},{6,66}},4096,{745,931,931},{16554,17642,17642,17642},{1,1,1,1},0}
R{73035,0,{{4,1},{7,66}},4099,{879,1656,4300,4300,4300,4300},{16224,16224,16224,16224},{1,1,1,1},3}
R{73036,0,{{7,66}},4096,{4362,4366,4389,4509},{4487,4595,4595,4595},{1,1,1,1},0}
R{73037,2041,{{7,66}},4096,{614,626,633,1590,1776,4387,4390,5448},{5193,5193,5202,5202},{2,4,2,4},3}
R{73038,2041,{{7,66}},4096,{614,626,633,1590,1776,4387,4390,5128},{5193,5193,5202,5202},{2,4,2,4},2}
R{73039,0,{{7,66}},4096,{610,615,936,4370,4509,4578},{4396,4396,4396,4396},{4,4,4,4},0}
R{77631,1986,{{0,66}},4098,{1657,2761,2761,2761},{2762,2762,2762,2762},{3,6,9,12},4}
R{3032,0,{{0,67},{7,32}},4099,{95,716,716,4441,4441,4441},{96,96,96,96},{1,1,1,1},2}
R{3033,0,{{0,67},{1,37}},4098,{654,715,822},{16839,16874,16874,16874},{1,1,1,1},0}
R{3034,0,{{0,67},{3,46},{6,7}},4099,{706,826,826,828,828,2476,2533,2712},{410,410,410,410},{1,1,1,1},4}
R{3035,0,{{0,67},{3,46},{6,7}},4099,{706,826,826,828,828,2476,2533,2706},{411,411,411,411},{1,1,1,1},4}
R{3036,0,{{0,67},{3,46},{6,7}},4099,{706,826,826,828,828,2476,2533,2707},{412,412,412,412},{1,1,1,1},4}
R{3037,0,{{0,67},{3,46},{6,7}},4099,{706,826,826,828,828,2476,2533,2708},{413,413,413,413},{1,1,1,1},4}
R{3038,0,{{0,67},{3,46},{6,7}},4099,{706,826,826,828,828,2476,2533,2709},{414,414,414,414},{1,1,1,1},4}
R{13035,0,{{1,67}},4096,{643,643,643,2763},{2764,2764,2764,2764},{1,1,1,1},4}
R{13036,0,{{1,67},{3,46}},4096,{662,662,680,680,816,829},{12715,13996,13996,13996},{1,1,1,1},1}
R{13037,0,{{1,67}},4096,{648,662,664,682,850},{12427,12439,12439,12439},{1,1,1,1},0}
R{13038,0,{{0,37},{1,67},{2,16}},4096,{652,654,719,719,744},{18704,18705,18705,18705},{1,1,1,1},3}
R{13039,0,{{0,37},{1,67},{2,16}},4096,{654,719,719,744,2764},{18737,18737,18737,18737},{1,1,1,1},4}
R{13040,0,{{1,67}},4099,{682,12942},{14137,14138,14138,14138},{1,1,1,1},1}
R{23040,0,{{2,67}},4096,{663,937,16420},{17516,17517,17517,17517},{1,1,1,1},1}
R{23041,0,{{2,67}},4096,{663,663,664,664,851,851},{12545,13737,13737,13737},{1,1,1,1},0}
R{23042,2001,{{2,67}},4096,{2230,2233,16970},{18444,18444,18444,18444},{1,1,1,1},3}
R{33031,0,{{2,45},{3,67}},4099,{752,823,828,829,829},{12860,12927,12927,12927},{1,1,1,1},0}
R{33032,0,{{2,45},{3,67}},4099,{752,823,828,2340,2340},{15620,15621,15621,15621},{1,1,1,1},3}
R{33033,0,{{3,67}},4099,{820,827,827,827,827,834,834,834},{13752,13753,13753,13753},{1,1,1,1},0}
R{33034,0,{{3,67}},4099,{828,828,2835},{11532,11540,11540,11540},{1,1,1,1},4}
R{33035,0,{{3,67}},4098,{2149,2149},{2292,2292,2292,2292},{6,8,10,12},3}
R{33036,2011,{{3,67}},4098,{2145,2149,2149,2149,2149,2149,2149},{2292,2292,2292,2292},{18,24,30,36},3}
R{43025,0,{{1,28},{4,67}},4099,{662,850,854,854},{13698,13701,13701,13701},{1,1,1,1},0}
R{43026,0,{{4,67}},4103,{695,859,1883,1883,4509},{2003,2003,2003,2003},{1,1,1,1},2}
R{43027,0,{{4,67}},4103,{635,859,1883,1883,4509},{2003,2003,2003,2003},{1,1,1,1},2}
R{53020,0,{{4,32},{5,67}},4099,{826,851,896},{12838,14208,14208,14208},{1,1,1,1},0}
R{53021,0,{{0,31},{2,53},{5,67}},4098,{717,746,851,1770},{18054,18055,18055,18055},{1,1,1,1},2}
R{63035,0,{{6,67}},4102,{5306,16549},{16550,16550,16550,16550},{1,1,1,1},2}
R{63041,0,{{6,67}},4101,{937,4171,16475},{16479,16494,16494,16494},{1,1,1,1},0}
R{63042,0,{{1,14},{6,67}},4098,{649,937,4161},{1247,1247,1247,1247},{6,8,10,12},1}
R{63043,0,{{6,67}},4096,{931,12566},{14346,14347,14347,14347},{1,1,1,1},1}
R{73040,0,{{7,67}},4096,{631,898,900,924,936,4448,4509,16995},{4465,4465,4465,4465},{1,1,1,1},4}
R{73041,2040,{{7,67}},4099,{620,624,1652,4509,5218},{5219,5219,5220,5220},{1,2,1,1},2}
R{73042,0,{{7,67}},4096,{610,615,627,936,4431,4509},{4546,4546,4546,4546},{1,1,1,1},0}
R{73043,0,{{7,67}},4101,{1111,1118,1121,1980,1980},{17891,17892,17892,17892},{4,2,4,6},2}
R{3040,0,{{0,68}},4099,{705,1254,1627},{18178,18178,18178,18178},{33,66,99,99},2}
R{3041,0,{{0,68}},4098,{717,717},{17099,17521,17521,17521},{1,1,1,1},0}
R{3043,0,{{0,68},{1,40}},4099,{662,662,728,728,728},{128,128,128,128},{1,1,1,1},3}
R{13001,0,{{1,68},{2,54}},4096,{2748,2756,2764},{19275,19275,19275,19275},{1,1,1,1},4}
R{13041,0,{{1,68}},4096,{654,654,662,855},{16400,17475,17475,17475},{1,1,1,1},0}
R{13042,0,{{1,68},{6,34}},4096,{664,664,666,932,2290},{2253,2253,2253,2253},{12,12,12,12},3}
R{13043,0,{{1,68},{3,49}},4096,{662,662,662,680,680,816,829,850},{12587,13769,13769,13769},{1,1,1,1},1}
R{13044,0,{{1,68},{3,22},{4,31}},4099,{666,666,879,2166,2274},{14934,14939,14939,14939},{1,1,1,1},3}
R{23043,0,{{2,68}},4098,{746,746},{13316,13397,13397,13397},{1,1,1,1},0}
R{23044,2002,{{2,68},{6,29}},4096,{927,1520,2290,2360,18237},{2249,2249,2249,2249},{12,12,12,12},3}
R{23045,0,{{1,28},{2,68}},4096,{652,652,810,914,2766},{17761,17761,17761,17761},{1,1,1,1},4}
R{33037,0,{{2,13},{3,68},{4,20}},4099,{744,823,828,828,828,834,834,850},{14498,14499,14499,14499},{1,1,1,1},2}
R{33038,0,{{3,68}},4099,{822,828,828,5352},{16257,16257,16257,16257},{1,1,1,1},4}
R{33039,0,{{3,68}},4099,{823,829,13720},{14360,14361,14361,14361},{1,1,1,1},1}
R{33040,0,{{3,68}},4099,{822,823,828,828,2340,2340},{14542,14543,14543,14543},{1,1,1,1},3}
R{33041,0,{{3,68}},4099,{822,823,828,828,829,829},{12604,12652,12652,12652},{1,1,1,1},0}
R{43028,0,{{4,68}},4099,{854,12699},{13700,13960,13960,13960},{1,1,1,1},0}
R{43029,0,{{0,53},{1,9},{4,68}},4099,{660,710,711,851},{12311,12412,12412,12412},{1,1,1,1},2}
R{53022,0,{{5,68}},4096,{881,893,893,932},{16420,17477,17477,17477},{1,1,1,1},0}
R{53023,0,{{1,43},{5,68}},4096,{652,652,887,887},{18710,18711,18711,18711},{1,1,1,1},3}
R{63046,0,{{6,68}},4101,{914,944},{4158,4158,4158,4158},{1,1,1,1},0}
R{63048,2035,{{6,68}},4101,{914,914,914,944,944,944,2131},{4158,4158,4158,4158},{3,3,3,3},2}
R{63049,0,{{6,68}},4101,{638,638,939,1617,5165},{5254,5254,5254,5254},{1,1,1,1},2}
R{63051,0,{{6,68}},4096,{855,931,931},{16539,16825,16825,16825},{1,1,1,1},0}
R{73044,0,{{7,68}},4096,{627,2273,4509},{5592,5593,5593,5593},{1,1,1,1},3}
R{73045,0,{{7,68}},4096,{4366,4389,4509,4570},{4487,4595,4595,4595},{1,1,1,1},0}
R{73047,0,{{7,68}},4096,{620,936,4383,4509},{5635,5636,5636,5636},{33,33,33,99},3}
R{73048,0,{{7,68}},4096,{620,936,4509,5453},{5635,5636,5636,5636},{33,33,33,99},3}
R{73049,0,{{7,68}},4096,{615,622,623,626,936,4514,4514,4514},{4559,4294,4294,4294},{1,1,1,1},0}
R{73050,0,{{7,68}},4096,{622,1590,2561,5194,5652,5684},{5699,5700,5700,5700},{1,1,1,1},4}
R{3042,0,{{0,69},{1,21}},4098,{651,651,713,713,713,820},{18259,18259,18259,18259},{33,66,99,99},3}
R{3044,0,{{0,69}},4099,{705,1251,1254},{18159,18159,18159,18159},{33,66,99,99},1}
R{3045,0,{{0,69}},4098,{711,719,822,829},{17157,17189,17189,17189},{1,1,1,1},0}
R{13045,0,{{0,24},{1,69}},4096,{652,654,718,2764},{18505,18505,18505,18505},{1,1,1,1},4}
R{13046,0,{{0,4},{1,69},{4,53}},4096,{648,651,654,657,715,818,853,2764},{18452,18452,18452,18452},{1,1,1,1},4}
R{13047,0,{{1,69},{3,38}},4099,{658,664,664,682,682,682,828,829},{12555,13735,13735,13735},{1,1,1,1},0}
R{13048,0,{{1,69},{3,34}},4096,{648,662,662,816,829},{12459,13865,13865,13865},{1,1,1,1},1}
R{13049,0,{{1,69}},4099,{682,12686},{14029,14030,14030,14030},{1,1,1,1},1}
R{23046,0,{{1,33},{2,69},{5,50}},4096,{652,744,1622,1766},{17701,17702,17702,17702},{1,1,1,1},2}
R{23047,2002,{{2,69},{6,12}},4096,{667,1109,1886,13683,18233},{2261,2261,2261,2261},{12,12,12,12},3}
R{23048,0,{{2,69}},4096,{1858},{1859,1859,1859,1859},{1,1,1,1},2}
R{23049,0,{{2,69}},4096,{737,737,737,2765},{2766,2766,2766,2766},{1,1,1,1},4}
R{23051,0,{{2,69}},4096,{745,914,16512},{16514,16618,16618,16618},{1,1,1,1},0}
R{33042,0,{{3,69}},4099,{817,817,817,817,817,821},{1997,1997,1997,1997},{1,1,1,1},2}
R{33043,0,{{3,69},{4,37}},4099,{820,826,827,827,850,851},{14374,14375,14375,14375},{1,1,1,1},0}
R{33044,0,{{2,53},{3,69}},4099,{746,816},{2476,2476,2476,2476},{2,4,6,8},3}
R{33045,0,{{3,69}},4099,{829,932},{12503,13851,13851,13851},{1,1,1,1},0}
R{33046,2010,{{2,53},{3,69}},4099,{746,746,746,816,816,816,2128},{2476,2476,2476,2476},{6,12,12,12},3}
R{33047,0,{{3,69}},4099,{822,828,828,829,829,2827},{11341,11349,11349,11349},{1,1,1,1},4}
R{43030,0,{{4,69}},4099,{850,854,854},{13699,13739,13739,13739},{1,1,1,1},0}
R{43031,0,{{1,34},{4,69}},4099,{664,848,851,855,862,12553},{13740,13741,13741,13741},{1,1,1,1},0}
R{43032,0,{{4,69}},4099,{2152,12980},{15738,15739,15739,15739},{1,1,1,1},3}
R{43033,0,{{4,69}},4098,{790,1629},{2737,2737,2737,2737},{1,1,1,1},4}
R{53024,0,{{4,33},{5,69}},4099,{851,851,896,896,901},{12579,13734,13734,13734},{1,1,1,1},0}
R{53025,0,{{5,69}},4098,{895,895},{2002,2002,2002,2002},{1,1,1,1},2}
R{63052,0,{{6,69}},4101,{622,622,922,922,922,922,923,4509},{4132,4133,4134,4135},{1,1,1,1},0}
R{63053,0,{{6,69}},4101,{622,636,638,918,919,951,4370,4509},{4155,4155,4155,4155},{2,4,6,8},0}
R{63054,0,{{6,69}},4096,{932,932,932,932,932,933,933},{17382,17382,17382,17382},{1,1,1,1},0}
R{63055,2036,{{6,69}},4096,{622,622,923,2335,4509},{5358,5358,5358,5358},{1,2,3,4},3}
R{63056,2036,{{6,69}},4096,{622,622,922,922,922,922,923,4509},{5358,5358,5358,5358},{1,2,3,4},2}
R{63057,0,{{6,69}},4101,{622,622,923,2335,4509},{4132,4133,4134,4135},{1,1,1,1},3}
R{73052,0,{{7,69}},4103,{610,898,924,936,4387,4509,5208,5209},{5210,5210,5210,5210},{1,1,1,1},2}
R{73053,2042,{{7,69}},4096,{610,615,627,4365,4365,4378,4509,4570},{5542,5543,5543,5543},{1,1,1,1},2}
R{73054,0,{{7,69}},4096,{612,4366,4372,4390,4408,4425,4460},{4506,4348,4348,4348},{1,1,1,1},0}
R{3046,0,{{0,70},{1,32},{5,19}},4098,{654,717,719,893,932},{17220,17227,17227,17227},{1,1,1,1},0}
R{3047,0,{{0,70},{1,8}},4099,{662,725,725},{12359,12370,12370,12370},{1,1,1,1},2}
R{3048,0,{{0,70},{5,45}},4098,{720,830,2513,2747,2762},{18736,18736,18736,18736},{1,1,1,1},4}
R{3049,0,{{0,70}},4102,{489},{17386,17386,17386,17386},{1,1,1,1},0}
R{13050,0,{{0,25},{1,70}},4096,{654,677,724},{18014,18016,18016,18016},{1,1,1,1},2}
R{13051,0,{{1,70}},4096,{652,664,664,711},{12302,12347,12347,12347},{1,1,1,1},0}
R{13052,0,{{1,70}},4096,{654,2538,2764},{17762,17762,17762,17762},{1,1,1,1},4}
R{13053,0,{{1,70}},4096,{654,852},{16915,16916,16916,16916},{1,1,1,1},0}
R{13054,0,{{1,70}},4099,{659,664,16596},{18370,18371,18371,18371},{1,1,1,1},1}
R{23052,0,{{2,70}},4099,{802,13372},{13350,14711,14711,14711},{1,1,1,1},0}
R{23053,0,{{2,70}},4096,{746,746},{13447,13498,13498,13498},{1,1,1,1},0}
R{23054,0,{{2,70}},4099,{810,13372},{13346,14707,14707,14707},{1,1,1,1},0}
R{23055,0,{{2,70}},4099,{797,13372},{13349,14710,14710,14710},{1,1,1,1},0}
R{23056,0,{{2,70}},4099,{805,13372},{13345,14706,14706,14706},{1,1,1,1},0}
R{23057,0,{{2,70}},4099,{803,13372},{13344,14705,14705,14705},{1,1,1,1},0}
R{23059,0,{{2,70}},4099,{791,13372},{13347,14708,14708,14708},{1,1,1,1},0}
R{23061,0,{{2,70}},4096,{745,745,745},{13983,13984,13984,13984},{1,1,1,1},0}
R{23062,0,{{2,70}},4098,{648,746},{1962,1962,1962,1962},{6,8,10,12},2}
R{23063,0,{{2,70}},4096,{2766},{2767,2767,2767,2767},{1,1,1,1},4}
R{23064,0,{{2,70}},4099,{801,13372},{13348,14709,14709,14709},{1,1,1,1},0}
R{23065,0,{{2,70}},4099,{784,13372},{13343,14704,14704,14704},{1,1,1,1},0}
R{33048,0,{{3,70}},4099,{822,825,828},{2501,2501,2501,2501},{1,1,1,1},3}
R{33049,0,{{3,70}},4099,{823,823,823},{13206,13233,13233,13233},{1,1,1,1},0}
R{33050,0,{{3,70}},4099,{822,825,829},{2502,2502,2502,2502},{1,1,1,1},3}
R{33051,0,{{3,70}},4099,{823,823,828,828,829,836,836,836},{13748,13749,13749,13749},{1,1,1,1},0}
R{33052,0,{{3,70}},4099,{822,828,12478},{13905,13906,13906,13906},{1,1,1,1},1}
R{43034,0,{{4,70}},4103,{695,860,4509},{862,862,862,862},{1,1,1,1},0}
R{43035,0,{{4,70}},4103,{635,860,4509},{862,862,862,862},{1,1,1,1},0}
R{43036,0,{{4,70}},4097,{820,860},{13591,13604,13604,13604},{1,1,1,1},0}
R{43037,0,{{3,32},{4,70},{6,46}},4099,{837,851,855,918,924,929,12603,13699},{13754,13755,13755,13755},{1,1,1,1},0}
R{43501,2018,{{4,70}},4103,{635,635,635,860,860,860,2129,4509},{862,862,862,862},{3,3,3,3},2}
R{53026,0,{{5,70}},4099,{927,937,1118,1121,1864,1864},{1825,1825,1825,1825},{1,1,1,1},2}
R{53028,0,{{5,70}},4098,{864,902},{13464,13545,13545,13545},{1,1,1,1},0}
R{63058,0,{{6,70}},4101,{5307,16479},{18013,18013,18013,18013},{1,1,1,1},2}
R{63059,0,{{6,70}},4096,{855,931,931,931},{16568,16612,16612,16612},{1,1,1,1},0}
R{63061,0,{{6,70}},4101,{937,4158,16468},{16502,16762,16762,16762},{1,1,1,1},0}
R{63063,0,{{4,10},{6,70}},4097,{850,933,936,4154,4509},{4216,4216,4216,4216},{33,66,99,99},1}
R{73056,0,{{7,70}},4096,{610,619,628,936,4359,4387,4390,4509},{4433,4589,4589,4589},{1,1,1,1},1}
R{73058,0,{{7,70}},4096,{627,635,638,4378,4509},{4494,4524,4524,4524},{1,1,1,1},0}
R{73060,2040,{{7,70}},4099,{620,1652,4474,4509,5164},{5148,5162,5162,5162},{6,6,8,10},2}
R{3501,0,{{0,71}},4099,{719,719,927},{17357,17833,17848,17848},{1,1,1,1},0}
R{3502,0,{{0,71}},4099,{662,716,716,716},{95,95,95,95},{1,1,1,1},1}
R{13501,0,{{1,71}},4096,{653,654,659},{126,126,126,126},{1,1,1,1},3}
R{13502,0,{{0,44},{1,71},{4,30}},4096,{653,653,653,653,653,653,717,853},{16595,16939,16939,16939},{1,1,1,1},1}
R{13503,0,{{1,71},{2,38},{6,56}},4096,{652,652,653,802,931},{16526,17635,17635,17635},{1,1,1,1},1}
R{23503,0,{{2,71},{6,51}},4096,{745,851,914,931,931},{12802,14212,14212,14212},{1,1,1,1},0}
R{23505,0,{{2,71}},4096,{648,745,789},{12477,12483,12483,12483},{1,1,1,1},0}
R{23506,0,{{2,71}},4099,{2840,13447},{15849,15855,15855,15855},{1,1,1,1},4}
R{33501,0,{{1,46},{3,71}},4098,{664,680,829,829},{12460,13844,13844,13844},{1,1,1,1},0}
R{33502,0,{{2,19},{3,71}},4099,{795,795,823,828,829},{12732,13954,13954,13954},{1,1,1,1},0}
R{33503,0,{{2,19},{3,71}},4099,{795,795,823,828,2340},{14955,14956,14956,14956},{1,1,1,1},3}
R{33504,0,{{3,71},{6,7}},4101,{314,823,2709},{387,387,387,387},{1,1,1,1},4}
R{33505,0,{{3,71},{6,7}},4101,{316,823,2707},{383,383,383,383},{1,1,1,1},4}
R{33506,0,{{3,71},{6,7}},4101,{316,823,2708},{386,386,386,386},{1,1,1,1},4}
R{33507,0,{{3,71},{6,7}},4101,{316,823,2709},{389,389,389,389},{1,1,1,1},4}
R{33508,0,{{3,71},{6,7}},4101,{315,823,2706},{379,379,379,379},{1,1,1,1},4}
R{33509,0,{{3,71},{6,7}},4101,{316,823,2706},{380,380,380,380},{1,1,1,1},4}
R{33510,0,{{3,71},{6,7}},4101,{315,823,2708},{385,385,385,385},{1,1,1,1},4}
R{33511,0,{{3,71},{6,7}},4101,{315,823,2709},{388,388,388,388},{1,1,1,1},4}
R{33512,0,{{3,71},{6,7}},4101,{314,823,2706},{378,378,378,378},{1,1,1,1},4}
R{33513,0,{{3,71},{6,7}},4101,{314,823,2707},{381,381,381,381},{1,1,1,1},4}
R{33514,0,{{3,71},{6,7}},4101,{314,823,2708},{384,384,384,384},{1,1,1,1},4}
R{33515,0,{{3,71},{6,7}},4101,{315,823,2707},{382,382,382,382},{1,1,1,1},4}
R{43502,0,{{3,45},{4,71}},4099,{823,829,853,855,855},{12988,14081,14081,14081},{1,1,1,1},0}
R{43503,0,{{4,71}},4103,{695,863,4509},{506,506,506,506},{1,1,1,1},1}
R{43504,0,{{3,45},{4,71}},4099,{823,853,855,855,2340},{15706,15707,15707,15707},{1,1,1,1},3}
R{43505,0,{{4,71}},4103,{635,863,4509},{506,506,506,506},{1,1,1,1},0}
R{43506,0,{{4,71}},4099,{1978,12311},{15071,15071,15071,15071},{1,1,1,1},2}
R{43507,2018,{{4,71}},4103,{635,635,635,863,863,863,2129,4509},{506,506,506,506},{3,3,3,3},2}
R{43508,0,{{4,71}},4103,{635,2512,4509},{2530,2530,2530,2530},{1,1,1,1},4}
R{43509,2018,{{4,71}},4103,{635,635,635,2129,2512,2512,2512,4509},{2530,2530,2530,2530},{3,3,3,3},4}
R{43510,0,{{4,71}},4103,{695,2512,4509},{2530,2530,2530,2530},{1,1,1,1},4}
R{43511,0,{{4,71}},4099,{680,855,855},{13198,13232,13232,13232},{1,1,1,1},0}
R{53501,0,{{2,52},{5,71}},4096,{650,792,802,893,925},{16525,17634,17634,17634},{1,1,1,1},1}
R{53502,0,{{5,71}},4099,{881,893,913,922,4106},{18237,18237,18237,18237},{66,99,99,99},1}
R{53503,2024,{{5,71}},4098,{887,1645,1646,1647},{1715,1715,1715,1715},{1,1,1,1},2}
R{63501,0,{{1,13},{6,71}},4096,{648,649,947,1241},{18160,18160,18160,18160},{33,99,99,99},1}
R{63502,0,{{6,71}},4102,{4154,17045},{17080,17114,17114,17114},{1,1,1,1},0}
R{63503,2035,{{6,71}},4102,{933,933,933,933,2131,2338,2338},{5362,5362,5362,5362},{12,12,12,12},3}
R{63504,0,{{6,71}},4096,{931,931,1888},{2290,2290,2290,2290},{1,2,3,4},3}
R{63505,0,{{6,71}},4102,{933,933,2338},{5362,5362,5362,5362},{6,8,10,12},3}
R{73501,2043,{{7,71}},4096,{2110,4373,4400,4450,4509,5233,5234,5236},{5544,5545,5546,5546},{1,1,1,1},2}
R{73502,2041,{{7,71}},4096,{614,633,936,1776,5123,5194,5448,5473},{5719,5719,5720,5720},{2,4,2,4},4}
R{73503,0,{{7,71}},4096,{625,930,939,939,939,1111,4382,4509},{4453,4340,4340,4340},{1,1,1,1},1}
R{73504,0,{{7,71}},4096,{617,898,936,4375,4389,4402,4504,4509},{4418,4337,4337,4337},{1,1,1,1},1}
R{73505,0,{{7,71}},4096,{610,633,4298,4570},{5759,5759,5765,5765},{6,8,6,8},4}
R{73506,0,{{7,71}},4096,{610,628,4352,4363,4370,4570,5703},{5777,5777,5778,5778},{2,4,2,4},4}
R{3505,1986,{{0,72}},4098,{703,703,703,1657},{720,720,720,720},{3,6,9,12},2}
R{3506,0,{{0,72}},4098,{703},{720,720,720,720},{1,2,3,4},0}
R{3507,0,{{0,72}},4102,{1832},{17014,17014,17014,17014},{1,1,1,1},2}
R{3508,0,{{0,72}},4099,{721,721,721,917,917,917},{104,104,104,104},{1,1,1,1},1}
R{3510,1984,{{0,72}},4098,{703,1642,1646,1647},{1815,1815,1815,1815},{1,2,3,4},2}
R{13504,0,{{1,72},{4,38}},4099,{664,855,855},{12452,13863,13863,13863},{1,1,1,1},1}
R{13505,0,{{1,72},{2,15}},4096,{652,654,797},{16759,16760,16760,16760},{1,1,1,1},0}
R{13506,0,{{0,41},{1,72},{2,49}},4096,{653,653,719,745,745,795,798,2152},{17660,17663,17663,17663},{1,1,1,1},3}
R{23509,0,{{0,40},{2,72}},4099,{728,728,2340,2418,2419,2419},{125,125,125,125},{1,1,1,1},3}
R{23510,0,{{2,72},{6,54}},4096,{648,745,850,914,931,931},{12418,13848,13848,13848},{1,1,1,1},0}
R{23511,0,{{2,72}},4096,{745,745,914,16568},{16569,17641,17641,17641},{1,1,1,1},0}
R{33516,2011,{{3,72}},4098,{845,845,845,845,845,845,2145},{1254,1254,1254,1254},{18,24,30,36},2}
R{33517,0,{{3,72}},4099,{816,828,828,834,834},{12724,13997,13997,13997},{1,1,1,1},0}
R{33518,0,{{3,72}},4099,{822,828,12862},{14277,14278,14278,14278},{1,1,1,1},1}
R{33519,0,{{3,72}},4098,{845,845},{1254,1254,1254,1254},{6,8,10,12},0}
R{33520,0,{{3,72}},4099,{822,828,12734},{14049,14050,14050,14050},{1,1,1,1},1}
R{43512,0,{{4,72}},4099,{506,16385},{16389,17473,17473,17473},{1,1,1,1},1}
R{43513,0,{{4,72}},4103,{695,2121,4509},{2122,2122,2122,2122},{1,1,1,1},2}
R{43514,0,{{4,72}},4103,{635,2121,4509},{2122,2122,2122,2122},{1,1,1,1},2}
R{53504,0,{{4,5},{5,72}},4099,{821,887,887,12824},{12819,14230,14230,14230},{1,1,1,1},1}
R{53505,0,{{4,46},{5,72}},4099,{506,826,887},{12878,14235,14235,14235},{1,1,1,1},1}
R{53506,0,{{0,51},{2,31},{5,72}},4098,{650,652,2521,2521,2533},{18757,18758,18758,18758},{1,1,1,1},4}
R{63507,0,{{6,72}},4102,{1833},{17015,17015,17015,17015},{1,1,1,1},2}
R{63508,0,{{6,72}},4101,{937,4158,16413},{16418,16425,16425,16425},{1,1,1,1},0}
R{63509,0,{{6,72}},4100,{4448,4448},{945,945,945,945},{1,2,3,4},0}
R{63510,0,{{6,72}},4100,{4478},{945,945,945,945},{2,4,6,8},0}
R{63511,2037,{{2,42},{6,72}},4096,{663,1886,2316,2316,18236},{2411,2411,2411,2411},{12,12,12,12},3}
R{63512,0,{{1,19},{6,72}},4096,{947,1635},{19228,19228,19228,19228},{33,99,99,99},4}
R{73507,0,{{7,72}},4096,{614,617,936,4389,4390,4435,4450,4509},{4547,4547,4547,4547},{1,1,1,1},1}
R{73508,2040,{{7,72}},4099,{620,1652,4509,5164,5454},{5176,5176,5177,5177},{4,6,2,4},3}
R{73509,2040,{{7,72}},4099,{620,1652,4461,4509,5164},{5176,5176,5177,5177},{4,6,2,4},2}
R{73510,0,{{7,72}},4101,{4352,4352,4370,4378},{4301,4301,4301,4301},{1,1,1,1},1}
R{3509,0,{{0,73}},4102,{482},{17383,17383,17383,17383},{1,1,1,1},0}
R{3512,0,{{0,73},{1,26}},4099,{662,662,718,718,718},{59,59,59,59},{1,1,1,1},1}
R{3513,0,{{0,73}},4099,{717,17129},{17539,17540,17540,17540},{1,1,1,1},1}
R{3514,0,{{0,73}},4099,{715,1222,1962},{17334,17334,17334,17334},{33,66,99,99},2}
R{13508,0,{{1,73},{4,41}},4099,{664,855},{12708,13994,13994,13994},{1,1,1,1},1}
R{13509,0,{{0,8},{1,73}},4096,{654,707},{16652,16682,16682,16682},{1,1,1,1},0}
R{13510,0,{{1,73}},4096,{652,16902},{17778,17779,17779,17779},{1,1,1,1},1}
R{23512,0,{{1,31},{2,73},{6,45}},4096,{659,913,1859,1860},{1823,1823,1823,1823},{1,1,1,1},2}
R{23513,0,{{1,53},{2,73}},4098,{651,657,745,914},{17285,17279,17279,17279},{1,1,1,1},0}
R{33521,0,{{3,73}},4099,{1966,13206},{15460,15460,15460,15460},{1,1,1,1},2}
R{33522,0,{{3,73}},4099,{1968,13206},{15461,15461,15461,15461},{1,1,1,1},2}
R{33523,0,{{3,73}},4099,{1967,13206},{15459,15459,15459,15459},{1,1,1,1},2}
R{33524,0,{{3,73}},4098,{663,819,829,829,829},{12972,14082,14082,14082},{1,1,1,1},0}
R{33525,0,{{3,73}},4099,{823,823,829,829,829},{12868,14240,14240,14240},{1,1,1,1},0}
R{33526,0,{{3,73}},4099,{822,828,12606},{14362,14363,14363,14363},{1,1,1,1},1}
R{43515,0,{{4,73}},4103,{695,876,4509},{877,877,877,877},{1,1,1,1},2}
R{43516,0,{{3,41},{4,73}},4099,{823,828,855,855},{12852,14237,14237,14237},{1,1,1,1},0}
R{43517,0,{{4,73}},4103,{635,876,4509},{877,877,877,877},{1,1,1,1},2}
R{43518,2018,{{4,73}},4103,{635,635,635,876,876,876,2129,4509},{877,877,877,877},{3,3,3,3},2}
R{53507,2024,{{5,73}},4098,{866,1644,1644,1647},{2358,2358,2358,2358},{1,1,1,1},3}
R{53508,0,{{5,73}},4098,{719,902},{17601,17602,17602,17602},{1,1,1,1},0}
R{53510,2024,{{5,73}},4098,{866,1643,1646,1647},{1976,1976,1976,1976},{1,1,1,1},2}
R{53511,0,{{5,73}},4099,{902,16694},{17501,17502,17502,17502},{1,1,1,1},1}
R{63514,0,{{6,73}},4100,{1108,2175,2175,2175},{2362,2362,2362,2362},{2,4,6,8},3}
R{63515,0,{{1,45},{6,73}},4096,{654,931,931,931},{16560,17639,17639,17639},{1,1,1,1},0}
R{63516,0,{{6,73}},4103,{2013,2361,17724},{17729,17730,17730,17730},{1,1,1,1},3}
R{63517,0,{{0,26},{3,41},{6,73}},4099,{829,928,947,947,1134,1239},{4186,4186,4186,4186},{33,66,99,99},1}
R{63518,0,{{6,73}},4103,{2014,2361,17724},{17731,17732,17732,17732},{1,1,1,1},3}
R{73511,0,{{7,73}},4101,{930,1979,2013,2014,2015},{17889,17890,17890,17890},{4,2,4,6},2}
R{73512,0,{{7,73}},4096,{610,615,626,633,936,4379},{4583,4347,4347,4347},{1,1,1,1},1}
R{73513,0,{{7,73}},4103,{936,2464,5703,5703},{5684,5684,5684,5684},{4,6,8,10},4}
R{3516,0,{{0,74},{1,42},{2,5}},4096,{650,654,654,715},{18093,18094,18094,18094},{1,1,1,1},2}
R{3518,0,{{0,74}},4098,{718,822},{17014,17014,17014,17014},{1,1,1,1},2}
R{3520,0,{{0,74},{1,19}},4099,{662,716,717},{12295,12352,12352,12352},{1,1,1,1},0}
R{13511,0,{{1,74}},4096,{640,640,641,645},{1989,1989,1989,1989},{1,1,1,1},2}
R{13512,0,{{1,74},{4,42}},4099,{664,826,855},{12839,14234,14234,14234},{1,1,1,1},1}
R{13513,0,{{0,11},{1,74},{4,40}},4096,{648,654,657,707,818,853},{16903,16923,16923,16923},{1,1,1,1},1}
R{23514,2002,{{1,44},{2,74}},4096,{652,927,1520,2311,17044,17044,18236},{2412,2412,2412,2412},{12,12,12,12},3}
R{23515,0,{{2,74},{6,54}},4096,{745,851,851,914,931,931,931},{12930,14087,14087,14087},{1,1,1,1},0}
R{33527,0,{{3,74}},4099,{823,823,829,829,834},{12740,14000,14000,14000},{1,1,1,1},0}
R{33528,0,{{3,74},{4,9}},4099,{879,1699,1700,2340,2340},{15618,15619,15619,15619},{1,1,1,1},3}
R{33532,0,{{3,74},{4,20}},4099,{816,829,829,850,850},{13579,13620,13620,13620},{1,1,1,1},0}
R{33533,0,{{3,74}},4099,{820,1281,1281},{13651,13652,13652,13652},{1,1,1,1},1}
R{39961,0,{{1,31},{3,22},{4,74}},4099,{662,793,793,819,820,1163,1163,1865},{15200,15200,15200,15200},{1,1,1,1},2}
R{43519,0,{{4,74}},4099,{855,855,12827},{12830,14232,14232,14232},{1,1,1,1},0}
R{43520,0,{{4,74}},4099,{876,1869,2296},{16213,16214,16214,16214},{1,1,1,1},3}
R{53512,0,{{5,74}},4098,{760,1311},{2743,2743,2743,2743},{6,8,10,12},4}
R{53513,0,{{5,74}},4098,{760,1312},{2744,2744,2744,2744},{6,8,10,12},4}
R{53515,0,{{4,48},{5,74}},4099,{506,866,887},{12709,13995,13995,13995},{1,1,1,1},1}
R{53516,0,{{5,74}},4099,{821,887,887,12696},{12691,13990,13990,13990},{1,1,1,1},1}
R{63522,0,{{6,74}},4101,{937,4158,16457},{16507,16510,16510,16510},{1,1,1,1},0}
R{63523,0,{{6,74}},4096,{1308,4149},{1226,1226,1226,1226},{9,12,12,12},1}
R{63526,0,{{6,74}},4102,{5306,17080},{18392,18392,18392,18392},{1,1,1,1},2}
R{63527,2034,{{6,74}},4102,{2230,2233,17080},{18853,18853,18853,18853},{1,1,1,1},3}
R{73514,0,{{7,74}},4096,{610,619,625,633,4483,4483,4570,5165},{5145,5159,5159,5159},{1,1,1,1},2}
R{73515,0,{{7,74}},4096,{614,615,620,626,633,4375,4448,4509},{4434,4330,4330,4330},{1,1,1,1},1}
R{73516,0,{{7,74}},4096,{610,626,936,4366,4378,5755},{5760,5761,5761,5761},{1,1,1,1},4}
R{73517,0,{{7,74}},4096,{610,619,625,633,4313,4570,5165},{5145,5159,5159,5159},{1,1,1,1},2}
R{3522,0,{{0,75}},4099,{719,17128},{17541,17542,17542,17542},{1,1,1,1},1}
R{3523,0,{{0,75},{1,41}},4099,{664,717,717,718,718},{30,30,30,30},{1,1,1,1},1}
R{3524,0,{{0,75}},4098,{719,1302},{17551,17552,17552,17552},{1,1,1,1},1}
R{3525,0,{{0,75}},4098,{719,1306},{17559,17560,17560,17560},{1,1,1,1},1}
R{3526,0,{{0,75}},4098,{719,1299},{17545,17546,17546,17546},{1,1,1,1},1}
R{3527,0,{{0,75}},4098,{719,1301},{17549,17550,17550,17550},{1,1,1,1},1}
R{3528,0,{{0,75}},4098,{719,1300},{17547,17548,17548,17548},{1,1,1,1},1}
R{3529,0,{{0,75}},4098,{719,1303},{17553,17554,17554,17554},{1,1,1,1},0}
R{3530,0,{{0,75}},4098,{719,1305},{17557,17558,17558,17558},{1,1,1,1},1}
R{3531,0,{{0,75}},4098,{719,1304},{17555,17556,17556,17556},{1,1,1,1},1}
R{13514,0,{{0,24},{1,75}},4096,{652,652,654,718},{18207,18208,18208,18208},{1,1,1,1},1}
R{13515,0,{{1,75}},4096,{1989},{1990,1990,1990,1990},{1,1,1,1},2}
R{13517,0,{{1,75},{4,42}},4099,{664,664,855,855},{12964,14110,14110,14110},{1,1,1,1},1}
R{23517,0,{{2,75}},4099,{791,13445},{13488,13541,13541,13541},{1,1,1,1},0}
R{23518,0,{{2,75}},4099,{810,13445},{13487,13540,13540,13540},{1,1,1,1},0}
R{23519,0,{{2,75}},4099,{805,13445},{13486,13539,13539,13539},{1,1,1,1},0}
R{23520,0,{{2,75}},4099,{801,13445},{13489,13542,13542,13542},{1,1,1,1},0}
R{23521,0,{{2,75}},4099,{784,13445},{13484,13537,13537,13537},{1,1,1,1},0}
R{23522,0,{{2,75}},4096,{745,823,16960},{16962,16979,16979,16979},{1,1,1,1},0}
R{23523,0,{{2,75}},4099,{803,13445},{13485,13538,13538,13538},{1,1,1,1},0}
R{23524,0,{{2,75}},4099,{802,13445},{13491,13544,13544,13544},{1,1,1,1},0}
R{23526,0,{{2,75}},4099,{797,13445},{13490,13543,13543,13543},{1,1,1,1},0}
R{33534,0,{{1,30},{3,75}},4099,{663,663,680,819,829,829},{12716,13955,13955,13955},{1,1,1,1},0}
R{33536,0,{{3,75}},4096,{832,832,832,1163,2011,2011,2011,4509},{2010,2010,2010,2010},{1,1,1,1},2}
R{33541,0,{{3,75}},4099,{2340,12724},{14993,14994,14994,14994},{1,1,1,1},0}
R{33560,0,{{3,75},{4,22},{5,55}},4099,{793,793,820,841,841,854,1622,1867},{15202,15202,15202,15202},{1,1,1,1},2}
R{43521,0,{{2,28},{4,75}},4099,{663,855,12955},{12958,14108,14108,14108},{1,1,1,1},0}
R{43523,0,{{1,38},{3,26},{4,75}},4099,{666,826,849,850,1109,1109,1651,1868},{15203,15203,15203,15203},{1,1,1,1},2}
R{43524,0,{{4,75}},4097,{820,861},{13589,13602,13602,13602},{1,1,1,1},0}
R{43525,0,{{4,75}},4097,{820,2518},{16231,16232,16232,16232},{1,1,1,1},4}
R{53514,0,{{4,35},{5,75}},4099,{826,887,1277},{14288,14289,14289,14289},{1,1,1,1},1}
R{53518,0,{{5,75}},4098,{2506,2551},{15996,15997,15997,15997},{1,1,1,1},4}
R{53520,0,{{1,53},{5,75}},4096,{654,654,902},{17262,17263,17263,17263},{1,1,1,1},1}
R{63528,0,{{6,75}},4101,{937,4158,16476},{16505,17604,17604,17604},{1,1,1,1},0}
R{63529,2032,{{6,75}},4099,{914,936,1108,1609,1609,1609,1609},{1644,1644,1644,1644},{10,20,30,40},2}
R{63530,2032,{{6,75}},4098,{914,936,1108,1608,1608,1608,1608},{1643,1643,1643,1643},{10,20,30,40},2}
R{63531,2032,{{6,75}},4100,{914,936,1108,1610,1610,1610,1610},{1645,1645,1645,1645},{10,20,30,40},2}
R{63532,2032,{{6,75}},4097,{914,936,1108,1607,1607,1607,1607},{1642,1642,1642,1642},{10,20,30,40},2}
R{63533,2032,{{6,75}},4096,{914,936,1108,1606,1606,1606,1606},{1641,1641,1641,1641},{10,20,30,40},2}
R{63534,2032,{{6,75}},4101,{914,936,1108,1611,1611,1611,1611},{1646,1646,1646,1646},{10,20,30,40},2}
R{63537,2032,{{6,75}},4103,{914,936,1108,1613,1613,1613,1613},{1648,1648,1648,1648},{10,20,30,40},2}
R{63538,0,{{2,31},{6,75}},4096,{947,2536},{19201,19201,19201,19201},{33,99,99,99},4}
R{63539,2032,{{6,75}},4102,{914,936,1108,1612,1612,1612,1612},{1647,1647,1647,1647},{10,20,30,40},2}
R{73518,2042,{{7,75}},4096,{627,2503,4273,4362},{5781,5781,5781,5781},{2,4,6,8},4}
R{73519,0,{{7,75}},4098,{534,618,2203,2343,4366,4386,5456,5607},{2207,2346,2346,2346},{1,1,1,1},3}
R{73520,0,{{7,75}},4096,{615,616,626,936,4359,4387,4389,4450},{4411,4322,4322,4322},{4,4,4,4},1}
R{73521,0,{{7,75}},4098,{534,618,2203,2343,4366,4386,4484,5607},{2207,2346,2346,2346},{1,1,1,1},0}
R{73523,2042,{{7,75}},4096,{610,627,633,4273,4378,4570,5568,5575},{5627,5628,5628,5628},{1,1,1,1},3}
R{73525,0,{{7,75}},4096,{614,615,626,633,936,4388,4388,5575},{5582,5583,5583,5583},{1,1,1,1},3}
R{3532,0,{{0,76},{6,54}},4099,{704,710,927,927,932,937,4109},{18233,18233,18233,18233},{66,99,99,99},1}
R{3533,0,{{0,76},{1,51}},4096,{654,654,715,715},{16848,16878,16878,16878},{1,1,1,1},0}
R{3534,0,{{0,76},{4,60}},4098,{722,1629},{143,143,143,143},{1,1,1,1},3}
R{13518,0,{{0,47},{1,76},{2,51}},4096,{650,654,654,719,745},{18226,18227,18227,18227},{1,1,1,1},2}
R{13519,0,{{1,76}},4099,{659,664,17778},{17784,17785,17785,17785},{1,1,1,1},1}
R{13521,0,{{0,4},{1,76},{4,7}},4096,{648,653,653,653,657,715,818,852},{16967,16989,16989,16989},{1,1,1,1},1}
R{23527,0,{{2,76}},4096,{745,914,16419},{16421,17489,17489,17489},{1,1,1,1},0}
R{23528,0,{{2,76}},4096,{745,914,12806},{14263,14264,14264,14264},{1,1,1,1},1}
R{23529,0,{{2,76},{3,31},{4,48}},4099,{663,663,663,879,2152,2152,2289},{15687,15693,15693,15693},{1,1,1,1},3}
R{33542,0,{{3,76}},4099,{816,829,829,840,842},{12468,13866,13866,13866},{1,1,1,1},0}
R{33544,0,{{3,76}},4099,{816,816,821,821,822,822},{1991,1991,1991,1991},{1,1,1,1},2}
R{33546,0,{{3,76}},4099,{648,795,795,827,827,927,1196},{16124,16124,16124,16124},{1,1,1,1},3}
R{43526,0,{{1,41},{2,44},{4,76}},4096,{654,654,716,745,2122},{18750,18751,18751,18751},{1,1,1,1},3}
R{43527,0,{{4,76}},4099,{855,12990},{14157,14158,14158,14158},{1,1,1,1},1}
R{43528,0,{{4,76}},4099,{2152,12852},{15653,15654,15654,15654},{1,1,1,1},3}
R{43529,0,{{3,47},{4,76}},4099,{823,823,829,829,850},{12996,14115,14115,14115},{1,1,1,1},0}
R{43530,2018,{{4,76}},4103,{2129,2151,2151,2151,2156,2156,2156,4509},{2152,2152,2152,2152},{3,3,3,3},3}
R{43531,0,{{4,76}},4103,{2151,2156,4509},{2152,2152,2152,2152},{1,1,1,1},3}
R{53517,0,{{5,76}},4099,{821,887,887,12952},{12947,14106,14106,14106},{1,1,1,1},1}
R{53521,0,{{4,49},{5,76}},4099,{506,506,866,887},{12965,14111,14111,14111},{1,1,1,1},1}
R{63536,0,{{6,76}},4096,{719,931,1122},{16477,17603,17603,17603},{1,1,1,1},0}
R{63540,0,{{1,14},{6,76}},4098,{649,937,4158},{1245,1245,1245,1245},{6,8,10,12},1}
R{63541,0,{{6,76}},4096,{931,932,932,932,932,933,933},{17015,17015,17015,17015},{1,1,1,1},2}
R{63542,0,{{2,18},{6,76}},4101,{659,744,931,936,4108,4509},{18229,18229,18229,18229},{99,99,99,99},1}
R{73527,0,{{7,76}},4096,{618,623,1475,1590,4472,4509,4571},{4296,4296,4296,4296},{1,1,1,1},1}
R{73528,0,{{4,1},{7,76}},4099,{879,1656,4301,4301,4301,4301},{16225,16225,16225,16225},{1,1,1,1},3}
R{73529,0,{{7,76}},4096,{610,614,626,936,4358,4460,4509,4570},{4507,4349,4349,4349},{1,1,1,1},0}
R{73530,2041,{{7,76}},4096,{614,633,936,1590,1776,4387,5194,5450},{5623,5623,5624,5624},{2,4,2,4},3}
R{73531,2041,{{7,76}},4096,{614,633,936,1590,1776,4387,4480,5194},{5623,5623,5624,5624},{2,4,2,4},3}
R{3535,0,{{0,77}},4098,{717,816},{17383,17383,17383,17383},{1,1,1,1},0}
R{3536,0,{{0,77}},4098,{1671,18093},{18095,18095,18095,18095},{1,1,1,1},2}
R{3537,0,{{0,77}},4099,{718,718,718,718,718},{56,56,56,56},{1,1,1,1},1}
R{13524,0,{{1,77}},4096,{654,654,654,851},{16577,16828,16828,16828},{1,1,1,1},0}
R{13525,0,{{0,43},{1,77},{2,45}},4096,{652,654,711,730,745,914},{17222,18687,18687,18687},{1,1,1,1},3}
R{13527,0,{{1,77}},4096,{652,654,654},{17063,17435,17435,17435},{1,1,1,1},0}
R{23532,0,{{2,77}},4096,{745,745,745,745},{13125,13126,13126,13126},{1,1,1,1},0}
R{23533,0,{{2,77}},4096,{745,914,12422},{13893,13894,13894,13894},{1,1,1,1},1}
R{23534,0,{{2,77},{6,54}},4096,{745,914,931,931,12696,12696},{12674,13959,13959,13959},{1,1,1,1},0}
R{33545,0,{{1,37},{3,77}},4098,{652,937,1134,1134},{17309,17309,17309,17309},{8,12,16,20},1}
R{33549,0,{{3,77}},4099,{823,829,829,829,829,829},{12612,13777,13777,13777},{1,1,1,1},0}
R{33550,0,{{3,77}},4098,{821,830,830,830,877},{11374,11375,11375,11375},{1,1,1,1},4}
R{43532,0,{{1,25},{2,46},{4,77}},4096,{652,652,716,745,1768},{18353,18354,18354,18354},{1,1,1,1},2}
R{43533,0,{{4,77}},4099,{855,12699},{12702,13992,13992,13992},{1,1,1,1},0}
R{53522,0,{{5,77}},4098,{850,887,887},{12435,13859,13859,13859},{1,1,1,1},1}
R{53523,0,{{5,77}},4098,{792,793,887},{12508,13850,13850,13850},{1,1,1,1},1}
R{63544,0,{{6,77}},4101,{638,638,939,4449,4509},{4120,4121,4122,4123},{1,1,1,1},0}
R{63545,0,{{6,77}},4101,{1888,1890,1892,4154},{1895,1895,1895,1895},{1,1,1,1},2}
R{63546,0,{{6,77}},4098,{648,937,2290,4159},{2294,2294,2294,2294},{6,8,10,12},3}
R{63547,0,{{2,23},{6,77}},4096,{784,817,817,2475,2475},{355,355,355,355},{1,1,1,1},4}
R{73532,0,{{7,77}},4096,{619,626,633,936,4372,4387,4390,4509},{4439,4284,4284,4284},{1,1,1,1},1}
R{73533,0,{{7,77}},4096,{619,626,936,4378,4387,4389,4509,5457},{4601,4601,4601,4601},{1,1,1,1},1}
R{73534,0,{{7,77}},4096,{619,626,936,4378,4387,4389,4509,5454},{4440,4440,4440,4440},{1,1,1,1},1}
R{73535,0,{{7,77}},4096,{619,626,936,4378,4384,4387,4389,4509},{4601,4601,4601,4601},{1,1,1,1},0}
R{73536,2040,{{7,77}},4099,{620,1652,4509,5164,5450},{5150,5150,5153,5153},{4,6,1,2},3}
R{73537,0,{{7,77}},4096,{619,626,936,4378,4387,4389,4461,4509},{4440,4440,4440,4440},{1,1,1,1},0}
R{73538,2040,{{7,77}},4099,{620,1652,4480,4509,5164},{5150,5150,5153,5153},{4,6,1,2},2}
R{3538,0,{{0,78},{2,50},{3,56}},4099,{717,718,718,718,745,823,828,829},{6,6,6,6},{1,1,1,1},1}
R{3539,0,{{0,78}},4099,{1282,17220},{17242,17243,17243,17243},{1,1,1,1},0}
R{3540,0,{{0,78},{1,44}},4099,{654,711,711,711,725,725,2533,2533},{353,353,353,353},{1,1,1,1},4}
R{3541,0,{{0,78}},4099,{717,717,717,717,721,721,721,721},{357,357,357,357},{1,1,1,1},4}
R{13529,0,{{0,19},{1,78}},4096,{654,654,654,713,824},{16789,16790,16790,16790},{1,1,1,1},1}
R{13531,0,{{1,78},{4,43}},4099,{664,664,664,855,855},{12580,13765,13765,13765},{1,1,1,1},1}
R{13532,1993,{{1,78}},4096,{2230,2233,18207},{18493,18493,18493,18493},{1,1,1,1},3}
R{23535,0,{{2,78},{6,54}},4096,{745,851,851,914,931,931,931,931},{12546,13738,13738,13738},{1,1,1,1},0}
R{23536,0,{{2,78}},4099,{13315,18136},{14720,14721,14721,14721},{1,1,1,1},1}
R{23537,0,{{2,78}},4096,{745,914,12934},{14143,14144,14144,14144},{1,1,1,1},1}
R{23540,0,{{2,78}},4099,{13315,18140},{14727,14728,14728,14728},{1,1,1,1},1}
R{33552,0,{{2,48},{3,78}},4099,{752,823,828,828,828,828,834,834},{12596,12628,12628,12628},{1,1,1,1},0}
R{33553,2010,{{3,78}},4100,{838,838,838,838,838,838,2128},{821,821,821,821},{3,3,3,3},2}
R{33554,0,{{3,78},{6,41}},4099,{816,823,1882,1882,1882,2304},{2704,2704,2704,2704},{1,1,1,1},4}
R{33555,0,{{3,78}},4100,{838,838},{821,821,821,821},{1,1,1,1},0}
R{43536,0,{{1,41},{4,78}},4099,{664,850,855,855},{12446,13861,13861,13861},{1,1,1,1},0}
R{43537,0,{{4,78}},4099,{820,855,13589},{13641,13642,13642,13642},{1,1,1,1},1}
R{53524,2026,{{5,78}},4098,{880,880,880,2130,2147,2147,2147},{2293,2293,2293,2293},{18,24,30,36},3}
R{53525,0,{{5,78}},4099,{887,12452},{12453,13864,13864,13864},{1,1,1,1},1}
R{53526,0,{{5,78}},4098,{880,2147},{2293,2293,2293,2293},{6,8,10,12},3}
R{53527,0,{{5,78}},4099,{2833,12452},{11495,11498,11498,11498},{1,1,1,1},4}
R{53528,0,{{3,43},{4,33},{5,78}},4099,{793,793,820,855,869,1622,1829,1866},{15201,15201,15201,15201},{1,1,1,1},2}
R{63548,0,{{1,29},{6,78}},4096,{506,662,931,931},{16401,17482,17482,17482},{1,1,1,1},1}
R{63549,0,{{6,78}},4101,{914,945},{4159,4159,4159,4159},{1,1,1,1},0}
R{63550,2035,{{6,78}},4101,{914,914,914,945,945,945,2131},{4159,4159,4159,4159},{3,3,3,3},2}
R{63551,0,{{0,45},{6,78}},4099,{706,947,947,1134,1239,1241},{4218,4218,4218,4218},{33,66,99,99},1}
R{73539,0,{{7,78}},4096,{622,623,936,4579},{4581,4329,4329,4329},{1,1,1,1},0}
R{73540,2042,{{0,3},{7,78}},4096,{610,615,623,627,632,4378,4496,4570},{5550,5551,5551,5551},{1,1,1,1},2}
R{73541,0,{{7,78}},4096,{616,617,626,4357,4370,4388,4472,4505},{4539,4325,4325,4325},{4,4,4,4},1}
R{3542,0,{{0,79},{1,20}},4101,{662,1774,1817,17868},{98,98,98,98},{1,1,1,1},2}
R{3543,0,{{0,79}},4098,{1134,2535},{370,370,370,370},{1,1,1,1},4}
R{3544,0,{{0,79}},4098,{719,719},{17100,17525,17525,17525},{1,1,1,1},0}
R{13534,0,{{0,41},{1,79},{2,29}},4096,{650,652,654,711},{17250,17261,17261,17261},{1,1,1,1},0}
R{13535,0,{{1,79}},4098,{651,657},{1416,1416,1416,1416},{6,8,10,12},1}
R{23541,0,{{2,79}},4096,{653,655,744},{369,369,369,369},{1,1,1,1},4}
R{23543,0,{{2,79},{3,59}},4096,{730,823,1999,2288,2418,2418,2418,2418},{122,122,122,122},{1,1,1,1},3}
R{23544,0,{{0,31},{1,51},{2,79}},4096,{664,717,754,787,787},{16395,17480,17480,17480},{1,1,1,1},1}
R{33556,0,{{3,79}},4099,{816,821,821},{1996,1996,1996,1996},{1,1,1,1},2}
R{33557,0,{{3,79}},4099,{2340,12468},{16111,16112,16112,16112},{1,1,1,1},3}
R{33558,0,{{3,79}},4099,{819,826,826,829,850,850},{12844,12925,12925,12925},{1,1,1,1},0}
R{33565,0,{{0,18},{3,79}},4098,{713,1843,1844},{1824,1824,1824,1824},{1,1,1,1},2}
R{43539,0,{{4,79}},4099,{818,863},{13092,13132,13132,13132},{1,1,1,1},0}
R{43541,0,{{4,79}},4099,{2839,13700},{15055,15059,15059,15059},{1,1,1,1},4}
R{43542,0,{{4,79}},4099,{850,855,855},{12574,13763,13763,13763},{1,1,1,1},0}
R{43543,0,{{4,79}},4097,{2151,2287},{16211,16215,16215,16215},{1,1,1,1},3}
R{53529,0,{{5,79}},4096,{884,884,896,932},{16422,17490,17490,17490},{1,1,1,1},1}
R{53530,0,{{5,79}},4098,{850,887},{13108,13123,13123,13123},{1,1,1,1},0}
R{53532,0,{{0,50},{5,79}},4099,{820,1615,1615,1998,2533},{322,322,322,322},{1,1,1,1},4}
R{63552,0,{{6,79}},4101,{937,4158,16400},{16404,17483,17483,17483},{1,1,1,1},0}
R{63553,0,{{6,79}},4101,{622,622,953,1621,1621,5165},{5255,5255,5255,5255},{1,1,1,1},2}
R{63554,0,{{2,19},{3,47},{6,79}},4096,{633,650,744,829,1887,1997,2712},{429,429,429,429},{1,1,1,1},4}
R{63555,0,{{6,79}},4102,{1269,4154,4154,12378},{12379,12380,12380,12380},{1,1,1,1},0}
R{63556,0,{{2,19},{3,47},{6,79}},4096,{633,650,744,829,1887,1997,2706},{430,430,430,430},{1,1,1,1},4}
R{63557,0,{{2,19},{3,47},{6,79}},4096,{633,650,744,829,1887,1997,2708},{432,432,432,432},{1,1,1,1},4}
R{63558,0,{{2,19},{3,47},{6,79}},4096,{633,650,744,829,1887,1997,2709},{433,433,433,433},{1,1,1,1},4}
R{63559,0,{{2,19},{3,47},{6,79}},4096,{633,650,744,829,1887,1997,2707},{431,431,431,431},{1,1,1,1},4}
R{73543,0,{{7,79}},4096,{627,632,632,632,632,4370,4378,4509},{4498,4283,4283,4283},{1,1,1,1},1}
R{73544,0,{{7,79}},4096,{614,617,627,633,4357,4387,4389,4509},{4552,4552,4552,4552},{1,1,1,1},1}
R{73545,0,{{7,79}},4096,{622,623,936,5125},{4581,4329,4329,4329},{1,1,1,1},2}
R{3547,0,{{0,80},{6,36}},4102,{703,716,1886,1887,1895,4464,4464,4464},{120,120,120,120},{1,1,1,1},2}
R{3549,0,{{0,80},{2,11}},4099,{650,661,716,716,717,719},{12324,12354,12354,12354},{1,1,1,1},1}
R{3550,0,{{0,80},{6,36}},4102,{703,716,1886,1887,1895,5460,5460,5460},{223,223,223,223},{1,1,1,1},3}
R{13539,0,{{0,37},{1,80},{2,41}},4096,{652,652,654,654,719,744,790,1858},{18489,18490,18490,18490},{1,1,1,1},3}
R{13540,0,{{1,80},{2,37},{4,34}},4099,{664,667,667,667,744,850,851,851},{13812,13813,13813,13813},{1,1,1,1},1}
R{13542,0,{{1,80}},4096,{654,853,16545},{16546,17638,17638,17638},{1,1,1,1},1}
R{23545,0,{{2,80}},4099,{791,13520},{13488,14612,14612,14612},{1,1,1,1},0}
R{23546,0,{{2,80}},4099,{801,13520},{13489,14613,14613,14613},{1,1,1,1},0}
R{23547,0,{{2,80}},4096,{1674,13125},{13170,13170,13170,13170},{1,1,1,1},2}
R{23548,0,{{2,80}},4099,{810,13520},{13487,14611,14611,14611},{1,1,1,1},0}
R{23549,0,{{2,80}},4096,{745,914,12300},{12303,12353,12353,12353},{1,1,1,1},0}
R{23550,0,{{2,80}},4099,{784,13520},{13484,14608,14608,14608},{1,1,1,1},0}
R{23551,0,{{2,80}},4099,{802,13520},{13491,14615,14615,14615},{1,1,1,1},0}
R{23553,0,{{2,80}},4099,{797,13520},{13490,14614,14614,14614},{1,1,1,1},0}
R{23554,0,{{2,80}},4099,{803,13520},{13485,14609,14609,14609},{1,1,1,1},0}
R{23555,0,{{2,80}},4099,{805,13520},{13486,14610,14610,14610},{1,1,1,1},0}
R{33559,0,{{3,80}},4099,{821,821,822,822,823,823},{13207,13234,13234,13234},{1,1,1,1},0}
R{33561,0,{{3,80}},4099,{821,821,821},{830,830,830,830},{1,1,1,1},0}
R{33562,0,{{2,22},{3,80},{6,24}},4099,{746,823,823,829,834,834,1110,2829},{11345,11351,11351,11351},{1,1,1,1},4}
R{33563,0,{{3,80}},4099,{680,680,819,829,829,829},{12588,13733,13733,13733},{1,1,1,1},0}
R{43544,0,{{3,32},{4,80},{6,46}},4099,{837,851,855,918,924,1110,12603,13699},{13775,13776,13776,13776},{1,1,1,1},0}
R{43545,0,{{4,80}},4103,{635,1116,4509},{1117,1117,1117,1117},{1,1,1,1},1}
R{43546,0,{{4,80}},4103,{695,1116,4509},{1117,1117,1117,1117},{1,1,1,1},0}
R{43547,2018,{{4,80}},4103,{635,635,635,1116,1116,1116,2129,4509},{1117,1117,1117,1117},{3,3,3,3},2}
R{43548,0,{{1,34},{4,80}},4099,{664,848,855,862,2828,12553},{11344,11350,11350,11350},{1,1,1,1},4}
R{53534,0,{{3,26},{5,80}},4099,{823,889,2830,2830,12602},{11346,11352,11352,11352},{1,1,1,1},4}
R{53535,0,{{5,80}},4098,{1715,12508},{15211,15211,15211,15211},{1,1,1,1},2}
R{53536,0,{{4,50},{5,80}},4099,{506,506,887,887},{12581,13766,13766,13766},{1,1,1,1},1}
R{53537,0,{{5,80}},4099,{821,850,887,887,887,887,12568},{12563,13761,13761,13761},{1,1,1,1},1}
R{53538,0,{{5,80}},4098,{887,887},{13455,13504,13504,13504},{1,1,1,1},1}
R{63560,0,{{2,41},{6,80}},4101,{1588,1774,2154,2235,4136,17868},{362,362,362,362},{1,1,1,1},4}
R{63561,0,{{6,80}},4101,{937,4158,16919},{16909,17769,17769,17769},{1,1,1,1},1}
R{63562,0,{{6,80}},4101,{937,4159,16469},{16503,17600,17600,17600},{1,1,1,1},1}
R{73551,0,{{7,80}},4096,{610,615,627,4392,4392,4570},{4393,4332,4332,4332},{1,1,1,1},1}
R{73552,0,{{7,80}},4096,{615,623,936,4432,4484,4484,4509},{4554,4554,4554,4554},{1,1,1,1},1}
R{73553,2042,{{7,80}},4096,{615,627,4362,4445,5562,5649},{5645,5645,5645,5645},{3,6,9,12},3}
R{74001,0,{{7,80}},4096,{612,626,633,936,4387,4388,4390,5571},{5588,5589,5589,5589},{1,1,1,1},3}
R{4001,0,{{0,81}},4099,{715,16837},{16888,16889,16889,16889},{1,1,1,1},1}
R{4003,0,{{0,81}},4099,{714,716,716,716,716},{55,55,55,55},{1,1,1,1},1}
R{4004,0,{{0,81}},4099,{728,2292,2293},{18697,18697,18697,18697},{33,66,99,99},3}
R{14001,0,{{1,81}},4096,{664,664,851},{12803,14229,14229,14229},{1,1,1,1},1}
R{14002,0,{{1,81}},4096,{664,851},{13079,13131,13131,13131},{1,1,1,1},1}
R{14003,0,{{0,18},{1,81},{4,21}},4096,{653,654,654,654,654,710,851},{16591,16616,16616,16616},{1,1,1,1},0}
R{24001,0,{{2,81},{5,58}},4096,{745,746,785,786,789,914,1123,16538},{16541,17636,17636,17636},{1,1,1,1},1}
R{24002,0,{{2,81}},4096,{745,745,914,12803},{15395,15399,15399,15399},{1,1,1,1},1}
R{34001,0,{{1,48},{3,81}},4098,{664,682,829,829},{13881,13886,13886,13886},{1,1,1,1},1}
R{34002,0,{{3,81}},4099,{2340,12596},{14571,14572,14572,14572},{1,1,1,1},3}
R{34004,0,{{3,81}},4099,{821,828,828,834,834},{12725,13998,13998,13998},{1,1,1,1},1}
R{34005,0,{{3,81}},4099,{818,826,13838},{13884,13885,13885,13885},{1,1,1,1},1}
R{34007,0,{{3,81},{6,7}},4101,{6,823,2706},{402,402,402,402},{1,1,1,1},4}
R{34008,0,{{3,81},{6,7}},4101,{6,823,2707},{403,403,403,403},{1,1,1,1},4}
R{34009,0,{{3,81}},4099,{816,829,829,1110},{13578,13626,13626,13626},{1,1,1,1},1}
R{34011,0,{{3,81},{6,7}},4101,{6,823,2708},{404,404,404,404},{1,1,1,1},4}
R{34012,0,{{3,81},{6,7}},4101,{6,823,2709},{405,405,405,405},{1,1,1,1},4}
R{44001,0,{{4,81}},4099,{682,2152,2152},{15890,15893,15893,15893},{1,1,1,1},3}
R{44002,0,{{1,58},{4,81}},4099,{664,664,664,715,2428,2428},{16170,16171,16171,16171},{1,1,1,1},3}
R{44003,0,{{4,81}},4099,{850,16443},{17493,17494,17494,17494},{1,1,1,1},1}
R{44004,0,{{4,81}},4103,{2156,2169,4509},{2170,2170,2170,2170},{1,1,1,1},3}
R{44005,0,{{3,57},{4,81}},4099,{823,823,828,830,855},{12989,14114,14114,14114},{1,1,1,1},1}
R{44006,0,{{4,81}},4103,{635,2523,4509},{2538,2538,2538,2538},{1,1,1,1},4}
R{44007,2018,{{4,81}},4103,{635,635,635,2129,2523,2523,2523,4509},{2538,2538,2538,2538},{3,3,3,3},4}
R{44008,0,{{4,81}},4103,{695,2523,4509},{2538,2538,2538,2538},{1,1,1,1},4}
R{54001,0,{{1,58},{5,81}},4099,{664,664,664,715,866,866,866,866},{12308,12346,12346,12346},{1,1,1,1},1}
R{54002,0,{{5,81}},4098,{2147,2147},{15788,15789,15789,15789},{1,1,1,1},3}
R{54003,0,{{5,81}},4099,{864,13440},{13282,13283,13283,13283},{1,1,1,1},1}
R{64001,0,{{1,14},{6,81}},4098,{649,930,940},{1246,1246,1246,1246},{6,8,10,12},1}
R{64002,0,{{6,81}},4102,{4154,17056},{17085,17434,17434,17434},{1,1,1,1},0}
R{64003,0,{{6,81}},4098,{924,930,1133,16755},{17630,17631,17631,17631},{1,1,1,1},1}
R{64004,0,{{0,33},{6,81}},4096,{693,704,1888,2549,2563,2563,2563,2563},{361,361,361,361},{1,1,1,1},4}
R{73555,0,{{7,81}},4101,{4366,4382,4387,4389,4491,4509,4545,4579},{4541,4541,4541,4541},{1,1,1,1},2}
R{74002,0,{{7,81}},4101,{4370,4378,4468,4468},{4302,4302,4302,4302},{1,1,1,1},1}
R{74003,2042,{{7,81}},4096,{610,615,627,936,2112,4509,4570,5703},{5718,5718,5718,5718},{4,6,8,10},4}
R{74004,0,{{7,81}},4096,{617,619,898,936,4374,4451,4509,4570},{4452,4285,4285,4285},{1,1,1,1},1}
R{74005,0,{{7,81}},4099,{4279,4408,4408,5299},{5174,5174,5175,5175},{6,12,6,12},2}
R{4005,0,{{0,82},{1,49},{2,50}},4098,{654,654,719,746,2304},{18118,18119,18119,18119},{1,1,1,1},3}
R{4006,0,{{0,82}},4099,{716,12343},{12364,12365,12365,12365},{1,1,1,1},1}
R{4007,0,{{0,82},{2,7}},4099,{710,725,728,799,799,2383},{328,328,328,328},{1,1,1,1},3}
R{4008,0,{{0,82},{2,7}},4099,{710,725,728,799,799,2379},{326,326,326,326},{1,1,1,1},3}
R{4009,0,{{0,82},{2,7}},4099,{710,725,728,799,799,2382},{330,330,330,330},{1,1,1,1},3}
R{4010,0,{{0,82},{2,7}},4099,{710,725,728,799,799,2381},{329,329,329,329},{1,1,1,1},3}
R{4011,0,{{0,82},{2,7}},4099,{710,725,728,799,799,2380},{327,327,327,327},{1,1,1,1},3}
R{4012,0,{{0,82}},4099,{717,17232},{17236,17237,17237,17237},{1,1,1,1},1}
R{14004,0,{{1,82},{2,51}},4096,{648,664,664,745,850,914},{12419,12423,12423,12423},{1,1,1,1},1}
R{14005,0,{{0,41},{1,82},{2,53}},4096,{654,654,719,746,746,786,790,2152},{17724,17725,17725,17725},{1,1,1,1},3}
R{14006,0,{{1,82}},4096,{654,654,717},{17046,17432,17432,17432},{1,1,1,1},1}
R{14007,0,{{1,82}},4096,{2302},{2303,2303,2303,2303},{1,1,1,1},3}
R{24014,0,{{2,82}},4096,{745,746,914,17037},{17039,17431,17431,17431},{1,1,1,1},1}
R{24015,0,{{2,82},{6,15}},4096,{650,745,745,745,913,913,913},{450,450,450,450},{1,1,1,1},4}
R{24016,0,{{2,82},{4,46}},4096,{879,2418,18405},{18848,18849,18849,18849},{1,1,1,1},3}
R{24017,0,{{2,82}},4096,{745,914,16839},{16842,16875,16875,16875},{1,1,1,1},0}
R{24018,0,{{2,82}},4096,{745,914,12678},{14035,14036,14036,14036},{1,1,1,1},1}
R{34013,0,{{1,46},{3,82}},4098,{664,816,829,829,829},{14129,14136,14136,14136},{1,1,1,1},1}
R{34014,0,{{3,82}},4099,{817,825,14128},{14130,14131,14131,14131},{1,1,1,1},1}
R{34015,0,{{3,82}},4100,{1270,1270},{1294,1294,1294,1294},{3,3,3,3},1}
R{34016,0,{{2,32},{3,82},{4,39}},4099,{681,2152,2166,2288,2288,2289},{15603,15607,15607,15607},{1,1,1,1},3}
R{34017,2011,{{3,82}},4098,{2145,2148,2148,2148,2148,2148,2148},{2291,2291,2291,2291},{18,24,30,36},3}
R{34018,2010,{{3,82}},4100,{1270,1270,1270,1270,1270,1270,2128},{1294,1294,1294,1294},{9,9,9,9},2}
R{34058,0,{{3,82}},4098,{2148,2148},{2291,2291,2291,2291},{6,8,10,12},3}
R{44009,0,{{4,82}},4099,{862,16385},{16397,17479,17479,17479},{1,1,1,1},1}
R{44010,0,{{4,82}},4099,{856,13613},{13631,13632,13632,13632},{1,1,1,1},1}
R{44011,0,{{4,82}},4099,{879,879,1163,2152,2166,2274},{16122,16122,16122,16122},{1,1,1,1},3}
R{54004,0,{{4,5},{5,82}},4099,{822,866,866,12824},{12820,14231,14231,14231},{1,1,1,1},1}
R{54005,0,{{5,82}},4099,{882,13475},{13284,13285,13285,13285},{1,1,1,1},1}
R{54007,0,{{5,82}},4098,{1715,13108},{13171,13171,13171,13171},{1,1,1,1},2}
R{64005,0,{{6,82}},4101,{937,4159,16414},{16431,17486,17486,17486},{1,1,1,1},1}
R{64006,0,{{6,82}},4101,{1889,1891,1893,4154},{1896,1896,1896,1896},{1,1,1,1},2}
R{64007,0,{{6,82}},4102,{918,940,1309,4508,4509},{2206,2345,2345,2345},{1,1,1,1},3}
R{64008,0,{{6,82}},4100,{2373},{2374,2374,2374,2374},{1,2,3,4},3}
R{74012,2043,{{7,82}},4096,{2111,4509,4570,5152,5233,5234,5236,5237},{5547,5548,5549,5549},{1,1,1,1},2}
R{74013,0,{{7,82}},4100,{4454},{4275,4275,4275,4275},{4,6,8,10},1}
R{74014,0,{{7,82}},4096,{617,627,936,953,4441,4480,4509,4571},{4540,4540,4540,4540},{1,1,1,1},1}
R{74015,0,{{7,82}},4100,{5462},{4275,4275,4275,4275},{4,6,8,10},0}
R{74016,0,{{7,82}},4098,{633,4367,4373,4386,5650,5651,5661,5680},{5678,5679,5679,5679},{1,1,1,1},4}
R{4013,0,{{0,83}},4102,{483},{17380,17380,17380,17380},{1,1,1,1},1}
R{4014,0,{{0,83}},4099,{712,16845,16856},{16890,16891,16891,16891},{1,1,1,1},1}
R{4015,0,{{0,83}},4101,{695,721,1774,5187,17868},{99,99,99,99},{1,1,1,1},2}
R{4016,0,{{0,83}},4099,{721,721,721,2533,2533,2533,2533,2535},{358,358,358,358},{1,1,1,1},4}
R{14008,0,{{1,83}},4096,{653,16944},{16950,16951,16951,16951},{1,1,1,1},1}
R{14009,0,{{0,23},{1,83}},4096,{654,654,654,716},{16658,16683,16683,16683},{1,1,1,1},1}
R{14010,0,{{1,83}},4096,{654,16776},{18036,18037,18037,18037},{1,1,1,1},1}
R{14011,0,{{1,83}},4099,{664,816},{13088,13133,13133,13133},{1,1,1,1},1}
R{14012,0,{{1,83}},4099,{666,12939},{12940,14127,14127,14127},{1,1,1,1},1}
R{24019,0,{{2,83}},4096,{745,914,12550},{14342,14343,14343,14343},{1,1,1,1},1}
R{24020,0,{{2,83}},4096,{745,745,914,12419},{15189,15193,15193,15193},{1,1,1,1},1}
R{24021,0,{{1,28},{2,83}},4096,{652,652,745,810,914},{16521,17633,17633,17633},{1,1,1,1},1}
R{34019,0,{{3,83}},4099,{818,826,12923},{14254,14255,14255,14255},{1,1,1,1},1}
R{34020,0,{{3,83}},4099,{1966,13207},{15861,15861,15861,15861},{1,1,1,1},2}
R{34021,0,{{3,83}},4099,{823,823,825,830,834},{12733,13999,13999,13999},{1,1,1,1},1}
R{34022,0,{{3,83}},4099,{823,826,826,855},{12853,14238,14238,14238},{1,1,1,1},1}
R{34023,0,{{3,83}},4099,{1968,13207},{15862,15862,15862,15862},{1,1,1,1},2}
R{34024,0,{{3,83}},4099,{1967,13207},{15462,15462,15462,15462},{1,1,1,1},2}
R{44012,0,{{3,55},{4,83}},4099,{823,843,855,855},{12469,13867,13867,13867},{1,1,1,1},1}
R{44013,0,{{4,83}},4098,{869,13052},{14134,14135,14135,14135},{1,1,1,1},1}
R{44014,0,{{4,83}},4099,{506,506,12827},{12831,14233,14233,14233},{1,1,1,1},1}
R{44015,0,{{4,83}},4103,{695,2755,4509},{2756,2756,2756,2756},{1,1,1,1},4}
R{44016,0,{{4,83}},4098,{680,2538},{15913,15914,15914,15914},{1,1,1,1},4}
R{44017,0,{{4,83}},4097,{820,2836},{11535,11541,11541,11541},{1,1,1,1},4}
R{44018,0,{{4,83}},4103,{635,2755,4509},{2756,2756,2756,2756},{1,1,1,1},4}
R{44019,2018,{{4,83}},4103,{635,635,635,2129,2755,2755,2755,4509},{2756,2756,2756,2756},{3,3,3,3},4}
R{54009,0,{{2,49},{4,31},{5,83}},4098,{764,790,877,1618,2418},{16123,16123,16123,16123},{1,1,1,1},3}
R{54010,0,{{5,83}},4098,{760,887,887},{13312,13406,13406,13406},{1,1,1,1},1}
R{54011,0,{{5,83}},4099,{893,896,913,922,4106},{18238,18238,18238,18238},{66,99,99,99},1}
R{64009,0,{{6,83}},4102,{4154,4154,16847},{16860,16880,16880,16880},{1,1,1,1},0}
R{64010,0,{{6,83}},4098,{2460},{16132,16133,16133,16133},{1,1,1,1},3}
R{64011,0,{{6,83}},4100,{2175,2229},{2301,2301,2301,2301},{2,4,4,4},3}
R{64014,0,{{6,83}},4103,{930,940,16559},{16556,16827,16827,16827},{1,1,1,1},1}
R{74017,2041,{{7,83}},4096,{614,1776,4291,4304,4383,4484,5194},{5191,5191,5200,5200},{2,4,2,4},2}
R{74018,0,{{0,19},{7,83}},4096,{612,626,638,699,936,4372,5152},{5660,5660,5660,5660},{12,12,12,12},4}
R{74019,2041,{{7,83}},4096,{614,1776,4291,5194,5453,5455,5456},{5191,5191,5200,5200},{2,4,2,4},3}
R{74020,0,{{7,83}},4096,{636,636,4370,4509},{4603,4286,4286,4286},{1,1,1,1},1}
R{74021,0,{{7,83}},4096,{610,615,626,633,936,4392,4428},{4582,4346,4346,4346},{1,1,1,1},1}
R{74022,0,{{7,83}},4096,{610,626,4375,4448,4570,4571,5703},{5773,5773,5774,5774},{2,4,2,4},4}
R{4017,0,{{0,84},{6,54}},4099,{704,710,927,927,927,932,937,4109},{18234,18234,18234,18234},{66,99,99,99},1}
R{4020,0,{{0,84}},4098,{720,844},{17056,17433,17433,17433},{1,1,1,1},1}
R{4022,0,{{0,84}},4099,{720,720,12295},{12409,12410,12410,12410},{1,1,1,1},2}
R{4027,0,{{0,84},{2,9}},4099,{711,711,711,1836,1836,1836},{354,354,354,354},{1,1,1,1},4}
R{14013,0,{{1,84}},4099,{666,12683},{12684,14012,14012,14012},{1,1,1,1},1}
R{14015,0,{{1,84},{2,54}},4096,{664,664,664,745,851,851,914},{12931,14105,14105,14105},{1,1,1,1},1}
R{14016,0,{{0,15},{1,84}},4096,{651,718,822,16988},{17816,17817,17817,17817},{1,1,1,1},1}
R{14019,0,{{0,7},{1,84},{2,37}},4096,{651,651,654,717,745,2529},{18858,18860,18860,18860},{1,1,1,1},4}
R{24022,0,{{2,84}},4096,{745,746,914,16560},{16562,17640,17640,17640},{1,1,1,1},1}
R{24023,0,{{0,41},{2,84},{3,32}},4096,{650,663,718,745,752,798,1634,1699},{186,186,186,186},{1,1,1,1},2}
R{34025,0,{{3,84}},4099,{819,829,12798},{14024,14025,14025,14025},{1,1,1,1},1}
R{34026,0,{{3,84}},4099,{821,821,821,822,823,1294},{13275,13276,13276,13276},{1,1,1,1},1}
R{34027,0,{{3,84}},4099,{823,823,828,830,830},{12861,14239,14239,14239},{1,1,1,1},1}
R{44020,0,{{2,23},{4,84}},4099,{506,663,12955},{12959,14109,14109,14109},{1,1,1,1},1}
R{44021,0,{{4,84}},4099,{852,13624},{13633,13634,13634,13634},{1,1,1,1},1}
R{44022,0,{{3,37},{4,84}},4099,{822,822,828,828,1623,1767},{15396,15397,15397,15397},{1,1,1,1},2}
R{44023,0,{{4,84}},4099,{1117,12831},{12880,14279,14279,14279},{1,1,1,1},1}
R{44025,0,{{4,84}},4099,{2837,13631},{11537,11542,11542,11542},{1,1,1,1},4}
R{54013,0,{{5,84}},4098,{717,883},{17628,17629,17629,17629},{1,1,1,1},1}
R{54014,0,{{5,84}},4099,{822,866,866,12696},{12692,13991,13991,13991},{1,1,1,1},1}
R{64015,0,{{6,84}},4102,{5306,17085},{18393,18393,18393,18393},{1,1,1,1},2}
R{64016,0,{{6,84}},4100,{4486},{1133,1133,1133,1133},{4,6,6,6},1}
R{64017,0,{{0,23},{6,84}},4099,{947,957,1134,1134},{4256,4256,4256,4256},{33,66,99,99},1}
R{64018,0,{{0,45},{2,47},{6,84}},4096,{653,653,790,803,931,931,2152,2533},{17746,17747,17747,17747},{1,1,1,1},4}
R{64019,0,{{6,84}},4102,{924,1288,1289,1290,1291,1292},{1298,1298,1298,1298},{1,1,1,1},1}
R{74023,0,{{7,84}},4096,{614,615,620,626,633,638,4461,4509},{4550,4268,4268,4268},{1,1,1,1},1}
R{74024,2040,{{7,84}},4099,{620,1652,4509,5164,5457},{5149,5163,5163,5163},{2,2,3,4},3}
R{74025,2040,{{7,84}},4099,{620,1652,4384,4509,5164},{5149,5163,5163,5163},{2,2,3,4},2}
R{74026,0,{{7,84}},4096,{619,622,627,4441,4469,4509,4545},{4557,4557,4557,4557},{1,1,1,1},1}
R{4021,0,{{0,85},{2,49},{3,31}},4099,{663,718,718,718,718,745,823,828},{32,32,32,32},{1,1,1,1},1}
R{4023,1986,{{0,85}},4098,{1657,2532,2532,2532},{2533,2533,2533,2533},{3,6,9,12},4}
R{4024,0,{{0,85},{1,21}},4098,{652,711,711},{17543,17544,17544,17544},{1,1,1,1},1}
R{4025,0,{{0,85}},4098,{2532},{2533,2533,2533,2533},{1,2,3,4},4}
R{14017,0,{{1,85},{2,42}},4098,{657,663,745,914},{17304,17304,17304,17304},{33,66,99,99},1}
R{14018,0,{{1,85}},4096,{655},{665,665,665,665},{1,1,1,1},1}
R{14020,0,{{1,85}},4096,{654,17253},{17269,17270,17270,17270},{1,1,1,1},1}
R{14021,1995,{{1,85}},4096,{655,655,655,655,655,655,2144},{665,665,665,665},{6,6,6,6},2}
R{24024,0,{{2,85}},4099,{786,13316},{13352,13408,13408,13408},{1,1,1,1},1}
R{24025,0,{{2,85}},4099,{813,13316},{13357,13414,13414,13414},{1,1,1,1},1}
R{24026,0,{{2,85}},4096,{745,914,12313},{12376,12377,12377,12377},{1,1,1,1},1}
R{24027,0,{{2,85}},4096,{745,914,12931},{15333,15337,15337,15337},{1,1,1,1},1}
R{24028,0,{{2,85}},4099,{804,13316},{13354,13410,13410,13410},{1,1,1,1},1}
R{24031,0,{{2,85}},4099,{789,13316},{13318,13412,13412,13412},{1,1,1,1},1}
R{24032,0,{{2,85}},4099,{794,13316},{13355,13411,13411,13411},{1,1,1,1},1}
R{24033,0,{{1,56},{2,85}},4096,{652,653,745,746,813,914},{16527,16619,16619,16619},{1,1,1,1},1}
R{24035,0,{{2,85}},4099,{787,13316},{13353,13409,13409,13409},{1,1,1,1},1}
R{24036,0,{{2,85}},4099,{785,13316},{13351,13407,13407,13407},{1,1,1,1},1}
R{24037,0,{{2,85}},4096,{746,746,746,746},{13985,13986,13986,13986},{1,1,1,1},1}
R{24038,0,{{2,85}},4099,{812,13316},{13356,13413,13413,13413},{1,1,1,1},1}
R{24039,0,{{2,85}},4096,{745,914,12312},{12368,12369,12369,12369},{1,1,1,1},1}
R{34028,0,{{3,85}},4099,{817,825,13728},{13800,13801,13801,13801},{1,1,1,1},1}
R{34029,0,{{3,85}},4099,{820,2539,2539},{2537,2537,2537,2537},{1,1,1,1},4}
R{34030,0,{{2,41},{3,85}},4099,{761,2166,2289,2289},{16061,16067,16067,16067},{1,1,1,1},3}
R{34034,0,{{3,85}},4099,{830,932},{12504,13858,13858,13858},{1,1,1,1},1}
R{44024,0,{{3,34},{4,85}},4099,{823,828,850,855,1767},{15334,15335,15335,15335},{1,1,1,1},2}
R{44029,0,{{4,85}},4099,{1117,12959},{13708,14159,14159,14159},{1,1,1,1},1}
R{44030,0,{{4,85}},4099,{849,12574},{14284,14285,14285,14285},{1,1,1,1},1}
R{44031,0,{{4,85}},4097,{820,863},{13595,13603,13603,13603},{1,1,1,1},1}
R{44032,0,{{4,85}},4099,{851,13189},{13249,13250,13250,13250},{1,1,1,1},1}
R{44033,0,{{4,85}},4099,{506,761,855,855},{12981,14113,14113,14113},{1,1,1,1},1}
R{44034,0,{{4,85}},4097,{820,2512},{16235,16236,16236,16236},{1,1,1,1},4}
R{54020,0,{{5,85}},4099,{2157,2171},{17849,17850,17850,17850},{1,1,1,1},3}
R{54021,0,{{5,85}},4098,{2427},{16128,16129,16129,16129},{1,1,1,1},3}
R{54022,0,{{5,85}},4099,{888,13404},{13417,13418,13418,13418},{1,1,1,1},1}
R{64020,0,{{6,85}},4103,{930,940,16519},{16528,16824,16824,16824},{1,1,1,1},1}
R{64021,0,{{6,85}},4102,{473},{17381,17381,17381,17381},{1,1,1,1},0}
R{64022,2032,{{6,85}},4096,{1641,1642,1643,1644,1645,1646,1647,1648},{1717,1717,1717,1717},{1,1,1,1},2}
R{64023,0,{{2,38},{6,85}},4096,{745,947},{17278,17278,17278,17278},{33,99,99,99},2}
R{74027,0,{{7,85}},4096,{619,623,626,633,936,4387,4389,5565},{5609,5610,5610,5610},{1,1,1,1},3}
R{74028,0,{{4,1},{7,85}},4099,{879,1656,4302,4302,4302,4302},{16226,16226,16226,16226},{1,1,1,1},3}
R{74029,0,{{7,85}},4096,{615,616,627,628,630,4378,4509,4570},{4446,4525,4525,4525},{4,4,4,4},1}
R{74030,0,{{7,85}},4096,{619,1475,1554,4377,4378,4387,4509},{4517,4517,4517,4517},{1,1,1,1},1}
R{74031,2042,{{7,85}},4096,{615,616,627,628,630,4378,4509,5568},{5644,5644,5644,5644},{3,6,9,12},3}
R{74032,2042,{{7,85}},4096,{610,627,633,4378,4497,4570,5568},{5633,5634,5634,5634},{1,1,1,1},3}
R{74033,2042,{{7,85}},4096,{615,4499,4570,5187},{5784,5784,5784,5784},{2,4,6,8},4}
R{4028,1985,{{0,86}},4099,{2230,2233,16890},{18122,18122,18122,18122},{1,1,1,1},3}
R{4029,0,{{0,86}},4099,{712,17413},{17441,17442,17442,17442},{1,1,1,1},1}
R{4030,0,{{0,86},{6,57}},4096,{715,715,931,931},{16849,16879,16879,16879},{1,1,1,1},1}
R{14022,0,{{1,86}},4099,{681,12811},{12812,14252,14252,14252},{1,1,1,1},1}
R{14023,0,{{1,86}},4096,{643,645,645,646},{2000,2000,2000,2000},{1,1,1,1},2}
R{14024,0,{{1,86},{2,45}},4096,{664,664,745,914,12696,12696},{12675,13989,13989,13989},{1,1,1,1},1}
R{24040,0,{{2,86},{3,55}},4098,{745,745,791,821,829,1280,1836,1836},{130,130,130,130},{1,1,1,1},2}
R{24041,0,{{0,42},{1,45},{2,86}},4096,{652,654,719,746,746,914},{18743,18744,18744,18744},{1,1,1,1},3}
R{24042,0,{{2,86}},4096,{652,745,746},{17065,17436,17436,17436},{1,1,1,1},1}
R{34032,0,{{3,86}},4099,{817,825,14005},{14026,14027,14027,14027},{1,1,1,1},1}
R{34033,0,{{2,48},{3,86},{4,51}},4099,{745,823,828,828,834,834,855,855},{12597,13771,13771,13771},{1,1,1,1},1}
R{34035,0,{{3,86}},4099,{816,816,821,821,823,823},{1999,1999,1999,1999},{1,1,1,1},2}
R{34038,0,{{1,43},{3,86}},4099,{664,664,680,819,829,829},{14023,14028,14028,14028},{1,1,1,1},1}
R{44036,0,{{4,86},{6,51}},4103,{878,2711,4509},{2703,2703,2703,2703},{1,1,1,1},4}
R{44038,0,{{4,86}},4097,{858,13615},{13635,13636,13636,13636},{1,1,1,1},1}
R{44039,2018,{{4,86},{6,51}},4103,{878,878,878,2129,2711,2711,2711,4509},{2703,2703,2703,2703},{3,3,3,3},4}
R{44040,0,{{4,86}},4099,{2152,2166,16167},{16162,16164,16164,16164},{1,1,1,1},3}
R{44041,0,{{4,86}},4099,{851,17184},{17193,17194,17194,17194},{1,1,1,1},1}
R{54018,0,{{5,86}},4099,{822,866,866,12952},{12948,14107,14107,14107},{1,1,1,1},1}
R{54023,0,{{5,86}},4098,{883,894},{17362,17832,17832,17832},{1,1,1,1},1}
R{54024,0,{{5,86}},4098,{879,2426},{16265,16266,16266,16266},{1,1,1,1},3}
R{64025,0,{{6,86}},4102,{5306,16860},{16858,16858,16858,16858},{1,1,1,1},2}
R{64026,0,{{1,31},{2,16},{6,86}},4101,{651,744,931,936,4108,4509},{18230,18230,18230,18230},{99,99,99,99},1}
R{64027,0,{{6,86}},4101,{937,4159,16477},{16506,17614,17614,17614},{1,1,1,1},1}
R{64028,0,{{6,86}},4103,{914,923,930,942},{17882,17882,17882,17882},{9,12,12,12},1}
R{64029,0,{{6,86}},4096,{936,1883,1888,1888,1888,1888,2459,2459},{2460,2460,2460,2460},{1,2,3,4},3}
R{74036,0,{{7,86}},4096,{615,619,626,936,4375,4448,4450,4509},{4544,4344,4344,4344},{1,1,1,1},1}
R{74037,2042,{{7,86}},4103,{627,639,639,2113,4441},{4502,5554,5554,5554},{1,1,1,1},2}
R{74038,2041,{{7,86}},4096,{614,633,1776,4375,4386,4387,4447,5194},{5192,5192,5201,5201},{2,4,2,4},2}
R{74039,0,{{7,86}},4103,{627,639,639,4441},{4502,4269,4269,4269},{1,1,1,1},0}
R{4031,0,{{0,87},{2,54},{3,59}},4099,{717,719,720,745,786,823,829,836},{8,8,8,8},{1,1,1,1},1}
R{4032,0,{{0,87}},4099,{1815,12409},{12411,12411,12411,12411},{1,1,1,1},2}
R{4033,0,{{0,87}},4098,{721,821},{17380,17380,17380,17380},{1,1,1,1},1}
R{4034,0,{{0,87}},4098,{715,17134},{17533,17534,17534,17534},{1,1,1,1},1}
R{4035,0,{{0,87},{2,32}},4099,{745,2533,2533,2535},{424,424,424,424},{1,1,1,1},4}
R{14025,0,{{1,87}},4096,{648,664,666,682,850},{12428,13845,13845,13845},{1,1,1,1},1}
R{14026,0,{{1,87},{2,49}},4096,{664,664,664,664,745,851,851,914},{12547,13756,13756,13756},{1,1,1,1},1}
R{14027,0,{{0,11},{1,87},{2,56}},4096,{648,686,707,821,877,2418},{18423,18424,18424,18424},{1,1,1,1},3}
R{14028,0,{{1,87},{2,51}},4098,{657,745,914},{17286,17295,17295,17295},{1,1,1,1},1}
R{24043,0,{{2,87}},4098,{1255},{1299,1299,1299,1299},{1,1,1,1},1}
R{24044,0,{{2,87}},4098,{1260},{1304,1304,1304,1304},{1,1,1,1},1}
R{24045,0,{{2,87}},4098,{1259},{1303,1303,1303,1303},{1,1,1,1},1}
R{24046,0,{{2,87}},4098,{1261},{1305,1305,1305,1305},{1,1,1,1},1}
R{24047,0,{{2,87}},4098,{1256},{1300,1300,1300,1300},{1,1,1,1},1}
R{24048,0,{{2,87}},4098,{1257},{1301,1301,1301,1301},{1,1,1,1},1}
R{24049,0,{{0,54},{1,46},{2,87}},4096,{651,651,651,657,720,745,823,1122},{16972,17805,17805,17805},{1,1,1,1},1}
R{24050,0,{{2,87}},4098,{1262},{1306,1306,1306,1306},{1,1,1,1},1}
R{24051,0,{{2,87}},4098,{1258},{1302,1302,1302,1302},{1,1,1,1},1}
R{34036,0,{{3,87}},4099,{822,823,823,828,828,829,830,831},{12605,13774,13774,13774},{1,1,1,1},1}
R{34037,0,{{3,87}},4099,{819,829,13622},{13629,13630,13630,13630},{1,1,1,1},1}
R{34039,0,{{3,87}},4099,{820,1279,1279},{13649,13650,13650,13650},{1,1,1,1},1}
R{44042,0,{{4,87}},4099,{506,506,12432},{12447,13862,13862,13862},{1,1,1,1},1}
R{44043,0,{{4,87}},4099,{854,13623},{13637,13638,13638,13638},{1,1,1,1},1}
R{44044,0,{{4,87}},4099,{852,879,884,884,927,2162,2166},{16121,16121,16121,16121},{1,1,1,1},3}
R{44046,0,{{2,44},{3,19},{4,87}},4099,{663,879,2152,2166,2288},{14932,14938,14938,14938},{1,1,1,1},3}
R{44064,0,{{4,87}},4098,{879,2428},{16130,16131,16131,16131},{1,1,1,1},3}
R{54025,0,{{5,87}},4098,{2158,2158,2304},{18708,18709,18709,18709},{1,1,1,1},3}
R{54026,0,{{5,87}},4098,{850,866,866},{12436,13860,13860,13860},{1,1,1,1},1}
R{54027,0,{{5,87}},4098,{887,887,893},{13987,13988,13988,13988},{1,1,1,1},0}
R{64030,0,{{6,87}},4102,{851,4154},{1992,1992,1992,1992},{1,1,1,1},2}
R{64031,0,{{0,57},{6,87}},4103,{914,923,924,1264,1265},{14065,14066,14066,14066},{1,1,1,1},1}
R{64032,0,{{6,87}},4101,{937,4158,16759},{16499,16761,16761,16761},{1,1,1,1},1}
R{74040,0,{{7,87}},4101,{1111,1121,1121,1980,1980},{17891,17892,17892,17892},{4,2,4,6},2}
R{74041,0,{{7,87}},4096,{619,626,936,4361,4383,4484,4509,4545},{4561,4561,4561,4561},{1,1,1,1},1}
R{74042,0,{{7,87}},4096,{619,626,936,4509,4545,5453,5455,5456},{4561,4561,4561,4561},{1,1,1,1},3}
R{4036,0,{{0,88}},4099,{717,717,717,717,717,717,2533,2533},{374,374,374,374},{1,1,1,1},4}
R{4037,0,{{0,88},{6,59}},4103,{914,923,924,941,1263,17157},{17200,17201,17201,17201},{1,1,1,1},1}
R{4038,0,{{0,88},{3,40}},4099,{711,717,2010},{343,343,343,343},{1,1,1,1},4}
R{4039,0,{{0,88},{1,59},{5,46}},4098,{654,717,718,897,927,932},{17221,17233,17233,17233},{1,1,1,1},1}
R{4040,0,{{0,88}},4099,{717,717,717,717,717,717},{352,352,352,352},{1,1,1,1},4}
R{14029,0,{{0,15},{1,88}},4096,{652,718,822,16975},{17818,17819,17819,17819},{1,1,1,1},1}
R{14030,0,{{1,88},{2,55}},4096,{686,877,2275},{18420,18421,18421,18421},{1,1,1,1},3}
R{14031,0,{{1,88}},4096,{652,16710},{16730,16731,16731,16731},{1,1,1,1},1}
R{14032,0,{{0,31},{1,88}},4096,{654,654,654,717},{16724,16725,16725,16725},{1,1,1,1},1}
R{24052,0,{{2,88}},4096,{745,745,914,12675},{14879,14883,14883,14883},{1,1,1,1},1}
R{24053,0,{{2,88}},4096,{745,914,16529},{17680,17681,17681,17681},{1,1,1,1},1}
R{24054,0,{{2,88}},4096,{745,812,16514},{16515,17632,17632,17632},{1,1,1,1},1}
R{24055,0,{{2,88}},4099,{1271,13316},{14722,14723,14723,14723},{1,1,1,1},1}
R{34042,0,{{2,22},{3,88},{6,59}},4099,{746,823,823,829,830,834,834,1133},{13772,13773,13773,13773},{1,1,1,1},1}
R{34043,0,{{3,88}},4099,{817,825,13732},{13798,13799,13799,13799},{1,1,1,1},1}
R{34044,0,{{3,88}},4100,{2173,2173},{2304,2304,2304,2304},{1,1,1,1},3}
R{34045,0,{{3,88}},4099,{816,828,828,829,850,850},{14253,14256,14256,14256},{1,1,1,1},1}
R{34046,2010,{{3,88}},4100,{2128,2173,2173,2173,2173,2173,2173},{2304,2304,2304,2304},{3,3,3,3},3}
R{44047,0,{{4,88}},4099,{506,12699},{12703,13993,13993,13993},{1,1,1,1},1}
R{44048,0,{{4,88}},4097,{861,13625},{13639,13640,13640,13640},{1,1,1,1},1}
R{44049,0,{{4,88}},4099,{1117,12447},{13704,13907,13907,13907},{1,1,1,1},1}
R{44050,0,{{3,40},{4,88}},4099,{822,828,829,1117,1767},{15190,15191,15191,15191},{1,1,1,1},2}
R{54029,0,{{5,88}},4099,{897,2147,18688},{17166,18682,18682,18682},{1,1,1,1},3}
R{54032,0,{{5,88}},4099,{887,887,887,887,16546},{16548,16620,16620,16620},{1,1,1,1},1}
R{54033,0,{{1,55},{2,60},{5,88}},4098,{730,879,1467,2147,2275},{18941,18942,18942,18942},{1,1,1,1},3}
R{64033,0,{{6,88}},4102,{918,940,2163,2229,4509},{5355,5355,5355,5355},{1,1,1,1},3}
R{64034,0,{{6,88}},4096,{1309,4149},{1225,1225,1225,1225},{9,12,12,12},1}
R{64035,2035,{{6,88}},4101,{914,914,914,2131,2374,2374,2374},{5430,5430,5430,5430},{3,3,3,3},3}
R{64036,0,{{6,88}},4101,{914,2374},{5430,5430,5430,5430},{1,1,1,1},3}
R{64040,0,{{6,88}},4103,{930,940,16577},{16609,17646,17646,17646},{1,1,1,1},1}
R{74043,0,{{7,88}},4099,{627,1111,1523,1633,4431,4509},{5144,5158,5158,5158},{1,1,1,1},2}
R{74044,0,{{7,88}},4096,{615,626,633,936,4370,4377,4387,4441},{4548,4295,4295,4295},{1,1,1,1},1}
R{74045,0,{{7,88}},4096,{615,626,633,936,4370,4387,4441,5667},{4548,4295,4295,4295},{1,1,1,1},0}
R{4041,0,{{0,89},{6,39}},4102,{716,887,1886,1887,1896,5121,5121,5121},{121,121,121,121},{1,1,1,1},2}
R{4042,0,{{0,89},{6,39}},4102,{716,887,1886,1887,1896,4314,4314,4314},{224,224,224,224},{1,1,1,1},3}
R{4043,0,{{0,89}},4098,{720,720},{17101,17526,17526,17526},{1,1,1,1},0}
R{4044,0,{{0,89},{6,39}},4102,{716,887,1886,1887,1896,4580,4580,4580},{225,225,225,225},{1,1,1,1},3}
R{14033,0,{{1,89}},4096,{2000},{2001,2001,2001,2001},{1,1,1,1},2}
R{14036,0,{{0,41},{1,89},{2,54}},4096,{650,654,654,711,745},{17251,17264,17264,17264},{1,1,1,1},1}
R{14037,0,{{0,4},{1,89},{4,40}},4096,{648,651,654,654,657,715,818,853},{16964,17803,17803,17803},{1,1,1,1},1}
R{14038,0,{{1,89},{3,38}},4099,{666,682,828,829,12555},{12556,13793,13793,13793},{1,1,1,1},1}
R{24056,0,{{2,89}},4096,{745,745,746,752,752,752,914,12547},{13757,13758,13758,13758},{1,1,1,1},1}
R{24057,2001,{{2,89}},4096,{738,739,739,739,1645,1646,1648},{1677,1677,1677,1677},{1,1,1,1},2}
R{24058,0,{{2,89}},4096,{738,739,739,739},{747,747,747,747},{1,1,1,1},1}
R{24059,0,{{1,45},{2,89},{4,38}},4096,{668,668,745,754,914,1629,1629},{15305,15306,15306,15306},{1,1,1,1},2}
R{24062,2001,{{2,89}},4096,{738,739,739,739,1642,1642,1648},{1676,1676,1676,1676},{1,1,1,1},2}
R{24070,2001,{{2,89}},4096,{738,739,739,739,1644,1644,1648},{1670,1670,1670,1670},{1,1,1,1},2}
R{34047,0,{{3,89}},4099,{820,827,13839},{13882,13883,13883,13883},{1,1,1,1},1}
R{34048,0,{{3,89}},4100,{2337,2337},{2304,2304,2304,2304},{1,1,1,1},3}
R{34049,0,{{1,29},{3,89}},4099,{666,666,821,828,829,830},{13795,13802,13802,13802},{1,1,1,1},1}
R{34050,0,{{3,89}},4099,{822,823,829,829,830,1132,1132,1132},{13779,13780,13780,13780},{1,1,1,1},1}
R{34051,0,{{3,89}},4099,{2304,2304,2304},{2289,2289,2289,2289},{1,1,1,1},3}
R{44051,0,{{4,89}},4099,{1117,12703},{13706,14057,14057,14057},{1,1,1,1},1}
R{44052,0,{{4,89}},4099,{852,13014},{14132,14133,14133,14133},{1,1,1,1},1}
R{44053,0,{{4,89}},4099,{506,506,850},{12575,13764,13764,13764},{1,1,1,1},1}
R{44054,0,{{3,32},{4,89}},4099,{822,828,834,834,1767,12696},{14880,14881,14881,14881},{1,1,1,1},2}
R{54034,0,{{5,89}},4098,{883,883},{13460,13556,13556,13556},{1,1,1,1},1}
R{54035,0,{{5,89}},4099,{2358,12948},{15708,15708,15708,15708},{1,1,1,1},3}
R{54036,0,{{5,89}},4099,{1273,12987},{14164,14165,14165,14165},{1,1,1,1},1}
R{64041,0,{{6,89}},4096,{651,917,1887,2131,2150,2418,2419,2460},{149,149,149,149},{1,1,1,1},3}
R{64042,0,{{6,89}},4096,{931,931,932,932,932,933,933},{17381,17381,17381,17381},{1,1,1,1},0}
R{64043,0,{{6,89}},4101,{622,622,622,935,953,4509},{4136,4137,4138,4139},{1,1,1,1},0}
R{64044,0,{{6,89}},4101,{937,4159,16401},{16432,17484,17484,17484},{1,1,1,1},1}
R{74046,2042,{{7,89}},4096,{610,615,628,4273,4392,4503,4570,5541},{5552,5553,5553,5553},{1,1,1,1},2}
R{74047,0,{{7,89}},4096,{615,626,633,936,4386,4387,4435,4570},{4564,4331,4331,4331},{1,1,1,1},1}
R{74048,2040,{{7,89}},4099,{620,1652,4509,5140,5164},{5665,5665,5666,5666},{4,6,2,3},4}
R{4045,0,{{0,90}},4099,{720,720,927},{17359,17834,17834,17834},{1,1,1,1},1}
R{4048,0,{{0,90},{1,51},{2,60}},4096,{652,654,728,2275},{18115,18116,18116,18116},{1,1,1,1},3}
R{4049,0,{{0,90},{2,49}},4099,{719,719,719,719,719,719,719,745},{61,61,61,61},{1,1,1,1},1}
R{14040,0,{{0,44},{1,90},{4,23}},4096,{654,654,654,654,654,654,717,854},{16596,16941,16941,16941},{1,1,1,1},1}
R{14041,0,{{1,90},{2,58},{4,4}},4096,{663,664,664,664,745,754,850,914},{12383,12384,12384,12384},{1,1,1,1},1}
R{14042,1993,{{1,90}},4096,{643,646,646,646,1642,1642,1648},{1287,1287,1287,1287},{1,1,1,1},2}
R{14043,0,{{1,90}},4096,{643,646,646,646},{655,655,655,655},{1,1,1,1},1}
R{14044,1993,{{1,90}},4096,{643,646,646,646,1645,1645,1648},{1285,1285,1285,1285},{1,1,1,1},2}
R{14045,1993,{{1,90}},4096,{643,646,646,646,1644,1644,1648},{1286,1286,1286,1286},{1,1,1,1},2}
R{14046,1993,{{1,90}},4096,{643,646,646,646,1641,1641,1648},{1284,1284,1284,1284},{1,1,1,1},2}
R{14047,0,{{1,90}},4096,{645,1703,1703,1703},{1704,1704,1704,1704},{1,1,1,1},2}
R{24060,0,{{2,90}},4099,{787,13397},{13353,14714,14714,14714},{1,1,1,1},1}
R{24061,0,{{2,90}},4099,{1271,13329},{15993,15994,15994,15994},{1,1,1,1},3}
R{24063,0,{{2,90}},4099,{752,785,786,787,789,794,804,13125},{13087,13130,13130,13130},{1,1,1,1},1}
R{24064,0,{{2,90}},4099,{804,13397},{13354,14715,14715,14715},{1,1,1,1},1}
R{24065,0,{{2,90}},4096,{653,745,746,786,16541},{16542,17637,17637,17637},{1,1,1,1},1}
R{24066,0,{{2,90}},4099,{794,13397},{13355,14716,14716,14716},{1,1,1,1},1}
R{24067,0,{{2,90}},4099,{812,13397},{13356,14718,14718,14718},{1,1,1,1},1}
R{24068,0,{{2,90}},4099,{754,754,787,787,787,787,12306},{12310,12355,12355,12355},{1,1,1,1},1}
R{24069,0,{{2,90}},4099,{2359,13329},{15991,15992,15992,15992},{1,1,1,1},3}
R{24071,0,{{2,90}},4099,{786,13397},{13352,14713,14713,14713},{1,1,1,1},1}
R{24072,0,{{2,90}},4096,{1679,16972},{17826,17826,17826,17826},{1,1,1,1},2}
R{24073,0,{{2,90}},4099,{789,13397},{13318,14717,14717,14717},{1,1,1,1},1}
R{24075,0,{{2,90}},4099,{813,13397},{13357,14719,14719,14719},{1,1,1,1},1}
R{24076,0,{{2,90}},4099,{785,13397},{13351,14712,14712,14712},{1,1,1,1},1}
R{24077,0,{{2,90}},4096,{747},{668,668,668,668},{1,1,1,1},2}
R{24078,1995,{{2,90}},4096,{747,747,747,747,747,747,2144},{668,668,668,668},{6,6,6,6},2}
R{34052,0,{{1,60},{3,90}},4099,{664,664,682,682,821,1132,1132,1132},{12617,13770,13770,13770},{1,1,1,1},1}
R{34053,0,{{3,90}},4099,{821,821,821,821,822,823},{13208,13235,13235,13235},{1,1,1,1},1}
R{34055,0,{{3,90}},4099,{818,826,13729},{13796,13797,13797,13797},{1,1,1,1},1}
R{44056,0,{{4,90}},4099,{849,1117,12575},{13705,14366,14366,14366},{1,1,1,1},1}
R{44057,0,{{3,54},{4,90}},4099,{829,1280,1629,1629,1680},{14317,14318,14318,14318},{1,1,1,1},2}
R{44058,2018,{{4,90}},4103,{635,635,635,2129,2750,2750,2750,4509},{2751,2751,2751,2751},{3,3,3,3},4}
R{44059,0,{{4,90}},4099,{855,13514},{13280,13281,13281,13281},{1,1,1,1},1}
R{44060,0,{{2,44},{3,40},{4,90}},4099,{746,822,828,828,1117,1623,1767,1767},{14440,14441,14441,14441},{1,1,1,1},2}
R{44061,0,{{4,90}},4099,{761,1117,1117},{13197,13239,13239,13239},{1,1,1,1},1}
R{44062,0,{{4,90}},4103,{695,2750,4509},{2751,2751,2751,2751},{1,1,1,1},4}
R{44063,0,{{4,90}},4103,{635,2750,4509},{2751,2751,2751,2751},{1,1,1,1},4}
R{54037,0,{{5,90}},4099,{894,903,903},{16416,17485,17485,17485},{1,1,1,1},1}
R{54041,0,{{4,59},{5,90}},4099,{862,862,886,886},{13767,13768,13768,13768},{1,1,1,1},1}
R{54043,0,{{1,42},{5,90}},4099,{664,682,822,866,866,866,867,12568},{12564,13762,13762,13762},{1,1,1,1},1}
R{64045,0,{{6,90}},4096,{506,931,931,931},{16578,17645,17645,17645},{1,1,1,1},1}
R{64046,0,{{6,90}},4103,{930,930,940,16848},{16846,16881,16881,16881},{1,1,1,1},1}
R{64047,0,{{6,90}},4102,{918,940,1133,4508,4509},{4145,4144,4144,4144},{1,1,1,1},1}
R{64049,0,{{6,90}},4101,{937,5430,18030},{18032,18033,18033,18033},{1,1,1,1},3}
R{74049,2042,{{7,90}},4096,{610,615,2113,4370,4397,4496,4509,4570},{5616,5617,5617,5617},{1,1,1,1},3}
R{74050,0,{{7,90}},4096,{610,616,627,1111,4365,4378,4570},{4414,4339,4339,4339},{4,4,4,4},1}
R{74051,0,{{7,90}},4101,{4363,4365,4390,4402},{4512,4512,4512,4512},{1,1,1,1},1}
R{74052,0,{{7,90}},4101,{4363,4365,4390,5464},{4512,4512,4512,4512},{1,1,1,1},0}
R{4501,0,{{0,91},{3,45}},4099,{717,717,719,720,823,829},{316,316,316,316},{1,1,1,1},3}
R{4502,0,{{0,91}},4098,{1446},{1447,1447,1447,1447},{1,2,3,4},1}
R{4503,0,{{0,91},{3,45}},4099,{717,717,717,717,719,720,823,829},{314,314,314,314},{1,1,1,1},3}
R{4504,0,{{0,91},{5,53}},4099,{704,895,1416,1417},{17325,17325,17325,17325},{33,66,99,99},1}
R{4505,0,{{0,91},{3,45}},4099,{717,717,717,719,720,823,829},{315,315,315,315},{1,1,1,1},3}
R{4506,1986,{{0,91}},4098,{1446,1446,1446,1657},{1447,1447,1447,1447},{3,6,9,12},2}
R{14501,0,{{1,91}},4096,{646,1229,1229,1229,1229,1229,1229},{655,655,655,655},{1,1,1,1},1}
R{14502,0,{{0,42},{1,91},{2,45}},4096,{650,655,719,745,745,914},{18745,18746,18746,18746},{1,1,1,1},3}
R{14503,0,{{1,91}},4096,{655,717},{16470,17621,17621,17621},{1,1,1,1},1}
R{14504,0,{{1,91}},4096,{2302,2302,18409},{18405,18406,18406,18406},{1,1,1,1},3}
R{14505,0,{{1,91},{2,42}},4096,{664,745,914,16395},{16396,17481,17481,17481},{1,1,1,1},1}
R{14507,0,{{1,91}},4096,{643,643,643,647},{1711,1711,1711,1711},{1,1,1,1},2}
R{14509,0,{{1,91},{2,40},{4,30}},4096,{820,851,2001,2001,2275,2823},{12261,12261,12261,12261},{1,1,1,1},4}
R{24501,0,{{1,41},{2,91}},4096,{648,664,668,745,794,850,914},{15155,15156,15156,15156},{1,1,1,1},2}
R{24502,0,{{2,91}},4099,{747,747},{763,763,763,763},{1,2,3,4},1}
R{24504,0,{{2,91}},4096,{648,745,1313},{1364,1365,1365,1365},{1,1,1,1},1}
R{24506,0,{{2,91}},4098,{747,747},{13329,13434,13434,13434},{1,1,1,1},1}
R{34501,0,{{1,48},{3,91},{4,41}},4098,{664,682,855,1132},{13925,13926,13926,13926},{1,1,1,1},1}
R{34502,0,{{3,91}},4099,{821,821,823,823,1313,1313},{1409,1409,1409,1409},{1,1,1,1},1}
R{34503,0,{{2,51},{3,91}},4099,{823,828,828,828,1271,1619},{15153,15154,15154,15154},{1,1,1,1},3}
R{34505,0,{{1,46},{3,91},{4,44}},4098,{664,816,855,855,1764},{13002,15336,15336,15336},{1,1,1,1},2}
R{34507,0,{{2,54},{3,91}},4099,{2275,2748,2756,2825,2825},{12213,12213,12213,12213},{1,1,1,1},4}
R{44501,0,{{4,91}},4099,{1117,1117,1163,1163,1629},{14850,14851,14851,14851},{1,1,1,1},2}
R{44502,0,{{4,91}},4099,{1117,1117,1629,2372,2372},{14981,14982,14982,14982},{1,1,1,1},3}
R{44503,0,{{3,30},{4,91}},4099,{2751,2824,12826},{12228,12228,12228,12228},{1,1,1,1},4}
R{44504,0,{{2,51},{3,49},{4,91}},4099,{663,666,761,829,879,2152,2152,2289},{14524,14528,14528,14528},{1,1,1,1},3}
R{44506,0,{{3,52},{4,91}},4099,{821,828,849,851,851},{14182,14183,14183,14183},{1,1,1,1},1}
R{54501,0,{{4,41},{5,91}},4099,{829,855,1312},{1400,1401,1401,1401},{1,1,1,1},1}
R{54502,0,{{4,38},{5,91}},4099,{506,790,887,887,887,1163},{15159,15160,15160,15160},{1,1,1,1},2}
R{54504,0,{{1,39},{2,60},{5,91}},4096,{652,914,1271,2147,2275},{18023,18024,18024,18024},{1,1,1,1},3}
R{54506,0,{{5,91}},4103,{850,886,902,902},{13922,13923,13923,13923},{1,1,1,1},1}
R{64502,0,{{6,91}},4101,{622,622,622,825,935,953,4509},{1994,1994,1994,1994},{1,1,1,1},2}
R{64503,0,{{0,59},{1,21},{6,91}},4096,{643,1448,1448,1448,1448,4370},{1415,1415,1415,1415},{2,4,6,8},1}
R{64504,0,{{6,91}},4101,{622,622,622,851,935,953,4509},{1993,1993,1993,1993},{1,1,1,1},2}
R{64506,0,{{6,91}},4101,{937,4159,16919},{16910,17770,17770,17770},{1,1,1,1},1}
R{64507,0,{{6,91}},4101,{622,622,622,714,935,953,4509},{1995,1995,1995,1995},{1,1,1,1},2}
R{74501,2043,{{7,91}},4096,{2110,4375,4509,5233,5234,5236,5237,5563},{5611,5612,5613,5613},{1,1,1,1},3}
R{74503,0,{{7,91}},4096,{614,616,638,936,4357,4379,4441},{4551,4551,4551,4551},{1,2,3,4},1}
R{74504,0,{{7,91}},4101,{4274,4274,4370,4378},{4303,4303,4303,4303},{1,1,1,1},1}
R{74505,0,{{7,91}},4096,{610,618,626,936,4387,4570,5152,5667},{5689,5690,5690,5690},{1,1,1,1},4}
R{77632,1994,{{2,91}},4099,{747,747,747,747,747,747,2143},{763,763,763,763},{3,6,9,12},2}
R{4508,0,{{0,92},{1,50},{2,39}},4096,{654,654,715,715,745,914},{18082,18083,18083,18083},{1,1,1,1},1}
R{4509,0,{{0,92}},4098,{722},{723,723,723,723},{1,2,3,4},1}
R{4512,0,{{0,92}},4098,{729},{730,730,730,730},{1,2,3,4},3}
R{4514,1986,{{0,92}},4098,{722,722,722,1657},{723,723,723,723},{3,6,9,12},2}
R{4515,0,{{0,92},{1,48},{3,53}},4098,{664,719,719,843,843,843,1163,1626},{200,200,200,200},{1,1,1,1},2}
R{14513,0,{{1,92}},4096,{654,655},{16452,17620,17620,17620},{1,1,1,1},1}
R{14514,0,{{1,92},{3,45}},4098,{666,683,829,1415,1764},{15188,15187,15187,15187},{1,1,1,1},2}
R{14515,0,{{1,92}},4096,{1711},{669,669,669,669},{1,1,1,1},2}
R{14516,0,{{1,92},{4,44}},4099,{682,683,826,855,855},{1360,1361,1361,1361},{1,1,1,1},1}
R{14517,0,{{1,92}},4098,{665},{675,675,675,675},{1,1,1,1},1}
R{14520,1995,{{1,92}},4096,{1711,1711,1711,1711,1711,1711,2144},{669,669,669,669},{6,6,6,6},2}
R{24507,0,{{1,41},{2,92}},4096,{654,747,786},{16453,17992,17992,17992},{1,1,1,1},1}
R{24508,0,{{2,92}},4096,{1879,13757},{13823,13823,13823,13823},{1,1,1,1},2}
R{24509,0,{{2,92}},4096,{650,745,1117},{13185,13279,13279,13279},{1,1,1,1},1}
R{24510,0,{{2,92}},4096,{1670,18105},{18107,18107,18107,18107},{1,1,1,1},2}
R{34504,0,{{2,21},{3,92},{4,34}},4099,{792,821,828,828,829,851,851},{13929,13930,13930,13930},{1,1,1,1},1}
R{34506,0,{{1,46},{3,92},{4,44}},4098,{664,816,855,855,1132},{14178,14179,14179,14179},{1,1,1,1},1}
R{34508,0,{{3,92}},4100,{1712,1712},{1713,1713,1713,1713},{1,1,1,1},2}
R{34509,0,{{3,92}},4100,{1712,1712,1712,1712,1712,1712,2128},{1713,1713,1713,1713},{3,3,3,3},2}
R{34511,0,{{0,22},{2,50},{3,92}},4099,{728,745,823,823,829,830,1271,1409},{185,185,185,185},{1,1,1,1},3}
R{44511,0,{{0,43},{4,92},{6,47}},4096,{725,879,1768,2287,2475,2475},{150,150,150,150},{1,1,1,1},3}
R{44512,0,{{2,48},{3,59},{4,92}},4099,{828,849,2152,2152,2474,2476},{2457,2458,2458,2458},{1,1,1,1},3}
R{44513,0,{{3,56},{4,92}},4099,{823,828,830,1117,1409},{1372,1373,1373,1373},{1,1,1,1},1}
R{44516,0,{{2,60},{3,38},{4,92}},4099,{747,823,828,855,855,1629},{15303,15304,15304,15304},{1,1,1,1},2}
R{44517,0,{{4,92}},4099,{817,1296,1296},{13653,13654,13654,13654},{1,1,1,1},1}
R{54508,0,{{4,43},{5,92}},4099,{855,866,1312},{1398,1399,1399,1399},{1,1,1,1},1}
R{54509,0,{{2,31},{5,92}},4098,{2418,2426,2426},{15811,15812,15812,15812},{1,1,1,1},3}
R{54510,0,{{4,53},{5,92}},4099,{1280,1629,1771},{14305,14306,14306,14306},{1,1,1,1},2}
R{54516,0,{{5,92}},4099,{1193,1193,12696,12696},{14008,14009,14009,14009},{1,1,1,1},1}
R{64509,0,{{6,92}},4101,{939,1411,1443,4370,4509},{4205,4205,4205,4205},{1,1,1,1},1}
R{64510,0,{{6,92}},4101,{636,926,1443,4370,4509},{4203,4203,4203,4203},{1,1,1,1},1}
R{64511,0,{{6,92}},4101,{927,1412,1443,4370,4509},{4207,4207,4207,4207},{1,1,1,1},1}
R{64512,0,{{6,92}},4101,{919,941,1443,4370,4509},{4199,4199,4199,4199},{1,1,1,1},1}
R{64513,0,{{6,92}},4101,{920,1410,1443,4370,4509},{4201,4201,4201,4201},{1,1,1,1},1}
R{64514,0,{{6,92}},4103,{940,1133,12820},{1390,1391,1391,1391},{1,1,1,1},1}
R{64515,0,{{6,92}},4101,{922,1120,1443,4370,4509},{4209,4209,4209,4209},{1,1,1,1},1}
R{64519,0,{{6,92}},4101,{1413,1443,4368,4370,4509},{4211,4211,4211,4211},{1,1,1,1},1}
R{74506,0,{{7,92}},4103,{936,4275},{4276,4276,4276,4276},{3,3,3,3},1}
R{74507,0,{{7,92}},4098,{625,4276,4304,4382,4389,4461,4485,4571},{4279,5185,5185,5185},{1,1,1,1},1}
R{74508,0,{{7,92}},4096,{612,614,615,4375,4449,5195,5661,5680},{5676,5677,5677,5677},{1,1,1,1},4}
R{77654,0,{{6,92}},4101,{1413,1443,2507,4370,4509},{4211,4211,4211,4211},{1,1,1,1},1}
R{77655,0,{{6,92}},4101,{1410,1443,2513,4370,4509},{4201,4201,4201,4201},{1,1,1,1},4}
R{4516,0,{{0,93},{5,33}},4098,{711,718,718,718,776,1163,1163,2426},{201,201,201,201},{1,1,1,1},3}
R{4517,0,{{0,93},{5,41}},4098,{720,720,830,927,1620},{17205,17206,17206,17206},{1,1,1,1},2}
R{4518,0,{{0,93}},4099,{723,937,1415,12843},{1350,1351,1351,1351},{1,1,1,1},1}
R{4519,0,{{0,93},{1,46}},4099,{651,657,717,823,1122},{16841,16873,16873,16873},{1,1,1,1},1}
R{14522,0,{{0,19},{1,93},{6,59}},4096,{652,654,654,654,713,824,924},{16777,16791,16791,16791},{1,1,1,1},1}
R{14523,0,{{1,93},{3,58}},4098,{664,682,1764,1764},{12490,15192,15192,15192},{1,1,1,1},2}
R{14524,0,{{1,93},{2,40},{4,25}},4096,{2001,2001,2275,2823,12698},{12189,12189,12189,12189},{1,1,1,1},4}
R{14526,0,{{0,13},{1,93},{2,49}},4096,{655,716,745,914},{16653,16685,16685,16685},{1,1,1,1},1}
R{14527,0,{{1,93},{2,23}},4099,{650,665,683,12940},{1362,1363,1363,1363},{1,1,1,1},1}
R{14529,0,{{1,93},{4,47}},4096,{664,855,855,1705},{15400,15401,15401,15401},{1,1,1,1},2}
R{14531,0,{{1,93},{4,46}},4096,{664,664,682,682,745,855,1763},{14876,14878,14878,14878},{1,1,1,1},2}
R{14532,0,{{1,93}},4096,{1704},{1705,1705,1705,1705},{1,1,1,1},2}
R{24515,0,{{0,11},{2,93},{4,41}},4096,{648,657,707,747,786,816,877},{18413,18414,18414,18414},{1,1,1,1},2}
R{24516,0,{{2,93}},4096,{747,747},{13466,14616,14616,14616},{1,1,1,1},1}
R{24517,0,{{2,93},{6,41}},4096,{746,754,931,12803},{1380,1381,1381,1381},{1,1,1,1},1}
R{24519,0,{{0,52},{2,93}},4096,{668,720,745,752,752},{146,146,146,146},{1,1,1,1},3}
R{34513,0,{{3,93},{4,51}},4099,{823,828,828,828,855,1279},{14315,14316,14316,14316},{1,1,1,1},2}
R{34514,2011,{{3,93}},4098,{843,843,843,843,843,843,2145},{1417,1417,1417,1417},{18,24,30,36},2}
R{34515,0,{{1,48},{3,93}},4099,{682,682,823,828,1699,1764},{15392,15394,15394,15394},{1,1,1,1},2}
R{34516,0,{{3,93}},4098,{843,843},{1417,1417,1417,1417},{6,8,10,12},0}
R{34517,0,{{2,50},{3,93},{4,42}},4099,{828,828,855,2152,2340,2470,2476},{2449,2450,2450,2450},{1,1,1,1},3}
R{34519,0,{{3,93},{4,60}},4099,{817,855,855,1711,2825,2825},{12285,12285,12285,12285},{1,1,1,1},4}
R{44508,0,{{4,93}},4099,{1971,13197},{15869,15869,15869,15869},{1,1,1,1},2}
R{44509,0,{{4,93}},4099,{1970,13197},{15868,15868,15868,15868},{1,1,1,1},2}
R{44510,0,{{4,93}},4099,{1969,13197},{15867,15867,15867,15867},{1,1,1,1},2}
R{44514,0,{{4,93}},4099,{1972,13197},{15870,15870,15870,15870},{1,1,1,1},2}
R{44518,0,{{3,29},{4,93}},4099,{1117,1163,1163,1619,1629,1629},{15307,15308,15308,15308},{1,1,1,1},2}
R{44519,0,{{2,53},{4,93}},4099,{746,2751,2751,2824},{12192,12192,12192,12192},{1,1,1,1},4}
R{44520,0,{{3,11},{4,93}},4099,{821,850,851,1296,12475},{13939,13940,13940,13940},{1,1,1,1},1}
R{44522,0,{{4,93}},4099,{862,12830},{12879,14307,14307,14307},{1,1,1,1},1}
R{44524,0,{{3,29},{4,93}},4099,{1117,1619,1629,1629,2372,2372},{15731,15732,15732,15732},{1,1,1,1},3}
R{54512,0,{{4,58},{5,93}},4099,{862,1279,1841},{15406,15407,15407,15407},{1,1,1,1},2}
R{54513,0,{{5,93}},4099,{1976,12564},{14494,14494,14494,14494},{1,1,1,1},2}
R{54518,0,{{5,93}},4099,{648,850,851,1193,1193},{13878,13879,13879,13879},{1,1,1,1},1}
R{54520,0,{{5,93},{6,41}},4099,{790,1163,1618,1622,1626},{14852,14853,14853,14853},{1,1,1,1},2}
R{64521,0,{{6,93}},4103,{940,1133,12692},{1388,1389,1389,1389},{1,1,1,1},1}
R{64522,0,{{6,93}},4101,{1443,1617,4370,5123,5165},{5253,5253,5253,5253},{1,1,1,1},2}
R{64523,0,{{6,93}},4097,{936,4509,16849},{16861,16895,16895,16895},{1,1,1,1},1}
R{64527,0,{{6,93}},4098,{842,842,842,842,842,842,913,913},{4213,4213,4213,4213},{1,1,1,1},1}
R{64528,0,{{6,93},{7,43}},4099,{622,627,636,1443,4509},{4153,4153,4153,4153},{1,2,3,4},1}
R{74513,0,{{7,93}},4096,{610,615,626,633,936,4378,5457},{4584,4345,4345,4345},{1,1,1,1},3}
R{74514,0,{{7,93}},4099,{615,621,4356,4366,4390,4548},{5166,5166,5167,5167},{6,12,6,12},2}
R{74515,2040,{{7,93}},4099,{620,1652,4485,4509,5164},{5178,5179,5179,5179},{2,2,3,4},2}
R{74517,0,{{7,93}},4096,{610,615,626,633,936,4378,4384},{4584,4345,4345,4345},{1,1,1,1},2}
R{74518,2040,{{7,93}},4099,{620,624,1652,4318,4509},{5151,5160,5160,5160},{1,1,1,1},2}
R{4521,0,{{0,94}},4098,{723,937,1415,12974},{1352,1353,1353,1353},{1,1,1,1},1}
R{4522,0,{{0,94},{2,41},{6,52}},4097,{717,719,752,834,913,937,1110,5120},{195,195,195,195},{1,1,1,1},2}
R{4523,0,{{0,94},{1,31}},4098,{653,711,711},{17102,17568,17568,17568},{1,1,1,1},1}
R{14521,0,{{1,94}},4096,{1286,16470},{17625,17625,17625,17625},{1,1,1,1},2}
R{14534,0,{{1,94},{2,23}},4099,{650,665,12684},{1358,1359,1359,1359},{1,1,1,1},1}
R{14535,0,{{1,94}},4099,{655,655},{683,683,683,683},{1,2,3,4},1}
R{14536,0,{{1,94},{2,51},{4,49}},4099,{665,665,745,914,1629,1699,1699},{14848,14849,14849,14849},{1,1,1,1},2}
R{14537,0,{{1,94}},4096,{664,664,1705,12958},{15339,15340,15340,15340},{1,1,1,1},2}
R{14538,1994,{{1,94}},4099,{655,655,655,655,655,655,2143},{683,683,683,683},{3,6,9,12},2}
R{14542,0,{{1,94}},4096,{655,655,745,854,914},{16547,17657,17657,17657},{1,1,1,1},0}
R{24521,0,{{0,54},{1,60},{2,94}},4096,{651,651,657,720,744,877,2275,2304},{18439,18440,18440,18440},{1,1,1,1},3}
R{24523,0,{{0,37},{2,94},{3,45}},4096,{653,671,717,746,754,810,810,1996},{187,187,187,187},{1,1,1,1},2}
R{24524,0,{{2,94},{4,46}},4096,{879,2850,18405},{18873,18874,18874,18874},{1,1,1,1},4}
R{24527,0,{{0,19},{1,51},{2,94}},4096,{654,654,713,747,786,824},{18058,18059,18059,18059},{1,1,1,1},2}
R{24528,0,{{2,94},{6,41}},4096,{746,746,931,931,12931},{1382,1383,1383,1383},{1,1,1,1},1}
R{34523,0,{{3,94},{4,26}},4099,{821,828,828,829,829,851},{14301,14302,14302,14302},{1,1,1,1},1}
R{34525,0,{{1,45},{3,94},{4,45}},4099,{664,664,682,819,855,1764},{13957,14882,14882,14882},{1,1,1,1},2}
R{34526,0,{{3,94}},4099,{821,13881},{13910,13949,13949,13949},{1,1,1,1},1}
R{34528,0,{{3,94}},4099,{816,830,830},{13587,13627,13627,13627},{1,1,1,1},1}
R{44525,0,{{4,94}},4099,{862,12958},{12957,14188,14188,14188},{1,1,1,1},1}
R{44526,0,{{3,11},{4,94}},4099,{821,850,851,1277,12987},{14189,14190,14190,14190},{1,1,1,1},1}
R{44527,0,{{1,31},{3,21},{4,94}},4101,{666,823,851,855,855,913,1117,1117},{14372,14373,14373,14373},{1,1,1,1},1}
R{54523,0,{{5,94},{6,42}},4098,{1618,2460,2475,2475,17316},{319,319,319,319},{1,1,1,1},3}
R{54524,0,{{4,44},{5,94}},4099,{855,855,866,1312},{1402,1403,1403,1403},{1,1,1,1},0}
R{54526,0,{{5,94}},4098,{1517},{1458,1458,1458,1458},{1,1,1,1},1}
R{54527,0,{{4,52},{5,94}},4099,{866,1629,1771},{14823,14824,14824,14824},{1,1,1,1},2}
R{64529,0,{{1,34},{2,18},{6,94}},4096,{650,651,947,947,17316},{17342,17342,17342,17342},{6,8,10,12},1}
R{64530,0,{{4,1},{6,94}},4099,{850,1656,4145,4145,4145,4145},{16249,16249,16249,16249},{1,1,1,1},4}
R{64531,0,{{6,94}},4103,{940,1133,12948},{1392,1393,1393,1393},{1,1,1,1},1}
R{74519,0,{{7,94}},4096,{615,616,618,936,4362,4386,4389,5152},{5146,5156,5156,5156},{1,1,1,1},2}
R{74520,0,{{7,94}},4096,{626,1475,4373,4388,4509,5450,5455},{4297,4297,4297,4297},{1,1,1,1},3}
R{74521,0,{{7,94}},4096,{626,1475,4361,4373,4388,4480,4509},{4297,4297,4297,4297},{1,1,1,1},1}
R{74523,0,{{7,94}},4096,{620,624,936,4276,4509},{4277,4278,4278,4278},{4,1,2,2},1}
R{74524,0,{{7,94}},4096,{615,616,626,936,4387,4389,5667,5680},{5685,5685,5685,5685},{2,4,6,8},4}
R{4528,1986,{{0,95}},4098,{729,729,729,1657},{730,730,730,730},{3,6,9,12},3}
R{4529,0,{{0,95},{2,44},{3,55}},4099,{745,823,1462,1462,1462,1991},{127,127,127,127},{1,1,1,1},3}
R{4530,0,{{0,95},{2,39}},4098,{704,752,1414,1414,1415,17152},{18142,18143,18143,18143},{1,1,1,1},1}
R{4531,0,{{0,95},{2,5}},4099,{717,717,717,1588,1588,1588},{77,77,77,77},{1,1,1,1},1}
R{14540,0,{{0,41},{1,95},{2,60}},4096,{655,655,719,791,812,2152,2275,2275},{17727,17728,17728,17728},{1,1,1,1},3}
R{14544,0,{{0,43},{1,95},{2,44}},4096,{652,654,654,719,745,914},{16707,18197,18197,18197},{1,1,1,1},1}
R{14545,0,{{1,95},{2,60},{4,35}},4099,{664,669,745,763,914,1304,1629,1699},{14416,14417,14417,14417},{1,1,1,1},2}
R{14547,0,{{1,95},{2,52},{3,41}},4096,{655,664,664,745,821,828,855,914},{15330,15332,15332,15332},{1,1,1,1},2}
R{14548,0,{{1,95},{2,26}},4096,{648,661,665,683,850},{1354,1355,1355,1355},{1,1,1,1},1}
R{14549,0,{{1,95}},4096,{664,1705,12702},{14010,14011,14011,14011},{1,1,1,1},2}
R{14550,0,{{1,95},{2,40}},4096,{2001,2001,2275,2275,2823},{12117,12117,12117,12117},{1,1,1,1},4}
R{14553,0,{{1,95},{2,18}},4099,{661,665,665,715,850},{12309,12358,12358,12358},{1,1,1,1},1}
R{24530,0,{{2,95}},4099,{794,13447},{13452,13308,13308,13308},{1,1,1,1},1}
R{24531,0,{{2,95}},4099,{787,13447},{13450,13306,13306,13306},{1,1,1,1},1}
R{24532,0,{{2,95}},4099,{786,13447},{13449,13305,13305,13305},{1,1,1,1},1}
R{24533,0,{{2,95}},4099,{785,13447},{13448,13304,13304,13304},{1,1,1,1},1}
R{24534,0,{{2,95}},4099,{812,13447},{13462,13310,13310,13310},{1,1,1,1},1}
R{24536,0,{{2,95}},4099,{813,13447},{13463,13311,13311,13311},{1,1,1,1},1}
R{24538,0,{{2,95}},4099,{804,13447},{13451,13307,13307,13307},{1,1,1,1},1}
R{24540,0,{{2,95},{3,60}},4099,{752,786,794,823,823,828,828,1714},{14414,14415,14415,14415},{1,1,1,1},2}
R{24542,0,{{2,95}},4099,{789,13447},{13453,13309,13309,13309},{1,1,1,1},1}
R{34530,0,{{3,95}},4099,{1713,1713,1713},{1714,1714,1714,1714},{1,1,1,1},2}
R{34531,0,{{2,45},{3,95},{4,31}},4099,{828,828,2152,2340,2340,2473,2476},{2455,2456,2456,2456},{1,1,1,1},3}
R{34532,0,{{3,95}},4102,{821,828,829,829,829,830,1278,1278},{14384,14385,14385,14385},{1,1,1,1},1}
R{34533,0,{{3,95}},4099,{820,821,822,823,1163,1163},{13212,13188,13188,13188},{1,1,1,1},1}
R{34534,0,{{1,45},{3,95},{4,43}},4099,{664,664,680,819,855,1132},{14819,14820,14820,14820},{1,1,1,1},1}
R{34535,0,{{3,95}},4099,{844,12469},{13950,13951,13951,13951},{1,1,1,1},1}
R{34536,0,{{1,40},{2,10},{3,95}},4099,{664,664,2275,2825,2825},{12249,12249,12249,12249},{1,1,1,1},4}
R{44528,0,{{4,95}},4097,{820,851,861,861,1122},{13918,13919,13919,13919},{1,1,1,1},1}
R{44529,0,{{3,33},{4,95}},4099,{1117,1163,1163,1619,1619,1623,1629},{15157,15158,15158,15158},{1,1,1,1},2}
R{44530,0,{{4,95}},4099,{817,2523,2523},{16233,16234,16234,16234},{1,1,1,1},4}
R{44531,0,{{4,95}},4097,{2169,2287},{16212,16216,16216,16216},{1,1,1,1},3}
R{44532,0,{{3,33},{4,95}},4099,{1117,1619,1619,1623,1629,2372,2372},{16104,16105,16105,16105},{1,1,1,1},3}
R{44534,0,{{2,57},{4,95}},4099,{669,746,2751,2824},{12264,12264,12264,12264},{1,1,1,1},4}
R{54528,0,{{5,95}},4099,{850,851,851,1193,1193,1193,1193},{13789,13790,13790,13790},{1,1,1,1},1}
R{54529,0,{{4,15},{5,95}},4099,{821,1586,1587,12824},{12821,14313,14313,14313},{1,1,1,1},1}
R{54531,0,{{4,54},{5,95}},4099,{823,862,866,1841},{14055,14056,14056,14056},{1,1,1,1},2}
R{54532,0,{{4,50},{5,95}},4099,{506,927,1622,1680,1719},{15309,15310,15310,15310},{1,1,1,1},2}
R{64534,0,{{6,95}},4101,{638,638,638,638,1133,4449,4509},{4124,4125,4126,4127},{1,1,1,1},1}
R{64535,0,{{6,95}},4101,{1520,1521},{1468,1468,1468,1468},{1,1,1,1},1}
R{64536,0,{{2,48},{6,95}},4096,{746,947},{17300,17300,17300,17300},{33,66,99,99},2}
R{74525,0,{{7,95}},4096,{619,623,626,633,936,4272,4389,4444},{4350,4350,4350,4350},{1,1,1,1},1}
R{74526,0,{{4,1},{7,95}},4099,{879,1656,4303,4303,4303,4303},{16227,16227,16227,16227},{1,1,1,1},3}
R{74527,0,{{0,15},{7,95}},4096,{627,704,936,1471,4359,4450,4509},{4271,4271,4271,4271},{3,6,9,12},1}
R{74528,0,{{7,95}},4096,{626,633,936,2214,2237,4387,5564,5568},{5602,5603,5603,5603},{1,1,1,1},3}
R{4534,0,{{0,96}},4098,{720,723,937,1415,12715},{1348,1349,1349,1349},{1,1,1,1},1}
R{4535,0,{{0,96},{2,23}},4098,{718,790,823,937,1134,1134,1414,1447},{139,139,139,139},{1,1,1,1},1}
R{4536,0,{{0,96},{1,35}},4099,{662,662,717,717,717,730,1762,1762},{148,148,148,148},{1,1,1,1},3}
R{4537,0,{{0,96}},4101,{1446},{1448,1448,1448,1448},{4,6,8,10},1}
R{14557,0,{{1,96},{4,38}},4096,{665,682,682,823,855,1763,1773,1773},{14437,14439,14439,14439},{1,1,1,1},2}
R{14558,0,{{1,96}},4099,{2303,2303,16166},{16161,16163,16163,16163},{1,1,1,1},3}
R{14559,0,{{1,96},{2,55}},4096,{648,664,747,850,1705},{13887,13888,13888,13888},{1,1,1,1},2}
R{14562,0,{{1,96},{2,30},{3,48}},4099,{650,665,683,823,830,850,1274,12556},{1356,1357,1357,1357},{1,1,1,1},1}
R{24543,0,{{2,96}},4096,{1670,18413},{18415,18415,18415,18415},{1,1,1,1},2}
R{24548,0,{{2,96}},4096,{1677,13466},{14656,14656,14656,14656},{1,1,1,1},2}
R{24549,0,{{0,59},{1,42},{2,96}},4099,{664,720,752,752,754,1465,1465,1465},{33,33,33,33},{1,1,1,1},1}
R{24550,0,{{2,96},{6,44}},4096,{746,746,931,12675},{1378,1379,1379,1379},{1,1,1,1},1}
R{34541,0,{{1,41},{3,96},{4,35}},4099,{664,816,828,828,850,855,1764},{12847,15398,15398,15398},{1,1,1,1},2}
R{34543,0,{{3,96}},4099,{821,957,2856,13568},{19240,19242,19242,19242},{1,1,1,1},4}
R{34545,0,{{3,96}},4099,{823,823,828,834,1769},{14875,14877,14877,14877},{1,1,1,1},2}
R{34546,0,{{3,96}},4099,{823,827,830,834,1313},{1368,1369,1369,1369},{1,1,1,1},1}
R{34547,0,{{2,43},{3,96},{4,30}},4099,{761,821,828,829,829,830,830,851},{14380,14381,14381,14381},{1,1,1,1},1}
R{44535,0,{{2,45},{4,96}},4099,{745,798,823,823,2166,2289,2340,2340},{147,147,147,147},{1,1,1,1},3}
R{44536,0,{{3,42},{4,96}},4102,{821,829,830,850,850,1117,1278},{14116,14125,14125,14125},{1,1,1,1},1}
R{44537,0,{{2,46},{3,41},{4,96}},4099,{745,790,823,828,855,1680},{14846,14847,14847,14847},{1,1,1,1},2}
R{54536,0,{{4,53},{5,96}},4099,{866,1629,1629,1771},{14186,14187,14187,14187},{1,1,1,1},2}
R{54537,0,{{5,96}},4099,{1473,1473,12696,12696},{12751,12717,12717,12717},{1,1,1,1},1}
R{54538,0,{{5,96}},4099,{851,908,908},{12385,12386,12386,12386},{1,1,1,1},1}
R{54539,0,{{5,96}},4098,{5466,5466},{15813,15814,15814,15814},{1,1,1,1},4}
R{54540,0,{{4,15},{5,96}},4099,{821,1586,2172,12824},{15615,15616,15616,15616},{1,1,1,1},3}
R{64540,0,{{6,96}},4103,{940,1133,12436},{1384,1385,1385,1385},{1,1,1,1},1}
R{64541,0,{{6,96}},4096,{1310,4149},{1227,1227,1227,1227},{9,12,12,12},1}
R{74531,2041,{{7,96}},4096,{612,614,633,936,1590,1776,4272,5194},{5211,5211,5212,5212},{2,4,2,4},2}
R{74532,0,{{7,96}},4096,{610,621,625,1111,4370,4386,4403,4509},{4542,5180,5180,5180},{1,1,1,1},1}
R{4541,0,{{0,97},{5,55}},4098,{730,730,927,2168,2288},{18695,18701,18701,18701},{1,1,1,1},3}
R{4544,0,{{0,97}},4099,{720,723,937,1415,12459},{1344,1345,1345,1345},{1,1,1,1},1}
R{4545,0,{{0,97}},4101,{722},{1444,1444,1444,1444},{4,8,10,12},1}
R{14566,0,{{0,44},{1,97},{4,48}},4096,{655,655,655,655,655,655,717,1122},{16597,16955,16955,16955},{1,1,1,1},1}
R{14572,0,{{1,97},{2,60},{4,30}},4096,{851,851,2001,2001,2275,2823},{12225,12225,12225,12225},{1,1,1,1},4}
R{14574,0,{{1,97},{2,58}},4096,{664,665,745,855,914},{12804,14312,14312,14312},{1,1,1,1},1}
R{14577,0,{{1,97}},4096,{1285,16547},{17703,17703,17703,17703},{1,1,1,1},2}
R{14579,0,{{1,97}},4096,{1284,16659},{17949,17949,17949,17949},{1,1,1,1},2}
R{14580,0,{{1,97}},4096,{1466,1466},{1467,1467,1467,1467},{1,1,1,1},1}
R{14581,0,{{1,97}},4096,{1286,16423},{18361,18361,18361,18361},{1,1,1,1},2}
R{14582,0,{{1,97},{2,59},{4,39}},4096,{664,664,682,747,855,855,1704,1705},{14382,14383,14383,14383},{1,1,1,1},2}
R{14583,0,{{1,97}},4096,{1285,17038},{17470,17470,17470,17470},{1,1,1,1},2}
R{24551,0,{{1,58},{2,97}},4099,{665,745,752,12383},{12387,12388,12388,12388},{1,1,1,1},1}
R{24553,0,{{2,97}},4096,{1676,18058},{18060,18060,18060,18060},{1,1,1,1},2}
R{24554,0,{{1,51},{2,97},{6,48}},4096,{648,664,745,754,762,850,931},{1374,1375,1375,1375},{1,1,1,1},1}
R{24555,0,{{1,41},{2,97}},4096,{2275,2302,2419,2419,2419},{145,145,145,145},{1,1,1,1},3}
R{34548,0,{{3,97}},4099,{823,823,828,830,1769},{15391,15393,15393,15393},{1,1,1,1},2}
R{34549,0,{{1,52},{3,97},{4,48}},4099,{664,666,821,828,855,855,1764,1764},{12618,14442,14442,14442},{1,1,1,1},2}
R{34550,0,{{3,97},{4,60}},4099,{2275,2756,2825,2825},{12141,12141,12141,12141},{1,1,1,1},4}
R{34551,0,{{3,97}},4099,{823,828,828,830,1409},{1370,1371,1371,1371},{1,1,1,1},1}
R{34553,0,{{1,41},{3,97},{4,35}},4099,{664,816,828,828,850,855,1132},{14299,14300,14300,14300},{1,1,1,1},1}
R{34554,0,{{2,51},{3,97},{4,46}},4099,{828,828,828,2152,2340,2340,2471,2476},{2451,2452,2452,2452},{1,1,1,1},3}
R{44538,0,{{1,60},{4,97}},4099,{669,2751,2824},{12120,12120,12120,12120},{1,1,1,1},4}
R{44539,2018,{{4,97}},4103,{635,635,635,1516,1516,1516,2129,4509},{1459,1459,1459,1459},{3,3,3,3},2}
R{44540,0,{{3,54},{4,97}},4099,{855,1117,1629,1629,2372,2372,2372,2372},{15645,15646,15646,15646},{1,1,1,1},3}
R{44541,0,{{4,97}},4103,{635,1516,4509},{1459,1459,1459,1459},{1,1,1,1},0}
R{44542,0,{{3,54},{4,97}},4099,{855,1117,1163,1163,1163,1163,1629,1629},{14319,14320,14320,14320},{1,1,1,1},2}
R{44543,0,{{4,97}},4099,{862,12447},{12445,13938,13938,13938},{1,1,1,1},1}
R{44544,0,{{3,11},{4,97}},4099,{821,1276,1296,12731},{14826,14827,14827,14827},{1,1,1,1},1}
R{44545,0,{{4,97}},4103,{695,1516,4509},{1459,1459,1459,1459},{1,1,1,1},0}
R{54541,0,{{5,97}},4099,{821,1586,1587,12696},{12693,14829,14829,14829},{1,1,1,1},1}
R{54542,0,{{4,46},{5,97}},4099,{506,927,1117,1618,1680,1718},{14321,14322,14322,14322},{1,1,1,1},2}
R{54543,0,{{5,97}},4099,{1312,12452},{1394,1395,1395,1395},{1,1,1,1},1}
R{54544,0,{{4,55},{5,97}},4099,{823,862,862,866,1841},{15345,15346,15346,15346},{1,1,1,1},2}
R{54545,0,{{5,97}},4099,{648,850,851,1473,1473},{13846,12461,12461,12461},{1,1,1,1},1}
R{64542,0,{{6,97}},4102,{821,846,846,1109,4164},{4257,4257,4257,4257},{33,66,99,99},1}
R{64543,0,{{6,97}},4097,{936,4509,12310},{12305,12357,12357,12357},{1,1,1,1},1}
R{74535,0,{{3,50},{7,97}},4096,{829,936,2213,2236,2554,4432,5568,5651},{5683,5683,5683,5683},{1,1,1,1},4}
R{74536,0,{{7,97}},4096,{614,616,638,936,4362,4385,4386,4441},{4353,4353,4353,4353},{1,2,3,4},1}
R{4547,0,{{0,98},{2,10}},4099,{650,717,717,717,719,719,1447,1447},{76,76,76,76},{1,1,1,1},1}
R{4548,0,{{0,98},{2,58}},4099,{711,711,711,711,1887,2418,2419,2419},{124,124,124,124},{1,1,1,1},3}
R{4549,0,{{0,98}},4099,{719,719,720,720,927},{17364,17837,17837,17837},{1,1,1,1},1}
R{14585,0,{{1,98},{2,60}},4096,{648,664,665,745,850,914},{12420,13941,13941,13941},{1,1,1,1},1}
R{14590,0,{{1,98}},4096,{655,655,655,1637},{16579,17712,17712,17712},{1,1,1,1},2}
R{14591,0,{{1,98},{2,49}},4096,{655,655,655,745,914},{17038,17460,17460,17460},{1,1,1,1},1}
R{14592,0,{{1,98}},4096,{655,655,664,932},{16423,17518,17518,17518},{1,1,1,1},3}
R{14593,0,{{1,98},{2,60}},4096,{668,2001,2152,2275,2468},{2445,2446,2446,2446},{1,1,1,1},3}
R{24556,0,{{2,98}},4096,{1255,2275,2418},{207,207,207,207},{1,1,1,1},3}
R{24557,0,{{2,98}},4096,{1256,2275,2418},{208,208,208,208},{1,1,1,1},3}
R{24558,0,{{2,98}},4096,{1262,2275,2418},{214,214,214,214},{1,1,1,1},3}
R{24559,0,{{2,98},{6,59}},4096,{746,747,754,762,931,931,931,12547},{1376,1377,1377,1377},{1,1,1,1},1}
R{24560,0,{{2,98}},4096,{1258,2275,2418},{210,210,210,210},{1,1,1,1},3}
R{24561,0,{{2,98}},4096,{1261,2275,2418},{213,213,213,213},{1,1,1,1},3}
R{24562,0,{{2,98}},4096,{739,2228,2228,2228},{2275,2275,2275,2275},{1,1,1,1},3}
R{24563,0,{{2,98}},4096,{1259,2275,2418},{211,211,211,211},{1,1,1,1},3}
R{24564,0,{{2,98}},4096,{1260,2275,2418},{212,212,212,212},{1,1,1,1},3}
R{24565,0,{{2,98}},4096,{1257,2275,2418},{209,209,209,209},{1,1,1,1},3}
R{34555,0,{{3,98}},4099,{816,816,816,821,821,1294},{2705,2705,2705,2705},{1,1,1,1},4}
R{34556,0,{{3,98}},4099,{821,830,12995},{14196,14197,14197,14197},{1,1,1,1},1}
R{34557,0,{{2,24},{3,98},{4,26}},4099,{798,798,823,829,830,850},{14078,14079,14079,14079},{1,1,1,1},1}
R{44546,0,{{4,98}},4103,{695,874,4509},{875,875,875,875},{1,1,1,1},2}
R{44547,0,{{4,98}},4103,{635,874,4509},{875,875,875,875},{1,1,1,1},2}
R{44548,0,{{3,11},{4,98}},4099,{821,849,858,1277,12859},{14310,14311,14311,14311},{1,1,1,1},1}
R{44549,2018,{{4,98}},4103,{635,635,635,874,874,874,2129,4509},{875,875,875,875},{3,3,3,3},2}
R{44550,0,{{4,98}},4099,{674,851,851,1277},{14191,14192,14192,14192},{1,1,1,1},1}
R{54547,0,{{5,98}},4099,{821,1586,2172,12696},{14949,14950,14950,14950},{1,1,1,1},3}
R{54548,0,{{5,98}},4099,{1771,12452},{13936,13937,13937,13937},{1,1,1,1},2}
R{54549,0,{{5,98}},4098,{2168,2168},{15780,15781,15781,15781},{1,1,1,1},3}
R{54551,0,{{5,98}},4099,{2172,2304},{15539,15540,15540,15540},{1,1,1,1},3}
R{54558,0,{{4,41},{5,98}},4103,{850,855,909,913},{13920,13921,13921,13921},{1,1,1,1},1}
R{64544,0,{{6,98}},4103,{2361,2365,17727},{17733,17734,17734,17734},{1,1,1,1},3}
R{64545,0,{{6,98}},4102,{914,936,942,1108},{4149,4149,4149,4149},{1,2,3,4},1}
R{64546,0,{{6,98}},4103,{1133,2361,17727},{17735,17736,17736,17736},{1,1,1,1},3}
R{74539,0,{{7,98}},4098,{612,633,936,1555,4273,4387,4390,5650},{5701,5702,5702,5702},{1,1,1,1},4}
R{74540,0,{{7,98}},4096,{614,617,619,626,4272,4382,4387,4509},{4549,4549,4549,4549},{1,1,1,1},1}
R{4551,0,{{0,99},{1,47},{2,53}},4098,{654,745,771,771,914,1762,1762,1813},{17590,17591,17591,17591},{1,1,1,1},2}
R{4552,0,{{0,99}},4098,{1464},{1462,1462,1462,1462},{1,2,3,4},1}
R{4553,1986,{{0,99}},4098,{1464,1464,1464,1657},{1462,1462,1462,1462},{3,6,9,12},2}
R{4554,0,{{0,99},{4,41}},4098,{720,720,723,723,855,937,1415,12587},{1346,1347,1347,1347},{1,1,1,1},1}
R{14594,0,{{1,99}},4096,{643,685,685,1469},{686,686,686,686},{1,1,1,1},3}
R{14595,0,{{0,33},{1,99},{2,52}},4096,{654,655,655,717,745,914},{16659,17935,17935,17935},{1,1,1,1},1}
R{14596,0,{{1,99},{2,60}},4096,{648,668,879,2001,2275,2465},{2439,2440,2440,2440},{1,1,1,1},3}
R{14597,0,{{1,99}},4096,{652,718,1469},{1461,1461,1461,1461},{1,1,1,1},1}
R{14598,0,{{1,99},{2,30}},4096,{686,2001,2303,2418},{317,317,317,317},{1,1,1,1},3}
R{14599,0,{{1,99}},4096,{1287,18223},{18225,18225,18225,18225},{1,1,1,1},2}
R{14600,0,{{0,48},{1,99},{2,51}},4096,{655,655,655,719,745,797,797,914},{18223,18224,18224,18224},{1,1,1,1},2}
R{24552,0,{{2,99}},4096,{747,2275},{15771,15772,15772,15772},{1,1,1,1},3}
R{24567,0,{{2,99}},4099,{813,13498},{13463,14624,14624,14624},{1,1,1,1},1}
R{24568,0,{{2,99}},4099,{812,13498},{13462,14623,14623,14623},{1,1,1,1},1}
R{24569,0,{{2,99}},4099,{787,13498},{13450,14619,14619,14619},{1,1,1,1},1}
R{24570,0,{{2,99}},4099,{804,13498},{13451,14620,14620,14620},{1,1,1,1},1}
R{24571,0,{{2,99}},4099,{785,13498},{13448,14617,14617,14617},{1,1,1,1},1}
R{24572,0,{{2,99}},4099,{794,13498},{13452,14621,14621,14621},{1,1,1,1},1}
R{24573,0,{{2,99}},4099,{786,13498},{13449,14618,14618,14618},{1,1,1,1},1}
R{24574,0,{{2,99}},4099,{789,13498},{13453,14622,14622,14622},{1,1,1,1},1}
R{24575,0,{{1,53},{2,99}},4096,{655,655,745,746,804,914},{16520,17656,17656,17656},{1,1,1,1},1}
R{34559,0,{{1,52},{3,99},{4,48}},4099,{664,666,821,828,855,855,1132,1132},{14376,14377,14377,14377},{1,1,1,1},1}
R{34560,0,{{2,55},{3,99},{4,33}},4099,{813,813,828,879,2340,2472,2476},{2453,2454,2454,2454},{1,1,1,1},3}
R{34562,0,{{3,99}},4099,{821,823,2166,2166,2287,2304},{15891,15892,15892,15892},{1,1,1,1},3}
R{44551,0,{{3,51},{4,99},{5,60}},4099,{1117,1117,1163,1163,1615,1623,1629,1629},{14418,14419,14419,14419},{1,1,1,1},2}
R{44552,0,{{4,99}},4099,{862,12702},{12701,14825,14825,14825},{1,1,1,1},1}
R{44554,0,{{3,55},{4,99}},4099,{823,828,855,1163,1767},{15329,15331,15331,15331},{1,1,1,1},2}
R{44555,0,{{4,99}},4101,{913,1117,1297,14372},{13816,13817,13817,13817},{1,1,1,1},1}
R{44556,0,{{3,54},{4,99},{5,60}},4099,{1117,1117,1615,1623,1629,1629,2372,2372},{14566,14567,14567,14567},{1,1,1,1},3}
R{54552,0,{{5,99}},4098,{903,903},{13467,14627,14627,14627},{1,1,1,1},1}
R{54553,0,{{5,99}},4099,{821,1586,1587,12952},{12949,14194,14194,14194},{1,1,1,1},1}
R{54554,0,{{4,55},{5,99},{6,44}},4099,{506,795,848,903,1163,1622,1626,1680},{14420,14421,14421,14421},{1,1,1,1},2}
R{54556,0,{{1,47},{4,52},{5,99}},4099,{664,823,855,862,1841},{15209,15210,15210,15210},{1,1,1,1},2}
R{54557,0,{{5,99}},4099,{850,851,851,1473,1473,1473,1473},{12621,12589,12589,12589},{1,1,1,1},1}
R{54560,0,{{1,39},{2,40},{5,99}},4096,{652,745,914,2359,2371},{18030,18031,18031,18031},{1,1,1,1},3}
R{54561,0,{{4,41},{5,99}},4103,{850,855,905,913},{13920,13921,13921,13921},{1,1,1,1},1}
R{64548,0,{{6,99}},4103,{940,1133,1133,12564},{1386,1387,1387,1387},{1,1,1,1},1}
R{64551,0,{{6,99}},4096,{744,813,2475,2475},{368,368,368,368},{1,1,1,1},4}
R{64552,0,{{6,99}},4103,{914,944,945,1519,4509},{4246,4246,4246,4246},{1,1,1,1},1}
R{74541,0,{{7,99}},4103,{920,1444,4273,4378,4509},{4234,4234,4234,4234},{1,1,1,1},1}
R{74543,0,{{7,99}},4096,{627,628,1471,1472,1524,4509},{4270,4270,4270,4270},{9,12,12,12},1}
R{4555,0,{{0,100}},4098,{726,17569},{17596,17596,17596,17596},{1,1,1,1},2}
R{4557,0,{{0,100},{1,60},{2,60}},4096,{654,715,715,747,786},{18105,18106,18106,18106},{1,1,1,1},2}
R{4558,0,{{0,100},{1,60},{2,57}},4098,{655,715,745,791,823},{16840,16894,16894,16894},{1,1,1,1},1}
R{4560,0,{{0,100},{1,51},{5,60}},4098,{654,717,719,721,932,1282,1841},{17213,17214,17214,17214},{1,1,1,1},2}
R{4561,0,{{0,100},{1,60}},4098,{655,711,711},{17569,17570,17570,17570},{1,1,1,1},1}
R{14604,0,{{1,100},{2,60}},4096,{668,668,2001,2001,2275,2275,2823},{12153,12153,12153,12153},{1,1,1,1},4}
R{14606,0,{{1,100},{2,60}},4096,{653,653,653,653,659,1163,1711,2275},{321,321,321,321},{1,1,1,1},3}
R{14607,0,{{1,100}},4096,{655,745,812},{16461,18022,18022,18022},{1,1,1,1},2}
R{14608,0,{{0,51},{1,100},{2,29}},4096,{650,654,654,655,717},{17252,18147,18147,18147},{1,1,1,1},1}
R{14610,0,{{1,100}},4096,{1285,16597},{16954,16954,16954,16954},{1,1,1,1},2}
R{14611,0,{{1,100},{2,59}},4096,{664,664,665,745,855,855,914},{12932,14193,14193,14193},{1,1,1,1},1}
R{14612,0,{{0,44},{1,100},{4,51}},4096,{650,654,655,655,657,720,818,877},{18431,18432,18432,18432},{1,1,1,1},2}
R{24577,0,{{2,100}},4096,{745,745,745,761,762,762,1445,13087},{13097,13162,13162,13162},{1,1,1,1},1}
R{24578,0,{{2,100}},4096,{745,746,747,812,813,914,1271,4570},{18168,18169,18169,18169},{1,1,1,1},1}
R{24580,0,{{2,100}},4099,{1271,13466},{15803,15804,15804,15804},{1,1,1,1},3}
R{24582,0,{{2,100}},4099,{2359,13466},{15805,15806,15806,15806},{1,1,1,1},3}
R{34563,0,{{3,100},{4,41},{6,20}},4102,{760,822,828,829,1767,1769,2113,2476},{11310,11311,11311,11311},{1,1,1,1},4}
R{34566,0,{{2,60},{3,100},{4,60}},4099,{744,760,862,1279,2275,2756,2825,2825},{12177,12177,12177,12177},{1,1,1,1},4}
R{34567,0,{{3,100},{4,60}},4099,{761,823,828,828,830,851,862,1409},{1366,1367,1367,1367},{1,1,1,1},1}
R{34568,0,{{2,60},{3,100},{4,60}},4099,{821,1764,1997,1998,2170,2275,2330,2340},{14539,14540,14540,14540},{1,1,1,1},3}
R{34571,0,{{3,100}},4099,{822,823,823,828,828,830,1769,1769},{14436,14438,14438,14438},{1,1,1,1},2}
R{35001,0,{{3,100}},4099,{821,1132,13629},{13656,13657,13657,13657},{1,1,1,1},1}
R{44558,0,{{3,31},{4,100}},4099,{821,827,830,849,851,1276,1296,12603},{13814,13815,13815,13815},{1,1,1,1},1}
R{44561,0,{{1,60},{4,100},{5,40}},4099,{669,754,1312,2712,2751,2751,2824},{12156,12156,12156,12156},{1,1,1,1},4}
R{44563,0,{{2,41},{4,100}},4099,{745,862,1122,14284},{12573,14391,14391,14391},{1,1,1,1},1}
R{54559,0,{{5,100}},4099,{821,1586,2172,12952},{15703,15704,15704,15704},{1,1,1,1},3}
R{54562,0,{{4,41},{5,100}},4099,{855,855,887,1311,1312},{1396,1397,1397,1397},{1,1,1,1},1}
R{54563,0,{{5,100}},4098,{850,1586,1587},{12437,13944,13944,13944},{1,1,1,1},1}
R{54564,0,{{5,100}},4098,{1518},{1463,1463,1463,1463},{1,1,1,1},1}
R{54569,0,{{4,58},{5,100}},4099,{1629,1629,1771,1816},{14389,14390,14390,14390},{1,1,1,1},2}
R{55001,0,{{5,100}},4098,{879,1586,2172},{16073,16074,16074,16074},{1,1,1,1},3}
R{64553,0,{{6,100}},4101,{622,622,622,935,935,953,1124,4509},{4140,4141,4142,4143},{1,1,1,1},1}
R{64554,0,{{2,60},{6,100}},4096,{2275,2460,2460,2460},{318,318,318,318},{1,1,1,1},3}
R{65002,0,{{6,100}},4102,{914,930,942,1592},{17884,17884,17884,17884},{1,2,3,4},1}
R{74551,0,{{7,100}},4101,{4273,4274,4370,4508,4509},{4235,4235,4235,4235},{1,1,1,1},1}
R{75001,0,{{7,100}},4096,{612,1475,1555,4272,4389,4390,4509},{4298,4298,4298,4298},{1,1,1,1},1}
R{15001,0,{{1,101},{2,60}},4096,{668,2001,2001,2152,2152,2275,2469},{2447,2448,2448,2448},{1,1,1,1},3}
R{15005,0,{{1,101},{2,60}},4096,{666,666,667,667,668,754,794,2275},{332,332,332,332},{1,1,1,1},4}
R{25001,0,{{0,41},{1,43},{2,101}},4096,{653,653,654,719,745,798,2275,2275},{18482,18483,18483,18483},{1,1,1,1},3}
R{45001,0,{{1,60},{2,60},{4,101}},4099,{665,914,2007,2122,2152,2166,2275,2359},{14544,14545,14545,14545},{1,1,1,1},3}
R{55002,0,{{0,49},{1,37},{5,101}},4098,{651,651,730,2168,2168},{18748,18749,18749,18749},{1,1,1,1},3}
R{65001,0,{{2,60},{6,101}},4096,{723,745,745,1772,1772,1772,1772,2275},{16587,16598,16598,16598},{1,1,1,1},3}
R{5001,0,{{0,102},{1,60},{2,52}},4098,{686,686,730,746,2304},{18110,18111,18111,18111},{1,1,1,1},3}
R{5003,0,{{0,102},{1,60},{2,48}},4096,{654,715,715,2275,2655,2735},{18129,18130,18130,18130},{1,1,1,1},4}
R{5006,0,{{0,102},{6,21}},4098,{1814,17590},{17592,17592,17592,17592},{1,1,1,1},2}
R{15019,0,{{1,102},{2,60}},4096,{664,665,745,914,12696,12696},{12676,14828,14828,14828},{1,1,1,1},1}
R{25002,0,{{2,102}},4099,{1303,13466},{14638,14638,14638,14638},{1,1,1,1},1}
R{25003,0,{{2,102}},4099,{1302,13466},{14634,14634,14634,14634},{1,1,1,1},1}
R{25005,0,{{2,102}},4099,{1306,13466},{14644,14644,14644,14644},{1,1,1,1},1}
R{25006,0,{{2,102}},4099,{1305,13466},{14642,14642,14642,14642},{1,1,1,1},1}
R{25007,0,{{2,102}},4099,{1300,13466},{14640,14640,14640,14640},{1,1,1,1},1}
R{25008,0,{{2,102}},4099,{1299,13466},{14630,14630,14630,14630},{1,1,1,1},1}
R{25009,0,{{2,102}},4099,{1301,13466},{14636,14636,14636,14636},{1,1,1,1},1}
R{25010,0,{{2,102}},4099,{1304,13466},{14632,14632,14632,14632},{1,1,1,1},1}
R{55005,0,{{4,60},{5,102}},4099,{823,855,862,1841,1841},{14448,14449,14449,14449},{1,1,1,1},2}
R{5008,0,{{0,103}},4098,{2534},{2535,2535,2535,2535},{1,2,3,4},4}
R{5009,1986,{{0,103}},4098,{1657,2534,2534,2534},{2535,2535,2535,2535},{3,6,9,12},4}
R{15027,0,{{1,103},{2,60}},4096,{668,2001,2275,2467,12696,12696},{2443,2444,2444,2444},{1,1,1,1},3}
R{15031,0,{{1,103},{2,60}},4096,{664,664,665,665,745,855,855,914},{12548,13746,13746,13746},{1,1,1,1},1}
R{45007,0,{{4,103}},4098,{879,2530,2655},{11379,11380,11380,11380},{1,1,1,1},4}
R{45008,0,{{4,103}},4097,{820,851,1122,1591,1591},{13942,13943,13943,13943},{1,1,1,1},1}
R{55006,0,{{4,27},{5,103}},4099,{821,850,1586,1586,1587,1587,12568},{12565,13747,13747,13747},{1,1,1,1},1}
R{5011,0,{{0,104},{2,60},{3,60}},4096,{653,746,747,786,1999,2533,2535,2535},{331,331,331,331},{1,1,1,1},4}
R{15032,0,{{1,104},{2,60},{4,60}},4096,{668,668,2001,2001,2170,2170,2275,2466},{2441,2442,2442,2442},{1,1,1,1},3}
R{15034,0,{{1,104},{2,51}},4096,{655,655,655,655,745,745,745,2535},{19151,19152,19152,19152},{1,1,1,1},4}
R{25015,0,{{2,104},{4,39}},4096,{744,747,747,914,2529,18704},{19206,19207,19207,19207},{1,1,1,1},4}
R{55008,0,{{5,104}},4099,{821,879,1586,1586,2172,2172,12568},{14537,14538,14538,14538},{1,1,1,1},3}
R{55009,0,{{5,104}},4098,{2654},{2735,2735,2735,2735},{1,2,3,4},4}
R{15043,0,{{0,52},{1,105},{2,59}},4096,{650,652,652,686,686,2275,2275,2535},{18495,18496,18496,18496},{1,1,1,1},4}
R{55012,0,{{5,105}},4098,{763,792,865,1274,1312,2147,2426,5466},{333,333,333,333},{1,1,1,1},4}
R{5026,0,{{0,106},{1,60},{2,60}},4098,{655,655,2275,2304,2535},{18123,18124,18124,18124},{1,1,1,1},4}
R{13536,0,{{0,42},{1,79},{2,49},{4,255}},4096,{653,654,654,654,719,793,1629},{18382,18383,18383,18383},{1,1,1,1},2}
R{14560,0,{{1,96},{2,255}},4096,{654,655,655,745,914},{17064,17459,17459,17459},{1,1,1,1},1}
R{43534,0,{{4,77},{6,255}},4103,{635,859,2126,2126,4509},{2125,2125,2125,2125},{1,1,1,1},2}
R{43535,0,{{4,77},{6,255}},4103,{695,859,2126,2126,4509},{2125,2125,2125,2125},{1,1,1,1},2}
return {
    v = 1, built = "2026-12-09", hqCrystalStep = 142,
    crafts = {"Woodworking","Smithing","Goldsmithing","Clothcraft","Leathercraft","Bonecraft","Alchemy","Cooking"},
    tags = {"","ROTZ","COP","TOAU","WOTG"},
    keyItems = {[1986]="Lumberjack",[1984]="Wood Purification",[1987]="Boltmaker",[1985]="Wood Ensorcellment",[1995]="Sheeting",[1992]="Metal Purification",[1993]="Metal Ensorcellment",[1994]="Chainwork",[2001]="Gold Ensorcellment",[2000]="Gold Purification",[2002]="Clockmaking",[2011]="Fletching",[2010]="Spinning",[2009]="Cloth Ensorcellment",[2008]="Cloth Purification",[2018]="Tanning",[2016]="Leather Purification",[2017]="Leather Ensorcellment",[2025]="Bone Ensorcellment",[2026]="Filing",[2024]="Bone Purification",[2035]="Trituration",[2034]="Alchemic Ensorcellment",[2037]="Iatrochemistry",[2036]="Concoction",[2033]="Alchemic Purification",[2032]="Anima Synthesis",[2041]="Noodle Kneading",[2042]="Patissier",[2040]="Raw Fish Handling",[2043]="Stewpot Mastery"},
    items = items, recipes = recipes,
}
