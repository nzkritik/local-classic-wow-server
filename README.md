# PCP — PartyBot Control Panel, CMaNGOS port

A WoW 1.12.1 addon: a panel for adding, ordering and removing bots. Originally
by Leontiesh, edited by Solo (SoloCraft) and pumpan for the VMaNGOS
`.partybot` command. This fork drives **CMaNGOS Classic playerbots** instead.

Open it with `/pcp`, the minimap button, or a key binding.

## Requirements

The local PlayerBots `custom` branch (`src/modules/PlayerBots`), which adds
`.bot recruit` and `.bot release`. The order buttons work on stock playerbots;
the add, clone and remove buttons need those two commands.

## What the buttons send

| Button | Sends |
| --- | --- |
| Add Tank / Healer / DPS | `.bot recruit role=…` |
| Add PartyBot (class + role) | `.bot recruit class=… role=…` (gender ignored) |
| Clone | `.bot recruit like=<target>` |
| Remove | `.bot release <target>` |
| Come / Move / Stay, all or by role | `follow` / `follow` / `stay` in party or raid chat, with `@tank` `@heal` `@melee` `@ranged` |
| Start / Stop | `co -passive` + `attack` / `co +passive` + `follow` |
| Pause / Unpause (target), Pause All / Unpause All | `co +passive` + `stay` / `co -passive` + `follow` |
| Pull · AoE | `@tank pull` · `co ~aoe` |
| Spread / Distance (on, off) | `formation circle` / `formation far`, back to `formation near` |
| CC Mark / Focus Mark + icon, Clear | `rti cc <icon>` / `rti <icon>`; clear restores `none` / `skull` |
| Object (use) | not mapped |

Orders go to raid chat in a raid, otherwise party chat. Two-part orders are
sent as two messages, because a role filter only applies to the first
command of a chained one. Bots whisper a reply to each order.

## Install

Copy everything except `.git` over `Interface/AddOns/PCP`, then `/reload`:

    rsync -a --delete --exclude .git ./ <client>/Interface/AddOns/PCP/

Lua 5.0 (vanilla): `table.getn`, `this`, no `#`. `luac5.1 -p PCP.lua` is a
reasonable syntax check.

## History

`eb78869` is 1.4.0 exactly as installed. 1.5.0 re-pointed the orders,
1.6.0 the add, clone and remove buttons.
