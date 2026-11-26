# 14: Game flow: title, Holding Cell hub, lobby, pause, results

**Milestone:** M7 Meta · **Depends on:** 13

## Goal
Turn the prototype into a game you can launch and play through. Replace the temporary connect and run-over screens with the real flow, in the UI style from ART_BIBLE §11.

## Read first
- `docs/GDD.md` §2, §3, §11, §13 (the locked character slot)
- `docs/TECH_DESIGN.md` §4 (`Game`), §6.6–6.8
- `docs/ART_BIBLE.md` §11

## Build
1. **`Game` state machine:** `TITLE → HUB → LOADING → IN_RUN → RESULTS → HUB`, with transitions using a quick wipe (a placeholder jar-lid swipe).
2. **UI theme:** `src/ui/theme/main_theme.tres`.
   - Off-white panels, thick outlines, solid offset shadows, a slight tilt, the palette from ART_BIBLE §11.
   - **Fonts:** if `assets/fonts/LilitaOne-Regular.ttf` and the Nunito files aren't present, ask me to add them. Until then, use the default font and keep the theme ready for them.
3. **Title screen:**
   - The game logo as text for now, plus "Play Solo," "Host Co-op," "Join (Direct IP)," "Settings" (a stub until prompt 16), "Quit" and the version number.
   - Behind it, the placeholder Test Subject #1 idles in front of a lab backdrop.
4. **The Holding Cell (hub):**
   - Character select: TS-001, plus a locked silhouette slot showing "??? · Unlock: Clean Sweep · Coming soon."
   - An "Upgrades" button (a stub until prompt 15) and "Start Run."
   - Money is shown top right; it reads from `Save`, which is still a stub here.
   - **In co-op the hub is the lobby:** both players are shown with names, chosen characters and ready toggles. Only the host can start, and only when both are ready. Loadouts are sent per TECH_DESIGN §6.6.
5. **Loading:** the host waits for `client_ready` (with a 20 s timeout → a friendly error). It shows a tip line with funny lab safety tips.
6. **Pause (Esc):**
   - Solo: the game pauses.
   - Co-op: an overlay only, the game keeps running.
   - Buttons: Resume, Settings (stub), Abandon Run (it counts as a loss; money is still kept).
   - The mouse is released while paused.
7. **Results screen:** victory or defeat, the wave reached, kills, perfect reloads, damage taken and Grant Money earned (a count-up animation), then "Back to Holding Cell."
   - **Co-op:** both players return to the hub together; the session stays connected.
8. **Disconnect handling** follows TECH_DESIGN §6.8 with friendly dialogs. No flow may leave a player stuck on a screen.
9. **Unit tests:** the `Game` transition rules (illegal transitions rejected) and the lobby ready-and-start rules.

## Done when
- [ ] The whole loop works solo: title → hub → run → results → hub → another run.
- [ ] The whole loop works in co-op twice in a row without reconnecting.
- [ ] Tests pass and the headless check is clean. You checked screenshots of the title, hub, lobby and results screens.

## Playtest (user)
1. Launch the exported-style flow with F5 from the title screen. Play solo, lose, return to the hub, start again.
2. Co-op: host, join, ready up, play, finish, play again.
3. Try to break it: alt-tab, spam Esc, quit mid-loading, disconnect on the results screen.
