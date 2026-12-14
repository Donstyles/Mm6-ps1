## `PartyBuildTask` (`&"build_party"`; ADR-0018 Decision 9, Key Interfaces; GDD rule 20): the
## building step, one task a bounded slice a frame (ADR-0004's `LoadingTask`), made by
## `HeroesAndParty.build_task(from_save)`. Its slices run in F0, so `party_ready` is an F0
## announcement.
##
## - Slice 1, step 1 (H&P): No party, then Building; the records from the first party (rule 22).
##   A refused record fails the task (`FAILED`, the module's `failure_text_key`), the party back in
##   No party, nothing announced. `PROGRESSED`.
## - Step 2 (story 017): one slice per bound `PartyBuildPart`, in the order App bound them
##   (modifier sources, then Conditions, then granting systems; Guideline 9), each called once as
##   `rebuild_party(store, from_save)` while the party is Building. A part's refused `apply` is the
##   part's to report; it does not stop the build. `PROGRESSED`.
## - Last slice, step 3 (H&P): the finals worked out, each pool held once, an unset pool filled,
##   Live, and `party_ready`. `DONE`.
## - After `DONE` or `FAILED` a slice changes nothing and answers the same status.
## - `begin()` starts the build again from step 1, also after `DONE` (story 022's lead ruling 2):
##   Game flow keeps the launch list and re-runs it on "Try again", where `drop_party` always comes
##   first. Begun again on a party still Live, step 1 fails the task with `party.build.party_exists`.
## - `abandon()`: a build left in Building goes back to No party, silent; a party already Live
##   stays (finished work is not undone).
##
## The task holds the module's three steps as Callables, not the module: a script cycle between
## `heroes_and_party.gd` and this file leaves the data scripts in use at exit on Godot 4.7.2 when
## run after a suite that loaded them (tests/README.md, "Known leak traps"; found in story 005).
##
## Not thread-safe: main thread only.
##
## Usage:
## [codeblock]
## flow.request_loading([], [party.drop_task(), party.build_task(false)], &"exploring", asker)
## [/codeblock]
class_name PartyBuildTask
extends LoadingTask

## The task's name (ADR-0018 Decision 9).
const TASK_ID: StringName = &"build_party"

enum _Step { RECORDS, PARTS, FINISH, ENDED }

var _begin_step: Callable
var _end_step: Callable
var _abandon_step: Callable
var _from_save: bool
var _parts: Array[PartyBuildPart] = []
var _store: WorldState
var _next_part: int = 0
var _step: _Step = _Step.RECORDS
var _ended_status: LoadingTask.Status = LoadingTask.Status.DONE
var _failure: StringName = &""
var _building: bool = false


## A build through the module's three steps: `begin_step(from_save) -> StringName` (step 1: `&""`
## or the failure text key), `end_step()` (step 3) and `abandon_step()` (back to No party from
## Building). From a save when `from_save` (story 020). `parts` are step 2's, in order (the task
## keeps its own copy), each handed `store` for reads. `HeroesAndParty.build_task` makes it.
func _init(begin_step: Callable, end_step: Callable, abandon_step: Callable, from_save: bool,
		parts: Array[PartyBuildPart] = [], store: WorldState = null) -> void:
	_begin_step = begin_step
	_end_step = end_step
	_abandon_step = abandon_step
	_from_save = from_save
	_parts = parts.duplicate()
	_store = store


## The task's name.
func task_id() -> StringName:
	return TASK_ID


## Starts again from step 1, whether the build is new, failed or done; touches nothing.
func begin() -> void:
	_step = _Step.RECORDS
	_ended_status = LoadingTask.Status.DONE
	_failure = &""
	_building = false
	_next_part = 0


## Step 1, step 2 a part a slice, then step 3 (see the class comment).
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	match _step:
		_Step.RECORDS:
			_failure = _begin_step.call(_from_save)
			if _failure != &"":
				return _end(LoadingTask.Status.FAILED)
			_building = true
			_next_part = 0
			_step = _Step.PARTS if not _parts.is_empty() else _Step.FINISH
			return LoadingTask.Status.PROGRESSED
		_Step.PARTS:
			_parts[_next_part].rebuild_party(_store, _from_save)
			_next_part += 1
			if _next_part >= _parts.size():
				_step = _Step.FINISH
			return LoadingTask.Status.PROGRESSED
		_Step.FINISH:
			_building = false
			_end_step.call()
			return _end(LoadingTask.Status.DONE)
	return _ended_status


## A build left in Building goes back to No party, silent; nothing else.
func abandon() -> void:
	if _building:
		_building = false
		_abandon_step.call()


## The failure's text key (`party.build.*`); `&""` unless the task failed.
func failure_text_key() -> StringName:
	return _failure


func _end(status: LoadingTask.Status) -> LoadingTask.Status:
	_step = _Step.ENDED
	_ended_status = status
	return status
