## Story 016 (found by it): the keys data names are the keys it sets; an unset nullable text
## key names nothing (ADR-0007 Decision 9).
extends "res://tests/support/test_case.gd"

const DEFS: String = "res://assets/data/nam/nam_defs.json"


class NamSchema:
	extends Schema

	func _init() -> void:
		super(&"nam")
		var defs: RowSpec = RowSpec.new().text_keys_from_id(PackedStringArray(["sound.%s.name"]))
		defs.ident(&"id")
		defs.text_key(&"caption_key").nullable()
		table_file(&"nam_defs", 1, true, defs, func(row: Dictionary) -> RefCounted: return RefCounted.new())


func _load(rows: Array) -> DataHarness:
	var schemas: Array[Schema] = [NamSchema.new()]
	return DataHarness.run({DEFS: DataHarness.rows_text(rows)}, schemas)


func test_an_unset_nullable_text_key_names_no_key() -> void:
	var harness: DataHarness = _load([{"id": "a", "caption_key": null}, {"id": "b", "caption_key": "ui.cap.b"}, {"id": "c"}])

	assert_eq(harness.report.entries().size(), 0)
	assert_eq(harness.catalog.named_text_keys(), [&"sound.a.name", &"ui.cap.b", &"sound.b.name", &"sound.c.name"] as Array[StringName])
