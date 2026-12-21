# Playerbots Guide

How to control the bots on the **CMaNGOS Classic** realm — whisper and party
chat, the `.bot` and `.rndbot` commands, the Mangosbot addon, and the settings
in `aiplayerbot.conf`. Checked against this build's source (`8ec338a17`) and
the live config, 13 September 2026. Sections 6 and 7 — recruiting bots, and
the PCP and FillRaidBots addons — added 4 October 2026.

---

## 1. Whisper and party chat

The main way. Whisper a bot (`/w Botname follow`), or type in party or raid chat
and every bot in the group acts on it. Bots reply by whisper. The vocabulary is
the 137-entry trigger table in
`strategy/triggers/ChatTriggerContext.h`.

| Kind | Commands |
| --- | --- |
| Movement | `follow` `stay` `guard` `wander` `flee` `runaway` `summon` `home` `formation <type>` `stance <type>` `range <n>` `position` |
| Combat | `attack` `pull` `tank attack` `grind` `rti <icon>` `react` `max dps` |
| Strategies | `co +dps` / `co -dps` (combat) · `nc +rpg` (out of combat) · `de` (when dead) |
| Info | `stats` `quests` `rep` `talents` `spells` `items` / `inventory` `who` `where` `los` |
| Items | `equip` / `e` `use` / `u` `give` `loot` `add all loot` `roll` `s` (sell) `b` (buy) `repair` `trainer` `bank` `gbank` `mail` `ah` `craft` `outfit` |
| Group | `invite` `join` `leave` `leader` `lfg` `revive` `release` `taxi` `teleport` |
| Guild | `guild invite` / `join` / `promote` / `demote` / `remove` / `leave` / `leader` |

### Special forms

Handled before the trigger table (`PlayerbotAI.cpp`, from line 1448):

| Form | Does |
| --- | --- |
| `do <action>` / `d <action>` | Runs one action immediately |
| `queue <cmd>` | Staggers the command across the group (party chat only) |
| `wait <sec>` | Pauses the bot |
| `reset` | Resets the bot |
| `logout` / `logout cancel` | Logs the bot out, or stops it |
| `debug <cmd>` | Turns on debug output |

Chain several commands in one message with the separator `\\`.

### Filters

Start a party or raid message with `@` to address only some bots, e.g.
`@heal follow`:

| Filter by | Examples |
| --- | --- |
| Role | `@tank` `@heal` `@dps` `@melee` `@ranged` |
| Class | `@warrior` `@priest` `@mage` … |
| Raid icon | `@skull` `@star` `@circle` … |
| Other | `@group=2` `@guild` `@quest=<id>` `@dead=` `@random=` `@leader` |

### Which bots obey you

From `PlayerbotSecurity::LevelFor`:

| Situation | Bot will |
| --- | --- |
| Your account is GM level 2+, or the bot is one of your own characters | Do everything |
| The bot is in your group | Do everything |
| The bot is the opposite faction | Do nothing |
| The bot is more than 30 levels above you (`LevelCheck`) | Only chat — unless you share a guild |
| The bot is queued for a battleground or LFG | Only chat — unless you share a guild |
| A random bot you aren't grouped with | Only accept an invite — invite it first |

`CommandPrefix` is empty, so bots read every whisper and party message as a
possible command.

---

## 2. `.bot` — your own bots

Any player. `.bot <cmd> <name>`; leave the name out to use your current target.
Instead of a name you can use `*` for your whole group, `guild` for your guild,
a comma-separated list, or `!` for every bot (administrators, GM level 3, only).

| Scope | Commands |
| --- | --- |
| Per bot | `add` / `login` · `remove` / `logout` / `rm` · `delete` · `gear` / `equip` · `train` / `learn` · `levelup` / `level` · `init` · `enchants` · `ammo` · `pet` · `food` / `drink` · `potions` / `pots` · `consumes` · `regs` / `reagents` · `prepare` / `prep` · `random` · `always` · `c` / `w` / `cmd` / `do` · `record` / `read` / `clear` · `debug` |
| General | `list` · `help` · `create` · `group` · `recruit` · `release` · `self` · `spoof` · `p` / `g` / `r` / `rl` · `reload` · `tweak` |

- `.bot add <altname>` logs your own alts in as bots; your alts always obey you.
- `.bot create` and `.bot group` put new bots on hidden `BOTALT<account id>`
  accounts, never your own, so your character slots stay free (a change in
  this realm's PlayerBots branch).
- `recruit` and `release` are covered in section 6.
- `prepare` gives a bot everything for its level — food, potions, reagents, ammo.
- `p` / `g` / `r` / `rl` speak as a bot in party, guild, raid or raid-leader chat.
- `.bot self` turns your current character into a bot. GM-only by default
  (`SelfBotLevel`). The config warns a self-botted character may sell your epic
  mount.

Registered in `PlayerbotMgr.cpp` on `m_holderHandlers` (general) and
`m_botCommandHandlers` (per bot).

---

## 3. `.rndbot` — the random bots

GM level 2 or higher. Also works in the admin GUI's world console, without the
dot. Dispatch: `RandomPlayerbotMgr::HandlePlayerbotConsoleCommand`
(`RandomPlayerbotMgr.cpp:3388`).

| Scope | Commands |
| --- | --- |
| Server-wide | `stats` · `update` · `reset` · `diff` · `pid` · `clean map` · `login debug` · `help` |
| Per bot | `init` · `upgrade` (gear and spells) · `refresh` · `teleport` · `rpg` · `grind` · `revive` · `change_strategy` · `remove` |

GM powers for an account, from the world console:
`account set gmlevel <name> 3`.

---

## 4. Mangosbot addon

The Mangosbot addon (by ike3) goes in the client's `Interface/AddOns/Mangosbot`;
it isn't part of this repository (see [client/addons](../client/addons/README.md)). Type `/bot` for the **Bot Roster**
window, with Login buttons for your bots. Target a bot to open **Bot Controls**,
which has buttons for most of the chat commands above.

---

## 5. Settings

`server/etc/aiplayerbot.conf` (this realm's values are in
`config/aiplayerbot.overrides`) — takes effect after a server restart.

| Setting | Now | Meaning |
| --- | --- | --- |
| `MinRandomBots` / `MaxRandomBots` | 800 / 800 | How many random bots are online |
| `RandomBotAccountCount` | 200 | Accounts the random bots live on |
| `RandomBotMinLevel` / `MaxLevel` | 1 / 60 | Level range of random bots |
| `RandomBotJoinLfg` / `JoinBG` | 1 / 1 | Random bots queue for dungeons and battlegrounds |
| `RandomBotGuildCount` | 20 | Random guilds created |
| `LevelCheck` | 30 | The level gap in *Which bots obey you* |
| `GearScoreCheck` | 0 | Bots don't refuse you over gear |
| `AllowGuildBots` | 1 | You can control guildmates' alt bots |
| `AutoEquipUpgradeLoot` | 1 | Bots equip upgrades they loot |
| `AutoLearnTrainerSpells` | 0 | Bots don't auto-learn from trainers |
| `CommandPrefix` | (empty) | Set it, e.g. `!`, to have bots react only to messages starting with it |
| `CommandSeparator` | `\\` (default) | Chains commands in one message |
| `NonCombatStrategies` | `+return,+delayed roll` (default) | Out-of-combat setup of your alts and of followers (section 6) |
| `CombatStrategies` | (empty, default) | Combat setup of your alts and followers; unlike the random-bot setup it keeps `threat` |
| `RandomBotTimedLogout` | 1 (default) | Needed for `.bot release` to keep a released bot logged out |
| `NonGmFreeSummon` | 1 (default 0) | Lets non-GM players summon bots — including recruits — from anywhere, not only at a meeting stone |
| `SelfBotLevel` | GM only (default) | Who can use `.bot self` |
| `BotCheats` | `taxi,item,breath` (default) | What random bots may cheat on |

---

## 6. Recruiting bots — `.bot recruit` / `.bot release`

Local additions on the PlayerBots `custom` branch, not upstream
(`src/modules/PlayerBots/playerbot/PlayerbotRecruit.cpp`). Any player can use
them; summoning a recruit to you needs a GM account (yours is) or
`NonGmFreeSummon`.

| Command | Does |
| --- | --- |
| `.bot recruit role=tank\|heal\|dps\|melee\|ranged [class=<class>] [count=<n>]` | Bots of a role (and class) into your group, summoned to you |
| `.bot recruit like=<player>` · `.bot recruit like` (target) | A bot with that player's class and role; `count=` works too |
| `.bot release <name>[,<name>…]` · `.bot release all` · `.bot release` (target) | Out of your group at once |

**Where a recruit comes from**, in order:

1. **Free online pool bots** — your faction, within 2 levels of you, not
   grouped, alive, out of combat, not in a battleground or flying. Nearest
   level first, then bots on your map.
2. **Offline pool bots** — characters of a class that may fit are logged in
   (twice the shortfall, at most 10). Those whose talents fit the role join;
   the rest stay online as ordinary pool bots.
3. **Temporary bots** — whatever is still missing after 30 seconds is made
   new: your level, talents for the role, the best gear for the level.

Roles are read from talents and stance. A full party turns into a raid, up
to 40.

**Release.** Pool bots leave and log out at once (they stay in the pool's
rotation and may come back later). Temporary bots are deleted. Your own alts
are not released — use `.bot remove`.

**Temporary bots** live on hidden `BOTALT<account id>` accounts (9 per
account, up to 99 accounts), never on yours. They are deleted on release,
and by a sweep every 30 seconds once you are offline or they have been out
of your group for 2 minutes — which covers logging out, crashes and
restarts. They don't carry over between sessions; for a fixed roster use
`.bot create` alts, which also go on the `BOTALT` accounts.

**Follower mode.** Any random or temporary bot in your group follows you
and waits for orders: no grinding, quest travel, shopping, fishing,
gathering, duels or queueing. It still loots, joins in your quests (shares,
hand-ins), fights what the group fights, and manages threat. Out of combat
it uses `NonCombatStrategies`, shared with your alts. Leaving the group
restores random-bot behaviour.

Known limit: a temporary *ranged* shaman or *melee* druid gets general dps
talents and may come out as the other spec.

---

## 7. PCP and FillRaidBots addons

PCP is in this repository, in [client/addons/PCP](../client/addons/PCP/README.md);
FillRaidBots isn't published yet (see [client/addons](../client/addons/README.md)).
Each goes in the client's `Interface/AddOns`, then `/reload`. Both were written
for VMaNGOS `.partybot`, which this core doesn't have, and are ported to the
commands above.

**PCP 1.7.0** — `/pcp` or the minimap button. Every button is described in its [README](../client/addons/PCP/README.md).

| Button | Sends |
| --- | --- |
| Add Tank / Healer / DPS | `.bot recruit role=…` |
| Add PartyBot (class + role) | `.bot recruit class=… role=…` (gender ignored) |
| Remove | `.bot release <target>` |
| Summon | `summon` whispered to the targeted group bot; otherwise `summon` in party or raid chat (every bot). A bot that may not enter your dungeon whispers why |
| Come / Move / Stay, all or by role | `follow` / `follow` / `stay` in party or raid chat, with `@tank` `@heal` `@melee` `@ranged` |
| Start / Stop | `co -passive` + `attack` / `co +passive` + `follow` |
| Pause / Unpause (target), Pause All / Unpause All | `co +passive` + `stay` / `co -passive` + `follow` |
| Pull · AoE | `@tank pull` · `co ~aoe` |
| Spread / Distance (on, off) | `formation circle` / `far`, back to `near` |
| CC Mark / Focus Mark + icon, Clear | `rti cc <icon>` / `rti <icon>`; clear restores `none` / `skull` |

**FillRaidBots 1.2.0.** *Fill Raid* sends one `.bot recruit class= role=
count=` per class and role. Presets are swapped to your faction (Horde:
paladins become shamans, or warriors for tanks; Alliance: shamans become
paladins, or mages for ranged) and trimmed to fit 40. The kick-all button
sends `.bot release all`.

---

*Checked against `mangos-classic` `8ec338a17` and the live `aiplayerbot.conf`,
13 September 2026; sections 6–7 against PlayerBots `custom` and the installed
addons, 4 October 2026. An HTML version with the same content sits alongside this
file.*
