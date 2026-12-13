## Place pipeline story 011: each cell of a baked place is written as `<x>_<z>/cell.scn`, a scene
## of meshes only, one a room and shader, every one casting nothing; the cells hold every non-part
## triangle after the splits (the lists rebuilt, story 008 ruling 4); grounded meshes carry normals
## and `CUSTOM0` as RGBA float; two cells using one material and texture name the shared files,
## held once; the report gives bytes per cell (ADR-0001 Decisions 6 step 9 and 7; ADR-0002).
##
## The bake is a second engine process, as in `bake_process_test.gd`, on the fixture court
## (`tests/fixtures/places/fixture_court/`); output goes under the runner's throwaway `user://`
## and is removed after each test. The writer's own rules are `tests/unit/places/place_cell_writer_test.gd`.
## Drafted by the story 010 builder (`production/epics/place-pipeline/drafts/place_cells_written_test.gd.txt`).
extends "res://tests/support/test_case.gd"

const SOURCES: String = "res://tests/fixtures/places/fixture_court"
const OUT: String = "user://place_cells_written"
const LIMIT_SECONDS: String = "120"
const SHADER: StringName = &"spatial_env_baked"
const TILE: String = "res://assets/art/world/tiles/paving.png"


func after_each() -> void:
	_remove(OUT)


func test_every_cell_scene_holds_only_meshes_one_per_room_and_shader_casting_off() -> void:
	var run: Dictionary = _bake("a")
	var manifest: PlaceManifest = run["manifest"]
	if manifest == null:
		fail("the bake wrote no manifest:\n" + "\n".join(run["lines"] as Array[String]))
		return

	assert_true(manifest.cells.size() >= 3, "the court's cells: %d" % manifest.cells.size())
	var meshes: int = 0
	for cell: PlaceCell in manifest.cells:
		assert_eq(cell.scene_path, _out("a") + "/" + cell.cell_id + "/cell.scn", "the cell's scene path")
		assert_not_null(cell.rooms, "%s has its rooms" % cell.cell_id)
		var root: Node = _scene(cell.scene_path)
		if root == null:
			fail("%s: no scene" % cell.cell_id)
			continue
		var seen: Dictionary[String, bool] = {}
		for node: Node in _all(root):
			assert_null(node.get_script(), "%s: no script on %s" % [cell.cell_id, node.name])
			assert_false(node is CollisionObject3D or node is Light3D, "%s: %s is a body or a light" % [cell.cell_id, node.name])
			assert_true(node == root or node is MeshInstance3D, "%s: %s is a mesh" % [cell.cell_id, node.name])
			if node is MeshInstance3D:
				var mi: MeshInstance3D = node
				meshes += 1
				assert_eq(mi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s casts" % mi.name)
				var room: int = mi.get_meta(&"room")
				assert_eq(mi.layers, 1 << (manifest.rooms[room].layer - 1), "%s on its room's light layer" % mi.name)
				var key: String = "%s/%s" % [room, mi.get_meta(&"shader")]
				assert_false(seen.has(key), "one mesh per room and shader: %s twice" % key)
				seen[key] = true
		for path: String in ResourceLoader.get_dependencies(cell.scene_path):
			assert_true(path.contains("/materials/") and path.ends_with(".tres"), "%s names only shared materials: %s" % [cell.cell_id, path])
		var line: int = (run["lines"] as Array[String]).find("Line: cell %s: %d bytes" % [cell.cell_id, FileAccess.get_size(cell.scene_path)])
		assert_true(line >= 0, "the report gives %s's bytes" % cell.cell_id)
		root.free()
	assert_true(meshes >= manifest.cells.size(), "meshes written: %d" % meshes)
	assert_eq(DirAccess.get_files_at(_out("a") + "/materials"), PackedStringArray(["%s.tres" % SHADER]),
			"the court's one material, held once")


func test_the_cells_hold_every_triangle_after_the_splits_with_normals_and_custom0_as_rgba_float() -> void:
	# Story 008 ruling 4: with the cut's stale lists the cells would hold other triangles.
	var run: Dictionary = _bake("b")
	var manifest: PlaceManifest = run["manifest"]
	var data: BakeMeshData = _load(_out("b") + "/bake_mesh.res") as BakeMeshData
	if manifest == null or data == null:
		fail("the bake wrote no manifest or mesh data:\n" + "\n".join(run["lines"] as Array[String]))
		return
	var triangles: int = 0
	var drawn: Dictionary[String, int] = {}
	for cell: PlaceCell in manifest.cells:
		var root: Node = _scene(cell.scene_path)
		for node: Node in _all(root):
			if node is MeshInstance3D:
				var mi: MeshInstance3D = node
				var arrays: Array = mi.mesh.surface_get_arrays(0)
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				triangles += index.size() / 3
				for j: int in index.size() / 3:
					var key: String = _key(verts[index[j * 3]], verts[index[j * 3 + 1]], verts[index[j * 3 + 2]])
					drawn[key] = drawn.get(key, 0) + 1
				var format: int = mi.mesh.surface_get_format(0)
				assert_true(format & Mesh.ARRAY_FORMAT_NORMAL != 0, "%s %s: normals" % [cell.cell_id, mi.name])
				assert_eq((format >> Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) & Mesh.ARRAY_FORMAT_CUSTOM_MASK,
						Mesh.ARRAY_CUSTOM_RGBA_FLOAT, "%s %s: CUSTOM0 RGBA float" % [cell.cell_id, mi.name])
		root.free()
	var parts: int = _reported(run["lines"], "part triangles left out")
	assert_true(parts > 0, "the court's cage is a part, left out: %d triangles" % parts)
	assert_eq(triangles + parts, data.corners.size() / 3, "every triangle is drawn or is a part's")
	var missing: int = 0
	for t: int in data.corners.size() / 3:
		var key: String = _key(data.positions[data.corners[t * 3]], data.positions[data.corners[t * 3 + 1]],
				data.positions[data.corners[t * 3 + 2]])
		if not drawn.has(key) and not _in_cage(data, t):
			missing += 1
	assert_eq(missing, 0, "each bake triangle outside the cage is drawn with its corners in its order")


func test_two_cells_sharing_a_material_and_texture_hold_each_once() -> void:
	var tile: Texture2D = load(TILE) as Texture2D
	var store: PlaceMaterialsStore = PlaceMaterialsStore.new()
	var material: ShaderMaterial = store.material(SHADER, tile)
	var paths: Array[String] = []
	for cell: int in 2:
		var root: Node3D = Node3D.new()
		var mi: MeshInstance3D = MeshInstance3D.new()
		var mesh: ArrayMesh = ArrayMesh.new()
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(cell * 64, 0, 0), Vector3(cell * 64, 0, 1), Vector3(cell * 64 + 1, 0, 0)])
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(0, store.material(SHADER, tile))
		mi.mesh = mesh
		root.add_child(mi)
		mi.owner = root
		var scene: PackedScene = PackedScene.new()
		scene.pack(root)
		root.free()
		paths.append(OUT + "/%d_0/cell.scn" % cell)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(paths[cell].get_base_dir()))
		if cell == 0:
			assert_eq(store.save(OUT), PackedStringArray(), "the materials save")
		assert_eq(ResourceSaver.save(scene, paths[cell]), OK, "cell %d saves" % cell)

	var material_path: String = OUT + "/materials/" + PlaceMaterialsStore.file_name(SHADER, tile)
	assert_eq(material.resource_path, material_path, "the material took its file's path")
	for path: String in paths:
		var deps: PackedStringArray = ResourceLoader.get_dependencies(path)
		assert_eq(deps.size(), 1, "%s names one file: %s" % [path, deps])
		if deps.size() == 1:
			assert_true(deps[0].ends_with(material_path), "the shared material: %s" % deps[0])
	var named: int = 0
	for dep: String in ResourceLoader.get_dependencies(material_path):
		named += 1 if dep.ends_with(TILE) else 0
	assert_eq(named, 1, "the material names the texture once")
	assert_eq(DirAccess.get_files_at(OUT + "/materials").size(), 1, "the materials folder holds one file")
	assert_false(FileAccess.get_file_as_bytes(paths[0]).size() > FileAccess.get_size(TILE), "no texture inside a cell")


# --- helpers ------------------------------------------------------------------------------------

func _out(run_name: String) -> String:
	return OUT + "/" + run_name


## Bakes the fixture court to `user://place_cells_written/<run_name>`; returns
## `{"code": int, "lines": Array[String], "manifest": PlaceManifest or null}`.
func _bake(run_name: String) -> Dictionary:
	var args: Array[String] = [LIMIT_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", _out(run_name)]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	assert_eq(code, 0, "the bake passes:\n" + "\n".join(lines))
	return {"code": code, "lines": lines, "manifest": _load(_out(run_name) + "/manifest.res") as PlaceManifest}


func _load(path: String) -> Resource:
	if not FileAccess.file_exists(path):
		return null
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


func _scene(path: String) -> Node:
	var scene: PackedScene = _load(path) as PackedScene
	return scene.instantiate() if scene != null else null


# True when triangle `t` lies in the fixture's only part, the east lift's cage (x 30 to 32, z -2 to 0).
func _in_cage(data: BakeMeshData, t: int) -> bool:
	var box: AABB = AABB(Vector3(30, 0, -2), Vector3(2, 2.5, 2)).grow(1e-3)
	for k: int in 3:
		if not box.has_point(data.positions[data.corners[t * 3 + k]]):
			return false
	return true


# The number before `what` in the report's `Line: cells: ...` line; -1 when there is none.
func _reported(lines: Array[String], what: String) -> int:
	for line: String in lines:
		if line.begins_with("Line: cells: ") and line.contains(what):
			var before: String = line.get_slice(what, 0).strip_edges()
			return int(before.get_slice(" ", before.get_slice_count(" ") - 1))
	return -1


func _key(a: Vector3, b: Vector3, c: Vector3) -> String:
	return "%s|%s|%s" % [a, b, c]


func _all(node: Node) -> Array[Node]:
	var out: Array[Node] = [node]
	for child: Node in node.get_children():
		out.append_array(_all(child))
	return out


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
