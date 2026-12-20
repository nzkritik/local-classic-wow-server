-- db: classicmangos
-- Reverse of 160_quest_item_counts: puts every quest's item counts back to the
-- stock values saved in custom_quest_item_backup, then drops that table.
UPDATE quest_template q
  JOIN custom_quest_item_backup b ON b.entry = q.entry
   SET q.ReqItemCount1 = b.ReqItemCount1, q.ReqItemCount2 = b.ReqItemCount2,
       q.ReqItemCount3 = b.ReqItemCount3, q.ReqItemCount4 = b.ReqItemCount4;
DROP TABLE custom_quest_item_backup;
