-- db: classicmangos
-- 090_druid_idol — "Idol of the Waking Grove": a starting relic for every new
-- druid, and the one place the Manual Crowd Pummeler effect lives without charges.
--
--   500 Armor
--   Use:   melee attack speed +50% for 30 sec, 2 min cooldown, unlimited uses
--          spell 13494 "Haste" — Manual Crowd Pummeler's effect
--   Equip: Claw and Rake cost 3 less energy      spell 27851 (Idol of Ferocity)
--   Equip: Maul and Swipe cost 3 less rage       spell 28855 (Idol of Brutality)
--   Equip: Wrath and Starfire crit +2%           spell 24433
--   Equip: Healing Touch cast 0.15 sec faster    spell 27846 (Idol of Health)
--
-- One buff per druid role — cat, bear, balance, restoration — so the idol is
-- useful whatever the character grows into. All five spells are stock, so the
-- client already has their tooltip text, and none is touched by 075 or 085
-- (auras 107 and 138 are not in either scale list).
--
-- Every Equip: line is SPELL_AURA_ADD_FLAT_MODIFIER (107), which goes through
-- Aura::HandleAddModifier and becomes a real spell modifier. This matters:
-- SPELL_AURA_OVERRIDE_CLASS_SCRIPTS (112), which most stock relics use, does
-- NOTHING on this core. Aura::HandleOverrideClassScript only calls
-- RegisterOverrideScriptAura, and the registry is read back for script ids
-- 831-835, 2228 and 2388-2390 only (Unit::GetOverrideScript call sites in
-- SpellEffects.cpp:3251 and SpellAuras.cpp:1884, plus the inline switch at
-- SpellAuras.cpp:3463). Idol of the Moon (4555), Idol of Rejuvenation (4415)
-- and every totem buff are inert here, so none of them is used.
--
-- Unlimited charges: spellcharges_1 = 0. Spell::TakeCastItem (Spell.cpp:4348)
-- guards the whole charge block on the value being non-zero, so 0 means the
-- charge counter is never touched and SPELL_FAILED_NO_CHARGES_REMAIN
-- (Spell.cpp:6465) can never fire. A positive count would deplete and leave the
-- item dead; a negative one would destroy it.
--
-- The 2 min cooldown comes from spellcooldown_1 = 120000. Spell 13494 has no
-- cooldown of its own — no RecoveryTime, no category, not even a GCD — and
-- Player::AddCooldown (Player.cpp:20220) only takes the item's value when it is
-- >= 0, which is why the stock Manual Crowd Pummeler (-1) has none at all.
-- Cooldowns are stored with the item id that set them and
-- WorldObject::IsSpellReady (Object.cpp:2733) compares it, so this 2 min
-- cooldown does not reach the Pummeler even though both cast spell 13494.
--
-- Druids only. The relic slot already refuses an idol from anything but a druid
-- (Player::ViableEquipSlots, INVTYPE_RELIC -> ITEM_SUBCLASS_ARMOR_IDOL), and
-- AllowableClass = 1024 says so on the item as well.
--
-- Real players only: random playerbots have PlayerbotFactory::ClearInventory run
-- over them, and its DestroyItemsVisitor keeps nothing but random-quest items —
-- over bags AND equipped slots — so a new bot loses this before it plays.
--
-- Entry 400002 is in the 400000-400999 range the README reserves for new items
-- that copy nothing, next to 080's trinket at 400001.
--
-- The row is a copy of stock Idol of the Moon (23197), so every column not set
-- below keeps a sane idol value (display id, material, sheath and the rest).
--
-- playercreateinfo_item has no wildcard, so there is one row per race: druids
-- are Night Elf (4) and Tauren (6). Only characters created after the next world
-- restart get it.
--
-- Reverse: reverse/090_druid_idol.sql

SET @entry := 400002;

DELETE FROM playercreateinfo_item WHERE itemid = @entry;
DELETE FROM item_template WHERE entry = @entry;

DROP TEMPORARY TABLE IF EXISTS grove_idol;
CREATE TEMPORARY TABLE grove_idol SELECT * FROM item_template WHERE entry = 23197;

UPDATE grove_idol SET
    entry = @entry,
    name = 'Idol of the Waking Grove',
    description = 'The grove stirs for those who walk this world themselves.',
    Quality = 4, Flags = 0, BuyCount = 1, BuyPrice = 0, SellPrice = 0,
    class = 4, subclass = 8, InventoryType = 28,
    AllowableClass = 1024, AllowableRace = -1,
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
    -- Use: the Manual Crowd Pummeler haste, unlimited uses, 2 min cooldown
    spellid_1 = 13494, spelltrigger_1 = 0, spellcharges_1 = 0, spellppmRate_1 = 0,
    spellcooldown_1 = 120000, spellcategory_1 = 0, spellcategorycooldown_1 = -1,
    -- Equip: one idol buff per role
    spellid_2 = 27851, spelltrigger_2 = 1, spellcharges_2 = 0, spellppmRate_2 = 0,
    spellcooldown_2 = -1, spellcategory_2 = 0, spellcategorycooldown_2 = -1,
    spellid_3 = 28855, spelltrigger_3 = 1, spellcharges_3 = 0, spellppmRate_3 = 0,
    spellcooldown_3 = -1, spellcategory_3 = 0, spellcategorycooldown_3 = -1,
    spellid_4 = 24433, spelltrigger_4 = 1, spellcharges_4 = 0, spellppmRate_4 = 0,
    spellcooldown_4 = -1, spellcategory_4 = 0, spellcategorycooldown_4 = -1,
    spellid_5 = 27846, spelltrigger_5 = 1, spellcharges_5 = 0, spellppmRate_5 = 0,
    spellcooldown_5 = -1, spellcategory_5 = 0, spellcategorycooldown_5 = -1,
    startquest = 0, itemset = 0, RandomProperty = 0, DisenchantID = 0,
    MaxDurability = 0, PageText = 0, lockid = 0, area = 0, Map = 0, BagFamily = 0,
    ScriptName = '', Duration = 0, ExtraFlags = 0;

INSERT INTO item_template SELECT * FROM grove_idol;
DROP TEMPORARY TABLE grove_idol;

INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, @entry, 1 FROM playercreateinfo WHERE class = 11;
