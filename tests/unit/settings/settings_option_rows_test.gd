## Settings story 001 (TR-settings-001): an option is a row of its owner's options table, checked
## by `SettingsSchema`'s row spec.
extends "res://tests/support/test_case.gd"

const OWN: String = "res://assets/data/settings/settings_options.json"
const KNOBS: String = "res://assets/data/settings/settings_knobs.json"
const TEST: String = "res://assets/data/test/test_options.json"


class TestOwnerSchema:
	extends Schema

	func _init() -> void:
		super(&"test")
		extra_rows_file(&"test_options", 1, false, &"settings_options")


func _load(rows: Array, own_rows: Array = []) -> DataHarness:
	var schemas: Array[Schema] = [SettingsSchema.new(), TestOwnerSchema.new()]
	return DataHarness.run({
		OWN: DataHarness.rows_text(own_rows),
		KNOBS: DataHarness.knobs_text({"write_delay": 0.5, "retry_delay": 5.0}),
		TEST: DataHarness.rows_text(rows),
	}, schemas)


func _good_rows() -> Array:
	return [
		{"id": "test.volume", "kind": "whole", "lo": 0, "hi": 10, "default_number": 7},
		{"id": "test.speed", "kind": "number", "lo": 0.5, "hi": 2.0, "default_number": 1.0},
		{"id": "test.shake", "kind": "flag", "default_flag": true},
		{"id": "test.size", "kind": "word", "words": ["standard", "large"], "default_word": "large"},
		{"id": "test.toggled", "kind": "idents", "max_items": 4, "default_idents": ["crouch"]},
	]


func _one_row_refused(row: Dictionary) -> void:
	var harness: DataHarness = _load([row])

	assert_eq(harness.report.entries().size(), 1, str(harness.report.as_lines()))
	assert_eq(harness.report.entries()[0].outcome, ValidationReport.Outcome.REFUSED)
	assert_eq(harness.catalog.records(&"settings_options").size(), 0)


func test_good_rows_of_each_kind_become_sealed_option_defs() -> void:
	var harness: DataHarness = _load(_good_rows())
	var defs: Array[OptionDef] = []
	defs.assign(harness.catalog.records(&"settings_options"))

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_eq(defs.size(), 5)
	assert_eq(defs[0].id, &"test.volume")
	assert_eq(defs[0].owner_slug, &"test")
	assert_eq(defs[0].kind, OptionDef.Kind.WHOLE)
	assert_eq(defs[0].default_value, 7)
	assert_almost_eq(defs[0].hi, 10.0, 0.0001)
	assert_eq(defs[1].kind, OptionDef.Kind.NUMBER)
	assert_almost_eq(defs[1].default_value, 1.0, 0.0001)
	assert_eq(defs[2].default_value, true)
	assert_eq(defs[3].default_value, &"large")
	assert_eq(defs[3].words.size(), 2)
	assert_eq(defs[4].kind, OptionDef.Kind.IDENTS)
	assert_eq(defs[4].max_items, 4)
	var toggled: Array[StringName] = defs[4].default_value
	assert_eq(toggled, [&"crouch"] as Array[StringName])


	assert_true(defs[0].has_method(&"_write_ok"))
	assert_true(defs[0].get_script().get_script_property_list().any(func(p: Dictionary) -> bool: return p["name"] == "id"))


func test_a_key_of_another_owner_is_refused() -> void:
	_one_row_refused({"id": "sound.volume", "kind": "flag", "default_flag": true})


func test_a_whole_without_lo_or_hi_is_refused() -> void:
	_one_row_refused({"id": "test.a", "kind": "whole", "hi": 10, "default_number": 1})
	_one_row_refused({"id": "test.a", "kind": "whole", "lo": 0, "default_number": 1})


func test_a_number_without_lo_or_hi_is_refused() -> void:
	_one_row_refused({"id": "test.a", "kind": "number", "lo": 0.0, "default_number": 1.0})


func test_a_word_with_fewer_than_two_words_is_refused() -> void:
	_one_row_refused({"id": "test.a", "kind": "word", "words": ["only"], "default_word": "only"})


func test_a_row_with_no_default_is_refused() -> void:
	_one_row_refused({"id": "test.a", "kind": "flag"})


func test_a_default_of_another_kind_is_refused() -> void:
	_one_row_refused({"id": "test.a", "kind": "flag", "default_number": 1.0})
	_one_row_refused({"id": "test.a", "kind": "flag", "default_flag": true, "default_word": "x"})


func test_a_default_out_of_range_is_refused() -> void:
	_one_row_refused({"id": "test.a", "kind": "whole", "lo": 0, "hi": 10, "default_number": 11})
	_one_row_refused({"id": "test.a", "kind": "number", "lo": 0.0, "hi": 1.0, "default_number": -0.5})


func test_a_whole_default_with_a_fraction_is_refused() -> void:
	_one_row_refused({"id": "test.a", "kind": "whole", "lo": 0, "hi": 10, "default_number": 1.5})


func test_a_default_word_not_listed_is_refused() -> void:
	_one_row_refused({"id": "test.a", "kind": "word", "words": ["a", "b"], "default_word": "c"})


func test_the_shipped_options_file_gives_the_two_window_options_with_no_entry() -> void:
	var source: ResDataSource = ResDataSource.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	var catalog: DataCatalog = DataCatalog.new(source, logger, false)
	var schemas: Array[Schema] = [CoreSchema.new(), SettingsSchema.new(), InputSchema.new()]

	var report: ValidationReport = catalog.load_all("res://assets/data", schemas)
	var defs: Array[OptionDef] = []
	for def: OptionDef in catalog.records(&"settings_options"):
		if def.owner_slug == &"settings":
			defs.append(def)

	var own_entries: Array[ReportEntry] = []
	for entry: ReportEntry in report.entries():
		if not entry.found.contains("no schema claims it"):  # other modules' files are not loaded here
			own_entries.append(entry)
	assert_eq(own_entries.size(), 0, str(report.as_lines()))
	assert_eq(defs.size(), 2)
	assert_eq(defs[0].id, &"settings.window_mode")
	assert_eq(defs[0].words, [&"windowed", &"fullscreen"] as Array[StringName])
	assert_eq(defs[0].default_value, &"windowed")
	assert_eq(defs[1].id, &"settings.vsync")
	assert_eq(defs[1].kind, OptionDef.Kind.FLAG)
	assert_eq(defs[1].default_value, true)


func test_settings_knobs_hold_the_write_and_retry_delays() -> void:
	var harness: DataHarness = _load([])
	var knobs: SettingsKnobs = harness.catalog.knobs(&"settings_knobs") as SettingsKnobs

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_almost_eq(knobs.write_delay, 0.5, 0.0001)
	assert_almost_eq(knobs.retry_delay, 5.0, 0.0001)
