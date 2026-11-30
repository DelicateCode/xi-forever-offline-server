-- (2026-11-29, the user: "make sure to update the !betagifts to include the new items"; "I didn't see the new polearm in
-- my dbox") The Forever weapons (Stringcutter 23030, Carbuncle's Crescent 23031, Ferrywake 23032) go to every character
-- a world has when this update arrives, the same way as the FOXI Polo (foxi_polo.sql): betagifts.lua sends one of each
-- to the delivery box at the next log in and !betagifts gives back any that are missing. Characters made later find
-- theirs on Ventures. Once per world: server_variables keeps [FWeapGift]Marked across updates (it is player data).
INSERT IGNORE INTO `char_vars` (`charid`,`varname`,`value`)
    SELECT `charid`, '[FWeapGift]Eligible', 1 FROM `chars`
    WHERE NOT EXISTS (SELECT 1 FROM `server_variables` WHERE `name` = '[FWeapGift]Marked');
INSERT IGNORE INTO `server_variables` (`name`,`value`) VALUES ('[FWeapGift]Marked', 1);
