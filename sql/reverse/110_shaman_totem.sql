-- db: classicmangos
-- Reverse of 110_shaman_totem: removes the totem and its starting-item rows.
-- Copies already handed out sit in character inventories; this does not touch them.
DELETE FROM playercreateinfo_item WHERE itemid = 400004;
DELETE FROM item_template WHERE entry = 400004;
