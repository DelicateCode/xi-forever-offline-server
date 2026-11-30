-- FOXI Polo (item 25723): a warm-white polo with plum piping and a purple chocobo over "FOXI" on the left chest.
-- (2026-11-30, the user; look made in the ChatGPT chat "Resume weapon making", package FOXI_Polo.zip)
-- Look: body model 500, made from the Mithkabob Shirt's models by FFXISOLO\polo\client_items.py (the launcher's
-- "FOXI Polo" step at PLAY). Listed in modules/init.txt so dbtool puts it back after a server update.
-- Stats: the Worker Tunica's (14375: DEF 12, Harvesting, Logging and Mining results +1) at level 1, all jobs.
-- Earned on Ventures (FFXISOLO\dev\armory\ventures.py), in every squad's collection (betagifts.lua), and given once to
-- the characters that existed when it came out (betagifts.lua, FOXI_POLO_GIFT_BEFORE).
-- Flags as the Forever weapons: Ex, no sale / delivery / auction, not Rare, so a second one from Ventures is no problem (30784).

REPLACE INTO `item_basic` (`itemid`,`subid`,`name`,`sortname`,`name_jp`,`type`,`stackSize`,`flags`,`aH`,`BaseSell`) VALUES (25723,0,'foxi_polo','foxi_polo','FOXIポロシャツ',6,1,30784,0,0);
REPLACE INTO `item_equipment` (`itemId`,`name`,`level`,`ilevel`,`jobs`,`MId`,`shieldSize`,`scriptType`,`slot`,`rslot`,`rslotlook`,`su_level`) VALUES (25723,'foxi_polo',1,0,4194303,500,0,0,32,0,0,0);
DELETE FROM `item_mods` WHERE `itemId` = 25723;
INSERT INTO `item_mods` (`itemId`,`modId`,`value`) VALUES (25723,1,12),(25723,1212,1),(25723,1213,1),(25723,300,1);

-- Every character this world has when the polo arrives gets one (betagifts.lua gives it at log in). Once per world:
-- server_variables keeps [FPolo]Marked across updates (it is player data), so characters made later are never marked
-- and earn theirs on Ventures. A new world gets the mark at its first import, before it has any character.
INSERT IGNORE INTO `char_vars` (`charid`,`varname`,`value`)
    SELECT `charid`, '[FPolo]Eligible', 1 FROM `chars`
    WHERE NOT EXISTS (SELECT 1 FROM `server_variables` WHERE `name` = '[FPolo]Marked');
INSERT IGNORE INTO `server_variables` (`name`,`value`) VALUES ('[FPolo]Marked', 1);
