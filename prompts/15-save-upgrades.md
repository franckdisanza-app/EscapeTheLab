# 15: Save system, banking money, the upgrade tree and shop

**Milestone:** M7 Meta · **Depends on:** 14

## Goal
Permanent progression: a robust save file, banking money after each run, Test Subject #1's upgrade tree as data, an upgrade shop UI in the Holding Cell, and upgrades applied at run start (including in co-op).

## Read first
- `docs/GDD.md` §12
- `docs/TECH_DESIGN.md` §5 (`UpgradeTree` / `UpgradeNode`), §6.6 (loadouts), §7.3, §12
- `docs/ART_BIBLE.md` §11

## Build
1. **`Save` autoload,** fully implemented per TECH_DESIGN §12:
   - JSON with a version number
   - atomic writes with a backup
   - corruption recovery (backup → fresh start with a warning; never crash)
   - a migration hook
   - signals when values change
2. **Banking:** the results screen calls `Save.bank_run(...)`. It adds the money and updates the lifetime stats (kills, perfect reloads, best wave, runs, boss kills).
3. **Upgrade data:** `UpgradeTree` and `UpgradeNode` resources, with `data/upgrades/test_subject_01_tree.tres` exactly matching GDD §12.2:
   - modifiers per level
   - `requires_all` / `requires_any`
   - the `second_brine` flag
4. **Purchase rules** (a pure, testable class): you must be able to afford it, the node can't be at max level, and its prerequisites must be met. Buying deducts the money and saves immediately.
5. **Upgrade screen** in the hub: three branch columns (Brine Blaster, Thick Skin, Big Dill) with connecting lines between nodes.
   - Each node shows its name, level pips, the next level's cost and a description of the next level's effect.
   - Node states: locked, available, can't afford, maxed.
   - Buying plays a satisfying **"APPROVED" stamp** animation and the money counter ticks down.
6. **Applying upgrades at run start:**
   - The host builds each player's `StatBlock` from the base stats plus that player's upgrade modifiers. The client's levels arrive in its loadout (TECH_DESIGN §6.6).
   - Hook up every effect type, and verify each node actually changes gameplay: damage, mag size, reload time, Showoff bonus, max HP, dodge cooldown, break healing, Second Brine, bomb radius and damage, puddle duration, Big Dill Energy duration and cooldown.
7. **Debug:** +$1000, reset the save, max out every upgrade.
8. **Unit tests:**
   - a save round-trip
   - corrupted and missing files
   - migration from a fake v0
   - every purchase rule, including `requires_any`
   - modifier application per node (one test per node is ideal)
   - banking math

## Done when
- [ ] Every one of the 12 nodes has a test proving its effect.
- [ ] Co-op: the client's upgrades apply on the host. Check that a client with +36 HP from Extra Crunchy shows the right maximum HP on both screens.
- [ ] Killing the game mid-save never corrupts progress (simulate it with a test).
- [ ] Tests pass and the headless check is clean. You checked a screenshot of the upgrade screen.

## Playtest (user)
1. Play 2–3 runs and buy upgrades. Do you *feel* each upgrade in the next run?
2. Is the pacing right: about $1,500 for a full clear against about $2,460 for the whole tree?
3. Quit the game and relaunch it. Is your progress still there?
