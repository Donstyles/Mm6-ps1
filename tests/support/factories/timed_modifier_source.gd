## A test source of one timed modifier (Heroes and party story 014; GDD rule 18, AC-20): it puts a
## flat modifier on a hero's stat through `PartyStats.apply` and takes it off once its own count of
## `clocks.world_step()` reaches `duration`. The source times its modifier, as Conditions or a
## blessing will; Heroes and party keeps no clock. Register `step` as a frame step (`w3_conditions`,
## where Conditions ticks).
##
## Example:
## [codeblock]
## var source: TimedModifierSource = TimedModifierSource.new(party, 0, &"brawn", 5.0, 10.0)
## source.start()                         # +5 Brawn on slot 0
## loop.add_step(&"w3_conditions", source.step)
## [/codeblock]
class_name TimedModifierSource
extends RefCounted

## The source system the modifier names (rule 17).
const SOURCE_SYSTEM: StringName = &"test_timer"
## The source item.
const SOURCE_ITEM: StringName = &"timed_blessing"
## The label key the modifier carries (rule 17).
const LABEL: StringName = &"party.test.timed"

var _stats: PartyStats
var _slot: int
var _stat_name: StringName
var _value: float
var _duration: float
var _elapsed: float = 0.0
var _on: bool = false
var _answer: ChangeAnswer = ChangeAnswer.new()


## A source of `value` (flat) on `stat_name` of the hero in `slot`, for `duration` world seconds.
func _init(stats: PartyStats, slot: int, stat_name: StringName, value: float, duration: float) -> void:
	_stats = stats
	_slot = slot
	_stat_name = stat_name
	_value = value
	_duration = duration


## Puts the modifier on and starts the count at 0; true when H&P accepted it.
func start() -> bool:
	_elapsed = 0.0
	_on = _send(ModifierChange.Op.ADD)
	return _on


## The frame step: adds this frame's world step; once the count reaches `duration`, takes the
## modifier off. Reads time only from `clocks` (ADR-0004 Decision 2).
func step(clocks: ClockView) -> void:
	if not _on:
		return
	_elapsed += clocks.world_step()
	if _elapsed >= _duration:
		_on = not _send(ModifierChange.Op.REMOVE)


## True while the modifier is on.
func is_on() -> bool:
	return _on


## World seconds counted since `start`.
func elapsed() -> float:
	return _elapsed


func _send(op: ModifierChange.Op) -> bool:
	var change: ModifierChange = ModifierChange.new()
	change.op = op
	change.bearer = BearerId.hero(_slot)
	change.stat_name = _stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = _value
	change.source_system = SOURCE_SYSTEM
	change.source_item = SOURCE_ITEM
	change.label = LABEL
	var changes: Array[ModifierChange] = [change]
	return _stats.apply(changes, _answer)
