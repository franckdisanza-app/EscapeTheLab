# assets/

This folder holds **your exported art**: models, textures, fonts and audio. It belongs to you.
Claude Code never edits files here, apart from Godot `.import` settings.
Its own placeholders live in `src/`.

Full rules: `docs/ART_BIBLE.md` §12.

## Folders and names (ART_BIBLE §12.3)
- One folder per asset: `assets/<category>/<asset_id>/<asset_id>.glb`
- Categories: `characters`, `enemies`, `bosses`, `weapons`, `env`, `props`, `vfx`, `ui`, `fonts`, `audio`
- Textures sit next to their asset: `<asset_id>_albedo.png`, plus an optional `_albedo_p2.png`, `_emission.png` and `_face.png`
- Asset ids are lowercase snake_case, for example `test_subject_01`, `brine_blaster`, `lab_intern`, `env_wall_4x4`, `prop_crate_m`
- Blender sources (`.blend`) go in `art_src/`, not here. Godot ignores `art_src/`.

## Export (ART_BIBLE §12.1–12.2)
- 1 Blender unit = 1 m. Characters face −Y in Blender. Origin on the ground between the feet. Apply all transforms.
- glTF Binary (`.glb`), +Y Up, Apply Modifiers on, export actions as animations, no cameras or lights.

When an asset is ready, run `prompts/templates/integrate-art.md` to swap it in.
