## Game flow's Tuning Knobs (`assets/data/flow/flow_tuning.json`), sealed after Boot
## (ADR-0007 Decision 7). Every value lives in data; `max_play_step` is not a knob.
class_name FlowTuning
extends RefCounted

## Most world seconds one frame may advance (formula 2), after a hitch.
var max_world_step: float:
	set(value):
		if _write_ok(&"max_world_step"):
			max_world_step = value
## Longest a slow request may hold the world slow, in seconds (rule 7).
var slow_max_duration: float:
	set(value):
		if _write_ok(&"slow_max_duration"):
			slow_max_duration = value
## Seconds the world waits after the level returns to Running (rule 15).
var resume_delay: float:
	set(value):
		if _write_ok(&"resume_delay"):
			resume_delay = value
## Deepest the mode stack may grow.
var max_stack_depth: int:
	set(value):
		if _write_ok(&"max_stack_depth"):
			max_stack_depth = value
## Seconds a load may run before the player is offered a way out (rule 18).
var loading_stall_time: float:
	set(value):
		if _write_ok(&"loading_stall_time"):
			loading_stall_time = value
## Seconds the stand-in Defeat watches the fallen party (rule 11b).
var party_down_hold: float:
	set(value):
		if _write_ok(&"party_down_hold"):
			party_down_hold = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("FlowTuning: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row.
static func from_row(row: Dictionary) -> FlowTuning:
	var made: FlowTuning = FlowTuning.new()
	made.max_world_step = row["max_world_step"]
	made.slow_max_duration = row["slow_max_duration"]
	made.resume_delay = row["resume_delay"]
	made.max_stack_depth = row["max_stack_depth"]
	made.loading_stall_time = row["loading_stall_time"]
	made.party_down_hold = row["party_down_hold"]
	made._sealed = true
	return made


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("FlowTuning is read-only: %s" % field)
	return not _sealed
