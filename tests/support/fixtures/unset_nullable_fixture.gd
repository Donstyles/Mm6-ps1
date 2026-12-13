## Fixture for `tests/support/selfcheck.sh`, not a suite: reading the float of an unset nullable
## field writes an engine error, so `tests/run.sh` must exit 3 (ADR-0007 Validation 10 f).
extends "res://tests/support/test_case.gd"


func test_reading_an_unset_nullable_value_is_an_error() -> void:
	var record: DataTestRecords.KnobsDef = DataTestRecords.KnobsDef.from_row({"speed": 1.0, "reach_max": NAN, "reach_max_set": false})

	var value: float = record.reach_max

	assert_true(is_nan(value))
