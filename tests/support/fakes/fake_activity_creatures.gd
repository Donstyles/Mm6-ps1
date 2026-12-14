## Test double for `ActivityCreatureView` (creature behaviour story 102): each creature's record
## (place, facing, mind, meter, hand, health, the time of its last harm) and the parts of the quiet
## test, set by hand. A new creature stands quiet: Unaware, hand Free, on the ground, no mark.
## Counts the reads it answered; with `count_by_id`, each creature's too (`reads_of`, story 107).
##
## Example:
## [codeblock]
## var minds: FakeActivityCreatures = FakeActivityCreatures.new()
## minds.put(BearerId.for_creature(1), Vector3(0, 0, 0))
## minds.set_mind(BearerId.for_creature(1), &"hunting")
## [/codeblock]
class_name FakeActivityCreatures
extends ActivityCreatureView

## `harmed_at` in the record of a creature never harmed by the party.
const NOT_HARMED: float = -1.0

## How many reads of any kind were answered since the last `clear_counts`.
var reads: int = 0
## When true, each read is counted against its creature as well (`reads_of`). Off by default, so a
## timed run does not pay for the count.
var count_by_id: bool = false

var _reads_of: Dictionary[int, int] = {}

var _records: Dictionary[int, Dictionary] = {}


## Puts creature `id` at `feet`, quiet, with a full record of named figures.
func put(id: BearerId, feet: Vector3, facing: float = 0.0, health: float = 10.0) -> void:
	_records[id.creature] = {
		"feet": feet, "facing": facing, "mind": &"unaware", "meter": 0.0, "hand": &"free",
		"health": health, "on_ground": true, "mark": false, "reaches": false, "harmed_at": NOT_HARMED,
	}


## Moves creature `id`'s feet (its walk, or a test's hand).
func set_feet(id: BearerId, feet: Vector3) -> void:
	_records[id.creature]["feet"] = feet


## Sets the mind: `&"unaware"` is the only quiet one.
func set_mind(id: BearerId, mind: StringName) -> void:
	_records[id.creature]["mind"] = mind


## Sets the hand: `&"free"` is the only quiet one.
func set_hand(id: BearerId, hand: StringName) -> void:
	_records[id.creature]["hand"] = hand


## What the core's harm handler writes when a strike from the party lands (GDD rule 10; ADR-0020
## Decision 7), whatever the creature's tier: Hunting in that frame, its meter full, and the world
## time of the harm, from which its cry's `cry_delay` counts (story 104).
func harm(id: BearerId, world_time: float) -> void:
	_records[id.creature]["mind"] = &"hunting"
	_records[id.creature]["meter"] = 1.0
	_records[id.creature]["harmed_at"] = world_time


## Sets whether the creature stands on the ground.
func set_on_ground(id: BearerId, on_ground: bool) -> void:
	_records[id.creature]["on_ground"] = on_ground


## Sets whether the creature carries a mark with a running clock.
func set_mark(id: BearerId, marked: bool) -> void:
	_records[id.creature]["mark"] = marked


## Sets whether the creature holds an act whose reach covers the party now.
func set_reaches(id: BearerId, reaches: bool) -> void:
	_records[id.creature]["reaches"] = reaches


## A copy of creature `id`'s whole record, for comparing before and after.
func record_of(id: BearerId) -> Dictionary:
	return _records[id.creature].duplicate()


## Reads of any kind answered for creature `id` since the last `clear_counts`, counted while
## `count_by_id` is true.
func reads_of(id: BearerId) -> int:
	return _reads_of.get(id.creature, 0)


## Zeroes `reads` and every creature's `reads_of`.
func clear_counts() -> void:
	reads = 0
	_reads_of.clear()


func _count(id: BearerId) -> void:
	reads += 1
	if count_by_id:
		_reads_of[id.creature] = _reads_of.get(id.creature, 0) + 1


func feet_of(id: BearerId) -> Vector3:
	_count(id)
	return _records[id.creature]["feet"]


func is_unaware(id: BearerId) -> bool:
	_count(id)
	return _records[id.creature]["mind"] == &"unaware"


func is_hand_free(id: BearerId) -> bool:
	_count(id)
	return _records[id.creature]["hand"] == &"free"


func is_on_ground(id: BearerId) -> bool:
	_count(id)
	return _records[id.creature]["on_ground"]


func has_running_mark(id: BearerId) -> bool:
	_count(id)
	return _records[id.creature]["mark"]


func act_reaches_party(id: BearerId) -> bool:
	_count(id)
	return _records[id.creature]["reaches"]
