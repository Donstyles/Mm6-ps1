## Fixture for `tests/support/selfcheck.sh`, not a suite: a signal emitted to a handler that
## takes a different number of arguments prints "Error calling from signal" and no
## "SCRIPT ERROR", and the test still passes. `tests/run.sh` must exit 3 (ADR-0006, Decision 10).
extends "res://tests/support/test_case.gd"

signal told(first: int, second: int)

var heard: int = 0


func _on_told(first: int) -> void:
	heard = first


func test_signal_with_wrong_argument_count_is_caught() -> void:
	told.connect(_on_told)
	told.emit(1, 2)
	assert_eq(heard, 0, "the handler must not have run")
