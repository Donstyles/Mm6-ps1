## The values of Movement's own stat rows (`movement_stats.json`; ADR-0018 Decision 3), read at Boot
## stage 9 (party movement story 015). Two uses: `base_of(party_walk_speed)` is Movement's
## `walk_speed_base` for good (formula 7's `bob_scale`; story 012b lead ruling 1), and
## `stat_value` answers Movement's `stats` with each row's constant base held to its limits, a
## stand-in for Heroes and party's `PartyStats` until that module exists (no modifiers: H&P rule 12
## with none applied). Holds the rows only; pure.
##
## Example:
## [codeblock]
## var values: MovementStatValues = MovementStatValues.new(catalog.records(&"movement_stats"), logger)
## var base: float = values.base_of(MovementSchema.WALK_SPEED)   # 5.0
## [/codeblock]
class_name MovementStatValues
extends RefCounted

const _TAG: StringName = &"movement"

var _rows: Dictionary[StringName, MovementStatRow] = {}
var _faulted: Dictionary[StringName, bool] = {}
var _logger: Log


## `rows` are the sealed `MovementStatRow` records; `logger` takes one fault per unknown stat.
func _init(rows: Array, logger: Log) -> void:
	_logger = logger
	for row: MovementStatRow in rows:
		_rows[row.name] = row


## The final value of `stat_name`: its row's `base_value` held to `lowest` and `highest`; the same
## for every bearer. 0.0 and one fault (the first time) for a stat no row names.
func stat_value(_bearer: BearerId, stat_name: StringName) -> float:
	var row: MovementStatRow = _row(stat_name)
	if row == null:
		return 0.0
	return clampf(row.base_value, row.lowest, row.highest)


## The row's `base_value` as written; 0.0 and one fault (the first time) for an unknown stat.
func base_of(stat_name: StringName) -> float:
	var row: MovementStatRow = _row(stat_name)
	return 0.0 if row == null else row.base_value


func _row(stat_name: StringName) -> MovementStatRow:
	var row: MovementStatRow = _rows.get(stat_name, null)
	if row == null and not _faulted.has(stat_name):
		_faulted[stat_name] = true
		_logger.fault(_TAG, "no movement stat row is called %s" % stat_name)
	return row
