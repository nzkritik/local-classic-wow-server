# Local Classic WoW server

A custom World of Warcraft 1.12.1 realm for solo or small-group play, built on
[CMaNGOS Classic](https://github.com/cmangos/mangos-classic) and
[CMaNGOS PlayerBots](https://github.com/cmangos/playerbots). About 800 AI
players level, quest, group and fight alongside you.

On top of the CMaNGOS base, this realm adds:

- **A bot recruit system**: `.bot recruit` and `.bot release` fill your party
  or raid with bots of the class and role you ask for.
- **Level-up rewards**: class spells, class-quest spells, riding, totems and
  racial mounts arrive automatically, and existing characters catch up at
  login.
- **Class balance**: class spell multipliers, a fading caster bonus at low
  level, and weapon damage for Cat and Bear Form.
- **World changes**: faster levelling, +25% item power, a starting kit,
  city vendors, a Pocket Teleporter, a level-1 riding turtle and no
  attunements.

The [realm guide](docs/server-guide.md) lists every difference from stock
1.12 and has the full install steps.

## Bring your own client

**No Blizzard data is included or ever will be.** You need your own World of
Warcraft 1.12.1 (build 5875) client, both to play and to extract the map data
the server needs. This project is not affiliated with Blizzard Entertainment.

## What's here

| Path | What |
| --- | --- |
| `core/` | Submodule: the CMaNGOS Classic core with this realm's commits (branch `custom`) |
| `playerbots/` | Submodule: CMaNGOS PlayerBots with this realm's commits (branch `custom`) |
| `world-db/` | Submodule: the stock world database, [cmangos/classic-db](https://github.com/cmangos/classic-db), unchanged |
| `sql/` | This realm's database changes: numbered, idempotent scripts, each with a reverse |
| `config/` | This realm's server settings, applied over the stock `.conf.dist` files |
| `client/` | Builds the client patch (`patch-3.MPQ`) from your own client data; addon notes |
| `patches/` | The core commits as patch files, for applying to another CMaNGOS checkout |
| `docs/` | Realm guide, playerbots guide, item mechanics, teleport gazetteer |
| `tools/` | Portable MariaDB, database setup, game-data extraction, repository checks |
| `packaging/` | Release packages for Linux and Windows (no game data) |

## Quick start (Linux)

```bash
git clone --recurse-submodules https://github.com/nzkritik/local-classic-wow-server.git
cd local-classic-wow-server
mkdir -p core/src/modules && ln -s ../../../playerbots core/src/modules/PlayerBots

cmake -S core -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PWD/server" \
  -DBUILD_PLAYERBOTS=ON -DFETCHCONTENT_SOURCE_DIR_PLAYERBOTS="$PWD/core/src/modules/PlayerBots" \
  -DBUILD_AHBOT=ON -DBUILD_SCRIPTDEV=ON -DBUILD_EXTRACTORS=ON -DBUILD_METRICS=ON -DPCH=ON
make -C build -j"$(nproc)" && make -C build install
```

Then:

```bash
tools/extract-data.sh /path/to/WoW   # your client's data into server/bin (hours)
tools/get-mariadb.sh                 # portable MariaDB, SHA-256 checked
tools/mariadb.sh start               # in its own terminal
tools/setup-db.sh                    # world database + this realm's changes
config/apply-config.sh               # server/etc/*.conf
```

The [realm guide](docs/server-guide.md#installing-on-a-new-machine) walks
through each step. Prefer not to build? Each GitHub release has ready-made
Linux and Windows packages (see [packaging](packaging/README.md)).

## Related projects

- [wowadmin](https://github.com/nzkritik/wowadmin): a web and tmux control
  panel that starts, stops and watches the realm.

## Licence

MIT for this project's own files; the core changes and submodules keep their
GPL licences. [LICENSING.md](LICENSING.md) lists which is which.

## Contributing

Run `git config core.hooksPath .githooks` once after cloning. The hook runs
`tools/check-files.sh`, which refuses client data, live configs and files over
50 MB.
