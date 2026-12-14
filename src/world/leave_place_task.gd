## `LeavePlaceTask` (`&"leave_place"`; ADR-0008 Decision 4, Key Interfaces): leaves the held place,
## in a Loading's `leave_tasks` (run once). It never fails.
##
## - `begin()`: notes the held place and the destination; touches nothing.
## - Slice 1: no place held, `DONE`. Held but not played: `free_held(SILENT)` (Guideline 10: no
##   collect, no announcement, no store call), `DONE`. Played: announces
##   `place_change_began(from, to)`, `PROGRESSED`; owners of things that cross with the party
##   answer at the drain after `step_loading`, before slice 2.
## - Slice 2: World structure's `leave_held()`, one call with no query between (Guideline 9): the
##   collect step's `collect()`, then `area_left(from)`, then `free_held(TOLD)` (every RID freed,
##   then per cell `WorldState.cell_unloaded`, the last unloading the place, and `cell_unloaded`
##   announced); `DONE`.
## - `abandon()`: nothing. Abandoned between slices (closing), the place stays held and teardown
##   frees it.
##
## Not thread-safe: main thread only.
##
## Usage:
## [codeblock]
## flow.request_loading([world.leave_place_task(&"b")], [world.load_place_task(&"b")],
##         &"exploring", asker)
## [/codeblock]
class_name LeavePlaceTask
extends LoadingTask

var _world: WorldStructure
var _to_place: StringName
var _from_place: StringName = &""
var _announced: bool = false
var _done: bool = false


## A task that leaves `world`'s held place for `to_place` (`&""`: a load, destination not known).
func _init(world: WorldStructure, to_place: StringName) -> void:
	_world = world
	_to_place = to_place


## The task's name.
func task_id() -> StringName:
	return &"leave_place"


## Notes the held place and the destination; touches nothing.
func begin() -> void:
	_from_place = _world.held_place_name()
	_announced = false
	_done = false


## Slice 1 or slice 2 (see the class comment).
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	if _done:
		return LoadingTask.Status.DONE
	if not _announced:
		if _from_place == &"" and _world.live_rid_count() == 0:
			_done = true
			return LoadingTask.Status.DONE
		if not _world.held_played():
			_world.free_held(WorldStructure.FreeMode.SILENT)
			_done = true
			return LoadingTask.Status.DONE
		_announced = true
		_world.announce_change_began(_from_place, _to_place)
		return LoadingTask.Status.PROGRESSED
	_world.leave_held()
	_done = true
	return LoadingTask.Status.DONE


## Nothing: the task holds no request and no half-made thing (the place stays held).
func abandon() -> void:
	pass


## Always `&""`: the task never fails.
func failure_text_key() -> StringName:
	return &""
