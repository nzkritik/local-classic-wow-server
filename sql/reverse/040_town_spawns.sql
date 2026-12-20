-- db: classicmangos
-- Reverse of 040_town_spawns: removes the forty town spawns.
DELETE FROM creature WHERE guid BETWEEN 6100001 AND 6100999;
