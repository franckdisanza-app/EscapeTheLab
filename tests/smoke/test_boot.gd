extends GutTest
## Smoke test: the main scene boots and runs for 300 frames with no errors
## (GUT fails the test on any engine error or push_error) and leaves no orphans.

const MAIN_SCENE: String = "res://src/main/main.tscn"
const FRAMES: int = 300


func test_main_scene_runs_300_frames() -> void:
	var packed: PackedScene = load(MAIN_SCENE)
	assert_not_null(packed, "main scene loads")
	if packed == null:
		return
	var main: Node = packed.instantiate()
	add_child_autofree(main)
	await wait_process_frames(FRAMES)
	assert_true(is_instance_valid(main) and main.is_inside_tree(), "main scene still running")
	var title: Label = main.get_node("%TitleLabel")
	assert_string_contains(title.text, "bootstrap OK")
	var version: Label = main.get_node("%VersionLabel")
	assert_string_contains(version.text, Engine.get_version_info()["string"])
	main.free()
	assert_no_new_orphans()
