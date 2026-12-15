## The worn-stone figures of one growth state (place pipeline story 087), read from a row of
## `tools/place/data/place_wear_knobs.json` by `read_file`: how far `PlaceBuilder.stair`, `paving` and
## `corner_dirt` take a stair, a court's paving and its inner corners out of true. A bake tool's data,
## never read at Boot (EPIC lead ruling 15). One row per growth state, so story 048 adds rows.
##
## The file is `{"schema": 1, "rows": {"<state>": {<every field below>: <number>}}}`; every field is
## required. Each must be a number at or above 0; those in `MUST_BE_ABOVE_ZERO` above it; shares at
## most 1 (`dirt_gap_share` under it); each `_min` at most its `_max`; `wear_slope_max_deg` under 60;
## `dirt_slope_max_deg` at most `wear_slope_max_deg`; and the lip bevel and the joint's V no steeper
## than `wear_slope_max_deg`. A bad row adds one line a fault, naming the field, so the bake fails by it.
##
## `climb_max` is not in the row: `read_file` takes it from Movement's `step_height` and the smallest
## navigation class's `agent_max_climb`, the lesser of the two (a test sets it by hand).
##
## Example: `var knobs := PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, &"kept", problems)`.
class_name PlaceWearKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_wear_knobs.json"
## Movement's figures (its `step_height`) and navigation's classes (their `agent_max_climb`).
const MOVEMENT_FILE: String = "res://assets/data/movement/movement_tuning.json"
const NAV_FILE: String = "res://tools/place/data/place_nav_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## Fields that must be above 0; every other may be 0.
const MUST_BE_ABOVE_ZERO: Array[StringName] = [&"going_min", &"lip_wear_band", &"chip_length_min",
		&"chip_length_max", &"course_min", &"course_max", &"slab_min", &"slab_max", &"floor_roll_scale", &"floor_roll_reach",
		&"contact_fade", &"dirt_width_min", &"dirt_width_max", &"dirt_slope_max_deg", &"wear_slope_max_deg"]
## Fields that are shares, at most 1.
const SHARES: Array[StringName] = [&"lip_wear_band", &"lip_share_min", &"chip_share", &"sunk_share", &"broken_share",
		&"patch_share", &"dirt_gap_share", &"stair_dirt"]
## Each pair's first field may not pass its second.
const PAIRS: Array[Array] = [[&"chip_length_min", &"chip_length_max"], [&"course_min", &"course_max"],
		[&"slab_min", &"slab_max"], [&"dirt_width_min", &"dirt_width_max"]]
## A face steeper than this is wall to the walker and the world-measure check.
const WALL_DEG: float = 60.0

## Seeded riser noise before the rise is restored, metres.
var riser_spread: float = 0.0
## Every riser stays this far under `climb_max`, metres.
var riser_margin: float = 0.0
## Seeded tread-depth noise before the run is restored, metres.
var going_spread: float = 0.0
## No tread shallower than this, metres.
var going_min: float = 0.0
## A tread top out of level at most, along and across, degrees.
var tread_tilt_max_deg: float = 0.0
## The wear hollow in a tread's walking line, metres.
var tread_dish: float = 0.0
## How far a nosing is worn down at most, metres.
var lip_wear_depth: float = 0.0
## How far back from the front the lip's wear runs, metres.
var lip_wear_back: float = 0.0
## Share of the width, centred, where feet wear the lip.
var lip_wear_band: float = 0.0
## The least share of `lip_wear_depth` a tread's lip is worn to: each tread draws a seeded share from
## this to 1, so no nosing draws a shallower lip than this share (story 087 ruling 52). At most 1.
var lip_share_min: float = 0.0
## A riser leans back from plumb by about this, degrees; never forward.
var riser_batter_deg: float = 0.0
## The open side leans toward the wall by this, degrees.
var side_batter_deg: float = 0.0
## How far the tread backs run into the wall behind, metres.
var back_tuck: float = 0.0
## How far a stair's lines wander off straight in plan, metres (the builder's warp, scaled).
var line_wander: float = 0.0
## How far a tread's open end is pulled in toward the wall at most, seeded tread by tread so no two
## treads are one length in plan, metres (story 087 ruling 36).
var tread_short_max: float = 0.0
## The deepest chip, metres.
var chip_depth: float = 0.0
## A chip's length range, metres.
var chip_length_min: float = 0.0
var chip_length_max: float = 0.0
## Share of the eligible arris chipped.
var chip_share: float = 0.0
## Course widths, metres.
var course_min: float = 0.0
var course_max: float = 0.0
## Slab lengths, metres.
var slab_min: float = 0.0
var slab_max: float = 0.0
## The floor's slow wave: its height, metres, and its frequency, per metre.
var floor_roll: float = 0.0
var floor_roll_scale: float = 0.0
## Beyond `contact_fade`, over how many metres the floor's roll grows from nothing to full (story 087
## ruling 36): long enough that the roll's rise stays a gentle slope.
var floor_roll_reach: float = 0.0
## Each slab up or down, metres.
var slab_settle: float = 0.0
## A slab top out of level at most, degrees.
var slab_tilt_max_deg: float = 0.0
## The most one slab stands proud of its neighbour, metres.
var slab_lip_max: float = 0.0
## The V joint's width and depth, metres.
var joint_width: float = 0.0
var joint_depth: float = 0.0
## Share of slabs sunk, and how deep their middle sinks, metres.
var sunk_share: float = 0.0
var sunk_depth: float = 0.0
## Share of slabs broken, and how far the halves settle apart, metres.
var broken_share: float = 0.0
var broken_offset: float = 0.0
## Share of broken slabs replaced by a patch, and how proud it stands, metres (a kept place's).
var patch_share: float = 0.0
var patch_proud: float = 0.0
## Wear fades to the contact's height within this of a wall foot or threshold, metres.
var contact_fade: float = 0.0
## A dirt wedge's width range, metres.
var dirt_width_min: float = 0.0
var dirt_width_max: float = 0.0
## A dirt wedge's top slope at most, degrees.
var dirt_slope_max_deg: float = 0.0
## A dirt wedge's height at most, metres.
var dirt_height_max: float = 0.0
## Share of an inner corner's length left bare between dirt runs, under 1.
var dirt_gap_share: float = 0.0
## 1: `stair` lays dirt in its own inner corners; 0: it lays none.
var stair_dirt: float = 0.0
## Every walkable face the worn calls make is at most this, or steeper than `WALL_DEG`, degrees.
var wear_slope_max_deg: float = 0.0

## The lesser of Movement's `step_height` and the smallest class's `agent_max_climb`, metres.
var climb_max: float = 0.0
## The smallest navigation class's `agent_height`, metres: a flight keeps this and
## `WornStone.HEAD_SPARE` clear over its treads (story 091). Read by `read_file`, like `climb_max`.
var agent_height: float = 0.0

## The walked surface's fit (the file's top-level `proxy` block; story 087 ruling 14, ADR-0001
## Amendment 2026-12-14 (e) 3): no drawn stone above the collision by more than this, metres.
var proxy_above_max: float = 0.0
## No drawn stone below the collision by more than this, metres, outside a narrow hollow.
var proxy_below_max: float = 0.0
## A drawn hollow narrower across than this, metres, may go as deep as its own knob says.
var proxy_hollow_width_max: float = 0.0
## A drawn riser or side stands back from its walked face by at most this in plan, metres.
var proxy_face_back_max: float = 0.0
## A walked tread is out of level by at most this, degrees.
var proxy_tread_tilt_max_deg: float = 0.0
## A walked corner takes the light of the drawn surface within this above or below it, metres
## (Amendment (e) 2's 0.10 m, twice the deepest wear knob).
var proxy_light_reach: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"riser_spread", &"riser_margin", &"going_spread", &"going_min", &"tread_tilt_max_deg",
			&"tread_dish", &"lip_wear_depth", &"lip_wear_back", &"lip_wear_band", &"lip_share_min", &"riser_batter_deg",
			&"side_batter_deg", &"back_tuck", &"line_wander", &"tread_short_max", &"chip_depth", &"chip_length_min",
			&"chip_length_max", &"chip_share", &"course_min", &"course_max", &"slab_min", &"slab_max",
			&"floor_roll", &"floor_roll_scale", &"floor_roll_reach", &"slab_settle", &"slab_tilt_max_deg", &"slab_lip_max",
			&"joint_width", &"joint_depth", &"sunk_share", &"sunk_depth", &"broken_share", &"broken_offset",
			&"patch_share", &"patch_proud", &"contact_fade", &"dirt_width_min", &"dirt_width_max",
			&"dirt_slope_max_deg", &"dirt_height_max", &"dirt_gap_share", &"stair_dirt",
			&"wear_slope_max_deg"] as Array[StringName]


## Returns the `proxy` block's field names, in file order.
static func proxy_fields() -> Array[StringName]:
	return [&"proxy_above_max", &"proxy_below_max", &"proxy_hollow_width_max", &"proxy_face_back_max",
			&"proxy_tread_tilt_max_deg", &"proxy_light_reach"] as Array[StringName]


## Sets `knobs`' walked-surface figures from the `proxy` block `block`: every field required, a
## number, 0 or more (`proxy_light_reach` above 0), and no other field. Appends a line to `problems`
## per fault, naming the field. Returns true when the block was taken whole.
static func proxy_from_dict(block: Dictionary, knobs: PlaceWearKnobs, problems: PackedStringArray) -> bool:
	var before: int = problems.size()
	var head: String = "place_wear_knobs: proxy:"
	var values: Dictionary[StringName, float] = {}
	for field: StringName in proxy_fields():
		var value: Variant = block.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is missing or not a number" % [head, field])
			continue
		var number: float = float(value)
		if number < 0.0 or (number == 0.0 and field == &"proxy_light_reach"):
			problems.append("%s '%s' is %s, out of range" % [head, field, number])
			continue
		values[field] = number
	for key: Variant in block:
		if not proxy_fields().has(StringName(str(key))):
			problems.append("%s '%s' is not a knob" % [head, key])
	if problems.size() != before or knobs == null:
		return false
	for field: StringName in values:
		knobs.set(field, values[field])
	return true


## The largest riser a flight may have: `climb_max` less `riser_margin`, metres.
func riser_limit() -> float:
	return climb_max - riser_margin


## Builds knobs from row `row_name`'s object `row`, appending one line to `problems` for each
## missing, non-number, out-of-range or unknown field. Returns null when any line was added.
static func from_dict(row: Dictionary, row_name: StringName, problems: PackedStringArray) -> PlaceWearKnobs:
	var before: int = problems.size()
	var knobs: PlaceWearKnobs = new()
	var head: String = "place_wear_knobs: row '%s':" % row_name
	for field: StringName in fields():
		if not row.has(String(field)):
			problems.append("%s '%s' is missing" % [head, field])
			continue
		var value: Variant = row[String(field)]
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is not a number" % [head, field])
			continue
		var number: float = float(value)
		var share_over: bool = SHARES.has(field) and (number > 1.0 or (field == &"dirt_gap_share" and number >= 1.0))
		if number < 0.0 or (number == 0.0 and MUST_BE_ABOVE_ZERO.has(field)) or share_over:
			problems.append("%s '%s' is %s, out of range" % [head, field, number])
			continue
		knobs.set(field, number)
	for key: Variant in row:
		if not fields().has(StringName(str(key))):
			problems.append("%s '%s' is not a knob" % [head, key])
	if problems.size() != before:
		return null
	for pair: Array in PAIRS:
		if float(knobs.get(pair[0])) > float(knobs.get(pair[1])):
			problems.append("%s '%s' is over '%s'" % [head, pair[0], pair[1]])
	if knobs.wear_slope_max_deg >= WALL_DEG:
		problems.append("%s 'wear_slope_max_deg' %s is not under %s" % [head, knobs.wear_slope_max_deg, WALL_DEG])
	if knobs.dirt_slope_max_deg > knobs.wear_slope_max_deg:
		problems.append("%s 'dirt_slope_max_deg' is over 'wear_slope_max_deg'" % head)
	var steepest: float = tan(deg_to_rad(knobs.wear_slope_max_deg))
	if knobs.lip_wear_back <= 0.0 and knobs.lip_wear_depth > 0.0 or knobs.lip_wear_depth > knobs.lip_wear_back * steepest:
		problems.append("%s 'lip_wear_depth' over 'lip_wear_back' is steeper than 'wear_slope_max_deg'" % head)
	if knobs.joint_depth > knobs.joint_width * 0.5 * steepest:
		problems.append("%s 'joint_depth' over half 'joint_width' is steeper than 'wear_slope_max_deg'" % head)
	return knobs if problems.size() == before else null


## Reads row `row_name` of the file at `path`, and `climb_max` from `movement_path` and `nav_path`,
## appending a line to `problems` for each fault. Returns null when there was any.
static func read_file(path: String, row_name: StringName, problems: PackedStringArray,
		movement_path: String = MOVEMENT_FILE, nav_path: String = NAV_FILE) -> PlaceWearKnobs:
	var top: Variant = _read_json(path, problems)
	if typeof(top) != TYPE_DICTIONARY:
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_wear_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	var rows: Variant = (top as Dictionary).get("rows")
	if typeof(rows) != TYPE_DICTIONARY or typeof((rows as Dictionary).get(String(row_name))) != TYPE_DICTIONARY:
		problems.append("place_wear_knobs: %s has no row '%s'" % [path, row_name])
		return null
	var knobs: PlaceWearKnobs = from_dict((rows as Dictionary)[String(row_name)], row_name, problems)
	var proxy: Variant = (top as Dictionary).get("proxy")
	if typeof(proxy) != TYPE_DICTIONARY:
		problems.append("place_wear_knobs: %s has no 'proxy' block" % path)
		return null
	if not proxy_from_dict(proxy, knobs, problems):
		return null
	var movement: Variant = _read_json(movement_path, problems)
	var nav: Variant = _read_json(nav_path, problems)
	if knobs == null or typeof(movement) != TYPE_DICTIONARY or typeof(nav) != TYPE_DICTIONARY:
		return null
	var climb: float = float(((movement as Dictionary).get("knobs", {}) as Dictionary).get("step_height", 0.0))
	var height: float = INF
	for row: Variant in (nav as Dictionary).get("classes", []):
		if typeof(row) == TYPE_DICTIONARY:
			climb = minf(climb, float((row as Dictionary).get("agent_max_climb", climb)))
			height = minf(height, float((row as Dictionary).get("agent_height", height)))
	if is_inf(height) or height <= 0.0:
		problems.append("place_wear_knobs: no agent_height in %s" % nav_path)
		return null
	knobs.agent_height = height
	if climb <= 0.0:
		problems.append("place_wear_knobs: no step_height in %s" % movement_path)
		return null
	knobs.climb_max = climb
	return knobs


static func _read_json(path: String, problems: PackedStringArray) -> Variant:
	if not FileAccess.file_exists(path):
		problems.append("place_wear_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_wear_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	return json.data
