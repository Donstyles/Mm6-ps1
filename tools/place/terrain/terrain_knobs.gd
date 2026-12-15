## The terrain figures (place pipeline story 023), read from
## `tools/place/data/place_terrain_knobs.json` by `read_file`: the ground's slow noise (the art
## bible's "ground rolls", at most `noise_amp`), the walkable slope, and the pass, cliff and crag
## figures a shape's own settings leave out. A bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "knobs": {<every field below>: <number>}}`; every field is required.
## `noise_octaves`, `crag_ledges_min` and `crag_ledges_max` are whole numbers of at least 1;
## `noise_amp` and `overhang_max` may be 0; every other figure is above 0. Also: `noise_gain` and
## `crag_riser_share` at most 1, `noise_lacunarity` above 1, `max_slope` under 90 degrees,
## `cliff_face_deg` over `max_slope` and under 90, `crag_ledge_jitter` under 0.5, `crag_break`
## under 1, `crag_ledges_min` at most `crag_ledges_max`, `pass_grade_deg` under `max_slope`,
## `rock_deg` under 90, and `terrain_line_step` and then `terrain_fine_step` each the step before
## halved a whole number of times (story 024). Roads (story 025): `road_fall_side` is 1 or -1,
## `road_cross_fall` under 1, `road_grade_max` under `max_slope`, `sun_road_clear` under 90. A bad
## field adds one line a fault.
##
## Example: `var knobs := PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)`.
class_name PlaceTerrainKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_terrain_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## Fields that are whole numbers of at least 1.
const WHOLE: Array[StringName] = [&"noise_octaves", &"crag_ledges_min", &"crag_ledges_max"]
## The most times `terrain_step` may be halved to reach `terrain_fine_step`.
const MAX_HALVINGS: int = 6
## Fields that may be 0.
const MAY_BE_ZERO: Array[StringName] = [&"noise_amp", &"overhang_max"]
## Fields that are 1 or -1: a side.
const SIDES: Array[StringName] = [&"road_fall_side"]

## The most the slow noise moves the ground, top to bottom, metres (the art bible: about a third
## of a metre). With no shapes the field's range is at most this.
var noise_amp: float = 0.0
## The noise's widest wave, metres: one lattice square of its first layer.
var noise_scale: float = 0.0
## The noise's layers.
var noise_octaves: int = 0
## Each layer's step up in frequency.
var noise_lacunarity: float = 0.0
## Each layer's strength as a share of the one before.
var noise_gain: float = 0.0
## The steepest walkable ground, degrees.
var max_slope: float = 0.0
## The narrowest flat floor a pass may have, metres: the walkable width of its saddle.
var pass_floor_min: float = 0.0
## A cliff face's steepness, degrees.
var cliff_face_deg: float = 0.0
## How far a cliff's lip stands above its top ground, metres.
var cliff_lip: float = 0.0
## How far back from the edge a cliff's lip falls to the top ground, metres.
var cliff_lip_width: float = 0.0
## How far from each end a cliff's height fades in, metres (shortened to half a short cliff).
var cliff_end_taper: float = 0.0
## The fewest and most ledges a crag is broken into.
var crag_ledges_min: int = 0
var crag_ledges_max: int = 0
## How far a crag ledge's edge moves off even spacing, as a share of one step.
var crag_ledge_jitter: float = 0.0
## The share of each crag step that is riser; the rest is the ledge's tread.
var crag_riser_share: float = 0.0
## How far the slow break noise pushes a crag's ledges in or out, as a share of its profile.
var crag_break: float = 0.0
## The break noise's wave, metres.
var crag_break_scale: float = 0.0
## The most a cliff or crag may overhang, metres (the mesh step's wall; the field ignores it).
var overhang_max: float = 0.0
## The step the field's slope and normal are measured over, metres.
var normal_step: float = 0.0
## The steepest a pass's approach is graded to along its line, degrees (story 024): under
## `max_slope`, leaving room for the noise and the floor's cross fall.
var pass_grade_deg: float = 0.0
## The spacing of the graded profile along a pass's line, metres.
var pass_grade_step: float = 0.0
## The terrain mesh's square, metres (story 024): the ground is meshed at this step.
var terrain_step: float = 0.0
## The square near a marked line (a pass, a cliff, a line the place script hands in), metres.
var terrain_line_step: float = 0.0
## How far from a marked line its squares are `terrain_line_step`, metres.
var terrain_line_reach: float = 0.0
## The smallest square: where the mesh strays from the field and at a cliff's edges, metres.
var terrain_fine_step: float = 0.0
## A square is split while the field stands farther than this from it, metres, down to
## `terrain_fine_step`.
var terrain_tolerance: float = 0.0
## How far either side of a cliff's foot and top edge its squares are `terrain_fine_step`, metres.
var cliff_fine_reach: float = 0.0
## A face steeper than this is `rock`, degrees.
var rock_deg: float = 0.0
## How high the cliff closing a terrain's rim stands over the ground at the edge, metres.
var rim_height: float = 0.0
## The least a terrain area's edge may stand from a cell border, metres (story 024, lead ruling 8):
## `builder.terrain` refuses an edge nearer, so the rim and its apron stay in the edge's own cell.
var terrain_edge_clear: float = 0.0
## A road's cross-fall, rise over run across its strip (story 025): the strip is flat across but
## for this.
var road_cross_fall: float = 0.0
## The side a road's strip falls to: 1 the right-hand side walking from its first point to its
## last (+y up), -1 the left.
var road_fall_side: float = 0.0
## The length a road's centre profile is smoothed over along it, metres: a moving mean of the
## ground under its line across this length.
var road_smooth_length: float = 0.0
## The spacing of a road's profile along its line, metres: where it is sampled, smoothed and its
## grade read.
var road_step: float = 0.0
## A road's shoulder when its line names none, metres: how far beyond the strip it blends back
## into the ground.
var road_shoulder: float = 0.0
## The steepest a road may climb along its line, degrees: a steeper stretch fails the bake. Under
## `max_slope`, and under Movement's (a shipped-data test).
var road_grade_max: float = 0.0
## How near a road segment's plan direction may lie to the sun's ground direction, either way
## along it, before the bake warns, degrees (period-rendering story 016, ruling 2).
var sun_road_clear: float = 0.0
## How fast a pond's or river's bed falls from its water edge, metres down a metre in (story 027):
## the shelf the edge walls stand on where it passes Movement's `wade_depth`.
var water_shelf: float = 0.0
## How wide the bank is that blends from a water's edge, at its surface, back into the ground, metres.
var water_bank: float = 0.0
## How far a water's drawn surface reaches past its edge, under the bank, metres, so no gap shows.
var water_overlap: float = 0.0
## The side of the grid a water's surface is meshed on, metres.
var water_step: float = 0.0
## How far a river's surface lies under the running minimum of its banks, metres (lead ruling 4).
var river_freeboard: float = 0.0
## The steepest a river's surface may fall along its line, degrees: a steeper stretch fails the
## bake (a fall is a waterfall, story 030).
var river_grade_max: float = 0.0
## How high an edge wall stands above the water's surface, metres (ADR-0010 Decision 7).
var edge_wall_rise: float = 0.0
## How far under the lowest face of anything spanning the edge line an edge wall ends, metres
## (ADR-0010 Decision 7).
var edge_wall_under_span: float = 0.0
## How far under the bed an edge wall's foot goes, metres, so the bed's own triangles leave no gap.
var edge_wall_sink: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"noise_amp", &"noise_scale", &"noise_octaves", &"noise_lacunarity", &"noise_gain",
			&"max_slope", &"pass_floor_min", &"cliff_face_deg", &"cliff_lip", &"cliff_lip_width",
			&"cliff_end_taper", &"crag_ledges_min", &"crag_ledges_max", &"crag_ledge_jitter",
			&"crag_riser_share", &"crag_break", &"crag_break_scale", &"overhang_max",
			&"normal_step", &"pass_grade_deg", &"pass_grade_step", &"terrain_step", &"terrain_line_step",
			&"terrain_line_reach", &"terrain_fine_step", &"terrain_tolerance", &"cliff_fine_reach",
			&"rock_deg", &"rim_height", &"terrain_edge_clear", &"road_cross_fall", &"road_fall_side",
			&"road_smooth_length", &"road_step", &"road_shoulder", &"road_grade_max",
			&"sun_road_clear", &"water_shelf", &"water_bank", &"water_overlap", &"water_step",
			&"river_freeboard", &"river_grade_max", &"edge_wall_rise", &"edge_wall_under_span",
			&"edge_wall_sink"] as Array[StringName]


## Returns how many halvings take `big` to `small`, or -1 when no whole number of at most
## `MAX_HALVINGS` does (within 1e-9 m).
static func halvings(big: float, small: float) -> int:
	var at: float = big
	for k: int in MAX_HALVINGS + 1:
		if absf(at - small) < 1e-9:
			return k
		at *= 0.5
	return -1


## Builds knobs from the file's top object, appending one line to `problems` for each missing,
## non-number, out-of-range or unknown field and each rule above that fails. Returns null when
## any line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceTerrainKnobs:
	var before: int = problems.size()
	var knobs: PlaceTerrainKnobs = new()
	var row: Variant = top.get("knobs")
	if not row is Dictionary:
		problems.append("place_terrain_knobs: no 'knobs' object")
		return null
	for field: StringName in fields():
		var value: Variant = (row as Dictionary).get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_terrain_knobs: '%s' is missing or not a number" % field)
			continue
		var number: float = float(value)
		if SIDES.has(field):
			if number != 1.0 and number != -1.0:
				problems.append("place_terrain_knobs: '%s' is %s, not 1 or -1" % [field, value])
				continue
			knobs.set(field, number)
			continue
		if WHOLE.has(field):
			if number < 1.0 or number != floorf(number):
				problems.append("place_terrain_knobs: '%s' is %s, not a whole number of at least 1" % [field, value])
				continue
			knobs.set(field, int(number))
			continue
		if number < 0.0 or (number == 0.0 and not MAY_BE_ZERO.has(field)):
			problems.append("place_terrain_knobs: '%s' is %s, out of range" % [field, value])
			continue
		knobs.set(field, number)
	for key: Variant in (row as Dictionary):
		if not fields().has(StringName(str(key))):
			problems.append("place_terrain_knobs: '%s' is not a knob" % key)
	if problems.size() != before:
		return null
	if knobs.noise_gain > 1.0 or knobs.crag_riser_share > 1.0:
		problems.append("place_terrain_knobs: 'noise_gain' or 'crag_riser_share' is over 1")
	if knobs.noise_lacunarity <= 1.0:
		problems.append("place_terrain_knobs: 'noise_lacunarity' is not over 1")
	if knobs.max_slope >= 90.0:
		problems.append("place_terrain_knobs: 'max_slope' is not under 90")
	if knobs.cliff_face_deg <= knobs.max_slope or knobs.cliff_face_deg >= 90.0:
		problems.append("place_terrain_knobs: 'cliff_face_deg' is not over 'max_slope' and under 90")
	if knobs.crag_ledge_jitter >= 0.5:
		problems.append("place_terrain_knobs: 'crag_ledge_jitter' is not under 0.5")
	if knobs.crag_break >= 1.0:
		problems.append("place_terrain_knobs: 'crag_break' is not under 1")
	if knobs.crag_ledges_min > knobs.crag_ledges_max:
		problems.append("place_terrain_knobs: 'crag_ledges_min' is over 'crag_ledges_max'")
	if knobs.pass_grade_deg >= knobs.max_slope:
		problems.append("place_terrain_knobs: 'pass_grade_deg' is not under 'max_slope'")
	if knobs.rock_deg >= 90.0:
		problems.append("place_terrain_knobs: 'rock_deg' is not under 90")
	if knobs.road_cross_fall >= 1.0:
		problems.append("place_terrain_knobs: 'road_cross_fall' is not under 1")
	if knobs.road_grade_max >= knobs.max_slope:
		problems.append("place_terrain_knobs: 'road_grade_max' is not under 'max_slope'")
	if knobs.sun_road_clear >= 90.0:
		problems.append("place_terrain_knobs: 'sun_road_clear' is not under 90")
	if knobs.river_grade_max >= knobs.max_slope:
		problems.append("place_terrain_knobs: 'river_grade_max' is not under 'max_slope'")
	if halvings(knobs.terrain_step, knobs.terrain_line_step) < 0 \
			or halvings(knobs.terrain_line_step, knobs.terrain_fine_step) < 0:
		problems.append("place_terrain_knobs: 'terrain_step', 'terrain_line_step' and 'terrain_fine_step' are not each the last halved 0 to %d times" % MAX_HALVINGS)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when
## there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceTerrainKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_terrain_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_terrain_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	if not json.data is Dictionary:
		problems.append("place_terrain_knobs: %s is not an object" % path)
		return null
	var top: Dictionary = json.data
	if top.get("schema") != float(SCHEMA) and top.get("schema") != SCHEMA:
		problems.append("place_terrain_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top, problems)
