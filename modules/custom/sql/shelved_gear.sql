-- XI: Forever Offline: gear that is shelved comes off every squad (2026-11-29 night, the user shelved the FOXI Polo;
-- Discord "Squad missing bodies": auto-equip had put it on squad mates, and its look is not in players' game files,
-- so they showed no body). Runs at every database update; nothing happens once it is gone. Players keep their own.
--   25723 FOXI Polo
DELETE FROM `squad_equip`  WHERE `itemid` IN (25723);
DELETE FROM `squad_unlock` WHERE `itemid` IN (25723);
DELETE FROM `char_vars` WHERE `varname` LIKE 'SQUAD\_LS\_%' AND `value` IN (25723);
