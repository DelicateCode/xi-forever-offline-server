-- Forever Whistle (item 23875): the beta testers' mount whistle, its own item, made from the Chocobo Whistle (15533),
-- which is not changed. (2026-11-29, the user: "15 charges", "everyone gets it like the other beta stuff")
-- It only calls mounts (src/map/packets/c2s/0x01a_action.cpp takes it like a Chocobo Whistle, and uses it first);
-- it never calls a chocobo. Recharged at a chocobo stable for 500 gil a charge: modules/custom/lua/forever_whistle.lua.
-- The game files (name, icon in the Forever colours) are made by FFXISOLO\forever_whistle.py.
-- Neck like the Chocobo Whistle, but level 1. Flags as the other gifts: NoAuction, CanTradeNPC, CanEquip, NoSale,
-- NoDelivery, Ex, Rare (64576). 15 charges; the rest of item_usable as the Chocobo Whistle.

REPLACE INTO `item_basic` (`itemid`,`subid`,`name`,`sortname`,`name_jp`,`type`,`stackSize`,`flags`,`aH`,`BaseSell`) VALUES (23875,0,'forever_whistle','forever_whistle','Forever Whistle',6,1,64576,0,0);
REPLACE INTO `item_equipment` (`itemId`,`name`,`level`,`ilevel`,`jobs`,`MId`,`shieldSize`,`scriptType`,`slot`,`rslot`,`rslotlook`,`su_level`) VALUES (23875,'forever_whistle',1,0,4194303,0,0,0,512,0,0,0);
REPLACE INTO `item_usable` (`itemid`,`name`,`validTargets`,`activation`,`animation`,`animationTime`,`maxCharges`,`useDelay`,`reuseDelay`,`aoe`) VALUES (23875,'forever_whistle',1,8,55,0,15,30,300,0);
