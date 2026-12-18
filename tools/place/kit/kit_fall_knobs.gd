## The figures of the kit's waterfall (place pipeline story 030, lead ruling 7), read from
## `tools/place/data/place_kit_fall_knobs.json` by `read_file`. A bake tool's data, never read at
## Boot.
##
## The file is `{"schema": 1, "knobs": {...}}`; every field of `NUMBERS` is required, a number
## above 0, and no other is read. The fields of `SHARES` are at most 1; `fall_rows` is whole and 2
## or more; `mist_cards` is 1 or 2. The scroll must close on the shader clock's wrap:
## `fall_scroll_speed` times `RenderBridge.SHADER_CLOCK_PERIOD` is a whole number of
## `fall_tile_metres_down`, so the sheet does not jump when `world_time` wraps. A bad file adds one
## line a fault, naming the field.
##
## - `fall_bow`: how far the sheet stands out from the cliff's face at its foot, metres.
## - `fall_rows`: the rows the sheet drops in, closer near the lip, so it curves.
## - `fall_scroll_speed`: metres a second the tile runs down the sheet.
## - `fall_tile_metres`, `fall_tile_metres_down`: metres one repeat of the tile covers across and down.
## - `fall_alpha`, `fall_edge_alpha`, `fall_foot_alpha`: the sheet's cover in its middle, at its
##   side edges and at its foot (shares of the tile's own).
## - `fall_face_clear`: the least the sheet stands off the cliff's face, metres.
## - `fall_probe_reach`: how far out from the lip the cliff's face is sought, metres.
## - `fall_foot_within`: how far the sheet's foot may stand off the pool's surface, metres.
## - `fall_foot_sink`: how far the foot is drawn under the surface it found, metres (at most
##   `fall_foot_within`).
## - `fall_strand_width`, `fall_strand_gap`, `fall_strand_bow_share`, `fall_strand_alpha`: the two
##   side strands: each one's width, its gap from the sheet's edge, its bow as a share of the
##   sheet's, and its cover.
## - `fall_run_in_sink`: how far the run-in's upstream end lies under the stream's surface, metres.
## - `mist_cards`, `mist_height_share`, `mist_height_max`, `mist_width_share`, `mist_out`,
##   `mist_alpha`: the mist at the foot: how many cards, its height as a share of the drop and at
##   most, its width as a share of the fall's, how far past the foot it stands, and its cover.
## - `fall_triangles_max`: the most triangles one waterfall may lay.
##
## Example: `var fall := PlaceKitFallKnobs.read_file(PlaceKitFallKnobs.FILE, problems)`.
class_name PlaceKitFallKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_fall_knobs.json"
## The file's schema.
const SCHEMA: int = 1
## Every field, each a number above 0.
const NUMBERS: Array[String] = ["fall_bow", "fall_rows", "fall_scroll_speed", "fall_tile_metres",
		"fall_tile_metres_down", "fall_alpha", "fall_edge_alpha", "fall_foot_alpha", "fall_face_clear",
		"fall_probe_reach", "fall_foot_within", "fall_foot_sink", "fall_strand_width", "fall_strand_gap",
		"fall_strand_bow_share", "fall_strand_alpha", "fall_run_in_sink", "mist_cards", "mist_height_share",
		"mist_height_max", "mist_width_share", "mist_out", "mist_alpha", "fall_triangles_max"]
## The fields that are shares, at most 1.
const SHARES: Array[String] = ["fall_alpha", "fall_edge_alpha", "fall_foot_alpha", "fall_strand_bow_share",
		"fall_strand_alpha", "mist_height_share", "mist_alpha"]
## The fields that are whole numbers.
const WHOLE: Array[String] = ["fall_rows", "mist_cards", "fall_triangles_max"]
## The least rows and the most mist cards.
const ROWS_MIN: int = 2
const MIST_CARDS_MAX: int = 2
## How near a whole number of tiles the scroll over one clock period must come.
const WRAP_SLACK: float = 1e-6
const HEAD: String = "place_kit_fall_knobs:"

var _numbers: Dictionary[String, float] = {}


## Returns the number `field`.
func n(field: String) -> float:
	return _numbers[field]


## Returns the whole number `field`.
func whole(field: String) -> int:
	return int(_numbers[field])


## Returns the metres one repeat of the fall's tile covers, across and down the sheet.
func tile_metres() -> Vector2:
	return Vector2(n("fall_tile_metres"), n("fall_tile_metres_down"))


## Returns the mist's height for a fall of `drop` metres: `mist_height_share` of it, at most
## `mist_height_max`.
func mist_height(drop: float) -> float:
	return minf(drop * n("mist_height_share"), n("mist_height_max"))


## Reads the knobs from `path`, or returns null with a line a fault in `problems`.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitFallKnobs:
	if not FileAccess.file_exists(path):
		problems.append("%s no file at %s" % [HEAD, path])
		return null
	var top: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("%s %s is not an object" % [HEAD, path])
		return null
	return from_dict(top, problems)


## Reads the knobs from the file's object `top`, or returns null with a line a fault in `problems`.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceKitFallKnobs:
	var before: int = problems.size()
	if top.get("schema") != float(SCHEMA) and top.get("schema") != SCHEMA:
		problems.append("%s not schema %d" % [HEAD, SCHEMA])
		return null
	if typeof(top.get("knobs")) != TYPE_DICTIONARY:
		problems.append("%s no 'knobs' object" % HEAD)
		return null
	var knobs: Dictionary = top["knobs"]
	var out: PlaceKitFallKnobs = PlaceKitFallKnobs.new()
	for field: String in NUMBERS:
		var value: Variant = knobs.get(field)
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is missing or not a number" % [HEAD, field])
			continue
		if float(value) <= 0.0:
			problems.append("%s '%s' is %s; above 0" % [HEAD, field, value])
			continue
		if SHARES.has(field) and float(value) > 1.0:
			problems.append("%s '%s' is %s; a share, at most 1" % [HEAD, field, value])
		if WHOLE.has(field) and float(value) != floorf(float(value)):
			problems.append("%s '%s' is %s; a whole number" % [HEAD, field, value])
		out._numbers[field] = float(value)
	for field: Variant in knobs:
		if not NUMBERS.has(str(field)):
			problems.append("%s '%s' is not a field of the file" % [HEAD, field])
	if problems.size() > before:
		return null
	if out.whole("fall_rows") < ROWS_MIN:
		problems.append("%s 'fall_rows' is %d; %d or more" % [HEAD, out.whole("fall_rows"), ROWS_MIN])
	if out.whole("mist_cards") > MIST_CARDS_MAX:
		problems.append("%s 'mist_cards' is %d; at most %d" % [HEAD, out.whole("mist_cards"), MIST_CARDS_MAX])
	if out.n("fall_foot_sink") > out.n("fall_foot_within"):
		problems.append("%s 'fall_foot_sink' is over 'fall_foot_within'" % HEAD)
	var turns: float = out.n("fall_scroll_speed") * RenderBridge.SHADER_CLOCK_PERIOD / out.n("fall_tile_metres_down")
	if absf(turns - roundf(turns)) > WRAP_SLACK:
		problems.append("%s 'fall_scroll_speed' x %s s is %s of 'fall_tile_metres_down', not a whole number: the sheet would jump when world_time wraps"
				% [HEAD, RenderBridge.SHADER_CLOCK_PERIOD, turns])
	return out if problems.size() == before else null
