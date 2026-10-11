-- db: classicmangos
-- Reverse of 085_proc_spells: puts the scaled proc spells back to the stock base
-- points and die sides saved in custom_proc_scale_backup, then drops that table.
UPDATE spell_template s
  JOIN custom_proc_scale_backup b ON b.Id = s.Id
   SET s.EffectBasePoints1 = b.EffectBasePoints1, s.EffectDieSides1 = b.EffectDieSides1,
       s.EffectBasePoints2 = b.EffectBasePoints2, s.EffectDieSides2 = b.EffectDieSides2,
       s.EffectBasePoints3 = b.EffectBasePoints3, s.EffectDieSides3 = b.EffectDieSides3;
DROP TABLE custom_proc_scale_backup;
