# 20: Performance, bug bash and the demo build

**Milestone:** M10 Ship the demo · **Depends on:** 19

## Goal
A stable, smooth Windows build that you can zip up and send to a friend for co-op.

## Read first
- `docs/TECH_DESIGN.md` §15, §16
- `docs/PROGRESS.md` (every known issue)

## Build
1. **Profile the worst case** (co-op, wave 10, every hazard, plus the boss phase 3 with its adds), using Godot's profiler and monitors. Fix the hotspots: AI tick staggering, pooling gaps, shadow casters, overdraw from VFX, physics layer masks, per-frame allocations. Record the before and after numbers in PROGRESS.md.
2. **Stability:**
   - no errors or warnings in a full run's log
   - no orphan nodes after 3 runs in a row (check with `Performance.OBJECT_ORPHAN_NODE_COUNT`)
   - memory stays flat across runs
3. **Bug bash:** fix every open item in PROGRESS.md "Known issues", then go through these edge cases:
   - alt-tab and minimizing mid-run
   - resolution or window-mode changes mid-run
   - a disconnect during the boss, the loading screen and the results screen
   - a corrupted save
   - Steam closing mid-game
   - spamming every input at once
   - Esc during the boss intro
   - dying at the exact moment of victory
4. **Export:**
   - the "Windows Desktop" preset
   - `tools/build_windows.ps1`: bumps the version, exports a release build to `build/windows/`, copies the GodotSteam libraries and `steam_appid.txt` (480), and zips it to `build/EscapeTheLab-demo-<version>.zip`
   - the debug menu and `--bot` are excluded from release builds
5. **Player README** inside the zip: controls, how to start co-op through Steam (both players need Steam running, and "Spacewar" showing in Steam is expected), and known issues.
6. **Final smoke test:** run the exported exe (not the editor), play solo through wave 3 and check that the log is clean. Then ask me to do a full co-op run with the zip on two PCs.

## Done when
- [ ] The worst case is within budget (TECH_DESIGN §15) on my PC, and the numbers are in PROGRESS.md.
- [ ] A full run produces a clean log in the exported build.
- [ ] The zip exists and the README is complete. Every unit and smoke test passes.

## Playtest (user)
1. Unzip on a clean folder (better: a second PC), run the exe, and play a full solo run.
2. Do a full co-op run with a friend using the zip.
3. 🎉 That's the demo.
