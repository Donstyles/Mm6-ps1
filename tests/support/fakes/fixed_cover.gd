## Test double for `CoverSource` (ADR-0018 Guideline 11; ADR-0005 Decision 3's `FixedCover`): answers
## the slots a test sets, and counts how often it was asked.
class_name FixedCover
extends CoverSource

## The covering slots `covering` answers, in the order set (slot order, as the real adapter).
var slots: Array[int] = []
## How many times `covering` has been called.
var asks: int = 0


## Clears `out` and fills it with `slots`.
func covering(out: Array[int]) -> void:
	asks += 1
	out.clear()
	out.append_array(slots)
