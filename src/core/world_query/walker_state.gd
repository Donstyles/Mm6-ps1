## One body's state between world steps (ADR-0010 Key Interfaces), owned by Movement for the party
## and by Creature behaviour for each creature, and moved by `CylinderWalker.step`. Every field
## typed; `ground` is filled in place with `GroundHit.copy_from` (no record is made per step).
##
## Example:
## [codeblock]
## var state: WalkerState = WalkerState.new()
## state.id = BearerId.party()
## state.feet = spawn_feet
## walker.step(state, velocity, dt, WorldQuery.MASK_BODY, events)
## [/codeblock]
class_name WalkerState
extends RefCounted

## Whose body this is.
var id: BearerId = null
## Where the bottom of the cylinder's middle line stands.
var feet: Vector3 = Vector3.ZERO
## Radians in [0, 2 pi): 0 looks along -Z, positive turns left (counter-clockwise seen from above,
## as a Node3D's rotation.y). ADR-0017 Decision 1 builds the eye pose from it.
var facing: float = 0.0
## On ground, on a mover, in the air or sliding.
var where: CylinderWalker.Where = CylinderWalker.Where.ON_GROUND
## Downward speed in the air, m/s.
var fall_speed: float = 0.0
## Highest feet since leaving the ground (Decision 4's landing height).
var highest_feet: float = 0.0
## Where the feet last stood on ground.
var last_ground: Vector3 = Vector3.ZERO
## The part stood on; &"" when none.
var part_under: StringName = &""
## m/s kept after leaving a mover.
var carried: Vector3 = Vector3.ZERO
## Motion cut by `pieces_max` (party) or the ray cap (a creature's push or lunge), added to the
## next step (story 021).
var carry_over: Vector3 = Vector3.ZERO
## The last ground hit (`BodyGroundView`'s source); the walker keeps it current each piece.
var ground: GroundHit = GroundHit.new()
