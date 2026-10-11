-- db: classicmangos
-- Reverse of 130_riding_turtle: removes the item and its starting-item rows and
-- puts spell 30174 back to stock (no effect 2; every effect-2 column is 0 in stock).
--
-- Copies already in characters' bags are NOT touched here; take them back first
-- with reverse/oneoff/riding_turtle.sql (server stopped).

DELETE FROM playercreateinfo_item WHERE itemid = 400006;
DELETE FROM item_template WHERE entry = 400006;

UPDATE spell_template
   SET Effect2 = 0, EffectDieSides2 = 0, EffectBaseDice2 = 0, EffectDicePerLevel2 = 0,
       EffectRealPointsPerLevel2 = 0, EffectBasePoints2 = 0, EffectMechanic2 = 0,
       EffectImplicitTargetA2 = 0, EffectImplicitTargetB2 = 0, EffectRadiusIndex2 = 0,
       EffectApplyAuraName2 = 0, EffectAmplitude2 = 0, EffectMultipleValue2 = 0,
       EffectChainTarget2 = 0, EffectItemType2 = 0, EffectMiscValue2 = 0,
       EffectTriggerSpell2 = 0, EffectPointsPerComboPoint2 = 0,
       EffectBonusCoefficient2 = 0, EffectBonusCoefficientFromAP2 = 0
 WHERE Id = 30174;
