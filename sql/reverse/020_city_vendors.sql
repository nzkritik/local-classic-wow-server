-- db: classicmangos
-- Reverse of 020_city_vendors: the four stock lists and the four vendor NPCs.
-- Undo 040 first so no spawn points at a missing template.
DELETE FROM npc_vendor_template WHERE entry BETWEEN 1600001 AND 1600999;
DELETE FROM creature_template WHERE Entry BETWEEN 2510001 AND 2510004;
