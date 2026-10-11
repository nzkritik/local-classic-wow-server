-- db: classicmangos
-- Reverse of 075_equip_spells: puts the scaled Equip: spells back to the stock
-- base points saved in custom_spell_scale_backup, then drops that table.
UPDATE spell_template s
  JOIN custom_spell_scale_backup b ON b.Id = s.Id
   SET s.EffectBasePoints1 = b.EffectBasePoints1,
       s.EffectBasePoints2 = b.EffectBasePoints2,
       s.EffectBasePoints3 = b.EffectBasePoints3;
DROP TABLE custom_spell_scale_backup;
