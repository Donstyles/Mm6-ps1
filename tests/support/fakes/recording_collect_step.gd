## Test double for `CollectStep`: counts its collects and appends `&"collect"` to a journal, which
## a test may share with other fakes to check order (world-structure story 014: the collect comes
## before `area_left` in one journal).
##
## Usage:
## [codeblock]
## var journal: Array[StringName] = []
## var step := RecordingCollectStep.new(journal)
## step.collect()
## assert_eq(step.collect_calls(), 1)
## [/codeblock]
class_name RecordingCollectStep
extends CollectStep

## The word each collect appends to the journal.
const ENTRY: StringName = &"collect"

var _journal: Array[StringName]
var _calls: int = 0


## `journal` is shared with the test (and other fakes); a new empty one when not given.
func _init(journal: Array[StringName] = []) -> void:
	_journal = journal


## Counts the call and appends `&"collect"` to the journal.
func collect() -> void:
	_calls += 1
	_journal.append(ENTRY)


## How many times `collect()` was called.
func collect_calls() -> int:
	return _calls
