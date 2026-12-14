## Lead ruling 2026-12-14 (Heroes and party story 001): the `text` field kind holds plain words, the
## player's own (ADR-0018 `HeroRecord.name_text`), not a text key. A string `min_length` to
## `max_length` characters, the upper limit tightened by `hi_from_knob`; anything else is refused
## like any other kind (ADR-0007 Decisions 4 and 5).
extends "res://tests/support/test_case.gd"

const ROWS_PATH: String = "res://assets/data/words/words_rows.json"
const KNOBS_PATH: String = "res://assets/data/words/words_knobs.json"


# One row's checked `said`, kept as the record.
class Said:
	extends RefCounted
	var said: Variant

	static func from_row(row: Dictionary) -> Said:
		var record: Said = Said.new()
		record.said = row["said"]
		return record


# A table `words_rows` with one text field of 1 to 14 characters, its top also read from the knob
# `words_knobs.said_max`.
class WordsSchema:
	extends Schema

	func _init() -> void:
		super(&"words")
		var knobs: RowSpec = RowSpec.new()
		knobs.whole(&"said_max", 1, 64)
		knobs_file(&"words_knobs", 1, true, knobs, func(_row: Dictionary) -> RefCounted: return RefCounted.new())
		var rows: RowSpec = RowSpec.new()
		rows.ident(&"id")
		rows.text(&"said", 1, 14).hi_from_knob(&"words_knobs", &"said_max").means("Words a person says.")
		table_file(&"words_rows", 1, true, rows, Said.from_row)


func _load(said: Variant, said_max: int = 64) -> DataHarness:
	var files: Dictionary = {
		KNOBS_PATH: DataHarness.knobs_text({"said_max": said_max}),
		ROWS_PATH: DataHarness.rows_text([{"id": "r", "said": said}]),
	}
	return DataHarness.run(files, [WordsSchema.new()] as Array[Schema])


func _kept(harness: DataHarness) -> Array[Said]:
	var found: Array[Said] = []
	for record: Variant in harness.catalog.records(&"words_rows"):
		found.append(record as Said)
	return found


func _refused_once(said: Variant, said_max: int = 64) -> bool:
	var harness: DataHarness = _load(said, said_max)
	return harness.report.entries().size() == 1 \
			and harness.report.count_of(ValidationReport.Outcome.REFUSED) == 1 \
			and _kept(harness).is_empty()


func test_text_takes_capitals_spaces_and_letters_beyond_a_to_z_as_a_string() -> void:
	for said: String in ["Aldith", "Corm the Bold", "Éowyn", "a"]:
		var harness: DataHarness = _load(said)

		assert_eq(harness.report.entries().size(), 0, "%s: %s" % [said, harness.report.as_lines()])
		var kept: Array[Said] = _kept(harness)
		assert_eq(kept.size(), 1, said)
		if kept.size() == 1:
			assert_eq(typeof(kept[0].said), TYPE_STRING, "%s is kept as a String" % said)
			assert_eq(kept[0].said, said)


func test_text_of_exactly_the_most_characters_is_taken_and_one_more_refused() -> void:
	assert_eq(_load("abcdefghijklmn").report.entries().size(), 0, "14 characters")
	assert_true(_refused_once("abcdefghijklmno"), "15 characters")


func test_text_shorter_than_the_least_is_refused() -> void:
	assert_true(_refused_once(""))


func test_text_refuses_a_number_a_bool_a_list_and_null() -> void:
	assert_true(_refused_once(3))
	assert_true(_refused_once(true))
	assert_true(_refused_once(["Aldith"]))
	assert_true(_refused_once(null))


func test_a_knob_limit_tighter_than_the_literal_holds() -> void:
	assert_eq(_load("Corm", 5).report.entries().size(), 0)
	assert_true(_refused_once("Aldith", 5), "6 characters over a knob of 5")


func test_the_literal_limit_holds_when_the_knob_is_wider() -> void:
	assert_true(_refused_once("abcdefghijklmno", 40), "15 characters over a literal of 14")


func test_length_is_counted_in_characters_not_bytes() -> void:
	assert_eq(_load("Éowyn", 5).report.entries().size(), 0, "5 characters, 6 bytes in UTF-8")


func test_a_refusal_names_the_field_and_the_limits() -> void:
	var harness: DataHarness = _load("Aldith", 5)

	var entries: Array[ReportEntry] = harness.report.entries()

	assert_eq(entries.size(), 1)
	if entries.size() == 1:
		assert_eq(entries[0].key_path, "row 1.said")
		assert_true(entries[0].expected.contains("1 to 5 characters"), entries[0].as_line())


func test_the_kind_holds_a_string_and_the_doc_shows_its_length() -> void:
	var schema: WordsSchema = WordsSchema.new()
	var field: FieldSpec = schema.files[1].rows.field_named(&"said")

	assert_eq(field.kind, FieldSpec.Kind.TEXT)
	assert_eq(field.value_type(), TYPE_STRING)
	assert_eq(schema.faults(), PackedStringArray())
	assert_true(SchemaDoc.render(schema).contains("| said | text | 1 to from words_knobs.said_max characters |"), SchemaDoc.render(schema))
