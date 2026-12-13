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


## A creature's body with the party's size and fall figures: `pieces_max` 0 (capped by
## `probe_rays_max` ground rays a step; world queries story 021) and no steering in the air.
static func creature() -> BodyKnobs:
	var body: BodyKnobs = party()
	body.pieces_max = 0
	body.steer_in_air = false
	return body


## The shipped collision knobs, sealed.
static func collision() -> CollisionKnobs:
	return CollisionKnobs.from_row(CollisionData.knobs())


## The starting ground kinds as sealed-shape records (`CollisionData.ground_kind_rows`):
## `deep_water` is the one `cannot_stand` kind.
static func kinds() -> Array:
	var records: Array = []
	for row: Dictionary in CollisionData.ground_kind_rows():
		var kind: GroundKind = GroundKind.new()
		kind.id = StringName(row["id"])
		kind.wade = row["wade"]
		kind.cannot_stand = row["cannot_stand"]
		records.append(kind)
	return records


## A walker for the party over `world`, with `registry` (null: a fresh one) and its block
## reporter.
static func walker(world: WorldQuery, body: BodyKnobs = null,
		registry: MoverRegistry = null) -> CylinderWalker:
	var held: MoverRegistry = MoverRegistry.new(ClockView.new(), GRID) if registry == null else registry
	return CylinderWalker.new(world, held, held.block_reporter(), collision(),
			party() if body == null else body, kinds())


## A state On ground with its feet at `feet`.
static func on_ground(feet: Vector3) -> WalkerState:
	var state: WalkerState = WalkerState.new()
	state.id = BearerId.party()
	state.feet = feet
	state.where = CylinderWalker.Where.ON_GROUND
	state.last_ground = feet
	state.highest_feet = feet.y
	return state
