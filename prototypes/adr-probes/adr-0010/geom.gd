# PROTOTYPE - NOT FOR PRODUCTION
# Geometry helpers: server static trimesh bodies (shape first, backface on) in a given space.
extends RefCounted

const LAYER_CELL := 1
const LAYER_PART := 2

var shapes := []          # keep shapes alive
var bodies := []


func add_mesh(space: RID, faces: PackedVector3Array, xform := Transform3D(), layer := LAYER_CELL) -> RID:
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(faces)
	shapes.append(s)
	var b := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(b, s.get_rid())
	PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xform)
	PhysicsServer3D.body_set_collision_layer(b, layer)
	PhysicsServer3D.body_set_collision_mask(b, 0)
	PhysicsServer3D.body_set_space(b, space)
	bodies.append(b)
	return b


func free_all() -> void:
	for b in bodies:
		PhysicsServer3D.free_rid(b)
	bodies.clear()
	shapes.clear()


static func quad(f: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	f.append(a); f.append(b); f.append(c)
	f.append(a); f.append(c); f.append(d)


## Flat floor of quads of size q between (x0,z0) and (x1,z1) at height y.
static func floor_faces(x0: float, z0: float, x1: float, z1: float, y: float, q := 0.5) -> PackedVector3Array:
	var f := PackedVector3Array()
	var nx := int(round((x1 - x0) / q)); var nz := int(round((z1 - z0) / q))
	for i in nx:
		for k in nz:
			var xa := x0 + (x1 - x0) * i / nx; var xb := x0 + (x1 - x0) * (i + 1) / nx
			var za := z0 + (z1 - z0) * k / nz; var zb := z0 + (z1 - z0) * (k + 1) / nz
			quad(f, Vector3(xa, y, za), Vector3(xb, y, za), Vector3(xb, y, zb), Vector3(xa, y, zb))
	return f


## Closed box between corners lo and hi.
static func box_faces(lo: Vector3, hi: Vector3) -> PackedVector3Array:
	var f := PackedVector3Array()
	var p := [Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(lo.x, lo.y, hi.z),
		Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z), Vector3(lo.x, hi.y, hi.z)]
	quad(f, p[0], p[1], p[2], p[3]); quad(f, p[4], p[7], p[6], p[5])
	quad(f, p[0], p[4], p[5], p[1]); quad(f, p[1], p[5], p[6], p[2])
	quad(f, p[2], p[6], p[7], p[3]); quad(f, p[3], p[7], p[4], p[0])
	return f


## Ramp rising along +x from (x0, y0) to (x1, y0 + (x1-x0)*tan(deg)), z0..z1, as a closed wedge.
static func ramp_faces(x0: float, x1: float, z0: float, z1: float, y0: float, deg: float) -> PackedVector3Array:
	var f := PackedVector3Array()
	var top := y0 + (x1 - x0) * tan(deg_to_rad(deg))
	quad(f, Vector3(x0, y0, z0), Vector3(x1, top, z0), Vector3(x1, top, z1), Vector3(x0, y0, z1))
	quad(f, Vector3(x1, y0, z0), Vector3(x1, top, z0), Vector3(x1, top, z1), Vector3(x1, y0, z1))
	f.append(Vector3(x0, y0, z0)); f.append(Vector3(x1, y0, z0)); f.append(Vector3(x1, top, z0))
	f.append(Vector3(x0, y0, z1)); f.append(Vector3(x1, top, z1)); f.append(Vector3(x1, y0, z1))
	return f
