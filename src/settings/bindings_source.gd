## Where Settings asks for the player's current bindings when it writes `bindings.json`
## (ADR-0015 Decision 7; ADR-0009: the handler records, the step asks). App's adapter holds a
## `Callable` of `InputSystem.saved_bindings`; tests use `RecordingBindingsSource`.
@abstract
class_name BindingsSource
extends RefCounted


## Fills `out` with one row per slot that differs from the defaults.
@abstract func saved_bindings(out: Array[Dictionary]) -> void
