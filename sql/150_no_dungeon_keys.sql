-- db: classicmangos
-- 150_no_dungeon_keys — the doors that gate a whole dungeon or wing behind a key
-- open for anyone. With Instance.IgnoreAttunement = 1 in mangosd.conf (core
-- commit "Instance: Add Instance.IgnoreAttunement") for the entrance checks
-- (Onyxia, BWL, Naxxramas) and UBRS's Seal of Ascension, no instance needs an
-- attunement or key to get in.
--
-- A door (gameobject type 0) is locked by data1 = Lock.dbc id and flag 2
-- (GO_FLAG_LOCKED); both are cleared. In-dungeon side content keeps its keys:
-- prison cells, Relic Coffers, Gordok doors, the Scarlet Key, Workshop Key,
-- Viewing Room, Stratholme's King's Square and Gauntlet gates (event doors).
-- Stock rows are edited in place; reverse/150 puts the stock values back.

UPDATE gameobject_template SET data1 = 0, flags = flags & ~2 WHERE entry IN (
    174626,                     -- Scholomance Door           (Skeleton Key)
    177221, 179549, 179550,     -- Dire Maul doors            (Crescent Key)
    161460, 170559, 170560,     -- BRD: Shadowforge Lock, Shadowforge Gates (Shadowforge Key)
    175368                      -- Stratholme Service Entrance Gate (Key to the City)
);
