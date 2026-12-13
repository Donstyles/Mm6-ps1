## One thing that happened along a body's move (ADR-0010 Key Interfaces): `CylinderWalker.step`
## appends these to its caller's list in the order they happened along the move (Decision 3 step
## 5); the caller sends them on in one burst (ADR-0006). Every field typed.
##
## Example:
## [codeblock]
## var events: Array[WalkEvent] = []
## walker.step(state, velocity, dt, WorldQuery.MASK_BODY, events)
## for event: WalkEvent in events:
##     if event.kind == WalkEvent.Kind.STUCK:
##         stuck_timer.start()
## [/codeblock]
class_name WalkEvent
extends RefCounted

## What happened. FOOTFALL is Movement's to emit (it counts `step_length`); the walker does not.
enum Kind { FOOTFALL, LEFT_GROUND, LANDED, BLOCKED_PART, ON_CREATURE_TOP, STUCK, CANNOT_STAND, FELL_OUT }

## What happened.
var kind: Kind = Kind.STUCK
## The ground kind it happened on; &"" when none.
var ground_kind: StringName = &""
## LANDED: the fall's height, m (Decision 4).
var height: float = 0.0
## LANDED: the speed at the touch, m/s (Decision 4).
var speed: float = 0.0
## BLOCKED_PART: the part; else &"".
var part_id: StringName = &""
