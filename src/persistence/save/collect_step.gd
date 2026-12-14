## The collect step (ADR-0003 Decision 12; ADR-0005 Decision 6): makes the store whole by having
## every saving module write its continuous values. Run before a save and, as the first call of
## the slice that frees a place, before `area_left` (ADR-0008 Decision 8). A narrow base: no
## state, no `_init` parameters. Save and load implements it; tests use `RecordingCollectStep`.
## Not thread-safe: called on the main thread only.
##
## Usage (a holder, such as World structure's leave task):
## [codeblock]
## func _free_place() -> void:
##     _collect_step.collect()
##     # then area_left, then the free, in the same call
## [/codeblock]
@abstract
class_name CollectStep
extends RefCounted


## Has every saving module write its continuous values to the store, once each, in the fixed
## order; does nothing else.
@abstract func collect() -> void
