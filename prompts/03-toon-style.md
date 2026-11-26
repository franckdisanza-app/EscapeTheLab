# 03: The look: toon shaders, outline, lab lighting

**Milestone:** M1 Core feel · **Depends on:** 02

## Goal
Lock in the visual style before any art production starts:
- **hand-drawn characters**: flat color, one shadow band, a thick wobbly outline
- **a toy-like lab environment**: soft, lit, no outlines

The result is a style test scene that you and I approve together.

## Read first
- `docs/ART_BIBLE.md` §1–4, §5.2, §6, §9, §12.8
- `docs/TECH_DESIGN.md` §11.2–11.3, §14 (screenshots)

## Build
1. **Shaders** in `src/shaders/`, following TECH_DESIGN §11.2:
   - `toon.gdshader`: a custom `light()` with one hard shadow band and a cool hue-shifted shadow tint, no specular, a `flash` uniform, and albedo from a texture or a color.
   - `outline.gdshader`: an inverted-hull `next_pass` with an approximately constant on-screen width (3–4 px at 1080p for a player about 3.5 m from the camera), a distance clamp, a subtle noise wobble on the width, and the color `#1B1A1F`.
   - `face_atlas.gdshader`: a 4×2 atlas with a `cell` uniform. For the placeholder, generate a simple 8-cell face texture in code: eyes and mouth from circles and arcs, with cells that read as different expressions.
   - `vial_fill.gdshader`: the liquid level. Not used until prompt 05.
2. **Shared materials and a helper.**
   - Put shared materials in `src/shaders/materials/`.
   - Add a helper, for example `ToonMaterials.apply(node, palette)`, that applies toon and outline materials to a placeholder visual so every future placeholder looks the same.
3. **Apply the look** to the Test Subject #1 placeholder (P1 and P2) and give it the face atlas. Wire up `set_expression`.
4. **Environment:** `src/env/default_environment.tres` per TECH_DESIGN §11.3, plus a reusable lighting rig scene: a soft skylight-style directional light and warm hanging-lamp omni lights.
5. **Style test scene** `src/test_scenes/test_style.tscn`:
   - A lab corner built from primitives in the **Map 1 palette** (ART_BIBLE §3.2): off-white walls with mint panels, the lilac-gray floor with a yellow lane line, a hazard-stripe band (a shader or generated texture, no image files), a shelf of jars, crates and a lamp.
   - Test Subject #1 (P1 and P2) idling.
   - A primitive "intern-like" enemy placeholder, to check characters against the environment.
   - Keys: 1–8 cycle the face cells, F toggles flash, and an orbit camera.
6. **Exposed tuning.** Put every look parameter (outline width, wobble, shadow threshold and tint, environment settings) on resources so they can be tweaked in the inspector. Write the final values into ART_BIBLE §4 once I approve.
7. **Screenshots:** take 3 (wide, mid, close-up of the face). Look at them yourself and compare them with ART_BIBLE §2–4 before showing me.

## Out of scope
VFX, UI style, the final map.

## Done when
- [ ] The characters clearly read as "drawn" against a softly lit 3D environment.
- [ ] The outline stays continuous on the placeholder: no gaps at the limbs and no exploding hull at the corners.
- [ ] Every outline and shading parameter can be tweaked in the inspector. The headless check is clean.
- [ ] You've looked at the 3 screenshots.

## Playtest (user)
1. Open `test_style.tscn` and orbit around. Put your reference screenshots side by side with it. Is this the feel you want?
2. Tweak the outline width, wobble and shadow band in the inspector until you like them, then tell Claude Code the values to lock in.
3. Check the outline at a distance (20 m and more). It shouldn't turn into a black blob.
4. When you approve, the style is locked. Start modeling Test Subject #1 (ART_BIBLE §15).
