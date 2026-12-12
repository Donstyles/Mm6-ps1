## Fixture for `tests/support/selfcheck.sh`, not a suite: it does not extend `test_case.gd`, so
## the runner must report it as broken.
extends RefCounted


func test_never_runs() -> void:
	pass
