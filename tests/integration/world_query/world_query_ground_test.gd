## World queries story 011: `ground_at` finds ground on the middle line, and a gap narrower than
## the body counts as ground by the gap rule (ADR-0010 Decision 2's `ground_at` row, Decision 5,
## Validation 1; P4's gap figures). The space is a scratch `World3D` with server static trimesh
## bodies laid out in zones along +x, each away from the others: pairs of floor slabs on layer 1
## with a straight gap between them (edges along z), a narrow far slab, a body-only wall on layer 3
## with no floor, and a part box on layer 2 over a lower floor, entered in a real `MoverRegistry`.
## Every RID is freed in `after_each`.
extends "res://tests/support/test_case.gd"

## The party's radius (Movement rule 1), handed as `gap_radius`.
const GAP_RADIUS: float = 0.4
## The middle line stands this far past the near slab's edge (the AC).
const PAST_EDGE: float = 0.01
## Every ground ray runs from `TOP` down to `BOTTOM`.
const TOP: float = 1.0
const BOTTOM: float = -1.0
## Decision 2: the middle ray and up to 4 gap rays.
const QUERIES_MAX: int = 5
## Heights and points are compared to within a millimetre.
const TOLERANCE: float = 0.001
## Slabs run from z -2 to z 2, in quads of this side.
const SLAB_Z: float = 2.0
const QUAD: float = 0.25

## Zone A: a 0.25 m gap, far slab the higher.
const A_EDGE: float = 0.0
const A_NEAR_Y: float = 0.0
const A_FAR_Y: float = 0.05
## Zone B: a 0.25 m gap, near slab the higher.
const B_EDGE: float = 10.0
const B_NEAR_Y: float = 0.1
const B_FAR_Y: float = 0.0
## Zone C: a 0.5 m gap (P4: not ground walked onto from its edge).
const C_EDGE: float = 20.0
## Zone D: a 0.25 m gap whose far slab is only 0.5 m wide, so an `along` left long misses it.
const D_EDGE: float = 30.0
const D_FAR_Y: float = 0.05
## Zone E: a body-only wall whose top is under the middle line, no floor.
const E_X: float = 40.0
const E_WALL_TOP: float = 0.5
## Zone F: a part box over a lower chunk floor.
const F_X: float = 50.0
const F_PART_TOP: float = 0.75
const F_FLOOR_Y: float = -0.5
const CRATE: StringName = &"crate"

var _space: ScratchSpace
var _registry: MoverRegistry
var _sink: RecordingLogSink
var _query: PhysicsWorldQuery
var _ground: GroundHit
var _a_near: RID
var _a_far: RID
var _b_near: RID
var _crate: RID
var _f_floor: RID


func before_each() -> void:
	_space = ScratchSpace.new()
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_registry = MoverRegistry.new(ClockView.new(), 4.0, logger)
	_a_near = _slab(A_EDGE - 2.0, A_EDGE, A_NEAR_Y)
	_a_far = _slab(A_EDGE + 0.25, A_EDGE + 2.25, A_FAR_Y)
	_b_near = _slab(B_EDGE - 2.0, B_EDGE, B_NEAR_Y)
	_slab(B_EDGE + 0.25, B_EDGE + 2.25, B_FAR_Y)
	_slab(C_EDGE - 2.0, C_EDGE, 0.0)
	_slab(C_EDGE + 0.5, C_EDGE + 2.5, 0.0)
	_slab(D_EDGE - 2.0, D_EDGE, 0.0)
	_slab(D_EDGE + 0.25, D_EDGE + 0.75, D_FAR_Y)
	_space.add_trimesh(ScratchSpace.box_faces(Vector3(E_X - 0.5, -0.5, -0.5),
			Vector3(E_X + 0.5, E_WALL_TOP, 0.5)), ScratchSpace.LAYER_WALL)
	_crate = _space.add_trimesh(ScratchSpace.box_faces(Vector3(F_X - 0.5, 0.0, -0.5),
			Vector3(F_X + 0.5, F_PART_TOP, 0.5)), ScratchSpace.LAYER_PART)
	_f_floor = _space.add_trimesh(ScratchSpace.floor_faces(F_X - 2.0, -SLAB_Z, F_X + 2.0, SLAB_Z,
			F_FLOOR_Y, 1.0), ScratchSpace.LAYER_CHUNK)
	_registry.registrar().add_part(CRATE, _crate, Transform3D.IDENTITY)
	_query = PhysicsWorldQuery.new()
	_query.setup(_space.world, _registry, null, null,
			CollisionKnobs.from_row(CollisionData.knobs()), logger)
	_ground = GroundHit.new()


func after_each() -> void:
	_query = null
	_space.free_all()


# A floor slab on layer 1 from x0 to x1 at height y, z from -SLAB_Z to SLAB_Z.
func _slab(x0: float, x1: float, y: float) -> RID:
	return _space.add_trimesh(ScratchSpace.floor_faces(x0, -SLAB_Z, x1, SLAB_Z, y, QUAD),
			ScratchSpace.LAYER_CHUNK)


# Asks `ground_at` from a zeroed counter; answers the engine queries it used.
func _ask(x: float, gap_radius: float, along: Vector3, top: float = TOP,
		bottom: float = BOTTOM) -> int:
	_query.reset_query_counts()
	_query.ground_at(Vector3(x, 0.3, 0.0), top, bottom, gap_radius, along, _ground)
	return _query.engine_queries()


# --- AC 1: the gap rule -----------------------------------------------------------------------

func test_a_quarter_metre_gap_is_ground_by_the_gap_rule_at_the_higher_far_slab() -> void:
	var used: int = _ask(A_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_true(_ground.found, "a 0.25 m gap is ground")
	assert_true(_ground.by_gap, "found by the gap rule")
	assert_almost_eq(_ground.height, A_FAR_Y, TOLERANCE, "at the higher slab's height")
	assert_almost_eq(_ground.point.x, A_EDGE + PAST_EDGE + GAP_RADIUS, TOLERANCE,
			"the point is the higher gap ray's, off the middle line")
	assert_eq(_ground.body, _a_far, "the far slab's body")
	assert_eq(_ground.kind, WorldQuery.HitKind.STATIC, "a chunk answers STATIC")
	assert_almost_eq(_ground.normal.y, 1.0, TOLERANCE, "the slab's normal, up")
	assert_le(used, QUERIES_MAX, "the middle ray and the gap rays: at most 5 engine queries")
	assert_eq(used, 3, "the middle ray and one pair")


func test_a_quarter_metre_gap_takes_the_near_slab_when_it_is_the_higher() -> void:
	var used: int = _ask(B_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_true(_ground.found, "a 0.25 m gap is ground")
	assert_true(_ground.by_gap, "found by the gap rule")
	assert_almost_eq(_ground.height, B_NEAR_Y, TOLERANCE, "at the higher slab's height")
	assert_almost_eq(_ground.point.x, B_EDGE + PAST_EDGE - GAP_RADIUS, TOLERANCE,
			"the point is the behind ray's")
	assert_eq(_ground.body, _b_near, "the near slab's body")
	assert_le(used, QUERIES_MAX, "at most 5 engine queries")


func test_a_half_metre_gap_walked_onto_from_its_edge_is_not_ground() -> void:
	var used: int = _ask(C_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_false(_ground.found, "a 0.5 m gap is not ground (P4)")
	assert_false(_ground.by_gap, "no gap answer")
	assert_le(used, QUERIES_MAX, "at most 5 engine queries")
	assert_eq(used, 3, "the middle ray and the first ray of each pair; a pair stops at a miss")


func test_a_half_metre_gap_is_not_ground_walked_back_toward_the_near_slab() -> void:
	var used: int = _ask(C_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(-1.0, 0.0, 0.0))

	assert_false(_ground.found, "one ray of a pair on ground is not ground")
	assert_le(used, QUERIES_MAX, "at most 5 engine queries")
	assert_eq(used, 4, "the along pair's second ray is cast once its first hits")


func test_along_the_gap_the_across_pair_finds_the_ground() -> void:
	var used: int = _ask(A_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(0.0, 0.0, 1.0))

	assert_true(_ground.found, "the across pair spans the gap")
	assert_true(_ground.by_gap, "found by the gap rule")
	assert_almost_eq(_ground.height, A_FAR_Y, TOLERANCE, "at the higher slab's height")
	assert_eq(used, 4, "the middle ray, the along pair's first ray, then the across pair")


func test_along_is_flattened_and_normalised() -> void:
	var used: int = _ask(D_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(0.1, 5.0, 0.0))

	assert_true(_ground.found, "steep and short `along` reads as +x in plan")
	assert_true(_ground.by_gap, "found by the gap rule")
	assert_almost_eq(_ground.height, D_FAR_Y, TOLERANCE, "on the narrow far slab")
	assert_almost_eq(_ground.point.x, D_EDGE + PAST_EDGE + GAP_RADIUS, TOLERANCE,
			"`gap_radius` along the flattened direction")
	assert_le(used, QUERIES_MAX, "at most 5 engine queries")


func test_along_with_no_flat_part_still_casts_both_pairs() -> void:
	var used: int = _ask(A_EDGE + PAST_EDGE, GAP_RADIUS, Vector3.UP)

	assert_true(_ground.found, "the pair across the default direction spans the gap")
	assert_true(_ground.by_gap, "found by the gap rule")
	assert_le(used, QUERIES_MAX, "at most 5 engine queries")


func test_with_gap_radius_zero_the_call_is_the_middle_ray_alone() -> void:
	var used: int = _ask(A_EDGE + PAST_EDGE, 0.0, Vector3(1.0, 0.0, 0.0))

	assert_false(_ground.found, "no gap rule without a gap radius")
	assert_eq(used, 1, "one engine ray")


func test_ground_on_the_middle_line_uses_one_ray_and_no_gap_rule() -> void:
	var used: int = _ask(A_EDGE - 1.0, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_true(_ground.found, "the near slab under the middle")
	assert_false(_ground.by_gap, "the middle line's own ground")
	assert_almost_eq(_ground.height, A_NEAR_Y, TOLERANCE, "at the slab")
	assert_almost_eq(_ground.point.x, A_EDGE - 1.0, TOLERANCE, "on the middle line")
	assert_eq(_ground.kind, WorldQuery.HitKind.STATIC, "a chunk answers STATIC")
	assert_eq(_ground.body, _a_near, "the near slab's body")
	assert_eq(_ground.part_id, &"", "no part")
	assert_ge(_ground.face_index, 0, "a face index on a chunk")
	assert_almost_eq(_ground.normal.y, 1.0, TOLERANCE, "the slab's normal, up")
	assert_eq(used, 1, "one engine ray")


func test_ground_below_bottom_is_not_found() -> void:
	var used: int = _ask(A_EDGE - 1.0, 0.0, Vector3(1.0, 0.0, 0.0), TOP, A_NEAR_Y + 0.5)

	assert_false(_ground.found, "the slab lies below `bottom`")
	assert_eq(used, 1, "one engine ray")


func test_ground_above_top_is_not_found() -> void:
	var used: int = _ask(A_EDGE - 1.0, 0.0, Vector3(1.0, 0.0, 0.0), A_NEAR_Y - 0.25, BOTTOM)

	assert_false(_ground.found, "the slab lies above `top`")
	assert_eq(used, 1, "one engine ray")


func test_a_middle_line_starting_exactly_on_the_floor_finds_it_facing_up() -> void:
	var used: int = _ask(A_EDGE - 1.0, 0.0, Vector3(1.0, 0.0, 0.0), A_NEAR_Y, BOTTOM)

	assert_true(_ground.found, "the floor at the ray's start")
	assert_almost_eq(_ground.height, A_NEAR_Y, TOLERANCE, "at the floor")
	assert_almost_eq(_ground.normal.y, 1.0, TOLERANCE, "its normal up, not zero")
	assert_eq(used, 1, "one engine ray: no start rule")


func test_top_not_above_bottom_asks_nothing() -> void:
	var used: int = _ask(A_EDGE - 1.0, GAP_RADIUS, Vector3(1.0, 0.0, 0.0), BOTTOM, TOP)

	assert_false(_ground.found, "no ray runs upward")
	assert_eq(used, 0, "no engine query")


func test_ground_at_logs_no_fault() -> void:
	_ask(A_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))
	_ask(C_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_eq(_sink.fault_count(), 0, "a built `ground_at` logs nothing")


# --- AC 2: an edge wall is never ground; a part is ------------------------------------------

func test_a_body_only_wall_under_the_middle_line_is_not_ground() -> void:
	var used: int = _ask(E_X, 0.0, Vector3(1.0, 0.0, 0.0))

	assert_false(_ground.found, "layer 3 is never ground")
	assert_eq(used, 1, "one engine ray")


func test_a_body_only_wall_is_not_ground_by_the_gap_rule_either() -> void:
	var used: int = _ask(E_X, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_false(_ground.found, "the gap rays keep to layers 1 and 2")
	assert_le(used, QUERIES_MAX, "at most 5 engine queries")


func test_a_part_top_under_the_middle_line_is_part_ground() -> void:
	var used: int = _ask(F_X, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_true(_ground.found, "the part's top")
	assert_eq(_ground.kind, WorldQuery.HitKind.PART, "kind PART")
	assert_eq(_ground.part_id, CRATE, "its part id")
	assert_eq(_ground.body, _crate, "the part's body")
	assert_almost_eq(_ground.height, F_PART_TOP, TOLERANCE, "on the part's top, not the floor")
	assert_false(_ground.by_gap, "on the middle line")
	assert_eq(used, 1, "one engine ray")


# --- The record is reused ---------------------------------------------------------------------

func test_each_answer_overwrites_the_last() -> void:
	_ask(A_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))
	_ask(F_X, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_false(_ground.by_gap, "a middle-line answer after a gap answer")
	assert_eq(_ground.part_id, CRATE, "the part")

	_ask(C_EDGE + PAST_EDGE, GAP_RADIUS, Vector3(1.0, 0.0, 0.0))

	assert_false(_ground.found, "a miss after a find")
	assert_eq(_ground.kind, WorldQuery.HitKind.STATIC, "the kind is cleared")
	assert_eq(_ground.part_id, &"", "the part id is cleared")
	assert_eq(_ground.body, RID(), "the body is cleared")
	assert_eq(_ground.face_index, -1, "the face index is cleared")
	assert_eq(_ground.normal, Vector3.ZERO, "the normal is cleared")
	assert_eq(_ground.ground_kind, &"", "no ground kind until story 013")
