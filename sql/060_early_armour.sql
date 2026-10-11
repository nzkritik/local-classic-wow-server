-- db: classicmangos
-- 060_early_armour — armour proficiency from level 1, so the free Tier 0 set
-- (050) and the vendors' Tier 2 (020) are wearable straight away.
--
--   warriors, paladins   Plate Mail (spell 750)  — normally a level 40 trainer spell
--   hunters, shamans     Mail (spell 8737)       — normally a level 40 trainer spell
--
-- playercreateinfo_spell is taught at character creation (learnDefaultSpells);
-- learning a proficiency spell also grants its armour skill. Joined against
-- spell_template so a wrong ID inserts nothing rather than a broken row.
-- Stock data already starts warriors and paladins with Mail (8737, note 'Mail');
-- those rows are left alone - only rows carrying this script's note are touched.
-- Characters created before this keep the level-40 rule until they train it.
--
-- Reverse: reverse/060_early_armour.sql

DELETE FROM playercreateinfo_spell WHERE Spell IN (750, 8737) AND Note = 'custom: early armour proficiency';

INSERT INTO playercreateinfo_spell (race, class, Spell, Note)
SELECT p.race, p.class, s.Id, 'custom: early armour proficiency'
  FROM playercreateinfo p
  JOIN spell_template s ON s.Id = CASE WHEN p.class IN (1, 2) THEN 750 ELSE 8737 END
 WHERE p.class IN (1, 2, 3, 7);
