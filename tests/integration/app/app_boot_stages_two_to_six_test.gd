## Story 010: Boot stages 2 to 6 build data, the Deferrer, text, Settings, Game flow and input in
## order (ADR-0005 Decision 9).
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"


func before_each() -> void:
	# A Boot test must never touch the real user folder (ruling 2026-12-13): the runner sets both.
	var throwaway: String = OS.get_environment("TEST_USER_ROOT")
	assert_false(throwaway.is_empty(), "TEST_USER_ROOT is not set: run through tests/run.sh")
	assert_true(OS.get_user_data_dir().begins_with(throwaway),
			"user dir %s is outside the throwaway %s" % [OS.get_user_data_dir(), throwaway])
	assert_eq(DisplayServer.get_name(), "headless")


func after_each() -> void:
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# A memory copy of every shipped data and text file, with `core_knobs` replaced when asked.
func _shipped_files(core_knobs_text: String = "") -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	if not core_knobs_text.is_empty():
		memory.put(_DATA_ROOT + "/core/core_knobs.json", core_knobs_text)
	return memory


func _launch(source: DataSource) -> App:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var prefilled: Services = Services.new()
	prefilled.log_sink = sink
	prefilled.data_source = source
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	return app


func test_stages_two_to_five_set_their_fields_and_log_no_fault() -> void:
	var app: App = _launch(_shipped_files())
	var services: Services = app.services()

	assert_not_null(services.data)
	assert_true(services.data.is_closed())
	assert_not_null(services.deferrer)
	assert_not_null(services.text)
	assert_true(services.text.has_words(&"sys.boot.failed.title"))
	assert_not_null(services.game_flow)
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)


func test_clock_source_is_game_flows_when_none_was_prefilled() -> void:
	var services: Services = _launch(_shipped_files()).services()

	assert_true(services.clock_source == services.game_flow.clock_source())


func test_a_prefilled_clock_source_is_kept() -> void:
	var prefilled: Services = Services.new()
	prefilled.data_source = _shipped_files()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.clock_writer = ClockWriter.new(ClockView.new())
	prefilled.clock_source = ManualClockSource.new(prefilled.clock_writer)
	var kept: ClockSource = prefilled.clock_source
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)

	assert_true(app.services().clock_source == kept)


func test_the_deferrer_cap_comes_from_the_core_knobs_record() -> void:
	var cap_three: String = '{"schema": 1, "knobs": {"deferred_calls_max": 3}}'
	var services: Services = _launch(_shipped_files(cap_three)).services()
	var dropped: Array[int] = []
	services.deferrer.overflowed.connect(
			func(_last: StringName, count: int) -> void: dropped.append(count))
	var target: Node = scene_root
	for i: int in 5:
		services.deferrer.defer(Callable(target, &"get_child_count"))

	services.deferrer.drain()

	assert_eq(dropped, [2] as Array[int])


func test_a_refused_required_file_builds_no_deferrer_and_no_game_flow() -> void:
	var source: MemoryDataSource = _shipped_files()
	source.remove(_DATA_ROOT + "/core/core_knobs.json")
	var services: Services = _launch(source).services()

	assert_not_null(services.data)
	assert_not_null(services.text)
	assert_null(services.deferrer)
	assert_null(services.game_flow)
	assert_null(services.clock_source)


func test_stage_four_builds_settings_with_both_files_loaded_and_the_real_devices() -> void:
	var services: Services = _launch(_shipped_files()).services()

	assert_not_null(services.settings)
	assert_eq(services.settings.option_word(&"settings.window_mode"), &"windowed")
	assert_true(services.settings.option_flag(&"settings.vsync"))
	assert_true(services.settings.saved_binding_rows().is_empty())
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)


func test_stage_six_builds_the_reader_then_input_and_binds_bindings_once() -> void:
	var app: App = _launch(_shipped_files())
	var services: Services = app.services()

	assert_not_null(services.input_reader)
	assert_true(services.input_reader.is_inside_tree())
	assert_not_null(services.input)
	assert_true(services.built.has(services.input))
	assert_eq(services.input.live_context(), &"exploring")
	# The adapter is bound: a second bind is the one fault.
	var again: RecordingBindingsSource = RecordingBindingsSource.new()
	services.settings.bind_bindings(again)
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 1)


func test_the_bindings_adapter_asks_input_for_its_rows() -> void:
	var services: Services = _launch(_shipped_files()).services()

	var out: Array[Dictionary] = []
	var adapter: BindingsSource = app_adapter(services)
	adapter.saved_bindings(out)

	assert_true(out.is_empty(), "shipped defaults give no saved rows")


func app_adapter(services: Services) -> BindingsSource:
	return App.make_bindings_source(services.input)


func test_a_saved_bindings_file_reaches_input_through_stage_six() -> void:
	var source: MemoryDataSource = _shipped_files()
	var rows: Array = [{"action": "hero_pick_1", "device": "keys", "slot": 1, "inputs": ["key:F"]}]
	# user:// is the throwaway folder: write the file the real disk will read.
	var dir: String = "user://"
	var file: FileAccess = FileAccess.open(dir + "bindings.json", FileAccess.WRITE)
	file.store_string(DataHarness.rows_text(rows))
	file.close()

	var services: Services = _launch(source).services()
	DirAccess.remove_absolute(dir + "bindings.json")

	var codes: Array[int] = []
	services.input.bound_inputs(&"hero_pick_1", InputCode.DeviceKind.KEYS_MOUSE, codes)
	assert_true(codes.has(InputCode.key(KEY_F)), str(codes))
