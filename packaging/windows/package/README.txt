Local Classic WoW server for Windows
====================================

A custom World of Warcraft 1.12.1 realm built on CMaNGOS Classic and CMaNGOS
PlayerBots, with about 800 AI players. What it changes from stock 1.12 is in
the realm guide:
https://github.com/nzkritik/local-classic-wow-server/blob/main/docs/server-guide.md

Bring your own client
---------------------
No Blizzard data is included. You need your own World of Warcraft 1.12.1
(build 5875) client, both to play and to extract the data the server needs.
This project is not affiliated with Blizzard Entertainment.

First run
---------
Nothing needs installing: the Microsoft Visual C++ runtime is included.

1. Run "0 - Extract game data.bat" and give it your client folder. It writes
   dbc, maps, vmaps, mmaps and Cameras here. The movement maps take hours.
2. Run "1 - Setup database.bat". It downloads MariaDB 12.3.2 from
   archive.mariadb.org (checked against a fixed SHA-256), creates the
   database in database\data and imports the realm (several minutes).

Starting the realm (each in its own window, in this order)
-----------------------------------------------------------
  2 - Start database.bat       MariaDB
  3 - Start realm server.bat   realmd, the login server (port 3724)
  4 - Start world server.bat   mangosd, the world (port 8085). The first
                               start takes a few minutes while the bots
                               are created.

In the world server window, create your game account:
  account create NAME PASSWORD
  account set gmlevel NAME 3      (optional: game master)

Stopping
--------
  1. In the world server window type:  server shutdown 0
  2. Close the realm server window.
  3. Run "Stop database.bat".

Playing
-------
In the client's realmlist.wtf:  set realmlist 127.0.0.1
The spell tooltip patch (patch-3.MPQ) is built from your own client's data,
so it isn't included; without it everything works and only some Equip:
tooltip numbers show stock values. See client/ in the source repository.

To play from other PCs, change the realm address in the database:
  database\mariadb\bin\mariadb.exe -uroot -pmangos classicrealmd
    -e "UPDATE realmlist SET address='<this PC's LAN IP>' WHERE id=1"
and allow ports 3724 and 8085 through the Windows firewall.

Files
-----
  mangosd.conf, realmd.conf,   server settings
  ahbot.conf, aiplayerbot.conf,
  anticheat.conf
  database\sql                 the realm's databases, imported by step 3
  database\mariadb             MariaDB, downloaded by step 3
  database\data                the live database, created by step 3
  tools\                       the data extractors used by step 2
  LICENSES\                    licence texts (see below)

Database logins: root / mangos, mangos / mangos. MariaDB only accepts
connections from this PC (database\data\my.ini, bind-address).

Warden (the client anti-cheat check) is switched off in anticheat.conf: its
modules are Blizzard's code and aren't shipped.

Licences
--------
mangosd.exe and realmd.exe are CMaNGOS, GPL-2.0-or-later; the exact source
is the release tag this package came from. The SQL dump contains the CMaNGOS
classic-db world database (GPL-3.0) plus this realm's changes (MIT).
OpenSSL is Apache-2.0, libmysql GPL-2.0 with the FOSS exception, Boost
BSL-1.0. Texts in LICENSES\.
