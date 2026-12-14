## The one capability to move parts (ADR-0010 Decision 6; ADR-0005's capability table). App takes
## it from `MoverRegistry.take_part_mover()` when it builds the registry and hands it only to the
## parts' owner; a part's body is moved by nothing else, never by its layer or as a kinematic body.
##
## It holds `Callable`s of the registry, never the registry (ADR-0005 adapters), so it keeps no
## registry alive. Only the registry makes one bound to itself.
##
## Usage:
## [codeblock]
## var mover: PartMover = registry.take_part_mover()  # App, once, at Boot stage 9
## mover.move_part(&"lift_b", lift_xform)  # the owner, step 1 of w4_bodies
## if mover.take_blocked(&"lift_b"):  # step 4: the owner settles
## 	mover.move_part(&"lift_b", mover.frame_start_xform(&"lift_b"))
## [/codeblock]
class_name PartMover
extends RefCounted

var _move: Callable
var _frame_start: Callable
var _take_blocked: Callable
# Every `move_part` call so far, and per part id the transform last asked (read-only queries for
# `PartMoverCentres`, place pipeline story 022).
var _moves: int = 0
var _last: Dictionary[StringName, Transform3D] = {}


## Built by `MoverRegistry` over its own private calls: `move(part_id, xform)`,
## `frame_start(part_id) -> Transform3D` and `take_blocked(part_id) -> bool`.
func _init(move: Callable, frame_start: Callable, take_blocked_call: Callable) -> void:
	_move = move
	_frame_start = frame_start
	_take_blocked = take_blocked_call


## Records `xform` as the part's transform now and sets it on the part's body with
## `PhysicsServer3D.body_set_state` in the same call, so a query later in this frame sees the part
## where it now is. The first move of a frame records the frame-start transform. A part not
## entered logs one fault and nothing moves.
func move_part(part_id: StringName, xform: Transform3D) -> void:
	_move.call(part_id, xform)
	_moves += 1
	_last[part_id] = xform


## True once per report since the last take: true when the part was reported blocked through
## `BlockReporter` since this was last called for it (however many times), which clears the
## report; false otherwise, and for a part not entered. The owner then puts a part that answered
## true back to `frame_start_xform` and stops it or turns it back (ADR-0010 Decision 6 step 4).
func take_blocked(part_id: StringName) -> bool:
	return _take_blocked.call(part_id)


## The transform the part had when this frame began: its transform before this frame's first move,
## or where it stands when it has not moved this frame. A part not entered logs one fault and
## answers the identity.
func frame_start_xform(part_id: StringName) -> Transform3D:
	return _frame_start.call(part_id)


## How many `move_part` calls this mover has had, from 0 (a refused one counts too). Read-only: a
## reader that follows moving parts asks again only when it changed (place pipeline story 022's
## `PieceCuller`, through `PartMoverCentres`). Allocates nothing.
##
## [codeblock]
## if mover.move_count() != _seen: _seen = mover.move_count()   # some part moved
## [/codeblock]
func move_count() -> int:
	return _moves


## The transform `part_id` was last moved to through `move_part`, or `otherwise` when it was never
## moved through this mover (a part made at rest stands at its rest transform until its owner moves
## it). Read-only; asks nothing of the registry and logs nothing. Allocates nothing.
##
## [codeblock]
## var now: Transform3D = mover.last_move_to(&"lift_b", part.rest_transform)
## [/codeblock]
func last_move_to(part_id: StringName, otherwise: Transform3D) -> Transform3D:
	return _last.get(part_id, otherwise)
