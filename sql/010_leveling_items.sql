-- db: classicmangos
-- 010_leveling_items — level-free copies of gear for the city vendors (020).
--
-- Copied:
--   * the nine classic Tier 2 sets (itemset 210-218)          buy 5 g, sells 1 g
--   * pre-60 dungeon sets and Tier 0, the level 58 PvP rank sets   buy 2 g, sells 50 s
--   * blue level 50-59 weapons, shields, off-hands and relics      buy 2 g, sells 50 s
--
-- New entry = original entry + 300000, so a copy's original is always entry - 300000.
-- Copies keep stats, quality, class, bonding and itemset: set bonuses still fire,
-- because the core counts pieces by itemset (Item.cpp, AddItemsSetItem), though
-- the client tooltip won't list a copy as a set member. Every level, honour-rank,
-- reputation and skill gate is cleared. DisenchantID is cleared too, so a 2 g copy
-- can't be turned into enchanting materials.
--
-- Reverse: reverse/010_leveling_items.sql

DELETE FROM item_template WHERE entry BETWEEN 300000 AND 399999;

DROP TEMPORARY TABLE IF EXISTS lev_pick;
CREATE TEMPORARY TABLE lev_pick (
    entry INT UNSIGNED NOT NULL PRIMARY KEY,
    buy   INT UNSIGNED NOT NULL,
    sell  INT UNSIGNED NOT NULL
);

-- Tier 2
INSERT INTO lev_pick
SELECT entry, 50000, 10000 FROM item_template
 WHERE itemset BETWEEN 210 AND 218;

-- pre-60 dungeon sets, Tier 0 and the PvP rank sets
INSERT INTO lev_pick
SELECT entry, 20000, 5000 FROM item_template
 WHERE itemset IN (1, 81, 121, 122, 123, 124, 161, 162, 163, 520,          -- dungeon sets
                   181, 182, 183, 184, 185, 186, 187, 188, 189,            -- Tier 0
                   281, 282, 301, 341, 342, 343, 344, 345, 346, 347, 348,  -- PvP rank sets
                   361, 362, 381, 382, 401);

-- blue level 50-59 weapons, shields, off-hands and relics: test and NPC-only
-- items dropped, one copy per name
INSERT IGNORE INTO lev_pick
SELECT MIN(entry), 20000, 5000 FROM item_template
 WHERE Quality = 3 AND RequiredLevel BETWEEN 50 AND 59
   AND (class = 2 OR (class = 4 AND subclass IN (6, 7, 8, 9)) OR InventoryType = 23)
   AND name NOT REGEXP '^[0-9]+ Test|\\(TEST\\)|^Monster - '
 GROUP BY name;

DROP TEMPORARY TABLE IF EXISTS lev_items;
CREATE TEMPORARY TABLE lev_items LIKE item_template;
INSERT INTO lev_items
SELECT i.* FROM item_template i JOIN lev_pick p ON p.entry = i.entry;

UPDATE lev_items i JOIN lev_pick p ON p.entry = i.entry
   SET i.BuyPrice = p.buy, i.SellPrice = p.sell;

UPDATE lev_items SET
    entry                     = entry + 300000,
    RequiredLevel             = 0,
    requiredhonorrank         = 0,
    RequiredCityRank          = 0,
    RequiredReputationFaction = 0,
    RequiredReputationRank    = 0,
    RequiredSkill             = 0,
    RequiredSkillRank         = 0,
    requiredspell             = 0,
    BuyCount                  = 1,
    startquest                = 0,
    DisenchantID              = 0;

INSERT INTO item_template SELECT * FROM lev_items;

DROP TEMPORARY TABLE lev_items;
DROP TEMPORARY TABLE lev_pick;
