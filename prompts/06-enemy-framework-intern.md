# 06: Enemy framework and the Lab Intern

**Milestone:** M3 Enemies · **Depends on:** 05

## Goal
A reusable, host-authoritative enemy framework (data, AI brain, navigation, targeting, telegraphs, sync, death) and the first enemy: the **Lab Intern**.

## Read first
- `docs/GDD.md` §6.1–6.2 (the Lab Intern), §10 (enemies ignore downed players)
- `docs/TECH_DESIGN.md` §6.4, §7.1–7.4, §9, §11.1
- `docs/ART_BIBLE.md` §5, §7 (the Intern), §10 (enemy death), §13.3

## Build
1. **Data:** an `EnemyData` resource and `data/enemies/lab_intern.tres` with every number from GDD §6.1–6.2.
2. **Base enemy** (`src/enemies/base/`): a `CharacterBody3D` on the `enemy` layer with **no enemy-vs-enemy collision**, plus:
   - `HealthComponent`, hurtboxes
   - a `NavigationAgent3D` with avoidance
   - a `Brain` state machine (**host only**)
   - a visual (`CharacterVisual`)
   - a synchronizer (position, yaw, state id, hp_ratio, target)
   - client-side interpolation
3. **Targeting** as a pure function (TECH_DESIGN §9):
   - standing players only
   - a **taunt override hook** (used by prompt 11)
   - stickiness toward the current target
   - re-evaluated every 0.5 s
4. **States:** Spawn → Chase → Windup → Attack → Recover, plus Stagger and Dead.
   - Windups are synced and visible on every peer: a flash, plus `play_action(&"attack_windup")`.
   - Melee attacks deal damage on the host with an overlap check at the swing moment. Dodge i-frames avoid it.
5. **Lab Intern behavior:**
   - It runs at its target in loose packs and swats with its clipboard (0.5 s windup, 1.8 m reach).
   - 20% of interns do the **panic run** for 2 s after spawning.
   - Weak spot: the head ×2.
6. **Death:**
   - The host frees the enemy after a death state.
   - Every peer plays a placeholder **cartoon poof** (flat puffs and confetti, pooled).
   - Emit `Events.enemy_killed`. Money comes in prompt 10.
7. **Enemy spawning:** a MultiplayerSpawner under `World/Enemies`, with a `net_id` naming scheme of `E<id>`.
8. **Placeholder visual** following ART_BIBLE §7: a round body, an oversized white coat, big glasses, a clipboard, toon and outline. Procedural motion: a panicky run bob with flailing arms, a windup raise, a swat, a hit flinch. Add 3 skin-tone variants.
9. **Test arena** `test_enemies.tscn`: the combat test scene with a baked navmesh, obstacles and a ramp up to a platform.
10. **Debug commands:** spawn N interns, kill all, toggle AI, show the navmesh.
11. **Performance check:** spawn 30 interns while a host and a client are connected. Report the FPS and bandwidth from the F1 panel in PROGRESS.md. If it's below budget (TECH_DESIGN §15), stagger the path updates and fix any hotspots.
12. **Unit tests:** target selection (nearest, stickiness, taunt override, ignoring downed players) and the Brain's state transitions as pure logic where possible.

## Done when
- [ ] The interns behave identically on host and client. Clients run no AI.
- [ ] 30 interns run within the performance budget, and the numbers are in PROGRESS.md.
- [ ] Tests pass, the headless check is clean, and you checked a screenshot of a pack of interns.

## Playtest (user)
1. Spawn 10, then 30 interns. Do they swarm in a fun way without stacking into a single blob?
2. Can you read the windup and dodge the swat?
3. Headshots versus body shots: do they feel different?
4. Co-op: do the interns split their attention between the players? Do they look smooth on the client?
5. Is the poof satisfying? (A placeholder is fine; polish comes in prompt 18.)
