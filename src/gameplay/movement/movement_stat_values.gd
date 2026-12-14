## The values of Movement's own stat rows (`movement_stats.json`, sealed as Heroes and party's
## `StatDef`, heroes-and-party story 004; ADR-0018 Decision 3), read at Boot
## stage 9 (party movement story 015). Two uses: `base_of(party_walk_speed)` is Movement's
## `walk_speed_base` for good (formula 7's `bob_scale`; story 012b lead ruling 1), and
## `stat_value` answers Movement's `stats` with each row's constant base held to its limits in its
## step (formula 1 with no modifiers), a
## stand-in for Heroes and party's `PartyStats` until that module exists (no modifiers: H&P rule 12
## with none applied). Holds the rows only; pure. It extends `PartyStats` so App can hand it to
## Movement (heroes-and-party story 003); every other `PartyStats` method answers the neutral value
## (0, false, `WHOLE`, `NO_PARTY`) and logs one fault a call, because no caller should reach it.
## Heroes-and-party story 021 ends the `stat_value` role.
##
## Example:
## [codeblock]
## var values: MovementStatValues = MovementStatValues.new(catalog.records(&"movement_stats"), logger)
## var base: float = values.base_of(MovementSchema.WALK_SPEED)   # 5.0
## [/codeblock]
class_name MovementStatValues
extends PartyStats

const _TAG: StringName = &"movement"

var _rows: Dictionary[StringName, StatDef] = {}
var _faulted: Dictionary[StringName, bool] = {}
var _logger: Log


## `rows` are the sealed `StatDef` records; `logger` takes one fault per unknown stat.
func _init(rows: Array, logger: Log) -> void:
	_logger = logger
	for row: StatDef in rows:
		_rows[row.stat_name] = row


## The final value of `stat_name`: its row's `base_value` held to `lowest` and `highest`; the same
## for every bearer. 0.0 and one fault (the first time) for a stat no row names.
func stat_value(_bearer: BearerId, stat_name: StringName) -> float:
	var row: StatDef = _row(stat_name)
	if row == null:
		return 0.0
	return row.value_of(clampi(row.base_steps, row.lowest_steps, row.highest_steps))


## The row's `base_value` as written; 0.0 and one fault (the first time) for an unknown stat.
func base_of(stat_name: StringName) -> float:
	var row: StatDef = _row(stat_name)
	return 0.0 if row == null else row.base_value


## Stand-in: false and one fault.
func is_announcing() -> bool:
	_stand_in(&"is_announcing")
	return false


## Stand-in: false and one fault; `out` is cleared.
func list_stat(_bearer: BearerId, _stat_name: StringName, out: StatListing) -> bool:
	out.clear()
	_stand_in(&"list_stat")
	return false


## Stand-in: 0 and one fault.
func edge_of(_slot: int, _attribute: StringName) -> int:
	_stand_in(&"edge_of")
	return 0


## Stand-in: 0 and one fault.
func natural_of(_slot: int, _attribute: StringName) -> int:
	_stand_in(&"natural_of")
	return 0


## Stand-in: 0 and one fault.
func health_of(_slot: int) -> int:
	_stand_in(&"health_of")
	return 0


## Stand-in: 0 and one fault.
func mana_of(_slot: int) -> int:
	_stand_in(&"mana_of")
	return 0


## Stand-in: `WHOLE` and one fault.
func band_of(_slot: int) -> PartyStats.Band:
	_stand_in(&"band_of")
	return PartyStats.Band.WHOLE


## Stand-in: false and one fault.
func is_down(_slot: int) -> bool:
	_stand_in(&"is_down")
	return false


## Stand-in: `NO_PARTY` and one fault.
func party_state() -> PartyStats.PartyState:
	_stand_in(&"party_state")
	return PartyStats.PartyState.NO_PARTY


## Stand-in: false and one fault; `out` is cleared.
func hero_of(_slot: int, out: HeroRecord) -> bool:
	out.clear()
	_stand_in(&"hero_of")
	return false


## Stand-in: nothing made, false and one fault; `out` is cleared (not accepted).
func apply(_changes: Array[ModifierChange], out: ChangeAnswer) -> bool:
	out.clear()
	_stand_in(&"apply")
	return false


## Stand-in: false and one fault.
func add_creature_bearer(_id: BearerId, _bases: Dictionary[StringName, float]) -> bool:
	_stand_in(&"add_creature_bearer")
	return false


## Stand-in: false and one fault.
func remove_creature_bearer(_id: BearerId) -> bool:
	_stand_in(&"remove_creature_bearer")
	return false


func _stand_in(method: StringName) -> void:
	_logger.fault(_TAG, "MovementStatValues stands in for PartyStats and has no %s" % method)


func _row(stat_name: StringName) -> StatDef:
	var row: StatDef = _rows.get(stat_name, null)
	if row == null and not _faulted.has(stat_name):
		_faulted[stat_name] = true
		_logger.fault(_TAG, "no movement stat row is called %s" % stat_name)
	return row
