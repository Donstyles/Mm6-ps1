## Story 013: Text.line gives the player's language, then English, then [key], and logs each
## miss once (ADR-0007 Validation 12).
extends "res://tests/support/test_case.gd"

const EN_UI: String = "res://assets/text/en/ui.json"
const XX_UI: String = "res://assets/text/xx/ui.json"


func _table(group: String, language: String, entries: Dictionary) -> String:
	return JSON.stringify({"schema": 1, "language": language, "group": group, "entries": entries})


func _english() -> Dictionary:
	return {
		"ui.hud.paused": {"words": "Paused", "note": "n"},
		"ui.hud.only_english": {"words": "English only", "note": "n"},
		"ui.hud.greet": {"words": "Hello {name}", "note": "n"},
	}


func _make(files: Dictionary) -> Array:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var logger: Log = Log.new(sink)
	var text: Text = Text.new(MemoryDataSource.new(files), logger)
	var report: ValidationReport = ValidationReport.new()
	text.load_language(&"xx", report)
	return [text, report, sink]


func _files() -> Dictionary:
	return {
		EN_UI: _table("ui", "en", _english()),
		XX_UI: _table("ui", "xx", {"ui.hud.paused": {"words": "Pausiert", "note": "n"}, "ui.hud.greet": {"words": "Hallo {name}", "note": "n"}}),
	}


func _warns(sink: RecordingLogSink) -> int:
	var count: int = 0
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.WARN and entry[1] == &"text":
			count += 1
	return count


func test_a_key_in_the_language_gives_its_words() -> void:
	var made: Array = _make(_files())

	assert_eq((made[0] as Text).line(&"ui.hud.paused"), "Pausiert")


func test_a_key_only_in_english_gives_the_english_words() -> void:
	var made: Array = _make(_files())

	assert_eq((made[0] as Text).line(&"ui.hud.only_english"), "English only")


func test_a_key_in_neither_gives_the_key_in_brackets() -> void:
	var made: Array = _make(_files())

	assert_eq((made[0] as Text).line(&"ui.hud.nothing"), "[ui.hud.nothing]")


func test_two_misses_of_the_same_key_log_one_warn_with_tag_text() -> void:
	var made: Array = _make(_files())
	var text: Text = made[0]

	text.line(&"ui.hud.nothing")
	text.line(&"ui.hud.nothing")

	assert_eq(_warns(made[2]), 1)


func test_a_value_is_filled_from_args() -> void:
	var made: Array = _make(_files())

	assert_eq((made[0] as Text).line(&"ui.hud.greet", {"name": "Ana"}), "Hallo Ana")


func test_a_missing_placeholder_stays_as_written_and_logs_once() -> void:
	var made: Array = _make(_files())
	var text: Text = made[0]

	assert_eq(text.line(&"ui.hud.greet"), "Hallo {name}")
	assert_eq(text.line(&"ui.hud.greet"), "Hallo {name}")
	assert_eq(_warns(made[2]), 1)


func test_a_bad_key_is_left_out_with_a_report_entry() -> void:
	var files: Dictionary = _files()
	var entries: Dictionary = _english()
	entries["Bad Key"] = {"words": "x", "note": "n"}
	entries["other.hud.wrong_group"] = {"words": "x", "note": "n"}
	entries["ui"] = {"words": "x", "note": "n"}
	files[EN_UI] = _table("ui", "en", entries)

	var made: Array = _make(files)

	assert_eq((made[1] as ValidationReport).count_of(ValidationReport.Outcome.REFUSED), 3)
	assert_eq((made[0] as Text).line(&"other.hud.wrong_group"), "[other.hud.wrong_group]")
	assert_false((made[1] as ValidationReport).stops_boot())


func test_an_entry_with_no_words_or_forms_is_left_out_with_a_report_entry() -> void:
	var files: Dictionary = _files()
	var entries: Dictionary = _english()
	entries["ui.hud.empty"] = {"note": "n"}
	files[EN_UI] = _table("ui", "en", entries)

	var made: Array = _make(files)

	assert_eq((made[1] as ValidationReport).count_of(ValidationReport.Outcome.REFUSED), 1)
	assert_false((made[0] as Text).has_words(&"ui.hud.empty"))


func test_a_repeated_key_is_reported_and_left_out() -> void:
	var files: Dictionary = _files()
	files[EN_UI] = '{"schema": 1, "language": "en", "group": "ui", "entries": {"ui.a.b": {"words": "1", "note": "n"}, "ui.a.b": {"words": "2", "note": "n"}}}'

	var made: Array = _make(files)

	assert_eq((made[1] as ValidationReport).count_of(ValidationReport.Outcome.REFUSED), 1)
	assert_false((made[0] as Text).has_words(&"ui.a.b"))


func test_a_missing_language_gives_a_warning_that_never_stops_boot() -> void:
	var files: Dictionary = _files()
	files.erase(XX_UI)

	var made: Array = _make(files)

	assert_eq((made[1] as ValidationReport).count_of(ValidationReport.Outcome.WARNING), 1)
	assert_false((made[1] as ValidationReport).stops_boot())
	assert_eq((made[0] as Text).line(&"ui.hud.paused"), "Paused")


func test_no_text_at_all_is_warnings_and_never_a_stop() -> void:
	var made: Array = _make({})

	assert_false((made[1] as ValidationReport).stops_boot())
	assert_eq((made[0] as Text).line(&"sys.boot.failed.title"), "[sys.boot.failed.title]")


func test_a_file_that_is_not_json_is_a_warning_and_skipped() -> void:
	var files: Dictionary = _files()
	files[XX_UI] = "{nope"

	var made: Array = _make(files)

	assert_eq((made[1] as ValidationReport).count_of(ValidationReport.Outcome.WARNING), 1)
	assert_eq((made[0] as Text).line(&"ui.hud.paused"), "Paused")


func test_check_keys_warns_on_each_key_with_no_english_words() -> void:
	var made: Array = _make(_files())
	var report: ValidationReport = ValidationReport.new()
	var keys: Array[StringName] = [&"ui.hud.paused", &"cond.rat.name"]

	(made[0] as Text).check_keys(keys, report)

	assert_eq(report.count_of(ValidationReport.Outcome.WARNING), 1)


