-- db: classicmangos
-- 075_equip_spells — +25% on the Equip: spells behind spell damage, healing,
-- attack power, ranged attack power, mana regen and crit chance, rounded up.
--
-- Aura types scaled (SpellAuraDefines.h): 13 spell damage, 135 healing,
-- 99 attack power, 124 ranged attack power, 85 mana regen, 52 melee/ranged crit %,
-- 57 spell crit %, 71 spell crit % by school. Hit chance is not included.
-- Only spells some item applies on equip (spelltrigger = 1): 293 on stock data.
-- 27 of them also power set bonuses, which therefore scale too; none are used by
-- enchantments. Other effects on the same spells are untouched.
--
-- Effect value (Object.cpp, CalculateSpellEffectValue): with EffectDieSides <= 1 it
-- is EffectBasePoints + EffectBaseDice, so the new base points are
--     CEIL((base points + base dice) * 1.25) - base dice.
-- Rounding up means +1% crit becomes +2% and +2% becomes +3%.
--
-- The server reads spell_template, so the new values apply in game. The client
-- tooltip text for these lines comes from its own Spell.dbc and keeps the old
-- numbers unless the client gets a patched Spell.dbc.
--
-- Never compounds: computed from stock values saved once in
-- custom_spell_scale_backup (created on first run, then kept).
-- Reverse: reverse/075_equip_spells.sql

SET @pct := 1.25;

-- the spells items apply on equip, collected first: an IN (... UNION ...) filter
-- straight against spell_template makes MariaDB rescan item_template per spell
DROP TEMPORARY TABLE IF EXISTS eq_spells;
CREATE TEMPORARY TABLE eq_spells (Id INT UNSIGNED NOT NULL PRIMARY KEY);
INSERT IGNORE INTO eq_spells SELECT spellid_1 FROM item_template WHERE spellid_1 > 0 AND spelltrigger_1 = 1;
INSERT IGNORE INTO eq_spells SELECT spellid_2 FROM item_template WHERE spellid_2 > 0 AND spelltrigger_2 = 1;
INSERT IGNORE INTO eq_spells SELECT spellid_3 FROM item_template WHERE spellid_3 > 0 AND spelltrigger_3 = 1;
INSERT IGNORE INTO eq_spells SELECT spellid_4 FROM item_template WHERE spellid_4 > 0 AND spelltrigger_4 = 1;
INSERT IGNORE INTO eq_spells SELECT spellid_5 FROM item_template WHERE spellid_5 > 0 AND spelltrigger_5 = 1;

CREATE TABLE IF NOT EXISTS custom_spell_scale_backup (PRIMARY KEY (Id))
SELECT s.Id,
       s.Effect1, s.EffectApplyAuraName1, s.EffectBasePoints1, s.EffectBaseDice1, s.EffectDieSides1,
       s.Effect2, s.EffectApplyAuraName2, s.EffectBasePoints2, s.EffectBaseDice2, s.EffectDieSides2,
       s.Effect3, s.EffectApplyAuraName3, s.EffectBasePoints3, s.EffectBaseDice3, s.EffectDieSides3
  FROM spell_template s
  JOIN eq_spells e ON e.Id = s.Id
 WHERE (s.Effect1 = 6 AND s.EffectApplyAuraName1 IN (13, 135, 99, 124, 85, 52, 57, 71))
    OR (s.Effect2 = 6 AND s.EffectApplyAuraName2 IN (13, 135, 99, 124, 85, 52, 57, 71))
    OR (s.Effect3 = 6 AND s.EffectApplyAuraName3 IN (13, 135, 99, 124, 85, 52, 57, 71));

DROP TEMPORARY TABLE eq_spells;

-- base dice is unsigned: cast it, or a negative sum would abort the update
UPDATE spell_template s
  JOIN custom_spell_scale_backup b ON b.Id = s.Id
   SET s.EffectBasePoints1 = IF(b.Effect1 = 6 AND b.EffectApplyAuraName1 IN (13, 135, 99, 124, 85, 52, 57, 71)
                                AND b.EffectDieSides1 <= 1 AND b.EffectBasePoints1 + CAST(b.EffectBaseDice1 AS SIGNED) > 0,
                                CEIL(ROUND((b.EffectBasePoints1 + CAST(b.EffectBaseDice1 AS SIGNED)) * @pct, 4)) - CAST(b.EffectBaseDice1 AS SIGNED),
                                b.EffectBasePoints1),
       s.EffectBasePoints2 = IF(b.Effect2 = 6 AND b.EffectApplyAuraName2 IN (13, 135, 99, 124, 85, 52, 57, 71)
                                AND b.EffectDieSides2 <= 1 AND b.EffectBasePoints2 + CAST(b.EffectBaseDice2 AS SIGNED) > 0,
                                CEIL(ROUND((b.EffectBasePoints2 + CAST(b.EffectBaseDice2 AS SIGNED)) * @pct, 4)) - CAST(b.EffectBaseDice2 AS SIGNED),
                                b.EffectBasePoints2),
       s.EffectBasePoints3 = IF(b.Effect3 = 6 AND b.EffectApplyAuraName3 IN (13, 135, 99, 124, 85, 52, 57, 71)
                                AND b.EffectDieSides3 <= 1 AND b.EffectBasePoints3 + CAST(b.EffectBaseDice3 AS SIGNED) > 0,
                                CEIL(ROUND((b.EffectBasePoints3 + CAST(b.EffectBaseDice3 AS SIGNED)) * @pct, 4)) - CAST(b.EffectBaseDice3 AS SIGNED),
                                b.EffectBasePoints3);
