## Rillbank, on the outside of Hill Town's gate_a. The timber walk crosses
## the west curtain wall, so the party can reach the winch from the far side.
extends "res://src/market/craft.gd"

const LAYOUT: PackedScene = preload("res://src/market/mill_road.tscn")
const WATER: Shader = preload("res://src/market/current.gdshader")
const Ward = preload("res://src/market/ward.gd")
const GOLD: Color = Ward.GOLD
const IRON: Color = Ward.IRON
const BRASS: Color = Ward.BRASS
const BLUE: Color = Color("48d0d2")
var plan: Node3D
var gate: StaticBody3D
var wheel: Node3D
var handles: Array[Node3D] = []
var goals: Array[Vector3] = []
var water: ShaderMaterial = ShaderMaterial.new()
var fall: MeshInstance3D
var state: int = 0
var speed: float = 0.
var ward: Ward

func _init(parent: Node3D, town: Ward) -> void:
	super(parent)
	ward = town
	plan = LAYOUT.instantiate()
	parent.add_child(plan)
	water.shader = WATER
	water.set_shader_parameter("pattern",preload("res://src/market/art/earth.png"))
	_walkway(plan.get_node("Foot").position,plan.get_node("SouthLanding").position,6)
	_walkway(plan.get_node("SouthLanding").position,plan.get_node("NorthLanding").position,4)
	_walkway(plan.get_node("NorthLanding").position,plan.get_node("Valley").position,9)
	_controls(plan.get_node("Sluice").position)
	_controls(plan.get_node("Winch").position)
	_landmarks()
	_flume()
	_house()
	_mill_yard()
	finish(plan,ward._material)
	_portcullis()
	_rotor()
	apply(0,true)

func _lamp(at: Vector3, powered: bool = true) -> void:
	ward.place(at)
	ward._lamp(Vector3.ZERO,powered)

func _walkway(start: Vector3, end: Vector3, spans: int) -> void:
	var length: float = end.distance_to(start)
	var angle: float = asin((end.y-start.y)/length)
	var up: Basis = Basis(Vector3.RIGHT,angle)
	frame = Transform3D(up,start)
	wall(Vector3(0,-.12,-length*.5),Vector3(3.28,.24,length+.02))
	var count: int = ceili(length/.31)
	for i: int in count:
		var step: float = length/count
		var point: Vector3 = Vector3(0,-.07,-(i+.5)*step)
		box(point,Vector3(3.32,.15,step-.012),"timber",Color.WHITE*rng.randf_range(.65,1.))
		if absf(angle)>.3:
			box(point+Vector3.UP*.092,Vector3(2.94,.054,.072),"timber")
	for s: int in [-1,1]:
		var offset: float = s*1.54
		wall(Vector3(offset,.59,-length*.5),Vector3(.155,1.22,length))
		box(Vector3(offset,-.33,-length*.5),Vector3(.27,.53,length),"timber")
		for y: float in [.53,1.04]:
			box(Vector3(offset,y,-length*.5),Vector3(.105,.103,length),"timber")
	place(Vector3.ZERO)
	for i: int in range(spans+1):
		if i==spans and end.z>24.: continue
		var p: Vector3 = start.lerp(end,float(i)/spans)
		for s: int in [-1,1]:
			var foot: Vector3 = p+Vector3.RIGHT*(s*1.54)
			var ground: float = minf(foot.y-.52,ward._ground(foot)-.45)
			beam(Vector3(foot.x,ground,foot.z),foot+Vector3.UP*1.38,.19)
			turn(foot,[1.34,.19,1.46,.19,1.78,.008],"flat",BRASS,6)
			if i%2==0 and s==(-1 if i%4==0 else 1):
				_lamp(foot+Vector3.UP*1.84)
			if foot.y-ground>2.:
				beam(foot-Vector3.UP*.39,foot-Vector3.UP*2.-Vector3.RIGHT*s*1.56,.14)
		beam(p+Vector3(-1.83,-.4,0),p+Vector3(1.83,-.4,0),.21)

func _controls(at: Vector3) -> void:
	place(at)
	turn(Vector3.ZERO,[-.48,.46,.17,.46,.25,.35,1.02,.27,1.16,.41,1.27,.41,1.29,.001],"dressed",Color.WHITE,8)
	turn(Vector3.ZERO,[.9,.325,.98,.325],"flat",GOLD,8)
	wall(Vector3.UP*.63,Vector3(.66,1.35,.66))
	var pivot: Node3D = Node3D.new()
	pivot.position = at+Vector3.UP*1.32
	plan.add_child(pivot)
	handles.append(pivot)
	goals.append(pivot.position+Vector3.UP*.19)
	var handle: RefCounted = preload("res://src/market/craft.gd").new(pivot)
	handle.beam(Vector3.ZERO,Vector3.UP*.87,.093,"flat",BRASS)
	handle.turn(Vector3.UP*.75,[-.06,.035,.01,.16,.18,.16,.22,.025],"emit",BLUE,8)
	handle.turn(Vector3.UP*.75,[.034,.169,.086,.169],"flat",GOLD,8)
	handle.finish(pivot,ward._material)
	_lamp(at+Vector3(0,.64,.41))

func _landmarks() -> void:
	var at: Vector3 = plan.get_node("Trail").position
	place(at)
	beam(Vector3.DOWN*.3,Vector3.UP*2.85,.13)
	wall(Vector3.UP,Vector3(.16,2.4,.16))
	for i: int in 2:
		var center: Vector3 = Vector3(0,1.4+i*.62,.11)
		var s: int = 1 if i==0 else -1
		box(center,Vector3(1.84,.5,.13),"timber")
		for side: int in [-1,1]:
			beam(center+Vector3(.48*s,.16*side,.087),center+Vector3(.74*s,0,.087),.047,"emit",BLUE if i==1 else GOLD)
		for k: int in 3:
			box(center+Vector3((k-1)*.18,0,.085),Vector3(.055,.25,.042),"flat",BRASS)
	_lamp(at+Vector3.UP*2.95)
	goals.append(at+Vector3.UP*1.72)
	var door: Vector3 = plan.get_node("Gate").position
	goals.append(door+Vector3.UP*1.6)
	for s: int in [-1,1]:
		for z: float in [-1.62,1.62]:
			_lamp(door+Vector3(s*2.07,2.54,z))
	for i: int in 20:
		var p: Vector3 = Vector3(81.-rng.randf_range(0.,8.) if i%2==0 else 113.+rng.randf_range(0.,8.),0,10.+i*1.95)
		p.y = ward._ground(p)
		ward._tree(p,rng.randf_range(8.,16.))
	for i: int in 9:
		var p: Vector3 = Vector3(80.+i*5.2,0,9.+sin(i)*3.)
		p.y = ward._ground(p)
		ward._tree(p,rng.randf_range(7.,15.))
	# Mountain silhouettes beyond the edge of the baked hillside.
	for i: int in 17:
		var h: float = rng.randf_range(22.,54.)
		place(Vector3(-35.+i*17.,2.,rng.randf_range(-161.,-144.)))
		turn(Vector3.ZERO,[0,49.,h*.46,28.,h*.8,10.,h,.1],"rock",Color("514955"),7)

func _portcullis() -> void:
	gate = StaticBody3D.new()
	gate.transform = plan.get_node("Gate").transform
	plan.add_child(gate)
	body = gate
	place(Vector3.ZERO)
	wall(Vector3.UP*2.,Vector3(5.15,5.2,.35))
	for i: int in range(-6,7):
		var p: Vector3 = Vector3.RIGHT*i*.39
		box(p+Vector3.UP*2.17,Vector3(.14,4.94,.18),"timber")
		turn(p,[-.57,.001,-.15,.135,.04,.135],"flat",BRASS,5)
		for y: float in [.47,1.96,3.54]:
			var mid: Vector3 = p+Vector3.UP*y
			box(mid,Vector3(.23,.24,.31),"flat",IRON)
			box(mid,Vector3(.08,.084,.35),"flat",BRASS)
	for y: float in [.47,1.96,3.54]:
		box(Vector3.UP*y,Vector3(5.12,.17,.23),"timber")
	for s: int in [-1,1]:
		for v: int in [-1,1]:
			beam(Vector3(0,1.96+.93*s,.19),Vector3(v*.61,1.96,.19),.076,"flat",GOLD)
	box(Vector3(0,1.96,.22),Vector3(.32,.32,.073),"emit",BLUE,Basis(Vector3.BACK,PI/4))
	finish(gate,ward._material)

func _waterway(a: Vector3,b: Vector3,width: float) -> MeshInstance3D:
	var channel: MeshInstance3D = MeshInstance3D.new()
	var surface: QuadMesh = QuadMesh.new()
	surface.size = Vector2(width,a.distance_to(b))
	channel.mesh = surface
	channel.material_override = water
	plan.add_child(channel)
	var down: Vector3 = (a-b).normalized()
	var across: Vector3 = Vector3.UP.cross(down).normalized() if absf(down.y)<.99 else Vector3.RIGHT
	channel.transform = Transform3D(Basis(across,down,across.cross(down)),(a+b)*.5)
	return channel

func _flume() -> void:
	var start: Vector3 = plan.get_node("Sluice").position+Vector3(1.74,-.1,-.77)
	var end: Vector3 = plan.get_node("Wheel").position+Vector3(-1.77,5.1,0)
	place(Vector3.ZERO)
	_waterway(start,end,1.12)
	var across: Vector3 = Vector3.UP.cross((start-end).normalized()).normalized()
	for side: int in [-1,1]:
		var shift: Vector3 = across*side*.575
		beam(start+shift,end+shift,.23)
		beam(start+shift-Vector3.UP*.23,end+shift-Vector3.UP*.23,.26)
	for i: int in 6:
		var pos: Vector3 = start.lerp(end,i/5.)
		var h: float = ward._ground(pos)
		var base: Vector3 = Vector3(pos.x,minf(h-.54,pos.y-1.),pos.z)
		var top: Vector3 = pos-Vector3.UP*.38
		beam(top,base,.49,"dressed")
		wall((base+top)*.5,Vector3(.49,top.y-base.y,.49))
		beam(pos-Vector3.UP*.31-across*.91,pos-Vector3.UP*.31+across*.91,.26)
		for s: int in [-1,1]:
			beam(pos-Vector3.UP*1.51,pos-Vector3.UP*.28+across*.82*s,.21)
	fall = _waterway(end,end-Vector3.UP*2.85,.89)
	for side: int in [-1,1]:
		var support: Vector3 = start+Vector3(side*.72,0,0)
		beam(support-Vector3.UP*2.,support+Vector3.UP*2.5,.15)
	beam(start+Vector3(-1,2.44,0),start+Vector3(1,2.44,0),.22)

func _house() -> void:
	var hub: Vector3 = plan.get_node("Wheel").position
	place(hub)
	var house: Vector3 = Vector3(0,-.96,-4.18)
	box(house,Vector3(10.,10.4,6.16),"rubble_kept")
	wall(house,Vector3(10.,10.4,6.16))
	for s: int in [-1,1]:
		var x: float = s*2.75
		var slope: Basis = Basis(Vector3.BACK,-s*.59)
		box(Vector3(x,5.65,-4.18),Vector3(6.88,.24,7.61),"roof_slab",Color.WHITE,slope)
		beam(Vector3(s*5.61,3.8,-.4),Vector3(0,7.53,-.4),.28)
		beam(Vector3(s*4.74,-5.,-.93),Vector3(s*4.74,4.,-.93),.28)
		for y: float in [1.73,-.6]:
			var p: Vector3 = Vector3(s*3.79,y,-1.)
			box(p,Vector3(1.04,1.54,.14),"timber")
			box(p+Vector3.BACK*.093,Vector3(.88,1.34,.073),"emit",Color("ee9f49"))
			for dx: float in [-.24,0.,.24]:
				box(p+Vector3(dx,0,.15),Vector3(.035,1.4,.036),"timber")
			box(p+Vector3(0,0,.15),Vector3(.9,.06,.04),"timber")
			ward._effect(frame*(p+Vector3.BACK*.28),1.25,false)
		_lamp(hub+Vector3(s*3.8,-1.9,-.51))
	for i: int in 16:
		var x: float = (i-7.5)*.597
		var h: float = 3.42-.66*absf(x)
		box(Vector3(x,3.9+h*.5,-.83),Vector3(.585,h,.19),"timber")
	for h: float in [-2.,.55,3.9]:
		beam(Vector3(-5.,h,-.81),Vector3(5.,h,-.81),.24)
	turn(Vector3(0,5.23,-.52),[-.36,.25,.32,.25],"emit",GOLD,8)
	ward._light(hub+Vector3(0,.81,2.1),24.)
	ward._light(hub+Vector3(0,5.,.66),13.)
	ward.finish(plan,ward._material)

func _mill_yard() -> void:
	var hub: Vector3 = plan.get_node("Wheel").position
	place(hub)
	# A stone catch basin separates the path from the turning paddles.
	wall(Vector3(0,-2.61,.14),Vector3(7.5,4.23,1.98))
	for s: int in [-1,1]:
		box(Vector3(3.6*s,-4.,.14),Vector3(.34,2.1,2.05),"dressed")
		box(Vector3(3.6*s,-2.94,.14),Vector3(.48,.16,2.12),"dressed")
	box(Vector3(0,-4.,1.),Vector3(7.5,2.1,.31),"rubble_kept")
	box(Vector3(0,-2.94,1.),Vector3(7.52,.16,.41),"dressed")
	_waterway(hub+Vector3(-3.52,-3.07,0),hub+Vector3(3.52,-3.07,0),1.84)
	for i: int in 75:
		var p: Vector3 = Vector3(113.+rng.randf_range(-2.,6.) if i%2 else 81.+rng.randf_range(-4.,2.),0,rng.randf_range(14.,47.))
		p.y = ward._ground(p)
		place(p,rng.randf_range(-PI,PI))
		var r: float = rng.randf_range(.27,1.48)
		turn(Vector3.ZERO,[-r,r,.21*r,.93*r,.61*r,.66*r,.76*r,.01],"rock",Color("959485"),6,.83)
		if r>.6:
			wall(Vector3.ZERO,Vector3(1.38*r,r,1.12*r))

func _rotor() -> void:
	wheel = Node3D.new()
	wheel.position = plan.get_node("Wheel").position
	plan.add_child(wheel)
	place(Vector3.ZERO)
	beam(Vector3(0,0,-1.24),Vector3(0,0,.71),.37)
	for i: int in 24:
		var t: float = TAU*i/24.
		var dir: Vector3 = Vector3(sin(t),cos(t),0)
		var other: Vector3 = Vector3(sin(t+TAU/24.),cos(t+TAU/24.),0)
		box(dir*2.95,Vector3(.111,.69,1.22),"timber",Color.WHITE,Basis(Vector3.BACK,-t))
		for s: int in [-1,1]:
			var off: Vector3 = Vector3.BACK*s*.53
			beam(off+dir*2.74,off+other*2.74,.22)
			beam(off+dir*.54,off+other*.54,.17,"flat",BRASS)
			if i%3==0:
				beam(off,off+dir*2.74,.19)
				box(off+dir*2.74,Vector3(.17,.17,.34),"flat",GOLD)
	finish(wheel,ward._material)

func apply(value: int, instant: bool = false) -> void:
	state = value
	if instant:
		speed = 1. if value>0 else 0.
		_tick_parts(10.)

func _tick_parts(dt: float) -> void:
	speed = move_toward(speed,1. if state>0 else 0.,dt*.62)
	water.set_shader_parameter("running",speed)
	fall.visible = speed>.12
	var y: float = plan.get_node("Gate").position.y
	gate.position.y = move_toward(gate.position.y,y+(4.42 if state==2 else 0.),dt*1.55)
	for i: int in handles.size():
		handles[i].rotation.z = move_toward(handles[i].rotation.z,-.81 if state>i else .81,dt*2.8)

func tick(dt: float) -> void:
	_tick_parts(dt)
	wheel.rotate_z(speed*dt*.61)
