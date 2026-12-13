## The party's body, read-only, and its announcements (ADR-0006 Key Interfaces and catalogue;
## GDD `design/gdd/party-movement-and-camera.md` rule 22; TR-movement-015, TR-movement-019).
## `Movement` extends it; `FixedPartyBodyView` (tests/support/fakes/) fakes it. The six signals are
## emitted by Movement in `w4_bodies`, in one burst a move, after its state is final, in the order
## they happened along the move (ADR-0010 Decision 3 step 5). Only App connects them.
##
## Example:
## [codeblock]
## var feet: Vector3 = body.feet()
## if body.where() == CylinderWalker.Where.IN_AIR:
##     pass
## [/codeblock]
@abstract class_name PartyBodyView
extends RefCounted

## One footfall on ground of `ground_kind` (formula 7: one each `step_length` walked).
signal footfall(ground_kind: StringName)
## The body left the ground (walked off an edge or a gap).
signal left_ground()
## The body landed: the fall's `height`, m, and the speed at the touch, m/s (ADR-0010 Decision 4).
signal landed(height: float, speed: float)
## The body was taken back to safe ground; `cause` is `fell_out`, `cannot_stand` or `stuck`.
signal returned(cause: StringName)
## The body was placed at a point (rule 18).
signal placed()
## The party pressed through `creature` (rule 14).
signal pressed_through(creature: BearerId)


## True only during one burst of this owner's emits. Tests and debug asserts only.
@abstract func is_announcing() -> bool


## Where the bottom of the body's middle line stands, as the last move left it.
@abstract func feet() -> Vector3


## The body's velocity over the last world step that moved it, m/s (kept while the world is held).
@abstract func velocity() -> Vector3


## The turn, radians in [0, 2 pi): 0 looks along -Z, positive turns left (ADR-0017 Decision 2).
@abstract func facing() -> float


## The tilt, radians, positive looks up.
@abstract func tilt() -> float


## On ground, on a mover, in the air or sliding, as the last move left it.
@abstract func where() -> CylinderWalker.Where
