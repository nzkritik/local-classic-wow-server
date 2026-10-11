-- db: classicmangos
-- 110_shaman_totem — "Totem of the Elder Storm": the shaman counterpart to
-- 090's druid idol. A starting relic for every new shaman.
--
--   500 Armor
--   Use:   melee attack speed +50% for 30 sec, 2 min cooldown, unlimited uses
--          spell 13494 "Haste" — Manual Crowd Pummeler's effect
--   Equip: Reincarnation cooldown 10 min shorter  spell 27797 (Totem of Rebirth)
--   Equip: Mana and Health totems cost 20% less   spell 24436
--   Equip: Ghost Wolf speed +15%                  spell 22801
--   Equip: Lightning Shield damage +100%          spell 24499
--
-- One buff per shaman role — utility, restoration, travel, elemental — all of
-- them spells stock items already apply, so the client has their tooltip text.
--
-- Every Equip: line is SPELL_AURA_ADD_FLAT_MODIFIER (107) or
-- SPELL_AURA_ADD_PCT_MODIFIER (108), real spell modifiers through
-- Aura::HandleAddModifier. **None of the stock totem buffs could be used**:
-- Totem of Rage (shock damage), Totem of the Storm (lightning damage), Totem of
-- Life and Totem of Sustaining (Lesser Healing Wave) are all
-- SPELL_AURA_OVERRIDE_CLASS_SCRIPTS (112), which does nothing on this core —
-- Aura::HandleOverrideClassScript only calls RegisterOverrideScriptAura, and
-- the registry is read back for script ids 831-835, 2228 and 2388-2390 only.
-- See the note in 090.
--
-- 24499 is the strong one: on its stock item (Wushoolay's Charm of Spirits) it
-- is a 15 second use effect, and here it is permanent while equipped, so
-- Lightning Shield hits for double. Drop slot 5 if that is too much.
--
-- Unlimited charges and the 2 min cooldown work exactly as in 090 and 100, and
-- cooldowns record the item id that set them, so the four items casting spell
-- 13494 do not share one.
--
-- Shamans only. The relic slot already refuses a totem from anything but a
-- shaman (Player::ViableEquipSlots, INVTYPE_RELIC ->
-- ITEM_SUBCLASS_ARMOR_TOTEM), and AllowableClass = 64 says so on the item too.
--
-- Real players only, by the same route as 080, 090 and 100:
-- PlayerbotFactory::ClearInventory keeps nothing but random-quest items, over
-- bags and equipped slots alike.
--
-- Entry 400004 is in the 400000-400999 range the README reserves for new items
-- that copy nothing. The row is a copy of stock Totem of Rage (22395).
--
-- Shamans are Orc (2), Tauren (6) and Troll (8). Only characters created after
-- the next world restart get it.
--
-- Reverse: reverse/110_shaman_totem.sql

SET @entry := 400004;

DELETE FROM playercreateinfo_item WHERE itemid = @entry;
DELETE FROM item_template WHERE entry = @entry;

DROP TEMPORARY TABLE IF EXISTS storm_totem;
CREATE TEMPORARY TABLE storm_totem SELECT * FROM item_template WHERE entry = 22395;

UPDATE storm_totem SET
    entry = @entry,
    name = 'Totem of the Elder Storm',
    description = 'The elements answer those who walk this world themselves.',
    Quality = 4, Flags = 0, BuyCount = 1, BuyPrice = 0, SellPrice = 0,
    class = 4, subclass = 9, InventoryType = 28,
    AllowableClass = 64, AllowableRace = -1,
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
    spellid_2 = 27797, spelltrigger_2 = 1, spellcharges_2 = 0, spellppmRate_2 = 0,
    spellcooldown_2 = -1, spellcategory_2 = 0, spellcategorycooldown_2 = -1,
    spellid_3 = 24436, spelltrigger_3 = 1, spellcharges_3 = 0, spellppmRate_3 = 0,
    spellcooldown_3 = -1, spellcategory_3 = 0, spellcategorycooldown_3 = -1,
    spellid_4 = 22801, spelltrigger_4 = 1, spellcharges_4 = 0, spellppmRate_4 = 0,
    spellcooldown_4 = -1, spellcategory_4 = 0, spellcategorycooldown_4 = -1,
    spellid_5 = 24499, spelltrigger_5 = 1, spellcharges_5 = 0, spellppmRate_5 = 0,
    spellcooldown_5 = -1, spellcategory_5 = 0, spellcategorycooldown_5 = -1,
    startquest = 0, itemset = 0, RandomProperty = 0, DisenchantID = 0,
    MaxDurability = 0, PageText = 0, lockid = 0, area = 0, Map = 0, BagFamily = 0,
    ScriptName = '', Duration = 0, ExtraFlags = 0;

INSERT INTO item_template SELECT * FROM storm_totem;
DROP TEMPORARY TABLE storm_totem;

INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, @entry, 1 FROM playercreateinfo WHERE class = 7;
