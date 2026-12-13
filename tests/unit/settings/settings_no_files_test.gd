## Settings story 004 (TR-settings-004): with no files, Settings loads every option unset at its
## default, tells nothing and writes nothing (ADR-0015 Validation 3).
extends "res://tests/support/test_case.gd"

var _sink: RecordingLogSink
var _disk: MemorySettingsDisk
var _display: RecordingDisplayHost
var _settings: Settings


func _build(files: Dictionary = {}) -> void:
	_sink = RecordingLogSink.new()
	_disk = MemorySettingsDisk.new(files)
	_display = RecordingDisplayHost.new()
	var defs: Array[OptionDef] = [
		OptionDefs.word(&"settings.window_mode", [&"windowed", &"fullscreen"] as Array[StringName], &"windowed"),
		OptionDefs.flag(&"settings.vsync", true),
		OptionDefs.whole(&"t.volume", 0, 10, 5),
	]
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	var logger: Log = Log.new(_sink)
	var catalog: DataCatalog = DataCatalog.new(MemoryDataSource.new(), logger, false)
	var spec: FileSpec = FileSpec.new()
	_settings = Settings.new(defs, knobs, catalog, _disk, _display, SettingsMigrations.shipped(), spec, logger)


func test_no_files_give_every_option_unset_at_its_default() -> void:
	_build()

	var read: SettingsRead = _settings.load_files()

	assert_eq(_settings.option_word(&"settings.window_mode"), &"windowed")
	assert_true(_settings.option_flag(&"settings.vsync"))
	assert_eq(_settings.option_whole(&"t.volume"), 5)
	assert_false(_settings.option_is_set(&"t.volume"))
	assert_false(_settings.option_is_set(&"settings.vsync"))
	assert_eq(read.options_from, SettingsRead.Source.DEFAULTS)
	assert_eq(read.bindings_from, SettingsRead.Source.DEFAULTS)
	assert_false(read.told_options)
	assert_false(read.told_bindings)
	assert_true(_settings.saved_binding_rows().is_empty())


func test_no_files_write_rename_or_remove_nothing_in_600_frames() -> void:
	_build()
	var view: ClockView = ClockView.new()
	_settings.load_files()

	for i: int in 600:
		_settings.step_settings(view)

	assert_eq(_disk.change_count(), 0)
	assert_eq(_sink.entries.size(), 0, str(_sink.entries))


func test_load_files_applies_each_engine_option_once() -> void:
	_build()

	_settings.load_files()

	assert_eq(_display.calls, [[&"window_mode", &"windowed"], [&"vsync", true]])


func test_a_second_load_files_is_a_fault() -> void:
	_build()
	_settings.load_files()

	_settings.load_files()

	assert_eq(_sink.fault_count(), 1)
