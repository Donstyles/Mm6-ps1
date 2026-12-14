## One declared field: kind, limits and what a bad value does (ADR-0007 Decisions 4 and 5).
## Builder calls return `self`. Made by `RowSpec`; read by the catalog.
class_name FieldSpec
extends RefCounted

## The kinds of field (Decision 4).
enum Kind { WHOLE, NUMBER, FLAG, WORD, ONE_OF, IDENT, DOTTED_KEY, TEXT_KEY, REF, LIST_OF, ROWS_OF, OBJECT, TEXT }

## The JSON key.
var key: StringName
## The kind of value.
var kind: Kind
## Lower limit for WHOLE and NUMBER; least characters for TEXT.
var lo: float = 0.0
## Upper limit for WHOLE and NUMBER; most characters for TEXT.
var hi: float = 0.0
## The unit, for schema.md.
var unit: StringName = &""
## WORD: the listed words.
var words: Array[StringName] = []
## ONE_OF: the listed values.
var values: Array = []
## REF: the table whose key must exist.
var table_id: StringName = &""
## LIST_OF: the item's field spec.
var item: FieldSpec
## LIST_OF and ROWS_OF: least and most elements.
var min_count: int = 0
var max_count: int = 0
## ROWS_OF and OBJECT: the nested fields.
var rows: RowSpec
## ROWS_OF and OBJECT: builds the nested record from a checked row.
var record_maker: Callable
## The outcome for an out-of-range value, or -1 when not set.
var bad: int = -1
## True when `default_value` stands for an absent field.
var has_default: bool = false
var default_value: Variant = null
## The knob that gives the default, when not empty.
var default_file: StringName = &""
var default_knob: StringName = &""
## True when the field may be null or absent; the record then carries `<key>_set`.
var is_nullable: bool = false
## A limit read from another knob: file and knob, empty when none.
var lo_file: StringName = &""
var lo_knob: StringName = &""
var hi_file: StringName = &""
var hi_knob: StringName = &""
## WORD or IDENT: values the field may not take.
var excluded: Array[StringName] = []
## For schema.md: the meaning, the owning GDD and the registry name.
var meaning: String = ""
var owner_gdd: StringName = &""
var registry_name: StringName = &""


## Sets the outcome for a right-kind value out of range: `Schema.Bad.CLAMP` or `REPORT`.
func on_bad(outcome: Schema.Bad) -> FieldSpec:
	bad = outcome
	return self


## Gives the value that stands when the field is absent, a rule the GDD states.
func optional(default: Variant) -> FieldSpec:
	has_default = true
	default_value = default
	return self


## Gives the value of another knob as the default when the field is absent.
func optional_from_knob(file_id: StringName, knob: StringName) -> FieldSpec:
	default_file = file_id
	default_knob = knob
	return self


## Lets the field be null or absent; the record keeps its type and adds `<key>_set: bool`.
func nullable() -> FieldSpec:
	is_nullable = true
	return self


## Takes the lower limit from a knob too; the tighter limit holds.
func lo_from_knob(file_id: StringName, knob: StringName) -> FieldSpec:
	lo_file = file_id
	lo_knob = knob
	return self


## Takes the upper limit from a knob too; the tighter limit holds.
func hi_from_knob(file_id: StringName, knob: StringName) -> FieldSpec:
	hi_file = file_id
	hi_knob = knob
	return self


## Refuses these words (for WORD and IDENT).
func not_in(refused: Array[StringName]) -> FieldSpec:
	excluded = refused
	return self


## Says what the number means, for schema.md.
func means(text: String) -> FieldSpec:
	meaning = text
	return self


## Names the GDD that owns the value, for schema.md.
func owned_by(gdd: StringName) -> FieldSpec:
	owner_gdd = gdd
	return self


## Names the value in `design/registry/entities.yaml`.
func registry(entry: StringName) -> FieldSpec:
	registry_name = entry
	return self


## Returns the `Variant.Type` the record property holds for this field.
func value_type() -> int:
	match kind:
		Kind.WHOLE:
			return TYPE_INT
		Kind.NUMBER:
			return TYPE_FLOAT
		Kind.FLAG:
			return TYPE_BOOL
		Kind.WORD, Kind.IDENT, Kind.DOTTED_KEY, Kind.TEXT_KEY, Kind.REF:
			return TYPE_STRING_NAME
		Kind.ONE_OF:
			if not values.is_empty() and typeof(values[0]) == TYPE_STRING:
				return TYPE_STRING
			if not values.is_empty() and typeof(values[0]) == TYPE_FLOAT:
				return TYPE_FLOAT
			return TYPE_INT
		Kind.LIST_OF, Kind.ROWS_OF:
			return TYPE_ARRAY
		Kind.TEXT:
			return TYPE_STRING
		_:
			return TYPE_OBJECT
