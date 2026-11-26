extends GutTest
## Sanity checks: GUT runs, and the project settings from prompt 00 are in place.

const INPUT_ACTIONS: Array[StringName] = [
	&"move_forward", &"move_back", &"move_left", &"move_right",
	&"fire", &"aim", &"reload", &"dodge", &"jump",
	&"ability_1", &"ability_2", &"interact", &"swap_shoulder",
	&"pause", &"debug_menu",
]

const PHYSICS_LAYERS: Array[String] = [
	"world", "player", "enemy", "player_hurtbox", "enemy_hurtbox",
	"projectile", "hazard", "pickup", "interact",
]


func test_gut_runs() -> void:
	assert_eq(1 + 1, 2, "GUT can run a test")


func test_every_input_action_has_a_binding() -> void:
	for action: StringName in INPUT_ACTIONS:
		assert_true(InputMap.has_action(action), "input action '%s' exists" % action)
		if InputMap.has_action(action):
			assert_gt(InputMap.action_get_events(action).size(), 0, "'%s' has a default binding" % action)


func test_physics_layers_are_named() -> void:
	for i: int in PHYSICS_LAYERS.size():
		var setting: String = "layer_names/3d_physics/layer_%d" % (i + 1)
		assert_eq(ProjectSettings.get_setting(setting, ""), PHYSICS_LAYERS[i], setting)


func test_physics_runs_at_60_ticks() -> void:
	assert_eq(Engine.physics_ticks_per_second, 60)
