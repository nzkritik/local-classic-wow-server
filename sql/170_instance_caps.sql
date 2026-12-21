-- db: classicmangos
-- 170_instance_caps — every dungeon and the 20-man raids take 5 more players.
-- The 40-man raids (MC, Onyxia, BWL, AQ40, Naxxramas) keep 40.
--
-- The cap is instance_template.maxPlayers; the core reads it at entry
-- (DungeonMap::GetMaxPlayers) and refuses anyone past it, summons included.
-- Absolute values per map, not "+ 5", so running this twice changes nothing.
-- More than 5 players in a dungeon needs a raid group; with stock
-- Quests.IgnoreRaid = 0, quest kills and loot do not count in a raid group.
-- Stock rows are edited in place; reverse/170 puts the stock values back.

UPDATE instance_template SET maxPlayers = 10 WHERE map IN (
    230,    -- Blackrock Depths
    289,    -- Scholomance
    329,    -- Stratholme
    429     -- Dire Maul
);
UPDATE instance_template SET maxPlayers = 15 WHERE map IN (
    33,     -- Shadowfang Keep
    34,     -- The Stockade
    36,     -- The Deadmines
    43,     -- Wailing Caverns
    47,     -- Razorfen Kraul
    48,     -- Blackfathom Deeps
    70,     -- Uldaman
    90,     -- Gnomeregan
    109,    -- Sunken Temple
    129,    -- Razorfen Downs
    189,    -- Scarlet Monastery
    209,    -- Zul'Farrak
    229,    -- Blackrock Spire (Lower and Upper share the map)
    349,    -- Maraudon
    389     -- Ragefire Chasm
);
UPDATE instance_template SET maxPlayers = 25 WHERE map IN (
    309,    -- Zul'Gurub
    509     -- Ruins of Ahn'Qiraj
);
