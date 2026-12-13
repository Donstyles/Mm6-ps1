## One line of a `ValidationReport`: a sealed record (ADR-0007 Decision 7).
class_name ReportEntry
extends RefCounted

## What happened, a `ValidationReport.Outcome` value.
var outcome: int:
	set(value):
		if _write_ok(&"outcome"):
			outcome = value
## The file the entry is about, as given to the catalog.
var file: String:
	set(value):
		if _write_ok(&"file"):
			file = value
## The place in the file: a key path such as `rows[2].tell`, or `line 5`.
var key_path: String:
	set(value):
		if _write_ok(&"key_path"):
			key_path = value
## What the schema wanted.
var expected: String:
	set(value):
		if _write_ok(&"expected"):
			expected = value
## What was found.
var found: String:
	set(value):
		if _write_ok(&"found"):
			found = value
## What the loader did about it.
var consequence: String:
	set(value):
		if _write_ok(&"consequence"):
			consequence = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ReportEntry: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed entry from a row with the keys `outcome`, `file`, `key_path`, `expected`,
## `found` and `consequence`.
static func from_row(row: Dictionary) -> ReportEntry:
	var entry: ReportEntry = ReportEntry.new()
	entry.outcome = row["outcome"]
	entry.file = row["file"]
	entry.key_path = row["key_path"]
	entry.expected = row["expected"]
	entry.found = row["found"]
	entry.consequence = row["consequence"]
	entry._sealed = true
	return entry


## Returns the entry as `<file>: <key path>: expected <x>, found <y>; <consequence>`.
func as_line() -> String:
	return "%s: %s: expected %s, found %s; %s" % [file, key_path, expected, found, consequence]


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ReportEntry is read-only: %s" % field)
	return not _sealed
