## One option: a row of `settings_options`, sealed after Boot (ADR-0015 Decision 2, ADR-0007
## Decision 7). Made by the catalog through `from_row`; every owner's `from_options` reads the
## option through `OptionsView`, never through this record.
class_name OptionDef
extends RefCounted

## What kind of value an option holds.
enum Kind { WHOLE = 0, NUMBER = 1, FLAG = 2, WORD = 3, IDENTS = 4 }

## "<owner>.<name>", the row's key.
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value
## The first part of `id`: the handout's owner slug.
var owner_slug: StringName:
	set(value):
		if _write_ok(&"owner_slug"):
			owner_slug = value
## The value's kind.
var kind: OptionDef.Kind:
	set(value):
		if _write_ok(&"kind"):
			kind = value
## Lowest value, for WHOLE and NUMBER.
var lo: float:
	set(value):
		if _write_ok(&"lo"):
			lo = value
## Highest value, for WHOLE and NUMBER.
var hi: float:
	set(value):
		if _write_ok(&"hi"):
			hi = value
## The allowed words, for WORD.
var words: Array[StringName]:
	set(value):
		if _write_ok(&"words"):
			words = value
## Most items kept, for IDENTS; 0 means no limit.
var max_items: int:
	set(value):
		if _write_ok(&"max_items"):
			max_items = value
## The default: int, float, bool, StringName or Array[StringName], by kind.
var default_value: Variant:
	set(value):
		if _write_ok(&"default_value"):
			default_value = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("OptionDef: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a row checked by `SettingsSchema`.
static func from_row(row: Dictionary) -> OptionDef:
	var def: OptionDef = OptionDef.new()
	def.id = row["id"]
	def.owner_slug = StringName(String(row["id"]).get_slice(".", 0))
	def.kind = kind_from_word(row["kind"])
	def.lo = row["lo"]
	def.hi = row["hi"]
	var listed: Array[StringName] = []
	listed.assign(row["words"])
	def.words = listed
	def.max_items = row["max_items"]
	match def.kind:
		Kind.WHOLE:
			def.default_value = int(row["default_number"])
		Kind.NUMBER:
			def.default_value = float(row["default_number"])
		Kind.FLAG:
			def.default_value = row["default_flag"]
		Kind.WORD:
			def.default_value = StringName(row["default_word"])
		Kind.IDENTS:
			var items: Array[StringName] = []
			items.assign(row["default_idents"])
			def.default_value = items
	def._sealed = true
	return def


## Returns the `Kind` for a row's `kind` word.
static func kind_from_word(word: StringName) -> OptionDef.Kind:
	match word:
		&"whole":
			return Kind.WHOLE
		&"number":
			return Kind.NUMBER
		&"flag":
			return Kind.FLAG
		&"word":
			return Kind.WORD
		_:
			return Kind.IDENTS


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("OptionDef is read-only: %s" % field)
	return not _sealed
