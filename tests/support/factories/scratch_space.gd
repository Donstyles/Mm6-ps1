## A scratch physics world for the world-query integration tests (ADR-0010 Validation 1): a
## `World3D` made here, with server static bodies entered into its space on the layers of
## Decision 1. Every trimesh shape has `backface_collision` on (Decision 15). Geometry follows the
## world-query spike and the ADR-0010 probes (`prototypes/adr-probes/adr-0010/geom.gd`).
##
## `free_all()` must be called in `after_each`: it frees every body first, then every shape, then
## lets the world go (a space freed with bodies still in it crashes Jolt; probed on 4.7.2).
class_name ScratchSpace
extends RefCounted

## Layer bits (Decision 1): cell chunks, parts, body-only walls.
const LAYER_CHUNK: int = 1
const LAYER_PART: int = 2
const LAYER_WALL: int = 4

## The world whose space holds the bodies; handed to `PhysicsWorldQuery.setup`.
var world: World3D = World3D.new()

var _bodies: Array[RID] = []
var _shapes: Array[RID] = []


## Enters a static trimesh body of `faces` on `layer` bits and answers its RID.
func add_trimesh(faces: PackedVector3Array, layer: int) -> RID:
	var shape: RID = PhysicsServer3D.concave_polygon_shape_create()
	PhysicsServer3D.shape_set_data(shape, {"faces": faces, "backface_collision": true})
	return _add_body(shape, layer, Transform3D.IDENTITY)


## Enters a static convex box body (`half` extents, centred on `centre`) on `layer` bits.
func add_convex_box(centre: Vector3, half: Vector3, layer: int) -> RID:
	var shape: RID = PhysicsServer3D.box_shape_create()
	PhysicsServer3D.shape_set_data(shape, half)
	return _add_body(shape, layer, Transform3D(Basis.IDENTITY, centre))


## Frees every body, then every shape, then the world.
func free_all() -> void:
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()
	for shape: RID in _shapes:
		PhysicsServer3D.free_rid(shape)
	_shapes.clear()
	world = null


## Appends quad a, b, c, d (in order round its edge) as two triangles.
static func quad(faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	faces.append(a)
	faces.append(b)
	faces.append(c)
	faces.append(a)
	faces.append(c)
	faces.append(d)


## A flat floor at height `y` from (x0, z0) to (x1, z1) in quads of `side`, front faces up.
static func floor_faces(x0: float, z0: float, x1: float, z1: float, y: float,
		side: float) -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	var nx: int = roundi((x1 - x0) / side)
	var nz: int = roundi((z1 - z0) / side)
	for i: int in nx:
		for k: int in nz:
			var xa: float = x0 + side * i
			var xb: float = xa + side
			var za: float = z0 + side * k
			var zb: float = za + side
			quad(faces, Vector3(xa, y, za), Vector3(xb, y, za), Vector3(xb, y, zb), Vector3(xa, y, zb))
	return faces


## A closed box between corners `lo` and `hi` (the probes' `box_faces`).
static func box_faces(lo: Vector3, hi: Vector3) -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	var p0: Vector3 = Vector3(lo.x, lo.y, lo.z)
	var p1: Vector3 = Vector3(hi.x, lo.y, lo.z)
	var p2: Vector3 = Vector3(hi.x, lo.y, hi.z)
	var p3: Vector3 = Vector3(lo.x, lo.y, hi.z)
	var p4: Vector3 = Vector3(lo.x, hi.y, lo.z)
	var p5: Vector3 = Vector3(hi.x, hi.y, lo.z)
	var p6: Vector3 = Vector3(hi.x, hi.y, hi.z)
	var p7: Vector3 = Vector3(lo.x, hi.y, hi.z)
	quad(faces, p0, p1, p2, p3)
	quad(faces, p4, p7, p6, p5)
	quad(faces, p0, p4, p5, p1)
	quad(faces, p1, p5, p6, p2)
	quad(faces, p2, p6, p7, p3)
	quad(faces, p3, p7, p4, p0)
	return faces


func _add_body(shape: RID, layer: int, xform: Transform3D) -> RID:
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, xform)
	PhysicsServer3D.body_set_collision_layer(body, layer)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, world.space)
	_shapes.append(shape)
	_bodies.append(body)
	return body
