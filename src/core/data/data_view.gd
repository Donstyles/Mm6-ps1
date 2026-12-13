## What a cross-file check may read: the checked knob values and table rows
## (ADR-0007 Decision 6 step 5). Made by the catalog.
class_name DataView
extends RefCounted

var _knobs: Dictionary
var _tables: Dictionary


## Builds a view over `knobs` (file id to a Dictionary of knob values) and `tables` (table id to
## an Array of row Dictionaries).
func _init(knobs: Dictionary, tables: Dictionary) -> void:
	_knobs = knobs
	_tables = tables


## Returns the checked value of `knob` in `file_id`, or null.
func knob_value(file_id: StringName, knob: StringName) -> Variant:
	var values: Dictionary = _knobs.get(file_id, {})
	return values.get(knob)


## Returns the checked rows of `table_id`, in order.
func rows_of_table(table_id: StringName) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var held: Array = _tables.get(table_id, [])
	for row: Variant in held:
		rows.append(row as Dictionary)
	return rows
