## The base of Movement's own stat rows (`movement_stats.json`, sealed as Heroes and party's
## `StatDef`, heroes-and-party story 004; ADR-0018 Decision 3), read at Boot stage 9 (party movement
## story 015). One use: `base_of(party_walk_speed)` is Movement's `walk_speed_base` for good (formula
## 7's `bob_scale`; story 012b lead ruling 1). Its stand-in role for `PartyStats` ended with
## heroes-and-party story 021: App hands Movement Heroes and party itself, so this is no
## `PartyStats` and answers no final value. Holds the rows only; pure.
##
## Example:
## [codeblock]
## var values: MovementStatValues = MovementStatValues.new(catalog.records(&"movement_stats"), logger)
## var base: float = values.base_of(MovementSchema.WALK_SPEED)   # 5.0
## [/codeblock]
class_name MovementStatValues
extends RefCounted

const _TAG: StringName = &"movement"

var _rows: Dictionary[StringName, StatDef] = {}
var _faulted: Dictionary[StringName, bool] = {}
var _logger: Log


## `rows` are the sealed `StatDef` records; `logger` takes one fault per unknown stat.
func _init(rows: Array, logger: Log) -> void:
	_logger = logger
	for row: StatDef in rows:
		_rows[row.stat_name] = row


## The row's `base_value` as written; 0.0 and one fault (the first time) for an unknown stat.
func base_of(stat_name: StringName) -> float:
	var row: StatDef = _rows.get(stat_name, null)
	if row == null and not _faulted.has(stat_name):
		_faulted[stat_name] = true
		_logger.fault(_TAG, "no movement stat row is called %s" % stat_name)
	return 0.0 if row == null else row.base_value
