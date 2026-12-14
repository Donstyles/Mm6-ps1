## The walker's probe scenes on a real space (world queries stories 025 to 028; producer decision
## 13): the geometry of ADR-0010's probes P1, P2, P3, P4, P9 and P12 (`prototypes/adr-probes/adr-0010/`,
## ported as shapes, not code) entered into a `ScratchSpace` as trimesh bodies with back faces on,
## ground kinds by face through `StandInGroundKinds` (P9), parts entered at their home place with
## their boxes (P2), and a `Runner` that walks the party's `CylinderWalker` over
## `PhysicsWorldQuery` there, one world step at a time, keeping a log of every step (feet to
## 0.000001 m, `where`, events) for the twice-run check, and the walker's own query count beside
## the engine's. `PartsOwner` is story 027's scripted parts' owner.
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
	## P9 (story 028; ADR-0010 Decision 7, ADR-0001's bake): a `stone` shore at the surface's height
	## (y 0) from x -6 to 0, then a `wade` bed shelving down along +x at `BED_DEG` to x `BED_TO`;
	## `deep_water` surface faces on layer 1 from the edge line to `BED_TO`; a one-face edge wall on
	## layer 3 along the edge line x = `figure` / tan(`BED_DEG`) (the depth passes `figure`, the
	## wade depth), from the bed to `EDGE_WALL_ABOVE` above the surface. z -10 to 10.
	DEEP_WATER,
	## `DEEP_WATER` with a `wood` bridge deck `LOW_DECK` above the surface crossing the edge line
	## (x from the edge less `LOW_DECK_BEFORE` to the edge plus `DECK_PAST`, z within `DECK_HALF`,
	## `DECK_THICK` thick); the wall over the deck's z band is cut to its lowest face less 0.01 m.
	DEEP_WATER_LOW_DECK,
	## The same with the deck `HIGH_DECK` above the surface, from the edge less `HIGH_DECK_BEFORE`.
	DEEP_WATER_HIGH_DECK,
	## `DEEP_WATER` with a part `RAFT` (a closed box, its top `RAFT_TOP` above its origin, local box
	## `RAFT_BOX`) entered at the identity; its owner moves it (`Runner.mover`).
	DEEP_WATER_RAFT,
	## A `stone` ledge `LEDGE_ABOVE` above the surface (x -6 to 0, from the bed up) dropping straight
	## into deep water: `wade` bed `LEDGE_BED` below the surface from x 0, `deep_water` surface faces
	## from x 0, and the edge wall along the ledge's face (x 0) from the bed to `EDGE_WALL_ABOVE`.
	DEEP_WATER_LEDGE,
	## P2 (story 027): a part `LIFT` (top at y 0, `LIFT_BOX`) with nothing under it; `figure` above
	## 0 adds a roof box (chunk) over it whose underside is at y = `figure`.
	P2_LIFT,
	## P2: a part `PLATFORM` (top at y 0, `PLATFORM_BOX`, centred on the origin) over nothing.
	P2_PLATFORM,
	## P2: a floor (x -5 to 10, z -5 to 5) and a part `BLOCK` (`BLOCK_BOX`, its face x 0.5); `figure`
	## above 0 adds a wall box (chunk) whose face is x = `figure`.
	P2_BLOCK,
	## P2: a floor and two parts entered in reverse `part_id` order: `BLOCK_B` (face z `-BLOCKS_GAP`,
	## moving +z) then `BLOCK_A` (face x `-BLOCKS_GAP`, moving +x); `figure` above 0 adds wall boxes
	## (chunks) whose faces are x = `figure` and z = `figure` (a corner).
	P2_TWO_BLOCKS,
	## Validation 7: a floor and a sliding door part `DOOR` (`DOOR_BOX`, its face x 0); `figure` above
	## 0 adds a wall box (chunk) whose face is x = `figure`.
	P2_DOOR,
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
## P9's deep water (story 028): the surface's height; the bed's slope and far end, x; the edge
## wall's top above the surface (ADR-0010 Decision 7); how far under a deck's lowest face the wall
## is cut; the scene's half-width in z.
const SURFACE: float = 0.0
const BED_DEG: float = 10.0
const BED_TO: float = 12.0
const EDGE_WALL_ABOVE: float = 2.0
const DECK_CUT: float = 0.01
const WATER_HALF: float = 10.0
## The decks of `DEEP_WATER_LOW_DECK` and `DEEP_WATER_HIGH_DECK`: tops above the surface, where
## they start before the edge line, how far past it they reach, half-width in z and thickness.
const LOW_DECK: float = 0.5
const HIGH_DECK: float = 1.8
const LOW_DECK_BEFORE: float = 3.0
const HIGH_DECK_BEFORE: float = 0.5
const DECK_PAST: float = 5.0
const DECK_HALF: float = 1.5
const DECK_THICK: float = 0.05
## `DEEP_WATER_RAFT`'s part, its box in its own frame, and its top's height above its origin.
const RAFT: StringName = &"raft"
const RAFT_TOP: float = 0.1
const RAFT_BOX: AABB = AABB(Vector3(-1.0, -0.1, -1.0), Vector3(2.0, 0.2, 2.0))
## `DEEP_WATER_LEDGE`: the ledge's top above the surface, and the bed's depth below it.
const LEDGE_ABOVE: float = 3.0
const LEDGE_BED: float = 3.0
## P2's parts (story 027): ids, and boxes in their own frames, which are the world's at the
## identity (each part is entered at its home place with the identity transform).
const LIFT: StringName = &"lift"
const LIFT_BOX: AABB = AABB(Vector3(-1.5, -0.5, -1.5), Vector3(3.0, 0.5, 3.0))
const PLATFORM: StringName = &"platform"
const PLATFORM_BOX: AABB = AABB(Vector3(-3.0, -0.5, -3.0), Vector3(6.0, 0.5, 6.0))
const BLOCK: StringName = &"block"
const BLOCK_BOX: AABB = AABB(Vector3(-0.5, 0.0, -1.0), Vector3(1.0, 1.5, 2.0))
const BLOCK_A: StringName = &"block_a"
const BLOCK_B: StringName = &"block_b"
## `P2_TWO_BLOCKS`: each block's face this far from the origin, and its size.
const BLOCKS_GAP: float = 0.45
const BLOCKS_DEPTH: float = 1.0
const BLOCKS_HALF: float = 0.5
const BLOCKS_HIGH: float = 1.5
const DOOR: StringName = &"door"
const DOOR_BOX: AABB = AABB(Vector3(-0.1, 0.0, -1.0), Vector3(0.1, 2.2, 2.0))
## P2's walls and roofs: thickness and height.
const P2_WALL_THICK: float = 0.5
const P2_WALL_HIGH: float = 3.0

## Ground kinds the deep water scenes give their faces (`CollisionData.ground_kind_rows`).
const STONE: StringName = &"stone"
const WADE: StringName = &"wade"
const DEEP: StringName = &"deep_water"
const WOOD: StringName = &"wood"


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
	## The feet after each step, in order (story 028: no step ends past a wall).
	var path: PackedVector3Array = PackedVector3Array()
	## The index of each step that appended CANNOT_STAND (story 028).
	var cannot_stand_steps: PackedInt32Array = PackedInt32Array()
	## Each BLOCKED_PART's part, in order (stories 027 and 028).
	var blocked_parts: Array[StringName] = []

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
	## The scene's ground kinds by face (story 028); the query reads them.
	var kinds: StandInGroundKinds = StandInGroundKinds.new()
	## The registry's clocks; `next_frame` raises the frame index (a part's move counts as moved
	## only in the frame it was made).
	var clocks: ClockView = ClockView.new()
	## The one capability to move the scene's parts (the parts' owner's; stories 027 and 028).
	var mover: PartMover
	## What the steps saw.
	var run: Run = Run.new()

	var _space: ScratchSpace
	var _writer: ClockWriter
	var _events: Array[WalkEvent] = []

	## `body` null walks the party (`WalkerBodies.party()`, id the party's); else that body, with
	## `id` as its bearer (stories 027 and 028: a creature).
	func _init(scene: Scene, figure: float, start: Vector3, body: BodyKnobs = null,
			id: BearerId = null) -> void:
		_space = ScratchSpace.new()
		_writer = ClockWriter.new(clocks)
		registry = MoverRegistry.new(clocks, WalkerBodies.GRID)
		mover = registry.take_part_mover()
		WalkerScenes.build(scene, figure, _space, registry, kinds)
		query = PhysicsWorldQuery.new()
		query.setup(_space.world, registry, null, kinds, WalkerBodies.collision(), null)
		walker = WalkerBodies.walker(query, body, registry)
		state = WalkerBodies.on_ground(start)
		if id != null:
			state.id = id

	## Another walker over this runner's query and registry, for `body` (a creature's figures;
	## story 027's creatures share the party's space).
	func walker_for(body: BodyKnobs) -> CylinderWalker:
		return WalkerBodies.walker(query, body, registry)

	## Enters a static trimesh body of `faces` on `layer` bits into the scene's space and answers its
	## RID; freed by `close` with the rest (story 027's parts).
	func add_trimesh(faces: PackedVector3Array, layer: int) -> RID:
		return _space.add_trimesh(faces, layer)

	## Starts the next frame: the frame index rises by one (`dt` is the frame's world step).
	func next_frame(dt: float) -> void:
		_writer.write(dt, dt, dt, 1.0, ClockView.Level.RUNNING, true)

	## Appends `line` to the run's log (a test's own figures per frame, for the twice-run check).
	func note(line: String) -> void:
		run.log.append(line)

	## One world step of `dt` at `velocity` (flat) with `mask`, logged.
	func step(velocity: Vector3, dt: float, mask: int = WorldQuery.MASK_BODY) -> void:
		var before: Vector3 = state.feet
		_events.clear()
		query.reset_query_counts()
		walker.step(state, velocity, dt, mask, _events)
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
				WalkEvent.Kind.CANNOT_STAND:
					run.cannot_stand_steps.append(run.steps)
				WalkEvent.Kind.BLOCKED_PART:
					run.blocked_parts.append(event.part_id)
					line += ":%s" % event.part_id
		run.log.append(line)
		run.path.append(state.feet)
		run.steps += 1
		run.end = state.feet
		run.where = state.where

	## Frees the space (bodies, then shapes, then the world). The runner is spent after.
	func close() -> void:
		walker = null
		query = null
		mover = null
		kinds.release()
		_space.free_all()


## Story 027's scripted parts' owner (ADR-0010 Decision 6 steps 1 and 4; the story names
## `tests/support/fakes/scripted_parts_owner.gd`, kept here in the shared factory): it holds the
## `PartMover`, moves each scripted part each frame to its script's transform at the part's own
## time (only when that differs from where it stands, so a still part is not "moved"), and after
## the bodies' turn settles every part whose `take_blocked` answers true: put back to
## `frame_start_xform` and stopped for the rest of the run. Parts are taken in `part_id` order.
##
## [codeblock]
## var owner: WalkerScenes.PartsOwner = WalkerScenes.PartsOwner.new(runner.mover)
## owner.add(WalkerScenes.LIFT, func(t: float) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(0, 6.0 * t, 0)))
## owner.move(dt)    # w4_bodies step 1
## runner.step(Vector3.ZERO, dt)  # step 2, then creatures pushed (step 3)
## owner.settle()    # step 4
## [/codeblock]
class PartsOwner:
	extends RefCounted

	## Every part put back, in the order settled (a part once per block).
	var settled: Array[StringName] = []

	var _mover: PartMover
	var _ids: Array[StringName] = []
	var _scripts: Dictionary[StringName, Callable] = {}
	var _times: Dictionary[StringName, float] = {}
	var _now: Dictionary[StringName, Transform3D] = {}
	var _stopped: Dictionary[StringName, bool] = {}

	## Holds `mover`, the one capability to move the scene's parts.
	func _init(mover: PartMover) -> void:
		_mover = mover

	## Scripts the part `part_id` (entered at the identity): `script(t)` answers its transform at
	## its time `t` s; it is placed at `script(0)` now.
	func add(part_id: StringName, script: Callable) -> void:
		var at: int = _ids.size()
		while at > 0 and String(part_id) < String(_ids[at - 1]):
			at -= 1
		_ids.insert(at, part_id)
		_scripts[part_id] = script
		_times[part_id] = 0.0
		_stopped[part_id] = false
		_now[part_id] = script.call(0.0)
		_mover.move_part(part_id, _now[part_id])

	## Step 1: every part not stopped goes on by `dt` along its script.
	func move(dt: float) -> void:
		for part_id: StringName in _ids:
			if _stopped[part_id]:
				continue
			_times[part_id] += dt
			var to: Transform3D = _scripts[part_id].call(_times[part_id])
			if to != _now[part_id]:
				_mover.move_part(part_id, to)
				_now[part_id] = to

	## Step 4: each part reported blocked is put back to its frame-start transform and stopped.
	func settle() -> void:
		for part_id: StringName in _ids:
			if _mover.take_blocked(part_id):
				var back: Transform3D = _mover.frame_start_xform(part_id)
				_mover.move_part(part_id, back)
				_now[part_id] = back
				_stopped[part_id] = true
				settled.append(part_id)

	## Where the part `part_id` stands now.
	func xform(part_id: StringName) -> Transform3D:
		return _now[part_id]

	## True once the part `part_id` was put back and stopped.
	func is_stopped(part_id: StringName) -> bool:
		return _stopped[part_id]

	## The scripted parts, in `part_id` order.
	func ids() -> Array[StringName]:
		return _ids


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
static func build(scene: Scene, figure: float, space: ScratchSpace, registry: MoverRegistry,
		kinds: StandInGroundKinds = null) -> void:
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
		Scene.DEEP_WATER, Scene.DEEP_WATER_LOW_DECK, Scene.DEEP_WATER_HIGH_DECK, Scene.DEEP_WATER_RAFT:
			var edge: float = edge_x(figure)
			var shore: PackedVector3Array = ScratchSpace.floor_faces(-6.0, -WATER_HALF, 0.0,
					WATER_HALF, SURFACE, FLOOR_QUAD)
			_kinded(space, kinds, shore, ScratchSpace.LAYER_CHUNK, STONE)
			_kinded(space, kinds, shelf_faces(0.0, BED_TO, -WATER_HALF, WATER_HALF, BED_DEG),
					ScratchSpace.LAYER_CHUNK, WADE)
			_kinded(space, kinds, _strip(edge, BED_TO, SURFACE), ScratchSpace.LAYER_CHUNK, DEEP)
			var deck: float = -1.0
			var deck_from: float = 0.0
			if scene == Scene.DEEP_WATER_LOW_DECK:
				deck = LOW_DECK
				deck_from = edge - LOW_DECK_BEFORE
			elif scene == Scene.DEEP_WATER_HIGH_DECK:
				deck = HIGH_DECK
				deck_from = edge - HIGH_DECK_BEFORE
			var top: float = SURFACE + EDGE_WALL_ABOVE
			var wall: PackedVector3Array = PackedVector3Array()
			if deck < 0.0:
				_wall_band(wall, edge, -WATER_HALF, WATER_HALF, -figure, top)
			else:
				# ADR-0010 Decision 7: over the deck's stretch the wall's top is the lower of 2 m above
				# the surface and the deck's lowest face less 0.01 m.
				var cut: float = minf(top, SURFACE + deck - DECK_THICK - DECK_CUT)
				_wall_band(wall, edge, -WATER_HALF, -DECK_HALF, -figure, top)
				_wall_band(wall, edge, -DECK_HALF, DECK_HALF, -figure, cut)
				_wall_band(wall, edge, DECK_HALF, WATER_HALF, -figure, top)
				_kinded(space, kinds, ScratchSpace.box_faces(
						Vector3(deck_from, SURFACE + deck - DECK_THICK, -DECK_HALF),
						Vector3(edge + DECK_PAST, SURFACE + deck, DECK_HALF)),
						ScratchSpace.LAYER_CHUNK, WOOD)
			space.add_trimesh(wall, ScratchSpace.LAYER_WALL)
			if scene == Scene.DEEP_WATER_RAFT:
				var raft: RID = space.add_trimesh(ScratchSpace.box_faces(RAFT_BOX.position,
						RAFT_BOX.end), ScratchSpace.LAYER_PART)
				registry.registrar().add_part(RAFT, raft, Transform3D.IDENTITY, RAFT_BOX)
		Scene.P2_LIFT:
			_part(space, registry, LIFT, LIFT_BOX)
			if figure > 0.0:
				_box(space, Vector3(-3.0, figure, -3.0), Vector3(3.0, figure + P2_WALL_THICK, 3.0))
		Scene.P2_PLATFORM:
			_part(space, registry, PLATFORM, PLATFORM_BOX)
		Scene.P2_BLOCK, Scene.P2_DOOR:
			_floor(space, -5.0, -5.0, 10.0, 5.0)
			_part(space, registry, BLOCK if scene == Scene.P2_BLOCK else DOOR,
					BLOCK_BOX if scene == Scene.P2_BLOCK else DOOR_BOX)
			if figure > 0.0:
				_box(space, Vector3(figure, 0.0, -3.0), Vector3(figure + P2_WALL_THICK, P2_WALL_HIGH, 3.0))
		Scene.P2_TWO_BLOCKS:
			_floor(space, -5.0, -5.0, 10.0, 5.0)
			_part(space, registry, BLOCK_B, AABB(Vector3(-BLOCKS_HALF, 0.0, -BLOCKS_GAP - BLOCKS_DEPTH),
					Vector3(2.0 * BLOCKS_HALF, BLOCKS_HIGH, BLOCKS_DEPTH)))
			_part(space, registry, BLOCK_A, AABB(Vector3(-BLOCKS_GAP - BLOCKS_DEPTH, 0.0, -BLOCKS_HALF),
					Vector3(BLOCKS_DEPTH, BLOCKS_HIGH, 2.0 * BLOCKS_HALF)))
			if figure > 0.0:
				_box(space, Vector3(figure, 0.0, -3.0), Vector3(figure + P2_WALL_THICK, P2_WALL_HIGH, 3.0))
				_box(space, Vector3(-3.0, 0.0, figure), Vector3(3.0, P2_WALL_HIGH, figure + P2_WALL_THICK))
		Scene.DEEP_WATER_LEDGE:
			_kinded(space, kinds, ScratchSpace.box_faces(Vector3(-6.0, SURFACE - LEDGE_BED, -WATER_HALF),
					Vector3(0.0, SURFACE + LEDGE_ABOVE, WATER_HALF)), ScratchSpace.LAYER_CHUNK, STONE)
			_kinded(space, kinds, ScratchSpace.floor_faces(0.0, -WATER_HALF, BED_TO, WATER_HALF,
					SURFACE - LEDGE_BED, FLOOR_QUAD), ScratchSpace.LAYER_CHUNK, WADE)
			_kinded(space, kinds, _strip(0.0, BED_TO, SURFACE), ScratchSpace.LAYER_CHUNK, DEEP)
			var ledge_wall: PackedVector3Array = PackedVector3Array()
			_wall_band(ledge_wall, 0.0, -WATER_HALF, WATER_HALF, -LEDGE_BED, SURFACE + EDGE_WALL_ABOVE)
			space.add_trimesh(ledge_wall, ScratchSpace.LAYER_WALL)


## The edge line of `DEEP_WATER` at wade depth `wade_depth`: where the shelving bed's depth below
## the surface passes it, x.
static func edge_x(wade_depth: float) -> float:
	return wade_depth / tan(deg_to_rad(BED_DEG))


## The bed's height under `x` in the `DEEP_WATER` scenes.
static func bed_y(x: float) -> float:
	return SURFACE - maxf(x, 0.0) * tan(deg_to_rad(BED_DEG))


## A bed shelving down along +x from (x0, `SURFACE`) at `deg` degrees to x1, z0 to z1, in quads of
## `FLOOR_QUAD` (a baked chunk's faces), front faces up.
static func shelf_faces(x0: float, x1: float, z0: float, z1: float, deg: float) -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	var fall: float = tan(deg_to_rad(deg))
	var nx: int = roundi((x1 - x0) / FLOOR_QUAD)
	var nz: int = roundi((z1 - z0) / FLOOR_QUAD)
	for i: int in nx:
		var xa: float = x0 + FLOOR_QUAD * i
		var xb: float = xa + FLOOR_QUAD
		var ya: float = SURFACE - (xa - x0) * fall
		var yb: float = SURFACE - (xb - x0) * fall
		for k: int in nz:
			var za: float = z0 + FLOOR_QUAD * k
			var zb: float = za + FLOOR_QUAD
			ScratchSpace.quad(faces, Vector3(xa, ya, za), Vector3(xb, yb, za), Vector3(xb, yb, zb),
					Vector3(xa, ya, zb))
	return faces


# Enters a part `part_id`: a closed box of `box` on the parts' layer, entered at the identity with
# `box` as its local box.
static func _part(space: ScratchSpace, registry: MoverRegistry, part_id: StringName, box: AABB) -> void:
	var body: RID = space.add_trimesh(ScratchSpace.box_faces(box.position, box.end), ScratchSpace.LAYER_PART)
	registry.registrar().add_part(part_id, body, Transform3D.IDENTITY, box)


# Enters `faces` on `layer` and, when `kinds` is given, every face as ground kind `kind`.
static func _kinded(space: ScratchSpace, kinds: StandInGroundKinds, faces: PackedVector3Array,
		layer: int, kind: StringName) -> RID:
	var body: RID = space.add_trimesh(faces, layer)
	if kinds != null:
		var chunk: CellChunk = CellChunk.new()
		chunk.ground_kinds = [kind] as Array[StringName]
		chunk.ground_face_ends = PackedInt32Array([faces.size() / 3])
		kinds.add_chunk(body, chunk)
	return body


# A level strip at `y` from x0 to x1 across the deep water scenes' z range, a quad every
# `FLOOR_QUAD` in z (the surface's faces start on the edge line, not on the grid).
static func _strip(x0: float, x1: float, y: float) -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	var nz: int = roundi(2.0 * WATER_HALF / FLOOR_QUAD)
	for k: int in nz:
		var za: float = -WATER_HALF + FLOOR_QUAD * k
		var zb: float = za + FLOOR_QUAD
		ScratchSpace.quad(faces, Vector3(x0, y, za), Vector3(x1, y, za), Vector3(x1, y, zb),
				Vector3(x0, y, zb))
	return faces


# An upright one-face wall band at x from z0 to z1, y0 to y1 (back faces collide).
static func _wall_band(faces: PackedVector3Array, x: float, z0: float, z1: float, y0: float,
		y1: float) -> void:
	ScratchSpace.quad(faces, Vector3(x, y0, z0), Vector3(x, y1, z0), Vector3(x, y1, z1),
			Vector3(x, y0, z1))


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
