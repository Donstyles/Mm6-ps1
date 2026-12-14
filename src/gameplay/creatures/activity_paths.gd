## The path queue as Creature behaviour reaches it (ADR-0010 Decision 13 and its sixth amendment):
## whether a creature waits in it (the quiet test), forgetting one that leaves the ring, and the
## serve that runs after the activity step in `w2_creatures`. A narrow base over ADR-0010's
## `PathQueue` (`is_waiting`, `forget`, `serve`, the same names), which the world-queries epic
## builds; `RecordingActivityPaths` (tests/support/fakes/) fakes it.
##
## Example:
## [codeblock]
## paths.forget(id)  # the creature left Active, in the same step
## paths.serve()     # after the activity step, before any think
## [/codeblock]
@abstract class_name ActivityPaths
extends RefCounted


## True while creature `id` has a request queued or an answer not yet read.
@abstract func is_waiting(id: BearerId) -> bool


## Drops creature `id`'s request and answer, so no path is spent on it.
@abstract func forget(id: BearerId) -> void


## Serves up to `paths_per_frame_max` requests from the head.
@abstract func serve() -> void
