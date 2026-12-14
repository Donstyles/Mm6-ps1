## Test double for `CreatureWork` (creature behaviour story 106): lists the creatures given time, a
## think and a move since the last `clear_frame`, so a test can read each one's tier in that frame.
## A think asks the path queue for a path when the creature stands within `notice` metres of the
## party's feet and has no request waiting (a creature that noticed the party goes to it); it moves
## nobody, so every creature keeps its placement.
##
## Example:
## [codeblock]
## var work: CountingCreatureWork = CountingCreatureWork.new(paths, creatures, party, 12.0)
## frame.step_w2(clocks)
## var thinks: int = work.thought_now.size()
## [/codeblock]
class_name CountingCreatureWork
extends CreatureWork

## Creatures given time, thinks and moves since the last `clear_frame`, in order.
var timed_now: Array[BearerId] = []
var thought_now: Array[BearerId] = []
var moved_now: Array[BearerId] = []
## Thinks given since this was made.
var thinks: int = 0

var _paths: ServingActivityPaths
var _creatures: ActivityCreatureView
var _party: PartyBodyView
var _notice: float = 0.0


## `paths`: the queue a think asks; `creatures` and `party`: where the feet are; `notice`: how near
## the party, in metres, a creature asks for a path.
func _init(paths: ServingActivityPaths, creatures: ActivityCreatureView, party: PartyBodyView,
		notice: float) -> void:
	_paths = paths
	_creatures = creatures
	_party = party
	_notice = notice


## Empties the three lists.
func clear_frame() -> void:
	timed_now.clear()
	thought_now.clear()
	moved_now.clear()


func count_time(id: BearerId, _world_step: float) -> void:
	timed_now.append(id)


func think(id: BearerId) -> void:
	thinks += 1
	thought_now.append(id)
	if _paths.is_waiting(id):
		return
	if _creatures.feet_of(id).distance_to(_party.feet()) <= _notice:
		_paths.ask(id)


func move(id: BearerId, _world_step: float) -> void:
	moved_now.append(id)
