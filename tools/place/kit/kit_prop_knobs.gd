## The figures of the kit's small props (place pipeline story 035 lead ruling 5), read from
## `tools/place/data/place_kit_prop_knobs.json` by `read_file`: the post-and-rail fence and the
## headstone with its three styles, and story 036's crate, cart, well and shrine pier (what the
## scale-giver table does not fix of them). A bake tool's data, never read at Boot. A fence's height is not
## here: it is a scale-giver (`PlaceScaleGivers`).
##
## The file is `{"schema": 1, "<section>": {...}}`, one object for each of `SECTIONS`, each one
## `Row`: its texture paths (`PATHS`) and its numbers (`NUMBERS`), every field required and no other
## read. A path is a non-empty string; a number is above 0; a share (`SHARES`) is at most 1; a whole
## number (`WHOLE`) is whole. The rules between fields keep a piece inside the story's criteria: a
## lean is under 45 degrees; a fence's `gap_min` is at most its `gap_max`, which is under
## `gap_every`; a span less its post (`post_spacing - post_width`) is at least `gap_min` and at most
## `gap_max`, so one open span is always a lawful gap; the upper rail lies under the post's top
## (`rail_top_drop` at least half `rail_height`); a slab's arc has 2 segments or more. A bad file
## adds one line a fault, naming the field.
##
## Example: `var props := PlaceKitPropKnobs.read_file(PlaceKitPropKnobs.FILE, problems)`.
class_name PlaceKitPropKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_prop_knobs.json"
## The file's schema.
const SCHEMA: int = 1
## The sections, each an object of the file.
const FENCE: StringName = &"fence"
const HEADSTONE: StringName = &"headstone"
const SLAB: StringName = &"headstone_slab"
const CROSS: StringName = &"headstone_cross"
const BLOCK: StringName = &"headstone_block"
const CRATE: StringName = &"crate"
const CART: StringName = &"cart"
const WELL: StringName = &"well"
const SHRINE: StringName = &"shrine"
const SECTIONS: Array[StringName] = [FENCE, HEADSTONE, SLAB, CROSS, BLOCK, CRATE, CART, WELL, SHRINE]
## Each section's texture fields and number fields.
const PATHS: Dictionary[StringName, Array] = {
	FENCE: ["tile"], HEADSTONE: ["tile"], SLAB: [], CROSS: [], BLOCK: [],
	CRATE: ["tile"], CART: ["tile", "iron_tile"], WELL: ["tile"], SHRINE: ["tile"],
}
const NUMBERS: Dictionary[StringName, Array] = {
	FENCE: ["post_spacing", "post_lean_max", "post_width", "post_taper", "post_sink", "rail_height", "rail_thick",
			"rail_top_drop", "rail_low_share", "rail_stand_off", "gap_min", "gap_max", "gap_every", "hang_chance"],
	HEADSTONE: ["lean_max", "sink"],
	SLAB: ["width", "height", "thick", "arc_segments"],
	CROSS: ["width", "height", "thick", "bar_at", "bar_height", "bar_thick_share"],
	BLOCK: ["width", "height", "thick", "bevel"],
	CRATE: ["turn_max", "shift_max", "gap", "sink"],
	CART: ["bed_length", "bed_thick", "board_height", "board_thick", "shaft_thick", "axle_thick", "axle_over",
			"wheel_thick", "wheel_sides", "wheel_sink", "shaft_tip_max"],
	WELL: ["sides", "stone_thick", "shaft_depth", "water_depth", "row_height", "sink", "knock"],
	SHRINE: ["pier_width", "pier_depth", "sill", "over", "recess", "arc_segments", "cap_over", "cap_thick", "sink"],
}
## The numbers that are shares, at most 1.
const SHARES: Array[String] = ["post_taper", "rail_low_share", "hang_chance", "bar_at", "bar_thick_share"]
## The numbers that are whole.
const WHOLE: Array[String] = ["arc_segments", "sides", "wheel_sides"]
## A lean, degrees, is under this.
const LEAN_UNDER: float = 45.0


## One section's figures.
class Row:
	extends RefCounted
	## Its texture paths and its numbers, by field.
	var paths: Dictionary[StringName, String] = {}
	var numbers: Dictionary[StringName, float] = {}

	## Returns the number `field`.
	func n(field: StringName) -> float:
		return numbers[field]

	## Returns the whole number `field`.
	func whole(field: StringName) -> int:
		return int(numbers[field])

	## Returns the texture path `field`.
	func path(field: StringName) -> String:
		return paths[field]


## The sections' rows by name.
var rows: Dictionary[StringName, Row] = {}


## Returns the fence's figures.
func fence() -> Row:
	return rows[FENCE]


## Returns the figures every headstone shares.
func headstone() -> Row:
	return rows[HEADSTONE]


## Builds knobs from the file's top object, appending one line to `problems` for each missing,
## mistyped, out-of-range or unknown field and each rule above that fails. Returns null when any
## line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceKitPropKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitPropKnobs = new()
	for section: StringName in SECTIONS:
		var head: String = "place_kit_prop_knobs: %s" % section
		var source: Variant = top.get(String(section))
		if typeof(source) != TYPE_DICTIONARY:
			problems.append("place_kit_prop_knobs: no '%s' object" % section)
			continue
		var row: Row = Row.new()
		for field: String in PATHS[section]:
			var value: Variant = (source as Dictionary).get(field)
			if typeof(value) != TYPE_STRING or str(value).is_empty():
				problems.append("%s '%s' is missing or not a path" % [head, field])
			else:
				row.paths[StringName(field)] = str(value)
		for field: String in NUMBERS[section]:
			var value: Variant = (source as Dictionary).get(field)
			if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
				problems.append("%s '%s' is missing or not a number" % [head, field])
			elif float(value) <= 0.0:
				problems.append("%s '%s' is %s, out of range" % [head, field, value])
			elif SHARES.has(field) and float(value) > 1.0:
				problems.append("%s '%s' is %s; a share, at most 1" % [head, field, value])
			elif WHOLE.has(field) and float(value) != floorf(float(value)):
				problems.append("%s '%s' is %s; a whole number" % [head, field, value])
			else:
				row.numbers[StringName(field)] = float(value)
		for key: Variant in source:
			if not PATHS[section].has(str(key)) and not NUMBERS[section].has(str(key)):
				problems.append("%s '%s' is not a knob" % [head, key])
		knobs.rows[section] = row
	for key: Variant in top:
		if str(key) != "schema" and not SECTIONS.has(StringName(str(key))):
			problems.append("place_kit_prop_knobs: '%s' is not a section" % key)
	if problems.size() != before:
		return null
	knobs._rules(problems)
	return knobs if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitPropKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_prop_knobs: no file at %s" % path)
		return null
	var top: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_kit_prop_knobs: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_prop_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict(top, problems)


# The rules between fields, a line each to `problems`.
func _rules(problems: PackedStringArray) -> void:
	var head: String = "place_kit_prop_knobs:"
	var f: Row = rows[FENCE]
	if f.n(&"post_lean_max") >= LEAN_UNDER:
		problems.append("%s fence 'post_lean_max' is %s; under %s degrees" % [head, f.n(&"post_lean_max"), LEAN_UNDER])
	if rows[HEADSTONE].n(&"lean_max") >= LEAN_UNDER:
		problems.append("%s headstone 'lean_max' is %s; under %s degrees" % [head, rows[HEADSTONE].n(&"lean_max"), LEAN_UNDER])
	if f.n(&"gap_min") > f.n(&"gap_max"):
		problems.append("%s fence 'gap_min' is over 'gap_max'" % head)
	if f.n(&"gap_max") >= f.n(&"gap_every"):
		problems.append("%s fence 'gap_max' is not under 'gap_every'" % head)
	var clear: float = f.n(&"post_spacing") - f.n(&"post_width")
	if clear < f.n(&"gap_min") or clear > f.n(&"gap_max"):
		problems.append("%s fence 'post_spacing' less 'post_width' is %s, outside 'gap_min' to 'gap_max'" % [head, clear])
	if f.n(&"rail_top_drop") < f.n(&"rail_height") * 0.5:
		problems.append("%s fence 'rail_top_drop' is under half 'rail_height': the upper rail stands over the post" % head)
	if rows[WELL].n(&"sides") < 6.0 or rows[CART].n(&"wheel_sides") < 6.0:
		problems.append("%s well 'sides' and cart 'wheel_sides' are 6 or more" % head)
	if rows[WELL].n(&"water_depth") >= rows[WELL].n(&"shaft_depth"):
		problems.append("%s well 'water_depth' is not under 'shaft_depth'" % head)
	if rows[SHRINE].n(&"recess") >= rows[SHRINE].n(&"pier_depth"):
		problems.append("%s shrine 'recess' is not under 'pier_depth'" % head)
	if rows[SHRINE].n(&"arc_segments") < 2.0:
		problems.append("%s shrine 'arc_segments' is 2 or more" % head)
	if rows[SLAB].n(&"arc_segments") < 2.0:
		problems.append("%s headstone_slab 'arc_segments' is 2 or more" % head)
