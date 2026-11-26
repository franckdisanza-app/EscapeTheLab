# Escape the Lab: Game Design Document (Demo)

> **Status:** v1.0, approved 2026-11-26. To change a design later, edit this doc *before* running the prompt that builds it.
> All numbers are first-pass tuning values. They live in data files (TECH_DESIGN §5), not in code, so changing them is cheap.

---

## 1. Overview

**Pitch.** A cartoonish third-person PvE horde-survival shooter. You play bizarre experimental creatures escaping a scientific laboratory, fighting off scientists, robots, security systems and failed experiments. Each map has 10 waves followed by a boss. When you die you keep the money you earned and spend it on permanent upgrades, so every run makes you stronger.

| | |
|---|---|
| Platform | PC (Windows), keyboard and mouse |
| Players | Solo, or 2-player online co-op (one player hosts and invites a friend through Steam) |
| Camera | Over-the-shoulder third person |
| Engine | Godot 4 (see TECH_DESIGN §1) |
| Goal | A fun, polished demo: 1 character, 1 map, 10 waves, 1 boss, a small upgrade tree |

**Pillars**
1. **Fast, punchy shooting.** Every shot, hit and kill has feedback. Moving is always better than standing still.
2. **Ridiculous moments.** Funny enemies, hazards that hurt everyone, an incompetent lab staff and a PA announcer who is slowly losing it.
3. **Always one more run.** Every run pays out, and upgrades are visible and meaningful.
4. **Readable chaos.** With 30 enemies on screen you can still tell what is dangerous (ART_BIBLE §3).

**Tone.** A Saturday-morning cartoon: slapstick, not gross. Enemies "poof" into cartoon smoke and there is no blood. The lab is a corporation that takes itself far too seriously.

**Setting.** *Questionable Sciences Inc.*, slogan "Science without asking why." The demo takes place in Sector 1 of its research facility.

---

## 2. Demo scope

**In the demo**
- 1 playable character: **Test Subject #1** (pistol and 2 abilities)
- 1 map: **Sector 1, Specimen Storage** (10 waves, then the boss)
- 5 enemy types, 2 hazards and 1 boss (**SANI-TRON 3000**)
- 1 permanent upgrade tree (12 nodes), bought with Grant Money between runs
- 6 achievements and 1 locked character slot ("coming soon")
- Solo, and 2-player online co-op (one player hosts, invites through Steam)
- Menus: title, Holding Cell (hub), co-op lobby, pause, results, settings

**Not in the demo** (but the architecture must allow it, see §15)
- More characters, maps 2+, global (account-wide) upgrades, controller support, 3–4 players, joining a run in progress

---

## 3. Core loop and run structure

```
Title ─► Holding Cell (hub) ─┬─ pick character
                             ├─ buy upgrades with Grant Money
                             └─ start run (solo, or co-op lobby)
                                        │
   Map 1:  Wave 1 ► break ► Wave 2 ► … ► Wave 10 ► break ► BOSS
                                        │
            run lost (no one standing)  │  boss defeated (victory)
                                        ▼
          Results: waves reached, kills, Grant Money earned (always kept)
                                        │
                                        ▼
                               back to Holding Cell
```

- A run starts at Map 1, Wave 1.
  - **Full game:** beating a map's boss leads straight on to the next map in the same run. The maps tell the escape story, moving outward: inside the lab, then just outside it, and so on.
  - **Demo:** beating the boss ends the run as a **victory**.
- A wave ends when all of its enemies are dead. Then a **10-second break** (intermission) starts: players heal (§10), a countdown shows on the HUD, and the next wave begins.
- Upgrades can only be bought **between runs**, in the Holding Cell. There are no upgrade choices during a run.

---

## 4. Controls (keyboard and mouse)

| Action | Input |
|---|---|
| Move | W A S D |
| Look / aim | Mouse |
| Fire (hold for auto-fire) | Left mouse button |
| Aim: zoom in, tighter spread, slower movement | Right mouse button (hold) |
| Reload / Cocky Reload | R |
| Dodge roll | Shift |
| Jump | Space |
| Ability 1: Brine Bomb | Q (hold to preview the landing spot, release to throw) |
| Ability 2: Big Dill Energy | E |
| Interact / revive (hold) | F |
| Swap camera shoulder | V |
| Pause | Esc |
| Debug menu (development builds only) | F1 |

---

## 5. Test Subject #1

### 5.1 Concept and personality
The lab's very first test subject: a dill pickle that an experiment gave skinny human arms and legs. He sat in Jar #1 for years, watching the scientists fail, and now he's out. He is **cocky**. He's convinced he's the main character, so he shows off, taunts and spins his pistol.

**Gameplay identity:** a mid-range gunslinger who is rewarded for rhythm (Cocky Reload) and swagger (Big Dill Energy).

### 5.2 Base stats and movement
| Stat | Value |
|---|---|
| Max HP | 100 |
| Move speed | 6.0 m/s |
| Move speed while aiming | 4.0 m/s |
| Acceleration | full speed in 0.1 s, full stop in 0.08 s |
| Jump height | 1.2 m |
| Air control | 60% |
| Dodge roll | 5 m in 0.35 s; invulnerable for the first 0.25 s; 1.0 s cooldown; usable while reloading |
| Facing | always faces the camera's direction (strafing movement) |

### 5.3 The Brine Blaster (pistol)
| Stat | Value |
|---|---|
| Damage | 20 per shot |
| Weak-spot multiplier | per enemy, see §6 (usually ×2) |
| Fire rate | 5 shots/s; hold the button to auto-fire |
| Magazine | 12 rounds, unlimited reserve ammo |
| Reload | 1.6 s |
| Range | full damage up to 30 m, then falls off linearly to 60% at 60 m; maximum range 100 m |
| Spread | 0° while aiming. Hip fire 1.5°, +0.4° per shot (maximum 3°), recovers in 0.4 s |
| Type | hitscan (instant hit) with a visible tracer |

**Cocky Reload** (an active reload). When a reload starts, a small bar appears under the crosshair. Its sweet spot covers 45–60% of the bar.
- **Perfect:** press R inside the sweet spot. The reload finishes instantly and *Showoff* gives +25% damage for the whole next magazine. He spins the pistol.
- **Fumble:** press R outside the sweet spot. The total reload time becomes 2.4 s. He juggles the pistol.
- If you don't press anything, it's a normal 1.6 s reload.
- A reload starts automatically when the magazine is empty.
- The glass brine vial on top of the pistol drains as you shoot. This doubles as an in-world ammo display (ART_BIBLE §6.3).

### 5.4 Abilities
**Brine Bomb** (Q, 10 s cooldown)
Throws a jar of pickle brine toward the crosshair in a fixed arc, up to 20 m away. A landing marker shows while you hold Q; the jar is thrown when you release it.
- On impact it deals 40 damage within 3 m.
- It leaves a brine puddle (3 m radius, lasts 4 s) that deals 10 damage/s and slows enemies by 40%.
- It never hurts players.

**Big Dill Energy** (E, 30 s cooldown)
He flips his sunglasses down and shows off for 6 s:
- +50% fire rate
- no ammo used, so no reloads
- takes 30% less damage
- every enemy within 15 m switches its target to him (a taunt)

*Co-op tip:* taunt a Sentrybot so your partner can shoot the battery on its back.

### 5.5 Barks
Cocky one-liners. They appear as subtitles for now; voice can come later.

| Trigger | Example lines |
|---|---|
| Run start | "Finally. Do you know how long I sat in that jar?" |
| Perfect reload (25% chance) | "Too easy." / "Watch and learn." |
| 3+ kills within 2 s | "I'm kind of a big dill." |
| Big Dill Energy | "Main character coming through!" |
| Brine Bomb | "Taste the brine!" |
| Big hit taken | "Hey! Not the face!" |
| Downed | "Little help? I'm marinating here!" |
| Revived | "Never doubted you. Okay, maybe once." |
| Wave cleared | "Next!" / "Is that all you got, lab coats?" |
| Boss appears | "A vacuum? Seriously?" |
| Victory | "Pickle: one. Science: zero." |

---

## 6. Enemies

### 6.1 Roster
| id | Name | Role | HP | Speed (m/s) | Damage | Reward | First wave |
|---|---|---|---|---|---|---|---|
| `lab_intern` | Lab Intern | swarm melee | 40 | 4.5 | 10 | $3 | 1 |
| `senior_scientist` | Senior Scientist | ranged lobber | 70 | 3.0 | 15 (+ puddle) | $6 | 3 |
| `goo_blob` | Goo Blob | splitter | 60 | 5.0 (hops) | 12 | $4 | 4 |
| `goo_blob_mini` | Mini Blob | fast fodder | 20 | 6.0 (hops) | 6 | $1 | — (spawned when a Goo Blob splits) |
| `sentrybot` | Sentrybot | armored tank | 400 | 2.5 | 3 × 8 | $20 | 5 |
| `security_turret` | Security Turret | hazard enemy | 150 | fixed in place | 10 | $10 | 6 |

### 6.2 Behaviors
**Lab Intern.** Runs straight at the nearest standing player in loose packs, arms flailing.
- **Attack:** raises its clipboard (0.5 s windup, flashes), then swats (1.8 m reach).
- **Comedy:** on spawning, 20% of interns run around screaming for 2 s before they engage.
- **Weak spot:** head ×2.

**Senior Scientist.** Keeps 8–20 m away from its target, strafes sideways, and prefers the catwalk.
- **Attack:** holds up an orange flask (0.8 s windup) and lobs it in an arc. A hit deals 15 damage and leaves a small orange goo puddle (2 m, 3 s, 5 damage/s). It attacks at most once every 6 s.
- **Weak spot:** head ×2.

**Goo Blob.** Hops toward its target in bouncy arcs and damages players on contact (12 damage, at most once per second per player).
- **On death:** splits into 2 Mini Blobs that pop out sideways. Mini Blobs don't split.
- **Weak spot:** its big eye ×2.

**Sentrybot.** A slow, heavy security robot carrying a riot shield.
- **Armor:** shots from the front deal only 40% damage. The battery on its back is the weak spot (×3).
- **Attack:** a red laser sight locks onto the target for 1.0 s (the visible telegraph), then it fires a 3-shot hitscan burst: 8 damage per shot, 0.15 s apart. Dodge i-frames avoid the shots.
- **Turning:** slowly, at 90°/s, so flanking it works.

**Security Turret.** A dome mounted on a ceiling mount that is fixed in the map. It is inactive until a wave activates it.
- **Attack:** fires a slow glowing bolt (15 m/s, can be dodged) every 1.5 s at the nearest player in line of sight within 30 m. A red light telegraphs each shot 0.5 s before it fires.
- **Destroyed** (150 HP): goes offline for the current wave and the next one, then reboots.

### 6.3 Hazards
**Laser grids.** Two narrow passages (§9). They are active from wave 8.
- **Cycle:** 3 s on, 3 s off, with a 0.75 s flicker warning before they switch on.
- **Damage:** 25 plus knockback to **players and enemies**. Luring enemies through them is encouraged, and interns walk into them on their own.

---

## 7. Boss: SANI-TRON 3000

The lab's industrial cleaning robot, built to "tidy up escaped specimens." It's a giant floor scrubber with spinning brush arms, a vacuum mouth and an LED face.

| | |
|---|---|
| HP | 3000 (×1.5 in co-op) |
| Body | takes ×0.5 damage (armored) |
| Weak spots | dust bag on its back ×2 (always); intake core inside its mouth ×3 (only while the mouth is open) |
| Entrance | after wave 10's break, the PA starts "Protocol: Deep Clean" and it bursts out of the Janitorial Closet |
| Reward | $250 for each player |

**Phase 1, "Scrub Patrol" (100–60% HP).** Follows the nearest player slowly (3 m/s).
- **Scrub Charge:** revs up for 1.2 s, telegraphed by a floor arrow decal and an engine rev. Then it charges 15 m in a straight line at 14 m/s, dealing 30 damage and knockback. If it hits a wall it is stunned for 2 s with its back exposed.
- **Foam Spray:** sprays a cone of foam. A direct hit deals 10 damage, and the slippery foam puddles last 6 s (players slide around in them).

**Transition at 60%.** Staggers for 2 s, its LED face turns angry, and a PA line plays.

**Phase 2, "Deep Clean" (60–25% HP).** Adds two attacks:
- **Vacuum:** opens its mouth with a 1 s telegraph (the LED face shows a big "O"). For 4 s it pulls players toward it at 4 m/s; players can outrun the pull at 6 m/s, and dodging helps. Touching the intake deals 20 damage and spits the player back out. The intake core is exposed (×3) while the mouth is open.
- **Spit Blobs:** every 12 s it spits out 2 Goo Blobs.

**Phase 3, "Overclocked" (below 25% HP).**
- Moves 1.4× faster.
- The charge telegraph drops to 0.8 s and it chains two charges.
- It leaves a foam trail as it moves, sparks fly, and its face turns red.

**Death.** It overheats and bursts into a fountain of soap bubbles and confetti. The loading dock shutter opens, daylight floods in, and the run is won.

---

## 8. Waves (Map 1)

| Wave | Enemies (solo) | What's new |
|---|---|---|
| 1 | 8 Interns | the basics |
| 2 | 14 Interns | crowds |
| 3 | 10 Interns, 3 Scientists | ranged enemies |
| 4 | 10 Interns, 4 Goo Blobs | splitting |
| 5 | 8 Interns, 3 Scientists, 1 Sentrybot | armor and flanking |
| 6 | 12 Interns, 4 Scientists, 4 Goo Blobs, **2 turrets online** | turrets |
| 7 | 10 Interns, 6 Goo Blobs, 2 Sentrybots | |
| 8 | 16 Interns, 6 Scientists, 1 Sentrybot, **laser grids on** | lasers |
| 9 | 12 Interns, 6 Scientists, 8 Goo Blobs, 2 Sentrybots, **4 turrets** | |
| 10 | "Overtime": 20 Interns, 6 Scientists, 8 Goo Blobs, 3 Sentrybots, **every hazard** | the finale |
| Boss | SANI-TRON 3000 | |

**Rules**
- **Trickle spawning.** Enemies arrive in groups of 2–5 every 1–2 s, up to a cap on how many can be alive at once: **25 solo, 35 co-op**. New ones arrive as others die.
- Each enemy type uses specific kinds of spawn point (§9.3).
- **Co-op scaling:** enemy counts ×1.6 (rounded up), boss HP ×1.5. Normal enemy HP is unchanged.
- **Before wave 1:** a 5 s countdown after the players spawn.
- **Wave start:** a "WAVE 3" banner. **Wave clear:** a "WAVE CLEARED!" banner, then the 10 s break.
- After wave 10's break, the boss intro plays.

---

## 9. Map 1: Specimen Storage (Sector 1, B-Wing)

### 9.1 Concept
A huge warehouse that was converted into a storage hall for the lab. It has rows of giant shelves full of specimen jars, a central open floor, lab benches, and a raised catwalk around three sides. Test Subject #1's jar sits shattered in the Containment Bay. The loading dock shutter at the north end is the way out (in the full game it leads to Map 2, the Loading Yard).

### 9.2 Layout (about 70 × 50 m, ceiling 14 m)
```
                                 NORTH
 ┌────────────────── LOADING DOCK (exit shutter, locked until the boss dies) ─────────┐
 │ ╔═══════════════════════════ catwalk, 4 m high ═══════════════════════════╗ │
 │ ║                                                                         ║ │
 │ ║  LAB BENCHES            CENTRAL FLOOR              SHELVING AISLES      ║ │
 │ ║  desks, monitors,       ~30×30 m open floor,       4 lanes between      ║ │
 │ ║  centrifuges            crates, forklift,          6 m tall shelves     ║ │
 │ ║  (cover, west)          low cover (boss arena)     (flank routes, east) ║ │
 │ ║                                                                         ║ │
 │ ╚═ stairs                                                          ramp ═╝ │
 │  ── laser grid A ──                                      ── laser grid B ──  │
 │  JANITORIAL CLOSET      CONTAINMENT BAY                  FREIGHT ELEVATOR    │
 │  (boss entrance)        player start, smashed Jar #1     (Sentrybots arrive) │
 └──────────────────────────────────── SOUTH ─────────────────────────────────┘
```

### 9.3 Spawn points
| Type | Count | Who spawns there | Where |
|---|---|---|---|
| `staff_door` | 2 | Interns, Scientists | west and east walls |
| `vent` | 2 | Interns, Goo Blobs | low wall vents, south half |
| `ceiling_hatch` | 2 | Goo Blobs (they drop down) | above the shelving aisles and the lab benches |
| `catwalk_door` | 1 | Scientists | north catwalk |
| `freight_elevator` | 1 | Sentrybots (the doors open dramatically) | south-east |
| `boss_closet` | 1 | SANI-TRON 3000 | south-west |

**Rule:** never spawn at a point within 10 m of a player. If every valid point is that close, use the furthest one.

### 9.4 Hazards and other points
- 4 ceiling turret mounts, one over each quadrant.
- 2 laser grids, in the narrow passages between the Containment Bay and the side zones.
- 2 player spawns and the respawn point, all in the Containment Bay next to the smashed jar.

### 9.5 Story beats
- **Run start:** the broken jar, flashing alarm lights, the PA intro.
- **Boss:** the Janitorial Closet door bursts open.
- **Victory:** the loading dock shutter rolls up, daylight floods in, and "SECTOR 1 CLEARED — to be continued…" appears.

---

## 10. Run rules

- **Healing.** No regeneration during waves. During each break, living players heal 35% of their max HP over the 10 s.
- **Brine Snack pickup.** Each enemy that dies has a 4% chance to drop one (15% for a Sentrybot). It heals 25 HP, despawns after 15 s, and only one player can take it.
- **Downed (co-op).** At 0 HP a player is downed.
  - They crawl at 1 m/s and can't shoot or use abilities.
  - They bleed out over 20 s.
  - Their partner revives them by holding F within 2 m for 3 s; they get back up with 30% HP.
  - Enemies ignore downed players.
- **Dead.** A player who bleeds out spectates their partner until the wave is cleared.
- **At wave clear,** downed players are revived and dead players respawn. Everyone then heals during the break.
- **Run lost:** no player is left standing (everyone is downed or dead). In solo, going down loses the run, unless the *Second Brine* upgrade (§12.2) saves you.
- **Run won:** the boss is defeated.
- **Friendly fire:** off.

---

## 11. Co-op rules

- 2 players at most. The host creates the session and invites a friend through Steam.
- Players can only join in the hub/lobby, not during a run.
- Both players can pick Test Subject #1. Player 2 gets an alternate color palette (ART_BIBLE §6.4) and a name tag.
- **Rewards:** every player gets the full reward for every kill. Rewards are not split, so there's no competing.
- **Upgrades:** each player keeps their own save and brings their own upgrades into the run.
- **Pause:** in co-op the pause menu doesn't pause the game.
- **Disconnects:**
  - If the client leaves, the host continues alone. Enemy scaling stays as it was for the current wave and drops to solo from the next one.
  - If the host leaves, the client goes to the results screen and keeps the money earned so far.

---

## 12. Economy and upgrades

### 12.1 Grant Money
The lab's research budget, which you are "reallocating." It's shown as **$**.
- **Earned from:**
  - kill rewards (§6.1)
  - a wave-clear bonus of **$5 × the wave number**
  - the boss: **$250**
- Every player receives the full amount. All of it is kept on death and banked on the results screen.
- **Estimate:** a full solo clear earns about $1,500. The whole upgrade tree costs about $2,460, so maxing it takes roughly 5–8 runs.

### 12.2 Upgrade tree: Test Subject #1
Three branches. To buy a node you need its prerequisite at level 1 or higher. Costs are listed per level.

| Branch | Node | Effect per level | Levels | Cost | Requires |
|---|---|---|---|---|---|
| **Brine Blaster** | Pickled Rounds | +10% damage | 3 | 40 / 80 / 140 | — |
| | Big Jar Mag | +3 magazine size | 2 | 60 / 120 | Pickled Rounds |
| | Quick Hands | −15% reload time | 2 | 60 / 120 | Pickled Rounds |
| | Crunch Time | Showoff bonus goes from +25% to +50% | 1 | 200 | Quick Hands |
| **Thick Skin** | Extra Crunchy | +20 max HP | 3 | 40 / 80 / 140 | — |
| | Slippery | −20% dodge cooldown | 2 | 60 / 120 | Extra Crunchy |
| | Marinate | +15% healing during breaks | 2 | 60 / 120 | Extra Crunchy |
| | Second Brine | once per run, when you would go down, get back up at 50% HP | 1 | 250 | Slippery **or** Marinate |
| **Big Dill** | Bigger Bomb | Brine Bomb +1 m radius and +20% damage | 2 | 60 / 120 | — |
| | Lingering Brine | puddle lasts +2 s | 1 | 100 | Bigger Bomb |
| | Ego Boost | Big Dill Energy lasts +2 s | 2 | 80 / 160 | — |
| | Main Character | Big Dill Energy cooldown −30% | 1 | 250 | Ego Boost |

There are no refunds in the demo. The debug menu can reset the save.

---

## 13. Achievements and unlocks

Achievements are how characters get unlocked. The demo has one locked slot, which shows "Coming soon."

| id | Name | Condition | Reward |
|---|---|---|---|
| `first_brine` | First Brine | clear wave 1 | — |
| `halfway_pickled` | Halfway Pickled | reach wave 5 | — |
| `clean_sweep` | Clean Sweep | defeat SANI-TRON 3000 | unlocks character slot 2 (coming soon) |
| `too_cool` | Too Cool for Reload | 50 Perfect reloads (total across all runs) | — |
| `better_together` | Better Together | defeat the boss in co-op | — |
| `fully_fermented` | Fully Fermented | buy every Test Subject #1 upgrade | — |

---

## 14. Narrative and the PA announcer

**The Facility Voice** is a calm, overly polite corporate announcer who gets more desperate with every wave. Its lines appear as subtitles at the bottom center of the screen; voice can come later.

| Trigger | Line |
|---|---|
| Run start | "Attention staff: Test Subject #1 has left his jar. Please remain calm and recapture him. Calmly." |
| Wave 1 | "Interns, this is your chance to impress us. Unpaid, of course." |
| Wave 3 | "Senior staff are now authorized to throw things." |
| Wave 4 | "Reminder: do not release the experiments. ...Too late." |
| Wave 5 | "Deploying Sentrybots. Please sign the property damage waiver in advance." |
| Wave 6 | "Ceiling defenses online. Please mind your heads." |
| Wave 8 | "Laser grids active. Interns, the lasers are NOT a shortcut." |
| Wave 10 | "All staff: this is now mandatory overtime." |
| A player goes down | "One specimen down. Morale is improving." |
| Boss intro | "Initiating Protocol: Deep Clean. Sanitation, you are cleared." |
| Boss phase 2 | "SANI-TRON, please stop vacuuming the staff." |
| Boss phase 3 | "SANI-TRON's warranty is now void." |
| Victory | "Sector 1 breached. Please update the sign to 'Days since last escape: zero.'" |
| Run lost | "Specimen recaptured. Someone get a new jar." |

---

## 15. Beyond the demo (design for it, don't build it)

- **Maps that continue the escape:** 2 Loading Yard → 3 Staff Parking → 4 Security Checkpoint → 5 … After the last map, maps loop with rising difficulty.
- **More test subjects,** each with a unique weapon, 2 abilities and their own upgrade tree, unlocked through achievements.
- **Global upgrades:** account-wide, for example +5% Grant Money.
- Controller support, and 3–4 player co-op.

---

## 16. Decision log

| Date | Decision |
|---|---|
| 2026-11-26 | Approved as written: the abilities (§5.4), barks (§5.5), enemy roster (§6), boss (§7), currency name "Grant Money" (§12.1), upgrade tree (§12.2), lab name "Questionable Sciences Inc." and the PA lines (§14). |

Numbers are still first-pass. Prompt 19 tunes them from real run data, and this doc is updated to match.
