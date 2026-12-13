## Boot story 015 (TR-flow-020; ADR-0007 Decision 8, Validation 15): a required data file that is
## broken stops Boot after stage 3; no mode is entered (no Game flow, no FrameLoop) and App shows
## the start-up failure screen from engine `Control`s: the damaged-data words, the first `STOP`
## entry, the log's path, Try again and Quit, focus on Quit. With the English `sys` table broken
## too, App's four English lines are shown. Also title story 003 ruling 4: Boot stage 10 checks each
## screen owner's `text_keys()` with `Text.check_keys`, into Boot's report.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _BROKEN_DATA: String = "res://assets/data/flow/flow_modes.json"
const _SYS_TEXT: String = "res://assets/text/en/sys.json"
const _TITLE_TEXT: String = "res://assets/text/en/title.json"
const _NOT_JSON: String = "{ this is not json"
const _DROPPED_KEY: String = "title.load"

var _app: App = null


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# A memory copy of the shipped data and text, with `broken` paths replaced by text that is not JSON.
func _memory(broken: Array[String]) -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, _NOT_JSON if broken.has(path) else real.read_text(path))
	return memory


func _boot(memory: MemoryDataSource) -> App:
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = memory
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	_app = app
	return app


func _first_stop(report: ValidationReport) -> String:
	for entry: ReportEntry in report.entries():
		if entry.outcome == ValidationReport.Outcome.STOP:
			return entry.as_line()
	return ""


func _frame_loops_under(node: Node) -> int:
	var found: int = 0
	for child: Node in node.get_children():
		if child is FrameLoop:
			found += 1
		found += _frame_loops_under(child)
	return found


func test_a_broken_required_file_stops_boot_after_stage_3_and_enters_no_mode() -> void:
	var broken: Array[String] = [_BROKEN_DATA]
	var app: App = _boot(_memory(broken))
	var services: Services = app.services()

	assert_true(app.boot_report().stops_boot())
	assert_not_null(services.text, "stage 3 ran")
	assert_null(services.settings, "stage 4 did not run")
	assert_null(services.game_flow, "no Game flow: GameFlow.start is never called")
	assert_null(services.frame_loop, "no FrameLoop was made")
	assert_null(services.kit)
	assert_eq(_frame_loops_under(scene_root), 0, "no FrameLoop is in the tree")


func test_the_failure_screen_shows_its_words_the_first_stop_and_the_log_path_focus_on_quit() -> void:
	var broken: Array[String] = [_BROKEN_DATA]
	var app: App = _boot(_memory(broken))
	var services: Services = app.services()
	var screen: StartUpFailureScreen = services.start_up_failure
	assert_not_null(screen, "the start-up failure screen is shown")
	if screen == null:
		return
	await frames(1)

	assert_true(screen.get_parent() == app, "App built it under itself")
	assert_eq(screen.title_label().text, services.text.line(&"sys.boot.failed.title"))
	assert_eq(screen.body_label().text, services.text.line(&"sys.boot.failed.body"))
	assert_eq(screen.first_stop_label().text, _first_stop(app.boot_report()))
	assert_true(screen.first_stop_label().text.contains("flow_modes.json"), "names the broken file")
	var path: String = screen.log_path_label().text
	assert_eq(path, StartUpFailureScreen.log_path())
	assert_false(path.is_empty())
	assert_false(path.contains(OS.get_user_data_dir()), "never the absolute user folder")
	assert_eq(screen.try_again_button().text, services.text.line(&"sys.boot.failed.try_again"))
	assert_eq(screen.quit_button().text, services.text.line(&"sys.boot.failed.quit"))
	assert_true(screen.quit_button().has_focus(), "focus starts on Quit")
	assert_false(screen.try_again_button().has_focus())


func test_with_the_english_sys_table_broken_too_apps_four_english_lines_are_shown() -> void:
	var broken: Array[String] = [_BROKEN_DATA, _SYS_TEXT]
	var app: App = _boot(_memory(broken))
	var screen: StartUpFailureScreen = app.services().start_up_failure
	assert_not_null(screen)
	if screen == null:
		return
	assert_eq(screen.title_label().text, StartUpFailureScreen.LAST_RESORT_TITLE)
	assert_eq(screen.body_label().text, StartUpFailureScreen.LAST_RESORT_BODY)
	assert_eq(screen.try_again_button().text, StartUpFailureScreen.LAST_RESORT_TRY_AGAIN)
	assert_eq(screen.quit_button().text, StartUpFailureScreen.LAST_RESORT_QUIT)


func test_boot_stage_10_checks_each_screen_owners_text_keys_into_the_report() -> void:
	var none: Array[String] = []
	var memory: MemoryDataSource = _memory(none)
	var json: JSON = JSON.new()
	assert_eq(json.parse(memory.read_text(_TITLE_TEXT)), OK)
	var table: Dictionary = json.data as Dictionary
	(table["entries"] as Dictionary).erase(_DROPPED_KEY)
	memory.put(_TITLE_TEXT, JSON.stringify(table))
	var app: App = _boot(memory)

	var warned: Array[String] = []
	for entry: ReportEntry in app.boot_report().entries():
		if entry.outcome == ValidationReport.Outcome.WARNING and entry.key_path.begins_with("title."):
			warned.append(entry.key_path)
	assert_eq(warned, [_DROPPED_KEY] as Array[String], "the title's one key with no words is reported")
	assert_null(app.services().start_up_failure, "a missing key does not stop Boot")


func test_with_the_shipped_text_the_title_keys_raise_no_warning() -> void:
	var none: Array[String] = []
	var app: App = _boot(_memory(none))
	for entry: ReportEntry in app.boot_report().entries():
		assert_false(entry.key_path.begins_with("title."), "no warning for %s" % entry.key_path)
