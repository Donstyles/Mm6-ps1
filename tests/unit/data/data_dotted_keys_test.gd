## Story 005: dotted keys follow the dotted-name rule; a reference to a refused key is refused.
extends "res://tests/support/test_case.gd"

const NAMES: String = "res://assets/data/dk/dk_names.json"
const USERS: String = "res://assets/data/dk/dk_users.json"


# `dk_names` is keyed by a dotted key; `dk_users` refers to it; `dk_chain` refers to `dk_users`.
class DottedSchema:
	extends Schema

	func _init() -> void:
		super(&"dk")
		var names: RowSpec = RowSpec.new()
		names.dotted_key(&"id")
		table_file(&"dk_names", 1, true, names, func(row: Dictionary) -> RefCounted: return RefCounted.new())
		var users: RowSpec = RowSpec.new()
		users.ident(&"id")
		users.ref(&"name", &"dk_names")
		table_file(&"dk_users", 1, true, users, func(row: Dictionary) -> RefCounted: return RefCounted.new())
		var chain: RowSpec = RowSpec.new()
		chain.ident(&"id")
		chain.ref(&"user", &"dk_users")
		table_file(&"dk_chain", 1, true, chain, func(row: Dictionary) -> RefCounted: return RefCounted.new())


func _load(name_rows: Array, user_rows: Array, chain_rows: Array = []) -> DataHarness:
	var schemas: Array[Schema] = [DottedSchema.new()]
	return DataHarness.run({
		NAMES: DataHarness.rows_text(name_rows),
		USERS: DataHarness.rows_text(user_rows),
		"res://assets/data/dk/dk_chain.json": DataHarness.rows_text(chain_rows),
	}, schemas)


func test_good_dotted_key_is_accepted() -> void:
	var harness: DataHarness = _load([{"id": "a.b_c.d1"}, {"id": "single"}], [])

	assert_eq(harness.report.entries().size(), 0)
	assert_eq(harness.catalog.records(&"dk_names").size(), 2)


func test_each_bad_dotted_key_is_refused_with_one_entry() -> void:
	var bad: Array[String] = ["A.b", "a..b", ".a", "a.", "a.1b", "a.b\n", "", "a b"]
	for text: String in bad:
		var harness: DataHarness = _load([{"id": text}], [])
		assert_eq(harness.report.entries().size(), 1, text.c_escape())
		assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1, text.c_escape())
		assert_eq(harness.catalog.records(&"dk_names").size(), 0, text.c_escape())


func test_a_ref_to_a_present_key_is_accepted() -> void:
	var harness: DataHarness = _load([{"id": "a.b"}], [{"id": "u", "name": "a.b"}])

	assert_eq(harness.report.entries().size(), 0)
	assert_eq(harness.catalog.records(&"dk_users").size(), 1)


func test_a_ref_to_a_refused_key_is_refused_in_its_turn() -> void:
	var harness: DataHarness = _load([{"id": "a..b"}, {"id": "ok.name"}], [{"id": "u", "name": "a..b"}, {"id": "v", "name": "ok.name"}])

	assert_eq(harness.report.entries().size(), 2)
	assert_eq(harness.catalog.records(&"dk_users").size(), 1)


func test_a_ref_to_a_key_that_never_existed_is_refused() -> void:
	var harness: DataHarness = _load([{"id": "a.b"}], [{"id": "u", "name": "x.y"}])

	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1)


func test_references_settle_across_a_chain_of_refusals() -> void:
	var harness: DataHarness = _load([{"id": "a..b"}], [{"id": "u", "name": "a..b"}], [{"id": "c", "user": "u"}])

	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 3)
	assert_eq(harness.catalog.records(&"dk_chain").size(), 0)
