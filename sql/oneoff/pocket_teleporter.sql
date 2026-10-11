-- db: classiccharacters
-- One-off (never run by ./apply.sh on its own): put the 120 Steamwheedle Pocket
-- Teleporter (400005) into the backpack of every existing character that
-- belongs to a real player - every account except the RNDBOT* random-bot
-- accounts - and does not already own one. New characters get it from
-- playercreateinfo_item instead.
--
-- Run ONLY with the world server stopped. It writes item_instance and
-- character_inventory directly; a running server keeps its own copy of both (a
-- logged-in character's bags would be overwritten on its next save) and its own
-- item guid counter. New guids are taken above the current maximum, which the
-- server re-reads at startup.
--
--   ./apply.sh oneoff/pocket_teleporter
--
-- The first free backpack slot (bag 0, slots 23-38) is used. A character whose
-- backpack is full is skipped and listed; give it ".additem 400005" in game.
-- Running it again changes nothing for characters that already have one.
--
-- Reverse: reverse/oneoff/pocket_teleporter.sql

SET @entry := 400005;

-- Who already has one (reported, left alone)
SELECT c.name AS already_has_it
  FROM characters c
  JOIN classicrealmd.account a ON a.id = c.account
 WHERE a.username NOT LIKE 'RNDBOT%'
   AND EXISTS (SELECT 1 FROM item_instance ii WHERE ii.owner_guid = c.guid AND ii.itemEntry = @entry);

DROP TEMPORARY TABLE IF EXISTS pt_targets;
CREATE TEMPORARY TABLE pt_targets (
    guid      INT UNSIGNED NOT NULL PRIMARY KEY,
    slot      TINYINT UNSIGNED NULL,
    item_guid INT UNSIGNED NULL
);

INSERT INTO pt_targets (guid)
SELECT c.guid
  FROM characters c
  JOIN classicrealmd.account a ON a.id = c.account
 WHERE a.username NOT LIKE 'RNDBOT%'
   AND NOT EXISTS (SELECT 1 FROM item_instance ii WHERE ii.owner_guid = c.guid AND ii.itemEntry = @entry);

-- First free backpack slot
UPDATE pt_targets t
   SET t.slot = (
       SELECT MIN(s.slot)
         FROM (SELECT 23 AS slot UNION ALL SELECT 24 UNION ALL SELECT 25 UNION ALL SELECT 26
               UNION ALL SELECT 27 UNION ALL SELECT 28 UNION ALL SELECT 29 UNION ALL SELECT 30
               UNION ALL SELECT 31 UNION ALL SELECT 32 UNION ALL SELECT 33 UNION ALL SELECT 34
               UNION ALL SELECT 35 UNION ALL SELECT 36 UNION ALL SELECT 37 UNION ALL SELECT 38) s
        WHERE s.slot NOT IN (SELECT ci.slot FROM character_inventory ci
                              WHERE ci.guid = t.guid AND ci.bag = 0));

-- Next item guids above the current maximum
SET @base := (SELECT COALESCE(MAX(guid), 0) FROM item_instance);
SET @n := 0;
UPDATE pt_targets SET item_guid = @base + (@n := @n + 1) WHERE slot IS NOT NULL ORDER BY guid;

-- Soulbound (flags 1), as a Binds-when-picked-up item is once it is in the bags.
-- charges and enchantments use the same space-terminated format as every other row.
INSERT INTO item_instance (guid, owner_guid, itemEntry, creatorGuid, giftCreatorGuid, count,
                           duration, charges, flags, enchantments, randomPropertyId,
                           durability, itemTextId)
SELECT item_guid, guid, @entry, 0, 0, 1,
       0, '0 0 0 0 0 ', 1, '0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 ', 0,
       0, 0
  FROM pt_targets WHERE item_guid IS NOT NULL;

INSERT INTO character_inventory (guid, bag, slot, item, item_template)
SELECT guid, 0, slot, item_guid, @entry FROM pt_targets WHERE item_guid IS NOT NULL;

SELECT c.name AS `character`,
       IF(t.item_guid IS NULL, 'SKIPPED - backpack full',
          CONCAT('added to backpack slot ', t.slot - 22, ' (item guid ', t.item_guid, ')')) AS result
  FROM pt_targets t JOIN characters c ON c.guid = t.guid
 ORDER BY c.name;

DROP TEMPORARY TABLE pt_targets;
