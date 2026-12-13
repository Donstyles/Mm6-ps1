## Story 014: count_line picks the plural form, number marks thousands, and a language change
## refills in place (ADR-0007 Validation 13).
extends "res://tests/support/test_case.gd"

const EN_UI: String = "res://assets/text/en/ui.json"
const XX_UI: String = "res://assets/text/xx/ui.json"
const EN_SYS: String = "res://assets/text/en/sys.json"


func _table(group: String, language: String, entries: Dictionary) -> String:
	return JSON.stringify({"schema": 1, "language": language, "group": group, "entries": entries})


func _files() -> Dictionary:
	return {
		EN_UI: _table("ui", "en", {
			"ui.hud.coins": {"forms": {"one": "{count} coin", "other": "{count} coins"}, "note": "n"},
			"ui.hud.plain": {"words": "Plain {count}", "note": "n"},
			"ui.hud.paused": {"words": "Paused", "note": "n"},
		}),
		XX_UI: _table("ui", "xx", {"ui.hud.paused": {"words": "Pausiert", "note": "n"}}),
		EN_SYS: _table("sys", "en", {
			"sys.number.thousands_mark": {"words": ",", "note": "n"},
			"sys.number.decimal_mark": {"words": ".", "note": "n"},
		}),
	}


func _make() -> Text:
	var text: Text = Text.new(MemoryDataSource.new(_files()), Log.new(RecordingLogSink.new()))
	text.load_language(&"en", ValidationReport.new())
	return text


func test_count_one_gives_the_one_form() -> void:
	assert_eq(_make().count_line(&"ui.hud.coins", 1), "1 coin")


func test_count_zero_two_and_five_give_the_other_form_with_count_filled() -> void:
	var text: Text = _make()

	assert_eq(text.count_line(&"ui.hud.coins", 0), "0 coins")
	assert_eq(text.count_line(&"ui.hud.coins", 2), "2 coins")
	assert_eq(text.count_line(&"ui.hud.coins", 5), "5 coins")


func test_count_over_a_thousand_is_written_with_the_mark() -> void:
	assert_eq(_make().count_line(&"ui.hud.coins", 1234), "1,234 coins")


func test_count_line_on_a_words_entry_fills_count() -> void:
	assert_eq(_make().count_line(&"ui.hud.plain", 3), "Plain 3")


func test_count_line_for_a_missing_key_gives_the_key_in_brackets() -> void:
	assert_eq(_make().count_line(&"ui.hud.nothing", 2), "[ui.hud.nothing]")


func test_number_groups_thousands_and_keeps_decimals() -> void:
	assert_eq(_make().number(1234567.5, 1), "1,234,567.5")


func test_number_with_no_decimals_and_a_negative_value() -> void:
	var text: Text = _make()

	assert_eq(text.number(-1234.0, 0), "-1,234")
	assert_eq(text.number(999.0, 0), "999")
	assert_eq(text.number(0.25, 2), "0.25")


func test_number_without_a_sys_table_uses_plain_marks() -> void:
	var text: Text = Text.new(MemoryDataSource.new({}), Log.new(RecordingLogSink.new()))
	text.load_language(&"en", ValidationReport.new())

	assert_eq(text.number(1234.5, 1), "1,234.5")


func test_second_load_language_keeps_the_object_changes_lines_and_emits_once() -> void:
	var text: Text = _make()
	var emitted: Array[int] = [0]
	text.language_changed.connect(func() -> void: emitted[0] += 1)
	assert_eq(text.line(&"ui.hud.paused"), "Paused")

	text.load_language(&"xx", ValidationReport.new())

	assert_eq(text.line(&"ui.hud.paused"), "Pausiert")
	assert_eq(emitted[0], 1)
