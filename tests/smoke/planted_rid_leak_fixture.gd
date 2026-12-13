## World structure story 010, criterion 3: a planted leak for `world_teardown_test.gd`. One test
## makes a server body and never frees it, so the engine prints one `RID allocations of type` line
## at exit and `tests/run.sh` must fail the run (exit 3). The name does not end in `_test.gd`, so
## the normal run never picks it up; it runs only as `bash tests/run.sh --suite=<this file>`.
extends "res://tests/support/test_case.gd"


func test_a_body_left_alive_at_exit_passes() -> void:
	# Arrange, Act: a body made and left on purpose
	var body: RID = PhysicsServer3D.body_create()
	# Assert
	assert_true(body.is_valid(), "the planted body exists")
