## `PartyStats.apply`'s answer (ADR-0018 Decision 3, Key Interfaces; GDD rule 16, R91): accepted, or
## the first failing change's index and rule 13's refusal word. Caller-owned and reused as `out`;
## the callee clears it before filling (Guideline 4).
class_name ChangeAnswer
extends RefCounted

## True when every change was made.
var accepted: bool = false
## The index of the first change that would be refused; -1 when accepted.
var failed_index: int = -1
## Rule 13's refusal word for the first failing change; &"" when accepted.
var reason: StringName = &""


## Resets every field: not accepted, `failed_index` -1, no reason.
func clear() -> void:
	accepted = false
	failed_index = -1
	reason = &""
