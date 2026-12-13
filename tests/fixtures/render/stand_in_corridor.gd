## The picture test's first stand-in view (period rendering story 013; ADR-0002 Validation 1: the
## light spike's corridor stands in until the production gorge exists). Hand-built, no prototype
## file copied: a 3 m wide, 3 m high, 12 m long corridor with a tiled floor, two shaded walls, a
## ceiling and an end wall, a box caster on the floor, and a flat patch quad 2 m ahead covering
## just over 1% of a 960 by 540 picture (the selfcheck's planted change moves its colour). Every
## vertex carries a display colour and `CUSTOM0` (haze colour in .gba, the bake's layout).
## A view script in `tests/picture/views/` extends this file; `build` adds a camera and the mesh.
extends RefCounted

const SHADER: String = "res://tests/fixtures/render/spatial_test_vertex_colour.gdshader"
const EYE: Vector3 = Vector3(0.0, 1.6, 0.0)
const HALF_WIDTH: float = 1.5
const HEIGHT: float = 3.0
const LENGTH: int = 12
## The patch quad: 0.42 m square, 2 m ahead (about 74 by 74 pixels of 960 by 540 at 75 degrees).
const PATCH_SIDE: float = 0.42
const PATCH_AT: Vector3 = Vector3(-0.55, 1.6, -2.0)
const PATCH_RGB8: Vector3i = Vector3i(140, 120, 90)
## The look test's near haze tone, written into CUSTOM0.gba as the bake would.
const HAZE_RGB: Vector3 = Vector3(0.690, 0.715, 0.655)

## Steps (in 255) added to the patch's colour; 0 in the kept view, 20 in the planted one.
var patch_shift: int = 0

var _verts: PackedVector3Array = PackedVector3Array()
var _colours: PackedColorArray = PackedColorArray()
var _custom: PackedFloat32Array = PackedFloat32Array()
var _indices: PackedInt32Array = PackedInt32Array()
var _normals: PackedVector3Array = PackedVector3Array()


## Adds the view's camera (made current) and its geometry under `into`.
func build(into: Node) -> void:
	var camera: Camera3D = Camera3D.new()
	camera.position = EYE
	camera.fov = 75.0
	camera.near = 0.05
	camera.far = 100.0
	camera.current = true
	into.add_child(camera)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = _mesh()
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(SHADER) as Shader
	body.material_override = material
	into.add_child(body)


func _mesh() -> ArrayMesh:
	for z: int in LENGTH:
		for x: int in 3:
			var c: Color = Color8(130, 115, 85) if (x + z) % 2 == 0 else Color8(90, 80, 60)
			var x0: float = -HALF_WIDTH + x
			_quad(Vector3(x0, 0, -z), Vector3(x0 + 1, 0, -z), Vector3(x0 + 1, 0, -z - 1), Vector3(x0, 0, -z - 1), c, c)
	for z: int in range(0, LENGTH, 2):
		var shade: int = z * 6
		_quad(Vector3(-HALF_WIDTH, 0, -z), Vector3(-HALF_WIDTH, 0, -z - 2), Vector3(-HALF_WIDTH, HEIGHT, -z - 2),
				Vector3(-HALF_WIDTH, HEIGHT, -z), Color8(70 + shade, 90, 110), Color8(150, 170 - shade, 190))
		_quad(Vector3(HALF_WIDTH, 0, -z), Vector3(HALF_WIDTH, 0, -z - 2), Vector3(HALF_WIDTH, HEIGHT, -z - 2),
				Vector3(HALF_WIDTH, HEIGHT, -z), Color8(110, 80 + shade, 60), Color8(200 - shade, 160, 120))
	var top: Color = Color8(40, 40, 52)
	_quad(Vector3(-HALF_WIDTH, HEIGHT, 0), Vector3(HALF_WIDTH, HEIGHT, 0), Vector3(HALF_WIDTH, HEIGHT, -LENGTH),
			Vector3(-HALF_WIDTH, HEIGHT, -LENGTH), top, Color8(70, 70, 90))
	_quad(Vector3(-HALF_WIDTH, 0, -LENGTH), Vector3(HALF_WIDTH, 0, -LENGTH), Vector3(HALF_WIDTH, HEIGHT, -LENGTH),
			Vector3(-HALF_WIDTH, HEIGHT, -LENGTH), Color8(200, 60, 40), Color8(230, 150, 60))
	_box(Vector3(0.6, 0.4, -6.0), 0.4)
	var p: Color = Color8(PATCH_RGB8.x + patch_shift, PATCH_RGB8.y + patch_shift, PATCH_RGB8.z + patch_shift)
	var h: float = PATCH_SIDE * 0.5
	_quad(PATCH_AT + Vector3(-h, -h, 0), PATCH_AT + Vector3(h, -h, 0), PATCH_AT + Vector3(h, h, 0),
			PATCH_AT + Vector3(-h, h, 0), p, p)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _verts
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colours
	arrays[Mesh.ARRAY_CUSTOM0] = _custom
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
			Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return mesh


# A box of half-size `half` standing at `centre`, each face its own colour.
func _box(centre: Vector3, half: float) -> void:
	var n: Vector3 = centre - Vector3.ONE * half
	var f: Vector3 = centre + Vector3.ONE * half
	_quad(Vector3(n.x, n.y, f.z), Vector3(f.x, n.y, f.z), Vector3(f.x, f.y, f.z), Vector3(n.x, f.y, f.z), Color8(60, 140, 70), Color8(90, 190, 100))
	_quad(Vector3(n.x, n.y, n.z), Vector3(n.x, n.y, f.z), Vector3(n.x, f.y, f.z), Vector3(n.x, f.y, n.z), Color8(40, 100, 50), Color8(60, 130, 70))
	_quad(Vector3(f.x, n.y, f.z), Vector3(f.x, n.y, n.z), Vector3(f.x, f.y, n.z), Vector3(f.x, f.y, f.z), Color8(50, 120, 60), Color8(70, 160, 80))
	_quad(Vector3(n.x, f.y, f.z), Vector3(f.x, f.y, f.z), Vector3(f.x, f.y, n.z), Vector3(n.x, f.y, n.z), Color8(120, 210, 130), Color8(120, 210, 130))


# One quad a, b, c, d (counter-clockwise), bottom edge a-b coloured `low`, top edge c-d `high`.
func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, low: Color, high: Color) -> void:
	var start: int = _verts.size()
	_verts.append_array(PackedVector3Array([a, b, c, d]))
	# The quads wind counter-clockwise, which Godot takes as back faces; with cull_disabled it flips the
	# normal of a back face, so the stored normal points away from the viewer (used by lit shaders only).
	var n: Vector3 = -(b - a).cross(d - a).normalized()
	_normals.append_array(PackedVector3Array([n, n, n, n]))
	_colours.append_array(PackedColorArray([low, low, high, high]))
	for _v: int in 4:
		_custom.append_array(PackedFloat32Array([0.0, HAZE_RGB.x, HAZE_RGB.y, HAZE_RGB.z]))
	_indices.append_array(PackedInt32Array([start, start + 1, start + 2, start, start + 2, start + 3]))
