## Animated sentinels. An attack fixes its centre at the start of the tell.
@abstract
class_name LanternKeeper
extends LanternCraft

var root: Node3D
var weapon: Node3D
var home: Vector3
var mark: Vector3
var heavy := 0
var hp: int
var stats: Dictionary
var winding: float = 0.
var wait: float = 0.
var flash: float = 0.
var ring: MeshInstance3D
var tint: Color

func _init(parent: Node3D, at: Vector3, data: Dictionary, material: Callable) -> void:
	stats = data
	for key: String in data:
		if key=="hit" or key.ends_with("_hit"):
			heavy = maxi(heavy,int(data[key]))
		elif data[key] is Dictionary:
			heavy = maxi(heavy,int(data[key].get("high",0)))
	tint = Color(data.tint)
	home = at
	root = Node3D.new()
	parent.add_child(root)
	super(root)
	_model(material)
	ring = MeshInstance3D.new()
	var shape: TorusMesh = TorusMesh.new()
	shape.outer_radius = 1.
	shape.inner_radius = .95
	ring.mesh = shape
	var warning: StandardMaterial3D = StandardMaterial3D.new()
	warning.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	warning.albedo_color = Color("ff6b36")
	ring.material_override = warning
	parent.add_child(ring)
	reset(false)

@abstract
func _model(material: Callable) -> void

@abstract
func tick(dt: float, foot: Vector3, time: float) -> int

func reset(defeated: bool) -> void:
	root.position = home
	root.visible = not defeated
	hp = 0 if defeated else int(stats.health)
	wait = 0.
	winding = 0.
	flash = 0.
	ring.visible = false

func state() -> String:
	if hp*4<=stats.health: return "Failing"
	if hp*10<=stats.health*6: return "Hurt"
	return ""

func absorb(amount: int) -> int:
	return amount

func hits_all() -> bool:
	return false

func condition() -> String:
	return ""

func hurt(amount: int) -> void:
	hp = maxi(0,hp-amount)
	flash = .18
	if hp==0:
		root.visible = false
		ring.visible = false
