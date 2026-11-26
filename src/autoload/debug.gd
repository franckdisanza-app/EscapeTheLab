extends Node
## Debug tools: the F1 menu, cheats and the screenshot tool (TECH_DESIGN §13, §14).
##
## Active in debug builds only; in release builds it does nothing.
## The F1 menu and cheats arrive in prompt 04.
##
## Screenshot tool: run the game windowed with
## `-- --screenshot=<path.png> --frames=N`. After N rendered frames the viewport
## is saved to the PNG and the game quits (exit code 0, or 1 on failure).
## A relative path is relative to the project folder.

## Frames to wait before a screenshot when `--frames` is not given.
const DEFAULT_SCREENSHOT_FRAMES: int = 60

## Cheat: the local player takes no damage (prompt 04).
var god_mode: bool = false

var _commands: Dictionary[StringName, Callable] = {}
var _screenshot_path: String = ""
var _screenshot_frames_left: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	if not OS.is_debug_build():
		return
	if CmdArgs.has("screenshot"):
		_begin_screenshot(CmdArgs.get_string("screenshot"), CmdArgs.get_int("frames", DEFAULT_SCREENSHOT_FRAMES))


## Registers a debug-menu command (the menu itself arrives in prompt 04).
func register_command(command_name: StringName, callable: Callable) -> void:
	_commands[command_name] = callable


## The names of every registered command.
func command_names() -> Array[StringName]:
	var names: Array[StringName] = []
	names.assign(_commands.keys())
	return names


func _process(_delta: float) -> void:
	_screenshot_frames_left -= 1
	if _screenshot_frames_left <= 0:
		set_process(false)
		_take_screenshot()


func _begin_screenshot(path: String, frames: int) -> void:
	if path.is_empty():
		push_error("Debug: --screenshot needs a path, e.g. --screenshot=build/shot.png")
		get_tree().quit(1)
		return
	_screenshot_path = path
	_screenshot_frames_left = maxi(frames, 1)
	set_process(true)


func _take_screenshot() -> void:
	await RenderingServer.frame_post_draw
	var exit_code: int = 0
	var image: Image = get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Debug: no image to save. Screenshots need a window (don't use --headless).")
		exit_code = 1
	else:
		var path: String = _resolve_path(_screenshot_path)
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var err: Error = image.save_png(path)
		if err == OK:
			print("Debug: screenshot saved to ", path)
		else:
			push_error("Debug: could not save screenshot to %s (%s)" % [path, error_string(err)])
			exit_code = 1
	get_tree().quit(exit_code)


func _resolve_path(path: String) -> String:
	if path.begins_with("res://") or path.begins_with("user://"):
		return ProjectSettings.globalize_path(path)
	if path.is_absolute_path():
		return path
	return ProjectSettings.globalize_path("res://").path_join(path).simplify_path()
