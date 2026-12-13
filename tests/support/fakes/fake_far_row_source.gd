## Test double for `FarRowSource` (ADR-0020 Decision 3): answers whatever a test sets, and counts
## the asks.
class_name FakeFarRowSource
extends FarRowSource

## What `far_picture_wanted()` answers.
var wanted: bool = true
## How many times the bridge asked.
var asks: int = 0


## The set answer.
func far_picture_wanted() -> bool:
	asks += 1
	return wanted
