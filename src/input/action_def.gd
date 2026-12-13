## One action: a row of `input_actions.json`, sealed after Boot (ADR-0009 Decision 10).
class_name ActionDef
extends RefCounted

## What an action's slots hold.
enum Shape { BUTTON = 0, HELD = 1, PAIR = 2, ONE_AXIS = 3, DIRECTIONS = 4 }

## The action's name.
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value

## What the action's slots hold.
var shape: ActionDef.Shape:
	set(value):
		if _write_ok(&"shape"):
			shape = value

## The contexts the action fires in.
var contexts: Array[StringName]:
	set(value):
		if _write_ok(&"contexts"):
			contexts = value

## Text key of the name the player sees.
var name_key: StringName:
	set(value):
		if _write_ok(&"name_key"):
			name_key = value

## True when keyboard and mouse must always keep a binding.
var essential_keys: bool:
	set(value):
		if _write_ok(&"essential_keys"):
			essential_keys = value

## True when the controller must always keep a binding.
var essential_pad: bool:
	set(value):
		if _write_ok(&"essential_pad"):
			essential_pad = value

## Reserved keyboard and mouse inputs, outside the slots.
var reserved_keys: Array[int]:
	set(value):
		if _write_ok(&"reserved_keys"):
			reserved_keys = value

## Reserved controller inputs, outside the slots.
var reserved_pad: Array[int]:
	set(value):
		if _write_ok(&"reserved_pad"):
			reserved_pad = value

## Keyboard and mouse slot 1 (default).
var keys_1: Array[int]:
	set(value):
		if _write_ok(&"keys_1"):
			keys_1 = value

## Keyboard and mouse slot 2 (default).
var keys_2: Array[int]:
	set(value):
		if _write_ok(&"keys_2"):
			keys_2 = value

## Controller slot 1 (default).
var pad_1: Array[int]:
	set(value):
		if _write_ok(&"pad_1"):
			pad_1 = value

## Controller slot 2 (default).
var pad_2: Array[int]:
	set(value):
		if _write_ok(&"pad_2"):
			pad_2 = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ActionDef: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (lists of input texts become codes).
static func from_row(row: Dictionary) -> ActionDef:
	var def: ActionDef = ActionDef.new()
	def.id = row["id"]
	def.shape = shape_from_word(row["shape"])
	var listed: Array[StringName] = []
	listed.assign(row["contexts"])
	def.contexts = listed
	def.name_key = row["name_key"]
	def.essential_keys = row["essential_keys"]
	def.essential_pad = row["essential_pad"]
	def.reserved_keys = codes_of(row["reserved_keys"])
	def.reserved_pad = codes_of(row["reserved_pad"])
	def.keys_1 = codes_of(row["keys_1"])
	def.keys_2 = codes_of(row["keys_2"])
	def.pad_1 = codes_of(row["pad_1"])
	def.pad_2 = codes_of(row["pad_2"])
	def._sealed = true
	return def


## Returns the `Shape` for a row's `shape` word.
static func shape_from_word(word: StringName) -> ActionDef.Shape:
	match word:
		&"button":
			return Shape.BUTTON
		&"held":
			return Shape.HELD
		&"pair":
			return Shape.PAIR
		&"one_axis":
			return Shape.ONE_AXIS
		_:
			return Shape.DIRECTIONS


## Returns the codes of a list of input texts.
static func codes_of(texts: Array) -> Array[int]:
	var codes: Array[int] = []
	for text: Variant in texts:
		codes.append(InputCode.from_text(String(text)))
	return codes


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ActionDef is read-only: %s" % field)
	return not _sealed
