## Story 007: a table refuses a repeated key and rows past its limit, and takes a second owner's
## rows under its own checks.
extends "res://tests/support/test_case.gd"

const OPTIONS: String = "res://assets/data/settings/settings_options.json"
const HUD: String = "res://assets/data/hud/hud_options.json"
const SOUND: String = "res://assets/data/sound/sound_options.json"
const PAIRS: String = "res://assets/data/settings/settings_pairs.json"


class TableTestSchema:
	extends Schema

	func _init() -> void:
		super(&"settings")
		var options: RowSpec = RowSpec.new().max_rows(4).key_slug_is_file_slug()
		options.dotted_key(&"id")
		options.whole(&"default", 0, 10)
		table_file(&"settings_options", 1, true, options, func(row: Dictionary) -> RefCounted: return RefCounted.new())
		var pairs: RowSpec = RowSpec.new().keyed_by([&"name", &"bearer"] as Array[StringName])
		pairs.whole(&"name", 0, 10)
		pairs.ident(&"bearer")
		table_file(&"settings_pairs", 1, true, pairs, func(row: Dictionary) -> RefCounted: return RefCounted.new())


class HudSchema:
	extends Schema

	func _init() -> void:
		super(&"hud")
		extra_rows_file(&"hud_options", 1, false, &"settings_options")


class TestSoundSchema:
	extends Schema

	func _init() -> void:
		super(&"sound")
		extra_rows_file(&"sound_options", 1, false, &"settings_options")


func _load(owner_rows: Array, hud_rows: Array, sound_rows: Array, pair_rows: Array = []) -> DataHarness:
	var schemas: Array[Schema] = [TableTestSchema.new(), HudSchema.new(), TestSoundSchema.new()]
	return DataHarness.run({
		OPTIONS: DataHarness.rows_text(owner_rows),
		HUD: DataHarness.rows_text(hud_rows),
		SOUND: DataHarness.rows_text(sound_rows),
		PAIRS: DataHarness.rows_text(pair_rows),
	}, schemas)


func test_a_key_in_its_own_files_slug_passes() -> void:
	var harness: DataHarness = _load([{"id": "settings.language", "default": 0}], [{"id": "hud.aim_mark", "default": 1}], [])

	assert_eq(harness.report.entries().size(), 0)
	assert_eq(harness.catalog.records(&"settings_options").size(), 2)


func test_a_key_of_another_slug_is_refused_naming_file_key_and_slug() -> void:
	var harness: DataHarness = _load([], [{"id": "sound.master_volume", "default": 1}], [])

	assert_eq(harness.report.entries().size(), 1)
	var entry: ReportEntry = harness.report.entries()[0]
	assert_eq(entry.outcome, ValidationReport.Outcome.REFUSED)
	assert_eq(entry.file, HUD)
	assert_true(entry.found.contains("sound.master_volume"), entry.found)
	assert_true(entry.expected.contains("hud"), entry.expected)
	assert_eq(harness.catalog.records(&"settings_options").size(), 0)


func test_extra_rows_follow_the_owners_in_schema_order() -> void:
	var harness: DataHarness = _load([{"id": "settings.a", "default": 1}], [{"id": "hud.b", "default": 2}], [{"id": "sound.c", "default": 3}])

	assert_eq(harness.report.entries().size(), 0)
	assert_eq(harness.catalog.records(&"settings_options").size(), 3)


func test_one_id_space_across_the_owner_and_extra_files() -> void:
	var owner_schema: Schema = Schema.new(&"two")
	var rows: RowSpec = RowSpec.new()
	rows.ident(&"id")
	owner_schema.table_file(&"two_rows", 1, true, rows, func(row: Dictionary) -> RefCounted: return RefCounted.new())
	var extra_schema: Schema = Schema.new(&"x")
	extra_schema.extra_rows_file(&"x_rows", 1, false, &"two_rows")
	var schemas: Array[Schema] = [owner_schema, extra_schema]

	var harness: DataHarness = DataHarness.run({
		"res://assets/data/two/two_rows.json": DataHarness.rows_text([{"id": "same"}]),
		"res://assets/data/x/x_rows.json": DataHarness.rows_text([{"id": "same"}, {"id": "other"}]),
	}, schemas)

	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1)
	assert_eq(harness.report.entries()[0].file, "res://assets/data/x/x_rows.json")
	assert_eq(harness.catalog.records(&"two_rows").size(), 2)


func test_the_fifth_accepted_row_is_refused_and_refused_rows_do_not_count() -> void:
	var owner_rows: Array = [{"id": "settings.a", "default": 1}, {"id": "settings.b", "default": 1}]
	var hud_rows: Array = [{"id": "hud.bad", "default": 99}, {"id": "hud.c", "default": 1}, {"id": "hud.d", "default": 1}]
	var sound_rows: Array = [{"id": "sound.e", "default": 1}]

	var harness: DataHarness = _load(owner_rows, hud_rows, sound_rows)

	assert_eq(harness.catalog.records(&"settings_options").size(), 4)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 2)
	var limit_entry: ReportEntry = harness.report.entries()[1]
	assert_eq(limit_entry.file, SOUND)
	assert_true(limit_entry.expected.contains("4"), limit_entry.expected)


func test_rows_are_reported_under_their_own_file() -> void:
	var harness: DataHarness = _load([{"id": "settings.a", "default": 99}], [{"id": "hud.b", "default": 99}], [])

	assert_eq(harness.report.entries()[0].file, OPTIONS)
	assert_eq(harness.report.entries()[1].file, HUD)


func test_a_two_field_key_finds_3_repeated_as_3_point_0() -> void:
	var harness: DataHarness = _load([], [], [], [{"name": 3, "bearer": "x"}, {"name": 3.0, "bearer": "x"}, {"name": 3, "bearer": "y"}])

	assert_eq(harness.catalog.records(&"settings_pairs").size(), 2)
	assert_eq(harness.report.entries().size(), 1)
	var entry: ReportEntry = harness.report.entries()[0]
	assert_true(entry.key_path.contains("row 2"), entry.key_path)
	assert_true(entry.found.contains("row 1"), entry.found)


func test_a_limit_from_a_knob_refuses_rows_past_it() -> void:
	var schema: Schema = Schema.new(&"lim")
	var knobs: RowSpec = RowSpec.new()
	knobs.whole(&"cap", 1, 10)
	schema.knobs_file(&"lim_knobs", 1, true, knobs, Callable())
	var rows: RowSpec = RowSpec.new().max_rows_from_knob(&"lim_knobs", &"cap")
	rows.ident(&"id")
	schema.table_file(&"lim_rows", 1, true, rows, func(row: Dictionary) -> RefCounted: return RefCounted.new())
	var schemas: Array[Schema] = [schema]

	var harness: DataHarness = DataHarness.run({
		"res://assets/data/lim/lim_knobs.json": DataHarness.knobs_text({"cap": 2}),
		"res://assets/data/lim/lim_rows.json": DataHarness.rows_text([{"id": "a"}, {"id": "b"}, {"id": "c"}]),
	}, schemas)

	assert_eq(harness.catalog.records(&"lim_rows").size(), 2)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1)
