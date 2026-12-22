# Client addons

Each goes in the client's `Interface/AddOns`. PCP, RealmDefaults and AltSelfCast are in this repo.

| Addon | What it does | Where from |
| --- | --- | --- |
| **Mangosbot** (by ike3) | Bot roster and bot control buttons for PlayerBots | Not ours. It ships with the SPP Classics repack ([celguar/spp-classics-cmangos](https://github.com/celguar/spp-classics-cmangos)) |
| **PCP** — PartyBot Control Panel | Add, order, summon and remove bots from a panel | **In [`PCP/`](PCP/README.md).** Originally by Leontiesh, edited by Solo (SoloCraft) and pumpan for VMaNGOS; this realm's port to `.bot recruit` / `.bot release`. The original declares no licence (see [LICENSING.md](../../LICENSING.md)) |
| **RealmDefaults** | Turns on Instant Quest Text and Always Show ActionBars the first time each account logs in, then leaves them alone | **In [`RealmDefaults/`](RealmDefaults/RealmDefaults.lua).** Written for this realm (MIT) |
| **AltSelfCast** | Alt-click an action button to cast on yourself without changing target | **In [`AltSelfCast/`](AltSelfCast/AltSelfCast.lua).** Written for this realm (MIT) |
| **FillRaidBots** | Fill a raid from per-class counts or per-boss presets | Originally written for VMaNGOS. Port **not published yet**: the original declares no licence |

The ports need the `.bot recruit` and `.bot release` commands from this
realm's PlayerBots branch. The [playerbots guide](../../docs/playerbots-guide.md)
describes what each button sends.
