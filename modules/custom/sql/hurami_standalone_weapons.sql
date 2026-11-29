SET NAMES utf8mb4;

SET @hurami_ok = 0;

SET @hurami_locked = GET_LOCK(CONCAT('hurami_weapons_', LEFT(DATABASE(), 42)), 15);

DROP TEMPORARY TABLE IF EXISTS hurami_item_basic;

CREATE TEMPORARY TABLE hurami_item_basic AS SELECT itemid, subid, name, sortname, name_jp, type, stackSize, flags, aH, BaseSell FROM item_basic WHERE 0;

INSERT INTO hurami_item_basic (itemid, subid, name, sortname, name_jp, type, stackSize, flags, aH, BaseSell) VALUES (23030,0,'stringcutter','stringcutter','ストリングカッター',7,1,30784,0,0), (23031,0,'carbuncles_crescent','carbuncles_crescent','カーバンクルの三日月',7,1,30784,0,0);

DROP TEMPORARY TABLE IF EXISTS hurami_item_equipment;

CREATE TEMPORARY TABLE hurami_item_equipment AS SELECT itemId, name, level, ilevel, jobs, MId, shieldSize, scriptType, slot, rslot, rslotlook, su_level FROM item_equipment WHERE 0;

INSERT INTO hurami_item_equipment (itemId, name, level, ilevel, jobs, MId, shieldSize, scriptType, slot, rslot, rslotlook, su_level) VALUES (23030,'stringcutter',1,0,4194303,471,0,0,3,0,0,0), (23031,'carbuncles_crescent',1,0,4194303,779,0,0,1,0,0,0);

DROP TEMPORARY TABLE IF EXISTS hurami_item_weapon;

CREATE TEMPORARY TABLE hurami_item_weapon AS SELECT itemId, name, skill, subskill, ilvl_skill, ilvl_parry, ilvl_macc, dmgType, hit, delay, dmg, unlock_points FROM item_weapon WHERE 0;

INSERT INTO hurami_item_weapon (itemId, name, skill, subskill, ilvl_skill, ilvl_parry, ilvl_macc, dmgType, hit, delay, dmg, unlock_points) VALUES (23030,'stringcutter',2,0,0,0,0,1,1,183,1,0), (23031,'carbuncles_crescent',12,0,0,0,0,3,1,366,1,0);

SET @hurami_ok = (@hurami_locked = 1
  AND NOT EXISTS (SELECT 1 FROM item_basic a JOIN hurami_item_basic b ON a.itemid=b.itemid WHERE NOT ((a.subid <=> b.subid) AND (a.name <=> b.name) AND (a.sortname <=> b.sortname) AND (a.name_jp <=> b.name_jp) AND (a.type <=> b.type) AND (a.stackSize <=> b.stackSize) AND (a.flags <=> b.flags) AND (a.aH <=> b.aH) AND (a.BaseSell <=> b.BaseSell)))
  AND NOT EXISTS (SELECT 1 FROM item_equipment a JOIN hurami_item_equipment b ON a.itemid=b.itemid WHERE NOT ((a.name <=> b.name) AND (a.level <=> b.level) AND (a.ilevel <=> b.ilevel) AND (a.jobs <=> b.jobs) AND (a.MId <=> b.MId) AND (a.shieldSize <=> b.shieldSize) AND (a.scriptType <=> b.scriptType) AND (a.slot <=> b.slot) AND (a.rslot <=> b.rslot) AND (a.rslotlook <=> b.rslotlook) AND (a.su_level <=> b.su_level)))
  AND NOT EXISTS (SELECT 1 FROM item_weapon a JOIN hurami_item_weapon b ON a.itemid=b.itemid WHERE NOT ((a.name <=> b.name) AND (a.skill <=> b.skill) AND (a.subskill <=> b.subskill) AND (a.ilvl_skill <=> b.ilvl_skill) AND (a.ilvl_parry <=> b.ilvl_parry) AND (a.ilvl_macc <=> b.ilvl_macc) AND (a.dmgType <=> b.dmgType) AND (a.hit <=> b.hit) AND (a.delay <=> b.delay) AND (a.dmg <=> b.dmg) AND (a.unlock_points <=> b.unlock_points)))
  AND NOT EXISTS (SELECT 1 FROM item_equipment WHERE (slot & 3) <> 0 AND MId IN (471,779) AND itemid NOT IN (23030,23031))
  AND NOT EXISTS (SELECT 1 FROM item_basic WHERE name IN ('stringcutter','carbuncles_crescent') AND itemid NOT IN (23030,23031))
  AND NOT EXISTS (SELECT 1 FROM item_mods WHERE itemid IN (23030,23031))
  AND NOT EXISTS (SELECT 1 FROM item_mods_pet WHERE itemid IN (23030,23031))
  AND NOT EXISTS (SELECT 1 FROM item_latents WHERE itemid IN (23030,23031))
  AND NOT EXISTS (SELECT 1 FROM item_usable WHERE itemid IN (23030,23031))
  AND NOT EXISTS (SELECT 1 FROM item_puppet WHERE itemid IN (23030,23031))
  AND NOT EXISTS (SELECT 1 FROM item_furnishing WHERE itemid IN (23030,23031)));

DROP TEMPORARY TABLE IF EXISTS hurami_weapon_guard;

CREATE TEMPORARY TABLE hurami_weapon_guard (ok TINYINT NOT NULL, CONSTRAINT weapon_item_or_model_collision CHECK (ok=1));

INSERT INTO hurami_weapon_guard VALUES (COALESCE(@hurami_ok,0));

INSERT INTO item_basic (itemid, subid, name, sortname, name_jp, type, stackSize, flags, aH, BaseSell) SELECT b.itemid, b.subid, b.name, b.sortname, b.name_jp, b.type, b.stackSize, b.flags, b.aH, b.BaseSell FROM hurami_item_basic b LEFT JOIN item_basic a ON a.itemid=b.itemid WHERE a.itemid IS NULL AND @hurami_ok=1;

INSERT INTO item_equipment (itemId, name, level, ilevel, jobs, MId, shieldSize, scriptType, slot, rslot, rslotlook, su_level) SELECT b.itemId, b.name, b.level, b.ilevel, b.jobs, b.MId, b.shieldSize, b.scriptType, b.slot, b.rslot, b.rslotlook, b.su_level FROM hurami_item_equipment b LEFT JOIN item_equipment a ON a.itemid=b.itemid WHERE a.itemid IS NULL AND @hurami_ok=1;

INSERT INTO item_weapon (itemId, name, skill, subskill, ilvl_skill, ilvl_parry, ilvl_macc, dmgType, hit, delay, dmg, unlock_points) SELECT b.itemId, b.name, b.skill, b.subskill, b.ilvl_skill, b.ilvl_parry, b.ilvl_macc, b.dmgType, b.hit, b.delay, b.dmg, b.unlock_points FROM hurami_item_weapon b LEFT JOIN item_weapon a ON a.itemid=b.itemid WHERE a.itemid IS NULL AND @hurami_ok=1;

DROP TEMPORARY TABLE hurami_weapon_guard;

DROP TEMPORARY TABLE hurami_item_basic;

DROP TEMPORARY TABLE hurami_item_equipment;

DROP TEMPORARY TABLE hurami_item_weapon;

DO RELEASE_LOCK(CONCAT('hurami_weapons_', LEFT(DATABASE(), 42)));
