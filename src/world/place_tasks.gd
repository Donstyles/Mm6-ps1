## The loading tasks that leave and load a place (ADR-0005 Decision 2, the `bind_places` pair;
## ADR-0008 Decision 4). The narrow base that Save and load, Title's owner and App's launch are
## given; World structure implements it with its adapter. A narrow base: no state, no `_init`
## parameters. Tests use `RecordingPlaceTasks`. Not thread-safe: main thread only.
##
## Usage (a holder building a load's task lists):
## [codeblock]
## var leave_tasks: Array[LoadingTask] = [places.leave_place_task(&"")]
## var tasks: Array[LoadingTask] = [places.load_place_task(&"")]
## [/codeblock]
@abstract
class_name PlaceTasks
extends RefCounted


## A new task that leaves the held place. Always safe to pass in leave tasks: it does nothing when
## no place is held. `to_place` is told to `place_change_began`; `&""` when not known yet (a load).
@abstract func leave_place_task(to_place: StringName) -> LoadingTask


## A new task that loads `place_name`. `&""` means the place named by the store's `game/world`
## record, read at the task's `begin()`.
@abstract func load_place_task(place_name: StringName) -> LoadingTask
