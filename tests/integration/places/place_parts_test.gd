## Place pipeline story 014: a part between `part` and `end_part` is baked where it stands as its
## own scene (`parts/<file>.scn`) and collision shape (`parts/<file>.shape.res`), `<file>` its id
## after the place's name with each `/` as `__`; its triangles are in no cell mesh, chunk or
## navigation mesh; a mover casts the engine's shadow and a baked part does not; a travelling part
## carries 0 in `CUSTOM0.gba` and the instance-uniform shader variant; its shape, made a server
## static body, is hit from six sides and gives its id through the registry; a simpler shape
## 0.05 m too small fails; a part face of a `cannot_stand` or `wade` kind fails the bake
## (ADR-0001 Decisions 7, 8 and 14; ADR-0002 Decision 6; ADR-0010 Decision 6).
##
## The criteria on the written files bake the fixture court in a second engine process, as
## `place_collision_test.gd` does; the shape and kind criteria build in memory and cast in a
## scratch `World3D` whose bodies are freed in `after_each`.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
const CELL_SIZE: float = 64.0
const OUT: String = "user://place_parts"
const SOURCES: String = "res://tests/fixtures/places/fixture_court"
const LIMIT_SECONDS: String = "120"
## The fixture court's one part, the east lift's cage, and where it stands (`place.gd`).
const CAGE_ID: StringName = &"fixture_court/lift/east/cage"
const CAGE_FILE: String = "lift__east__cage"
const CAGE_LO: Vector3 = Vector3(30, 0, -2)
const CAGE_HI: Vector3 = Vector3(32, 2.5, 0)
## Positions compared to this.
const NEAR: float = 1e-4
## The in-memory part's place name and id.
const PLACE: String = "test"
const PART_ID: StringName = &"test/lift/cage"
## The ground kinds a part refuses, as the shipped file marks them (`wade`, `cannot_stand`).
const REFUSED: Array[StringName] = [&"wade", &"deep_water"]

var _world: World3D = null
var _bodies: Array[RID] = []
var _keep: Array[Resource] = []


func after_each() -> void:
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()
	_keep.clear()
	_world = null
	_remove(OUT)


# --- criterion 1: left out of the cell, its own files ---------------------------------------------

func test_a_parts_triangles_are_in_no_cell_mesh_chunk_or_navigation_mesh() -> void:
	var run: Dictionary = _bake("court", [])
	var manifest: PlaceManifest = run["manifest"]
	if manifest == null:
		return
	var inside: Array[String] = []
	var drawn: int = 0
	for cell: PlaceCell in manifest.cells:
		for p: Vector3 in _scene_vertices(cell.scene_path):
			drawn += 1
			if _in_cage(p, 0.01):
				inside.append("%s mesh %s" % [cell.cell_id, p])
		for chunk: CellChunk in cell.chunks:
			var shape: ConcavePolygonShape3D = ResourceLoader.load(chunk.path, "", ResourceLoader.CACHE_MODE_IGNORE)
			for p: Vector3 in shape.get_faces():
				if _in_cage(p, 0.01):
					inside.append("%s chunk %s" % [cell.cell_id, p])
		for path: String in cell.nav_paths:
			var nav: NavigationMesh = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
			for p: Vector3 in nav.get_vertices():
				if _in_cage(p, 0.5):
					inside.append("%s nav %s" % [cell.cell_id, p])
	assert_true(drawn > 0, "the cells draw vertices: %d" % drawn)
	assert_eq(inside.slice(0, 5), [] as Array[String], "no cell vertex above the floor in the cage's square (%d)" % inside.size())


func test_a_part_has_its_scene_and_shape_named_by_its_id_in_its_own_space_with_its_kinds_and_box() -> void:
	var run: Dictionary = _bake("court", [])
	var manifest: PlaceManifest = run["manifest"]
	if manifest == null:
		return
	assert_eq(manifest.parts.size(), 1, "one part")
	var part: PlacePart = manifest.parts[0]
	assert_eq(part.id, CAGE_ID, "the cage")
	assert_eq(part.scene_path, _out("court") + "/parts/%s.scn" % CAGE_FILE, "its scene's path")
	assert_eq(part.shape_path, _out("court") + "/parts/%s.shape.res" % CAGE_FILE, "its shape's path")
	assert_true(FileAccess.file_exists(part.scene_path), "the scene is written")
	assert_true(FileAccess.file_exists(part.shape_path), "the shape is written")
	var origin: Vector3 = Vector3((CAGE_LO.x + CAGE_HI.x) * 0.5, CAGE_LO.y, (CAGE_LO.z + CAGE_HI.z) * 0.5)
	assert_eq(part.rest_transform.basis, Basis.IDENTITY, "rest: no turn")
	assert_true(part.rest_transform.origin.distance_to(origin) < NEAR, "rest at the box's bottom centre: %s" % part.rest_transform.origin)
	var box: AABB = AABB(CAGE_LO - origin, CAGE_HI - CAGE_LO)
	assert_true(_box_near(part.local_box, box), "the part's box in its own frame: %s" % part.local_box)

	var shape: ConcavePolygonShape3D = ResourceLoader.load(part.shape_path, "", ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
	if not assert_not_null(shape, "a ConcavePolygonShape3D"):
		return
	assert_true(shape.backface_collision, "backface_collision on")
	assert_eq(StringName(shape.get_meta(&"part_id", &"")), CAGE_ID, "the id in its metadata")
	var faces: PackedVector3Array = shape.get_faces()
	assert_true(faces.size() >= 36, "the box's faces at least: %d" % (faces.size() / 3))
	var outside: int = 0
	for p: Vector3 in faces:
		outside += 0 if box.grow(NEAR).has_point(p) else 1
	assert_eq(outside, 0, "every face in the part's own frame")
	assert_eq(part.ground_kinds, [&"stone"] as Array[StringName], "its kinds")
	assert_eq(part.ground_face_ends, PackedInt32Array([faces.size() / 3]), "one run over every face")

	var vertices: PackedVector3Array = _scene_vertices(part.scene_path)
	assert_true(vertices.size() > 0, "the scene draws")
	var stray: int = 0
	for p: Vector3 in vertices:
		stray += 0 if box.grow(NEAR).has_point(p) else 1
	assert_eq(stray, 0, "every picture vertex in the part's own frame")


func test_two_ids_giving_one_file_name_fail_naming_both() -> void:
	var one: PlacePart = PlacePart.new()
	one.id = &"test/a__b"
	var two: PlacePart = PlacePart.new()
	two.id = &"test/a/b"
	var other: PlacePart = PlacePart.new()
	other.id = &"test/a/c"

	var lines: PackedStringArray = PlacePartBake.check_names(PLACE, [one, two, other] as Array[PlacePart])

	assert_eq(PlacePartBake.file_name(PLACE, &"test/gorge/lift/east"), "gorge__lift__east", "after the place, / as __")
	assert_eq(lines.size(), 1, "one fault: %s" % lines)
	if lines.size() == 1:
		assert_true(lines[0].contains("test/a__b") and lines[0].contains("test/a/b") and lines[0].contains("a__b"),
				"naming both ids and the name: %s" % lines[0])


func test_the_bake_refuses_a_part_with_no_files() -> void:
	var manifest: PlaceManifest = PlaceManifest.new()
	var good: PlacePart = PlacePart.new()
	good.id = &"test/good"
	good.scene_path = "user://x/parts/good.scn"
	good.shape_path = "user://x/parts/good.shape.res"
	var bare: PlacePart = PlacePart.new()
	bare.id = &"test/bare"
	manifest.parts = [good, bare] as Array[PlacePart]

	var lines: PackedStringArray = PlaceBake.check_part_files(manifest)

	assert_eq(lines.size(), 1, "one refusal: %s" % lines)
	if lines.size() == 1:
		assert_true(lines[0].contains("test/bare"), "naming the part: %s" % lines[0])


func test_the_same_sources_baked_twice_give_the_same_part_shape_picture_and_record() -> void:
	var first: Dictionary = _bake("first", [])
	var second: Dictionary = _bake("second", [])
	if first["manifest"] == null or second["manifest"] == null:
		return
	var a: PlacePart = (first["manifest"] as PlaceManifest).parts[0]
	var b: PlacePart = (second["manifest"] as PlaceManifest).parts[0]
	var shape_a: ConcavePolygonShape3D = ResourceLoader.load(a.shape_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	var shape_b: ConcavePolygonShape3D = ResourceLoader.load(b.shape_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	assert_true(shape_a.get_faces().size() > 0, "the shape has faces")
	assert_eq(shape_a.get_faces(), shape_b.get_faces(), "the same faces in the same order")
	assert_eq(a.rest_transform, b.rest_transform, "the same rest")
	assert_eq(a.local_box, b.local_box, "the same box")
	assert_eq(a.ground_face_ends, b.ground_face_ends, "the same kind runs")
	var meshes_a: Array[MeshInstance3D] = _scene_meshes(a.scene_path)
	var meshes_b: Array[MeshInstance3D] = _scene_meshes(b.scene_path)
	assert_eq(meshes_a.size(), meshes_b.size(), "as many meshes")
	for m: int in mini(meshes_a.size(), meshes_b.size()):
		var arrays_a: Array = meshes_a[m].mesh.surface_get_arrays(0)
		var arrays_b: Array = meshes_b[m].mesh.surface_get_arrays(0)
		for channel: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_INDEX]:
			assert_eq(arrays_a[channel], arrays_b[channel], "mesh %d, channel %d the same" % [m, channel])


# --- criterion 2: two styles; travelling --------------------------------------------------------

func test_a_mover_casts_and_a_baked_travelling_part_does_not_with_0_haze_the_travels_shader_and_its_start_room() -> void:
	var mover_run: Dictionary = _bake("mover", [])
	var baked_run: Dictionary = _bake("baked", ["--script", SOURCES + "/place_cage_baked.gd"])
	var mover: PlaceManifest = mover_run["manifest"]
	var baked: PlaceManifest = baked_run["manifest"]
	if mover == null or baked == null:
		return
	assert_eq(mover.parts[0].style, PlacePart.Style.MOVER, "the cage is a mover")
	assert_eq(baked.parts[0].style, PlacePart.Style.BAKED, "the variant's cage is baked")
	assert_true(baked.parts[0].travels, "and travels")
	assert_eq(baked.parts[0].start_room, 0, "its start room in the manifest: the court")

	var mover_meshes: Array[MeshInstance3D] = _scene_meshes(mover.parts[0].scene_path)
	var baked_meshes: Array[MeshInstance3D] = _scene_meshes(baked.parts[0].scene_path)
	assert_true(not mover_meshes.is_empty() and not baked_meshes.is_empty(), "both scenes draw")
	for mi: MeshInstance3D in mover_meshes:
		assert_eq(mi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "a mover casts: %s" % mi.name)
		var material: ShaderMaterial = mi.mesh.surface_get_material(0) as ShaderMaterial
		assert_eq(material.resource_path, _out("mover") + "/materials/spatial_env_baked.tres", "a staying part shares the cells' material")
		assert_true(_haze_sum(mi) > 0.0, "a staying part carries its room's haze colour")
		assert_true(_keeps(mi).size() > 0 and not _keeps(mi).has(0.0), "a staying part carries its corners' sun_keep in CUSTOM1 (story 079)")
	for mi: MeshInstance3D in baked_meshes:
		assert_eq(mi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "a baked part casts none: %s" % mi.name)
		assert_eq(_haze_sum(mi), 0.0, "a travelling part carries 0 in CUSTOM0.gba")
		var keeps: PackedFloat32Array = _keeps(mi)
		assert_true(keeps.size() > 0, "a travelling part's grounded surface carries CUSTOM1 (story 079)")
		for value: float in keeps:
			assert_eq(value, 0.0, "a travelling part writes 0 in CUSTOM1: the shader takes shadow_keep")
		var material: ShaderMaterial = mi.mesh.surface_get_material(0) as ShaderMaterial
		if not assert_not_null(material, "a shader material"):
			continue
		assert_eq(material.resource_path, _out("baked") + "/parts/materials/spatial_env_baked__travels.tres", "the variant's material")
		assert_eq(material.shader.resource_path, _out("baked") + "/parts/materials/spatial_env_baked__travels.gdshader", "the variant's shader")
		assert_true(material.shader.code.contains("#define HAZE_FROM_INSTANCE"), "it reads the instance uniform")
		assert_false(material.shader.code.contains("#define HAZE_FROM_VERTEX"), "and not the vertex colour")


# --- criterion 3: the shape as a server body; a simpler shape -----------------------------------

func test_the_parts_shape_made_a_static_body_is_hit_from_six_sides_gives_its_id_by_rid_and_is_hit_at_its_new_place() -> void:
	var made: PlacePartBake = _part_bake(&"stone")
	assert_eq(made.errors, PackedStringArray(), "no faults")
	var shape: ConcavePolygonShape3D = made.shapes[0]
	var part: PlacePart = made.parts[0]
	_world = World3D.new()
	var body: RID = _server_body(shape, part.rest_transform)
	var registry: MoverRegistry = MoverRegistry.new(ClockView.new(), 4.0, Log.new(RecordingLogSink.new()))
	registry.registrar().add_part(part.id, body, part.rest_transform, part.local_box)
	var centre: Vector3 = part.rest_transform * part.local_box.get_center()
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_world.space)

	var named: Array[StringName] = []
	for axis: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]:
		var hit: Dictionary = state.intersect_ray(PhysicsRayQueryParameters3D.create(centre + axis * 5.0, centre))
		assert_false(hit.is_empty(), "a ray from %s hits it in the same call" % axis)
		if not hit.is_empty():
			named.append(registry.part_of(hit["rid"]))
	assert_eq(named, [PART_ID, PART_ID, PART_ID, PART_ID, PART_ID, PART_ID] as Array[StringName], "each rid gives the id")

	var moved: Transform3D = part.rest_transform.translated(Vector3(0, 5, 0))
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, moved)
	var top: Dictionary = state.intersect_ray(PhysicsRayQueryParameters3D.create(centre + Vector3(0, 20, 0), centre))
	assert_false(top.is_empty(), "a ray down hits it at its new place")
	if not top.is_empty():
		assert_almost_eq((top["position"] as Vector3).y, 7.5, 0.01, "its top, 5 m up")
	var old: Dictionary = state.intersect_ray(PhysicsRayQueryParameters3D.create(centre + Vector3(5, 0, 0), centre))
	assert_true(old.is_empty(), "and not at its old place")


func test_a_simpler_shape_0_05_m_too_small_fails_and_one_the_same_size_passes() -> void:
	var made: PlacePartBake = _part_bake(&"stone")
	var box: AABB = made.parts[0].local_box
	_world = World3D.new()

	var small: PackedStringArray = made.check_simpler(0, _convex(box.grow(-0.05)), _world.space)
	var same: PackedStringArray = made.check_simpler(0, _convex(box), _world.space)
	made.simpler[PART_ID] = _convex(box.grow(-0.05))
	made.check_simpler_shapes(_world.space)

	assert_true(small.size() > 0, "0.05 m too small fails")
	if small.size() > 0:
		assert_true(small[0].contains(String(PART_ID)) and small[0].contains("simpler shape"), "naming the part: %s" % small[0])
	assert_eq(same, PackedStringArray(), "the same box passes")
	assert_true(made.errors.size() > 0, "given to the bake, the small one fails it: %s" % made.errors)
	assert_true(made.shapes[0] is ConcavePolygonShape3D, "and the full shape is kept")


# --- criterion 4: a part's kinds ----------------------------------------------------------------

func test_a_part_face_of_a_wade_or_cannot_stand_kind_fails_naming_the_part_and_the_call() -> void:
	for kind: StringName in REFUSED:
		var made: PlacePartBake = _part_bake(kind)

		assert_eq(made.errors.size(), 1, "%s: one fault: %s" % [kind, made.errors])
		if made.errors.size() == 1:
			var line: String = made.errors[0]
			assert_true(line.contains(String(PART_ID)) and line.contains("box #1") and line.contains(String(kind)),
					"%s: naming the part, the call and the kind: %s" % [kind, line])
	assert_eq(_part_bake(&"wood").errors, PackedStringArray(), "a plain kind passes")


func test_the_bake_fails_a_part_built_on_wade_ground() -> void:
	var run: Dictionary = _bake("wade", ["--script", SOURCES + "/place_cage_wade.gd"], false)

	assert_eq(run["code"], 1, "the bake fails")
	var named: bool = false
	for line: String in run["lines"]:
		named = named or (line.contains(String(CAGE_ID)) and line.contains("wade"))
	assert_true(named, "naming the part and the kind:\n" + "\n".join(run["lines"] as Array[String]))


# --- helpers --------------------------------------------------------------------------------------

## The packed `sun_keep` of `mi`'s surface (`CUSTOM1`, story 079); empty when it carries none.
func _keeps(mi: MeshInstance3D) -> PackedFloat32Array:
	var arrays: Array = mi.mesh.surface_get_arrays(0)
	return arrays[Mesh.ARRAY_CUSTOM1] if arrays[Mesh.ARRAY_CUSTOM1] != null else PackedFloat32Array()

## A part box (2 by 2.5 by 2 m at (10, 0, 10)) built under `kind`, welded, cut, and its shape made.
func _part_bake(kind: StringName) -> PlacePartBake:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"hall", [AABB(Vector3(-5, -5, -5), Vector3(40, 20, 40))] as Array[AABB])
	builder.ground(&"stone")
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(20, 0, 0), Vector3(20, 0, 20), Vector3(0, 0, 20), Vector3.UP)
	builder.ground(kind)
	builder.part(String(PART_ID), &"lift_cage")
	builder.box(SHADER, Vector3(10, 0, 10), Vector3(12, 2.5, 12), true, 0.0)
	builder.end_part()
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var made: PlacePartBake = PlacePartBake.new(PLACE, builder.parts(), builder.triangles(),
			PlaceBuilderFixtures.ground_kinds(), REFUSED)
	made.build_shapes(mesh)
	return made


## A convex shape of the corners of `box`, no margin.
func _convex(box: AABB) -> ConvexPolygonShape3D:
	var points: PackedVector3Array = PackedVector3Array()
	for i: int in 8:
		points.append(box.get_endpoint(i))
	var shape: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
	shape.points = points
	_keep.append(shape)
	return shape


## The loader's body for a part, as ADR-0001's snippet makes it; freed in `after_each`.
func _server_body(shape: Shape3D, xform: Transform3D) -> RID:
	_keep.append(shape)
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, xform)
	PhysicsServer3D.body_set_space(body, _world.space)
	_bodies.append(body)
	return body


## True when `p` is inside the cage's square in plan and more than `above` over its floor.
func _in_cage(p: Vector3, above: float) -> bool:
	return p.x > CAGE_LO.x + NEAR and p.x < CAGE_HI.x - NEAR and p.z > CAGE_LO.z + NEAR and p.z < CAGE_HI.z - NEAR \
			and p.y > CAGE_LO.y + above


func _box_near(a: AABB, b: AABB) -> bool:
	return a.position.distance_to(b.position) < NEAR and a.size.distance_to(b.size) < NEAR


## Every vertex of every mesh in the scene at `path`.
func _scene_vertices(path: String) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for mi: MeshInstance3D in _scene_meshes(path):
		out.append_array(mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	return out


## The meshes of the scene at `path`, instanced once; the root is kept until `after_each`.
func _scene_meshes(path: String) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	var scene: PackedScene = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	if scene == null:
		return out
	var root: Node = scene.instantiate()
	_keep.append(_NodeHolder.new(root))
	for child: Node in root.get_children():
		if child is MeshInstance3D:
			out.append(child as MeshInstance3D)
	return out


## The sum of `CUSTOM0.gba` over every vertex of `mi`'s surface.
func _haze_sum(mi: MeshInstance3D) -> float:
	var custom: PackedFloat32Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
	var sum: float = 0.0
	for v: int in custom.size() / 4:
		sum += custom[v * 4 + 1] + custom[v * 4 + 2] + custom[v * 4 + 3]
	return sum


func _out(run_name: String) -> String:
	return OUT + "/" + run_name


## Bakes the fixture court to `user://place_parts/<run_name>` with `extra` arguments; returns
## `{"code": int, "lines": Array[String], "manifest": PlaceManifest or null}`. When `must_pass`,
## a failed bake fails the test with its lines.
func _bake(run_name: String, extra: Array[String], must_pass: bool = true) -> Dictionary:
	var args: Array[String] = [LIMIT_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", _out(run_name)]
	args.append_array(extra)
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	var manifest: PlaceManifest = null
	if must_pass:
		assert_eq(code, 0, "the bake passes:\n" + "\n".join(lines))
		var path: String = _out(run_name) + "/manifest.res"
		if code == 0 and FileAccess.file_exists(path):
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


## Holds an instanced scene's root and frees it when the test lets it go.
class _NodeHolder:
	extends Resource

	var _node: Node

	func _init(node: Node) -> void:
		_node = node

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE and is_instance_valid(_node):
			_node.free()
