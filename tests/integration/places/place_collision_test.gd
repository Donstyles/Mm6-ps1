## Place pipeline story 012: a cell's collision is its builder triangles that collide, written in
## chunks of at most `collision_chunk_max` triangles, halved at the median of their middles, each
## triangle once; every shape has `backface_collision` on; each chunk is ordered by ground kind with
## a face-end table and carries `face_light`, 12 bytes a face; each cell with collision has a probe
## that proves it; walkable ground near the place's outer bound must have collision rising outward
## (ADR-0001 Decision 14; ADR-0010 Decisions 1, 7 and 15; ADR-0020 Decision 8).
##
## Most tests build in memory (builder, weld, cut, collision) and cast in a scratch `World3D` whose
## bodies are freed in `after_each`. One test bakes the fixture court in a second engine process,
## as `place_cells_written_test.gd` does, and reads back its chunks, probes and cell scenes.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
const CELL_SIZE: float = 64.0
const CHUNK_MAX: int = 2500
const TRIANGLES_MAX: int = 1000000
const OUT: String = "user://place_collision"
const SOURCES: String = "res://tests/fixtures/places/fixture_court"
const LIMIT_SECONDS: String = "120"
## The party's body (Movement rule 1).
const BODY_RADIUS: float = 0.4
const BODY_HEIGHT: float = 1.8
## A normal toward the caster: its dot with the expected one at least this.
const NORMAL_DOT: float = 0.99

var _world: World3D = null
var _bodies: Array[RID] = []
var _collision: PlaceCollisionBake = null
var _keep: Array[Resource] = []


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()
	_keep.clear()
	_world = null
	_remove(OUT)


# --- chunks -------------------------------------------------------------------------------------

func test_a_cell_of_1000_triangles_with_a_cap_of_100_is_halved_into_chunks_of_at_most_100_each_triangle_once() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	for i: int in 20:
		for k: int in 25:
			_floor(builder, Vector3(1 + i, 0, 1 + k), 1.0)

	var collision: PlaceCollisionBake = _made(builder, 100)

	assert_eq(collision.errors, PackedStringArray(), "no faults")
	assert_eq(collision.triangle_count, 1000, "every triangle collides")
	var ids: PackedInt32Array = collision.chunks_of(Vector2i(0, 0))
	assert_eq(ids.size(), 16, "1,000 halved four times: 16 chunks of 62 or 63")
	var seen: Dictionary[String, int] = {}
	for j: int in ids:
		var chunk: CellChunk = collision.chunks[j]
		var faces: PackedVector3Array = collision.shapes[j].get_faces()
		assert_true(chunk.triangle_count <= 100, "chunk %d holds %d" % [j, chunk.triangle_count])
		assert_eq(faces.size() / 3, chunk.triangle_count, "the shape holds the chunk's faces")
		for f: int in faces.size() / 3:
			var key: String = "%s|%s|%s" % [faces[f * 3], faces[f * 3 + 1], faces[f * 3 + 2]]
			seen[key] = seen.get(key, 0) + 1
	assert_eq(seen.size(), 1000, "every triangle in a chunk")
	assert_eq(seen.values().count(1), 1000, "each once")


func test_a_chunk_over_the_cap_or_a_triangle_missing_or_held_twice_fails_naming_the_cell() -> void:
	var wanted: PackedInt32Array = PackedInt32Array(range(150))
	var over: Array[PackedInt32Array] = [PackedInt32Array(range(101)), PackedInt32Array(range(101, 150))]
	var twice: Array[PackedInt32Array] = [PackedInt32Array(range(100)), PackedInt32Array(range(99, 150))]
	var missing: Array[PackedInt32Array] = [PackedInt32Array(range(100)), PackedInt32Array(range(100, 149))]

	var over_lines: PackedStringArray = PlaceCollisionBake.check_chunks("3_4", over, wanted, 100)
	var twice_lines: PackedStringArray = PlaceCollisionBake.check_chunks("3_4", twice, wanted, 100)
	var missing_lines: PackedStringArray = PlaceCollisionBake.check_chunks("3_4", missing, wanted, 100)

	assert_true(" ".join(over_lines).contains("over the cap") and " ".join(over_lines).contains("3_4"), "%s" % over_lines)
	assert_true(" ".join(twice_lines).contains("more than once"), "%s" % twice_lines)
	assert_true(" ".join(missing_lines).contains("in no chunk"), "%s" % missing_lines)
	assert_eq(PlaceCollisionBake.check_chunks("3_4", [PackedInt32Array(range(100)), PackedInt32Array(range(100, 150))]
			as Array[PackedInt32Array], wanted, 100), PackedStringArray(), "a good split passes")


func test_a_place_over_place_collision_triangles_max_fails_naming_the_count() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	for i: int in 3:
		_floor(builder, Vector3(1 + i, 0, 1), 1.0)

	var collision: PlaceCollisionBake = _made(builder, CHUNK_MAX, 5)

	assert_true(" ".join(collision.errors).contains("place_collision_triangles_max"), "%s" % collision.errors)


func test_cards_sprites_and_part_triangles_are_left_out_of_the_cells_collision() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(1, 0, 1), 2.0)
	builder.quad(SHADER, Vector3(5, 0, 1), Vector3(6, 0, 1), Vector3(6, 0, 2), Vector3(5, 0, 2), Vector3.UP, false)
	builder.sprite(&"spatial_env_sprite", Vector3(8, 1, 1), 1.0)
	builder.part("test/lift/cage", &"lift")
	builder.box(SHADER, Vector3(10, 0, 1), Vector3(11, 1, 2), true, 0.0)
	builder.end_part()

	var collision: PlaceCollisionBake = _made(builder)

	assert_eq(collision.triangle_count, 2, "only the solid floor's two")


# --- both faces collide -------------------------------------------------------------------------

func test_every_shape_loaded_back_has_backface_collision_and_stops_a_ray_and_a_cylinder_from_behind() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(1, 0, 1), 4.0)
	builder.quad(SHADER, Vector3(1, -1, 20), Vector3(5, -1, 20), Vector3(5, 4, 20), Vector3(1, 4, 20), Vector3.BACK)
	builder.quad(SHADER, Vector3(10, 2, 1), Vector3(14, 2, 1), Vector3(14, 2, 5), Vector3(10, 2, 5), Vector3.UP)
	var collision: PlaceCollisionBake = _made(builder)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_world = World3D.new()

	for j: int in collision.shapes.size():
		var path: String = OUT + "/collision_%d.res" % j
		assert_eq(ResourceSaver.save(collision.shapes[j], path), OK, "saved %s" % path)
		var shape: ConcavePolygonShape3D = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
		assert_true(shape.backface_collision, "%s has backface_collision on" % path)
		_add_body(shape, 1)

	# The floor from below, the one-face wall from behind, the deck from below.
	for case: Array in [[Vector3(3, -1, 3), Vector3(0, 1, 0), "floor"], [Vector3(3, 1.5, 18), Vector3(0, 0, 1), "wall"],
			[Vector3(12, 0.5, 3), Vector3(0, 1, 0), "deck"]]:
		var from: Vector3 = case[0]
		var along: Vector3 = case[1]
		var hit: Dictionary = _state().intersect_ray(PhysicsRayQueryParameters3D.create(from, from + along * 3.0))
		assert_false(hit.is_empty(), "a ray from behind the %s is stopped" % case[2])
		if not hit.is_empty():
			assert_true((hit["normal"] as Vector3).dot(-along) >= NORMAL_DOT, "the %s's normal %s is toward the ray" % [case[2], hit["normal"]])
		var start: Vector3 = from - along * (BODY_RADIUS + 1.0 if case[2] == "wall" else BODY_HEIGHT * 0.5 + 0.2)
		var normal: Vector3 = _sweep_normal(start, along * 4.0)
		assert_true(normal.dot(-along) >= NORMAL_DOT, "a cylinder cast at the %s from behind stops, normal %s toward it" % [case[2], normal])


# --- ground kinds and face light ----------------------------------------------------------------

func test_a_ray_at_each_kinds_floor_reads_that_kind_through_the_face_table() -> void:
	var kinds: Array[StringName] = [&"stone", &"grass", &"stone", &"wood"]
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	for i: int in kinds.size():
		builder.ground(kinds[i])
		_floor(builder, Vector3(1 + 2 * i, 0, 1), 1.0)
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)

	var chunk: CellChunk = _collision.chunks[0]
	assert_eq(chunk.ground_kinds, [&"stone", &"grass", &"wood"] as Array[StringName], "one run a kind, in the kinds file's order")
	assert_eq(chunk.ground_face_ends, PackedInt32Array([4, 6, 8]), "the face ends")
	for i: int in kinds.size():
		var at: Vector3 = Vector3(1.5 + 2 * i, 0, 1.5)
		var hit: Dictionary = _state().intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP, at + Vector3.DOWN))
		assert_false(hit.is_empty(), "the ray at floor %d hits" % i)
		if not hit.is_empty():
			assert_eq(chunk.kind_of_face(hit["face_index"]), kinds[i], "floor %d's kind, face %d" % [i, hit["face_index"]])


func test_an_unknown_ground_kind_fails_naming_the_kind_and_the_call() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(1, 0, 1), 1.0)
	builder.triangles()[1].ground_kind = &"lava"

	var collision: PlaceCollisionBake = _made(builder)

	var text: String = " ".join(collision.errors)
	assert_true(text.contains("'lava'") and text.contains("quad #1"), "named: %s" % collision.errors)


func test_face_light_is_12_bytes_a_face_each_corner_its_light_halved_and_s() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(1, 0, 1), 2.0)

	var collision: PlaceCollisionBake = _made(builder)

	var chunk: CellChunk = collision.chunks[0]
	assert_eq(chunk.face_light.size(), 12 * chunk.triangle_count, "12 bytes a face")
	var mesh: BakeMesh = _last_mesh
	for f: int in chunk.triangle_count:
		var t: int = collision.face_triangles[0][f]
		for k: int in 3:
			var i: int = t * 3 + k
			var light: Color = mesh.corner_light(i)
			var want: PackedByteArray = PackedByteArray([roundi(minf(light.r * 0.5, 1.0) * 255.0),
					roundi(minf(light.g * 0.5, 1.0) * 255.0), roundi(minf(light.b * 0.5, 1.0) * 255.0),
					roundi(mesh.corner_share[i] * 255.0)])
			assert_eq(chunk.face_light.slice(f * 12 + k * 4, f * 12 + k * 4 + 4), want, "face %d corner %d" % [f, k])


# --- probes ---------------------------------------------------------------------------------------

func test_a_cells_probe_hits_its_own_body_fails_with_it_left_out_and_passes_with_a_part_across_its_path() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"grass")
	for i: int in 4:
		_floor(builder, Vector3(1 + 4 * i, 0, 1), 4.0)
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	_collision.choose_probes(_world.space)
	var probe: CellProbe = _collision.probes.get(Vector2i(0, 0))
	var own: Array[RID] = _collision.bodies_of(Vector2i(0, 0))

	assert_eq(_collision.errors, PackedStringArray(), "no faults")
	if not assert_not_null(probe, "the cell has a probe"):
		return
	assert_almost_eq(probe.direction.length(), 1.0, 1e-5, "a unit direction")
	assert_eq(PlaceProbes.check(_world.space, probe, own, []), "", "it hits its own body within 0.01 m")
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(0.6, 0.6, 0.6)
	var part: RID = _add_body(box, 2, probe.from + probe.direction * 0.5)
	assert_true(PlaceProbes.check(_world.space, probe, own, []).contains("not one of the cell's"),
			"the part does stand across its path")
	assert_eq(PlaceProbes.check(_world.space, probe, own, [part]), "", "and passes with the part excluded")
	_collision.free_bodies()
	assert_true(PlaceProbes.check(_world.space, probe, own, [part]).contains("missed"), "it fails with its body left out")


func test_a_cell_with_collision_and_no_candidate_triangle_fails_naming_the_cell() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(70, 0, 1), 0.06)
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)

	_collision.choose_probes(_world.space)

	assert_null(_collision.probes.get(Vector2i(1, 0)), "no probe")
	assert_true(" ".join(_collision.errors).contains("1_0") and " ".join(_collision.errors).contains("no probe"),
			"named: %s" % _collision.errors)


# --- the outer bound ------------------------------------------------------------------------------

func test_walkable_ground_within_1_m_of_the_outer_edge_with_nothing_rising_outward_fails_naming_it() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	builder.quad(SHADER, Vector3(0.5, 0, 10), Vector3(6, 0, 10), Vector3(6, 0, 16), Vector3(0.5, 0, 16), Vector3.UP)
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)

	_collision.check_outer_bound(_world.space)

	var text: String = " ".join(_collision.errors)
	assert_true(text.contains("outer bound") and text.contains("west") and text.contains("x = 0") and text.contains("quad #1"),
			"named: %s" % _collision.errors)


func test_a_wall_rising_2_m_at_the_edge_or_a_neighbouring_cell_passes_the_outer_bound() -> void:
	var walled: PlaceBuilder = PlaceBuilderFixtures.builder()
	walled.ground(&"stone")
	walled.quad(SHADER, Vector3(0.5, 0, 10), Vector3(6, 0, 10), Vector3(6, 0, 16), Vector3(0.5, 0, 16), Vector3.UP)
	walled.quad(SHADER, Vector3(0.25, -1, 8), Vector3(0.25, -1, 18), Vector3(0.25, 4, 18), Vector3(0.25, 4, 8), Vector3.RIGHT)
	var joined: PlaceBuilder = PlaceBuilderFixtures.builder()
	joined.ground(&"stone")
	joined.quad(SHADER, Vector3(0.5, 0, 10), Vector3(6, 0, 10), Vector3(6, 0, 16), Vector3(0.5, 0, 16), Vector3.UP)
	joined.quad(SHADER, Vector3(-6, 0, 10), Vector3(-0.5, 0, 10), Vector3(-0.5, 0, 16), Vector3(-6, 0, 16), Vector3.UP)
	_world = World3D.new()

	for builder: PlaceBuilder in [walled, joined]:
		var collision: PlaceCollisionBake = _made(builder)
		collision.add_bodies(_world.space)
		collision.check_outer_bound(_world.space)
		assert_eq(collision.errors, PackedStringArray(), "no fault")
		collision.free_bodies()


# --- the bake -------------------------------------------------------------------------------------

func test_the_fixture_court_bake_writes_chunks_with_backface_face_light_equal_to_picture_vertices_and_passing_probes() -> void:
	var run: Dictionary = _bake()
	var manifest: PlaceManifest = run["manifest"]
	if manifest == null:
		fail("the bake wrote no manifest:\n" + "\n".join(run["lines"] as Array[String]))
		return
	_world = World3D.new()
	var by_cell: Dictionary[String, Array] = {}
	var with_chunks: int = 0
	var mismatches: Array[String] = []
	var corners: int = 0
	for cell: PlaceCell in manifest.cells:
		var picture: Dictionary[String, Array] = _picture_vertices(cell.scene_path)
		var own: Array[RID] = []
		with_chunks += 1 if not cell.chunks.is_empty() else 0
		for n: int in cell.chunks.size():
			var chunk: CellChunk = cell.chunks[n]
			assert_eq(chunk.path, _out() + "/" + cell.cell_id + "/collision_%d.res" % n, "the chunk's path")
			assert_true(chunk.triangle_count <= CHUNK_MAX, "under the cap")
			var shape: ConcavePolygonShape3D = ResourceLoader.load(chunk.path, "", ResourceLoader.CACHE_MODE_IGNORE)
			if not assert_not_null(shape, "%s loads" % chunk.path):
				continue
			assert_true(shape.backface_collision, "%s has backface_collision on" % chunk.path)
			var faces: PackedVector3Array = shape.get_faces()
			assert_eq(faces.size() / 3, chunk.triangle_count, "%s's faces" % chunk.path)
			assert_eq(chunk.face_light.size(), 12 * chunk.triangle_count, "12 bytes a face")
			for i: int in mini(faces.size(), chunk.face_light.size() / 4):
				corners += 1
				var want: PackedByteArray = chunk.face_light.slice(i * 4, i * 4 + 4)
				if not _matches(picture.get(_key(faces[i]), []), want):
					mismatches.append("%s corner %d at %s: %s" % [cell.cell_id, i, faces[i], want])
			own.append(_add_body(shape, 1))
		by_cell[cell.cell_id] = own
		if not cell.chunks.is_empty():
			assert_not_null(cell.probe, "%s has a probe" % cell.cell_id)
	assert_true(with_chunks >= 3, "the court's cells have collision: %d" % with_chunks)
	assert_true(corners > 0, "corners compared")
	assert_eq(mismatches.slice(0, 5), [] as Array[String], "every face_light corner equals its picture vertex (%d of %d differ)" % [mismatches.size(), corners])
	for cell: PlaceCell in manifest.cells:
		if cell.probe != null:
			var own: Array[RID] = []
			own.assign(by_cell[cell.cell_id])
			assert_eq(PlaceProbes.check(_world.space, cell.probe, own, []), "", "%s's probe passes on the loaded chunks" % cell.cell_id)


# --- helpers --------------------------------------------------------------------------------------

var _last_mesh: BakeMesh = null


## Welds, cuts, lights with fixed figures (`s` is (corner % 5) / 4) and builds the collision.
func _made(builder: PlaceBuilder, cap: int = CHUNK_MAX, most: int = TRIANGLES_MAX) -> PlaceCollisionBake:
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	for i: int in count:
		mesh.corner_share[i] = float(i % 5) / 4.0
		mesh.corner_sky[i] = Color(0.21, 0.33, 0.38, 1.0)
		mesh.corner_sun[i] = Color(0.80, 0.76, 0.66, 1.0)
	_last_mesh = mesh
	var collision: PlaceCollisionBake = PlaceCollisionBake.new(CELL_SIZE, cap, most, PlaceBuilderFixtures.ground_kinds())
	collision.build(mesh, triangles)
	return collision


## A square floor `side` on a side from `at`, facing up.
func _floor(builder: PlaceBuilder, at: Vector3, side: float) -> void:
	builder.quad(SHADER, at, at + Vector3(side, 0, 0), at + Vector3(side, 0, side), at + Vector3(0, 0, side), Vector3.UP)


func _state() -> PhysicsDirectSpaceState3D:
	return PhysicsServer3D.space_get_direct_state(_world.space)


## Adds a static body of `shape` on `layer` bits at `origin`; freed in `after_each`.
func _add_body(shape: Shape3D, layer: int, origin: Vector3 = Vector3.ZERO) -> RID:
	_keep.append(shape)
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis.IDENTITY, origin))
	PhysicsServer3D.body_set_collision_layer(body, layer)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, _world.space)
	_bodies.append(body)
	return body


## Casts the party's cylinder, its middle at `start`, by `motion`; returns the rest normal where it
## stops, or zero when it does not.
func _sweep_normal(start: Vector3, motion: Vector3) -> Vector3:
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = BODY_RADIUS
	cylinder.height = BODY_HEIGHT
	var params: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	params.shape = cylinder
	params.transform = Transform3D(Basis.IDENTITY, start)
	params.motion = motion
	params.margin = 0.0
	var cast: PackedFloat32Array = _state().cast_motion(params)
	if cast[0] >= 1.0:
		return Vector3.ZERO
	params.transform = Transform3D(Basis.IDENTITY, start + motion * cast[0])
	params.motion = Vector3.ZERO
	params.margin = 0.01
	var rest: Dictionary = _state().get_rest_info(params)
	return rest.get("normal", Vector3.ZERO)


## Every vertex of the cell scene at `path`, by position key: `[r, g, b, s]` bytes, one a vertex.
func _picture_vertices(path: String) -> Dictionary[String, Array]:
	var out: Dictionary[String, Array] = {}
	var scene: PackedScene = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	if scene == null:
		return out
	var root: Node = scene.instantiate()
	for child: Node in root.get_children():
		var mi: MeshInstance3D = child as MeshInstance3D
		if mi == null:
			continue
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
		for v: int in verts.size():
			var key: String = _key(verts[v])
			if not out.has(key):
				out[key] = []
			out[key].append(PackedByteArray([roundi(colours[v].r * 255.0), roundi(colours[v].g * 255.0),
					roundi(colours[v].b * 255.0), roundi(custom[v * 4] * 255.0)]))
	root.free()
	return out


func _key(p: Vector3) -> String:
	return "%.3f,%.3f,%.3f" % [p.x, p.y, p.z]


## True when one of `found` is within 1 of `want` in every byte.
func _matches(found: Array, want: PackedByteArray) -> bool:
	for bytes: PackedByteArray in found:
		var near: bool = true
		for c: int in 4:
			near = near and absi(bytes[c] - want[c]) <= 1
		if near:
			return true
	return false


func _out() -> String:
	return OUT + "/court"


## Bakes the fixture court to `user://place_collision/court`; returns
## `{"code": int, "lines": Array[String], "manifest": PlaceManifest or null}`.
func _bake() -> Dictionary:
	var args: Array[String] = [LIMIT_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", _out()]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	assert_eq(code, 0, "the bake passes:\n" + "\n".join(lines))
	var path: String = _out() + "/manifest.res"
	var manifest: PlaceManifest = null
	if FileAccess.file_exists(path):
		manifest = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	return {"code": code, "lines": lines, "manifest": manifest}


## Removes the folder at `path` and everything under it, file by file.
func _remove(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_remove(path + "/" + sub)
	for file_name: String in dir.get_files():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + "/" + file_name))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
