## Movement's own tuning (`assets/data/movement/movement_tuning.json`; GDD Tuning Knobs;
## ADR-0018 Decision 1), read once at Boot and sealed (ADR-0007 Decision 7), with the party's
## `BodyKnobs` built from the same file. `party_walk_speed` is not here: it is Heroes and party's
## stat, read as a final value each step. `eye_height` and the other view figures are `ViewKnobs`.
##
## Example:
## [codeblock]
## var target: float = MovementFormulas.target_speed(walk_speed, move, careful, ground, knobs)
## [/codeblock]
class_name MovementKnobs
extends RefCounted

## The turn at a full stick push, degrees a second (formula 1; 180).
var turn_speed_yaw: float:
	set(value):
		if _write_ok(&"turn_speed_yaw"):
			turn_speed_yaw = value
## The tilt at a full stick push, degrees a second (formula 1; 110).
var turn_speed_pitch: float:
	set(value):
		if _write_ok(&"turn_speed_pitch"):
			turn_speed_pitch = value
## Degrees one unit of mouse travel turns the view (formula 2; 0.06).
var mouse_degrees: float:
	set(value):
		if _write_ok(&"mouse_degrees"):
			mouse_degrees = value
## Share of full speed walking straight back (formula 3; 0.75).
var back_factor: float:
	set(value):
		if _write_ok(&"back_factor"):
			back_factor = value
## Slowest a stick held fully over moves the party, m/s (formula 3; 0.3).
var speed_floor: float:
	set(value):
		if _write_ok(&"speed_floor"):
			speed_floor = value
## Speed share while `walk_slowly` is held (formula 3; 0.4).
var careful_factor: float:
	set(value):
		if _write_ok(&"careful_factor"):
			careful_factor = value
## Time from standing to full speed, s (formula 4; 0.12).
var accel_time: float:
	set(value):
		if _write_ok(&"accel_time"):
			accel_time = value
## Time from full speed to standing, s (formula 4; 0.08).
var stop_time: float:
	set(value):
		if _write_ok(&"stop_time"):
			stop_time = value
## Deepest water still waded, m (rule 13; 0.5).
var wade_depth: float:
	set(value):
		if _write_ok(&"wade_depth"):
			wade_depth = value
## Speed share in shallow water (formula 3; 0.6).
var wade_factor: float:
	set(value):
		if _write_ok(&"wade_factor"):
			wade_factor = value
## Time a creature is solid before it is pressed through, s (rule 14; 0.25).
var shove_delay: float:
	set(value):
		if _write_ok(&"shove_delay"):
			shove_delay = value
## Speed share while pressing through a creature (formula 3; 0.35).
var shove_factor: float:
	set(value):
		if _write_ok(&"shove_factor"):
			shove_factor = value
## Fastest push, m/s; faster pushes are held to it (formula 6; 8).
var push_speed_max: float:
	set(value):
		if _write_ok(&"push_speed_max"):
			push_speed_max = value
## Time any push takes to fade to nothing, s (formula 6; 0.3).
var push_decay_time: float:
	set(value):
		if _write_ok(&"push_decay_time"):
			push_decay_time = value
## Fastest a mover may carry the party, m/s (rule 16; 6).
var platform_speed_max: float:
	set(value):
		if _write_ok(&"platform_speed_max"):
			platform_speed_max = value
## Time on still ground before it becomes safe ground, s (rule 17; 1.0).
var safe_ground_time: float:
	set(value):
		if _write_ok(&"safe_ground_time"):
			safe_ground_time = value
## Time unable to move before the party is returned, s (rule 17; 2.0).
var stuck_return_time: float:
	set(value):
		if _write_ok(&"stuck_return_time"):
			stuck_return_time = value
## Farthest from a placing point free ground is searched for, m (rule 18; 2).
var place_search: float:
	set(value):
		if _write_ok(&"place_search"):
			place_search = value
## Time the picture stays dim after a return, s (AC-19; 0.15).
var return_fade: float:
	set(value):
		if _write_ok(&"return_fade"):
			return_fade = value
## The party's body for `CylinderWalker` (ADR-0010 Decision 3).
var body: BodyKnobs:
	set(value):
		if _write_ok(&"body"):
			body = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("MovementKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record, with its `BodyKnobs`, from the checked knobs.
static func from_row(row: Dictionary) -> MovementKnobs:
	var record: MovementKnobs = MovementKnobs.new()
	record.turn_speed_yaw = row["turn_speed_yaw"]
	record.turn_speed_pitch = row["turn_speed_pitch"]
	record.mouse_degrees = row["mouse_degrees"]
	record.back_factor = row["back_factor"]
	record.speed_floor = row["speed_floor"]
	record.careful_factor = row["careful_factor"]
	record.accel_time = row["accel_time"]
	record.stop_time = row["stop_time"]
	record.wade_depth = row["wade_depth"]
	record.wade_factor = row["wade_factor"]
	record.shove_delay = row["shove_delay"]
	record.shove_factor = row["shove_factor"]
	record.push_speed_max = row["push_speed_max"]
	record.push_decay_time = row["push_decay_time"]
	record.platform_speed_max = row["platform_speed_max"]
	record.safe_ground_time = row["safe_ground_time"]
	record.stuck_return_time = row["stuck_return_time"]
	record.place_search = row["place_search"]
	record.return_fade = row["return_fade"]
	record.body = BodyKnobs.from_movement_row(row)
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("MovementKnobs is read-only: %s" % field)
	return not _sealed
