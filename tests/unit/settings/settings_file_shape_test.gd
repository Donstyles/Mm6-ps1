## Settings story 003 (TR-settings-003): a file's version is decided first, and a wrong shape
## makes it damaged (ADR-0015 Decisions 3 and 4, Validation 2).
extends "res://tests/support/test_case.gd"

var _report: ValidationReport = ValidationReport.new()


func _step(body: Dictionary) -> Variant:
	return body


func _one_step() -> SettingsMigrations:
	var steps: Array[Callable] = [_step]
	return SettingsMigrations.new(steps, steps)


func _parse(text: String, repeat_is_damage: bool = false) -> Variant:
	return OptionsReader.parse_text(text, "user://x.json", repeat_is_damage, _report)


func test_schema_of_gives_minus_one_for_a_bad_version() -> void:
	for text: String in ['{"schema": "1"}', '{"schema": 1.5}', '{"schema": 0}', '{"schema": -1}', '{"schema": 1e400}', '{"knobs": {}}']:
		assert_eq(OptionsReader.schema_of(_parse(text)), -1, text)


func test_schema_of_gives_the_version_and_minus_one_for_a_non_object() -> void:
	assert_eq(OptionsReader.schema_of(_parse('{"schema": 1}')), 1)
	assert_eq(OptionsReader.schema_of(_parse('{"schema": 2.0}')), 2)
	assert_eq(OptionsReader.schema_of(_parse("[1]")), -1)
	assert_eq(OptionsReader.schema_of(null), -1)


func test_state_of_tells_good_newer_and_damaged_for_both_files() -> void:
	var migrations: SettingsMigrations = _one_step()

	assert_eq(OptionsReader.state_of(_parse('{"schema": 1}'), migrations.options_version()), OptionsReader.FileState.GOOD)
	assert_eq(OptionsReader.state_of(_parse('{"schema": 2}'), migrations.options_version()), OptionsReader.FileState.GOOD)
	assert_eq(OptionsReader.state_of(_parse('{"schema": 3}'), migrations.options_version()), OptionsReader.FileState.NEWER)
	assert_eq(OptionsReader.state_of(_parse('{"schema": 3}'), migrations.bindings_version()), OptionsReader.FileState.NEWER)
	assert_eq(OptionsReader.state_of(_parse('{"schema": "1"}'), 2), OptionsReader.FileState.DAMAGED)


func test_migrations_count_steps_plus_one() -> void:
	var none: Array[Callable] = []

	assert_eq(SettingsMigrations.new(none, none).options_version(), 1)
	assert_eq(_one_step().bindings_version(), 2)


func test_a_repeated_key_in_the_options_file_reads_the_last_with_one_warning_and_its_line() -> void:
	var parsed: Variant = _parse('{"schema": 1,\n"knobs": {"a": 1,\n"a": 2}}')

	assert_eq(parsed["knobs"]["a"], 2.0)
	assert_eq(_report.count_of(ValidationReport.Outcome.WARNING), 1)
	assert_true(_report.entries()[0].key_path.contains("3"), _report.entries()[0].key_path)


func test_a_repeated_key_in_the_bindings_file_makes_it_damaged() -> void:
	var parsed: Variant = _parse('{"schema": 1, "schema": 1, "rows": []}', true)

	assert_null(parsed)
	assert_eq(_report.entries().size(), 1)


func test_a_trailing_comma_is_one_warning_in_either_file() -> void:
	assert_not_null(_parse('{"schema": 1, "knobs": {"a": 1,}}'))
	assert_not_null(_parse('{"schema": 1, "rows": [],}', true))

	assert_eq(_report.count_of(ValidationReport.Outcome.WARNING), 2)


func test_text_that_is_not_json_gives_null() -> void:
	assert_null(_parse('{"schema": 1, "knobs": '))
	assert_null(_parse(""))


func test_a_top_level_array_and_a_missing_knobs_make_the_options_file_damaged() -> void:
	var reader: OptionsReader = OptionsReader.new([] as Array[OptionDef])
	var out_set: Dictionary = {}

	assert_false(reader.read_options(_parse("[]"), out_set, _report))
	assert_false(reader.read_options(_parse('{"schema": 1}'), out_set, _report))
