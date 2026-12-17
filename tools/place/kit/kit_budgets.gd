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
## **Plants** (story 031 lead ruling 3). Beside `budgets` the file carries `plants`:
## `{"cards_per_plant_max": {"<plant kind>": <whole number>}, "cards_per_cell_max": <whole number>,
## "overdraw_depth_max": <whole number>, "overdraw_rays": [<columns>, <rows>], "eye_height": <metres>}`,
## every field required, every number above 0. They are proposed and tuned from the first real
## place; counts block. `read_file` reads them; budgets made by `from_dict` alone carry none.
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
var _plant_cards: Dictionary[StringName, int] = {}
var _cards_per_cell_max: int = 0
var _overdraw_depth_max: int = 0
var _overdraw_rays: Vector2i = Vector2i.ZERO
var _eye_height: float = 0.0


## Returns the most cards one plant of kind `kind` may make, or -1 when the kind has no budget.
func plant_cards_max(kind: StringName) -> int:
	return _plant_cards.get(kind, -1)


## Returns the most cards one bake cell may hold; 0 when the plant figures were not read.
func cards_per_cell_max() -> int:
	return _cards_per_cell_max


## Returns the most cards one ray of the overdraw estimate may cross before its first solid hit.
func overdraw_depth_max() -> int:
	return _overdraw_depth_max


## Returns the overdraw estimate's rays an eye, as columns by rows.
func overdraw_rays() -> Vector2i:
	return _overdraw_rays


## Returns the height in metres an eye stands above a mark or a route point in the estimate.
func eye_height() -> float:
	return _eye_height


## Returns "" when plant `plant_name` of `kind` made at most its kind's cards with `count`;
## otherwise the line that fails the bake, naming the plant and its count.
func plant_over(kind: StringName, plant_name: StringName, count: int) -> String:
	var most: int = plant_cards_max(kind)
	if most < 0:
		return "plant '%s': %d cards, and plant kind '%s' has no cards_per_plant_max" % [plant_name, count, kind]
	if count <= most:
		return ""
	return "plant '%s' (%s): %d cards, over its cards_per_plant_max of %d" % [plant_name, kind, count, most]


## Reads the file's `plants` object into these budgets, appending one line to `problems` for each
## missing or bad field. Returns true when none was added.
func set_plants(plants: Variant, problems: PackedStringArray) -> bool:
	var before: int = problems.size()
	if typeof(plants) != TYPE_DICTIONARY:
		problems.append("place_kit_budgets: no 'plants' object")
		return false
	var rows: Dictionary = plants
	var kinds: Variant = rows.get("cards_per_plant_max")
	if typeof(kinds) != TYPE_DICTIONARY:
		problems.append("place_kit_budgets: plants 'cards_per_plant_max' is missing or not an object")
	else:
		for kind: Variant in kinds:
			if _whole_above_zero((kinds as Dictionary)[kind]):
				_plant_cards[StringName(str(kind))] = int((kinds as Dictionary)[kind])
			else:
				problems.append("place_kit_budgets: plants 'cards_per_plant_max' '%s' is not a whole number above 0" % kind)
	for field: String in ["cards_per_cell_max", "overdraw_depth_max"]:
		if not _whole_above_zero(rows.get(field)):
			problems.append("place_kit_budgets: plants '%s' is missing or not a whole number above 0" % field)
	var rays: Variant = rows.get("overdraw_rays")
	if typeof(rays) != TYPE_ARRAY or (rays as Array).size() != 2 or not _whole_above_zero((rays as Array)[0]) \
			or not _whole_above_zero((rays as Array)[1]):
		problems.append("place_kit_budgets: plants 'overdraw_rays' is not [columns, rows], two whole numbers above 0")
	var eye: Variant = rows.get("eye_height")
	if (typeof(eye) != TYPE_FLOAT and typeof(eye) != TYPE_INT) or float(eye) <= 0.0:
		problems.append("place_kit_budgets: plants 'eye_height' is missing or not a number above 0")
	for key: Variant in rows:
		if not ["cards_per_plant_max", "cards_per_cell_max", "overdraw_depth_max", "overdraw_rays", "eye_height"].has(str(key)):
			problems.append("place_kit_budgets: plants '%s' is not a field" % key)
	if problems.size() != before:
		return false
	_cards_per_cell_max = int(rows["cards_per_cell_max"])
	_overdraw_depth_max = int(rows["overdraw_depth_max"])
	_overdraw_rays = Vector2i(int((rays as Array)[0]), int((rays as Array)[1]))
	_eye_height = float(eye)
	return true


static func _whole_above_zero(value: Variant) -> bool:
	return (typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT) and float(value) >= 1.0 \
			and float(value) == floorf(float(value))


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
	var budgets: PlaceKitBudgets = from_dict((top as Dictionary)["budgets"], problems)
	if budgets == null or not budgets.set_plants((top as Dictionary).get("plants"), problems):
		return null
	return budgets
