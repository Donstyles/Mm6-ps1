## The heroes' half of Heroes and party's one state store (ADR-0018 Guideline 2; GDD rule 2): per
## slot, rule 2's record (name, calling, portrait set, voice set) and the two pools, each with
## whether it has been set. Natural values are the `ModifierBook`'s bases; this table is held by the
## book (`ModifierBook.heroes()`), so the module keeps one store. Only `HeroesAndParty` writes it.
## Slots are 0 to 3 (ADR-0006 Decision 2).
##
## Example:
## [codeblock]
## var table: HeroesTable = book.heroes()
## table.put(0, "Aldith", &"warden", &"aldith", &"voice_a")
## table.has_hero(0)    # true
## table.health_set(0)  # false until the building step fills it
## [/codeblock]
class_name HeroesTable
extends RefCounted

var _records: Array[HeroRecord] = []
var _health: Array[int] = []
var _mana: Array[int] = []
var _health_set: Array[bool] = []
var _mana_set: Array[bool] = []
var _held: Array[bool] = []


## An empty table: no hero in any slot.
func _init() -> void:
	for slot: int in BearerId.HERO_SLOTS:
		var record: HeroRecord = HeroRecord.new()
		record.slot = slot
		_records.append(record)
		_health.append(0)
		_mana.append(0)
		_health_set.append(false)
		_mana_set.append(false)
		_held.append(false)


## True when `slot` is 0 to 3.
static func is_slot(slot: int) -> bool:
	return slot >= 0 and slot < BearerId.HERO_SLOTS


## Puts rule 2's record in `slot`, its pools unset. False, nothing changed, for a slot outside 0
## to 3.
func put(slot: int, name_text: String, calling: StringName, portrait_set: StringName, voice_set: StringName) -> bool:
	if not is_slot(slot):
		return false
	var record: HeroRecord = _records[slot]
	record.slot = slot
	record.name_text = name_text
	record.calling = calling
	record.portrait_set = portrait_set
	record.voice_set = voice_set
	_health[slot] = 0
	_mana[slot] = 0
	_health_set[slot] = false
	_mana_set[slot] = false
	_held[slot] = true
	return true


## True when `slot` holds a hero.
func has_hero(slot: int) -> bool:
	return is_slot(slot) and _held[slot]


## How many slots hold a hero.
func hero_count() -> int:
	return _held.count(true)


## Clears and fills `out` with the record in `slot`. False, `out` cleared, when there is none.
func copy_record(slot: int, out: HeroRecord) -> bool:
	out.clear()
	if not has_hero(slot):
		return false
	var record: HeroRecord = _records[slot]
	out.slot = record.slot
	out.name_text = record.name_text
	out.calling = record.calling
	out.portrait_set = record.portrait_set
	out.voice_set = record.voice_set
	return true


## The calling of the hero in `slot`; `&""` when there is none.
func calling_of(slot: int) -> StringName:
	return _records[slot].calling if has_hero(slot) else &""


## The health of the hero in `slot`; 0 when there is none or it is unset.
func health(slot: int) -> int:
	return _health[slot] if has_hero(slot) else 0


## The mana of the hero in `slot`; 0 when there is none or it is unset.
func mana(slot: int) -> int:
	return _mana[slot] if has_hero(slot) else 0


## True once the hero's health has been set.
func health_set(slot: int) -> bool:
	return has_hero(slot) and _health_set[slot]


## True once the hero's mana has been set.
func mana_set(slot: int) -> bool:
	return has_hero(slot) and _mana_set[slot]


## Sets the hero's health; the caller holds it to its limit. False when there is no hero.
func set_health(slot: int, value: int) -> bool:
	if not has_hero(slot):
		return false
	_health[slot] = value
	_health_set[slot] = true
	return true


## Sets the hero's mana; the caller holds it to its limit. False when there is no hero.
func set_mana(slot: int, value: int) -> bool:
	if not has_hero(slot):
		return false
	_mana[slot] = value
	_mana_set[slot] = true
	return true


## Empties every slot in place.
func clear() -> void:
	for slot: int in BearerId.HERO_SLOTS:
		_records[slot].clear()
		_records[slot].slot = slot
		_health[slot] = 0
		_mana[slot] = 0
		_health_set[slot] = false
		_mana_set[slot] = false
		_held[slot] = false
