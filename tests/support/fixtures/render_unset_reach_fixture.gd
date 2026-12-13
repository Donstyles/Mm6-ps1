## Fixture for `tests/support/selfcheck.sh`, not a suite: period rendering story 003, AC 1's last
## clause. The shipped start values leave `room_light_reach_max` null, so reading it from the
## catalogue's `RenderKnobs` writes an engine error and `tests/run.sh` must exit 3 (ADR-0007 case f).
extends "res://tests/support/test_case.gd"


func test_reading_the_unset_room_light_reach_is_an_error() -> void:
	# Arrange
	var knobs: RenderKnobs = RenderDataFactory.record()
	assert_not_null(knobs)
	if knobs == null:
		return
	# Act
	var value: float = knobs.room_light_reach_max
	# Assert
	assert_false(knobs.room_light_reach_max_set)
	assert_true(is_nan(value))
