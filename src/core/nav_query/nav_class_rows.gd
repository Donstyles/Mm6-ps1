## The checks on `world_nav_classes.json` that refuse the file whole (ADR-0010 Decision 12; ADR-0007
## Decisions 2 and 5; world queries story 029). The file's order is the class index, so a dropped
## row would shift every later class: each fault refuses the file, never the row alone.
##
## - `check_row`, the table's row check: a missing field (the fields are declared `nullable()` so a
##   missing value reaches this check), a repeated name, a radius, height or climb that is not a
##   whole number of 0.125 m (`x / 0.125 == floor(x / 0.125)`, exact because 0.125 is a power of
##   two), a radius or height not above 0, a climb below 0, a slope not between 0 and 90 degrees.
## - `check_list`, a cross-file check: no rows, or radius and height not rising strictly.
##
## A row check sees one row at a time, so this object remembers, for the file being read, the
## names seen and whether it refused the file. The catalog runs every row check of a load before
## its cross-file checks; `check_list` forgets that memory, and a row check on a new `CheckSink`
## (a new read) starts afresh. One fault is reported a file: after a row refusal `check_list`
## says nothing. Made once per `CollisionSchema`; not thread-safe.
##
## Example (in a schema's `_init`):
##     var checks: NavClassRows = NavClassRows.new(&"world_nav_classes")
##     classes.check_row(checks.check_row)
##     check_across(checks.check_list)
class_name NavClassRows
extends RefCounted

## The grid every radius, height and climb sits on, in metres (ADR-0010 Decision 12).
const STEP: float = 0.125
## The steepest slope a class may name, in degrees, exclusive.
const SLOPE_LIMIT: float = 90.0
## The row's fields, in the file's order.
const FIELDS: Array[StringName] = [&"name", &"agent_radius", &"agent_height", &"agent_max_climb",
		&"agent_max_slope"]

var _table: StringName
var _sink_id: int = 0
var _rows_seen: int = 0
var _names: Dictionary[StringName, int] = {}
var _refused: bool = false


## Makes the checks for the table `table_id` (named in cross-file faults).
func _init(table_id: StringName) -> void:
	_table = table_id


## Returns true when `x` is a whole number of `STEP`, by ADR-0010's test.
static func on_grid(x: float) -> bool:
	return x / STEP == floorf(x / STEP)


## The row check: refuses the file on the row's first fault, naming the row and the field.
func check_row(row: Dictionary, out: CheckSink) -> void:
	if out.get_instance_id() != _sink_id:
		_forget()
		_sink_id = out.get_instance_id()
	_rows_seen += 1
	var label: String = String(row["name"]) if row.get("name_set", false) else "row %d" % _rows_seen
	for field: StringName in FIELDS:
		if not row.get(String(field) + "_set", false):
			_refuse(out, "%s.%s" % [label, field], "a value", "missing")
			return
	var name: StringName = row["name"]
	if _names.has(name):
		_refuse(out, "%s.name" % label, "a name not used before", "repeated (first in row %d)" % _names[name])
		return
	_names[name] = _rows_seen
	for field: StringName in [&"agent_radius", &"agent_height", &"agent_max_climb"]:
		var x: float = row[field]
		if not on_grid(x):
			_refuse(out, "%s.%s" % [label, field], "a whole number of %s m" % STEP, x)
			return
	for field: StringName in [&"agent_radius", &"agent_height"]:
		if float(row[field]) <= 0.0:
			_refuse(out, "%s.%s" % [label, field], "above 0", row[field])
			return
	if float(row["agent_max_climb"]) < 0.0:
		_refuse(out, "%s.agent_max_climb" % label, "at least 0", row["agent_max_climb"])
		return
	var slope: float = row["agent_max_slope"]
	if slope <= 0.0 or slope >= SLOPE_LIMIT:
		_refuse(out, "%s.agent_max_slope" % label, "above 0 and below %s" % SLOPE_LIMIT, slope)


## The cross-file check: refuses the file when it has no rows, or a class's radius or height is not
## above the class before it. Silent when a row check already refused the file; forgets the read.
func check_list(view: DataView, out: CheckSink) -> void:
	var refused: bool = _refused
	_forget()
	_sink_id = 0
	if refused:
		return
	var rows: Array[Dictionary] = view.rows_of_table(_table)
	if rows.is_empty():
		out.refuse_file("%s.rows" % _table, "at least one class", "no rows")
		return
	for i: int in range(1, rows.size()):
		var before: Dictionary = rows[i - 1]
		for field: StringName in [&"agent_radius", &"agent_height"]:
			if float(rows[i][field]) <= float(before[field]):
				out.refuse_file("%s.%s.%s" % [_table, rows[i]["name"], field],
						"above %s's %s" % [before["name"], before[field]], rows[i][field])
				return


func _refuse(out: CheckSink, key_path: String, expected: String, found: Variant) -> void:
	_refused = true
	out.refuse_file(key_path, expected, found)


func _forget() -> void:
	_rows_seen = 0
	_names.clear()
	_refused = false
