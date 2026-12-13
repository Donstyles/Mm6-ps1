## Fixture for `tests/support/selfcheck.sh`, not a suite: ADR-0007 Validation 6. A write to a
## read-only `Array`, a write to a sealed record and the reopening of its seal each write an
## engine error, and `tests/run.sh` must exit 3 on them although every test passes.
extends "res://tests/support/test_case.gd"


func test_a_write_to_a_read_only_array_is_refused() -> void:
	var values: Array = [1, 2]
	values.make_read_only()

	values.append(3)

	assert_eq(values.size(), 2)


func test_a_write_to_a_sealed_record_is_refused() -> void:
	var record: SealedRecordFixture = SealedRecordFixture.from_row({"tell": 0.5})

	record.tell = 9.0

	assert_eq(record.tell, 0.5)


func test_reopening_a_seal_is_refused() -> void:
	var record: SealedRecordFixture = SealedRecordFixture.from_row({"tell": 0.5})

	record._sealed = false

	assert_true(record._sealed)
