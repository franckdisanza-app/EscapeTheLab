extends Node
## The local save file and settings (TECH_DESIGN §4, §12).
##
## Save data lives in `user://save.json`, settings in `user://settings.cfg`.
## Every peer saves only its own progress.
##
## Bootstrap stub: loading, saving and upgrades arrive in prompt 15,
## achievements and settings in prompt 16. Nothing is read or written yet.

## Banked Grant Money.
var money: int = 0
## Achievement progress by id: `{ "unlocked": bool, "progress": int }`.
var achievements: Dictionary = {}
## Player settings (mouse sensitivity, volumes, window mode, ...).
var settings: ConfigFile = ConfigFile.new()


## The purchased level of upgrade [param node_id] for [param character_id].
@warning_ignore("unused_parameter")
func get_upgrade_level(character_id: StringName, node_id: StringName) -> int:
	return 0


## Buys the next level of an upgrade. Returns true on success.
@warning_ignore("unused_parameter")
func buy_upgrade(character_id: StringName, node_id: StringName) -> bool:
	push_error("Save.buy_upgrade: not implemented until prompt 15.")
	return false


## Banks a finished run's earnings and stats.
@warning_ignore("unused_parameter")
func bank_run(run_money: int, run_stats: Dictionary) -> void:
	push_error("Save.bank_run: not implemented until prompt 15.")
