## The checks on `world_nav_classes.json` that refuse the file whole (ADR-0010 Decision 12; ADR-0007
## Decisions 2 and 5; world queries stories 029 and 029b). The file's order is the class index, so
## a dropped row would shift every later class: the table is declared `RowSpec.whole_file()`, so the
## catalog refuses the file on a missing or unknown field, a wrong-kind value or a repeated name,
## and these checks refuse it on the rest.
##
## - `check_row`, the table's row check: a radius, height or climb that is not a whole number of
##   0.125 m (`x / 0.125 == floor(x / 0.125)`, exact because 0.125 is a power of two), a radius or
##   height not above 0, a climb below 0, a slope not between 0 and 90 degrees.
## - `check_list`, a cross-file check: no rows, or radius and height not rising strictly. Silent
##   when the file was already refused (`DataView.table_refused`), so one fault is reported a file.
##
## Holds no state between calls; safe to share between loads. Not thread-safe (CheckSink is not).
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

var _table: StringName


## Makes the checks for the table `table_id` (named in cross-file faults).
func _init(table_id: StringName) -> void:
	_table = table_id


## Returns true when `x` is a whole number of `STEP`, by ADR-0010's test.
static func on_grid(x: float) -> bool:
	return x / STEP == floorf(x / STEP)


## The row check: refuses the file on the row's first fault, naming the row and the field.
func check_row(row: Dictionary, out: CheckSink) -> void:
	var label: String = String(row["name"])
	for field: StringName in [&"agent_radius", &"agent_height", &"agent_max_climb"]:
		var x: float = row[field]
		if not on_grid(x):
			out.refuse_file("%s.%s" % [label, field], "a whole number of %s m" % STEP, x)
			return
	for field: StringName in [&"agent_radius", &"agent_height"]:
		if float(row[field]) <= 0.0:
			out.refuse_file("%s.%s" % [label, field], "above 0", row[field])
			return
	if float(row["agent_max_climb"]) < 0.0:
		out.refuse_file("%s.agent_max_climb" % label, "at least 0", row["agent_max_climb"])
		return
	var slope: float = row["agent_max_slope"]
	if slope <= 0.0 or slope >= SLOPE_LIMIT:
		out.refuse_file("%s.agent_max_slope" % label, "above 0 and below %s" % SLOPE_LIMIT, slope)


## The cross-file check: refuses the file when it has no rows, or a class's radius or height is not
## above the class before it. Silent when the file was already refused.
func check_list(view: DataView, out: CheckSink) -> void:
	if view.table_refused(_table):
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
