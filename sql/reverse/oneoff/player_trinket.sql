-- db: classiccharacters
-- Reverse of oneoff/player_trinket: takes Heart of the Realm (400001) back from every
-- real player's character (every account except RNDBOT*), wherever it now is -
-- bags, equipped, bank or mail.
-- Run with the world server stopped, like the script it reverses.

SET @entry := 400001;

DROP TEMPORARY TABLE IF EXISTS pt_items;
CREATE TEMPORARY TABLE pt_items (guid INT UNSIGNED NOT NULL PRIMARY KEY)
SELECT ii.guid
  FROM item_instance ii
  JOIN characters c ON c.guid = ii.owner_guid
  JOIN classicrealmd.account a ON a.id = c.account
 WHERE a.username NOT LIKE 'RNDBOT%' AND ii.itemEntry = @entry;

DELETE ci FROM character_inventory ci JOIN pt_items d ON d.guid = ci.item;
DELETE mi FROM mail_items mi JOIN pt_items d ON d.guid = mi.item_guid;
DELETE ii FROM item_instance ii JOIN pt_items d ON d.guid = ii.guid;

SELECT COUNT(*) AS trinkets_removed FROM pt_items;
DROP TEMPORARY TABLE pt_items;
