## Test double for `ModeRequests`: records every call as `[method, args...]`, answers each with
## `next_answer`, and emits the base's signals when a test calls `.emit()` on them.
class_name RecordingModeRequests
extends ModeRequests

## Every call so far, each `[method: String, args...]`.
var calls: Array[Array] = []
## What every request answers.
var next_answer: RequestAnswer = RequestAnswer.new()
## What `top()` returns.
var top_state: TopState = TopState.new()
## What `is_announcing()` returns.
var announcing: bool = false


## Returns `announcing`.
func is_announcing() -> bool:
	return announcing


## Records the call.
func request(mode_id: StringName, asker: ModeAsker) -> RequestAnswer:
	calls.append(["request", mode_id, asker])
	return next_answer


## Records the call.
func request_loading(leave_tasks: Array[LoadingTask], tasks: Array[LoadingTask],
		then_mode: StringName, asker: ModeAsker) -> RequestAnswer:
	calls.append(["request_loading", leave_tasks, tasks, then_mode, asker])
	return next_answer


## Records the call.
func leave(mode_id: StringName, asker: ModeAsker) -> RequestAnswer:
	calls.append(["leave", mode_id, asker])
	return next_answer


## Records the call.
func swap(mode_left: StringName, mode_entered: StringName, asker: ModeAsker) -> RequestAnswer:
	calls.append(["swap", mode_left, mode_entered, asker])
	return next_answer


## Records the call.
func next_phase(mode_id: StringName, asker: ModeAsker) -> RequestAnswer:
	calls.append(["next_phase", mode_id, asker])
	return next_answer


## Records the call.
func slow(speed: float, duration: float) -> void:
	calls.append(["slow", speed, duration])


## Returns `top_state`.
func top() -> TopState:
	return top_state
