-- db: classicmangos
-- Reverse of 100_paladin_libram: removes the libram and its starting-item rows.
-- Copies already handed out sit in character inventories; this does not touch them.
DELETE FROM playercreateinfo_item WHERE itemid = 400003;
DELETE FROM item_template WHERE entry = 400003;
