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
x86_64 Linux with glibc 2.36 or newer (Debian 12, Ubuntu 22.04, Fedora 37
and later; the exact minimum is in REQUIRES-GLIBC), OpenSSL 3, zlib, the
MariaDB client library (libmariadb.so.3) and curl. Each terminal step below
runs in the foreground; use one terminal per server, or a panel such as
wowadmin (https://github.com/nzkritik/wowadmin).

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
