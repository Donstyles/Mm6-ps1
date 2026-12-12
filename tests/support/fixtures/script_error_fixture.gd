## Fixture for `tests/support/selfcheck.sh`, not a suite: a runtime script error after an
## `await` must still make `tests/run.sh` exit 3.
extends "res://tests/support/test_case.gd"


func test_script_error_after_await_is_caught() -> void:
	frame_limit = 30
	await frames(2)
	var missing: Variant = null
	missing.call("method_on_nothing")
