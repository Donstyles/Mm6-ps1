## Animated sentinels. An attack fixes its centre at the start of the tell.
extends "res://src/market/craft.gd"

var root: Node3D
var weapon: Node3D
var home: Vector3
var mark: Vector3
var hp: int
var stats: Dictionary
var winding: float = 0.
var wait: float = 0.
var flash: float = 0.
var ring: MeshInstance3D
var tint: Color

func _init(parent: Node3D, at: Vector3, data: Dictionary, material: Callable, choir: bool) -> void:
	stats = data
	tint = Color(data.tint)
	home = at
	root = Node3D.new()
	parent.add_child(root)
	super(root)
	_model(material,choir)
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

func _model(material: Callable, choir: bool) -> void:
	var steel: Color = Color("657480") if choir else Color("905439")
	var trim: Color = Color("d9b675")
	turn(Vector3.ZERO,[.14,.55,.44,.62,1.19,.33,1.65,.53,1.82,.29,1.94,.18],"flat",steel,10,.77)
	for y: float in [.34,.43,1.16,1.65]:
		var radius: float = .63 if y<1. else (.39 if y<1.6 else .56)
		turn(Vector3.ZERO,[y,radius,y+.045,radius],"flat",trim,10,.78)
	turn(Vector3.ZERO,[1.78,.23,2.14,.32,2.32,.23,2.63 if choir else 2.43,.01],"flat",steel,8)
	turn(Vector3.ZERO,[2.01,.31,2.08,.32],"emit",tint,8)
	for s: int in [-1,1]:
		var shoulder: Vector3 = Vector3(s*.53,1.63,0)
		turn(shoulder,[-.19,.24,.05,.31,.22,.11,.24,.001],"flat",steel,8)
		turn(shoulder,[-.14,.27,-.095,.29],"flat",trim,8)
		beam(shoulder,Vector3(.66*s,1.18,.21),.24,"flat",steel)
		beam(Vector3(.66*s,1.18,.21),Vector3(.54*s,1.29,.49),.17,"flat",trim)
		beam(Vector3(s*.16,2.2,0),Vector3(s*.51,2.51,.02),.085,"flat",trim)
		beam(Vector3(s*.51,2.51,.02),Vector3(s*.47,2.87,-.08),.047,"emit",tint)
		beam(Vector3(s*.28,1.71,.32),Vector3(0,1.39,.37),.038,"flat",trim)
		for j: int in 4:
			var x: float = (.08+j*.128)*s
			beam(Vector3(x,.48,.41-j*.05),Vector3(x,.10+.056*j,.49-j*.037),.09,"flat",steel)
	box(Vector3(0,1.42,.39),Vector3(.16,.16,.053),"emit",tint,Basis(Vector3.BACK,PI/4))
	finish(root,material)
	weapon = Node3D.new()
	root.add_child(weapon)
	weapon.position = Vector3(.54,1.29,.49)
	beam(Vector3.DOWN*.86,Vector3.UP*1.41,.093,"flat",trim)
	if choir:
		for i: int in 8:
			var a: float = TAU*i/8.
			beam(Vector3(sin(a),cos(a),0)*.33+Vector3.UP*1.43,Vector3(sin(a+PI/4),cos(a+PI/4),0)*.33+Vector3.UP*1.43,.048,"flat",trim)
		box(Vector3.UP*1.43,Vector3(.18,.18,.18),"emit",tint,Basis(Vector3.BACK,PI/4.))
	else:
		box(Vector3.UP*1.14,Vector3(.88,.52,.45),"flat",steel)
		for x: float in [-.39,.39]:
			box(Vector3(x,1.14,0),Vector3(.095,.58,.52),"emit",tint)
	finish(weapon,material)

func reset(defeated: bool) -> void:
	root.position = home
	root.visible = not defeated
	hp = 0 if defeated else int(stats.health)
	wait = 0.
	winding = 0.
	flash = 0.
	ring.visible = false

func hurt(amount: int) -> void:
	hp = maxi(0,hp-amount)
	flash = .18
	if hp==0:
		root.visible = false
		ring.visible = false

func tick(dt: float, foot: Vector3, time: float) -> int:
	if hp<=0:
		return 0
	flash = maxf(0.,flash-dt)
	root.rotation.z = flash*.9
	root.position.y = home.y+.075*sin(time*3.)
	var delta: Vector3 = foot-root.position
	delta.y = 0.
	if winding>0.:
		winding = maxf(0.,winding-dt)
		weapon.rotation.x = -.87*(1.-winding/stats.wind)
		if winding==0.:
			ring.visible = false
			wait = stats.rest
			weapon.rotation.x = 1.65
			return int(stats.hit) if foot.distance_to(mark)<stats.reach else 0
		return 0
	weapon.rotation.x = lerpf(weapon.rotation.x,.08,minf(1.,dt*6.))
	wait = maxf(0.,wait-dt)
	root.rotation.y = atan2(delta.x,delta.z)
	if delta.length()>stats.reach*.67:
		root.position += delta.normalized()*stats.speed*dt
	elif wait<=0.:
		mark = root.position
		mark.y = home.y
		winding = stats.wind
		ring.position = mark+Vector3.UP*.075
		ring.scale = Vector3(stats.reach,.08,stats.reach)
		ring.visible = true
	return 0
