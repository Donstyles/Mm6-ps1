## Step 9's writer (ADR-0001 Decisions 6 and 7; ADR-0002's vertex format; ADR-0020 Decision 1;
## place pipeline story 011): turns one cell's triangles of the bake's mesh into a scene of meshes
## only, one `MeshInstance3D` a room, shader and tile. A cell scene holds no script, no physics body, no
## texture and no engine light; its materials are `PlaceMaterialsStore`'s shared files.
##
## **Order.** Meshes go in room number order, then in `PlaceShaderTable`'s order, then by tile
## ("" first), so a cell's meshes for one room are ADR-0020's piece. Each is named
## `room_<n>_<shader>` (with a tile, `room_<n>_<shader>__<tile file>`) and carries the metadata
## `room` (int) and `shader` (StringName), and `tile` (String) when it has one. A tile's material is
## the store's for the shader and that texture (story 018, third rework).
##
## **A mesh.** `cast_shadow` off; `layers` the room's light layer bit (ADR-0002 Decision 12), the
## engine's first layer for a surface with no room or no layer yet. Its one surface:
## - VERTEX: the place's coordinates (every cell packed from one origin);
## - NORMAL: the light bake's smoothed normal at the corner;
## - TEX_UV: the builder triangle's texture coordinates at the corner, barycentric;
## - TEX_UV2: a sprite's corner offsets, barycentric, when the triangles carry them;
## - COLOR: the baked light, linear, halved (the shaders draw `tex x bake x 2`, story 008 ruling 2),
##   each channel clamped to 1; alpha 0 (no sun flecks yet), but on a water surface
##   (`BuilderTriangle.is_water`) with `water_knobs` set, where alpha is the water's cover by the
##   depth under the corner, `PlaceBakeKnobs.water_cover` (story 027's fix, ruling 2), and on a
##   face of falling water or mist (`BuilderTriangle.is_fall`), where it is the face's own cover
##   at the corner (story 030);
## - CUSTOM0, RGBA float: r is `s` (0 on a plain surface), gba the corner's haze colour
##   (`BakeMesh.corner_haze`, story 010 ruling 5);
## - CUSTOM1, R float, on grounded surfaces only: the corner's `sun_keep` packed as three 1/255
##   steps (`PlaceSunKeep.pack`, story 079), 0 where the mesh has none (the shader then takes
##   `shadow_keep`). A plain surface carries no CUSTOM1. Never a byte or half format: under
##   Compatibility on 4.7.2 those reach the shader incomplete;
## - INDEX: the corners in the builder's order, clockwise seen from the front (story 002 ruling 3),
##   one index a distinct corner.
##
## **Packing.** Every surface is read back after it is made. A packing flag that moves a channel
## past its slack (`read_back`) is refused, naming the flag and the channel. With no flag the
## engine still stores normals octahedral and colours in 8 bits (probed on 4.7.2), which is the
## slack's floor. `ARRAY_FLAG_COMPRESS_ATTRIBUTES` moves texture coordinates by about 1 mm on the
## fixture court and is refused, so `PACK_FLAGS` is none.
##
## Part triangles are left out: `PlacePartBake` writes each part as its own scene (story 014).
##
## Example:
## [codeblock]
## var writer: PlaceCellWriter = PlaceCellWriter.new(mesh, triangles, rooms, normals, store)
## var scene: PackedScene = writer.cell_scene(Vector2i(0, 0), lists[Vector2i(0, 0)])
## [/codeblock]
class_name PlaceCellWriter
extends RefCounted

## The packing flags chosen for cell meshes: none (story 011; ADR-0002 Criterion 20).
const PACK_FLAGS: int = 0
## The format every cell surface takes: `CUSTOM0` as RGBA float.
const FORMAT: int = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
## Added on a grounded surface: `CUSTOM1` as R float, the packed `sun_keep` (story 079).
const GROUNDED_FORMAT: int = Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
## How far a channel may move on read-back. Normals: the engine's octahedral packing moves (0, 1, 0)
## by 1.5e-5. Colours: 8 bits. Texture coordinates in metres: 0.1 mm.
## Positions, `CUSTOM0`, `CUSTOM1` and indices: not at all (float32 kept exactly). Colours moved by up to
## 0.99 of a step on the fixture court (4.7.2), so their slack is one step.
const NORMAL_SLACK: float = 1e-3
const COLOUR_SLACK: float = 1.0 / 255.0 + 1e-6
const UV_SLACK: float = 1e-4
const EXACT_SLACK: float = 0.0
## The layers of a mesh with no room or no light layer: the engine's first.
const NO_ROOM_LAYERS: int = 1

## Faults found so far, one line each; the bake fails on any.
var problems: PackedStringArray = PackedStringArray()
## For the report: corners whose light was over 2 in a channel, clamped.
var clipped: int = 0
## For the report: meshes written.
var meshes: int = 0
## For the report: triangles written.
var drawn: int = 0
## For the report: part triangles left out (`PlacePartBake` draws them).
var parts_left: int = 0

## The bake's knobs, whose `water_cover` gives a water surface's corner its alpha by the depth under
## it (story 027's fix, ruling 2); null leaves every alpha 0.
var water_knobs: PlaceBakeKnobs = null

var _mesh: BakeMesh
var _triangles: Array[BuilderTriangle]
var _rooms: Array[RoomInfo]
var _normals: PackedVector3Array
var _store: PlaceMaterialsStore
var _flags: int
var _textures: Dictionary[String, Texture2D] = {}


## A writer for `mesh`, whose triangles came from `triangles` and lie in `rooms`, with one normal a
## corner in `normals` (`corner_normals`), materials from `store` and packing `flags`.
func _init(mesh: BakeMesh, triangles: Array[BuilderTriangle], rooms: Array[RoomInfo],
		normals: PackedVector3Array, store: PlaceMaterialsStore, flags: int = PACK_FLAGS) -> void:
	_mesh = mesh
	_triangles = triangles
	_rooms = rooms
	_normals = normals
	_store = store
	_flags = flags


## Returns each corner's normal: the light bake's smoothed normal when `light` is given, else the
## corner's builder triangle's facing.
static func corner_normals(mesh: BakeMesh, triangles: Array[BuilderTriangle], light: PlaceLightBake) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	out.resize(mesh.corners.size())
	var at_vertex: Dictionary[int, PackedInt32Array] = {}
	if light != null:
		at_vertex = PlaceLightBake.vertex_sources(mesh)
	for i: int in mesh.corners.size():
		var source: int = mesh.sources[i / 3]
		if light != null:
			out[i] = light.normal_at(triangles, at_vertex[mesh.corners[i]], source)
		else:
			var facing: Vector3 = triangles[source].facing()
			out[i] = facing if facing != Vector3.ZERO else Vector3.UP
	return out


## Returns true when `source` is drawn: every builder triangle but a walked-only one (ADR-0001
## Amendment 2026-12-14 (e)), which is in no cell mesh.
static func draws(source: BuilderTriangle) -> bool:
	return not source.walked_only


## Returns the scene of cell `cell` holding triangles `cell_triangles` of the mesh; faults go to
## `problems`.
func cell_scene(cell: Vector2i, cell_triangles: PackedInt32Array) -> PackedScene:
	var root: Node3D = cell_node(cell, cell_triangles)
	var scene: PackedScene = PackedScene.new()
	var packed: Error = scene.pack(root)
	if packed != OK:
		problems.append("cell %s: cannot pack its scene: %s" % [cell_id(cell), error_string(packed)])
	root.free()
	return scene


## Returns the cell's root node, `cell_<x>_<z>`, with its meshes as children it owns. The caller
## frees it.
func cell_node(cell: Vector2i, cell_triangles: PackedInt32Array) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "cell_%s" % cell_id(cell)
	if _mesh.corner_haze.size() != _mesh.corners.size():
		problems.append("cell %s: the corners have no haze colour (step haze_colour has not run)" % cell_id(cell))
		return root
	var groups: Dictionary[Array, PackedInt32Array] = {}
	var order: Array[StringName] = PlaceShaderTable.names()
	var refused: Dictionary[String, bool] = {}
	for t: int in cell_triangles:
		var source: BuilderTriangle = _triangles[_mesh.sources[t]]
		if not draws(source):
			continue
		if source.part >= 0:
			parts_left += 1
			continue
		if not PlaceShaderTable.for_places(source.shader):
			if refused.has(source.call_label()):
				continue
			refused[source.call_label()] = true
			problems.append("cell %s: %s names shader '%s', not a place shader of ADR-0002's table"
					% [cell_id(cell), source.call_label(), source.shader])
			continue
		var key: Array = group_key(source, order)
		if not groups.has(key):
			groups[key] = PackedInt32Array()
		groups[key].append(t)
	for key: Array in sorted_keys(groups):
		var shader: StringName = order[key[1]]
		var node: MeshInstance3D = _mesh_node(cell, key[0], shader, groups[key])
		root.add_child(node)
		node.owner = root
	return root


## Returns the mesh group `source` belongs to: `[room, shader's place in order, tile]`.
static func group_key(source: BuilderTriangle, order: Array[StringName]) -> Array:
	return [source.room, order.find(source.shader), source.tile_key()]


## Returns `groups`' keys (`group_key`s) in room, then shader, then tile order ("" first).
static func sorted_keys(groups: Dictionary) -> Array:
	var keys: Array = groups.keys()
	keys.sort_custom(func(p: Array, q: Array) -> bool:
		if p[0] != q[0]:
			return p[0] < q[0]
		if p[1] != q[1]:
			return p[1] < q[1]
		return String(p[2]) < String(q[2]))
	return keys


## Returns `"<x>_<z>"` for `cell`.
static func cell_id(cell: Vector2i) -> String:
	return "%d_%d" % [cell.x, cell.y]


## Returns the box of the vertices of `cell_triangles`; an empty box at the origin for none.
func bounds_of(cell_triangles: PackedInt32Array) -> AABB:
	var box: AABB = AABB()
	var first: bool = true
	for t: int in cell_triangles:
		for k: int in 3:
			var p: Vector3 = _mesh.corner(t, k)
			if first:
				box = AABB(p, Vector3.ZERO)
				first = false
			else:
				box = box.expand(p)
	return box


## Compares surface `surface` of `mesh` read back with the `arrays` it was made from; returns ""
## when every channel is within its slack, else one clause a channel that moved, naming the
## largest move and its vertex.
static func read_back(mesh: ArrayMesh, surface: int, arrays: Array) -> String:
	var got: Array = mesh.surface_get_arrays(surface)
	var out: PackedStringArray = PackedStringArray()
	var checks: Array = [
		[Mesh.ARRAY_VERTEX, "VERTEX", EXACT_SLACK], [Mesh.ARRAY_NORMAL, "NORMAL", NORMAL_SLACK],
		[Mesh.ARRAY_TEX_UV, "UV", UV_SLACK], [Mesh.ARRAY_TEX_UV2, "UV2", UV_SLACK],
		[Mesh.ARRAY_COLOR, "COLOR", COLOUR_SLACK], [Mesh.ARRAY_CUSTOM0, "CUSTOM0", EXACT_SLACK],
		[Mesh.ARRAY_CUSTOM1, "CUSTOM1", EXACT_SLACK], [Mesh.ARRAY_INDEX, "INDEX", EXACT_SLACK],
	]
	for check: Array in checks:
		var channel: int = check[0]
		if arrays[channel] == null:
			continue
		var wanted: PackedFloat64Array = _flat(arrays[channel])
		var read: PackedFloat64Array = _flat(got[channel]) if channel < got.size() else PackedFloat64Array()
		if read.size() != wanted.size():
			out.append("%s read back %d values of %d" % [check[1], read.size(), wanted.size()])
			continue
		var worst: float = 0.0
		var worst_at: int = -1
		for i: int in wanted.size():
			var moved: float = absf(read[i] - wanted[i])
			if moved > worst:
				worst = moved
				worst_at = i
		if worst > float(check[2]):
			out.append("%s moved by %.6f at value %d (slack %s)" % [check[1], worst, worst_at, check[2]])
	return "; ".join(out)


func _mesh_node(cell: Vector2i, room: int, shader: StringName, group: PackedInt32Array) -> MeshInstance3D:
	var grounded: bool = PlaceShaderTable.is_grounded(shader)
	var with_offsets: bool = false
	for t: int in group:
		with_offsets = with_offsets or not _triangles[_mesh.sources[t]].offsets.is_empty()
	# A blended group (story 029): every triangle of it carries the blend shader's weights for UV2.
	var first: BuilderTriangle = _triangles[_mesh.sources[group[0]]] if not group.is_empty() else null
	var blended: bool = first != null and first.is_blended()
	var verts: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var uv2s: PackedVector2Array = PackedVector2Array()
	var colours: PackedColorArray = PackedColorArray()
	var custom: PackedFloat32Array = PackedFloat32Array()
	var keeps: PackedFloat32Array = PackedFloat32Array()
	var has_keep: bool = _mesh.corner_keep.size() == _mesh.corners.size()
	if grounded and not has_keep and not _mesh.corner_keep.is_empty():
		problems.append("cell %s, room %d, %s: %d sun_keep for %d corners" % [cell_id(cell), room, shader,
				_mesh.corner_keep.size(), _mesh.corners.size()])
	var indices: PackedInt32Array = PackedInt32Array()
	var seen: Dictionary[Array, int] = {}
	for t: int in group:
		var source: BuilderTriangle = _triangles[_mesh.sources[t]]
		for k: int in 3:
			var i: int = t * 3 + k
			var p: Vector3 = _mesh.positions[_mesh.corners[i]]
			var uv: Vector2 = _bary(source, p, source.uvs, k)
			var uv2: Vector2 = _bary(source, p, source.offsets, k) if with_offsets else Vector2.ZERO
			if blended:
				uv2 = _bary(source, p, source.weights, k).clamp(Vector2.ZERO, Vector2.ONE)
			var light: Color = _mesh.corner_light(i)
			if light.r > 2.0 or light.g > 2.0 or light.b > 2.0:
				clipped += 1
			var cover: float = 0.0
			if water_knobs != null and source.is_water():
				cover = water_knobs.water_cover(_bary_depth(source, p, k))
			elif source.is_fall():
				cover = clampf(_bary(source, p, PackedVector2Array([Vector2(source.covers[0], 0.0),
						Vector2(source.covers[1], 0.0), Vector2(source.covers[2], 0.0)]), k).x, 0.0, 1.0)
			var colour: Color = Color(minf(light.r * 0.5, 1.0), minf(light.g * 0.5, 1.0), minf(light.b * 0.5, 1.0), cover)
			var s: float = _mesh.corner_share[i] if grounded and i < _mesh.corner_share.size() else 0.0
			var haze: Color = _mesh.corner_haze[i]
			var keep: float = PlaceSunKeep.pack(_mesh.corner_keep[i]) if grounded and has_keep else 0.0
			var key: Array = [_mesh.corners[i], _normals[i], uv, uv2, colour, s, haze, keep]
			if not seen.has(key):
				seen[key] = verts.size()
				verts.append(p)
				normals.append(_normals[i])
				uvs.append(uv)
				uv2s.append(uv2)
				colours.append(colour)
				custom.append_array(PackedFloat32Array([s, haze.r, haze.g, haze.b]))
				keeps.append(keep)
			indices.append(seen[key])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	if with_offsets or blended:
		arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	if grounded:
		arrays[Mesh.ARRAY_CUSTOM1] = keeps
	arrays[Mesh.ARRAY_INDEX] = indices
	var array_mesh: ArrayMesh = ArrayMesh.new()
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
			FORMAT | (GROUNDED_FORMAT if grounded else 0) | _flags)
	var fault: String = read_back(array_mesh, 0, arrays)
	if not fault.is_empty():
		problems.append("cell %s, room %d, %s: packing flags %d leave a mesh that does not read back: %s"
				% [cell_id(cell), room, shader, _flags, fault])
	var tile: String = _triangles[_mesh.sources[group[0]]].tile if not group.is_empty() else ""
	if blended:
		var textures: Array[Texture2D] = []
		for path: String in first.blend_tiles:
			textures.append(_texture(path))
		array_mesh.surface_set_material(0, _store.blend_material(shader, first.blend_kinds, textures, first.blend_metres))
	else:
		array_mesh.surface_set_material(0, _store.material(shader, _texture(tile)))
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = "room_%d_%s" % [room, shader]
	if blended:
		node.name = "room_%d_%s__%s" % [room, shader, first.tile_key()]
		node.set_meta(&"blend", first.blend_kinds)
	elif not tile.is_empty():
		node.name = "room_%d_%s__%s" % [room, shader, tile.get_file().get_basename()]
		node.set_meta(&"tile", tile)
	node.mesh = array_mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var layer: int = _rooms[room].layer if room >= 0 and room < _rooms.size() else 0
	node.layers = 1 << (layer - 1) if layer >= 1 else NO_ROOM_LAYERS
	node.set_meta(&"room", room)
	node.set_meta(&"shader", shader)
	meshes += 1
	drawn += group.size()
	return node


# The depth of water under point `p` of water surface `source`, by `p`'s barycentric weights.
static func _bary_depth(source: BuilderTriangle, p: Vector3, k: int) -> float:
	var as_x: PackedVector2Array = PackedVector2Array([Vector2(source.depths[0], 0.0),
			Vector2(source.depths[1], 0.0), Vector2(source.depths[2], 0.0)])
	return _bary(source, p, as_x, k).x


# The texture of `tile` (a path), loaded once; null for "".
func _texture(tile: String) -> Texture2D:
	if tile.is_empty():
		return null
	if not _textures.has(tile):
		_textures[tile] = load(tile) as Texture2D
		if _textures[tile] == null:
			problems.append("tile '%s' does not load as a texture" % tile)
	return _textures[tile]


# `values` (one a corner of `source`) at point `p`, by `p`'s barycentric weights in `source`;
# zero when there are none. A triangle with no area (a sprite: every corner at its centre) is
# never cut, so its corner `k` is the builder's corner `k`.
static func _bary(source: BuilderTriangle, p: Vector3, values: PackedVector2Array, k: int) -> Vector2:
	if values.size() < 3:
		return Vector2.ZERO
	var ab: Vector3 = source.b - source.a
	var ac: Vector3 = source.c - source.a
	var ap: Vector3 = p - source.a
	var d00: float = ab.dot(ab)
	var d01: float = ab.dot(ac)
	var d11: float = ac.dot(ac)
	var d20: float = ap.dot(ab)
	var d21: float = ap.dot(ac)
	var denom: float = d00 * d11 - d01 * d01
	if denom == 0.0:
		return values[k]
	var v: float = (d11 * d20 - d01 * d21) / denom
	var w: float = (d00 * d21 - d01 * d20) / denom
	return values[0] * (1.0 - v - w) + values[1] * v + values[2] * w


# Any packed array or list of vectors and colours, as one flat list of numbers.
static func _flat(values: Variant) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	if values == null:
		return out
	for value: Variant in values:
		match typeof(value):
			TYPE_VECTOR3:
				out.append_array(PackedFloat64Array([value.x, value.y, value.z]))
			TYPE_VECTOR2:
				out.append_array(PackedFloat64Array([value.x, value.y]))
			TYPE_COLOR:
				out.append_array(PackedFloat64Array([value.r, value.g, value.b, value.a]))
			_:
				out.append(float(value))
	return out
