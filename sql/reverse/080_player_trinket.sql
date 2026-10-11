-- db: classicmangos
-- Reverse of 080_player_trinket: removes the trinket and its starting-item rows.
--
-- Copies already in characters' bags are NOT touched here. Take them back first
-- with reverse/oneoff/player_trinket.sql (server stopped): an item whose template no
-- longer exists is reported and dropped by the core when its owner loads.

DELETE FROM playercreateinfo_item WHERE itemid = 400001;
DELETE FROM item_template WHERE entry = 400001;
