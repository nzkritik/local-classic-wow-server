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

## Who this is for, and the risks

For people who want a private realm on their own PC or home network: solo,
with family, or with a few friends. It is a hobby project, provided as is,
with no warranty (see the licence).

- **Not hardened for the internet.** The servers, the optional panel and
  the website are meant for `127.0.0.1` or a trusted LAN. Exposing them to
  the internet is your call and your risk.
- **Change the default passwords.** The stock CMaNGOS database ships
  accounts with well-known passwords; the
  [realm guide](docs/server-guide.md) says how to change them.
- **Back up before updating.** Database updates change your characters'
  data; keep a copy of the MariaDB data folder first.
- **Your client, your data.** You must own the client you extract from.

## What's here

| Path | What |
| --- | --- |
| `core/` | Submodule: the CMaNGOS Classic core with this realm's commits (branch `custom`) |
| `playerbots/` | Submodule: CMaNGOS PlayerBots with this realm's commits (branch `custom`) |
| `world-db/` | Submodule: the stock world database, [cmangos/classic-db](https://github.com/cmangos/classic-db), unchanged |
| `sql/` | This realm's database changes: numbered, idempotent scripts, each with a reverse |
| `config/` | This realm's server settings, applied over the stock `.conf.dist` files |
| `client/` | Builds the client patch (`patch-3.MPQ`) from your own client data; the PCP, RealmDefaults and AltSelfCast addons and addon notes |
| `patches/` | The core commits as patch files, for applying to another CMaNGOS checkout |
| `docs/` | Realm guide, playerbots guide, item mechanics, teleport gazetteer |
| `tools/` | Portable MariaDB, database setup, game-data extraction, repository checks |
| `packaging/` | Release packages for Linux and Windows (no game data), and the compiled wowadmin |

## Download and run (no build)

Each [GitHub release](https://github.com/nzkritik/local-classic-wow-server/releases)
has two portable packages. Unpack one into any folder and run it from there:
the whole server (binaries, settings, database, extracted game data) lives in
that one folder. Neither needs anything installed or administrator rights:
the Windows package carries the Microsoft Visual C++ runtime next to its
programs.

| Package | For | Size |
| --- | --- | --- |
| `local-classic-wow-server-linux-x64.tar.zst` | Any x86_64 Linux with glibc 2.34+ (Ubuntu 22.04+, Debian 12+, Fedora 35+, RHEL/Alma/Rocky 9+, Arch, Mint 21+) | 37 MB |
| `local-classic-wow-server-windows-x64.zip` | Windows 10 and 11, 64-bit | 31 MB |

Neither includes game data or MariaDB: the first steps extract the data from
your own client and download a portable MariaDB (about 400 MB, SHA-256
checked). The `README.txt` inside each package has the steps.

```bash
tar --zstd -xf local-classic-wow-server-linux-x64.tar.zst
cd local-classic-wow-server-linux-x64
./extract-data.sh /path/to/WoW       # your client's data into bin/ (hours)
./get-mariadb.sh && ./mariadb.sh start   # then, in other terminals:
./setup-db.sh
./start-realm.sh
./start-world.sh
```

On Windows, run the numbered `.bat` files in order.

### Optional: the wowadmin control panel

The release also has [wowadmin](https://github.com/nzkritik/wowadmin), a
control panel in your browser, compiled and set up for these packages:

| Archive | For | Size |
| --- | --- | --- |
| `wowadmin-linux-x64.tar.zst` | the Linux package (glibc 2.34+) | 8 MB |
| `wowadmin-windows-x64.zip` | the Windows package | 9 MB |

Unpack it **into** the realm's package folder, so you get a `wowadmin`
folder next to the realm's files, do the realm's first-run steps (game data,
database), then run `wowadmin/wowadmin` or `wowadmin\wowadmin.exe`. It
opens at `http://127.0.0.1:8090` and can:
- start MariaDB, the realm server and the world server in order, each once
  the previous one is ready, and stop them in reverse
- show each server's console live and send world console commands
  (`account create NAME PASSWORD`, …)
- list who is online, bots included, and the accounts
- edit the `.conf` files
- switch the realm between "this PC only" and "open to LAN" (realm address
  and firewall; Windows asks for administrator rights, Linux needs UFW's
  helper or the ports opened by hand)

No Python or anything else to install. Closing the panel leaves the realm
running; start wowadmin again and it picks the servers and their consoles
back up. The `README.txt` in the archive has the details. Tested with the
full realm (MariaDB, realmd, mangosd with playerbots) on Windows 11 and on
Fedora 45: start, console commands, the panel killed and restarted while the
realm runs, and a clean stop of every server.

Windows may say wowadmin.exe is from an unknown publisher, since the build
isn't code-signed: "More info" > "Run anyway".

### How the Linux package stays portable

It is built in an AlmaLinux 9 container, so its binaries need nothing newer
than glibc 2.34. Libraries that distributions don't all ship come with it, and
`portable-env.sh` picks between the system's and the bundled ones at start-up:

| Library | Used |
| --- | --- |
| MariaDB client (`libmariadb.so.3`), ICU 67 | Always the bundled copy (`lib/`) |
| OpenSSL 3 + its legacy provider | The system's when it has both, so security updates come with the distribution; otherwise the bundled copy (`lib/openssl`). Never mixed: a legacy provider only loads into the OpenSSL version it was built for |
| `libcrypt.so.1` (for MariaDB) | The system's when present; otherwise `lib/compat` (Arch and Fedora no longer install it by default) |

### Tested on

The Linux package was unpacked into clean containers of each distribution and
run as an ordinary user: every binary's libraries resolve, the portable
MariaDB starts, `setup-db.sh` loads the databases, and the login server
listens on port 3724.

| Distribution | glibc | Database set up | Login server | OpenSSL used |
| --- | --- | --- | --- | --- |
| Ubuntu 22.04 | 2.35 | ✅ | ✅ | system |
| Ubuntu 24.04 | 2.39 | ✅ | ✅ | system |
| AlmaLinux 9 | 2.34 | ✅ | ✅ | system |
| Debian 12 | 2.36 | ✅ | ✅ | bundled |
| Fedora 45 | 2.44 | ✅ | ✅ | bundled |
| Arch Linux | 2.44 | ✅ | ✅ | bundled (system where `openssl-3` is installed) |

The containers have no game data, so the world server was only checked to
load (`mangosd --version`); a full run with extracted data is done on a real
machine. The Windows package was tested in a Windows 11 VM, including under
[wowadmin](https://github.com/nzkritik/wowadmin).

To make the packages yourself, see [packaging](packaging/README.md):
`packaging/linux/build-portable.sh` needs Podman or Docker, but only to build.

## Build from source (Linux)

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
through each step. Prefer not to build? See [Download and run](#download-and-run-no-build).

## ToDo

- [x] **Windows: bundle the Visual C++ runtime.** `vcruntime140.dll`,
  `vcruntime140_1.dll` and `msvcp140.dll` ship next to the programs (and the
  extractors in `tools\`), so the Windows package no longer needs the
  Redistributable. A dependency check confirmed every DLL the servers, tools
  and the downloaded MariaDB import is bundled or part of Windows.
- [ ] **Windows: console options.** Today each `.bat` opens its own console
  window. Possible options:
  - one `Start realm.bat` that opens a single Windows Terminal window with a
    tab (or split pane) per server via `wt.exe`, falling back to separate
    console windows where Windows Terminal isn't installed (some Windows 10);
  - the database run hidden in the background, since nobody types into it;
  - a small server manager (start/stop/status, world console in the window):
    done as the optional wowadmin archive, see below.
- [x] **Bundle wowadmin in the release.** A compiled
  [wowadmin](https://github.com/nzkritik/wowadmin) per platform
  (PyInstaller, no Python needed) with a `wowadmin.toml` set up for that
  package, as separate release archives that unpack into the package folder;
  see [the control panel](#optional-the-wowadmin-control-panel). Built by
  `packaging/wowadmin/build-wowadmin.sh`.
- [ ] **Optional ready-made database.** A larger package variant that
  includes MariaDB and an already-imported database (zipped data folder), so
  the first run skips the ~400 MB download and the several-minute import.
  MariaDB is GPL, so the variant must carry its licence and a pointer to its
  source.
- [x] **Account export/import.** Done in the bundled wowadmin panel: the
  Accounts card (and `wowadmin --export NAME` / `--import FILE`) moves an
  account with its characters between compatible servers, for family or
  friends who started on their own copy and want to play together on one
  realm. It uses the core's `pdump write`/`pdump load`, keeps the password
  (SRP6 salt/verifier), and on a clash offers a new account name, adding to
  the existing account, or overwrite with a backup first. A dump from a
  different database version is refused by the core. Not carried over: guild
  membership, friends, instance saves, playerbot settings. See wowadmin's
  README, "Accounts: export and import".

## Designed to work together

These repositories are built and tested as one set:

| Repository | Role |
| --- | --- |
| [local-classic-wow-server](https://github.com/nzkritik/local-classic-wow-server) | The realm: SQL, config, tools, packaging; pins the next three as submodules |
| [mangos-classic](https://github.com/nzkritik/mangos-classic) (branch `custom`) | CMaNGOS Classic core with this realm's commits |
| [playerbots](https://github.com/nzkritik/playerbots) (branch `custom`) | CMaNGOS PlayerBots with this realm's commits |
| [cmangos/classic-db](https://github.com/cmangos/classic-db) | Stock world database, at the pinned commit |
| [wowadmin](https://github.com/nzkritik/wowadmin) | Server control panel; account export/import |
| [wowsite](https://github.com/nzkritik/wowsite) | Realm website: sign-up and account page |
| [wowlauncher](https://github.com/nzkritik/wowlauncher) | Client launcher |

The tested combination is the realm repository at a release tag, with the
core, PlayerBots and world-database commits that tag pins, and the latest
commit of wowadmin, wowsite and wowlauncher. Other combinations (upstream
CMaNGOS or PlayerBots, another branch, a different world-database revision,
older tools) may not compile, may fail the database updates, or may behave
differently. Mix them at your own risk.

## Licence

MIT for this project's own files; the core changes and submodules keep their
GPL licences. [LICENSING.md](LICENSING.md) lists which is which.

## Contributing

Run `git config core.hooksPath .githooks` once after cloning. The hook runs
`tools/check-files.sh`, which refuses client data, live configs and files over
50 MB.
