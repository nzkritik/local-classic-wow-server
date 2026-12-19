Local Classic WoW server for Linux (x86_64)
===========================================

A custom World of Warcraft 1.12.1 realm built on CMaNGOS Classic and CMaNGOS
PlayerBots, with about 800 AI players. What it changes from stock 1.12 is in
the realm guide:
https://github.com/nzkritik/local-classic-wow-server/blob/main/docs/server-guide.md

Bring your own client
---------------------
No Blizzard data is included. You need your own World of Warcraft 1.12.1
(build 5875) client, both to play and to extract the data the server needs.
This project is not affiliated with Blizzard Entertainment.

Requirements
------------
Any x86_64 Linux with glibc 2.34 or newer: Ubuntu 22.04+, Debian 12+,
Fedora 35+, RHEL/Alma/Rocky 9+, Arch, Linux Mint 21+ and the like
("ldd --version" shows yours; REQUIRES-GLIBC has the exact minimum). Nothing
needs installing: the MariaDB client library is in lib/, and the system's
OpenSSL 3 is used when there is one, else the copy in lib/openssl. zlib and
curl (both present on practically every system) are the only other needs.
On an older system, see "Older Linux" below.

Each terminal step below runs in the foreground; use one terminal per server,
or a panel such as wowadmin (https://github.com/nzkritik/wowadmin).

First run
---------
1. ./extract-data.sh /path/to/WoW
     Extracts dbc, maps, vmaps, mmaps and Cameras from your client into bin/.
     The movement maps take hours; the world server won't start without them.
2. ./get-mariadb.sh
     Downloads MariaDB 12.3.2 from archive.mariadb.org, checks it against a
     fixed SHA-256 and creates an empty database in Database/mariadb. No root
     access is needed. A system MariaDB works instead: skip this and step 3,
     and give step 4 its root password in DB_ROOT_PWD.
3. ./mariadb.sh start          (leave it running)
4. ./setup-db.sh
     Imports the realm's databases from sql/.

Starting the realm
------------------
  ./mariadb.sh start     MariaDB (127.0.0.1:3306)
  ./start-realm.sh       realmd, the login server (port 3724)
  ./start-world.sh       mangosd, the world (port 8085)

In the world console, create your game account:
  account create NAME PASSWORD
  account set gmlevel NAME 3      (optional: game master)

Stop the world with "server shutdown 0" in its console, then Ctrl+C realmd,
then ./mariadb.sh stop.

Playing
-------
In the client's realmlist.wtf:  set realmlist 127.0.0.1
The spell tooltip patch (patch-3.MPQ) is built from your own client's data,
so it isn't included; without it everything works and only some Equip:
tooltip numbers show stock values. See client/ in the source repository.

To play from other computers, set the realm's LAN address and open ports
3724 and 8085 in the firewall:
  Database/mariadb/bin/mariadb -h127.0.0.1 -uroot -pmangos classicrealmd \
    -e "UPDATE realmlist SET address='<this PC's LAN IP>' WHERE id=1"

Older Linux
-----------
If ./start-realm.sh fails with "version `GLIBC_2.xx' not found", build the
server on that machine and put its binaries into this package. Everything
else here (scripts, settings, the database dump) stays the same.

Needs CMake 3.16+, a C++20 compiler (GCC 11+ or Clang 14+), Boost 1.70+ with
static libraries, OpenSSL 3, the MariaDB client library and zlib:

  Debian / Ubuntu:
    sudo apt install build-essential cmake git libssl-dev zlib1g-dev \
      libbz2-dev libmariadb-dev libmariadb-dev-compat libboost-system-dev \
      libboost-program-options-dev libboost-thread-dev libboost-regex-dev \
      libboost-serialization-dev libboost-filesystem-dev
  Fedora:
    sudo dnf install gcc-c++ cmake git openssl-devel zlib-devel bzip2-devel \
      mariadb-connector-c-devel boost-devel boost-static

Then build the release's source (the tag in VERSION) and copy the results in:

  git clone --recurse-submodules --branch <VERSION> \
    https://github.com/nzkritik/local-classic-wow-server.git src
  cd src
  mkdir -p core/src/modules && ln -s ../../../playerbots core/src/modules/PlayerBots
  cmake -S core -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PWD/server" \
    -DBUILD_PLAYERBOTS=ON -DFETCHCONTENT_SOURCE_DIR_PLAYERBOTS="$PWD/core/src/modules/PlayerBots" \
    -DBUILD_AHBOT=ON -DBUILD_SCRIPTDEV=ON -DBUILD_EXTRACTORS=ON -DBUILD_METRICS=ON -DPCH=ON
  make -C build -j"$(nproc)" && make -C build install
  cp server/bin/mangosd server/bin/realmd /path/to/this/package/bin/
  cp server/bin/tools/{ad,vmap_extractor,vmap_assembler,MoveMapGen} /path/to/this/package/bin/tools/

The build takes 5-30 minutes depending on the machine. The rest of this
README then applies unchanged.

Files
-----
  bin/             mangosd, realmd, the extractors in bin/tools, and the
                   extracted data once step 1 has run
  etc/             server settings (.conf, with the stock .conf.dist next to them)
  sql/             the realm's databases, imported by setup-db.sh
  Database/        MariaDB and its data, once get-mariadb.sh has run
  LICENSES/        licence texts

Database logins: root / mangos, mangos / mangos, from this computer only.

Warden (the client anti-cheat check) is switched off in etc/anticheat.conf:
its modules are Blizzard's code and aren't shipped.

Licences
--------
mangosd and realmd are CMaNGOS, GPL-2.0-or-later; the exact source is the
release tag this package came from. The SQL dump contains the CMaNGOS
classic-db world database (GPL-3.0) plus this realm's changes (MIT). The
scripts here are MIT. Texts in LICENSES/.
