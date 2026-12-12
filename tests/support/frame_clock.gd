## The clock behind `frames()` and `physics_frames()` in `test_case.gd`. One is made per test,
## on the first wait, and freed when the test ends.
##
## It runs after every other node in the frame (`process_priority` and
## `process_physics_priority` are at their highest), so a test that waits `frames(n)` resumes
## after every node's `_process` has run n times. Freeing it also drops a test the runner
## abandoned while it waited here: that coroutine is never resumed.
extends Node

## Emitted at the end of every process frame, after every other node's `_process`.
signal processed
## Emitted at the end of every physics tick, after every other node's `_physics_process`.
signal physics_processed

const LAST: int = 2147483647


func _init() -> void:
	name = "TestFrameClock"
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = LAST
	process_physics_priority = LAST


func _process(_delta: float) -> void:
	processed.emit()


func _physics_process(_delta: float) -> void:
	physics_processed.emit()
