## One body's move for one world step (ADR-0010 Decisions 3, 4, 6; Key Interfaces). Pure over
## `WorldQuery` and the registry: it names no engine API and needs no tree, so it runs on a
## `FakeWorldQuery` in tests (ADR-0010 Constraints). Every query answer goes into a record the
## walker made once; a step allocates nothing but the events it appends. Not thread-safe: one
## walker a body, stepped on the main thread in `w4_bodies`.
##
## Built so far (world queries stories 016, 017): the On ground walk on level ground in pieces of
## at most `ground_probe_step`, each lifted by an up cast; the lifted sweep's slides, seam retry and
## undo; the stuck test. Later stories fill the marked seams: the ground cases and Sliding (018), the
## air step (019, 020), carry-over (021), parts (022, 023).
##
## Example:
## [codeblock]
## var walker: CylinderWalker = CylinderWalker.new(world, registry, registry.block_reporter(),
##         collision_knobs, movement_knobs.body)
## var events: Array[WalkEvent] = []
## walker.step(state, Vector3(run_speed, 0.0, 0.0), world_step, WorldQuery.MASK_BODY, events)
## [/codeblock]
class_name CylinderWalker
extends RefCounted

## Where a body is (Movement rule 17's states, ADR-0010 Decision 3).
enum Where { ON_GROUND, ON_MOVER, IN_AIR, SLIDING }

## The middle line's ground ray ends this far below the old feet less `step_height` (Decision 3
## step 2c).
const GROUND_BELOW_STEP: float = 0.01
## Float slack in the piece count: a length that is an exact multiple of `ground_probe_step` in
## decimal (0.9 / 0.1 is 9.000000000000002 in binary) is that many pieces, not one more.
const PIECE_COUNT_SLACK: float = 0.000001
## Casts a lifted sweep makes at most, the first included (Decision 3 step 2b's "at most 3 slides";
## Decision 14: fixed in code, not data). Decision 3 counts 3 casts a lifted sweep.
const SLIDES_MAX: int = 3
## A rest of motion shorter than this (squared, m^2) is not cast.
const REST_MIN_SQUARED: float = 0.000000000001

## Pieces undone in the last `step` (a wall met with no progress). Read-only: a test and perf
## reading (Validation 3's "0 blocked pieces"), not an event.
var pieces_undone_last_step: int:
	get:
		return _pieces_undone

var _world: WorldQuery
var _registry: MoverRegistry
var _blocks: BlockReporter
var _knobs: CollisionKnobs
var _body: BodyKnobs
# `normal.y` at or above this is walkable (cos of `max_slope_deg`), kept once.
var _walkable_y: float = 0.0
var _pieces_undone: int = 0
# The last lifted sweep's last contact normal, and whether the piece was undone.
var _contact_normal: Vector3 = Vector3.ZERO
var _contacted: bool = false
var _blocked: bool = false
# Records reused by every query (Decision 2: caller-owned, no allocation in the hot path).
var _hit: SweepHit = SweepHit.new()
var _ground: GroundHit = GroundHit.new()
var _parts: Array[StringName] = []


## Holds the world, the registry, the block reporter and the two knob records; all are read, none
## is changed here. `body` is this body's figures (the party's from Movement's knobs).
func _init(world: WorldQuery, registry: MoverRegistry, blocks: BlockReporter,
		knobs: CollisionKnobs, body: BodyKnobs) -> void:
	_world = world
	_registry = registry
	_blocks = blocks
	_knobs = knobs
	_body = body
	_walkable_y = cos(deg_to_rad(body.max_slope_deg))


## Moves `state` by `flat_velocity` (its y is ignored) for `dt` with `mask`; appends events in the
## order they happened to `out_events`. On ground or Sliding the move is the walk of Decision 3.
##
## Example:
## [codeblock]
## walker.step(state, Vector3(0.0, 0.0, -9.0), 1.0 / 60.0, WorldQuery.MASK_BODY, events)
## [/codeblock]
func step(state: WalkerState, flat_velocity: Vector3, dt: float, mask: int,
		out_events: Array[WalkEvent]) -> void:
	_pieces_undone = 0
	var motion: Vector3 = Vector3(flat_velocity.x, 0.0, flat_velocity.z) * dt
	match state.where:
		Where.ON_GROUND, Where.SLIDING:
			# Seam (story 018): Sliding replaces the motion by the fall line's before walking.
			_walk(state, motion, mask, out_events)
		_:
			# Seams: ON_MOVER is story 022's, IN_AIR the air step of story 019.
			pass


# Decision 3 step 2: the flat motion in `n = clamp(ceil(length / ground_probe_step), 1,
# pieces_max)` pieces; each is lifted by its up cast, swept, then grounded.
func _walk(state: WalkerState, motion: Vector3, mask: int, out_events: Array[WalkEvent]) -> void:
	var length: float = motion.length()
	var whole: int = ceili(length / _body.ground_probe_step - PIECE_COUNT_SLACK)
	var pieces: int = clampi(whole, 1, _body.pieces_max)
	var piece: Vector3 = motion / float(pieces)
	if whole > pieces:
		# Cut by `pieces_max`: pieces stay at most `ground_probe_step`; the rest is story 021's
		# carry-over (dropped until then).
		piece = motion * (_body.ground_probe_step / length)
	var along: Vector3 = piece.normalized()
	for index: int in pieces:
		var start: Vector3 = state.feet
		var lift: float = _up_cast(start, mask)
		if index == 0:
			_stuck_test(state, start, lift, mask, out_events)
		var lifted: Vector3 = start + Vector3.UP * lift
		var end: Vector3 = lifted
		if piece.length_squared() > 0.0:
			end = _lifted_sweep(lifted, piece, mask)
			if _blocked:
				# Undone whole: the feet stay where the piece started, and the walk ends.
				_pieces_undone += 1
				return
		if not _ground_piece(state, start, lift, end, along):
			return


# Decision 3 step 2a: a sweep straight up by `step_height` from the feet plus `skin`; the lift is
# its safe fraction of `step_height` (less under a roof). Its rest info is not used (lead ruling 2).
func _up_cast(feet: Vector3, mask: int) -> float:
	_world.sweep(feet + Vector3.UP * _knobs.skin, Vector3.UP * _body.step_height, _body.radius,
			_body.height, mask, &"", _hit)
	return (_hit.fraction if _hit.hit else 1.0) * _body.step_height


# Rule 17's stuck test: the body lifted by the step's first up cast, at the step's start, overlaps
# something. Reported; the step still walks (Movement owns the return timer).
func _stuck_test(state: WalkerState, feet: Vector3, lift: float, mask: int,
		out_events: Array[WalkEvent]) -> void:
	if _world.overlap(feet + Vector3.UP * lift, _body.radius, _body.height, mask, _parts):
		var event: WalkEvent = WalkEvent.new()
		event.kind = WalkEvent.Kind.STUCK
		event.ground_kind = state.ground.ground_kind
		out_events.append(event)


# Decision 3 step 2b: the lifted body swept along the piece with its slides; where it ends. A piece
# that leaves the body less than `progress_min` on from its start is tried once more from
# `ray_recast_offset` back off the last contact (a ghost contact at a seam, P12), only when that
# back-off cast is clear its whole length; still no progress and `_blocked` is set. A retry is never
# retried. Progress is the flat distance along the piece's own direction, so a back-off that the
# retry does not win back is not counted as progress.
func _lifted_sweep(lifted: Vector3, piece: Vector3, mask: int) -> Vector3:
	_blocked = false
	var end: Vector3 = _slide_sweep(lifted, piece, mask)
	var flat_length: float = Vector2(piece.x, piece.z).length()
	if flat_length < _knobs.progress_min or _progress(lifted, end, piece) >= _knobs.progress_min:
		return end
	var back: Vector3 = Vector3(_contact_normal.x, 0.0, _contact_normal.z)
	if _contacted and back.length_squared() > 0.0:
		back = back.normalized() * _knobs.ray_recast_offset
		_world.sweep(end, back, _body.radius, _body.height, mask, &"", _hit)
		if not _hit.hit:
			end = _slide_sweep(end + back, piece, mask)
			if _progress(lifted, end, piece) >= _knobs.progress_min:
				return end
	_blocked = true
	return lifted


# One lifted sweep of at most `SLIDES_MAX` casts from `from` by `motion`; after each contact the
# rest is turned (`_turn`). Keeps the last contact's normal for the seam retry.
func _slide_sweep(from: Vector3, motion: Vector3, mask: int) -> Vector3:
	var at: Vector3 = from
	var rest: Vector3 = motion
	_contacted = false
	for cast: int in SLIDES_MAX:
		if rest.length_squared() < REST_MIN_SQUARED:
			break
		_world.sweep(at, rest, _body.radius, _body.height, mask, &"", _hit)
		if not _hit.hit:
			return at + rest
		at += rest * _hit.fraction
		_contacted = true
		_contact_normal = _hit.normal
		rest = _turn(rest * (1.0 - _hit.fraction), _hit.normal)
	return at


# The rest of a motion after a contact with `normal`: along a walkable slope keeping its flat
# length, else along the wall with its y part dropped (the ground step decides height).
func _turn(rest: Vector3, normal: Vector3) -> Vector3:
	if normal.y >= _walkable_y:
		var on_slope: Vector3 = rest - normal * rest.dot(normal)
		var flat_on_slope: float = Vector2(on_slope.x, on_slope.z).length()
		if flat_on_slope <= 0.0:
			return Vector3.ZERO
		return on_slope * (Vector2(rest.x, rest.z).length() / flat_on_slope)
	var flat_normal: Vector3 = Vector3(normal.x, 0.0, normal.z)
	if flat_normal.length_squared() == 0.0:
		return Vector3(rest.x, 0.0, rest.z)
	flat_normal = flat_normal.normalized()
	var along_wall: Vector3 = rest - flat_normal * rest.dot(flat_normal)
	along_wall.y = 0.0
	return along_wall


# Flat distance from `from` to `to` along the piece's flat direction.
func _progress(from: Vector3, to: Vector3, piece: Vector3) -> float:
	var direction: Vector2 = Vector2(piece.x, piece.z).normalized()
	return Vector2(to.x - from.x, to.z - from.z).dot(direction)


# Decision 3 step 2c: ground on the middle line from the lifted bottom to the old feet less
# `step_height` less 0.01 m, with the gap rule at the radius. False when the walk ends here.
func _ground_piece(state: WalkerState, start: Vector3, lift: float, end: Vector3,
		along: Vector3) -> bool:
	var found: bool = _world.ground_at(end, start.y + lift,
			start.y - _body.step_height - GROUND_BELOW_STEP, _body.radius, along, _ground)
	if not found:
		return _no_ground(state)
	if _ground.normal.y < _walkable_y:
		return _steep_ground(state)
	state.feet = Vector3(end.x, _ground.height, end.z)
	state.ground.copy_from(_ground)
	return true


# Seam (story 018): no ground under the middle puts the body In the air from this piece. Until
# then the piece is undone and the walk ends, as at a wall.
func _no_ground(_state: WalkerState) -> bool:
	_pieces_undone += 1
	return false


# Seam (story 018): steep ground is a wall when above the feet, else Sliding; `cannot_stand` is a
# wall. Until then the piece is undone and the walk ends, as at a wall.
func _steep_ground(_state: WalkerState) -> bool:
	_pieces_undone += 1
	return false
