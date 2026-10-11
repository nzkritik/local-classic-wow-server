-- db: classicmangos
-- Reverse of 060_early_armour. Characters already created keep the proficiency.
DELETE FROM playercreateinfo_spell WHERE Spell IN (750, 8737) AND Note = 'custom: early armour proficiency';
