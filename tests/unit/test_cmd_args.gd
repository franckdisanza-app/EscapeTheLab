extends GutTest
## The shared command-line parser used by Net and Debug.


func test_parses_flags_and_values() -> void:
	var args: Dictionary[String, String] = CmdArgs.parse(PackedStringArray([
		"--host", "--join=127.0.0.1", "--screenshot=build/shot.png", "--frames=90",
	]))
	assert_true(args.has("host"))
	assert_eq(args["host"], "")
	assert_eq(args["join"], "127.0.0.1")
	assert_eq(args["screenshot"], "build/shot.png")
	assert_eq(args["frames"], "90")


func test_value_may_contain_equals_sign() -> void:
	var args: Dictionary[String, String] = CmdArgs.parse(PackedStringArray(["--name=a=b"]))
	assert_eq(args["name"], "a=b")


func test_ignores_malformed_arguments() -> void:
	var args: Dictionary[String, String] = CmdArgs.parse(PackedStringArray([
		"host", "-x", "--", "--=value", "",
	]))
	assert_eq(args.size(), 0)
