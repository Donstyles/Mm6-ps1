## The core knobs record (`assets/data/core/core_knobs.json`): values of the platform spine,
## sealed after Boot (ADR-0007 Decision 7).
class_name CoreKnobs
extends RefCounted

## Most calls the Deferrer may hold at once (ADR-0006 Decision 8), 1 to 100000.
var deferred_calls_max: int:
	set(value):
		if _write_ok(&"deferred_calls_max"):
			deferred_calls_max = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("CoreKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row.
static func from_row(row: Dictionary) -> CoreKnobs:
	var knobs: CoreKnobs = CoreKnobs.new()
	knobs.deferred_calls_max = row["deferred_calls_max"]
	knobs._sealed = true
	return knobs


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("CoreKnobs is read-only: %s" % field)
	return not _sealed
