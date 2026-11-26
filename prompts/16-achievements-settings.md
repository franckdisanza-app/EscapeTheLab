# 16: Achievements and settings

**Milestone:** M7 Meta · **Depends on:** 15

## Goal
The achievement system that unlocks characters (6 achievements in the demo), unlock toasts, and a complete settings screen.

## Read first
- `docs/GDD.md` §13
- `docs/TECH_DESIGN.md` §4 (`Events`), §5 (`AchievementData`), §12 (settings)
- `docs/ART_BIBLE.md` §11

## Build
1. **Achievements:**
   - `AchievementData` resources in `data/achievements/`, one per GDD §13 row.
   - An `AchievementTracker` that listens to `Events` and `Save` stats. Progress is saved.
   - Each peer tracks **its own** achievements locally. "Better Together" checks that the run was co-op.
2. **Unlock toast:** a sticker-style popup that slides in with the achievement name and icon. It works during runs and in menus, and queues if several unlock at once.
3. **Achievements screen** in the hub: a list with progress bars ("Too Cool for Reload 12/50") and locked or unlocked states.
4. **Character unlock link:** `CharacterData.unlock_achievement` controls the locked slot. Unlocking "Clean Sweep" changes slot 2 to "Unlocked! · Coming in the full game."
5. **Settings screen** (from the title, the hub and pause), saved to `user://settings.cfg` and **applied live**:
   - mouse sensitivity, invert Y, FOV (60–100)
   - master, music and SFX volume (audio buses)
   - window mode (windowed, borderless, fullscreen), VSync, render scale
   - damage numbers on/off, screen shake amount (0–100%)
6. **Unit tests:** progress and unlock for every achievement (simulate the events), no double unlocks, and the settings save, load and defaults.

## Done when
- [ ] Every achievement can be earned (verify with debug commands and tests).
- [ ] Every setting persists and applies without a restart.
- [ ] Tests pass and the headless check is clean. You checked screenshots of a toast and the settings screen.

## Playtest (user)
1. Clear wave 1 and watch the "First Brine" toast.
2. Change the sensitivity and FOV mid-run from the pause menu.
3. Restart the game and confirm the settings stuck.
