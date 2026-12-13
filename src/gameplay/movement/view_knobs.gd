## Movement's view knobs (ADR-0017 Decision 9; `assets/data/movement/movement_view.json` in
## ADR-0007's form), sealed, one float field per knob. Made here as the record only by
## period-rendering story 005 under that epic's lead ruling 14, since `RenderBridge.setup` takes
## it; Movement's story adds its schema, its file and its cross checks. Starting values are the
## record's: `eye_height` 1.6, `pitch_limit_deg` 75, `view_return_time` 0.3, `step_smooth_time`
## 0.08, `bob_height` 0.03, `step_length` 1.5, `land_dip_max` 0.12, `land_dip_time` 0.2,
## `dip_start_speed` 4, `view_near` 0.1, `view_far` 1000, `view_aspect_max` 4.0.
##
## Example:
## [codeblock]
## camera.near = view_knobs.view_near
## camera.far = view_knobs.view_far
## [/codeblock]
class_name ViewKnobs
extends RefCounted

## Eye height above the feet, m.
var eye_height: float:
	set(value):
		if _write_ok(&"eye_height"):
			eye_height = value
## Most the view tilts up or down, degrees.
var pitch_limit_deg: float:
	set(value):
		if _write_ok(&"pitch_limit_deg"):
			pitch_limit_deg = value
## Time the view takes to return to the eyes, s.
var view_return_time: float:
	set(value):
		if _write_ok(&"view_return_time"):
			view_return_time = value
## Time over which a step up or down is smoothed, s.
var step_smooth_time: float:
	set(value):
		if _write_ok(&"step_smooth_time"):
			step_smooth_time = value
## Height of the walking bob, m.
var bob_height: float:
	set(value):
		if _write_ok(&"bob_height"):
			bob_height = value
## Length of one step of the bob, m.
var step_length: float:
	set(value):
		if _write_ok(&"step_length"):
			step_length = value
## Deepest landing dip, m.
var land_dip_max: float:
	set(value):
		if _write_ok(&"land_dip_max"):
			land_dip_max = value
## Time of the landing dip, s.
var land_dip_time: float:
	set(value):
		if _write_ok(&"land_dip_time"):
			land_dip_time = value
## Falling speed at which a landing dips, m/s.
var dip_start_speed: float:
	set(value):
		if _write_ok(&"dip_start_speed"):
			dip_start_speed = value
## The camera's near plane, m; set once at Boot by the render bridge.
var view_near: float:
	set(value):
		if _write_ok(&"view_near"):
			view_near = value
## The camera's far plane, m; set once at Boot by the render bridge.
var view_far: float:
	set(value):
		if _write_ok(&"view_far"):
			view_far = value
## The widest picture, width over height, the near-plane check is promised for (ruling 33).
var view_aspect_max: float:
	set(value):
		if _write_ok(&"view_aspect_max"):
			view_aspect_max = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ViewKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked knobs.
static func from_row(row: Dictionary) -> ViewKnobs:
	var record: ViewKnobs = ViewKnobs.new()
	record.eye_height = row["eye_height"]
	record.pitch_limit_deg = row["pitch_limit_deg"]
	record.view_return_time = row["view_return_time"]
	record.step_smooth_time = row["step_smooth_time"]
	record.bob_height = row["bob_height"]
	record.step_length = row["step_length"]
	record.land_dip_max = row["land_dip_max"]
	record.land_dip_time = row["land_dip_time"]
	record.dip_start_speed = row["dip_start_speed"]
	record.view_near = row["view_near"]
	record.view_far = row["view_far"]
	record.view_aspect_max = row["view_aspect_max"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ViewKnobs is read-only: %s" % field)
	return not _sealed
