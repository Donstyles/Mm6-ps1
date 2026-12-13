## Movement, the module (ADR-0018 Decision 1: the module class as glue over one store and pure
## rules). Implements `design/gdd/party-movement-and-camera.md` rules 1, 2, 4, 5, 9 to 12, 14, 22
## and 24, and rule 16's riding (party movement stories 005 to 007, 009 and 010): its `w4_bodies` step walks the party's
## cylinder through `CylinderWalker` once a frame of `world_step` (ADR-0010 Decision 3), holds it
## while the level in force is not Running (ADR-0004), and announces what happened along the move in
## one burst after its state is final (ADR-0006; ADR-0010 Decision 3 step 5). Every figure comes
## from the sealed knobs (`movement_tuning.json`, `movement_view.json`); the rules are
## `MovementFormulas`'. It owns the party's `PartyViewKeeper` and `EyeLift` and sets the eye pose
## every step, held or not (rules 9 and 19; story 012b). Creatures (rule 14; story 009): the flat
## motion is clipped against other bodies before the walker's pieces (ADR-0010 Decisions 3 and 8); a
## creature walked into for `shove_delay` joins `clip_move`'s `ignore` list and is pressed through
## at `shove_factor`; a creature `BarringView` marks is never ignored. Movers (rule 16; story 010):
## the walker carries, pushes and reports blocks (ADR-0010 Decision 6 step 2); Movement walks on a
## mover as on still ground, reads the carry out of the world's loss and the footfalls, and logs one
## fault per part that carries the party faster than `platform_speed_max`.
## Not thread-safe: stepped on the main thread only.
##
## Example:
## [codeblock]
## var movement: Movement = Movement.new(clocks, input, stats, world, registry,
##         registry.block_reporter(), knobs, view_knobs, collision, kinds, max_world_step,
##         walk_speed_base, deferrer, logger, barring)
## frame_loop.add_step(FrameLoop.Phase.W4_BODIES, movement.step)
## [/codeblock]
class_name Movement
extends PartyBodyView

const _TAG: StringName = &"movement"
## Input's actions Movement reads (ADR-0009).
const ACTION_WALK_SLOWLY: StringName = &"walk_slowly"
## A walk the world took away at under this speed is not a wall met (a numerical floor, m/s;
## fixed in code, as `PUSH_SPENT_SHARE` is).
const LOST_SPEED_MIN: float = 0.001
## A step on the ground that walked under this speed is standing (formula 7: `step_phase` is 0.5
## when walking starts from standing). A numerical floor, m/s, fixed in code as `LOST_SPEED_MIN` is.
const STANDING_SPEED_MAX: float = 0.001
## Rule 14: a creature whose circle is within this of the party's (m) is touched; one this far
## inside it is overlapped. A numerical floor for the registry's float32 feet, fixed in code.
const CONTACT_SLACK: float = 0.001
## Rule 14: a walk into a creature has lasted `shove_delay` when within this of it (s): fifteen
## steps of 1/60 s sum to just under 0.25 in floats. A numerical floor, fixed in code.
const SHOVE_TIME_SLACK: float = 0.000001
## ADR-0010 Decision 8: the flat motion is clipped against bodies this many times a step (the
## first touch, then the slide along it once more), so two creatures met together are both touched.
const CLIP_ROUNDS: int = 2
## Rule 14's ease out of a creature: the turns from straight away from it tried in order, radians
## (the exit grows with the turn, so the first with ground to stand on is the shortest way). The
## search's shape, fixed in code.
const EASE_TURNS: Array[float] = [0.0, PI * 0.25, -PI * 0.25, PI * 0.5, -PI * 0.5, PI * 0.75,
		-PI * 0.75, PI]
## The walkable test's float slack (as `CylinderWalker.WALKABLE_SLACK`), fixed in code.
const WALKABLE_SLACK: float = 0.000001
## The cause a stopped creature-top carry returns with (rule 17; ruling R71).
const CAUSE_STUCK: StringName = &"stuck"

# Movement's own announcements (rule 22), kept in the order they happened until the next burst.
enum _Note { RETURNED, PLACED, PRESSED_THROUGH }

var _clocks: ClockView
var _input: InputActions
## Heroes and party's `PartyStats` once that base exists (as Hits holds it): it must answer
## `stat_value(bearer: BearerId, stat_name: StringName) -> float`.
var _stats: RefCounted
var _world: WorldQuery
var _registry: MoverRegistry
var _blocks: BlockReporter
var _knobs: MovementKnobs
var _view_knobs: ViewKnobs
var _max_world_step: float
var _deferrer: Deferrer
var _logger: Log
# The roster's barring mark (rule 14; story 009); null marks no creature.
var _barring: BarringView
var _walker: CylinderWalker
var _walk_speed_base: float
var _view_keeper: PartyViewKeeper
var _eye_lift: EyeLift
# `view_bob` as `set_options` last handed it; on until the first options arrive, the option row's
# default (story 012b lead ruling 3).
var _view_bob: bool = true
# Formula 7's `ground_speed` over the last move, m/s (0 in the air or standing).
var _ground_speed: float = 0.0
var _state: MovementState = MovementState.new()
var _push_sink: PartyPushSink
var _party: BearerId = BearerId.party()
var _announcing: bool = false
# Reused every frame (no allocation in the step but the walker's events).
var _frame_events: Array[ActionEvent] = []
var _walk_events: Array[WalkEvent] = []
var _look: LookValue = LookValue.new()
# This move's footfalls (formula 7), their ground kind, and the index of the walker's event they
# come before (the first LEFT_GROUND or LANDED; the events' count when neither).
var _footfalls: int = 0
var _footfall_kind: StringName = &""
var _footfall_at: int = 0
# Movement's own announcements since the last burst, in order; the first `_notes_before_walk` were
# made before this move's walk, the rest after it.
var _note_kinds: Array[int] = []
var _note_causes: Array[StringName] = []
var _note_creatures: Array[BearerId] = []
var _notes_before_walk: int = 0
# Rule 14's reused records: the clip's answer, the creatures it touched this step, bodies near the
# party, one body's shape, and the ease-out's ground probe.
var _clip: ClipResult = ClipResult.new()
var _touched: Array[BearerId] = []
var _near: Array[BearerId] = []
var _shape: BodyShape = BodyShape.new()
var _probe: GroundHit = GroundHit.new()
# Rule 16 (story 010): the ridden part's motion this step, the carry it makes at the feet (m, zero
# off a mover or when the part did not move), and the parts already faulted for going faster than
# `platform_speed_max` (one fault each).
var _motion: PartMotion = PartMotion.new()
var _carry: Vector3 = Vector3.ZERO
var _too_fast: Dictionary[StringName, bool] = {}
# The ground kinds the party cannot stand on (the `cannot_stand` rows), and the walkable floor's
# least normal y.
var _cannot_stand: Dictionary[StringName, bool] = {}
var _walkable_y: float = 0.0


## ADR-0005 Decision 2 injection. `stats` answers `stat_value` (see `_stats`); `collision` and
## `kinds` (the sealed `GroundKind` rows) build the party's `CylinderWalker` with `knobs.body`;
## `max_world_step` is Game flow's (rule 3's cap on a stick's turn); `walk_speed_base` is
## `party_walk_speed`'s base (formula 7's `bob_scale`; the stat row's `base_value`); `barring` is
## the roster's barring mark (rule 14), null marking none.
func _init(clocks: ClockView, input: InputActions, stats: RefCounted, world: WorldQuery,
		registry: MoverRegistry, blocks: BlockReporter, knobs: MovementKnobs,
		view_knobs: ViewKnobs, collision: CollisionKnobs, kinds: Array, max_world_step: float,
		walk_speed_base: float, deferrer: Deferrer, logger: Log,
		barring: BarringView = null) -> void:
	_clocks = clocks
	_input = input
	_stats = stats
	_world = world
	_registry = registry
	_blocks = blocks
	_knobs = knobs
	_view_knobs = view_knobs
	_max_world_step = max_world_step
	_walk_speed_base = walk_speed_base
	_deferrer = deferrer
	_logger = logger
	_barring = barring
	for kind: GroundKind in kinds:
		if kind.cannot_stand:
			_cannot_stand[kind.id] = true
	_walkable_y = cos(deg_to_rad(knobs.body.max_slope_deg)) - WALKABLE_SLACK
	_walker = CylinderWalker.new(world, registry, blocks, collision, knobs.body, kinds)
	_push_sink = PartyPushSink.new(_state.push, knobs, logger)
	_view_keeper = PartyViewKeeper.new(view_knobs, clocks, logger)
	_eye_lift = EyeLift.new(view_knobs, knobs.body)
	_state.body.id = _party


## Stands the party at `feet` facing `yaw`, On ground, before its first step, and writes its body
## to the registry. Story 011's `place_at` (nearest free ground, `placed`) builds on it.
func start_at(feet: Vector3, yaw: float) -> void:
	var body: WalkerState = _state.body
	body.feet = feet
	body.facing = MovementFormulas.wrap_yaw(yaw)
	body.where = CylinderWalker.Where.ON_GROUND
	body.last_ground = feet
	body.highest_feet = feet.y
	body.fall_speed = 0.0
	_state.walk = Vector3.ZERO
	_state.moved = Vector3.ZERO
	_state.step_phase = 0.5
	_registry.set_body(_party, feet, _knobs.body.radius, _knobs.body.height)


## The party's view (ADR-0017): its eye pose, set every `w4_bodies` step, and its lending.
func view_keeper() -> PartyViewKeeper:
	return _view_keeper


## Movement's two player options (ADR-0017 Decision 9), from App's `OptionsHandout`: the keeper
## stores them for its next step; `view_bob` reaches the eye lift from the next step on.
func set_options(options: ViewOptions) -> void:
	_view_keeper.set_options(options)
	_view_bob = options.view_bob


## The `PushSink` Hits is handed at Boot stage 9 (story 004).
func push_sink() -> PushSink:
	return _push_sink


## The `w4_bodies` step (ADR-0004 Decision 2): reads `world_step` once; while the level in force
## is not Running the body is held, speed and all (rule 2). Else the walk (formulas 3 and 4) plus
## the push (formula 6) is handed to the walker, then the look turns and tilts (ADR-0017 D8).
## Last, held or not, the eye: the walker's step-ups and landing go to the eye lift, which advances
## by this world step (0 while held, so the pose holds), and the keeper's `set_eyes` gets the feet,
## facing, tilt and lift (story 012b; rules 9 and 19).
func step(clocks: ClockView) -> void:
	var dt: float = clocks.world_step()
	_read_walk_slowly()
	if clocks.level_in_force() != ClockView.Level.RUNNING:
		_state.held = true
		_set_eyes(0.0, false)
		return
	_state.held = false
	var body: WalkerState = _state.body
	var walk_speed: float = _stats.call(&"stat_value", _party, MovementSchema.WALK_SPEED)
	var move: Vector2 = _input.move()
	var shoving: bool = _keep_pressed()
	var target: Vector3 = MovementFormulas.target_velocity(walk_speed, move, body.facing,
			_state.walk_slowly, MovementFormulas.ground_factor(false, shoving, _knobs), _knobs)
	_state.walk = MovementFormulas.ease_velocity(_state.walk, target, move.length() > 0.0,
			body.where == CylinderWalker.Where.IN_AIR, walk_speed, dt, _knobs)
	var pushed: Vector3 = MovementFormulas.push_step(_state.push, dt, _knobs.push_decay_time)
	var handed: Vector3 = _state.walk
	if body.where == CylinderWalker.Where.ON_GROUND or body.where == CylinderWalker.Where.ON_MOVER:
		handed = MovementFormulas.along_ground(handed, body.ground.normal)
	if dt > 0.0:
		handed += pushed / dt
	var from: Vector3 = body.feet
	var was: CylinderWalker.Where = body.where
	var was_carried: bool = was == CylinderWalker.Where.IN_AIR and body.fall_speed <= 0.0
	var carried_before: Vector3 = body.carried if was == CylinderWalker.Where.IN_AIR else Vector3.ZERO
	_read_ride(dt)
	var through: Vector3 = handed
	if dt > 0.0:
		if move == Vector2.ZERO:
			through += _ease_out(walk_speed, dt)
		through = _clip_bodies(through, dt)
		_count_shoves(move != Vector2.ZERO, dt)
	_walk_events.clear()
	_walker.step(body, through, dt, WorldQuery.MASK_BODY, _walk_events)
	_notes_before_walk = _note_kinds.size()
	_count_footfalls(from, was, dt, handed)
	if _walked(WalkEvent.Kind.STUCK):
		_return_stuck()
	elif dt > 0.0:
		_state.moved = (body.feet - from) / dt
		_keep_what_the_world_let(was, was_carried, handed, carried_before, dt)
	_look_step(clocks)
	_feel_the_move()
	_set_eyes(dt, _look.rate != Vector2.ZERO or _look.distance != Vector2.ZERO)
	_announce()


## Disconnects every connection made to this module (ADR-0005 Decision 10). Safe to call twice.
func teardown() -> void:
	for connection: Dictionary in get_incoming_connections():
		(connection["signal"] as Signal).disconnect(connection["callable"])
	_walk_events.clear()
	_frame_events.clear()
	_clear_notes()
	_state.pressed.clear()
	_state.shove_ids.clear()
	_state.shove_times.clear()


func is_announcing() -> bool:
	return _announcing


func feet() -> Vector3:
	return _state.body.feet


func velocity() -> Vector3:
	return _state.moved


func facing() -> float:
	return _state.body.facing


func tilt() -> float:
	return _state.pitch


func where() -> CylinderWalker.Where:
	return _state.body.where


# ADR-0010 Decision 3 step 5 and ADR-0006: everything the move announces, in the order it happened
# along the move, as one burst once the state is final (every query above already answers the new
# state): Movement's own notes made before the walk (and between steps), the walker's events with
# the footfalls walked before the first of them, then the notes made after the walk. A move with
# nothing to announce emits nothing. Notes made while the world is held wait for the next move.
func _announce() -> void:
	if _footfalls == 0 and _note_kinds.is_empty() and not _walk_heard():
		_walk_events.clear()
		return
	_announcing = true
	for index: int in _notes_before_walk:
		_say_note(index)
	for index: int in _walk_events.size():
		if index == _footfall_at:
			_say_footfalls()
		var event: WalkEvent = _walk_events[index]
		match event.kind:
			WalkEvent.Kind.LEFT_GROUND:
				left_ground.emit()
			WalkEvent.Kind.LANDED:
				landed.emit(event.height, event.speed)
	if _footfall_at >= _walk_events.size():
		_say_footfalls()
	for index: int in range(_notes_before_walk, _note_kinds.size()):
		_say_note(index)
	_announcing = false
	_walk_events.clear()
	_clear_notes()


# True when the walker's events hold one that is announced (LEFT_GROUND or LANDED).
func _walk_heard() -> bool:
	for event: WalkEvent in _walk_events:
		if event.kind == WalkEvent.Kind.LEFT_GROUND or event.kind == WalkEvent.Kind.LANDED:
			return true
	return false


func _say_footfalls() -> void:
	for count: int in _footfalls:
		footfall.emit(_footfall_kind)
	_footfalls = 0


func _say_note(index: int) -> void:
	match _note_kinds[index]:
		_Note.RETURNED:
			returned.emit(_note_causes[index])
		_Note.PLACED:
			placed.emit()
		_Note.PRESSED_THROUGH:
			pressed_through.emit(_note_creatures[index])


func _clear_notes() -> void:
	_note_kinds.clear()
	_note_causes.clear()
	_note_creatures.clear()
	_notes_before_walk = 0


# Rule 22: the body was taken back to safe ground for `cause` (`fell_out`, `cannot_stand` or
# `stuck`). Story 011's return calls it; announced in the next burst, in the order noted.
func _note_returned(cause: StringName) -> void:
	_add_note(_Note.RETURNED, cause, null)


# Rule 22: the body was placed at a point (rule 18). Story 011's `place_at` calls it.
func _note_placed() -> void:
	_add_note(_Note.PLACED, &"", null)


# Rule 22: the party pressed through `creature` (rule 14). Story 009's rule calls it.
func _note_pressed_through(creature: BearerId) -> void:
	_add_note(_Note.PRESSED_THROUGH, &"", creature)


func _add_note(kind: _Note, cause: StringName, creature: BearerId) -> void:
	_note_kinds.append(kind)
	_note_causes.append(cause)
	_note_creatures.append(creature)


# Formula 7 over this move: the ground walked is the feet's motion while On ground (a slope's along
# its face), or On a mover the feet's motion less the part's carry (rule 16: walking on a mover is
# walking; being carried is not); in the air there is none. A step that began On a mover and left
# it walked the lesser of its motion less the carry and its flat walk over `dt` (the part does not
# hold `last_ground`); its footfalls are on the part's ground. A step with a part blocked made no
# walk (world queries story 022 lead ruling 1). A step that began On ground and left it walked from `from`
# to its last ground (`last_ground`), its footfalls on the ground it left and heard before
# LEFT_GROUND. A step that lands sets `step_phase` to 0.5; the ground walked after a landing in the
# same step is not counted (under half a `step_length` at any speed and step Game flow allows). A
# step On ground that walked under `STANDING_SPEED_MAX` is standing: `step_phase` is 0.5. The
# ground walked over `dt` is formula 7's `ground_speed` (0 in the air or standing), the bob's scale.
func _count_footfalls(from: Vector3, was: CylinderWalker.Where, dt: float,
		handed: Vector3) -> void:
	var body: WalkerState = _state.body
	_footfalls = 0
	_ground_speed = 0.0
	_footfall_at = _walk_events.size()
	var left_at: int = -1
	var landed_here: bool = false
	for index: int in _walk_events.size():
		var kind: WalkEvent.Kind = _walk_events[index].kind
		if kind == WalkEvent.Kind.LEFT_GROUND and left_at < 0:
			left_at = index
			_footfall_at = mini(_footfall_at, index)
		elif kind == WalkEvent.Kind.LANDED:
			landed_here = true
			_footfall_at = mini(_footfall_at, index)
	if was == CylinderWalker.Where.ON_GROUND or was == CylinderWalker.Where.ON_MOVER:
		var on_mover: bool = was == CylinderWalker.Where.ON_MOVER
		var start: Vector3 = from + _carry
		var ground: float = 0.0
		if _walked(WalkEvent.Kind.BLOCKED_PART):
			_footfall_kind = body.ground.ground_kind
		elif left_at >= 0:
			if not landed_here and on_mover:
				ground = minf((body.feet - start).length(),
						Vector2(handed.x, handed.z).length() * dt)
			elif not landed_here:
				ground = minf((body.last_ground - from).length(), (body.feet - from).length())
			_footfall_kind = _walk_events[left_at].ground_kind
		else:
			ground = (body.feet - start).length()
			_footfall_kind = body.ground.ground_kind
			if dt > 0.0 and ground < STANDING_SPEED_MAX * dt:
				_state.step_phase = 0.5
				ground = 0.0
		if dt > 0.0:
			_ground_speed = ground / dt
		var step_length: float = _view_knobs.step_length
		_footfalls = MovementFormulas.footfalls_due(_state.step_phase, ground, step_length)
		_state.step_phase = MovementFormulas.step_phase_next(_state.step_phase, ground, step_length)
	if landed_here:
		_state.step_phase = 0.5


# The walker's events this move that the eye feels (story 012b): each STEPPED_UP's rise, each
# STEPPED_DOWN's drop (as a negative rise; lead ruling 2) and a LANDED's speed (rules 9 and 19).
func _feel_the_move() -> void:
	for event: WalkEvent in _walk_events:
		match event.kind:
			WalkEvent.Kind.STEPPED_UP:
				_eye_lift.note_rise(event.rise)
			WalkEvent.Kind.STEPPED_DOWN:
				_eye_lift.note_rise(-event.rise)
			WalkEvent.Kind.LANDED:
				_eye_lift.note_landing(event.speed)


# The eye lift advanced by `world_step` (0 while held: bob, dip and gap hold), then the keeper's eye
# pose set from the body and the look; `looked` is this frame's look turn or tilt (ADR-0017 D4).
func _set_eyes(world_step: float, looked: bool) -> void:
	var lift: float = _eye_lift.advance(world_step, _state.step_phase, _ground_speed,
			_walk_speed_base, _view_bob)
	_view_keeper.set_eyes(_state.body.feet, _state.body.facing, _state.pitch, lift, looked)


# `walk_slowly` from this frame's press and release events, in order (ADR-0009: events, not
# `is_down`; a cancelled press is no release, but the action is no longer held).
func _read_walk_slowly() -> void:
	_input.events(_frame_events)
	for event: ActionEvent in _frame_events:
		if event.action != ACTION_WALK_SLOWLY:
			continue
		_state.walk_slowly = event.kind == ActionEvent.Kind.PRESSED


# Rule 3 through `MovementFormulas.look_step`, on the interface clock.
func _look_step(clocks: ClockView) -> void:
	_input.look(_look)
	var facing_now: Vector2 = MovementFormulas.look_step(_state.body.facing, _state.pitch, _look,
			clocks.interface_step(), _max_world_step, _knobs, _view_knobs.pitch_limit_deg)
	_state.body.facing = facing_now.x
	_state.pitch = facing_now.y


# Rule 16 (story 010), before the walker's step: the carry the ridden part makes at the feet this
# step (`now * before.inverse() * feet`, as the walker carries them), zero off a mover or when the
# part did not move. A part whose carry at the feet over `dt` is faster than `platform_speed_max`
# still carries the party; the first time, one fault names it (ADR-0010 Decision 6).
func _read_ride(dt: float) -> void:
	_carry = Vector3.ZERO
	var body: WalkerState = _state.body
	if body.where != CylinderWalker.Where.ON_MOVER or body.part_under == &"":
		return
	if not _registry.part_motion(body.part_under, _motion) or not _motion.moved:
		return
	_carry = _motion.now * (_motion.before.affine_inverse() * body.feet) - body.feet
	if dt <= 0.0 or _carry.length() / dt <= _knobs.platform_speed_max \
			or _too_fast.has(body.part_under):
		return
	_too_fast[body.part_under] = true
	_logger.fault(_TAG, "part %s carries the party at %.2f m/s, over platform_speed_max %.2f"
			% [body.part_under, _carry.length() / dt, _knobs.platform_speed_max])


# Rule 6's "never sticks" (AC-14): on the ground or in the air, the part of the eased walk that
# the world took away (a wall met) is dropped, so turning away from a wall moves at once. The
# world's loss is the flat velocity handed less the flat velocity made; only the walk's part along
# that loss is dropped (a push into a wall never turns the walk). Sliding replaces the motion, and
# so does a carry in the air (a foot on a lip, a creature's top: ADR-0010 Decision 4), which keeps
# the body In the air with no fall speed; no loss is read in a step that began or ended carried
# (`was_carried`: In the air with no fall speed at the step's start). Rule 16 (story 010): the
# made velocity holds a mover's share, which the world did not take from the walk: the ridden
# part's carry over `dt` On a mover, the `carried` speed (`carried_before`) In the air. No loss is
# read in a step whose mover share is split in time (one that left a mover for the air, or landed
# with a carried speed), nor in one with a part blocked (its walk was not made).
func _keep_what_the_world_let(was: CylinderWalker.Where, was_carried: bool,
		handed: Vector3, carried_before: Vector3, dt: float) -> void:
	var now: CylinderWalker.Where = _state.body.where
	if was == CylinderWalker.Where.SLIDING or now == CylinderWalker.Where.SLIDING:
		return
	if was_carried or (now == CylinderWalker.Where.IN_AIR and _state.body.fall_speed <= 0.0):
		return
	if _walked(WalkEvent.Kind.BLOCKED_PART):
		return
	if was == CylinderWalker.Where.ON_MOVER and now == CylinderWalker.Where.IN_AIR:
		return
	if carried_before != Vector3.ZERO and now != CylinderWalker.Where.IN_AIR:
		return
	var made: Vector3 = Vector3(_state.moved.x, 0.0, _state.moved.z) - _carry / dt \
			- Vector3(carried_before.x, 0.0, carried_before.z)
	var lost: Vector3 = Vector3(handed.x, 0.0, handed.z) - made
	if lost.length() < LOST_SPEED_MIN:
		return
	var into: Vector3 = lost.normalized()
	_state.walk -= into * maxf(_state.walk.dot(into), 0.0)


# ---- rule 14: creatures --------------------------------------------------------------------------

# Rule 14, at the step's start: a pressed creature stays pressed while the party touches or
# overlaps it, and leaves the list on the step it no longer does (or has no body: it died or left).
# Any creature not barring the way that overlaps the party now is ignored at once, with no
# `shove_delay` and nothing announced (Edge Cases, "Creatures": one appearing on or landing on the
# party, or the party standing inside one). True while any creature is pressed: `shove_factor`
# applies once, however many.
func _keep_pressed() -> bool:
	var pressed: Array[BearerId] = _state.pressed
	for index: int in range(pressed.size() - 1, -1, -1):
		if _gap_to(pressed[index]) >= CONTACT_SLACK:
			pressed.remove_at(index)
	var body: WalkerState = _state.body
	var middle: Vector3 = body.feet + Vector3.UP * (_knobs.body.height * 0.5)
	_registry.bodies_near(middle, _knobs.body.radius + _knobs.body.height * 0.5, _near)
	for id: BearerId in _near:
		if id.kind != BearerId.Kind.CREATURE or _bars(id) or _named(pressed, id):
			continue
		if _gap_to(id) < -CONTACT_SLACK:
			pressed.append(id)
	return not pressed.is_empty()


# The flat gap from the party's circle to the body of `id` (negative inside it), m; INF when `id`
# has no body or the two do not overlap in height (as `clip_move` reads them).
func _gap_to(id: BearerId) -> float:
	if not _registry.body_shape(id, _shape):
		return INF
	var feet: Vector3 = _state.body.feet
	if _shape.feet.y >= feet.y + _knobs.body.height or feet.y >= _shape.feet.y + _shape.height:
		return INF
	var flat: float = Vector2(feet.x - _shape.feet.x, feet.z - _shape.feet.z).length()
	return flat - _knobs.body.radius - _shape.radius


# ADR-0010 Decisions 3 and 8: the flat motion of `velocity` over `dt` clipped against other bodies
# before the walker's pieces, the pressed creatures ignored; at most `CLIP_ROUNDS` touches (the
# slide after the last is dropped). Keeps the bodies touched in `_touched`; answers the velocity
# made.
func _clip_bodies(velocity: Vector3, dt: float) -> Vector3:
	_touched.clear()
	var at: Vector3 = _state.body.feet
	var motion: Vector3 = Vector3(velocity.x, 0.0, velocity.z) * dt
	var made: Vector3 = Vector3.ZERO
	for round_index: int in CLIP_ROUNDS:
		if motion.length_squared() <= 0.0:
			break
		_registry.clip_move(_party, at, motion, _state.pressed, 0.0, _clip)
		var part: Vector3 = motion * _clip.fraction
		made += part
		at += part
		if _clip.touched == null:
			break
		_touched.append(_clip.touched)
		motion = _clip.slid_motion
	return Vector3(made.x, velocity.y, made.z) / dt


# Rule 14's count: each creature not barring the way that the party walks into (`walking`: `move`
# held, and the clip touched it this step) adds `dt` to its time; past `shove_delay` it is pressed
# (ignored from the next step on) and `pressed_through` is noted once for this press. A creature not
# walked into this step starts again from nothing at its next touch.
func _count_shoves(walking: bool, dt: float) -> void:
	var ids: Array[BearerId] = _state.shove_ids
	var times: Array[float] = _state.shove_times
	for index: int in range(ids.size() - 1, -1, -1):
		if not walking or not _named(_touched, ids[index]):
			ids.remove_at(index)
			times.remove_at(index)
	if not walking:
		return
	for id: BearerId in _touched:
		if id.kind != BearerId.Kind.CREATURE or _bars(id) or _named(_state.pressed, id):
			continue
		var index: int = _index_of(ids, id)
		if index < 0:
			ids.append(id)
			times.append(0.0)
			index = ids.size() - 1
		times[index] += dt
		if times[index] >= _knobs.shove_delay - SHOVE_TIME_SLACK:
			ids.remove_at(index)
			times.remove_at(index)
			_state.pressed.append(id)
			_note_pressed_through(id)


# Edge Cases, "Creatures": standing still while overlapping a creature, the body is eased out at
# `shove_factor` of `walk_speed` by the shortest way that keeps it on ground it can stand on,
# never over an edge: the creature it is deepest in, the turns of `EASE_TURNS` from straight away
# from it in order, the first whose exit point has walkable ground (not `cannot_stand`) within
# `step_height` under the middle line. On the ground only; no such way, no ease. Answers the
# velocity to add, no further than the exit.
func _ease_out(walk_speed: float, dt: float) -> Vector3:
	var body: WalkerState = _state.body
	if body.where != CylinderWalker.Where.ON_GROUND and body.where != CylinderWalker.Where.ON_MOVER:
		return Vector3.ZERO
	var middle: Vector3 = body.feet + Vector3.UP * (_knobs.body.height * 0.5)
	_registry.bodies_near(middle, _knobs.body.radius + _knobs.body.height * 0.5, _near)
	var deepest: float = -CONTACT_SLACK
	var centre: Vector3 = Vector3.ZERO
	var reach: float = 0.0
	for id: BearerId in _near:
		if id.kind != BearerId.Kind.CREATURE:
			continue
		var gap: float = _gap_to(id)
		if gap < deepest:
			deepest = gap
			centre = _shape.feet
			reach = _knobs.body.radius + _shape.radius + CONTACT_SLACK
	if reach <= 0.0:
		return Vector3.ZERO
	var away: Vector3 = Vector3(body.feet.x - centre.x, 0.0, body.feet.z - centre.z)
	var base: Vector3 = away.normalized() if away.length_squared() > 0.0 \
			else Vector3.BACK.rotated(Vector3.UP, body.facing)
	for turn: float in EASE_TURNS:
		var along: Vector3 = base.rotated(Vector3.UP, turn)
		var b: float = away.dot(along)
		var exit: float = -b + sqrt(maxf(b * b - (away.length_squared() - reach * reach), 0.0))
		if _stands_at(body.feet + along * exit, along):
			return along * minf(_knobs.shove_factor * walk_speed, exit / dt)
	return Vector3.ZERO


# True when walkable ground the party can stand on lies under the middle line at `at`, within
# `step_height` above or below it.
func _stands_at(at: Vector3, along: Vector3) -> bool:
	var step: float = _knobs.body.step_height
	if not _world.ground_at(at, at.y + step, at.y - step, 0.0, along, _probe):
		return false
	return _probe.found and _probe.normal.y >= _walkable_y \
			and not _cannot_stand.has(_probe.ground_kind)


# Rule 14 with ruling R71: a creature-top carry stopped with the creature still under the middle
# (the walker's STUCK). Stands the body back on its last ground with no fall (stand-in for story
# 011's return to safe ground, which replaces this) and notes `returned(stuck)`; no landing.
func _return_stuck() -> void:
	var body: WalkerState = _state.body
	body.feet = body.last_ground
	body.where = CylinderWalker.Where.ON_GROUND
	body.fall_speed = 0.0
	body.highest_feet = body.feet.y
	body.carried = Vector3.ZERO
	body.carry_over = Vector3.ZERO
	body.part_under = &""
	_state.walk = Vector3.ZERO
	_state.moved = Vector3.ZERO
	_registry.set_body(_party, body.feet, _knobs.body.radius, _knobs.body.height)
	_note_returned(CAUSE_STUCK)


# True when the walker's events this move hold one of `kind`.
func _walked(kind: WalkEvent.Kind) -> bool:
	for event: WalkEvent in _walk_events:
		if event.kind == kind:
			return true
	return false


func _bars(creature: BearerId) -> bool:
	return _barring != null and _barring.bars_the_way(creature)


func _named(ids: Array[BearerId], id: BearerId) -> bool:
	return _index_of(ids, id) >= 0


func _index_of(ids: Array[BearerId], id: BearerId) -> int:
	for index: int in ids.size():
		if ids[index].equals(id):
			return index
	return -1
