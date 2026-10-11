-- db: classicmangos
-- Reverse of 150_no_dungeon_keys: the stock locks and flags.

UPDATE gameobject_template SET data1 = 1159, flags = 34 WHERE entry = 174626;
UPDATE gameobject_template SET data1 = 1562, flags = 34 WHERE entry IN (177221, 179549, 179550);
UPDATE gameobject_template SET data1 = 680,  flags = 34 WHERE entry IN (161460, 170559, 170560);
UPDATE gameobject_template SET data1 = 879,  flags = 34 WHERE entry = 175368;
