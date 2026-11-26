# 00: Project bootstrap

**Milestone:** M0 Setup · **Before you run this:** install Godot 4 (standard build, not .NET) and Git.

## Goal
Create the Godot project skeleton that every later prompt builds on, and make sure you (Claude Code) can import, check, test and run it from the command line.

## Read first
- `docs/TECH_DESIGN.md` §2–5, §7.4, §8 (input actions), §14
- `docs/GDD.md` §1–2 (for context only)

## Build
1. **Godot executable.**
   - Find it (look for `Godot_v4*_win64_console.exe`). If you can't, ask me for the path.
   - Record the exact version.
   - Check that a **GodotSteam GDExtension** release exists for this exact version (we need it in prompt 17). If none does, tell me which Godot version to install instead, and stop.
2. **`project.godot`** at the repo root:
   - name "Escape the Lab", version `0.0.1`
   - Forward+ renderer
   - 1920×1080 window, resizable, stretch mode `canvas_items` / `expand`
   - 60 physics ticks per second, VSync on
3. **Folder layout** exactly as TECH_DESIGN §3, with a `.gdignore` in `art_src/`, `docs/` and `prompts/`. Put a short README.md in `assets/` explaining that it holds the user's exported art (ART_BIBLE §12.3).
4. **Input map** with every action from TECH_DESIGN §8 and the default keys from GDD §4.
5. **Physics layer names** from TECH_DESIGN §7.4.
6. **Autoload stubs** (`Events`, `Net`, `Game`, `Save`, `Audio`, `Debug`): typed, with a docstring and the public API from TECH_DESIGN §4 declared. Implement only what's needed to boot.
7. **`Debug` features now:**
   - The **screenshot tool** (TECH_DESIGN §14): `--screenshot=<path> --frames=N` saves the viewport to a PNG after N frames, then quits.
   - Command-line argument parsing shared with `Net`.
8. **`src/main/main.tscn`** as the main scene. It shows a label "Escape the Lab: bootstrap OK" and the Godot version.
9. **GUT:**
   - Install the latest release that supports this Godot version into `addons/gut`, from its official GitHub release. If the download fails, ask me to install it from the Godot AssetLib.
   - Add `tests/unit/test_sanity.gd` and a smoke test `tests/smoke/test_boot.gd` that loads the main scene for 300 frames.
10. **Git files:**
    - `.gitignore` for Godot 4: ignore `.godot/` and `build/`, but **keep** the `*.import` files.
    - `.gitattributes` with text normalization.
    - Ask me whether to set up **Git LFS** for `*.blend *.glb *.png *.wav *.ogg *.ttf`. If I say no, skip it and note that in PROGRESS.md.
11. **CLAUDE.md, Commands section:** replace every `TBD` with a command you have actually run successfully:
    - the headless import and check
    - running the unit tests
    - running the game
    - taking a screenshot
    - For "two instances", write the command shape and note "args arrive in prompt 02."
12. **`docs/PROGRESS.md`:** fill in the Status section (Godot version, GUT version, LFS yes or no).

## Out of scope
Any gameplay. Any shaders.

## Done when
- [ ] The headless import and check finish with no errors or warnings.
- [ ] GUT runs, with 2 tests passing (sanity and smoke).
- [ ] The screenshot command produces a PNG showing the label. Open it and check.
- [ ] Every command in CLAUDE.md has been run successfully.

## Playtest (user)
1. Open the project in the Godot editor and press F5. The label appears.
2. Check that Project Settings → Input Map lists all the actions, and that Layer Names → 3D Physics are named.
