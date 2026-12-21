-- db: classicmangos
-- Reverse of 170_instance_caps: the stock player caps.

UPDATE instance_template SET maxPlayers = 5  WHERE map IN (230, 289, 329, 429);
UPDATE instance_template SET maxPlayers = 10 WHERE map IN (33, 34, 36, 43, 47, 48, 70, 90, 109, 129, 189, 209, 229, 349, 389);
UPDATE instance_template SET maxPlayers = 20 WHERE map IN (309, 509);
