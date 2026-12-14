## World structure's adapter for `PlaceTasks` (ADR-0008 Key Interfaces; ADR-0005 Decisions 2 and 3):
## made once in `WorldStructure.setup` and handed out by `place_tasks()`, which App gives to
## `SaveAndLoad.bind_places` at Boot stage 10 (e). It holds only two Callables of World structure's
## methods, never World structure in a var, so a holder of the adapter holds no World structure.
## The Callables are valid while World structure lives (from Boot to quit); App tears the holders
## down first. Not thread-safe: main thread only.
##
## Usage:
## [codeblock]
## var places: PlaceTasks = WorldPlaceTasks.new(world.leave_place_task, world.load_place_task)
## var leave_tasks: Array[LoadingTask] = [places.leave_place_task(&"")]
## var tasks: Array[LoadingTask] = [places.load_place_task(&"")]   # the store's game/world.place
## [/codeblock]
class_name WorldPlaceTasks
extends PlaceTasks

var _make_leave: Callable
var _make_load: Callable


## `make_leave` is `func(to_place: StringName) -> LoadingTask` and `make_load`
## `func(place_name: StringName) -> LoadingTask`: World structure's `leave_place_task` and
## `load_place_task`.
func _init(make_leave: Callable, make_load: Callable) -> void:
	_make_leave = make_leave
	_make_load = make_load


## A new `LeavePlaceTask` for `to_place`. Always safe in `leave_tasks`: `DONE` at once when no place
## is held. `&""` when the destination is not known (a load); owners then do nothing.
func leave_place_task(to_place: StringName) -> LoadingTask:
	return _make_leave.call(to_place) as LoadingTask


## A new `LoadPlaceTask` for `place_name`; `&""` means the place the store's `game/world` record
## names, read at the task's `begin()`.
func load_place_task(place_name: StringName) -> LoadingTask:
	return _make_load.call(place_name) as LoadingTask
