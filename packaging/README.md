# Packaging

Release packages for people who don't want to build: server binaries,
settings, the realm's databases as a dump, and scripts. **No game data, no
Warden modules and no MariaDB** in either: users extract the data from their
own client, and MariaDB is downloaded (SHA-256 pinned) on first run.

```bash
tools/get-mariadb.sh                    # once: the portable MariaDB make-db-dump uses
packaging/make-db-dump.sh               # dist/sql: fresh databases, no accounts
packaging/linux/build-portable.sh       # dist/local-classic-wow-server-linux-x64.tar.zst (AlmaLinux 9 container)
WIN_HOST=user@windows-pc packaging/windows/build-windows.sh
packaging/windows/make-package.sh       # dist/local-classic-wow-server-windows-x64.zip
```

The Linux package is built in an AlmaLinux 9 container (Podman or Docker,
needed only to build), so it runs on any x86_64 distribution with glibc 2.34+
with nothing to install. The build writes only to `~/Work/build/local-classic-wow-server`
(`BUILD_ROOT` to change it) and mounts the repository read-only. The package
bundles libmariadb and ICU in `lib/`; OpenSSL 3 with its legacy provider and
the MariaDB server's `libcrypt.so.1` are fallbacks that `portable-env.sh` uses
only where the system lacks them. Tested on Ubuntu 22.04/24.04, Debian 12,
Fedora 45, Arch and AlmaLinux 9. `make-package.sh` on its own still packages a
native `server/` build (glibc of the build machine or newer). See [windows/README.md](windows/README.md) for the Windows build
machine.

| Script | What it does |
| --- | --- |
| `make-db-dump.sh` | Runs a throwaway MariaDB on 127.0.0.1:3307 (data under `build/`), installs the stock world from `world-db/` and this realm's `sql/`, removes the installer's test accounts, and dumps the four databases. The realm's own database is never touched |
| `common.sh` | Shared: the release `.conf` files (`config/*.overrides` over the build's `.conf.dist`, with Warden off), licence texts, and a final check that refuses game data in a package |
| `wowadmin/build-wowadmin.sh` | Compiles [wowadmin](https://github.com/nzkritik/wowadmin) with PyInstaller (Linux in an AlmaLinux 9 container, Windows on the build machine with a portable Python) and makes `dist/wowadmin-linux-x64.tar.zst` and `dist/wowadmin-windows-x64.zip`, each with this realm's `wowadmin-*.toml` |
| `linux/build-portable.sh` | Builds in the `linux/Containerfile` image, bundles libraries, sets RUNPATH, then runs `make-package.sh` |
| `linux/make-package.sh` | The Linux package; `linux/package/` holds its README and start scripts |
| `windows/` | The Windows build over SSH and the Windows package |

A release is a tag in this repository; the submodule pins in that tag are the
source of the binaries (GPL). Attach both packages to the GitHub release. Test
each on a clean machine before publishing it.
