-- db: classicmangos
-- 030_teleporter — a free goblin teleporter with a curated, faction-aware menu.
--
--   2510005  Pexi Warpwhistle <Teleporter>, gossip menu 61000
--
-- How it works (no C++): each destination is a gossip_menu_option whose
-- action_script_id runs a dbscripts_on_gossip row with SCRIPT_COMMAND_TELEPORT_TO
-- (6: datalong = map, x/y/z/o = position) and action_menu_id = -1 closes the
-- window. The script's target is the player (Player.cpp, OnGossipSelect).
-- Faction towns carry the Alliance or Horde CONDITION_TEAM row, so each player
-- sees their own side's towns plus neutral places. Coordinates come from
-- game_tele by .tele name, never typed here.
--
-- Free on purpose: this core never charges gossip box_money (its load is
-- commented out at ObjectMgr.cpp:9373), and the 1.12 gossip packet has no cost field.
--
-- No longer spawned (since 18 October 2026): the menu is opened by 120's Pocket
-- Teleporter, which needs this creature and its gossip menu to stay. Reverse: reverse/030_teleporter.sql

-- 120 owns menu 61007, the root's option 7 ("Battlegrounds") and text 1600002;
-- they are left alone so this script can be re-run without wiping them.
DELETE FROM gossip_menu_option  WHERE menu_id BETWEEN 61000 AND 61999
                                  AND menu_id <> 61007 AND NOT (menu_id = 61000 AND id = 7);
DELETE FROM gossip_menu         WHERE entry   BETWEEN 61000 AND 61999 AND entry <> 61007;
DELETE FROM npc_text            WHERE ID      BETWEEN 1600000 AND 1609999 AND ID <> 1600002;
DELETE FROM dbscripts_on_gossip WHERE id      BETWEEN 6100000 AND 6199999;
DELETE FROM creature_template   WHERE Entry = 2510005;

SET @alliance := (SELECT MIN(condition_entry) FROM conditions WHERE type = 6 AND value1 = 469 AND value2 = 0 AND flags = 0);
SET @horde    := (SELECT MIN(condition_entry) FROM conditions WHERE type = 6 AND value1 = 67  AND value2 = 0 AND flags = 0);

-- greeting texts
INSERT INTO npc_text (ID, text0_0, text0_1, lang0, prob0) VALUES
    (1600000, 'Steamwheedle Transit, at your service! Pick a destination - no charge today, $N.',
              'Steamwheedle Transit, at your service! Pick a destination - no charge today, $N.', 0, 1),
    (1600001, 'Where to, $N?', 'Where to, $N?', 0, 1);

-- menus: 61000 is the root, 61001-61006 and 61008 the sections (61007 is 120's).
-- The 1.12 client shows at most 15 options in a gossip window and misreads any
-- more as quests ("!" icons, names cut short), so no section may pass 15 with
-- its Back option: the dungeons are split in two.
INSERT INTO gossip_menu (entry, text_id, script_id, condition_id) VALUES
    (61000, 1600000, 0, 0),
    (61001, 1600001, 0, 0),
    (61002, 1600001, 0, 0),
    (61003, 1600001, 0, 0),
    (61004, 1600001, 0, 0),
    (61005, 1600001, 0, 0),
    (61006, 1600001, 0, 0),
    (61008, 1600001, 0, 0);

-- root: one option per section (icon 0 = chat bubble)
INSERT INTO gossip_menu_option (menu_id, id, option_icon, option_text, option_broadcast_text, option_id, npc_option_npcflag,
                                action_menu_id, action_poi_id, action_script_id, box_coded, box_money, box_text, box_broadcast_text, condition_id) VALUES
    (61000, 0, 0, 'Capital cities',   0, 1, 1, 61001, 0, 0, 0, 0, '', 0, 0),
    (61000, 1, 0, 'Neutral towns',    0, 1, 1, 61002, 0, 0, 0, 0, '', 0, 0),
    (61000, 2, 0, 'Eastern Kingdoms', 0, 1, 1, 61003, 0, 0, 0, 0, '', 0, 0),
    (61000, 3, 0, 'Kalimdor',         0, 1, 1, 61004, 0, 0, 0, 0, '', 0, 0),
    (61000, 4, 0, 'Dungeons (13-45)', 0, 1, 1, 61005, 0, 0, 0, 0, '', 0, 0),
    (61000, 5, 0, 'Dungeons (37-60)', 0, 1, 1, 61008, 0, 0, 0, 0, '', 0, 0),
    (61000, 6, 0, 'Raids',            0, 1, 1, 61006, 0, 0, 0, 0, '', 0, 0);

-- destinations: menu, position, label, levels (the zone's, or the instance's
-- usual range), .tele name, side (A / H / '' = everyone)
DROP TEMPORARY TABLE IF EXISTS tp;
CREATE TEMPORARY TABLE tp (
    menu  INT NOT NULL,
    idx   INT NOT NULL,
    label VARCHAR(64) NOT NULL,
    levels VARCHAR(16) NOT NULL, -- recommended levels, plus the player cap (170) for instances
    tele  VARCHAR(64) NOT NULL,
    side  CHAR(1) NOT NULL DEFAULT ''
) DEFAULT CHARSET = utf8mb3 COLLATE = utf8mb3_uca1400_ai_ci;  -- game_tele.name's collation; the database default differs and the join would fail
INSERT INTO tp (menu, idx, label, levels, tele, side) VALUES
    -- capital cities
    (61001,  0, 'Stormwind',       '1-10',  'Stormwind',    'A'),
    (61001,  1, 'Ironforge',       '1-10',  'Ironforge',    'A'),
    (61001,  2, 'Darnassus',       '1-10',  'Darnassus',    'A'),
    (61001,  3, 'Orgrimmar',       '1-10',  'Orgrimmar',    'H'),
    (61001,  4, 'Undercity',       '1-10',  'Undercity',    'H'),
    (61001,  5, 'Thunder Bluff',   '1-10',  'ThunderBluff', 'H'),
    -- neutral towns
    (61002,  0, 'Booty Bay',           '30-45', 'BootyBay',          ''),
    (61002,  1, 'Gadgetzan',           '40-50', 'Gadgetzan',         ''),
    (61002,  2, 'Ratchet',             '10-25', 'Ratchet',           ''),
    (61002,  3, 'Everlook',            '55-60', 'Everlook',          ''),
    (61002,  4, 'Light''s Hope Chapel', '53-60', 'Light''sHopeChapel', ''),
    (61002,  5, 'Cenarion Hold',       '55-60', 'CenarionHold',      ''),
    (61002,  6, 'Nighthaven, Moonglade', '1-60',  'Nighthaven',      ''),
    (61002,  7, 'Thorium Point',       '43-50', 'ThoriumPoint',      ''),
    (61002,  8, 'Marshal''s Refuge',   '48-55', 'Marshal''sRefuge',  ''),
    -- Eastern Kingdoms towns
    (61003,  0, 'Goldshire',           '1-10',  'Goldshire',          'A'),
    (61003,  1, 'Sentinel Hill',       '10-20', 'SentinelHill',       'A'),
    (61003,  2, 'Lakeshire',           '15-25', 'Lakeshire',          'A'),
    (61003,  3, 'Darkshire',           '18-30', 'Darkshire',          'A'),
    (61003,  4, 'Kharanos',            '1-10',  'Kharanos',           'A'),
    (61003,  5, 'Thelsamar',           '10-20', 'Thelsamar',          'A'),
    (61003,  6, 'Menethil Harbor',     '20-30', 'MenethilHarbor',     'A'),
    (61003,  7, 'Southshore',          '20-30', 'Southshore',         'A'),
    (61003,  8, 'Refuge Pointe',       '30-40', 'RefugePointe',       'A'),
    (61003,  9, 'Aerie Peak',          '40-50', 'AeriePeak',          'A'),
    (61003, 10, 'Chillwind Camp',      '51-58', 'Chillwind Camp',     'A'),
    (61003, 11, 'Morgan''s Vigil',     '50-58', 'Morgan''sVigil',     'A'),
    (61003, 12, 'Nethergarde Keep',    '45-55', 'NethergardeKeep',    'A'),
    (61003, 13, 'Brill',               '1-10',  'Brill',              'H'),
    (61003, 14, 'The Sepulcher',       '10-20', 'TheSepulcher',       'H'),
    (61003, 15, 'Tarren Mill',         '20-30', 'TarrenMill',         'H'),
    (61003, 16, 'Hammerfall',          '30-40', 'Hammerfall',         'H'),
    (61003, 17, 'Kargath',             '35-45', 'Kargath',            'H'),
    (61003, 18, 'Stonard',             '35-45', 'Stonard',            'H'),
    (61003, 19, 'Grom''gol Base Camp', '30-45', 'Grom''golBaseCamp',  'H'),
    (61003, 20, 'Revantusk Village',   '40-50', 'RevantuskVillage',   'H'),
    (61003, 21, 'Flame Crest',         '50-58', 'FlameCrest',         'H'),
    -- Kalimdor towns
    (61004,  0, 'Dolanaar',               '1-10',  'Dolanaar',              'A'),
    (61004,  1, 'Auberdine',              '10-20', 'Auberdine',             'A'),
    (61004,  2, 'Astranaar',              '18-30', 'Astranaar',             'A'),
    (61004,  3, 'Stonetalon Peak',        '15-27', 'StonetalonPeak',        'A'),
    (61004,  4, 'Theramore',              '35-45', 'Theramore',             'A'),
    (61004,  5, 'Nijel''s Point',         '30-40', 'Nijel''sPoint',         'A'),
    (61004,  6, 'Feathermoon Stronghold', '40-50', 'FeathermoonStronghold', 'A'),
    (61004,  7, 'Thalanaar',              '40-50', 'Thalanaar',             'A'),
    (61004,  8, 'Talonbranch Glade',      '48-55', 'TalonbranchGlade',      'A'),
    (61004,  9, 'Talrendis Point',        '45-55', 'TalrendisPoint',        'A'),
    (61004, 10, 'Razor Hill',             '1-10',  'RazorHill',             'H'),
    (61004, 11, 'Sen''jin Village',       '1-10',  'Sen''jinVillage',       'H'),
    (61004, 12, 'Bloodhoof Village',      '1-10',  'BloodhoofVillage',      'H'),
    (61004, 13, 'The Crossroads',         '10-25', 'TheCrossroads',         'H'),
    (61004, 14, 'Camp Taurajo',           '10-25', 'CampTaurajo',           'H'),
    (61004, 15, 'Sun Rock Retreat',       '15-27', 'SunRockRetreat',        'H'),
    (61004, 16, 'Splintertree Post',      '18-30', 'SplintertreePost',      'H'),
    (61004, 17, 'Freewind Post',          '25-35', 'FreewindPost',          'H'),
    (61004, 18, 'Shadowprey Village',     '30-40', 'ShadowpreyVillage',     'H'),
    (61004, 19, 'Camp Mojache',           '40-50', 'CampMojache',           'H'),
    (61004, 20, 'Brackenwall Village',    '35-45', 'BrackenwallVillage',    'H'),
    (61004, 21, 'Bloodvenom Post',        '48-55', 'BloodvenomPost',        'H'),
    (61004, 22, 'Valormok',               '45-55', 'Valormok',              'H'),
    (61004, 23, 'Zoram''gar Outpost',     '18-30', 'Zoram''garOutpost',     'H'),
    -- dungeon entrances; the two inside a capital are for that side only
    (61005,  0, 'Ragefire Chasm',                      '13-18, 15-man',  'RagefireChasm',         'H'),
    (61005,  1, 'The Deadmines',                       '17-26, 15-man',  'TheDeadmines',          ''),
    (61005,  2, 'Wailing Caverns',                     '17-24, 15-man',  'WailingCaverns',        ''),
    (61005,  3, 'Shadowfang Keep',                     '22-30, 15-man',  'ShadowFangKeep',        ''),
    (61005,  4, 'Blackfathom Deeps',                   '24-32, 15-man',  'BlackfathomDeeps',      ''),
    (61005,  5, 'The Stockade',                        '24-32, 15-man',  'TheStockades',          'A'),
    (61005,  6, 'Gnomeregan',                          '29-38, 15-man',  'Gnomeregan',            ''),
    (61005,  7, 'Razorfen Kraul',                      '29-38, 15-man',  'RazorfenKraul',         ''),
    (61005,  8, 'Scarlet Monastery',                   '34-45, 15-man',  'ScarletMonastery',      ''),
    -- dungeon entrances, second half
    (61008,  0, 'Razorfen Downs',                      '37-46, 15-man',  'RazorfenDowns',         ''),
    (61008,  1, 'Uldaman',                             '41-51, 15-man',  'Uldaman',               ''),
    (61008,  2, 'Zul''Farrak',                         '44-54, 15-man',  'Zul''Farrak',           ''),
    (61008,  3, 'Maraudon',                            '46-55, 15-man',  'Maraudon',              ''),
    (61008,  4, 'Sunken Temple',                       '50-56, 15-man',  'TheSunkenTemple',       ''),
    (61008,  5, 'Blackrock Mt (BRD 10, BRS 15)',       '52-60',          'BlackrockMountain',     ''),
    (61008,  6, 'Dire Maul',                           '55-60, 10-man',  'DireMaulNorth',         ''),
    (61008,  7, 'Scholomance',                         '58-60, 10-man',  'Scholomance',           ''),
    (61008,  8, 'Stratholme',                          '58-60, 10-man',  'Stratholme',            ''),
    -- raid entrances
    (61006,  0, 'Blackrock Mt (MC, BWL)',              '60, 40-man',     'BlackrockMountain',     ''),
    (61006,  1, 'Onyxia''s Lair',                      '60, 40-man',     'Onyxia''sLair',         ''),
    (61006,  2, 'Zul''Gurub',                          '60, 25-man',     'Zul''Gurub',            ''),
    (61006,  3, 'Ruins of Ahn''Qiraj',                 '60, 25-man',     'TheRuinsOfAhn''Qiraj',  ''),
    (61006,  4, 'Temple of Ahn''Qiraj',                '60, 40-man',     'TheTempleOfAhn''Qiraj', ''),
    (61006,  5, 'Naxxramas',                           '60, 40-man',     'Naxxramas',             '');

-- one teleport script per destination: id 6100000 + section * 100 + position
INSERT INTO dbscripts_on_gossip (id, delay, priority, command, datalong, datalong2, datalong3, buddy_entry, search_radius,
                                 data_flags, dataint, dataint2, dataint3, dataint4, datafloat, x, y, z, o, speed, condition_id, comments)
SELECT 6100000 + (tp.menu - 61000) * 100 + tp.idx, 0, 0, 6, g.map, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, g.position_x, g.position_y, g.position_z, g.orientation, 0, 0,
       CONCAT('Teleporter: ', tp.label)
  FROM tp JOIN game_tele g ON g.name = tp.tele AND g.map IN (0, 1);

-- the options themselves (icon 2 = taxi); -1 closes the window as the script fires
INSERT INTO gossip_menu_option (menu_id, id, option_icon, option_text, option_broadcast_text, option_id, npc_option_npcflag,
                                action_menu_id, action_poi_id, action_script_id, box_coded, box_money, box_text, box_broadcast_text, condition_id)
SELECT tp.menu, tp.idx, 2, CONCAT(tp.label, ' (', tp.levels, ')'), 0, 1, 1,
       -1, 0, 6100000 + (tp.menu - 61000) * 100 + tp.idx, 0, 0, '', 0,
       CASE tp.side WHEN 'A' THEN @alliance WHEN 'H' THEN @horde ELSE 0 END
  FROM tp JOIN game_tele g ON g.name = tp.tele AND g.map IN (0, 1);

-- a Back option at the foot of every section
INSERT INTO gossip_menu_option (menu_id, id, option_icon, option_text, option_broadcast_text, option_id, npc_option_npcflag,
                                action_menu_id, action_poi_id, action_script_id, box_coded, box_money, box_text, box_broadcast_text, condition_id)
SELECT entry, 31, 0, '<- Back', 0, 1, 1, 61000, 0, 0, 0, 0, '', 0, 0
  FROM gossip_menu WHERE entry BETWEEN 61001 AND 61006 OR entry = 61008;

DROP TEMPORARY TABLE tp;

-- the NPC: cloned from Sly Garrett (2622) like the vendors; NpcFlags 1 = gossip
DROP TEMPORARY TABLE IF EXISTS lev_npc;
CREATE TEMPORARY TABLE lev_npc AS SELECT * FROM creature_template WHERE Entry = 2622;
UPDATE lev_npc SET Entry = 2510005, Name = 'Pexi Warpwhistle', SubName = 'Teleporter',
                   Faction = 35, NpcFlags = 1, GossipMenuId = 61000, VendorTemplateId = 0, ScriptName = '',
                   DisplayId1 = 7181, DisplayId2 = 0, DisplayId3 = 0, DisplayId4 = 0,
                   DisplayIdProbability1 = 100, DisplayIdProbability2 = 0,
                   DisplayIdProbability3 = 0, DisplayIdProbability4 = 0;
INSERT INTO creature_template SELECT * FROM lev_npc;
DROP TEMPORARY TABLE lev_npc;
