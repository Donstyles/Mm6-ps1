## One row of `movement_stats.json` (ADR-0007's TR-party-008 row; ADR-0018 Decision 3): a stat
## Movement adds to Heroes and party's catalogue at stage 9. Heroes and party's `StatDef` does not
## exist yet; this sealed row carries the same fields until it does (Lead ruling needed: when
## `StatDef` is built, `MovementSchema` makes `StatDef` rows and this class goes).
##
## Example:
## [codeblock]
## for row: MovementStatRow in catalog.records(MovementSchema.STATS_FILE_ID):
## 	party.register_stat_row(row)
## [/codeblock]
class_name MovementStatRow
extends RefCounted

## The stat's name, such as `party_walk_speed`.
var name: StringName:
	set(value):
		if _write_ok(&"name"):
			name = value
## The kind of bearer: `hero`, `party` or `creature` (H&P rule 12).
var bearer: StringName:
	set(value):
		if _write_ok(&"bearer"):
			bearer = value
## How the base is found: `constant` here (ADR-0018 Decision 3).
var base: StringName:
	set(value):
		if _write_ok(&"base"):
			base = value
## The base when `base` is `constant`.
var base_value: float:
	set(value):
		if _write_ok(&"base_value"):
			base_value = value
## The lowest final value.
var lowest: float:
	set(value):
		if _write_ok(&"lowest"):
			lowest = value
## The highest final value.
var highest: float:
	set(value):
		if _write_ok(&"highest"):
			highest = value
## The step: `whole` or `hundredths` (H&P rule 12).
var step: StringName:
	set(value):
		if _write_ok(&"step"):
			step = value
## The tier, 0 to 3 (H&P rule 12).
var tier: int:
	set(value):
		if _write_ok(&"tier"):
			tier = value
## The owning module.
var owner: StringName:
	set(value):
		if _write_ok(&"owner"):
			owner = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("MovementStatRow: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed row from a checked stats row.
static func from_row(row: Dictionary) -> MovementStatRow:
	var record: MovementStatRow = MovementStatRow.new()
	record.name = row["name"]
	record.bearer = row["bearer"]
	record.base = row["base"]
	record.base_value = row["base_value"]
	record.lowest = row["lowest"]
	record.highest = row["highest"]
	record.step = row["step"]
	record.tier = row["tier"]
	record.owner = row["owner"]
	record._sealed = true
	return record


## The step as a number: 1.0 for `whole`, 0.01 for `hundredths`.
func step_size() -> float:
	return 0.01 if step == &"hundredths" else 1.0


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("MovementStatRow is read-only: %s" % field)
	return not _sealed
