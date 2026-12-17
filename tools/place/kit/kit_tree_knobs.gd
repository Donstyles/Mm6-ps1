## The figures of the kit's trees (place pipeline story 032 lead ruling 2): the broadleaf and the
## birch, at three sizes, read from `tools/place/data/place_kit_tree_knobs.json` by `read_file`. A
## bake tool's data, never read at Boot. Story 033's trees add their kinds to the same file.
##
## The file is `{"schema": 1, "tree": {...}, "sizes": {"small": {...}, "medium": {...}, "large":
## {...}}, "kinds": {"broadleaf": {...}, "birch": {...}}}`. `tree` holds what every tree shares,
## `sizes` what follows from a tree's height, and `kinds` the table that tells a birch from a
## broadleaf: its trunk's tile and colour, its slenderness, where its crown starts, how its branches
## rise and droop, how its leaf cards lean, and whether its trunk carries dark marks.
##
## Every field is required and no other is read. The tiles are texture paths, `trunk_colour` is
## `[r, g, b]` with each from 0 to 1, and every other field is a number above 0 (`branch_lift` and
## `marks_share` may be 0). The rules that keep a tree buildable and inside the story's criteria:
## sides are whole numbers from 3 and counts whole numbers from 1; `root_start_min` to
## `root_start_max` lies inside 0.8 to 1.2 m; `root_buried_share` is from 0.5 to 1 (a root ends at
## least half buried); `card_jitter` is under `card_reach`, which is at most 1 m (no card floats);
## shares that taper are at most 1; the sizes' heights rise without overlap; a size's branches rise
## between `angle_min` and `angle_max` and, with a kind's `branch_lift`, stay at or under
## `angle_most`; and the birch's `trunk_colour` is paler than the broadleaf's by `paler_by` or more
## (`luminance`). A bad file adds one line a fault, naming the field.
##
## Example: `var knobs := PlaceKitTreeKnobs.read_file(PlaceKitTreeKnobs.FILE, problems)`.
class_name PlaceKitTreeKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_tree_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The sizes, smallest first, and the kinds the file must carry.
const SIZES: Array[StringName] = [&"small", &"medium", &"large"]
const KINDS: Array[StringName] = [&"broadleaf", &"birch"]
## The kind that must be paler, and the kind it is paler than.
const PALE_KIND: StringName = &"birch"
const DARK_KIND: StringName = &"broadleaf"
## The story's own bounds (criteria 2 and 3), which the file's figures must lie inside: a root's
## start height in metres, the least share of a root's end that is buried, and the farthest a card
## may stand from its branch, metres.
const ROOT_START_LOW: float = 0.8
const ROOT_START_HIGH: float = 1.2
const BURIED_LEAST: float = 0.5
const CARD_REACH_MOST: float = 1.0
## The shared fields, in file order; the first two are texture paths.
const TREE_FIELDS: Array[StringName] = [&"leaf_tile", &"mark_tile", &"trunk_sides", &"root_sides", &"sink",
		&"trunk_flare", &"trunk_rise", &"trunk_wander", &"lean_turn", &"turn_jitter", &"solid_radius_min", &"root_start_min", &"root_start_max", &"root_slope_max",
		&"root_buried_share", &"root_clear", &"nose_share", &"root_knee", &"root_reach", &"root_reach_vary", &"root_radius_share",
		&"root_knee_share", &"root_tip_share", &"branch_radius_share", &"branch_mid_share", &"branch_tip_share",
		&"crown_top", &"crown_narrow", &"reach_vary", &"angle_most", &"card_reach", &"card_jitter",
		&"cards_per_cluster", &"cross_jitter", &"card_vary", &"mark_from", &"mark_proud", &"mark_width_share",
		&"mark_height", &"paler_by"]
const TREE_PATHS: Array[StringName] = [&"leaf_tile", &"mark_tile"]
## A size's fields and a kind's, in file order.
const SIZE_FIELDS: Array[StringName] = [&"height_min", &"height_max", &"trunk_rings", &"branches",
		&"branch_sides", &"angle_min", &"angle_max", &"roots", &"card_width", &"card_height", &"marks"]
const KIND_FIELDS: Array[StringName] = [&"trunk_tile", &"trunk_colour", &"radius_per_height", &"taper_tip",
		&"crown_start", &"branch_lift", &"branch_arch", &"tip_droop", &"card_scale", &"card_tilt_min",
		&"card_tilt_max", &"marks_share"]
## The kind fields that may be 0.
const KIND_ZERO_OK: Array[StringName] = [&"branch_lift", &"marks_share"]


## What follows from a tree's size.
class Size:
	extends RefCounted
	## The heights the size covers, metres.
	var height_min: float = 0.0
	var height_max: float = 0.0
	## The trunk's ring spans above the ground, the branches, and a branch's sides round.
	var trunk_rings: float = 0.0
	var branches: float = 0.0
	var branch_sides: float = 0.0
	## A branch's rise over level at the crown's foot and at its top, degrees.
	var angle_min: float = 0.0
	var angle_max: float = 0.0
	## The roots, a leaf card's width and height in metres, and a marked trunk's marks.
	var roots: float = 0.0
	var card_width: float = 0.0
	var card_height: float = 0.0
	var marks: float = 0.0


## What tells one kind of tree from another: the table.
class Kind:
	extends RefCounted
	## The trunk's colour map (a stand-in until the art pass) and the colour that tile is to carry.
	var trunk_tile: String = ""
	var trunk_colour: Color = Color.BLACK
	## The trunk's radius at the ground a metre of height, and its top's share of that radius.
	var radius_per_height: float = 0.0
	var taper_tip: float = 0.0
	## Where the crown starts, as a share of the height.
	var crown_start: float = 0.0
	## Degrees added to every branch's rise; how far a branch bows up at its middle and falls at
	## its tip, as shares of its length.
	var branch_lift: float = 0.0
	var branch_arch: float = 0.0
	var tip_droop: float = 0.0
	## A leaf card's size beside the size's own, and how far it leans from upright, degrees.
	var card_scale: float = 0.0
	var card_tilt_min: float = 0.0
	var card_tilt_max: float = 0.0
	## The share of the size's `marks` the trunk carries: 0 for none.
	var marks_share: float = 0.0


## The leaf cards' texture and the trunk marks' (stand-ins until the art pass).
var leaf_tile: String = ""
var mark_tile: String = ""
## The trunk's sides round and a root's.
var trunk_sides: float = 0.0
var root_sides: float = 0.0
## How far under its base the trunk starts, metres, so no gap shows on a slope; the trunk's radius
## there beside its radius at the ground; the power its rings' heights rise by; and how far its top
## wanders off plumb, in ground radii.
var sink: float = 0.0
var trunk_flare: float = 0.0
var trunk_rise: float = 0.0
var trunk_wander: float = 0.0
## The most the trunk's lean turns from one ring to the next, radians; and the most a root's or a
## branch's turn about the trunk strays from its even place, radians (a root's as a share of the
## roots' spacing).
var lean_turn: float = 0.0
var turn_jitter: float = 0.0
## A branch at least this thick where it leaves the trunk collides, metres (ruling 3).
var solid_radius_min: float = 0.0
## The steepest ground a tree's roots follow: the most the ground at a root's end may rise or fall
## from the trunk's base, as a share of the way out to it (story 032 ruling 15). Steeper is refused.
var root_slope_max: float = 0.0
## A root starts inside the trunk between these heights over the base, metres.
var root_start_min: float = 0.0
var root_start_max: float = 0.0
## The share of a root's end that lies under the ground.
var root_buried_share: float = 0.0
## Where a root meets the ground and where it ends, in ground radii from the trunk's middle; the
## least share of that reach a seed may shorten it to.
var root_knee: float = 0.0
## How far outside the trunk's surface a root's extra ring stands, in its own radii there (story
## 033 ruling 13), and how far behind its start a root's or a branch's pointed nose reaches, in its
## start radii (ruling 14).
var root_clear: float = 0.0
var nose_share: float = 0.0
var root_reach: float = 0.0
var root_reach_vary: float = 0.0
## A root's radius at its start as a share of the trunk's at the ground, and at its knee and its
## end as shares of its start.
var root_radius_share: float = 0.0
var root_knee_share: float = 0.0
var root_tip_share: float = 0.0
## A branch's radius where it leaves the trunk as a share of the trunk's there, and at its middle
## and tip as shares of that.
var branch_radius_share: float = 0.0
var branch_mid_share: float = 0.0
var branch_tip_share: float = 0.0
## The crown's top as a share of the height; how much shorter the top branches are than the lowest;
## the least share of its reach a seed may shorten a branch to; the steepest a branch may rise, degrees.
var crown_top: float = 0.0
var crown_narrow: float = 0.0
var reach_vary: float = 0.0
var angle_most: float = 0.0
## The farthest a card may stand from its branch and the farthest its middle is set from the
## branch's tip, metres; the cards crossed in one cluster; how far off square they cross, degrees;
## and the least share of its size a seed may shrink a card to.
var card_reach: float = 0.0
var card_jitter: float = 0.0
var cards_per_cluster: float = 0.0
var cross_jitter: float = 0.0
var card_vary: float = 0.0
## A trunk mark: the lowest it sits as a share of the height, how far it stands off the trunk's
## middle beyond the radius (a share of it), its width as a share of the radius and its height, metres.
var mark_from: float = 0.0
var mark_proud: float = 0.0
var mark_width_share: float = 0.0
var mark_height: float = 0.0
## The least the pale kind's trunk colour outshines the dark kind's, in luminance.
var paler_by: float = 0.0
## The sizes by name and the kinds by name.
var sizes: Dictionary[StringName, Size] = {}
var kinds: Dictionary[StringName, Kind] = {}


## Returns the size a tree `height` metres tall is: the smallest whose `height_max` holds it, or
## "" for a height under the smallest size or over the largest.
func size_for(height: float) -> StringName:
	if sizes.is_empty() or height < sizes[SIZES[0]].height_min:
		return &""
	for size: StringName in SIZES:
		if height <= sizes[size].height_max:
			return size
	return &""


## Returns `colour`'s luminance (Rec. 709 weights): how pale a trunk is.
static func luminance(colour: Color) -> float:
	return 0.2126 * colour.r + 0.7152 * colour.g + 0.0722 * colour.b


## Builds knobs from the file's top object, appending one line to `problems` for each missing,
## mistyped, out-of-range or unknown field and each rule above that fails. Returns null when any
## line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceKitTreeKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitTreeKnobs = new()
	var head: String = "place_kit_tree_knobs:"
	for section: String in ["tree", "sizes", "kinds"]:
		if typeof(top.get(section)) != TYPE_DICTIONARY:
			problems.append("%s no '%s' object" % [head, section])
	if problems.size() != before:
		return null
	_fill(knobs, top["tree"], TREE_FIELDS, "%s tree" % head, problems)
	for size: StringName in SIZES:
		var row: Variant = (top["sizes"] as Dictionary).get(String(size))
		if typeof(row) != TYPE_DICTIONARY:
			problems.append("%s size '%s' is missing" % [head, size])
			continue
		knobs.sizes[size] = Size.new()
		_fill(knobs.sizes[size], row, SIZE_FIELDS, "%s size '%s'" % [head, size], problems)
	for kind: StringName in KINDS:
		var row: Variant = (top["kinds"] as Dictionary).get(String(kind))
		if typeof(row) != TYPE_DICTIONARY:
			problems.append("%s kind '%s' is missing" % [head, kind])
			continue
		knobs.kinds[kind] = Kind.new()
		_fill(knobs.kinds[kind], row, KIND_FIELDS, "%s kind '%s'" % [head, kind], problems)
	for key: Variant in top["sizes"]:
		if not SIZES.has(StringName(str(key))):
			problems.append("%s '%s' is not a size" % [head, key])
	for key: Variant in top["kinds"]:
		if not KINDS.has(StringName(str(key))):
			problems.append("%s '%s' is not a kind" % [head, key])
	if problems.size() != before:
		return null
	knobs._rules(head, problems)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitTreeKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_tree_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_tree_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_kit_tree_knobs: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_tree_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top, problems)


# Sets each of `fields` on `target` from `row`, a line to `problems` (led by `head`) for each that
# is missing, mistyped or out of range, and for each key of `row` that is no field.
static func _fill(target: Object, row: Dictionary, fields: Array[StringName], head: String,
		problems: PackedStringArray) -> void:
	for field: StringName in fields:
		var value: Variant = row.get(String(field))
		if TREE_PATHS.has(field) or field == &"trunk_tile":
			if typeof(value) != TYPE_STRING or str(value).is_empty():
				problems.append("%s '%s' is missing or not a path" % [head, field])
			else:
				target.set(field, str(value))
			continue
		if field == &"trunk_colour":
			var ok: bool = typeof(value) == TYPE_ARRAY and (value as Array).size() == 3
			if ok:
				for part: Variant in value:
					ok = ok and (typeof(part) == TYPE_FLOAT or typeof(part) == TYPE_INT) and float(part) >= 0.0 \
							and float(part) <= 1.0
			if not ok:
				problems.append("%s '%s' is missing or not [r, g, b], each from 0 to 1" % [head, field])
			else:
				target.set(field, Color(float(value[0]), float(value[1]), float(value[2])))
			continue
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is missing or not a number" % [head, field])
		elif float(value) < 0.0 or (float(value) == 0.0 and not KIND_ZERO_OK.has(field)):
			problems.append("%s '%s' is %s, out of range" % [head, field, value])
		else:
			target.set(field, float(value))
	for key: Variant in row:
		if not fields.has(StringName(str(key))):
			problems.append("%s '%s' is not a knob" % [head, key])


# The rules between fields, a line each to `problems`.
func _rules(head: String, problems: PackedStringArray) -> void:
	for sides: StringName in [&"trunk_sides", &"root_sides"]:
		if float(get(sides)) < 3.0 or float(get(sides)) != floorf(float(get(sides))):
			problems.append("%s tree '%s' is %s; a whole number from 3" % [head, sides, get(sides)])
	if cards_per_cluster != floorf(cards_per_cluster) or cards_per_cluster > 2.0:
		problems.append("%s tree 'cards_per_cluster' is %s; 1 or 2 (two crossed cards a cluster at most)" % [head, cards_per_cluster])
	if root_start_min < ROOT_START_LOW or root_start_max > ROOT_START_HIGH or root_start_min > root_start_max:
		problems.append("%s tree 'root_start_min' to 'root_start_max' is %s to %s; inside %s to %s m" % [head,
				root_start_min, root_start_max, ROOT_START_LOW, ROOT_START_HIGH])
	if root_buried_share < BURIED_LEAST or root_buried_share > 1.0:
		problems.append("%s tree 'root_buried_share' is %s; from %s to 1" % [head, root_buried_share, BURIED_LEAST])
	if card_reach > CARD_REACH_MOST:
		problems.append("%s tree 'card_reach' is %s; at most %s m" % [head, card_reach, CARD_REACH_MOST])
	if card_jitter >= card_reach:
		problems.append("%s tree 'card_jitter' is not under 'card_reach'" % head)
	if root_knee >= root_reach:
		problems.append("%s tree 'root_knee' is not under 'root_reach'" % head)
	for share: StringName in [&"root_reach_vary", &"root_knee_share", &"root_tip_share", &"branch_radius_share",
			&"branch_mid_share", &"branch_tip_share", &"crown_top", &"crown_narrow", &"reach_vary", &"card_vary"]:
		if float(get(share)) > 1.0:
			problems.append("%s tree '%s' is %s; a share, at most 1" % [head, share, get(share)])
	if angle_most >= 90.0:
		problems.append("%s tree 'angle_most' is %s; under 90 degrees" % [head, angle_most])
	var last_max: float = 0.0
	for size: StringName in SIZES:
		var row: Size = sizes[size]
		if row.height_min > row.height_max or row.height_min <= last_max:
			problems.append("%s size '%s' heights %s to %s do not rise past the size before" % [head, size,
					row.height_min, row.height_max])
		last_max = row.height_max
		if row.branch_sides < 3.0 or row.branch_sides != floorf(row.branch_sides):
			problems.append("%s size '%s' 'branch_sides' is %s; a whole number from 3" % [head, size, row.branch_sides])
		for count: StringName in [&"trunk_rings", &"branches", &"roots", &"marks"]:
			if float(row.get(count)) != floorf(float(row.get(count))):
				problems.append("%s size '%s' '%s' is %s; a whole number" % [head, size, count, row.get(count)])
		if row.angle_min >= row.angle_max:
			problems.append("%s size '%s' 'angle_min' is not under 'angle_max'" % [head, size])
		for kind: StringName in KINDS:
			if row.angle_max + kinds[kind].branch_lift > angle_most:
				problems.append("%s size '%s' 'angle_max' with kind '%s' 'branch_lift' is over 'angle_most'" % [head, size, kind])
	for kind: StringName in KINDS:
		var row: Kind = kinds[kind]
		if row.taper_tip > 1.0 or row.crown_start >= crown_top or row.marks_share > 1.0:
			problems.append("%s kind '%s': 'taper_tip' and 'marks_share' are at most 1 and 'crown_start' is under 'crown_top'" % [head, kind])
		if row.card_tilt_min > row.card_tilt_max or row.card_tilt_max >= 90.0:
			problems.append("%s kind '%s' 'card_tilt_min' to 'card_tilt_max' is %s to %s; rising, under 90 degrees" % [head,
					kind, row.card_tilt_min, row.card_tilt_max])
	var gap: float = luminance(kinds[PALE_KIND].trunk_colour) - luminance(kinds[DARK_KIND].trunk_colour)
	if gap < paler_by:
		problems.append("%s kind '%s' 'trunk_colour' is paler than kind '%s' by %.3f, under 'paler_by' %s" % [head,
				PALE_KIND, DARK_KIND, gap, paler_by])
