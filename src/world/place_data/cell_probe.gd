## The one ray that proves a cell's collision answers (ADR-0001 Decision 14): cast from `from` along
## `direction` for `length`, it must hit at `expected_hit`.
##
## Example: `from + direction * length` is the ray's far end.
class_name CellProbe
extends Resource

## The ray's start.
@export var from: Vector3 = Vector3.ZERO
## The ray's unit direction.
@export var direction: Vector3 = Vector3.ZERO
## The ray's length in metres.
@export var length: float = 0.0
## Where the ray must hit.
@export var expected_hit: Vector3 = Vector3.ZERO
