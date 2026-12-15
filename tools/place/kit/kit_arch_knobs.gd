## The figures of the kit's arch, column and arcade for one growth state (place pipeline story 042),
## read from a row of `tools/place/data/place_kit_arch_knobs.json` by `read_file`. A bake tool's
## data, never read at Boot. One row per growth state, so story 048 adds rows.
##
## The file is `{"schema": 1, "rows": {"<state>": {<every field below>: <number>}}}`; every field is
## required, a number at or above 0, those in `MUST_BE_ABOVE_ZERO` above it, shares at most 1, and
## each `_min` at most its `_max`. So every piece can be laid: `soffit_segments` is a whole number
## and `sides` an even one from 4; the keystone is at least as wide as a voussoir; a voussoir's
## joints move by under half its width; the plinth, base and capital stand within the abacus, so
## nothing a column carries reaches into an arch's clear area; and a groove is shorter than a drum.
## A bad row adds one line a fault, naming the field.
##
## Example: `var knobs := PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, &"kept", problems)`.
class_name PlaceKitArchKnobs
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_arch_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## Fields that must be above 0; every other may be 0.
const MUST_BE_ABOVE_ZERO: Array[StringName] = [&"voussoir_width", &"ring_depth", &"keystone_share",
		&"soffit_segments", &"bevel", &"clear_least", &"rise_tolerance", &"plinth_height", &"plinth_share",
		&"base_height", &"base_share", &"drum_min", &"groove_depth", &"groove_half", &"capital_height",
		&"capital_share", &"abacus_height", &"abacus_share", &"sides"]
## Fields that are shares, at most 1.
const SHARES: Array[StringName] = [&"joint_jitter", &"rise_tolerance", &"entasis", &"bay_spread"]
## Each pair's first field may not pass its second.
const PAIRS: Array[Array] = [[&"keystone_rise_min", &"keystone_rise_max"], [&"proud_min", &"proud_max"],
		[&"drum_min", &"drum_max"], [&"plinth_share", &"abacus_share"], [&"base_share", &"abacus_share"],
		[&"capital_share", &"abacus_share"]]

## The width a voussoir aims at along the soffit, metres: the count is the odd number nearest it.
var voussoir_width: float = 0.0
## How far a voussoir's joint moves off its even place, as a share of a voussoir's angle.
var joint_jitter: float = 0.0
## The ring's depth from soffit to extrados, metres.
var ring_depth: float = 0.0
## The keystone's angle against a voussoir's.
var keystone_share: float = 0.0
## How far the keystone's flat top stands above the extrados, metres.
var keystone_rise_min: float = 0.0
var keystone_rise_max: float = 0.0
## How far the keystone stands proud of the other voussoirs, metres.
var keystone_proud: float = 0.0
## How far each voussoir's face stands proud of the arch's thickness, metres, drawn in this range.
var proud_min: float = 0.0
var proud_max: float = 0.0
## Straight pieces of soffit per voussoir: a whole number.
var soffit_segments: float = 0.0
## The chamfer on every arris of a squared stone, metres.
var bevel: float = 0.0
## The least clear height at the springing, metres: an arch under it warns in the bake.
var clear_least: float = 0.0
## How far a round arch's rise may stray from half its span, as a share of half its span.
var rise_tolerance: float = 0.0
## A column's square plinth: its height, metres, and its half width against the radius.
var plinth_height: float = 0.0
var plinth_share: float = 0.0
## A column's base, the flare from the plinth to the shaft: its height, metres, and its foot's
## radius against the shaft's.
var base_height: float = 0.0
var base_share: float = 0.0
## A shaft drum's height range, metres.
var drum_min: float = 0.0
var drum_max: float = 0.0
## The groove at a drum joint: its depth into the shaft and its half height, metres.
var groove_depth: float = 0.0
var groove_half: float = 0.0
## How much narrower the shaft is at its top than its foot, as a share of the radius.
var entasis: float = 0.0
## A column's capital, the flare from the shaft to the abacus: its height, metres, and its top's
## radius against the shaft's.
var capital_height: float = 0.0
var capital_share: float = 0.0
## A column's square abacus, where the arches spring: its height, metres, and its half width
## against the radius. An arcade's arch ring is as deep as the abacus is half wide.
var abacus_height: float = 0.0
var abacus_share: float = 0.0
## The sides of a column's round: an even whole number.
var sides: float = 0.0
## How far a column's plinth is sunk into the ground, metres.
var sink: float = 0.0
## How far an arcade's bay strays from the even width, as a share of it.
var bay_spread: float = 0.0


## Returns the field names, in file order.
static func fields() -> Array[StringName]:
	return [&"voussoir_width", &"joint_jitter", &"ring_depth", &"keystone_share", &"keystone_rise_min",
			&"keystone_rise_max", &"keystone_proud", &"proud_min", &"proud_max", &"soffit_segments", &"bevel",
			&"clear_least", &"rise_tolerance", &"plinth_height", &"plinth_share", &"base_height",
			&"base_share", &"drum_min", &"drum_max", &"groove_depth", &"groove_half", &"entasis",
			&"capital_height", &"capital_share", &"abacus_height", &"abacus_share", &"sides", &"sink",
			&"bay_spread"] as Array[StringName]


## Builds knobs from row `row_name`'s object `row`, appending one line to `problems` for each
## missing, non-number, out-of-range or unknown field, and each rule above that fails. Returns null
## when any line was added.
static func from_dict(row: Dictionary, row_name: StringName, problems: PackedStringArray) -> PlaceKitArchKnobs:
	var before: int = problems.size()
	var knobs: PlaceKitArchKnobs = new()
	var head: String = "place_kit_arch_knobs: row '%s':" % row_name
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
	if knobs.soffit_segments != floorf(knobs.soffit_segments):
		problems.append("%s 'soffit_segments' is not a whole number" % head)
	if knobs.sides != floorf(knobs.sides) or knobs.sides < 4.0 or fmod(knobs.sides, 2.0) != 0.0:
		problems.append("%s 'sides' is not an even whole number from 4" % head)
	if knobs.keystone_share < 1.0:
		problems.append("%s 'keystone_share' is under 1" % head)
	if knobs.joint_jitter >= 0.5:
		problems.append("%s 'joint_jitter' is not under 0.5" % head)
	if knobs.base_share < 1.0 or knobs.capital_share < 1.0:
		problems.append("%s 'base_share' or 'capital_share' is under 1" % head)
	if 2.0 * knobs.groove_half >= knobs.drum_min:
		problems.append("%s 'groove_half' leaves a drum no face" % head)
	if 2.0 * knobs.bevel >= knobs.ring_depth:
		problems.append("%s 'bevel' is not under half 'ring_depth'" % head)
	return knobs if problems.size() == before else null


## Reads row `row_name` of the file at `path`, appending a line to `problems` for each fault.
## Returns null when there was any.
static func read_file(path: String, row_name: StringName, problems: PackedStringArray) -> PlaceKitArchKnobs:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_arch_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_arch_knobs: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("place_kit_arch_knobs: %s is not an object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_arch_knobs: %s is not schema %d" % [path, SCHEMA])
		return null
	var rows: Variant = (top as Dictionary).get("rows")
	if typeof(rows) != TYPE_DICTIONARY or typeof((rows as Dictionary).get(String(row_name))) != TYPE_DICTIONARY:
		problems.append("place_kit_arch_knobs: %s has no row '%s'" % [path, row_name])
		return null
	return from_dict((rows as Dictionary)[String(row_name)], row_name, problems)
