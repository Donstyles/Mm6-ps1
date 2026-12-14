## Boot's physics behaviour check (architecture § 6.6; ADR-0010 Decision 15; ADR-0005 Decision 9,
## last in stage 1; boot story 017). A settings check cannot see which physics engine really runs,
## so in every build this asks the engine the things the game's movement and hits rest on, in a
## scratch space made here with `space_create()` and never activated, on the world-query spike's Q7
## geometry (LP-V4; not re-tuned):
##
## 1. a server static floor (one 20 m cell of 0.5 m quads) and a 0.3 m step block, each added shape
##    first, are each hit by a ray in the same call;
## 2. the cylinder (radius 0.4, height 1.8), its bottom 1 cm above the floor, cast 2 m along +x into
##    the step's side, reads a contact normal of (-1, 0, 0) from `get_rest_info` at the safe
##    transform with margin 0.02 (without query edge removal it reads the floor's (0, 1, 0));
## 3. the ray at the floor carries a `face_index` of 0 or more;
## 4. the floor body freed, the same ray misses.
##
## Every RID it made (bodies first, then shapes, then the space: a space freed with bodies in it
## crashes Jolt) is freed before `run` returns, long before stage 9. Synchronous: no await, no
## frame step, no node. Main thread only (physics stays on it, ADR-0010 Decision 15). Not a hot
## path: it allocates its query parameters once per run.
##
## Example:
## [codeblock]
## var difference: String = PhysicsBehaviourCheck.run()
## if not difference.is_empty():
##     pass # Boot stops before frame 1 on the start-up failure screen, showing `difference`.
## [/codeblock]
class_name PhysicsBehaviourCheck
extends RefCounted

## The check's name, the first words of every difference line (shown on the failure screen).
const CHECK_NAME: String = "Physics behaviour check"
## The collision layer of the check's bodies and the mask of its queries.
const LAYER: int = 1
## The floor cell: corners and quad side (spike Q7: one of its four 20 m cells, 0.5 m quads).
const FLOOR_FROM: Vector2 = Vector2(0.0, 0.0)
const FLOOR_TO: Vector2 = Vector2(20.0, 20.0)
const QUAD_SIDE: float = 0.5
## The step block: x in [5, 9], z in [5, 15], 0.3 m high (spike Q7).
const STEP_FROM: Vector3 = Vector3(5.0, 0.0, 5.0)
const STEP_TO: Vector3 = Vector3(9.0, 0.3, 15.0)
## The party cylinder (spike Q7).
const CYLINDER_RADIUS: float = 0.4
const CYLINDER_HEIGHT: float = 1.8
## The cylinder's bottom above the floor, its start (x, z) and its motion (spike Q7).
const CYLINDER_CLEARANCE: float = 0.01
const CYLINDER_START: Vector2 = Vector2(3.0, 10.0)
const CYLINDER_MOTION: Vector3 = Vector3(2.0, 0.0, 0.0)
## The `get_rest_info` margin at the safe transform (spike Q7).
const REST_MARGIN: float = 0.02
## The step side's normal the contact must read.
const STEP_NORMAL: Vector3 = Vector3(-1.0, 0.0, 0.0)
## How far the read normal may lie from `STEP_NORMAL` (a dot product floor).
const NORMAL_DOT_MIN: float = 0.99
## The rays: straight down from `RAY_TOP` to `RAY_BOTTOM` at the floor point and the step point.
const RAY_TOP: float = 1.0
const RAY_BOTTOM: float = -1.0
const FLOOR_POINT: Vector2 = Vector2(3.0, 10.0)
const STEP_POINT: Vector2 = Vector2(7.0, 10.0)


## Runs the check and frees everything it made. Returns "" when the engine behaved as measured,
## else one line naming the check and the first difference.
static func run() -> String:
	var space: RID = PhysicsServer3D.space_create()
	var floor_shape: RID = PhysicsServer3D.concave_polygon_shape_create()
	var step_shape: RID = PhysicsServer3D.concave_polygon_shape_create()
	var cylinder: RID = PhysicsServer3D.cylinder_shape_create()
	PhysicsServer3D.shape_set_data(floor_shape, {"faces": floor_faces(), "backface_collision": false})
	PhysicsServer3D.shape_set_data(step_shape, {"faces": step_faces(), "backface_collision": false})
	PhysicsServer3D.shape_set_data(cylinder, {"radius": CYLINDER_RADIUS, "height": CYLINDER_HEIGHT})
	var floor_body: RID = _static_body(floor_shape, space)
	var step_body: RID = _static_body(step_shape, space)
	# The bodies still to free; `_ask` frees the floor at its last step and takes it out of here.
	var bodies: Array[RID] = [floor_body, step_body]
	var difference: String = _ask(space, bodies, cylinder)
	for body: RID in bodies:
		PhysicsServer3D.free_rid(body)
	PhysicsServer3D.free_rid(floor_shape)
	PhysicsServer3D.free_rid(step_shape)
	PhysicsServer3D.free_rid(cylinder)
	PhysicsServer3D.free_rid(space)
	return difference


## The floor cell's triangles in `QUAD_SIDE` quads, front faces up.
static func floor_faces() -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	_rect(faces, Vector3(FLOOR_FROM.x, 0.0, FLOOR_FROM.y), Vector3(FLOOR_TO.x - FLOOR_FROM.x, 0.0, 0.0),
			Vector3(0.0, 0.0, FLOOR_TO.y - FLOOR_FROM.y), Vector3.UP)
	return faces


## The step block's top and four sides in `QUAD_SIDE` quads (a 0.3 m side is one quad high), each
## facing out; no bottom (spike Q7). The quads' inner edges are what the edge removal is checked on.
static func step_faces() -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	var lo: Vector3 = STEP_FROM
	var size: Vector3 = STEP_TO - STEP_FROM
	var along_x: Vector3 = Vector3(size.x, 0.0, 0.0)
	var along_z: Vector3 = Vector3(0.0, 0.0, size.z)
	var up: Vector3 = Vector3(0.0, size.y, 0.0)
	_rect(faces, Vector3(lo.x, STEP_TO.y, lo.z), along_x, along_z, Vector3.UP)
	_rect(faces, lo, along_z, up, Vector3.LEFT)
	_rect(faces, Vector3(STEP_TO.x, lo.y, lo.z), along_z, up, Vector3.RIGHT)
	_rect(faces, lo, along_x, up, Vector3.FORWARD)
	_rect(faces, Vector3(lo.x, lo.y, STEP_TO.z), along_x, up, Vector3.BACK)
	return faces


# The four steps in order; the first difference, or "". `bodies` is [floor, step]; step 4 frees the
# floor and takes it out of `bodies`.
static func _ask(space: RID, bodies: Array[RID], cylinder: RID) -> String:
	var floor_body: RID = bodies[0]
	var step_body: RID = bodies[1]
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	if state == null:
		return "%s: the scratch space has no direct state" % CHECK_NAME
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()
	ray.collision_mask = LAYER
	_aim(ray, STEP_POINT)
	var step_hit: Dictionary = state.intersect_ray(ray)
	if step_hit.get("rid", RID()) != step_body:
		return "%s: a ray did not hit the step added in the same call" % CHECK_NAME
	_aim(ray, FLOOR_POINT)
	var floor_hit: Dictionary = state.intersect_ray(ray)
	if floor_hit.get("rid", RID()) != floor_body:
		return "%s: a ray did not hit the floor added in the same call" % CHECK_NAME
	var shape: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	shape.shape_rid = cylinder
	shape.collision_mask = LAYER
	var centre: Vector3 = Vector3(CYLINDER_START.x, CYLINDER_HEIGHT * 0.5 + CYLINDER_CLEARANCE,
			CYLINDER_START.y)
	shape.transform = Transform3D(Basis.IDENTITY, centre)
	shape.motion = CYLINDER_MOTION
	var fractions: PackedFloat32Array = state.cast_motion(shape)
	if fractions.size() < 2 or fractions[0] >= 1.0:
		return "%s: the cylinder cast along +x did not stop at the step" % CHECK_NAME
	shape.transform = Transform3D(Basis.IDENTITY, centre + CYLINDER_MOTION * fractions[0])
	shape.motion = Vector3.ZERO
	shape.margin = REST_MARGIN
	var rest: Dictionary = state.get_rest_info(shape)
	var normal: Vector3 = rest.get("normal", Vector3.ZERO)
	if normal.dot(STEP_NORMAL) < NORMAL_DOT_MIN:
		return "%s: the step's contact normal read %s, not %s" % [CHECK_NAME, normal, STEP_NORMAL]
	var face: int = floor_hit.get("face_index", -1)
	if face < 0:
		return "%s: a ray at the floor carried no face index" % CHECK_NAME
	PhysicsServer3D.free_rid(floor_body)
	bodies.erase(floor_body)
	if not state.intersect_ray(ray).is_empty():
		return "%s: a ray hit the floor after it was freed" % CHECK_NAME
	return ""


# A static body on `LAYER` with `shape` added before it enters `space`.
static func _static_body(shape: RID, space: RID) -> RID:
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape)
	PhysicsServer3D.body_set_collision_layer(body, LAYER)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, space)
	return body


# Points `ray` straight down through (x, z) = `at`.
static func _aim(ray: PhysicsRayQueryParameters3D, at: Vector2) -> void:
	ray.from = Vector3(at.x, RAY_TOP, at.y)
	ray.to = Vector3(at.x, RAY_BOTTOM, at.y)


# Appends the rectangle from `origin` along edges `u` and `v`, cut into quads of about `QUAD_SIDE`
# (at least one each way), each as two triangles facing `outward`.
static func _rect(faces: PackedVector3Array, origin: Vector3, u: Vector3, v: Vector3,
		outward: Vector3) -> void:
	var cuts_u: int = maxi(1, roundi(u.length() / QUAD_SIDE))
	var cuts_v: int = maxi(1, roundi(v.length() / QUAD_SIDE))
	for j: int in cuts_v:
		for i: int in cuts_u:
			var p0: Vector3 = origin + u * (float(i) / cuts_u) + v * (float(j) / cuts_v)
			var p1: Vector3 = origin + u * (float(i + 1) / cuts_u) + v * (float(j) / cuts_v)
			var p2: Vector3 = origin + u * (float(i + 1) / cuts_u) + v * (float(j + 1) / cuts_v)
			var p3: Vector3 = origin + u * (float(i) / cuts_u) + v * (float(j + 1) / cuts_v)
			_quad(faces, p0, p1, p2, p3, outward)


# Appends quad a, b, c, d (in order round its edge) as two triangles whose front faces `outward`
# (Godot's front face winds clockwise seen from the front: the (b - a) x (c - a) normal points away
# from the viewer, so the order is reversed when it points along `outward`).
static func _quad(faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		outward: Vector3) -> void:
	if (b - a).cross(c - a).dot(outward) > 0.0:
		var swap: Vector3 = b
		b = d
		d = swap
	faces.append(a)
	faces.append(b)
	faces.append(c)
	faces.append(a)
	faces.append(c)
	faces.append(d)
