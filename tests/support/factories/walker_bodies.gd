## The walker tests' set-up (world queries stories 016 onward): the party's `BodyKnobs` at the
## movement GDD's starting values, the shipped collision knobs, and a `CylinderWalker` over a
## `FakeWorldQuery` and a real `MoverRegistry`. No file is read.
class_name WalkerBodies
extends RefCounted

## The party's figures (movement GDD Tuning Knobs; ADR-0010 Decision 3).
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
const STEP_HEIGHT: float = 0.4
const MAX_SLOPE_DEG: float = 40.0
const GROUND_PROBE_STEP: float = 0.1
const PIECES_MAX: int = 20
## The registry's grid side (`registry_grid`'s starting value).
const GRID: float = 4.0


## The party's body, unsealed so a test may change a figure.
static func party() -> BodyKnobs:
	var body: BodyKnobs = BodyKnobs.new()
	body.radius = RADIUS
	body.height = HEIGHT
	body.step_height = STEP_HEIGHT
	body.max_slope_deg = MAX_SLOPE_DEG
	body.ground_probe_step = GROUND_PROBE_STEP
	body.slide_speed = 4.0
	body.air_control = 0.3
	body.fall_accel = 22.0
	body.fall_speed_max = 30.0
	body.steer_in_air = true
	body.pieces_max = PIECES_MAX
	return body


## The shipped collision knobs, sealed.
static func collision() -> CollisionKnobs:
	return CollisionKnobs.from_row(CollisionData.knobs())


## A walker for the party over `world`, with a fresh registry and its block reporter.
static func walker(world: WorldQuery, body: BodyKnobs = null) -> CylinderWalker:
	var registry: MoverRegistry = MoverRegistry.new(ClockView.new(), GRID)
	return CylinderWalker.new(world, registry, registry.block_reporter(), collision(),
			party() if body == null else body)


## A state On ground with its feet at `feet`.
static func on_ground(feet: Vector3) -> WalkerState:
	var state: WalkerState = WalkerState.new()
	state.id = BearerId.party()
	state.feet = feet
	state.where = CylinderWalker.Where.ON_GROUND
	state.last_ground = feet
	state.highest_feet = feet.y
	return state
