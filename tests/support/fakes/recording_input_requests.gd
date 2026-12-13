## Test double for `InputRequests` (ADR-0009 Key Interfaces): records every call as
## `[method, args...]` and answers each `begin_` call with its `next_` value. Touches no reader.
class_name RecordingInputRequests
extends InputRequests

## Every call so far, each `[method: String, args...]`.
var calls: Array[Array] = []
## What `begin_text_entry()` answers.
var next_text_entry_answer: bool = true
## What `begin_capture()` answers.
var next_capture_answer: bool = true


## Records the call; answers `next_text_entry_answer`.
func begin_text_entry() -> bool:
	calls.append(["begin_text_entry"])
	return next_text_entry_answer


## Records the call.
func end_text_entry() -> void:
	calls.append(["end_text_entry"])


## Records the call.
func letter_board_opened() -> void:
	calls.append(["letter_board_opened"])


## Records the call.
func letter_board_closed() -> void:
	calls.append(["letter_board_closed"])


## Records the call; answers `next_capture_answer`.
func begin_capture(action: StringName, device: InputCode.DeviceKind, slot_index: int) -> bool:
	calls.append(["begin_capture", action, device, slot_index])
	return next_capture_answer


## Records the call.
func cancel_capture() -> void:
	calls.append(["cancel_capture"])
