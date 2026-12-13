# PROTOTYPE - NOT FOR PRODUCTION
## What InputReader buffered since the last F2, in arrival order.
class_name RawBatch extends RefCounted
enum Note { EVENT = 0, FOCUS_OUT = 1, FOCUS_IN = 2 }
var notes: PackedByteArray = PackedByteArray()
## One per note; null for a focus note.
var events: Array[InputEvent] = []
func reset() -> void:
	notes.clear(); events.clear()
