# Classic Realm Guide

What makes this server different from stock World of Warcraft 1.12, what a new
character gets, and how the server is run and changed.

This is a **local CMaNGOS Classic (1.12.1) realm** with about 800 AI players
("playerbots") who level, quest, group and fight alongside you. It is tuned for
solo or small-group play: faster levelling, free gear and travel, and a few
class fixes so every class levels at a similar pace.

- [At a glance](#at-a-glance)
- [Your first login](#your-first-login)
- [The starting kit](#the-starting-kit)
- [Getting around](#getting-around)
- [Vendors in the cities](#vendors-in-the-cities)
- [Levelling and character rules](#levelling-and-character-rules)
- [Items and gear](#items-and-gear)
- [Class balance](#class-balance)
- [Playerbots](#playerbots)
- [The client](#the-client)
- [Installing on a new machine](#installing-on-a-new-machine)
- [Running the server](#running-the-server)
- [Changing things](#changing-things)
- [Known limits](#known-limits)
- [Reference](#reference)

---

## At a glance

| | Stock 1.12 | This realm |
| --- | --- | --- |
| Experience | ×1 | **×8** kills, **×7** quests, **×6** exploration |
| Talent points | 1 per level from 10 | **3.4 per level**: enough to fill all three trees by 60 |
| Class spells | Bought from trainers | **Learnt automatically** on level-up |
| Class quests and items | Class quests, vendors | **Granted automatically**: forms, pets, class mounts, totems, poisons |
| Riding skill | Bought at 40 and 60 | **Learnt automatically** at 40 and 60 |
| Weapon and defence skill | Trained by use | **Always at the maximum** for your level |
| Starting gold | none | none |
| Gold from kills and quests | Stock | **×3** |
| Reputation | Stock | **×5** from kills, quests and turn-ins |
| Items quests ask for | Stock | **Half as many**, rounded up |
| Flight paths | Discovered one by one | **All known** from the start |
| Action bars | One | **All four shown** |
| Item stats | Stock | **+25%** on every item |
| Class abilities | Stock | **+10%** damage, healing and buffs |
| Mount | Level 40, 60% | **Riding Turtle from level 1, 40%** |
| Travel | Walk, fly, Hearthstone | **Pocket Teleporter**: anywhere, any time |
| Battlegrounds | Queue at a battlemaster | **Queue from anywhere** |

---

## Your first login

1. Start the realm (see [Running the server](#running-the-server)) and log in
   with the client's launcher.
2. Make a character. It arrives with four extra bags, a full Tier 0 armour
   set, a legendary trinket, a teleporter, a mount and, for some classes, a
   relic. See [The starting kit](#the-starting-kit) for everything in your bags.
3. **Put the gear on.** Most of it starts in your bags, not on your character.
   Warriors and paladins can wear plate, and hunters and shamans mail, from
   level 1.
4. Right-click the **Riding Turtle** to learn it, then use the **Pocket
   Teleporter** to go anywhere.

The world is busy: the other players you see are mostly bots. Some will invite
you to groups; see the [playerbots guide](playerbots-guide.md)
for what they understand.

---

## The starting kit

Only **real players' characters** keep this kit. Bots get the same items at
creation, but the bot system clears their inventories before they play.

### Everyone

| Item | What it does |
| --- | --- |
| **Traveler's Backpack** ×4 | 16-slot bags (×3 for hunters and warlocks, whose class bag takes the fourth slot) |
| **Your class's Tier 0 set** | The full endgame dungeon set, with every level requirement removed |
| **Heart of the Realm** | Legendary trinket (see below) |
| **Steamwheedle Pocket Teleporter** | Teleport anywhere, and queue for battlegrounds (see [Getting around](#getting-around)) |
| **Riding Turtle** | Mount from level 1, +40% speed, no Riding skill needed |

**Heart of the Realm**: legendary, binds when picked up, unique.

- +20 Strength, Agility, Stamina, Intellect and Spirit
- +30 Fire, Nature, Frost, Shadow and Arcane resistance
- Equip: run speed +15%
- Equip: +2% chance to hit with attacks, and +2% with spells
- Equip: mount speed +3% (it stacks with Carrot on a Stick)
- The Barkskin (bark armour) effect on your character while you wear it

### By class

| Class | Extra items |
| --- | --- |
| Hunter | Quiver of the Night Watch and 200 Rough Arrows (bow races), or Bandolier of the Night Watch and 200 Light Shot (gun races). Swap it for your starting quiver or pouch |
| Warlock | Soul Pouch (20 slots) |
| Druid | **Idol of the Waking Grove** (relic) |
| Paladin | **Libram of the Kindled Dawn** (relic) |
| Shaman | **Totem of the Elder Storm** (relic) |

**The three relics** each have 500 armour and the same Use effect: **+50%
melee attack speed for 30 seconds, every 2 minutes, unlimited uses**. They
also carry one bonus for each role the class can play:

| Relic | Equip bonuses |
| --- | --- |
| Idol of the Waking Grove | Claw and Rake cost 3 less energy · Maul and Swipe cost 3 less rage · Wrath and Starfire crit +2% · Healing Touch 0.15 s faster |
| Libram of the Kindled Dawn | Devotion Aura +55 armour · Seals cost 20 less mana · Cleanse costs 25 less mana · Seal of the Crusader +48 attack power |
| Totem of the Elder Storm | Reincarnation cooldown 10 min shorter · Mana and health totems cost 20% less · Ghost Wolf +15% speed · Lightning Shield damage +100% |

Characters made before an item was added got it by a one-off delivery into
their backpack.

---

## Getting around

### Steamwheedle Pocket Teleporter

Right-click it to open a teleport menu, which your own character "speaks".
It has unlimited uses, no cooldown and no cast time. Every destination shows
its recommended levels, e.g. *Goldshire (1-10)* or *Scholomance (58-60, 10-man)*:
the surrounding zone's range for towns, the instance's usual range for dungeons and
raids, and the starting zone's for capitals. Dungeons and raids also show how many
players they take on this realm.

| Section | Destinations |
| --- | --- |
| Capital cities | Your faction's three capitals |
| Neutral towns | Booty Bay, Gadgetzan, Ratchet, Everlook, Light's Hope Chapel, Cenarion Hold, Nighthaven, Thorium Point, Marshal's Refuge |
| Eastern Kingdoms | Your faction's towns, from Goldshire to Revantusk Village |
| Kalimdor | Your faction's towns, from Dolanaar to Zoram'gar Outpost |
| Dungeons (13-45) | Ragefire Chasm to Scarlet Monastery. The Stockade and Ragefire Chasm are listed only for the faction whose capital they're in |
| Dungeons (37-60) | Razorfen Downs to Stratholme |
| Raids | Blackrock Mountain (Molten Core, Blackwing Lair), Onyxia's Lair, Zul'Gurub, both Ahn'Qiraj raids, Naxxramas |
| **Battlegrounds** | From level 10, see below |

The game's gossip window shows at most 15 choices, and any more turn into
broken "!" quest lines, which is why the dungeons are split in two.

It refuses to work while you are **dead, in combat, on a flight path or inside
a battleground**, with the game's usual red error text.

The full list, with coordinates, is in the
[teleport gazetteer](teleport-gazetteer.md).

### Dungeons and raids: no attunements

No dungeon or raid needs an attunement or key to get in: Onyxia's Lair without
the Drakefire Amulet, Blackwing Lair without touching the orb, Naxxramas without
its attunement, Upper Blackrock Spire without the Seal of Ascension. The doors
that lock a whole area behind a key open for anyone too: Scholomance (Skeleton
Key), Dire Maul (Crescent Key), the Shadowforge gates in Blackrock Depths
(Shadowforge Key) and Stratholme's Service Entrance (Key to the City).

Still in place: the stock minimum level at each entrance (raids 50, for
example), raid groups for raids, and keys for side content inside a dungeon
(prison cells, coffers, Dire Maul's Gordok doors).

Every dungeon takes 5 more players than stock, and so do the 20-man raids:
Blackrock Depths, Scholomance, Stratholme and Dire Maul take 10, every other
dungeon (Blackrock Spire included) 15, Zul'Gurub and Ruins of Ahn'Qiraj 25. The
40-man raids stay at 40. More than 5 needs a raid group; quests still count in
one (`Quests.IgnoreRaid = 1`, stock 0: quest kills and quest loot were ignored
in raid groups).

### Battlegrounds from anywhere

In the teleporter's **Battlegrounds** section, pick a battleground to get the
normal battleground window, with **Join** and **Join as Group**.

| Battleground | From level |
| --- | --- |
| Warsong Gulch | 10 |
| Arathi Basin | 20 |
| Alterac Valley | 51 |

Once you're queued you can go anywhere: the "enter battle" prompt finds you.

### Mounts and flight paths

- **Riding Turtle**: +40% speed from level 1. For comparison, Travel Form is
  +40% and the level-40 mounts +60%. It has the normal 3-second summon and
  can't be used indoors.
- **Riding skill is learnt automatically**: Apprentice Riding (75) at 40 and
  Journeyman Riding (150) at 60, so any bought mount works at its level.
  Your race's mounts come with it: a normal mount at 40 and its epic version
  at 60 (Human horse, Orc wolf, Dwarf ram, Night Elf saber, Undead skeletal
  horse, Tauren kodo, Gnome mechanostrider, Troll raptor). Other races' mounts
  are still bought; paladin and warlock class mounts are learnt (see below).
- **Every flight path is known** from the first login.

---

## Vendors in the cities

Four goblin vendors stand together in ten towns: **Stormwind, Ironforge,
Darnassus, Orgrimmar, Undercity, Thunder Bluff, Booty Bay, Gadgetzan, Ratchet
and Everlook**. They sell copies
of high-level gear **with every level, rank, reputation and skill requirement
removed**:

| Vendor | Sells | Price |
| --- | --- | --- |
| Zixil Quickcoin, *Tier 2 Armor* | The nine Tier 2 raid sets | 5 g a piece |
| Brixa Stitchwell, *Dungeon & PvP Sets* | Pre-60 dungeon sets, Tier 0, the level-58 PvP rank sets | 2 g |
| Grenk Blademaw, *One-Hand & Ranged Weapons* | Blue level 50–59 one-handers and ranged weapons | 2 g |
| Morla Heavyhand, *Two-Hand & Off-Hand Weapons* | Blue level 50–59 two-handers, shields, off-hands and relics | 2 g |

The armour vendors show each class only its own sets, and the PvP sets only to the right faction.

The copies keep their **set bonuses**, but the tooltip won't list a copy as part
of its set. They can't be disenchanted.

---

## Levelling and character rules

- **Faster experience**: ×8 from kills, ×7 from quests, ×6 from exploration.
- **3.4 talent points per level**: by level 60 a character can fill all three
  talent trees (a warrior needs 172 points to do so).
- **Class abilities and ranks are learnt automatically** at each level: what
  the class trainer would teach, plus class-quest spells. **Talents and
  professions** are still up to you.
- **Class quests are done for you** at the level they open: Bear and Aquatic
  Form, warlock demons (Voidwalker to Infernal, Ritual of Doom), the Poisons
  skill and every poison recipe, Tame Beast, warrior stances, Redemption,
  priest racial spells, and the class mounts (Warhorse and Felsteed at 40,
  Charger and Dreadsteed at 60). Spells the trainer data misses are listed in
  the table `player_levelup_spell` and taught anyway (Judgement at 4).
- **Class items** arrive at the same time: shaman totems (Earth 4, Fire 10,
  Water 20, Air 30), rogue Thieves' Tools (16) and the racial mounts (40, 60).
  One of each; destroy one and
  it comes back at the next login, except the level-40 mount once you're 60,
  so you can sell it after the epic arrives. With full bags you're told to
  make room.
- **Existing characters catch up on login**: anything above that they're
  missing for their level is granted when they next log in.
- **Weapon and defence skills** are always at their maximum for your level.
- **×3 gold** from kills, quests and other looted money (chests,
  pickpocketing); no starting gold.
- **×5 reputation** from kills, quests and item turn-ins (losses too: killing
  a faction's members costs five times as much standing). Battleground and
  Silithus objective bonuses are unchanged.
- **All four action bars** shown.
- **Quests ask for half as many items**, rounded up (10 becomes 5, 5 becomes
  3, a single item stays 1): drops, cloth donations, turn-ins, Darkmoon
  tickets, all of them. Kill counts are unchanged. The quest text may still
  quote the old number; the counter in the quest log is the real one (delete
  the client's `WDB` folder to see it).
- Warriors and paladins can wear **plate**, and hunters and shamans **mail**,
  from level 1.

---

## Items and gear

**Every item in the game is 25% stronger** than stock, rounded up:

- **Stats** (Strength, Agility, Stamina, Intellect, Spirit), **weapon damage**,
  **armour**, **block** and **resistances**.
- **"Equip:" bonuses**: spell damage, healing, attack power, mana regeneration
  and crit chance (+1% crit becomes +2%).
- **"Chance on hit:" effects and proc auras**, by size only: a proc doesn't
  happen more often, it just hits harder. Stuns, slows and other effects without
  a size are unchanged, and so are the few proc spells that monsters also cast.

Random suffixes ("of the Bear") keep their stock values. Hit chance is
unchanged.

### Tooltips

- Item **stats, damage and armour** show the new values once the client's
  item cache is cleared. Delete the `WDB` folder in the client directory after
  any item change.
- **"Equip:" and "Chance on hit:" text** comes from the client's own spell
  file. The patch `patch-3.MPQ` in the client's `Data` folder updates those numbers.
  Without it the tooltips show stock numbers, but the server still applies
  the new ones.

---

## Class balance

Free high-level weapons would otherwise make melee classes far stronger than
casters while levelling. A level-1 warrior swings a level-55 axe, while a
level-1 mage still casts Frostbolt Rank 1. Four changes even this out:

| Change | What it does |
| --- | --- |
| **Class abilities +10%** | Damage, healing and buffs from every class's own abilities (including pets and totems) |
| **No low-level spell power cut** | Stock 1.12 cuts +spell damage/healing on spells learnt below level 20; a level-1 rank keeps only 29% of it. Here, players get it in full |
| **Caster levelling bonus** | Priests, mages, warlocks, druids, paladins and shamans deal **double spell damage and healing at level 1**, falling evenly to nothing at level 60 (about +51% at 30, +17% at 50). Only the class's own magic spells, including warlock pets |
| **Feral weapon damage** | Cat and Bear Form normally ignore the weapon. Here, the weapon's damage per second counts at the form's speed, like any melee weapon. Auto-attacks, Claw, Shred, Ravage and Maul benefit; Rake and Swipe deal fixed damage and don't |

Moonkin Form keeps all of a druid's spell damage from gear, and its melee uses
the weapon normally.

---

## Playerbots

- About **800 random bots** of every race and class roam the world, levelling,
  questing, grouping and fighting in battlegrounds.
- They are AI-controlled characters on their own accounts (`RNDBOT…`). They
  don't keep the custom starting kit.
- You can invite them to your group and give them commands; see the
  [playerbots guide](playerbots-guide.md).
- The **auction house** is stocked by an AH bot.

The world server takes a couple of minutes to start while the bots log in.

---

## The client

- A **1.12.1 (build 5875)** client. It isn't included: bring your own.
- In its `realmlist.wtf`: `set realmlist 127.0.0.1` on the server's own
  computer, or the server's LAN address from another one.
- **`Data/patch-3.MPQ`** is this realm's client patch. It updates the
  Equip/proc tooltip numbers and gives the Heart of the Realm its bark-armour
  effect. It is built from the client's own spell data, so it isn't shipped:
  `client/make_spell_patch.py` builds it (see
  [install step 6](#6-configure-and-build-the-client-patch)). Every client
  that plays here needs it; without it only the tooltip numbers are wrong.
- **Other machines:** the realm starts out advertising `127.0.0.1`, which only
  works on the server itself. To let other computers in, set the LAN address
  in the `realmlist` table and allow ports 3724 and 8085 through the
  firewall:

  ```sql
  UPDATE classicrealmd.realmlist SET address = '<server LAN IP>' WHERE id = 1;
  ```

---

## Installing on a new machine

These steps build this realm from scratch on Linux: the same server code,
database and customisations. Plan for an afternoon: building takes about 6
minutes on 24 threads, and generating the movement maps takes hours.

### What you need

- **Linux** with `git`, `cmake`, `gcc`/`g++`, Boost, OpenSSL, zlib, curl and
  the MariaDB client library (`mariadb-libs` on Arch).
- **MariaDB**: `tools/get-mariadb.sh` fetches a portable copy (step 4), or use
  a system install.
- A **World of Warcraft 1.12.1 (build 5875)** client. It isn't included, and
  you need one both to play and to extract the game data.
- About **8 GB** of disk on top of the client: about 2.7 GB of extracted map
  data, the databases, and the build.

Or skip building: the release packages on GitHub hold ready-built servers for
Linux and Windows, with their own README. The Linux package wants a recent
distribution; its README explains how to use it on an older one.

### Layout

```
local-classic-wow-server/
  core/          server source (submodule: CMaNGOS Classic, branch custom)
  playerbots/    PlayerBots module (submodule, branch custom)
  world-db/      the stock world database (submodule: cmangos/classic-db)
  sql/           this realm's database changes and apply.sh
  config/        this realm's settings and apply-config.sh
  client/        the client patch builder
  tools/         MariaDB, database setup and data extraction scripts
  patches/       the core changes as patch files, for other CMaNGOS checkouts
  packaging/     release packages
  build/         the build (git-ignored)
  server/        install prefix: bin/, etc/, Database/ (git-ignored)
```

### 1. Get the source

```bash
git clone --recurse-submodules https://github.com/nzkritik/local-classic-wow-server.git
cd local-classic-wow-server
mkdir -p core/src/modules && ln -s ../../../playerbots core/src/modules/PlayerBots
```

The link puts PlayerBots where the core and the world-database installer
expect it. The core ignores `src/modules/`, so the link never shows up as a
change there.

### 2. Build the server

```bash
cmake -S core -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PWD/server" \
  -DBUILD_PLAYERBOTS=ON -DFETCHCONTENT_SOURCE_DIR_PLAYERBOTS="$PWD/core/src/modules/PlayerBots" \
  -DBUILD_AHBOT=ON -DBUILD_SCRIPTDEV=ON -DBUILD_EXTRACTORS=ON -DBUILD_METRICS=ON -DPCH=ON
make -C build -j"$(nproc)" && make -C build install
```

`FETCHCONTENT_SOURCE_DIR_PLAYERBOTS` makes the build use the submodule instead
of downloading upstream PlayerBots. `make install` only writes `.conf.dist`
files into `server/etc/`, so it never overwrites working configs. Run it with
the world server stopped.

### 3. Extract the game data

```bash
tools/extract-data.sh /path/to/WoW
```

It runs the extractors from `server/bin/tools` against your client and moves
`dbc`, `maps`, `vmaps`, `mmaps` and `Cameras` into `server/bin/`. Nothing is
written into the client folder. The movement maps take hours, and the world
server won't start without them. This data is
Blizzard's: keep it out of git and don't share it.

### 4. MariaDB

```bash
tools/get-mariadb.sh        # once: download, check, create an empty database
tools/mariadb.sh start      # leave it running; Ctrl+C stops it
```

The portable MariaDB lives in `server/Database/mariadb` and listens on
127.0.0.1:3306 only, with root password `mangos`. No OS root access is
needed. With a system MariaDB instead, skip this step and give step 5 your
root password in `DB_ROOT_PWD`.

### 5. Create the databases

```bash
tools/setup-db.sh
```

It writes `world-db/InstallFullDB.config` (the database names
`classicmangos`, `classicrealmd`, `classiccharacters`, `classiclogs`, user
`mangos`, locales, AH bot and playerbots tables), runs CMaNGOS's
`InstallFullDB.sh`, and then applies this realm's changes with
`sql/apply.sh`. It refuses to touch existing databases unless given
`--replace`, which drops them, characters included.

### 6. Configure and build the client patch

```bash
config/apply-config.sh                              # writes server/etc/*.conf
client/make_spell_patch.py --install /path/to/WoW   # needs server/bin/dbc and StormLib
```

`apply-config.sh` makes each `.conf` from its `.conf.dist` and sets this
realm's values from `config/*.overrides` (see [Settings](#settings)). The
database settings in the `.dist` files already match the names above. Without
an `aiplayerbot.conf`, the playerbot module switches itself off.

`make_spell_patch.py` builds `patch-3.MPQ` (see [The client](#the-client))
and copies it into the client's `Data` folder. The scripts that use the
database connect to 127.0.0.1:3306 as `mangos` / `mangos`; set `DB_HOST`,
`DB_PORT`, `DB_USER`, `MYSQL_PWD` or `MARIADB` (the client program) to change
that.

### 7. Accounts and first start

With **MariaDB** running, start **realmd**, then **mangosd**, from
`server/bin`:

```bash
./realmd -c ../etc/realmd.conf
./mangosd -c ../etc/mangosd.conf -a ../etc/ahbot.conf -p ../etc/aiplayerbot.conf
```

The first world start takes a few minutes while the bot accounts and
characters are created. Then, in the world console:

- Create your account: `account create NAME PASSWORD`. For a game master,
  add `account set gmlevel NAME 3`.
- **Remove the installer's default accounts** (`ADMINISTRATOR`, `GAMEMASTER`,
  `MODERATOR`, `PLAYER`; each password is the account's name) with
  `account delete NAME`, or change their passwords with
  `account set password NAME NEWPASS NEWPASS`. Or set
  `BindIP = "127.0.0.1"` in both `.conf` files so no other machine can reach
  the servers.

### 8. Set up the client

- Set the realmlist (see [The client](#the-client)).
- Check that `patch-3.MPQ` is in the client's `Data/` folder (step 6 put it
  there).
- Delete the client's `WDB` cache folder.

For an easier way to start and stop everything, set up `wowadmin`: the web
panel, or the tmux panel on a server you reach over SSH. See
[Running the server](#running-the-server).

---

## Running the server

Three programs run in order: **MariaDB** (database) → **realmd** (login) →
**mangosd** (the world).

Both control panels below come from
[wowadmin](https://github.com/nzkritik/wowadmin). They read one realm config
(for example `~/.config/wowadmin/classic.toml`; its `[vars] root` points at
this checkout), and both start the three servers in order and stop them in
reverse. Stopping takes about a minute: there's a 30-second warning, then the
world is saved. **Use one or the other for a running realm, not both:** each
sees the other's servers as "running outside" and can't use their console.

### Web panel

It runs in the browser. It shows each server's console, lists who is online,
and can edit the `.conf` files.

### Terminal panel (a server over SSH)

For a headless machine you reach over SSH, `run-tmux.sh` runs the realm in a
**tmux session**. It needs `tmux` and Python 3.11 or later (Debian 12:
`sudo apt install tmux python3`).

```bash
wowadmin/run-tmux.sh --config ~/.config/wowadmin/classic.toml
```

That creates the session `wowadmin-classic` if needed and attaches to it.

| Window | What it holds |
| --- | --- |
| `control` | Each server's state, PID, uptime, CPU and memory; the machine's CPU, load, RAM, swap and disk; players online; an activity log |
| `mysql`, `realm`, `world` | The servers themselves. The world console is the real one: switch to its window and type |

In the `control` window:

| Key | Action |
| --- | --- |
| `up` / `down`, `1`-`3` | Select a server |
| `Enter` | Open its window (`Ctrl-b w` lists the windows to get back) |
| `s` / `x` / `r` | Start / stop / restart the selected server |
| `S` / `X` / `R` | Start / stop / restart everything |
| `q` | Detach |

**Detaching (`q`, or `Ctrl-b d`) leaves the realm running.** Run the same
command after your next login to get back to it. It also works without
attaching:

```bash
wowadmin/run-tmux.sh -c ~/.config/wowadmin/classic.toml status
wowadmin/run-tmux.sh -c ~/.config/wowadmin/classic.toml restart world
wowadmin/run-tmux.sh -c ~/.config/wowadmin/classic.toml down    # stop all, close the session
```

### By hand

Start the database (`tools/mariadb.sh start`), then run `realmd` and
`mangosd` **from `server/bin`**, since they find their configs at `../etc/`.

### Accounts

Type commands in the world console (the web panel's command box, or the
`world` window in tmux), e.g. `account create NAME PASSWORD`, then
`account set gmlevel NAME 3` for a game master.

---

## Changing things

The changes live in three places:

| What | Where | Takes effect |
| --- | --- | --- |
| World database (items, NPCs, menus, spells, starting kit) | `sql/` scripts, applied with `sql/apply.sh` | World-server restart |
| Server settings (rates and all the options above) | `config/*.overrides`, applied with `config/apply-config.sh` | World-server restart |
| Server code (new behaviour) | branch `custom` in `core/` (and `playerbots/`) | Rebuild, then `make -C build install` **with the world server stopped** |

### Database scripts

[sql/README.md](../sql/README.md) sets the rules for these scripts: one numbered script per
change, each with a reverse, and safe to run twice. In brief:

```bash
./apply.sh                          # everything, in order (after a database reinstall)
./apply.sh 130_riding_turtle        # one script
./apply.sh --reverse 130_riding_turtle
./apply.sh oneoff/riding_turtle     # one-off fixes to existing characters (world server stopped)
```

**Reinstalling the world database** (`world-db/InstallFullDB.sh`) wipes every one of
these changes. Run `./apply.sh` straight afterwards.

| Script | Change |
| --- | --- |
| 010 | Level-free copies of Tier 2, dungeon/PvP sets and blue level 50–59 weapons (entry + 300000) |
| 020 | The four city vendors |
| 030 | The teleport menu (and Pexi Warpwhistle, no longer spawned) |
| 040 | The vendors in ten towns |
| 050 | Starting bags, hunter and warlock kits, Tier 0 set |
| 060 | Plate and mail from level 1 |
| 070 | +25% item stats, damage, armour and resistances |
| 075 | +25% "Equip:" bonuses |
| 080 | Heart of the Realm |
| 085 | +25% "Chance on hit:" and proc effects |
| 090 / 100 / 110 | Druid, paladin and shaman relics |
| 120 | Pocket Teleporter and its Battlegrounds menu |
| 130 | Riding Turtle |
| 140 | Class items, racial mounts and missed spells granted on level-up (tables `player_levelup_item`, `player_levelup_spell`) |
| 150 | Key-locked dungeon doors unlocked (edits stock `gameobject_template` rows) |
| 160 | Quests ask for half as many items (edits stock `quest_template` rows; backup `custom_quest_item_backup`) |
| 170 | Dungeon and 20-man raid player caps +5 (edits stock `instance_template` rows) |
| `oneoff/` | Deliveries of 080, 120 and 130 items to characters that existed before them |

After changing 075 or 085, rebuild the client patch with
`client/make_spell_patch.py --install /path/to/WoW`.

### Server code: branch `custom`

These commits sit on top of upstream CMaNGOS `8ec338a17`, on branch `custom`
of the `core` submodule.

`patches/` holds the same commits as patch files, for applying to another
CMaNGOS Classic checkout (`git am patches/*.patch` on `8ec338a17`). After
adding a commit, export them again:

```bash
rm patches/*.patch
git -C core format-patch 8ec338a17..custom -o ../patches
```

| Commit | Adds |
| --- | --- |
| `8adf23320` | `LearnSpellsOnLevelUp`, `StartPlayerActionBars` |
| `43bfcf841` | `Rate.ClassSpell.Damage / .Healing / .Buffs` |
| `a70f7796a` | Quieter playerbot console; a Bloodthirst false-alarm fix |
| `fd1d9981c` | Menus a player opens on themselves (the Pocket Teleporter) |
| `042578578` | `PlayerSpellPower.LowLevelPenalty`, `CasterLevelBonus.*` |
| `55cb8a478` | Battleground queueing from that menu |
| `61d81d71d` | `FeralWeaponDamage` |
| `04a882d50` | Class rewards on level-up and login: quest spells, riding, `player_levelup_item` |
| `9fb405186` | `player_levelup_spell`: an explicit spell list on level-up |
| `8862b7d50` | `Instance.IgnoreAttunement` |
| `72c44eba4` | `player_levelup_item.max_level`: outgrown items are not handed out again |

### Settings

Settings in `mangosd.conf` that differ from stock (the full list, with the
quieter log settings, is `config/mangosd.overrides`):

| Setting | Value | Stock |
| --- | --- | --- |
| `Rate.XP.Kill` / `.Quest` / `.Explore` | 8 / 7 / 6 | 1 |
| `Rate.Talent` | 3.4 | 1 |
| `Rate.Drop.Money` | 3 (kill loot, quest rewards, chests, pickpocketing) | 1 |
| `Rate.Rest.InGame` / `.Offline.*` | 2 | 1 |
| `Rate.Honor` | 10 | 1 |
| `Rate.Reputation.Gain` | 5 (kills, quests, turn-in spells; gains and losses) | 1 |
| `StartPlayerActionBars` | 15 (all four; empty slots only show with the client's Always Show ActionBars, which the RealmDefaults addon turns on) | 0 |
| `AllFlightPaths` | 1 | 0 |
| `AlwaysMaxSkillForLevel` | 1 | 0 |
| `LearnSpellsOnLevelUp` | 1 | 0 |
| `LearnRidingOnLevelUp` / `GrantItemsOnLevelUp` / `LevelUpRewardsOnLogin` | 1 | 0 |
| `Instance.IgnoreAttunement` | 1 | 0 |
| `Quests.IgnoreRaid` | 1 (quests count in raid groups, which the raised dungeon caps need) | 0 |
| `Rate.ClassSpell.Damage` / `.Healing` / `.Buffs` | 1.1 | 1 |
| `PlayerSpellPower.LowLevelPenalty` | 0 | 1 |
| `CasterLevelBonus.Damage` / `.Healing` | 1 | 0 |
| `CasterLevelBonus.MaxLevel` | 60 | 60 |
| `CasterLevelBonus.Classes` | 1490 (priest, mage, warlock, druid, paladin, shaman) | 400 |
| `FeralWeaponDamage` | 1 | 0 |

`aiplayerbot.conf` runs 800 random bots (stock: 1000), and
`AiPlayerbot.NonGmFreeSummon = 1` lets any account summon its bots from anywhere
(stock: only GM accounts, or next to a meeting stone or innkeeper). Logging is
turned down so the console stays readable.

Every setting is described in `server/etc/mangosd.conf.dist`. To tune a
value, change it in `config/mangosd.overrides`, run `config/apply-config.sh`
and restart the world server; no rebuild is needed. (Editing
`server/etc/mangosd.conf` directly works too, but the next `apply-config.sh`
replaces it, keeping the old one as `mangosd.conf.prev`.)

---

## Known limits

- **New items reach new characters automatically.** Characters that already
  exist only get them through a one-off script in `oneoff/`, run with the
  world server stopped.
- **Rake, Swipe and Paladin Exorcism** don't benefit from the class-balance
  changes: Rake and Swipe deal fixed damage, and Exorcism isn't marked as a
  paladin spell in the game data.
- **Many stock relics do nothing** on this core (anything whose bonus is a
  "class script" aura), which is why the custom relics use other effects.
- **Bots** don't get the custom starting kit, the teleporter or the turtle,
  nor the riding skill and class items above (their own setup gives them what
  they use).
- **Spell tooltips** need `patch-3.MPQ`; **item tooltips** need the `WDB`
  cache cleared after a change.

---

## Reference

| Document | About |
| --- | --- |
| [sql/README.md](../sql/README.md) | Rules for the custom database scripts, reserved ID ranges |
| [Playerbots guide](playerbots-guide.md) | Talking to and commanding bots |
| [Teleport gazetteer](teleport-gazetteer.md) | Every `.tele` location |
| [Item mechanics](item-mechanics.md) | How item stats and effects work on this core |
