## Test double for Movement's `place_at` task (ADR-0008 Decision 4; Movement's own task is not
## built yet): at `begin()` it asks `WorldStructure.arrival(arrival_id, out)`; its slice is `DONE`
## when the held place has that arrival and `FAILED` with `sys.loading.arrival_unknown` when not.
## `arrival_id` may be changed between runs, so a test can fail a first run and let "try again"
## pass (world structure story 014, Validation 8's second case). Its own file: an inner class
## extending `LoadingTask` leaks scripts at exit (tests/README.md "Known leak traps").
##
## Usage:
## [codeblock]
## var place_at := ScriptedPlaceAtTask.new(world, "p/arrival/none")
## flow.start(&"boot", [world.load_place_task(&"p"), place_at], &"exploring")
## place_at.arrival_id = "p/arrival/road"   # before choosing "try again"
## [/codeblock]
class_name ScriptedPlaceAtTask
extends LoadingTask

## The arrival placement asked for at the next `begin()`.
var arrival_id: String
## How many times `begin()` ran.
var begun: int = 0

var _world: WorldStructure
var _found: bool = false
var _out: Array[Transform3D] = []


## A task that asks `world` for `arrival_id` at each `begin()`.
func _init(world: WorldStructure, given_arrival_id: String) -> void:
	_world = world
	arrival_id = given_arrival_id


## Asks for the arrival once.
func begin() -> void:
	begun += 1
	_found = _world.arrival(arrival_id, _out)


## `DONE` when the arrival was found, else `FAILED`.
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	return LoadingTask.Status.DONE if _found else LoadingTask.Status.FAILED


## Nothing is held.
func abandon() -> void:
	pass


## `sys.loading.arrival_unknown` when the arrival was not found; `&""` otherwise.
func failure_text_key() -> StringName:
	return &"" if _found else WorldStructure.KEY_ARRIVAL_UNKNOWN


## `&"place_at"`, Movement's task id.
func task_id() -> StringName:
	return &"place_at"
