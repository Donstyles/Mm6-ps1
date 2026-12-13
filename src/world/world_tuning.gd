## World structure's knobs (`assets/data/world/world_knobs.json`; ADR-0008 Key Interfaces
## `WorldTuning`, ADR-0007's form), read once at Boot stage 2 through `WorldSchema` and sealed
## (ADR-0007 Decision 7). Read by `LoadPlaceTask`.
##
## Usage:
## [codeblock]
## var tuning: WorldTuning = data.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning   # App, stage 2
## var budget: int = tuning.load_steps_per_slice
## [/codeblock]
class_name WorldTuning
extends RefCounted

## Main-thread steps a `LoadPlaceTask` slice runs at most: whole, 1 to 64; starts at 1 and is
## raised only from a benchmark file (ADR-0013 Decision 6).
var load_steps_per_slice: int:
	set(value):
		if _write_ok(&"load_steps_per_slice"):
			load_steps_per_slice = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("WorldTuning: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked knobs.
static func from_row(row: Dictionary) -> WorldTuning:
	var record: WorldTuning = WorldTuning.new()
	record.load_steps_per_slice = int(row["load_steps_per_slice"])
	record._sealed = true
	return record


## True once built by `from_row`: every field is read-only.
func is_sealed() -> bool:
	return _sealed


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("WorldTuning is read-only: %s" % field)
	return not _sealed
