# Licensing

This repository mixes two licences. Each file is under exactly one:

| Part | Licence | Why |
| --- | --- | --- |
| `sql/`, `config/`, `client/`, `docs/`, the scripts and READMEs at every level | **MIT** (`LICENSE`) | Written for this project. The SQL runs against the GPL world database but contains none of its code; `config/*.overrides` are setting names and values only |
| `patches/` | **GPL-2.0-or-later** (`LICENSES/GPL-2.0.txt`) | Changes to the CMaNGOS core |
| `core/` (submodule, `nzkritik/mangos-classic`) | **GPL-2.0-or-later** | CMaNGOS Classic with this realm's commits |
| `playerbots/` (submodule, `nzkritik/playerbots`) | As upstream CMaNGOS PlayerBots (no licence declared upstream) | Upstream PlayerBots with this realm's commits. Files written from scratch for this realm, such as `playerbot/PlayerbotRecruit.cpp`, carry an MIT header |
| `world-db/` (submodule, `cmangos/classic-db`) | **GPL-3.0** | Used unchanged |

**Built server binaries** are the CMaNGOS core, so they are distributed under
the GPL with the exact source: each release tag pins the submodules it was
built from. MIT code may be combined into a GPL program, so the MIT parts stay
MIT on their own and are covered by the GPL as part of the binary.

**Not included, ever:** the World of Warcraft client and anything extracted
or built from it (`*.MPQ` including this realm's `patch-3.MPQ`, `dbc`, `maps`,
`vmaps`, `mmaps`, `Cameras`, Warden modules). Those belong to Blizzard
Entertainment; every user extracts their own from their own client.

This project is not affiliated with or endorsed by Blizzard Entertainment.
World of Warcraft is a trademark of Blizzard Entertainment, Inc.
