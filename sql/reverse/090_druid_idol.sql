-- db: classicmangos
-- Reverse of 090_druid_idol: removes the idol and its starting-item rows.
-- Copies already handed out sit in character inventories; this does not touch them.
DELETE FROM playercreateinfo_item WHERE itemid = 400002;
DELETE FROM item_template WHERE entry = 400002;
