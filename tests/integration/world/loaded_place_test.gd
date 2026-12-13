## World structure story 005: the `LoadedPlace` ledger records every body, shape, region and node
## of the held place, frees them in Decision 6's order, and answers through its four read views
## (ADR-0008 Decision 6, Guidelines 2 and 12, Key Interfaces `LoadedPlace`, `GroundKinds`,
## `ChunkLight`, `ChunkLightView`, `PlaceRenderView`, `RoomSounds`; ADR-0010 Decisions 7 and 9).
##
## Bodies are made here with `PhysicsServer3D` in a scratch `World3D`'s space and entered by hand
## (filling the ledger from a real load is story 006's). The rooms come from the test place
## (`TestPlaceMaker`). A body or region left at exit prints "RID allocations ... were leaked at
## exit", which `tests/run.sh` fails on, so every run of this suite also checks that `free_all`
## freed everything it was given.
extends "res://tests/support/test_case.gd"

## Physics ticks after which queued navigation commands are applied (story 002's probe).
const APPLY_TICKS: int = 2
## Calls of each view's answer in the allocation test (criterion 4).
const CALLS: int = 1000
const RAY_TOP: float = 10.0
const RAY_BOTTOM: float = -10.0

var _world: World3D
var _maps: NavMaps
var _cells: CellStates
var _ledger: LoadedPlace
var _parts: RecordingPartRegistrar
var _order: Array[String] = []
var _place: TestPlace
## Bodies a test made and did not hand to the ledger (freed in `after_each`).
var _loose: Array[RID] = []


func before_each() -> void:
	_world = World3D.new()
	_place = TestPlaceMaker.make()
	_maps = NavMaps.new(_place.nav_classes, _place.nav_cell_size, _place.nav_cell_height)
	_cells = CellStates.new(_place.cell_size, _maps.class_count())
	_ledger = LoadedPlace.new()
	_parts = RecordingPartRegistrar.new(_order)


func after_each() -> void:
	_ledger.free_all(_cells, _parts)
	for body: RID in _loose:
		PhysicsServer3D.free_rid(body)
	_loose.clear()
	_maps.teardown()
	_world = null


# A static body of `shape` in the test world's space on `layer`, at identity.
func _body(shape: Shape3D, layer: int) -> RID:
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	PhysicsServer3D.body_set_collision_layer(body, 1 if layer <= 0 else layer)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, _world.space)
	return body


# The resource the test place holds for `path`.
func _res(path: String) -> Resource:
	return _place.resources[path]


# A `Place` node with `Cells` and `Parts`, as LoadPlaceTask makes it, inside the test's tree.
func _place_node(with_sun: bool) -> Node3D:
	var node: Node3D = Node3D.new()
	node.name = "Place"
	if with_sun:
		var sun: DirectionalLight3D = DirectionalLight3D.new()
		sun.name = "Sun"
		node.add_child(sun)
	var cells_node: Node3D = Node3D.new()
	cells_node.name = "Cells"
	node.add_child(cells_node)
	var parts_node: Node3D = Node3D.new()
	parts_node.name = "Parts"
	node.add_child(parts_node)
	scene_root.add_child(node)
	return node


# Enters the test place's every chunk as a body (cells in manifest order), one region a cell for
# class 0 on its map, each cell's scene, and the part with its picture. Answers the bodies made,
# chunk-major per cell.
func _enter_test_place(manifest: PlaceManifest, node: Node3D) -> Array[RID]:
	_ledger.hold(_place.place_name, manifest, node)
	var made: Array[RID] = []
	for cell: PlaceCell in manifest.cells:
		for chunk: CellChunk in cell.chunks:
			var shape: Shape3D = _res(chunk.path) as Shape3D
			var body: RID = _body(shape, 4 if chunk.body_only else 1)
			_ledger.add_body(cell.cell_id, body, shape, chunk)
			made.append(body)
		var region: RID = NavigationServer3D.region_create()
		_ledger.add_region(cell.cell_id, 0, region, 7)
		NavigationServer3D.region_set_use_async_iterations(region, false)
		NavigationServer3D.region_set_navigation_mesh(region, _res(cell.nav_paths[0]) as NavigationMesh)
		NavigationServer3D.region_set_map(region, _maps.map_of(0))
		var scene: Node3D = (_res(cell.scene_path) as PackedScene).instantiate() as Node3D
		scene.name = "cell_" + cell.cell_id
		node.get_node(^"Cells").add_child(scene)
		_ledger.add_scene(cell.cell_id, scene)
	var part: PlacePart = manifest.parts[0]
	var part_shape: Shape3D = _res(part.shape_path) as Shape3D
	var part_body: RID = _body(part_shape, 2)
	PhysicsServer3D.body_set_state(part_body, PhysicsServer3D.BODY_STATE_TRANSFORM, part.rest_transform)
	var picture: Node3D = (_res(part.scene_path) as PackedScene).instantiate() as Node3D
	node.get_node(^"Parts").add_child(picture)
	_ledger.add_part(part, part_body, part_shape, picture)
	_parts.add_part(part.id, part_body, part.rest_transform)
	_order.clear()
	return made


func _ray_hits(at: Vector2) -> bool:
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			Vector3(at.x, RAY_TOP, at.y), Vector3(at.x, RAY_BOTTOM, at.y), WorldQuery.MASK_BODY)
	params.hit_back_faces = true
	return not PhysicsServer3D.space_get_direct_state(_world.space).intersect_ray(params).is_empty()


# Criterion 1 ---------------------------------------------------------------------------------

func test_two_cells_counted_in_entry_order_then_freed_in_decision_six_order() -> void:
	# Arrange
	var node: Node3D = _place_node(false)
	var made: Array[RID] = _enter_test_place(_place.manifest, node)
	var first_shape: WeakRef = weakref(_res(_place.manifest.cells[0].chunks[0].path))
	var picture: Node3D = _ledger.part_picture(TestPlaceMaker.PART_ID)
	_place.resources.clear()   # the ledger now holds the only shape references
	await physics_frames(APPLY_TICKS)
	var map_regions: Array[RID] = NavigationServer3D.map_get_regions(_maps.map_of(0))
	_ledger.record_free_order(_order)
	# Assert before the free
	assert_eq(_ledger.cell_ids(), PackedStringArray(["0_0", "1_0"]), "cells in entry order")
	assert_eq(_ledger.rid_count(), 4 + 2 + 1, "four chunk bodies, two regions, one part body")
	assert_eq(map_regions.size(), 2, "both regions on the map")
	assert_true(_ray_hits(Vector2(20.0, 23.0)), "cell 0_0's floor answers before")
	assert_true(_ray_hits(Vector2(100.0, 23.0)), "cell 1_0's floor answers before")
	assert_not_null(first_shape.get_ref(), "the shape lives while its body does")
	# Act
	_ledger.free_all(_cells, _parts)
	# Assert
	assert_eq(_order, [
		"free_body 0_0 0", "drop_shape 0_0 0", "free_body 0_0 1", "drop_shape 0_0 1",
		"free_body 1_0 0", "drop_shape 1_0 0", "free_body 1_0 1", "drop_shape 1_0 1",
		"free_region 0_0 0", "free_region 1_0 0",
		"remove_part %s" % TestPlaceMaker.PART_ID, "free_body %s" % TestPlaceMaker.PART_ID,
		"drop_shape %s" % TestPlaceMaker.PART_ID,
		"free_place",
	] as Array[String], "Decision 6's order, each body before its shape")
	assert_eq(_parts.calls, ["add_part %s" % TestPlaceMaker.PART_ID,
			"remove_part %s" % TestPlaceMaker.PART_ID] as Array[String], "the part went through remove_part")
	assert_false(is_instance_valid(node), "the place node is freed at once, not queued")
	assert_false(is_instance_valid(picture), "the part picture went with it")
	assert_null(first_shape.get_ref(), "the shape reference dropped")
	assert_eq(_ledger.rid_count(), 0, "rid_count")
	assert_eq(_ledger.cell_ids().size(), 0, "no cell")
	for body: RID in made:
		assert_false(_ledger.ground_view().ground_kind(body, 0) != &"", "no kind for a freed body")
	assert_false(_ray_hits(Vector2(20.0, 23.0)), "cell 0_0's floor gone in the same call")
	assert_false(_ray_hits(Vector2(100.0, 23.0)), "cell 1_0's floor gone in the same call")
	assert_false(_ray_hits(Vector2(5.0, 9.5)), "the part gone")
	await physics_frames(APPLY_TICKS)
	assert_eq(NavigationServer3D.map_get_regions(_maps.map_of(0)).size(), 0, "every region freed")


func test_free_all_sets_every_cell_not_loaded_and_is_safe_twice() -> void:
	# Arrange
	_enter_test_place(_place.manifest, _place_node(false))
	_cells.set_state("0_0", _place.manifest.cells[0].square, WorldQuery.CellState.QUERYABLE)
	var inside: Vector3 = Vector3(10.0, 0.0, 10.0)
	# Act
	_ledger.free_all(_cells, _parts)
	_ledger.free_all(_cells, _parts)
	# Assert
	assert_eq(_cells.state_at(inside), WorldQuery.CellState.NOT_LOADED)
	assert_eq(_parts.calls.size(), 2, "one add, one remove: the second free_all had nothing")
	assert_eq(_ledger.rid_count(), 0)


func test_entries_report_what_a_cell_and_a_part_hold() -> void:
	# Arrange and act
	var made: Array[RID] = _enter_test_place(_place.manifest, _place_node(false))
	# Assert
	assert_eq(_ledger.bodies_of("0_0"), [made[0], made[1]] as Array[RID], "0_0's bodies in order")
	assert_eq(_ledger.bodies_of("1_0"), [made[2], made[3]] as Array[RID], "1_0's bodies in order")
	assert_eq(_ledger.bodies_of("9_9").size(), 0, "a cell never entered")
	assert_eq(_ledger.chunk_of(made[3]), _place.manifest.cells[1].chunks[1], "a body's chunk")
	assert_eq(_ledger.scene_of("0_0").name, &"cell_0_0")
	assert_true(_ledger.region_of("0_0", 0).is_valid(), "0_0's class 0 region")
	assert_eq(_ledger.region_of("0_0", 1), RID(), "no class 1 region entered")
	assert_eq(_ledger.iteration_id_of("0_0", 0), 7, "iteration id recorded")
	assert_eq(_ledger.largest_iteration_id(0), 7)
	assert_eq(_ledger.largest_iteration_id(1), -1, "no region of class 1")
	assert_true(_ledger.part_body(TestPlaceMaker.PART_ID).is_valid(), "the part's body")
	assert_eq(_ledger.part_count(), 1)


# Criterion 2 ---------------------------------------------------------------------------------

func test_views_kept_from_the_start_follow_each_place_held() -> void:
	# Arrange
	var ground: GroundKinds = _ledger.ground_view()
	var sounds: RoomSounds = _ledger.room_sound_view()
	var lights: ChunkLightView = _ledger.chunk_light_view()
	var render: PlaceRenderView = _ledger.render_view()
	var in_hall: Vector3 = Vector3(10.0, 0.0, 10.0)
	# Assert: none held
	_assert_none_held(ground, sounds, lights, render, in_hall, "before any place")
	# Act: the first place
	var first: Array[RID] = _enter_test_place(_place.manifest, _place_node(false))
	_ledger.done = true
	_ledger.played = true
	# Assert
	assert_eq(ground.ground_kind(first[0], 0), TestPlaceMaker.STONE, "first place's kind")
	assert_almost_eq(ground.fall_out_height(), TestPlaceMaker.FALL_OUT, 0.0001, "first fall-out")
	assert_not_null(lights.chunk_light(first[0]), "first place's chunk light")
	assert_eq(render.manifest(), _place.manifest, "first manifest")
	assert_eq(render.room_at(in_hall), 0, "first place's room")
	assert_eq(sounds.room_sound_at(in_hall), TestPlaceMaker.HALL_SOUND, "first place's sound")
	# Act: freed
	_ledger.free_all(_cells, _parts)
	# Assert
	_assert_none_held(ground, sounds, lights, render, in_hall, "after the free")
	assert_null(lights.chunk_light(first[0]), "a freed body has no light")
	# Act: another place, the hall's sound changed and the fall-out lower
	var other: TestPlace = TestPlaceMaker.make()
	other.manifest.fall_out_height = TestPlaceMaker.FALL_OUT * 2.0
	other.manifest.rooms[0].sound = &"other_hum"
	_place = other
	var second: Array[RID] = _enter_test_place(other.manifest, _place_node(false))
	_ledger.done = true
	_ledger.played = true
	# Assert: the same objects answer for the new place
	assert_true(_ledger.ground_view() == ground and _ledger.room_sound_view() == sounds
			and _ledger.chunk_light_view() == lights and _ledger.render_view() == render, "same view objects")
	assert_eq(ground.ground_kind(second[0], 0), TestPlaceMaker.STONE, "second place's kind")
	assert_almost_eq(ground.fall_out_height(), TestPlaceMaker.FALL_OUT * 2.0, 0.0001, "second fall-out")
	assert_eq(render.manifest(), other.manifest, "second manifest")
	assert_eq(sounds.room_sound_at(in_hall), &"other_hum", "second place's sound")


func _assert_none_held(ground: GroundKinds, sounds: RoomSounds, lights: ChunkLightView,
		render: PlaceRenderView, at: Vector3, when: String) -> void:
	assert_eq(ground.ground_kind(RID(), 0), &"", "%s: ground_kind" % when)
	assert_eq(ground.fall_out_height(), -INF, "%s: fall_out_height" % when)
	assert_null(lights.chunk_light(RID()), "%s: chunk_light" % when)
	assert_null(render.manifest(), "%s: manifest" % when)
	assert_eq(render.room_at(at), -1, "%s: room_at" % when)
	assert_eq(sounds.room_sound_at(at), &"", "%s: room_sound_at" % when)
	assert_eq(render.suns().size(), 0, "%s: suns" % when)


# Criterion 3 ---------------------------------------------------------------------------------

func test_ground_kind_reads_the_chunk_and_the_part_tables() -> void:
	# Arrange
	var made: Array[RID] = _enter_test_place(_place.manifest, _place_node(false))
	var ground: GroundKinds = _ledger.ground_view()
	var right: CellChunk = _place.manifest.cells[0].chunks[1]
	var stone_faces: int = right.ground_face_ends[0]
	var foreign: RID = _body(_res(right.path) as Shape3D, 1)
	_loose.append(foreign)
	# Act and assert
	assert_eq(ground.ground_kind(made[1], stone_faces - 1), TestPlaceMaker.STONE, "last stone face")
	assert_eq(ground.ground_kind(made[1], stone_faces), TestPlaceMaker.WADE, "first wade face")
	assert_eq(ground.ground_kind(made[2], 0), TestPlaceMaker.GRASS, "cell 1_0's floor")
	assert_eq(ground.ground_kind(_ledger.part_body(TestPlaceMaker.PART_ID), 0), TestPlaceMaker.WOOD,
			"the part's own table")
	assert_eq(ground.ground_kind(_ledger.part_body(TestPlaceMaker.PART_ID), 999), &"", "past the part's runs")
	assert_eq(ground.ground_kind(foreign, 0), &"", "a body not of the place")
	assert_eq(ground.ground_kind(made[1], -1), &"", "a face below 0")


func test_chunk_light_holds_the_faces_and_light_made_once_at_entry() -> void:
	# Arrange
	var made: Array[RID] = _enter_test_place(_place.manifest, _place_node(false))
	var lights: ChunkLightView = _ledger.chunk_light_view()
	var chunk: CellChunk = _place.manifest.cells[0].chunks[0]
	var wall: CellChunk = _place.manifest.cells[1].chunks[1]
	# Act
	var light: ChunkLight = lights.chunk_light(made[0])
	# Assert
	assert_not_null(light)
	assert_eq(light.faces, (_res(chunk.path) as ConcavePolygonShape3D).get_faces(), "the shape's faces")
	assert_eq(light.face_light, chunk.face_light, "the chunk's light")
	assert_eq(light.to_local, Transform3D.IDENTITY, "built in place")
	assert_true(lights.chunk_light(made[0]) == light, "the same object on every call")
	assert_eq(lights.chunk_light(made[3]).face_light.size(), 0, "a body_only chunk has no light")
	assert_eq(lights.chunk_light(made[3]).faces.size(), wall.triangle_count * 3, "but has its faces")
	assert_null(lights.chunk_light(_ledger.part_body(TestPlaceMaker.PART_ID)), "a part is not a chunk")


func test_render_manifest_is_null_until_done_and_room_at_follows_room_at_in_cell() -> void:
	# Arrange
	_enter_test_place(_place.manifest, _place_node(false))
	var render: PlaceRenderView = _ledger.render_view()
	var cell_0: PlaceCell = _place.manifest.cells[0]
	var cell_1: PlaceCell = _place.manifest.cells[1]
	# Assert before done
	assert_null(render.manifest(), "not done: null")
	# Act
	_ledger.done = true
	# Assert
	assert_eq(render.manifest(), _place.manifest, "done: the place's manifest")
	for point: Vector3 in [Vector3(10.0, 0.0, 10.0), Vector3(10.0, 0.0, 36.0), Vector3(63.0, 2.0, 50.0),
			Vector3(10.0, 40.0, 10.0)]:
		assert_eq(render.room_at(point), RoomAt.in_cell(cell_0.rooms, point), "0_0 at %s" % point)
	for point: Vector3 in [Vector3(64.0, 0.0, 0.0), Vector3(100.0, 0.0, 30.0)]:
		assert_eq(render.room_at(point), RoomAt.in_cell(cell_1.rooms, point), "1_0 at %s" % point)
	assert_eq(render.room_at(Vector3(10.0, 0.0, 10.0)), 0, "the hall")
	assert_eq(render.room_at(Vector3(10.0, 0.0, 36.0)), -1, "no box")
	assert_eq(render.room_at(Vector3(100.0, 0.0, 30.0)), 1, "1_0 lies in the yard")
	assert_eq(render.room_at(Vector3(200.0, 0.0, 10.0)), -1, "outside every cell")
	assert_eq(render.room_at(Vector3(-0.01, 0.0, 10.0)), -1, "just outside the first cell")


func test_suns_are_the_place_nodes_one_directional_light() -> void:
	# Arrange
	var node: Node3D = _place_node(true)
	_enter_test_place(_place.manifest, node)
	# Act
	var suns: Array[DirectionalLight3D] = _ledger.render_view().suns()
	# Assert
	assert_eq(suns.size(), 1)
	assert_true(suns.size() == 1 and suns[0] == node.get_node(^"Sun"), "the Sun node")
	assert_false(_ledger.render_view().door_shut("any"), "doors stay the base's false")


func test_the_ground_view_answers_physics_world_query_in_place_of_the_stand_in() -> void:
	# Arrange
	var made: Array[RID] = _enter_test_place(_place.manifest, _place_node(false))
	var logger: Log = Log.new(RecordingLogSink.new())
	var registry: MoverRegistry = MoverRegistry.new(ClockView.new(), 4.0, logger)
	registry.registrar().add_part(TestPlaceMaker.PART_ID, _ledger.part_body(TestPlaceMaker.PART_ID),
			TestPlaceMaker.make().manifest.parts[0].rest_transform)
	var query: PhysicsWorldQuery = PhysicsWorldQuery.new()
	query.setup(_world, registry, null, _ledger.ground_view(),
			CollisionKnobs.from_row(CollisionData.knobs()), logger)
	var out: RayHit = RayHit.new()
	# Act
	var wade: bool = query.ray(Vector3(60.0, RAY_TOP, 20.0), Vector3(60.0, RAY_BOTTOM, 20.0),
			WorldQuery.MASK_WORLD, out)
	var wade_kind: StringName = out.ground_kind
	var wade_body: RID = out.body
	var crate: bool = query.ray(Vector3(5.0, RAY_TOP, 9.5), Vector3(5.0, RAY_BOTTOM, 9.5),
			WorldQuery.MASK_WORLD, out)
	# Assert
	assert_true(wade, "the wade strip is struck")
	assert_eq(wade_body, made[1], "on cell 0_0's second chunk")
	assert_eq(wade_kind, TestPlaceMaker.WADE)
	assert_true(crate, "the crate is struck")
	assert_eq(out.ground_kind, TestPlaceMaker.WOOD, "a part's kind from its own table")
	assert_almost_eq(query.fall_out_height(), TestPlaceMaker.FALL_OUT, 0.0001)
	registry.registrar().remove_part(TestPlaceMaker.PART_ID)


# Criterion 4 ---------------------------------------------------------------------------------

func test_room_sound_is_the_rooms_baked_id_once_played() -> void:
	# Arrange
	_enter_test_place(_place.manifest, _place_node(false))
	var sounds: RoomSounds = _ledger.room_sound_view()
	var in_hall: Vector3 = Vector3(10.0, 0.0, 10.0)
	var in_yard: Vector3 = Vector3(10.0, 0.0, 50.0)
	var in_no_box: Vector3 = Vector3(10.0, 0.0, 36.0)
	_ledger.done = true
	# Assert: not played
	assert_eq(sounds.room_sound_at(in_hall), &"", "before played, the hall gives nothing (Validation 15b)")
	# Act
	_ledger.played = true
	# Assert
	assert_eq(sounds.room_sound_at(in_hall), TestPlaceMaker.HALL_SOUND, "the hall's baked id")
	assert_eq(sounds.room_sound_at(in_yard), &"", "the yard declares none")
	assert_eq(sounds.room_sound_at(in_no_box), &"", "in no box")
	assert_eq(sounds.room_sound_at(Vector3(200.0, 0.0, 10.0)), &"", "outside every cell")


func test_a_thousand_calls_of_each_view_allocate_nothing() -> void:
	# Arrange
	var made: Array[RID] = _enter_test_place(_place.manifest, _place_node(true))
	_ledger.done = true
	_ledger.played = true
	var sink: int = _view_round(made[1])
	var memory_before: int = OS.get_static_memory_usage()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	# Act
	for i: int in CALLS:
		sink += _view_round(made[1])
	# Assert
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT) - objects_before, 0.0, "objects made")
	assert_eq(OS.get_static_memory_usage() - memory_before, 0, "bytes allocated")
	assert_eq(sink, (CALLS + 1) * 6, "every answer as expected")


func _view_round(body: RID) -> int:
	var right: int = 0
	if _ledger.ground_view().ground_kind(body, 0) == TestPlaceMaker.STONE:
		right += 1
	if _ledger.ground_view().fall_out_height() == TestPlaceMaker.FALL_OUT:
		right += 1
	if _ledger.chunk_light_view().chunk_light(body) != null:
		right += 1
	if _ledger.render_view().manifest() != null:
		right += 1
	if _ledger.render_view().room_at(Vector3(10.0, 0.0, 10.0)) == 0:
		right += 1
	if _ledger.room_sound_view().room_sound_at(Vector3(10.0, 0.0, 10.0)) == TestPlaceMaker.HALL_SOUND:
		right += 1
	return right
