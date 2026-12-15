## The figures of the kit's fortifications (place pipeline story 044), read from
## `tools/place/data/place_kit_tower_knobs.json` by `read_file`: the rampart (`PlaceKitRampart`: its
## walkway, parapet and crenellations), the tower and the keep (`PlaceKitTower`, `PlaceKitKeep`: wall
## thickness, floors, the head lip of lead ruling 7, stairs, the arrival strip each stair heads
## onto, the stand-off between a stair and the wall it runs beside, and loopholes) and the top profiles with
## the silhouette measure (`PlaceKitSilhouette`, lead ruling 3). The rubble of every wall is the house
## wall's (`PlaceKitHouseKnobs`' `wall` group); the door is the house door, a scale-giver never
## scaled. A bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "<group>": {...}}` with one object for each group of `GROUPS`. Every
## figure is a number above 0 but the counts (`COUNTS`), which are whole numbers from 0. Rules:
## `walk_width_min` at most `walk_width`; `crenel_fit` under 1; in the tower and the keep,
## `floors_max` from 1 to `PlaceRoomLayers.LAYER_COUNT` (a keep's floors each take a light layer,
## story 009), `floor_thick` and `head_lip` under `floor_height`, and `loophole_sill` under
## `loophole_head` under `floor_height`; `break_share_min` under `break_share_max`, at most 1;
## `step_share` under 1. A bad file adds one line a fault, naming the group and field.
##
## Example: `var knobs := PlaceKitTowerKnobs.read_file(PlaceKitTowerKnobs.FILE, problems)`.
class_name PlaceKitTowerKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_tower_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The fields that are whole counts from 0; every other field is a number above 0.
const COUNTS: Array[StringName] = [&"floors_max", &"loopholes_per_side"]
## The two storeyed pieces, whose groups share their fields.
const STOREYED: Array[StringName] = [&"tower", &"keep"]
## The groups of figures and the fields of each.
const GROUPS: Dictionary = {
	"rampart": ["walk_width", "walk_width_min", "parapet_height", "parapet_thick", "merlon_width", "crenel_width",
			"merlon_height", "crenel_fit"],
	"tower": ["wall_thick", "floor_height", "floor_thick", "head_lip", "floors_max", "stair_width", "loophole_width",
			"loophole_sill", "loophole_head", "loopholes_per_side", "arrival_depth", "stair_stand_off"],
	"keep": ["wall_thick", "floor_height", "floor_thick", "head_lip", "floors_max", "stair_width", "loophole_width",
			"loophole_sill", "loophole_head", "loopholes_per_side", "arrival_depth", "stair_stand_off"],
	"profile": ["lean_rise", "break_share_min", "break_share_max", "break_depth", "stub_jag", "step_rise",
			"step_share", "silhouette_step", "silhouette_differ_min"],
}

var _groups: Dictionary[StringName, Dictionary] = {}


## Returns figure `field` of group `group` (a key of `GROUPS`), or 0 when there is none.
func figure(group: StringName, field: StringName) -> float:
	var row: Dictionary = _groups.get(group, {})
	return float(row.get(field, 0.0))


## Builds knobs from the file's top object `top`, appending one line to `problems` for each
## missing, mistyped, out-of-range or unknown field, and each rule above that fails. Returns null
## when any line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceKitTowerKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitTowerKnobs = new()
	var head: String = "place_kit_tower_knobs:"
	for group: Variant in GROUPS:
		var row: Variant = top.get(group)
		if typeof(row) != TYPE_DICTIONARY:
			problems.append("%s group '%s' is missing" % [head, group])
			continue
		var fields: Array[StringName] = []
		for field: Variant in GROUPS[group]:
			fields.append(StringName(str(field)))
		knobs._groups[StringName(str(group))] = _numbers(row as Dictionary, fields, "'%s'" % group, problems)
	var known: Array = ["schema"] + GROUPS.keys()
	for key: Variant in top:
		if not known.has(str(key)):
			problems.append("%s '%s' is not a group" % [head, key])
	if problems.size() != before:
		return null
	if knobs.figure(&"rampart", &"walk_width_min") > knobs.figure(&"rampart", &"walk_width"):
		problems.append("%s 'rampart' 'walk_width_min' is over 'walk_width'" % head)
	if knobs.figure(&"rampart", &"crenel_fit") >= 1.0:
		problems.append("%s 'rampart' 'crenel_fit' is not under 1" % head)
	for group: StringName in STOREYED:
		var floors: float = knobs.figure(group, &"floors_max")
		if floors < 1.0 or floors > PlaceRoomLayers.LAYER_COUNT:
			problems.append("%s '%s' 'floors_max' is %s, not from 1 to %d" % [head, group, floors,
					PlaceRoomLayers.LAYER_COUNT])
		var height: float = knobs.figure(group, &"floor_height")
		for field: StringName in [&"floor_thick", &"head_lip", &"loophole_head"]:
			if knobs.figure(group, field) >= height:
				problems.append("%s '%s' '%s' is not under 'floor_height'" % [head, group, field])
		if knobs.figure(group, &"loophole_sill") >= knobs.figure(group, &"loophole_head"):
			problems.append("%s '%s' 'loophole_sill' is not under 'loophole_head'" % [head, group])
	if knobs.figure(&"profile", &"break_share_min") >= knobs.figure(&"profile", &"break_share_max"):
		problems.append("%s 'profile' 'break_share_min' is not under 'break_share_max'" % head)
	if knobs.figure(&"profile", &"break_share_max") > 1.0:
		problems.append("%s 'profile' 'break_share_max' is over 1" % head)
	if knobs.figure(&"profile", &"step_share") >= 1.0:
		problems.append("%s 'profile' 'step_share' is not under 1" % head)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitTowerKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_tower_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_tower_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_kit_tower_knobs: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_tower_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top as Dictionary, problems)


# Reads `fields` of `row` as numbers, appending a line for each missing, mistyped or out-of-range
# field and each unknown key, `where` naming the row. Returns what it read.
static func _numbers(row: Dictionary, fields: Array[StringName], where: String,
		problems: PackedStringArray) -> Dictionary:
	var head: String = "place_kit_tower_knobs:"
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
