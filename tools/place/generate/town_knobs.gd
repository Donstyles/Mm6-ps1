## The figures of the town layout generator (place pipeline story 057, lead ruling 2), read from
## `tools/place/data/place_town_knobs.json` by `read_file`. A layout tool's data, never read at Boot.
##
## The file is `{"schema": 1, "town": {<every field of `fields()`>: <number>}, "lots": {"small":
## {"chance": c, "enterable_chance": e}, "medium": {...}, "large": {...}}}`. Every `town` figure is
## a number above 0; the `WHOLE` ones are whole numbers. A lot's `chance` is over 0 and at most 1,
## its `enterable_chance` from 0 to 1; the sizes are the house kit's (`PlaceKitHouseKnobs.SIZES`),
## whose footprints the generator reads from the kit's own knobs. So a town can be laid: 2 to 4
## gates; the wall's radii ordered; a lane no wider than a street; the setback within the frontage
## reach; the detour limit over 1; the layer cap at most the 18 room layers there are (story 009).
## A bad file adds one line a fault, naming the field.
##
## Example: `var knobs := PlaceTownKnobs.read_file(PlaceTownKnobs.FILE, problems)`.
class_name PlaceTownKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_town_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The fewest and most gates a town may be asked for.
const GATES_LEAST: int = 2
const GATES_MOST: int = 4
## The fields that are whole numbers.
const WHOLE: Array[StringName] = [&"gate_min", &"gate_max", &"wall_points", &"wall_smooth_passes",
		&"tower_every", &"bend_steps", &"enterable_max", &"layer_cap"]
## A lot row's fields.
const LOT_FIELDS: Array[StringName] = [&"chance", &"enterable_chance"]

## The fewest and most gates, and how far a gate's bearing strays from an even spread, degrees.
var gate_min: float = 0.0
var gate_max: float = 0.0
var gate_jitter_deg: float = 0.0
## How far a house or a lane keeps from a gate, and a gate's two towers from its middle, metres.
var gate_clear: float = 0.0
var gate_tower_offset: float = 0.0
## The wall circuit: its least and most distance from the town's centre, metres; how many points
## it has; how many times its radii are smoothed; the step its fit to the ground is searched by.
var wall_radius_min: float = 0.0
var wall_radius_max: float = 0.0
var wall_points: float = 0.0
var wall_smooth_passes: float = 0.0
var wall_scan_step: float = 0.0
## How far houses, lanes and the temple's search keep inside the wall's line, metres.
var wall_clear: float = 0.0
## A wall tower stands at every so many wall points, unless within `tower_clear` of a gate's tower.
var tower_every: float = 0.0
var tower_clear: float = 0.0
## A main street's and a lane's width, the spacing of their points, and how far a footprint keeps
## from their edges, metres.
var street_width: float = 0.0
var lane_width: float = 0.0
var street_step: float = 0.0
var street_clear: float = 0.0
## A main street's bend: the most its control point is pushed aside, as a share of the straight
## run; how many pushes are tried each side; what a metre of push costs, in metres of climb.
var bend_share: float = 0.0
var bend_steps: float = 0.0
var bend_weight: float = 0.0
## The market square's side, and how far it may sit from the crossing (criterion 1), metres.
var market_size: float = 0.0
var market_reach: float = 0.0
## The temple terrace's side; how far it may sit from the highest ground (criterion 1); how far
## inside the wall's line that ground is looked for; the search's step; and how far a street's
## edge keeps from the terrace, metres.
var temple_size: float = 0.0
var temple_reach: float = 0.0
var temple_inset: float = 0.0
var temple_scan_step: float = 0.0
var temple_clear: float = 0.0
## How far the crossing stands from the temple, metres.
var crossing_from_temple: float = 0.0
## Lanes: the first one's distance along a street from the crossing, their spacing and how far
## one strays from it, their least
## and most length, how far a lane keeps from other streets, lanes, the market and the temple, and
## how far a footprint keeps from a lane end's landmark, metres.
var lane_first: float = 0.0
var lane_spacing: float = 0.0
var lane_jitter: float = 0.0
var lane_length_min: float = 0.0
var lane_length_max: float = 0.0
var lane_clear: float = 0.0
var landmark_clear: float = 0.0
## The criteria's figures: a frontage's reach to its street, the least gap between footprints, the
## most a gate's route to the market may be over the straight distance, and the longest dead end
## with no landmark, metres or a ratio.
var frontage_reach: float = 0.0
var footprint_gap: float = 0.0
var detour_limit: float = 0.0
var dead_end_limit: float = 0.0
## Lots: the step lots are tried at along a street, a footprint's setback from the street's edge,
## and the most the ground may rise across a footprint, metres.
var lot_step: float = 0.0
var lot_setback: float = 0.0
var lot_rise_max: float = 0.0
## How far inside its gate the `start` mark stands, metres.
var start_inset: float = 0.0
## The most enterable houses, and the most light layers their rooms may need (story 009).
var enterable_max: float = 0.0
var layer_cap: float = 0.0

var _lots: Dictionary[StringName, Dictionary] = {}


## Returns the `town` field names, in file order.
static func fields() -> Array[StringName]:
	return [&"gate_min", &"gate_max", &"gate_jitter_deg", &"gate_clear", &"gate_tower_offset",
			&"wall_radius_min", &"wall_radius_max", &"wall_points", &"wall_smooth_passes", &"wall_scan_step",
			&"wall_clear", &"tower_every", &"tower_clear", &"street_width", &"lane_width", &"street_step",
			&"street_clear", &"bend_share", &"bend_steps", &"bend_weight", &"market_size", &"market_reach",
			&"temple_size", &"temple_reach", &"temple_inset", &"temple_scan_step", &"temple_clear",
			&"crossing_from_temple", &"lane_first", &"lane_spacing", &"lane_jitter", &"lane_length_min", &"lane_length_max",
			&"lane_clear", &"landmark_clear", &"frontage_reach", &"footprint_gap", &"detour_limit",
			&"dead_end_limit", &"lot_step", &"lot_setback", &"lot_rise_max", &"start_inset", &"enterable_max",
			&"layer_cap"]


## Returns the chance a lot of `size` is tried at a free place along a street, 0 to 1.
func lot_chance(size: StringName) -> float:
	return float(_lots.get(size, {}).get(&"chance", 0.0))


## Returns the chance a lot of `size` asks to be enterable, 0 to 1.
func enterable_chance(size: StringName) -> float:
	return float(_lots.get(size, {}).get(&"enterable_chance", 0.0))


## Sets the chances of `size`'s lots (a test's or a caller's override of the file's).
func set_lot(size: StringName, chance: float, enterable: float) -> void:
	_lots[size] = {&"chance": chance, &"enterable_chance": enterable}


## Builds knobs from the file's top object `top`, appending one line to `problems` for each
## missing, mistyped, out-of-range or unknown field, and each rule above that fails. Returns null
## when there was any.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceTownKnobs:
	var before: int = problems.size()
	var head: String = "place_town_knobs:"
	var knobs: PlaceTownKnobs = new()
	var row: Variant = top.get("town")
	var lots: Variant = top.get("lots")
	if typeof(row) != TYPE_DICTIONARY or typeof(lots) != TYPE_DICTIONARY:
		problems.append("%s no 'town' or no 'lots' object" % head)
		return null
	for field: StringName in fields():
		var value: Variant = (row as Dictionary).get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is missing or not a number" % [head, field])
		elif float(value) <= 0.0 or (WHOLE.has(field) and float(value) != floorf(float(value))):
			problems.append("%s '%s' is %s, out of range" % [head, field, value])
		else:
			knobs.set(field, float(value))
	for key: Variant in row as Dictionary:
		if not fields().has(StringName(str(key))):
			problems.append("%s '%s' is not a knob" % [head, key])
	for size: StringName in PlaceKitHouseKnobs.SIZES:
		var lot: Variant = (lots as Dictionary).get(String(size))
		if typeof(lot) != TYPE_DICTIONARY:
			problems.append("%s lots has no '%s' row" % [head, size])
			continue
		var figures: Dictionary = {}
		for field: StringName in LOT_FIELDS:
			var value: Variant = (lot as Dictionary).get(String(field))
			var least_ok: bool = typeof(value) in [TYPE_FLOAT, TYPE_INT] and float(value) >= 0.0 and float(value) <= 1.0
			if not least_ok or (field == &"chance" and float(value) <= 0.0):
				problems.append("%s lots '%s' '%s' is missing or out of range" % [head, size, field])
			else:
				figures[field] = float(value)
		for key: Variant in lot as Dictionary:
			if not LOT_FIELDS.has(StringName(str(key))):
				problems.append("%s lots '%s' '%s' is not a knob" % [head, size, key])
		knobs._lots[size] = figures
	for key: Variant in lots as Dictionary:
		if not PlaceKitHouseKnobs.SIZES.has(StringName(str(key))):
			problems.append("%s lots '%s' is not a house size" % [head, key])
	if problems.size() != before:
		return null
	if knobs.gate_min < GATES_LEAST or knobs.gate_max > GATES_MOST or knobs.gate_min > knobs.gate_max:
		problems.append("%s 'gate_min' to 'gate_max' is not within %d to %d" % [head, GATES_LEAST, GATES_MOST])
	if knobs.wall_radius_min >= knobs.wall_radius_max:
		problems.append("%s 'wall_radius_min' is not under 'wall_radius_max'" % head)
	if knobs.wall_points < 8.0:
		problems.append("%s 'wall_points' is under 8" % head)
	if knobs.lane_width > knobs.street_width:
		problems.append("%s 'lane_width' is over 'street_width'" % head)
	if knobs.lane_length_min > knobs.lane_length_max:
		problems.append("%s 'lane_length_min' is over 'lane_length_max'" % head)
	if knobs.lot_setback > knobs.frontage_reach:
		problems.append("%s 'lot_setback' is over 'frontage_reach'" % head)
	if knobs.detour_limit <= 1.0:
		problems.append("%s 'detour_limit' is not over 1" % head)
	if knobs.layer_cap > float(PlaceRoomLayers.LAYER_COUNT):
		problems.append("%s 'layer_cap' is over the %d room layers there are" % [head, PlaceRoomLayers.LAYER_COUNT])
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceTownKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_town_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_town_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_town_knobs: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_town_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top as Dictionary, problems)
