# 13: Boss: SANI-TRON 3000

**Milestone:** M6 The boss · **Depends on:** 12

## Goal
The demo's finale: a 3-phase boss fight with readable telegraphs, weak spots, client-side forces (vacuum and foam), a boss health bar, an intro and a victory sequence.

## Read first
- `docs/GDD.md` §7, §9.5, §14 (boss lines)
- `docs/TECH_DESIGN.md` §5 (`BossData`), §6.4 (forces on client-owned players), §7.2, §9
- `docs/ART_BIBLE.md` §8 (boss design), §10 (foam, boss death), §11 (boss bar), §13.4

## Build
1. **Data:** `data/bosses/sanitron_3000.tres` holding every number from GDD §7 (HP, co-op ×1.5, body ×0.5, weak spots, phase thresholds, every attack's parameters).
2. **Boss scene** (`src/bosses/sanitron_3000/`), host authority:
   - It steers directly across the open arena (no navmesh needed).
   - Its Brain is a state machine organized by phase.
   - Hurtboxes: the body (×0.5), the dust bag (×2, always on), and the intake core (×3, **enabled only while the mouth is open**).
3. **Attacks:**
   - **Scrub Charge:** a 1.2 s rev with a red floor-arrow decal on every peer. It charges 15 m at 14 m/s: 30 damage plus knockback, sent to the owning client through `apply_impulse`. If it hits a wall, it's stunned for 2 s with its back exposed.
   - **Foam Spray:** a cone. A direct hit deals 10 damage. **Slippery foam puddles** (6 s) lower the traction of client-owned players through the local check from TECH_DESIGN §6.4.
   - **Vacuum** (phase 2 and later):
     - The 1 s telegraph shows the LED face "O."
     - For 4 s a replicated vacuum area pulls players at 4 m/s, applied locally by the owning client.
     - Touching the intake deals 20 damage and spits the player out (an impulse).
   - **Spit Blobs** (phase 2 and later): every 12 s it spawns 2 Goo Blobs through the enemy spawner.
   - **Phase 3:** speed ×1.4, a 0.8 s charge telegraph, chained double charges, a foam trail and sparks.
   - **Phase transitions:** a 2 s stagger, the LED expression changes, and a PA line plays.
4. **Intro** (driven by the wave director's `BOSS` phase, replacing the stub from prompt 10):
   - the PA line "Initiating Protocol: Deep Clean…"
   - red alarm lights pulse
   - the closet door bursts (a placeholder animation)
   - a name banner: "SANI-TRON 3000 · Head of Sanitation"
   - then the fight starts
5. **Boss HP bar:** a wide, wobbly bar at the top center, with phase notches at 60% and 25%.
6. **Death sequence:**
   - The boss overheats, then bursts into a placeholder bubble-and-confetti fountain.
   - All remaining adds die.
   - The loading dock shutter rolls up and daylight floods in.
   - "SECTOR 1 CLEARED," then `run_ended(won = true)`. A short slow-motion is allowed here, because gameplay is over on every peer.
   - The $250 reward goes to each player.
7. **Placeholder visual** per ART_BIBLE §8: a yellow scrubber body, two brush arms (spinning), mouth shutters, a dust bag, and an LED screen face using `face_atlas` with 8 generated pixel-art cells.
8. **Debug:** start the boss now, set the boss HP percentage, force a phase.
9. **Unit tests:** phase selection by HP, which weak spots are active in each state, attack scheduling (no two big attacks back to back) and co-op HP scaling.

## Done when
- [ ] The full fight is winnable solo with no upgrades, but tense. Losing is possible.
- [ ] Vacuum and foam behave the same for the client's player as for the host's.
- [ ] Tests pass and the headless check is clean. You checked screenshots of the charge telegraph, the open vacuum mouth and the boss bar.

## Playtest (user)
1. Start the boss with F1, solo. Can you read and dodge every attack? Did anything feel cheap?
2. Is it obvious where to shoot in each phase?
3. Co-op: does the vacuum feel the same on both screens? Is foam funny or frustrating?
4. Play a full run into the boss. Does the climax feel earned?
