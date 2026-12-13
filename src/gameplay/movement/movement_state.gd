## Movement's one state store (ADR-0018 Decision 1): the party's `WalkerState`, its eased walk, its
## push, the hold, and `walk_slowly` held. Written only by `Movement`; not a sealed record.
## Implements `design/gdd/party-movement-and-camera.md` rules 2, 4, 6, 7, 14, 15 and formula 7's
## phase; rule 17's safe ground and stuck count (story 011).
##
## Example:
## [codeblock]
## var state: MovementState = MovementState.new()
## state.body.feet = start_feet
## [/codeblock]
class_name MovementState
extends RefCounted

## The party's body, moved by `CylinderWalker` (ADR-0010 Key Interfaces).
var body: WalkerState = WalkerState.new()
## The walk the party means, flat, eased by formula 4, m/s. Kept while the world is held.
var walk: Vector3 = Vector3.ZERO
## The body's velocity over the last world step that moved it, m/s (`PartyBodyView.velocity`).
var moved: Vector3 = Vector3.ZERO
## The party's push (rule 15; formula 6).
var push: PartyPush = PartyPush.new()
## True while the level in force is not Running (rule 2): the body is held, speed and all.
var held: bool = false
## True while `walk_slowly` is held, read from its press and release events (ADR-0009).
var walk_slowly: bool = false
## The tilt, radians, positive looks up (the turn is `body.facing`).
var pitch: float = 0.0
## Rule 14: the creatures being pressed through, `clip_move`'s `ignore` list. A creature stays in it
## while the party touches or overlaps it; the factor ends on the step it no longer does.
var pressed: Array[BearerId] = []
## Rule 14: the creatures the party is walking into, not yet pressed, and how long each has been
## walked into without a break, s (parallel lists).
var shove_ids: Array[BearerId] = []
var shove_times: Array[float] = []
## Formula 7's `step_phase`, 0 to 1: a footfall each time it wraps past 1.
var step_phase: float = 0.5
## Rule 17: safe ground and its count, made by `Movement._init` from the knobs (story 011).
var safe: SafeGround = null
## Rule 17: how long, on the world clock, the body lifted by the step's up cast has overlapped
## something without a break, s (ADR-0010 Decision 3's stuck test). 0 after a placing or return.
var stuck_time: float = 0.0
