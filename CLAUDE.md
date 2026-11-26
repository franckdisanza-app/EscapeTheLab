# Escape the Lab: instructions for Claude Code

A third-person horde shooter for 1–2 players (co-op): a pickle with human limbs escapes a lab.
Built in Godot 4 with typed GDScript. **You write all the code. The user makes all the art.**

## Docs (read only the sections a prompt points you to)
- `docs/PROGRESS.md`: current state, deviations from the docs, known issues. **Read it at the start of every session.**
- `docs/GDD.md`: what the game is (rules, numbers, content)
- `docs/TECH_DESIGN.md`: how it's built (architecture, networking, conventions)
- `docs/ART_BIBLE.md`: how it looks, plus asset specs. Placeholders must follow it.
- `prompts/`: the build plan, run in order, one prompt per session

## Commands
All of these were run successfully in prompt 00, in PowerShell from the repo root. Define `$godot` first.
In Git Bash, use `"/d/Godot/Godot_v4.7.2-stable_win64_console.exe"` in place of `& $godot`.
- Godot executable (4.7.2): `$godot = "D:\Godot\Godot_v4.7.2-stable_win64_console.exe"`
- Headless check (import + parse + warnings): `& $godot --headless --path . -s res://tools/check_project.gd`
  - Runs `--import`, then loads every script, scene, resource and imported asset twice: once for errors, once with `-d` for GDScript warnings. Exit code 0 and `check: ALL OK` means clean.
- Unit tests (GUT): `& $godot --headless --path . -s res://addons/gut/gut_cmdln.gd`
  - Reads `.gutconfig.json` (runs `tests/unit` and `tests/smoke`). Exit code 1 on any failure.
- Run the game: `& $godot --path .`
- Two instances (host + client): `Start-Process $godot -ArgumentList '--path . -- --host'; Start-Process $godot -ArgumentList '--path . -- --join=127.0.0.1'`
  - Both windows launch now. The `--host` / `--join` args arrive in prompt 02.
- Screenshot of a scene: `& $godot --path . res://src/main/main.tscn -- --screenshot=build/screenshots/main.png --frames=30`
  - Must run windowed (not `--headless`). The path is relative to the repo root; `build/` is git-ignored. Then open the PNG with Read.
- User args go after `--` (`++` works too). They are parsed by `CmdArgs` (`src/core/cmd_args.gd`).

## Hard rules
1. **Every gameplay feature works solo, as host and as client.** Anything that changes game state runs on the host (TECH_DESIGN §6). Test networked features with two instances.
2. **No gameplay numbers in code.** Tuning values live in Resources under `data/` (TECH_DESIGN §5).
3. **Visuals are separate from logic.** Gameplay code talks to a `CharacterVisual` (TECH_DESIGN §11.1) and never to meshes or AnimationPlayers. Then the user's art can replace placeholders without code changes.
4. **Typed GDScript everywhere:** typed variables, typed arrays, return types. snake_case file names, PascalCase `class_name`. Prefer signals over polling. Leave no warnings behind.
5. **Stay in scope.** Don't build features from later prompts. If the docs disagree with each other or with the code, stop and ask.
6. **`assets/` and `art_src/` belong to the user.** Never edit them, apart from Godot `.import` settings. Your placeholders live in `src/`.
7. **No new add-ons** beyond TECH_DESIGN §2 without asking.

## Session workflow (every prompt)
1. Read `docs/PROGRESS.md` and the doc sections the prompt lists.
2. Post a short plan (5–10 lines), then build.
3. Run the headless check and the unit tests. Fix anything you broke.
4. For visual work, take a screenshot with the screenshot command and look at it before calling the work done.
5. Update `docs/PROGRESS.md` with:
   - what's done
   - deviations from the docs, and why
   - known issues
   - values that need playtesting

   Keep the file under about 150 lines by summarizing older entries.
6. Give the user the prompt's **Playtest** checklist. Fix whatever they report in this same session. When they confirm it works, commit with the message `NN: <summary>`.
