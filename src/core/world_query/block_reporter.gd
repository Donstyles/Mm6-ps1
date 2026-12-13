## How Movement and the creature push tell that a body blocks a part (ADR-0010 Decision 6 steps 2
## and 3; ADR-0005's narrow bases). The part's owner takes the report with
## `PartMover.take_blocked` and decides what the part does; a report is cleared by that take
## (lead ruling 5 on story writing). The registry makes its one implementation and answers it from
## `block_reporter()`.
@abstract
class_name BlockReporter
extends RefCounted


## Reports that a body blocks the part `part_id` this frame. Reported more than once before the
## owner takes it, it is still one report. A part not entered logs one fault.
@abstract func report_blocked(part_id: StringName) -> void
