## The window's size in pixels, as the kit reads it at the start of each step (ADR-0011 Decision 2,
## "Laying out again"). App's adapter reads the root window; tests use `FixedWindowSize`.
@abstract
class_name WindowSize
extends RefCounted

## The window's size in pixels now.
@abstract func pixels() -> Vector2i
