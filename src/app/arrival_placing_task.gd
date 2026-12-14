## The launch Loading's placing step (ADR-0008 Decision 4, the combat-room launch row's
## `place_at(room arrival id)`; world story 013c): at `begin()` it asks World structure for the held
## place's arrival placement by id, and its one slice stands the party there through Movement's
## `place_at`, so the first Exploring frame is drawn from the arrival. App makes it at Boot stage 13
## over two `Callable`s, never the modules (ADR-0005 Decision 3): `find_arrival(arrival_id: String,
## out: Array[Transform3D]) -> bool` (`WorldStructure.arrival`) and `place(point: Vector3, yaw:
## float) -> bool` (`Movement.place_at`). An arrival the held place does not have is `FAILED` with
## `sys.loading.arrival_unknown`, never the origin (ADR-0008 A3); so is a placing Movement refused
## (it has logged its own fault naming the point). It sits after `LoadPlaceTask`, when every cell is
## queryable, and before the warm-up, which is last. Holds no state across runs but the found
## transform; safe to run again after "try again".
##
## Not thread-safe: the main thread's F0 only, as every `LoadingTask`.
##
## Example (App's `launch_tasks`):
## [codeblock]
## tasks.append(world.load_place_task(&"gate_court"))
## tasks.append(ArrivalPlacingTask.new("gate_court/arrival/road", world.arrival, movement.place_at))
## tasks.append(bridge.warm_up_task())
## [/codeblock]
class_name ArrivalPlacingTask
extends LoadingTask

## The task's id in logs and tests.
const TASK_ID: StringName = &"place_at"
## The text key shown when the arrival is unknown or the party could not be stood there (ADR-0008
## Decision 4; the same as `WorldStructure.KEY_ARRIVAL_UNKNOWN`).
const KEY_ARRIVAL_UNKNOWN: StringName = &"sys.loading.arrival_unknown"

var _arrival_id: String
var _find_arrival: Callable
var _place: Callable
var _at: Array[Transform3D] = []
var _found: bool = false


## A task that places the party at `arrival_id` through `place`, found by `find_arrival`.
func _init(arrival_id: String, find_arrival: Callable, place: Callable) -> void:
	_arrival_id = arrival_id
	_find_arrival = find_arrival
	_place = place


## The arrival placement asked for.
func arrival_id() -> String:
	return _arrival_id


## Resolves the arrival in the held place (ADR-0008: at the task's own `begin()`).
func begin() -> void:
	_found = _find_arrival.is_valid() and bool(_find_arrival.call(_arrival_id, _at))


## One slice: `DONE` once the party stands at the arrival, else `FAILED`.
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	if not _found or _at.is_empty() or not _place.is_valid():
		return LoadingTask.Status.FAILED
	var where: Transform3D = _at[0]
	if not bool(_place.call(where.origin, where.basis.get_euler().y)):
		return LoadingTask.Status.FAILED
	return LoadingTask.Status.DONE


## Lets go of the found transform; the placing, once done, is not undone.
func abandon() -> void:
	_found = false
	_at.clear()


## `sys.loading.arrival_unknown`.
func failure_text_key() -> StringName:
	return KEY_ARRIVAL_UNKNOWN


## `&"place_at"`.
func task_id() -> StringName:
	return TASK_ID
