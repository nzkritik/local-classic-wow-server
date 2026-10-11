# Packaging

Release packages for people who don't want to build: server binaries,
settings, the realm's databases as a dump, and scripts. **No game data, no
Warden modules and no MariaDB** in either: users extract the data from their
own client, and MariaDB is downloaded (SHA-256 pinned) on first run.

```bash
tools/get-mariadb.sh                    # once: the portable MariaDB make-db-dump uses
packaging/make-db-dump.sh               # dist/sql: fresh databases, no accounts
packaging/linux/make-package.sh         # dist/local-classic-wow-server-linux-x64.tar.zst
WIN_HOST=user@windows-pc packaging/windows/build-windows.sh
packaging/windows/make-package.sh       # dist/local-classic-wow-server-windows-x64.zip
```

The Linux package is made from `server/` (the build's `make install`), so
build first. Its binaries need the build machine's glibc or newer, so the
package prefers a recent distribution; `REQUIRES-GLIBC` records the minimum
and the package README explains how to build the binaries on an older one. See [windows/README.md](windows/README.md) for the Windows build
machine.

| Script | What it does |
| --- | --- |
| `make-db-dump.sh` | Runs a throwaway MariaDB on 127.0.0.1:3307 (data under `build/`), installs the stock world from `world-db/` and this realm's `sql/`, removes the installer's test accounts, and dumps the four databases. The realm's own database is never touched |
| `common.sh` | Shared: the release `.conf` files (`config/*.overrides` over the build's `.conf.dist`, with Warden off), licence texts, and a final check that refuses game data in a package |
| `linux/make-package.sh` | The Linux package; `linux/package/` holds its README and start scripts |
| `windows/` | The Windows build over SSH and the Windows package |

A release is a tag in this repository; the submodule pins in that tag are the
source of the binaries (GPL). Attach both packages to the GitHub release. Test
each on a clean machine before publishing it.
