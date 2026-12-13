## Fixture for `tests/support/selfcheck.sh`, not a suite: a record in the form of ADR-0007's
## `ActDef` example. A write after sealing and a reopened seal each write an engine error.
class_name SealedRecordFixture
extends RefCounted

var tell: float = 0.0:
	set(value):
		if _write_ok(&"tell"):
			tell = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("SealedRecordFixture: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record.
static func from_row(row: Dictionary) -> SealedRecordFixture:
	var record: SealedRecordFixture = SealedRecordFixture.new()
	record.tell = row["tell"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("SealedRecordFixture is read-only: %s" % field)
	return not _sealed
