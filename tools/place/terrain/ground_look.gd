## How each ground kind is drawn (place pipeline story 029, lead rulings 2 and 10 to 12): the rows
## of `tools/place/data/place_ground_look.json`, one a kind of `world_ground_kinds.json`, each a
## texture's path and the metres one repeat of it covers; the tiles carry their own colour. A bake
## tool's data, kept out of the folder Boot's data catalog scans. The rows' order is the order
## tiles are laid in where kinds meet: an earlier row lies under a later one (`PlaceGroundBlend`).
##
## The file is `{"schema": 1, "rows": [{"kind": "grass", "texture": "res://...png",
## "tile_metres": 2.5}, ...]}`; every field of a row is required.
##
## Example: `var look := PlaceGroundLook.read_file(PlaceGroundLook.FILE, problems)`, then
## `look.problems_for(mesh.kinds_used())` names each kind with no row or no texture file.
class_name PlaceGroundLook
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_ground_look.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## The fields of a row, in file order.
const FIELDS: Array[String] = ["kind", "texture", "tile_metres"]

var _kinds: Array[StringName] = []
var _textures: Dictionary[StringName, String] = {}
var _metres: Dictionary[StringName, float] = {}


## Returns the kinds with a row, in file order.
func kinds() -> Array[StringName]:
	return _kinds.duplicate()


## Returns true when `kind` has a row.
func has_kind(kind: StringName) -> bool:
	return _textures.has(kind)


## Returns the place of `kind`'s row in the file, from 0, or -1 for none: a lower row lies under.
func order(kind: StringName) -> int:
	return _kinds.find(kind)


## Returns the path of `kind`'s texture, or "" for a kind with no row.
func texture(kind: StringName) -> String:
	return _textures.get(kind, "")


## Returns the metres one repeat of `kind`'s texture covers, or 0 for a kind with no row.
func tile_metres(kind: StringName) -> float:
	return _metres.get(kind, 0.0)


## Returns one line for each of `used` with no row, or whose row's texture file is missing, naming
## the kind: what fails a bake (lead ruling 2; there is no flat-colour stand-in).
func problems_for(used: Array[StringName]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for kind: StringName in used:
		if not has_kind(kind):
			out.append("ground kind '%s' has no row in place_ground_look.json" % kind)
		elif not FileAccess.file_exists(texture(kind)):
			out.append("ground kind '%s': its texture file %s is missing" % [kind, texture(kind)])
	return out


## Builds the table from the file's `rows`, appending one line to `problems` for each faulty row.
## Returns null when any line was added.
static func from_rows(rows: Array, problems: PackedStringArray) -> PlaceGroundLook:
	var before: int = problems.size()
	var look: PlaceGroundLook = new()
	for n: int in rows.size():
		if typeof(rows[n]) != TYPE_DICTIONARY:
			problems.append("ground_look: row %d is not an object" % n)
			continue
		var row: Dictionary = rows[n]
		var whole: bool = true
		for field: String in FIELDS:
			if not row.has(field):
				problems.append("ground_look: row %d has no '%s'" % [n, field])
				whole = false
		for key: Variant in row:
			if not FIELDS.has(str(key)):
				problems.append("ground_look: row %d: '%s' is not a field" % [n, key])
				whole = false
		if not whole:
			continue
		if typeof(row["kind"]) != TYPE_STRING or (row["kind"] as String).is_empty():
			problems.append("ground_look: row %d: 'kind' is not a name" % n)
			continue
		var kind: StringName = StringName(row["kind"] as String)
		if look.has_kind(kind):
			problems.append("ground_look: kind '%s' has two rows" % kind)
			continue
		if typeof(row["texture"]) != TYPE_STRING or (row["texture"] as String).is_empty():
			problems.append("ground_look: kind '%s': 'texture' is not a path" % kind)
			continue
		var metres: Variant = row["tile_metres"]
		if (typeof(metres) != TYPE_FLOAT and typeof(metres) != TYPE_INT) or float(metres) <= 0.0:
			problems.append("ground_look: kind '%s': 'tile_metres' is not a number above 0" % kind)
			continue
		look._kinds.append(kind)
		look._textures[kind] = row["texture"]
		look._metres[kind] = float(metres)
	return look if problems.size() == before else null


## Reads the file at `path`, appending a line to `problems` for each fault. Returns null when
## there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceGroundLook:
	if not FileAccess.file_exists(path):
		problems.append("ground_look: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("ground_look: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("rows")) != TYPE_ARRAY:
		problems.append("ground_look: %s has no 'rows' list" % path)
		return null
	if (top as Dictionary).get("schema") != float(SCHEMA) and (top as Dictionary).get("schema") != SCHEMA:
		problems.append("ground_look: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_rows((top as Dictionary)["rows"], problems)
