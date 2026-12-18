## The scale-giver table (place pipeline story 035 lead ruling 1; art bible Section 6), read from
## `tools/place/data/place_scale_givers.json` by `read_file`: the sizes the eye reads a place's
## scale by, which no kit piece scales. A bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "door": {"width", "height"}, "stair": {"riser", "tread"},
## "fence": {"height"}, "cart": {"length"}, "well": {"ring_width"}}`, metres, every field required,
## each a number above 0, and no other read. A bad file adds one line a fault, naming the field.
##
## Example:
## ```
## var scale := PlaceScaleGivers.read_file(PlaceScaleGivers.FILE, problems)
## var top: float = scale.fence_height
## ```
class_name PlaceScaleGivers
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_scale_givers.json"
## The file's schema.
const SCHEMA: int = 1
## Each scale-giver's fields, and the property each is read into.
const FIELDS: Dictionary[String, Dictionary] = {
	"door": {"width": &"door_width", "height": &"door_height"},
	"stair": {"riser": &"stair_riser", "tread": &"stair_tread"},
	"fence": {"height": &"fence_height"},
	"cart": {"length": &"cart_length"},
	"well": {"ring_width": &"well_ring_width"},
}

## A door's clear width and height, metres.
var door_width: float = 0.0
var door_height: float = 0.0
## A stair's riser and tread, metres.
var stair_riser: float = 0.0
var stair_tread: float = 0.0
## A fence's height over the ground, metres.
var fence_height: float = 0.0
## A cart's length, metres.
var cart_length: float = 0.0
## A well ring's width, metres.
var well_ring_width: float = 0.0


## Builds the table from the file's top object, appending one line to `problems` for each missing,
## mistyped, out-of-range or unknown field. Returns null when any line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceScaleGivers:
	var before: int = problems.size()
	var table: PlaceScaleGivers = new()
	for giver: String in FIELDS:
		var source: Variant = top.get(giver)
		if typeof(source) != TYPE_DICTIONARY:
			problems.append("place_scale_givers: no '%s' object" % giver)
			continue
		for field: String in FIELDS[giver]:
			var value: Variant = (source as Dictionary).get(field)
			if (typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT) or float(value) <= 0.0:
				problems.append("place_scale_givers: %s '%s' is missing or not a number above 0" % [giver, field])
			else:
				table.set(FIELDS[giver][field], float(value))
		for key: Variant in source:
			if not (FIELDS[giver] as Dictionary).has(str(key)):
				problems.append("place_scale_givers: %s '%s' is not a field" % [giver, key])
	for key: Variant in top:
		if str(key) != "schema" and not FIELDS.has(str(key)):
			problems.append("place_scale_givers: '%s' is not a scale-giver" % key)
	return table if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceScaleGivers:
	if not FileAccess.file_exists(path):
		problems.append("place_scale_givers: no file at %s" % path)
		return null
	var top: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_scale_givers: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_scale_givers: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top, problems)
