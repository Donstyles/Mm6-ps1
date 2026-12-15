## A place's parts (ADR-0001 Decisions 7, 8 and 14; ADR-0002 Decision 6; place pipeline story 014):
## each part between `part` and `end_part` baked where it stands as its own scene and collision
## shape, left out of the cells (the cell writer, the collision and the navigation skip a part's
## triangles).
##
## **Its frame.** A part's `rest_transform` is a translation to the bottom centre of the box of its
## triangles (no turn; story 014 ruling 1). Its scene and shape are written in that frame, and
## `local_box` is the box in it, which World structure hands `PartRegistrar.add_part`.
##
## **Its shape** (`build_shapes`, from the mesh after step 5, as the cells' collision is): a
## `ConcavePolygonShape3D` of its solid, non-sprite triangles with `backface_collision` on and the
## id in its metadata (`part_id`), faces ordered by ground kind (the kinds file's order, then mesh
## order), with the run table on the `PlacePart`. It fails a part face of a refused kind
## (`cannot_stand` or `wade`), an unknown kind, a part with nothing that collides, and two ids
## giving one file name. A simpler shape given in `simpler` is written instead only when
## `check_simpler` passes it; until a builder call gives one, every part keeps its full shape
## (story 014 ruling 5).
##
## **Its scene** (`build_pictures`, from the finished mesh): one `MeshInstance3D` a room and shader,
## in `PlaceCellWriter`'s vertex format, with the cells' shared materials. A mover casts the
## engine's shadow, a baked part none. A travelling part's corners carry 0 in `CUSTOM0.gba` (the
## haze step writes it) and 0 in `CUSTOM1` (no `sun_keep`: the shader takes `shadow_keep`; story
## 079), where a staying part's grounded surfaces carry their corners' own `sun_keep`. Its surfaces
## take the instance-uniform variant of their shader: period rendering's shader with `HAZE_FROM_VERTEX` replaced by `HAZE_FROM_INSTANCE`, written as
## `parts/materials/<shader>__travels.gdshader` with its `.tres` (story 014 ruling 4).
##
## **Its files** (`save`): `parts/<file>.scn` and `parts/<file>.shape.res`, `<file>` the id after
## the place's name with each `/` as `__`; the paths are written into the `PlacePart`.
##
## Example:
## [codeblock]
## var parts := PlacePartBake.new(place_name, builder.parts(), builder.triangles(), kinds, refused)
## parts.build_shapes(mesh)            # after step 5
## parts.build_pictures(mesh, normals, builder.rooms(), store)   # after the haze colour
## parts.save(out_dir)
## [/codeblock]
class_name PlacePartBake
extends RefCounted

## The folder under a bake's output that holds the parts.
const FOLDER: String = "parts"
## The folder under `FOLDER` that holds the travelling variants' shaders and materials.
const MATERIALS: String = "materials"
## Added to a shader's name for its travelling variant.
const TRAVELS_SUFFIX: String = "__travels"
## `part_shape_tolerance` (ADR-0001 Decision 8): a simpler shape's hits agree with the full one's
## within this, in metres. A constant until the bake's knobs carry it (story 014 ruling 6).
const PART_SHAPE_TOLERANCE: float = 0.02
## The spacing of the simpler-shape check's rays on each side of the part's box (Decision 8).
const RAY_GRID: float = 0.1
## The spacing of its cylinder casts (Decision 8).
const CAST_GRID: float = 0.5
## The party's body, cast at the part (Movement rule 1).
const BODY_RADIUS: float = 0.4
const BODY_HEIGHT: float = 1.8
## How far outside the part's box a check's ray or cast starts.
const CHECK_REACH: float = 0.1
## The layers the check's two bodies stand on, clear of the game's three.
const LAYER_FULL: int = 1 << 20
const LAYER_SIMPLER: int = 1 << 21
## The line that picks the haze colour from the vertex, and the one that picks the instance uniform
## (ADR-0002 Decision 7, `env_haze.gdshaderinc`).
const VERTEX_DEFINE: String = "#define HAZE_FROM_VERTEX"
const INSTANCE_DEFINE: String = "#define HAZE_FROM_INSTANCE"
## How far into its share of a side each check point sits (see `_grid`).
const GRID_AT: float = 0.43
## A simpler shape keeps one ground kind: its one run ends past any face.
const ONE_RUN_END: int = 1 << 30

## One line a fault; the bake fails on any.
var errors: PackedStringArray = PackedStringArray()
## The place's parts, filled in place (rest transform, box, kinds, paths).
var parts: Array[PlacePart] = []
## Each part's shape, in `parts`' order.
var shapes: Array[Shape3D] = []
## Each part's scene, in `parts`' order, after `build_pictures`.
var scenes: Array[PackedScene] = []
## Simpler shapes offered, by part id, each in the part's frame.
var simpler: Dictionary[StringName, Shape3D] = {}
## For the report: collision faces in all parts, and triangles drawn.
var collision_faces: int = 0
var drawn: int = 0

var _place_name: String = ""
var _triangles: Array[BuilderTriangle] = []
var _kinds: Array[StringName] = []
var _refused: Array[StringName] = []
var _variants: Dictionary[StringName, ShaderMaterial] = {}


## A part bake of place `place_name`'s `place_parts`, built from `triangles`, with the ground kinds
## `kinds` in the file's order and the kinds a part refuses, `refused`.
func _init(place_name: String, place_parts: Array[PlacePart], triangles: Array[BuilderTriangle],
		kinds: Array[StringName], refused: Array[StringName]) -> void:
	_place_name = place_name
	parts = place_parts
	_triangles = triangles
	_kinds = kinds
	_refused = refused


## Returns the file name of part `id` of place `place_name`: the id after `<place_name>/`, each
## `/` written as `__`.
static func file_name(place_name: String, id: StringName) -> String:
	var text: String = String(id)
	var prefix: String = place_name + "/"
	if text.begins_with(prefix):
		text = text.substr(prefix.length())
	return text.replace("/", "__")


## Returns one line for each part whose file name an earlier part already gives, naming both ids.
static func check_names(place_name: String, place_parts: Array[PlacePart]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var seen: Dictionary[String, StringName] = {}
	for part: PlacePart in place_parts:
		var name: String = file_name(place_name, part.id)
		if seen.has(name):
			out.append("parts: '%s' and '%s' give one file name '%s' (ADR-0001 Decision 8)" % [seen[name], part.id, name])
		else:
			seen[name] = part.id
	return out


## Makes each part's frame, box, shape and kind runs from `mesh` (after step 5).
func build_shapes(mesh: BakeMesh) -> void:
	errors.append_array(check_names(_place_name, parts))
	var lists: Array[PackedInt32Array] = _lists(mesh)
	shapes.clear()
	for p: int in parts.size():
		shapes.append(_shape(mesh, p, lists[p]))


## Gives each part its poses (story 050, lead ruling 1) from `moves`, `PlaceBuilder.pose_moves()`:
## each move in the place's space becomes the pose in the part's own frame,
## `rest_transform.affine_inverse() * move * rest_transform`, and `PlacePart.REST` the identity.
## Call after `build_shapes`, which sets each frame. A pose of an id that is no part is a fault.
func take_poses(moves: Dictionary[StringName, Dictionary]) -> void:
	var ids: Array[StringName] = moves.keys()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for id: StringName in ids:
		var part: PlacePart = null
		for p: PlacePart in parts:
			if p.id == id:
				part = p
		if part == null:
			errors.append("parts: poses are given for '%s', which is no part" % id)
			continue
		var rest: Transform3D = part.rest_transform
		var poses: Dictionary[StringName, Transform3D] = {PlacePart.REST: Transform3D.IDENTITY}
		var names: Array = moves[id].keys()
		names.sort_custom(func(a: Variant, b: Variant) -> bool: return String(a) < String(b))
		for pose_name: Variant in names:
			var move: Transform3D = moves[id][pose_name]
			poses[StringName(pose_name)] = rest.affine_inverse() * move * rest
		part.poses = poses


## Checks each simpler shape in `simpler` (by id order) against its part's full shape in `space`;
## one that passes replaces the full shape, one that fails fails the bake.
func check_simpler_shapes(space: RID) -> void:
	var ids: Array[StringName] = simpler.keys()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for id: StringName in ids:
		var at: int = -1
		for p: int in parts.size():
			if parts[p].id == id:
				at = p
		if at < 0:
			errors.append("parts: a simpler shape is given for '%s', which is no part" % id)
			continue
		var lines: PackedStringArray = check_simpler(at, simpler[id], space)
		if parts[at].ground_kinds.size() > 1:
			lines.append("parts: part '%s': a simpler shape keeps one ground kind, and the part has %d" % [id, parts[at].ground_kinds.size()])
		errors.append_array(lines)
		if lines.is_empty():
			var shape: Shape3D = simpler[id].duplicate() as Shape3D
			shape.set_meta(&"part_id", id)
			shapes[at] = shape
			parts[at].ground_face_ends = PackedInt32Array([ONE_RUN_END])


## Returns one line when `shape` (in part `index`'s frame) does not pass Decision 8's check
## against the part's full shape in `space`: rays on a `RAY_GRID` grid from the six sides of the
## part's box hit both or neither, within `PART_SHAPE_TOLERANCE`, and the party's cylinder cast on
## a `CAST_GRID` grid from the six sides gives safe distances that agree within the same.
func check_simpler(index: int, shape: Shape3D, space: RID) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var full: RID = _check_body(space, shapes[index], LAYER_FULL)
	var other: RID = _check_body(space, shape, LAYER_SIMPLER)
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	var box: AABB = parts[index].local_box
	var counts: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
	var first: PackedStringArray = PackedStringArray()
	for side: int in 6:
		_rays(state, box, side, counts, first)
		_casts(state, box, side, counts, first)
	PhysicsServer3D.free_rid(full)
	PhysicsServer3D.free_rid(other)
	if counts[1] > 0 or counts[3] > 0:
		out.append("parts: part '%s': the simpler shape fails the check against the full one: %d of %d rays and %d of %d cylinder casts disagree by more than part_shape_tolerance %s m; first: %s (ADR-0001 Decision 8)"
				% [parts[index].id, counts[1], counts[0], counts[3], counts[2], PART_SHAPE_TOLERANCE, first[0]])
	return out


## Makes each part's scene from the finished `mesh`, with one normal a corner in `normals`
## (`PlaceCellWriter.corner_normals`), the place's `rooms` and the cells' material `store`.
func build_pictures(mesh: BakeMesh, normals: PackedVector3Array, rooms: Array[RoomInfo], store: PlaceMaterialsStore) -> void:
	var lists: Array[PackedInt32Array] = _lists(mesh)
	scenes.clear()
	for p: int in parts.size():
		scenes.append(_scene(mesh, normals, rooms, store, p, lists[p]))


## Writes the travelling variants into `<out_dir>/parts/materials/`, then each part's scene and
## shape into `<out_dir>/parts/`, filling the part's `scene_path` and `shape_path`; returns one
## line a fault.
func save(out_dir: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if parts.is_empty():
		return out
	var folder: String = out_dir + "/" + FOLDER
	var made: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder + "/" + MATERIALS))
	if made != OK and made != ERR_ALREADY_EXISTS:
		out.append("cannot make %s: %s" % [folder, error_string(made)])
		return out
	var names: Array[StringName] = _variants.keys()
	names.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for shader_name: StringName in names:
		var material: ShaderMaterial = _variants[shader_name]
		var base: String = folder + "/" + MATERIALS + "/" + String(shader_name) + TRAVELS_SUFFIX
		var saved: Error = ResourceSaver.save(material.shader, base + ".gdshader")
		if saved != OK:
			out.append("cannot write %s.gdshader: %s" % [base, error_string(saved)])
			continue
		material.shader.take_over_path(base + ".gdshader")
		saved = ResourceSaver.save(material, base + ".tres")
		if saved != OK:
			out.append("cannot write %s.tres: %s" % [base, error_string(saved)])
			continue
		material.take_over_path(base + ".tres")
	for p: int in parts.size():
		if p >= scenes.size() or p >= shapes.size() or scenes[p] == null or shapes[p] == null:
			out.append("part '%s' has no scene or shape to write" % parts[p].id)
			continue
		var base: String = folder + "/" + file_name(_place_name, parts[p].id)
		var saved: Error = ResourceSaver.save(scenes[p], base + ".scn")
		if saved != OK:
			out.append("cannot write %s.scn: %s" % [base, error_string(saved)])
			continue
		saved = ResourceSaver.save(shapes[p], base + ".shape.res")
		if saved != OK:
			out.append("cannot write %s.shape.res: %s" % [base, error_string(saved)])
			continue
		parts[p].scene_path = base + ".scn"
		parts[p].shape_path = base + ".shape.res"
	return out


# Each part's triangles of `mesh`, in mesh order.
func _lists(mesh: BakeMesh) -> Array[PackedInt32Array]:
	var lists: Array[PackedInt32Array] = []
	for p: int in parts.size():
		lists.append(PackedInt32Array())
	for t: int in mesh.triangle_count():
		var p: int = _triangles[mesh.sources[t]].part
		if p >= 0 and p < parts.size():
			lists[p].append(t)
	return lists


# Part `p`'s frame, box, kinds and shape from its triangles `list` of `mesh`.
func _shape(mesh: BakeMesh, p: int, list: PackedInt32Array) -> ConcavePolygonShape3D:
	var part: PlacePart = parts[p]
	var shape: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_meta(&"part_id", part.id)
	if list.is_empty():
		errors.append("parts: part '%s' has no triangles" % part.id)
		return shape
	var box: AABB = AABB(mesh.corner(list[0], 0), Vector3.ZERO)
	for t: int in list:
		for k: int in 3:
			box = box.expand(mesh.corner(t, k))
	var origin: Vector3 = Vector3(box.get_center().x, box.position.y, box.get_center().z)
	part.rest_transform = Transform3D(Basis.IDENTITY, origin)
	part.local_box = AABB(box.position - origin, box.size)
	var rank: Dictionary[int, int] = {}
	var order: Array[int] = []
	var named: Dictionary[String, bool] = {}
	for t: int in list:
		var tri: BuilderTriangle = _triangles[mesh.sources[t]]
		if not tri.solid or tri.is_sprite():
			continue
		var at: int = _kinds.find(tri.ground_kind)
		if _refused.has(tri.ground_kind) and not named.has(tri.call_label()):
			named[tri.call_label()] = true
			errors.append("parts: part '%s': %s is ground kind '%s', which a part refuses (cannot_stand or wade: a moving floor is plain ground; ADR-0001 Decision 14)"
					% [part.id, tri.call_label(), tri.ground_kind])
		elif at < 0 and not named.has(tri.call_label()):
			named[tri.call_label()] = true
			errors.append("parts: part '%s': %s: ground kind '%s' is not in world_ground_kinds.json" % [part.id, tri.call_label(), tri.ground_kind])
		rank[t] = at if at >= 0 else _kinds.size()
		order.append(t)
	if order.is_empty():
		errors.append("parts: part '%s' has no triangle that collides; a part needs its own body (ADR-0001 Decision 8)" % part.id)
		return shape
	order.sort_custom(func(a: int, b: int) -> bool: return rank[a] < rank[b] or (rank[a] == rank[b] and a < b))
	var faces: PackedVector3Array = PackedVector3Array()
	part.ground_kinds = [] as Array[StringName]
	part.ground_face_ends = PackedInt32Array()
	for f: int in order.size():
		var t: int = order[f]
		for k: int in 3:
			faces.append(mesh.corner(t, k) - origin)
		var kind: StringName = _triangles[mesh.sources[t]].ground_kind
		if part.ground_kinds.is_empty() or part.ground_kinds[part.ground_kinds.size() - 1] != kind:
			part.ground_kinds.append(kind)
			part.ground_face_ends.append(f + 1)
		else:
			part.ground_face_ends[part.ground_face_ends.size() - 1] = f + 1
	shape.set_faces(faces)
	collision_faces += order.size()
	return shape


# Part `p`'s scene from its triangles `list` of the finished `mesh`, in the part's frame.
func _scene(mesh: BakeMesh, normals: PackedVector3Array, rooms: Array[RoomInfo], store: PlaceMaterialsStore,
		p: int, list: PackedInt32Array) -> PackedScene:
	var part: PlacePart = parts[p]
	var origin: Vector3 = part.rest_transform.origin
	var local: BakeMesh = BakeMesh.new()
	var local_normals: PackedVector3Array = PackedVector3Array()
	var shifted: Array[BuilderTriangle] = _triangles.duplicate()
	var moved: Dictionary[int, bool] = {}
	var remap: Dictionary[int, int] = {}
	for t: int in list:
		for k: int in 3:
			var i: int = t * 3 + k
			var v: int = mesh.corners[i]
			if not remap.has(v):
				remap[v] = local.positions.size()
				local.positions.append(mesh.positions[v] - origin)
			local.corners.append(remap[v])
			local.corner_share.append(mesh.corner_share[i] if i < mesh.corner_share.size() else 0.0)
			local.corner_sky.append(mesh.corner_sky[i] if i < mesh.corner_sky.size() else Color(0, 0, 0, 1))
			local.corner_sun.append(mesh.corner_sun[i] if i < mesh.corner_sun.size() else Color(0, 0, 0, 1))
			local.corner_haze.append(mesh.corner_haze[i] if i < mesh.corner_haze.size() else Color(0, 0, 0, 0))
			# A travelling part writes 0 in CUSTOM1 (none: the shader takes shadow_keep), as it writes 0
			# for its haze colour; a staying part its corners' own sun_keep (story 079).
			local.corner_keep.append(mesh.corner_keep[i] if not part.travels and i < mesh.corner_keep.size() else Color(0, 0, 0, 0))
			local_normals.append(normals[i] if i < normals.size() else Vector3.UP)
		var source: int = mesh.sources[t]
		local.sources.append(source)
		if not moved.has(source):
			moved[source] = true
			shifted[source] = _moved(_triangles[source], origin)
	var writer: _PartWriter = _PartWriter.new(local, shifted, rooms, local_normals, store)
	var order: Array[StringName] = PlaceShaderTable.names()
	var groups: Dictionary[Array, PackedInt32Array] = {}
	for t: int in local.triangle_count():
		var source: BuilderTriangle = shifted[local.sources[t]]
		if not PlaceShaderTable.for_places(source.shader):
			errors.append("parts: part '%s': %s names shader '%s', not a place shader of ADR-0002's table" % [part.id, source.call_label(), source.shader])
			continue
		if part.travels and not source.tile.is_empty():
			errors.append("parts: part '%s': %s names tile '%s'; a travelling part's material takes no tile yet" % [part.id, source.call_label(), source.tile])
			continue
		var key: Array = PlaceCellWriter.group_key(source, order)
		if not groups.has(key):
			groups[key] = PackedInt32Array()
		groups[key].append(t)
	var keys: Array = PlaceCellWriter.sorted_keys(groups)
	var root: Node3D = Node3D.new()
	root.name = "part_" + file_name(_place_name, part.id)
	root.set_meta(&"part_id", part.id)
	for key: Array in keys:
		var shader: StringName = order[key[1]]
		var node: MeshInstance3D = writer.part_mesh(key[0], shader, groups[key])
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if part.style == PlacePart.Style.MOVER \
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if part.travels:
			var variant: ShaderMaterial = _variant(shader, store)
			if variant != null:
				node.mesh.surface_set_material(0, variant)
		root.add_child(node)
		node.owner = root
	for line: String in writer.problems:
		errors.append("parts: part '%s': %s" % [part.id, line])
	drawn += writer.drawn
	var scene: PackedScene = PackedScene.new()
	var packed: Error = scene.pack(root)
	if packed != OK:
		errors.append("parts: part '%s': cannot pack its scene: %s" % [part.id, error_string(packed)])
	root.free()
	return scene


# The travelling variant of `shader`'s material, made once: the shader's code with the vertex haze
# line replaced by the instance one; null when the shader reads no room haze from the vertex.
func _variant(shader: StringName, store: PlaceMaterialsStore) -> ShaderMaterial:
	if _variants.has(shader):
		return _variants[shader]
	var base: ShaderMaterial = store.material(shader)
	if base.shader == null or not base.shader.code.contains(VERTEX_DEFINE):
		return null
	var code: Shader = Shader.new()
	code.code = base.shader.code.replace(VERTEX_DEFINE, INSTANCE_DEFINE)
	var made: ShaderMaterial = ShaderMaterial.new()
	made.shader = code
	_variants[shader] = made
	return made


# A copy of `tri` moved by `-origin`, so its texture coordinates are read in the part's frame.
static func _moved(tri: BuilderTriangle, origin: Vector3) -> BuilderTriangle:
	var out: BuilderTriangle = BuilderTriangle.new()
	out.a = tri.a - origin
	out.b = tri.b - origin
	out.c = tri.c - origin
	out.uvs = tri.uvs
	out.offsets = tri.offsets
	out.room = tri.room
	out.shader = tri.shader
	out.ground_kind = tri.ground_kind
	out.tile = tri.tile
	out.part = tri.part
	out.solid = tri.solid
	out.call_name = tri.call_name
	out.call_number = tri.call_number
	return out


# A static body of `shape` at the origin of `space` on `layer`, for the check.
static func _check_body(space: RID, shape: Shape3D, layer: int) -> RID:
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D.IDENTITY)
	PhysicsServer3D.body_set_collision_layer(body, layer)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, space)
	return body


# The axis of `side` (0 to 5: -x, +x, -y, +y, -z, +z) and the two across it.
static func _axes(side: int) -> Vector3i:
	var axis: int = side / 2
	return Vector3i(axis, (axis + 1) % 3, (axis + 2) % 3)


# Points across `size` at most `step` apart, each `GRID_AT` of the way into its share: off the
# middle, so a grid on a builder's row of squares does not run down their diagonals, where the
# engine's ray can pass between two triangles.
static func _grid(lo: float, size: float, step: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	var n: int = maxi(1, ceili(size / step - 1e-6))
	for i: int in n:
		out.append(lo + (i + GRID_AT) * size / n)
	return out


# Rays from `side` of `box` at both bodies; counts[0] rays, counts[1] disagreements.
func _rays(state: PhysicsDirectSpaceState3D, box: AABB, side: int, counts: PackedInt32Array, first: PackedStringArray) -> void:
	var axes: Vector3i = _axes(side)
	var outward: float = -1.0 if side % 2 == 0 else 1.0
	var start: float = (box.position[axes.x] - CHECK_REACH) if outward < 0.0 else (box.end[axes.x] + CHECK_REACH)
	var length: float = box.size[axes.x] + 2.0 * CHECK_REACH
	for u: float in _grid(box.position[axes.y], box.size[axes.y], RAY_GRID):
		for v: float in _grid(box.position[axes.z], box.size[axes.z], RAY_GRID):
			var from: Vector3 = Vector3.ZERO
			from[axes.x] = start
			from[axes.y] = u
			from[axes.z] = v
			var to: Vector3 = from
			to[axes.x] = start - outward * length
			var a: float = _ray_distance(state, from, to, LAYER_FULL)
			var b: float = _ray_distance(state, from, to, LAYER_SIMPLER)
			counts[0] += 1
			if not _agree(a, b):
				counts[1] += 1
				if first.is_empty():
					first.append("a ray from %s: %s against %s m" % [PlaceBuilder.point_text(from), _text(a), _text(b)])


# Cylinder casts from `side` of `box` at both bodies; counts[2] casts, counts[3] disagreements.
func _casts(state: PhysicsDirectSpaceState3D, box: AABB, side: int, counts: PackedInt32Array, first: PackedStringArray) -> void:
	var axes: Vector3i = _axes(side)
	var outward: float = -1.0 if side % 2 == 0 else 1.0
	var clear: float = (BODY_HEIGHT * 0.5 if axes.x == Vector3.AXIS_Y else BODY_RADIUS) + CHECK_REACH
	var start: float = (box.position[axes.x] - clear) if outward < 0.0 else (box.end[axes.x] + clear)
	var length: float = box.size[axes.x] + 2.0 * clear
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = BODY_RADIUS
	cylinder.height = BODY_HEIGHT
	for u: float in _grid(box.position[axes.y], box.size[axes.y], CAST_GRID):
		for v: float in _grid(box.position[axes.z], box.size[axes.z], CAST_GRID):
			var centre: Vector3 = Vector3.ZERO
			centre[axes.x] = start
			centre[axes.y] = u
			centre[axes.z] = v
			var motion: Vector3 = Vector3.ZERO
			motion[axes.x] = -outward * length
			var a: float = _cast_distance(state, cylinder, centre, motion, LAYER_FULL)
			var b: float = _cast_distance(state, cylinder, centre, motion, LAYER_SIMPLER)
			counts[2] += 1
			if not _agree(a, b):
				counts[3] += 1
				if first.is_empty():
					first.append("a cylinder cast from %s: %s against %s m" % [PlaceBuilder.point_text(centre), _text(a), _text(b)])


# The distance to the first hit on `mask` from `from` to `to`; INF on a miss.
static func _ray_distance(state: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, mask: int) -> float:
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, mask)
	params.hit_back_faces = true
	var hit: Dictionary = state.intersect_ray(params)
	return INF if hit.is_empty() else from.distance_to(hit["position"])


# The safe distance of `cylinder` cast from `centre` by `motion` against `mask`; INF when clear.
static func _cast_distance(state: PhysicsDirectSpaceState3D, cylinder: CylinderShape3D, centre: Vector3,
		motion: Vector3, mask: int) -> float:
	var params: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	params.shape = cylinder
	params.transform = Transform3D(Basis.IDENTITY, centre)
	params.motion = motion
	params.margin = 0.0
	params.collision_mask = mask
	var cast: PackedFloat32Array = state.cast_motion(params)
	return INF if cast[0] >= 1.0 else cast[0] * motion.length()


static func _agree(a: float, b: float) -> bool:
	if is_inf(a) or is_inf(b):
		return is_inf(a) and is_inf(b)
	return absf(a - b) <= PART_SHAPE_TOLERANCE


static func _text(distance: float) -> String:
	return "a miss" if is_inf(distance) else "%.3f" % distance


## `PlaceCellWriter` for one part: its meshes in the cells' vertex format.
class _PartWriter:
	extends PlaceCellWriter

	## Returns the mesh of `group` (triangles of the part's mesh) in room `room` drawn by `shader`.
	func part_mesh(room: int, shader: StringName, group: PackedInt32Array) -> MeshInstance3D:
		return _mesh_node(Vector2i.ZERO, room, shader, group)
