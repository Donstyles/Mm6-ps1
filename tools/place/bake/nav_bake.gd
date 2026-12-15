## Navigation per body-size class (ADR-0001 Decision 15; ADR-0010 Decision 12; place pipeline
## story 013). For each cell and each class, one `NavigationMesh` baked from the collision builder
## triangles (`PlaceCollisionBake.collides`: solid, no sprite, no part) of the cell and of its
## neighbours within the border.
##
## **The data.** `tools/place/data/place_nav_knobs.json`: `{"schema": 1, "knobs": {"cell_size",
## "cell_height"}, "classes": [{"name", "agent_radius", "agent_height", "agent_max_climb",
## "agent_max_slope"}, ...]}`, a stand-in made from ADR-0010 Decision 12's schema until world-queries
## story 029 ships `assets/data/world/world_nav_classes.json` (story 013, Lead ruling needed 1).
##
## **The figures.** `cell_size` and `cell_height` must be exact binary fractions (whole numbers of
## 1/1024 m); each class's `agent_radius` a whole number of `cell_size` and of 0.125, its
## `agent_height` and `agent_max_climb` whole numbers of `cell_height` (and the height of 0.125),
## each within 1e-6 of a step. `check` lists every figure that is not.
##
## **At a cell border.** The border is the class's `agent_radius` plus one `cell_size`:
## `filter_baking_aabb` is the square grown by it, `border_size` is it.
##
## **Floor sealed in a solid** (story 013 ruling 9; story 013b). The engine meshes floor inside a
## closed solid when the solid leaves the class its height. Each polygon whose centre has, as the
## nearest collision triangle straight above it, one facing up (the inside of a solid's top) is
## dropped, at any height (story 013b, Lead ruling needed 1).
##
## **Walkable floor has collision.** A ray down from 0.25 m above the centre of each polygon, and
## of each of its corners moved 0.05 m toward the centre, must hit a chunk of the cell or of a
## neighbour within 0.5 m below, plus the class's `agent_max_climb` (the mesh drapes over a step
## the class climbs: story 013, Lead ruling needed 2); a miss fails, naming the cell, the class
## and the map square (the place square holding the point, which may be the neighbour's in the
## border band).
##
## Example: `var nav := PlaceNavBake.read_file(PlaceNavBake.FILE, problems)`, then
## `nav.bake(triangles, collision, collision.cells, 64.0, space)` and `nav.mesh_of(cell, k)`.
class_name PlaceNavBake
extends RefCounted

## The shipped file.
const FILE: String = "res://tools/place/data/place_nav_knobs.json"
## The schema number the file must carry.
const SCHEMA: int = 1
## ADR-0010 Decision 12's row check: radius and height are whole numbers of this.
const CLASS_STEP: float = 0.125
## A cell figure must be a whole number of this (an exact binary fraction of a metre).
const BINARY_STEP: float = 1.0 / 1024.0
## How near a whole number of steps a figure must be.
const STEP_TOLERANCE: float = 1e-6
## The floor rays: start above the point, reach below it, and the corner pull toward the centre.
const FLOOR_ABOVE: float = 0.25
const FLOOR_BELOW: float = 0.5
const FLOOR_PULL: float = 0.05
## How far the floor check casts again, in plus and minus x and z, when its ray misses: a ray cast
## exactly on an edge two chunk bodies share can miss both (story 090, lead ruling 15).
const FLOOR_SEAM_STEP: float = 0.02
## The side of the squares faces are bucketed in for the sealed-floor test, in metres.
const SEAL_BUCKET: float = 2.0
## The name every saved mesh carries inside its file, so two bakes write the same bytes.
const SAVED_ID: String = "nav"
## How far above and below a cell's ground the baking box reaches past the class's height.
const HEIGHT_MARGIN: float = 1.0

## The navigation map's cell size and height, in metres.
var cell_size: float = 0.0
var cell_height: float = 0.0
## The classes, in file order.
var classes: Array[NavClass] = []
## One line a fault; the bake fails on any.
## The ground kinds navigation never stands on (`cannot_stand`: deep water's surface and the bed
## under it; ADR-0010 Decision 7, story 027), kept solid but wound to face down. Set before `bake`.
var left_out: Array[StringName] = []
var errors: PackedStringArray = PackedStringArray()
## The report's lines: navigation triangles per class.
var lines: PackedStringArray = PackedStringArray()
## Per cell, one mesh a class in `classes` order (null where the cell has no walkable ground).
var meshes: Dictionary[Vector2i, Array] = {}


## Reads the file at `path`, appending one line to `problems` for each fault. Returns null when
## there was any.
static func read_file(path: String, problems: PackedStringArray) -> PlaceNavBake:
	if not FileAccess.file_exists(path):
		problems.append("place_nav_knobs: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_nav_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	if typeof(json.data) != TYPE_DICTIONARY:
		problems.append("place_nav_knobs: %s is not an object" % path)
		return null
	return from_dict(json.data, problems)


## Builds the bake from the file's top object, appending one line to `problems` for each missing,
## non-number or unknown field. Returns null when any line was added. Figures are checked by
## `check`, not here.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceNavBake:
	var before: int = problems.size()
	if top.get("schema") != float(SCHEMA) and top.get("schema") != SCHEMA:
		problems.append("place_nav_knobs: not schema %d" % SCHEMA)
		return null
	var nav: PlaceNavBake = new()
	var knobs: Variant = top.get("knobs")
	if typeof(knobs) != TYPE_DICTIONARY:
		problems.append("place_nav_knobs: no 'knobs' object")
	else:
		for field: String in ["cell_size", "cell_height"]:
			var value: Variant = (knobs as Dictionary).get(field)
			if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
				problems.append("place_nav_knobs: '%s' is missing or not a number" % field)
			else:
				nav.set(field, float(value))
		for key: Variant in knobs:
			if not ["cell_size", "cell_height"].has(str(key)):
				problems.append("place_nav_knobs: '%s' is not a knob" % key)
	var rows: Variant = top.get("classes")
	if typeof(rows) != TYPE_ARRAY or (rows as Array).is_empty():
		problems.append("place_nav_knobs: no 'classes' list")
	else:
		for i: int in (rows as Array).size():
			var c: NavClass = _class_from(rows[i], i, problems)
			if c != null:
				nav.classes.append(c)
	return nav if problems.size() == before else null


## Returns one line for each figure that is not a whole number of its step (the bake fails on any).
func check() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for field: String in ["cell_size", "cell_height"]:
		var value: float = get(field)
		if value <= 0.0 or not _whole(value, BINARY_STEP):
			out.append("navigation: '%s' is %s, not above 0 and an exact binary fraction (a whole number of 1/1024 m)"
					% [field, value])
	if not out.is_empty():
		return out
	var seen: Dictionary[StringName, bool] = {}
	for c: NavClass in classes:
		if seen.has(c.name):
			out.append("navigation: class '%s' is listed twice" % c.name)
		seen[c.name] = true
		var steps: Array = [["agent_radius", c.agent_radius, cell_size], ["agent_radius", c.agent_radius, CLASS_STEP],
				["agent_height", c.agent_height, cell_height], ["agent_height", c.agent_height, CLASS_STEP],
				["agent_max_climb", c.agent_max_climb, cell_height]]
		var named: Dictionary[String, bool] = {}
		for row: Array in steps:
			if named.has(row[0]):
				continue
			if float(row[1]) <= 0.0 or not _whole(float(row[1]), float(row[2])):
				named[row[0]] = true
				out.append("navigation: class '%s' %s is %s, not a whole number of %s m steps (ADR-0001 Decision 15)"
						% [c.name, row[0], row[1], row[2]])
		if c.agent_max_slope <= 0.0 or c.agent_max_slope >= 90.0:
			out.append("navigation: class '%s' agent_max_slope is %s, not between 0 and 90 degrees" % [c.name, c.agent_max_slope])
	return out


## Bakes every class for each of `cells` (place squares of side `place_cell_size`) from
## `triangles`, then checks each mesh's floor against the chunk bodies `collision` holds in
## `space` (after `add_bodies`). Faults go to `errors`, report lines to `lines`.
func bake(triangles: Array[BuilderTriangle], collision: PlaceCollisionBake, cells: Array[Vector2i],
		place_cell_size: float, space: RID) -> void:
	errors.append_array(check())
	if not errors.is_empty():
		return
	var faces: PackedVector3Array = ground_faces(triangles, left_out)
	var sorted: Array[Vector2i] = cells.duplicate()
	sorted.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var counts: PackedInt64Array = PackedInt64Array()
	counts.resize(classes.size())
	for cell: Vector2i in sorted:
		var row: Array[NavigationMesh] = []
		var allowed: Dictionary[RID, bool] = {}
		for dx: int in [-1, 0, 1]:
			for dz: int in [-1, 0, 1]:
				for body: RID in collision.bodies_of(cell + Vector2i(dx, dz)):
					allowed[body] = true
		for k: int in classes.size():
			var mesh: NavigationMesh = bake_cell(faces, cell, place_cell_size, classes[k])
			if mesh.get_polygon_count() == 0:
				row.append(null)
				continue
			row.append(mesh)
			counts[k] += triangle_count(mesh)
			errors.append_array(floor_misses(space, mesh, allowed, cell, classes[k], place_cell_size))
		meshes[cell] = row
	var parts: PackedStringArray = PackedStringArray()
	for k: int in classes.size():
		parts.append("%s %d" % [classes[k].name, counts[k]])
	lines.append("navigation triangles per class: %s (cell_size %s m, cell_height %s m, %d cells)"
			% [", ".join(parts), cell_size, cell_height, sorted.size()])


## Returns `cell`'s mesh for class index `k`, or null.
func mesh_of(cell: Vector2i, k: int) -> NavigationMesh:
	var row: Array = meshes.get(cell, [])
	return row[k] if k < row.size() else null


## Returns the faces of every triangle that collides, as `add_faces` takes them (corners a, b, c),
## but those of a ground kind in `left_out` (deep water, ADR-0010 Decision 7) wound the other way
## (a, c, b): facing down they are never walkable, yet still solid, so no polygon stands on them
## nor on any ground too little under them for the class's height (the wading bed under the deep
## surface where the two cut the `wade_depth` line apart, story 027).
static func ground_faces(triangles: Array[BuilderTriangle],
		left_out: Array[StringName] = []) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for tri: BuilderTriangle in triangles:
		if not PlaceCollisionBake.collides(tri):
			continue
		var never: bool = left_out.has(tri.ground_kind)
		out.append(tri.a)
		out.append(tri.c if never else tri.b)
		out.append(tri.b if never else tri.c)
	return out


## Bakes one mesh for `nav_class` on the square `cell` from `faces`, by the border rule.
func bake_cell(faces: PackedVector3Array, cell: Vector2i, place_cell_size: float, nav_class: NavClass) -> NavigationMesh:
	var border: float = nav_class.agent_radius + cell_size
	var lo: Vector2 = Vector2(cell) * place_cell_size - Vector2(border, border)
	var hi: Vector2 = Vector2(cell + Vector2i.ONE) * place_cell_size + Vector2(border, border)
	var source: NavigationMeshSourceGeometryData3D = NavigationMeshSourceGeometryData3D.new()
	var kept: PackedVector3Array = PackedVector3Array()
	var y_lo: float = INF
	var y_hi: float = -INF
	for f: int in faces.size() / 3:
		var a: Vector3 = faces[f * 3]
		var b: Vector3 = faces[f * 3 + 1]
		var c: Vector3 = faces[f * 3 + 2]
		if maxf(a.x, maxf(b.x, c.x)) < lo.x or minf(a.x, minf(b.x, c.x)) > hi.x \
				or maxf(a.z, maxf(b.z, c.z)) < lo.y or minf(a.z, minf(b.z, c.z)) > hi.y:
			continue
		kept.append(a)
		kept.append(b)
		kept.append(c)
		y_lo = minf(y_lo, minf(a.y, minf(b.y, c.y)))
		y_hi = maxf(y_hi, maxf(a.y, maxf(b.y, c.y)))
	var mesh: NavigationMesh = NavigationMesh.new()
	mesh.cell_size = cell_size
	mesh.cell_height = cell_height
	mesh.agent_radius = nav_class.agent_radius
	mesh.agent_height = nav_class.agent_height
	mesh.agent_max_climb = nav_class.agent_max_climb
	mesh.agent_max_slope = nav_class.agent_max_slope
	mesh.border_size = border
	if kept.is_empty():
		return mesh
	source.add_faces(kept, Transform3D.IDENTITY)
	var bottom: float = _snap_down(y_lo - HEIGHT_MARGIN, cell_height)
	var top: float = y_hi + nav_class.agent_height + HEIGHT_MARGIN
	mesh.filter_baking_aabb = AABB(Vector3(lo.x, bottom, lo.y), Vector3(hi.x - lo.x, top - bottom, hi.y - lo.y))
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	drop_sealed(mesh, kept)
	return mesh


## Removes from `mesh` every polygon whose centre lies under an up-facing triangle of `faces`
## (the nearest straight above it), keeping the other polygons' corners in order. Returns how many
## were removed.
static func drop_sealed(mesh: NavigationMesh, faces: PackedVector3Array) -> int:
	var buckets: Dictionary[Vector2i, PackedInt32Array] = {}
	for f: int in faces.size() / 3:
		var a: Vector3 = faces[f * 3]
		var b: Vector3 = faces[f * 3 + 1]
		var c: Vector3 = faces[f * 3 + 2]
		var lo: Vector2i = Vector2i(floori(minf(a.x, minf(b.x, c.x)) / SEAL_BUCKET), floori(minf(a.z, minf(b.z, c.z)) / SEAL_BUCKET))
		var hi: Vector2i = Vector2i(floori(maxf(a.x, maxf(b.x, c.x)) / SEAL_BUCKET), floori(maxf(a.z, maxf(b.z, c.z)) / SEAL_BUCKET))
		for x: int in range(lo.x, hi.x + 1):
			for z: int in range(lo.y, hi.y + 1):
				var key: Vector2i = Vector2i(x, z)
				if not buckets.has(key):
					buckets[key] = PackedInt32Array()
				buckets[key].append(f)
	var vertices: PackedVector3Array = mesh.get_vertices()
	var kept: Array[PackedInt32Array] = []
	var dropped: int = 0
	for p: int in mesh.get_polygon_count():
		var polygon: PackedInt32Array = mesh.get_polygon(p)
		var centre: Vector3 = Vector3.ZERO
		for i: int in polygon:
			centre += vertices[i]
		centre /= float(polygon.size())
		var key: Vector2i = Vector2i(floori(centre.x / SEAL_BUCKET), floori(centre.z / SEAL_BUCKET))
		if _sealed(faces, buckets.get(key, PackedInt32Array()), centre):
			dropped += 1
		else:
			kept.append(polygon)
	if dropped == 0:
		return 0
	var used: Dictionary[int, int] = {}
	var out: PackedVector3Array = PackedVector3Array()
	for polygon: PackedInt32Array in kept:
		for i: int in polygon:
			if not used.has(i):
				used[i] = out.size()
				out.append(vertices[i])
	mesh.clear_polygons()
	mesh.set_vertices(out)
	for polygon: PackedInt32Array in kept:
		var remapped: PackedInt32Array = PackedInt32Array()
		for i: int in polygon:
			remapped.append(used[i])
		mesh.add_polygon(remapped)
	return dropped


## Reads the ground kinds file at `path` and returns the ids of the kinds no body may stand on
## (`cannot_stand` or `wade` true; story 013 ruling 6), in file order. Any fault is a line in
## `problems`.
static func refused_kinds(path: String, problems: PackedStringArray) -> Array[StringName]:
	var out: Array[StringName] = []
	var json: JSON = JSON.new()
	if not FileAccess.file_exists(path) or json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("navigation: the ground kinds at %s are missing or do not parse" % path)
		return out
	var rows: Variant = (json.data as Dictionary).get("rows") if json.data is Dictionary else null
	if not rows is Array:
		problems.append("navigation: %s has no 'rows' list" % path)
		return out
	for row: Variant in rows:
		if row is Dictionary and typeof((row as Dictionary).get("id")) == TYPE_STRING \
				and ((row as Dictionary).get("cannot_stand") == true or (row as Dictionary).get("wade") == true):
			out.append(StringName((row as Dictionary)["id"]))
	return out


## Saves `mesh` at `path` with a fixed inner name, so the same mesh gives the same bytes.
static func save_mesh(mesh: NavigationMesh, path: String) -> Error:
	mesh.resource_scene_unique_id = SAVED_ID
	return ResourceSaver.save(mesh, path)


## Returns an empty mesh carrying `nav_class`'s figures, written for a cell with no floor for it.
func empty_mesh(nav_class: NavClass) -> NavigationMesh:
	var mesh: NavigationMesh = NavigationMesh.new()
	mesh.cell_size = cell_size
	mesh.cell_height = cell_height
	mesh.agent_radius = nav_class.agent_radius
	mesh.agent_height = nav_class.agent_height
	mesh.agent_max_climb = nav_class.agent_max_climb
	mesh.agent_max_slope = nav_class.agent_max_slope
	mesh.border_size = nav_class.agent_radius + cell_size
	return mesh


# True when the nearest of `faces` (indices `near`) straight above `point` faces up.
static func _sealed(faces: PackedVector3Array, near: PackedInt32Array, point: Vector3) -> bool:
	var p: Vector2 = Vector2(point.x, point.z)
	var nearest: float = INF
	var up: bool = false
	for f: int in near:
		var a: Vector3 = faces[f * 3]
		var b: Vector3 = faces[f * 3 + 1]
		var c: Vector3 = faces[f * 3 + 2]
		var a2: Vector2 = Vector2(a.x, a.z)
		var v0: Vector2 = Vector2(b.x, b.z) - a2
		var v1: Vector2 = Vector2(c.x, c.z) - a2
		var v2: Vector2 = p - a2
		var d: float = v0.x * v1.y - v1.x * v0.y
		if absf(d) < 1e-9:
			continue
		var v: float = (v2.x * v1.y - v1.x * v2.y) / d
		var w: float = (v0.x * v2.y - v2.x * v0.y) / d
		if v < -1e-6 or w < -1e-6 or v + w > 1.0 + 1e-6:
			continue
		var y: float = a.y + (b.y - a.y) * v + (c.y - a.y) * w
		if y > point.y + 1e-3 and y < nearest:
			nearest = y
			up = (c - a).cross(b - a).y > 0.0
	return up


## Returns the triangles of `mesh`'s polygons (a polygon of n corners is n - 2).
static func triangle_count(mesh: NavigationMesh) -> int:
	var count: int = 0
	for p: int in mesh.get_polygon_count():
		count += maxi(0, mesh.get_polygon(p).size() - 2)
	return count


## Returns one line for each polygon of `mesh` whose centre, or one of whose corners pulled toward
## it, has no body in `allowed` (chunks on layer 1) within 0.5 m plus the class's climb below.
static func floor_misses(space: RID, mesh: NavigationMesh, allowed: Dictionary[RID, bool], cell: Vector2i,
		nav_class: NavClass, place_cell_size: float) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	var vertices: PackedVector3Array = mesh.get_vertices()
	for p: int in mesh.get_polygon_count():
		var polygon: PackedInt32Array = mesh.get_polygon(p)
		var centre: Vector3 = Vector3.ZERO
		for i: int in polygon:
			centre += vertices[i]
		centre /= float(polygon.size())
		var points: PackedVector3Array = PackedVector3Array([centre])
		for i: int in polygon:
			points.append(vertices[i] + (centre - vertices[i]).normalized() * FLOOR_PULL)
		for point: Vector3 in points:
			if _floor_hit(state, point, FLOOR_BELOW + nav_class.agent_max_climb, allowed):
				continue
			var square: Vector2i = Vector2i(floori(point.x / place_cell_size), floori(point.z / place_cell_size))
			out.append("navigation: cell %s, class '%s', map square %d,%d: the polygon at %s has no collision within %s m (plus climb %s m) below %s (ADR-0001 Decision 15)"
					% [PlaceCellWriter.cell_id(cell), nav_class.name, square.x, square.y, PlaceBuilder.point_text(centre),
					FLOOR_BELOW, nav_class.agent_max_climb, PlaceBuilder.point_text(point)])
			break
	return out


## True when a body in `allowed` lies within `below` under `point`. A ray cast exactly on an edge
## two chunk bodies share can miss both (story 090, lead ruling 15), so on a miss it casts again
## `FLOOR_SEAM_STEP` away in plus and minus x and z, and any hit counts.
static func _floor_hit(state: PhysicsDirectSpaceState3D, point: Vector3, below: float, allowed: Dictionary[RID, bool]) -> bool:
	if state == null:
		return false
	if _floor_ray(state, point, below, allowed):
		return true
	for step: Vector3 in [Vector3(FLOOR_SEAM_STEP, 0.0, 0.0), Vector3(-FLOOR_SEAM_STEP, 0.0, 0.0),
			Vector3(0.0, 0.0, FLOOR_SEAM_STEP), Vector3(0.0, 0.0, -FLOOR_SEAM_STEP)]:
		if _floor_ray(state, point + step, below, allowed):
			return true
	return false


static func _floor_ray(state: PhysicsDirectSpaceState3D, point: Vector3, below: float, allowed: Dictionary[RID, bool]) -> bool:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(point + Vector3.UP * FLOOR_ABOVE,
			point + Vector3.DOWN * below, PlaceCollisionBake.LAYER_CHUNK)
	query.hit_back_faces = true
	var hit: Dictionary = state.intersect_ray(query)
	return not hit.is_empty() and allowed.has(hit["rid"])


static func _class_from(row: Variant, i: int, problems: PackedStringArray) -> NavClass:
	if typeof(row) != TYPE_DICTIONARY:
		problems.append("place_nav_knobs: class %d is not an object" % i)
		return null
	var c: NavClass = NavClass.new()
	var fields: Array[String] = ["agent_radius", "agent_height", "agent_max_climb", "agent_max_slope"]
	var ok: bool = true
	if typeof((row as Dictionary).get("name")) != TYPE_STRING:
		problems.append("place_nav_knobs: class %d has no 'name'" % i)
		ok = false
	else:
		c.name = StringName(row["name"])
	for field: String in fields:
		var value: Variant = (row as Dictionary).get(field)
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_nav_knobs: class %d '%s' is missing or not a number" % [i, field])
			ok = false
		else:
			c.set(field, float(value))
	for key: Variant in row:
		if str(key) != "name" and not fields.has(str(key)):
			problems.append("place_nav_knobs: class %d '%s' is not a field" % [i, key])
			ok = false
	return c if ok else null


static func _whole(value: float, step: float) -> bool:
	var n: float = value / step
	return absf(n - roundf(n)) <= STEP_TOLERANCE


static func _snap_down(value: float, step: float) -> float:
	return floorf(value / step) * step
