## A probe per cell (ADR-0001 Decision 14; place pipeline story 012): one ray that proves a cell's
## collision answers once loaded.
##
## **Chosen** from the cell's collision triangles in output order (chunk, then face): start `OUT`
## from a triangle's middle along its front normal and cast back `LENGTH` against the whole place
## (every chunk, every part at rest); the first triangle whose ray hits that same face first,
## within `HIT_TOLERANCE` of its middle, whose middle is at least `INSIDE` from its edges, and whose
## backward ray from the middle to the start hits nothing, gives the probe. The backward ray starts
## `BACK_LIFT` off the face, so it does not meet the face it leaves.
##
## **Checked** as the loader casts it: every part's body excluded; it passes only when the hit body
## is one of the cell's chunks, within `HIT_TOLERANCE` of the expected point.
##
## Example: `var probe := PlaceProbes.choose(space, collision.chunks_of(cell), collision.bodies,
## collision.shapes)`; then
## `PlaceProbes.check(space, probe, collision.bodies_of(cell), part_bodies)` is "" when it passes.
class_name PlaceProbes
extends RefCounted

## How far out from the triangle's middle the probe starts, in metres.
const OUT: float = 1.0
## The probe's length, in metres.
const LENGTH: float = 2.0
## The least distance from the middle to the triangle's edges, in metres.
const INSIDE: float = 0.05
## How near the expected point the hit must be, in metres.
const HIT_TOLERANCE: float = 0.01
## How far off the face the backward ray starts, in metres.
const BACK_LIFT: float = 0.001


## Returns a cell's probe from its chunks `cell_chunks` (indices into `bodies` and `shapes`, as
## `PlaceCollisionBake.chunks_of` gives them), whose bodies are in `space`; null when no triangle
## qualifies. Takes the collision bake's arrays, not the bake, so this class does not name it
## (story 084: no class-name loop).
static func choose(space: RID, cell_chunks: PackedInt32Array, bodies: Array[RID],
		shapes: Array[ConcavePolygonShape3D]) -> CellProbe:
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	if state == null:
		return null
	for j: int in cell_chunks:
		if j >= bodies.size():
			return null
		var body: RID = bodies[j]
		var faces: PackedVector3Array = shapes[j].get_faces()
		for f: int in faces.size() / 3:
			var a: Vector3 = faces[f * 3]
			var b: Vector3 = faces[f * 3 + 1]
			var c: Vector3 = faces[f * 3 + 2]
			var n: Vector3 = (c - a).cross(b - a)
			if n.length_squared() == 0.0:
				continue
			n = n.normalized()
			var middle: Vector3 = (a + b + c) / 3.0
			if inside_by(a, b, c, middle) < INSIDE:
				continue
			var start: Vector3 = middle + n * OUT
			var hit: Dictionary = state.intersect_ray(PhysicsRayQueryParameters3D.create(start, start - n * LENGTH))
			if hit.is_empty() or hit["rid"] != body or int(hit.get("face_index", -1)) != f:
				continue
			if (hit["position"] as Vector3).distance_to(middle) > HIT_TOLERANCE:
				continue
			if not state.intersect_ray(PhysicsRayQueryParameters3D.create(middle + n * BACK_LIFT, start)).is_empty():
				continue
			var probe: CellProbe = CellProbe.new()
			probe.from = start
			probe.direction = -n
			probe.length = LENGTH
			probe.expected_hit = middle
			return probe
	return null


## Casts `probe` in `space` with `exclude` (every part's body) left out; returns "" when it hits
## one of `cell_bodies` within `HIT_TOLERANCE` of its expected point, else why not.
static func check(space: RID, probe: CellProbe, cell_bodies: Array[RID], exclude: Array[RID]) -> String:
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	if state == null:
		return "the probe has no space to cast in"
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(probe.from,
			probe.from + probe.direction * probe.length)
	params.exclude = exclude
	var hit: Dictionary = state.intersect_ray(params)
	if hit.is_empty():
		return "the probe from %s missed" % probe.from
	if not cell_bodies.has(hit["rid"]):
		return "the probe from %s hit a body that is not one of the cell's chunks, at %s" % [probe.from, hit["position"]]
	var at: Vector3 = hit["position"]
	if at.distance_to(probe.expected_hit) > HIT_TOLERANCE:
		return "the probe hit at %s, not within %s m of %s" % [at, HIT_TOLERANCE, probe.expected_hit]
	return ""


## Returns the least distance from `p` to the edges of triangle a, b, c.
static func inside_by(a: Vector3, b: Vector3, c: Vector3, p: Vector3) -> float:
	var least: float = INF
	for edge: Array in [[a, b], [b, c], [c, a]]:
		least = minf(least, p.distance_to(Geometry3D.get_closest_point_to_segment(p, edge[0], edge[1])))
	return least
