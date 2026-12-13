## Where a `Log` sends its entries. A narrow base: no state, no `_init` parameters.
## Real sink: `ConsoleLogSink`. Test double: `RecordingLogSink`.
@abstract
class_name LogSink
extends RefCounted


## Receives one entry. `level` is a `Log.Level` value carried as an `int`.
@abstract func write(level: int, tag: StringName, text: String) -> void
