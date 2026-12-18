## The scale-giver table (place pipeline story 035 lead ruling 1; art bible Section 6), read from
## `tools/place/data/place_scale_givers.json` by `read_file`: the sizes the eye reads a place's
## scale by, which no kit piece scales. A bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "door": {"width", "height"}, "stair": {"riser", "tread"},
## "fence": {"height"}, "cart": {"length", "bed_width", "wheel_width"}, "well": {"ring_width",
## "ring_height"}, "crate": {"edge"}, "shrine": {"niche_width", "niche_height"}, "notes": {...}}`,
## metres, every field required, each a number above 0, and no other read. `notes` (story 036 lead
## ruling 2) may be left out: a sentence for each scale-giver whose figure differs on purpose from
## another kit's. A bad file adds one line a fault, naming the field.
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
	"cart": {"length": &"cart_length", "bed_width": &"cart_bed_width", "wheel_width": &"cart_wheel_width"},
	"well": {"ring_width": &"well_ring_width", "ring_height": &"well_ring_height"},
	"crate": {"edge": &"crate_edge"},
	"shrine": {"niche_width": &"shrine_niche_width", "niche_height": &"shrine_niche_height"},
}
## The object of notes: each a scale-giver's name and a sentence on a deliberate difference from
## the table elsewhere in the kit (story 036 lead ruling 2).
const NOTES: String = "notes"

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
## A cart's bed's width and its wheel's width across, metres.
var cart_bed_width: float = 0.0
var cart_wheel_width: float = 0.0
## A well ring's width across and its height over the ground, metres.
var well_ring_width: float = 0.0
var well_ring_height: float = 0.0
## A crate's edge, metres.
var crate_edge: float = 0.0
## A shrine niche's opening, metres: its width and its height to the arch's crown.
var shrine_niche_width: float = 0.0
var shrine_niche_height: float = 0.0
## The notes, by scale-giver: the deliberate differences the lead recorded.
var notes: Dictionary[String, String] = {}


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
	var noted: Variant = top.get(NOTES, {})
	if typeof(noted) != TYPE_DICTIONARY:
		problems.append("place_scale_givers: '%s' is not an object" % NOTES)
	else:
		for key: Variant in noted:
			if not FIELDS.has(str(key)) or typeof(noted[key]) != TYPE_STRING or str(noted[key]).is_empty():
				problems.append("place_scale_givers: note '%s' is not a sentence on a scale-giver" % key)
			else:
				table.notes[str(key)] = str(noted[key])
	for key: Variant in top:
		if str(key) != "schema" and str(key) != NOTES and not FIELDS.has(str(key)):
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
