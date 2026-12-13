## Sealed records for the data tests, in the form of ADR-0007's `ActDef` example: a setter per
## field that refuses a write once sealed, a `_sealed` that cannot be reopened, and `from_row`.
class_name DataTestRecords
extends RefCounted


## A table row: id, power, a list of tags and a nested shape.
class RowDef:
	extends RefCounted
	var id: StringName:
		set(value):
			if _write_ok(&"id"):
				id = value
	var power: int:
		set(value):
			if _write_ok(&"power"):
				power = value
	var tags: Array:
		set(value):
			if _write_ok(&"tags"):
				tags = value
	var shape: ShapeDef:
		set(value):
			if _write_ok(&"shape"):
				shape = value
	var parts: Array:
		set(value):
			if _write_ok(&"parts"):
				parts = value
	var _sealed: bool = false:
		set(value):
			if _sealed and not value:
				push_error("RowDef: a sealed record cannot be reopened")
				return
			_sealed = value

	static func from_row(row: Dictionary) -> RowDef:
		var record: RowDef = RowDef.new()
		record.id = row["id"]
		record.power = row["power"]
		record.tags = row["tags"]
		record.shape = row["shape"]
		record.parts = row["parts"]
		record._sealed = true
		return record

	func _write_ok(field: StringName) -> bool:
		if _sealed:
			push_error("RowDef is read-only: %s" % field)
		return not _sealed


## A nested object of a row.
class ShapeDef:
	extends RefCounted
	var width: float:
		set(value):
			if _write_ok(&"width"):
				width = value
	var _sealed: bool = false:
		set(value):
			if _sealed and not value:
				push_error("ShapeDef: a sealed record cannot be reopened")
				return
			_sealed = value

	static func from_row(row: Dictionary) -> ShapeDef:
		var record: ShapeDef = ShapeDef.new()
		record.width = row["width"]
		record._sealed = true
		return record

	func _write_ok(field: StringName) -> bool:
		if _sealed:
			push_error("ShapeDef is read-only: %s" % field)
		return not _sealed


## An element of a row's `parts` list.
class PartDef:
	extends RefCounted
	var label: StringName:
		set(value):
			if _write_ok(&"label"):
				label = value
	var _sealed: bool = false:
		set(value):
			if _sealed and not value:
				push_error("PartDef: a sealed record cannot be reopened")
				return
			_sealed = value

	static func from_row(row: Dictionary) -> PartDef:
		var record: PartDef = PartDef.new()
		record.label = row["label"]
		record._sealed = true
		return record

	func _write_ok(field: StringName) -> bool:
		if _sealed:
			push_error("PartDef is read-only: %s" % field)
		return not _sealed


## A knobs record with a plain number and a nullable one.
class KnobsDef:
	extends RefCounted
	var speed: float:
		set(value):
			if _write_ok(&"speed"):
				speed = value
	var reach_max: float:
		get:
			if not reach_max_set:
				push_error("KnobsDef: reach_max read while unset")
			return reach_max
		set(value):
			if _write_ok(&"reach_max"):
				reach_max = value
	var reach_max_set: bool:
		set(value):
			if _write_ok(&"reach_max_set"):
				reach_max_set = value
	var _sealed: bool = false:
		set(value):
			if _sealed and not value:
				push_error("KnobsDef: a sealed record cannot be reopened")
				return
			_sealed = value

	static func from_row(row: Dictionary) -> KnobsDef:
		var record: KnobsDef = KnobsDef.new()
		record.speed = row["speed"]
		record.reach_max_set = row["reach_max_set"]
		record.reach_max = row["reach_max"]
		record._sealed = true
		return record

	func _write_ok(field: StringName) -> bool:
		if _sealed:
			push_error("KnobsDef is read-only: %s" % field)
		return not _sealed
