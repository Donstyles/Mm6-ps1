## The activity knobs (`assets/data/creatures/creatures_activity_knobs.json`; ADR-0020 Decision 11),
## read once at Boot by the data catalogue against `CreaturesSchema` and sealed (ADR-0007 Decision
## 7). The ranking's order and the quiet rule are fixed in `ActivityRules`, never knobs. The caps
## (`creatures_active_max`, `creatures_still_max`, `creatures_active_ceiling`) are ADR-0013's data.
## Design: design/gdd/creature-behaviour.md rules 3 and 6; Tuning Knobs (`floor_gap`).
##
## Example (App, after the data stage):
## [codeblock]
## var knobs: ActivityKnobs = services.data.knobs(&"creatures_activity_knobs") as ActivityKnobs
## var due: bool = since_last >= knobs.activity_interval
## [/codeblock]
class_name ActivityKnobs
extends RefCounted

## World seconds between two recomputes of the candidates, 0.25 s (Decision 6); at least Game
## flow's `max_world_step`.
var activity_interval: float:
	set(value):
		if _write_ok(&"activity_interval"):
			activity_interval = value
## Added to a kind's `sense_reach` for the sense distance, 8.0 m (Decision 6).
var activity_margin: float:
	set(value):
		if _write_ok(&"activity_margin"):
			activity_margin = value
## Most metres of path a route candidate may be from the party's piece, 150 m (Decision 6).
var route_reach_max: float:
	set(value):
		if _write_ok(&"route_reach_max"):
			route_reach_max = value
## Seconds a quiet creature is ranked below its tier before it moves down, 2.0 s (Decision 6).
var demote_delay: float:
	set(value):
		if _write_ok(&"demote_delay"):
			demote_delay = value
## Height between two pairs of feet past which, with the line cut, they are across a floor, 2.5 m
## (Decision 6; GDD rule 6).
var floor_gap: float:
	set(value):
		if _write_ok(&"floor_gap"):
			floor_gap = value
## Most pieces a recompute job settles in one frame, across its classes' searches (ADR-0020
## amendment 2026-12-14 (b); story 107): a whole number above 0, set from measurement so that one
## frame's share of the activity step stays inside 0.4 ms at x 1.5 on the container.
var activity_settle_max: int:
	set(value):
		if _write_ok(&"activity_settle_max"):
			activity_settle_max = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ActivityKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked knobs.
static func from_row(row: Dictionary) -> ActivityKnobs:
	var record: ActivityKnobs = ActivityKnobs.new()
	record.activity_interval = row["activity_interval"]
	record.activity_margin = row["activity_margin"]
	record.route_reach_max = row["route_reach_max"]
	record.demote_delay = row["demote_delay"]
	record.floor_gap = row["floor_gap"]
	record.activity_settle_max = row["activity_settle_max"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ActivityKnobs is read-only: %s" % field)
	return not _sealed
