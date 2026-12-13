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

## Emitted after `clear()` (with an empty `LoadResult`, result `EMPTY`) and, once system 27 builds
## it, once after a good read; never after a failed read, and never by a read's scratch store
## (ADR-0003 Decision 12). Holders read their state, or their defaults, when they hear it; no
## holder reads `game/chance` or draws from a play stream then. A row of ADR-0006's catalogue.
## Example: App's stage 11 wires Game flow's `_on_loaded` to this signal; the handler takes one
## `LoadResult` and checks `report.result == LoadResult.Result.EMPTY` for a new game.
signal loaded(report: LoadResult)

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
## Why a write naming a malformed id is refused.
const ID_FAULT: String = "the id is not a placed, made or game-wide id"
## Why a write naming another writer's kind is refused (the kind fills it).
const NOT_OWNED: String = "the kind '%s' is not registered through this writer"
## Why a write naming another kind than the stored one is refused (stored, named).
const OTHER_KIND: String = "the record's kind is '%s', not '%s'"
## Why a write to a removed thing is refused.
const REMOVED: String = "the thing was removed for good"
## The characters of a made id's `n`.
const DIGITS: String = "0123456789"
## The characters of a made id's `what` (story 004's id-form ruling).
const WHAT_CHARS: String = "abcdefghijklmnopqrstuvwxyz0123456789_"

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
## id -> the kind it was removed as: the removal marks (story 005). An id is in `_records` or
## here, never both.
var _removed: Dictionary = {}
## The store's report: one line per refusal, in order (emptied by `clear()`, story 009).
var _report: Array[String] = []
## maker id -> how many things it has made (ADR-0003 Decision 5): kept for good, never reset by
## a rest, never set aside, keyed by the maker's id alone.
var _made_counts: Dictionary = {}
## place -> { cell id: true }: the loaded cells of each place with one or more (ADR-0003
## Decision 3). A place whose last cell unloads leaves this table.
var _loaded_cells: Dictionary = {}


## Builds an empty store that reports misuse through `logger`.
func _init(logger: Log) -> void:
	_logger = logger


## Empties this store in place for a new game (ADR-0003 Decision 12): records, removal marks,
## makers' counts, loaded-cell counts and the report go; the field table, the required fields and
## the set of writers stay, so every writer made before still writes its own kinds. Then emits
## `loaded` once with a new, empty `LoadResult` (result `EMPTY`), so every holder reads its
## defaults as it reads its state after a load. Any holder may call it; it logs nothing.
## Example: `store.clear()` (the new-game task, then it writes the master seed).
func clear() -> void:
	_records.clear()
	_removed.clear()
	_made_counts.clear()
	_loaded_cells.clear()
	_report.clear()
	loaded.emit(LoadResult.new())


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


## Returns the whole store as one canonical text (ADR-0003 Decision 12, finding 14; GDD rule
## 39): two stores holding the same things give the same string, character for character,
## whatever order the calls that filled them came in. It is a JSON array of `[name, content]`
## sections in this order: "fields" (kind -> field -> { "class", "type", "range" }), "required"
## (`[id, field]` pairs), "records" (id -> { "kind", "place", "kept", "rest", "unload" }, each
## class table field -> value), "removed" (id -> kind), "made_counts" (maker id -> count),
## "loaded_cells" (place -> its cells, sorted) and "report" (the lines in order). Keys are sorted
## (Decision 7) and each value is written by Decision 2's table: a `float` as the base64 of its 8
## bytes, a `Vector3` as three JSON numbers, an `int` as a whole number, a `StringName` as a
## string. A test seam and the read tests' oracle (story 010's ruling): the store never writes it
## to a file. Asking changes nothing. The set-aside joins it with system 27's set-aside table.
## Example: `assert_eq(store.dump(), dump_before_the_failed_read)`.
func dump() -> String:
	var records: Dictionary = {}
	for id: String in _records:
		var held: Dictionary = _records[id]
		var out: Dictionary = {"kind": String(held["kind"]), "place": String(held["place"])}
		for table: String in CLASS_TABLES:
			var fields: Dictionary = {}
			for field: String in held[table]:
				fields[field] = _encoded(held[table][field])
			out[table] = fields
		records[id] = out
	var fields_table: Dictionary = {}
	for kind: StringName in _fields:
		var declared: Dictionary = {}
		for field: String in _fields[kind]:
			var entry: Dictionary = _fields[kind][field]
			declared[field] = {"class": entry["state_class"], "type": entry["type"],
					"range": entry["range"]}
		fields_table[String(kind)] = declared
	var removed: Dictionary = {}
	for id: String in _removed:
		removed[id] = String(_removed[id])
	var cells: Dictionary = {}
	for place: StringName in _loaded_cells:
		var names: Array = _loaded_cells[place].keys()
		names.sort()
		cells[String(place)] = names
	var sections: Array = [
		["fields", fields_table], ["required", required_fields()], ["records", records],
		["removed", removed], ["made_counts", _made_counts], ["loaded_cells", cells],
		["report", _report],
	]
	return JSON.stringify(sections, "", true, true)


## Returns a copy of the makers' counts table: maker id -> how many things it has made
## (ADR-0003 Decision 5). A maker that has made nothing is absent. Changing the copy changes
## nothing. Example: `store.made_counts()["game/party"] == 4` after four `make` calls from it.
func made_counts() -> Dictionary:
	return _made_counts.duplicate()


## Returns a copy of the store's report: one line per refused write, in order.
## Example: `store.report()[0]` names the refused kind and field.
func report() -> Array[String]:
	return _report.duplicate()


## Returns what `field` of the record `id` holds, or `default` when there is no record or the
## field was never set (ADR-0003 Key Interfaces; GDD rule 35). A field not registered for the
## record's kind gives `default` and logs one fault. Asking changes nothing.
## Example: `var open: bool = store.get_field("gorge/door/1", "open", false)`.
func get_field(id: String, field: String, default: Variant) -> Variant:
	if not _records.has(id):
		return default
	var held: Dictionary = _records[id]
	var kind: StringName = held["kind"]
	if not _fields.has(kind) or not _fields[kind].has(field):
		_logger.fault(TAG, "get_field: field '%s' is not registered for kind '%s' (of '%s')"
				% [field, kind, id])
		return default
	var table: Dictionary = held[CLASS_TABLES[_fields[kind][field]["state_class"]]]
	return table.get(field, default)


## Returns the ids of every record of `kind`, and of every removal mark of `kind`, sorted
## ascending by code point, as a new array the caller may change; `[]` when there is none.
## Asking changes nothing. Example: `store.ids_by_kind(&"door") == ["gorge/door/1", "vale/door/1"]`.
func ids_by_kind(kind: StringName) -> Array[String]:
	var ids: Array[String] = []
	for id: String in _records:
		if _records[id]["kind"] == kind:
			ids.append(id)
	for id: String in _removed:
		if _removed[id] == kind:
			ids.append(id)
	ids.sort()
	return ids


## Returns the ids of every record whose place is `place`, sorted ascending by code point, as a
## new array the caller may change; `[]` when there is none. A made or game-wide record whose
## owner has not placed it has place `&""`, which no place is, so `ids_in_place(&"")` is `[]`.
## A removal mark is in no place: a removed thing is never built.
## Example: `store.ids_in_place(&"gorge") == ["gorge/door/1", "gorge/lever/1"]`.
func ids_in_place(place: StringName) -> Array[String]:
	var ids: Array[String] = []
	if place.is_empty():
		return ids
	for id: String in _records:
		if _records[id]["place"] == place:
			ids.append(id)
	ids.sort()
	return ids


## Counts `cell` of `place` as loaded (ADR-0003 Key Interfaces; ADR-0008 Decision 9: World
## structure calls it per cell at `LoadPlaceTask` `DONE`). A cell already counted changes
## nothing, with no fault and no second count. A place that cannot be named (empty, `game`,
## holding `/` or `#`) or an empty cell logs one fault and counts nothing.
## Example: `store.cell_loaded(&"gorge", "c0")`.
func cell_loaded(place: StringName, cell: String) -> void:
	if not _cell_call_fits("cell_loaded", place, cell):
		return
	if not _loaded_cells.has(place):
		_loaded_cells[place] = {}
	_loaded_cells[place][cell] = true


## Stops counting `cell` of `place` (ADR-0008 Decision 9: per cell in `LeavePlaceTask` slice 2,
## after the collect). When it was the place's last counted cell, the place unloads
## (`unload_place`); cells going within a place clear nothing (ADR-0003 Decision 3). A cell not
## counted logs one fault and clears nothing; so does a place that cannot be named or an empty
## cell. Example: `store.cell_unloaded(&"gorge", "c2")`.
func cell_unloaded(place: StringName, cell: String) -> void:
	if not _cell_call_fits("cell_unloaded", place, cell):
		return
	if not _loaded_cells.has(place) or not _loaded_cells[place].has(cell):
		_logger.fault(TAG, "cell_unloaded: cell '%s' of '%s' was not counted as loaded"
				% [cell, place])
		return
	_loaded_cells[place].erase(cell)
	if _loaded_cells[place].is_empty():
		unload_place(place)


## Unloads `place` (ADR-0003 Decision 3, "Lost on unload"): every record whose place is `place`
## loses its lost-on-unload fields, and a record whose kind registers no kept or reset-on-rest
## field (a summon) is removed with them, leaving no removal mark. A record of a mixed kind stays
## even when this empties it. Records of other places, records with place `&""`, removal marks
## and the makers' counts are untouched. The place's cell count is emptied. A place that cannot be
## named logs one fault and changes nothing. `cell_unloaded` of a place's last cell calls this.
## Example: `store.unload_place(&"gorge")`.
func unload_place(place: StringName) -> void:
	if not _is_place_name(place):
		_logger.fault(TAG, "unload_place: '%s' cannot name a place" % place)
		return
	_loaded_cells.erase(place)
	var gone: Array[String] = []
	for id: String in _records:
		var held: Dictionary = _records[id]
		if held["place"] != place:
			continue
		if _only_unload_fields(held["kind"]):
			gone.append(id)
		else:
			held["unload"].clear()
	for id: String in gone:
		_records.erase(id)


## True when `id` is in one of the three forms (ADR-0003 Decision 1; story 004's id-form ruling):
## placed `<place>/<rest>` with a first segment other than `game`, game-wide `game/<rest>`, both
## with at least two `/`-separated segments, none empty, and no `#`; or made
## `<valid id>#<what>#<n>` with `what` of `a-z`, `0-9`, `_` and `n` a whole number from 1 with
## no leading zero. Characters inside a placed segment are ADR-0001's and are not checked here.
static func _is_valid_id(id: String) -> bool:
	var last: int = id.rfind("#")
	if last == -1:
		var segments: PackedStringArray = id.split("/")
		if segments.size() < 2:
			return false
		for segment: String in segments:
			if segment.is_empty():
				return false
		return true
	var number: String = id.substr(last + 1)
	if number.is_empty() or number.begins_with("0") or not _only_chars(number, DIGITS):
		return false
	var before: String = id.substr(0, last)
	var middle: int = before.rfind("#")
	if middle == -1:
		return false
	var what: String = before.substr(middle + 1)
	if what.is_empty() or not _only_chars(what, WHAT_CHARS):
		return false
	return _is_valid_id(before.substr(0, middle))


## The place a new record of `id` starts in: its first segment for a placed id; `&""` for a made
## id (it holds `#`) or a game-wide one, until its owner calls `set_place`.
static func _place_of_new_record(id: String) -> StringName:
	if id.contains("#") or id.begins_with(GAME_PREFIX):
		return &""
	return StringName(id.get_slice("/", 0))


static func _only_chars(text: String, allowed: String) -> bool:
	for character: String in text:
		if not allowed.contains(character):
			return false
	return true


## True when the thing `id` was removed for good with `FieldWriter.remove` (GDD rule 35): its
## removal mark is kept, by (id, kind), and every owner that builds a placed thing skips it.
## Asking changes nothing. Example: `if not store.is_removed("gorge/item/ring"): build_ring()`.
func is_removed(id: String) -> bool:
	return _removed.has(id)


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
## one report line naming the kind and field, logs one fault, and changes nothing. A kind not
## registered through `writer`, a kind other than the stored one and a removed id are refused the
## same way; a writer this store did not make logs one fault only (story 005). A set on an id
## with no record makes the record of `kind` (Decision 6) in the place its id gives (story 004).
## An id in none of the three forms (Decision 1) is refused.
func _set_through(writer: FieldWriter, id: String, kind: StringName, field: String,
		value: Variant) -> bool:
	if not _writers.has(writer):
		return _foreign("set_field", id)
	if not _is_valid_id(id):
		return _refuse_set(id, kind, field, ID_FAULT)
	if not _fields.has(kind):
		return _refuse_set(id, kind, field, "the kind is not registered")
	if _owners[kind] != writer:
		return _refuse_set(id, kind, field, NOT_OWNED % kind)
	var stored: StringName = _stored_kind(id)
	if not stored.is_empty() and stored != kind:
		return _refuse_set(id, kind, field, OTHER_KIND % [stored, kind])
	if _removed.has(id):
		return _refuse_set(id, kind, field, REMOVED)
	if not _fields[kind].has(field):
		return _refuse_set(id, kind, field, "the field is not registered for the kind")
	var declared: Dictionary = _fields[kind][field]
	var why: String = _value_fault(declared, value)
	if not why.is_empty():
		return _refuse_set(id, kind, field, why)
	if not _records.has(id):
		_records[id] = _new_record(id, kind)
	_records[id][CLASS_TABLES[declared["state_class"]]][field] = value
	return true


## FieldWriter's entry for `FieldWriter.clear_field`; not for other callers.
func _clear_through(writer: FieldWriter, id: String, field: String) -> bool:
	if not _writers.has(writer):
		return _foreign("clear_field", id)
	if not _records.has(id):
		return true
	var kind: StringName = _records[id]["kind"]
	if _owners.get(kind) != writer:
		return _refuse("clear_field", "%s.%s" % [kind, field], id, NOT_OWNED % kind)
	if not _fields[kind].has(field):
		return _refuse("clear_field", "%s.%s" % [kind, field], id,
				"the field is not registered for the kind")
	_records[id][CLASS_TABLES[_fields[kind][field]["state_class"]]].erase(field)
	return true


## FieldWriter's entry for `FieldWriter.remove`; not for other callers.
func _remove_through(writer: FieldWriter, id: String, kind: StringName) -> bool:
	if not _writers.has(writer):
		return _foreign("remove", id)
	var why: String = _write_fault(writer, id, kind)
	if not why.is_empty():
		return _refuse("remove", kind, id, why)
	_records.erase(id)
	_removed[id] = kind
	return true


## FieldWriter's entry for `FieldWriter.set_place`; not for other callers.
func _place_through(writer: FieldWriter, id: String, kind: StringName, place: StringName) -> bool:
	if not _writers.has(writer):
		return _foreign("set_place", id)
	var why: String = _write_fault(writer, id, kind)
	if why.is_empty() and _removed.has(id):
		why = REMOVED
	elif why.is_empty() and not _place_of_new_record(id).is_empty():
		why = "a placed thing's place is its id's"
	elif why.is_empty() and not _is_place_name(place):
		why = "'%s' cannot name a place" % place
	if not why.is_empty():
		return _refuse("set_place", kind, id, why)
	if not _records.has(id):
		_records[id] = _new_record(id, kind)
	_records[id]["place"] = place
	return true


## FieldWriter's entry for `FieldWriter.rest`; not for other callers. Every kind is checked
## before anything is cleared, so a refused call clears nothing (story 007's ruling).
func _rest_through(writer: FieldWriter, kinds: Array[StringName]) -> bool:
	if not _writers.has(writer):
		return _foreign("rest", "")
	var foreign: Array[String] = []
	for kind: StringName in kinds:
		if _owners.get(kind) != writer:
			foreign.append(String(kind))
	if not foreign.is_empty():
		var line: String = "rest refused: the kinds %s are not registered through this writer" \
				% ", ".join(foreign)
		_report.append(line)
		_logger.fault(TAG, line)
		return false
	for id: String in _records:
		if kinds.has(_records[id]["kind"]):
			_records[id]["rest"].clear()
	return true


## FieldWriter's entry for `FieldWriter.make`; not for other callers. `n` is one more than the
## larger of the maker's count and the highest `n` of the maker's own made ids in the store
## (records and removal marks, direct children only: `<maker>#<what>#<n>` with no further `#`;
## story 006's rulings). The scan runs on each make: makes happen at a deed, not per frame.
func _make_through(writer: FieldWriter, maker_id: String, _maker_kind: StringName, what: String,
		kind: StringName) -> String:
	if not _writers.has(writer):
		_foreign("make", maker_id)
		return ""
	var why: String = ""
	if not _is_valid_id(maker_id):
		why = "the maker id is not a placed, made or game-wide id"
	elif what.is_empty() or not _only_chars(what, WHAT_CHARS):
		why = "what '%s' is not one or more of a-z, 0-9 and _" % what
	elif not _fields.has(kind):
		why = "the kind is not registered"
	elif _owners[kind] != writer:
		why = NOT_OWNED % kind
	if not why.is_empty():
		_refuse("make", kind, maker_id, why)
		return ""
	var n: int = maxi(_made_counts.get(maker_id, 0), _highest_made(maker_id)) + 1
	var id: String = "%s#%s#%d" % [maker_id, what, n]
	_made_counts[maker_id] = n
	_records[id] = _new_record(id, kind)
	return id


## The highest `n` of an id `<maker_id>#<what>#<n>` held as a record or a removal mark, or as the
## first step of a longer id below it (a descendant), or 0.
func _highest_made(maker_id: String) -> int:
	var prefix: String = maker_id + "#"
	var highest: int = 0
	for table: Dictionary in [_records, _removed]:
		for id: String in table:
			if not id.begins_with(prefix):
				continue
			# The first `<what>#<n>` after the maker's id: a child's own, or a descendant's
			# ancestor's, so an id under a lost parent still raises the count (story 006 ruling 3).
			var tail: String = id.substr(prefix.length())
			if tail.count("#") < 1:
				continue
			var number: String = tail.get_slice("#", 1)
			if not number.is_empty() and _only_chars(number, DIGITS):
				highest = maxi(highest, number.to_int())
	return highest


## Empty when `writer` may write `id` as `kind`; otherwise why not: a malformed id, a kind not
## registered through the writer, or a kind other than the stored one.
func _write_fault(writer: FieldWriter, id: String, kind: StringName) -> String:
	if not _is_valid_id(id):
		return ID_FAULT
	if _owners.get(kind) != writer:
		return NOT_OWNED % kind
	var stored: StringName = _stored_kind(id)
	if not stored.is_empty() and stored != kind:
		return OTHER_KIND % [stored, kind]
	return ""


## The kind of the record or removal mark of `id`, or `&""` when there is neither.
func _stored_kind(id: String) -> StringName:
	if _records.has(id):
		return _records[id]["kind"]
	return _removed.get(id, &"")


## True when `place` can name a place: not empty, not `game`, no `/` and no `#`.
static func _is_place_name(place: StringName) -> bool:
	return not place.is_empty() and place != &"game" and not String(place).contains("/") \
			and not String(place).contains("#")


## True when `kind` registers no kept and no reset-on-rest field (story 008's per-kind ruling).
func _only_unload_fields(kind: StringName) -> bool:
	for field: String in _fields[kind]:
		if _fields[kind][field]["state_class"] != StateClass.UNLOAD:
			return false
	return true


## True when `place` can name a place and `cell` is not empty; otherwise one fault.
func _cell_call_fits(call_name: String, place: StringName, cell: String) -> bool:
	if not _is_place_name(place):
		_logger.fault(TAG, "%s: '%s' cannot name a place" % [call_name, place])
		return false
	if cell.is_empty():
		_logger.fault(TAG, "%s: an empty cell of '%s'" % [call_name, place])
		return false
	return true


## A call through a writer this store did not make: one fault, no report line, nothing changed.
func _foreign(call_name: String, id: String) -> bool:
	_logger.fault(TAG, "%s: a writer this store did not make named '%s'" % [call_name, id])
	return false


## A refused write: one report line naming what (`kind` or `kind.field`) and the id, one fault.
func _refuse(call_name: String, what: String, id: String, why: String) -> bool:
	var line: String = "%s refused: %s on '%s': %s" % [call_name, what, id, why]
	_report.append(line)
	_logger.fault(TAG, line)
	return false


## `value` as Decision 2 writes it: a `float` as the base64 of its 8 bytes (bit for bit, `-0.0`
## and subnormals included), a `Vector3` as `[x, y, z]`, a `StringName` as a `String`; a `bool`,
## `int` or `String` as itself.
static func _encoded(value: Variant) -> Variant:
	match typeof(value):
		TYPE_FLOAT:
			var bytes: PackedByteArray = PackedByteArray()
			bytes.resize(8)
			bytes.encode_double(0, value)
			return Marshalls.raw_to_base64(bytes)
		TYPE_VECTOR3:
			var vector: Vector3 = value
			return [vector.x, vector.y, vector.z]
		TYPE_STRING_NAME:
			return String(value)
	return value


## A record of `kind` with no field set, in the place its id gives (story 004).
func _new_record(id: String, kind: StringName) -> Dictionary:
	return {"kind": kind, "place": _place_of_new_record(id), "kept": {}, "rest": {}, "unload": {}}


func _refuse_set(id: String, kind: StringName, field: String, why: String) -> bool:
	return _refuse("set_field", "%s.%s" % [kind, field], id, why)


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
