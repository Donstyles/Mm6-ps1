## One body's figures for `CylinderWalker` (ADR-0010 Decision 3 and Key Interfaces), sealed. The
## party's is built from `movement_tuning.json` by `MovementKnobs.from_row` (party movement story
## 001); creatures build theirs from their own kinds. ADR-0010 places this class in
## `src/core/world_query/body_knobs.gd`; it is made here because this story's builder may edit only
## Movement's folder (Lead ruling needed: move the file there; the class name does not change).
##
## Example:
## [codeblock]
## var walker: CylinderWalker = CylinderWalker.new(world, registry, blocks, collision, knobs.body,
##         catalog.records(&"world_ground_kinds"))
## [/codeblock]
class_name BodyKnobs
extends RefCounted

## Radius of the upright cylinder, m (GDD `body_radius`, 0.4).
var radius: float:
	set(value):
		if _write_ok(&"radius"):
			radius = value
## Height of the cylinder, flat at both ends, m (GDD `body_height`, 1.8).
var height: float:
	set(value):
		if _write_ok(&"height"):
			height = value
## Highest riser stepped up or down without a fall, m (0.4).
var step_height: float:
	set(value):
		if _write_ok(&"step_height"):
			step_height = value
## Steepest walkable slope, degrees (GDD `max_slope`, 40).
var max_slope_deg: float:
	set(value):
		if _write_ok(&"max_slope_deg"):
			max_slope_deg = value
## Length of one piece along which ground is tested, m (0.1).
var ground_probe_step: float:
	set(value):
		if _write_ok(&"ground_probe_step"):
			ground_probe_step = value
## Speed down a slope too steep to stand on and off a lip, m/s (4).
var slide_speed: float:
	set(value):
		if _write_ok(&"slide_speed"):
			slide_speed = value
## Share of the walking rate left in the air, 0 to 1 (0.3).
var air_control: float:
	set(value):
		if _write_ok(&"air_control"):
			air_control = value
## Fall acceleration, m/s each second (22).
var fall_accel: float:
	set(value):
		if _write_ok(&"fall_accel"):
			fall_accel = value
## Fastest fall, m/s (30).
var fall_speed_max: float:
	set(value):
		if _write_ok(&"fall_speed_max"):
			fall_speed_max = value
## True when the body steers in the air at `air_control` (the party; false for creatures).
var steer_in_air: bool:
	set(value):
		if _write_ok(&"steer_in_air"):
			steer_in_air = value
## Most pieces one step is cut into (the party 20; ADR-0010 Decision 3).
var pieces_max: int:
	set(value):
		if _write_ok(&"pieces_max"):
			pieces_max = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("BodyKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from Movement's checked tuning row (the GDD's knob names).
static func from_movement_row(row: Dictionary) -> BodyKnobs:
	var record: BodyKnobs = BodyKnobs.new()
	record.radius = row["body_radius"]
	record.height = row["body_height"]
	record.step_height = row["step_height"]
	record.max_slope_deg = row["max_slope"]
	record.ground_probe_step = row["ground_probe_step"]
	record.slide_speed = row["slide_speed"]
	record.air_control = row["air_control"]
	record.fall_accel = row["fall_accel"]
	record.fall_speed_max = row["fall_speed_max"]
	record.steer_in_air = row["steer_in_air"]
	record.pieces_max = row["pieces_max"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("BodyKnobs is read-only: %s" % field)
	return not _sealed
