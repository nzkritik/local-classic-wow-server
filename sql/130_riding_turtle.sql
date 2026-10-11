-- db: classicmangos
-- 130_riding_turtle — a +40% Riding Turtle for every new character, usable
-- from level 1 with no Riding skill.
--
--   400006  Riding Turtle (item), a copy of stock 23720
--   30174   Riding Turtle (spell), given a +40% mounted speed effect
--
-- The turtle is a Burning Crusade mount that the 1.12 client already carries:
-- spell 30174 is in its Spell.dbc, creature 17266's display 17158 resolves to
-- Creature\RidingTurtle\RidingTurtle.m2 in patch.MPQ, and item display 36474
-- is the Ability_Hunter_Pet_Turtle icon. No client patch is needed. Nothing in
-- the stock DB sells or drops 23720, so nobody else has one.
--
-- Speed. Stock 30174 only has the mount aura (78) - you walk at normal speed
-- while sitting on it. Effect 2 becomes the same speed aura the 60% mounts use
-- (6 / aura 32 SPELL_AURA_MOD_INCREASE_MOUNTED_SPEED, self), copied from
-- Brown Horse (458) with 39 + 1 die = 40 instead of 59 + 1 = 60. Movement
-- speed is set by the server (force speed packets), so the client's own
-- Spell.dbc, which still has no effect 2, does not matter; its tooltip text
-- ("It may be slow, but it gets you off your feet!") names no number.
-- For scale: Aspect of the Cheetah 30%, Travel Form 40%, level-40 mounts 60%.
-- 080's trinket adds its +3% mount speed on top (aura 130 stacks).
-- Aura 32 is not touched by 075/085, and spell family 0 is outside
-- Rate.ClassSpell, so nothing else rescales it.
--
-- No level or Riding check exists on the spell itself (Spell::CheckCast's
-- SPELL_AURA_MOUNTED case only checks water, transports and AQ40), so the
-- item's RequiredLevel/RequiredSkill are the only gates, and both are 0 here.
--
-- Rare, Binds when picked up, Unique, no sell price. Real players only, like
-- 080/120: random bots lose it to PlayerbotFactory::ClearInventory. Existing
-- characters: oneoff/riding_turtle.sql (server stopped).
--
-- Rule 5: 30174's effect-2 columns are all 0 in stock, so the reverse zeroes
-- them again instead of keeping a backup table.
--
-- Reverse: reverse/130_riding_turtle.sql

SET @entry := 400006;

-- the spell: effect 2 = Brown Horse's speed effect, at 40%
UPDATE spell_template t JOIN spell_template s ON s.Id = 458
   SET t.Effect2 = s.Effect2, t.EffectDieSides2 = s.EffectDieSides2, t.EffectBaseDice2 = s.EffectBaseDice2,
       t.EffectDicePerLevel2 = s.EffectDicePerLevel2, t.EffectRealPointsPerLevel2 = s.EffectRealPointsPerLevel2,
       t.EffectBasePoints2 = 39,
       t.EffectMechanic2 = s.EffectMechanic2, t.EffectImplicitTargetA2 = s.EffectImplicitTargetA2,
       t.EffectImplicitTargetB2 = s.EffectImplicitTargetB2, t.EffectRadiusIndex2 = s.EffectRadiusIndex2,
       t.EffectApplyAuraName2 = s.EffectApplyAuraName2, t.EffectAmplitude2 = s.EffectAmplitude2,
       t.EffectMultipleValue2 = s.EffectMultipleValue2, t.EffectChainTarget2 = s.EffectChainTarget2,
       t.EffectItemType2 = s.EffectItemType2, t.EffectMiscValue2 = s.EffectMiscValue2,
       t.EffectTriggerSpell2 = s.EffectTriggerSpell2, t.EffectPointsPerComboPoint2 = s.EffectPointsPerComboPoint2,
       t.EffectBonusCoefficient2 = s.EffectBonusCoefficient2, t.EffectBonusCoefficientFromAP2 = s.EffectBonusCoefficientFromAP2
 WHERE t.Id = 30174;

-- the item
DELETE FROM playercreateinfo_item WHERE itemid = @entry;
DELETE FROM item_template WHERE entry = @entry;

DROP TEMPORARY TABLE IF EXISTS riding_turtle;
CREATE TEMPORARY TABLE riding_turtle SELECT * FROM item_template WHERE entry = 23720;
UPDATE riding_turtle SET
    entry = @entry,
    description = 'Slow and steady. Well - steadier than walking.',
    Quality = 3, BuyPrice = 0, SellPrice = 0,
    AllowableClass = -1, AllowableRace = -1, ItemLevel = 1,
    RequiredLevel = 0, RequiredSkill = 0, RequiredSkillRank = 0,
    maxcount = 1, stackable = 1, bonding = 1;
INSERT INTO item_template SELECT * FROM riding_turtle;
DROP TEMPORARY TABLE riding_turtle;

INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, @entry, 1 FROM playercreateinfo;
