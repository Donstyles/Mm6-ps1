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
## under 1 and `crag_ledges_min` at most `crag_ledges_max`. A bad field adds one line a fault.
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
## Fields that may be 0.
const MAY_BE_ZERO: Array[StringName] = [&"noise_amp", &"overhang_max"]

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


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"noise_amp", &"noise_scale", &"noise_octaves", &"noise_lacunarity", &"noise_gain",
			&"max_slope", &"pass_floor_min", &"cliff_face_deg", &"cliff_lip", &"cliff_lip_width",
			&"cliff_end_taper", &"crag_ledges_min", &"crag_ledges_max", &"crag_ledge_jitter",
			&"crag_riser_share", &"crag_break", &"crag_break_scale", &"overhang_max",
			&"normal_step"] as Array[StringName]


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
