## Test double for system 27's load-in-play build (heroes-and-party story 022, lead ruling 7,
## option (b)): a `LoadingTask` that makes Heroes and party's build at `begin()`, after the drop
## task before it has run, by calling `make_build(from_save)` (a Callable to
## `HeroesAndParty.build_task`, never the module: the script-cycle leak trap in tests/README.md).
## Then it hands each call on to the build it made. A build that could not be made fails the task
## with `KEY_NOT_MADE`. It lets go of the build at `DONE`, at `FAILED` (keeping the failure key)
## and at `abandon()`. Its own file: an inner class extending `LoadingTask` leaks scripts at exit
## (tests/README.md "Known leak traps").
##
## Usage:
## [codeblock]
## var build := LazyPartyBuildTask.new(Callable(heroes, &"build_task"), true)
## flow.request_loading([], [heroes.drop_task(), build], &"exploring", asker)
## [/codeblock]
class_name LazyPartyBuildTask
extends LoadingTask

## The failure key when `make_build` answered no task.
const KEY_NOT_MADE: StringName = &"test.lazy_build.not_made"

## How many builds `begin()` made.
var made: int = 0

var _make: Callable
var _from_save: bool
var _build: LoadingTask = null
var _failure: StringName = &""
var _ended: LoadingTask.Status = LoadingTask.Status.WORKING


## A task that makes `make_build.call(from_save)` at each `begin()`.
func _init(make_build: Callable, from_save: bool) -> void:
	_make = make_build
	_from_save = from_save


## The build's name, `&"build_party"`.
func task_id() -> StringName:
	return PartyBuildTask.TASK_ID


## Makes the build now and begins it.
func begin() -> void:
	_failure = &""
	_ended = LoadingTask.Status.WORKING
	_build = _make.call(_from_save) as LoadingTask
	if _build != null:
		made += 1
		_build.begin()


## The build's slice; `FAILED` with `KEY_NOT_MADE` when no build was made. After `DONE` or
## `FAILED` it answers the same again.
func run_slice(clocks: ClockView) -> LoadingTask.Status:
	if _ended != LoadingTask.Status.WORKING:
		return _ended
	if _build == null:
		_failure = KEY_NOT_MADE
		_ended = LoadingTask.Status.FAILED
		return _ended
	var status: LoadingTask.Status = _build.run_slice(clocks)
	if status == LoadingTask.Status.FAILED:
		_failure = _build.failure_text_key()
	if status == LoadingTask.Status.FAILED or status == LoadingTask.Status.DONE:
		_ended = status
		_build = null
	return status


## Abandons the build, if one is held, and lets go of it.
func abandon() -> void:
	if _build != null:
		_build.abandon()
		_build = null


## The build's failure key, `KEY_NOT_MADE`, or `&""`.
func failure_text_key() -> StringName:
	return _failure
