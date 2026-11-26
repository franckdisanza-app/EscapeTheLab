# 12: Downed, revive, death, how runs end

**Milestone:** M5 Character · **Depends on:** 11

## Goal
Implement GDD §10–11: downed players, revives, bleeding out and spectating, respawning when a wave is cleared, the Second Brine flag, and the conditions for losing or winning a run. Add a simple run-over screen (prompt 14 replaces it).

## Read first
- `docs/GDD.md` §10, §11
- `docs/TECH_DESIGN.md` §6.2–6.3, §6.8, §10
- `docs/ART_BIBLE.md` §6.5 (dizzy expression), §10 (revive ring), §13.2 (downed clips)

## Build
1. **Player life states** (host authority, synced): `STANDING`, `DOWNED`, `DEAD`.
   - **Downed:** crawl at 1 m/s. No shooting, no abilities, no dodging. A 20 s bleed-out timer. Expression cell 4. Enemies ignore downed players (06 already filters for standing players).
   - **Revive:** a teammate holds F within 2 m for 3 s. This is an `interact`-layer area on the downed player.
     - The reviver can't shoot while reviving.
     - Letting go or moving away cancels the revive.
     - Success: the downed player gets up with 30% HP.
     - A ring above the downed player shows progress, plus "Hold F to revive" when in range.
   - **Bleed-out → DEAD:** the camera switches to spectating the partner (orbiting the partner). A "Respawning when the wave is cleared" label shows.
   - **At wave clear:** downed players are revived and dead players respawn at the respawn point, then the break's healing applies (GDD §10).
2. **Second Brine:** if a player has the `second_brine` flag, then once per run, instead of going down they get back up at 50% HP, with a flashy effect and a bark. Add a debug toggle, since the upgrade arrives in prompt 15.
3. **Run end:**
   - **Lost:** no player is standing. In solo, going down = lost unless Second Brine is available.
   - **Won:** for now, the boss stub from prompt 10.
   - The host broadcasts `run_ended(won, stats)` (TECH_DESIGN §6.6).
4. **Temporary run-over screen:** "SECTOR CLEARED" or "RECAPTURED," with the wave reached, kills, perfect reloads, money earned and a "Back" button that returns to the connect screen. Prompt 14 replaces it.
5. **Disconnects during downed or dead states** follow TECH_DESIGN §6.8 cleanly. For example, if the client disconnects while the host is downed, the host's run is lost.
6. **PA and barks:** "One specimen down. Morale is improving." The downed and revived barks from GDD §5.5.
7. **Debug:** "down myself," "kill myself," and the Second Brine toggle.
8. **Unit tests:** the life-state transitions, revive progress and cancelling, the run-lost condition (solo, co-op, with and without Second Brine) and wave-clear revival.

## Done when
- [ ] Every transition works as host, as client and solo, including the edge cases: both players downed at the same moment, reviving at the exact moment of bleed-out, a downed player when the wave is cleared.
- [ ] Tests pass and the headless check is clean.

## Playtest (user)
1. Co-op with two instances: get downed on purpose, crawl, and get revived. Is the revive tense but doable mid-fight?
2. Bleed out, spectate, then respawn at wave clear.
3. Solo: die and see the run-over screen. Enable Second Brine and die again.
