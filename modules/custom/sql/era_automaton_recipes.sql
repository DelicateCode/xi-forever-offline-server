-- XI: Forever Offline (2026-12-03, Hurami: "lets double check that crafters cant craft the ones were leaving out"):
-- automaton attachments from after the era can't be synthesized. Every recipe that makes one is tagged SOA, so it
-- only works with ENABLE_SOA = 1 (synthutils checks the tag). Most were tagged SOA or ROV already; Strobe II (9032,
-- Iatrochemistry) was tagged TOAU. Runs at every database update.
UPDATE `synth_recipes` SET `content_tag` = 'SOA'
 WHERE `Desynth` = 0
   AND (`content_tag` IS NULL OR `content_tag` IN ('', 'TOAU', 'COP', 'ROTZ'))
   AND (`Result` IN (2413, 2414, 2415, 2416, 3307, 3308, 3309, 3310, 3311, 3312, 3313, 3314)
        OR `Result` BETWEEN 9032 AND 9045 OR `Result` BETWEEN 9065 AND 9074 OR `Result` BETWEEN 9131 AND 9144
        OR `Result` IN (9229, 9230, 9233, 9234) OR `Result` BETWEEN 9880 AND 9889);
