-- db: classicmangos
-- Reverse of 070_item_stats: puts every item (and every 010 copy) back to the
-- stock values saved in custom_item_scale_backup, then drops that table.
UPDATE item_template i
  JOIN custom_item_scale_backup b ON b.entry = i.entry MOD 300000
   SET i.stat_value1 = b.stat_value1, i.stat_value2 = b.stat_value2, i.stat_value3 = b.stat_value3,
       i.stat_value4 = b.stat_value4, i.stat_value5 = b.stat_value5, i.stat_value6 = b.stat_value6,
       i.stat_value7 = b.stat_value7, i.stat_value8 = b.stat_value8, i.stat_value9 = b.stat_value9,
       i.stat_value10 = b.stat_value10,
       i.dmg_min1 = b.dmg_min1, i.dmg_max1 = b.dmg_max1, i.dmg_min2 = b.dmg_min2, i.dmg_max2 = b.dmg_max2,
       i.dmg_min3 = b.dmg_min3, i.dmg_max3 = b.dmg_max3, i.dmg_min4 = b.dmg_min4, i.dmg_max4 = b.dmg_max4,
       i.dmg_min5 = b.dmg_min5, i.dmg_max5 = b.dmg_max5,
       i.armor = b.armor, i.block = b.block,
       i.holy_res = b.holy_res, i.fire_res = b.fire_res, i.nature_res = b.nature_res,
       i.frost_res = b.frost_res, i.shadow_res = b.shadow_res, i.arcane_res = b.arcane_res
 WHERE i.entry < 400000;
DROP TABLE custom_item_scale_backup;
