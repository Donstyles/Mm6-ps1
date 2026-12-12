## Headless test runner. Finds every `*_test.gd` under `res://tests`, runs each `test_*` method
## and exits 0 only if at least one test ran and none failed.
##
## Run it through `tests/run.sh`, which also fails on script errors the runner cannot see.
## By hand: `godot --headless --path . -s tests/run_tests.gd -- [filter]`, where `filter` is a
## substring of the suite's path (`unit/party`) or of `suite::test_name`.
##
## Exit codes: 0 all passed; 1 a test failed or a suite would not load; 2 no test was found.
## A run that found nothing must not look like a run that found nothing wrong.
extends SceneTree

const TEST_ROOT: String = "res://tests"
const SUITE_SUFFIX: String = "_test.gd"
const TEST_PREFIX: String = "test_"
const BASE_SUITE: String = "res://tests/support/test_case.gd"

var _passed: int = 0
var _failed: int = 0
var _broken_suites: int = 0
var _suites: int = 0


func _init() -> void:
	var filter: String = _filter_from_arguments()
	var files: Array[String] = []
	_collect(TEST_ROOT, files)
	files.sort()
	for path in files:
		if filter == "" or path.contains(filter) or _may_match_inside(filter):
			_run_suite(path, filter)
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


func _filter_from_arguments() -> String:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	return args[0] if args.size() > 0 else ""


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
	var suite: Object = script.new()
	if not (suite is RefCounted) or not _extends(script, base):
		print("BROKEN  %s: the suite does not extend tests/support/test_case.gd" % path)
		_broken_suites += 1
		return
	_suites += 1
	var names: Array[String] = []
	for method in script.get_script_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with(TEST_PREFIX):
			names.append(method_name)
	names.sort()
	var wanted_inside: String = filter.get_slice("::", 1) if filter.contains("::") else ""
	for method_name in names:
		if wanted_inside != "" and not method_name.contains(wanted_inside):
			continue
		_run_test(suite, path, method_name)


func _extends(script: Script, base: Script) -> bool:
	var current: Script = script
	while current != null:
		if current == base:
			return true
		current = current.get_base_script()
	return false


func _run_test(suite: Object, path: String, method_name: String) -> void:
	suite.failures.clear()
	if suite.has_method("before_each"):
		suite.call("before_each")
	suite.call(method_name)
	if suite.has_method("after_each"):
		suite.call("after_each")
	var label: String = "%s::%s" % [path.trim_prefix("res://"), method_name]
	if suite.failures.is_empty():
		print("PASS    " + label)
		_passed += 1
	else:
		print("FAIL    " + label)
		for line in suite.failures:
			print("          " + line)
		_failed += 1
