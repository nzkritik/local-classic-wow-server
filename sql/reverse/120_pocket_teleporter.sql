-- db: classicmangos
-- Reverse of 120_pocket_teleporter: removes the item, its starting-item rows and
-- the item-only Battlegrounds menu (61000 id 7, menu 61007, npc_text 1600002).
--
-- Copies already in characters' bags are NOT touched here: an item whose
-- template no longer exists is reported and dropped by the core when its owner
-- loads. The core patch can stay; with no item nothing opens a self gossip.

DELETE FROM gossip_menu_option WHERE menu_id = 61007 OR (menu_id = 61000 AND id = 7);
DELETE FROM gossip_menu        WHERE entry = 61007;
DELETE FROM npc_text           WHERE ID = 1600002;
DELETE FROM playercreateinfo_item WHERE itemid = 400005;
DELETE FROM item_template WHERE entry = 400005;
