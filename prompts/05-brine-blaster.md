# 05: The Brine Blaster (pistol), Cocky Reload, shooting feel

**Milestone:** M2 Combat · **Depends on:** 04

## Goal
Shooting that feels great and works in co-op:
- the hitscan pistol, with spread and falloff
- reloading, including the **Cocky Reload** active reload
- the crosshair and hit markers
- the in-world ammo vial
- networked hit reporting

## Read first
- `docs/GDD.md` §5.3
- `docs/TECH_DESIGN.md` §6.5, §7.1–7.3, §8 (aiming), §11.2 (`vial_fill`)
- `docs/ART_BIBLE.md` §6.3, §10 (muzzle flash, tracer, hits), §11 (crosshair, reload bar)

## Build
1. **Data:** a `WeaponData` resource, with `data/weapons/brine_blaster.tres` holding every number from GDD §5.3. Reference it from `test_subject_01.tres`.
2. **`WeaponComponent`:**
   - Hold to auto-fire at the fire rate.
   - Spread: 0 while aiming. Hip fire blooms per shot and recovers.
   - Magazine handling, with a reload state machine:
     - normal reload
     - **perfect**: instant, and adds a "Showoff" damage modifier until the next reload
     - **fumble**: the longer reload
   - Auto-reload when empty. Hook dodge-while-reloading into 01's movement.
3. **Aiming:** a camera ray to the aim point, then the muzzle ray (TECH_DESIGN §8). If world geometry blocks the muzzle ray, the shot hits the wall.
4. **Networked hits** (TECH_DESIGN §6.5):
   - The shooter predicts locally: tracer, hit marker, damage number.
   - It sends `request_hit`. The host validates (fire-rate budget, range, target alive), recomputes the damage from **its copy of the shooter's stats**, then applies it.
   - Remote players' tracers and muzzle flashes arrive through cosmetic RPCs.
5. **Placeholder VFX** (pooled, per ART_BIBLE §10):
   - a starburst muzzle flash (a generated sprite or mesh)
   - a green tracer streak
   - an ink-splat-and-star impact on hurtboxes
   - a small puff on the world
6. **HUD:**
   - Crosshair: a dot and 4 ticks that follow the spread. White × hit marker; yellow ✦ for weak spots.
   - **Reload bar** under the crosshair, with a highlighted sweet spot. Flash "PERFECT!" or "FUMBLE" text.
   - Ammo display: `9 / 12` with a vial icon.
7. **The in-world vial:** the placeholder pistol gets a vial mesh using `vial_fill`, which drains with the magazine.
8. **Visual hooks:** `play_action(&"shoot" | &"reload" | &"reload_perfect" | &"reload_fumble")`. The placeholder does a recoil kick and a procedural spin or juggle. `Events.perfect_reload(peer)` fires.
9. **Unit tests:**
   - active-reload window timing (perfect, fumble, none)
   - the Showoff modifier being added and then removed on the next reload
   - the fire-rate budget validation
   - spread bloom and recovery
10. **`--bot` now shoots** at the nearest dummy, so the client side can be tested alone.

## Done when
- [ ] Every weapon number comes from `brine_blaster.tres`.
- [ ] A client's shots damage dummies with host validation, and both screens agree on the HP.
- [ ] Tests pass and the headless check is clean. You checked a screenshot of the HUD crosshair and the reload bar.

## Playtest (user)
1. In `test_combat`, hip fire versus aimed fire at 10, 30 and 60 m. Is the falloff noticeable? Does it feel punchy?
2. Spam Cocky Reload: is the sweet spot too easy or too hard? Is the Showoff bonus visible in the green numbers?
3. Shoot the armored dummy from the front, then from behind.
4. Co-op: shoot as the client. Do the hit markers feel instant? Do the host's numbers match?
5. Watch the vial drain while you shoot.
6. Report any tuning changes for Claude Code to make in the `.tres`.
