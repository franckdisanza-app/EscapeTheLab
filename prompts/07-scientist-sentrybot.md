# 07: Senior Scientist (ranged) and Sentrybot (armored tank)

**Milestone:** M3 Enemies · **Depends on:** 06

## Goal
Two enemies that force movement and positioning:
- the **Senior Scientist** lobs arcing flasks that leave puddles
- the **Sentrybot** has front armor and a back weak spot, and fires a telegraphed laser burst

This prompt also adds the deterministic projectile system and hazard puddles.

## Read first
- `docs/GDD.md` §6.1–6.2 (the Senior Scientist and the Sentrybot)
- `docs/TECH_DESIGN.md` §6.4 (deterministic projectiles, forces), §7.2, §7.5, §9
- `docs/ART_BIBLE.md` §3.1 (orange = enemy projectile, red = telegraph), §7, §10, §13.3

## Build
1. **Projectile system** (`src/projectiles/`), per TECH_DESIGN §6.4 and §7.5:
   - pooled, with arcs and straight lines
   - the host sends one spawn message and every peer simulates the flight
   - the host checks hits and sends `projectile_hit`
   - unit-test that the arc math gives the same result on every peer
2. **Hazard puddles** (`src/hazards/puddles/`): a generic, host-spawned, replicated puddle. Parameters: radius, duration, damage per second, slow, and which team it affects.
   - The host applies the damage ticks.
   - Slowing a client-owned player works through the owning client's local check (TECH_DESIGN §6.4).
   - The visual is a flat decal disc with bubbles. **Brine Bomb (prompt 11) reuses this.**
3. **Senior Scientist** (`data/enemies/senior_scientist.tres`):
   - Keeps 8–20 m from its target, strafes, and favors high ground (it can use navmesh links).
   - Lobs an orange flask: 0.8 s windup, at most one throw per 6 s. The flask aims at a predicted position with slight inaccuracy. On impact: 15 damage plus an orange puddle.
   - Weak spot: the head ×2.
   - Placeholder: tall and lanky, goggles, wild hair tufts, an orange flask.
4. **Sentrybot** (`data/enemies/sentrybot.tres`):
   - Slow, and turns at 90°/s, so it **can be flanked**.
   - Front armor hurtbox: 40% damage gets through. Back battery: weak spot ×3.
   - **Laser lock:** a visible red beam tracks the target for 1.0 s (synced), then a 3-shot hitscan burst. The host resolves it against player hurtboxes; dodge i-frames avoid it.
   - Placeholder: a boxy navy body, a red visor, a shield with hazard stripes, and a **glowing yellow battery** on the back.
   - Hits on the armor make a distinct "tink" effect, so the player learns to flank.
5. **Debug:** spawn commands for both enemy types.
6. **Unit tests:** the scientist's range-keeping decision (a pure function), and armor or weak-spot selection by hit direction (extend the `damage_calc` tests).

## Done when
- [ ] Projectiles look identical on both peers, and only the host applies damage.
- [ ] Puddles slow and damage the client's player correctly.
- [ ] Tests pass, the headless check is clean, and you checked a screenshot with both enemies and the laser telegraph.

## Playtest (user)
1. Fight 3 scientists. Can you see each throw coming and sidestep it? Are the puddles annoying in a good way?
2. Fight a Sentrybot alone. Is flanking it possible but tense? Is the laser lock easy to read?
3. Fight a Sentrybot in co-op: one player draws its attention, the other shoots the battery.
4. Is the armor feedback (the "tink") clear?
