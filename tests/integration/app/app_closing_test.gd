## Boot story 012: closing tears down every built module in reverse in the last frame, then quits
## (ADR-0005 Decision 10, ADR-0004 Decision 8; TR-flow-012). The real `quit()` is watched from a
## second engine process on `app_closing_probe.tscn` (ruling 2026-12-13); the clause where
## `close_if_asked` did not run is in this process.
extends "res://tests/support/test_case.gd"

const _PROBE: String = "res://tests/integration/app/app_closing_probe.tscn"
const _DATA_ROOT: String = "res://assets/data"


func _launch() -> App:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = memory
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	return app


func after_each() -> void:
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


func test_the_closing_frame_tears_down_in_reverse_with_the_tree_intact_then_quits() -> void:
	var result: Dictionary = ProbeRun.run(_PROBE)
	var lines: Array[String] = result["lines"]

	assert_eq(result["code"], 0, "\n".join(lines))
	var last: int = ProbeRun.index_of(lines, "PROBE teardown last in_tree=true")
	var first: int = ProbeRun.index_of(lines, "PROBE teardown first in_tree=true")
	assert_ge(last, 0, "the last-built module was torn down in the tree")
	assert_ge(first, 0, "the first-built module was torn down in the tree")
	assert_true(last < first, "reverse build order")
	assert_true(ProbeRun.index_of(lines, "PROBE top=title") >= 0, "the game was on Title")
	assert_eq(_marker(lines, "PROBE quit_frame="), _marker(lines, "PROBE close_sent frame="),
			"no frame runs after the closing one")
	assert_true(lines.has("PROBE faults=0"), "_exit_tree logged no fault")
	for line: String in lines:
		assert_false(line.contains("ObjectDB instances were leaked"), line)
		assert_false(line.begins_with("ERROR:"), line)


func test_exit_tree_logs_exactly_one_fault_when_close_if_asked_did_not_tear_down() -> void:
	var app: App = _launch()
	var sink: RecordingLogSink = app.services().log_sink as RecordingLogSink
	assert_eq(sink.fault_count(), 0)

	scene_root.remove_child(app)

	assert_eq(sink.fault_count(), 1)
	app.free()


func test_close_if_asked_does_nothing_until_an_exit_was_wished() -> void:
	var app: App = _launch()
	var services: Services = app.services()
	var sink: RecordingLogSink = services.log_sink as RecordingLogSink

	app.close_if_asked(services.clock_view)
	scene_root.remove_child(app)

	assert_eq(sink.fault_count(), 1, "still the not-torn-down fault: nothing was torn down")
	app.free()


# The number after `prefix` on the first line that begins with it, or -1.
func _marker(lines: Array[String], prefix: String) -> int:
	var at: int = ProbeRun.index_of(lines, prefix)
	if at < 0:
		return -1
	return int(lines[at].trim_prefix(prefix))
