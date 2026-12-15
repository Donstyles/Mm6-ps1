## The figures of the kit's houses (place pipeline story 047), read from
## `tools/place/data/place_kit_house_knobs.json` by `read_file`: the three sizes, the house wall
## (`PlaceKitRubbleWall`), the door (a scale-giver, art bible Section 6, its size a data figure by
## lead ruling 1), the windows, the roof and its two coverings (stone slab and thatch), and the
## chimney. A bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "timber_tile": "<path>", "sizes": {"small"|"medium"|"large": {...}},
## "<group>": {...}}` with one object for each group of `GROUPS`. Every figure is a number above 0
## but the counts (`COUNTS`), which are whole numbers from 0. Rules: `course_min` under `course_max`;
## each covering's `lap` times 1.25 under its `course` and its `length_max` at least twice its
## `length_min`; in every size the door's and the window's heads with a lintel over them stand within
## `wall_height`, and each recess is deeper than `dressed_depth` and shallower than the wall's
## `thick`; `thatch_share` and the chimney's `spread` are at most 1. A bad file adds one line a fault,
## naming the group and field.
##
## Example: `var knobs := PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)`.
class_name PlaceKitHouseKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_house_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The three sizes, smallest first.
const SIZES: Array[StringName] = [&"small", &"medium", &"large"]
## The two roof coverings (art bible Section 6: "stone slab or thatch for roofs").
const COVERINGS: Array[StringName] = [&"slab", &"thatch"]
## The fields of each size.
const SIZE_FIELDS: Array[StringName] = [&"front", &"depth", &"wall_height", &"thick", &"front_windows",
		&"side_windows", &"back_windows", &"chimneys"]
## The fields that are whole counts from 0; every other field is a number above 0.
const COUNTS: Array[StringName] = [&"front_windows", &"side_windows", &"back_windows", &"chimneys"]
## The groups of figures and the fields of each.
const GROUPS: Dictionary = {
	"wall": ["course_min", "course_max", "face_step", "foot_sink", "lean_max", "bulge_max", "joint_jitter",
			"true_taper", "dressed_proud", "dressed_depth", "quoin_long", "jamb_long", "jamb_short", "jamb_rise_max",
			"lintel_height", "lintel_reach", "sill_height", "sill_proud", "sill_reach", "pier_min"],
	"door": ["width", "height", "thick", "recess", "gap", "clear"],
	"window": ["width", "sill", "head", "thick", "recess"],
	"roof": ["rafter_width", "rafter_depth", "rafter_spacing", "eave", "verge", "ridge_size", "ceiling_thick",
			"floor_lift", "thatch_share"],
	"slab": ["pitch_deg", "thick", "course", "lap", "length_min", "length_max"],
	"thatch": ["pitch_deg", "thick", "course", "lap", "length_min", "length_max"],
	"chimney": ["width", "depth", "above", "cap_reach", "cap_height", "spread"],
}

## The colour map of rafters, door leaves, shutters and (until a thatch tile exists) thatch.
var timber_tile: String = ""
var _sizes: Dictionary[StringName, Dictionary] = {}
var _groups: Dictionary[StringName, Dictionary] = {}


## Returns true when `size` is one of the file's sizes.
func has_size(size: StringName) -> bool:
	return _sizes.has(size)


## Returns the figures of size `size` (`SIZE_FIELDS`), or an empty dictionary.
func size_row(size: StringName) -> Dictionary:
	return _sizes.get(size, {})


## Returns figure `field` of group `group` (a key of `GROUPS`), or 0 when there is none.
func figure(group: StringName, field: StringName) -> float:
	var row: Dictionary = _groups.get(group, {})
	return float(row.get(field, 0.0))


## Builds knobs from the file's top object `top`, appending one line to `problems` for each
## missing, mistyped, out-of-range or unknown field, and each rule above that fails. Returns null
## when any line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceKitHouseKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitHouseKnobs = new()
	var head: String = "place_kit_house_knobs:"
	var tile: Variant = top.get("timber_tile")
	if typeof(tile) != TYPE_STRING or str(tile).is_empty():
		problems.append("%s 'timber_tile' is missing or not a path" % head)
	else:
		knobs.timber_tile = str(tile)
	var sizes: Variant = top.get("sizes")
	if typeof(sizes) != TYPE_DICTIONARY:
		problems.append("%s 'sizes' is missing" % head)
	else:
		for size: StringName in SIZES:
			var row: Variant = (sizes as Dictionary).get(String(size))
			if typeof(row) != TYPE_DICTIONARY:
				problems.append("%s size '%s' is missing" % [head, size])
				continue
			knobs._sizes[size] = _numbers(row as Dictionary, SIZE_FIELDS, "'%s'" % size, problems)
		for key: Variant in sizes:
			if not SIZES.has(StringName(str(key))):
				problems.append("%s '%s' is not a size" % [head, key])
	for group: Variant in GROUPS:
		var row: Variant = top.get(group)
		if typeof(row) != TYPE_DICTIONARY:
			problems.append("%s group '%s' is missing" % [head, group])
			continue
		var fields: Array[StringName] = []
		for field: Variant in GROUPS[group]:
			fields.append(StringName(str(field)))
		knobs._groups[StringName(str(group))] = _numbers(row as Dictionary, fields, "'%s'" % group, problems)
	var known: Array = ["schema", "timber_tile", "sizes"] + GROUPS.keys()
	for key: Variant in top:
		if not known.has(str(key)):
			problems.append("%s '%s' is not a group" % [head, key])
	if problems.size() != before:
		return null
	if knobs.figure(&"wall", &"course_min") >= knobs.figure(&"wall", &"course_max"):
		problems.append("%s 'wall' 'course_min' is not under 'course_max'" % head)
	for covering: StringName in COVERINGS:
		if knobs.figure(covering, &"lap") * 1.25 >= knobs.figure(covering, &"course"):
			problems.append("%s '%s' 'lap' times 1.25 is not under 'course'" % [head, covering])
		if knobs.figure(covering, &"length_max") < 2.0 * knobs.figure(covering, &"length_min"):
			problems.append("%s '%s' 'length_max' is under twice 'length_min'" % [head, covering])
	var lintel: float = knobs.figure(&"wall", &"lintel_height")
	var dressed: float = knobs.figure(&"wall", &"dressed_depth")
	for size: StringName in SIZES:
		var row: Dictionary = knobs.size_row(size)
		for group: StringName in [&"door", &"window"]:
			var top_of: float = knobs.figure(group, &"height" if group == &"door" else &"head")
			if top_of + lintel > float(row["wall_height"]):
				problems.append("%s '%s': the %s's head and its lintel stand over 'wall_height'" % [head, size, group])
			var recess: float = knobs.figure(group, &"recess")
			if recess <= dressed or recess >= float(row["thick"]):
				problems.append("%s '%s': the %s's 'recess' is not between 'dressed_depth' and 'thick'" % [head, size, group])
	if knobs.figure(&"roof", &"thatch_share") > 1.0:
		problems.append("%s 'roof' 'thatch_share' is over 1" % head)
	if knobs.figure(&"chimney", &"spread") > 1.0:
		problems.append("%s 'chimney' 'spread' is over 1" % head)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitHouseKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_house_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_house_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_kit_house_knobs: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_house_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top as Dictionary, problems)


# Reads `fields` of `row` as numbers, appending a line for each missing, mistyped or out-of-range
# field and each unknown key, `where` naming the row. Returns what it read.
static func _numbers(row: Dictionary, fields: Array[StringName], where: String,
		problems: PackedStringArray) -> Dictionary:
	var head: String = "place_kit_house_knobs:"
	var out: Dictionary = {}
	for field: StringName in fields:
		var value: Variant = row.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s %s '%s' is missing or not a number" % [head, where, field])
			continue
		var number: float = float(value)
		if COUNTS.has(field):
			if number < 0.0 or number != floorf(number):
				problems.append("%s %s '%s' is %s; a whole number from 0" % [head, where, field, value])
				continue
		elif number <= 0.0:
			problems.append("%s %s '%s' is %s, out of range" % [head, where, field, value])
			continue
		out[field] = number
	for key: Variant in row:
		if not fields.has(StringName(str(key))):
			problems.append("%s %s '%s' is not a field" % [head, where, key])
	return out
