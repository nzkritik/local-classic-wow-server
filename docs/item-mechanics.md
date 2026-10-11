# Item Mechanics Worth Stealing

**16 September 2026** — a survey of every item spell, proc trigger and set bonus
on this realm, and the twenty most interesting mechanics in it. Picked for the
*kind* of thing they do rather than raw numbers: these are the building blocks
the 1.12 data actually supports, and the templates to copy when writing custom
items into `sql/`.

| | |
| --- | --- |
| Items carrying at least one spell | 6,404 |
| On-equip spell slots | 3,606 |
| On-use spell slots | 3,594 |
| Chance-on-hit slots | 235 |
| Item sets | 172 |
| Set bonus rows | 471 |

---

## How this was read

Stock items only — everything below excludes the `entry >= 300000` copies that
`010_item_copies.sql` creates.

- **Item spells** — `classicmangos.item_template`, columns `spellid_1..5`,
  `spelltrigger_1..5`, `spellppmRate_*`, `spellcooldown_*`, normalised into one
  row per item/slot. Trigger values: `0` on use, `1` on equip, `2` chance on hit.
- **Spell detail** — `classicmangos.spell_template`. Aura numbers below are
  `SPELL_AURA_*` from `src/game/Spells/SpellAuraDefines.h`; effect numbers are
  `SPELL_EFFECT_*`.
- **Proc rates** — `classicmangos.spell_proc_event` carries the real `ppmRate`,
  `procEx` and `Cooldown` for anything the core gates by hand; the item's own
  `spellppmRate` is the fallback.
- **Set bonuses** — *not* in the database. They live in the client's
  `server/bin/dbc/ItemSet.dbc`: 172 records of 45 fields, id + 8 locale name
  strings + 17 item ids + 8 spell ids + 8 piece thresholds + required skill.
  `item_template.itemset` points at the id.

---

## Stacking and ramping auras

### 1. Zandalarian Hero Charm — item 19950, spell 24658 → 24659

12 stacks of +17 spell damage / +34 healing, so 204 / 408 at full. The stack
aura carries `ProcFlags 87376`, which means **one stack is consumed per cast** —
an inverse ramp that bleeds out as you use it. Core-handled in two places:
`SpellAuras.cpp:1493` and `UnitAuraProcHandler.cpp:854`.

### 2. Talisman of Ascendance — item 22678, spell 28200 → 28204

The mirror image: 5 stacks of +40 damage / +75 healing that ramp **up** as you
cast, on a 60 s cooldown. Has its own `case 28200` at `SpellAuras.cpp:3075`.

Together these two are the cleanest pair in the data for showing that a stack
counter can be driven in either direction off the same proc plumbing.

### 3. Badge of the Swarmguard — item 21670, spell 26480 → 26481

**15 ppm** in `spell_proc_event`, building 6 stacks of 200 armour penetration
inside a 30 s window. That is the highest proc rate of any *item* in the
database — only the paladin Seal of Light and Seal of Wisdom (20 ppm) beat it,
and those are class spells. Worth noting for feel as much as for numbers: at
15 ppm the proc reads as continuous rather than lucky.

### 4. Bonereaver's Edge — item 17076, spell 21153

3 stacks of −700 target armour at 2 ppm. Stacks on the *target*, not the wearer,
so the whole raid benefits — a different design axis from every self-buff above.

### 5. Zandalarian Hero Badge — item 19948, spell 24574 → 24590 → 24575

A two-hop trigger chain: a proc that procs a proc. The result is 10 stacks of
+200 armour / +3 defence that decay as you are hit. Included for the chaining
pattern rather than the numbers.

---

## Extra attacks and guaranteed windows

### 6. Hand of Justice — item 11815, spell 15600 → 15601

`SPELL_EFFECT_EXTRA_ATTACKS` (effect 19), the only effect in the game that
grants a free swing. `spell_proc_event` gives it 0.6 ppm with a 2000 ms internal
cooldown.

**Effect 19 appears on exactly four items on this realm** — Hand of Justice,
Ironfoe (11684, spell 15494, *two* extra attacks), Flurry Axe (871, spell 18797,
1.8 ppm) and Thrash Blade (17705, spell 21919).

### 7. Felstriker — item 12590, spell 16551

Aura 52 `MOD_CRIT_PERCENT` +100% *and* aura 54 `MOD_HIT_CHANCE` +100% for 3
seconds. Not a stat boost — a guaranteed-outcome window. Nothing else in the
data does this.

### 8. Darkmoon Card: Blue Dragon — item 19288, spell 23688 → 23684

Aura 134 `MOD_MANA_REGEN_INTERRUPT` at 100% for 15 s: full mana regeneration
*while casting*. 2% chance on spell cast, no internal cooldown.

### 9. Netherwind Regalia 8-piece (set 210) — spell 22007 → 22008

A 10% chance on spell cast (`ProcFlags 65536`) to make the *next* cast instant:
aura 107 `ADD_FLAT_MODIFIER` at −10000 ms cast time, paired with aura 112
`OVERRIDE_CLASS_SCRIPTS` (misc 4081) to consume it. Neither spell carries
`ProcCharges` or a stack count — the "one free cast" is done entirely with a
short-duration modifier. The reusable shape for any "your next cast is free"
effect.

---

## Target debuffs with raid-wide value

### 10. Thunderfury — item 19019, spell 21992

The most elaborate proc in the game. `EffectChainTarget1 = 5`, so 300 nature
damage and −25 nature resistance jump to five targets, and Effect3 triggers
`27648` (−20% melee haste) on each one.

Four items in total carry a chain-target proc, but the other three — Masterwork
Stormhammer (12794), Thunderstrike (17223) and the deprecated Thunderfury —
chain plain Chain Lightning damage to three targets. **Thunderfury is the only
one that chains a debuff**, and the only one that reaches five.

### 11. Nightfall — item 19169, spell 23605

Aura 87 `MOD_DAMAGE_PERCENT_TAKEN` +15% to spell damage, at 1.375 ppm. A melee
weapon whose entire value is other people's caster DPS.

### 12. Dragonstalker Armor 8-piece (set 215) — spell 23578 → 23577

Aura 127 `RANGED_ATTACK_POWER_ATTACKER_BONUS` +450 applied to the target: every
hunter attacking it gains the attack power, not just the wearer.

### 13. Staff of the Qiraji Prophets — item 21128, spell 25767 → 25768

−50 target resistance to every school on spell hit. Aura 123
`MOD_TARGET_RESISTANCE` with `EffectMiscValue 126` (the all-school mask) is the
cleanest spell-penetration-debuff template in the data.

---

## Reactive and defensive

### 14. Force Reactive Disk — item 18168, spells 22618 and 22620

Two separate procs on one item, both `procEx 64` (on *taking* damage) with a
1000 ms internal cooldown. `22618` fires at 50% for 25 damage returned; `22620`
fires at 100% and triggers `22619`, which is `SPELL_EFFECT_DURABILITY_DAMAGE`
(effect 111) with `EffectMiscValue 16` — the shield slot.

So the item pays for its own proc by wearing itself out. **It is the only item
in the database that deals durability damage at all**, and the only one whose
effect carries a running repair cost. A genuinely different lever from a
cooldown or a charge count.

### 15. Aegis of Preservation — item 19345, spell 23780 → 23781

Explicitly special-cased in the core at `UnitAuraProcHandler.cpp:1280` — a heal
fired off the damage-taken proc flags rather than through the generic path.

### 16. Dreadnaught's Battlegear 8-piece (set 523) — spell 28845 → 28846

Named "Cheat Death". `ProcFlags 664232` is a wide damage-taken mask, and the
result is aura 115 `MOD_HEALING` +160 — incoming healing amplified exactly when
you are about to die.

---

## Cooldown collapse

### 17. Redemption Armor 4-piece (set 528) — spell 28774

Lay on Hands cooldown **−720000 ms, twelve minutes**. This is the single largest
modifier value in any set bonus in `ItemSet.dbc`.

Runners-up worth knowing, all the same aura 107 `ADD_FLAT_MODIFIER` shape:

| Set | Bonus | Spell | Effect |
| --- | --- | --- | --- |
| Genesis Raiment | 5 pc | 26106 | Rebirth −10 minutes |
| Striker's Garb | 5 pc | 26174 | Rapid Fire −2 minutes |
| Deathdealer's Embrace | 3 pc | 26112 | Evasion −1 minute |
| Field Marshal's Regalia | 3 pc | 23025 | Blink −1.5 seconds |

---

## Scripted and utility

### 18. Atiesh, Greatstaff of the Guardian — items 22589 / 22630 / 22631 / 22632

`SPELL_EFFECT_APPLY_AREA_AURA_PARTY` (effect 35), so the *party* gets the
benefit: +11 mp5 (28145) or +2% spell crit (28142) depending on the variant.

Five equippable items carry a party area aura at all — the four Atiesh variants
and Headmaster's Charge (13937). The other 22 items with effect 35 are consumables,
librams and warlock grimoires.

### 19. Corrupted Ashbringer — item 22691, spells 28414 and 29155

Hard-scripted at `SpellEffects.cpp:1249` (Scarlet Crusade NPCs react to the
wielder), stacked with a 185 drain-life proc. This is the precedent to follow
for anything that needs real core scripting rather than DBC data.

### 20. Shard of the Fallen Star — item 21891, spell 26789

Also core-scripted, at `SpellEffects.cpp:252` — 400 direct damage from a trinket
with no attack or class requirement at all.

---

## Two things this survey turned up

### The +25% scaling missed every one of these

`075_equip_spells.sql` scaled 293 spells, but it only walked `spelltrigger = 1`
(on equip). Checking all 46 spell ids named above against
`custom_spell_scale_backup`, **exactly three were touched** — and all three are
Atiesh's on-equip auras:

| Spell | Name | Stock | Now |
| --- | --- | --- | --- |
| 28141 | Increase Spell Dam 150 | 150 | 188 |
| 28152 | Increase Healing 300 | 300 | 375 |
| 28154 | Attack Power - Feral (+420) | 420 | 525 |

Every proc and every on-use trinket effect is still at stock value. The
practical consequence: procs have quietly fallen 25% behind the stat sticks on
the same items. Whether that matters is a design call — a proc that was already
the strong part of an item may be better left alone — but it was not a decision,
it was a side effect of the trigger filter.

### The unused mechanic space

Three of the most distinctive mechanics are barely used by the stock data:

| Mechanic | Effect / aura | Items using it |
| --- | --- | --- |
| Extra attacks | effect 19 | 4 |
| Chain-target proc | `EffectChainTarget1 > 1` | 4 (only 1 chains a debuff) |
| Party area aura | effect 35 | 5 equippable |
| Durability damage | effect 111 | 1 |

If custom items are on the cards, these four have the most room left in them,
and all four work through stock core paths — no patch required. Durability
damage in particular is an untouched lever: a cost that scales with how hard
the item is being used, which nothing else in the data expresses.

---

Related: [todo.md](todo.md) item 3 (item stat scaling) and the reserved id ranges
in `sql/README.md`. New non-copy items belong in 400000–400999, the
range opened for the Heart of the Realm trinket (400001).
