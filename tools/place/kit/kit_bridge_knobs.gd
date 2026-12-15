## The figures of the kit's bridges (place pipeline story 045): the stone bridge on piers
## (`PlaceKitStoneBridge`) and the rope-and-plank bridge (`PlaceKitRopeBridge`), read from the
## `bridge` object of `tools/place/data/place_kit_bridge_knobs.json` by `read_file`. A bake tool's
## data, never read at Boot.
##
## The file is `{"schema": 1, "bridge": {<every field below>: <number>}}`; every field is required
## and a number above 0. So every bridge can be laid: `plank_gap` is at most `plank_gap_max`,
## `rope_width` at least `rope_width_min`, a pier at least two ring depths wide (each springer's
## foot on its top), and `rope_sides` and `hanger_every` whole numbers (`rope_sides` from 3). A bad
## file adds one line a fault, naming the field.
##
## Example: `var knobs := PlaceKitBridgeKnobs.read_file(PlaceKitBridgeKnobs.FILE, problems)`.
class_name PlaceKitBridgeKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_bridge_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1

## The steepest a deck may be, degrees.
var bridge_grade_max: float = 0.0
## The longest a stone bridge's span may be, pier middle to pier middle, metres.
var span_max: float = 0.0
## A pier's width along the bridge, metres (an end abutment is half of it).
var pier_width: float = 0.0
## The height a pier's courses aim at, metres.
var pier_course: float = 0.0
## How far a pier's foot is sunk under the lowest ground at its corners, metres.
var pier_sink: float = 0.0
## How far a pier stands proud of the bridge's faces, metres.
var pier_proud: float = 0.0
## The width a bridge arch's voussoir aims at along its soffit, metres.
var voussoir_width: float = 0.0
## A bridge arch's ring depth, metres.
var ring_depth: float = 0.0
## The least masonry between a keystone's top and the deck's underside, metres.
var spandrel_crown: float = 0.0
## The stone deck's thickness, metres.
var deck_thick: float = 0.0
## How far the stone deck stands proud of the bridge's faces, metres.
var deck_proud: float = 0.0
## A parapet's height over the deck and its thickness, metres.
var parapet_height: float = 0.0
var parapet_thick: float = 0.0
## The length a parapet stone aims at, metres.
var parapet_stone: float = 0.0
## A stone bridge's walk between its parapets when the place script names none, metres.
var stone_width: float = 0.0
## The chamfer on every arris of the bridge's squared stones, metres.
var bevel: float = 0.0
## A rope bridge's sag, when the place script names none, as a share of its length.
var rope_sag_share: float = 0.0
## A rope bridge's deck width when the place script names none, and the least it may be, metres.
var rope_width: float = 0.0
var rope_width_min: float = 0.0
## A plank's width along the deck, metres.
var plank_width: float = 0.0
## The gap a plank aims at from the next, and the most it may be, metres.
var plank_gap: float = 0.0
var plank_gap_max: float = 0.0
## A plank's thickness and the chamfer on its ends, metres.
var plank_thick: float = 0.0
var plank_bevel: float = 0.0
## A rope's radius, metres; how far in from the deck's edge each deck rope runs, metres.
var rope_radius: float = 0.0
var rope_inset: float = 0.0
## The sides of a rope's round: a whole number from 3.
var rope_sides: float = 0.0
## The length of a rope's straight pieces, metres.
var rope_step: float = 0.0
## A rail rope's height over the deck, metres.
var rail_height: float = 0.0
## Planks between hangers from the rail rope: a whole number.
var hanger_every: float = 0.0
## An end post's radius and how far it is sunk under the deck's end, metres.
var post_radius: float = 0.0
var post_sink: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"bridge_grade_max", &"span_max", &"pier_width", &"pier_course", &"pier_sink", &"pier_proud",
			&"voussoir_width", &"ring_depth", &"spandrel_crown", &"deck_thick", &"deck_proud",
			&"parapet_height", &"parapet_thick", &"parapet_stone", &"stone_width", &"bevel",
			&"rope_sag_share", &"rope_width", &"rope_width_min", &"plank_width", &"plank_gap",
			&"plank_gap_max", &"plank_thick", &"plank_bevel", &"rope_radius", &"rope_inset",
			&"rope_sides", &"rope_step", &"rail_height", &"hanger_every", &"post_radius",
			&"post_sink"] as Array[StringName]


## Builds knobs from the `bridge` object `row`, appending one line to `problems` for each missing,
## non-number, out-of-range or unknown field, and each rule above that fails. Returns null when any
## line was added.
static func from_dict(row: Dictionary, problems: PackedStringArray) -> PlaceKitBridgeKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitBridgeKnobs = new()
	var head: String = "place_kit_bridge_knobs:"
	for field: StringName in fields():
		var value: Variant = row.get(String(field))
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("%s '%s' is missing or not a number" % [head, field])
			continue
		if float(value) <= 0.0:
			problems.append("%s '%s' is %s, out of range" % [head, field, value])
			continue
		knobs.set(field, float(value))
	for key: Variant in row:
		if not fields().has(StringName(str(key))):
			problems.append("%s '%s' is not a knob" % [head, key])
	if problems.size() != before:
		return null
	if knobs.plank_gap > knobs.plank_gap_max:
		problems.append("%s 'plank_gap' %.3f is over 'plank_gap_max' %.3f" % [head, knobs.plank_gap,
				knobs.plank_gap_max])
	if knobs.rope_width < knobs.rope_width_min:
		problems.append("%s 'rope_width' %.2f is under 'rope_width_min' %.2f" % [head, knobs.rope_width,
				knobs.rope_width_min])
	if knobs.pier_width <= 2.0 * knobs.ring_depth:
		problems.append("%s 'pier_width' %.2f is not over two 'ring_depth' %.2f" % [head, knobs.pier_width,
				knobs.ring_depth])
	for field: StringName in [&"rope_sides", &"hanger_every"]:
		var number: float = float(knobs.get(field))
		if number != floorf(number) or (field == &"rope_sides" and number < 3.0):
			problems.append("%s '%s' %s is not a whole number%s" % [head, field, number,
					" from 3" if field == &"rope_sides" else ""])
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitBridgeKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_bridge_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_bridge_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("bridge")) != TYPE_DICTIONARY:
		problems.append("place_kit_bridge_knobs: %s has no 'bridge' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_bridge_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["bridge"], problems)
