-- db: classicmangos
-- 085_proc_spells — +25% on the proc spells behind Chance on hit: lines and the
-- Equip: proc auras, the counterpart to 075 for everything 075 did not reach.
--
-- 075 only walked spelltrigger = 1, so procs kept their stock values while the
-- stat lines on the same items went up 25%. This closes that gap.
--
-- The set (237 spells on stock data):
--   * every spell an item fires on hit           (spelltrigger = 2)
--   * everything an Equip: proc aura triggers    (spelltrigger = 1, aura 42,
--     EffectTriggerSpell) — Blazefury Medallion, Hand of Justice, the Darkmoon
--     cards, the set bonuses and so on
--   * one further hop, for the on-hit spells that are dummies wrapping the real
--     effect (Zandalarian Hero Badge, Badge of the Swarmguard, Petrified Scarab)
--
-- Scaled — flat magnitudes only:
--   effects  2 school damage, 9 health leech, 10 heal, 30 energize
--   auras    3 periodic damage, 8 periodic heal, 13 spell damage done,
--            15 damage shield, 22 resistance, 29 stat, 53 periodic leech,
--            64 periodic mana leech, 69 school absorb, 85 mana regen,
--            99 attack power, 102 attack power versus, 123 target resistance,
--            124 ranged attack power, 135 healing done
--   190 spells, 220 effect rows, 73 of them a damage range.
--
-- NOT scaled, deliberately:
--   * percentages and rates — 31/33 move speed, 51 block, 52 crit, 54 hit,
--     65 casting speed, 87 damage taken %, 134 mana regen while casting,
--     138/140 haste. 075 did scale crit % on equip, but here aura 52 is
--     Felstriker's 100% guaranteed crit, and 125% of a certainty is nothing.
--   * control and mechanics — stun, root, silence, disarm, confuse, dispel,
--     immunity, extra attacks (effect 19), durability damage (effect 111),
--     summons and teleports. There is no "25% more" of a 3-second stun.
--   * threat (auras 103, effect 63) and skill points (aura 30) — different
--     axis from item power; changing them changes tanking, not damage.
--   * proc rates and cooldowns. Only the size of the effect moves.
--
--   * 16 spells that a creature_template also casts, which would otherwise buff
--     the mobs casting them: 89 Cripple, 2607 Shock, 8552 Curse of Weakness,
--     13439 Frostbolt, 13496 Dazed, 13518 Poison, 13532 Thunder Clap,
--     13534 Disarm, 14118/17504/18075/18200/21949 Rend, 15280 Cleave Armor,
--     18089 Lightning Bolt, 18278 Silence. Their items (Hammer of the Northern
--     Wind, Dark Iron Sunderer, Bloodrazor, Gatorbite Axe, Silent Fang and the
--     rest) keep stock procs.
--
-- Effect value (Object.cpp, CalculateSpellEffectValue): with EffectDieSides <= 1
-- the value is EffectBasePoints + EffectBaseDice; above that it is
-- EffectBasePoints + irand(EffectBaseDice, EffectDieSides), i.e. a range from
-- base+dice to base+sides. Both ends are scaled, so a 324-540 proc becomes
-- 405-675 and the spread stays proportional. Magnitudes round away from zero,
-- so a -700 armour debuff becomes -875 and never weakens.
--
-- Never compounds: computed from stock values saved once in
-- custom_proc_scale_backup (created on first run, then kept). That table is
-- separate from 075's custom_spell_scale_backup, and no spell is in both.
--
-- The server reads spell_template, so this applies in game at the next world
-- restart. Client tooltips for these lines come from the client's own Spell.dbc
-- — rebuild client/patch-3.MPQ after changing this file.
--
-- Reverse: reverse/085_proc_spells.sql

SET @pct := 1.25;

-- the proc spells, collected first: an IN (... UNION ...) filter straight
-- against spell_template makes MariaDB rescan item_template per spell
DROP TEMPORARY TABLE IF EXISTS proc_spells;
CREATE TEMPORARY TABLE proc_spells (Id INT UNSIGNED NOT NULL PRIMARY KEY);
INSERT IGNORE INTO proc_spells SELECT spellid_1 FROM item_template WHERE spellid_1 > 0 AND spelltrigger_1 = 2;
INSERT IGNORE INTO proc_spells SELECT spellid_2 FROM item_template WHERE spellid_2 > 0 AND spelltrigger_2 = 2;
INSERT IGNORE INTO proc_spells SELECT spellid_3 FROM item_template WHERE spellid_3 > 0 AND spelltrigger_3 = 2;
INSERT IGNORE INTO proc_spells SELECT spellid_4 FROM item_template WHERE spellid_4 > 0 AND spelltrigger_4 = 2;
INSERT IGNORE INTO proc_spells SELECT spellid_5 FROM item_template WHERE spellid_5 > 0 AND spelltrigger_5 = 2;

DROP TEMPORARY TABLE IF EXISTS equip_spells;
CREATE TEMPORARY TABLE equip_spells (Id INT UNSIGNED NOT NULL PRIMARY KEY);
INSERT IGNORE INTO equip_spells SELECT spellid_1 FROM item_template WHERE spellid_1 > 0 AND spelltrigger_1 = 1;
INSERT IGNORE INTO equip_spells SELECT spellid_2 FROM item_template WHERE spellid_2 > 0 AND spelltrigger_2 = 1;
INSERT IGNORE INTO equip_spells SELECT spellid_3 FROM item_template WHERE spellid_3 > 0 AND spelltrigger_3 = 1;
INSERT IGNORE INTO equip_spells SELECT spellid_4 FROM item_template WHERE spellid_4 > 0 AND spelltrigger_4 = 1;
INSERT IGNORE INTO equip_spells SELECT spellid_5 FROM item_template WHERE spellid_5 > 0 AND spelltrigger_5 = 1;

-- what the Equip: proc auras (aura 42) actually fire
INSERT IGNORE INTO proc_spells SELECT s.EffectTriggerSpell1 FROM spell_template s JOIN equip_spells e ON e.Id = s.Id
  WHERE s.EffectApplyAuraName1 = 42 AND s.EffectTriggerSpell1 > 0;
INSERT IGNORE INTO proc_spells SELECT s.EffectTriggerSpell2 FROM spell_template s JOIN equip_spells e ON e.Id = s.Id
  WHERE s.EffectApplyAuraName2 = 42 AND s.EffectTriggerSpell2 > 0;
INSERT IGNORE INTO proc_spells SELECT s.EffectTriggerSpell3 FROM spell_template s JOIN equip_spells e ON e.Id = s.Id
  WHERE s.EffectApplyAuraName3 = 42 AND s.EffectTriggerSpell3 > 0;
DROP TEMPORARY TABLE equip_spells;

-- one more hop, for on-hit dummies that wrap the real effect
DROP TEMPORARY TABLE IF EXISTS proc_hop;
CREATE TEMPORARY TABLE proc_hop (Id INT UNSIGNED NOT NULL PRIMARY KEY);
INSERT IGNORE INTO proc_hop SELECT s.EffectTriggerSpell1 FROM spell_template s JOIN proc_spells p ON p.Id = s.Id WHERE s.EffectTriggerSpell1 > 0;
INSERT IGNORE INTO proc_hop SELECT s.EffectTriggerSpell2 FROM spell_template s JOIN proc_spells p ON p.Id = s.Id WHERE s.EffectTriggerSpell2 > 0;
INSERT IGNORE INTO proc_hop SELECT s.EffectTriggerSpell3 FROM spell_template s JOIN proc_spells p ON p.Id = s.Id WHERE s.EffectTriggerSpell3 > 0;
INSERT IGNORE INTO proc_spells SELECT Id FROM proc_hop;
DROP TEMPORARY TABLE proc_hop;

-- leave anything a creature also casts, and anything 075 already owns
DELETE p FROM proc_spells p WHERE p.Id IN (
    SELECT spell1 FROM creature_template_spells UNION SELECT spell2 FROM creature_template_spells
    UNION SELECT spell3 FROM creature_template_spells UNION SELECT spell4 FROM creature_template_spells
    UNION SELECT SpellId FROM creature_spell_list);
DELETE p FROM proc_spells p JOIN custom_spell_scale_backup b ON b.Id = p.Id;

CREATE TABLE IF NOT EXISTS custom_proc_scale_backup (PRIMARY KEY (Id))
SELECT s.Id,
       s.Effect1, s.EffectApplyAuraName1, s.EffectBasePoints1, s.EffectBaseDice1, s.EffectDieSides1,
       s.Effect2, s.EffectApplyAuraName2, s.EffectBasePoints2, s.EffectBaseDice2, s.EffectDieSides2,
       s.Effect3, s.EffectApplyAuraName3, s.EffectBasePoints3, s.EffectBaseDice3, s.EffectDieSides3
  FROM spell_template s
  JOIN proc_spells p ON p.Id = s.Id
 WHERE (s.Effect1 IN (2, 9, 10, 30) OR (s.Effect1 = 6 AND s.EffectApplyAuraName1 IN (3, 8, 13, 15, 22, 29, 53, 64, 69, 85, 99, 102, 123, 124, 135)))
    OR (s.Effect2 IN (2, 9, 10, 30) OR (s.Effect2 = 6 AND s.EffectApplyAuraName2 IN (3, 8, 13, 15, 22, 29, 53, 64, 69, 85, 99, 102, 123, 124, 135)))
    OR (s.Effect3 IN (2, 9, 10, 30) OR (s.Effect3 = 6 AND s.EffectApplyAuraName3 IN (3, 8, 13, 15, 22, 29, 53, 64, 69, 85, 99, 102, 123, 124, 135)));

DROP TEMPORARY TABLE proc_spells;

-- New values, one row per scaled effect. Computed from the backup every run, so
-- re-applying is a no-op rather than another 25%. Base dice is unsigned: cast it,
-- or a negative sum would abort the arithmetic.
DROP TEMPORARY TABLE IF EXISTS proc_new;
CREATE TEMPORARY TABLE proc_new (Id INT UNSIGNED NOT NULL, idx TINYINT NOT NULL, bp INT NOT NULL, ds INT NOT NULL, PRIMARY KEY (Id, idx));

INSERT INTO proc_new
SELECT x.Id, 1, x.newbp,
       IF(x.ds <= 1, x.ds,
          IF((x.bp + x.ds) >= 0, CEIL( ROUND((x.bp + x.ds) * @pct, 4)),
                                 FLOOR(ROUND((x.bp + x.ds) * @pct, 4))) - x.newbp)
  FROM (SELECT b.Id AS Id,
               b.EffectBasePoints1 AS bp,
               b.EffectDieSides1   AS ds,
               IF((b.EffectBasePoints1 + CAST(b.EffectBaseDice1 AS SIGNED)) >= 0,
                  CEIL( ROUND((b.EffectBasePoints1 + CAST(b.EffectBaseDice1 AS SIGNED)) * @pct, 4)),
                  FLOOR(ROUND((b.EffectBasePoints1 + CAST(b.EffectBaseDice1 AS SIGNED)) * @pct, 4)))
               - CAST(b.EffectBaseDice1 AS SIGNED) AS newbp
          FROM custom_proc_scale_backup b
         WHERE b.Effect1 IN (2, 9, 10, 30)
            OR (b.Effect1 = 6 AND b.EffectApplyAuraName1 IN (3, 8, 13, 15, 22, 29, 53, 64, 69, 85, 99, 102, 123, 124, 135))) x;

INSERT INTO proc_new
SELECT x.Id, 2, x.newbp,
       IF(x.ds <= 1, x.ds,
          IF((x.bp + x.ds) >= 0, CEIL( ROUND((x.bp + x.ds) * @pct, 4)),
                                 FLOOR(ROUND((x.bp + x.ds) * @pct, 4))) - x.newbp)
  FROM (SELECT b.Id AS Id,
               b.EffectBasePoints2 AS bp,
               b.EffectDieSides2   AS ds,
               IF((b.EffectBasePoints2 + CAST(b.EffectBaseDice2 AS SIGNED)) >= 0,
                  CEIL( ROUND((b.EffectBasePoints2 + CAST(b.EffectBaseDice2 AS SIGNED)) * @pct, 4)),
                  FLOOR(ROUND((b.EffectBasePoints2 + CAST(b.EffectBaseDice2 AS SIGNED)) * @pct, 4)))
               - CAST(b.EffectBaseDice2 AS SIGNED) AS newbp
          FROM custom_proc_scale_backup b
         WHERE b.Effect2 IN (2, 9, 10, 30)
            OR (b.Effect2 = 6 AND b.EffectApplyAuraName2 IN (3, 8, 13, 15, 22, 29, 53, 64, 69, 85, 99, 102, 123, 124, 135))) x;

INSERT INTO proc_new
SELECT x.Id, 3, x.newbp,
       IF(x.ds <= 1, x.ds,
          IF((x.bp + x.ds) >= 0, CEIL( ROUND((x.bp + x.ds) * @pct, 4)),
                                 FLOOR(ROUND((x.bp + x.ds) * @pct, 4))) - x.newbp)
  FROM (SELECT b.Id AS Id,
               b.EffectBasePoints3 AS bp,
               b.EffectDieSides3   AS ds,
               IF((b.EffectBasePoints3 + CAST(b.EffectBaseDice3 AS SIGNED)) >= 0,
                  CEIL( ROUND((b.EffectBasePoints3 + CAST(b.EffectBaseDice3 AS SIGNED)) * @pct, 4)),
                  FLOOR(ROUND((b.EffectBasePoints3 + CAST(b.EffectBaseDice3 AS SIGNED)) * @pct, 4)))
               - CAST(b.EffectBaseDice3 AS SIGNED) AS newbp
          FROM custom_proc_scale_backup b
         WHERE b.Effect3 IN (2, 9, 10, 30)
            OR (b.Effect3 = 6 AND b.EffectApplyAuraName3 IN (3, 8, 13, 15, 22, 29, 53, 64, 69, 85, 99, 102, 123, 124, 135))) x;

UPDATE spell_template s JOIN proc_new n ON n.Id = s.Id AND n.idx = 1
   SET s.EffectBasePoints1 = n.bp, s.EffectDieSides1 = n.ds;
UPDATE spell_template s JOIN proc_new n ON n.Id = s.Id AND n.idx = 2
   SET s.EffectBasePoints2 = n.bp, s.EffectDieSides2 = n.ds;
UPDATE spell_template s JOIN proc_new n ON n.Id = s.Id AND n.idx = 3
   SET s.EffectBasePoints3 = n.bp, s.EffectDieSides3 = n.ds;

DROP TEMPORARY TABLE proc_new;
