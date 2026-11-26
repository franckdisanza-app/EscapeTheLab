# 01: Player controller and camera

**Milestone:** M1 Core feel · **Depends on:** 00

## Goal
A placeholder Test Subject #1 that **feels great to move**: an over-the-shoulder camera, strafe movement, jump, dodge roll and aiming zoom. Single player for now, but build the Player scene with the authority split from TECH_DESIGN §6.3, so prompt 02 doesn't need a rewrite.

## Read first
- `docs/GDD.md` §4, §5.1–5.2
- `docs/TECH_DESIGN.md` §6.3, §7.1, §7.3, §8, §11.1
- `docs/ART_BIBLE.md` §5.2, §6 (proportions and palette), §14

## Build
1. **Data.**
   - `StatBlock` and `StatsComponent` (TECH_DESIGN §7.3), including the modifier math.
   - `CharacterData` with `data/characters/test_subject_01.tres`, holding every movement stat from GDD §5.2.
2. **Player scene** (`src/player/player.tscn`), with the node structure from TECH_DESIGN §6.3. `HostState` and the synchronizers can be empty stubs for now.
   - `PlayerInput` → `PlayerInputFrame` → controller (TECH_DESIGN §8).
   - Movement: snappy acceleration and deceleration. The character always faces the camera's yaw. Jump with 60% air control.
   - Dodge roll: in the movement direction (backward if there's no input). It has an i-frame window flag, a cooldown, and works while reloading (reloading arrives later; leave a hook for it).
3. **Camera rig:**
   - A `SpringArm3D` that collides with `world`, on the right shoulder.
   - Aiming (hold RMB) shortens the arm and lerps the FOV 70 → 50. V swaps the shoulder.
   - Pitch clamp. Sensitivity comes from a settings default (the real settings screen comes in prompt 16).
   - The mouse is captured on click and released by Esc.
   - A simple dot crosshair in a minimal HUD scene.
4. **CharacterVisual base class** (TECH_DESIGN §11.1), with the full API (unused methods can stay empty).
5. **Placeholder visual** (`src/characters/test_subject_01/test_subject_01_visual_placeholder.tscn`):
   - Built from primitives with the **ART_BIBLE proportions and palette**: a curved green capsule body, skinny skin-tone cylinder arms and legs, red sneakers, sunglasses on top, two eyes.
   - Use flat `StandardMaterial3D` colors for now (the toon shaders come in prompt 03).
   - Procedural motion: a run bob with a body tilt into the movement, arm swing, a dodge spin, jump squash and land stretch, and an idle breathing squash.
   - It implements `CharacterVisual` and has a `socket_muzzle` on a box pistol in the right hand.
6. **Test scene** `src/test_scenes/test_movement.tscn`:
   - A flat floor and crates at 1 m and 2 m.
   - A ramp, stairs, and a 4 m catwalk with railings.
   - A narrow corridor and a wall, to test camera collision.
   - Lighting simple enough to read the shapes.
7. **Unit tests:** the stat modifier math, and the dodge cooldown and i-frame timing (written as pure logic).

## Out of scope
Shooting, health, networking (keep the structure ready), final shaders.

## Done when
- [ ] Every movement number comes from `test_subject_01.tres`.
- [ ] Tests pass and the headless check is clean.
- [ ] You took a screenshot of the test scene with the player in it and checked the proportions against ART_BIBLE §5.2.

## Playtest (user)
1. Run `test_movement.tscn`. Does movement feel **snappy** (no floaty starts or ice-skating stops)?
2. Dodge in all 8 directions, and while jumping. Do you get the cooldown feel and the spin?
3. Hold RMB to aim: you zoom in and move slower. Press V to swap shoulders.
4. Back into a wall and walk into the corridor. The camera shouldn't clip through geometry.
5. Climb the stairs and ramp, then jump onto the catwalk. Is the jump height enough to clear a 1 m crate?
6. Tell Claude Code what to tweak: speeds, camera distance, sensitivity.
