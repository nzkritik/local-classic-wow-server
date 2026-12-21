# Licensing

This repository mixes two licences. Each file is under exactly one:

| Part | Licence | Why |
| --- | --- | --- |
| `sql/`, `config/`, `client/` (except `client/addons/PCP/`), `docs/`, `tools/`, `packaging/`, the READMEs at every level | **MIT** (`LICENSE`) | Written for this project. The SQL runs against the GPL world database but contains none of its code; `config/*.overrides` are setting names and values only |
| `patches/` | **GPL-2.0-or-later** (`LICENSES/GPL-2.0.txt`) | Changes to the CMaNGOS core |
| `core/` (submodule, `nzkritik/mangos-classic`) | **GPL-2.0-or-later** | CMaNGOS Classic with this realm's commits |
| `playerbots/` (submodule, `nzkritik/playerbots`) | As upstream CMaNGOS PlayerBots (no licence declared upstream) | Upstream PlayerBots with this realm's commits. Files written from scratch for this realm, such as `playerbot/PlayerbotRecruit.cpp`, carry an MIT header |
| `world-db/` (submodule, `cmangos/classic-db`) | **GPL-3.0** | Used unchanged |
| `client/addons/PCP/` | As the original PCP (no licence declared by its authors) | The PCP addon by Leontiesh, Solo (SoloCraft.org) and pumpan, ported to this realm's bot commands. Credited in its README; the authors can ask for changes or removal |

**Built server binaries** are the CMaNGOS core, so they are distributed under
the GPL with the exact source: each release tag pins the submodules it was
built from. MIT code may be combined into a GPL program, so the MIT parts stay
MIT on their own and are covered by the GPL as part of the binary.

**Release packages** also carry OpenSSL (Apache-2.0) and statically linked
Boost (BSL-1.0); their texts are in `LICENSES/` and go into every package.
MariaDB itself is never shipped: the packages download it from mariadb.org.

- The **Windows** package carries the MySQL client library (GPL-2.0 with the
  FOSS exception) and the Microsoft Visual C++ runtime (`vcruntime140.dll`,
  `vcruntime140_1.dll`, `msvcp140.dll`), redistributed app-local under the
  Visual Studio licence's terms for its redistributable files.
- The **Linux** package carries, from AlmaLinux 9, the MariaDB Connector/C
  client library and `libcrypt.so.1` (both LGPL-2.1+) and ICU 67 (Unicode
  licence), with their licence texts in `lib/licenses/`.

**Not included, ever:** the World of Warcraft client and anything extracted
or built from it (`*.MPQ` including this realm's `patch-3.MPQ`, `dbc`, `maps`,
`vmaps`, `mmaps`, `Cameras`, Warden modules). Those belong to Blizzard
Entertainment; every user extracts their own from their own client.

This project is not affiliated with or endorsed by Blizzard Entertainment.
World of Warcraft is a trademark of Blizzard Entertainment, Inc.
