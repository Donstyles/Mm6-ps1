## The ashlar wall's figures for one growth state (place pipeline story 041), read from a row of
## `tools/place/data/place_kit_wall_knobs.json` by `read_file`: its courses and stones, its joints,
## and its wear (lean, bulge and broken top; story 041 lead ruling 3). A bake tool's data, never
## read at Boot. One row per growth state, so story 048 adds rows.
##
## The file is `{"schema": 1, "rows": {"<state>": {<every field below>: <number>}}}`; every field is
## required, a number at or above 0, those in `MUST_BE_ABOVE_ZERO` above it, shares at most 1, and
## each `_min` at most its `_max`. So the wall can always be laid: field stones are shorter than
## corner stones; the field and corner ranges are each wider than two joint offsets; a stone's face
## outlasts its joint and bevel; a broken top stone still stands above the core; and lean and bulge
## together stay within `out_of_true_max`. A bad row adds one line a fault, naming the field.
##
## Example: `var knobs := PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, &"kept", problems)`.
class_name PlaceKitWallKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_wall_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## Fields that must be above 0; every other may be 0.
const MUST_BE_ABOVE_ZERO: Array[StringName] = [&"course_min", &"stone_min", &"corner_min",
		&"joint_offset_min", &"joint_half", &"bevel", &"face_back", &"bed_sink", &"bulge_min",
		&"out_of_true_max", &"top_spread", &"core_step", &"pier_min"]
## Fields that are shares, at most 1.
const SHARES: Array[StringName] = [&"lean_max", &"bulge_min", &"bulge_max", &"out_of_true_max",
		&"break_share", &"break_drop_min", &"break_drop_max", &"pier_joint_spread"]
## Each pair's first field may not pass its second.
const PAIRS: Array[Array] = [[&"course_min", &"course_max"], [&"stone_min", &"stone_max"],
		[&"corner_min", &"corner_max"], [&"bulge_min", &"bulge_max"], [&"break_drop_min", &"break_drop_max"]]

## A course's height range, metres.
var course_min: float = 0.0
var course_max: float = 0.0
## A field stone's length range along the wall, metres.
var stone_min: float = 0.0
var stone_max: float = 0.0
## A corner stone's length range along the wall, metres; it runs through the wall's thickness.
var corner_min: float = 0.0
var corner_max: float = 0.0
## The least distance between a vertical joint and any in the course below, metres.
var joint_offset_min: float = 0.0
## Half the mortar joint between two stones at the core, metres.
var joint_half: float = 0.0
## How far a stone's face edge is rounded back from its joint, metres.
var bevel: float = 0.0
## How far the mortar core stands back from the stones' faces, metres.
var face_back: float = 0.0
## How far a stone's back is sunk into the core, metres.
var bed_sink: float = 0.0
## How far a stone's face stands proud of or back from the wall's face, metres.
var proud_spread: float = 0.0
## How far a field stone's face corner is moved off true, metres; under `bevel`.
var corner_jitter: float = 0.0
## How far the foot course runs below the wall's line, metres.
var foot_sink: float = 0.0
## The most the wall leans, as a share of its height.
var lean_max: float = 0.0
## The bulge's range, as a share of its height; never 0, so no wall is dead true.
var bulge_min: float = 0.0
var bulge_max: float = 0.0
## The most lean and bulge together may take the wall out of true, as a share of its height.
var out_of_true_max: float = 0.0
## How far a whole top stone's top rises or falls about the wall's height, metres.
var top_spread: float = 0.0
## The most a top stone's top tilts along the wall, degrees.
var top_tilt_max_deg: float = 0.0
## Share of top field stones broken lower, and how much of its course each loses.
var break_share: float = 0.0
var break_drop_min: float = 0.0
var break_drop_max: float = 0.0
## The mortar core's square, metres: rows and columns that follow the lean and bulge.
var core_step: float = 0.0
## The shortest run of wall, metres: a pier, or the run beside an opening (story 042). A run under
## two corner stones and a field stone is laid of dressed stones only.
var pier_min: float = 0.0
## How far a pier's joint moves from an even split, as a share of its stone's length; under 0.5.
var pier_joint_spread: float = 0.0
## How far past each side of another wall's end meeting this wall's face no vertical joint of this
## wall falls in any course, metres (a bonded T, story 026 lead ruling 11).
var abut_margin: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"course_min", &"course_max", &"stone_min", &"stone_max", &"corner_min", &"corner_max",
			&"joint_offset_min", &"joint_half", &"bevel", &"face_back", &"bed_sink", &"proud_spread",
			&"corner_jitter", &"foot_sink", &"lean_max", &"bulge_min", &"bulge_max", &"out_of_true_max",
			&"top_spread", &"top_tilt_max_deg", &"break_share", &"break_drop_min", &"break_drop_max",
			&"core_step", &"pier_min", &"pier_joint_spread", &"abut_margin"] as Array[StringName]


## How far a stone's back sits behind its face, metres: `face_back` and `bed_sink`.
func depth() -> float:
	return face_back + bed_sink


## Builds knobs from row `row_name`'s object `row`, appending one line to `problems` for each
## missing, non-number, out-of-range or unknown field, and each rule above that fails. Returns null
## when any line was added.
static func from_dict(row: Dictionary, row_name: StringName, problems: PackedStringArray) -> PlaceKitWallKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitWallKnobs = new()
	var head: String = "place_kit_wall_knobs: row '%s':" % row_name
	for field: StringName in fields():
		var value: Variant = row.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is missing or not a number" % [head, field])
			continue
		var number: float = float(value)
		if number < 0.0 or (number == 0.0 and MUST_BE_ABOVE_ZERO.has(field)) \
				or (SHARES.has(field) and number > 1.0):
			problems.append("%s '%s' is %s, out of range" % [head, field, number])
			continue
		knobs.set(field, number)
	for key: Variant in row:
		if not fields().has(StringName(str(key))):
			problems.append("%s '%s' is not a knob" % [head, key])
	if problems.size() != before:
		return null
	for pair: Array in PAIRS:
		if float(knobs.get(pair[0])) > float(knobs.get(pair[1])):
			problems.append("%s '%s' is over '%s'" % [head, pair[0], pair[1]])
	var joint: float = knobs.joint_half + knobs.bevel
	if knobs.stone_max >= knobs.corner_min:
		problems.append("%s 'stone_max' is not under 'corner_min'" % head)
	if knobs.stone_max - knobs.stone_min <= 2.0 * knobs.joint_offset_min:
		problems.append("%s 'stone_max' less 'stone_min' is not over twice 'joint_offset_min'" % head)
	if knobs.corner_max - knobs.corner_min < 2.0 * knobs.joint_offset_min:
		problems.append("%s 'corner_max' less 'corner_min' is under twice 'joint_offset_min'" % head)
	if knobs.stone_min <= 2.0 * joint or knobs.course_min <= 2.0 * joint:
		problems.append("%s 'stone_min' or 'course_min' is not over twice 'joint_half' and 'bevel'" % head)
	if knobs.corner_jitter >= knobs.bevel:
		problems.append("%s 'corner_jitter' is not under 'bevel'" % head)
	if knobs.break_drop_max >= 1.0:
		problems.append("%s 'break_drop_max' is not under 1" % head)
	var broken: float = knobs.course_min * (1.0 - knobs.break_drop_max)
	if broken <= 2.0 * joint or broken <= knobs.depth() + knobs.face_back:
		problems.append("%s 'break_drop_max' leaves a broken stone no face above the core" % head)
	if knobs.course_min - knobs.top_spread <= 2.0 * joint:
		problems.append("%s 'top_spread' leaves a top stone no face" % head)
	if knobs.pier_min <= 2.0 * joint or knobs.pier_min > knobs.corner_min:
		problems.append("%s 'pier_min' is not over twice 'joint_half' and 'bevel' and at most 'corner_min'" % head)
	if knobs.pier_joint_spread >= 0.5:
		problems.append("%s 'pier_joint_spread' is not under 0.5" % head)
	if knobs.lean_max + knobs.bulge_max > knobs.out_of_true_max:
		problems.append("%s 'lean_max' and 'bulge_max' pass 'out_of_true_max'" % head)
	return knobs if problems.size() == before else null


## Reads row `row_name` of the file at `path`, appending a line to `problems` for each fault.
## Returns null when there was any.
static func read_file(path: String, row_name: StringName, problems: PackedStringArray) -> PlaceKitWallKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_wall_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_wall_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_kit_wall_knobs: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_wall_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	var rows: Variant = (top as Dictionary).get("rows")
	if typeof(rows) != TYPE_DICTIONARY or typeof((rows as Dictionary).get(String(row_name))) != TYPE_DICTIONARY:
		problems.append("place_kit_wall_knobs: %s has no row '%s'" % [path, row_name])
		return null
	return from_dict((rows as Dictionary)[String(row_name)], row_name, problems)
