## Movement, the module (ADR-0018 Decision 1: the module class as glue over one store and pure
## rules). Implements `design/gdd/party-movement-and-camera.md` rules 1, 2, 4, 5, 9 to 12, 22 and
## 24 (party movement stories 005 to 007): its `w4_bodies` step walks the party's cylinder through
## `CylinderWalker` once a frame of `world_step` (ADR-0010 Decision 3), holds it while the level in
## force is not Running (ADR-0004), and announces what happened along the move in one burst after
## its state is final (ADR-0006; ADR-0010 Decision 3 step 5). Every figure comes from the sealed
## knobs (`movement_tuning.json`, `movement_view.json`); the rules are `MovementFormulas`'.
## Not thread-safe: stepped on the main thread only.
##
## Example:
## [codeblock]
## var movement: Movement = Movement.new(clocks, input, stats, world, registry,
##         registry.block_reporter(), knobs, view_knobs, collision, kinds, max_world_step,
##         deferrer, logger)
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
var _state: MovementState = MovementState.new()
var _push_sink: PartyPushSink
var _party: BearerId = BearerId.party()
var _announcing: bool = false
# Reused every frame (no allocation in the step but the walker's events).
var _frame_events: Array[ActionEvent] = []
var _walk_events: Array[WalkEvent] = []
var _look: LookValue = LookValue.new()


## ADR-0005 Decision 2 injection. `stats` answers `stat_value` (see `_stats`); `collision` and
## `kinds` (the sealed `GroundKind` rows) build the party's `CylinderWalker` with `knobs.body`;
## `max_world_step` is Game flow's (rule 3's cap on a stick's turn).
func _init(clocks: ClockView, input: InputActions, stats: RefCounted, world: WorldQuery,
		registry: MoverRegistry, blocks: BlockReporter, knobs: MovementKnobs,
		view_knobs: ViewKnobs, collision: CollisionKnobs, kinds: Array, max_world_step: float,
		deferrer: Deferrer, logger: Log) -> void:
	_clocks = clocks
	_input = input
	_stats = stats
	_world = world
	_registry = registry
	_blocks = blocks
	_knobs = knobs
	_view_knobs = view_knobs
	_max_world_step = max_world_step
	_deferrer = deferrer
	_logger = logger
	_walker = CylinderWalker.new(world, registry, blocks, collision, knobs.body, kinds)
	_push_sink = PartyPushSink.new(_state.push, knobs, logger)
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
	_registry.set_body(_party, feet, _knobs.body.radius, _knobs.body.height)


## The `PushSink` Hits is handed at Boot stage 9 (story 004).
func push_sink() -> PushSink:
	return _push_sink


## The `w4_bodies` step (ADR-0004 Decision 2): reads `world_step` once; while the level in force
## is not Running the body is held, speed and all (rule 2). Else the walk (formulas 3 and 4) plus
## the push (formula 6) is handed to the walker, then the look turns and tilts (ADR-0017 D8).
func step(clocks: ClockView) -> void:
	var dt: float = clocks.world_step()
	_read_walk_slowly()
	if clocks.level_in_force() != ClockView.Level.RUNNING:
		_state.held = true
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
	if dt > 0.0:
		_state.moved = (body.feet - from) / dt
		_keep_what_the_world_let(was, was_carried, handed)
	_look_step(clocks)
	# Seam: story 012 calls `keeper.set_eyes` here.
	_announce()


## Disconnects every connection made to this module (ADR-0005 Decision 10). Safe to call twice.
func teardown() -> void:
	for connection: Dictionary in get_incoming_connections():
		(connection["signal"] as Signal).disconnect(connection["callable"])
	_walk_events.clear()
	_frame_events.clear()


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


# ADR-0010 Decision 3 step 5 and ADR-0006: the move's events, in the order the walker appended
# them, as one burst once the state is final (every query above already answers the new state).
# A move with no events emits nothing.
func _announce() -> void:
	if _walk_events.is_empty():
		return
	_announcing = true
	for event: WalkEvent in _walk_events:
		match event.kind:
			WalkEvent.Kind.LEFT_GROUND:
				left_ground.emit()
			WalkEvent.Kind.LANDED:
				landed.emit(event.height, event.speed)
	_announcing = false
	_walk_events.clear()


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
