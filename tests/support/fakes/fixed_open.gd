## Test double for `OpenSource` (ADR-0018 Guideline 11's `FixedOpen`; Decision 6): answers true for
## the bearers a test marks open, and counts how often it was asked. It answers for a hero too, if
## told to, so that refusing a hero's mark is Hits' guard and not this fake's (Hits rule 16).
class_name FixedOpen
extends OpenSource

## How many times `is_open` has been called.
var asks: int = 0

var _open: Array[BearerId] = []


## Marks `bearer` open; a hero may be marked, as a misbehaving system would.
func mark_open(bearer: BearerId) -> void:
	_open.append(bearer)


## True when `creature` was marked open.
func is_open(creature: BearerId) -> bool:
	asks += 1
	for marked: BearerId in _open:
		if marked.equals(creature):
			return true
	return false
