# Template: integrate an art asset

Use it whenever a model or texture of yours is ready (any time after prompt 03).
**Fill in the brackets, then send:** "Run `prompts/templates/integrate-art.md` with the details below."

```
Asset id:        [e.g. test_subject_01 / lab_intern / env_wall_4x4]
Files:           [e.g. assets/characters/test_subject_01/test_subject_01.glb + _albedo.png + _albedo_p2.png + _face.png]
Replaces:        [the placeholder it replaces, e.g. test_subject_01_visual_placeholder.tscn]
Animations:      [which clips are included; which are still missing]
Notes:           [anything special: "rig is Rigify", "face is a separate mesh called face", …]
```

## Instructions for Claude Code
1. Read `docs/PROGRESS.md`, ART_BIBLE §12–13 and TECH_DESIGN §11.
2. **Check the files against the specs before integrating:** scale and orientation, triangle and texture budgets, socket names, smooth normals for outlines, animation names and loop suffixes, a separate face mesh, separate weak-spot parts. **Report every problem to me with how to fix it in Blender.** Don't work around a spec problem in code unless I say so.
3. Import settings (`.import`): materials → toon and outline (characters) or standard (environment), the face atlas, the P2 albedo variant, `-colonly` collision for environment pieces, and a bone map to Godot's humanoid profile for rigged characters.
4. **Characters and enemies:** create `<asset_id>_visual.tscn` implementing `CharacterVisual` with an `AnimationTree`:
   - lower-body locomotion blend
   - upper-body one-shot layer for the gun, reload and throw
   - the action and flag mapping exactly as TECH_DESIGN §11.1
   - if a clip is missing, fall back to the placeholder's procedural motion for that action, and list it in PROGRESS.md
5. Point `CharacterData` / `EnemyData` / the map at the new visual. **Gameplay code must not change.** If it has to, explain why first.
6. Refit the hurtboxes (head, battery, eye, dust bag…) and the name-tag and muzzle sockets to the new mesh.
7. **Environment kit pieces:** swap them into the map's kit scenes one for one, keeping their transforms. Re-bake the navmesh and re-run `test_map01_nav`.
8. Take screenshots comparing the placeholder and the new art in the same pose. Check the outline quality (gaps, spikes) and the readability against ART_BIBLE §3.
9. Run the headless check and the tests. Update the Art status table in PROGRESS.md.

## Playtest (user)
Play a wave with the new asset. Check the animations at every speed, the hit reactions, the outline from near and far, and that headshots and weak spots still land where you expect.
