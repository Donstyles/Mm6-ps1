## Settings story 008 (TR-settings-008): an older file migrates step by step and reads clean; a
## failing step gives defaults and one fault (ADR-0015 Validation 7).
extends "res://tests/support/test_case.gd"

const FIXTURE_DIR: String = "res://tests/fixtures/settings/"

var _sink: RecordingLogSink
var _disk: MemorySettingsDisk
var _settings: Settings


func _build(files: Dictionary, migrations: SettingsMigrations, bindings_version: int = 1) -> void:
	_sink = RecordingLogSink.new()
	_disk = MemorySettingsDisk.new(files)
	var logger: Log = Log.new(_sink)
	var catalog: DataCatalog = DataCatalog.new(MemoryDataSource.new(), logger, false)
	var spec: FileSpec = InputSchema.saved_bindings_spec(InputDefs.defaults(), bindings_version)
	var defs: Array[OptionDef] = [
		OptionDefs.whole(&"t.volume", 0, 10, 5),
		OptionDefs.whole(&"t.loudness", 0, 10, 5),
	]
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	_settings = Settings.new(defs, knobs, catalog, _disk, RecordingDisplayHost.new(), migrations, spec, logger)


# A test step: version 1 had `volume`; version 2 calls it `loudness` (a frozen name in the step).
func _rename_volume(body: Dictionary) -> Variant:
	var knobs: Dictionary = (body["knobs"] as Dictionary).duplicate()
	if knobs.has("t.volume"):
		knobs["t.loudness"] = knobs["t.volume"]
		knobs.erase("t.volume")
	return {"schema": 2, "knobs": knobs}


func _bindings_step(body: Dictionary) -> Variant:
	return {"schema": 2, "rows": body["rows"]}


func _failing_step(_body: Dictionary) -> Variant:
	return null


func _chains(options_step: Callable, bindings_step: Callable) -> SettingsMigrations:
	var options_steps: Array[Callable] = [options_step]
	var bindings_steps: Array[Callable] = [bindings_step]
	return SettingsMigrations.new(options_steps, bindings_steps)


func _fixtures() -> Array[String]:
	var found: Array[String] = []
	var dir: DirAccess = DirAccess.open(FIXTURE_DIR)
	if dir == null:
		return found
	for file_name: String in dir.get_files():
		if file_name.ends_with(".json"):
			found.append(file_name)
	found.sort()
	return found


func test_the_shipped_chains_are_empty_so_both_versions_are_1() -> void:
	var shipped: SettingsMigrations = SettingsMigrations.shipped()

	assert_eq(shipped.options_version(), 1)
	assert_eq(shipped.bindings_version(), 1)


func test_every_fixture_file_reads_with_no_refused_entry() -> void:
	var names: Array[String] = _fixtures()
	assert_true(names.size() >= 2, "fixtures found: " + str(names))
	for file_name: String in names:
		var text: String = FileAccess.get_file_as_string(FIXTURE_DIR + file_name)
		var target: String = "settings.json" if file_name.begins_with("options") else "bindings.json"
		_build({target: text}, SettingsMigrations.shipped())

		var read: SettingsRead = _settings.load_files()

		assert_eq(read.report.count_of(ValidationReport.Outcome.REFUSED), 0, file_name + str(read.report.as_lines()))
		assert_false(read.told_options or read.told_bindings, file_name)
		assert_eq(_sink.fault_count(), 0, file_name)


func test_the_bindings_fixture_keeps_every_row_whose_action_exists() -> void:
	var text: String = FileAccess.get_file_as_string(FIXTURE_DIR + "bindings_v1.json")
	var rows: Array = (JSON.parse_string(text) as Dictionary)["rows"]
	_build({"bindings.json": text}, SettingsMigrations.shipped())

	_settings.load_files()

	assert_true(rows.size() > 0)
	assert_eq(_settings.saved_binding_rows().size(), rows.size())


func test_a_version_1_options_file_migrates_to_version_2_and_reads() -> void:
	var text: String = JSON.stringify({"schema": 1, "knobs": {"t.volume": 8}})
	_build({"settings.json": text}, _chains(_rename_volume, _bindings_step))

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.option_whole(&"t.loudness"), 8, str(read.report.as_lines()))
	assert_eq(read.options_from, SettingsRead.Source.MAIN)
	assert_eq(read.report.count_of(ValidationReport.Outcome.REFUSED), 0)
	assert_false(read.told_options)
	assert_eq(_disk.change_count(), 0)


func test_a_version_1_bindings_file_migrates_to_version_2_and_reads() -> void:
	var rows: Array = [{"action": "hero_pick_1", "device": "keys", "slot": 1, "inputs": ["key:F"]}]
	_build({"bindings.json": DataHarness.rows_text(rows, 1)}, _chains(_rename_volume, _bindings_step), 2)

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.saved_binding_rows().size(), 1, str(read.report.as_lines()))
	assert_eq(read.bindings_from, SettingsRead.Source.MAIN)
	assert_false(read.told_bindings)


func test_a_version_2_file_is_not_migrated_again() -> void:
	var text: String = JSON.stringify({"schema": 2, "knobs": {"t.loudness": 3}})
	_build({"settings.json": text}, _chains(_failing_step, _bindings_step))

	_settings.load_files()

	assert_eq(_settings.option_whole(&"t.loudness"), 3)
	assert_eq(_sink.fault_count(), 0)


func test_a_failing_options_step_gives_defaults_and_exactly_one_fault() -> void:
	var text: String = JSON.stringify({"schema": 1, "knobs": {"t.volume": 8}})
	_build({"settings.json": text}, _chains(_failing_step, _bindings_step))

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.option_whole(&"t.volume"), 5)
	assert_eq(read.options_from, SettingsRead.Source.DEFAULTS)
	assert_true(read.told_options)
	assert_eq(_sink.fault_count(), 1, str(_sink.entries))
	assert_eq(_disk.change_count(), 0)


func test_a_failing_bindings_step_gives_defaults_and_exactly_one_fault() -> void:
	var rows: Array = [{"action": "hero_pick_1", "device": "keys", "slot": 1, "inputs": ["key:F"]}]
	_build({"bindings.json": DataHarness.rows_text(rows, 1)}, _chains(_rename_volume, _failing_step), 2)

	var read: SettingsRead = _settings.load_files()

	assert_true(_settings.saved_binding_rows().is_empty())
	assert_true(read.told_bindings)
	assert_eq(_sink.fault_count(), 1, str(_sink.entries))
