# PCP — PartyBot Control Panel (Local Classic WoW port)

A WoW 1.12.1 addon: one panel to add bots to your group, give them orders,
summon them and remove them again. It is made for the
[Local Classic WoW](../../../README.md) realm: CMaNGOS Classic with
PlayerBots, plus this realm's own `.bot recruit` and `.bot release` commands.

PCP was written by **Leontiesh**, edited by **Solo** for SoloCraft.org and
re-edited by **pumpan**, all for the VMaNGOS `.partybot` command, which
CMaNGOS doesn't have. This port keeps their panel and points every button at
CMaNGOS playerbot commands instead. See [Credits and licence](#credits-and-licence).

## Requirements

- A 1.12.1 (build 5875) client.
- This realm's PlayerBots branch (`playerbots/` in the realm repo). The order
  buttons work with stock PlayerBots too, but **Add PartyBot**, the
  **Tank / Healer / DPS** add buttons and **Remove** need `.bot recruit` and
  `.bot release`, which only this branch has.
- For **Summon** to tell you why a bot can't come, the branch's commit that adds
  those messages. Without it a refused summon is silent.

## Install

Copy this folder to the client's `Interface/AddOns/PCP` (the folder must be
named `PCP`), then log in or type `/reload`. From the realm repo:

    rsync -a --delete client/addons/PCP/ <client>/Interface/AddOns/PCP/

On Windows, copy the folder by hand. Check that PCP is ticked under
**AddOns** on the character-select screen.

## Opening the panel

- **Minimap button:** left-click opens or closes the panel; hold the right
  button to drag the icon somewhere else.
- **`/pcp`** in chat.
- **Key binding:** Key Bindings → *PartybotCP*.

Drag the panel by its background to move it. The game remembers where you
left the icon and the panel, per character.

## The buttons

Orders go to raid chat in a raid, otherwise party chat, so every bot in the
group hears them. Buttons that act on one bot need that bot targeted and in
your group. Bots whisper a reply to most orders.

### Adding and removing bots

| Button | Sends | Notes |
| --- | --- | --- |
| **Add PartyBot**, with the class and role pickers (`+` / `−`) | `.bot recruit class=<class> role=<role>` | The class picker skips the class your faction can't have (shaman or paladin). Gender can't be chosen for a recruit |
| **Tank / Healer / DPS** (*Add PartyBot by role*) | `.bot recruit role=tank` / `healer` / `dps` | Any class that can fill the role |
| **Remove** | `.bot release <target>` | A pool bot logs out at once; a temporary bot is deleted |

`.bot recruit` takes a free bot from the random-bot pool near your level, or,
when none fits, makes a temporary one at your level with the best gear for it.

### Orders

| Button | Sends |
| --- | --- |
| **Come** / **Move** | `follow` |
| **Stay** | `stay` |
| **Start** | `co -passive`, then `attack` |
| **Stop** | `co +passive`, then `follow` |
| **Pause** / **Unpause** (targeted bot) | whispered: `co +passive` + `stay` / `co -passive` + `follow` |
| **Pause All** / **Unpause** (whole group) | `co +passive` + `stay` / `co -passive` + `follow` |
| **AoE** | `co ~aoe` (switches area attacks on or off) |
| **Pull** | `@tank pull` |
| **Object** | Nothing yet: prints that it has no playerbot equivalent |
| **Stay All** / **Move All** | `stay` / `follow` |
| **Spread** / **Spread Stop** | `formation circle` / `formation near` |
| **Distance** / **Distance Off** | `formation far` / `formation near` |
| **Come**, **Move** and **Stay** rows: **Tank · Heal · Melee · Range** | The same order for one role only, with `@tank`, `@heal`, `@melee` or `@ranged` in front |

Two-part orders go out as two messages, because a role filter only applies to
the first command of a chained one.

### Summon

**Summon** brings bots to where you stand:

- **A bot in your group targeted:** whispers that bot `summon`, so only it comes.
- **Anything else** (no target, a mob, yourself, a player outside the
  group): `summon` in party or raid chat, so every bot in the group comes.
- **Not in a group:** prints a reminder instead.

Dead bots are revived on arrival if the spot is safe. Summoning works from
anywhere on a GM account, or on every account with
`AiPlayerbot.NonGmFreeSummon = 1` (this realm's setting). Otherwise a
meeting stone or an innkeeper has to be near you or the bot.

A bot still can't be summoned into a dungeon it isn't allowed to enter, and
whispers you why. The reasons are: the instance is full (this realm raises
every dungeon's cap by 5 and the 20-man raids' to 25), a boss fight is in
progress, the bot's level is too low, it is saved to a different copy of the
dungeon, or it has entered too many instances this hour. It also tells you
when combat started before it could accept the summon.

### Raid marks

The *Mark Configurator*'s `+` / `−` switch between two modes, and the icon
buttons set a mark in the chosen mode:

| Mode | An icon button sends | Its **Clear** sends |
| --- | --- | --- |
| **Focus Mark** | `rti <icon>`: the icon bots attack first | `rti skull` (the bot default) |
| **CC Mark** | `rti cc <icon>`: the icon bots crowd-control | `rti cc none` (the bot default) |

The lower **Clear** resets both. Clicking the mode button itself asks the bots
for their current marks (`rti ?`).

## Files

| File | What it is |
| --- | --- |
| `PCP.toc` | Addon header: 1.12 interface, saved variables |
| `PCP.xml` | The panel layout and its buttons |
| `PCP.lua` | Minimap button, button actions and the chat commands they send |
| `Bindings.xml` | The show/hide key binding |
| `img/SoloCraft.tga` | Minimap icon, from the original |

The code is Lua 5.0, as in the 1.12 client: `table.getn` instead of `#`, and
`this` in frame scripts. `luac5.1 -p PCP.lua` is a reasonable syntax check.

## Troubleshooting

- **No minimap button or panel, but PCP is ticked:** they are probably
  off-screen. That happens after a resolution change, for example when the
  client falls back from 16:9 to 800×600. Pick a resolution with your screen's
  shape, or bring the button back with
  `/script PCPButtonFrame:ClearAllPoints() PCPButtonFrame:SetPoint("TOP", Minimap, "TOP", 0, 0)`.
- **The add buttons do nothing:** the server doesn't have `.bot recruit`; see
  Requirements.
- **A bot ignores Summon:** read its whisper. No whisper at all means the
  server's PlayerBots doesn't have the summon messages.

## History

| Version | Change |
| --- | --- |
| 1.4.0 | The original as installed (Leontiesh / Solo / pumpan), for VMaNGOS `.partybot` |
| 1.5.0 | Orders re-pointed at CMaNGOS playerbot chat commands |
| 1.6.0 | Adding and removing through `.bot recruit` / `.bot release` |
| 1.7.0 | **Summon** button; this README rewritten |

Some of the original's code is still in the files but has no button, and sends
nothing useful on this core: a clone function, the VMaNGOS `.partybot` and
`.battlebot` command strings, and the race, gender and battleground pickers.

## Credits and licence

The panel layout and most of the code come from the original PCP by
Leontiesh, Solo (SoloCraft.org) and pumpan. The original was published without
a licence, so this folder is covered by the same terms as the original, as
[LICENSING.md](../../../LICENSING.md) explains. If you are one of the original
authors and want the port changed or removed, please open an issue on the
realm repo.
