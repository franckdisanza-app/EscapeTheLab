# 02: Multiplayer foundation (ENet, solo as host)

**Milestone:** M1 Core feel · **Depends on:** 01

## Goal
2-player co-op over ENet on one PC, with **solo running through the same code path** (TECH_DESIGN §6.1). From now on, every feature is built and tested co-op-aware.

## Read first
- `docs/TECH_DESIGN.md` §4 (the `Net` row), §6 (all of it), §13 (the debug bot)
- `docs/GDD.md` §11
- `docs/ART_BIBLE.md` §6.4 (the P2 palette)

## Build
1. **The `Net` autoload:**
   - `start_solo()` (OfflineMultiplayerPeer), `host_enet(port = 7777)`, `join_enet(addr, port)`, `leave()`, plus the signals and `player_info` from TECH_DESIGN §4 and §6.6.
   - A maximum of 2 peers. A third connection is refused with a reason.
   - The Steam functions exist but fail with "available in prompt 17."
2. **Command-line arguments** `--solo`, `--host`, `--join=IP` start immediately into the test world:
   - The window title shows the role and peer id.
   - The client window is offset so both are visible.
   - Write the two-instance commands into CLAUDE.md.
3. **A temporary connect screen** (Solo / Host / Join with an IP field) for runs without arguments. Prompt 14 replaces it.
4. **World and players:**
   - `src/main/world.tscn` with a `Players` node and a MultiplayerSpawner. It loads `test_movement.tscn` as the level.
   - The host spawns `Player_<id>` for each peer on `session_started` and `peer_joined`.
   - Authority split as in TECH_DESIGN §6.3: `OwnerSync` (owned by the peer) and `HostState`/`HostSync` (owned by the host).
   - Remote players have input and camera disabled, and their transforms are **interpolated** through a buffer of about 100 ms. Their locomotion, aim pitch and actions (dodge, jump) play on the visual.
5. **P2 visuals:** a palette variant on the placeholder, plus a name tag above the remote player at `socket_head_top`.
6. **Disconnects** behave as in TECH_DESIGN §6.8:
   - The client leaving removes its player.
   - The host leaving sends the client back to the connect screen with a message.
7. **Debug bot** (`--bot`): it replaces `PlayerInput` and wanders randomly, looks around and dodges sometimes. Shooting comes later.
8. **F1 network panel:** shows your peer id, the peer list and ping.
9. **Unit tests:** argument parsing, and refusing more than 2 peers (the logic part only).

## Rules
- Solo must not take a different path in gameplay code. If you find yourself writing `if solo:`, stop and rethink.
- Never snap remote transforms.

## Done when
- [ ] Solo, host + client, and host + bot client all work, each launched with a single command.
- [ ] Tests pass and the headless check is clean.
- [ ] PROGRESS.md documents the two-instance workflow.

## Playtest (user)
1. Start the host and the client with the two commands. Move both players and watch each from the other window. Movement should be smooth, with no jitter or teleporting.
2. Dodge and jump on one window and check that it shows on the other. Check that the P2 colors and name tag appear.
3. Close the client: the host keeps playing. Close the host: the client returns to the connect screen with a message.
4. Run `--solo` and confirm everything from prompt 01 still feels the same.
5. Run the host with a bot client and leave it running for a minute.
