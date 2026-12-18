## Scenes built in memory for the place budgets' tests (place pipeline story 039, lead ruling 3):
## one of many separate meshes (a draw call each) and one of a single dense mesh (many primitives),
## both standing whole in the view of a camera at the origin looking down -Z with a field of 75
## degrees. Never saved: a fixture over a budget is no baked output.
##
## Example:
## [codeblock]
## var over: Node3D = BudgetFixtures.many_meshes(budgets.draw_calls_max + 1)
## viewport.add_child(over)
## [/codeblock]
class_name BudgetFixtures
extends RefCounted

## How far down -Z the fixtures stand, and the square they fill there, metres.
const DISTANCE: float = 10.0
const SPAN: float = 6.0
## Meshes a row of `many_meshes`.
const ROW: int = 40


## A node of `count` mesh instances, each its own mesh of one triangle, in rows across the view.
static func many_meshes(count: int) -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = &"ManyMeshes"
	var step: float = SPAN / ROW
	for i: int in count:
		var at: Vector3 = Vector3((i % ROW) * step - SPAN * 0.5, (i / ROW) * step - SPAN * 0.5, -DISTANCE)
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3(0.0, step * 0.8, 0.0), Vector3(step * 0.8, 0.0, 0.0)])
		var mesh: ArrayMesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.mesh = mesh
		instance.position = at
		holder.add_child(instance)
	return holder


## A node of one mesh instance whose one surface holds at least `triangles` triangles: a square
## grid across the view, facing the camera.
static func dense_mesh(triangles: int) -> Node3D:
	var side: int = ceili(sqrt(triangles / 2.0))
	var vertices: PackedVector3Array = PackedVector3Array()
	var indices: PackedInt32Array = PackedInt32Array()
	var step: float = SPAN / side
	for y: int in side + 1:
		for x: int in side + 1:
			vertices.append(Vector3(x * step - SPAN * 0.5, y * step - SPAN * 0.5, -DISTANCE))
	for y: int in side:
		for x: int in side:
			var corner: int = y * (side + 1) + x
			indices.append_array(PackedInt32Array([corner, corner + side + 1, corner + 1,
					corner + 1, corner + side + 1, corner + side + 2]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	var holder: Node3D = Node3D.new()
	holder.name = &"DenseMesh"
	holder.add_child(instance)
	return holder


## A far scene as the bake saves one: a root named as the far picture's layers are, holding
## `layers` plain meshes of one triangle each, far down -Z.
static func far_scene(layers: int) -> PackedScene:
	var root: Node3D = Node3D.new()
	root.name = FarPicture.LAYERS_NAME
	for i: int in layers:
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-50.0, 0.0, 0.0), Vector3(0.0, 50.0, 0.0), Vector3(50.0, 0.0, 0.0)])
		var mesh: ArrayMesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.name = StringName("layer_%d" % i)
		instance.mesh = mesh
		instance.position = Vector3(0.0, 0.0, -500.0 - 100.0 * i)
		root.add_child(instance)
		instance.owner = root
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene
