## The place builder's figures (place pipeline stories 002 and 003), read from
## `tools/place/data/place_builder_knobs.json` by `read_file`. The bake reads the file; tests hand
## a builder their own knobs. The file is a bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "knobs": {<every field below>: <number>}}`; every field is required
## and must be a number above 0 (`block_knock`, `lump_rough` and `tube_rough` may be 0).
##
## Example: `var knobs := PlaceBuilderKnobs.read_file(PlaceBuilderKnobs.FILE, problems)`.
class_name PlaceBuilderKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_builder_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## Fields that may be 0; every other field must be above 0.
const MAY_BE_ZERO: Array[StringName] = [&"block_knock", &"lump_rough", &"tube_rough"]

## Spacing of rows and columns on walls, boxes and floors, in metres, so the bake has light samples.
var row_step: float = 0.0
## How far `warp` moves a point at most, in metres, at a warp of 1: the unsteady hand.
var warp_reach: float = 0.0
## The frequency of the warp's noise, per metre.
var warp_frequency: float = 0.0
## The frequency of `grain`'s noise, per metre.
var grain_frequency: float = 0.0
## The least height spread of a wall's top, in metres, so no top is dead level (art bible).
var wall_top_wobble: float = 0.0
## How far a wall's foot starts below its line, in metres.
var wall_foot_sink: float = 0.0
## How far a block's corners are knocked off true, as a share of its half-size.
var block_knock: float = 0.0
## How far a lump's surface is pushed out of round, as a share of its radius.
var lump_rough: float = 0.0
## How far a tube's rings are pushed out of round, as a share of its radius.
var tube_rough: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"row_step", &"warp_reach", &"warp_frequency", &"grain_frequency", &"wall_top_wobble",
			&"wall_foot_sink", &"block_knock", &"lump_rough", &"tube_rough"] as Array[StringName]


## Builds knobs from the file's `knobs` object, appending one line to `problems` for each missing,
## non-number, out-of-range or unknown field. Returns null when any line was added.
static func from_dict(row: Dictionary, problems: PackedStringArray) -> PlaceBuilderKnobs:
	var before: int = problems.size()
	var knobs: PlaceBuilderKnobs = PlaceBuilderKnobs.new()
	for field: StringName in fields():
		if not row.has(String(field)):
			problems.append("place_builder_knobs: '%s' is missing" % field)
			continue
		var value: Variant = row[String(field)]
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_builder_knobs: '%s' is not a number" % field)
			continue
		var number: float = float(value)
		if number < 0.0 or (number == 0.0 and not MAY_BE_ZERO.has(field)):
			problems.append("place_builder_knobs: '%s' is %s, out of range" % [field, number])
			continue
		knobs.set(field, number)
	for key: Variant in row:
		if not fields().has(StringName(str(key))):
			problems.append("place_builder_knobs: '%s' is not a knob" % key)
	return knobs if problems.size() == before else null


## Reads the file at `path` (`{"schema": 1, "knobs": {...}}`), appending a line to `problems` for
## each fault. Returns null when there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceBuilderKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_builder_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_builder_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("knobs")) != TYPE_DICTIONARY:
		problems.append("place_builder_knobs: %s has no 'knobs' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_builder_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["knobs"], problems)
