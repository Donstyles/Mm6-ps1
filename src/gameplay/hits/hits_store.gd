## Hits' one store (ADR-0018 Decision 1): plain state with no methods but `clear()`. Written only
## by `Hits`.
class_name HitsStore
extends RefCounted

## ADR-0018 Decision 2: the instance ids of the Strikes handed to `strike()` in frame
## `handed_frame`, so that a Strike handed twice is refused (`strike_reused`).
var handed: Dictionary[int, bool] = {}
## The frame index `handed` belongs to; -1 before the first strike.
var handed_frame: int = -1
## Rule 25: the last `account_keep` hit accounts, a ring. Below `account_keep` entries it fills in
## order; once full, the oldest is at `kept_oldest` and a new account takes its place.
var kept: Array[HitAccount] = []
## The position of the oldest entry of `kept` once it is full; 0 while it fills.
var kept_oldest: int = 0


## Empties the store.
func clear() -> void:
	handed.clear()
	handed_frame = -1
	kept.clear()
	kept_oldest = 0
