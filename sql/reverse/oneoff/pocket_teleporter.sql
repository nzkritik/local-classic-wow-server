-- db: classiccharacters
-- Reverse of oneoff/pocket_teleporter: takes the Steamwheedle Pocket Teleporter
-- (400005) back from every character on a non-bot account, wherever it now is -
-- bags, bank or mail. This includes copies those characters got at creation.
-- Run with the world server stopped, like the script it reverses.

SET @entry := 400005;

DROP TEMPORARY TABLE IF EXISTS pt_items;
CREATE TEMPORARY TABLE pt_items (guid INT UNSIGNED NOT NULL PRIMARY KEY)
SELECT ii.guid
  FROM item_instance ii
  JOIN characters c ON c.guid = ii.owner_guid
  JOIN classicrealmd.account a ON a.id = c.account
 WHERE a.username NOT LIKE 'RNDBOT%' AND ii.itemEntry = @entry;

DELETE ci FROM character_inventory ci JOIN pt_items p ON p.guid = ci.item;
DELETE mi FROM mail_items mi JOIN pt_items p ON p.guid = mi.item_guid;
DELETE ii FROM item_instance ii JOIN pt_items p ON p.guid = ii.guid;

SELECT COUNT(*) AS teleporters_removed FROM pt_items;
DROP TEMPORARY TABLE pt_items;
