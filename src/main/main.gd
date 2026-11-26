extends Control
## Entry point. For now it only proves the project boots (prompt 00);
## the title screen replaces it in prompt 14.

@onready var _version_label: Label = %VersionLabel


func _ready() -> void:
	var info: Dictionary = Engine.get_version_info()
	var game_version: String = ProjectSettings.get_setting("application/config/version", "")
	_version_label.text = "Godot %s  ·  game v%s" % [info["string"], game_version]
