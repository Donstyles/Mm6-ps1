## One entry of the stat catalogue (GDD rule 12; ADR-0018 Decision 3, "The catalogue"; ADR-0007's
## TR-party-008 row): a row of any module's `<slug>_stats.json`, checked by `StatRows` and sealed
## here after Boot (ADR-0007 Decision 7). Known by `stat_name` and `bearer` together.
##
## Formula 1 works a stat in whole steps: a `hundredths` stat is held as hundredths (5.00 is 500).
## The written values are kept as written; their step counts (`base_steps`, `per_edge_steps`,
## `lowest_steps`, `highest_steps`) are worked out once, here, with a true half step rounded up
## (5.005 is 501 hundredths).
##
## Example:
## [codeblock]
## var defs: Array[StatDef] = []
## defs.assign(catalog.records(MovementSchema.STATS_FILE_ID))
## party.register_stats(defs)
## [/codeblock]
class_name StatDef
extends RefCounted

## The step word of a stat worked in whole numbers.
const WHOLE: StringName = &"whole"
## The step word of a stat worked in hundredths (formula 1).
const HUNDREDTHS: StringName = &"hundredths"
## Steps in one unit of a `hundredths` stat.
const HUNDREDTHS_PER_UNIT: int = 100
# A step count read from a float lies a few units in the last place off the written decimal
# (1.005 x 100 is 100.49999999999999). This allowance, far below any digit a data file writes and
# far above that error over the fields' 0 to 1000 range, lets a written half step round up. It is
# arithmetic, not a tuning value.
const _HALF_STEP_SLACK: float = 0.000001

## The stat's name, from the row's `name` (no field named `name`: ADR-0007 D7).
var stat_name: StringName:
	set(value):
		if _write_ok(&"stat_name"):
			stat_name = value
## The kind of bearer: `hero`, `party` or `creature` (rule 12).
var bearer: StringName:
	set(value):
		if _write_ok(&"bearer"):
			bearer = value
## How the base is found: `natural`, `constant`, `per_edge`, `calling` or `creature` (ADR-0018 D3).
var base: StringName:
	set(value):
		if _write_ok(&"base"):
			base = value
## The base when `base` is `constant`, as written.
var base_value: float:
	set(value):
		if _write_ok(&"base_value"):
			base_value = value
## The amount per point of edge when `base` is `per_edge`, as written; 0 otherwise.
var per_edge: float:
	set(value):
		if _write_ok(&"per_edge"):
			per_edge = value
## The attribute whose edge a `per_edge` base reads; `&""` otherwise.
var attribute: StringName:
	set(value):
		if _write_ok(&"attribute"):
			attribute = value
## The lowest final value, as written.
var lowest: float:
	set(value):
		if _write_ok(&"lowest"):
			lowest = value
## The highest final value, as written.
var highest: float:
	set(value):
		if _write_ok(&"highest"):
			highest = value
## The step word: `whole` or `hundredths` (rule 12).
var step: StringName:
	set(value):
		if _write_ok(&"step"):
			step = value
## The tier, 0 to 3 (rule 12).
var tier: int:
	set(value):
		if _write_ok(&"tier"):
			tier = value
## The owning module.
var owner: StringName:
	set(value):
		if _write_ok(&"owner"):
			owner = value
## `base_value` in steps.
var base_steps: int:
	set(value):
		if _write_ok(&"base_steps"):
			base_steps = value
## `per_edge` in steps.
var per_edge_steps: int:
	set(value):
		if _write_ok(&"per_edge_steps"):
			per_edge_steps = value
## `lowest` in steps.
var lowest_steps: int:
	set(value):
		if _write_ok(&"lowest_steps"):
			lowest_steps = value
## `highest` in steps.
var highest_steps: int:
	set(value):
		if _write_ok(&"highest_steps"):
			highest_steps = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("StatDef: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a row `StatRows` checked; checks nothing. `per_edge` and
## `attribute` absent read as `StatRows`' defaults (0 and none).
static func from_row(row: Dictionary) -> StatDef:
	var record: StatDef = StatDef.new()
	record.stat_name = StringName(row["name"])
	record.bearer = StringName(row["bearer"])
	record.base = StringName(row["base"])
	record.base_value = float(row["base_value"])
	record.per_edge = float(row.get("per_edge", StatRows.NO_PER_EDGE))
	record.attribute = StringName(row.get("attribute", StatRows.NO_ATTRIBUTE))
	record.lowest = float(row["lowest"])
	record.highest = float(row["highest"])
	record.step = StringName(row["step"])
	record.tier = int(row["tier"])
	record.owner = StringName(row["owner"])
	record.base_steps = to_steps(record.base_value, record.step)
	record.per_edge_steps = to_steps(record.per_edge, record.step)
	record.lowest_steps = to_steps(record.lowest, record.step)
	record.highest_steps = to_steps(record.highest, record.step)
	record._sealed = true
	return record


## `value` in steps of `step_word`, a half step rounded up (formula 1). Example: 5.005 in
## `hundredths` is 501; 7.0 in `whole` is 7. The fields' range (0 to 1000, `StatRows`) keeps the
## result far inside an `int`.
static func to_steps(value: float, step_word: StringName) -> int:
	var scale: int = HUNDREDTHS_PER_UNIT if step_word == HUNDREDTHS else 1
	return floori(value * scale + 0.5 + _HALF_STEP_SLACK)


## The step as a number: 0.01 for `hundredths`, 1.0 for `whole`.
func step_size() -> float:
	return 1.0 / steps_per_unit()


## Steps in one unit: 100 for `hundredths`, 1 for `whole`.
func steps_per_unit() -> int:
	return HUNDREDTHS_PER_UNIT if step == HUNDREDTHS else 1


## A step count as the value a reader is given. Example: 650 hundredths is 6.5.
func value_of(steps: int) -> float:
	return float(steps) / steps_per_unit()


## Returns true once the record is sealed.
func is_sealed() -> bool:
	return _sealed


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("StatDef is read-only: %s" % field)
	return not _sealed
