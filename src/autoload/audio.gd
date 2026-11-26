extends Node
## Named sound events (TECH_DESIGN §4).
##
## Gameplay code plays events by name. An event whose file is missing plays
## nothing, so code can call events before the sounds exist.
##
## Bootstrap stub: every call is a silent no-op until prompt 18.


## Plays [param event], positioned at [param pos] (a Vector3) or non-positional when null.
@warning_ignore("unused_parameter")
func play(event: StringName, pos: Variant = null) -> void:
	pass


## Plays a UI sound event.
@warning_ignore("unused_parameter")
func play_ui(event: StringName) -> void:
	pass


## Switches the music to [param track]. An empty name stops the music.
@warning_ignore("unused_parameter")
func music(track: StringName) -> void:
	pass
