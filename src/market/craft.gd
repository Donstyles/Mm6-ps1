## Local-space construction helpers. All props of the same finish share a draw surface.
class_name LanternCraft
extends RefCounted

var frame: Transform3D = Transform3D.IDENTITY
var batches: Dictionary = {}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var body: StaticBody3D = StaticBody3D.new()

func _init(parent: Node3D) -> void:
	rng.seed = 5846
	parent.add_child(body)

func place(at: Vector3, yaw: float = 0.0) -> void:
	frame = Transform3D(Basis(Vector3.UP, yaw), at)

func wall(at: Vector3, size: Vector3) -> void:
	var collider: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	collider.transform = frame * Transform3D(Basis(), at)
	body.add_child(collider)

func _surface(key: String) -> SurfaceTool:
	if not batches.has(key):
		var batch: SurfaceTool = SurfaceTool.new()
		batch.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[key] = batch
	return batches[key]

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, key: String, tint: Color,
		uv_size: Vector2 = Vector2.ONE) -> void:
	var st: SurfaceTool = _surface(key)
	var n: Vector3 = frame.basis * (b-a).cross(d-a).normalized()
	var pts: Array[Vector3] = [frame*a,frame*b,frame*c,frame*d]
	var uv: Array[Vector2] = [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
	st.set_normal(n)
	st.set_color(tint)
	for i: int in [0,2,1,0,3,2]:
		st.set_uv(uv[i] * uv_size)
		st.add_vertex(pts[i])

func box(p: Vector3, size: Vector3, mat: String, tint: Color = Color.WHITE, axes: Basis = Basis()) -> void:
	var h: Vector3 = size * .5
	var x: Vector3 = axes.x*h.x
	var y: Vector3 = axes.y*h.y
	var z: Vector3 = axes.z*h.z
	for s: float in [-1.,1.]:
		var f: Vector3 = p + z*s
		quad(f-x*s-y,f+x*s-y,f+x*s+y,f-x*s+y,mat,tint,Vector2(size.x,size.y))
		f = p+x*s
		quad(f+z*s-y,f-z*s-y,f-z*s+y,f+z*s+y,mat,tint,Vector2(size.z,size.y))
		f = p+y*s
		quad(f-x+z*s,f+x+z*s,f+x-z*s,f-x-z*s,mat,tint,Vector2(size.x,size.z))

func beam(a: Vector3, b: Vector3, width: float, key: String = "timber", tint: Color = Color.WHITE) -> void:
	var axis: Vector3 = (b-a).normalized()
	var cross: Vector3 = axis.cross(Vector3.RIGHT if absf(axis.y) > .95 else Vector3.UP).normalized()
	box((a+b)*.5, Vector3(width,a.distance_to(b),width), key,tint,Basis(cross,axis,cross.cross(axis)))

# A turned profile from bottom to top. Pairs are height and radius in metres.
func turn(p: Vector3, profile: Array, mat: String, tint: Color, sides: int = 10, depth: float = 1.0) -> void:
	for i: int in sides:
		var theta: float = TAU*i/sides
		var next: float = TAU*(i+1)/sides
		var a: Vector3 = Vector3(sin(theta),0,cos(theta)*depth)
		var b: Vector3 = Vector3(sin(next),0,cos(next)*depth)
		for j: int in range(0,profile.size()-2,2):
			var base: Vector3 = p + Vector3.UP*float(profile[j])
			var edge: Vector3 = p + Vector3.UP*float(profile[j+2])
			var r: float = float(profile[j+1])
			var s: float = float(profile[j+3])
			quad(base+a*r,base+b*r,edge+b*s,edge+a*s,mat,tint,Vector2(.23,.85))

func finish(parent: Node3D, material: Callable) -> void:
	for key: String in batches:
		var st: SurfaceTool = batches[key]
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = material.call(key)
		parent.add_child(mi)
	batches.clear()
