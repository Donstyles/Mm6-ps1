## One body's move for one world step (ADR-0010 Decisions 3, 4, 6; Key Interfaces). Pure over
## `WorldQuery` and the registry: it names no engine API and needs no tree, so it runs on a
## `FakeWorldQuery` in tests (ADR-0010 Constraints). Every query answer goes into a record the
## walker made once; a step allocates nothing but the events it appends. Not thread-safe: one
## walker a body, stepped on the main thread in `w4_bodies`.
##
## Built so far (world queries stories 016 to 022): up to 4 walk or air rounds a step; the On
## ground and Sliding walk in pieces of at most `ground_probe_step`, each lifted by an up cast; the
## lifted sweep's slides, seam retry and undo; each piece's ground (walkable, `cannot_stand` and
## steep rises as walls, Sliding, leaving the ground); the air step's exact fall, landing,
## `cannot_stand`, fall-out, lip carry, step-up try and creature tops; the stuck test; the body and
## its ground written back to the registry; motion cut by `pieces_max` or a creature's ray cap
## carried in `WalkerState.carry_over` (021); riding a part and being pushed by parts, a blocked
## carry or push reported, a body on a part moved with `MASK_WORLD` (022); a STEPPED_UP event with
## its rise for each step-up on the ground, a slope's own climb excepted (party movement story
## 012b), and a STEPPED_DOWN for each step down; a creature's body pushed out of the parts that
## moved into it (`push_by_part`, 023); the queries a step counted by Decision 3's rule (024); the
## worst capped (024b): one step-up try an air round, and `pieces_max` counted across all of a
## step's walk rounds; on a lip with a mover's speed kept the carry moves by the flat motion, which
## holds that speed (022b).
##
## Example:
## [codeblock]
## var walker: CylinderWalker = CylinderWalker.new(world, registry, registry.block_reporter(),
##         collision_knobs, movement_knobs.body, catalog.records(&"world_ground_kinds"))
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
## decimal (0.9 / 0.1 is 9.000000000000002 in binary) is that many pieces, not one more. Story 021:
## a carried rest is held in a float32 `Vector3` (1.4 m reads up to about 2e-6 pieces over), so the
## slack is 1e-4 pieces (a piece at most 0.01 mm over `ground_probe_step`).
const PIECE_COUNT_SLACK: float = 0.0001
## Casts a lifted sweep makes at most, the first included (Decision 3 step 2b's "at most 3 slides";
## Decision 14: fixed in code, not data). Decision 3 counts 3 casts a lifted sweep.
const SLIDES_MAX: int = 3
## Normals arrive as float32 (`Vector3`): a slope of exactly `max_slope_deg` reads its `normal.y`
## up to this much under the float64 cosine, and is still walkable.
const WALKABLE_SLACK: float = 0.000001
## A contact whose normal rises more than this is a floor contact in the air (Decision 4), else a
## wall.
const FLOOR_NORMAL_Y: float = 0.05
## A floor contact in the air asks for ground on the middle line from this far above the contact...
const LANDING_ABOVE: float = 0.01
## ...to this far below it (Decision 4: `ground_at` 0.05 m down).
const LANDING_BELOW: float = 0.05
## Walk or air rounds a step runs at most (Decision 3; Decision 14: fixed in code). Time left
## after the last is dropped (producer decision 10).
const ROUNDS_MAX: int = 4
## A step-up try in the air needs at least this much room above the contact, m (the P1 probe's).
const STEP_UP_ROOM_MIN: float = 0.01
## A step-up try's forward cast must make at least this fraction of its motion (the P1 probe's).
const STEP_UP_FRACTION_MIN: float = 0.001
## A floor contact in the air reached within this many `skin`s of drop is one the body already
## rests on (a lip, a creature's top): reaching it costs no time.
const RESTING_DROP_SKINS: float = 2.0
## A part's push moves the body this far past the part's flat displacement, m (Decision 6's 2 mm;
## Decision 14: fixed in code).
const PUSH_CLEARANCE: float = 0.002
## Float slack on the stop rule's gap, m: a rest point read more than `skin` plus this off the
## body's side is not the contact that stopped the cast (world queries story 036, case 4). It only
## absorbs float32 rounding at place coordinates (about 4 micrometres a step at 60 m), so a
## contact stopped exactly a skin short still reads as a skin off.
const REST_POINT_SLACK: float = 0.00001
## A rest of motion shorter than this (squared, m^2) is not cast.
const REST_MIN_SQUARED: float = 0.000000000001
## Ground rays a `ground_at` whose middle ray missed is counted as against a creature's ray cap: the
## middle and both gap pairs (Decision 5's worst; story 021).
const GAP_RAYS_WORST: int = 5
## Ground rays of a `ground_at` answered by its along pair: the middle and that pair (story 026b).
const ALONG_PAIR_RAYS: int = 3
## How near a gap-rule hit must lie to the along pair's vertical to be read as its answer, m.
const GAP_RAY_PLACE: float = 0.0001

## Pieces undone in the last `step` (a wall met with no progress). Read-only: a test and perf
## reading (Validation 3's "0 blocked pieces"), not an event.
var pieces_undone_last_step: int:
	get:
		return _pieces_undone
## Seconds of the last `step` handed to the air step after the body left the ground (0 when it did
## not). Read-only: a test reading of the hand-over (story 018).
var air_time_last_step: float:
	get:
		return _air_time
## Walk or air rounds the last `step` ran, 1 to `ROUNDS_MAX`. Read-only, for tests.
var rounds_last_step: int:
	get:
		return _rounds
## Queries the last `step` or `push_by_part` made, counted by ADR-0010 Decision 3's rule (story
## 024): an overlap 1; a sweep that hits 2 (its cast and rest info), one that misses 1; an up cast
## 1 always (lead ruling 2: only its safe fraction is read), the step-up try's included; a
## `ground_at` 1 when its middle ray found ground, else 5 (the middle and both gap pairs, Decision
## 5's worst: the answer does not show how many gap rays were cast). Read-only, for tests and the
## perf watch (ADR-0013 Decision 10: work, never time).
var queries_last_step: int:
	get:
		return _queries
## Seam retries taken in the last `step` (Decision 3 step 2b): a piece's back-off cast was clear
## and the lifted sweep was cast again from there, whether or not it then made progress; a blocked
## back-off is none. Read-only, for tests (story 025: P12 prints it; Validation 2's "the retry is
## not taken when a second wall lies within 2 mm behind").
##
## Example:
## [codeblock]
## walker.step(state, velocity, dt, WorldQuery.MASK_BODY, events)
## retries += walker.seam_retries_last_step
## [/codeblock]
var seam_retries_last_step: int:
	get:
		return _seam_retries
## The most queries one walk piece of the last `step` counted (the step's stuck overlap not
## included). Read-only, for tests (Decision 3's worst piece).
var piece_queries_max_last_step: int:
	get:
		return _piece_max
## The most queries one air round of the last `step` counted. Read-only, for tests (Decision 3's
## worst air round).
var air_round_queries_max_last_step: int:
	get:
		return _air_max

var _world: WorldQuery
var _registry: MoverRegistry
var _blocks: BlockReporter
var _knobs: CollisionKnobs
var _body: BodyKnobs
# `normal.y` at or above this is walkable (cos of `max_slope_deg`), kept once.
var _walkable_y: float = 0.0
var _pieces_undone: int = 0
var _seam_retries: int = 0
var _air_time: float = 0.0
var _rounds: int = 0
var _queries: int = 0
var _piece_max: int = 0
var _air_max: int = 0
# A creature's ground rays left this step under `probe_rays_max` (story 021); unused by the party.
var _rays_left: int = 0
# The party's pieces left this step under `pieces_max`, across all its walk rounds (story 024b);
# unused by a creature (`pieces_max` 0).
var _pieces_left: int = 0
# True once this step's stuck test was made (the first walk piece of the step).
var _stuck_tested: bool = false
# The step ends at once (FELL_OUT, CANNOT_STAND, STUCK on a creature).
var _ended: bool = false
var _near: Array[BearerId] = []
var _shape: BodyShape = BodyShape.new()
# The creature top found by `_creature_top`: its feet and radius.
var _top_feet: Vector3 = Vector3.ZERO
var _top_radius: float = 0.0
var _top_height: float = 0.0
# Set by `_carry`: the carry's sweep made less than it was asked.
var _carry_stopped: bool = false
# The mask of the step being run (the step-up try's casts use it).
var _mask: int = 0
# Ids of the ground kinds no body stands, walks or lands on (Decision 7), read once.
var _cannot_stand: Dictionary[StringName, bool] = {}
# The last lifted sweep's last contact normal, and whether the piece was undone.
var _contact_normal: Vector3 = Vector3.ZERO
# The last lifted sweep's last contact point (the roof test of story 005's ruling 1).
var _contact_point: Vector3 = Vector3.ZERO
var _contacted: bool = false
var _blocked: bool = false
# Records reused by every query (Decision 2: caller-owned, no allocation in the hot path).
var _hit: SweepHit = SweepHit.new()
var _ground: GroundHit = GroundHit.new()
## The rays the last `ground_at` was counted (`_ground_rays_cast`).
var _ground_rays: int = 0
var _parts: Array[StringName] = []
var _moved: Array[StringName] = []
var _motion: PartMotion = PartMotion.new()
# The step's length, for a part's speed (riding, landing).
var _dt: float = 0.0
# The flat velocity of the part ridden this step (m/s); zero when none moved. Kept on leaving it.
var _part_velocity: Vector3 = Vector3.ZERO
# The parts whose push `push_by_part` made this call, in `part_id` order.
var _pushers: Array[StringName] = []
# `clip_move`'s ignore list for a part's push: no body is pressed through.
var _no_ignore: Array[BearerId] = []
var _clip: ClipResult = ClipResult.new()


## Holds the world, the registry, the block reporter and the two knob records; all are read, none
## is changed here but the registry's body for the stepped state. `body` is this body's figures
## (the party's from Movement's knobs); `kinds` is the sealed `GroundKind` rows of
## `world_ground_kinds.json` (the catalog's records), of which the `cannot_stand` ids are kept.
func _init(world: WorldQuery, registry: MoverRegistry, blocks: BlockReporter,
		knobs: CollisionKnobs, body: BodyKnobs, kinds: Array) -> void:
	_world = world
	_registry = registry
	_blocks = blocks
	_knobs = knobs
	_body = body
	_walkable_y = cos(deg_to_rad(body.max_slope_deg)) - WALKABLE_SLACK
	for kind: GroundKind in kinds:
		if kind.cannot_stand:
			_cannot_stand[kind.id] = true


## Moves `state` by `flat_velocity` (its y is ignored) for `dt` with `mask`; appends events in the
## order they happened to `out_events`. Parts first (Decision 6 step 2): `ON_MOVER` is carried by
## its part, then parts that moved into the body push it; a block is reported and the step ends
## there. On ground, on a mover or Sliding the move is the walk of Decision 3; Sliding replaces the
## motion by the fall line's (rule 10). A body `ON_MOVER` at the step's start is carried, pushed
## and walks with `MASK_WORLD` in place of `mask` (Decision 7). At the end the body and its last ground
## are written to the registry under `state.id` (none when `state.id` is null).
##
## Example:
## [codeblock]
## walker.step(state, Vector3(0.0, 0.0, -9.0), 1.0 / 60.0, WorldQuery.MASK_BODY, events)
## [/codeblock]
func step(state: WalkerState, flat_velocity: Vector3, dt: float, mask: int,
		out_events: Array[WalkEvent]) -> void:
	_pieces_undone = 0
	_seam_retries = 0
	_air_time = 0.0
	_rounds = 0
	_queries = 0
	_piece_max = 0
	_air_max = 0
	_dt = dt
	_part_velocity = Vector3.ZERO
	_rays_left = _knobs.probe_rays_max
	_pieces_left = _body.pieces_max
	_stuck_tested = false
	_ended = false
	if state.where == Where.ON_MOVER:
		mask = WorldQuery.MASK_WORLD
	_mask = mask
	var velocity: Vector3 = Vector3(flat_velocity.x, 0.0, flat_velocity.z)
	var time_left: float = dt
	if not _parts_step(state, mask, out_events):
		time_left = 0.0
	while _rounds < ROUNDS_MAX and time_left > 0.0 and not _ended:
		_rounds += 1
		match state.where:
			Where.ON_GROUND, Where.ON_MOVER:
				time_left = _walk(state, velocity, time_left, mask, out_events)
			Where.SLIDING:
				time_left = _walk(state, _slide_velocity(state, velocity), time_left, mask, out_events)
			Where.IN_AIR:
				var counted: int = _queries
				time_left = _air_step(state, velocity, time_left, mask, out_events)
				_air_max = maxi(_air_max, _queries - counted)
	if _ended:
		# Fell out, cannot stand or stuck on a creature: the owner returns the body, nothing carried.
		state.carry_over = Vector3.ZERO
	if state.id != null:
		_registry.set_body(state.id, state.feet, _body.radius, _body.height)
		_registry.set_last_ground(state.id, state.ground)


## Decision 6 step 3: pushes this creature's body (`state`, this walker's size) out of the parts
## that moved into it this frame; Creature behaviour calls it in `w4_bodies` for each creature with
## a body (Active or Still), in bearer order, after Movement and before creatures walk. No part
## moved this frame: no work and no query. A creature whose cylinder does not meet any moved part's
## box (`MoverRegistry.part_box`, moved by the part's transform now and grown by its motion) is not
## asked about; a moved part with no box sends every creature to the overlap. Else one `overlap` of
## the unlifted body; each moved part in it, in `part_id` order, pushes the body by its flat
## displacement at the body's middle plus `PUSH_CLEARANCE`, by a sweep from the feet plus `skin`
## excluding that part in `MASK_BODY`, the push then clipped by `MoverRegistry.clip_move` against
## other bodies (its fraction only; no slide); and one `overlap` after. A part moving up or down onto
## the body (the narrower reading, as in `step`), a push whose sweep meets anything, and a pushing
## part the body is still inside after the pushes are each reported through `BlockReporter` and as a
## BLOCKED_PART event in `out_events`; when any pushing part is still met after, the body stays
## where it was. A body moved is written to the registry under `state.id`. Never walks, falls or
## lands the body (a creature's top is never met here: the push is flat and clipped by bodies).
##
## Example:
## [codeblock]
## for state: WalkerState in creatures_in_bearer_order:
##     walker_for(state).push_by_part(state, events)
## [/codeblock]
func push_by_part(state: WalkerState, out_events: Array[WalkEvent]) -> void:
	_queries = 0
	_piece_max = 0
	_air_max = 0
	_registry.moved_parts(_moved)
	if _moved.is_empty() or not _near_moved_part(state.feet):
		return
	if not _overlap(state.feet, WorldQuery.MASK_BODY):
		return
	var feet: Vector3 = state.feet
	_pushers.clear()
	for part_id: StringName in _parts:
		if not _moved.has(part_id):
			continue
		_registry.part_motion(part_id, _motion)
		var middle: Vector3 = feet + Vector3.UP * (_body.height * 0.5)
		var shift: Vector3 = _motion.now * (_motion.before.affine_inverse() * middle) - middle
		var flat: Vector3 = Vector3(shift.x, 0.0, shift.z)
		var flat_length: float = flat.length()
		if absf(shift.y) > flat_length or flat_length <= 0.0:
			_report_block(state, part_id, out_events)
			continue
		var push: Vector3 = flat * ((flat_length + PUSH_CLEARANCE) / flat_length)
		if not _clear(feet, push, WorldQuery.MASK_BODY, part_id):
			_report_block(state, part_id, out_events)
			continue
		if state.id != null:
			_registry.clip_move(state.id, feet, push, _no_ignore, 0.0, _clip)
			push *= _clip.fraction
		feet += push
		_pushers.append(part_id)
	if _pushers.is_empty():
		return
	_overlap(feet, WorldQuery.MASK_BODY)
	var clear: bool = true
	for part_id: StringName in _pushers:
		if _parts.has(part_id):
			_report_block(state, part_id, out_events)
			clear = false
	if not clear:
		return
	state.feet = feet
	if state.id != null:
		_registry.set_body(state.id, state.feet, _body.radius, _body.height)


# Decision 6 step 3's box test, arithmetic only: true when the cylinder at `feet` meets (touching
# counted) the box of a part in `_moved`, the box moved by the part's transform now and grown by
# its motion this frame (merged with where it was at the frame's start); a moved part with no box
# answers true (its creatures go to the overlap).
func _near_moved_part(feet: Vector3) -> bool:
	for part_id: StringName in _moved:
		var box: AABB = _registry.part_box(part_id)
		if box.size == Vector3.ZERO:
			return true
		_registry.part_motion(part_id, _motion)
		var area: AABB = (_motion.now * box).merge(_motion.before * box)
		if feet.y > area.end.y or feet.y + _body.height < area.position.y:
			continue
		var dx: float = feet.x - clampf(feet.x, area.position.x, area.end.x)
		var dz: float = feet.z - clampf(feet.z, area.position.z, area.end.z)
		if dx * dx + dz * dz <= _body.radius * _body.radius:
			return true
	return false


# Decision 6 step 2, the walker's share of parts. Riding: a body `ON_MOVER` whose part moved this
# frame goes to `now * before.inverse() * feet` and its facing turns by the part's yaw (wrapped
# into [0, 2 pi)), by one sweep from the feet plus `skin` excluding that part. Pushing: one overlap
# of the unlifted body; each part in it (in `part_id` order) that moved this frame, but the one
# ridden, pushes the body by its flat displacement at the body's middle plus `PUSH_CLEARANCE`,
# swept excluding it. "Up or down onto the body" (the narrower reading of rule 16): the part's
# displacement at the body's middle has a vertical part longer than its flat part, `|d.y| >
# |(d.x, d.z)|`; a part overlapping the body after such a move came toward it, so that is blocked
# with no sweep. A carry or push whose sweep meets anything is not made, the part is reported
# through `BlockReporter.report_blocked` and a BLOCKED_PART event; a blocked carry ends the step
# at once, any block ends it before the walk. False when the step ends here.
func _parts_step(state: WalkerState, mask: int, out_events: Array[WalkEvent]) -> bool:
	if state.where == Where.ON_MOVER and state.part_under != &"":
		_registry.part_motion(state.part_under, _motion)
		if _motion.moved:
			var to: Vector3 = _motion.now * (_motion.before.affine_inverse() * state.feet)
			var shift: Vector3 = to - state.feet
			if _dt > 0.0:
				_part_velocity = Vector3(shift.x, 0.0, shift.z) / _dt
			if not _clear(state.feet, shift, mask, state.part_under):
				_report_block(state, state.part_under, out_events)
				return false
			state.feet = to
			state.facing = fposmod(state.facing + _yaw(_motion), TAU)
	if not _overlap(state.feet, mask):
		return true
	_registry.moved_parts(_moved)
	var held: bool = true
	for part_id: StringName in _parts:
		if part_id == state.part_under or not _moved.has(part_id):
			continue
		_registry.part_motion(part_id, _motion)
		var middle: Vector3 = state.feet + Vector3.UP * (_body.height * 0.5)
		var shift: Vector3 = _motion.now * (_motion.before.affine_inverse() * middle) - middle
		var flat: Vector3 = Vector3(shift.x, 0.0, shift.z)
		var flat_length: float = flat.length()
		if absf(shift.y) > flat_length or flat_length <= 0.0:
			_report_block(state, part_id, out_events)
			held = false
			continue
		var push: Vector3 = flat * ((flat_length + PUSH_CLEARANCE) / flat_length)
		if not _clear(state.feet, push, mask, part_id):
			_report_block(state, part_id, out_events)
			held = false
			continue
		state.feet += push
	return held


# Counted queries (story 024, `queries_last_step`'s rule). The body's `overlap` at `feet` in
# `mask`, its parts into `_parts`.
func _overlap(feet: Vector3, mask: int) -> bool:
	_queries += 1
	return _world.overlap(feet, _body.radius, _body.height, mask, _parts)


# The body's `sweep` into `_hit`: 2 when it hits (cast and rest info), else 1.
func _sweep(feet: Vector3, motion: Vector3, mask: int, exclude: StringName) -> bool:
	var met: bool = _world.sweep(feet, motion, _body.radius, _body.height, mask, exclude, _hit)
	_queries += 2 if met else 1
	return met


# `ground_at` into `_ground`, counted by `_ground_rays_cast`.
func _ground_at(at: Vector3, top: float, bottom: float, gap_radius: float, along: Vector3) -> bool:
	var found: bool = _world.ground_at(at, top, bottom, gap_radius, along, _ground)
	_ground_rays = _ground_rays_cast(at, gap_radius, along)
	_queries += _ground_rays
	return found


# The rays the last `ground_at` cast, as far as its answer shows (Decision 5's order: the middle,
# the pair along `along`, the pair across): 1 when the middle ray found ground; 3 when the along
# pair answered, its hit on one of that pair's verticals (`gap_radius` off the middle along
# `along`, within `GAP_RAY_PLACE`; story 026b, so a seam under the middle line counts as the
# engine does); else `GAP_RAYS_WORST` (an across pair's answer, no ground, `along` with no flat
# part, or an answer whose place names no ray).
func _ground_rays_cast(at: Vector3, gap_radius: float, along: Vector3) -> int:
	if _ground.found and not _ground.by_gap:
		return 1
	var way: Vector2 = Vector2(along.x, along.z)
	if not _ground.found or way.length_squared() < REST_MIN_SQUARED:
		return GAP_RAYS_WORST
	way = way.normalized()
	var off: Vector2 = Vector2(_ground.point.x - at.x, _ground.point.z - at.z)
	if absf(absf(off.dot(way)) - gap_radius) <= GAP_RAY_PLACE and absf(off.cross(way)) <= GAP_RAY_PLACE:
		return ALONG_PAIR_RAYS
	return GAP_RAYS_WORST


# True when the body at `feet` (cast from `skin` above) can move by `motion` without meeting
# anything in `mask` but the part `exclude`.
func _clear(feet: Vector3, motion: Vector3, mask: int, exclude: StringName) -> bool:
	if motion.length_squared() == 0.0:
		return true
	return not _sweep(feet + Vector3.UP * _knobs.skin, motion, mask, exclude)


# The part's turn about up this frame, radians, positive left (`WalkerState.facing`'s sense): the
# turned -Z's heading.
func _yaw(motion: PartMotion) -> float:
	var turned: Vector3 = (motion.now.basis * motion.before.basis.inverse()) * Vector3.FORWARD
	return atan2(-turned.x, -turned.z)


# A block (Decision 6): told to the part's owner and as a BLOCKED_PART event.
func _report_block(state: WalkerState, part_id: StringName, out_events: Array[WalkEvent]) -> void:
	_blocks.report_blocked(part_id)
	var event: WalkEvent = WalkEvent.new()
	event.kind = WalkEvent.Kind.BLOCKED_PART
	event.part_id = part_id
	event.ground_kind = state.ground.ground_kind
	out_events.append(event)


# A part's downward speed at `point` this frame (m/s, 0 when it rises or did not move): Decision
# 4's "less a mover's own downward speed" on landing.
func _part_down_speed(part_id: StringName, point: Vector3) -> float:
	if _dt <= 0.0 or not _registry.part_motion(part_id, _motion) or not _motion.moved:
		return 0.0
	var was: Vector3 = _motion.before * (_motion.now.affine_inverse() * point)
	return maxf((was.y - point.y) / _dt, 0.0)


# Sets `where` and `part_under` for standing on the ground in `_ground` (not steep): ON_MOVER on a
# part, else ON_GROUND.
func _stand(state: WalkerState) -> void:
	if _ground.kind == WorldQuery.HitKind.PART:
		state.where = Where.ON_MOVER
		state.part_under = _ground.part_id
	else:
		state.where = Where.ON_GROUND
		state.part_under = &""


# Rule 10: down the fall line at `slide_speed x normal.y`, plus the across-slope part of the handed
# velocity at `air_control` (Decision 3's Sliding).
func _slide_velocity(state: WalkerState, velocity: Vector3) -> Vector3:
	var normal: Vector3 = state.ground.normal
	var down: Vector3 = Vector3(normal.x, 0.0, normal.z)
	if down.length_squared() == 0.0:
		return velocity * _body.air_control
	down = down.normalized()
	var across: Vector3 = velocity - down * velocity.dot(down)
	return down * (_body.slide_speed * normal.y) + across * _body.air_control


# Decision 3 step 2: the flat motion, `state.carry_over` added, in `n = clamp(ceil(length /
# ground_probe_step), 1, cap)` pieces; each is lifted by its up cast, swept, then grounded. A lifted
# sweep blocked by something above the unlifted body's top is tried once unlifted (a roof's front
# face). The cap is the pieces left of `pieces_max` this step, counted across all its walk rounds
# (story 024b: a walk after an air round has only what the earlier walks left), or for a creature
# (`pieces_max` 0) `probe_rays_max` ground rays this step (`_rays_left`, gap rays counted). A walk
# cut by the cap ends at its last piece and the rest goes back into `carry_over` (story 021); a
# walk with no piece left walks none and carries all of its motion; a walk that ends early (a
# wall, a `cannot_stand` or steep wall, leaving the ground) clears it. Returns the time left for the
# air step when the body left the ground, else 0.
func _walk(state: WalkerState, velocity: Vector3, dt: float, mask: int,
		out_events: Array[WalkEvent]) -> float:
	var motion: Vector3 = velocity * dt + state.carry_over
	motion.y = 0.0
	state.carry_over = Vector3.ZERO
	var length: float = motion.length()
	var whole: int = ceili(length / _body.ground_probe_step - PIECE_COUNT_SLACK)
	var cap: int = _pieces_left if _body.pieces_max > 0 else _knobs.probe_rays_max
	if cap <= 0:
		# Story 024b: the step's pieces are spent; nothing is walked, the motion is carried.
		state.carry_over = motion
		return 0.0
	var pieces: int = clampi(whole, 1, cap)
	var piece: Vector3 = motion / float(pieces)
	if whole > pieces:
		# Cut by the cap: pieces stay `ground_probe_step` long and the rest is carried.
		piece = motion * (_body.ground_probe_step / length)
	# The time one piece takes: its share of the motion's length, or of `dt` when still.
	var piece_time: float = dt / float(pieces)
	if length > 0.0:
		piece_time = dt * piece.length() / length
	var along: Vector3 = piece.normalized()
	var walked: int = 0
	for index: int in pieces:
		if _body.pieces_max <= 0 and _rays_left <= 0:
			break
		var start: Vector3 = state.feet
		var counted: int = _queries
		_pieces_left -= 1
		var lift: float = _up_cast(start, mask)
		if not _stuck_tested:
			_stuck_tested = true
			_stuck_test(state, start, lift, mask, out_events)
			# The stuck overlap is one of the step's fixed 2, not the piece's.
			counted += 1
		# The up cast's own safe place: it started `skin` above the feet.
		var lifted: Vector3 = start + Vector3.UP * (_knobs.skin + lift)
		var end: Vector3 = lifted
		if piece.length_squared() > 0.0:
			end = _lifted_sweep(lifted, piece, mask)
			if _blocked and lift > 0.0 and _contacted \
					and _contact_point.y > start.y + _knobs.skin + _body.height:
				# Party movement story 005, lead ruling 1: the lifted body met something above the
				# unlifted body's top (a roof's front face whose underside is under `height +
				# step_height`); the piece is also swept unlifted, from the feet plus `skin`, and
				# kept when that one moves (a blocked lifted sweep moves nothing, so a tie keeps
				# the lifted one, undone).
				var low_end: Vector3 = _lifted_sweep(start + Vector3.UP * _knobs.skin, piece, mask)
				if not _blocked:
					end = low_end
			if _blocked:
				# Undone whole: the feet stay where the piece started, and the walk ends (a blocked
				# rest is not carried again).
				_pieces_undone += 1
				_piece_max = maxi(_piece_max, _queries - counted)
				return 0.0
		var grounded: bool = _ground_piece(state, start, end, along, out_events)
		_rays_left -= _ground_rays_spent()
		_piece_max = maxi(_piece_max, _queries - counted)
		if not grounded:
			if state.where == Where.IN_AIR:
				_left_ground(state, velocity, out_events)
				return maxf(dt - piece_time * float(index + 1), 0.0)
			return 0.0
		walked += 1
	if whole > walked and length > 0.0:
		state.carry_over = motion - piece * float(walked)
	return 0.0


# The ground rays the last `_ground_piece` cast, as the walker reads them (story 021): 1 when the
# middle ray hit, else the 5 Decision 5 allows at most (the middle and both gap pairs; the answer
# does not show how many of the pairs' rays were cast, so the worst is taken).
func _ground_rays_spent() -> int:
	return _ground_rays


# Decision 3 step 2a: the up cast straight up by `step_height` from the feet plus `skin`
# (`WorldQuery.up_cast_fraction`: one motion cast, no rest info; story 026b). A clear cast lifts by
# `step_height`. A blocked one lifts by its safe fraction of `step_height` less `skin`, not below 0:
# the stop rule of ADR-0010's amendment of 2026-12-14 (seventh; place-pipeline story 085), so the
# lifted body is a skin clear of the roof and its next cast does not start touching it (Jolt's
# `cast_motion` leaves out a body the shape touches at its start).
func _up_cast(feet: Vector3, mask: int) -> float:
	_queries += 1
	var fraction: float = _world.up_cast_fraction(feet + Vector3.UP * _knobs.skin, _body.step_height,
			_body.radius, _body.height, mask)
	if fraction >= 1.0:
		return _body.step_height
	return maxf(fraction * _body.step_height - _knobs.skin, 0.0)


# Rule 17's stuck test: the body lifted by the step's first up cast, at the step's start, overlaps
# something. Reported; the step still walks (Movement owns the return timer).
func _stuck_test(state: WalkerState, feet: Vector3, lift: float, mask: int,
		out_events: Array[WalkEvent]) -> void:
	if _overlap(feet + Vector3.UP * (_knobs.skin + lift), mask):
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
		_sweep(end, back, mask, &"")
		if not _hit.hit:
			_seam_retries += 1
			end = _slide_sweep(end + back, piece, mask)
			if _progress(lifted, end, piece) >= _knobs.progress_min:
				return end
	_blocked = true
	return lifted


# One lifted sweep of at most `SLIDES_MAX` casts from `from` by `motion`; after each contact the
# rest is turned (`_turn`). Keeps the last contact's normal for the seam retry.
#
# Story 026b (lead rulings, 2026-12-14): a contact whose normal does not oppose the cast's motion
# (`normal.dot(rest) >= 0`) cannot have stopped it; on a real space it is the rest info naming a
# part the cylinder still overlaps (ADR-0010 amendment 3). Such a contact naming a part is cast
# again from the same place with that part left out, as one of the `SLIDES_MAX` casts, so the face
# that stopped it is found. One naming no part (or met again with the part left out) is not
# turned along: the body moves the cast's safe fraction and the rest turns along the last
# opposing contact of this sweep, or goes on unturned when there is none. Only opposing contacts
# are kept for the seam retry.
#
# The stop rule (ADR-0010 amendment of 2026-12-14, seventh; place-pipeline story 085): an opposing
# contact whose normal is not walkable leaves the body one `skin` off the face along its flat
# normal, so no later cast starts touching it. The body is set back along the cast it just made by
# `(skin - gap) / into` (`gap` the safe point's own distance off the face through the contact
# point, 0 to `skin`; `into` the cast's way into the face), at most the length it travelled, and that
# set-back is given back to the rest before the rest is turned, so the along-wall distance is the
# exact-contact walker's at every step length. Only when the cast began within a skin of the face
# is the remainder taken along the normal (not swept; the stuck overlap shows a touch). Walkable
# contacts get no set-back (a world-queries follow-up). A rest point that reads more than a skin
# off cannot be the contact that stopped the cast (a cast stops within a skin of it), so its gap is
# taken as 0 and the whole skin is set back (world queries story 036, case 4).
func _slide_sweep(from: Vector3, motion: Vector3, mask: int) -> Vector3:
	var at: Vector3 = from
	var rest: Vector3 = motion
	var exclude: StringName = &""
	_contacted = false
	for cast: int in SLIDES_MAX:
		if rest.length_squared() < REST_MIN_SQUARED:
			break
		_sweep(at, rest, mask, exclude)
		if not _hit.hit:
			return at + rest
		if _hit.normal.dot(rest) >= 0.0:
			if _hit.kind == WorldQuery.HitKind.PART and _hit.part_id != exclude:
				exclude = _hit.part_id
				continue
			at += rest * _hit.fraction
			rest *= 1.0 - _hit.fraction
			if _contacted:
				rest = _turn(rest, _contact_normal)
			continue
		exclude = &""
		var travelled: Vector3 = rest * _hit.fraction
		at += travelled
		var given_back: Vector3 = Vector3.ZERO
		var flat_normal: Vector3 = Vector3(_hit.normal.x, 0.0, _hit.normal.z)
		if _hit.normal.y < _walkable_y and flat_normal.length_squared() > 0.0:
			flat_normal = flat_normal.normalized()
			var way: Vector3 = rest.normalized()
			var into: float = -way.dot(flat_normal)
			if into > 0.0:
				# Measured from the face (story 085 lead ruling 10): the safe point already stands
				# `gap` off it, a gap that varies with the cast's length, so only the rest of a skin
				# is set back and the body ends one skin off the face at every step length.
				var gap: float = (at - _hit.point).dot(flat_normal) - _body.radius
				if gap > _knobs.skin + REST_POINT_SLACK:
					# World queries story 036, case 4: a cast stops within a skin of what stopped
					# it, so a rest point read further off is not that contact (Jolt named a
					# point on a quad's inner diagonal 2.7 to 9 mm off while the body touched a
					# crease). The body is taken as touching and set back the whole skin.
					gap = 0.0
				gap = clampf(gap, 0.0, _knobs.skin)
				var back: float = minf((_knobs.skin - gap) / into, travelled.length())
				given_back = way * back
				at -= given_back
				var remainder: float = _knobs.skin - gap - back * into
				if remainder > 0.0:
					at += flat_normal * remainder
		_contacted = true
		_contact_normal = _hit.normal
		_contact_point = _hit.point
		rest = _turn(rest * (1.0 - _hit.fraction) + given_back, _hit.normal)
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


# Decision 3 step 2c: ground on the middle line from the lifted bottom at the piece's end to the
# old feet less `step_height` less 0.01 m, with the gap rule at the radius. False when the walk
# ends here: a wall (the piece undone) or no ground (`where` is then IN_AIR, the feet at the piece's
# end at the old height). Walkable ground reached as a step appends STEPPED_UP or STEPPED_DOWN
# (`_report_step`).
func _ground_piece(state: WalkerState, start: Vector3, end: Vector3, along: Vector3,
		out_events: Array[WalkEvent]) -> bool:
	var found: bool = _ground_at(end, end.y,
			start.y - _body.step_height - GROUND_BELOW_STEP, _body.radius, along)
	if not found:
		state.feet = Vector3(end.x, start.y, end.z)
		state.where = Where.IN_AIR
		return false
	if _cannot_stand.has(_ground.ground_kind):
		# Decision 7: never stepped onto; a wall, not a fall.
		_pieces_undone += 1
		return false
	if _ground.normal.y < _walkable_y:
		if _ground.height > start.y + GROUND_BELOW_STEP:
			_pieces_undone += 1
			return false
		state.feet = Vector3(end.x, _ground.height, end.z)
		state.where = Where.SLIDING
		state.part_under = &""
		state.ground.copy_from(_ground)
		return true
	_report_step(state, start, end, out_events)
	state.feet = Vector3(end.x, _ground.height, end.z)
	_stand(state)
	state.ground.copy_from(_ground)
	if _ground.kind != WorldQuery.HitKind.PART:
		state.last_ground = state.feet
	return true


# Party movement story 012b (story 012 lead ruling 2; story 012b lead ruling 2): a piece onto
# walkable ground in `_ground` from `start` (the ground under it still in `state.ground`) appends
# STEPPED_UP when it rose more than a slope explains, STEPPED_DOWN when it dropped more. A slope's
# climb (or descent) over the piece is the larger of the two grounds' planes' along its flat motion
# (at a ramp's foot or top one ground is level, the other the ramp); the rest, over
# `GROUND_BELOW_STEP` (the walker's own "not a rise", as for steep ground), is the step.
func _report_step(state: WalkerState, start: Vector3, end: Vector3,
		out_events: Array[WalkEvent]) -> void:
	var flat: Vector3 = Vector3(end.x - start.x, 0.0, end.z - start.z)
	var old_climb: float = _plane_climb(state.ground.normal, flat)
	var new_climb: float = _plane_climb(_ground.normal, flat)
	var height: float = _ground.height - start.y
	var rise: float = height - maxf(maxf(old_climb, new_climb), 0.0)
	var drop: float = -height - maxf(maxf(-old_climb, -new_climb), 0.0)
	var kind: WalkEvent.Kind = WalkEvent.Kind.STEPPED_UP
	if drop > rise:
		kind = WalkEvent.Kind.STEPPED_DOWN
		rise = drop
	if rise <= GROUND_BELOW_STEP:
		return
	var event: WalkEvent = WalkEvent.new()
	event.kind = kind
	event.ground_kind = _ground.ground_kind
	event.rise = rise
	out_events.append(event)


# How far a plane of `normal` climbs along the flat motion `flat`, m (0 for a level or no plane).
func _plane_climb(normal: Vector3, flat: Vector3) -> float:
	if normal.y <= 0.0:
		return 0.0
	return -(normal.x * flat.x + normal.z * flat.z) / normal.y


# No ground under the middle (Decision 3 step 2c, "None"): LEFT_GROUND, In the air from this piece
# with no fall speed yet; the step's remaining time goes to the air step's round. `carried` holds
# the flat velocity of a part ridden this step (rule 16: stepping off a moving part).
func _left_ground(state: WalkerState, velocity: Vector3, out_events: Array[WalkEvent]) -> void:
	state.fall_speed = 0.0
	state.highest_feet = state.feet.y
	state.part_under = &""
	state.carried = _part_velocity
	if not _body.steer_in_air:
		# A creature keeps the flat velocity it left with (producer decision 9).
		state.carried = velocity + _part_velocity
	var event: WalkEvent = WalkEvent.new()
	event.kind = WalkEvent.Kind.LEFT_GROUND
	event.ground_kind = state.ground.ground_kind
	out_events.append(event)


# Decision 4: the air step for `time`. The fall is exact within the step; the motion (the flat
# velocity times `time`, less the drop) is one sweep from the feet plus `skin` with up to
# `SLIDES_MAX` casts. A creature's top met first holds the feet; a floor contact with ground on the
# middle line is the landing, one with none a lip; the round's first wall is first a step-up try
# (story 024b: one try a round, at the first wall cast, so a later wall is only slid along), else
# the rest turns along it. Feet first below the fall-out height report FELL_OUT and end the step.
# Returns the time left for another round (after a landing or a finished carry), else 0.
func _air_step(state: WalkerState, velocity: Vector3, time: float, mask: int,
		out_events: Array[WalkEvent]) -> float:
	_air_time = time
	var flat: Vector3 = (velocity if _body.steer_in_air else Vector3.ZERO) + state.carried
	var v0: float = state.fall_speed
	var t1: float = clampf((_body.fall_speed_max - v0) / _body.fall_accel, 0.0, time)
	var drop: float = v0 * t1 + _body.fall_accel * t1 * t1 * 0.5 + _body.fall_speed_max * (time - t1)
	var start: Vector3 = state.feet + Vector3.UP * _knobs.skin
	var at: Vector3 = start
	var rest: Vector3 = flat * time + Vector3.DOWN * drop
	var time_left: float = time
	var top_fraction: float = _creature_top(state, start, rest)
	var tried: bool = false
	for cast: int in SLIDES_MAX:
		if rest.length_squared() < REST_MIN_SQUARED:
			break
		var reach: float = top_fraction if cast == 0 else 1.0
		_sweep(at, rest * reach, mask, &"")
		if not _hit.hit:
			at += rest * reach
			if reach < 1.0:
				return _on_creature_top(state, at, time_left * (1.0 - reach), mask, out_events)
			rest = Vector3.ZERO
			break
		var fraction: float = _hit.fraction * reach
		var normal: Vector3 = _hit.normal
		if normal.y > FLOOR_NORMAL_Y and drop * fraction <= RESTING_DROP_SKINS * _knobs.skin:
			# Already resting on the floor it touches (the cast starts `skin` above it): reaching
			# it takes no time and no move.
			fraction = 0.0
		at += rest * fraction
		time_left *= 1.0 - fraction
		var remaining: Vector3 = rest * (1.0 - fraction)
		if normal.y > FLOOR_NORMAL_Y:
			if _landing_ground(at, normal, flat):
				_land(state, at, start.y - at.y, v0, out_events)
				return 0.0 if _ended else time_left
			return _on_lip(state, at, _hit.point, flat, time_left, mask)
		if not tried:
			tried = true
			if _step_up(state, at, remaining, start.y - at.y, v0, out_events):
				return time_left * (1.0 - _hit.fraction)
		var flat_normal: Vector3 = Vector3(normal.x, 0.0, normal.z)
		if flat_normal.length_squared() == 0.0:
			break
		flat_normal = flat_normal.normalized()
		rest = remaining - flat_normal * remaining.dot(flat_normal)
	var was_above: float = state.feet.y
	state.feet = at - Vector3.UP * _knobs.skin
	state.fall_speed = minf(v0 + _body.fall_accel * time, _body.fall_speed_max)
	state.highest_feet = maxf(state.highest_feet, state.feet.y)
	var fall_out: float = _world.fall_out_height()
	if was_above >= fall_out and state.feet.y < fall_out:
		var event: WalkEvent = WalkEvent.new()
		event.kind = WalkEvent.Kind.FELL_OUT
		out_events.append(event)
		_ended = true
	return 0.0


# Decision 4, the foot on a lip: a floor contact at `at` (the cast's bottom) with nothing under
# the middle. The body is carried outward, away from where it last stood, at `slide_speed` until
# its middle is a radius past the contact `point` (its foot clear), then falls; no fall speed is
# kept while it rests on the lip. With a kept `carried` speed (story 022b, lead ruling option c:
# off a part, where `last_ground` is a stale world point) outward is the flat motion `flat` (the
# handed walk plus `carried`), and each carry step moves by `flat * (asked / slide_speed)` in place
# of `direction * asked`, so the lip frames keep the fall's flat speed; the carry still ends when
# `need` is covered. Returns the time left after a finished carry, else 0.
func _on_lip(state: WalkerState, at: Vector3, point: Vector3, flat: Vector3, time: float,
		mask: int) -> float:
	var out: Vector3 = _flat_direction(at - state.last_ground, flat)
	var along: Vector3 = Vector3.ZERO
	if Vector2(state.carried.x, state.carried.z).length_squared() > REST_MIN_SQUARED:
		out = _flat_direction(flat, at - state.last_ground)
		along = Vector3(flat.x, 0.0, flat.z) / _body.slide_speed
	# The foot rests on the lip: the cast's bottom `skin` above the contact.
	at.y = point.y + _knobs.skin
	var need: float = _body.radius - Vector2(at.x - point.x, at.z - point.z).dot(Vector2(out.x, out.z)) \
			+ _knobs.skin
	return _carry(state, at, out, maxf(need, 0.0), time, mask, along)


# Decision 4, a creature's top (rule 14): the feet stop on it at `at`, the body stays In the air
# and is carried toward where it last stood at `slide_speed` until its cylinder is off the top.
# STUCK, marked `on_creature_top`, when that carry is stopped with the creature still under the
# middle (ruling R71). Returns the time left after a finished carry, else 0.
func _on_creature_top(state: WalkerState, at: Vector3, time: float, mask: int,
		out_events: Array[WalkEvent]) -> float:
	if state.feet.y - (_top_feet.y + _top_height) > 2.0 * _knobs.skin:
		var event: WalkEvent = WalkEvent.new()
		event.kind = WalkEvent.Kind.ON_CREATURE_TOP
		out_events.append(event)
	var toward: Vector3 = _flat_direction(state.last_ground - at, at - _top_feet)
	var flat_gap: float = Vector2(at.x - _top_feet.x, at.z - _top_feet.z).length()
	var need: float = _body.radius + _top_radius - flat_gap + _knobs.skin
	var left: float = _carry(state, at, toward, maxf(need, 0.0), time, mask, Vector3.ZERO)
	if _carry_stopped:
		var middle_gap: float = Vector2(state.feet.x - _top_feet.x, state.feet.z - _top_feet.z).length()
		if middle_gap < _top_radius:
			var stuck: WalkEvent = WalkEvent.new()
			stuck.kind = WalkEvent.Kind.STUCK
			stuck.on_creature_top = true
			out_events.append(stuck)
			_ended = true
			return 0.0
	return left


# Carries the body resting at `at` along the flat unit `direction` at `slide_speed` for at most
# `time`, at most `need` metres, by a lifted-style sweep with slides; no fall speed while carried.
# `along` not zero (story 022b: a lip with a mover's speed kept) moves the body by `along * asked`
# in place of `direction * asked`; `need` and the time are still counted at `slide_speed`. Sets
# `_carry_stopped` when the sweep made less than it was asked. Returns the time left once `need` is
# covered, else 0 (the carry goes on next step).
func _carry(state: WalkerState, at: Vector3, direction: Vector3, need: float, time: float,
		mask: int, along: Vector3) -> float:
	_carry_stopped = false
	var asked: float = minf(need, _body.slide_speed * time)
	var motion: Vector3 = direction * asked
	if along.length_squared() > REST_MIN_SQUARED:
		motion = along * asked
	var end: Vector3 = at
	if asked > 0.0 and direction.length_squared() > 0.0:
		end = _slide_sweep(at, motion, mask)
	_carry_stopped = Vector2(end.x - at.x, end.z - at.z).length() + _knobs.progress_min \
			< Vector2(motion.x, motion.z).length()
	state.feet = end - Vector3.UP * _knobs.skin
	state.fall_speed = 0.0
	if _carry_stopped or asked < need:
		return 0.0
	return maxf(time - asked / _body.slide_speed, 0.0)


# The flat unit direction of `first`, else of `second`, else -Z.
func _flat_direction(first: Vector3, second: Vector3) -> Vector3:
	var flat: Vector3 = Vector3(first.x, 0.0, first.z)
	if flat.length_squared() > REST_MIN_SQUARED:
		return flat.normalized()
	flat = Vector3(second.x, 0.0, second.z)
	if flat.length_squared() > REST_MIN_SQUARED:
		return flat.normalized()
	return Vector3(0.0, 0.0, -1.0)


# The fraction of `motion` from `start` (the cast's bottom) at which the bottom first reaches the
# top of another body overlapping it in plan (read from the registry, never the engine: Decision
# 8); 1.0 when none. Keeps that body's feet and radius for `_on_creature_top`.
func _creature_top(state: WalkerState, start: Vector3, motion: Vector3) -> float:
	if motion.y >= 0.0:
		return 1.0
	var best: float = 1.0
	var middle: Vector3 = start + motion * 0.5
	_registry.bodies_near(middle, motion.length() * 0.5 + _body.radius, _near)
	for id: BearerId in _near:
		if state.id != null and id.equals(state.id):
			continue
		if not _registry.body_shape(id, _shape):
			continue
		var top: float = _shape.feet.y + _shape.height
		if start.y < top - _knobs.skin or start.y + motion.y >= top:
			continue
		# The cast's bottom stops `skin` above the top, so the feet stand on it.
		var fraction: float = clampf((start.y - top - _knobs.skin) / -motion.y, 0.0, 1.0)
		var there: Vector3 = start + motion * fraction
		if Vector2(there.x - _shape.feet.x, there.z - _shape.feet.z).length() >= _body.radius + _shape.radius:
			continue
		if fraction < best:
			best = fraction
			_top_feet = _shape.feet
			_top_radius = _shape.radius
			_top_height = _shape.height
	return best


# Decision 4, a wall in the air: a step-up try first. Up by at most `step_height` from the contact
# `at`, then a forward cast that reaches the middle at least `radius` past the wall contact
# (party movement story 006, lead rulings 1 and 5; world queries story 018 rulings 8 and 10): the
# reach only finds the far side's ground (from the raised bottom down to 0.05 m below the feet;
# walkable and not `cannot_stand`), it never moves the body. The body moves forward by the rest's
# flat part only: with ground under the middle there it is a landing; else it is lifted onto the
# far ground's height In the air, resting on the far side's lip, and the lip carry takes it on in
# the following rounds at `slide_speed`. True when the try held (`_hit.fraction` is then the share
# of the rest made).
func _step_up(state: WalkerState, at: Vector3, remaining: Vector3, dropped: float, v0: float,
		out_events: Array[WalkEvent]) -> bool:
	var forward: Vector3 = Vector3(remaining.x, 0.0, remaining.z)
	var asked: float = forward.length()
	if asked * asked < REST_MIN_SQUARED:
		return false
	var direction: Vector3 = forward / asked
	var contact: Vector3 = _hit.point
	var reach: float = Vector2(contact.x - at.x, contact.z - at.z).dot(Vector2(direction.x, direction.z)) \
			+ _body.radius
	forward = direction * maxf(asked, reach)
	_queries += 1
	var lift: float = _world.up_cast_fraction(at, _body.step_height, _body.radius, _body.height,
			_mask) * _body.step_height
	if lift <= STEP_UP_ROOM_MIN:
		return false
	var raised: Vector3 = at + Vector3.UP * lift
	_sweep(raised, forward, _mask, &"")
	var made: float = _hit.fraction if _hit.hit else 1.0
	if made <= STEP_UP_FRACTION_MIN:
		return false
	var ahead: Vector3 = raised + forward * made
	var bottom: float = at.y - _knobs.skin - LANDING_BELOW
	if not _ground_at(ahead, ahead.y, bottom, _body.radius, forward):
		return false
	if _ground.normal.y < _walkable_y or _cannot_stand.has(_ground.ground_kind):
		return false
	var far_height: float = _ground.height
	var reached: float = made * forward.length()
	var moved: float = minf(asked, reached)
	var to: Vector3 = raised + direction * moved
	_hit.fraction = moved / asked
	if moved >= reached or (_ground_at(to, to.y, bottom, _body.radius, forward)
			and _ground.normal.y >= _walkable_y and not _cannot_stand.has(_ground.ground_kind)):
		_land(state, to, dropped, v0, out_events)
		return true
	# On the far side's lip: no fall speed while resting there (as `_on_lip`).
	state.feet = Vector3(to.x, far_height, to.z)
	state.fall_speed = 0.0
	state.highest_feet = maxf(state.highest_feet, state.feet.y)
	return true


# Decision 4's floor contact at `at` (the cast's bottom) with `normal`: true when the middle line
# has this contact's ground (`ground_at` into `_ground`, down by `_landing_depth`). The steep face's
# extra depth (`radius x tan(slope)`) is there to find that steep face under the middle, so walkable
# ground found below the walkable depth is not it (world queries story 026: a slab's top edge met in
# the air answers a steep normal, and the floor 3 m under a gap was taken as its landing); that is
# a lip. `skin` is the bound's slack for the ray's rounding.
func _landing_ground(at: Vector3, normal: Vector3, flat: Vector3) -> bool:
	if not _ground_at(at, at.y + LANDING_ABOVE, at.y - _landing_depth(normal), _body.radius, flat):
		return false
	return _ground.normal.y < _walkable_y or _ground.height >= at.y - LANDING_BELOW - _knobs.skin


# How far below a floor contact in the air the middle line is asked for ground (Decision 4's 0.05
# m). Party movement story 006, lead ruling 2 (world queries story 018 ruling 9): on a face steeper
# than walkable the cylinder's rim touches first, `radius x tan(slope)` above the middle's ground,
# so that drop is added and the touch is a landing (Sliding), not a lip.
func _landing_depth(normal: Vector3) -> float:
	if normal.y >= _walkable_y:
		return LANDING_BELOW
	var flat: float = Vector2(normal.x, normal.z).length()
	return LANDING_BELOW + _body.radius * flat / normal.y


# Decision 4's landing at `at` (the cast's bottom), `dropped` metres below the step's start, on the
# ground in `_ground`. `cannot_stand` ground is no landing: CANNOT_STAND, the body resting at the
# contact for its owner to return it (rule 17), and the step ends. Else LANDED(height, speed), and
# the body is On ground (Sliding on steep ground).
func _land(state: WalkerState, at: Vector3, dropped: float, v0: float,
		out_events: Array[WalkEvent]) -> void:
	state.feet = Vector3(at.x, _ground.height, at.z)
	state.fall_speed = 0.0
	state.carried = Vector3.ZERO
	state.ground.copy_from(_ground)
	state.where = Where.ON_GROUND
	state.part_under = &""
	var event: WalkEvent = WalkEvent.new()
	event.ground_kind = _ground.ground_kind
	if _cannot_stand.has(_ground.ground_kind):
		event.kind = WalkEvent.Kind.CANNOT_STAND
		out_events.append(event)
		_ended = true
		return
	event.kind = WalkEvent.Kind.LANDED
	event.height = maxf(state.highest_feet - state.feet.y, 0.0)
	event.speed = minf(sqrt(v0 * v0 + 2.0 * _body.fall_accel * maxf(dropped, 0.0)), _body.fall_speed_max)
	if _ground.kind == WorldQuery.HitKind.PART:
		# Decision 4: a mover's own downward speed is taken off the landing speed.
		event.speed = maxf(event.speed - _part_down_speed(_ground.part_id, state.feet), 0.0)
	out_events.append(event)
	if _ground.normal.y < _walkable_y:
		state.where = Where.SLIDING
	else:
		_stand(state)
		if _ground.kind != WorldQuery.HitKind.PART:
			state.last_ground = state.feet
