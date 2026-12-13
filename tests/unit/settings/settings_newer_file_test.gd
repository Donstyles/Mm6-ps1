## Settings story 007 (TR-settings-007): a file whose schema is above this build's is not read:
## a good .bak is used, else defaults and the told flag; the newer text is kept untouched
## (ADR-0015 Validation 6, read half).
extends "res://tests/support/test_case.gd"

var _sink: RecordingLogSink
var _disk: MemorySettingsDisk
var _settings: Settings


func _build(files: Dictionary) -> void:
	_sink = RecordingLogSink.new()
	_disk = MemorySettingsDisk.new(files)
	var logger: Log = Log.new(_sink)
	var catalog: DataCatalog = DataCatalog.new(MemoryDataSource.new(), logger, false)
	var spec: FileSpec = InputSchema.saved_bindings_spec(InputDefs.defaults(), 1)
	var defs: Array[OptionDef] = [OptionDefs.whole(&"t.volume", 0, 10, 5)]
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	_settings = Settings.new(defs, knobs, catalog, _disk, RecordingDisplayHost.new(),
			SettingsMigrations.shipped(), spec, logger)


func _options(volume: int, schema: int = 1) -> String:
	return JSON.stringify({"schema": schema, "knobs": {"t.volume": volume}})


func _bindings(action: String, schema: int = 1) -> String:
	return DataHarness.rows_text([{"action": action, "device": "keys", "slot": 1, "inputs": ["key:F"]}], schema)


func test_a_newer_options_file_with_a_good_bak_uses_the_bak_and_tells_nothing() -> void:
	var newer: String = _options(9, 2)
	_build({"settings.json": newer, "settings.json.bak": _options(6)})

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.option_whole(&"t.volume"), 6)
	assert_eq(read.options_from, SettingsRead.Source.BAK)
	assert_false(read.told_options)
	assert_eq(_disk.files["settings.json"], newer)
	assert_eq(_disk.change_count(), 0)


func test_a_newer_options_file_with_no_good_bak_gives_defaults_and_is_told() -> void:
	for files: Dictionary in [
			{"settings.json": _options(9, 2)},
			{"settings.json": _options(9, 2), "settings.json.bak": _options(4, 3)},
			{"settings.json": _options(9, 2), "settings.json.bak": "{"}]:
		_build(files)

		var read: SettingsRead = _settings.load_files()

		assert_eq(_settings.option_whole(&"t.volume"), 5, str(files))
		assert_eq(read.options_from, SettingsRead.Source.DEFAULTS)
		assert_true(read.told_options)
		assert_eq(_disk.files["settings.json"], files["settings.json"])
		assert_eq(_disk.change_count(), 0)


func test_a_newer_bindings_file_with_a_good_bak_uses_the_bak() -> void:
	var newer: String = _bindings("use", 2)
	_build({"bindings.json": newer, "bindings.json.bak": _bindings("hero_pick_1")})

	var read: SettingsRead = _settings.load_files()

	assert_eq(str(_settings.saved_binding_rows()[0]["action"]), "hero_pick_1")
	assert_eq(read.bindings_from, SettingsRead.Source.BAK)
	assert_false(read.told_bindings)
	assert_eq(_disk.files["bindings.json"], newer)
	assert_eq(_disk.change_count(), 0)


func test_a_newer_bindings_file_with_no_good_bak_gives_defaults_and_is_told() -> void:
	var newer: String = _bindings("use", 2)
	_build({"bindings.json": newer})

	var read: SettingsRead = _settings.load_files()

	assert_true(_settings.saved_binding_rows().is_empty())
	assert_eq(read.bindings_from, SettingsRead.Source.DEFAULTS)
	assert_true(read.told_bindings)
	assert_false(read.told_options)
	assert_eq(_disk.files["bindings.json"], newer)
	assert_eq(_disk.change_count(), 0)
