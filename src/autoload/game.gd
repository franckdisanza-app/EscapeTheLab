extends Node
## Top-level game state machine (TECH_DESIGN §4).
##
## Bootstrap stub: scene changes per state arrive in prompt 14,
## runs in prompt 10.

enum State { TITLE, HUB, LOADING, IN_RUN, RESULTS }

signal state_changed(from: State, to: State)

## The current state.
var state: State = State.TITLE
## The active run's RunState node (prompt 10), or null outside a run.
var current_run: Node = null


## Switches to [param to]. Does nothing if already there.
func goto(to: State) -> void:
	if to == state:
		return
	var from: State = state
	state = to
	state_changed.emit(from, to)


## Starts a run on [param map_id]. Implemented in prompt 10.
@warning_ignore("unused_parameter")
func start_run(map_id: StringName) -> void:
	push_error("Game.start_run: not implemented until prompt 10.")
