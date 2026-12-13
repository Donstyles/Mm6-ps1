## Hits' one store (ADR-0018 Decision 1): plain state with no methods but `clear()`. Written only
## by `Hits`.
class_name HitsStore
extends RefCounted

## ADR-0018 Decision 2: the instance ids of the Strikes handed to `strike()` in frame
## `handed_frame`, so that a Strike handed twice is refused (`strike_reused`).
var handed: Dictionary[int, bool] = {}
## The frame index `handed` belongs to; -1 before the first strike.
var handed_frame: int = -1


## Empties the store.
func clear() -> void:
	handed.clear()
	handed_frame = -1
