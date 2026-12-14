## The walker's probe scenes on a real space (world queries stories 025 to 028; producer decision
## 13): the geometry of ADR-0010's probes P1, P3, P4 and P12 (`prototypes/adr-probes/adr-0010/`,
## ported as shapes, not code) entered into a `ScratchSpace` as trimesh bodies with back faces on,
## and a `Runner` that walks the party's `CylinderWalker` over `PhysicsWorldQuery` there, one
## world step at a time, keeping a log of every step (feet to 0.000001 m, `where`, events) for the
## twice-run check, and the walker's own query count beside the engine's.
##
## Bodies are entered in a fixed order (ADR-0010 Constraints: determinism). Every run frees its
## space (`close`): bodies, then shapes, then the world (ADR-0010's third amendment).
##
## Shared by the walker's real-space suites (`tests/integration/world_query/`); placed here by
## the lead's ruling of 2026-12-14.
##
## Usage:
## [codeblock]
## var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.STAIRS, 0.0, Vector3.ZERO,
##         Vector3(7, 0, 0), 2.0, 1.0 / 60.0)
## assert_eq(run.undone, 0)
## [/codeblock]
class_name WalkerScenes
extends RefCounted

## The probe scenes. A scene's `figure` is named where it takes one.
enum Scene {
	## P1: floor, five 0.4 m stairs up from x 2, a 2 m top from x 5 to 9, four stairs down.
	STAIRS,
	## P1: floor, a ramp rising along +x from x 2 to 6 at `figure` degrees; at 40 a top beyond it.
	RAMP,
	## P1: a 2 m box top ending at x 0, then a 50 degree slope down to the floor.
	SLIDE_50,
	## P1: floor, a 0.5 m thick wall whose face is x 5, z -10 to 10.
	WALL,
	## P1: the wall at x 5 (z -10 to 2.5) and a wall whose face is z 2 (x -5 to 5.5).
	CORNER,
	## P1: floor, a 0.05 m thick wall from x 5.
	THIN_WALL,
	## P12: floor, a one-face wall at x 5 of coplanar 0.5 m quads (a seam every 0.5 m along z);
	## `figure` above 0 adds a second one-face wall at x = `figure` (behind a body at the wall).
	SEAMED_WALL,
	## P12's control: the same wall as one quad, no seam.
	UNSEAMED_WALL,
	## Amendment 3: the wall at x 5 under a roof whose underside lifts the body only `figure`.
	WALL_UNDER_ROOF,
	## Amendment 3: the wall at x 5, and a part box `CRATE` whose face z = `figure` (x 3 to 4.99,
	## z -3 to `figure`, 2.5 m high).
	WALL_BESIDE_PART,
	## P3: four floor chunks (separate trimesh bodies on layer 1) meeting at (20, 0, 0): x -5 to 20
	## and 20 to 45, each cut at z 0, z -10 to 10.
	CHUNK_SEAMS,
	## P4: a ledge `figure` m high (x -5 to 0) over a floor (x -5 to 40, z -3 to 3).
	LEDGE,
	## P4: two slabs with tops at height 0 (x -5 to 5, and 5 + `figure` to 20), closed boxes
	## `SLAB_DEPTH` thick (story 026 lead ruling 3: baked chunks are closed meshes), with a gap of
	## `figure` m between them, over a floor 3 m below.
	GAP,
}

## Story 025's step lengths (ADR-0010 Validation 2; ADR-0004's `max_world_step` range to 0.2 s).
const STEP_LENGTHS: Array[float] = [1.0 / 240.0, 1.0 / 120.0, 1.0 / 60.0, 1.0 / 30.0, 0.1, 0.2]
## The floors' quad side (the probes' `floor_faces` default).
const FLOOR_QUAD: float = 0.5
## P1's stairs: each 0.6 m deep and 0.4 m high; the top from x 5 to 9 at 2 m.
const STAIR_DEPTH: float = 0.6
const STAIR_RISE: float = 0.4
const STAIRS_FROM: float = 2.0
const STAIRS_TOP_FROM: float = 5.0
const STAIRS_TOP_TO: float = 9.0
const STAIRS_TOP: float = 2.0
## P1's ramps: from x 2 to 6.
const RAMP_FROM: float = 2.0
const RAMP_TO: float = 6.0
## P1's walls' face, x.
const WALL_X: float = 5.0
## P1's corner: the second wall's face, z.
const CORNER_Z: float = 2.0
## P1's slide: the top's height and the slope's angle.
const SLIDE_TOP: float = 2.0
const SLIDE_DEG: float = 50.0
## P12: the seams' spacing and the wall's z range.
const SEAM: float = 0.5
const SEAMED_FROM: float = -2.0
const SEAMED_QUADS: int = 64
## P3's chunks meet at x 20 and z 0.
const CHUNK_X: float = 20.0
## P4's gap's near edge, x; the floor under the gap, y.
const GAP_EDGE: float = 5.0
const GAP_FLOOR: float = -3.0
## P4's slabs' thickness below their tops (story 026 lead ruling 3).
const SLAB_DEPTH: float = 0.5
## The part of `WALL_BESIDE_PART`.
const CRATE: StringName = &"crate"


## One run's record: where it ended and what it saw, step by step.
class Run:
	extends RefCounted

	## The feet after the last step.
	var end: Vector3 = Vector3.ZERO
	## `where` after the last step.
	var where: CylinderWalker.Where = CylinderWalker.Where.ON_GROUND
	## One line a step: index, feet to 0.000001 m, `where`, the events in order.
	var log: PackedStringArray = PackedStringArray()
	## Pieces undone, summed over the steps (`pieces_undone_last_step`).
	var undone: int = 0
	## The feet at the start of each step that undid a piece.
	var undone_at: PackedVector3Array = PackedVector3Array()
	## Seam retries taken, summed over the steps (`seam_retries_last_step`).
	var retries: int = 0
	## The feet where each LEFT_GROUND's step ended.
	var left_ground_at: PackedVector3Array = PackedVector3Array()
	## Each LANDED's height and speed, and the feet after its step.
	var landed_heights: PackedFloat64Array = PackedFloat64Array()
	var landed_speeds: PackedFloat64Array = PackedFloat64Array()
	var landed_at: PackedVector3Array = PackedVector3Array()
	## True when any step ended Sliding.
	var slid: bool = false
	## Steps run.
	var steps: int = 0
	## The walker's `queries_last_step` (Decision 3's count) and the engine's own queries
	## (`PhysicsWorldQuery.engine_queries`) per step: the most and the sum.
	var walker_queries_max: int = 0
	var walker_queries_sum: int = 0
	var engine_queries_max: int = 0
	var engine_queries_sum: int = 0
	## Steps whose engine count was above the walker's, and the largest such difference.
	var engine_over_steps: int = 0
	var engine_over_max: int = 0
	## Steps whose engine count differed from the walker's either way (story 026b), and the first
	## such step's index (-1 when none).
	var engine_differs_steps: int = 0
	var engine_differs_first: int = -1

	## The log as one text (lines joined by newlines), for a byte-for-byte compare.
	func text() -> String:
		return "\n".join(log)

	## A one-line summary of the two query counts, for the record (story 024's open point).
	func queries_line() -> String:
		return "walker max %d sum %d | engine max %d sum %d | engine above walker in %d of %d steps, by at most %d" % [
				walker_queries_max, walker_queries_sum, engine_queries_max, engine_queries_sum,
				engine_over_steps, steps, engine_over_max]


## One scene's space, query, registry and the party's walker and state, for runs a step at a
## time. `close` frees the space; call it before the runner is let go.
class Runner:
	extends RefCounted

	## The party's walker over the real query.
	var walker: CylinderWalker
	## The party's state.
	var state: WalkerState
	## The real query over the scene's space.
	var query: PhysicsWorldQuery
	## The registry the query and walker share.
	var registry: MoverRegistry
	## What the steps saw.
	var run: Run = Run.new()

	var _space: ScratchSpace
	var _events: Array[WalkEvent] = []

	func _init(scene: Scene, figure: float, start: Vector3) -> void:
		_space = ScratchSpace.new()
		registry = MoverRegistry.new(ClockView.new(), WalkerBodies.GRID)
		WalkerScenes.build(scene, figure, _space, registry)
		query = PhysicsWorldQuery.new()
		query.setup(_space.world, registry, null, null, WalkerBodies.collision(), null)
		walker = WalkerBodies.walker(query, null, registry)
		state = WalkerBodies.on_ground(start)

	## One world step of `dt` at `velocity` (flat), logged.
	func step(velocity: Vector3, dt: float) -> void:
		var before: Vector3 = state.feet
		_events.clear()
		query.reset_query_counts()
		walker.step(state, velocity, dt, WorldQuery.MASK_BODY, _events)
		var engine: int = query.engine_queries()
		var counted: int = walker.queries_last_step
		run.walker_queries_max = maxi(run.walker_queries_max, counted)
		run.walker_queries_sum += counted
		run.engine_queries_max = maxi(run.engine_queries_max, engine)
		run.engine_queries_sum += engine
		if engine > counted:
			run.engine_over_steps += 1
			run.engine_over_max = maxi(run.engine_over_max, engine - counted)
		if engine != counted:
			run.engine_differs_steps += 1
			if run.engine_differs_first < 0:
				run.engine_differs_first = run.steps
		if walker.pieces_undone_last_step > 0:
			run.undone += walker.pieces_undone_last_step
			run.undone_at.append(before)
		run.retries += walker.seam_retries_last_step
		if state.where == CylinderWalker.Where.SLIDING:
			run.slid = true
		var line: String = "%d %.6f %.6f %.6f %d" % [run.steps, state.feet.x, state.feet.y,
				state.feet.z, state.where]
		for event: WalkEvent in _events:
			line += " %d" % event.kind
			match event.kind:
				WalkEvent.Kind.LEFT_GROUND:
					run.left_ground_at.append(state.feet)
				WalkEvent.Kind.LANDED:
					run.landed_heights.append(event.height)
					run.landed_speeds.append(event.speed)
					run.landed_at.append(state.feet)
					line += ":%.6f:%.6f" % [event.height, event.speed]
				WalkEvent.Kind.STEPPED_UP, WalkEvent.Kind.STEPPED_DOWN:
					line += ":%.6f" % event.rise
		run.log.append(line)
		run.steps += 1
		run.end = state.feet
		run.where = state.where

	## Frees the space (bodies, then shapes, then the world). The runner is spent after.
	func close() -> void:
		walker = null
		query = null
		_space.free_all()


## Walks the party in `scene` from `start` at `velocity` for `time` s in steps of `dt`
## (`roundi(time / dt)` steps), and frees the space. Answers the run's record.
static func run(scene: Scene, figure: float, start: Vector3, velocity: Vector3, time: float,
		dt: float) -> Run:
	var runner: Runner = Runner.new(scene, figure, start)
	for index: int in roundi(time / dt):
		runner.step(velocity, dt)
	runner.close()
	return runner.run


## The largest distance between any two of `ends`.
static func spread(ends: PackedVector3Array) -> float:
	var most: float = 0.0
	for first: Vector3 in ends:
		for second: Vector3 in ends:
			most = maxf(most, first.distance_to(second))
	return most


## Enters `scene`'s bodies into `space` (and its parts into `registry`), in a fixed order.
static func build(scene: Scene, figure: float, space: ScratchSpace, registry: MoverRegistry) -> void:
	match scene:
		Scene.STAIRS:
			_floor(space, -5.0, -3.0, 20.0, 3.0)
			for k: int in range(1, 6):
				_box(space, Vector3(STAIRS_FROM + STAIR_DEPTH * (k - 1), 0.0, -3.0),
						Vector3(STAIRS_FROM + STAIR_DEPTH * k, STAIR_RISE * k, 3.0))
			_box(space, Vector3(STAIRS_TOP_FROM, 0.0, -3.0), Vector3(STAIRS_TOP_TO, STAIRS_TOP, 3.0))
			for j: int in range(1, 5):
				_box(space, Vector3(STAIRS_TOP_TO + STAIR_DEPTH * (j - 1), 0.0, -3.0),
						Vector3(STAIRS_TOP_TO + STAIR_DEPTH * j, STAIRS_TOP - STAIR_RISE * j, 3.0))
		Scene.RAMP:
			_floor(space, -5.0, -3.0, 20.0, 3.0)
			space.add_trimesh(ramp_faces(RAMP_FROM, RAMP_TO, -3.0, 3.0, 0.0, figure),
					ScratchSpace.LAYER_CHUNK)
			if figure <= 40.0:
				_box(space, Vector3(RAMP_TO, 0.0, -3.0), Vector3(14.0, ramp_top(figure), 3.0))
		Scene.SLIDE_50:
			_floor(space, -5.0, -3.0, 20.0, 3.0)
			_box(space, Vector3(-4.0, 0.0, -3.0), Vector3(0.0, SLIDE_TOP, 3.0))
			var run_x: float = SLIDE_TOP / tan(deg_to_rad(SLIDE_DEG))
			var faces: PackedVector3Array = ramp_faces(0.0, run_x, -3.0, 3.0, 0.0, SLIDE_DEG)
			# Turned half round the vertical and moved by the run: it falls along +x from x 0.
			var turned: Transform3D = Transform3D(Basis(Vector3.UP, PI), Vector3(run_x, 0.0, 0.0))
			for index: int in faces.size():
				faces[index] = turned * faces[index]
			space.add_trimesh(faces, ScratchSpace.LAYER_CHUNK)
		Scene.WALL:
			_floor(space, -5.0, -10.0, 20.0, 10.0)
			_box(space, Vector3(WALL_X, 0.0, -10.0), Vector3(WALL_X + 0.5, 3.0, 10.0))
		Scene.CORNER:
			_floor(space, -5.0, -10.0, 20.0, 10.0)
			_box(space, Vector3(WALL_X, 0.0, -10.0), Vector3(WALL_X + 0.5, 3.0, 2.5))
			_box(space, Vector3(-5.0, 0.0, CORNER_Z), Vector3(WALL_X + 0.5, 3.0, 2.5))
		Scene.THIN_WALL:
			_floor(space, -5.0, -3.0, 30.0, 3.0)
			_box(space, Vector3(WALL_X, 0.0, -3.0), Vector3(WALL_X + 0.05, 3.0, 3.0))
		Scene.SEAMED_WALL, Scene.UNSEAMED_WALL:
			_floor(space, -5.0, -2.0, 8.0, 30.0)
			var wall: PackedVector3Array = PackedVector3Array()
			var quads: int = SEAMED_QUADS if scene == Scene.SEAMED_WALL else 1
			var side: float = SEAM * SEAMED_QUADS / float(quads)
			for index: int in quads:
				var z0: float = SEAMED_FROM + side * index
				ScratchSpace.quad(wall, Vector3(WALL_X, 0.0, z0), Vector3(WALL_X, 0.0, z0 + side),
						Vector3(WALL_X, 3.0, z0 + side), Vector3(WALL_X, 3.0, z0))
			space.add_trimesh(wall, ScratchSpace.LAYER_CHUNK)
			if figure > 0.0:
				var back: PackedVector3Array = PackedVector3Array()
				var z1: float = SEAMED_FROM + SEAM * SEAMED_QUADS
				ScratchSpace.quad(back, Vector3(figure, 0.0, SEAMED_FROM), Vector3(figure, 3.0, SEAMED_FROM),
						Vector3(figure, 3.0, z1), Vector3(figure, 0.0, z1))
				space.add_trimesh(back, ScratchSpace.LAYER_CHUNK)
		Scene.WALL_UNDER_ROOF:
			_floor(space, -5.0, -10.0, 20.0, 10.0)
			_box(space, Vector3(WALL_X, 0.0, -10.0), Vector3(WALL_X + 0.5, 3.0, 10.0))
			var knobs: CollisionKnobs = WalkerBodies.collision()
			var under: float = knobs.skin + WalkerBodies.HEIGHT + figure
			_box(space, Vector3(-5.0, under, -10.0), Vector3(WALL_X, under + 0.5, 10.0))
		Scene.WALL_BESIDE_PART:
			_floor(space, -5.0, -10.0, 20.0, 10.0)
			_box(space, Vector3(WALL_X, 0.0, -10.0), Vector3(WALL_X + 0.5, 3.0, 10.0))
			var crate: RID = space.add_trimesh(ScratchSpace.box_faces(Vector3(3.0, 0.0, -3.0),
					Vector3(WALL_X - 0.01, 2.5, figure)), ScratchSpace.LAYER_PART)
			registry.registrar().add_part(CRATE, crate, Transform3D.IDENTITY)
		Scene.CHUNK_SEAMS:
			_floor(space, -5.0, -10.0, CHUNK_X, 0.0)
			_floor(space, -5.0, 0.0, CHUNK_X, 10.0)
			_floor(space, CHUNK_X, -10.0, 45.0, 0.0)
			_floor(space, CHUNK_X, 0.0, 45.0, 10.0)
		Scene.LEDGE:
			_floor(space, -5.0, -3.0, 40.0, 3.0)
			_box(space, Vector3(-5.0, 0.0, -3.0), Vector3(0.0, figure, 3.0))
		Scene.GAP:
			_box(space, Vector3(-5.0, -SLAB_DEPTH, -3.0), Vector3(GAP_EDGE, 0.0, 3.0))
			_box(space, Vector3(GAP_EDGE + figure, -SLAB_DEPTH, -3.0), Vector3(20.0, 0.0, 3.0))
			_floor(space, -5.0, -3.0, 20.0, 3.0, GAP_FLOOR)


## A ramp rising along +x from (x0, y0) at `deg` degrees to x1, z0 to z1, as a closed wedge with no
## bottom (the probes' `ramp_faces`).
static func ramp_faces(x0: float, x1: float, z0: float, z1: float, y0: float,
		deg: float) -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	var top: float = y0 + (x1 - x0) * tan(deg_to_rad(deg))
	ScratchSpace.quad(faces, Vector3(x0, y0, z0), Vector3(x1, top, z0), Vector3(x1, top, z1),
			Vector3(x0, y0, z1))
	ScratchSpace.quad(faces, Vector3(x1, y0, z0), Vector3(x1, top, z0), Vector3(x1, top, z1),
			Vector3(x1, y0, z1))
	faces.append(Vector3(x0, y0, z0))
	faces.append(Vector3(x1, y0, z0))
	faces.append(Vector3(x1, top, z0))
	faces.append(Vector3(x0, y0, z1))
	faces.append(Vector3(x1, top, z1))
	faces.append(Vector3(x1, y0, z1))
	return faces


## The height of `RAMP`'s top at `deg` degrees.
static func ramp_top(deg: float) -> float:
	return (RAMP_TO - RAMP_FROM) * tan(deg_to_rad(deg))


static func _floor(space: ScratchSpace, x0: float, z0: float, x1: float, z1: float,
		y: float = 0.0) -> RID:
	return space.add_trimesh(ScratchSpace.floor_faces(x0, z0, x1, z1, y, FLOOR_QUAD),
			ScratchSpace.LAYER_CHUNK)


static func _box(space: ScratchSpace, lo: Vector3, hi: Vector3) -> RID:
	return space.add_trimesh(ScratchSpace.box_faces(lo, hi), ScratchSpace.LAYER_CHUNK)
