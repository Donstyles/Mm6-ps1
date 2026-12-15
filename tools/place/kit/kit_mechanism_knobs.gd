## The figures of the kit's mechanisms (place pipeline story 050): the lift, the door and the
## rotating bridge, and the bake's swept check of every part with poses; and its triggers (story
## 051): the plate, the lever and the counterweight, and the bake's trigger checks; read from
## `tools/place/data/place_kit_mechanism_knobs.json` by `read_file`. A bake tool's data, never read
## at Boot. Shortcut hardware is one signature in every growth state (art bible Section 3), so the
## file has one row.
##
## The file is `{"schema": 1, "mechanism": {<every field below>: <value>}}`. The two tiles are
## texture paths and `plate_ground` a ground kind's name; every other field is a number above 0. So
## every mechanism can be laid: `ring_sides` and `deck_arc_sides` are whole numbers from 3; the
## cage's bar is narrower than its pitch; the door fits its frame's depth; `door_swing`,
## `bridge_turn` and `lever_throw` are at most 180 degrees; the clearance is under the step; the
## lever's pivot is under the ring; and the body's lift at a `use_spot` is under the reach to its
## ground. A bad file adds one line a fault, naming the field.
##
## Example: `var knobs := PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)`.
class_name PlaceKitMechanismKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_mechanism_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The fields that are texture paths; every other is a number.
const PATHS: Array[StringName] = [&"iron_tile", &"timber_tile"]
## The fields that are names (a ground kind of `world_ground_kinds.json`, which the builder checks).
const NAMES: Array[StringName] = [&"plate_ground"]

## The colour map of the cage and ring (art bible Section 4, Iron), and of the door and the deck.
var iron_tile: String = ""
var timber_tile: String = ""
## The longest edge a block's face is laid with, metres, so the bake has light samples.
var face_step: float = 0.0
## The bake's swept check (story 050 lead ruling 2): the most a part's farthest point moves between
## two steps, and how far its shape is shrunk, metres.
var sweep_step: float = 0.0
var sweep_clearance: float = 0.0
## The disc a ridden top must hold, metres across (the party's footing on a lift's floor).
var ridden_disc: float = 0.0
## The lift's cage: its floor's thickness, its walls' height over the floor, each lattice layer's
## thickness, a bar's width, the bars' pitch and the rim's width, metres.
var cage_floor_thick: float = 0.0
var cage_height: float = 0.0
var cage_thick: float = 0.0
var cage_bar: float = 0.0
var cage_pitch: float = 0.0
var cage_rim: float = 0.0
## The cage's ring: its centre's height over the floor, its radius, its section's side, its sides
## round, and its centre's distance in from the cage's open front, metres.
var ring_height: float = 0.0
var ring_radius: float = 0.0
var ring_section: float = 0.0
var ring_sides: float = 0.0
var ring_inset: float = 0.0
## The shaft: the clear gap round the cage, its walls' thickness, how far they rise over the cage's
## top at the top pose, and the pit floor's thickness, metres.
var shaft_gap: float = 0.0
var shaft_wall: float = 0.0
var shaft_head: float = 0.0
var pit_thick: float = 0.0
## A landing (the lift's upper one and the bridge's): its depth out from the part and its
## thickness under its top, metres.
var landing_depth: float = 0.0
var landing_thick: float = 0.0
## The door: the slab's thickness and its gap to the frame and floor, metres; its swing, degrees;
## the least clear opening it must leave open, metres wide and high; the frame's jamb width, depth
## and head height, metres.
var door_thick: float = 0.0
var door_gap: float = 0.0
var door_swing: float = 0.0
var door_clear_width: float = 0.0
var door_clear_height: float = 0.0
var jamb_width: float = 0.0
var frame_depth: float = 0.0
var head_height: float = 0.0
## The rotating bridge: its deck's thickness and the straight pieces of each rounded end; its
## pier's side; the plan gap between a deck end and its landing, metres; its turn, degrees.
var deck_thick: float = 0.0
var deck_arc_sides: float = 0.0
var pier_width: float = 0.0
var landing_gap: float = 0.0
var bridge_turn: float = 0.0
## The plate (story 051): how far it sinks under weight, its slab's thickness, the clear gap round
## and under it, and its kerb's width, metres; the ground kind its top is walked as.
var plate_sink: float = 0.0
var plate_thick: float = 0.0
var plate_gap: float = 0.0
var plate_kerb: float = 0.0
var plate_ground: String = ""
## The lever: its post's side, its handle's pivot over its ground, the handle bar's side and its gap
## to the post, metres; its throw, degrees. Its ring is `ring_height` over its ground.
var lever_post: float = 0.0
var lever_pivot: float = 0.0
var lever_bar: float = 0.0
var lever_gap: float = 0.0
var lever_throw: float = 0.0
## A lever's `use_spot`: its distance out from the post's middle, how far Movement's body is lifted
## off the ground there for the bake's fit, and how far under it ground must lie, metres.
var use_reach: float = 0.0
var use_lift: float = 0.0
var use_ground_reach: float = 0.0
## The counterweight's shaft: the clear gap round the weight and the walls' head over its top at
## rest, metres; and the most the sums of a counterweight's and its partner's paired heights may
## differ, metres.
var weight_gap: float = 0.0
var weight_head: float = 0.0
var pair_tolerance: float = 0.0
## Each piece's time for a full move between two of its poses, seconds (place pipeline story 054
## lead ruling 3): `PlacePart.move_seconds`, which the run's `PuzzleRunner` moves the part by.
var lift_seconds: float = 0.0
var door_seconds: float = 0.0
var bridge_seconds: float = 0.0
var plate_seconds: float = 0.0
var lever_seconds: float = 0.0
var weight_seconds: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"iron_tile", &"timber_tile", &"face_step", &"sweep_step", &"sweep_clearance", &"ridden_disc",
			&"cage_floor_thick", &"cage_height", &"cage_thick", &"cage_bar", &"cage_pitch", &"cage_rim",
			&"ring_height", &"ring_radius", &"ring_section", &"ring_sides", &"ring_inset", &"shaft_gap",
			&"shaft_wall", &"shaft_head", &"pit_thick", &"landing_depth", &"landing_thick", &"door_thick",
			&"door_gap", &"door_swing", &"door_clear_width", &"door_clear_height", &"jamb_width",
			&"frame_depth", &"head_height", &"deck_thick", &"deck_arc_sides", &"pier_width", &"landing_gap",
			&"bridge_turn", &"plate_sink", &"plate_thick", &"plate_gap", &"plate_kerb", &"plate_ground", &"lever_post",
			&"lever_pivot", &"lever_bar", &"lever_gap", &"lever_throw", &"use_reach", &"use_lift",
			&"use_ground_reach", &"weight_gap", &"weight_head", &"pair_tolerance", &"lift_seconds", &"door_seconds",
			&"bridge_seconds", &"plate_seconds", &"lever_seconds", &"weight_seconds"] as Array[StringName]


## Builds knobs from the file's `mechanism` object `row`, appending one line to `problems` for each
## missing, mistyped, out-of-range or unknown field, and each rule above that fails. Returns null
## when any line was added.
static func from_dict(row: Dictionary, problems: PackedStringArray) -> PlaceKitMechanismKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitMechanismKnobs = new()
	var head: String = "place_kit_mechanism_knobs:"
	for field: StringName in fields():
		var value: Variant = row.get(String(field))
		if PATHS.has(field) or NAMES.has(field):
			if typeof(value) != TYPE_STRING or str(value).is_empty():
				problems.append("%s '%s' is missing or not a %s" % [head, field, "path" if PATHS.has(field) else "name"])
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
	for sides: StringName in [&"ring_sides", &"deck_arc_sides"]:
		var count: float = float(knobs.get(sides))
		if count < 3.0 or count != floorf(count):
			problems.append("%s '%s' is %s; a whole number from 3" % [head, sides, count])
	if knobs.cage_bar >= knobs.cage_pitch:
		problems.append("%s 'cage_bar' is not under 'cage_pitch'" % head)
	if knobs.door_thick >= knobs.frame_depth:
		problems.append("%s 'door_thick' does not fit in 'frame_depth'" % head)
	for turn: StringName in [&"door_swing", &"bridge_turn", &"lever_throw"]:
		if float(knobs.get(turn)) > 180.0:
			problems.append("%s '%s' is over 180 degrees" % [head, turn])
	if knobs.sweep_clearance >= knobs.sweep_step:
		problems.append("%s 'sweep_clearance' is not under 'sweep_step'" % head)
	if knobs.lever_pivot >= knobs.ring_height:
		problems.append("%s 'lever_pivot' is not under 'ring_height'" % head)
	if knobs.use_lift >= knobs.use_ground_reach:
		problems.append("%s 'use_lift' is not under 'use_ground_reach'" % head)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitMechanismKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_mechanism_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_mechanism_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("mechanism")) != TYPE_DICTIONARY:
		problems.append("place_kit_mechanism_knobs: %s has no 'mechanism' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_mechanism_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["mechanism"], problems)
