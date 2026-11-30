-- ForeverPole (item 23033): XI: Forever Offline's purple and gold fishing polearm (made as "Everwake", renamed by the user
-- 2026-11-29). Cosmetic: Lv1, all jobs, DMG 1, Delay 396, look 781 (the game files come from the kit's weapons\ForeverPole).
-- Fishing skill +1. Use: advanced fishing image support (as a Fishermen's Guild NPC gives it, for free), every 30 minutes,
-- never runs out (maxCharges 1 is never counted down). The use: modules/custom/lua/foreverpole.lua.
-- REPLACE, so it can run again (dbtool / the launcher put module SQL back after a server update).
REPLACE INTO `item_basic` (`itemid`,`subid`,`name`,`sortname`,`name_jp`,`type`,`stackSize`,`flags`,`aH`,`BaseSell`) VALUES (23033,0,'foreverpole','foreverpole','フォーエバーポール',7,1,31808,0,0);
REPLACE INTO `item_equipment` (`itemId`,`name`,`level`,`ilevel`,`jobs`,`MId`,`shieldSize`,`scriptType`,`slot`,`rslot`,`rslotlook`,`su_level`) VALUES (23033,'foreverpole',1,0,4194303,781,0,0,1,0,0,0);
REPLACE INTO `item_weapon` (`itemId`,`name`,`skill`,`subskill`,`ilvl_skill`,`ilvl_parry`,`ilvl_macc`,`dmgType`,`hit`,`delay`,`dmg`,`unlock_points`) VALUES (23033,'foreverpole',8,0,0,0,0,1,1,396,1,0);
REPLACE INTO `item_usable` (`itemid`,`name`,`validTargets`,`activation`,`animation`,`animationTime`,`maxCharges`,`useDelay`,`reuseDelay`,`aoe`) VALUES (23033,'foreverpole',1,2,0,0,1,30,1800,0);
DELETE FROM `item_mods` WHERE `itemId` = 23033;
INSERT INTO `item_mods` (`itemId`,`modId`,`value`) VALUES (23033,127,1);
