# Build prompts: how to use them

21 prompts take *Escape the Lab* from an empty repo to a playable co-op demo. Each prompt is sized for **one Claude Code session**: large enough to produce something you can playtest, small enough to stay focused and keep token use reasonable.

## Before prompt 00
1. The docs are agreed (v1.0, 2026-11-26). If you change your mind about a design, edit the doc *before* running the prompt that builds it, and add a line to its decision log (§16).
2. Install **Godot 4** (the standard build, not .NET; get the *console* exe too), **Git**, the **Steam client** and **Blender**.

## The loop for every prompt
1. **Start a fresh session** (or `/clear`). CLAUDE.md loads automatically, and PROGRESS.md carries the state between sessions. Don't paste docs into the chat.
2. Send: **`Run prompts/NN-name.md`**. For the big prompts (06, 09, 10, 13, 17), start in plan mode and review the plan first.
3. Claude Code builds it, runs the checks and tests, looks at its own screenshots, then gives you a **Playtest** checklist.
4. **Playtest.** Report problems or tweaks in the same session and it fixes them.
5. When you're happy, say "looks good" → it updates PROGRESS.md and commits.
6. If a session gets very long, ask it to "update PROGRESS.md with where we are," then continue in a new session with "Continue prompt NN."

Use `templates/change-request.md` for anything that comes up between prompts, and `templates/integrate-art.md` every time one of your assets is ready.

## The plan
| # | Prompt | What you can play afterwards |
|---|---|---|
| **M0 Setup** | | |
| 00 | Bootstrap | The project opens and runs; tests run |
| **M1 Core feel** | | |
| 01 | Player controller and camera | Run, jump, dodge and aim as the placeholder pickle |
| 02 | Multiplayer foundation | Two windows, two pickles, co-op movement |
| 03 | Toon style | **Style approval scene.** Start modeling after this. |
| **M2 Combat** | | |
| 04 | Damage pipeline, HUD, debug menu | Dummies, damage numbers, HP |
| 05 | Brine Blaster | Shooting, Cocky Reload, the ammo vial |
| **M3 Enemies** | | |
| 06 | Enemy framework and Lab Intern | Fighting swarms of interns |
| 07 | Senior Scientist and Sentrybot | Ranged lobbers, an armored tank you have to flank |
| 08 | Goo Blobs, turrets, laser grids | The full roster and hazards |
| **M4 The run** | | |
| 09 | Map 1 blockout | The real map, in graybox |
| 10 | Wave director, money, PA announcer | **A full 10-wave run** |
| **M5 Character** | | |
| 11 | Abilities | Brine Bomb, Big Dill Energy, barks |
| 12 | Downed, revive, run end | Co-op revives, losing a run |
| **M6 Boss** | | |
| 13 | SANI-TRON 3000 | **The whole demo run, start to boss** |
| **M7 Meta** | | |
| 14 | Game flow and menus | Title → hub → run → results |
| 15 | Save and upgrades | Permanent progression |
| 16 | Achievements and settings | Unlock toasts, a full settings screen |
| **M8 Online** | | |
| 17 | Steam co-op | Invite a friend through Steam |
| **M9 Polish** | | |
| 18 | Juice and audio hooks | It *feels* good |
| 19 | Balance pass (2 sessions) | Tuned from real run data |
| **M10 Ship** | | |
| 20 | Performance and demo build | A zip you can send to friends |

## The art track (in parallel, see ART_BIBLE §15)
- After **03**: model Test Subject #1, the Brine Blaster and the face atlas.
- After **05**: his animations.
- After **06**: the Lab Intern.
- After **09**: the Map 1 modular kit, built to the blockout's sizes.
- After **07** and **08**: the Scientist, Sentrybot, Goo Blob and Turret.
- After **13**: SANI-TRON 3000.
- After **14**: UI icons and fonts.
- After **18**: VFX sprite sheets, plus the sounds from `docs/AUDIO_EVENTS.md`.

Integrate each asset with `templates/integrate-art.md` whenever it's ready. Gameplay code never needs to change.

## Tips
- **Order matters** until prompt 13. After that, 14–16 could be reordered, but there's no reason to.
- **Co-op is tested from prompt 02 onward.** Don't skip the two-instance checks; co-op bugs get far more expensive to fix later.
- **Numbers live in `data/*.tres`.** You can tune in the Godot inspector yourself without asking Claude Code.
- If Claude Code proposes changing an architecture decision, it must update TECH_DESIGN in the same session. Keep the docs true.
