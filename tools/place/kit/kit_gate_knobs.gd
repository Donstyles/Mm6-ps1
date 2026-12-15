## The figures of the kit's gates (place pipeline story 046): the frame, the lattice gate, the
## portcullis and the drawbridge, read from `tools/place/data/place_kit_gate_knobs.json` by
## `read_file`. A bake tool's data, never read at Boot. Shortcut hardware is one signature in every
## growth state (art bible Section 3, "Shortcut hardware"), so the file has one row, not one a state.
##
## The file is `{"schema": 1, "gate": {<every field below>: <value>}}`. The two tiles are texture
## paths; every other field is a number above 0. So every gate can be laid and reads as the art
## bible asks: `ring_sides` is a whole number from 3; each lattice's bar is narrower than its pitch; a
## leaf (two lattice layers) fits inside
## the frame's depth; and the ring stands proud of both of the lattice's faces, so it shows from
## either side. A bad file adds one line a fault, naming the field.
##
## Example: `var knobs := PlaceKitGateKnobs.read_file(PlaceKitGateKnobs.FILE, problems)`.
class_name PlaceKitGateKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_gate_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The fields that are texture paths; every other is a number.
const PATHS: Array[StringName] = [&"iron_tile", &"timber_tile"]

## The colour map of every iron surface (art bible Section 4, Iron) and of the drawbridge's deck.
var iron_tile: String = ""
var timber_tile: String = ""
## The longest edge a frame or deck face is laid with, metres, so the bake has light samples.
var face_step: float = 0.0
## The frame: each jamb's width along the span, the frame's depth through the opening, the head's
## and the sill's heights, metres. The sill's top is the ground; the head's top is the frame's.
var jamb_width: float = 0.0
var frame_depth: float = 0.0
var head_height: float = 0.0
var sill_height: float = 0.0
## The gap between a leaf and its frame on every side, metres.
var leaf_gap: float = 0.0
## The lattice gate: each of its two layers' thickness, a diagonal bar's width, the bars' pitch
## (square to them) and the rim's width, metres.
var lattice_thick: float = 0.0
var lattice_bar: float = 0.0
var lattice_pitch: float = 0.0
var lattice_rim: float = 0.0
## The ring: its centre's height over the sill, its radius, its square section's side, its sides
## round and its centre's distance in from the leaf's free edge, metres.
var ring_height: float = 0.0
var ring_radius: float = 0.0
var ring_section: float = 0.0
var ring_sides: float = 0.0
var ring_inset: float = 0.0
## The bar the ring carries, on the leaf's back (the wrong side): its square section, how far it
## reaches past the free edge into the jamb, and how far it runs back from the ring, metres.
var latch_section: float = 0.0
var latch_reach: float = 0.0
var latch_back: float = 0.0
## The portcullis's lattice, as the gate's.
var portcullis_thick: float = 0.0
var portcullis_bar: float = 0.0
var portcullis_pitch: float = 0.0
var portcullis_rim: float = 0.0
## The drawbridge: its deck's thickness, a plank's width and the gap between planks; its two iron
## straps' width and thickness, and their distance in from the deck's ends, metres.
var deck_thick: float = 0.0
var plank_width: float = 0.0
var plank_gap: float = 0.0
var strap_width: float = 0.0
var strap_thick: float = 0.0
var strap_inset: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"iron_tile", &"timber_tile", &"face_step", &"jamb_width", &"frame_depth", &"head_height",
			&"sill_height", &"leaf_gap", &"lattice_thick", &"lattice_bar", &"lattice_pitch", &"lattice_rim",
			&"ring_height", &"ring_radius", &"ring_section", &"ring_sides", &"ring_inset", &"latch_section",
			&"latch_reach", &"latch_back", &"portcullis_thick", &"portcullis_bar", &"portcullis_pitch",
			&"portcullis_rim", &"deck_thick", &"plank_width", &"plank_gap", &"strap_width", &"strap_thick",
			&"strap_inset"] as Array[StringName]


## Builds knobs from the file's `gate` object `row`, appending one line to `problems` for each
## missing, mistyped, out-of-range or unknown field, and each rule above that fails. Returns null
## when any line was added.
static func from_dict(row: Dictionary, problems: PackedStringArray) -> PlaceKitGateKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitGateKnobs = new()
	var head: String = "place_kit_gate_knobs:"
	for field: StringName in fields():
		var value: Variant = row.get(String(field))
		if PATHS.has(field):
			if typeof(value) != TYPE_STRING or str(value).is_empty():
				problems.append("%s '%s' is missing or not a path" % [head, field])
				continue
			knobs.set(field, str(value))
			continue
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
	if knobs.ring_sides < 3.0 or knobs.ring_sides != floorf(knobs.ring_sides):
		problems.append("%s 'ring_sides' is %s; a whole number from 3" % [head, knobs.ring_sides])
	for pair: Array in [[&"lattice_bar", &"lattice_pitch"], [&"portcullis_bar", &"portcullis_pitch"]]:
		if float(knobs.get(pair[0])) >= float(knobs.get(pair[1])):
			problems.append("%s '%s' is not under '%s'" % [head, pair[0], pair[1]])
	if 2.0 * maxf(knobs.lattice_thick, knobs.portcullis_thick) >= knobs.frame_depth:
		problems.append("%s a leaf two layers thick does not fit in 'frame_depth'" % head)
	if knobs.ring_radius - knobs.ring_section * 0.5 <= knobs.lattice_thick:
		problems.append("%s 'ring_radius' less half 'ring_section' must pass 'lattice_thick', so the ring shows on both faces"
				% head)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitGateKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_gate_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_gate_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("gate")) != TYPE_DICTIONARY:
		problems.append("place_kit_gate_knobs: %s has no 'gate' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_gate_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["gate"], problems)
