## One `Movement` over a test place (party movement stories 005 onward): the starting knobs (the
## GDD's Tuning Knobs, built in memory), a `ClockView` written by hand a frame at a time, a
## `ScriptedInputActions`, a `FakePartyStats` answering `party_walk_speed`, a real `MoverRegistry`
## and a recording log. `frame(dt)` is one frame: the clocks, `read_input`, then Movement's step.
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

var _writer: ClockWriter


## A rig over `place`, the party standing at `feet` facing `yaw`, walking at `walk_speed`;
## `overrides` change the movement tuning's starting values.
func _init(place: FakeWorldQuery, feet: Vector3 = Vector3.ZERO, yaw: float = 0.0,
		walk_speed: float = WALK_SPEED_BASE, overrides: Dictionary = {},
		max_world_step: float = MAX_WORLD_STEP) -> void:
	world = place
	_writer = ClockWriter.new(clocks)
	var logger: Log = Log.new(sink)
	registry = MoverRegistry.new(clocks, WalkerBodies.GRID, logger)
	knobs = Fixtures.knobs(overrides)
	stats.set_stat(BearerId.party(), MovementSchema.WALK_SPEED, walk_speed)
	movement = Movement.new(clocks, input, stats, world, registry, registry.block_reporter(), knobs,
			ViewKnobs.from_row(VIEW_ROW), WalkerBodies.collision(), WalkerBodies.kinds(),
			max_world_step, WALK_SPEED_BASE, Deferrer.new(1000, logger), logger, barring)
	movement.start_at(feet, yaw)


## Stands creature `number`'s body in the registry: a cylinder at `feet`, `radius` wide and
## `height` tall, as Creature behaviour writes it (story 009).
func add_creature(number: int, feet: Vector3, radius: float, height: float) -> BearerId:
	var creature: BearerId = BearerId.for_creature(number)
	registry.set_body(creature, feet, radius, height)
	return creature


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


## Faults logged so far.
func faults() -> int:
	return sink.fault_count()


## Ends the rig (ADR-0005 Decision 10).
func teardown() -> void:
	movement.teardown()
