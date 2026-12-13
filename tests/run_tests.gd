## Headless test runner. Finds every `*_test.gd` under `res://tests`, runs each `test_*` method
## and exits 0 only if at least one test ran and none failed.
##
## Run it through `tests/run.sh`, which also fails on script errors the runner cannot see and
## fixes the frame step. By hand:
## `godot --headless --fixed-fps 60 --path . -s tests/run_tests.gd -- [filter] [--suite=PATH]`,
## where `filter` is a substring of the suite's path (`unit/party`) or of `suite::test_name`,
## and each `--suite=res://...gd` runs that file in place of the search, whatever its name
## (`tests/support/selfcheck.sh` runs its fixtures this way).
##
## A test or hook that `await`s is let run frame by frame until it returns, up to the test
## case's `frame_limit`; past it, the test fails and its coroutine is abandoned (GDScript cannot
## cancel one). A test that does not `await` costs no frame.
##
## Exit codes: 0 all passed; 1 a test failed or a suite would not load; 2 no test was found.
## A run that found nothing must not look like a run that found nothing wrong.
extends SceneTree

const TEST_ROOT: String = "res://tests"
const SUITE_SUFFIX: String = "_test.gd"
const TEST_PREFIX: String = "test_"
const BASE_SUITE: String = "res://tests/support/test_case.gd"
const SUITE_ARGUMENT: String = "--suite="

var _passed: int = 0
var _failed: int = 0
var _broken_suites: int = 0
var _suites: int = 0
# Owns the signal an abandoned test is parked on if it wakes and waits again. Freed at the end,
# which drops anything still parked there.
var _limbo: Object = Object.new()


# Tracks one suspended call: set when its coroutine returns.
class _Pending:
	extends RefCounted

	var done: bool = false

	func finish(_result: Variant = null) -> void:
		done = true


# The suites run from here and not from `_init`, as a coroutine started here: a test that awaits
# needs the main loop to be iterating. `_init` and `_initialize` both run before the first frame,
# and in both `root.is_inside_tree()` is false (seen in 4.7.2 headless), so `_run` first waits
# one frame, after which the root is in the tree. That one frame is the run's only fixed cost.
func _initialize() -> void:
	_limbo.add_user_signal("never")
	_run()


func _run() -> void:
	await process_frame
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var filter: String = ""
	var files: Array[String] = []
	for argument: String in arguments:
		if argument.begins_with(SUITE_ARGUMENT):
			files.append(argument.trim_prefix(SUITE_ARGUMENT))
		elif filter == "":
			filter = argument
	if files.is_empty():
		_collect(TEST_ROOT, files)
	files.sort()
	for path: String in files:
		if filter == "" or path.contains(filter) or _may_match_inside(filter):
			await _run_suite(path, filter)
	_limbo.free()
	var ran: int = _passed + _failed
	print("")
	print("%d passed, %d failed, %d suites do not load, %d suites, %d tests run" % [
		_passed, _failed, _broken_suites, _suites, ran])
	if _broken_suites > 0 or _failed > 0:
		quit(1)
	elif ran == 0:
		print("NO TESTS RAN: that is a failure, not a pass")
		quit(2)
	else:
		quit(0)


# A filter written as `suite::test` has to open every suite, then match the test inside.
func _may_match_inside(filter: String) -> bool:
	return filter.contains("::")


func _collect(dir_path: String, into: Array[String]) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		var full: String = dir_path.path_join(entry)
		if dir.current_is_dir():
			if not entry.begins_with("."):
				_collect(full, into)
		elif entry.ends_with(SUITE_SUFFIX):
			into.append(full)
		entry = dir.get_next()
	dir.list_dir_end()


func _run_suite(path: String, filter: String) -> void:
	var script: Script = load(path) as Script
	var base: Script = load(BASE_SUITE) as Script
	if script == null or not script.can_instantiate():
		print("BROKEN  %s: the suite does not load" % path)
		_broken_suites += 1
		return
	if not _extends(script, base):
		print("BROKEN  %s: the suite does not extend tests/support/test_case.gd" % path)
		_broken_suites += 1
		return
	_suites += 1
	var names: Array[String] = []
	for method: Dictionary in script.get_script_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with(TEST_PREFIX):
			names.append(method_name)
	names.sort()
	var wanted_inside: String = filter.get_slice("::", 1) if filter.contains("::") else ""
	for method_name: String in names:
		if wanted_inside != "" and not method_name.contains(wanted_inside):
			continue
		await _run_test(script, path, method_name)


func _extends(script: Script, base: Script) -> bool:
	var current: Script = script
	while current != null:
		if current == base:
			return true
		current = current.get_base_script()
	return false


# Each test gets its own instance of the suite, so a coroutine abandoned in one test can only
# write to an instance nobody reads again.
func _run_test(script: Script, path: String, method_name: String) -> void:
	var suite: Object = script.new()
	suite.call("_open", self, Signal(_limbo, "never"))
	var late: Array[String] = []
	var setup: String = await _call_to_end(suite, "before_each")
	if setup != "":
		late.append(setup)
	else:
		var body: String = await _call_to_end(suite, method_name)
		if body != "":
			late.append(body)
	var teardown: String = await _call_to_end(suite, "after_each")
	if teardown != "":
		late.append(teardown)
	suite.call("_close")
	var failures: Array[String] = suite.get("failures").duplicate()
	failures.append_array(late)
	var label: String = "%s::%s" % [path.trim_prefix("res://"), method_name]
	if failures.is_empty():
		print("PASS    " + label)
		_passed += 1
	else:
		print("FAIL    " + label)
		for line: String in failures:
			print("          " + line)
		_failed += 1


# Calls `method` on `suite`. A call that returns without awaiting costs no frame. One that
# suspends is let run one process frame at a time until it returns or has had the suite's
# `frame_limit` frames; then it is left suspended (abandoned) and the failure line is returned.
# Returns "" when the call finished.
func _call_to_end(suite: Object, method: String) -> String:
	var result: Variant = suite.call(method)
	if not (result is Object and (result as Object).get_class() == "GDScriptFunctionState"):
		return ""
	var pending: _Pending = _Pending.new()
	(result as Object).connect("completed", pending.finish)
	var waited: int = 0
	while not pending.done:
		var limit: int = int(suite.get("frame_limit"))
		if waited >= limit:
			return "%s did not finish within %d frames (abandoned)" % [method, limit]
		await process_frame
		waited += 1
	return ""
