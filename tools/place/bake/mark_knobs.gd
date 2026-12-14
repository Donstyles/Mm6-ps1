## The figures for marks, the placement checks and the map (place pipeline story 015), read from
## `tools/place/data/place_mark_knobs.json` by `read_file`. Bake figures, never read at Boot
## (place pipeline ruling 15).
##
## The file is `{"schema": 1, "knobs": {<every number field below>}, "creature_kinds": [<word>, ...]}`;
## every field is required. `map_pixels_max` is a whole number of at least 64; every other figure
## is above 0, but `fall_out_margin`, which may be 0.
##
## `creature_kinds` stands in for the creature roster's data, which has no file yet: the kinds a
## placement of which counts against `creatures_awake_max` (ADR-0001 Decision 7).
##
## Example: `var knobs := PlaceMarkKnobs.read_file(PlaceMarkKnobs.FILE, problems)`.
class_name PlaceMarkKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_mark_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The smallest `map_pixels_max` allowed.
const MAP_PIXELS_LEAST: int = 64

## How far above a mark its snapping ray starts, in metres (ADR-0001 Decision 3: 0.25).
var snap_lift: float = 0.0
## How far below a mark its snapping ray reaches, in metres (Decision 3: 3).
var snap_reach: float = 0.0
## A mark moved farther than this by snapping is reported, in metres (Decision 3: 0.25).
var snap_report: float = 0.0
## `fall_out_height` is the lowest collision vertex less this, in metres (Key Interfaces: 5).
var fall_out_margin: float = 0.0
## The map's pixels a metre, lowered when the place would be wider than `map_pixels_max`.
var map_pixels_per_metre: float = 0.0
## The most pixels on the map's longer side, margins left out.
var map_pixels_max: int = 0
## The side of one lettered square of the map, in metres.
var map_square: float = 0.0
## The kinds whose placements are creatures.
var creature_kinds: Array[StringName] = []


## Returns the number fields, in file order.
static func fields() -> Array[StringName]:
	return [&"snap_lift", &"snap_reach", &"snap_report", &"fall_out_margin", &"map_pixels_per_metre",
			&"map_pixels_max", &"map_square"] as Array[StringName]


## Builds knobs from the file's top object, appending one line to `problems` for each missing,
## non-number, out-of-range or unknown field. Returns null when any line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceMarkKnobs:
	var before: int = problems.size()
	var knobs: PlaceMarkKnobs = PlaceMarkKnobs.new()
	var row: Variant = top.get("knobs")
	if not row is Dictionary:
		problems.append("place_mark_knobs: no 'knobs' object")
		return null
	for field: StringName in fields():
		var value: Variant = (row as Dictionary).get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_mark_knobs: '%s' is missing or not a number" % field)
			continue
		var number: float = float(value)
		if field == &"map_pixels_max":
			if number < MAP_PIXELS_LEAST or number != floorf(number):
				problems.append("place_mark_knobs: 'map_pixels_max' is %s, not a whole number of at least %d" % [value, MAP_PIXELS_LEAST])
				continue
			knobs.map_pixels_max = int(number)
			continue
		if number < 0.0 or (number == 0.0 and field != &"fall_out_margin"):
			problems.append("place_mark_knobs: '%s' is %s, not above 0" % [field, value])
			continue
		knobs.set(field, number)
	for key: Variant in (row as Dictionary):
		if not fields().has(StringName(str(key))):
			problems.append("place_mark_knobs: '%s' is not a knob" % key)
	var kinds: Variant = top.get("creature_kinds")
	if not kinds is Array:
		problems.append("place_mark_knobs: no 'creature_kinds' list")
	else:
		for kind: Variant in kinds:
			if typeof(kind) != TYPE_STRING:
				problems.append("place_mark_knobs: a creature kind is not a word: %s" % [kind])
				continue
			knobs.creature_kinds.append(StringName(kind))
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when
## there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceMarkKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_mark_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_mark_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	if not json.data is Dictionary:
		problems.append("place_mark_knobs: %s is not an object" % path)
		return null
	var top: Dictionary = json.data
	if top.get("schema") != float(SCHEMA) and top.get("schema") != SCHEMA:
		problems.append("place_mark_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top, problems)
