## A `Log` that discards everything and counts nothing, for tests and callers that do not care.
class_name NullLog
extends Log


# The sink a `NullLog` hands to `Log`: takes entries and drops them.
class _DiscardSink:
	extends LogSink

	func write(_level: int, _tag: StringName, _text: String) -> void:
		pass


## Builds a log over a discarding sink.
func _init() -> void:
	super(_DiscardSink.new())


## Discards the entry; nothing is counted.
func fault(_tag: StringName, _text: String) -> void:
	pass
