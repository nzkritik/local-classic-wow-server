-- db: classicmangos
-- 070_item_stats — +25% on item stats, weapon damage, armour, block and resistances.
--
-- Scaled, rounded UP (every non-zero value gains at least 1):
--   stat_value1..10     Strength, Agility, Stamina, Intellect, Spirit, +health, +mana —
--                       positive values only; stat penalties are left as they are
--   dmg_min1..5 / dmg_max1..5   every damage school
--   armor, block, holy/fire/nature/frost/shadow/arcane_res
-- Values are capped at their column's limit (resistances are tinyint, 255).
--
-- Not here: spell damage, healing, attack power, mana regen and crit chance are
-- Equip: spells, scaled by 075. Random suffixes ("of the Bear") come from the DBC
-- files, not the database, and are unchanged.
--
-- Never compounds: values are always computed from the stock ones saved in
-- custom_item_scale_backup. That table is created the first time this runs — on
-- stock data — and kept; don't drop it while the items are scaled, or the next run
-- would take scaled values as stock. The 010 copies (entry = original + 300000) are
-- scaled from their original's saved values, so they match in any run order.
--
-- Players must delete the client's WDB folder to see the new numbers.
-- Reverse: reverse/070_item_stats.sql

SET @pct := 1.25;

CREATE TABLE IF NOT EXISTS custom_item_scale_backup (PRIMARY KEY (entry))
SELECT entry,
       stat_value1, stat_value2, stat_value3, stat_value4, stat_value5,
       stat_value6, stat_value7, stat_value8, stat_value9, stat_value10,
       dmg_min1, dmg_max1, dmg_min2, dmg_max2, dmg_min3, dmg_max3,
       dmg_min4, dmg_max4, dmg_min5, dmg_max5,
       armor, block, holy_res, fire_res, nature_res, frost_res, shadow_res, arcane_res
  FROM item_template
 WHERE entry < 300000;

-- ROUND(..., 4) before CEIL strips float noise, so an exact result never rounds up
UPDATE item_template i
  JOIN custom_item_scale_backup b ON b.entry = i.entry MOD 300000
   SET i.stat_value1  = IF(b.stat_value1  > 0, LEAST(32767, CEIL(ROUND(b.stat_value1  * @pct, 4))), b.stat_value1),
       i.stat_value2  = IF(b.stat_value2  > 0, LEAST(32767, CEIL(ROUND(b.stat_value2  * @pct, 4))), b.stat_value2),
       i.stat_value3  = IF(b.stat_value3  > 0, LEAST(32767, CEIL(ROUND(b.stat_value3  * @pct, 4))), b.stat_value3),
       i.stat_value4  = IF(b.stat_value4  > 0, LEAST(32767, CEIL(ROUND(b.stat_value4  * @pct, 4))), b.stat_value4),
       i.stat_value5  = IF(b.stat_value5  > 0, LEAST(32767, CEIL(ROUND(b.stat_value5  * @pct, 4))), b.stat_value5),
       i.stat_value6  = IF(b.stat_value6  > 0, LEAST(32767, CEIL(ROUND(b.stat_value6  * @pct, 4))), b.stat_value6),
       i.stat_value7  = IF(b.stat_value7  > 0, LEAST(32767, CEIL(ROUND(b.stat_value7  * @pct, 4))), b.stat_value7),
       i.stat_value8  = IF(b.stat_value8  > 0, LEAST(32767, CEIL(ROUND(b.stat_value8  * @pct, 4))), b.stat_value8),
       i.stat_value9  = IF(b.stat_value9  > 0, LEAST(32767, CEIL(ROUND(b.stat_value9  * @pct, 4))), b.stat_value9),
       i.stat_value10 = IF(b.stat_value10 > 0, LEAST(32767, CEIL(ROUND(b.stat_value10 * @pct, 4))), b.stat_value10),
       i.dmg_min1 = IF(b.dmg_min1 > 0, CEIL(ROUND(b.dmg_min1 * @pct, 4)), b.dmg_min1),
       i.dmg_max1 = IF(b.dmg_max1 > 0, CEIL(ROUND(b.dmg_max1 * @pct, 4)), b.dmg_max1),
       i.dmg_min2 = IF(b.dmg_min2 > 0, CEIL(ROUND(b.dmg_min2 * @pct, 4)), b.dmg_min2),
       i.dmg_max2 = IF(b.dmg_max2 > 0, CEIL(ROUND(b.dmg_max2 * @pct, 4)), b.dmg_max2),
       i.dmg_min3 = IF(b.dmg_min3 > 0, CEIL(ROUND(b.dmg_min3 * @pct, 4)), b.dmg_min3),
       i.dmg_max3 = IF(b.dmg_max3 > 0, CEIL(ROUND(b.dmg_max3 * @pct, 4)), b.dmg_max3),
       i.dmg_min4 = IF(b.dmg_min4 > 0, CEIL(ROUND(b.dmg_min4 * @pct, 4)), b.dmg_min4),
       i.dmg_max4 = IF(b.dmg_max4 > 0, CEIL(ROUND(b.dmg_max4 * @pct, 4)), b.dmg_max4),
       i.dmg_min5 = IF(b.dmg_min5 > 0, CEIL(ROUND(b.dmg_min5 * @pct, 4)), b.dmg_min5),
       i.dmg_max5 = IF(b.dmg_max5 > 0, CEIL(ROUND(b.dmg_max5 * @pct, 4)), b.dmg_max5),
       i.armor      = IF(b.armor      > 0, LEAST(65535,    CEIL(ROUND(b.armor      * @pct, 4))), b.armor),
       i.block      = IF(b.block      > 0, LEAST(16777215, CEIL(ROUND(b.block      * @pct, 4))), b.block),
       i.holy_res   = IF(b.holy_res   > 0, LEAST(255,      CEIL(ROUND(b.holy_res   * @pct, 4))), b.holy_res),
       i.fire_res   = IF(b.fire_res   > 0, LEAST(255,      CEIL(ROUND(b.fire_res   * @pct, 4))), b.fire_res),
       i.nature_res = IF(b.nature_res > 0, LEAST(255,      CEIL(ROUND(b.nature_res * @pct, 4))), b.nature_res),
       i.frost_res  = IF(b.frost_res  > 0, LEAST(255,      CEIL(ROUND(b.frost_res  * @pct, 4))), b.frost_res),
       i.shadow_res = IF(b.shadow_res > 0, LEAST(255,      CEIL(ROUND(b.shadow_res * @pct, 4))), b.shadow_res),
       i.arcane_res = IF(b.arcane_res > 0, LEAST(255,      CEIL(ROUND(b.arcane_res * @pct, 4))), b.arcane_res)
 WHERE i.entry < 400000;
