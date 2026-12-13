## Settings story 010 (TR-settings-010): `options_changed` is emitted only by `step_settings`, once
## per changed owner in slug order, never in a quiet frame (ADR-0015 Validation 11).
extends "res://tests/support/test_case.gd"

var _sink: RecordingLogSink
var _settings: Settings
var _heard: Array[StringName] = []


func _build() -> void:
	_sink = RecordingLogSink.new()
	var defs: Array[OptionDef] = [
		OptionDefs.whole(&"sound.music", 0, 10, 5),
		OptionDefs.whole(&"sound.effects", 0, 10, 5),
		OptionDefs.whole(&"ui.scale", 0, 10, 5),
	]
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	var logger: Log = Log.new(_sink)
	_settings = Settings.new(defs, knobs, DataCatalog.new(MemoryDataSource.new(), logger, false),
			MemorySettingsDisk.new(), RecordingDisplayHost.new(), SettingsMigrations.shipped(),
			FileSpec.new(), logger)
	_settings.load_files()
	var heard: Array[StringName] = _heard  # captured alone: a lambda over `self` would leak a cycle
	_settings.options_changed.connect(func(owner: StringName) -> void: heard.append(owner))


func test_changes_in_one_frame_emit_once_per_owner_in_slug_order_at_the_step() -> void:
	_build()
	var view: ClockView = ClockView.new()

	assert_true(_settings.set_option(&"ui.scale", 7))
	assert_true(_settings.set_option(&"sound.music", 1))
	assert_true(_settings.set_option(&"sound.effects", 2))
	assert_false(_settings.set_option(&"sound.music", "loud"))
	assert_eq(_heard.size(), 0, "set_option emits nothing")
	_settings.step_settings(view)
	var first: Array[StringName] = _heard.duplicate()
	_settings.step_settings(view)

	assert_eq(first, [&"sound", &"ui"] as Array[StringName])
	assert_eq(_heard, first, "the next frame emits nothing")
	assert_eq(_sink.entries.size(), 1, "one log line for the refused call: " + str(_sink.entries))


func test_resets_mark_their_owners_too() -> void:
	_build()
	var view: ClockView = ClockView.new()
	_settings.set_option(&"ui.scale", 7)
	_settings.step_settings(view)
	_heard.clear()

	_settings.reset_owner(&"ui")
	_settings.step_settings(view)

	assert_eq(_heard, [&"ui"] as Array[StringName])
