## The answer of `HarmReceivers.take_harm` (Hits rule 20; ADR-0018 Decision 4, Key Interfaces).
## Caller-owned and reused: the caller makes one and passes it as `out`; the callee clears and
## fills it and never keeps it (ADR-0018 Decision 2).
class_name HarmTaken
extends RefCounted

## The health really taken: less than asked when the receiver had less.
var taken: int = 0
## A hero went Down, or a creature died, from this call.
var went_down: bool = false


## Back to "nothing taken".
func clear() -> void:
	taken = 0
	went_down = false
