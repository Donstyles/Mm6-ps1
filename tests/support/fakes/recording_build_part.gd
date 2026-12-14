## Test double for `PartyBuildPart` (ADR-0018 Guideline 11): records each `rebuild_party` with an
## order number taken from a journal the test shares across parts, so one test sees the order the
## building step called every part in. Calls `on_rebuild` when a test sets it (for a part that
## applies modifiers during the build). Heroes-and-party story 003.
##
## Usage:
## [codeblock]
## var journal: Array[StringName] = []
## var parts: Array[PartyBuildPart] = [RecordingBuildPart.new(&"kit", journal),
##         RecordingBuildPart.new(&"conditions", journal)]
## # ... build ...
## assert_eq(journal, [&"kit", &"conditions"] as Array[StringName])
## [/codeblock]
class_name RecordingBuildPart
extends PartyBuildPart

## Every call, in order: `[order: int, store: WorldState, from_save: bool]`, where `order` is the
## journal's size before this call's label was appended (0 for the first call to any part).
var calls: Array[Array] = []
## Called with `store` and `from_save` after the call is recorded, when a test sets it.
var on_rebuild: Callable = Callable()

var _label: StringName
var _journal: Array[StringName]


## `label` is what each call appends to `journal`, which the test shares across parts.
func _init(label: StringName, journal: Array[StringName]) -> void:
	_label = label
	_journal = journal


## Records the call with the shared order number and appends the label to the journal.
func rebuild_party(store: WorldState, from_save: bool) -> void:
	calls.append([_journal.size(), store, from_save])
	_journal.append(_label)
	if on_rebuild.is_valid():
		on_rebuild.call(store, from_save)
	return
