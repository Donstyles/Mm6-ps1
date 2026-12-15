## The kit's triangle budgets (place pipeline story 041), read from
## `tools/place/data/place_kit_budgets.json` by `read_file`: how many triangles each kind of kit
## piece may make at NEAR detail. A bake tool's data, never read at Boot.
##
## The file is `{"schema": 1, "budgets": {"<kind>": {"triangles": <number>, "per": "<unit>"}}}`.
## Every kind in `KINDS` is required and no other; `triangles` must be a number above 0 and `per`
## one of `UNITS`. A piece's measure (`PlaceKitPiece.measure`) counts its units: square metres of face
## for a wall (each broad face counted), steps for a stair, tens of metres for a rampart, bays for an
## arcade (story 042), arch spans for a stone bridge (`bridge_arch_span`, each span held to it too) and
## tens of metres for a rope bridge (story 045), square metres of laid face for a stair's landings and plinths and for a
## terrace's earth (story 043), and 1 for a kind budgeted per piece (a gate's frame and each of its
## leaves, story 046, among them). A terrain's
## triangles are budgeted per bake cell (`terrain_cell`, story 024), held by `PlaceBuilder.terrain`.
## A rock mass is budgeted per piece (`rock_mass`) and a cliff face per ten metres of its line
## (`cliff_face`), both held by `PlaceRock` (story 028). A bad file adds one line a fault, naming the
## kind and field.
##
## Example: `var budgets := PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)`.
class_name PlaceKitBudgets
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_kit_budgets.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The units a budget may be counted in.
const UNITS: Array[StringName] = [&"piece", &"square_metre_of_face", &"step", &"ten_metres", &"bay",
		&"cell", &"span"]
## Every kind of kit piece the file must budget.
const KINDS: Array[StringName] = [&"wall", &"arch", &"column", &"stair_step", &"tower", &"keep",
		&"rampart", &"small_house", &"medium_house", &"large_house", &"bridge_arch_span", &"rope_bridge", &"arcade", &"landing", &"terrace",
		&"gate_frame", &"gate_lattice", &"portcullis", &"drawbridge", &"terrain_cell", &"rock_mass",
		&"cliff_face", &"lift", &"door", &"rotating_bridge", &"plate", &"lever", &"counterweight"]

var _triangles: Dictionary[StringName, float] = {}
var _per: Dictionary[StringName, StringName] = {}


## Returns the triangles kind `kind` may make per unit, or -1 when it has no budget.
func triangles_per(kind: StringName) -> float:
	return _triangles.get(kind, -1.0)


## Returns the unit kind `kind` is budgeted in, or "" when it has no budget.
func per(kind: StringName) -> StringName:
	return _per.get(kind, &"")


## Returns the most triangles a piece of `kind` measuring `units` may make: the budget times the
## units, or the budget alone for a kind budgeted per piece; -1 when the kind has no budget.
func limit(kind: StringName, units: float) -> int:
	if not _triangles.has(kind):
		return -1
	if _per[kind] == &"piece":
		return floori(_triangles[kind])
	return floori(_triangles[kind] * units)


## Returns "" when piece `piece_name` of `kind`, measuring `units`, made at most its budget with
## `count` triangles; otherwise the line that fails the bake, naming the piece and its count.
func over(kind: StringName, piece_name: StringName, count: int, units: float) -> String:
	var most: int = limit(kind, units)
	if most < 0:
		return "kit %s '%s': %d triangles, and kind '%s' has no budget" % [kind, piece_name, count, kind]
	if count <= most:
		return ""
	if _per[kind] == &"piece":
		return "kit %s '%s': %d triangles, over its budget of %d" % [kind, piece_name, count, most]
	return "kit %s '%s': %d triangles, over its budget of %d (%s per %s, %.2f of them)" % [kind,
			piece_name, count, most, _triangles[kind], String(_per[kind]).replace("_", " "), units]


## Builds budgets from the file's `budgets` object, appending one line to `problems` for each
## missing kind, bad field or unknown kind. Returns null when any line was added.
static func from_dict(rows: Dictionary, problems: PackedStringArray) -> PlaceKitBudgets:
	var before: int = problems.size()
	var budgets: PlaceKitBudgets = new()
	for kind: StringName in KINDS:
		var row: Variant = rows.get(String(kind))
		if typeof(row) != TYPE_DICTIONARY:
			problems.append("place_kit_budgets: '%s' is missing" % kind)
			continue
		var count: Variant = (row as Dictionary).get("triangles")
		if typeof(count) != TYPE_FLOAT and typeof(count) != TYPE_INT:
			problems.append("place_kit_budgets: '%s' 'triangles' is missing or not a number" % kind)
		elif float(count) <= 0.0:
			problems.append("place_kit_budgets: '%s' 'triangles' is %s, out of range" % [kind, count])
		var unit: Variant = (row as Dictionary).get("per")
		if typeof(unit) != TYPE_STRING or not UNITS.has(StringName(str(unit))):
			problems.append("place_kit_budgets: '%s' 'per' is not one of %s" % [kind, UNITS])
		for key: Variant in row:
			if not ["triangles", "per"].has(str(key)):
				problems.append("place_kit_budgets: '%s' '%s' is not a field" % [kind, key])
		if problems.size() == before:
			budgets._triangles[kind] = float(count)
			budgets._per[kind] = StringName(str(unit))
	for key: Variant in rows:
		if not KINDS.has(StringName(str(key))):
			problems.append("place_kit_budgets: '%s' is not a kind" % key)
	return budgets if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when there
## was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitBudgets:
	if not FileAccess.file_exists(path):
		problems.append("place_kit_budgets: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_kit_budgets: %s line %d: %s" % [path, json.get_error_line(),
				json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("budgets")) != TYPE_DICTIONARY:
		problems.append("place_kit_budgets: %s has no 'budgets' object" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("place_kit_budgets: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["budgets"], problems)
