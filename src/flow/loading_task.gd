## One task of a Loading (rule 18); one slice a frame at F0 while it is the current task. A narrow
## base: no state, no `_init` parameters.
@abstract
class_name LoadingTask
extends RefCounted

## What a slice reports.
enum Status { WORKING, PROGRESSED, DONE, FAILED }


## Called once each time the task becomes current; leaves it safe to run from its start.
@abstract func begin() -> void


## One bounded slice; never waits and reads no step value.
@abstract func run_slice(clocks: ClockView) -> LoadingTask.Status


## Lets go of what the task holds; undoes no finished work; at most once per run.
@abstract func abandon() -> void


## The text key of the line shown when the task fails.
@abstract func failure_text_key() -> StringName


## The task's name, for logs and tests.
@abstract func task_id() -> StringName
