## Test double for `WorldState` (heroes-and-party story 020, lead ruling 1): a real store whose
## `get_field` hands back, for the (id, field) pairs a test sets with `hand_back`, a value the field
## table would refuse (a natural of 0 or 60, health -5, an empty or 20-character name). Every other
## call is the real store's, so records are written through a real `FieldWriter` and the build
## reads everything else as it would from a save. No save can hold these values under story 019's
## ranges (ADR-0003 Decisions 10 and 12 set such a record aside); this is how the build's
## corrections are reached.
##
## Usage:
## [codeblock]
## var store := OutOfRangeWorldState.new(Log.new(sink))
## party.register_fields(store)
## # ... write four good records through the module's writer ...
## store.hand_back("game/party/hero/1", "brawn", 60)
## [/codeblock]
class_name OutOfRangeWorldState
extends WorldState

## (id, field) to the value handed back instead of the stored one: `{id: {field: value}}`.
var handed_back: Dictionary = {}


## Makes `get_field(id, field, ...)` answer `value` from now on, whatever the record holds.
func hand_back(id: String, field: String, value: Variant) -> void:
	if not handed_back.has(id):
		handed_back[id] = {}
	handed_back[id][field] = value


## The handed-back value for (`id`, `field`) when one is set and the record exists, else the real
## store's answer.
func get_field(id: String, field: String, default: Variant) -> Variant:
	if handed_back.has(id) and (handed_back[id] as Dictionary).has(field) and not record(id).is_empty():
		return handed_back[id][field]
	return super.get_field(id, field, default)
