# Progress

> Claude Code reads this first in every session and updates it at the end. Keep it under about 150 lines by summarizing older entries.

## Status
- Last completed prompt: **00** (next: **01**)
- Godot version: **4.7.2.stable.official** (`D:\Godot\Godot_v4.7.2-stable_win64_console.exe`)
- GUT version: **9.7.1** (from the official GitHub tag `v9.7.1`, in `addons/gut`)
- GodotSteam version: — (prompt 17). Compatibility checked in prompt 00: **GodotSteam GDExtension 4.24** (`v4.24-gde`, 2026-11-07, "Godot 4.4+", Steamworks 1.65) supports 4.7.2. Its module builds also list `g472`. GodotSteam moved to **Codeberg** (`codeberg.org/godotsteam/godotsteam`); the GitHub repos are archived.
- Git LFS: **yes**, for `*.blend *.glb *.png *.wav *.ogg *.ttf` (`.gitattributes`). Enabled with `git lfs install --local`. On another machine, run `git lfs install` once after cloning.
- Map 1 generator script still authoritative: —

## Done
- Docs written: GDD, ART_BIBLE, TECH_DESIGN, CLAUDE.md, prompts 00–20, templates.
- **00 Bootstrap**
  - `project.godot`: name, version 0.0.1, Forward+, 1920×1080 resizable, `canvas_items`/`expand`, 60 physics ticks, VSync on.
  - Input map with all 15 actions from TECH_DESIGN §8 and the GDD §4 keys. 3D physics layer names 1–9 from §7.4.
  - Folder layout from TECH_DESIGN §3 (empty folders hold a `.gitkeep`). `.gdignore` in `art_src/`, `docs/`, `prompts/`. `assets/README.md`.
  - Autoload stubs `Events`, `Debug`, `Net`, `Save`, `Audio`, `Game` declare the §4 API. Stubbed calls `push_error` with the prompt that implements them.
  - `CmdArgs` (`src/core/cmd_args.gd`): the shared parser for `--flag` / `--key=value` user args.
  - `Debug` screenshot tool: `--screenshot=<path> --frames=N` saves the viewport after N frames, then quits.
  - `src/main/main.tscn`: the "bootstrap OK" card with the Godot and game versions, in the ART_BIBLE §11 UI colors.
  - `tools/check_project.gd`: the headless check (import, error pass, warning pass).
  - Tests: `tests/unit/test_sanity.gd` (GUT runs, input actions, layer names, tick rate), `tests/unit/test_cmd_args.gd`, `tests/smoke/test_boot.gd` (main scene, 300 frames, no errors or orphans). 8/8 pass.
  - `.gitignore`, `.gitattributes` (LF normalization + LFS), `.gutconfig.json`.

## Decisions and deviations from the docs
- **Warnings:** `untyped_declaration` is set to *warn*, so the check enforces hard rule 4 (typed everything). Addons are excluded (Godot 4.7 `directory_rules`, `res://addons` = ignore).
- **Headless check:** Godot's `--import` doesn't parse scripts, and GDScript only reports warnings while a debugger (`-d`) is active. The local debugger also stops forever on a parse error. So `tools/check_project.gd` runs each step as a child process and only runs the `-d` warning pass once the error pass is clean.
- **Keyboard bindings use physical keycodes**, so WASD and the other keys stay in place on AZERTY and other layouts. Key prompts in the HUD (prompt 04+) must show the label via `DisplayServer.keyboard_get_label_from_physical()`.
- **Signal-bus signals** in `Events` and `Net` are wrapped in `@warning_ignore_start("unused_signal")`, since they're emitted by other classes.
- Small API additions beyond TECH_DESIGN §4: `Game.state_changed(from, to)` and the `Game.State` enum; `Debug.command_names()`. `Net.peer_ids()` returns `PackedInt32Array`.
- Autoload order: Events, Debug, Net, Save, Audio, Game.

## Known issues
- On a 1080p monitor the 1920×1080 window doesn't fit with its title bar, so the OS clamps it (screenshots come out 1920×1055). Window mode and size settings arrive in prompt 16.
- `main.tscn` has no `uid=` yet. The editor adds one the first time it saves the scene (harmless churn).

## Needs tuning / playtest notes
_(values that still need testing; the user's feedback)_

## Art status
| Asset | Status |
|---|---|
| test_subject_01 (+ brine_blaster, face atlas) | placeholder |
| lab_intern | — |
| senior_scientist | — |
| sentrybot | — |
| goo_blob / goo_blob_mini | — |
| security_turret | — |
| sanitron_3000 | — |
| Map 1 modular kit | — |
| UI, fonts | — |
| VFX sprite sheets | — |
| Audio | — |
