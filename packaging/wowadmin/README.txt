wowadmin for Local Classic WoW server
=====================================

A control panel for the realm in your browser: start and stop MariaDB, the
realm server and the world server in the right order, watch each console,
type into the world console, see who is online, edit the .conf files, and
switch the realm between "this PC only" and "open to LAN".

This is a compiled build of wowadmin (https://github.com/nzkritik/wowadmin)
with a configuration already set up for this realm's package. Nothing needs
installing, Python included.

Setting up
----------
1. Unpack this archive INTO the realm's package folder, so that you get
   <package>\wowadmin\wowadmin.exe (Windows) or <package>/wowadmin/wowadmin
   (Linux) next to the realm's own files.
2. Do the realm's first-run steps from its README.txt first: extract the game
   data and set up the database. wowadmin runs the realm; it does not
   install it.
3. Start wowadmin:
     Windows:  double-click wowadmin\wowadmin.exe
     Linux:    ./wowadmin/wowadmin
   The panel opens in your browser at http://127.0.0.1:8090. Its window (or
   terminal) shows the panel's own messages; closing it closes the panel.

Using it
--------
- "Start all" starts MariaDB, then the realm server, then the world server,
  each once the previous one is ready. The world's first start takes a few
  minutes while the bots are created.
- The world console takes the usual commands, for example:
    account create NAME PASSWORD
    account set gmlevel NAME 3
- Closing the panel leaves the realm running. Start wowadmin again and it
  finds the servers and their consoles. Stop the realm with "Stop all".
- "Open to LAN" lets other PCs on your network play: it sets the realm's
  address to this PC's LAN address and opens the firewall.
    Windows:  adds one rule (TCP 3724 and 8085, local network only) and asks
              for administrator rights to do it.
    Linux:    needs root, which the panel never has. With UFW, run once
                sudo wowadmin/tools/install-firewall-helper.sh --ports 3724,8085
              and uncomment the firewall_* lines in wowadmin/wowadmin.toml.
              Otherwise open TCP 3724 and 8085 yourself.

Good to know
------------
- The panel has no login. It listens on 127.0.0.1 only, so only this PC can
  open it. Don't change [app].bind unless you understand the risk.
- Settings are in wowadmin\wowadmin.toml. Paths in it are relative to the
  wowadmin folder, so the package folder can be moved.
- Logs: %LOCALAPPDATA%\wowadmin\wowadmin\ (Windows) or
  ~/.local/state/wowadmin/wowadmin/ (Linux).
- Windows may warn that wowadmin.exe is from an unknown publisher: the build
  isn't code-signed. Choose "More info" > "Run anyway". The first time the
  realm listens on the network, Windows may ask whether to allow realmd and
  mangosd: allow them on private networks. Choosing "Cancel" there blocks
  LAN players even with "Open to LAN" on.
- Linux needs glibc 2.34 or newer, like the realm package.

Licences
--------
wowadmin is MIT. The build includes Python (PSF licence), psutil (BSD) and
the PyInstaller bootloader (GPL-2.0 with an exception allowing this use);
their texts are in LICENSES/.
