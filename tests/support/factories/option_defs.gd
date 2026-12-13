## Builds sealed `OptionDef`s for other modules' tests, without a catalog (ADR-0015 Decision 2).
class_name OptionDefs
extends RefCounted


## A `whole` option `id` held to `lo`..`hi`, default `default_value`.
static func whole(id: StringName, lo: int, hi: int, default_value: int) -> OptionDef:
	var row: Dictionary = _row(id, &"whole")
	row["lo"] = float(lo)
	row["lo_set"] = true
	row["hi"] = float(hi)
	row["hi_set"] = true
	row["default_number"] = float(default_value)
	row["default_number_set"] = true
	return OptionDef.from_row(row)


## A `number` option `id` held to `lo`..`hi`, default `default_value`.
static func number(id: StringName, lo: float, hi: float, default_value: float) -> OptionDef:
	var row: Dictionary = _row(id, &"number")
	row["lo"] = lo
	row["lo_set"] = true
	row["hi"] = hi
	row["hi_set"] = true
	row["default_number"] = default_value
	row["default_number_set"] = true
	return OptionDef.from_row(row)


## A `flag` option `id`.
static func flag(id: StringName, default_value: bool) -> OptionDef:
	var row: Dictionary = _row(id, &"flag")
	row["default_flag"] = default_value
	row["default_flag_set"] = true
	return OptionDef.from_row(row)


## A `word` option `id` with the listed `words`.
static func word(id: StringName, words: Array[StringName], default_value: StringName) -> OptionDef:
	var row: Dictionary = _row(id, &"word")
	row["words"] = words
	row["default_word"] = default_value
	row["default_word_set"] = true
	return OptionDef.from_row(row)


## An `idents` option `id` keeping `max_items` items at most (0 for no limit).
static func idents(id: StringName, max_items: int, default_value: Array[StringName] = []) -> OptionDef:
	var row: Dictionary = _row(id, &"idents")
	row["max_items"] = max_items
	row["default_idents"] = default_value
	return OptionDef.from_row(row)


static func _row(id: StringName, kind: StringName) -> Dictionary:
	var words: Array[StringName] = []
	var none: Array[StringName] = []
	return {
		"id": id, "kind": kind,
		"lo": NAN, "lo_set": false, "hi": NAN, "hi_set": false,
		"words": words, "max_items": 0,
		"default_number": NAN, "default_number_set": false,
		"default_flag": false, "default_flag_set": false,
		"default_word": &"", "default_word_set": false,
		"default_idents": none,
	}
