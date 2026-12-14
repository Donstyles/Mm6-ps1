## World queries story 029b: a table declared with `RowSpec.whole_file()` (a file whose order is an
## index) is refused whole on any row fault: an unknown key, a wrong-kind value, a missing field, a
## failed row check, a repeated key, a row that is not an object or a reference to no row. One
## fault names the row and the field, and no row of the file is kept. A table without it keeps
## ADR-0007 Decision 2 (an unknown key warns, a bad row is refused alone). A cross-file check can
## ask whether a table's file was refused. `Resource` records go into a typed array of their own
## script (`_sealed_array` types on the script's native base).
extends "res://tests/support/test_case.gd"

const STEPS: String = "res://assets/data/whole/whole_steps.json"
const KINDS: String = "res://assets/data/whole/whole_kinds.json"
const STEPS_ID: StringName = &"whole_steps"
## The size a row check refuses (a row check's fault, not a range's).
const UNLUCKY: int = 7


## A `Resource` record, as ADR-0001's `NavClass` is.
class StepRecord:
	extends Resource
	var id: StringName = &""
	var size: int = 0

	static func from_row(row: Dictionary) -> StepRecord:
		var record: StepRecord = StepRecord.new()
		record.id = row["id"]
		record.size = row["size"]
		return record


class WholeSchema:
	extends Schema
	## Whether `whole_steps` was refused, as the cross-file check saw it.
	var seen_refused: Array[bool] = []

	func _init(whole: bool, required: bool) -> void:
		super(&"whole")
		var kinds: RowSpec = RowSpec.new()
		kinds.ident(&"id")
		table_file(&"whole_kinds", 1, false, kinds, func(_row: Dictionary) -> RefCounted: return RefCounted.new())
		var steps: RowSpec = RowSpec.new()
		steps.ident(&"id")
		steps.whole(&"size", 0, 10)
		steps.ref(&"kind", &"whole_kinds")
		steps.check_row(WholeSchema.refuse_unlucky)
		if whole:
			steps.whole_file()
		table_file(STEPS_ID, 1, required, steps, StepRecord.from_row)
		check_across(note_refused)

	static func refuse_unlucky(row: Dictionary, out: CheckSink) -> void:
		if int(row["size"]) == UNLUCKY:
			out.refuse_row("size", "not %d" % UNLUCKY, row["size"])

	func note_refused(view: DataView, _out: CheckSink) -> void:
		seen_refused.append(view.table_refused(STEPS_ID))


func _good_rows() -> Array:
	return [
		{"id": "first", "size": 1, "kind": "stone"},
		{"id": "second", "size": 2, "kind": "stone"},
		{"id": "third", "size": 3, "kind": "stone"},
	]


# The good rows with row 2 (index 1) changed by `changes`; a null value erases the key.
func _rows_with_second(changes: Dictionary) -> Array:
	var rows: Array = _good_rows()
	for key: String in changes:
		if changes[key] == null:
			rows[1].erase(key)
		else:
			rows[1][key] = changes[key]
	return rows


func _load(rows: Array, schema: WholeSchema) -> DataHarness:
	return DataHarness.run({
		STEPS: DataHarness.rows_text(rows),
		KINDS: DataHarness.rows_text([{"id": "stone"}]),
	}, [schema] as Array[Schema])


# Asserts one STOP entry naming every word of `words`, "file refused", and no record kept.
func _assert_refused_whole(harness: DataHarness, words: Array[String]) -> void:
	assert_eq(harness.report.entries().size(), 1, "one fault: %s" % str(harness.report.as_lines()))
	assert_true(harness.report.stops_boot(), "a required file refused stops Boot")
	if harness.report.entries().size() == 1:
		var entry: ReportEntry = harness.report.entries()[0]
		assert_eq(entry.outcome, ValidationReport.Outcome.STOP, entry.as_line())
		assert_eq(entry.file, STEPS)
		assert_true(entry.consequence.contains("file refused"), entry.as_line())
		for word: String in words:
			assert_true(entry.as_line().contains(word), "the fault names %s: %s" % [word, entry.as_line()])
	assert_eq(harness.catalog.records(STEPS_ID).size(), 0, "no row of the file is kept")


# --- whole_file -----------------------------------------------------------------------------------

func test_a_whole_file_table_with_good_rows_keeps_them_all_in_order() -> void:
	var harness: DataHarness = _load(_good_rows(), WholeSchema.new(true, true))

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var ids: Array[StringName] = []
	for record: StepRecord in harness.catalog.records(STEPS_ID):
		ids.append(record.id)
	assert_eq(ids, [&"first", &"second", &"third"] as Array[StringName])


func test_whole_file_returns_the_spec_and_sets_the_option() -> void:
	var spec: RowSpec = RowSpec.new()

	assert_false(spec.refuse_file_on_row_fault, "off by default")
	assert_true(spec.whole_file() == spec, "a builder call returns the spec")
	assert_true(spec.refuse_file_on_row_fault)


func test_an_unknown_key_refuses_the_whole_file_naming_row_and_key() -> void:
	_assert_refused_whole(_load(_rows_with_second({"sise": 3}), WholeSchema.new(true, true)),
			["row 2", "sise", "unknown key"])


func test_a_wrong_kind_value_refuses_the_whole_file_naming_row_and_field() -> void:
	_assert_refused_whole(_load(_rows_with_second({"size": "two"}), WholeSchema.new(true, true)),
			["row 2.size", "two"])


func test_a_missing_field_refuses_the_whole_file_naming_row_and_field() -> void:
	_assert_refused_whole(_load(_rows_with_second({"size": null}), WholeSchema.new(true, true)),
			["row 2.size", "missing"])


func test_a_failed_row_check_refuses_the_whole_file_naming_row_and_field() -> void:
	_assert_refused_whole(_load(_rows_with_second({"size": UNLUCKY}), WholeSchema.new(true, true)),
			["row 2", "size", str(UNLUCKY)])


func test_a_repeated_key_refuses_the_whole_file_naming_row_and_key() -> void:
	_assert_refused_whole(_load(_rows_with_second({"id": "first"}), WholeSchema.new(true, true)),
			["row 2.id", "first", "row 1"])


func test_a_row_that_is_not_an_object_refuses_the_whole_file_naming_the_row() -> void:
	var rows: Array = _good_rows()
	rows[1] = 5

	_assert_refused_whole(_load(rows, WholeSchema.new(true, true)), ["row 2", "an object"])


func test_a_reference_to_no_row_refuses_the_whole_file_naming_row_and_field() -> void:
	_assert_refused_whole(_load(_rows_with_second({"kind": "glass"}), WholeSchema.new(true, true)),
			["row 2.kind", "glass"])


func test_an_optional_whole_file_table_refused_is_read_as_empty_without_stopping_boot() -> void:
	var harness: DataHarness = _load(_rows_with_second({"sise": 3}), WholeSchema.new(true, false))

	assert_eq(harness.report.entries().size(), 1, str(harness.report.as_lines()))
	assert_false(harness.report.stops_boot())
	assert_eq(harness.report.entries()[0].outcome, ValidationReport.Outcome.REFUSED)
	assert_eq(harness.catalog.records(STEPS_ID).size(), 0)


func test_a_cross_file_check_sees_whether_the_table_was_refused() -> void:
	var refused: WholeSchema = WholeSchema.new(true, true)
	var kept: WholeSchema = WholeSchema.new(true, true)

	_load(_rows_with_second({"size": "two"}), refused)
	_load(_good_rows(), kept)

	assert_eq(refused.seen_refused, [true] as Array[bool])
	assert_eq(kept.seen_refused, [false] as Array[bool])


# --- without whole_file (ADR-0007 Decision 2 unchanged) -------------------------------------------

func test_without_whole_file_an_unknown_key_warns_and_the_row_is_kept() -> void:
	var harness: DataHarness = _load(_rows_with_second({"sise": 3}), WholeSchema.new(false, true))

	assert_eq(harness.report.entries().size(), 1, str(harness.report.as_lines()))
	assert_eq(harness.report.entries()[0].outcome, ValidationReport.Outcome.WARNING)
	assert_eq(harness.catalog.records(STEPS_ID).size(), 3)


func test_without_whole_file_a_bad_row_is_refused_alone() -> void:
	for changes: Dictionary in [{"size": "two"}, {"size": null}, {"size": UNLUCKY}, {"id": "first"}, {"kind": "glass"}]:
		var schema: WholeSchema = WholeSchema.new(false, true)
		var harness: DataHarness = _load(_rows_with_second(changes), schema)

		assert_eq(harness.report.entries().size(), 1, "%s: %s" % [changes, harness.report.as_lines()])
		assert_false(harness.report.stops_boot(), str(changes))
		assert_eq(harness.catalog.records(STEPS_ID).size(), 2, "the other rows kept: %s" % changes)
		assert_eq(schema.seen_refused, [false] as Array[bool], "the table is not refused: %s" % changes)


# --- typed records --------------------------------------------------------------------------------

func test_resource_records_go_into_a_typed_array_of_their_script() -> void:
	var harness: DataHarness = _load(_good_rows(), WholeSchema.new(true, true))

	var records: Array[StepRecord] = harness.catalog.records(STEPS_ID)

	assert_eq(records.size(), 3)
	assert_eq(records.get_typed_builtin(), TYPE_OBJECT)
	assert_eq(records.get_typed_class_name(), &"Resource")
	assert_true(records.get_typed_script() == StepRecord, "typed with the record's script")
	assert_true(records.is_read_only())


func test_an_empty_resource_table_is_typed_from_its_record_maker() -> void:
	var harness: DataHarness = _load([], WholeSchema.new(true, true))

	var records: Array = harness.catalog.records(STEPS_ID)

	assert_eq(records.size(), 0)
	assert_eq(records.get_typed_class_name(), &"Resource")
	assert_true(records.get_typed_script() == StepRecord, "typed with the record maker's script")
