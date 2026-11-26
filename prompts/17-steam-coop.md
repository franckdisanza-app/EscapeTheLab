# 17: Steam co-op: lobbies, invites, Steam networking

**Milestone:** M8 Online · **Depends on:** 16 · **Before you run this:** the Steam client must be installed and logged in.

## Goal
Real online co-op through Steam: the host creates a friends-only lobby and invites a friend, the friend joins through the invite or the Steam friends list, and the game plays over Steam's networking. Gameplay code doesn't change, because only the `Net` transport is swapped.

## Read first
- `docs/TECH_DESIGN.md` §2, §6.6–6.8, §16
- `docs/GDD.md` §11

## Build
1. **Install GodotSteam:** the GDExtension build that matches our pinned Godot version (PROGRESS.md), from its official release, into `addons/godotsteam`.
   - **Check the current GodotSteam docs** for how the Steam MultiplayerPeer is packaged and named in this version, and use that API. Don't guess.
   - If the download fails, ask me to install it from the AssetLib.
2. **Steam startup:**
   - Initialize Steam at launch with App ID **480** (Spacewar) for development, using `steam_appid.txt` next to the project and the exe.
   - **Steam must be optional:** if Steam isn't running, solo still works and the co-op buttons show "Steam not running."
   - Pump Steam callbacks every frame.
3. **`Net.host_steam()` / `Net.join_steam(lobby_id)`:**
   - Create a friends-only lobby with at most 2 members, then start the Steam multiplayer peer.
   - The rest of the session flow is unchanged (TECH_DESIGN §6.6).
4. **Invites and joining:**
   - In the hub lobby, an "Invite Friend" button opens the Steam overlay's invite dialog.
   - Handle `join_requested` (accepting an invite, or "Join Game" from the friends list).
   - Handle the `+connect_lobby <id>` command-line argument for a cold start from an invite.
   - Show the player's Steam name everywhere.
5. **Title screen:** "Host Co-op" now uses Steam. Direct IP (ENet) moves behind a debug-only "Dev: Direct IP" button. ENet stays fully working for development with two instances on one PC.
6. **Failure handling:** a full lobby, the lobby closing, the host quitting, the connection failing, Steam shutting down mid-game. Each gives a friendly message and a clean return to the title or hub, never a hang.
7. **Test procedure:** write `docs/TESTING_COOP.md`. It needs **two PCs with two Steam accounts** (Steam won't run two accounts on one PC). Steps: both launch with App ID 480 → host → invite → join → play a wave → have the host quit mid-wave → reconnect. Include how to test using a friend and a shared build zip.
8. **Unit tests:** the transport-selection logic and command-line parsing for `+connect_lobby`.

## Done when
- [ ] Solo works with Steam closed. ENet with two instances still works.
- [ ] The headless check and tests pass (Steam-dependent code is guarded so tests run without Steam).
- [ ] `docs/TESTING_COOP.md` exists.

## Playtest (user)
1. Follow `docs/TESTING_COOP.md` with a friend or a second PC. Invite, join, play waves 1–3, then try every failure case on the list.
2. Report the ping you see (F1) and any rubber-banding.
3. Note: with App ID 480 your game shows as "Spacewar" in Steam. That's expected for development; a public release needs its own App ID.
