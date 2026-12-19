# Windows build and package

| Script | What it does |
| --- | --- |
| `build-windows.sh` | Sends `core/` and `playerbots/` (as git bundles of what the build machine lacks) to a Windows machine over SSH, builds there with `build.ps1`, and copies the install to `build-win/`. `--reconfigure` re-runs CMake configure |
| `build.ps1` | The Windows side; copied to `C:\Build\build.ps1` on every run |
| `make-package.sh` | Makes `dist/local-classic-wow-server-windows-x64.zip` from `build-win/` and `dist/sql` (`../make-db-dump.sh`) |
| `package/` | The start scripts and README that go into the zip |

```bash
WIN_HOST=user@windows-pc packaging/windows/build-windows.sh
packaging/make-db-dump.sh
packaging/windows/make-package.sh
```

`WIN_VM=<libvirt domain>` makes `build-windows.sh` start that VM first.

## The Windows build machine

- OpenSSH server, with the user that `WIN_HOST` names.
- Visual Studio Community 2026 (18.x) with the **Desktop development with C++**
  workload (MSVC v145, Windows SDK, CMake). Git is the copy bundled with VS.
- Boost 1.92 in `C:\local\boost_1_92_0`, 64-bit static libraries built into
  `stage\x64` (b2 `toolset=msvc address-model=64 link=static
  runtime-link=shared variant=release`).
- OpenSSL 3 and the MySQL client come from the core (`dep/lib/x64_Release`)
  and are installed next to the exes.
- The Visual C++ runtime DLLs the exes and DLLs import (found with
  `dumpbin /dependents`) are copied next to them from the newest
  `VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT`, so the package needs no
  Redistributable. `make-package.sh` refuses a `build-win/` without them.

The copies in `C:\Build\mangos-classic` only mirror this checkout: every run
resets them to what was sent. Never edit there.

## The package

No game data, no Warden modules and no MariaDB: `0 - Extract game data.bat`
extracts the data from the user's own client, and `1 - Setup database.bat`
downloads MariaDB 12.3.2 (`database\get-mariadb.ps1`, SHA-256 pinned) and
imports `database\sql`. `package/README.txt` is the user guide.

Gotchas: `timeout` refuses redirected input (the setup waits with `ping`);
`mariadb-install-db` writes an absolute `datadir` into `data\my.ini`, so the
start script passes `--datadir` itself; under SSH the world server needs
`Console.Enable = 0` or stdin EOF ends its console.
