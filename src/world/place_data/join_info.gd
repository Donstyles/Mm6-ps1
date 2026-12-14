## One join between two of a place's layers, as the bake writes it in the manifest (ADR-0001
## Amendment 2026-12-14 (b), "Layers and joins"; place pipeline story 020). A place script declares
## it with `builder.join(kind, mark_a, mark_b)`; the bake finds each end's walkable floor and layer
## on the party's rule-25 navigation and fills the rest.
##
## **Kinds.** `stairs` and `shortcut` are walked: both ends lie on one stretch of walkable floor.
## `lift` is a part (`part`) the party rides both ways. `drop` and `shaft` are one way, from
## `mark_a` down to `mark_b`, no deeper than the data's `safe_fall`. `ladder` is geometry and a
## `climb` placement, a route edge only while the bake's `ladders_traversable` is true.
## `far_side_gate` is a part (`part`) opened only from `mark_a`'s side (the far side); from `mark_b`'s
## side (the near side) the way is shut until the part is open.
##
## Example: `for join: JoinInfo in manifest.joins: if join.one_way: ...`.
class_name JoinInfo
extends Resource

## The join's kind: `stairs`, `shaft`, `lift`, `drop`, `ladder`, `far_side_gate` or `shortcut`.
@export var kind: StringName = &""
## The layout mark at each end, as the script named them.
@export var mark_a: StringName = &""
@export var mark_b: StringName = &""
## The part a `lift` or `far_side_gate` is; empty for every other kind.
@export var part: StringName = &""
## Where each end's mark stands, in the place's space.
@export var a: Vector3 = Vector3.ZERO
@export var b: Vector3 = Vector3.ZERO
## The layer each end's walkable floor belongs to (`&""` in a place that declares no layers).
@export var layer_a: StringName = &""
@export var layer_b: StringName = &""
## True when the way runs only from `a` to `b` (a drop, a shaft, a far-side gate while shut).
@export var one_way: bool = false
## True when the party's route may take it (false for a ladder while `ladders_traversable` is off).
@export var traversable: bool = true
## The height fallen from `a` to `b`, in metres, for a `drop` or `shaft`; 0 for the rest.
@export var fall: float = 0.0
