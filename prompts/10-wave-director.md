# 10: Wave director, run state, earning money, the PA announcer

**Milestone:** M4 The run · **Depends on:** 09

## Goal
A real run on Map 1:
- a countdown, then 10 data-driven waves
- breaks between waves, with healing
- hazards switching on by wave
- co-op scaling
- money earned in the run, with on-screen popups
- Brine Snack pickups
- PA announcer subtitles

The boss is a stub for now; the run is "won" after wave 10.

## Read first
- `docs/GDD.md` §3, §8, §10 (healing, pickups), §12.1, §14
- `docs/TECH_DESIGN.md` §5 (`WaveSet`, `BarkSet`), §6.2, §10
- `docs/ART_BIBLE.md` §11 (HUD: wave counter, money)

## Build
1. **Data:**
   - `WaveSet` / `WaveData` with `data/waves/map_01_waves.tres`, exactly matching the GDD §8 table (counts, hazards, alive caps, co-op ×1.6, 10 s break, 35% heal, $5 × wave bonus).
   - A `BarkSet` with `data/barks/pa_announcer.tres` holding the GDD §14 lines.
2. **`WaveDirector`** (host only):
   - It runs a spawn queue that trickles groups of 2–5 every 1–2 s up to the alive cap.
   - It picks spawn points by enemy type and avoids points near players.
   - It starts the hazards for each wave (decrementing the turret reboot counters).
   - Co-op scaling is applied at each wave start.
3. **`RunState`** (host authority, synced) with the fields from TECH_DESIGN §10. Phases: `COUNTDOWN` (5 s) → `WAVE` → `INTERMISSION` (10 s, players heal 35% max HP over time) → … → after wave 10, a `BOSS` stub that immediately sets `WON`.
4. **Money:**
   - On a kill, **every** peer's `run_money` grows by the enemy's reward. Wave bonuses work the same way.
   - A cosmetic "+$3" popup appears near the kill, with a coin that flies to the HUD counter.
   - Nothing is saved yet (prompt 15 banks it).
5. **Brine Snack pickup:**
   - Drop chance per `EnemyData`. Host-spawned and synced.
   - The first player to touch it gets healed; it despawns after 15 s.
   - Placeholder: a green jar with a "+" on it.
6. **HUD additions:**
   - top center: `WAVE 3/10 · 12 left`; during the break, a countdown
   - top right: the `$` run money
   - banners: "WAVE 3" and "WAVE CLEARED!", bouncy
   - the subtitle line for PA lines, with a speaker label
7. **Debug commands:** skip to wave N, kill all, end the wave, +$100 run money, toggle the spawn cap.
8. **Unit tests:**
   - building the spawn queue from `WaveData`, including co-op scaling with rounding up
   - the alive-cap trickle logic
   - the healing math during breaks
   - money awards (every peer receives the full amount)

## Done when
- [ ] A solo run plays through all 10 waves into the stub victory, with nothing stuck. Check enemies falling out of the map or stuck on the navmesh: no wave may become unfinishable. Add a safety net: if an enemy is stuck for more than 10 s, teleport it to the nearest spawn point.
- [ ] Co-op (host plus a bot client) completes waves 1–3 with scaled counts.
- [ ] Tests pass and the headless check is clean. You checked a HUD screenshot during a wave and during a break.

## Playtest (user)
1. Play a full solo run. Is the difficulty ramp from wave 1 to 10 fun? Note which waves felt boring or unfair.
2. Is the break long enough? Is the healing enough?
3. Do the PA lines land? Do they show up at the right moments?
4. Is the money counter satisfying to watch grow?
5. Co-op with the bot: do the scaled waves feel right?
