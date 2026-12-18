## The figures of the kit's ground cover (place pipeline story 034 lead ruling 5), read from
## `tools/place/data/place_kit_cover_knobs.json` by `read_file`: bushes, grass clumps, reed beds,
## flowers and lily pads. A bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "lines": {...}, "<kind>": {...}}`. `lines` holds the placement lines:
## `grass_slope_max` (degrees, under 90), `reed_depth_max` and `pad_depth_min` (metres of water),
## `pad_lift` (how far a pad lies over the surface, metres) and `pad_level_within` (the most it may;
## the lift is at most it). Each kind of `KINDS` is one `Row`: its texture paths (`PATHS`) and its
## numbers (`NUMBERS`), every field required and no other read. A path is a non-empty string; a
## number is above 0; `tile_cover` (the share of a card tile that is opaque) and the other shares
## are at most 1; each `*_min` is at most its `*_max`; a pad has 3 sides or more. Each card kind also
## carries `overdraw_layers` (lead ruling 13): `"item"` when an item's cards together are one layer
## to the overdraw estimate, `"card"` when each card is one; `"item"` is only for low cover, a kind
## whose `height_max` is at most the line `low_cover_height_max`. A bad file adds one line a fault,
## naming the field.
##
## Example: `var cover := PlaceKitCoverKnobs.read_file(PlaceKitCoverKnobs.FILE, problems)`.
class_name PlaceKitCoverKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_cover_knobs.json"
## The file's schema.
const SCHEMA: int = 1
## The kinds, each an object of the file.
const GRASS: StringName = &"grass_clump"
const FLOWERS: StringName = &"flowers"
const REEDS: StringName = &"reed_bed"
const BUSH: StringName = &"bush"
const PADS: StringName = &"lily_pads"
const KINDS: Array[StringName] = [GRASS, FLOWERS, REEDS, BUSH, PADS]
## The placement lines, each a number above 0.
const LINES: Array[String] = ["grass_slope_max", "reed_depth_max", "pad_depth_min", "pad_lift", "pad_level_within",
		"low_cover_height_max"]
## What every card kind carries.
const CARD_NUMBERS: Array[String] = ["tile_cover", "density_max", "cards_min", "cards_max", "height_min", "height_max",
		"width_per_height", "sink"]
## Each kind's texture fields and number fields.
const PATHS: Dictionary[StringName, Array] = {
	GRASS: ["tile"], FLOWERS: ["tile"], REEDS: ["tile"], BUSH: ["tile", "mound_tile"], PADS: ["tile"],
}
const NUMBERS: Dictionary[StringName, Array] = {
	GRASS: CARD_NUMBERS, FLOWERS: CARD_NUMBERS, REEDS: CARD_NUMBERS,
	BUSH: ["tile_cover", "density_max", "cards_min", "cards_max", "height_min", "height_max", "width_per_height", "sink",
			"mound_sides", "mound_share", "shoulder_height", "shoulder_width", "card_width", "card_from"],
	PADS: ["density_max", "sides_min", "sides_max", "radius_min", "radius_max"],
}
## The field that says what a card kind's item is to the overdraw estimate, and what it may say:
## one layer an item, or one a card.
const LAYERS_FIELD: String = "overdraw_layers"
const LAYERS_ITEM: StringName = &"item"
const LAYERS_CARD: StringName = &"card"
## The numbers that are shares, at most 1.
const SHARES: Array[String] = ["tile_cover", "mound_share", "shoulder_height", "shoulder_width", "card_from"]
## The numbers that are whole.
const WHOLE: Array[String] = ["cards_min", "cards_max", "mound_sides", "sides_min", "sides_max"]
## The pairs that rise: a least and a most.
const RANGES: Array[String] = ["cards", "height", "sides", "radius"]


## One kind's figures.
class Row:
	extends RefCounted
	## Its texture paths and its numbers, by field.
	var paths: Dictionary[StringName, String] = {}
	var numbers: Dictionary[StringName, float] = {}
	## `LAYERS_ITEM` or `LAYERS_CARD` for a card kind; empty for a kind with no card.
	var layers: StringName = &""

	## Returns the number `field`.
	func n(field: StringName) -> float:
		return numbers[field]

	## Returns the whole number `field`.
	func whole(field: StringName) -> int:
		return int(numbers[field])

	## Returns the texture path `field`.
	func path(field: StringName) -> String:
		return paths[field]


## The kinds' rows by name.
var rows: Dictionary[StringName, Row] = {}
## The steepest face grass, flowers and bushes stand on, degrees.
var grass_slope_max: float = 0.0
## The deepest water reeds stand in, metres.
var reed_depth_max: float = 0.0
## The least depth of water a pad lies over, metres.
var pad_depth_min: float = 0.0
## How far over the surface a pad lies, metres, and the most it may.
var pad_lift: float = 0.0
var pad_level_within: float = 0.0
## The tallest a kind may stand and still be low cover, one overdraw layer an item, metres.
var low_cover_height_max: float = 0.0


## Builds knobs from the file's top object, appending one line to `problems` for each missing,
## mistyped, out-of-range or unknown field and each rule above that fails. Returns null when any
## line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceKitCoverKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitCoverKnobs = new()
	var lines: Variant = top.get("lines")
	if typeof(lines) != TYPE_DICTIONARY:
		problems.append("place_kit_cover_knobs: no 'lines' object")
		lines = {}
	for field: String in LINES:
		var value: Variant = (lines as Dictionary).get(field)
		if (typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT) or float(value) <= 0.0:
			problems.append("place_kit_cover_knobs: lines '%s' is missing or not a number above 0" % field)
		else:
			knobs.set(field, float(value))
	for key: Variant in lines:
		if not LINES.has(str(key)):
			problems.append("place_kit_cover_knobs: lines '%s' is not a knob" % key)
	for kind: StringName in KINDS:
		var head: String = "place_kit_cover_knobs: %s" % kind
		var source: Variant = top.get(String(kind))
		if typeof(source) != TYPE_DICTIONARY:
			problems.append("place_kit_cover_knobs: no '%s' object" % kind)
			continue
		var row: Row = Row.new()
		for field: String in PATHS[kind]:
			var value: Variant = (source as Dictionary).get(field)
			if typeof(value) != TYPE_STRING or str(value).is_empty():
				problems.append("%s '%s' is missing or not a path" % [head, field])
			else:
				row.paths[StringName(field)] = str(value)
		for field: String in NUMBERS[kind]:
			var value: Variant = (source as Dictionary).get(field)
			if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
				problems.append("%s '%s' is missing or not a number" % [head, field])
			elif float(value) <= 0.0:
				problems.append("%s '%s' is %s, out of range" % [head, field, value])
			elif SHARES.has(field) and float(value) > 1.0:
				problems.append("%s '%s' is %s; a share, at most 1" % [head, field, value])
			elif WHOLE.has(field) and float(value) != floorf(float(value)):
				problems.append("%s '%s' is %s; a whole number" % [head, field, value])
			else:
				row.numbers[StringName(field)] = float(value)
		var carded: bool = NUMBERS[kind].has("cards_max")
		if carded:
			var said: Variant = (source as Dictionary).get(LAYERS_FIELD)
			if typeof(said) != TYPE_STRING or (str(said) != String(LAYERS_ITEM) and str(said) != String(LAYERS_CARD)):
				problems.append("%s '%s' is missing or not \"%s\" or \"%s\"" % [head, LAYERS_FIELD, LAYERS_ITEM, LAYERS_CARD])
			else:
				row.layers = StringName(str(said))
		for key: Variant in source:
			if carded and str(key) == LAYERS_FIELD:
				continue
			if not PATHS[kind].has(str(key)) and not NUMBERS[kind].has(str(key)):
				problems.append("%s '%s' is not a knob" % [head, key])
		knobs.rows[kind] = row
	for key: Variant in top:
		if str(key) != "schema" and str(key) != "lines" and not KINDS.has(StringName(str(key))):
			problems.append("place_kit_cover_knobs: '%s' is not a kind" % key)
	if problems.size() != before:
		return null
	knobs._rules(problems)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitCoverKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_cover_knobs: no file at %s" % path)
		return null
	var top: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_kit_cover_knobs: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_cover_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top, problems)


# The rules between fields, a line each to `problems`.
func _rules(problems: PackedStringArray) -> void:
	var head: String = "place_kit_cover_knobs:"
	if grass_slope_max >= 90.0:
		problems.append("%s lines 'grass_slope_max' is %s; under 90 degrees" % [head, grass_slope_max])
	if pad_lift > pad_level_within:
		problems.append("%s lines 'pad_lift' is %s, over 'pad_level_within' of %s" % [head, pad_lift, pad_level_within])
	for kind: StringName in KINDS:
		var row: Row = rows[kind]
		for pair: String in RANGES:
			var least: StringName = StringName(pair + "_min")
			var most: StringName = StringName(pair + "_max")
			if row.numbers.has(least) and row.n(least) > row.n(most):
				problems.append("%s %s '%s' is over '%s'" % [head, kind, least, most])
		if row.layers == LAYERS_ITEM and row.n(&"height_max") > low_cover_height_max:
			problems.append("%s %s '%s' is \"%s\", yet its 'height_max' of %s is over 'low_cover_height_max' of %s"
					% [head, kind, LAYERS_FIELD, LAYERS_ITEM, row.n(&"height_max"), low_cover_height_max])
	if rows[BUSH].n(&"mound_sides") < 3.0 or rows[PADS].n(&"sides_min") < 3.0:
		problems.append("%s bush 'mound_sides' and lily_pads 'sides_min' are 3 or more" % head)
