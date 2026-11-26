# 08: Goo Blobs, Security Turrets, laser grids

**Milestone:** M3 Enemies · **Depends on:** 07

## Goal
The rest of the Map 1 roster:
- **Goo Blobs** that hop and split
- **ceiling turrets** that can be destroyed and reboot
- **laser grids** that hurt everyone

Add a `HazardController` that the wave director will drive later.

## Read first
- `docs/GDD.md` §6.1–6.3
- `docs/TECH_DESIGN.md` §6.4, §7.4–7.5, §9
- `docs/ART_BIBLE.md` §7 (blob, turret), §10, §13.3

## Build
1. **Goo Blob and Mini Blob** (`data/enemies/goo_blob.tres`, `goo_blob_mini.tres`):
   - **Hop locomotion:** discrete hops toward the target along the navmesh path. Squash before takeoff, stretch in the air, splat on landing.
   - **Contact damage:** at most once per second per player.
   - **On death,** the host spawns 2 Mini Blobs that pop out sideways with a little arc. Minis don't split.
   - Weak spot: the eye ×2.
   - Placeholder: a purple wobbling blob with one big eye. The mini is half the size with an angrier eye.
   - On death, leave a purple splat decal (pooled, capped).
2. **Security Turret** (`data/enemies/security_turret.tres`): a static, host-owned enemy on a **turret mount** (a Marker3D-based scene to place in maps).
   - It is inactive by default. Driven by `set_active(bool)`.
   - Targets the nearest player in line of sight within 30 m. A red light charges for 0.5 s, then it fires a slow bolt (a projectile from prompt 07).
   - Destructible (150 HP). When destroyed it dangles and sparks, then stays offline for the current wave and the next one. Track this with a `reboot_after_waves` counter that the wave director decrements.
3. **Laser grid hazard** (`src/hazards/laser_grid/`):
   - Cycles 3 s on, 3 s off, with a 0.75 s flicker warning. The timing is host-driven and synced.
   - Touching it while it's on: 25 damage plus knockback, to **players and enemies**. Knockback on a client-owned player uses `apply_impulse` sent to the owner.
   - Placeholder: two emitter posts and a red beam plane with a scrolling-lines shader.
4. **`HazardController`** (one per map): registers turrets and laser grids by group or id. API: `set_hazards(active_ids: Array[StringName])`, `reset_for_run()`.
5. **Debug:** toggle all hazards, and spawn blobs.
6. **Unit tests:** the split-spawn rules (2 minis, minis never split), the turret reboot counter, and the laser cycle timing.

## Done when
- [ ] Splits, turret fire and laser cycles match on both peers.
- [ ] Lasers damage enemies too: interns that walk through take damage.
- [ ] Tests pass, the headless check is clean, and you checked a screenshot of a blob mid-hop and an active laser grid.

## Playtest (user)
1. Kill 4 blobs. Is the split surprising but fair? Are the minis too fast?
2. Turn the turrets on. Can you see the shots coming? Is destroying a turret satisfying?
3. Lure interns through an active laser grid. Did you laugh? (That's the point.)
