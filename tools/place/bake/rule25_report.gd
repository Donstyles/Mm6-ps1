## Rule 25, reported (ADR-0001 Decision 15; party-movement-and-camera.md rule 25 and AC-27; place
## pipeline story 013). A warning to whoever lays out the place, never a failure and never written
## to the cells, except the arrival check, which fails the bake.
##
## **The rule-25 mesh.** For each cell, one mesh with `agent_radius` 0.5 m (half the 1.0 m passage),
## `agent_height` 2.0 m, `agent_max_climb` 0.375 m (`step_height` 0.4 m rounded down to the 0.125
## step) and `agent_max_slope` 40 degrees, by `PlaceNavBake`'s border rule.
##
## **What it lists** (story 013 rulings 3 to 5):
## - **Passages under 1.0 by 2.0 m.** Walkable ground (collision triangles with normal y at least
##   cos 40 degrees) is sampled on a `SAMPLE_STEP` grid. A sample must be on the floor mesh (the
##   smallest body: radius one `cell_size`, height `FLOOR_HEIGHT`, so floor under a solid is left
##   out), on a part of it joined by shared edges to floor the rule-25 mesh covers (so floor sealed
##   inside a solid, which the engine meshes, is left out), not under an up-facing collision
##   triangle (the inside of a solid), and off the rule-25 mesh. A
##   sample off it whose ceiling is under 2.0 m, or whose width (the least, over four horizontal
##   axes and three heights, of the distances to collision either way) is under 1.0 m, is part of a
##   passage. A sample with collision within `COVERED` above it is under something and passed.
##   Touching samples make one passage, listed once with its narrowest width and lowest ceiling.
## - **Risers over 0.4 m.** At the middle of the top edge of each steep collision face (normal y
##   under 0.5), ground is sought just either side within 2.0 m below; walkable ground on both
##   sides, one at the edge's height, with a drop over `step_height` and under 2.0 m, is a riser.
##   One line a builder call and drop. A sample whose ray starts inside a solid (the nearest
##   collision straight above it is a face seen from behind, `inside_solid`) is skipped: the back
##   of a tread tucked into a mass is no riser, and its ray would find the floor under the mass
##   (place pipeline story 043 lead ruling 5). An open side stays listed.
## - **Slopes over 40 degrees.** Collision faces walkable by Decision 6 (normal y above 0.5) and
##   steeper than 40 degrees. One line a builder call.
## - **Gap candidates** (story 013c). From the middle of each walkable edge (an edge of one
##   walkable collision triangle only), outward and level: walkable ground within `step_height` of
##   the edge's height, first found past `GAP_STEP` and within `GAP_REACH`, with the way clear at
##   `GAP_CLEAR_HEIGHTS` and no walkable ground below the gap's middle (sought from 0.25 m above
##   the higher of the two sides, story 024 ruling 10) down to 1 m under the place's lowest
##   collision (below the fall-out height). One line a pair of builder calls,
##   naming both edges and the width.
##   Gaps from a part's walkable edge, or to a part's walkable ground, reach `PART_GAP_REACH`
##   (story 014 ruling 1); the parts stand at rest, each its own body on `LAYER_RIDE`.
## - **Ridden tops** (story 013c, finished with story 014): every part with a walkable face is a
##   carrying part; its walkable faces, seen from above, must hold a `RIDDEN_DISC` disc. One line a
##   part that does not, naming its id, its first walkable face's call and the widest disc it holds.
## - **Walkable faces with no ground kind** (story 013c, Decision 14): one line a builder call.
## - **Order.** The mesh line, then slopes, risers (builder order), passages (by place), ridden
##   tops (part order), gap candidates (by their text), faces with no kind (builder order).
## - **Arrivals** (`check_arrivals`, fails the bake): an arrival whose ground below is a part, or
##   no chunk at all, or a refused ground kind (those with `cannot_stand` or `wade`), or that has
##   no room for a 0.4 by 1.8 m cylinder standing `LIFT` above its ground.
##
## Example: `var r := PlaceRule25Report.new(nav); r.run(triangles, collision, cells, 64.0, space)`.
class_name PlaceRule25Report
extends RefCounted

## The rule-25 body (rule 25: passages 1.0 by 2.0 m; `step_height` 0.4 m; `max_slope` 40 degrees).
const RADIUS: float = 0.5
const HEIGHT: float = 2.0
const CLIMB: float = 0.375
const SLOPE: float = 40.0
const PASSAGE_WIDTH: float = 1.0
const PASSAGE_HEIGHT: float = 2.0
const STEP_HEIGHT: float = 0.4
## Decision 6's walkable ground: normal y above this.
const WALKABLE_Y: float = 0.5
## The floor mesh's height: the smallest roster body (0.3 m) rounded up to the 0.125 step.
const FLOOR_HEIGHT: float = 0.375
## The ground sample spacing, in metres.
const SAMPLE_STEP: float = 0.25
## A sample with collision this near above it is covered, not a passage.
const COVERED: float = 0.3
## The heights above the ground at which a passage's width is measured.
const WIDTH_HEIGHTS: Array[float] = [0.45, 1.0, 1.75]
## How far a riser's ground is sought beside its top edge.
const RISER_SIDE: float = 0.05
## How far up `inside_solid` looks for the face a point may lie behind.
const INSIDE_REACH: float = 100.0
## How near a riser's upper ground must be to its top edge's height.
const RISER_TOP: float = 0.05
## How near a point must be to a polygon's mean height to count as on it: more than the 0.25 m the
## mesh stands above the floor (measured, story 013), less than a riser over `step_height`.
const ON_MESH_HEIGHT: float = 0.375
## Gap candidates: how far across a gap is sought (ADR-0001 Decision 15), the sampling step, and
## the heights above the edge at which the way across must be clear.
const GAP_REACH: float = 3.5
const GAP_STEP: float = 0.125
const GAP_CLEAR_HEIGHTS: Array[float] = [0.45, 1.0]
## A gap reaches this far when a part is on either side (ADR-0001 Decision 15; story 014 ruling 1).
const PART_GAP_REACH: float = 4.5
## The disc a ridden top must hold (ADR-0001 Decision 15; Movement AC-27's platforms), and the
## spacing of the centres tried.
const RIDDEN_DISC: float = 1.6
const DISC_STEP: float = 0.05
## The layer of the parts' own bodies while gaps are sought, clear of the game's three and of the
## collision bake's one body of every part.
const LAYER_RIDE: int = 1 << 22
## Halvings that refine a gap's width.
const GAP_REFINE: int = 12
## The arrival body (Movement rule 1) and how far above its ground it is tested.
const ARRIVAL_RADIUS: float = 0.4
const ARRIVAL_HEIGHT: float = 1.8
const LIFT: float = 0.05
## How far above and below an arrival point its ground is sought.
const ARRIVAL_ABOVE: float = 0.5
const ARRIVAL_BELOW: float = 1.0

## The report's lines.
var lines: PackedStringArray = PackedStringArray()
## Per cell, the rule-25 mesh (null where none).
var meshes: Dictionary[Vector2i, NavigationMesh] = {}
## Per cell, the floor mesh the passage samples must stand on (null where none).
var floors: Dictionary[Vector2i, NavigationMesh] = {}
## Per cell, one byte a floor polygon: 1 when it is joined to floor the rule-25 mesh covers.
var joined: Dictionary[Vector2i, PackedByteArray] = {}

var _nav: PlaceNavBake = null
## Per mesh, its polygons' outlines indexed in plan (story 017: the samples' searches).
var _lookups: Dictionary[NavigationMesh, MeshLookup] = {}

## The plan index's square for the rule-25 searches, in metres.
const LOOKUP_SQUARE: float = 4.0
## A triangle's plan rectangle is grown this much, so the barycentric test's own slack stays inside.
const LOOKUP_SLACK: float = 0.001
## The side of `under_solid`'s index squares, in metres (any side gives the same answer; a small
## one reads fewer triangles).
const SOLID_SQUARE: float = 0.5


## One navigation mesh's polygons, their outlines and mean heights read once and indexed in plan,
## for `polygon_at`: the first polygon in mesh order that holds the point, as a search of every
## polygon would find it.
class MeshLookup:
	extends RefCounted

	var _outlines: Array[PackedVector2Array] = []
	var _heights: PackedFloat64Array = PackedFloat64Array()
	var _index: PlaceFlatIndex = PlaceFlatIndex.new(LOOKUP_SQUARE)

	## Reads `mesh`'s polygons once.
	func _init(mesh: NavigationMesh) -> void:
		var vertices: PackedVector3Array = mesh.get_vertices()
		for i: int in mesh.get_polygon_count():
			var polygon: PackedInt32Array = mesh.get_polygon(i)
			var outline: PackedVector2Array = PackedVector2Array()
			var y: float = 0.0
			var corners: PackedVector3Array = PackedVector3Array()
			for k: int in polygon:
				outline.append(Vector2(vertices[k].x, vertices[k].z))
				y += vertices[k].y
				corners.append(vertices[k])
			_outlines.append(outline)
			_heights.append(y / float(polygon.size()))
			_index.add(i, PlaceFlatIndex.plan_rect(corners).grow(LOOKUP_SLACK))

	## The index of the first polygon under or over `point` (within `ON_MESH_HEIGHT`), or -1.
	func polygon_at(point: Vector3) -> int:
		var p: Vector2 = Vector2(point.x, point.z)
		for i: int in _index.at(p):
			if absf(_heights[i] - point.y) <= ON_MESH_HEIGHT and Geometry2D.is_point_in_polygon(p, _outlines[i]):
				return i
		return -1


## The colliding builder triangles indexed in plan, for `under_solid`'s search.
var _solids: PlaceFlatIndex = null
# Per builder triangle, for `under_solid`: its plan corners, its corners' heights, and 1 when it is
# usable (not flat in plan) and faces up (bit 2).
var _solid_plan: PackedVector2Array = PackedVector2Array()
var _solid_y: PackedFloat64Array = PackedFloat64Array()
var _solid_flags: PackedByteArray = PackedByteArray()


## Takes the navigation bake whose `cell_size` and `cell_height` the rule-25 mesh uses.
func _init(nav: PlaceNavBake) -> void:
	_nav = nav


## Returns the rule-25 body as a class.
static func body() -> NavClass:
	var c: NavClass = NavClass.new()
	c.name = &"rule_25"
	c.agent_radius = RADIUS
	c.agent_height = HEIGHT
	c.agent_max_climb = CLIMB
	c.agent_max_slope = SLOPE
	return c


## Returns the floor body: the smallest that stands anywhere a body could.
func floor_body() -> NavClass:
	var c: NavClass = body()
	c.name = &"floor"
	c.agent_radius = _nav.cell_size
	c.agent_height = FLOOR_HEIGHT
	return c


## Bakes the rule-25 mesh for each of `cells` from `triangles` and lists passages, risers and
## slopes into `lines`, casting in `space` against `collision`'s bodies (after `add_bodies`).
func run(triangles: Array[BuilderTriangle], collision: PlaceCollisionBake, cells: Array[Vector2i],
		place_cell_size: float, space: RID, parts: Array[PlacePart] = []) -> void:
	var faces: PackedVector3Array = PlaceNavBake.ground_faces(triangles, _nav.left_out)
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	var mask: int = PlaceCollisionBake.LAYER_CHUNK | PlaceCollisionBake.LAYER_BODY_ONLY
	var cell_triangles: int = 0
	for cell: Vector2i in cells:
		var mesh: NavigationMesh = _nav.bake_cell(faces, cell, place_cell_size, body())
		meshes[cell] = mesh if mesh.get_polygon_count() > 0 else null
		var floor_mesh: NavigationMesh = _nav.bake_cell(faces, cell, place_cell_size, floor_body())
		floors[cell] = floor_mesh if floor_mesh.get_polygon_count() > 0 else null
		for held: NavigationMesh in [meshes[cell], floors[cell]]:
			if held != null:
				_lookups[held] = MeshLookup.new(held)
		joined[cell] = _joined(floor_mesh, _lookups.get(meshes[cell]) if meshes[cell] != null else null)
		cell_triangles += PlaceNavBake.triangle_count(mesh)
	lines.append("rule 25: the mesh (radius %s m, height %s m, climb %s m, slope %s degrees) has %d triangles"
			% [RADIUS, HEIGHT, CLIMB, SLOPE, cell_triangles])
	if state == null:
		lines.append("rule 25: no physics space; passages and risers not measured")
		return
	_slopes(triangles)
	_risers(triangles, state, mask)
	_passages(triangles, cells, place_cell_size, state, mask)
	_ridden_tops(triangles, parts)
	_gaps(triangles, collision, state, mask)
	_no_kind(triangles)


## Returns one line for each arrival in `placements` that fails (ADR-0001 Decision 15): ground
## below it on a part or on no chunk, a kind in `refused`, or no room for the 0.4 by 1.8 m cylinder.
func check_arrivals(placements: Array[PlacementInfo], collision: PlaceCollisionBake, refused: Array[StringName],
		space: RID) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	var mask: int = PlaceCollisionBake.LAYER_CHUNK | PlaceCollisionBake.LAYER_PART | PlaceCollisionBake.LAYER_BODY_ONLY
	for placement: PlacementInfo in placements:
		if not placement.arrival:
			continue
		var at: Vector3 = placement.transform.origin
		var label: String = "rule 25: arrival '%s' at %s" % [placement.id, PlaceBuilder.point_text(at)]
		if state == null:
			out.append("%s: no physics space to test it in" % label)
			continue
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(at + Vector3.UP * ARRIVAL_ABOVE,
				at + Vector3.DOWN * ARRIVAL_BELOW, mask)
		query.hit_back_faces = true
		var hit: Dictionary = state.intersect_ray(query)
		if hit.is_empty():
			out.append("%s is on no chunk: no ground within %s m below" % [label, ARRIVAL_BELOW])
			continue
		var rid: RID = hit["rid"]
		if PhysicsServer3D.body_get_collision_layer(rid) & PlaceCollisionBake.LAYER_PART:
			out.append("%s stands on a part, not on a chunk" % label)
			continue
		var j: int = collision.bodies.find(rid)
		var kind: StringName = collision.chunks[j].kind_of_face(int(hit["face_index"])) if j >= 0 else &""
		if refused.has(kind):
			out.append("%s stands on ground kind '%s', where no body may stand" % [label, kind])
			continue
		var cylinder: CylinderShape3D = CylinderShape3D.new()
		cylinder.radius = ARRIVAL_RADIUS
		cylinder.height = ARRIVAL_HEIGHT
		var shape: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
		shape.shape = cylinder
		shape.collision_mask = mask
		shape.transform = Transform3D(Basis.IDENTITY, (hit["position"] as Vector3) + Vector3.UP * (LIFT + ARRIVAL_HEIGHT * 0.5))
		if not state.intersect_shape(shape, 1).is_empty():
			out.append("%s has no room for a %s by %s m cylinder %s m above its ground"
					% [label, ARRIVAL_RADIUS, ARRIVAL_HEIGHT, LIFT])
	return out


func _slopes(triangles: Array[BuilderTriangle]) -> void:
	var limit: float = cos(deg_to_rad(SLOPE))
	var seen: Dictionary[String, bool] = {}
	for tri: BuilderTriangle in triangles:
		if not PlaceCollisionBake.collides(tri):
			continue
		var n: Vector3 = tri.facing().normalized()
		if n.y <= WALKABLE_Y or n.y >= limit - 1e-6:
			continue
		var angle: float = rad_to_deg(acos(clampf(n.y, -1.0, 1.0)))
		var key: String = "%s|%.1f" % [tri.call_label(), angle]
		if seen.has(key):
			continue
		seen[key] = true
		lines.append("rule 25: slope %.1f degrees, over %s: %s at %s" % [angle, SLOPE, tri.call_label(),
				PlaceBuilder.point_text((tri.a + tri.b + tri.c) / 3.0)])


func _risers(triangles: Array[BuilderTriangle], state: PhysicsDirectSpaceState3D, mask: int) -> void:
	var seen: Dictionary[String, bool] = {}
	for tri: BuilderTriangle in triangles:
		if not PlaceCollisionBake.collides(tri):
			continue
		var n: Vector3 = tri.facing().normalized()
		if absf(n.y) >= WALKABLE_Y:
			continue
		var side: Vector3 = Vector3(n.x, 0.0, n.z).normalized() * RISER_SIDE
		var corners: Array[Vector3] = [tri.a, tri.b, tri.c]
		corners.sort_custom(func(p: Vector3, q: Vector3) -> bool: return p.y > q.y)
		var top: Vector3 = (corners[0] + corners[1]) * 0.5
		if absf(corners[0].y - corners[1].y) > RISER_TOP:
			top = corners[0]
		var front: float = _ground_below(state, top + side, mask)
		var back: float = _ground_below(state, top - side, mask)
		if is_nan(front) or is_nan(back):
			continue
		var high: float = maxf(front, back)
		var drop: float = absf(front - back)
		if absf(high - top.y) > RISER_TOP or drop <= STEP_HEIGHT + 1e-3 or drop >= PASSAGE_HEIGHT:
			continue
		if inside_solid(state, top + side + Vector3.UP * 0.25, mask) or inside_solid(state, top - side + Vector3.UP * 0.25, mask):
			continue
		var key: String = "%s|%.2f" % [tri.call_label(), drop]
		if seen.has(key):
			continue
		seen[key] = true
		lines.append("rule 25: riser %.2f m, over %s m: %s at %s" % [drop, STEP_HEIGHT, tri.call_label(),
				PlaceBuilder.point_text(top)])


func _gaps(triangles: Array[BuilderTriangle], collision: PlaceCollisionBake, state: PhysicsDirectSpaceState3D,
		mask: int) -> void:
	var out_lines: Array[String] = []
	for row: Dictionary in gaps(triangles, collision, state, mask, STEP_HEIGHT, GAP_REACH, PART_GAP_REACH):
		out_lines.append(row["text"])
	out_lines.sort()
	lines.append_array(PackedStringArray(out_lines))


## Returns the gap candidates (story 013c's method) with `step_height` for "ground across",
## `reach` for a gap between two still floors and `part_reach` when a part is on either side
## (party movement story 016 passes Movement's figures). One dictionary a pair of builder calls
## and width: `text` (the report's line), `width`, `at` (the near edge's middle), `near` and `far`
## (the two calls), `near_edge` and `far_edge` (each `[a, b]`), `near_face` and `far_face` (the two
## edges' faces) and `below_face` (the first face straight below the gap's middle, too steep to
## walk, or -1 for none), each an index into `triangles`. Order: by `text`.
## The ray below the gap's middle starts 0.25 m above the higher of the two sides (the near
## edge's middle and the far ground found), so on rising ground it starts over the surface
## (place pipeline story 024, lead ruling 10).
## With `both_ways`, a pair found from each of its two sides is a row each (one row a near call, far
## call and width), so a caller that keeps only some near sides still sees the other (place
## pipeline story 026, lead ruling 9); without it, one row a pair whichever side found it first.
func gaps(triangles: Array[BuilderTriangle], collision: PlaceCollisionBake, state: PhysicsDirectSpaceState3D,
		mask: int, step_height: float, reach: float, part_reach: float, both_ways: bool = false) -> Array[Dictionary]:
	var edges: Dictionary[String, Array] = {}
	var lowest: float = INF
	var part_faces: Dictionary[int, PackedVector3Array] = {}
	var part_sources: Dictionary[int, PackedInt32Array] = {}
	for t: int in triangles.size():
		var tri: BuilderTriangle = triangles[t]
		var on_part: bool = tri.part >= 0 and tri.solid and not tri.is_sprite()
		if not PlaceCollisionBake.collides(tri) and not on_part:
			continue
		if on_part:
			if not part_faces.has(tri.part):
				part_faces[tri.part] = PackedVector3Array()
				part_sources[tri.part] = PackedInt32Array()
			part_faces[tri.part].append_array(PackedVector3Array([tri.a, tri.b, tri.c]))
			part_sources[tri.part].append(t)
		else:
			lowest = minf(lowest, minf(tri.a.y, minf(tri.b.y, tri.c.y)))
		if tri.facing().normalized().y <= WALKABLE_Y:
			continue
		var corners: Array[Vector3] = [tri.a, tri.b, tri.c]
		for k: int in 3:
			var a: Vector3 = corners[k]
			var b: Vector3 = corners[(k + 1) % 3]
			var key: String = _edge_key(a, b)
			if not edges.has(key):
				edges[key] = []
			edges[key].append([t, a, b, corners[(k + 2) % 3]])
	var bodies: Dictionary[RID, PackedInt32Array] = {}
	var shapes: Array[ConcavePolygonShape3D] = []
	var space: RID = PhysicsServer3D.body_get_space(collision.bodies[0]) if not collision.bodies.is_empty() else RID()
	var keys: Array[int] = part_faces.keys()
	keys.sort()
	for p: int in keys:
		if not space.is_valid():
			break
		var shape: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(part_faces[p])
		shapes.append(shape)
		var body: RID = PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
		PhysicsServer3D.body_add_shape(body, shape.get_rid())
		PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D.IDENTITY)
		PhysicsServer3D.body_set_collision_layer(body, LAYER_RIDE)
		PhysicsServer3D.body_set_collision_mask(body, 0)
		PhysicsServer3D.body_set_space(body, space)
		bodies[body] = part_sources[p]
	var reach_mask: int = mask | LAYER_RIDE
	var found: Dictionary[String, Dictionary] = {}
	for key: String in edges:
		if edges[key].size() != 1:
			continue
		var row: Array = edges[key][0]
		var near: BuilderTriangle = triangles[row[0]]
		var a: Vector3 = row[1]
		var b: Vector3 = row[2]
		var mid: Vector3 = (a + b) * 0.5
		var out: Vector3 = Vector3(b.z - a.z, 0.0, a.x - b.x).normalized()
		if out.dot((row[3] as Vector3) - mid) > 0.0:
			out = -out
		var far: float = NAN
		var d: float = GAP_STEP
		while d <= part_reach + 1e-6:
			var seen: Dictionary = _ground_level(state, mid + out * d, mid.y, reach_mask, step_height)
			if not seen.is_empty():
				if d <= reach + 1e-6 or near.part >= 0 or bodies.has(seen["rid"]):
					far = d
				break
			d += GAP_STEP
		if is_nan(far) or far <= GAP_STEP + 1e-6:
			continue
		var lo: float = far - GAP_STEP
		var hi: float = far
		for i: int in GAP_REFINE:
			var m: float = (lo + hi) * 0.5
			if _ground_level(state, mid + out * m, mid.y, reach_mask, step_height).is_empty():
				lo = m
			else:
				hi = m
		var blocked: bool = false
		for h: float in GAP_CLEAR_HEIGHTS:
			blocked = blocked or _cast(state, mid + Vector3.UP * h, out, hi, reach_mask) < hi - 1e-3
		if blocked:
			continue
		var hit: Dictionary = _ground_level(state, mid + out * (hi + GAP_STEP * 0.5), mid.y, reach_mask, step_height)
		if hit.is_empty():
			continue
		var middle: Vector3 = mid + out * (hi * 0.5)
		var top: float = maxf(mid.y, (hit["position"] as Vector3).y)
		var below: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
				Vector3(middle.x, top + 0.25, middle.z), Vector3(middle.x, lowest - 1.0, middle.z), reach_mask)
		below.hit_back_faces = true
		var under: Dictionary = state.intersect_ray(below)
		if not under.is_empty() and (under["normal"] as Vector3).y > WALKABLE_Y:
			continue
		var far_face: int = _source_face(hit, collision, bodies)
		if far_face < 0:
			continue
		var other: BuilderTriangle = triangles[far_face]
		var far_edge: Array[Vector3] = _nearest_edge(other, mid + out * hi)
		var labels: Array[String] = [near.call_label(), other.call_label()]
		if not both_ways:
			labels.sort()
		var pair: String = "%s|%s|%.2f" % [labels[0], labels[1], hi]
		if found.has(pair):
			continue
		found[pair] = {"text": "rule 25: gap candidate %.2f m wide, nothing below: %s edge %s to %s edge %s" % [hi,
				near.call_label(), edge_text(a, b), other.call_label(), edge_text(far_edge[0], far_edge[1])],
				"width": hi, "at": mid, "near": near.call_label(), "far": other.call_label(),
				"near_edge": [a, b], "far_edge": far_edge, "near_face": row[0], "far_face": far_face,
				"below_face": _source_face(under, collision, bodies) if not under.is_empty() else -1}
	for body: RID in bodies:
		PhysicsServer3D.free_rid(body)
	shapes.clear()
	var rows: Array[Dictionary] = []
	rows.assign(found.values())
	rows.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return String(p["text"]) < String(q["text"]))
	return rows


func _ridden_tops(triangles: Array[BuilderTriangle], parts: Array[PlacePart]) -> void:
	for p: int in parts.size():
		var tops: Array[BuilderTriangle] = []
		for tri: BuilderTriangle in triangles:
			if tri.part == p and tri.solid and not tri.is_sprite() and tri.facing().normalized().y > WALKABLE_Y:
				tops.append(tri)
		if tops.is_empty():
			continue
		var widest: float = largest_disc(tops)
		if widest < RIDDEN_DISC - 1e-6:
			lines.append("rule 25: ridden top holds no %.1f m disc: part '%s' (%s) holds at most %.2f m"
					% [RIDDEN_DISC, parts[p].id, tops[0].call_label(), widest])


## Returns the diameter of the widest disc that `tops` (walkable faces) hold, seen from above:
## the largest, over centres on a `DISC_STEP` grid inside them, of twice the distance to their
## nearest outer edge (an edge of one face only).
static func largest_disc(tops: Array[BuilderTriangle]) -> float:
	var count: Dictionary[String, int] = {}
	var ends: Dictionary[String, Array] = {}
	var box: Rect2 = Rect2(Vector2(tops[0].a.x, tops[0].a.z), Vector2.ZERO)
	for tri: BuilderTriangle in tops:
		var corners: Array[Vector3] = [tri.a, tri.b, tri.c]
		for k: int in 3:
			var a: Vector3 = corners[k]
			var b: Vector3 = corners[(k + 1) % 3]
			var key: String = _edge_key(a, b)
			count[key] = count.get(key, 0) + 1
			ends[key] = [Vector2(a.x, a.z), Vector2(b.x, b.z)]
			box = box.expand(Vector2(a.x, a.z))
	var outer: Array[Array] = []
	for key: String in count:
		if count[key] == 1:
			outer.append(ends[key])
	var best: float = 0.0
	var nx: int = int(floor(box.size.x / DISC_STEP + 1e-6))
	var nz: int = int(floor(box.size.y / DISC_STEP + 1e-6))
	for i: int in nx + 1:
		for k: int in nz + 1:
			var p: Vector2 = box.position + Vector2(i * DISC_STEP, k * DISC_STEP)
			var inside: bool = false
			for tri: BuilderTriangle in tops:
				inside = inside or Geometry2D.point_is_inside_triangle(p, Vector2(tri.a.x, tri.a.z),
						Vector2(tri.b.x, tri.b.z), Vector2(tri.c.x, tri.c.z))
			if not inside:
				continue
			var least: float = INF
			for edge: Array in outer:
				least = minf(least, p.distance_to(Geometry2D.get_closest_point_to_segment(p, edge[0], edge[1])))
			best = maxf(best, least)
	return best * 2.0


func _no_kind(triangles: Array[BuilderTriangle]) -> void:
	var seen: Dictionary[String, bool] = {}
	for tri: BuilderTriangle in triangles:
		if not PlaceCollisionBake.collides(tri) or tri.ground_kind != &"" or tri.facing().normalized().y <= WALKABLE_Y:
			continue
		if seen.has(tri.call_label()):
			continue
		seen[tri.call_label()] = true
		lines.append("rule 25: no ground kind on a walkable face: %s at %s" % [tri.call_label(),
				PlaceBuilder.point_text((tri.a + tri.b + tri.c) / 3.0)])


# The index into the builder's triangles of the face a ray `hit` struck, in the cells' collision or
# in a part's body of `bodies`, or -1.
static func _source_face(hit: Dictionary, collision: PlaceCollisionBake, bodies: Dictionary[RID, PackedInt32Array]) -> int:
	var face: int = int(hit["face_index"])
	var j: int = collision.bodies.find(hit["rid"])
	if j >= 0 and face >= 0 and face < collision.face_sources[j].size():
		return collision.face_sources[j][face]
	if bodies.has(hit["rid"]) and face >= 0 and face < bodies[hit["rid"]].size():
		return bodies[hit["rid"]][face]
	return -1


# The hit of walkable ground under `at` within `step` of `level`, or an empty dictionary.
func _ground_level(state: PhysicsDirectSpaceState3D, at: Vector3, level: float, mask: int, step: float) -> Dictionary:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(Vector3(at.x, level + step + 0.01, at.z),
			Vector3(at.x, level - step, at.z), mask)
	query.hit_back_faces = true
	var hit: Dictionary = state.intersect_ray(query)
	if hit.is_empty() or (hit["normal"] as Vector3).y <= WALKABLE_Y:
		return {}
	return hit


# The edge of `tri` nearest `point` seen from above, its ends in a fixed order.
static func _nearest_edge(tri: BuilderTriangle, point: Vector3) -> Array[Vector3]:
	var corners: Array[Vector3] = [tri.a, tri.b, tri.c]
	var best: Array[Vector3] = [tri.a, tri.b]
	var least: float = INF
	var p: Vector2 = Vector2(point.x, point.z)
	for k: int in 3:
		var a: Vector3 = corners[k]
		var b: Vector3 = corners[(k + 1) % 3]
		var on: Vector2 = Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))
		if on.distance_to(p) < least - 1e-9:
			least = on.distance_to(p)
			best = [a, b]
	return best


static func _edge_key(a: Vector3, b: Vector3) -> String:
	var ka: String = "%d|%d|%d" % [roundi(a.x * 1000.0), roundi(a.y * 1000.0), roundi(a.z * 1000.0)]
	var kb: String = "%d|%d|%d" % [roundi(b.x * 1000.0), roundi(b.y * 1000.0), roundi(b.z * 1000.0)]
	return ka + "/" + kb if ka < kb else kb + "/" + ka


## The edge from `a` to `b` as a report quotes it, the lesser end (by x, then z, then y) first.
static func edge_text(a: Vector3, b: Vector3) -> String:
	var first: Vector3 = a
	var second: Vector3 = b
	if b.x < a.x or (b.x == a.x and (b.z < a.z or (b.z == a.z and b.y < a.y))):
		first = b
		second = a
	return "%s-%s" % [PlaceBuilder.point_text(first), PlaceBuilder.point_text(second)]


## True when `point` lies inside a solid in `state`: the nearest collision straight above it, within
## `INSIDE_REACH`, is a face seen from behind. Two rays up, one hitting back faces and one not; the
## shapes are concave meshes, which a point query does not see inside.
static func inside_solid(state: PhysicsDirectSpaceState3D, point: Vector3, mask: int) -> bool:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(point, point + Vector3.UP * INSIDE_REACH, mask)
	query.hit_back_faces = true
	var any: Dictionary = state.intersect_ray(query)
	if any.is_empty():
		return false
	query.hit_back_faces = false
	var front: Dictionary = state.intersect_ray(query)
	return front.is_empty() or point.distance_to(front["position"]) > point.distance_to(any["position"]) + 1e-3


# The height of walkable ground under `at` within 2.0 m below (rays from 0.25 m above), or NAN.
func _ground_below(state: PhysicsDirectSpaceState3D, at: Vector3, mask: int) -> float:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.25,
			at + Vector3.DOWN * PASSAGE_HEIGHT, mask)
	query.hit_back_faces = true
	var hit: Dictionary = state.intersect_ray(query)
	if hit.is_empty() or (hit["normal"] as Vector3).y <= WALKABLE_Y:
		return NAN
	return (hit["position"] as Vector3).y


func _passages(triangles: Array[BuilderTriangle], cells: Array[Vector2i], place_cell_size: float,
		state: PhysicsDirectSpaceState3D, mask: int) -> void:
	var limit: float = cos(deg_to_rad(SLOPE))
	var narrow: Dictionary[Vector3i, Vector3] = {}
	var widths: Dictionary[Vector3i, float] = {}
	var heights: Dictionary[Vector3i, float] = {}
	var in_cells: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		in_cells[cell] = true
	for tri: BuilderTriangle in triangles:
		if not PlaceCollisionBake.collides(tri):
			continue
		var n: Vector3 = tri.facing().normalized()
		if n.y < limit - 1e-6:
			continue
		for point: Vector3 in _samples(tri):
			var cell: Vector2i = Vector2i(floori(point.x / place_cell_size), floori(point.z / place_cell_size))
			if not in_cells.has(cell) or _lookup_at(meshes.get(cell), point) >= 0:
				continue
			var on_floor: int = _lookup_at(floors.get(cell), point)
			if on_floor < 0 or joined[cell][on_floor] == 0 or under_solid(triangles, point):
				continue
			var ceiling: float = _cast(state, point + Vector3.UP * 0.01, Vector3.UP, PASSAGE_HEIGHT, mask)
			if ceiling < COVERED:
				continue
			var width: float = INF
			for h: float in WIDTH_HEIGHTS:
				for axis: Vector3 in [Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 1).normalized(), Vector3(1, 0, -1).normalized()]:
					var from: Vector3 = point + Vector3.UP * h
					width = minf(width, _cast(state, from, axis, PASSAGE_WIDTH, mask) + _cast(state, from, -axis, PASSAGE_WIDTH, mask))
			if width >= PASSAGE_WIDTH - 1e-4 and ceiling >= PASSAGE_HEIGHT - 1e-4:
				continue
			var key: Vector3i = Vector3i(roundi(point.x / SAMPLE_STEP), roundi(point.y / SAMPLE_STEP), roundi(point.z / SAMPLE_STEP))
			narrow[key] = point
			widths[key] = width
			heights[key] = ceiling
	var keys: Array[Vector3i] = narrow.keys()
	keys.sort()
	var done: Dictionary[Vector3i, bool] = {}
	for start: Vector3i in keys:
		if done.has(start):
			continue
		var least_width: float = INF
		var least_height: float = INF
		var at: Vector3 = narrow[start]
		var open: Array[Vector3i] = [start]
		done[start] = true
		while not open.is_empty():
			var key: Vector3i = open.pop_back()
			if widths[key] < least_width:
				least_width = widths[key]
				at = narrow[key]
			least_height = minf(least_height, heights[key])
			for dx: int in [-1, 0, 1]:
				for dy: int in [-1, 0, 1]:
					for dz: int in [-1, 0, 1]:
						var next: Vector3i = key + Vector3i(dx, dy, dz)
						if narrow.has(next) and not done.has(next):
							done[next] = true
							open.append(next)
		lines.append("rule 25: passage under %s by %s m at %s: %.2f m wide, %.2f m high"
				% [PASSAGE_WIDTH, PASSAGE_HEIGHT, PlaceBuilder.point_text(at), minf(least_width, PASSAGE_WIDTH * 2.0),
				least_height])


# Grid points on `tri`'s plane inside its outline seen from above, every SAMPLE_STEP from 0.125.
func _samples(tri: BuilderTriangle) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	var a: Vector2 = Vector2(tri.a.x, tri.a.z)
	var b: Vector2 = Vector2(tri.b.x, tri.b.z)
	var c: Vector2 = Vector2(tri.c.x, tri.c.z)
	var outline: PackedVector2Array = PackedVector2Array([a, b, c])
	var half: float = SAMPLE_STEP * 0.5
	var x: float = floorf(minf(a.x, minf(b.x, c.x)) / SAMPLE_STEP) * SAMPLE_STEP + half
	var x_end: float = maxf(a.x, maxf(b.x, c.x))
	while x < x_end:
		var z: float = floorf(minf(a.y, minf(b.y, c.y)) / SAMPLE_STEP) * SAMPLE_STEP + half
		var z_end: float = maxf(a.y, maxf(b.y, c.y))
		while z < z_end:
			var p: Vector2 = Vector2(x, z)
			if Geometry2D.is_point_in_polygon(p, outline):
				var w: Vector3 = bary(p, a, b, c)
				out.append(tri.a * w.x + tri.b * w.y + tri.c * w.z)
			z += SAMPLE_STEP
		x += SAMPLE_STEP
	return out


## The barycentric weights of `p` in the plan triangle `a`, `b`, `c` (weights of a, b, c).
static func bary(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> Vector3:
	var v0: Vector2 = b - a
	var v1: Vector2 = c - a
	var v2: Vector2 = p - a
	var d: float = v0.x * v1.y - v1.x * v0.y
	if absf(d) < 1e-12:
		return Vector3(1, 0, 0)
	var v: float = (v2.x * v1.y - v1.x * v2.y) / d
	var w: float = (v0.x * v2.y - v2.x * v0.y) / d
	return Vector3(1.0 - v - w, v, w)


# The index of the polygon of `mesh` under or over `point` (within `ON_MESH_HEIGHT`), or -1,
# through the mesh's `MeshLookup`.
func _lookup_at(mesh: NavigationMesh, point: Vector3) -> int:
	if mesh == null:
		return -1
	if not _lookups.has(mesh):
		_lookups[mesh] = MeshLookup.new(mesh)
	return _lookups[mesh].polygon_at(point)


## True when the nearest colliding triangle straight above `point` faces up (inside a solid). Only
## the triangles whose plan rectangles touch `point`'s index square are read, in builder order: a
## triangle holding the point in plan is always among them, so the answer is a full search's.
## The index is built on the first call from `triangles`; pass the same list every time.
func under_solid(triangles: Array[BuilderTriangle], point: Vector3) -> bool:
	if _solids == null:
		_solids = PlaceFlatIndex.new(SOLID_SQUARE)
		_solid_plan.resize(triangles.size() * 3)
		_solid_y.resize(triangles.size() * 3)
		_solid_flags.resize(triangles.size())
		for i: int in triangles.size():
			var tri: BuilderTriangle = triangles[i]
			if PlaceCollisionBake.collides(tri):
				_solids.add(i, PlaceFlatIndex.plan_rect(PackedVector3Array([tri.a, tri.b, tri.c])).grow(LOOKUP_SLACK))
				var a: Vector2 = Vector2(tri.a.x, tri.a.z)
				var b: Vector2 = Vector2(tri.b.x, tri.b.z)
				var c: Vector2 = Vector2(tri.c.x, tri.c.z)
				_solid_plan[i * 3] = a
				_solid_plan[i * 3 + 1] = b
				_solid_plan[i * 3 + 2] = c
				_solid_y[i * 3] = tri.a.y
				_solid_y[i * 3 + 1] = tri.b.y
				_solid_y[i * 3 + 2] = tri.c.y
				_solid_flags[i] = (0 if absf((b - a).cross(c - a)) < 1e-9 else 1) | (2 if tri.facing().y > 0.0 else 0)
	var p: Vector2 = Vector2(point.x, point.z)
	var nearest: float = INF
	var up: bool = false
	for i: int in _solids.at(p):
		var flags: int = _solid_flags[i]
		if (flags & 1) == 0:
			continue
		var w: Vector3 = bary(p, _solid_plan[i * 3], _solid_plan[i * 3 + 1], _solid_plan[i * 3 + 2])
		if w.x < -1e-6 or w.y < -1e-6 or w.z < -1e-6:
			continue
		var y: float = _solid_y[i * 3] * w.x + _solid_y[i * 3 + 1] * w.y + _solid_y[i * 3 + 2] * w.z
		if y > point.y + 1e-3 and y < nearest:
			nearest = y
			up = (flags & 2) != 0
	return up


# One byte a polygon of `floor_mesh`: 1 when its part (polygons joined by a shared edge, corners
# matched to the millimetre) holds a polygon whose centre is on `rule_mesh`.
static func _joined(floor_mesh: NavigationMesh, rule_mesh: MeshLookup) -> PackedByteArray:
	var count: int = floor_mesh.get_polygon_count()
	var out: PackedByteArray = PackedByteArray()
	out.resize(count)
	if count == 0 or rule_mesh == null:
		return out
	var vertices: PackedVector3Array = floor_mesh.get_vertices()
	var keys: PackedStringArray = PackedStringArray()
	for v: Vector3 in vertices:
		keys.append("%d|%d|%d" % [roundi(v.x * 1000.0), roundi(v.y * 1000.0), roundi(v.z * 1000.0)])
	var edges: Dictionary[String, PackedInt32Array] = {}
	var seeds: Array[int] = []
	for i: int in count:
		var polygon: PackedInt32Array = floor_mesh.get_polygon(i)
		var centre: Vector3 = Vector3.ZERO
		for k: int in polygon.size():
			centre += vertices[polygon[k]]
			var a: String = keys[polygon[k]]
			var b: String = keys[polygon[(k + 1) % polygon.size()]]
			var edge: String = a + "/" + b if a < b else b + "/" + a
			if not edges.has(edge):
				edges[edge] = PackedInt32Array()
			edges[edge].append(i)
		if rule_mesh.polygon_at(centre / float(polygon.size())) >= 0:
			seeds.append(i)
	var neighbours: Array[PackedInt32Array] = []
	neighbours.resize(count)
	for i: int in count:
		neighbours[i] = PackedInt32Array()
	for edge: String in edges:
		var sharing: PackedInt32Array = edges[edge]
		for x: int in sharing:
			for y: int in sharing:
				if x != y:
					neighbours[x].append(y)
	var open: Array[int] = seeds.duplicate()
	for i: int in seeds:
		out[i] = 1
	while not open.is_empty():
		var i: int = open.pop_back()
		for j: int in neighbours[i]:
			if out[j] == 0:
				out[j] = 1
				open.append(j)
	return out


# Distance along `direction` from `from` to the first collision within `reach`, or `reach`.
static func _cast(state: PhysicsDirectSpaceState3D, from: Vector3, direction: Vector3, reach: float, mask: int) -> float:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, from + direction * reach, mask)
	query.hit_back_faces = true
	var hit: Dictionary = state.intersect_ray(query)
	if hit.is_empty():
		return reach
	return from.distance_to(hit["position"])
