-- db: classiccharacters
-- Reverse of oneoff/riding_turtle: takes the Riding Turtle (400006) back from
-- every character on a non-bot account, wherever it now is - bags, bank or
-- mail. This includes copies those characters got at creation.
-- Run with the world server stopped, like the script it reverses.

SET @entry := 400006;

DROP TEMPORARY TABLE IF EXISTS rt_items;
CREATE TEMPORARY TABLE rt_items (guid INT UNSIGNED NOT NULL PRIMARY KEY)
SELECT ii.guid
  FROM item_instance ii
  JOIN characters c ON c.guid = ii.owner_guid
  JOIN classicrealmd.account a ON a.id = c.account
 WHERE a.username NOT LIKE 'RNDBOT%' AND ii.itemEntry = @entry;

DELETE ci FROM character_inventory ci JOIN rt_items p ON p.guid = ci.item;
DELETE mi FROM mail_items mi JOIN rt_items p ON p.guid = mi.item_guid;
DELETE ii FROM item_instance ii JOIN rt_items p ON p.guid = ii.guid;

SELECT COUNT(*) AS turtles_removed FROM rt_items;
DROP TEMPORARY TABLE rt_items;
