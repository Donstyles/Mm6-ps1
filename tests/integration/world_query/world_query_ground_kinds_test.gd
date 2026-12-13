## World queries story 013: a hit carries the ground kind of the face it struck, and the fall-out
## height comes from the held place (ADR-0010 Decisions 7 and 9, Validation 1; ADR-0008 Key
## Interfaces' `GroundKinds`; ADR-0001's face runs and `PlaceManifest.fall_out_height`). The space
## is a scratch `World3D`: one floor chunk on layer 1 whose first faces are a stone strip (x below
## 0) and the rest a wade strip (x above 0), and a part box on layer 2 with its own kind table,
## entered in a real `MoverRegistry`. `StandInGroundKinds` stands in for World structure's view.
## Every RID is freed in `after_each`.
extends "res://tests/support/test_case.gd"

const STONE: StringName = &"stone"
const WADE: StringName = &"wade"
const WOOD: StringName = &"wood"
const CRATE: StringName = &"crate"
## The manifest's fall-out height (the AC).
const FALL_OUT: float = -50.0
## The floor spans x -2 to 2 and z -2 to 2 at height 0, in quads of this side.
const FLOOR_HALF: float = 2.0
const QUAD: float = 0.5
## The crate stands apart from the floor.
const CRATE_X: float = 10.0
const CRATE_TOP: float = 0.75
## Where each strip is struck.
const STONE_X: float = -1.0
const WADE_X: float = 1.0
const TOP: float = 2.0
const BOTTOM: float = -2.0
const TOLERANCE: float = 0.001

var _space: ScratchSpace
var _registry: MoverRegistry
var _kinds: StandInGroundKinds
var _query: PhysicsWorldQuery
var _ray: RayHit
var _ground: GroundHit
var _floor: RID
var _wall: RID


func before_each() -> void:
	_space = ScratchSpace.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	_registry = MoverRegistry.new(ClockView.new(), 4.0, logger)
	var faces: PackedVector3Array = ScratchSpace.floor_faces(-FLOOR_HALF, -FLOOR_HALF, 0.0,
			FLOOR_HALF, 0.0, QUAD)
	var stone_faces: int = faces.size() / 3
	faces.append_array(ScratchSpace.floor_faces(0.0, -FLOOR_HALF, FLOOR_HALF, FLOOR_HALF, 0.0, QUAD))
	_floor = _space.add_trimesh(faces, ScratchSpace.LAYER_CHUNK)
	var crate_faces: PackedVector3Array = ScratchSpace.box_faces(
			Vector3(CRATE_X - 0.5, 0.0, -0.5), Vector3(CRATE_X + 0.5, CRATE_TOP, 0.5))
	var crate: RID = _space.add_trimesh(crate_faces, ScratchSpace.LAYER_PART)
	_registry.registrar().add_part(CRATE, crate, Transform3D.IDENTITY)
	# A chunk wall entered in no table: neither a chunk nor a part of the held place.
	_wall = _space.add_trimesh(ScratchSpace.floor_faces(-FLOOR_HALF, 5.0 - FLOOR_HALF, FLOOR_HALF,
			5.0 + FLOOR_HALF, 0.0, QUAD), ScratchSpace.LAYER_CHUNK)

	var chunk: CellChunk = CellChunk.new()
	chunk.ground_kinds = [STONE, WADE] as Array[StringName]
	chunk.ground_face_ends = PackedInt32Array([stone_faces, faces.size() / 3])
	var part: PlacePart = PlacePart.new()
	part.id = CRATE
	part.ground_kinds = [WOOD] as Array[StringName]
	part.ground_face_ends = PackedInt32Array([crate_faces.size() / 3])
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.fall_out_height = FALL_OUT
	_kinds = StandInGroundKinds.new()
	_kinds.add_chunk(_floor, chunk)
	_kinds.add_part(crate, part)
	_kinds.hold(manifest)

	_query = PhysicsWorldQuery.new()
	_query.setup(_space.world, _registry, null, _kinds,
			CollisionKnobs.from_row(CollisionData.knobs()), logger)
	_ray = RayHit.new()
	_ground = GroundHit.new()


func after_each() -> void:
	_query = null
	_space.free_all()


func _ray_down(x: float, z: float = 0.0) -> bool:
	return _query.ray(Vector3(x, TOP, z), Vector3(x, BOTTOM, z), WorldQuery.MASK_WORLD, _ray)


func _ground_at(x: float, z: float = 0.0) -> bool:
	return _query.ground_at(Vector3(x, 0.3, z), TOP, BOTTOM, 0.0, Vector3.ZERO, _ground)


func test_a_ray_on_each_strip_reads_its_kind() -> void:
	assert_true(_ray_down(STONE_X))
	assert_eq(_ray.body, _floor)
	assert_eq(_ray.ground_kind, STONE, "the stone strip (face %d)" % _ray.face_index)
	assert_true(_ray_down(WADE_X))
	assert_eq(_ray.ground_kind, WADE, "the wade strip (face %d)" % _ray.face_index)


func test_ground_at_on_each_strip_reads_its_kind() -> void:
	assert_true(_ground_at(STONE_X))
	assert_eq(_ground.ground_kind, STONE, "the stone strip (face %d)" % _ground.face_index)
	assert_true(_ground_at(WADE_X))
	assert_eq(_ground.ground_kind, WADE, "the wade strip (face %d)" % _ground.face_index)


func test_a_part_reads_its_own_kind_table() -> void:
	assert_true(_ray_down(CRATE_X))
	assert_eq(_ray.kind, WorldQuery.HitKind.PART)
	assert_eq(_ray.ground_kind, WOOD, "the ray on the part")
	assert_true(_ground_at(CRATE_X))
	assert_almost_eq(_ground.height, CRATE_TOP, TOLERANCE)
	assert_eq(_ground.ground_kind, WOOD, "the ground on the part")


func test_a_body_in_no_table_and_a_miss_read_no_kind() -> void:
	assert_true(_ray_down(0.0, 5.0))
	assert_eq(_ray.body, _wall)
	assert_eq(_ray.ground_kind, &"", "a body that is neither chunk nor part")
	assert_false(_ray_down(30.0))
	assert_eq(_ray.ground_kind, &"", "a miss")
	assert_false(_ground_at(30.0))
	assert_eq(_ground.ground_kind, &"", "no ground")


func test_a_hit_after_a_kind_clears_it() -> void:
	_ray_down(STONE_X)
	_ground_at(STONE_X)
	_ray_down(30.0)
	_ground_at(30.0)

	assert_eq(_ray.ground_kind, &"", "the reused record is cleared")
	assert_eq(_ground.ground_kind, &"", "the reused record is cleared")


func test_reading_a_kind_costs_no_engine_query() -> void:
	_query.reset_query_counts()
	_ray_down(STONE_X)
	_ground_at(WADE_X)

	assert_eq(_query.engine_queries(), 2, "one ray each; the kind is read from the view")
	assert_eq(_kinds.kind_reads, 2)


func test_the_fall_out_height_is_the_held_places() -> void:
	assert_almost_eq(_query.fall_out_height(), FALL_OUT, TOLERANCE)


func test_with_no_place_held_the_fall_out_height_is_minus_inf() -> void:
	_kinds.release()

	assert_eq(_query.fall_out_height(), -INF)
	assert_true(_ray_down(STONE_X))
	assert_eq(_ray.ground_kind, &"", "no place held: no kind")


func test_with_no_ground_kinds_view_the_fall_out_height_is_minus_inf() -> void:
	var bare: PhysicsWorldQuery = PhysicsWorldQuery.new()
	bare.setup(_space.world, _registry, null, null, CollisionKnobs.from_row(CollisionData.knobs()),
			Log.new(RecordingLogSink.new()))

	assert_eq(bare.fall_out_height(), -INF)
	assert_true(bare.ray(Vector3(STONE_X, TOP, 0.0), Vector3(STONE_X, BOTTOM, 0.0),
			WorldQuery.MASK_WORLD, _ray))
	assert_eq(_ray.ground_kind, &"")


func test_the_faces_either_side_of_the_run_end_read_their_own_kinds() -> void:
	# The stone run's last quad (x just below 0, z at its far end) and the wade run's first.
	assert_true(_ray_down(-0.1, FLOOR_HALF - 0.1))
	assert_eq(_ray.ground_kind, STONE, "the stone run's last faces (face %d)" % _ray.face_index)
	assert_true(_ground_at(0.1, -FLOOR_HALF + 0.1))
	assert_eq(_ground.ground_kind, WADE, "the wade run's first faces (face %d)" % _ground.face_index)
