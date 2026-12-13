## Test double for `LogSink`: keeps every entry, in order, as `[level, tag, text]`.
class_name RecordingLogSink
extends LogSink

## Every entry written so far, each `[level: int, tag: StringName, text: String]`.
var entries: Array = []


## Keeps the entry.
func write(level: int, tag: StringName, text: String) -> void:
	entries.append([level, tag, text])


## Returns how many entries have level `Log.Level.FAULT`.
func fault_count() -> int:
	var count: int = 0
	for entry: Array in entries:
		if entry[0] == Log.Level.FAULT:
			count += 1
	return count
