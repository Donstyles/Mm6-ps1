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
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			instance.mesh = mesh
			body.add_child(instance)
			instance.owner = town
		for chunk: CellChunk in cell.chunks:
			var shape: CollisionShape3D = CollisionShape3D.new()
			var source: ConcavePolygonShape3D = load(folder.path_join(chunk.path.get_file()))
			shape.shape = source.duplicate()
			body.add_child(shape)
			shape.owner = town
		src.free()
	var scene: PackedScene = PackedScene.new()
	var result: Error = scene.pack(town)
	if result == OK:
		result = ResourceSaver.save(scene, OUTPUT, ResourceSaver.FLAG_COMPRESS)
	print("Market scene: ", error_string(result), " (", manifest.cells.size(), " cells)")
	town.free()
	quit(0 if result == OK else 1)
