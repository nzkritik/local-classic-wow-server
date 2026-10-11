-- db: classicmangos
-- Reverse of 140_levelup_items: drops both tables. Items already handed out stay
-- with their owners. Turn GrantItemsOnLevelUp off too, or the core logs an error
-- for the missing table at startup.

DROP TABLE IF EXISTS player_levelup_item;
DROP TABLE IF EXISTS player_levelup_spell;
