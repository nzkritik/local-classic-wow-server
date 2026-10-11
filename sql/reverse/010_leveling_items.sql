-- db: classicmangos
-- Reverse of 010_leveling_items: removes every copy (entries 300000-399999).
-- Undo 040, 030 and 020 first. Copies already bought stay in character
-- inventories but have no template left, so the core drops them on login.
DELETE FROM item_template WHERE entry BETWEEN 300000 AND 399999;
