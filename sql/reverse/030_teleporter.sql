-- db: classicmangos
-- Reverse of 030_teleporter: menus, texts, teleport scripts and the NPC.
-- Undo 040 first so no spawn points at a missing template.
DELETE FROM gossip_menu_option  WHERE menu_id BETWEEN 61000 AND 61999;
DELETE FROM gossip_menu         WHERE entry   BETWEEN 61000 AND 61999;
DELETE FROM npc_text            WHERE ID      BETWEEN 1600000 AND 1609999;
DELETE FROM dbscripts_on_gossip WHERE id      BETWEEN 6100000 AND 6199999;
DELETE FROM creature_template   WHERE Entry = 2510005;
