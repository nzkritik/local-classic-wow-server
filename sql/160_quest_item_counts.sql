-- db: classicmangos
-- 160_quest_item_counts — every quest that asks for items asks for half as many,
-- rounded UP (1 stays 1, 3 becomes 2, 5 becomes 3, 1200 Darkmoon tickets become 600).
--
-- Covers all four ReqItemCount slots on every quest: drops, quest items, cloth
-- donations, crafted or bought turn-ins and repeatable reputation turn-ins alike.
-- Not touched: a slot whose item the quest giver hands over (ReqItemId = SrcItemId),
-- kill and object counts (ReqCreatureOrGOCount) and ReqSourceCount.
--
-- Quest text is unchanged, so a description may still say "bring me 10"; the
-- objective counter in the quest log shows the new number. Players must delete
-- the client's WDB folder (questcache.wdb) to see it. Needs a world restart.
--
-- Never compounds: counts are always computed from the stock ones saved in
-- custom_quest_item_backup, created the first time this runs (on stock data) and
-- kept; don't drop it while the counts are halved.
-- Quests already in progress: oneoff/quest_item_counts.sql.
-- Reverse: reverse/160_quest_item_counts.sql

CREATE TABLE IF NOT EXISTS custom_quest_item_backup (PRIMARY KEY (entry))
SELECT entry, ReqItemCount1, ReqItemCount2, ReqItemCount3, ReqItemCount4
  FROM quest_template;

UPDATE quest_template q
  JOIN custom_quest_item_backup b ON b.entry = q.entry
   SET q.ReqItemCount1 = IF(q.ReqItemId1 > 0 AND q.ReqItemId1 <> q.SrcItemId, CEIL(b.ReqItemCount1 / 2), b.ReqItemCount1),
       q.ReqItemCount2 = IF(q.ReqItemId2 > 0 AND q.ReqItemId2 <> q.SrcItemId, CEIL(b.ReqItemCount2 / 2), b.ReqItemCount2),
       q.ReqItemCount3 = IF(q.ReqItemId3 > 0 AND q.ReqItemId3 <> q.SrcItemId, CEIL(b.ReqItemCount3 / 2), b.ReqItemCount3),
       q.ReqItemCount4 = IF(q.ReqItemId4 > 0 AND q.ReqItemId4 <> q.SrcItemId, CEIL(b.ReqItemCount4 / 2), b.ReqItemCount4);
