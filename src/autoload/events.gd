extends Node
## Global signal bus (TECH_DESIGN §4).
##
## Use it only for cross-cutting events that achievements, UI, audio and barks
## listen to. Gameplay systems talk to each other directly.
## Signals are emitted by the systems that own the event (on the host), never here.

@warning_ignore_start("unused_signal")

## An enemy died. [param killer_peer] is 0 when no player gets the credit.
signal enemy_killed(enemy_id: StringName, killer_peer: int, pos: Vector3)
signal player_damaged(peer: int, amount: float)
signal player_downed(peer: int)
signal player_revived(peer: int)
signal perfect_reload(peer: int)
signal wave_started(n: int)
signal wave_cleared(n: int)
signal boss_phase_changed(phase: int)
signal money_awarded(peer: int, amount: int, reason: StringName)
signal run_ended(won: bool)

@warning_ignore_restore("unused_signal")
