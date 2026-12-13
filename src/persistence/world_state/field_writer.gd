## The store's write capability for one owner (ADR-0003 Key Interfaces; ADR-0005 Decision 4):
## made only by `WorldState.register`, kept by the registering module and never passed on. It
## reaches its store through a `WeakRef`, never a strong reference, so the store's set of the
## writers it made is no cycle. `set_field` is here; the other write calls come with later stories.
##
## Not thread-safe: called on the main thread only.
##
## Usage:
## [codeblock]
## var doors: FieldWriter = store.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)
## doors.register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)   # a further field
## doors.register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)  # a further kind
## doors.set_field("gorge/door/1", &"door", "open", true)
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
