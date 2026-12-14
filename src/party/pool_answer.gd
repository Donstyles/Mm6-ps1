## A pool command's answer (ADR-0018 Decision 3, Key Interfaces; GDD rule 8): the amount really
## applied and, for health, whether the hero went Down; or the refusal's reason. Caller-owned and
## reused as `out`; the callee clears it before filling (Guideline 4).
class_name PoolAnswer
extends RefCounted

## The amount really applied (formula 6); 0 when refused.
var applied: int = 0
## Health only: Standing before, 0 after.
var went_down: bool = false
## &"" accepted; else the reason (rule 8, rule 12a).
var refused: StringName = &""


## Resets every field: nothing applied, not down, not refused.
func clear() -> void:
	applied = 0
	went_down = false
	refused = &""
