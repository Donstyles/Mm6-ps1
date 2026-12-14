## World queries story 012: a cell that is not queryable is a wall to every body and a blocking
## hit to every ray, and touching it logs one fault (ADR-0010 Decision 2 "Not loaded",
## Validation 1; ADR-0008 Decision 5 and `CellStates` in Key Interfaces).
##
## Two 64 m cells side by side on x, filled by hand: cell A, x and z in [0, 64), `QUERYABLE`; cell
## B, x in [64, 128), `LOADING`. Everything else is outside every cell (`NOT_LOADED`). Each has its
## own floor chunk at height 0 on layer 1, and A has a wall chunk across the row at `WALL_Z`
## (something nearer than the border). `CellStates` is not built yet (World structure's), so
## `StandInCellStates` stands in for it. Every RID is freed in `after_each`.
extends "res://tests/support/test_case.gd"

## ADR-0001 Decision 6: 64 m cells to start.
const CELL: float = 64.0
## The border between A and B, on x.
const BORDER_X: float = 64.0
## Rays fly this high over the floors.
const EYE_Y: float = 1.0
## Most rows run along this z, in the middle of both cells.
const ROW_Z: float = 32.0
## A's wall: a box across x from `WALL_X0` to `WALL_X1`, z within `WALL_HALF_Z` of `WALL_Z`.
const WALL_Z: float = 48.0
const WALL_HALF_Z: float = 4.0
const WALL_X0: float = 62.0
const WALL_X1: float = 62.5
## The party's cylinder (Movement rule 1), lifted clear of the floor as the walker sweeps.
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
const LIFT: float = 0.5
## A radius exact in binary, for a square whose side lies exactly on the border.
const TOUCH_RADIUS: float = 0.5
## Two raised slabs at `SLAB_Y` either side of the border with a 0.5 m gap at `GAP_X0` to
## `BORDER_X` (the near one in A, the far one in B), z within 2 m of `GAP_Z`.
const SLAB_Y: float = 2.0
const GAP_X0: float = 63.5
const GAP_Z: float = 16.0
## Ground rays run from `TOP` down to `BOTTOM`.
const TOP: float = 1.0
const BOTTOM: float = -1.0
## Points and fractions are compared to within a millimetre.
const TOLERANCE: float = 0.001
## A cast's safe fraction stops short of a face by under 2 mm (story 010's probe).
const SHORT_MAX: float = 0.002

var _space: ScratchSpace
var _sink: RecordingLogSink
var _cells: StandInCellStates
var _query: PhysicsWorldQuery
var _ray: RayHit
var _sweep: SweepHit
var _ground: GroundHit
var _parts: Array[StringName] = []


func before_each() -> void:
	_space = ScratchSpace.new()
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	var registry: MoverRegistry = MoverRegistry.new(ClockView.new(), 4.0, logger)
	_space.add_trimesh(ScratchSpace.floor_faces(0.0, 0.0, CELL, CELL, 0.0, 8.0),
			ScratchSpace.LAYER_CHUNK)
	_space.add_trimesh(ScratchSpace.floor_faces(CELL, 0.0, CELL * 2.0, CELL, 0.0, 8.0),
			ScratchSpace.LAYER_CHUNK)
	_space.add_trimesh(ScratchSpace.box_faces(Vector3(WALL_X0, 0.0, WALL_Z - WALL_HALF_Z),
			Vector3(WALL_X1, 3.0, WALL_Z + WALL_HALF_Z)), ScratchSpace.LAYER_CHUNK)
	_space.add_trimesh(ScratchSpace.floor_faces(GAP_X0 - 1.5, GAP_Z - 2.0, GAP_X0, GAP_Z + 2.0,
			SLAB_Y, 0.5), ScratchSpace.LAYER_CHUNK)
	_space.add_trimesh(ScratchSpace.floor_faces(BORDER_X, GAP_Z - 2.0, BORDER_X + 2.0,
			GAP_Z + 2.0, SLAB_Y, 0.5), ScratchSpace.LAYER_CHUNK)
	_cells = StandInCellStates.new(CELL, 1)
	_cells.set_state("0_0", Rect2(0.0, 0.0, CELL, CELL), WorldQuery.CellState.QUERYABLE)
	_cells.set_state("1_0", Rect2(CELL, 0.0, CELL, CELL), WorldQuery.CellState.LOADING)
	_query = PhysicsWorldQuery.new()
	_query.setup(_space.world, registry, _cells, null,
			CollisionKnobs.from_row(CollisionData.knobs()), logger)
	_ray = RayHit.new()
	_sweep = SweepHit.new()
	_ground = GroundHit.new()


func after_each() -> void:
	_query = null
	_space.free_all()


# Asks `ray` from a zeroed counter.
func _cast(from: Vector3, to: Vector3) -> bool:
	_query.reset_query_counts()
	return _query.ray(from, to, WorldQuery.MASK_WORLD, _ray)


# Sweeps the lifted party cylinder from `feet` by `motion` from a zeroed counter.
func _swept(feet: Vector3, motion: Vector3) -> bool:
	_query.reset_query_counts()
	return _query.sweep(feet, motion, RADIUS, HEIGHT, WorldQuery.MASK_BODY, &"", _sweep)


# Asks `ground_at` at (x, z) from a zeroed counter.
func _ground_at(x: float, z: float, gap_radius: float = 0.0) -> bool:
	_query.reset_query_counts()
	return _query.ground_at(Vector3(x, 0.3, z), TOP, BOTTOM, gap_radius, Vector3.RIGHT, _ground)


# --- AC 1: a ray across the border -------------------------------------------------------------

func test_ray_across_the_border_with_nothing_nearer_answers_not_loaded_at_the_border() -> void:
	var hit: bool = _cast(Vector3(32.0, EYE_Y, ROW_Z), Vector3(96.0, EYE_Y, ROW_Z))

	assert_true(hit, "a blocking hit")
	assert_eq(_ray.kind, WorldQuery.HitKind.NOT_LOADED, "kind NOT_LOADED")
	assert_almost_eq(_ray.point.x, BORDER_X, TOLERANCE, "at the border")
	assert_almost_eq(_ray.point.y, EYE_Y, TOLERANCE, "on the line")
	assert_almost_eq(_ray.fraction, 0.5, TOLERANCE, "half way along")
	assert_eq(_ray.normal, Vector3(-1.0, 0.0, 0.0), "the border faces back along the ray")
	assert_eq(_ray.part_id, &"", "no part")
	assert_eq(_ray.body, RID(), "no engine body")
	assert_eq(_ray.face_index, -1, "no face")
	assert_le(_query.ray_queries, 1, "one engine ray on the queryable part")


func test_ray_whose_line_meets_the_loading_floor_past_the_border_answers_the_border() -> void:
	# The full line would hit B's floor at x 96; the border at x 64 is nearer.
	var hit: bool = _cast(Vector3(32.0, EYE_Y, ROW_Z), Vector3(160.0, -EYE_Y, ROW_Z))

	assert_true(hit, "a blocking hit")
	assert_eq(_ray.kind, WorldQuery.HitKind.NOT_LOADED, "the border, not the floor beyond it")
	assert_almost_eq(_ray.point.x, BORDER_X, TOLERANCE, "at the border")
	assert_almost_eq(_ray.fraction, 0.25, TOLERANCE, "a quarter of the way along")


func test_ray_meeting_the_floor_before_the_border_answers_the_floor() -> void:
	var hit: bool = _cast(Vector3(32.0, EYE_Y, ROW_Z), Vector3(96.0, -3.0, ROW_Z))

	assert_true(hit, "a hit")
	assert_eq(_ray.kind, WorldQuery.HitKind.STATIC, "the floor, nearer than the border")
	assert_almost_eq(_ray.point.x, 48.0, TOLERANCE, "where the line meets the floor")
	assert_eq(_sink.fault_count(), 0, "the border was not touched: no fault")


func test_ray_meeting_a_wall_before_the_border_answers_the_wall() -> void:
	var hit: bool = _cast(Vector3(58.0, EYE_Y, WALL_Z), Vector3(70.0, EYE_Y, WALL_Z))

	assert_true(hit, "a hit")
	assert_eq(_ray.kind, WorldQuery.HitKind.STATIC, "the wall")
	assert_almost_eq(_ray.point.x, WALL_X0, TOLERANCE, "at the wall's face")
	assert_eq(_sink.fault_count(), 0, "no fault")


func test_ray_into_the_outside_on_z_answers_not_loaded_facing_back_along_z() -> void:
	var hit: bool = _cast(Vector3(16.0, EYE_Y, 8.0), Vector3(16.0, EYE_Y, -8.0))

	assert_true(hit, "a blocking hit")
	assert_eq(_ray.kind, WorldQuery.HitKind.NOT_LOADED, "outside every cell is NOT_LOADED")
	assert_almost_eq(_ray.point.z, 0.0, TOLERANCE, "at the place's edge")
	assert_almost_eq(_ray.fraction, 0.5, TOLERANCE, "half way along")
	assert_eq(_ray.normal, Vector3(0.0, 0.0, 1.0), "facing back along the ray")


func test_ray_starting_in_the_loading_cell_is_blocked_at_its_start_with_no_engine_query() -> void:
	var from: Vector3 = Vector3(96.0, EYE_Y, ROW_Z)
	var hit: bool = _cast(from, Vector3(32.0, EYE_Y, ROW_Z))

	assert_true(hit, "a blocking hit")
	assert_eq(_ray.kind, WorldQuery.HitKind.NOT_LOADED, "kind NOT_LOADED")
	assert_eq(_ray.fraction, 0.0, "at its start")
	assert_eq(_ray.point, from, "the start point")
	assert_true(_ray.started_inside, "kept at its start")
	assert_eq(_query.engine_queries(), 0, "no engine query")


func test_ray_from_the_border_into_the_queryable_cell_is_clear() -> void:
	var hit: bool = _cast(Vector3(BORDER_X, EYE_Y, ROW_Z), Vector3(32.0, EYE_Y, ROW_Z))

	assert_false(hit, "the line lies wholly in A")
	assert_eq(_sink.fault_count(), 0, "no fault")
	assert_eq(_query.ray_queries, 1, "one engine ray")


func test_ray_inside_one_queryable_cell_asks_one_cell_state_and_one_engine_ray() -> void:
	var reads: int = _cells.state_reads
	var hit: bool = _cast(Vector3(8.0, EYE_Y, 8.0), Vector3(56.0, EYE_Y, 56.0))

	assert_false(hit, "clear")
	assert_eq(_cells.state_reads - reads, 1, "one cell walked")
	assert_eq(_query.ray_queries, 1, "one engine ray")


# --- AC 1: a sweep across the border -----------------------------------------------------------

func test_sweep_across_the_border_with_nothing_nearer_answers_not_loaded_at_the_border() -> void:
	var feet: Vector3 = Vector3(60.0, LIFT, ROW_Z)
	var hit: bool = _swept(feet, Vector3(8.0, 0.0, 0.0))

	assert_true(hit, "a wall")
	assert_eq(_sweep.kind, WorldQuery.HitKind.NOT_LOADED, "kind NOT_LOADED")
	assert_almost_eq(_sweep.fraction, 0.45, TOLERANCE, "the cylinder's box reaches the border")
	assert_almost_eq(_sweep.point.x, BORDER_X, TOLERANCE, "the contact on the border")
	assert_almost_eq(_sweep.point.y, LIFT, TOLERANCE, "at the feet's height")
	assert_eq(_sweep.normal, Vector3(-1.0, 0.0, 0.0), "facing back along the sweep")
	assert_eq(_sweep.part_id, &"", "no part")
	assert_eq(_query.cast_queries, 1, "one cast on the queryable part")
	assert_eq(_query.rest_queries, 0, "no rest info: the cast met nothing")


func test_sweep_meeting_a_wall_before_the_border_answers_the_wall() -> void:
	var feet: Vector3 = Vector3(58.0, LIFT, WALL_Z)
	var motion: Vector3 = Vector3(8.0, 0.0, 0.0)
	var hit: bool = _swept(feet, motion)
	var lead: float = feet.x + motion.x * _sweep.fraction + RADIUS

	assert_true(hit, "a hit")
	assert_eq(_sweep.kind, WorldQuery.HitKind.STATIC, "the wall")
	assert_true(lead < WALL_X0, "short of the wall (lead %f)" % lead)
	assert_ge(lead, WALL_X0 - SHORT_MAX, "and not far short")
	assert_eq(_sink.fault_count(), 0, "no fault")


func test_sweep_starting_with_its_box_over_the_border_is_a_wall_at_once() -> void:
	var hit: bool = _swept(Vector3(63.8, LIFT, ROW_Z), Vector3(-2.0, 0.0, 0.0))

	assert_true(hit, "a wall")
	assert_eq(_sweep.kind, WorldQuery.HitKind.NOT_LOADED, "kind NOT_LOADED")
	assert_eq(_sweep.fraction, 0.0, "no motion")
	assert_eq(_query.engine_queries(), 0, "no engine query")


func test_sweep_along_the_border_inside_the_queryable_cell_is_clear() -> void:
	# A radius and feet exact in binary, so the square's side lies exactly on the border.
	_query.reset_query_counts()
	var hit: bool = _query.sweep(Vector3(BORDER_X - TOUCH_RADIUS, LIFT, 20.0),
			Vector3(0.0, 0.0, 8.0), TOUCH_RADIUS, HEIGHT, WorldQuery.MASK_BODY, &"", _sweep)

	assert_false(hit, "a square touching the border is not over it")
	assert_eq(_sink.fault_count(), 0, "no fault")


func test_sweep_up_inside_the_queryable_cell_is_clear() -> void:
	var hit: bool = _swept(Vector3(32.0, LIFT, ROW_Z), Vector3(0.0, 0.3, 0.0))

	assert_false(hit, "the up cast stays in A")
	assert_eq(_query.cast_queries, 1, "one cast")


# --- AC 1: ground_at over the loading cell -----------------------------------------------------

func test_ground_at_over_the_loading_cell_is_not_found_and_not_loaded() -> void:
	var found: bool = _ground_at(96.0, ROW_Z)

	assert_false(found, "not found")
	assert_false(_ground.found, "the record says not found")
	assert_eq(_ground.kind, WorldQuery.HitKind.NOT_LOADED, "a wall, never a fall")
	assert_eq(_query.engine_queries(), 0, "no engine query over a closed cell")


func test_ground_at_over_the_loading_cell_with_the_gap_rule_asks_nothing() -> void:
	var found: bool = _ground_at(96.0, ROW_Z, RADIUS)

	assert_false(found, "not found")
	assert_eq(_ground.kind, WorldQuery.HitKind.NOT_LOADED, "a wall")
	assert_eq(_query.engine_queries(), 0, "no gap rays either")


func test_ground_at_over_the_queryable_cell_finds_its_floor() -> void:
	var found: bool = _ground_at(32.0, ROW_Z)

	assert_true(found, "A's floor")
	assert_eq(_ground.kind, WorldQuery.HitKind.STATIC, "a chunk")
	assert_almost_eq(_ground.height, 0.0, TOLERANCE, "at height 0")
	assert_eq(_query.ray_queries, 1, "one engine ray")


func test_ground_at_gap_ray_into_the_loading_cell_is_not_cast_and_its_pair_is_no_ground() -> void:
	# The middle line falls in the 0.5 m gap between the slabs; the along pair's ahead ray would
	# land on B's slab and its behind ray on A's, so with B open the pair would be ground.
	_query.reset_query_counts()
	var found: bool = _query.ground_at(Vector3(GAP_X0 + 0.25, SLAB_Y + 0.5, GAP_Z), SLAB_Y + 1.0,
			SLAB_Y - 0.5, RADIUS, Vector3.RIGHT, _ground)

	assert_false(found, "no ground: half the along pair is over a closed cell")
	assert_eq(_ground.kind, WorldQuery.HitKind.STATIC, "the middle line is in A: a miss there")
	assert_eq(_query.ray_queries, 2, "the middle ray and the across pair's first; none into B")


func test_ground_at_gap_rays_over_the_slabs_once_b_is_queryable_find_ground_by_gap() -> void:
	_cells.set_state("1_0", Rect2(CELL, 0.0, CELL, CELL), WorldQuery.CellState.QUERYABLE)
	var found: bool = _query.ground_at(Vector3(GAP_X0 + 0.25, SLAB_Y + 0.5, GAP_Z), SLAB_Y + 1.0,
			SLAB_Y - 0.5, RADIUS, Vector3.RIGHT, _ground)

	assert_true(found, "the same gap with B open is ground (the fixture is sound)")
	assert_true(_ground.by_gap, "by the gap rule")


# --- AC 1: cell_state --------------------------------------------------------------------------

func test_cell_state_answers_each_cells_state_with_no_engine_query() -> void:
	_query.reset_query_counts()

	assert_eq(_query.cell_state(Vector3(32.0, 0.0, ROW_Z)), WorldQuery.CellState.QUERYABLE, "A")
	assert_eq(_query.cell_state(Vector3(96.0, 0.0, ROW_Z)), WorldQuery.CellState.LOADING, "B")
	assert_eq(_query.cell_state(Vector3(BORDER_X, 0.0, ROW_Z)), WorldQuery.CellState.LOADING,
			"the border is B's (squares are half-open)")
	assert_eq(_query.cell_state(Vector3(200.0, 0.0, ROW_Z)), WorldQuery.CellState.NOT_LOADED,
			"outside every cell")
	assert_eq(_query.engine_queries(), 0, "no engine query")


func test_cell_state_follows_the_cell_states_as_they_change() -> void:
	_cells.set_state("1_0", Rect2(CELL, 0.0, CELL, CELL), WorldQuery.CellState.QUERYABLE)

	assert_eq(_query.cell_state(Vector3(96.0, 0.0, ROW_Z)), WorldQuery.CellState.QUERYABLE, "B")
	assert_false(_cast(Vector3(32.0, EYE_Y, ROW_Z), Vector3(96.0, EYE_Y, ROW_Z)),
			"once B is queryable the ray is clear")


# --- AC 1: one fault for the first touch of a cell ---------------------------------------------

func test_touching_the_loading_cell_logs_one_fault_for_the_first_touch_not_one_per_call() -> void:
	_cast(Vector3(32.0, EYE_Y, ROW_Z), Vector3(96.0, EYE_Y, ROW_Z))
	_swept(Vector3(60.0, LIFT, ROW_Z), Vector3(8.0, 0.0, 0.0))
	_ground_at(96.0, ROW_Z)
	_cast(Vector3(32.0, EYE_Y, 8.0), Vector3(96.0, EYE_Y, 8.0))
	_query.overlap(Vector3(63.8, LIFT, ROW_Z), RADIUS, HEIGHT, WorldQuery.MASK_BODY, _parts)

	assert_eq(_sink.fault_count(), 1, "one fault for cell B")


func test_touching_a_second_closed_cell_logs_its_own_fault() -> void:
	_cast(Vector3(32.0, EYE_Y, ROW_Z), Vector3(96.0, EYE_Y, ROW_Z))
	_cast(Vector3(16.0, EYE_Y, 8.0), Vector3(16.0, EYE_Y, -8.0))
	_cast(Vector3(16.0, EYE_Y, 8.0), Vector3(16.0, EYE_Y, -8.0))

	assert_eq(_sink.fault_count(), 2, "one for B, one for the cell outside on z")


func test_after_forget_faults_the_next_touch_logs_again() -> void:
	_cast(Vector3(32.0, EYE_Y, ROW_Z), Vector3(96.0, EYE_Y, ROW_Z))
	_query.forget_faults()
	_cast(Vector3(32.0, EYE_Y, ROW_Z), Vector3(96.0, EYE_Y, ROW_Z))

	assert_eq(_sink.fault_count(), 2, "a new place visit logs the cell again")


# --- overlap -----------------------------------------------------------------------------------

func test_overlap_with_the_box_over_the_border_is_true() -> void:
	assert_true(_query.overlap(Vector3(63.8, LIFT, ROW_Z), RADIUS, HEIGHT, WorldQuery.MASK_BODY,
			_parts), "a body over a closed cell stands inside a wall")
	assert_true(_parts.is_empty(), "no part")


func test_overlap_touching_the_border_from_the_queryable_cell_is_false() -> void:
	assert_false(_query.overlap(Vector3(BORDER_X - TOUCH_RADIUS, LIFT, ROW_Z), TOUCH_RADIUS,
			HEIGHT, WorldQuery.MASK_BODY, _parts), "its square touches the border, not over it")
	assert_eq(_sink.fault_count(), 0, "no fault")


func test_an_up_cast_over_a_closed_cell_answers_0_with_no_engine_query() -> void:
	# Story 026b: a body over a closed cell stands in a wall (Decision 2), so no lift.
	_query.reset_query_counts()
	var inside: float = _query.up_cast_fraction(Vector3(BORDER_X + 1.0, LIFT, ROW_Z), 0.4, RADIUS,
			HEIGHT, WorldQuery.MASK_BODY)
	var astride: float = _query.up_cast_fraction(Vector3(BORDER_X - 0.2, LIFT, ROW_Z), 0.4, RADIUS,
			HEIGHT, WorldQuery.MASK_BODY)

	assert_eq(inside, 0.0, "over the closed cell: no rise")
	assert_eq(astride, 0.0, "reaching into the closed cell: no rise")
	assert_eq(_query.engine_queries(), 0, "no engine query")
