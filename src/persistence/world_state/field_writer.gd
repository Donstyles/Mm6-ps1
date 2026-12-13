## The store's write capability for one owner (ADR-0003 Key Interfaces; ADR-0005 Decision 4):
## made only by `WorldState.register`, kept by the registering module and never passed on. It
## reaches its store through a `WeakRef`, never a strong reference, so the store's set of the
## writers it made is no cycle. Every call refuses, with a line in the store's report and one
## fault, a kind not registered through this writer and a kind other than the record's stored one;
## a call the store sees from a writer it did not make logs one fault and changes nothing.
##
## Not thread-safe: called on the main thread only.
##
## Usage:
## [codeblock]
## var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
## doors.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)   # a further field
## doors.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)  # a further kind
## var items: FieldWriter = store.register(&"item", "count", StateClass.KEPT, TYPE_INT)
## doors.set_field("gorge/door/1", &"door", "open", true)
## doors.clear_field("gorge/door/1", "locked")
## items.set_place("game/party#drop#3", &"item", &"vale")      # a made thing moves
## items.remove("gorge/item/ring", &"item")                    # a placed item picked up
## [/codeblock]
class_name FieldWriter
extends RefCounted

var _store: WeakRef
var _logger: Log


## Called by `WorldState.register` only.
func _init(store: WorldState, logger: Log) -> void:
	_store = weakref(store)
	_logger = logger


## Adds a field to a kind this writer owns, or a new kind owned by this writer. Refused with
## false and one fault: a field already registered for the kind, a kind owned by another writer,
## and every bad declaration `WorldState.register` refuses. `state_class` is a `StateClass` value.
## Example: `doors.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)`.
func register(kind: StringName, field: String, state_class: int, type: Variant.Type,
		int_range: Array = []) -> bool:
	var store: WorldState = _store.get_ref() as WorldState
	if store == null:
		_logger.fault(WorldState.TAG, "register: the store of this writer is gone ('%s.%s')"
				% [kind, field])
		return false
	return store._register_through(self, kind, field, state_class, type, int_range)


## Sets `field` of the record `id` (of kind `kind`) to `value`, checked against the field's
## declaration and never converted (ADR-0003 Decision 2): the exact type; an `int` within plus or
## minus 2^53 and its registered range; a finite `float`; a `Vector3` of three finite parts. A
## refusal returns false, writes one line naming the kind and field in the store's report, logs
## one fault and changes nothing. An id with no record gets one of `kind`.
## Example: `doors.set_field("gorge/door/1", &"door", "open", true)`.
func set_field(id: String, kind: StringName, field: String, value: Variant) -> bool:
	var store: WorldState = _store.get_ref() as WorldState
	if store == null:
		_logger.fault(WorldState.TAG, "set_field: the store of this writer is gone ('%s.%s')"
				% [kind, field])
		return false
	return store._set_through(self, id, kind, field, value)


## Clears `field` of the record `id`, so a read gives its caller's default again; the record
## stays. On an id with no record (a removal mark included) it does nothing, with no line and no
## fault, and returns true. Refused (false, one report line, one fault, nothing changed): a record
## whose stored kind is not registered through this writer, and a field not registered for it.
## Example: `doors.clear_field("gorge/door/1", "locked")`.
func clear_field(id: String, field: String) -> bool:
	var store: WorldState = _store.get_ref() as WorldState
	if store == null:
		_logger.fault(WorldState.TAG, "clear_field: the store of this writer is gone ('%s')" % id)
		return false
	return store._clear_through(self, id, field)


## Removes the thing `id` of `kind` for good (a placed item picked up, a made thing used up): its
## fields go and a removal mark of `kind` stays, so `is_removed(id)` is true, `ids_by_kind(kind)`
## still lists it, and every later write to it is refused. On an id with no record the mark is
## made at once. Removing a marked id again with its kind changes nothing and returns true.
## Refused (false, one report line, one fault): a kind not registered through this writer, a kind
## other than the stored one, and an id in none of the three forms.
## Example: `items.remove("gorge/item/ring", &"item")`.
func remove(id: String, kind: StringName) -> bool:
	var store: WorldState = _store.get_ref() as WorldState
	if store == null:
		_logger.fault(WorldState.TAG, "remove: the store of this writer is gone ('%s')" % id)
		return false
	return store._remove_through(self, id, kind)


## Moves the made or game-wide record `id` of `kind` to `place` (ADR-0008 Decision 9: an owner
## answers `place_change_began` with this); on an id with no record it makes the record of `kind`
## in `place`. Refused (false, one report line, one fault, nothing changed): a placed id (its place
## is its id's), a removed id, a kind not registered through this writer, a kind other than the
## stored one, a malformed id, and a place no place can be named (empty, `game`, or holding `/`
## or `#`). Example: `items.set_place("game/party#drop#3", &"item", &"vale")`.
func set_place(id: String, kind: StringName, place: StringName) -> bool:
	var store: WorldState = _store.get_ref() as WorldState
	if store == null:
		_logger.fault(WorldState.TAG, "set_place: the store of this writer is gone ('%s')" % id)
		return false
	return store._place_through(self, id, kind, place)


## Clears the reset-on-rest fields of every record of `kinds` (ADR-0003 Decision 3), so a read
## gives its caller's default again; the owner calls it when it decides a rest resets them. Kept
## and lost-on-unload fields, other kinds, removal marks and the makers' counts are untouched,
## and a record whose fields are all cleared stays, with its kind and place. A list naming any
## kind not registered through this writer is refused whole: false, one report line naming the
## foreign kinds, one fault, nothing cleared. An empty list does nothing and logs nothing.
## Example: `creatures.rest([&"creature"] as Array[StringName])`.
func rest(kinds: Array[StringName]) -> bool:
	var store: WorldState = _store.get_ref() as WorldState
	if store == null:
		_logger.fault(WorldState.TAG, "rest: the store of this writer is gone")
		return false
	return store._rest_through(self, kinds)


## Makes a new thing while playing (ADR-0003 Decision 5) and returns its id,
## `<maker_id>#<what>#<n>`, where `n` is one more than all `maker_id` has made, raised past any
## id of that maker already in the store (a record or a removal mark), so no id is ever handed
## out twice. The record is made at once, of `kind` with place `&""` and no field set; the
## owner's next call is `set_place` or `set_field`. The count is kept for good, keyed by
## `maker_id` alone (lead ruling 2026-12-14): `maker_kind` is taken as ADR-0003's Key Interfaces
## give it and changes nothing. Only `kind` is checked. Refused (`""`, one report line, one
## fault, no count or record changed): a `kind` not registered through this writer, a `what`
## that is empty or holds anything but `a-z`, `0-9` and `_` (so never `#` or `/`), and a
## `maker_id` in none of the three id forms.
## Example: `var drop: String = items.make("game/party", &"party", "drop", &"item")`, then
## `items.set_place(drop, &"item", &"vale")`.
func make(maker_id: String, maker_kind: StringName, what: String, kind: StringName) -> String:
	var store: WorldState = _store.get_ref() as WorldState
	if store == null:
		_logger.fault(WorldState.TAG, "make: the store of this writer is gone ('%s#%s')"
				% [maker_id, what])
		return ""
	return store._make_through(self, maker_id, maker_kind, what, kind)
