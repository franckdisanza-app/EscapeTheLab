# 11: Abilities: Brine Bomb and Big Dill Energy

**Milestone:** M5 Character · **Depends on:** 10

## Goal
A data-driven ability framework, plus Test Subject #1's two abilities and his cocky barks. Build it so future characters can plug in their own abilities without touching the framework.

## Read first
- `docs/GDD.md` §5.4, §5.5 (barks)
- `docs/TECH_DESIGN.md` §5 (`AbilityData`), §6.2 (ability effects are decided by the host), §7.1, §7.3, §9 (taunt)
- `docs/ART_BIBLE.md` §6.5 (expressions), §10 (Brine Bomb, Big Dill Energy)

## Build
1. **Framework:**
   - The `AbilityData` base class, with `cooldown`, `input_action` and `icon`.
   - An `AbilityComponent` with 2 slots.
   - **The client predicts the cooldown UI and sends `request_activate(slot, params)`.** The host validates the cooldown and alive state, then runs the effect.
   - Cooldown multipliers come from stats (`ability_1_cooldown_mult`, …).
2. **Brine Bomb** (`data/abilities/brine_bomb.tres`, Q):
   - **Hold Q:** shows the arc and landing marker toward the crosshair (20 m maximum, local only). **Release:** throws.
   - The jar is a deterministic projectile (prompt 07's system).
   - **On impact:** 40 damage within 3 m, then a **brine puddle**: reuse prompt 07's puddle with 3 m radius, 4 s, 10 damage/s and a 40% slow, affecting **enemies only**.
   - Radius, damage and duration come from stats, so upgrades can change them later.
   - `play_action(&"throw")`.
3. **Big Dill Energy** (`data/abilities/big_dill_energy.tres`, E): for 6 s, with every value taken from stats:
   - temporary modifiers: `fire_rate_mult` +0.5, `damage_taken_mult` −0.3, and a "no ammo use" flag
   - a **taunt**: enemies within 15 m are forced onto him through the targeting hook from 06, refreshed while the ability lasts
   - visuals: the sunglasses flip down (`set_state_flag(&"taunting")` plus `play_action(&"taunt")`), expression cell 5, and a placeholder sparkle aura with speed lines
4. **HUD:** Q and E icons (placeholders) with a radial cooldown sweep, and a duration ring while Big Dill Energy is active.
5. **Barks:**
   - `data/barks/test_subject_01.tres` with the GDD §5.5 lines, including each line's chance and cooldown.
   - A `BarkPlayer` that listens to `Events` and shows the line as a subtitle with a "TS-001" label.
   - Barks only play for the local player's own character. They're rate-limited so they never spam, and PA lines take priority over barks.
6. **Debug:** an "infinite ability cooldowns" toggle.
7. **Unit tests:**
   - cooldown validation on the host
   - buff modifiers applied and then removed cleanly, even if the player is downed mid-buff
   - taunt overriding targeting
   - the bark rate limiter

## Done when
- [ ] Both abilities work for the host and the client, and every number comes from data and stats.
- [ ] Taunting a Sentrybot lets the partner shoot its back (test with the bot client or two instances).
- [ ] Tests pass and the headless check is clean. You checked a screenshot of Big Dill Energy active, with its HUD state.

## Playtest (user)
1. Brine Bomb a pack of interns. Is it satisfying? Does the slowing puddle matter?
2. Pop Big Dill Energy during wave 7. Does it feel like a power moment? Is a 30 s cooldown right?
3. Are the barks funny or annoying? Adjust how often they trigger.
