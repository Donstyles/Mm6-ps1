## The pointer's mode and place (ADR-0009 Decision 12). Filled by a later story.
class_name PointerState
extends RefCounted

## What the pointer is doing.
enum Mode { LOOKING = 0, FREE = 1, HIDDEN = 2, LET_GO = 3 }

## The mode.
var mode: PointerState.Mode = PointerState.Mode.LOOKING
## Window pixels.
var position: Vector2 = Vector2.ZERO
