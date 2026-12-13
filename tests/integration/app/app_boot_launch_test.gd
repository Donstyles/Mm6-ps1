## Story 011: Boot ends with the frame loop in the tree and `game_flow.start`, and Boot is left
## for Title (ADR-0004 Decision 4, Launch; ADR-0005 Decision 9, stages 12 and 13). Stage 11 (the
## wiring) has no `wire_<module>` yet, so it connects nothing.
extends "res://tests/support/test_case.gd"

const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"


func after_each() -> void:
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# Every shipped file in memory, with a Title row added to the mode table (the Title row is the
# title-screen epic's; the test supplies it).
func _source_with_title() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in ["res://assets/data", Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var table: Dictionary = JSON.parse_string(memory.read_text(_MODES_FILE))
	var rows: Array = table["rows"]
	var has_title: bool = false
	for row: Dictionary in rows:
		has_title = has_title or row["mode_id"] == "title"
	assert_true(has_title, "the shipped mode table has a Title row")
	return memory


func _launch(source: DataSource) -> App:
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = source
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	return app


func test_the_frame_loop_is_in_the_tree_after_boot() -> void:
	var services: Services = _launch(_source_with_title()).services()

	assert_not_null(services.frame_loop)
	assert_true(services.frame_loop.is_inside_tree())
	assert_true(services.frame_loop.deferrer() == services.deferrer)


func test_boot_is_on_top_in_frame_one_by_itself() -> void:
	var services: Services = _launch(_source_with_title()).services()

	await frames(1)

	assert_eq(services.game_flow.top().mode_id, &"boot")
	assert_eq(services.game_flow.top().reasons, [&"by itself"] as Array[StringName])


func test_title_is_the_base_mode_on_top_from_the_following_frame() -> void:
	var services: Services = _launch(_source_with_title()).services()

	await frames(3)

	assert_eq(services.game_flow.top().mode_id, &"title")
	assert_eq(services.game_flow.top().base_mode_id, &"title")
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)


func test_the_clocks_run_from_the_first_frame() -> void:
	var services: Services = _launch(_source_with_title()).services()

	await frames(3)

	assert_ge(services.clock_view.frame_index(), 1.0)
