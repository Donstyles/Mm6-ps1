## Movement, the module (ADR-0018 Decision 1: the module class as glue over one store and pure
## rules). Implements `design/gdd/party-movement-and-camera.md` rules 1, 2, 4, 5, 9 to 12, 22 and
## 24 (party movement stories 005 to 007): its `w4_bodies` step walks the party's cylinder through
## `CylinderWalker` once a frame of `world_step` (ADR-0010 Decision 3), holds it while the level in
## force is not Running (ADR-0004), and announces what happened along the move in one burst after
## its state is final (ADR-0006; ADR-0010 Decision 3 step 5). Every figure comes from the sealed
## knobs (`movement_tuning.json`, `movement_view.json`); the rules are `MovementFormulas`'. It owns
## the party's `PartyViewKeeper` and `EyeLift` and sets the eye pose every step, held or not
## (rules 9 and 19; story 012b).
## Not thread-safe: stepped on the main thread only.
##
## Example:
## [codeblock]
## var movement: Movement = Movement.new(clocks, input, stats, world, registry,
##         registry.block_reporter(), knobs, view_knobs, collision, kinds, max_world_step,
##         walk_speed_base, deferrer, logger)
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


## ADR-0005 Decision 2 injection. `stats` answers `stat_value` (see `_stats`); `collision` and
## `kinds` (the sealed `GroundKind` rows) build the party's `CylinderWalker` with `knobs.body`;
## `max_world_step` is Game flow's (rule 3's cap on a stick's turn); `walk_speed_base` is
## `party_walk_speed`'s base (formula 7's `bob_scale`; the stat row's `base_value`).
func _init(clocks: ClockView, input: InputActions, stats: RefCounted, world: WorldQuery,
		registry: MoverRegistry, blocks: BlockReporter, knobs: MovementKnobs,
		view_knobs: ViewKnobs, collision: CollisionKnobs, kinds: Array, max_world_step: float,
		walk_speed_base: float, deferrer: Deferrer, logger: Log) -> void:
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
	var target: Vector3 = MovementFormulas.target_velocity(walk_speed, move, body.facing,
			_state.walk_slowly, MovementFormulas.ground_factor(false, false, _knobs), _knobs)
	_state.walk = MovementFormulas.ease_velocity(_state.walk, target, move.length() > 0.0,
			body.where == CylinderWalker.Where.IN_AIR, walk_speed, dt, _knobs)
	var pushed: Vector3 = MovementFormulas.push_step(_state.push, dt, _knobs.push_decay_time)
	var handed: Vector3 = _state.walk
	if body.where == CylinderWalker.Where.ON_GROUND:
		handed = MovementFormulas.along_ground(handed, body.ground.normal)
	if dt > 0.0:
		handed += pushed / dt
	var from: Vector3 = body.feet
	var was: CylinderWalker.Where = body.where
	var was_carried: bool = was == CylinderWalker.Where.IN_AIR and body.fall_speed <= 0.0
	_walk_events.clear()
	_walker.step(body, handed, dt, WorldQuery.MASK_BODY, _walk_events)
	_notes_before_walk = _note_kinds.size()
	_count_footfalls(from, was, dt)
	if dt > 0.0:
		_state.moved = (body.feet - from) / dt
		_keep_what_the_world_let(was, was_carried, handed)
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
# its face); in the air there is none. A step that began On ground and left it walked from `from`
# to its last ground (`last_ground`), its footfalls on the ground it left and heard before
# LEFT_GROUND. A step that lands sets `step_phase` to 0.5; the ground walked after a landing in the
# same step is not counted (under half a `step_length` at any speed and step Game flow allows). A
# step On ground that walked under `STANDING_SPEED_MAX` is standing: `step_phase` is 0.5. The
# ground walked over `dt` is formula 7's `ground_speed` (0 in the air or standing), the bob's scale.
func _count_footfalls(from: Vector3, was: CylinderWalker.Where, dt: float) -> void:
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
	if was == CylinderWalker.Where.ON_GROUND:
		var ground: float = 0.0
		if left_at >= 0:
			if not landed_here:
				ground = minf((body.last_ground - from).length(), (body.feet - from).length())
			_footfall_kind = _walk_events[left_at].ground_kind
		else:
			ground = (body.feet - from).length()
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


# Rule 6's "never sticks" (AC-14): on the ground or in the air, the part of the eased walk that
# the world took away (a wall met) is dropped, so turning away from a wall moves at once. The
# world's loss is the flat velocity handed less the flat velocity made; only the walk's part along
# that loss is dropped (a push into a wall never turns the walk). Sliding replaces the motion, and
# so does a carry in the air (a foot on a lip, a creature's top: ADR-0010 Decision 4), which keeps
# the body In the air with no fall speed; no loss is read in a step that began or ended carried
# (`was_carried`: In the air with no fall speed at the step's start).
func _keep_what_the_world_let(was: CylinderWalker.Where, was_carried: bool,
		handed: Vector3) -> void:
	var now: CylinderWalker.Where = _state.body.where
	if was == CylinderWalker.Where.SLIDING or now == CylinderWalker.Where.SLIDING:
		return
	if was_carried or (now == CylinderWalker.Where.IN_AIR and _state.body.fall_speed <= 0.0):
		return
	var made: Vector3 = Vector3(_state.moved.x, 0.0, _state.moved.z)
	var lost: Vector3 = Vector3(handed.x, 0.0, handed.z) - made
	if lost.length() < LOST_SPEED_MIN:
		return
	var into: Vector3 = lost.normalized()
	_state.walk -= into * maxf(_state.walk.dot(into), 0.0)
