-- db: classicmangos
-- 050_starter_gear — extra items for new characters. Apply 010 first.
--
-- Given on top of the class's normal starting outfit (CharStartOutfit.dbc), which
-- the core always hands out first (Player::Create):
--   everyone   Traveler's Backpack (16-slot) x4 — x3 for hunters and warlocks,
--              whose class bag needs the fourth slot
--   hunters    bow races (orc, night elf, troll): Quiver of the Night Watch + 200 Rough Arrow
--              gun races (dwarf, tauren):          Bandolier of the Night Watch + 200 Light Shot
--              (it lands in the bags: swap it for the starting Light Quiver / Small Ammo Pouch)
--   warlocks   Soul Pouch (20-slot)
--   everyone   their class's level-free Tier 0 set from 010 (entry = original + 300000)
--
-- Ammo is one 200 stack: `amount` is a tinyint (max 255), the table allows one
-- row per item, and this server isn't in strict mode, so a bigger number is
-- silently cut to 255 rather than refused.
--
-- playercreateinfo_item has no wildcard — ObjectMgr rejects race or class 0 — so
-- rows are generated for every real combination listed in playercreateinfo.
--
-- Warriors and paladins wear plate, hunters and shamans mail, only from level 40
-- (the armour proficiency is a trainer spell), so their Tier 0 waits in the bags
-- until then. Only characters created after the next world restart get any of this.
--
-- Reverse: reverse/050_starter_gear.sql

DELETE FROM playercreateinfo_item
 WHERE itemid IN (4500, 3604, 3605, 2512, 2516, 21340)
    OR itemid BETWEEN 300000 AND 399999;

-- bags
INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, 4500, IF(class IN (3, 9), 3, 4) FROM playercreateinfo;

-- hunter kits, by the ranged weapon each race starts with
INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, 3605, 1 FROM playercreateinfo WHERE class = 3 AND race IN (2, 4, 8)      -- bow
UNION ALL
SELECT race, class, 2512, 200 FROM playercreateinfo WHERE class = 3 AND race IN (2, 4, 8)
UNION ALL
SELECT race, class, 3604, 1 FROM playercreateinfo WHERE class = 3 AND race IN (3, 6)         -- gun
UNION ALL
SELECT race, class, 2516, 200 FROM playercreateinfo WHERE class = 3 AND race IN (3, 6);

-- warlock soul bag
INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, 21340, 1 FROM playercreateinfo WHERE class = 9;

-- each class's level-free Tier 0 set
INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT p.race, p.class, i.entry, 1
  FROM playercreateinfo p
  JOIN (SELECT 1 AS class, 189 AS itemset         -- warrior: Valor
        UNION ALL SELECT  2, 188                  -- paladin: Lightforge
        UNION ALL SELECT  3, 186                  -- hunter: Beaststalker's
        UNION ALL SELECT  4, 184                  -- rogue: Shadowcraft
        UNION ALL SELECT  5, 182                  -- priest: Devout
        UNION ALL SELECT  7, 187                  -- shaman: Elements
        UNION ALL SELECT  8, 181                  -- mage: Magister's
        UNION ALL SELECT  9, 183                  -- warlock: Dreadmist
        UNION ALL SELECT 11, 185) t0              -- druid: Wildheart
    ON t0.class = p.class
  JOIN item_template i ON i.itemset = t0.itemset AND i.entry BETWEEN 300000 AND 399999;
