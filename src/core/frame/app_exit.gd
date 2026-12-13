## The window's close request and the way out. App answers it through an adapter; tests fake it
## (ADR-0004 Decision 8). A narrow base: no state, no `_init` parameters.
@abstract
class_name AppExit
extends RefCounted


## True once the window asked to close; never cleared.
@abstract func close_requested() -> bool


## Only records the wish; App's `close_if_asked`, last in `f7_between`, tears down and quits.
@abstract func exit_after_frame() -> void
