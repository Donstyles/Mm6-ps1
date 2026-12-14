## Test double for `PlaceTasks`: records each call's place and hands out a new
## `RecordingLoadingTask` that runs to DONE, logging on `task_log`, a log this fake owns.
##
## Usage:
## [codeblock]
## var places := RecordingPlaceTasks.new()
## var task: LoadingTask = places.load_place_task(&"")
## assert_eq(places.load_calls, [&""] as Array[StringName])
## [/codeblock]
class_name RecordingPlaceTasks
extends PlaceTasks

## The id of every task `leave_place_task` makes.
const LEAVE_TASK_ID: StringName = &"leave_place"
## The id of every task `load_place_task` makes.
const LOAD_TASK_ID: StringName = &"load_place"

## Each `to_place` passed to `leave_place_task`, in call order.
var leave_calls: Array[StringName] = []
## Each `place_name` passed to `load_place_task`, in call order.
var load_calls: Array[StringName] = []
## The shared log of every task this fake made (`<id>:begin`, `<id>:run_slice`, ...).
var task_log: Array[String] = []


## Records `to_place` and returns a new task that runs to DONE.
func leave_place_task(to_place: StringName) -> LoadingTask:
	leave_calls.append(to_place)
	return RecordingLoadingTask.new(LEAVE_TASK_ID, task_log)


## Records `place_name` and returns a new task that runs to DONE.
func load_place_task(place_name: StringName) -> LoadingTask:
	load_calls.append(place_name)
	return RecordingLoadingTask.new(LOAD_TASK_ID, task_log)
