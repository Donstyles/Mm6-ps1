## What `InputReader` buffered, in arrival order (ADR-0009 Decision 2). One batch is reused.
class_name RawBatch
extends RefCounted

## What each entry is.
enum Note { EVENT = 0, FOCUS_OUT = 1, FOCUS_IN = 2 }

## One `Note` per entry, in arrival order.
var notes: PackedByteArray = PackedByteArray()
## One entry per note; null for a focus note.
var events: Array[InputEvent] = []


## Empties the batch, keeping its storage.
func reset() -> void:
	notes.clear()
	events.clear()
