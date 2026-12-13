## Settings story 011 (TR-settings-011): window mode and vsync reach the engine through
## `DisplayHost` once at Boot and once per change (ADR-0015 Validation 12).
extends "res://tests/support/test_case.gd"

var _display: RecordingDisplayHost
var _settings: Settings


func _build() -> void:
	_display = RecordingDisplayHost.new()
	var defs: Array[OptionDef] = [
		OptionDefs.word(&"settings.window_mode", [&"windowed", &"fullscreen"] as Array[StringName], &"windowed"),
		OptionDefs.flag(&"settings.vsync", true),
	]
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	var logger: Log = Log.new(RecordingLogSink.new())
	_settings = Settings.new(defs, knobs, DataCatalog.new(MemoryDataSource.new(), logger, false),
			MemorySettingsDisk.new(), _display, SettingsMigrations.shipped(), FileSpec.new(), logger)


func test_one_call_each_at_load_none_when_quiet_one_window_call_on_a_change() -> void:
	_build()
	var view: ClockView = ClockView.new()
	_settings.load_files()
	assert_eq(_display.calls, [[&"window_mode", &"windowed"], [&"vsync", true]])

	for i: int in 100:
		_settings.step_settings(view)
	assert_eq(_display.calls.size(), 2, "none in the quiet frames")

	_settings.set_option(&"settings.window_mode", &"fullscreen")
	_settings.step_settings(view)
	_settings.step_settings(view)

	assert_eq(_display.calls.slice(2), [[&"window_mode", &"fullscreen"]])


func test_a_vsync_change_gives_one_vsync_call_and_no_window_call() -> void:
	_build()
	var view: ClockView = ClockView.new()
	_settings.load_files()

	_settings.set_option(&"settings.vsync", false)
	_settings.step_settings(view)

	assert_eq(_display.calls.slice(2), [[&"vsync", false]])
