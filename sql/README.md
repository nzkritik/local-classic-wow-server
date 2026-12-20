# Custom SQL

Every change this realm makes to its databases lives here as a script, never
as a one-off edit. `world-db/InstallFullDB.sh` rebuilds the world database from
scratch; after a reinstall, `./apply.sh` puts everything back.

> **New to this realm?** Start with the **[realm guide](../docs/server-guide.md)**.
> It covers what a new character gets, how the realm differs from stock 1.12,
> and how the server is run and changed. This README covers the rules for the
> database scripts themselves.

## Rules

1. **One numbered script per change** — `NNN_short_name.sql`, applied in
   numeric order. Leave gaps (010, 020, …) so later scripts can slot in.
2. **First line names the database**: `-- db: classicmangos` (or
   `classiccharacters`, `classicrealmd`). `apply.sh` refuses a script without it.
3. **Idempotent**: start by deleting the script's own ID range, then insert.
   Running a script twice, or everything after a reinstall, must be safe.
4. **A matching reverse** in `reverse/NNN_short_name.sql` that removes exactly
   what the script added — nothing else.
5. **Never edit a stock row in place** without saving the original first
   (a backup table or the reverse script restoring it).

## Usage

```bash
./apply.sh                              # apply every script, in order
./apply.sh 010_city_vendors             # apply one
./apply.sh --reverse 010_city_vendors   # undo one
```

It uses `$MARIADB`, else the portable client in
`../server/Database/mariadb/bin/`, else `mariadb` from PATH, and logs in to
127.0.0.1:3306 as `mangos` / `mangos` (`DB_HOST`, `DB_PORT`, `DB_USER` and
`MYSQL_PWD` change that). Restart the world server afterwards —
templates, vendors and gossip menus load at startup.

## Reserved ID ranges

Checked free against the stock Classic DB on 14 September 2026.

| Table | Stock uses | Custom range |
| --- | --- | --- |
| `item_template` | up to 25818 | **300000–399999** — copies are *original entry + 300000* |
| `item_template` (new items) | — | **400000–400999** — items that copy nothing. Kept out of 300000–399999 because 010 and 050 (and their reverses) delete that whole range and 020 draws vendor stock from it. 400001 = 080's trinket, 400002-400004 = the class relics from 090, 100 and 110, 400005 = the Pocket Teleporter from 120 (needs the core patch, see its header), 400006 = the Riding Turtle from 130 (also edits stock spell 30174, see its header) |
| `creature_template` | up to 18199 | **2510000–2510999** |
| `npc_vendor_template` | 10–1202 | **1600001–1600999** |
| `gossip_menu` / `gossip_menu_option` | up to 60001 | **61000–61999** |
| `npc_text` | scattered, some very high | **1600000–1609999** |
| `dbscripts_on_gossip` | up to 5000801 | **6100000–6199999** |
| `creature` (spawn guid) | up to 5331301 | **6100001–6100999** |
| `conditions` | up to 5310010 | **6000000–6099999** — but reuse an existing row where one matches: the table is unique on (type, values, flags) |

## Class relics (090, 100, 110)

One starting relic per relic-using class, all built the same way: 500 armour, the
Manual Crowd Pummeler haste (spell 13494) on use with **unlimited charges and a
2 min cooldown**, and four class buffs on equip.

| Script | Item | Entry | Class | Races |
| --- | --- | --- | --- | --- |
| `090_druid_idol` | Idol of the Waking Grove | 400002 | Druid (1024) | 4, 6 |
| `100_paladin_libram` | Libram of the Kindled Dawn | 400003 | Paladin (2) | 1, 3 |
| `110_shaman_totem` | Totem of the Elder Storm | 400004 | Shaman (64) | 2, 7 |

**Every Equip: line must be aura 107 or 108** — a real spell modifier through
`Aura::HandleAddModifier`. Most stock relics instead use
`SPELL_AURA_OVERRIDE_CLASS_SCRIPTS` (112), which **does nothing on this core**:
`Aura::HandleOverrideClassScript` only calls `RegisterOverrideScriptAura`, and
the registry is read back for script ids 831-835, 2228 and 2388-2390 only
(`Unit::GetOverrideScript` at `SpellEffects.cpp:3251` and `SpellAuras.cpp:1884`,
plus the inline switch at `SpellAuras.cpp:3463`). Idol of the Moon, Idol of
Rejuvenation, Libram of Divinity, Libram of Light and every stock totem buff are
inert here. Check the aura type before putting a relic spell on a custom item.

Cooldowns are stored with the item id that set them and `IsSpellReady`
(`Object.cpp:2733`) compares it, so the three relics and the stock Manual Crowd
Pummeler do not share one despite all casting spell 13494.

## Scaled spell backups

Two scripts rewrite stock `spell_template` rows in place and keep the originals
in a backup table, so they never compound and their reverse scripts can restore
exactly:

| Script | Backup table | Rows | Scope |
| --- | --- | --- | --- |
| `070_item_stats` | `custom_item_scale_backup` | item copies | item stats, damage, armour |
| `075_equip_spells` | `custom_spell_scale_backup` | 293 | `spelltrigger = 1` stat auras |
| `085_proc_spells` | `custom_proc_scale_backup` | 179 | `spelltrigger = 2` and Equip: proc triggers |
| `160_quest_item_counts` | `custom_quest_item_backup` | 1149 quests | `ReqItemCount1-4` halved (not a spell, same rule) |

No spell is in more than one of them, and 085 excludes any spell a
`creature_template` also casts so the scaling never reaches NPCs. **Dropping a
backup table while its spells are scaled would make the next run compound** —
always go through the reverse script.

Existing conditions worth reusing: `CONDITION_TEAM` (type 6) for Alliance
(`value1 = 469`) and Horde (`67`); `CONDITION_RACE_CLASS` (type 14, `value1 = 0`)
for every single-class mask.

## One-off scripts

`oneoff/` holds changes to characters that already exist (for example handing
the 080 trinket to every real player's characters). `./apply.sh` never runs them on its own — a full
re-apply must not give back an item someone removed on purpose. Run one by name,
**with the world server stopped** (they write character tables the running
server keeps its own copy of):

```bash
./apply.sh oneoff/player_trinket
./apply.sh --reverse oneoff/player_trinket
```

## Client patch

`075_equip_spells` and `085_proc_spells` change values the client also shows.
Tooltip text for Equip: and Chance on hit: lines comes from the client's own
`Spell.dbc`, so the scaled numbers need a client patch:

```bash
../client/make_spell_patch.py                      # build client/patch-3.MPQ from the live database, and verify it
../client/make_spell_patch.py --install /path/to/WoW  # ... and copy it into that client's Data folder
```

It needs the database up and StormLib (`libstorm.so`). It starts from
`server/bin/dbc/Spell.dbc` (extracted from your own client, so it already
includes patch.MPQ and patch-2.MPQ), writes the database's base points **and die sides**
into the 472 scaled spells (293 from 075 + 179 from 085, read from
`custom_spell_scale_backup` and `custom_proc_scale_backup`), packs it as
`DBFilesClient\Spell.dbc` in `patch-3.MPQ`, and checks the result by reading it
back. Rebuild after any change to 075 or 085.

Die sides matter for 085: a proc that rolls 324–675 damage is base points plus a
die roll, so patching only the base points would leave the tooltip showing a
range the server never rolls.

It also rewrites the **SpellVisual** (field 115) of any spell listed in
`VISUAL_OVERRIDES`. That is the only way to change how a spell looks: the 1.12
client takes the visual from its own `Spell.dbc` and ignores what the server
holds. Currently 22580 "Glowy (Yellow)", the Heart of the Realm's equip effect,
is moved off its full-body glow onto a ring at the character's feet.

The MPQ is built from Blizzard's data, so it is never committed or shipped:
every realm builds its own. **Every client needs this file** in its `Data` folder; without it the game still
works, only the Equip: tooltip numbers show the stock values.
