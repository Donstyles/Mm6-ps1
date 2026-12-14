## Builds the test geometry of period rendering story 015 and 016: quads that carry what the real
## bake will carry (ADR-0001 is Blocked, so the fixture writes it): the texture's UV, the bake as
## the vertex colour (light x 2 reads as 1 at 0.5; its alpha, the sun flecks' weight, 0: no leaves
## overhead, so story 021's flecks change none of these pictures), `CUSTOM0` as RGBA float with `s`, the baked
## share of sun, in r and the room's haze colour in gba, and, once `carry_keep` is called, `CUSTOM1`
## as R float with every corner's `sun_keep` packed as the bake packs it (place pipeline story 079;
## without it the mesh carries no CUSTOM1 and the shader takes `shadow_keep`). Not a game class:
## tests preload it.
##
## Example:
## [codeblock]
## var mesh: BakedMesh = BakedMesh.new()
## mesh.floor_quad(-3.0, 3.0, 0.0, -10.0, 0.5, 1.0, Vector3(0.69, 0.715, 0.655))
## var array_mesh: ArrayMesh = mesh.build()
## [/codeblock]
extends RefCounted

## The sun flecks' weight every vertex carries (story 021): none.
const NO_FLECKS: float = 0.0

var _verts: PackedVector3Array = PackedVector3Array()
var _normals: PackedVector3Array = PackedVector3Array()
var _uvs: PackedVector2Array = PackedVector2Array()
var _colours: PackedColorArray = PackedColorArray()
var _custom: PackedFloat32Array = PackedFloat32Array()
var _indices: PackedInt32Array = PackedInt32Array()
## The packed `sun_keep` every corner carries; negative: no CUSTOM1.
var _keep_packed: float = -1.0


## Every corner carries `keep` as its `sun_keep` in `CUSTOM1` (R float, `PlaceSunKeep.pack`: each
## channel rounded to the nearest 1/255 step). Returns the keep as the shader unpacks it.
func carry_keep(keep: Vector3) -> Vector3:
	_keep_packed = PlaceSunKeep.pack(Color(keep.x, keep.y, keep.z, 1.0))
	var unpacked: Color = PlaceSunKeep.unpack(_keep_packed)
	return Vector3(unpacked.r, unpacked.g, unpacked.b)


## A quad a, b, c, d, counter-clockwise seen from the side `normal` points to. `bake_ab` and
## `bake_cd` are the bake (0.5 is none) at the a-b edge and the c-d edge; `sun` is `s` for all four;
## `haze_ab` and `haze_cd` the room's haze colour at the two edges; `uv_scale` repeats the texture.
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3, bake_ab: float, bake_cd: float,
		sun: float, haze_ab: Vector3, haze_cd: Vector3, uv_scale: float = 1.0) -> void:
	var start: int = _verts.size()
	_verts.append_array(PackedVector3Array([a, b, c, d]))
	_normals.append_array(PackedVector3Array([normal, normal, normal, normal]))
	_uvs.append_array(PackedVector2Array([Vector2(0, 0), Vector2(uv_scale, 0), Vector2(uv_scale, uv_scale), Vector2(0, uv_scale)]))
	_colours.append_array(PackedColorArray([Color(bake_ab, bake_ab, bake_ab, NO_FLECKS), Color(bake_ab, bake_ab, bake_ab, NO_FLECKS),
			Color(bake_cd, bake_cd, bake_cd, NO_FLECKS), Color(bake_cd, bake_cd, bake_cd, NO_FLECKS)]))
	_custom.append_array(PackedFloat32Array([sun, haze_ab.x, haze_ab.y, haze_ab.z, sun, haze_ab.x, haze_ab.y, haze_ab.z,
			sun, haze_cd.x, haze_cd.y, haze_cd.z, sun, haze_cd.x, haze_cd.y, haze_cd.z]))
	_indices.append_array(PackedInt32Array([start, start + 2, start + 1, start, start + 3, start + 2]))


## An upward floor quad from x0 to x1 and from z_near to z_far (z_far less than z_near).
func floor_quad(x0: float, x1: float, z_near: float, z_far: float, bake: float, sun: float, haze: Vector3,
		uv_scale: float = 1.0) -> void:
	quad(Vector3(x0, 0, z_near), Vector3(x1, 0, z_near), Vector3(x1, 0, z_far), Vector3(x0, 0, z_far), Vector3.UP,
			bake, bake, sun, haze, haze, uv_scale)


## The mesh of everything added, with `CUSTOM0` as RGBA float (and `CUSTOM1` as R float once
## `carry_keep` was called).
func build() -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _verts
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	arrays[Mesh.ARRAY_COLOR] = _colours
	arrays[Mesh.ARRAY_CUSTOM0] = _custom
	arrays[Mesh.ARRAY_INDEX] = _indices
	var format: int = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	if _keep_packed >= 0.0:
		var keeps: PackedFloat32Array = PackedFloat32Array()
		keeps.resize(_verts.size())
		keeps.fill(_keep_packed)
		arrays[Mesh.ARRAY_CUSTOM1] = keeps
		format |= Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, format)
	return mesh
