## Four planted schema faults for `data_schemas_test.gd` (ADR-0007 Validation 9).
class_name FaultySchemas
extends RefCounted


## A `one_of` that mixes whole numbers and a word.
class MixedOneOf:
	extends Schema

	func _init() -> void:
		super(&"mix")
		var knobs: RowSpec = RowSpec.new()
		knobs.one_of(&"mode", [1, "two"])
		knobs_file(&"mix_knobs", 1, true, knobs, Callable())


## An optional knobs file whose field has no default.
class NoDefault:
	extends Schema

	func _init() -> void:
		super(&"nod")
		var knobs: RowSpec = RowSpec.new()
		knobs.whole(&"n", 0, 9)
		knobs_file(&"nod_knobs", 1, false, knobs, Callable())


## Two knobs whose limits read each other.
class Cycle:
	extends Schema

	func _init() -> void:
		super(&"cyc")
		var knobs: RowSpec = RowSpec.new()
		knobs.number(&"a", 0.0, 1.0).hi_from_knob(&"cyc_knobs", &"b")
		knobs.number(&"b", 0.0, 1.0).hi_from_knob(&"cyc_knobs", &"a")
		knobs_file(&"cyc_knobs", 1, true, knobs, Callable())


## A reference to a table keyed by a number.
class RefToNumber:
	extends Schema

	func _init() -> void:
		super(&"rtn")
		var numbered: RowSpec = RowSpec.new()
		numbered.number(&"id", 0.0, 9.0)
		table_file(&"rtn_numbered", 1, true, numbered, Callable())
		var users: RowSpec = RowSpec.new()
		users.ident(&"id")
		users.ref(&"target", &"rtn_numbered")
		table_file(&"rtn_users", 1, true, users, Callable())


## A `list_of` field marked nullable: only a single value can be null (code review, 2026-12-13).
class NullableList:
	extends Schema

	func _init() -> void:
		super(&"nul")
		var knobs: RowSpec = RowSpec.new()
		var item: RowSpec = RowSpec.new()
		knobs.list_of(&"names", item.ident(&"name"), 0, 4).nullable()
		knobs_file(&"nul_knobs", 1, true, knobs, Callable())
