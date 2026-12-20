-- db: classiccharacters
-- One-off (never run by ./apply.sh on its own), after 160_quest_item_counts:
-- brings quests real players already have in progress (every account except the
-- RNDBOT* random-bot accounts) in line with the halved item counts.
--
-- The core only marks a quest complete when the next item arrives, so someone who
-- already holds 8 of a now-5 item would have to loot one more. This caps the saved
-- item progress at the new counts and marks the quest complete when every
-- objective is met: items, kills/objects, and the explore/event flag (2).
--
-- Run only while those characters are offline (a logged-in character's quest log
-- is saved over this), and restart the world server before they log in, so the
-- quest giver checks the new counts.

UPDATE character_queststatus s
  JOIN characters c ON c.guid = s.guid
  JOIN classicrealmd.account a ON a.id = c.account
  JOIN classicmangos.quest_template q ON q.entry = s.quest
   SET s.itemcount1 = LEAST(s.itemcount1, q.ReqItemCount1),
       s.itemcount2 = LEAST(s.itemcount2, q.ReqItemCount2),
       s.itemcount3 = LEAST(s.itemcount3, q.ReqItemCount3),
       s.itemcount4 = LEAST(s.itemcount4, q.ReqItemCount4),
       s.status = IF(s.itemcount1 >= q.ReqItemCount1 AND s.itemcount2 >= q.ReqItemCount2
                 AND s.itemcount3 >= q.ReqItemCount3 AND s.itemcount4 >= q.ReqItemCount4
                 AND s.mobcount1 >= q.ReqCreatureOrGOCount1 AND s.mobcount2 >= q.ReqCreatureOrGOCount2
                 AND s.mobcount3 >= q.ReqCreatureOrGOCount3 AND s.mobcount4 >= q.ReqCreatureOrGOCount4
                 AND (q.SpecialFlags & 2 = 0 OR s.explored = 1), 1, s.status)
 WHERE s.status = 3 AND a.username NOT LIKE 'RNDBOT%';
