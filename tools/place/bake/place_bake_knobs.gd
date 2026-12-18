## The bake's own figures (place pipeline story 006 onward), read from
## `tools/place/data/place_bake_knobs.json` by `read_file`. A bake tool's data, never read at Boot
## (place pipeline ruling 15). Later stories add their figures here.
##
## The file is `{"schema": 1, "knobs": {<every field below>: <value>}}`; every field is required.
## Every field is a number (`blend_width`, `water_alpha_shore_depth`, `water_alpha_depth`,
## `water_tile_metres` and `sky_dome_margin` any above 0, with `water_alpha_shore_depth` under `water_alpha_depth`,
## `water_alpha_shallow` and `water_alpha_deep` any from 0 to 1) but `ladders_traversable`, which is
## `true` or `false`.
##
## Example: `var knobs := PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)`.
class_name PlaceBakeKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_bake_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## A cell size must be a whole number of these, so it is an exact binary fraction of a metre.
const CELL_SIZE_STEP: float = 1.0 / 1024.0
## The fields that are any number above 0, and those that are any number from 0 to 1.
const ABOVE_ZERO: Array[StringName] = [&"blend_width", &"water_alpha_depth", &"water_tile_metres",
		&"water_alpha_shore_depth", &"sky_dome_margin"]
const SHARES: Array[StringName] = [&"water_alpha_shallow", &"water_alpha_deep"]

## The side of a cell's square, in metres (ADR-0001 Decision 6): above 0 and an exact binary
## fraction, a whole number of `CELL_SIZE_STEP`.
var cell_size: float = 0.0
## The most triangles a collision chunk holds (ADR-0001 Decision 14; 2,500 to start): a whole
## number, at least 1.
var collision_chunk_max: int = 0
## The most collision triangles a place holds (ADR-0020 Decision 8; 1,000,000): a whole number,
## at least 1.
var place_collision_triangles_max: int = 0
## The cold-bake budget of a place of gate court's size, in seconds (ADR-0001 Amendment 2026-12-14
## (d)): the report names it and the share of it the steps used (story 089).
var cold_bake_budget_seconds: int = 0
## The share of `cold_bake_budget_seconds`, in percent, past which the report warns (never fails).
var cold_bake_warn_percent: int = 0
## Whether a `ladder` join is a route edge in the bake's route graph (place pipeline story 020, lead
## ruling 1): false until Party movement has a climb rule. `true` or `false`, never a number.
var ladders_traversable: bool = false
## The most pieces a place may have (ADR-0020 Decision 8; 4,096): a whole number, at least 1. The bake
## fails past it (place pipeline story 068).
var place_pieces_max: int = 0
## The most states the bake's puzzle search may visit for one puzzle (place pipeline story 053 lead
## ruling 7; 1,000,000): a whole number, at least 1. The bake fails a puzzle past it, naming it.
var puzzle_states_max: int = 0
## How wide the soft blend between two ground kinds is at their border, metres (place pipeline
## story 029, lead ruling 4; 1.5 to start): a number above 0, not held to a whole number.
var blend_width: float = 0.0
## How much of a water surface shows over its bed where the water is `water_alpha_shore_depth` deep,
## 0 to 1 (place pipeline story 027's fix, rulings 2 and 10; 0.35 to start): never over
## `water_alpha_deep`.
var water_alpha_shallow: float = 0.0
## How much of a water surface shows where it is `water_alpha_depth` deep or deeper, 0 to 1 (0.85).
var water_alpha_deep: float = 0.0
## The depth, metres, at which a water surface's cover reaches `water_alpha_deep` (1.0): above 0.
var water_alpha_depth: float = 0.0
## Metres of water one repeat of the water tile covers (ruling 3; 2.5): above 0.
var water_tile_metres: float = 0.0
## The depth, metres, at which a water surface's cover, 0 at the shoreline, reaches
## `water_alpha_shallow` (ruling 10; 0.08): above 0 and under `water_alpha_depth`.
var water_alpha_shore_depth: float = 0.0
## The widest gap in a colour channel, in steps of 255, between a haze preset's sky horizon colour
## and its haze far colour before the bake warns that the haze does not meet the sky (place
## pipeline story 037, lead ruling 5; 12): a whole number, at least 1.
var sky_haze_gap_max: int = 0
## How far past the far corner of the place's bounds its sky dome reaches, metres (story 037, lead
## ruling 3; 200): above 0. A viewer that draws the dome as it is needs a camera far that reaches it.
var sky_dome_margin: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"cell_size", &"collision_chunk_max", &"place_collision_triangles_max", &"cold_bake_budget_seconds",
			&"cold_bake_warn_percent", &"ladders_traversable", &"place_pieces_max",
			&"puzzle_states_max", &"blend_width", &"water_alpha_shallow", &"water_alpha_deep",
			&"water_alpha_depth", &"water_tile_metres", &"water_alpha_shore_depth", &"sky_haze_gap_max",
			&"sky_dome_margin"] as Array[StringName]


## Builds knobs from the file's `knobs` object, appending one line to `problems` for each missing,
## non-number, out-of-range or unknown field. Returns null when any line was added.
static func from_dict(row: Dictionary, problems: PackedStringArray) -> PlaceBakeKnobs:
	var before: int = problems.size()
	var knobs: PlaceBakeKnobs = new()
	for field: StringName in fields():
		if not row.has(String(field)):
			problems.append("place_bake_knobs: '%s' is missing" % field)
			continue
		var value: Variant = row[String(field)]
		if field == &"ladders_traversable":
			if typeof(value) != TYPE_BOOL:
				problems.append("place_bake_knobs: 'ladders_traversable' is %s, not true or false" % value)
			else:
				knobs.ladders_traversable = value
			continue
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_bake_knobs: '%s' is not a number" % field)
			continue
		if ABOVE_ZERO.has(field):
			if float(value) <= 0.0:
				problems.append("place_bake_knobs: '%s' is %s, not above 0" % [field, value])
			else:
				knobs.set(field, float(value))
			continue
		if SHARES.has(field):
			if float(value) < 0.0 or float(value) > 1.0:
				problems.append("place_bake_knobs: '%s' is %s, not from 0 to 1" % [field, value])
			else:
				knobs.set(field, float(value))
			continue
		if field != &"cell_size" and (float(value) < 1.0 or float(value) != floorf(float(value))):
			problems.append("place_bake_knobs: '%s' is %s, not a whole number of at least 1" % [field, value])
			continue
		if field == &"cold_bake_warn_percent" and float(value) > 100.0:
			problems.append("place_bake_knobs: 'cold_bake_warn_percent' is %s, over 100" % value)
			continue
		knobs.set(field, float(value) if field == &"cell_size" else int(value))
	for key: Variant in row:
		if not fields().has(StringName(str(key))):
			problems.append("place_bake_knobs: '%s' is not a knob" % key)
	if problems.size() == before and knobs.water_alpha_shallow > knobs.water_alpha_deep:
		problems.append("place_bake_knobs: 'water_alpha_shallow' is %s, over 'water_alpha_deep' %s"
				% [knobs.water_alpha_shallow, knobs.water_alpha_deep])
	if problems.size() == before and knobs.water_alpha_shore_depth >= knobs.water_alpha_depth:
		problems.append("place_bake_knobs: 'water_alpha_shore_depth' is %s, not under 'water_alpha_depth' %s"
				% [knobs.water_alpha_shore_depth, knobs.water_alpha_depth])
	if problems.size() == before:
		var steps: float = knobs.cell_size / CELL_SIZE_STEP
		if knobs.cell_size <= 0.0 or steps != floorf(steps):
			problems.append("place_bake_knobs: 'cell_size' is %s, not above 0 and a whole number of 1/1024 m"
					% knobs.cell_size)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when
## there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceBakeKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_bake_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_bake_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("knobs")) != TYPE_DICTIONARY:
		problems.append("place_bake_knobs: %s has no 'knobs' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_bake_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["knobs"], problems)


## Returns how much of a water surface shows over a bed `depth` metres under it (story 027's fix,
## rulings 2 and 10): 0 at no depth (and over a bed above the surface), rising evenly to
## `water_alpha_shallow` at `water_alpha_shore_depth`, then evenly to `water_alpha_deep` at
## `water_alpha_depth` and beyond.
func water_cover(depth: float) -> float:
	if depth < water_alpha_shore_depth:
		return water_alpha_shallow * clampf(depth / water_alpha_shore_depth, 0.0, 1.0)
	return lerpf(water_alpha_shallow, water_alpha_deep, clampf((depth - water_alpha_shore_depth)
			/ (water_alpha_depth - water_alpha_shore_depth), 0.0, 1.0))
