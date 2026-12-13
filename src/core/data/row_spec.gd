## The fields of a knobs file, a table row or a nested object, and the checks on them
## (ADR-0007 Key Interfaces). Builder calls that return `RowSpec` return `self`; field calls
## return the new `FieldSpec`.
class_name RowSpec
extends RefCounted

## Every field, in declaration order.
var fields: Array[FieldSpec] = []
## The fields that together key a row; compared converted.
var key_fields: Array[StringName] = [&"id"]
## Most rows accepted, or -1 for no limit; a knob limit is `row_limit_file`/`row_limit_knob`.
var row_limit: int = -1
var row_limit_file: StringName = &""
var row_limit_knob: StringName = &""
## Row checks, each `func(row: Dictionary, out: CheckSink) -> void`.
var row_checks: Array[Callable] = []
## Patterns of text keys a row's `id` names, such as `cond.%s.name`.
var text_key_patterns: PackedStringArray = PackedStringArray()
## True when each row's first key part must equal its file's slug.
var slug_must_match: bool = false


## Sets the fields that key a row.
func keyed_by(key_names: Array[StringName]) -> RowSpec:
	key_fields = key_names
	return self


## Limits the accepted rows, the owner's and every extra file's together.
func max_rows(count: int) -> RowSpec:
	row_limit = count
	return self


## Limits the accepted rows by a knob.
func max_rows_from_knob(file_id: StringName, knob: StringName) -> RowSpec:
	row_limit_file = file_id
	row_limit_knob = knob
	return self


## Adds a row check: `func(row: Dictionary, out: CheckSink) -> void`, run on the converted row.
func check_row(check: Callable) -> RowSpec:
	row_checks.append(check)
	return self


## Names the text keys each row's id gives, for `ident` keyed tables.
func text_keys_from_id(patterns: PackedStringArray) -> RowSpec:
	text_key_patterns = patterns
	return self


## Requires each row's first key part to equal the slug of the file it came from.
func key_slug_is_file_slug() -> RowSpec:
	slug_must_match = true
	return self


## Declares a whole number field, held to `lo`..`hi`.
func whole(key: StringName, lo: int, hi: int, unit: StringName = &"") -> FieldSpec:
	var spec: FieldSpec = _add(key, FieldSpec.Kind.WHOLE)
	spec.lo = float(lo)
	spec.hi = float(hi)
	spec.unit = unit
	return spec


## Declares a number field, held to `lo`..`hi`.
func number(key: StringName, lo: float, hi: float, unit: StringName = &"") -> FieldSpec:
	var spec: FieldSpec = _add(key, FieldSpec.Kind.NUMBER)
	spec.lo = lo
	spec.hi = hi
	spec.unit = unit
	return spec


## Declares a true/false field.
func flag(key: StringName) -> FieldSpec:
	return _add(key, FieldSpec.Kind.FLAG)


## Declares a field that is one of the listed words, in exact case.
func word(key: StringName, words: Array[StringName]) -> FieldSpec:
	var spec: FieldSpec = _add(key, FieldSpec.Kind.WORD)
	spec.words = words
	return spec


## Declares a field that is one of `values`: all whole numbers, or all one other kind.
func one_of(key: StringName, values: Array) -> FieldSpec:
	var spec: FieldSpec = _add(key, FieldSpec.Kind.ONE_OF)
	spec.values = values
	return spec


## Declares an identifier field: lower-case letters, digits and `_`, a leading letter, 32 at most.
func ident(key: StringName) -> FieldSpec:
	return _add(key, FieldSpec.Kind.IDENT)


## Declares a dotted name field such as `creature.rat.windup`.
func dotted_key(key: StringName) -> FieldSpec:
	return _add(key, FieldSpec.Kind.DOTTED_KEY)


## Declares a text key field (Interface rule 32's key form).
func text_key(key: StringName) -> FieldSpec:
	return _add(key, FieldSpec.Kind.TEXT_KEY)


## Declares a reference to the key of a row in table `table_id`.
func ref(key: StringName, table_id: StringName) -> FieldSpec:
	var spec: FieldSpec = _add(key, FieldSpec.Kind.REF)
	spec.table_id = table_id
	return spec


## Declares a list whose every element is checked by `item`, `min_count` to `max_count` long.
func list_of(key: StringName, item: FieldSpec, min_count: int, max_count: int) -> FieldSpec:
	var spec: FieldSpec = _add(key, FieldSpec.Kind.LIST_OF)
	spec.item = item
	spec.min_count = min_count
	spec.max_count = max_count
	return spec


## Declares a list of objects, each checked by `rows` and refused alone.
func rows_of(key: StringName, rows: RowSpec, min_count: int, max_count: int, record_maker: Callable) -> FieldSpec:
	var spec: FieldSpec = _add(key, FieldSpec.Kind.ROWS_OF)
	spec.rows = rows
	spec.min_count = min_count
	spec.max_count = max_count
	spec.record_maker = record_maker
	return spec


## Declares a nested object checked by `fields`.
func object(key: StringName, fields: RowSpec, record_maker: Callable) -> FieldSpec:
	var spec: FieldSpec = _add(key, FieldSpec.Kind.OBJECT)
	spec.rows = fields
	spec.record_maker = record_maker
	return spec


## Returns the field with this key, or null.
func field_named(key: StringName) -> FieldSpec:
	for spec: FieldSpec in fields:
		if spec.key == key:
			return spec
	return null


func _add(key: StringName, kind: FieldSpec.Kind) -> FieldSpec:
	var spec: FieldSpec = FieldSpec.new()
	spec.key = key
	spec.kind = kind
	fields.append(spec)
	return spec
