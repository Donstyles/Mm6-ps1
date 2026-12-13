## Settings story 006 (TR-settings-006): a damaged or unreadable main file falls back to a good
## .bak silently (one log line), else to defaults and one told flag; a read never writes
## (ADR-0015 Validation 5).
extends "res://tests/support/test_case.gd"

var _sink: RecordingLogSink
var _disk: MemorySettingsDisk
var _settings: Settings


func _row(action: String, slot: int, key: String) -> Dictionary:
	return {"action": action, "device": "keys", "slot": slot, "inputs": [key]}


func _build(files: Dictionary, unreadable: Array[String] = []) -> void:
	_sink = RecordingLogSink.new()
	_disk = MemorySettingsDisk.new(files)
	_disk.unreadable = unreadable
	var logger: Log = Log.new(_sink)
	var catalog: DataCatalog = DataCatalog.new(MemoryDataSource.new(), logger, false)
	var spec: FileSpec = InputSchema.saved_bindings_spec(InputDefs.defaults(), 1)
	var defs: Array[OptionDef] = [OptionDefs.whole(&"t.volume", 0, 10, 5)]
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	_settings = Settings.new(defs, knobs, catalog, _disk, RecordingDisplayHost.new(),
			SettingsMigrations.shipped(), spec, logger)


func _options(volume: int) -> String:
	return JSON.stringify({"schema": 1, "knobs": {"t.volume": volume}})


func _bindings(action: String) -> String:
	return DataHarness.rows_text([_row(action, 1, "key:F")])


# Settings' own log lines naming a file (the data catalog logs its own).
func _lines_naming(file: String) -> int:
	var count: int = 0
	for entry: Array in _sink.entries:
		if entry[1] == &"settings" and str(entry[2]).contains(file):
			count += 1
	return count


func _damaged_texts() -> Array[String]:
	return ['{"schema": 1, "knobs": {"t.vol', "", "[1]", "\u0001\u0002\u0003", '{"schema": "1", "knobs": {}}']


func test_a_damaged_main_with_a_good_bak_uses_the_bak_silently() -> void:
	for text: String in _damaged_texts():
		_build({"settings.json": text, "settings.json.bak": _options(8)})

		var read: SettingsRead = _settings.load_files()

		assert_eq(_settings.option_whole(&"t.volume"), 8, text)
		assert_eq(read.options_from, SettingsRead.Source.BAK, text)
		assert_false(read.told_options, text)
		assert_eq(_lines_naming("user://settings.json"), 1, str(_sink.entries))
		assert_eq(_disk.change_count(), 0, text)


func test_an_unreadable_main_with_a_good_bak_uses_the_bak() -> void:
	_build({"settings.json": _options(2), "settings.json.bak": _options(9)}, ["settings.json"] as Array[String])

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.option_whole(&"t.volume"), 9)
	assert_eq(read.options_from, SettingsRead.Source.BAK)
	assert_false(read.told_options)
	assert_eq(_disk.change_count(), 0)


func test_the_older_bak_old_is_tried_after_a_damaged_bak() -> void:
	_build({"settings.json": "", "settings.json.bak": "[", "settings.json.bak.old": _options(7)})

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.option_whole(&"t.volume"), 7)
	assert_eq(read.options_from, SettingsRead.Source.BAK_OLD)
	assert_false(read.told_options)


func test_a_damaged_main_with_no_good_copy_gives_defaults_and_is_told() -> void:
	for files: Dictionary in [
			{"settings.json": "{"},
			{"settings.json": "{", "settings.json.bak": "[]"},
			{"settings.json": "", "settings.json.bak": "", "settings.json.bak.old": "x"}]:
		_build(files)

		var read: SettingsRead = _settings.load_files()

		assert_eq(_settings.option_whole(&"t.volume"), 5, str(files))
		assert_false(_settings.option_is_set(&"t.volume"))
		assert_eq(read.options_from, SettingsRead.Source.DEFAULTS)
		assert_true(read.told_options, str(files))
		assert_false(read.told_bindings)
		assert_eq(_disk.change_count(), 0)


func test_a_missing_main_with_a_bad_bak_is_told_and_with_no_copy_is_not() -> void:
	_build({"settings.json.bak": "{"})
	assert_true(_settings.load_files().told_options)

	_build({})
	assert_false(_settings.load_files().told_options)


func test_a_missing_main_with_a_good_bak_uses_it_and_tells_nothing() -> void:
	_build({"settings.json.bak": _options(3)})

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.option_whole(&"t.volume"), 3)
	assert_eq(read.options_from, SettingsRead.Source.BAK)
	assert_false(read.told_options)


func test_a_tmp_or_damaged_copy_is_never_read() -> void:
	_build({"settings.json": "{", "settings.json.tmp": _options(1), "settings.json.damaged": _options(1)})

	var read: SettingsRead = _settings.load_files()

	assert_eq(read.options_from, SettingsRead.Source.DEFAULTS)
	for call_text: String in _disk.calls:
		assert_false(call_text.contains(".tmp") or call_text.contains(".damaged"), call_text)


func test_the_bindings_file_falls_back_the_same_way() -> void:
	_build({"bindings.json": "{", "bindings.json.bak": _bindings("hero_pick_1")})

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.saved_binding_rows().size(), 1)
	assert_eq(read.bindings_from, SettingsRead.Source.BAK)
	assert_false(read.told_bindings)
	assert_eq(_lines_naming("user://bindings.json"), 1, str(_sink.entries))
	assert_eq(_disk.change_count(), 0)


func test_a_damaged_bindings_file_with_no_good_copy_is_told_and_leaves_defaults() -> void:
	_build({"bindings.json": "[1]", "bindings.json.bak": ""})

	var read: SettingsRead = _settings.load_files()

	assert_true(_settings.saved_binding_rows().is_empty())
	assert_eq(read.bindings_from, SettingsRead.Source.DEFAULTS)
	assert_true(read.told_bindings)
	assert_false(read.told_options)
	assert_eq(_disk.change_count(), 0)


func test_an_unreadable_bindings_main_uses_the_bak() -> void:
	_build({"bindings.json": _bindings("use"), "bindings.json.bak": _bindings("hero_pick_1")}, ["bindings.json"] as Array[String])

	var read: SettingsRead = _settings.load_files()

	assert_eq(read.bindings_from, SettingsRead.Source.BAK)
	assert_eq(str(_settings.saved_binding_rows()[0]["action"]), "hero_pick_1")
