extends SceneTree
## Headless project check (TECH_DESIGN §14). Exits 0 only if everything is clean.
##
##   godot --headless --path . -s res://tools/check_project.gd
##
## Each step runs in a child Godot process, so later steps see the fresh import:
##   1. `--import`: imports must succeed.
##   2. Load pass: load every script, scene, resource and imported asset. Fails on any error.
##   3. Load pass with `-d`: fails on any GDScript warning. GDScript only reports warnings
##      while a debugger is active, and the local debugger stops on errors, so this step
##      runs only when step 2 is clean.
## A step fails on a non-zero exit code or on any ERROR/WARNING line in its output.

const SKIP_DIRS: PackedStringArray = ["res://addons", "res://build"]
const LOADABLE: PackedStringArray = ["gd", "tscn", "scn", "tres", "res", "gdshader", "gdshaderinc"]
const BAD_LINE_PREFIXES: PackedStringArray = ["ERROR", "WARNING", "SCRIPT ERROR", "USER ERROR", "USER WARNING"]
const STEP_TIMEOUT_MSEC: int = 300_000
const POLL_MSEC: int = 20
const LOAD_PASS_ARG: String = "--load-pass"


## Counts errors and warnings logged from any thread.
class CountingLogger extends Logger:
	var errors: int = 0
	var warnings: int = 0
	var _mutex: Mutex = Mutex.new()

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		_mutex.lock()
		if error_type == ERROR_TYPE_WARNING:
			warnings += 1
		else:
			errors += 1
		_mutex.unlock()


var _logger: CountingLogger = null


func _init() -> void:
	if LOAD_PASS_ARG in OS.get_cmdline_user_args():
		_logger = CountingLogger.new()
		OS.add_logger(_logger)


func _initialize() -> void:
	if _logger != null:
		quit(_run_load_pass())
	else:
		quit(_run_driver())


# --- Driver ---------------------------------------------------------------------------------

func _run_driver() -> int:
	var project: String = ProjectSettings.globalize_path("res://")
	var base: PackedStringArray = ["--headless", "--path", project]
	var load_args: PackedStringArray = ["-s", "res://tools/check_project.gd", "--", LOAD_PASS_ARG]
	if not _run_step("import", base + PackedStringArray(["--import"])):
		return 1
	if not _run_step("load (errors)", base + load_args):
		return 1
	if not _run_step("load (warnings)", base + PackedStringArray(["-d"]) + load_args):
		return 1
	print("check: ALL OK")
	return 0


## Runs one child step, echoes its output, and returns true if it was clean.
func _run_step(step_name: String, args: PackedStringArray) -> bool:
	print("check: --- %s ---" % step_name)
	var proc: Dictionary = OS.execute_with_pipe(OS.get_executable_path(), args, false)
	if proc.is_empty():
		printerr("check: could not start Godot for step '%s'" % step_name)
		return false
	var pid: int = proc["pid"]
	var stdio: FileAccess = proc["stdio"]
	var stderr: FileAccess = proc["stderr"]
	var out: String = ""
	var err: String = ""
	var started: int = Time.get_ticks_msec()
	var verdict: String = ""
	while true:
		var running: bool = OS.is_process_running(pid)
		out += _drain(stdio)
		err += _drain(stderr)
		if not running:
			break
		if out.contains("Debugger Break"):
			verdict = "stopped in the debugger (an error was hit)"
			OS.kill(pid)
			break
		if Time.get_ticks_msec() - started > STEP_TIMEOUT_MSEC:
			verdict = "timed out"
			OS.kill(pid)
			break
		OS.delay_msec(POLL_MSEC)
	stdio.close()
	stderr.close()
	out = _clean(out)
	err = _clean(err)
	if not out.is_empty():
		print(out)
	if not err.is_empty():
		printerr(err)
	var bad_lines: int = _count_bad_lines(out) + _count_bad_lines(err)
	var exit_code: int = OS.get_process_exit_code(pid)
	if verdict.is_empty() and (exit_code != 0 or bad_lines > 0):
		verdict = "exit code %d, %d error/warning lines" % [exit_code, bad_lines]
	if verdict.is_empty():
		print("check: %s OK" % step_name)
		return true
	printerr("check: %s FAILED: %s" % [step_name, verdict])
	return false


func _drain(file: FileAccess) -> String:
	var bytes: PackedByteArray = file.get_buffer(65536)
	return bytes.get_string_from_utf8()


func _clean(text: String) -> String:
	var ansi: RegEx = RegEx.create_from_string("\\x1b\\[[0-9;]*m")
	var progress: RegEx = RegEx.create_from_string("^\\[\\s*(\\d+%|DONE)\\s*\\]")
	var lines: PackedStringArray = []
	for line: String in ansi.sub(text, "", true).replace("\r", "").split("\n"):
		# Keep only meaningful lines: drop import progress bars, the banner and blank lines.
		var stripped: String = line.strip_edges()
		if stripped.is_empty() or stripped.begins_with("Godot Engine v") or progress.search(stripped) != null:
			continue
		lines.append(line)
	return "\n".join(lines)


func _count_bad_lines(text: String) -> int:
	var count: int = 0
	for line: String in text.split("\n"):
		for prefix: String in BAD_LINE_PREFIXES:
			if line.begins_with(prefix):
				count += 1
				break
	return count


# --- Load pass (runs in the child) ----------------------------------------------------------

func _run_load_pass() -> int:
	# Autoloads are in the tree by now, so their scripts have already been parsed.
	var paths: PackedStringArray = []
	_collect("res://", paths)
	for path: String in paths:
		if load(path) == null:
			push_error("check: could not load %s" % path)
	OS.remove_logger(_logger)
	var failed: bool = _logger.errors > 0 or _logger.warnings > 0
	print("check: loaded %d files: %d errors, %d warnings" % [paths.size(), _logger.errors, _logger.warnings])
	return 1 if failed else 0


func _collect(dir_path: String, out: PackedStringArray) -> void:
	if dir_path in SKIP_DIRS or FileAccess.file_exists(dir_path.path_join(".gdignore")):
		return
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		push_error("check: cannot open %s" % dir_path)
		return
	for sub: String in dir.get_directories():
		if not sub.begins_with("."):
			_collect(dir_path.path_join(sub), out)
	for file: String in dir.get_files():
		var path: String = dir_path.path_join(file)
		if file.get_extension() in LOADABLE:
			out.append(path)
		elif file.get_extension() == "import":
			out.append(path.get_basename())
