## Flatten the town bake into a portable scene. Keep the original drawn faces and
## Jolt collision. Editor-only scripts and absolute paths must not enter the pack.
extends SceneTree

const ROOT: String = "res://assets/baked/hill_town"
const OUTPUT: String = "res://assets/baked/night_market.scn"

func _initialize() -> void:
	var town: Node3D = Node3D.new()
	town.name = "HillTown"
	var manifest: PlaceManifest = load(ROOT + "/manifest.res")
	if manifest == null:
		push_error("Bake hill_town before preparing the market.")
		quit(1)
		return
	for cell: PlaceCell in manifest.cells:
		var folder: String = ROOT.path_join(cell.cell_id)
		var src: Node = load(folder + "/cell.scn").instantiate()
		var body: StaticBody3D = StaticBody3D.new()
		body.name = "Cell_" + cell.cell_id
		town.add_child(body)
		body.owner = town
		for child: MeshInstance3D in src.find_children("*", "MeshInstance3D", true, false):
			var instance: MeshInstance3D = MeshInstance3D.new()
			instance.name = child.name
			instance.transform = child.transform
			var mesh: ArrayMesh = ArrayMesh.new()
			var arrays: Array = child.mesh.surface_get_arrays(0)
			for index: int in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3, Mesh.ARRAY_TANGENT]:
				arrays[index] = null
			if child.get_aabb().position.z<1. and child.transform==Transform3D.IDENTITY:
				arrays[Mesh.ARRAY_VERTEX] = open_crossing(arrays[Mesh.ARRAY_VERTEX])
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			instance.mesh = mesh
			body.add_child(instance)
			instance.owner = town
		for chunk: CellChunk in cell.chunks:
			var shape: CollisionShape3D = CollisionShape3D.new()
			var source: ConcavePolygonShape3D = load(folder.path_join(chunk.path.get_file()))
			var surface: ConcavePolygonShape3D = source.duplicate()
			surface.set_faces(open_crossing(source.get_faces()))
			shape.shape = surface
			body.add_child(shape)
			shape.owner = town
		src.free()
	var scene: PackedScene = PackedScene.new()
	var result: Error = scene.pack(town)
	if result == OK:
		# A playtest can be loading the previous scene while we prepare this one.
		var staged := OUTPUT.get_basename()+".%d.scn" % OS.get_process_id()
		result = ResourceSaver.save(scene, staged, ResourceSaver.FLAG_COMPRESS)
		if result == OK:
			result = DirAccess.rename_absolute(staged,OUTPUT)
		if result != OK and FileAccess.file_exists(staged):
			DirAccess.remove_absolute(staged)
	print("Market scene: ", error_string(result), " (", manifest.cells.size(), " cells)")
	town.free()
	quit(0 if result == OK else 1)

# Hill Town has a six-metre perimeter fence on the north edge. Sink its
# crest under the bridge, identically in the rendered mesh and collision.
func open_crossing(points: PackedVector3Array) -> PackedVector3Array:
	for i: int in points.size():
		var p: Vector3 = points[i]
		if is_equal_approx(p.z,.95) and absf(p.x-93.)<=4. and p.y>25.:
			points[i].y = 20.25
	return points
