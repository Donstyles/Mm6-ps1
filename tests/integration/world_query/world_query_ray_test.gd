## World queries story 009: `PhysicsWorldQuery.ray` keeps to its mask, tells a part from a chunk
## by its RID, and follows the start rule in every case (ADR-0010 Decision 1, Decision 2's start
## rule, Validation 1). The space is a scratch `World3D` with server static bodies: a floor chunk
## on layer 1, two parts on layer 2 (a closed trimesh box and a one-quad door leaf whose front
## faces -x) entered in a real `MoverRegistry`, a convex box part, and a body-only wall on layer 3.
## Every RID is freed in `after_each`.
extends "res://tests/support/test_case.gd"

## Part ids, as the loader would enter them.
const LEAF: StringName = &"door_leaf"
const BOX: StringName = &"box_part"
const CRATE: StringName = &"crate"
## A ray's answer is compared to within a millimetre.
const TOLERANCE: float = 0.001
## Decision 2: a ray costs 1 engine query, 2 when the start rule re-casts.
const QUERIES_MAX: int = 2
## Below this a normal "faces the ray's side" (Decision 2's into-the-surface test).
const FACING: float = -0.01

var _space: ScratchSpace
var _registry: MoverRegistry
var _sink: RecordingLogSink
var _query: PhysicsWorldQuery
var _hit: RayHit
var _floor: RID
var _leaf: RID
var _box: RID
var _crate: RID
var _wall: RID


func before_each() -> void:
	_space = ScratchSpace.new()
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_registry = MoverRegistry.new(ClockView.new(), 4.0, logger)
	_floor = _space.add_trimesh(ScratchSpace.floor_faces(-20.0, -20.0, 20.0, 20.0, 0.0, 1.0),
			ScratchSpace.LAYER_CHUNK)
	var leaf_faces: PackedVector3Array = PackedVector3Array()
	ScratchSpace.quad(leaf_faces, Vector3(5.0, 0.5, -1.0), Vector3(5.0, 2.5, -1.0),
			Vector3(5.0, 2.5, 1.0), Vector3(5.0, 0.5, 1.0))
	_leaf = _space.add_trimesh(leaf_faces, ScratchSpace.LAYER_PART)
	_box = _space.add_trimesh(ScratchSpace.box_faces(Vector3(10.0, 0.5, -1.0), Vector3(11.0, 2.5, 1.0)),
			ScratchSpace.LAYER_PART)
	_crate = _space.add_convex_box(Vector3(-10.5, 1.5, 0.0), Vector3(0.5, 1.0, 1.0),
			ScratchSpace.LAYER_PART)
	var wall_faces: PackedVector3Array = PackedVector3Array()
	ScratchSpace.quad(wall_faces, Vector3(15.0, 0.0, -5.0), Vector3(15.0, 3.0, -5.0),
			Vector3(15.0, 3.0, 5.0), Vector3(15.0, 0.0, 5.0))
	_wall = _space.add_trimesh(wall_faces, ScratchSpace.LAYER_WALL)
	var registrar: PartRegistrar = _registry.registrar()
	registrar.add_part(LEAF, _leaf, Transform3D.IDENTITY)
	registrar.add_part(BOX, _box, Transform3D.IDENTITY)
	registrar.add_part(CRATE, _crate, Transform3D.IDENTITY)
	_query = PhysicsWorldQuery.new()
	_query.setup(_space.world, _registry, null, null,
			CollisionKnobs.from_row(CollisionData.knobs()), logger)
	_hit = RayHit.new()


func after_each() -> void:
	_query = null
	_space.free_all()


# Casts one ray from a zeroed counter; answers the engine queries it used.
func _cast(from: Vector3, to: Vector3, mask: int) -> int:
	_query.reset_query_counts()
	_query.ray(from, to, mask, _hit)
	return _query.engine_queries()


# --- AC 1: masks and kinds by RID -------------------------------------------------------------

func test_mask_world_ray_at_the_floor_answers_static_with_a_face_index() -> void:
	var used: int = _cast(Vector3(0.5, 1.0, 3.5), Vector3(0.5, -1.0, 3.5), WorldQuery.MASK_WORLD)

	assert_true(_hit.hit, "the floor is hit")
	assert_eq(_hit.kind, WorldQuery.HitKind.STATIC, "a chunk answers STATIC")
	assert_eq(_hit.body, _floor, "the floor's body")
	assert_eq(_hit.part_id, &"", "no part id for a chunk")
	assert_ge(_hit.face_index, 0, "the face index is 0 or more")
	assert_almost_eq(_hit.fraction, 0.5, TOLERANCE, "halfway down the line")
	assert_almost_eq(_hit.point.y, 0.0, TOLERANCE, "on the floor")
	assert_almost_eq(_hit.normal.y, 1.0, TOLERANCE, "normal up, toward the ray")
	assert_false(_hit.started_inside, "an ordinary hit")
	assert_eq(_hit.ground_kind, &"", "no ground kinds yet (story 013)")
	assert_eq(used, 1, "one engine query")


func test_mask_world_ray_at_the_door_leaf_answers_part_with_its_part_id() -> void:
	var used: int = _cast(Vector3(0.0, 1.5, 0.0), Vector3(20.0, 1.5, 0.0), WorldQuery.MASK_WORLD)

	assert_true(_hit.hit, "the leaf is hit")
	assert_eq(_hit.kind, WorldQuery.HitKind.PART, "a part answers PART")
	assert_eq(_hit.part_id, LEAF, "the leaf's part id, told by its RID")
	assert_eq(_hit.body, _leaf, "the leaf's body")
	assert_ge(_hit.face_index, 0, "a part's face index")
	assert_almost_eq(_hit.point.x, 5.0, TOLERANCE, "at the leaf")
	assert_eq(used, 1, "one engine query")


func test_mask_world_ray_at_the_closed_box_answers_part_with_its_part_id() -> void:
	_cast(Vector3(7.0, 1.5, 0.0), Vector3(20.0, 1.5, 0.0), WorldQuery.MASK_WORLD)

	assert_eq(_hit.kind, WorldQuery.HitKind.PART, "a part answers PART")
	assert_eq(_hit.part_id, BOX, "the box's part id")
	assert_almost_eq(_hit.point.x, 10.0, TOLERANCE, "at the box's near face")


func test_mask_world_ray_passes_the_layer_three_wall_that_mask_body_meets() -> void:
	var world_used: int = _cast(Vector3(12.0, 1.5, 0.0), Vector3(20.0, 1.5, 0.0),
			WorldQuery.MASK_WORLD)
	var world_hit: bool = _hit.hit

	_cast(Vector3(12.0, 1.5, 0.0), Vector3(20.0, 1.5, 0.0), WorldQuery.MASK_BODY)

	assert_false(world_hit, "MASK_WORLD passes the body-only wall")
	assert_eq(world_used, 1, "one engine query")
	assert_true(_hit.hit, "the wall is there: MASK_BODY meets it")
	assert_eq(_hit.body, _wall, "the wall's body")
	assert_eq(_hit.kind, WorldQuery.HitKind.STATIC, "a wall is not a part")


func test_mask_parts_ray_passes_the_floor_and_meets_the_leaf() -> void:
	_cast(Vector3(0.5, 1.0, 3.5), Vector3(0.5, -1.0, 3.5), WorldQuery.MASK_PARTS)
	var floor_hit: bool = _hit.hit

	_cast(Vector3(0.0, 1.5, 0.0), Vector3(20.0, 1.5, 0.0), WorldQuery.MASK_PARTS)

	assert_false(floor_hit, "MASK_PARTS passes the floor")
	assert_eq(_hit.part_id, LEAF, "MASK_PARTS meets the leaf")


func test_a_body_entered_after_setup_is_seen_by_the_next_ray() -> void:
	_cast(Vector3(30.0, 1.0, 30.0), Vector3(30.0, -1.0, 30.0), WorldQuery.MASK_WORLD)
	var before: bool = _hit.hit
	var late: RID = _space.add_trimesh(ScratchSpace.floor_faces(29.0, 29.0, 31.0, 31.0, 0.0, 1.0),
			ScratchSpace.LAYER_CHUNK)

	_cast(Vector3(30.0, 1.0, 30.0), Vector3(30.0, -1.0, 30.0), WorldQuery.MASK_WORLD)

	assert_false(before, "nothing there before")
	assert_eq(_hit.body, late, "the space is read in the call, not kept")


# --- AC 2: the start rule's five cases ---------------------------------------------------------

func test_start_rule_on_the_floor_pointing_away_is_clear() -> void:
	var straight: int = _cast(Vector3(0.5, 0.0, 3.5), Vector3(0.5, 2.0, 3.5), WorldQuery.MASK_WORLD)
	var straight_hit: bool = _hit.hit
	var slant: int = _cast(Vector3(0.5, 0.0, 3.5), Vector3(2.5, 1.0, 3.5), WorldQuery.MASK_WORLD)

	assert_false(straight_hit, "straight up off the floor: clear")
	assert_false(_hit.hit, "slanting up off the floor: clear")
	assert_le(straight, QUERIES_MAX, "at most 2 engine queries")
	assert_le(slant, QUERIES_MAX, "at most 2 engine queries")


func test_start_rule_on_the_floor_pointing_into_it_is_blocked_at_fraction_0() -> void:
	var from: Vector3 = Vector3(0.5, 0.0, 3.5)
	var to: Vector3 = Vector3(2.5, -1.0, 3.5)
	var used: int = _cast(from, to, WorldQuery.MASK_WORLD)

	assert_true(_hit.hit, "blocked")
	assert_eq(_hit.fraction, 0.0, "at fraction 0")
	assert_true(_hit.started_inside, "started_inside")
	assert_eq(_hit.kind, WorldQuery.HitKind.STATIC, "the floor")
	assert_eq(_hit.body, _floor, "the floor's body")
	assert_true(_hit.point.is_equal_approx(from), "at the ray's start")
	assert_lt_facing((to - from).normalized().dot(_hit.normal), "the normal faces the ray's side")
	assert_le(used, QUERIES_MAX, "at most 2 engine queries")


func test_start_rule_just_above_the_floor_pointing_into_it_is_blocked_at_fraction_0() -> void:
	var used: int = _cast(Vector3(0.5, 0.0005, 3.5), Vector3(0.5, -1.0, 3.5), WorldQuery.MASK_WORLD)

	assert_true(_hit.hit, "blocked")
	assert_eq(_hit.fraction, 0.0, "a first hit within the skin stands at fraction 0")
	assert_true(_hit.started_inside, "started_inside")
	assert_almost_eq(_hit.normal.y, 1.0, TOLERANCE, "the floor's normal, toward the ray")
	assert_le(used, QUERIES_MAX, "at most 2 engine queries")


func test_start_rule_on_the_door_leaf_pointing_through_it_is_blocked() -> void:
	var from: Vector3 = Vector3(5.0, 1.5, 0.0)
	var to: Vector3 = Vector3(8.0, 1.5, 0.0)
	var used: int = _cast(from, to, WorldQuery.MASK_WORLD)

	assert_true(_hit.hit, "blocked")
	assert_eq(_hit.kind, WorldQuery.HitKind.PART, "by the leaf")
	assert_eq(_hit.part_id, LEAF, "the leaf's part id")
	assert_eq(_hit.fraction, 0.0, "at fraction 0")
	assert_true(_hit.started_inside, "started_inside")
	assert_lt_facing((to - from).normalized().dot(_hit.normal), "the normal faces the ray's side")
	assert_le(used, QUERIES_MAX, "at most 2 engine queries")


func test_start_rule_grazing_along_the_floor_is_clear() -> void:
	var used: int = _cast(Vector3(-3.0, 0.0, 3.5), Vector3(3.0, 0.0, 3.5), WorldQuery.MASK_WORLD)

	assert_false(_hit.hit, "grazing: clear")
	assert_le(used, QUERIES_MAX, "at most 2 engine queries")


func test_start_rule_inside_the_closed_box_hits_the_box() -> void:
	var from: Vector3 = Vector3(10.5, 1.5, 0.0)
	var to: Vector3 = Vector3(8.0, 1.5, 0.0)
	var used: int = _cast(from, to, WorldQuery.MASK_WORLD)

	assert_true(_hit.hit, "a hit")
	assert_eq(_hit.part_id, BOX, "on the box, not the leaf behind it")
	assert_almost_eq(_hit.point.x, 10.0, TOLERANCE, "at the face it leaves by")
	assert_almost_eq(_hit.fraction, 0.2, TOLERANCE, "0.5 m of 2.5 m")
	assert_lt_facing((to - from).normalized().dot(_hit.normal), "back faces on: the normal faces the ray")
	assert_le(used, QUERIES_MAX, "at most 2 engine queries")


func test_start_rule_inside_a_convex_part_is_blocked_at_fraction_0() -> void:
	var used: int = _cast(Vector3(-10.5, 1.5, 0.0), Vector3(-13.0, 1.5, 0.0), WorldQuery.MASK_WORLD)

	assert_true(_hit.hit, "a hit")
	assert_eq(_hit.part_id, CRATE, "on the crate")
	assert_eq(_hit.fraction, 0.0, "at fraction 0")
	assert_true(_hit.started_inside, "started_inside")
	assert_le(used, QUERIES_MAX, "at most 2 engine queries")


func test_back_faces_on_a_hit_from_behind_has_its_normal_toward_the_ray() -> void:
	var from: Vector3 = Vector3(8.0, 1.5, 0.0)
	var to: Vector3 = Vector3(3.0, 1.5, 0.0)
	_cast(from, to, WorldQuery.MASK_WORLD)
	var leaf_dot: float = (to - from).normalized().dot(_hit.normal)
	var leaf_id: StringName = _hit.part_id

	_cast(Vector3(0.5, -1.0, 3.5), Vector3(0.5, 1.0, 3.5), WorldQuery.MASK_WORLD)

	assert_eq(leaf_id, LEAF, "the leaf from behind")
	assert_lt_facing(leaf_dot, "the leaf's normal faces the ray")
	assert_true(_hit.hit, "the floor from below")
	assert_almost_eq(_hit.normal.y, -1.0, TOLERANCE, "the floor's normal faces the ray")


func test_a_miss_resets_every_field_of_a_reused_record() -> void:
	_cast(Vector3(0.0, 1.5, 0.0), Vector3(20.0, 1.5, 0.0), WorldQuery.MASK_WORLD)

	_cast(Vector3(0.0, 5.0, 0.0), Vector3(1.0, 5.0, 0.0), WorldQuery.MASK_WORLD)

	assert_false(_hit.hit, "a miss")
	assert_eq(_hit.part_id, &"", "part id cleared")
	assert_eq(_hit.body, RID(), "body cleared")
	assert_eq(_hit.face_index, -1, "face index cleared")
	assert_false(_hit.started_inside, "started_inside cleared")


# Asserts a dot product is below the into-the-surface bound (the normal faces the ray's side).
func assert_lt_facing(dot: float, message: String) -> void:
	assert_true(dot < FACING, "%s (dot %f)" % [message, dot])
