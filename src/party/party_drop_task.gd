## `PartyDropTask` (`&"drop_party"`; epic lead ruling 2; GDD States and Transitions, Live to No
## party): one slice. A Live party is dropped (as `HeroesAndParty.drop_party()`: heroes and their
## modifiers go, the party bearer and creature bearers stay, nothing announced); in No party there
## is nothing to drop. Either way `DONE`; it never fails. App places it before `build_party` at the
## front of the launch list, which Game flow re-runs on "Try again" (story 022); the load list's
## maker (system 27) places it the same way. It holds the module's drop step as a Callable, not the
## module (the script-cycle leak trap, `PartyBuildTask`).
##
## Not thread-safe: main thread only.
##
## Usage:
## [codeblock]
## var tasks: Array[LoadingTask] = [party.drop_task(), party.build_task(false)]
## [/codeblock]
class_name PartyDropTask
extends LoadingTask

## The task's name.
const TASK_ID: StringName = &"drop_party"

var _drop_step: Callable


## A drop through the module's `drop_step()`, which drops a Live party and does nothing otherwise.
## `HeroesAndParty.drop_task` makes it.
func _init(drop_step: Callable) -> void:
	_drop_step = drop_step


## The task's name.
func task_id() -> StringName:
	return TASK_ID


## Nothing to note.
func begin() -> void:
	pass


## Drops a Live party; `DONE`.
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	_drop_step.call()
	return LoadingTask.Status.DONE


## Nothing: the task holds nothing half made.
func abandon() -> void:
	pass


## Always `&""`: the task never fails.
func failure_text_key() -> StringName:
	return &""
