## The world-state store (ADR-0003 Decisions 1 to 3 and 12; ADR-0005 Decision 6): one instance
## from Boot to quit, handed to every holder, never a global. Every saved field is declared here
## by its owner, with a class (`StateClass`) and one of six types, before it can be set, saved or
## read. `register` is the only way to get a `FieldWriter`.
##
## Not thread-safe: called on the main thread only. Holds no engine resource and no cycle (each
## writer reaches the store through a `WeakRef`), so it needs no `teardown()`.
##
## Usage:
## [codeblock]
## var store := WorldState.new(logger)
## var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
## doors.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)
## var chance: FieldWriter = store.register(&"chance", "master_seed", StateClass.KEPT, TYPE_INT,
##         [0, 9007199254740991])
## store.require("game/chance", "master_seed")
## [/codeblock]
class_name WorldState
extends RefCounted

## The log tag of every line this store writes.
const TAG: StringName = &"world_state"
## The six types a saved field may have (ADR-0003 Decision 2).
const FIELD_TYPES: Array[int] = [
	TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_STRING_NAME, TYPE_VECTOR3,
]
## The widest whole number a save keeps exactly, 2^53 (ADR-0003 Decision 2).
const INT_LIMIT: int = 1 << 53
## A record's class tables, indexed by `StateClass` value.
const CLASS_TABLES: Array[String] = ["kept", "rest", "unload"]
## The first segment of every game-wide id (ADR-0003 Decision 1).
const GAME_PREFIX: String = "game/"

var _logger: Log
## kind -> { field: { "state_class": int, "type": int, "range": Array } }.
var _fields: Dictionary = {}
## kind -> the FieldWriter that registered it.
var _owners: Dictionary = {}
## The identity set of the writers this store made: FieldWriter -> true.
var _writers: Dictionary = {}
## id -> { field: true }: the required game-wide fields.
var _required: Dictionary = {}
## id -> { "kind": StringName, "place": StringName, "kept": {}, "rest": {}, "unload": {} }
## (ADR-0003 Decision 1).
var _records: Dictionary = {}
## The store's report: one line per refusal, in order (emptied by `clear()`, story 009).
var _report: Array[String] = []


## Builds an empty store that reports misuse through `logger`.
func _init(logger: Log) -> void:
	_logger = logger


## Declares the first field of a new `kind` and returns the caller's writer, through which it
## adds its further fields and kinds. A kind already registered, or a bad declaration (a type
## outside the six, a range on a non-`int` field, a range that is not two `int`s low <= high
## within plus or minus 2^53, an empty kind or field, a class outside `StateClass`), is refused:
## null and one fault, the table unchanged.
## `state_class` is a `StateClass` value. Example:
## `var w: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)`.
func register(kind: StringName, field: String, state_class: int, type: Variant.Type,
		int_range: Array = []) -> FieldWriter:
	if not _declaration_fits(kind, field, state_class, type, int_range):
		return null
	if _fields.has(kind):
		_logger.fault(TAG, "register: kind '%s' is already registered; add fields through its writer"
				% kind)
		return null
	var writer: FieldWriter = FieldWriter.new(self, _logger)
	_writers[writer] = true
	_add(writer, kind, field, state_class, type, int_range)
	return writer


## Marks the game-wide field (`id`, `field`) required, so the field table and its snapshot carry
## it (ADR-0003 Decisions 10 and 12). `field` must be registered for some kind and `id` must be
## game-wide (`game/<rest>`); otherwise one fault and nothing is marked. Which kind the record
## has is checked when a save is read. Marking a field twice is no fault.
## Example: `store.require("game/chance", "master_seed")`.
func require(id: String, field: String) -> void:
	if not id.begins_with(GAME_PREFIX) or id.length() == GAME_PREFIX.length():
		_logger.fault(TAG, "require: '%s' is not a game-wide id" % id)
		return
	if not _field_registered_for_any_kind(field):
		_logger.fault(TAG, "require: field '%s' of '%s' is not registered for any kind"
				% [field, id])
		return
	if not _required.has(id):
		_required[id] = {}
	_required[id][field] = true


## Returns a copy of the field table: kind -> { field -> { "state_class", "type", "range" } },
## where "range" is `[]` or `[low, high]`. Changing the copy changes nothing in the store.
## Example: `store.field_table()[&"door"]["open"]["type"] == TYPE_BOOL`.
func field_table() -> Dictionary:
	return _fields.duplicate(true)


## Returns every required (id, field) as `[id, field]` pairs, sorted by id then field.
## Example: `store.required_fields() == [["game/chance", "master_seed"]]`.
func required_fields() -> Array:
	var pairs: Array = []
	var ids: Array = _required.keys()
	ids.sort()
	for id: String in ids:
		var fields: Array = _required[id].keys()
		fields.sort()
		for field: String in fields:
			pairs.append([id, field])
	return pairs


## Returns a copy of the record of `id`, or `{}` when there is none:
## `{ "kind": StringName, "place": StringName, "kept": {}, "rest": {}, "unload": {} }`, each
## class table mapping a field name to its value. Changing the copy changes nothing.
## Example: `store.record("gorge/door/1")["kept"]["open"]`.
func record(id: String) -> Dictionary:
	if not _records.has(id):
		return {}
	return _records[id].duplicate(true)


## Returns a copy of the store's report: one line per refused write, in order.
## Example: `store.report()[0]` names the refused kind and field.
func report() -> Array[String]:
	return _report.duplicate()


## True when `kind` was registered through `writer`. Takes the writer from its holder; never
## hands one out. Example: `store.is_owned_by(&"door", doors)`.
func is_owned_by(kind: StringName, writer: FieldWriter) -> bool:
	return _owners.has(kind) and _owners[kind] == writer


## FieldWriter's entry for `FieldWriter.register`; not for other callers. A kind owned by
## another writer, a field already registered for the kind, a writer this store did not make, or
## a bad declaration is refused: false and one fault.
func _register_through(writer: FieldWriter, kind: StringName, field: String, state_class: int,
		type: Variant.Type, int_range: Array) -> bool:
	if not _writers.has(writer):
		_logger.fault(TAG, "register: a writer this store did not make named kind '%s'" % kind)
		return false
	if not _declaration_fits(kind, field, state_class, type, int_range):
		return false
	if _owners.has(kind) and _owners[kind] != writer:
		_logger.fault(TAG, "register: kind '%s' is registered through another writer" % kind)
		return false
	if _fields.has(kind) and _fields[kind].has(field):
		_logger.fault(TAG, "register: field '%s' of kind '%s' is already registered"
				% [field, kind])
		return false
	_add(writer, kind, field, state_class, type, int_range)
	return true


## FieldWriter's entry for `FieldWriter.set_field`; not for other callers. The value is checked
## against the field's declaration and never converted (ADR-0003 Decision 2); a refusal writes
## one report line naming the kind and field, logs one fault, and changes nothing. A set on an id
## with no record makes the record of `kind` (Decision 6); its `place` is `&""` here (story 004).
func _set_through(writer: FieldWriter, id: String, kind: StringName, field: String,
		value: Variant) -> bool:
	if not _writers.has(writer):
		return _refuse_set(id, kind, field, "the writer was not made by this store")
	if not _fields.has(kind):
		return _refuse_set(id, kind, field, "the kind is not registered")
	if not _fields[kind].has(field):
		return _refuse_set(id, kind, field, "the field is not registered for the kind")
	var declared: Dictionary = _fields[kind][field]
	var why: String = _value_fault(declared, value)
	if not why.is_empty():
		return _refuse_set(id, kind, field, why)
	if not _records.has(id):
		_records[id] = {"kind": kind, "place": &"", "kept": {}, "rest": {}, "unload": {}}
	_records[id][CLASS_TABLES[declared["state_class"]]][field] = value
	return true


func _refuse_set(id: String, kind: StringName, field: String, why: String) -> bool:
	var line: String = "set_field refused: %s.%s on '%s': %s" % [kind, field, id, why]
	_report.append(line)
	_logger.fault(TAG, line)
	return false


## Empty when `value` fits the declared field; otherwise why not. Never converts.
func _value_fault(declared: Dictionary, value: Variant) -> String:
	var type: int = declared["type"]
	if typeof(value) != type:
		return "a value of type %d for a field of type %d" % [typeof(value), type]
	match type:
		TYPE_INT:
			var whole: int = value
			# Two comparisons, never an absolute value: absi of the most negative int is negative.
			if whole < -INT_LIMIT or whole > INT_LIMIT:
				return "%d is outside plus or minus 2^53" % whole
			var int_range: Array = declared["range"]
			if not int_range.is_empty() and (whole < int_range[0] or whole > int_range[1]):
				return "%d is outside the range [%d, %d]" % [whole, int_range[0], int_range[1]]
		TYPE_FLOAT:
			if not is_finite(value):
				return "the value is not finite"
		TYPE_VECTOR3:
			var vector: Vector3 = value
			if not (is_finite(vector.x) and is_finite(vector.y) and is_finite(vector.z)):
				return "a part of the vector is not finite"
	return ""


func _add(writer: FieldWriter, kind: StringName, field: String, state_class: int,
		type: Variant.Type, int_range: Array) -> void:
	if not _fields.has(kind):
		_fields[kind] = {}
		_owners[kind] = writer
	_fields[kind][field] = {"state_class": state_class, "type": type, "range": int_range.duplicate()}


## One fault and false for the first rule the declaration breaks.
func _declaration_fits(kind: StringName, field: String, state_class: int, type: Variant.Type,
		int_range: Array) -> bool:
	var why: String = _declaration_fault(state_class, type, int_range)
	if kind.is_empty():
		why = "the kind is empty"
	elif field.is_empty():
		why = "the field name is empty"
	if why.is_empty():
		return true
	_logger.fault(TAG, "register: '%s.%s' refused: %s" % [kind, field, why])
	return false


func _declaration_fault(state_class: int, type: Variant.Type, int_range: Array) -> String:
	if state_class < StateClass.KEPT or state_class > StateClass.UNLOAD:
		return "class %d is not KEPT, REST or UNLOAD" % state_class
	if not FIELD_TYPES.has(type):
		return "type %d is not one of the six saved types" % type
	if int_range.is_empty():
		return ""
	if type != TYPE_INT:
		return "a range is allowed only on an int field"
	if int_range.size() != 2 or typeof(int_range[0]) != TYPE_INT or typeof(int_range[1]) != TYPE_INT:
		return "a range must be two ints"
	var low: int = int_range[0]
	var high: int = int_range[1]
	if low > high:
		return "the range's low end is above its high end"
	if low < -INT_LIMIT or high > INT_LIMIT:
		return "a range end is outside plus or minus 2^53"
	return ""


func _field_registered_for_any_kind(field: String) -> bool:
	for kind: StringName in _fields:
		if _fields[kind].has(field):
			return true
	return false
