-- db: classicmangos
-- 020_city_vendors — four goblin vendors selling the 010 copies. Apply 010 first.
--
--   2510001  Zixil Quickcoin    <Tier 2 Armor>                 stock list 1600001
--   2510002  Brixa Stitchwell   <Dungeon & PvP Sets>           stock list 1600002
--   2510003  Grenk Blademaw     <One-Hand & Ranged Weapons>    stock list 1600003
--   2510004  Morla Heavyhand    <Two-Hand & Off-Hand Weapons>  stock list 1600004
--
-- A vendor shows each player at most 128 items (MAX_VENDOR_ITEMS), counted after
-- the skip rules in ItemHandler.cpp: soulbound items for another class, items
-- for another race, and failed conditions are never counted. So:
--   * Tier 2 and the PvP sets are soulbound and class-locked: each class sees
--     only its own pieces with no condition needed;
--   * Tier 0 is marked for every class, so each piece gets its intended class's
--     CONDITION_RACE_CLASS row;
--   * PvP sets also get the Alliance or Horde CONDITION_TEAM row, by rank title.
-- Busiest list per player: about 68 on 1600002, 114 on 1600003.
--
-- Spawned by 040_town_spawns. Reverse: reverse/020_city_vendors.sql

DELETE FROM npc_vendor_template WHERE entry BETWEEN 1600001 AND 1600999;
DELETE FROM creature_template WHERE Entry BETWEEN 2510001 AND 2510004;

SET @alliance := (SELECT MIN(condition_entry) FROM conditions WHERE type = 6 AND value1 = 469 AND value2 = 0 AND flags = 0);
SET @horde    := (SELECT MIN(condition_entry) FROM conditions WHERE type = 6 AND value1 = 67  AND value2 = 0 AND flags = 0);

-- 1600001: Tier 2
INSERT INTO npc_vendor_template (entry, slot, item, maxcount, incrtime, condition_id, comments)
SELECT 1600001, ROW_NUMBER() OVER (ORDER BY itemset, InventoryType), entry, 0, 0, 0, name
  FROM item_template
 WHERE entry BETWEEN 300000 AND 399999 AND itemset BETWEEN 210 AND 218;

-- 1600002: dungeon sets (everyone), Tier 0 (by class), PvP (by faction)
INSERT INTO npc_vendor_template (entry, slot, item, maxcount, incrtime, condition_id, comments)
SELECT 1600002, ROW_NUMBER() OVER (ORDER BY i.itemset, i.InventoryType), i.entry, 0, 0,
       CASE
           WHEN i.itemset BETWEEN 181 AND 189 THEN cls.condition_entry
           WHEN i.itemset IN (282, 343, 344, 346, 348, 362, 381, 401) THEN @alliance  -- Knight-Lieutenant's / Knight-Captain's
           WHEN i.itemset IN (281, 301, 341, 342, 345, 347, 361, 382) THEN @horde     -- Blood Guard's / Legionnaire's / Champion's
           ELSE 0
       END,
       i.name
  FROM item_template i
  LEFT JOIN (SELECT 181 AS itemset, 128 AS class_mask    -- Magister's: mage
             UNION ALL SELECT 182, 16                    -- Devout: priest
             UNION ALL SELECT 183, 256                   -- Dreadmist: warlock
             UNION ALL SELECT 184, 8                     -- Shadowcraft: rogue
             UNION ALL SELECT 185, 1024                  -- Wildheart: druid
             UNION ALL SELECT 186, 4                     -- Beaststalker's: hunter
             UNION ALL SELECT 187, 64                    -- Elements: shaman
             UNION ALL SELECT 188, 2                     -- Lightforge: paladin
             UNION ALL SELECT 189, 1) t0                 -- Valor: warrior
         ON t0.itemset = i.itemset
  LEFT JOIN (SELECT value2, MIN(condition_entry) AS condition_entry
               FROM conditions
              WHERE type = 14 AND value1 = 0 AND value3 = 0 AND value4 = 0 AND flags = 0
              GROUP BY value2) cls
         ON cls.value2 = t0.class_mask
 WHERE i.entry BETWEEN 300000 AND 399999
   AND i.itemset IN (1, 81, 121, 122, 123, 124, 161, 162, 163, 520,
                     181, 182, 183, 184, 185, 186, 187, 188, 189,
                     281, 282, 301, 341, 342, 343, 344, 345, 346, 347, 348,
                     361, 362, 381, 382, 401);

-- the weapons: every 010 copy that is not Tier 2 or one of the sets above
DROP TEMPORARY TABLE IF EXISTS lev_weapons;
CREATE TEMPORARY TABLE lev_weapons AS
SELECT entry, name, class, subclass, InventoryType
  FROM item_template
 WHERE entry BETWEEN 300000 AND 399999
   AND itemset NOT BETWEEN 210 AND 218
   AND itemset NOT IN (1, 81, 121, 122, 123, 124, 161, 162, 163, 520,
                       181, 182, 183, 184, 185, 186, 187, 188, 189,
                       281, 282, 301, 341, 342, 343, 344, 345, 346, 347, 348,
                       361, 362, 381, 382, 401);

-- 1600003: one-handed axes, maces, swords, fist weapons, daggers; bows, guns,
-- crossbows, thrown, wands
INSERT INTO npc_vendor_template (entry, slot, item, maxcount, incrtime, condition_id, comments)
SELECT 1600003, ROW_NUMBER() OVER (ORDER BY subclass, name), entry, 0, 0, 0, name
  FROM lev_weapons
 WHERE class = 2 AND subclass IN (0, 4, 7, 13, 15, 2, 3, 16, 18, 19);

-- 1600004: two-handed weapons and staves; shields, off-hands, librams, idols, totems
INSERT INTO npc_vendor_template (entry, slot, item, maxcount, incrtime, condition_id, comments)
SELECT 1600004, ROW_NUMBER() OVER (ORDER BY class, subclass, name), entry, 0, 0, 0, name
  FROM lev_weapons
 WHERE NOT (class = 2 AND subclass IN (0, 4, 7, 13, 15, 2, 3, 16, 18, 19));

DROP TEMPORARY TABLE lev_weapons;

-- the four NPCs, cloned from Sly Garrett (2622), a plain Booty Bay goblin vendor,
-- so every column comes out valid. Faction 35 is friendly to everyone, so one
-- template serves both factions and the neutral towns. NpcFlags 4 = vendor:
-- right-click opens the list directly.
DROP TEMPORARY TABLE IF EXISTS lev_npc;
CREATE TEMPORARY TABLE lev_npc AS SELECT * FROM creature_template WHERE Entry = 2622;
UPDATE lev_npc SET Faction = 35, NpcFlags = 4, GossipMenuId = 0, ScriptName = '',
                   DisplayId2 = 0, DisplayId3 = 0, DisplayId4 = 0,
                   DisplayIdProbability1 = 100, DisplayIdProbability2 = 0,
                   DisplayIdProbability3 = 0, DisplayIdProbability4 = 0;

UPDATE lev_npc SET Entry = 2510001, Name = 'Zixil Quickcoin',  SubName = 'Tier 2 Armor',                DisplayId1 = 4489, VendorTemplateId = 1600001;
INSERT INTO creature_template SELECT * FROM lev_npc;
UPDATE lev_npc SET Entry = 2510002, Name = 'Brixa Stitchwell', SubName = 'Dungeon & PvP Sets',          DisplayId1 = 4482, VendorTemplateId = 1600002;
INSERT INTO creature_template SELECT * FROM lev_npc;
UPDATE lev_npc SET Entry = 2510003, Name = 'Grenk Blademaw',   SubName = 'One-Hand & Ranged Weapons',   DisplayId1 = 7170, VendorTemplateId = 1600003;
INSERT INTO creature_template SELECT * FROM lev_npc;
UPDATE lev_npc SET Entry = 2510004, Name = 'Morla Heavyhand',  SubName = 'Two-Hand & Off-Hand Weapons', DisplayId1 = 7179, VendorTemplateId = 1600004;
INSERT INTO creature_template SELECT * FROM lev_npc;

DROP TEMPORARY TABLE lev_npc;
