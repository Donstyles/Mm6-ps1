## Sable's coal travels in a pierced brass lantern. The glass dims during recovery.
class_name LanternHandLamp
extends LanternCraft

var holder: Node3D
var glass: ShaderMaterial
var camera: Camera3D

func _init(eye: Camera3D, material: Callable) -> void:
	camera = eye
	holder = Node3D.new()
	eye.add_child(holder)
	super(holder)
	holder.visible = false
	var bronze: Color = Color(.46,.26,.12)
	var gilt: Color = Color(.87,.64,.29)
	var zero: Vector3 = Vector3.ZERO
	turn(zero,[-.096,.074,-.068,.068,-.061,.077,-.054,.063],"flat",bronze,8)
	turn(zero,[-.06,.06,.044,.06],"glass",Color(1.,.79,.39),8)
	turn(zero,[.043,.071,.052,.079,.063,.078,.082,.041,.096,.033,.1,.001],"flat",bronze,8)
	for y: float in [-.065,.044,.061]:
		turn(zero,[y,.078,y+.004,.078],"flat",gilt,8)
	for i: int in 8:
		var theta: float = i*PI*.25
		var d: Vector3 = Vector3(sin(theta),0,cos(theta))
		beam(d*.061-Vector3.UP*.06,d*.061+Vector3.UP*.05,.009,"flat",bronze)
		var offset: Vector3 = Vector3(cos(theta),0,-sin(theta))
		for sign_y: float in [-1.,1.]:
			beam(d*.061-Vector3.UP*.006,d*.061+Vector3.UP*(.046*sign_y-.006)+offset*.021,.004,"flat",bronze)
			beam(d*.061-Vector3.UP*.006,d*.061+Vector3.UP*(.046*sign_y-.006)-offset*.021,.004,"flat",bronze)
		beam(d*.043+Vector3.UP*.081,d*.074+Vector3.UP*.063,.005,"flat",gilt)
	for i: int in 12:
		var t: float = i*TAU/12.
		var a: Vector3 = Vector3(sin(t),cos(t),0)*.021
		var b: Vector3 = Vector3(sin(t+TAU/12.),cos(t+TAU/12.),0)*.021
		beam(Vector3.UP*.114+a,Vector3.UP*.114+b,.006,"flat",gilt)
	glass = material.call("emit").duplicate()
	finish(holder,func(key: String) -> ShaderMaterial: return glass if key=="glass" else material.call(key))

## Project from the bottom right corner so the lantern stays clear of the reticle.
func swing(enabled: bool, time: float, stride: float, cooldown: float) -> void:
	holder.visible = enabled
	if not enabled:
		return
	var screen: Vector2 = camera.get_viewport().get_visible_rect().size
	var ratio: float = screen.x/maxf(1.,screen.y)
	var scale_factor: float = minf(1.,ratio/1.53)
	var projection := tan(deg_to_rad(camera.fov)*.5)/tan(deg_to_rad(34.))
	holder.scale = Vector3.ONE*scale_factor*.47*projection
	holder.position = Vector3((.136*ratio-.061*scale_factor)*projection,(-.111+.003*sin(stride))*projection,-.208)
	holder.rotation = Vector3(.067,.23+.08*sin(time),.037*sin(stride*.5)+.02*sin(time*1.35))
	glass.set_shader_parameter("tint",Vector3(.34,.55,.72) if cooldown>.0 else Vector3.ONE)
