## Settings story 005 (TR-settings-005): stored and set option values read back, `option_is_set`
## tells chosen from default, and a reset unsets (ADR-0015 Validation 4).
extends "res://tests/support/test_case.gd"

var _sink: RecordingLogSink
var _settings: Settings


func _build(text: String) -> void:
	_sink = RecordingLogSink.new()
	var files: Dictionary = {"settings.json": text} if text != "" else {}
	var defs: Array[OptionDef] = [
		OptionDefs.word(&"settings.window_mode", [&"windowed", &"fullscreen"] as Array[StringName], &"windowed"),
		OptionDefs.flag(&"settings.vsync", true),
		OptionDefs.whole(&"t.volume", 0, 10, 5),
		OptionDefs.number(&"t.speed", 0.5, 2.0, 1.0),
		OptionDefs.flag(&"u.shake", true),
		OptionDefs.idents(&"u.toggled", 3),
	]
	var knobs: SettingsKnobs = SettingsKnobs.from_row({"write_delay": 0.5, "retry_delay": 5.0})
	var logger: Log = Log.new(_sink)
	var catalog: DataCatalog = DataCatalog.new(MemoryDataSource.new(), logger, false)
	_settings = Settings.new(defs, knobs, catalog, MemorySettingsDisk.new(files), RecordingDisplayHost.new(),
		SettingsMigrations.shipped(), FileSpec.new(), logger)
	_settings.load_files()


func _set_ids() -> Array[StringName]:
	var found: Array[StringName] = []
	for def_name: StringName in [&"settings.window_mode", &"settings.vsync", &"t.volume", &"t.speed", &"u.shake", &"u.toggled"]:
		if _settings.option_is_set(def_name):
			found.append(def_name)
	return found


func test_values_in_the_file_read_back_typed_and_are_set() -> void:
	_build('{"schema": 1, "knobs": {"t.volume": 8, "u.shake": false}}')

	assert_eq(_settings.option_whole(&"t.volume"), 8)
	assert_false(_settings.option_flag(&"u.shake"))
	assert_eq(_set_ids(), [&"t.volume", &"u.shake"] as Array[StringName])


func test_set_option_stores_and_holds_to_range() -> void:
	_build('{"schema": 1, "knobs": {"t.volume": 8}}')

	assert_true(_settings.set_option(&"t.speed", 1.5))
	assert_true(_settings.set_option(&"t.volume", 99))

	assert_almost_eq(_settings.option_number(&"t.speed"), 1.5, 0.0001)
	assert_eq(_settings.option_whole(&"t.volume"), 10)
	assert_eq(typeof(_settings.option(&"t.volume")), TYPE_INT)
	assert_true(_settings.option_is_set(&"t.speed"))
	assert_eq(_sink.entries.size(), 0)


func test_an_unknown_id_or_wrong_kind_returns_false_with_one_log_line_and_changes_nothing() -> void:
	_build("")

	assert_false(_settings.set_option(&"t.nothing", 1))
	assert_eq(_sink.entries.size(), 1)
	assert_false(_settings.set_option(&"u.shake", "yes"))
	assert_eq(_sink.entries.size(), 2)
	assert_true(_set_ids().is_empty())
	assert_true(_settings.option_flag(&"u.shake"))


func test_reset_option_unsets_one() -> void:
	_build('{"schema": 1, "knobs": {"t.volume": 8, "u.shake": false}}')

	_settings.reset_option(&"t.volume")

	assert_eq(_settings.option_whole(&"t.volume"), 5)
	assert_eq(_set_ids(), [&"u.shake"] as Array[StringName])


func test_reset_owner_unsets_that_owners_options_only() -> void:
	_build('{"schema": 1, "knobs": {"t.volume": 8, "t.speed": 2.0, "u.shake": false}}')

	_settings.reset_owner(&"t")

	assert_eq(_set_ids(), [&"u.shake"] as Array[StringName])


func test_reset_all_unsets_every_option_and_leaves_bindings() -> void:
	_build('{"schema": 1, "knobs": {"t.volume": 8, "u.shake": false}}')
	var rows_before: int = _settings.saved_binding_rows().size()

	_settings.reset_all()

	assert_true(_set_ids().is_empty())
	assert_eq(_settings.saved_binding_rows().size(), rows_before)


func test_a_read_of_the_wrong_kind_is_a_fault_and_the_zero_of_the_kind() -> void:
	_build("")

	assert_eq(_settings.option_whole(&"u.shake"), 0)
	assert_eq(_sink.fault_count(), 1)


func test_an_unknown_name_is_a_fault_and_null() -> void:
	_build("")

	assert_null(_settings.option(&"t.nothing"))
	assert_eq(_sink.fault_count(), 1)


func test_option_names_lists_one_owners_options_in_row_order() -> void:
	_build("")
	var names: Array[StringName] = []

	_settings.option_names(&"t", names)

	assert_eq(names, [&"t.volume", &"t.speed"] as Array[StringName])
	assert_eq(_settings.option_def(&"t.speed").kind, OptionDef.Kind.NUMBER)


func test_option_idents_fills_the_list() -> void:
	_build('{"schema": 1, "knobs": {"u.toggled": ["a", "b"]}}')
	var out: Array[StringName] = []

	_settings.option_idents(&"u.toggled", out)

	assert_eq(out, [&"a", &"b"] as Array[StringName])
