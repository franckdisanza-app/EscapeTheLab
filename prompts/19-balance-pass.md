# 19: Balance and tuning pass

**Milestone:** M9 Polish · **Depends on:** 18 · **This prompt runs in two sessions:** A (instrument the game), then you play, then B (tune).

## Goal
Base the tuning on real runs instead of guesses: collect statistics on every run, then adjust the data files so the demo has a fun difficulty curve and an upgrade pace that suits a "one more run" game.

## Read first
- `docs/GDD.md` §5–8, §12
- `docs/PROGRESS.md` ("Needs tuning" notes from earlier prompts)

## Session A: instrument
1. **Run logs:** at the end of every run, write `user://runs/<timestamp>.json` containing:
   - for each wave: its duration, the damage each player took by source (enemy type or hazard), times downed, revives, kills by enemy type, accuracy, weak-spot ratio, perfect and fumble reloads, and ability uses
   - the boss fight: time per phase, damage taken per attack, deaths
   - the result, money earned, and the upgrades owned at run start
2. **A `tools/summarize_runs` script** (GDScript run headless) that aggregates every log into a readable report `build/balance_report.md`.
3. **`docs/BALANCE.md`:** a table of every tunable value, which data file holds it, its current value, and what changing it affects.
4. Stop and ask me to play **at least 5 runs**: at least 1 with no upgrades and at least 1 with many upgrades, plus co-op if possible.

## Session B: tune (start a new session with "Run prompt 19, session B")
1. Run the summary script over my logs.
2. Diagnose and **propose** changes as a table (value, old → new, why), backed by the data. Things to look at:
   - waves that are too easy or too hard
   - an unfair damage source
   - the boss being too long or too short
   - weak spots being ignored
   - Cocky Reload being too easy or too hard
   - abilities not being used
   - the money pace being off target (about 5–8 runs to max the tree)
3. After I approve, change **only data files**. Update the GDD numbers to match, so the docs stay true.

## Done when
- [ ] Logs are written for every run, and the summary script works.
- [ ] `docs/BALANCE.md` exists.
- [ ] (Session B) the tuning changes are applied, and the GDD numbers are updated to match.

## Playtest (user)
Between sessions A and B: play at least 5 runs normally, and tell Claude Code how each one *felt*. Your feelings count as much as the numbers.
