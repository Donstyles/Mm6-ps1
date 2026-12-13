## Settings story 009 (TR-settings-009): the stored bindings rows are checked by Input's spec; a
## row naming a missing action or an input that no longer parses is dropped and the rest handed on
## (ADR-0015 Validation 8).
extends "res://tests/support/test_case.gd"

var _sink: RecordingLogSink
var _disk: MemorySettingsDisk
var _settings: Settings
var _catalog: DataCatalog


func _row(action: String, device: String, slot: Variant, inputs: Array) -> Dictionary:
	return {"action": action, "device": device, "slot": slot, "inputs": inputs}


func _build(files: Dictionary, spec: FileSpec = null) -> void:
	_sink = RecordingLogSink.new()
	_disk = MemorySettingsDisk.new(files)
	var logger: Log = Log.new(_sink)
	_catalog = DataCatalog.new(MemoryDataSource.new(), logger, false)
	if spec == null:
		spec = InputSchema.saved_bindings_spec(InputDefs.defaults(), 1)
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	var defs: Array[OptionDef] = []
	_settings = Settings.new(defs, knobs, _catalog, _disk, RecordingDisplayHost.new(),
			SettingsMigrations.shipped(), spec, logger)


func _three_rows_file() -> Dictionary:
	var rows: Array = [
		_row("hero_pick_1", "keys", 1, ["key:F"]),
		_row("ghost", "keys", 1, ["key:G"]),
		_row("use", "keys", 1, ["key:Nope"]),
	]
	return {"bindings.json": DataHarness.rows_text(rows)}


func test_the_good_row_is_kept_and_each_bad_row_is_one_refused_entry() -> void:
	_build(_three_rows_file())

	var read: SettingsRead = _settings.load_files()

	var rows: Array[Dictionary] = _settings.saved_binding_rows()
	assert_eq(rows.size(), 1, str(read.report.as_lines()))
	if rows.size() == 1:
		assert_eq(str(rows[0]["action"]), "hero_pick_1")
		assert_eq(str(rows[0]["device"]), "keys")
		assert_eq(int(rows[0]["slot"]), 1)
		assert_eq(Array(rows[0]["inputs"]).map(func(x: Variant) -> String: return str(x)), ["key:F"])
	assert_eq(read.report.count_of(ValidationReport.Outcome.REFUSED), 2, str(read.report.as_lines()))
	for line: String in read.report.as_lines():
		assert_true(line.contains("user://bindings.json"), "entry names the file: " + line)
		assert_true(line.contains("row "), "entry names the row: " + line)


func test_a_bad_row_does_not_make_the_file_damaged() -> void:
	_build(_three_rows_file())

	var read: SettingsRead = _settings.load_files()

	assert_false(read.told_bindings)
	assert_eq(read.bindings_from, SettingsRead.Source.MAIN)
	assert_eq(_sink.fault_count(), 0)


func test_no_bindings_file_gives_no_rows_and_is_not_told() -> void:
	_build({})

	var read: SettingsRead = _settings.load_files()

	assert_true(_settings.saved_binding_rows().is_empty())
	assert_eq(read.bindings_from, SettingsRead.Source.DEFAULTS)
	assert_false(read.told_bindings)


func test_the_checked_rows_do_not_change_the_catalogs_text_keys() -> void:
	_build(_three_rows_file())

	_settings.load_files()

	assert_true(_catalog.named_text_keys().is_empty())


func test_bind_bindings_takes_the_source_once_and_a_second_call_is_a_fault() -> void:
	_build(_three_rows_file())
	_settings.load_files()
	var source: RecordingBindingsSource = RecordingBindingsSource.new()

	_settings.bind_bindings(source)
	assert_eq(_sink.fault_count(), 0)
	_settings.bind_bindings(RecordingBindingsSource.new())

	assert_eq(_sink.fault_count(), 1, str(_sink.entries))
