## What loading data and text found, one entry each, in the order found (ADR-0007 Decision 8).
## App reads `stops_boot()` after the data stage.
class_name ValidationReport
extends RefCounted

## How serious an entry is. Only `STOP` ends Boot.
enum Outcome { STOP, REFUSED, CLAMPED, REPORTED, WARNING }

var _entries: Array[ReportEntry] = []


## Adds one entry.
func add_entry(outcome: Outcome, file: String, key_path: String, expected: String, found: String, consequence: String) -> void:
	_entries.append(ReportEntry.from_row({
		"outcome": outcome, "file": file, "key_path": key_path,
		"expected": expected, "found": found, "consequence": consequence,
	}))


## Returns true when a `STOP` entry is present.
func stops_boot() -> bool:
	return count_of(Outcome.STOP) > 0


## Returns how many entries have `outcome`.
func count_of(outcome: Outcome) -> int:
	var count: int = 0
	for entry: ReportEntry in _entries:
		if entry.outcome == outcome:
			count += 1
	return count


## Returns every entry, in the order added.
func entries() -> Array[ReportEntry]:
	return _entries.duplicate()


## Returns each entry as `<file>: <key path>: expected <x>, found <y>; <consequence>`.
func as_lines() -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	for entry: ReportEntry in _entries:
		lines.append(entry.as_line())
	return lines
