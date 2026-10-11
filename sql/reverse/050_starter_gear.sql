-- db: classicmangos
-- Reverse of 050_starter_gear: the extra starting items. Characters already
-- created keep what they were given.
DELETE FROM playercreateinfo_item
 WHERE itemid IN (4500, 3604, 3605, 2512, 2516, 21340)
    OR itemid BETWEEN 300000 AND 399999;
