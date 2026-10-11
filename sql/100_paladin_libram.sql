-- db: classicmangos
-- 100_paladin_libram — "Libram of the Kindled Dawn": the paladin counterpart to
-- 090's druid idol. A starting relic for every new paladin.
--
--   500 Armor
--   Use:   melee attack speed +50% for 30 sec, 2 min cooldown, unlimited uses
--          spell 13494 "Haste" — Manual Crowd Pummeler's effect
--   Equip: Devotion Aura armor +55              spell 27850 (Libram of Truth)
--   Equip: Seals cost 20 less mana              spell 27848 (Libram of Hope)
--   Equip: Cleanse costs 25 less mana           spell 27847 (Libram of Grace)
--   Equip: Seal of the Crusader +48 attack power spell 28852 (Libram of Fervor)
--
-- One buff per paladin role — protection, retribution, holy utility, melee —
-- from the stock librams, so the client already has their tooltip text.
--
-- Every Equip: line is SPELL_AURA_ADD_FLAT_MODIFIER (107), a real spell
-- modifier through Aura::HandleAddModifier. The librams that use
-- SPELL_AURA_OVERRIDE_CLASS_SCRIPTS (112) or a dummy — Libram of Divinity and
-- Libram of Light, both "Increased Flash of Light Healing" — do nothing on this
-- core and are deliberately not used. See the note in 090 for why.
--
-- 27850 and 28852 target their spells through spell_affect rows and family
-- masks that already exist; nothing new is added to spell_affect.
--
-- Unlimited charges and the 2 min cooldown work exactly as in 090: the charge
-- block in Spell::TakeCastItem is skipped when spellcharges is 0, and
-- Player::AddCooldown takes spellcooldown because it is >= 0. Cooldowns record
-- the item id that set them, so this does not reach the Manual Crowd Pummeler,
-- 090's idol or 110's totem even though all of them cast spell 13494.
--
-- Paladins only. The relic slot already refuses a libram from anything but a
-- paladin (Player::ViableEquipSlots, INVTYPE_RELIC ->
-- ITEM_SUBCLASS_ARMOR_LIBRAM), and AllowableClass = 2 says so on the item too.
--
-- Real players only, by the same route as 080 and 090:
-- PlayerbotFactory::ClearInventory keeps nothing but random-quest items, over
-- bags and equipped slots alike.
--
-- Entry 400003 is in the 400000-400999 range the README reserves for new items
-- that copy nothing. The row is a copy of stock Libram of Truth (22400).
--
-- Paladins are Human (1) and Dwarf (3). Only characters created after the next
-- world restart get it.
--
-- Reverse: reverse/100_paladin_libram.sql

SET @entry := 400003;

DELETE FROM playercreateinfo_item WHERE itemid = @entry;
DELETE FROM item_template WHERE entry = @entry;

DROP TEMPORARY TABLE IF EXISTS dawn_libram;
CREATE TEMPORARY TABLE dawn_libram SELECT * FROM item_template WHERE entry = 22400;

UPDATE dawn_libram SET
    entry = @entry,
    name = 'Libram of the Kindled Dawn',
    description = 'The dawn keeps faith with those who walk this world themselves.',
    Quality = 4, Flags = 0, BuyCount = 1, BuyPrice = 0, SellPrice = 0,
    class = 4, subclass = 7, InventoryType = 28,
    AllowableClass = 2, AllowableRace = -1,
    ItemLevel = 60, RequiredLevel = 0, RequiredSkill = 0, RequiredSkillRank = 0,
    requiredspell = 0, requiredhonorrank = 0, RequiredCityRank = 0,
    RequiredReputationFaction = 0, RequiredReputationRank = 0,
    maxcount = 1, stackable = 1, bonding = 1,
    stat_type1 = 0, stat_value1 = 0, stat_type2 = 0, stat_value2 = 0,
    stat_type3 = 0, stat_value3 = 0, stat_type4 = 0, stat_value4 = 0,
    stat_type5 = 0, stat_value5 = 0, stat_type6 = 0, stat_value6 = 0,
    stat_type7 = 0, stat_value7 = 0, stat_type8 = 0, stat_value8 = 0,
    stat_type9 = 0, stat_value9 = 0, stat_type10 = 0, stat_value10 = 0,
    armor = 500, block = 0,
    holy_res = 0, fire_res = 0, nature_res = 0, frost_res = 0, shadow_res = 0, arcane_res = 0,
    spellid_1 = 13494, spelltrigger_1 = 0, spellcharges_1 = 0, spellppmRate_1 = 0,
    spellcooldown_1 = 120000, spellcategory_1 = 0, spellcategorycooldown_1 = -1,
    spellid_2 = 27850, spelltrigger_2 = 1, spellcharges_2 = 0, spellppmRate_2 = 0,
    spellcooldown_2 = -1, spellcategory_2 = 0, spellcategorycooldown_2 = -1,
    spellid_3 = 27848, spelltrigger_3 = 1, spellcharges_3 = 0, spellppmRate_3 = 0,
    spellcooldown_3 = -1, spellcategory_3 = 0, spellcategorycooldown_3 = -1,
    spellid_4 = 27847, spelltrigger_4 = 1, spellcharges_4 = 0, spellppmRate_4 = 0,
    spellcooldown_4 = -1, spellcategory_4 = 0, spellcategorycooldown_4 = -1,
    spellid_5 = 28852, spelltrigger_5 = 1, spellcharges_5 = 0, spellppmRate_5 = 0,
    spellcooldown_5 = -1, spellcategory_5 = 0, spellcategorycooldown_5 = -1,
    startquest = 0, itemset = 0, RandomProperty = 0, DisenchantID = 0,
    MaxDurability = 0, PageText = 0, lockid = 0, area = 0, Map = 0, BagFamily = 0,
    ScriptName = '', Duration = 0, ExtraFlags = 0;

INSERT INTO item_template SELECT * FROM dawn_libram;
DROP TEMPORARY TABLE dawn_libram;

INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, @entry, 1 FROM playercreateinfo WHERE class = 2;
