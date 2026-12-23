## Short-lived world-space weapon traces. The release resolves damage immediately.
class_name LanternImpact
extends RefCounted

var node: MeshInstance3D = MeshInstance3D.new()
var mesh: ImmediateMesh = ImmediateMesh.new()
var material: StandardMaterial3D = StandardMaterial3D.new()
var age: float = 0.
var point: Vector3
var origin: Vector3
var axes: Basis
var dye: Color
var melee: bool

func _init(parent: Node3D, eye: Camera3D, end: Vector3, color: Color, close: bool) -> void:
	axes = eye.global_basis
	point = end+axes.z*.38
	origin = eye.global_position+axes*Vector3(.28,-.18,-.34)
	dye = color.lightened(.42)
	melee = close
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	node.mesh = mesh
	parent.add_child(node)

func _ribbon(a: Vector3,b: Vector3,r: float,c: Color) -> void:
	var w: Vector3 = (b-a).cross(axes.z).normalized()*r
	mesh.surface_set_color(c)
	for v: Vector3 in [a-w,a+w,b+w,a-w,b+w,b-w]:
		mesh.surface_add_vertex(v)

func tick(dt: float) -> bool:
	age += dt
	if age>=.37:
		node.queue_free()
		return false
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,material)
	var fade: float = 1.-age/.37
	if age<.19:
		var strength: float = 1.-age/.19
		if melee:
			for i: int in 12:
				var u: float = i/12.
				var a: Vector3 = point+axes*Vector3(1.-2.*u,.8-1.6*u,.24*sin(u*PI))
				var b: Vector3 = point+axes*Vector3(1.-2.*(u+.084),.8-1.6*(u+.084),.24*sin((u+.084)*PI))
				_ribbon(a,b,.055*sin((u+.04)*PI),Color(dye,strength))
		else:
			var start: Vector3 = origin.lerp(point,1.-strength)
			_ribbon(start,point,.04,Color(dye,strength*.45))
			_ribbon(start,point,.009,Color(Color.WHITE,strength))
	for i: int in 15:
		var theta: float = i*2.4
		var speed: Vector3 = axes*Vector3(cos(theta),sin(theta),.42)*(1.65+.74*(i%4))
		var a: Vector3 = point+speed*age+Vector3.DOWN*age*age*4.9
		_ribbon(a,a+speed*.052*fade,.016*fade,Color(dye,fade))
	mesh.surface_end()
	return true
