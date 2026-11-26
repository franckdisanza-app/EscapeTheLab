class_name CmdArgs
extends RefCounted
## Parses the user command-line arguments (the ones after `--` or `++`).
##
## Shared by the `Net` and `Debug` autoloads (TECH_DESIGN §6.7).
## Accepted forms: `--flag` and `--key=value`. Anything else is ignored.
## Example: `godot --path . -- --host --screenshot=build/shot.png --frames=60`

static var _cache: Dictionary[String, String] = {}
static var _cached: bool = false


## Parses [param args] into a dictionary. Flags map to an empty string.
static func parse(args: PackedStringArray) -> Dictionary[String, String]:
	var result: Dictionary[String, String] = {}
	for arg: String in args:
		if not arg.begins_with("--") or arg.length() <= 2:
			continue
		var body: String = arg.substr(2)
		var eq: int = body.find("=")
		if eq == -1:
			result[body] = ""
		elif eq > 0:
			result[body.substr(0, eq)] = body.substr(eq + 1)
	return result


## The parsed user arguments of this process (parsed once, then cached).
static func all() -> Dictionary[String, String]:
	if not _cached:
		_cache = parse(OS.get_cmdline_user_args())
		_cached = true
	return _cache


## True if `--name` or `--name=...` was given.
static func has(name: String) -> bool:
	return all().has(name)


## The value of `--name=value`, or [param default] if absent.
static func get_string(name: String, default: String = "") -> String:
	return all().get(name, default)


## The integer value of `--name=N`, or [param default] if absent or not an integer.
static func get_int(name: String, default: int = 0) -> int:
	var value: String = get_string(name)
	if value.is_valid_int():
		return value.to_int()
	return default
