## One `Movement` over a test place (party movement stories 005 onward): the starting knobs (the
## GDD's Tuning Knobs, built in memory), a `ClockView` written by hand a frame at a time, a
## `ScriptedInputActions`, a `FakePartyStats` answering `party_walk_speed`, a real `MoverRegistry`
## and a recording log. `frame(dt)` is one frame: the clocks, `read_input`, then Movement's step.
## Parts (story 010): `add_part` enters a part in the registry and the fake (a box kept at the
## part's origin; the fake's boxes do not turn), and `frame_moving` plays the parts' owner first in
## the frame (ADR-0010 Decision 6 step 1), `settle` its step 4. The stepped loop (story 014):
## `use_loop` builds a `FrameLoop` (not engine-driven) over a `ManualClockSource` with Input's step
## in `f2_input` and Movement's in `w4_bodies`; `loop_frame` runs one frame of it, the world step
## by Game flow's formula 2.
class_name MovementRig
extends RefCounted

const Fixtures: GDScript = preload("res://tests/unit/movement/movement_fixtures.gd")

## Game flow's `max_world_step` starting value (flow_tuning.json), s.
const MAX_WORLD_STEP: float = 0.10
## The stat's base (`walk_speed_base`), m/s.
const WALK_SPEED_BASE: float = 5.0
## The view knobs' starting values (movement_view.json).
const VIEW_ROW: Dictionary = {
	"eye_height": 1.6, "pitch_limit_deg": 75.0, "view_return_time": 0.3, "step_smooth_time": 0.08,
	"bob_height": 0.03, "step_length": 1.5, "land_dip_max": 0.12, "land_dip_time": 0.2,
	"dip_start_speed": 4.0, "view_near": 0.1, "view_far": 1000.0, "view_aspect_max": 4.0,
}

## The clocks Movement reads.
var clocks: ClockView = ClockView.new()
## The input Movement reads.
var input: ScriptedInputActions = ScriptedInputActions.new()
## The stats Movement reads `party_walk_speed` from.
var stats: FakePartyStats = FakePartyStats.new()
## The place.
var world: FakeWorldQuery
## The registry the party's body is written to.
var registry: MoverRegistry
## The module under test.
var movement: Movement
## Every log entry.
var sink: RecordingLogSink = RecordingLogSink.new()
## Movement's knobs.
var knobs: MovementKnobs
## The roster's barring mark Movement reads (story 009); marks nothing until a test marks.
var barring: FakeBarringView = FakeBarringView.new()

## The parts' owner's `PartMover` (story 010), taken on the first `add_part`.
var mover: PartMover

## The stepped `FrameLoop` (story 014), null until `use_loop`; freed by `teardown`.
var loop: FrameLoop

var _writer: ClockWriter
var _max_world_step: float
var _source: ManualClockSource
# Each part's box relative to its transform's origin, and the server bodies made for the parts.
var _part_boxes: Dictionary[StringName, AABB] = {}
var _part_bodies: Array[RID] = []


## A rig over `place`, the party standing at `feet` facing `yaw`, walking at `walk_speed`;
## `overrides` change the movement tuning's starting values; `kinds` are the `GroundKind` rows
## (empty: `WalkerBodies.kinds()`, which name no footfall; story 015 hands its own).
func _init(place: FakeWorldQuery, feet: Vector3 = Vector3.ZERO, yaw: float = 0.0,
		walk_speed: float = WALK_SPEED_BASE, overrides: Dictionary = {},
		max_world_step: float = MAX_WORLD_STEP, kinds: Array = []) -> void:
	world = place
	_max_world_step = max_world_step
	_writer = ClockWriter.new(clocks)
	var logger: Log = Log.new(sink)
	registry = MoverRegistry.new(clocks, WalkerBodies.GRID, logger)
	knobs = Fixtures.knobs(overrides)
	stats.set_stat(BearerId.party(), MovementSchema.WALK_SPEED, walk_speed)
	movement = Movement.new(clocks, input, stats, world, registry, registry.block_reporter(), knobs,
			ViewKnobs.from_row(VIEW_ROW), WalkerBodies.collision(),
			WalkerBodies.kinds() if kinds.is_empty() else kinds,
			max_world_step, WALK_SPEED_BASE, Deferrer.new(1000, logger), logger, barring)
	movement.start_at(feet, yaw)


## Stands creature `number`'s body in the registry: a cylinder at `feet`, `radius` wide and
## `height` tall, as Creature behaviour writes it (story 009).
func add_creature(number: int, feet: Vector3, radius: float, height: float) -> BearerId:
	var creature: BearerId = BearerId.for_creature(number)
	registry.set_body(creature, feet, radius, height)
	return creature


## Enters part `part_id` (story 010): a server body in the registry at `xform` and the fake's box
## `local` placed at `xform`'s origin, standing on it reads `ground_kind`.
func add_part(part_id: StringName, local: AABB, xform: Transform3D,
		ground_kind: StringName = MovementTestPlace.STONE) -> void:
	if mover == null:
		mover = registry.take_part_mover()
	var body: RID = PhysicsServer3D.body_create()
	_part_bodies.append(body)
	registry.registrar().add_part(part_id, body, xform)
	_part_boxes[part_id] = local
	world.add_part(part_id, AABB(local.position + xform.origin, local.size), ground_kind)


## Moves part `part_id` to `xform` through the `PartMover`, its fake box with it.
func place_part(part_id: StringName, xform: Transform3D) -> void:
	mover.move_part(part_id, xform)
	var local: AABB = _part_boxes[part_id]
	world.move_part(part_id, AABB(local.position + xform.origin, local.size))


## One running frame of `dt` whose parts' owner first moves each part in `moves` (part id to its
## transform now), then Input's step and Movement's (ADR-0004's `w4_bodies` order).
func frame_moving(dt: float, moves: Dictionary) -> void:
	_writer.write(dt, dt, dt, 1.0, ClockView.Level.RUNNING, true)
	for part_id: StringName in moves:
		place_part(part_id, moves[part_id])
	input.read_input(clocks)
	movement.step(clocks)


## The parts' owner settling after Movement (ADR-0010 Decision 6 step 4): a part reported blocked
## goes back to its frame-start transform. True when it was reported.
func settle(part_id: StringName) -> bool:
	if not mover.take_blocked(part_id):
		return false
	place_part(part_id, mover.frame_start_xform(part_id))
	return true


## One frame: the clocks at `dt` world seconds with `level` in force, Input's step, Movement's.
func frame(dt: float, level: ClockView.Level = ClockView.Level.RUNNING) -> void:
	var running: bool = level == ClockView.Level.RUNNING
	_writer.write(dt if running else 0.0, dt, dt, 1.0, level, running)
	input.read_input(clocks)
	movement.step(clocks)


## `count` frames of `dt` with `level` in force.
func frames(count: int, dt: float, level: ClockView.Level = ClockView.Level.RUNNING) -> void:
	for index: int in count:
		frame(dt, level)


## One frame whose world step is `dt` while `level` is in force (a held level with a world step,
## to prove the level, not the step, holds the body).
func frame_with_step(dt: float, level: ClockView.Level) -> void:
	_writer.write(dt, dt, dt, 1.0, level, false)
	input.read_input(clocks)
	movement.step(clocks)


## Builds the stepped `FrameLoop` over the rig's clocks (ADR-0004 Decision 1; story 014): a
## `ManualClockSource` writes the clocks after `f0_modes`, Input's `read_input` runs in `f2_input`
## and Movement's step in `w4_bodies`. `timer` times the steps when given (the advisory perf run).
func use_loop(timer: FrameTimer = null) -> FrameLoop:
	var logger: Log = Log.new(sink)
	_source = ManualClockSource.new(ClockWriter.new(clocks))
	loop = FrameLoop.new()
	loop.setup(Deferrer.new(1000, logger), _source, clocks, logger, false, timer)
	loop.add_step(&"f2_input", input.read_input)
	loop.add_step(&"w4_bodies", movement.step)
	return loop


## One frame of the stepped loop: `frame_time` s of the machine's time at `world_speed`, Running.
## The world step is Game flow's formula 2, `min(frame_time, max_world_step) x world_speed`; the
## interface step is `frame_time`.
func loop_frame(frame_time: float, world_speed: float = 1.0) -> void:
	var capped: float = minf(frame_time, _max_world_step)
	_source.set_next(capped * world_speed, capped, world_speed)
	loop.run_frames(1, frame_time)


## Faults logged so far.
func faults() -> int:
	return sink.fault_count()


## Ends the rig (ADR-0005 Decision 10).
func teardown() -> void:
	movement.teardown()
	if loop != null:
		loop.free()
		loop = null
	for body: RID in _part_bodies:
		PhysicsServer3D.free_rid(body)
	_part_bodies.clear()
