## How a part's server body is entered into and taken out of the `MoverRegistry` (ADR-0010
## Decision 6, Key Interfaces; ADR-0005's narrow bases). Held by World structure's loader and
## `free_all` only. The registry makes its one implementation and answers it from `registrar()`.
## The body is made and freed by its maker, never here.
@abstract
class_name PartRegistrar
extends RefCounted


## Enters the part `part_id` (ADR-0001's `PlacePart.id`), whose server static body is `body`,
## standing at `xform` (already set on the body by its maker). An id or body already entered is
## refused with one fault.
@abstract func add_part(part_id: StringName, body: RID, xform: Transform3D) -> void


## Takes the part out: its RID is no part's afterwards, and its motion and any block report go
## with it. An id not entered: nothing happens.
@abstract func remove_part(part_id: StringName) -> void
