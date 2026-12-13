## The game's logger. Built once at Boot stage 1 over a `LogSink` and handed to every
## module's constructor as `logger` (ADR-0005 Decision 8). Never called statically.
class_name Log
extends RefCounted

## How serious an entry is.
enum Level { INFO, WARN, FAULT }

var _sink: LogSink
var _fault_count: int = 0


## Builds a log that sends every entry to `sink`.
func _init(sink: LogSink) -> void:
	_sink = sink


## Records a note about normal progress.
func info(tag: StringName, text: String) -> void:
	_sink.write(Level.INFO, tag, text)


## Records something odd that the game recovers from.
func warn(tag: StringName, text: String) -> void:
	_sink.write(Level.WARN, tag, text)


## Records a broken rule or a misuse; tests assert the count.
func fault(tag: StringName, text: String) -> void:
	_fault_count += 1
	_sink.write(Level.FAULT, tag, text)


## Returns how many times `fault` has been called on this log.
func fault_count() -> int:
	return _fault_count
