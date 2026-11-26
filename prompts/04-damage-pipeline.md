# 04: Damage pipeline, health, player HUD, debug menu

**Milestone:** M2 Combat · **Depends on:** 03

## Goal
The shared combat plumbing that everything else plugs into:
- health and hurtboxes, including weak spots
- `DamageInfo` and the damage math
- training dummies, damage numbers
- the player's health HUD
- the F1 debug menu

All of it host-authoritative.

## Read first
- `docs/TECH_DESIGN.md` §6.2–6.5, §7 (all of it), §11.4, §13
- `docs/GDD.md` §5.3 (falloff and weak spots), §6.2 (Sentrybot front armor)
- `docs/ART_BIBLE.md` §11 (HUD layout, damage numbers)

## Build
1. **Core types:**
   - `DamageInfo`.
   - `damage_calc.gd`: a pure static function covering falloff, the weak-spot multiplier, front armor using the hit direction against the facing, a damage-bonus multiplier and a damage-taken multiplier.
   - `HealthComponent` (acts only on the authority).
   - `Hurtbox` (Area3D: kind and multiplier).
2. **Player health:** `HostState/HealthComponent`, with `max_hp` taken from stats. HP is synced through `HostSync`. On damage, the player flashes and plays the `hit` action on every peer. Death or downed is a stub that just logs; prompt 12 implements it.
3. **Training dummy** (`src/test_scenes/props/training_dummy.tscn`):
   - Host-owned, with a body hurtbox and a head weak-spot hurtbox (×2). One variant has front armor (40% damage from the front) and a back weak spot (×3), to test the Sentrybot rules.
   - Spawned through a MultiplayerSpawner with a `net_id`.
   - It respawns 2 s after "dying."
   - Toon placeholder visual.
4. **Damage numbers:** pooled, and drawn on every peer through a cosmetic RPC.
   - White with an outline. Weak-spot hits are yellow and bigger; Showoff hits are tinted green.
   - They pop and wobble, then float up. Respect a setting toggle.
5. **HUD:** an HP bar with the face icon (the expression cell reacts to hits), and a partner HP bar in co-op. Place them per ART_BIBLE §11, using simple styling for now.
6. **The F1 debug menu** (the `Debug` autoload): a panel that other systems register commands into with `register_command`. Add these now:
   - god mode
   - damage myself by 10
   - spawn a dummy at the crosshair
   - show hurtboxes
   - the network panel from 02 moves into this menu
7. **Test scene** `test_combat.tscn`: `test_movement` plus a row of dummies at 10, 30 and 60 m, and an armored dummy.
8. **Unit tests:** `damage_calc` (every rule from GDD §5.3 and §6.2), `HealthComponent` (clamping, death signaled once, healing), and modifier interaction (`damage_taken_mult`).

## Rules
Only the host changes HP. Clients only ever *request* (shooting arrives in 05; for now, test through the debug commands, which run on the host).

## Done when
- [ ] Every rule in `damage_calc` is covered by a test, and the tests pass.
- [ ] Damage numbers and HP bars show correctly on both peers. (Check with two instances and the debug commands.)
- [ ] The headless check is clean.

## Playtest (user)
1. F1 → "damage myself by 10" on the client. The HP drops on both screens and the face reacts.
2. Toggle "show hurtboxes" and confirm the head and back hurtboxes sit where they should.
3. God mode stops the damage.
