-- db: classicmangos
-- 140_levelup_items — items a class needs for its abilities, handed out at the
-- level the ability arrives, instead of from a class quest or a vendor.
--
-- Read at startup by the core (ObjectMgr::LoadPlayerLevelUpItems, core commit on
-- `custom`, "Player: Grant class rewards on level-up and login") and handed out by
-- Player::GrantLevelUpRewards when GrantItemsOnLevelUp = 1: on level-up, and on
-- login with LevelUpRewardsOnLogin = 1. Real players only; a character who still
-- has the item (bank included) gets no other, one who destroyed it gets it back,
-- unless they are past max_level (0 = no limit): the level-40 mounts stop at 59,
-- so one sold after the epic arrives stays sold.
-- Full bags: the player is told to make room, and it comes at the next login.
--
-- race_mask / class_mask: 0 = all. A new table, not a stock one: InstallFullDB.sh
-- drops it with the rest of the world DB and ./apply.sh brings it back.
-- Reverse: reverse/140_levelup_items.sql

CREATE TABLE IF NOT EXISTS player_levelup_item (
    race_mask  INT UNSIGNED      NOT NULL DEFAULT 0,
    class_mask INT UNSIGNED      NOT NULL DEFAULT 0,
    level      TINYINT UNSIGNED  NOT NULL,
    max_level  TINYINT UNSIGNED  NOT NULL DEFAULT 0,
    item       MEDIUMINT UNSIGNED NOT NULL,
    amount     TINYINT UNSIGNED  NOT NULL DEFAULT 1,
    comment    VARCHAR(255)      NOT NULL DEFAULT '',
    PRIMARY KEY (race_mask, class_mask, item)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb3 COMMENT = 'custom: items granted on level-up (140)';

-- max_level came later (core "Player: Add max_level to player_levelup_item")
ALTER TABLE player_levelup_item ADD COLUMN IF NOT EXISTS
    max_level TINYINT UNSIGNED NOT NULL DEFAULT 0 AFTER level;

DELETE FROM player_levelup_item;

INSERT INTO player_levelup_item (race_mask, class_mask, level, max_level, item, amount, comment) VALUES
    -- shaman totem spells only cast with the matching totem in the bags; stock
    -- hands them out through Call of Earth/Fire/Water/Air
    (0, 64,  4,  0, 5175, 1, 'Shaman: Earth Totem (Call of Earth)'),
    (0, 64, 10,  0, 5176, 1, 'Shaman: Fire Totem (Call of Fire)'),
    (0, 64, 20,  0, 5177, 1, 'Shaman: Water Totem (Call of Water)'),
    (0, 64, 30,  0, 5178, 1, 'Shaman: Air Totem (Call of Air)'),
    -- Pick Lock (trainer, level 16) needs Thieves' Tools from a vendor
    (0,  8, 16,  0, 5060, 1, 'Rogue: Thieves'' Tools for Pick Lock'),
    -- racial mounts from each race's stock mount vendor, at the level the
    -- riding skill arrives (LearnRidingOnLevelUp: 75 at 40, 150 at 60)
    (  1, 0, 40, 59,  5656, 1, 'Human: Brown Horse Bridle'),
    (  1, 0, 60,  0, 18777, 1, 'Human: Swift Brown Steed'),
    (  2, 0, 40, 59,  1132, 1, 'Orc: Horn of the Timber Wolf'),
    (  2, 0, 60,  0, 18797, 1, 'Orc: Horn of the Swift Timber Wolf'),
    (  4, 0, 40, 59,  5864, 1, 'Dwarf: Gray Ram'),
    (  4, 0, 60,  0, 18787, 1, 'Dwarf: Swift Gray Ram'),
    (  8, 0, 40, 59,  8629, 1, 'Night Elf: Reins of the Striped Nightsaber'),
    (  8, 0, 60,  0, 18902, 1, 'Night Elf: Reins of the Swift Stormsaber'),
    ( 16, 0, 40, 59, 13331, 1, 'Undead: Red Skeletal Horse'),
    ( 16, 0, 60,  0, 18791, 1, 'Undead: Purple Skeletal Warhorse'),
    ( 32, 0, 40, 59, 15290, 1, 'Tauren: Brown Kodo'),
    ( 32, 0, 60,  0, 18794, 1, 'Tauren: Great Brown Kodo'),
    ( 64, 0, 40, 59,  8563, 1, 'Gnome: Red Mechanostrider'),
    ( 64, 0, 60,  0, 18774, 1, 'Gnome: Swift Yellow Mechanostrider'),
    (128, 0, 40, 59,  8588, 1, 'Troll: Whistle of the Emerald Raptor'),
    (128, 0, 60,  0, 18789, 1, 'Troll: Swift Olive Raptor');

-- player_levelup_spell: spells learnt at the level whatever the trainer data
-- says (LearnSpellsOnLevelUp = 1, core "Player: Teach an explicit spell list on
-- level-up"), for any the automatic trainer pass misses. Kritik reached 30
-- without Judgement, which the trainers teach at 4 through spell 10321.
CREATE TABLE IF NOT EXISTS player_levelup_spell (
    race_mask  INT UNSIGNED      NOT NULL DEFAULT 0,
    class_mask INT UNSIGNED      NOT NULL DEFAULT 0,
    level      TINYINT UNSIGNED  NOT NULL,
    spell      MEDIUMINT UNSIGNED NOT NULL,
    comment    VARCHAR(255)      NOT NULL DEFAULT '',
    PRIMARY KEY (race_mask, class_mask, spell)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb3 COMMENT = 'custom: spells learnt on level-up (140)';

DELETE FROM player_levelup_spell;

INSERT INTO player_levelup_spell (race_mask, class_mask, level, spell, comment) VALUES
    (0, 2, 4, 20271, 'Paladin: Judgement');
