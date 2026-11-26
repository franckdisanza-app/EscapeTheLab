# 09: Map 1 blockout: Specimen Storage

**Milestone:** M4 The run · **Depends on:** 08

## Goal
A **fully playable graybox** of Map 1 at the correct scale, with every gameplay point placed: spawn points, turret mounts, laser grids, player spawns, the boss entrance and the arena. It's built from **placeholder kit pieces on the ART_BIBLE grid**, so your final modular kit can replace them one for one.

## Read first
- `docs/GDD.md` §9 (all of it), §6.3
- `docs/ART_BIBLE.md` §3.2, §5.2 (scale and cover heights), §9
- `docs/TECH_DESIGN.md` §5 (`MapData`), §9 (navmesh and links), §10 (spawn points)

## Build
1. **Placeholder kit** (`src/maps/kit/`), one scene per ART_BIBLE §9 kit piece, at exact sizes:
   - **Structure:** wall 4×4 (plain, window, vent, door frame), floor 4×4, corner, pillar, truss.
   - **Catwalk pieces and stairs** with 4 m of rise.
   - **Doors:** staff door, freight elevator, loading dock shutter, Janitorial Closet door.
   - **Props:** crates S/M/L at 1.0–1.2 m, shelving at 6 m, lab bench, forklift, centrifuge, Jar #1 (shattered).
   - Map 1 palette colors with simple bevels, `StandardMaterial3D`, no outlines (ART_BIBLE §2).
2. **Generator script** `tools/build_map01_blockout.gd` (an EditorScript or a headless script). It assembles `src/maps/map_01_specimen_storage/map_01.tscn` from the kit following the GDD §9.2 layout (about 70×50 m, ceiling 14 m):
   - the Containment Bay (start)
   - the central floor (a roughly 30×30 m boss arena with low cover)
   - the lab-bench zone (west)
   - 4 shelving aisles (east)
   - a U-shaped catwalk at 4 m, with stairs in the south-west and a ramp in the south-east
   - the loading dock (north, locked)
   - the Janitorial Closet (south-west) and the freight elevator (south-east)
   - 2 laser-grid passages

   Once I start hand-editing the scene in the editor, **stop regenerating it**. Note in PROGRESS.md whether the generator is still authoritative.
3. **Gameplay markers:**
   - Typed `SpawnPoint` nodes (GDD §9.3: `staff_door` ×2, `vent` ×2, `ceiling_hatch` ×2, `catwalk_door` ×1, `freight_elevator` ×1, `boss_closet` ×1)
   - 4 turret mounts
   - 2 laser grids registered with the `HazardController`
   - 2 player spawns and a respawn point in the bay
   - a `BossArenaCenter` marker
   - Keep the spawn behaviors simple: blobs drop from hatches, Sentrybots wait for the elevator doors to open, interns burst through staff doors.
4. **Navmesh:** baked, with links for the stairs and ramp onto the catwalk, and the hatch drops as one-way links.
5. **Lighting:** the lab rig from 03 (skylights, hanging lamps, wall beacons) and the environment resource.
6. **`MapData`** in `data/maps/map_01.tres`. The world from prompt 02 now loads the map from `MapData` instead of the test scene, selectable with `--map=map_01`.
7. **Automated check** (`tests/smoke/test_map01_nav.gd`): a navmesh path exists from every spawn point to the arena center and to both player spawns. Every marker type is present in the expected count.
8. **Screenshots:** a top-down overview (a temporary orthographic camera) plus 3 gameplay-height shots. Look at them before calling the map done.

## Out of scope
Waves (prompt 10). Final art.

## Done when
- [ ] The navigation smoke test passes. You can walk everywhere, and every spawn can reach the players.
- [ ] Debug-spawning every enemy type works on this map, as host and as client.
- [ ] Performance with 30 interns on this map is within budget (TECH_DESIGN §15).
- [ ] You checked the top-down and gameplay screenshots.

## Playtest (user)
1. Walk the whole map, solo. Is it readable? Can you tell where you are?
2. Debug-spawn 20 interns and kite them around. Are there good loops? Are there dead ends where you get stuck?
3. Is the catwalk worth going up to? Is the boss arena big enough for a 7 m robot?
4. Check that low cover is shoot-over height and high cover blocks the view.
5. **Art:** this blockout defines the sizes for your modular kit (ART_BIBLE §15, item 4).
