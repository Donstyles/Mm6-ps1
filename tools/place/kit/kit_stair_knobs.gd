## The figures the kit's stairs, switchbacks, terraces and retaining walls are laid by (place pipeline
## story 043), read from `tools/place/data/place_kit_stair_knobs.json` by `read_file`. A bake tool's
## data, never read at Boot.
##
## The file is `{"schema": 1, "figures": {<field>: <number>}}`. Every field in `fields()` is required
## and no other; each is a number above 0; `flight_risers_max` is whole; `riser` is at most
## `riser_max`, and `landing_depth` at least `landing_depth_min`. A bad file adds one line a fault,
## naming the field.
##
## Example: `var knobs := PlaceKitStairKnobs.read_file(PlaceKitStairKnobs.FILE, problems)`.
class_name PlaceKitStairKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_stair_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1

## The scale-giver riser (art bible Section 6): a stair's step count is the whole number nearest its
## rise over this, metres.
var riser: float = 0.0
## Rule 25's riser, slope and passage width: no riser over `riser_max` metres, no flight steeper than
## `slope_max_deg`, no stair narrower than `clear_width_min` metres.
var riser_max: float = 0.0
var slope_max_deg: float = 0.0
var clear_width_min: float = 0.0
## The most risers one flight climbs before a landing.
var flight_risers_max: int = 0
## A switchback's or a terrace stair's going, metres (a straight stair's going is its run over its steps).
var going: float = 0.0
## A landing's depth along the way it is walked, and the least a landing may be, metres.
var landing_depth: float = 0.0
var landing_depth_min: float = 0.0
## The clear gap in plan between two flights of a switchback, metres: more than the worn flight's
## `back_tuck` and open-side batter together, so no two flights overlap.
var flight_gap: float = 0.0
## How far a switchback's head may lie from its target mark in plan, metres.
var mark_reach: float = 0.0
## How far below the ground a landing's, a plinth's or a terrace's mass reaches, metres.
var mass_sink: float = 0.0
## The most a mass's face is cut into squares of, metres (the bake's light samples).
var face_step: float = 0.0
## The least depth of a terrace's level, metres.
var level_depth_min: float = 0.0
## A retaining wall's batter: how far it leans back from plumb, degrees.
var batter_deg: float = 0.0
## A retaining wall's thickness, metres.
var wall_thick: float = 0.0


## Returns every field the file must carry, in file order.
static func fields() -> Array[StringName]:
	return [&"riser", &"riser_max", &"slope_max_deg", &"clear_width_min", &"flight_risers_max", &"going",
			&"landing_depth", &"landing_depth_min", &"flight_gap", &"mark_reach", &"mass_sink", &"face_step",
			&"level_depth_min", &"batter_deg", &"wall_thick"]


## Builds the figures from the file's `figures` object, appending one line to `problems` for each
## missing, bad or unknown field. Returns null when any line was added.
static func from_dict(figures: Dictionary, problems: PackedStringArray) -> PlaceKitStairKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitStairKnobs = new()
	for field: StringName in fields():
		var value: Variant = figures.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_kit_stair_knobs: '%s' is missing or not a number" % field)
		elif float(value) <= 0.0:
			problems.append("place_kit_stair_knobs: '%s' is %s, out of range" % [field, value])
		elif field == &"flight_risers_max":
			if float(value) != floorf(float(value)):
				problems.append("place_kit_stair_knobs: 'flight_risers_max' is %s, not whole" % value)
			else:
				knobs.flight_risers_max = int(value)
		else:
			knobs.set(field, float(value))
	for key: Variant in figures:
		if not fields().has(StringName(str(key))):
			problems.append("place_kit_stair_knobs: '%s' is not a field" % key)
	if problems.size() == before:
		if knobs.riser > knobs.riser_max:
			problems.append("place_kit_stair_knobs: 'riser' %.3f m is over 'riser_max' %.3f m" % [knobs.riser, knobs.riser_max])
		if knobs.landing_depth < knobs.landing_depth_min:
			problems.append("place_kit_stair_knobs: 'landing_depth' %.2f m is under 'landing_depth_min' %.2f m"
					% [knobs.landing_depth, knobs.landing_depth_min])
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitStairKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_stair_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_stair_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("figures")) != TYPE_DICTIONARY:
		problems.append("place_kit_stair_knobs: %s has no 'figures' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_stair_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["figures"], problems)
