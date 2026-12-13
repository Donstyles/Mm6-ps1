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
## STEPPED_UP (party movement story 012b): a step-up on the ground, its `rise` the part of the
## climb a walkable slope does not explain; a slope's own climb gives none. STEPPED_DOWN (story
## 012b lead ruling 2): the same for a step down, its `rise` the drop (positive). Both appended
## after the enum's other members, so their values do not move.
enum Kind { FOOTFALL, LEFT_GROUND, LANDED, BLOCKED_PART, ON_CREATURE_TOP, STUCK, CANNOT_STAND, FELL_OUT,
		STEPPED_UP, STEPPED_DOWN }

## What happened.
var kind: Kind = Kind.STUCK
## The ground kind it happened on; &"" when none.
var ground_kind: StringName = &""
## LANDED: the fall's height, m (Decision 4).
var height: float = 0.0
## LANDED: the speed at the touch, m/s (Decision 4).
var speed: float = 0.0
## STEPPED_UP: the step's rise; STEPPED_DOWN: its drop. m, positive.
var rise: float = 0.0
## BLOCKED_PART: the part; else &"".
var part_id: StringName = &""
## STUCK: true when it is a creature-top carry stopped with the creature still under the body's
## middle (`CylinderWalker`'s creature top, ruling R71; party movement story 011 lead ruling 2), so
## Movement returns at once; false for the stuck test's STUCK (the body held in something) and on
## every other kind.
var on_creature_top: bool = false
