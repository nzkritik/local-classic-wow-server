-- db: classicmangos
-- 120_pocket_teleporter — "Steamwheedle Pocket Teleporter": Pexi Warpwhistle's
-- menu (030) in an item, and a starting item for every new character.
--
-- Right-click opens the same gossip menu as the NPC (61000: capitals, neutral
-- towns, both continents' towns, dungeons, raids, faction-filtered), anywhere,
-- with unlimited uses, no cooldown and no cast time. Destinations, labels and
-- conditions all come from 030, so editing 030 changes both.
--
-- This needs the core patch on mangos-classic branch `custom`
-- ("Gossip: Let a player open a gossip menu on himself"):
--   * item_scripts.cpp  ItemUse_item_pocket_teleporter, named by ScriptName
--     below, opens menu 61000 with the player as the gossip source.
--   * NPCHandler.cpp    stock CMSG_GOSSIP_SELECT_OPTION only accepted creature
--     and gameobject guids; it now also accepts the player's own guid, but
--     only while a menu the server opened on him is the one showing.
--   * Player.cpp        such a menu offers plain gossip options only (no
--     vendor/trainer/quest), and an option's dbscripts_on_gossip runs with the
--     player as source and target, so 030's teleport commands work unchanged.
--   * Player::CanUseSelfGossip refuses while dead, in combat, on a flight path
--     or in a battleground, with the client's own red error text. It is
--     checked both on use and again on every click in the menu.
-- Without the patch the item does nothing useful (the dummy spell only).
--
-- Why spell 18282 "Dummy Spell": a 1.12 client only lets you right-click an
-- item that has an on-use spell it knows from its own Spell.dbc, so a new
-- spell id would need a client patch. 18282 is instant, self-targeted, has no
-- cost, cooldown, visual or tooltip text, and nothing else uses it (no item,
-- no dbscripts_on_spell, no spell_scripts, no core reference). The script casts
-- it before opening the menu so the client gets a normal cast result and the
-- item never sticks grey. Its empty tooltip means the item shows no "Use:"
-- line, hence the description text.
--
-- spellcharges 0 = unlimited (the item is never consumed); spellcooldown -1 =
-- the spell's own, which is 0. Rare, Binds when picked up, Unique, no sell
-- price (SellPrice 0 cannot be sold to a vendor). Class 15/0 like the
-- Hearthstone, whose row it copies; icon from Ultrasafe Transporter (31425).
--
-- Real players only, exactly like 080's trinket: random playerbots have their
-- inventory cleared by PlayerbotFactory::ClearInventory before they play.
-- Characters created after the next world restart get it; existing ones need
-- a one-off delivery (server stopped): oneoff/pocket_teleporter.sql.
--
-- Battlegrounds (item only): the root menu 61000 gets a "Battlegrounds" entry
-- (id 7) opening menu 61007, which lists Warsong Gulch, Arathi Basin and
-- Alterac Valley. Each opens the normal battleground window - Join / Join as
-- Group - exactly as a battlemaster would, from anywhere.
--   * npc_option_npcflag = 0 makes an option item-only: a creature's menu only
--     shows options sharing one of its NpcFlags (Pexi never sees them), the
--     loader skips the flag check for 0 (no DB error), and a self menu does
--     not filter on flags.
--   * option_id 12 (GOSSIP_OPTION_BATTLEFIELD), and the option's `id` IS the
--     core's BattleGroundTypeId: 1 Alterac Valley, 2 Warsong Gulch, 3 Arathi
--     Basin. The core passes it on for self menus only (a battlemaster NPC
--     takes it from battlemaster_entry instead).
--   * shown from each battleground's MinLvl (battleground_template: WSG 10,
--     AB 20, AV 51) with the existing CONDITION_LEVEL rows 107, 1011, 1010
--     (type 15, level >= value1); the "Battlegrounds" entry itself from 10.
--   * the join is accepted for the player's own guid only for the battleground
--     whose list the menu just showed, and not while dead, in combat, flying or
--     already in a battleground (core commit "Gossip: Battleground lists from
--     a self gossip menu").
-- 030 clears 61000-61999 and npc_text 1600000-1609999 but skips the rows this
-- script owns, so re-running 030 on its own keeps the Battlegrounds menu.
--
-- Reverse: reverse/120_pocket_teleporter.sql

SET @entry := 400005;

DELETE FROM playercreateinfo_item WHERE itemid = @entry;
DELETE FROM item_template WHERE entry = @entry;

DROP TEMPORARY TABLE IF EXISTS pocket_tp;
CREATE TEMPORARY TABLE pocket_tp SELECT * FROM item_template WHERE entry = 6948;   -- Hearthstone
UPDATE pocket_tp SET
    entry = @entry,
    name = 'Steamwheedle Pocket Teleporter',
    description = 'Right-click to choose a destination. Steamwheedle Transit - no charge, ever.',
    displayid = 31425,
    Quality = 3, BuyCount = 1, BuyPrice = 0, SellPrice = 0,
    AllowableClass = -1, AllowableRace = -1, ItemLevel = 1, RequiredLevel = 0,
    maxcount = 1, stackable = 1, bonding = 1,
    spellid_1 = 18282, spelltrigger_1 = 0, spellcharges_1 = 0, spellppmRate_1 = 0,
    spellcooldown_1 = -1, spellcategory_1 = 0, spellcategorycooldown_1 = -1,
    ScriptName = 'item_pocket_teleporter';

INSERT INTO item_template SELECT * FROM pocket_tp;
DROP TEMPORARY TABLE pocket_tp;

INSERT INTO playercreateinfo_item (race, class, itemid, amount)
SELECT race, class, @entry, 1 FROM playercreateinfo;

-- battlegrounds section (item only, see header)
DELETE FROM gossip_menu_option WHERE menu_id = 61007 OR (menu_id = 61000 AND id = 7);
DELETE FROM gossip_menu        WHERE entry = 61007;
DELETE FROM npc_text           WHERE ID = 1600002;

INSERT INTO npc_text (ID, text0_0, text0_1, lang0, prob0) VALUES
    (1600002, 'Which battle, $N? Steamwheedle will have you there the moment they call your name.',
              'Which battle, $N? Steamwheedle will have you there the moment they call your name.', 0, 1);

INSERT INTO gossip_menu (entry, text_id, script_id, condition_id) VALUES (61007, 1600002, 0, 0);

INSERT INTO gossip_menu_option (menu_id, id, option_icon, option_text, option_broadcast_text, option_id, npc_option_npcflag,
                                action_menu_id, action_poi_id, action_script_id, box_coded, box_money, box_text, box_broadcast_text, condition_id) VALUES
    -- root entry (icon 9 = crossed swords, option 1 = plain gossip)
    (61000,  7, 9, 'Battlegrounds',     0,  1, 0, 61007, 0, 0, 0, 0, '', 0,  107),
    -- id = BattleGroundTypeId; option 12 = battleground list
    (61007,  2, 9, 'Warsong Gulch (10-60)', 0, 12, 0,     0, 0, 0, 0, 0, '', 0,  107),
    (61007,  3, 9, 'Arathi Basin (20-60)', 0, 12, 0,     0, 0, 0, 0, 0, '', 0, 1011),
    (61007,  1, 9, 'Alterac Valley (51-60)', 0, 12, 0,     0, 0, 0, 0, 0, '', 0, 1010),
    (61007, 31, 0, '<- Back',           0,  1, 0, 61000, 0, 0, 0, 0, '', 0,    0);
