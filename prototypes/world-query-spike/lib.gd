# PROTOTYPE - NOT FOR PRODUCTION
# Shared helpers: geometry builders, body builders and probes.
extends RefCounted

const MASK := 1


## Flat grid of n x n quads (2*n*n triangles) of side `size`, centred on `c`.
## `wobble` adds a small deterministic height variation. Front faces point up.
static func grid_faces(c: Vector3, size: float, n: int, wobble: float = 0.0) -> PackedVector3Array:
	var f := PackedVector3Array()
	f.resize(n * n * 6)
	var h := size / n
	var x0 := c.x - size * 0.5
	var z0 := c.z - size * 0.5
	var i := 0
	for iz in n:
		for ix in n:
			var a := Vector3(x0 + ix * h, c.y, z0 + iz * h)
			var b := Vector3(a.x + h, c.y, a.z)
			var d := Vector3(a.x, c.y, a.z + h)
			var e := Vector3(a.x + h, c.y, a.z + h)
			if wobble != 0.0:
				a.y += _wob(a, wobble); b.y += _wob(b, wobble)
				d.y += _wob(d, wobble); e.y += _wob(e, wobble)
			# Winding chosen so that the face is hit from +y (checked in the cast suite).
			f[i] = a; f[i + 1] = b; f[i + 2] = e
			f[i + 3] = a; f[i + 4] = e; f[i + 5] = d
			i += 6
	return f


static func _wob(p: Vector3, w: float) -> float:
	return w * sin(p.x * 1.7) * cos(p.z * 1.3)


## Adds a quad p0,p1,p2,p3 (in order around the edge) as two triangles whose
## front side faces `outward`. `front_sign` is +1 if a triangle (a,b,c) is front
## on the side of (b-a)x(c-a), else -1 (measured, see cast suite).
static func add_quad(f: PackedVector3Array, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, outward: Vector3, front_sign: float) -> void:
	var n := (p1 - p0).cross(p2 - p0)
	if n.dot(outward) * front_sign < 0.0:
		var t := p1; p1 = p3; p3 = t
	f.append_array(PackedVector3Array([p0, p1, p2, p0, p2, p3]))


## Subdivided vertical/horizontal rectangle: origin o, edge vectors u, v, n x m cells.
static func add_rect(f: PackedVector3Array, o: Vector3, u: Vector3, v: Vector3, nu: int, nv: int, outward: Vector3, front_sign: float) -> void:
	for j in nv:
		for i in nu:
			var p0 := o + u * (float(i) / nu) + v * (float(j) / nv)
			var p1 := o + u * (float(i + 1) / nu) + v * (float(j) / nv)
			var p2 := o + u * (float(i + 1) / nu) + v * (float(j + 1) / nv)
			var p3 := o + u * (float(i) / nu) + v * (float(j + 1) / nv)
			add_quad(f, p0, p1, p2, p3, outward, front_sign)


static func trimesh(faces: PackedVector3Array, backface := false) -> ConcavePolygonShape3D:
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = backface
	s.set_faces(faces)
	return s


static func box(size := Vector3.ONE) -> BoxShape3D:
	var s := BoxShape3D.new()
	s.size = size
	return s


## Builds a body node with one CollisionShape3D. order "shape_first": the shape
## node is added to the body before the body enters the tree; "body_first": the
## body enters the tree first and the shape node is added after.
static func node_body(parent: Node, body: CollisionObject3D, shape: Shape3D, pos: Vector3, order: String) -> CollisionObject3D:
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.position = pos
	if order == "shape_first":
		body.add_child(cs)
		parent.add_child(body)
	else:
		parent.add_child(body)
		body.add_child(cs)
	return body


## Body made directly on the server. order as above: shape added before or
## after the body is put into the space.
static func server_body(space: RID, shape_rid: RID, pos: Vector3, order: String, mode := PhysicsServer3D.BODY_MODE_STATIC) -> RID:
	var b := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b, mode)
	PhysicsServer3D.body_set_collision_layer(b, 1)
	PhysicsServer3D.body_set_collision_mask(b, 1)
	PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis(), pos))
	if order == "shape_first":
		PhysicsServer3D.body_add_shape(b, shape_rid)
		PhysicsServer3D.body_set_space(b, space)
	else:
		PhysicsServer3D.body_set_space(b, space)
		PhysicsServer3D.body_add_shape(b, shape_rid)
	return b


## Ray straight down through pos, 5 m above to 5 m below.
static func ray_hit(st: PhysicsDirectSpaceState3D, pos: Vector3) -> bool:
	if st == null:
		return false
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 5, 0), pos - Vector3(0, 5, 0), MASK)
	return not st.intersect_ray(q).is_empty()


static var _sphere: SphereShape3D

## Small sphere overlap at pos.
static func shape_hit(st: PhysicsDirectSpaceState3D, pos: Vector3) -> bool:
	if st == null:
		return false
	if _sphere == null:
		_sphere = SphereShape3D.new()
		_sphere.radius = 0.3
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _sphere
	q.transform = Transform3D(Basis(), pos)
	q.collision_mask = MASK
	return not st.intersect_shape(q, 4).is_empty()
