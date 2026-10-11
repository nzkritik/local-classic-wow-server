-- db: classicmangos
-- 080_player_trinket — "Heart of the Realm": a deliberately overpowered trinket
-- for real players, and a starting item for every new character.
--
--   +20 Strength, Agility, Stamina, Intellect and Spirit
--   +30 Fire, Nature, Frost, Shadow and Arcane resistance (Holy is left out, as on
--       every "all resistances" item in the game)
--   Equip: run speed +15%           spell 22590 "15% speed bonus"
--   Equip: hit with attacks +2%     spell 15465 "Increased Hit Chance 2"
--   Equip: hit with spells +2%      spell 23729 "Increased Spell Hit Chance 2"
--   Equip: mount speed +3%          spell 13587 "Mount Speed" (Carrot on a Stick's)
--   Equip: a ring of light on the ground   spell 22580 "Glowy (Yellow)"
--
-- The five equip spells are stock, so the client already has their tooltip
-- text, and none of their aura types (31, 54, 55, 130, 4) is touched by 075's
-- +25% or 085's.
-- Mount speed uses aura 130 (MOD_MOUNTED_SPEED_ALWAYS), which stacks on top of
-- the mount's own speed; aura 32 would only compete with it (Unit::UpdateSpeed
-- takes the highest). It is the same spell as Carrot on a Stick, and passive
-- auras stack with themselves (Unit::AddSpellAuraHolder), so wearing both
-- gives +3% twice (x1.03 x1.03, about +6%).
-- The glow is the whole point of slot 5. In 1.12 a persistent character effect
-- comes from the state kit in the client's SpellVisual.dbc (field 4), which the
-- client plays for as long as the aura is on the unit. The "Glowy (colour)"
-- spells exist for exactly this and nothing else: Effect 6 / aura 4 (dummy,
-- SPELL_AURA_DUMMY, no handler and no logging in Aura::HandleAuraDummy),
-- targeting self, 0 mana, instant, DurationIndex 21 = -1 so it never expires.
--
-- Attributes 384 is SPELL_ATTR_DO_NOT_DISPLAY | SPELL_ATTR_DO_NOT_LOG, which
-- hides the buff icon and the combat-log line but NOT the aura itself:
-- SpellAuraHolder::IsNeedVisibleSlot only withholds a slot from PASSIVE auras
-- (attribute 0x40, which these do not have), so the aura still takes a visible
-- slot, the client is told about it, and the glow plays. Glow on, no icon.
--
-- 22580's stock visual (6592) is a full-body glow, which is heavy on something
-- worn permanently, so client/make_spell_patch.py rewrites its SpellVisual to
-- 6662 — a ring on the ground at the character's feet
-- (spells\barkskin_state_base.mdx). The spell itself is untouched; the
-- 1.12 client reads the visual from its own Spell.dbc, so that is the only
-- place it can change. See VISUAL_OVERRIDES there for the alternatives and for
-- how to put the body glow back.
--
-- The colour palette, should a different one suit better — swap the one id:
--   22518 Red     22576 Blue    22577 Green   22578 Black
--   22579 Orange  22580 Yellow  22581 Purple  26388 NoColor
-- None is used by a stock item or cast by any creature, so none collides.
-- Changing colour means changing which spell the override targets too.
--
-- Legendary, Binds when picked up, Unique, no level requirement, no sell price.
--
-- Real players only: nothing sells or drops it and it is soulbound. Random
-- playerbots have their inventory cleared by PlayerbotFactory::Randomize
-- (ClearInventory keeps nothing but random-quest items), so a newly created bot
-- loses its starting copy before it plays. Existing characters get it only from
-- the one-off delivery in oneoff/.
--
-- Entry 400001 sits OUTSIDE the 300000-399999 copy range on purpose: 010 and 050
-- (and their reverses) delete that whole range, and 020 draws vendor stock from it.
--
-- The row is a copy of a stock trinket (17064, Shard of the Scale), so every
-- column not set below keeps a sane stock value.
--
-- playercreateinfo_item has no wildcard, so there is one row per race/class
-- combination. Only characters created after the next world restart get it.
--
-- Reverse: reverse/080_player_trinket.sql

SET @entry := 400001;

DELETE FROM playercreateinfo_item WHERE itemid = @entry;
DELETE FROM item_template WHERE entry = @entry;

DROP TEMPORARY TABLE IF EXISTS op_trinket;
CREATE TEMPORARY TABLE op_trinket SELECT * FROM item_template WHERE entry = 17064;

UPDATE op_trinket SET
    entry = @entry,
    name = 'Heart of the Realm',
    description = 'Carried only by those who walk this world themselves.',
    Quality = 5, Flags = 0, BuyCount = 1, BuyPrice = 0, SellPrice = 0,
    InventoryType = 12, AllowableClass = -1, AllowableRace = -1,
    ItemLevel = 60, RequiredLevel = 0, RequiredSkill = 0, RequiredSkillRank = 0,
    requiredspell = 0, requiredhonorrank = 0, RequiredCityRank = 0,
    RequiredReputationFaction = 0, RequiredReputationRank = 0,
    maxcount = 1, stackable = 1, bonding = 1,
    -- ITEM_MOD_*: 3 agility, 4 strength, 5 intellect, 6 spirit, 7 stamina
    stat_type1 = 4, stat_value1 = 20,
    stat_type2 = 3, stat_value2 = 20,
    stat_type3 = 7, stat_value3 = 20,
    stat_type4 = 5, stat_value4 = 20,
    stat_type5 = 6, stat_value5 = 20,
    stat_type6 = 0, stat_value6 = 0, stat_type7 = 0, stat_value7 = 0,
    stat_type8 = 0, stat_value8 = 0, stat_type9 = 0, stat_value9 = 0,
    stat_type10 = 0, stat_value10 = 0,
    armor = 0, block = 0,
    holy_res = 0, fire_res = 30, nature_res = 30, frost_res = 30, shadow_res = 30, arcane_res = 30,
    spellid_1 = 22590, spelltrigger_1 = 1, spellcharges_1 = 0, spellppmRate_1 = 0,
    spellcooldown_1 = -1, spellcategory_1 = 0, spellcategorycooldown_1 = -1,
    spellid_2 = 15465, spelltrigger_2 = 1, spellcharges_2 = 0, spellppmRate_2 = 0,
    spellcooldown_2 = -1, spellcategory_2 = 0, spellcategorycooldown_2 = -1,
    spellid_3 = 23729, spelltrigger_3 = 1, spellcharges_3 = 0, spellppmRate_3 = 0,
    spellcooldown_3 = -1, spellcategory_3 = 0, spellcategorycooldown_3 = -1,
    spellid_4 = 13587, spelltrigger_4 = 1, spellcharges_4 = 0, spellppmRate_4 = 0,
    spellcooldown_4 = -1, spellcategory_4 = 0, spellcategorycooldown_4 = -1,
    spellid_5 = 22580, spelltrigger_5 = 1, spellcharges_5 = 0, spellppmRate_5 = 0,
    spellcooldown_5 = -1, spellcategory_5 = 0, spellcategorycooldown_5 = -1,
    startquest = 0, itemset = 0, RandomProperty = 0, DisenchantID = 0,
    MaxDurability = 0, PageText = 0, lockid = 0, area = 0, Map = 0, BagFamily = 0,
    ScriptName = '', Duration = 0, ExtraFlags = 0;

INSERT INTO item_template SELECT * FROM op_trinket;
DROP TEMPORARY TABLE op_trinket;

INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, @entry, 1 FROM playercreateinfo;
