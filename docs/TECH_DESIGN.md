# Escape the Lab: Technical Design

> How the game is built. Claude Code follows this document. If the code needs to differ from it, update this document in the same session and say why in PROGRESS.md.

---

## 1. Engine and language

**Godot 4 (standard build, not .NET), with statically typed GDScript.**

Why Godot rather than Unreal for this project:
- **Claude Code writes all the code, so everything must be text.** In Godot, scenes (`.tscn`), resources (`.tres`), shaders, input maps and project settings are all text files. Claude Code can build and wire up nearly everything end to end.
  - In Unreal, Blueprints, materials, input assets, UI widgets and animation blueprints are binary `.uasset` files. You would do a lot of editor work by hand, and C++ build times slow every iteration.
- **The look comes from shaders and art direction, not engine power.** A toon shader, an outline and soft lighting are all achievable in Godot.
- **Multiplayer is covered.** Godot's high-level multiplayer (spawners, synchronizers, RPCs) is enough for 2-player co-op, and GodotSteam adds Steam lobbies and P2P networking.
- **Tooling:** the editor is small, startup is instant, and Blender's glTF files import directly.

---

## 2. Versions and add-ons

| Item | Choice |
|---|---|
| Godot | Latest stable 4.x that has a matching **GodotSteam GDExtension** release. It's pinned in prompt 00 and recorded in PROGRESS.md. |
| Renderer | Forward+ |
| Unit tests | **GUT** (Godot Unit Test), in `addons/gut` |
| Steam | **GodotSteam GDExtension** and its Steam multiplayer peer, added in prompt 17 |
| Other add-ons | none without asking the user |

---

## 3. Project layout

The repo root **is** the Godot project. Code is organized by feature: each feature folder holds its scenes and scripts together.

```
/
├─ project.godot, CLAUDE.md
├─ addons/          gut/, godotsteam/ (from prompt 17)
├─ art_src/         .blend files and other sources (the user's)   [.gdignore]
├─ assets/          the user's exported art: characters/ enemies/ bosses/ weapons/ env/ props/ vfx/ ui/ fonts/ audio/
├─ data/            tuning data (.tres): characters/ weapons/ abilities/ enemies/ bosses/ waves/ maps/ upgrades/ achievements/ barks/
├─ docs/            GDD, TECH_DESIGN, ART_BIBLE, PROGRESS               [.gdignore]
├─ prompts/         the build prompts                                   [.gdignore]
├─ src/
│  ├─ autoload/     events.gd, net.gd, game.gd, save.gd, audio.gd, debug.gd
│  ├─ core/         components (health, hurtbox, stats), state machine, pooling, math utilities
│  ├─ player/       player scene, controller, camera, input, revive
│  ├─ characters/   test_subject_01/ (visual scenes, ability scripts)
│  ├─ weapons/      weapon component and the Brine Blaster
│  ├─ abilities/    ability framework
│  ├─ enemies/      base/, lab_intern/, senior_scientist/, goo_blob/, sentrybot/, security_turret/
│  ├─ bosses/       sanitron_3000/
│  ├─ hazards/      laser_grid/, puddles/
│  ├─ waves/        wave_director, run_state, spawn points
│  ├─ maps/         kit/ (placeholder modular pieces), map_01_specimen_storage/
│  ├─ projectiles/
│  ├─ pickups/
│  ├─ ui/           hud/, menus/, theme/, widgets/
│  ├─ shaders/      toon, outline, face_atlas, plus materials/
│  ├─ env/          default_environment.tres, lighting rig scenes
│  ├─ vfx/
│  ├─ main/         main.tscn (entry point), world.tscn
│  └─ test_scenes/  test_movement, test_style, test_combat, test_enemies, …
├─ tests/           unit/, smoke/
├─ tools/           generator scripts and build scripts
└─ build/           exported builds (git-ignored)
```

**Placeholders.** Placeholder visuals made by Claude Code live in `src/**` (for example `lab_intern_visual_placeholder.tscn`). `assets/` belongs to the user.

---

## 4. Autoloads (singletons)

| Name | Job | Key API |
|---|---|---|
| `Events` | global signal bus. Use it only for cross-cutting events: achievements, UI, audio, barks. | `enemy_killed(enemy_id, killer_peer, pos)`, `player_damaged(peer, amount)`, `player_downed(peer)`, `player_revived(peer)`, `perfect_reload(peer)`, `wave_started(n)`, `wave_cleared(n)`, `boss_phase_changed(phase)`, `money_awarded(peer, amount, reason)`, `run_ended(won)` |
| `Net` | the session and transport layer (§6) | `start_solo()`, `host_enet(port)`, `join_enet(addr, port)`, `host_steam()`, `join_steam(lobby_id)`, `leave()`, `is_host()`, `local_id()`, `peer_ids()`, `get_player_info(peer)`; signals `peer_joined`, `peer_left`, `session_started`, `session_ended(reason)` |
| `Game` | the top-level state machine: `TITLE`, `HUB`, `LOADING`, `IN_RUN`, `RESULTS` | `goto(state)`, `start_run(map_id)`, `current_run` |
| `Save` | the local save file and settings (§12) | `money`, `get_upgrade_level(char, node)`, `buy_upgrade(...)`, `bank_run(...)`, `achievements`, `settings` |
| `Audio` | named sound events; a missing file plays nothing | `play(event, pos = null)`, `play_ui(event)`, `music(track)` |
| `Debug` | the F1 debug menu, cheats and the screenshot tool. Active in debug builds only. | `register_command(name, callable)`, `god_mode`, … |

---

## 5. Data (custom Resources in `data/`)

All tuning values live here. Every Resource is a typed `class_name` script in `src/**`, saved as `.tres` files under `data/`.

| Resource | Holds |
|---|---|
| `CharacterData` | id, display name, player scene and visual scene, base `StatBlock`, `WeaponData`, abilities, `UpgradeTree`, unlock achievement |
| `StatBlock` | a dictionary of named float stats (§7.3) |
| `WeaponData` | damage, fire rate, magazine size, reload time, active-reload window, fumble time, Showoff bonus, falloff, spread |
| `AbilityData` (one subclass per ability) | id, name, icon, cooldown, input action, plus ability-specific parameters |
| `EnemyData` | id, scene, HP, speed, damage, reward, weak-spot multiplier, front armor, attack parameters, spawn-point types, snack drop chance |
| `BossData` | HP, co-op multiplier, phase thresholds, per-attack parameters |
| `WaveSet` / `WaveData` | the list of waves (enemy id and count, active hazards, HP multiplier), alive caps, co-op multipliers, break length, heal percentage, wave bonus |
| `MapData` | id, name, scene, `WaveSet`, next map (null in the demo) |
| `UpgradeTree` / `UpgradeNode` | node id, name, description, icon, max level, costs, `requires_all`, `requires_any`, modifiers per level, special flags (for example `second_brine`) |
| `AchievementData` | id, name, description, stat key, target, reward |
| `BarkSet` | trigger, lines, chance, cooldown |

---

## 6. Networking

### 6.1 Model
- The **host is the server** (peer id 1). The game supports 2 players at most.
- **Solo is a host with no clients.** Solo runs on Godot's `OfflineMultiplayerPeer`, where `multiplayer.is_server()` is true, so solo and host share **one code path**. (If something misbehaves offline, fall back to a local ENet server that refuses connections, and note it in PROGRESS.md.)
- The guiding rule: **if it changes game state, it happens on the host.** Clients send requests; the host decides.
- This is co-op between friends, so the client is trusted for its own movement and aiming. The host only sanity-checks.

### 6.2 Who decides what (authority)
| Thing | Authority |
|---|---|
| Own player's movement, rotation, aim, animation state | the owning peer (client or host) |
| Own player's hit detection (a hitscan raycast) | the owning peer; the host validates (§6.5) |
| Player health, downed and dead state, revives | host |
| Enemies (AI, movement, health, death), boss | host |
| Waves, spawning, hazards, pickups, money awards, run state | host |
| Ability effects (puddles, taunt, buffs) | host (after a client request) |
| Cosmetic effects (VFX, sounds, damage numbers) | local, triggered by RPCs or synced state |

### 6.3 The player is split by authority
```
Player (CharacterBody3D)        authority = owning peer
├─ Visual (CharacterVisual)     plays animations from synced state
├─ CameraRig                    only exists or is enabled on the owner
├─ PlayerInput                  only enabled on the owner (or a bot, §13)
├─ OwnerSync (MultiplayerSynchronizer)   position, rotation, aim pitch, locomotion and action state, about 30 Hz
└─ HostState (Node)             authority = 1 (host)
   ├─ HealthComponent
   └─ HostSync (MultiplayerSynchronizer) hp, max_hp, downed, dead, buffs
```
Player node names are `Player_<peer_id>`, so node paths match on every peer.

### 6.4 Replication
- Players, enemies, projectiles and pickups are spawned by **MultiplayerSpawner**s under `World/Players`, `World/Enemies`, `World/Projectiles` and `World/Pickups`.
  - Spawning uses a custom `spawn_function` that receives a data dictionary: type id, network id, position, extra data.
- **Enemies:**
  - The host assigns each one an increasing `net_id` and names the node `E<net_id>`.
  - A synchronizer sends position, yaw, state id, hp_ratio and target peer at about 20 Hz.
  - Clients **don't run AI**: the Brain node is disabled when `not is_multiplayer_authority()`.
- **Remote movement:** remote transforms are interpolated over a buffer of about 100 ms. Never snap them.
- **Projectiles are deterministic.**
  - The host sends one spawn message (type, id, origin, velocity, gravity, spawn time).
  - Every peer simulates the flight for visuals.
  - Only the host checks hits; it sends `projectile_hit(id, pos)` to despawn the projectile and play its effects.
- **Forces on client-owned players** (knockback, the boss vacuum pull, slippery foam):
  - **One-off forces:** the host sends `apply_impulse(vec)` to the owning peer.
  - **Areas that last** (vacuum, puddles) are replicated nodes. The owning client checks them locally every physics frame.

### 6.5 RPC patterns and hit reporting
- Client → host requests: `@rpc("any_peer", "call_local", "reliable")`. The host always checks `multiplayer.get_remote_sender_id()`.
- Host → everyone cosmetic events: `@rpc("authority", "call_local", "unreliable")`.
- **Shooting:**
  1. The shooter raycasts locally and immediately shows the tracer, hit marker and a predicted damage number.
  2. It sends `request_hit(enemy_net_id, hurtbox_kind, distance, shot_seq)` to the host.
  3. The host validates. The shooter must be alive and standing. A fire-rate budget per peer applies, with a small allowance. The target must exist and be alive. The distance must be within max range + 5 m.
  4. The host **recomputes the damage from its own copy of the shooter's stats** and applies it.
  5. Tracers for remote players are a cosmetic RPC.
- **Shot validation runs on the host with no special case:** a host shot follows the same path with `call_local`.

### 6.6 Session flow and loadouts
1. **Host:** `Net.host_*()` starts the session, then the Hub/Lobby opens.
2. **Client:** `Net.join_*()` connects. It sends `submit_loadout({character_id, palette, upgrades: {node_id: level}, display_name})`. The host stores it in `Net.player_info`.
3. **The host starts the run:** it sends `load_map(map_id)` to everyone. Each peer loads the map and replies `client_ready()`. The host spawns the players and the 5 s countdown begins.
4. **At run start the host builds each player's `StatBlock`** from the character's base stats plus that player's upgrades. The host trusts the client's upgrade levels; this is co-op.
5. **Run end:** the host sends `run_ended(won, stats)`. Every peer shows results and banks **its own** earnings locally. The session stays connected and both players return to the hub.
6. **No joining mid-run.** A third peer is rejected with a message.

### 6.7 Transports and dev testing
- **ENet** is for development: port 7777, localhost. Run two instances on one PC.
- **Steam** is for real play (prompt 17).
- Both transports sit behind the same `Net` API, so gameplay code never knows which one is in use.
- **Command-line arguments** (read in `Net` and `Debug` via `OS.get_cmdline_user_args()`):
  - `--solo`, `--host`, `--join=127.0.0.1`
  - `--bot`: the local player is driven by the debug bot (§13)
  - `--map=map_01`, `--wave=N`, `--god`
  - `--screenshot=path.png --frames=N` (§14)
- The window title shows the role and peer id. The second instance's window is offset so both are visible.

### 6.8 Disconnects
- **Client leaves mid-run:** the host continues solo. The client's player is removed. Scaling stays as it was for the current wave and drops to solo from the next wave on.
- **Host leaves:** the client shows "Host left the game," goes to the results screen as a loss, and banks what it earned.
- **Connection failures** show a friendly message and return to the title screen. They never crash.

---

## 7. Gameplay architecture

### 7.1 Components (composition over inheritance)
| Component | What it does |
|---|---|
| `HealthComponent` | hp and max_hp (from stats), `apply_damage(DamageInfo)`, `heal(amount)`. Signals `damaged`, `died`, `healed`. Only acts on the authority. |
| `Hurtbox` (Area3D) | kind (`body`, `weak_spot`, `armor_front`) and a multiplier. It forwards hits to its owner's `HealthComponent`. |
| `StatsComponent` | holds a `StatBlock` plus active modifiers; `get_stat(&"name")` |
| `WeaponComponent` | fire, reload, active reload, spread; uses `WeaponData` and stats |
| `AbilityComponent` | the ability slots, cooldowns, and requests to the host |
| `StateMachine` / `State` | a small reusable FSM for enemies, the boss and player actions |

### 7.2 The damage pipeline
`DamageInfo` (a RefCounted): `amount`, `source_peer` (−1 = environment or enemy), `source_node`, `kind` (`bullet`, `explosion`, `melee`, `hazard`, `projectile`), `hurtbox_kind`, `position`, `direction`, `knockback`.

The damage math is a **pure static function** in `src/core/damage_calc.gd` and is unit-tested:
- falloff by distance
- the weak-spot multiplier
- the front-armor reduction (using the hit direction compared with the enemy's facing)
- the Showoff bonus
- damage-taken reduction (Big Dill Energy)

### 7.3 Stats and modifiers
- Stats are `StringName` keys, for example `max_hp`, `move_speed`, `aim_move_speed`, `dodge_cooldown`, `damage_mult`, `fire_rate_mult`, `mag_size`, `reload_time_mult`, `showoff_bonus`, `damage_taken_mult`, `ability_1_cooldown_mult`, `ability_2_duration`, `intermission_heal_mult`, …
- A modifier is `{stat, op: ADD | MULT, value, source}`.
- **Final value = (base + sum of ADD values) × (1 + sum of MULT values).**
- Upgrades add permanent modifiers at run start. Buffs add temporary modifiers with a `source` id, which is how they're removed.

### 7.4 Physics layers
| # | Name | Used by |
|---|---|---|
| 1 | `world` | static level geometry, the camera spring arm |
| 2 | `player` | player bodies |
| 3 | `enemy` | enemy bodies. **Enemies don't collide with each other**; they use navigation avoidance instead. |
| 4 | `player_hurtbox` | Area3D shapes on players |
| 5 | `enemy_hurtbox` | Area3D shapes on enemies, including weak spots |
| 6 | `projectile` | enemy projectiles |
| 7 | `hazard` | lasers, puddles, foam, the vacuum area |
| 8 | `pickup` | Brine Snacks |
| 9 | `interact` | revive zones, doors |

### 7.5 Projectiles
- They are pooled. They're simulated as kinematic arcs or lines, not physics bodies.
- The host does shape casts against `player_hurtbox` and `world`.
- Visuals come from the projectile's visual scene.

---

## 8. Player, camera and aiming

- **Input actions:** `move_forward`, `move_back`, `move_left`, `move_right`, `fire`, `aim`, `reload`, `dodge`, `jump`, `ability_1`, `ability_2`, `interact`, `swap_shoulder`, `pause`, `debug_menu`. The default keys are in GDD §4.
- **`PlayerInput`** gathers each frame into a `PlayerInputFrame` struct (move vector, look delta, buttons). The controller only reads that struct, so the debug bot can feed it the same way.
- **Movement:** a `CharacterBody3D` with snappy acceleration. The character **always faces the camera's yaw** (strafe locomotion). Dodge, jump and air control follow GDD §5.2.
- **Camera:**
  - A `SpringArm3D` (collides with `world`) plus a `Camera3D`.
  - Shoulder offset about (0.55, 1.55, 0), arm length 3.2 m. While aiming: arm 2.0 m and FOV 70 → 50.
  - Pitch clamped between −60° and +70°. Mouse sensitivity comes from the settings.
  - Light positional smoothing, no rotational lag.
  - V swaps the shoulder.
- **Aiming:**
  1. Cast a ray from the camera center up to 100 m to find the aim point. Exclude the player's own body.
  2. Cast the real shot from the muzzle toward the aim point. If world geometry is in the way, the shot hits that instead. This stops shots from passing around corners.
- **Mouse:** captured while playing and released for menus and pause.

---

## 9. Enemy AI

- A `NavigationRegion3D` with a baked navmesh, including links for the catwalk stairs and ramp. Each enemy has a `NavigationAgent3D` with avoidance on.
- **Brain** is a state machine that runs **on the host only**: `Spawn → Chase → Windup → Attack → Recover`, plus `Stagger`, `Taunted` and `Dead`. Ranged enemies add `Reposition`.
- **Targeting** is a pure function (unit-tested), re-evaluated every 0.5 s:
  - Only standing players count.
  - A taunting player within its radius always wins.
  - Otherwise the nearest player wins, with a small "stickiness" bonus for the current target so enemies don't flip-flop.
- **Telegraphs:** every attack has a windup that's visible on every peer, driven by the synced state id.
- **Performance:**
  - Path updates are staggered (about 5 Hz per agent, spread across frames).
  - Animation and visuals update at a lower rate when off screen.

---

## 10. Waves, run state and money flow

- **`WaveDirector`** (host only) reads the map's `WaveSet`.
  - It runs a spawn queue: groups of 2–5 every 1–2 s, respecting the alive cap.
  - It chooses spawn points by type, excluding points within 10 m of a player, with a fallback to the furthest point.
  - It turns hazards on and off for each wave.
- **`RunState`** (host authority, synced):
  - `map_id`, `wave`, `phase` (`COUNTDOWN`, `WAVE`, `INTERMISSION`, `BOSS`, `WON`, `LOST`), `enemies_remaining`, `phase_time_left`, `boss_hp_ratio`
  - Per-peer `run_money`, `kills`, `perfect_reloads`, `damage_taken`
- **Money:** on a kill, the host adds the reward to **every** peer's `run_money` and sends a cosmetic `money_popup` RPC. Wave bonuses work the same way.
- **Banking:** each peer saves its own `run_money` on the results screen.
- **Co-op scaling** applies at the start of each wave, using the number of peers connected at that moment.

---

## 11. Visuals

### 11.1 The CharacterVisual contract
Gameplay code **never** touches meshes or AnimationPlayers. Each player, enemy and boss scene instances a visual scene that extends `CharacterVisual` (Node3D):

```gdscript
func set_locomotion(local_velocity: Vector3, grounded: bool, aiming: bool) -> void
func set_aim_pitch(pitch_rad: float) -> void
func play_action(action: StringName) -> void   # &"shoot", &"reload", &"reload_perfect", &"reload_fumble", &"dodge", &"jump", &"land", &"throw", &"taunt", &"hit", &"attack_windup", &"attack", &"stagger", &"death", …
func set_state_flag(flag: StringName, on: bool) -> void  # &"downed", &"reviving", &"aiming", &"taunting", &"vacuum_open"
func set_expression(cell: int) -> void
func set_palette(variant: int) -> void          # 0 = P1, 1 = P2
func flash(color: Color, duration: float) -> void
func get_socket(socket_name: StringName) -> Node3D  # socket_muzzle, socket_hand_r, socket_head_top, …
```

- **Placeholder visuals** implement this with tweens and procedural motion.
- **Final visuals** (from the user's art) implement it with an `AnimationTree`:
  - lower body: a strafe blend space
  - upper body: a one-shot layer filtered to the spine and arms
  - clip names exactly as in ART_BIBLE §13
- **Swapping art = changing which visual scene is referenced in `CharacterData` / `EnemyData`.**

### 11.2 Shaders (`src/shaders/`)
- **`toon.gdshader`**
  - A custom `light()` that produces a flat base plus one hard shadow band.
  - Parameters: shadow threshold, softness, shadow tint (cool hue shift).
  - No specular. Includes a `flash` uniform for hit flashes. Takes either an albedo texture or a color.
- **`outline.gdshader`**
  - Used as a `next_pass`. It's an inverted hull (`cull_front`, unshaded) that extrudes vertices along their normals.
  - The width is roughly constant in screen space, with a clamp by distance.
  - A subtle noise wobble on the width. Color `#1B1A1F`.
- **`face_atlas.gdshader`**: a 4 × 2 atlas with a `cell` uniform (used for faces and the boss LED screen).
- **`vial_fill.gdshader`**: drains the brine liquid to `fill` (0–1).
- Shared materials live in `src/shaders/materials/`. Environment meshes use `StandardMaterial3D`.

### 11.3 Environment and lighting
`src/env/default_environment.tres`:
- Filmic or AgX tonemapping
- SSAO on
- Mild glow for emissives
- Saturation about 1.1
- Subtle depth fog

Lighting is one soft directional "skylight" plus practical omni lights. The boss fight adds pulsing red emergency lights.

### 11.4 VFX and pooling
- Effects are flat-shaded `GPUParticles3D` or `Sprite3D` sheets (billboards), with decals for splats and puddles.
- Everything that spawns often is **pooled**: tracers, hit effects, damage numbers, decals and projectiles.
- Decals are capped at about 60 and the oldest fade out first.

---

## 12. Save data and settings

- **Save file:** `user://save.json`.
  - Writes are atomic: write `save.json.tmp`, then rename it. Keep the previous file as `save.json.bak`.
  - If the file is corrupt or unreadable, load the backup. If that also fails, start fresh and log a warning. Never crash.

```json
{
  "version": 1,
  "money": 0,
  "characters": { "test_subject_01": { "unlocked": true, "upgrades": { "pickled_rounds": 2 } } },
  "achievements": { "too_cool": { "unlocked": false, "progress": 12 } },
  "stats": { "total_kills": 0, "perfect_reloads": 0, "best_wave": 0, "runs": 0, "boss_kills": 0 }
}
```

- Migrations are keyed by `version`.
- **Settings file:** `user://settings.cfg` (a ConfigFile). It holds mouse sensitivity, invert Y, FOV, volumes, window mode, VSync, render scale, damage numbers on/off and screen shake amount.

---

## 13. Debug tools (debug builds only)

**F1 menu:**
- god mode, infinite ability cooldowns, one-hit kills
- kill all, spawn an enemy by type at the crosshair
- skip to wave N, start the boss, toggle hazards
- +$1000, reset the save
- toggle AI, show the navmesh, show hurtboxes
- network stats (ping, bytes/s)
- a slow-motion toggle (in solo only)

**Debug bot** (`--bot`): replaces `PlayerInput` with a simple bot that wanders the navmesh, looks at the nearest enemy and shoots. Run it as the client to test co-op alone.

---

## 14. Testing and verification

| Layer | How | What |
|---|---|---|
| Unit tests (GUT) | `tests/unit/test_*.gd`, run headless | damage math, stats and modifiers, targeting, active-reload timing, the wave spawn queue and scaling, the economy and upgrade rules, save round-trips and corruption recovery, achievement progress |
| Smoke test | `tests/smoke/`: boot the main scene headless for 300 frames | no errors and no orphan nodes |
| Headless check | the command in CLAUDE.md | scripts parse, imports succeed, no warnings |
| Screenshot | run a scene **windowed** with `--screenshot=<path> --frames=N`. `Debug` saves the viewport image after N frames and quits. Claude Code opens the PNG. | visual and shader work, the HUD, map overviews |
| Co-op | two instances (`--host` and `--join`), optionally with `--bot` | every networked feature |
| Playtest | the user, using each prompt's checklist | feel, fun, bugs |

---

## 15. Performance budget

- **60 FPS at 1080p** on a mid-range GPU (GTX 1660 / RX 5600 class), in the worst case: co-op wave 10 with every hazard active.
- At most 35 enemies alive, up to about 60 active projectiles and puddles combined, and at most 60 decals.
- No per-frame allocations in hot paths. Pool objects. Shadows only from the main light and the key practical lights.
- Network: at most about 64 KB/s per client.

---

## 16. Build and export

- **Export preset:** "Windows Desktop". Output to `build/windows/EscapeTheLab.exe`.
- **GodotSteam:** include the GDExtension libraries and `steam_api64.dll`.
- **Development:** a `steam_appid.txt` containing `480` (Valve's test app, "Spacewar") goes next to the exe. A public release needs its own Steam App ID; that's out of scope for the demo.
- **Version:** `application/config/version`, shown on the title screen.
- **Build script:** `tools/build_windows.ps1`.
