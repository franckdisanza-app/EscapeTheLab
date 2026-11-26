# 18: Juice pass: game feel, VFX and audio hooks

**Milestone:** M9 Polish · **Depends on:** 17

## Goal
Make every action feel great (pillar 1, "fast, punchy shooting") and set up the audio system so sounds can be dropped in by file name. **Every effect is local and cosmetic.** None of it changes game state or time on the host.

## Read first
- `docs/GDD.md` §1 (pillars)
- `docs/ART_BIBLE.md` §10, §11
- `docs/TECH_DESIGN.md` §4 (`Audio`), §11.4, §15

## Build
1. **Camera:**
   - Trauma-based **screen shake**, scaled by the setting.
   - A small **camera kick** per shot.
   - Short punch zooms on weak-spot kills and boss hits.
   - Shake from nearby explosions and the boss's charges.
2. **Hit feel:**
   - **Local hit-stop:** freeze only the **target's visual** for 40–60 ms on weak-spot hits. **Never** change `Engine.time_scale` during gameplay (it would break co-op).
   - Enemy flash and squash on hit. Knockback impulses on enemies, applied by the host and taken from data.
3. **VFX upgrade:** replace the placeholders following ART_BIBLE §10, keeping them flat and on twos, pooled and capped:
   - starburst muzzle flash, tracers, ink splat and star hits, a yellow ✦ on weak spots
   - death poof with confetti and coins flying to the HUD
   - goo splats and the Brine Bomb shatter
   - Big Dill Energy aura, heal "+" signs, revive ring, telegraph decals
   - foam bubbles, the boss death fountain
   - Where you generate placeholder textures, generate them in code. Keep the effects' scenes ready to accept the user's sprite sheets later (`assets/vfx/`).
4. **UI juice:**
   - Damage numbers pop and wobble. The HP bar shakes on damage, with a trailing "ghost" bar.
   - A low-HP vignette and heartbeat.
   - Bouncy wave and boss banners. The money counter rolls with a coin sound. The crosshair blooms.
5. **Audio system** (the `Audio` autoload):
   - Named events map to `assets/audio/sfx/<event>.ogg` (with numbered variants `<event>_1.ogg`, `<event>_2.ogg`, …). A missing file means silence and one warning per event in debug builds.
   - Random pitch and volume variation per event, 3D positional sound for world events, and voice limits per event (for example, at most 4 intern screams at once).
   - Buses: Master, Music, SFX, UI and Voice, wired to the settings.
   - **Music:** `menu`, `combat` and `boss` tracks from `assets/audio/music/`, crossfading. Combat intensity can follow the alive count later.
   - Write **`docs/AUDIO_EVENTS.md`** listing every event with a one-line description, so the user knows exactly which sounds to make or source.
   - Hook every event across the game: shots, reloads (perfect and fumble), dodges, hits, weak spots, deaths per enemy, abilities, PA beeps, UI clicks, money, banners, the boss's attacks.
6. **Performance:** re-run the worst-case check (wave 10, co-op, every hazard on) and keep within TECH_DESIGN §15.

## Done when
- [ ] Every effect is local and pooled, and the host's simulation is unaffected (verify co-op still matches).
- [ ] `docs/AUDIO_EVENTS.md` is complete, and the game runs with zero audio files present.
- [ ] Performance is within budget. The headless check is clean. You checked before and after screenshots.

## Playtest (user)
1. Play waves 1–5. Does shooting feel noticeably juicier than before? Is anything too much (shake, flashes)?
2. Set the shake to 0 and check that the game is still readable.
3. Drop one test `.ogg` file into `assets/audio/sfx/` named after an event and hear it play.
