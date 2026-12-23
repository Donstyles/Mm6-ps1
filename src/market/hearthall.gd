## Inside the mountain. The kingdom wraps around the bell in rising tiers.
class_name LanternHearthall
extends LanternCraft

const CENTER := Vector3(400,10,-32)
const GATE := Vector3(400,10,-14)
const SUN := Color("ffe6a1")
const GLASS := Color("58eee0")
const GILT := Color("eea83c")
const BRASS := Color("bc6d29")
const INK := Color("292546")
const STONE := Color("b19582")
const WINE := Color("7d243a")
const BLUE := Color("24758a")
const TIME_TO_OPEN := 2.45
var doors: Array[Node3D] = []
var pendulum := Node3D.new()
var wheels: Array[Node3D] = []
var obstacle := StaticBody3D.new()
var stand := StaticBody3D.new()
var dial := Node3D.new()
var town := Node3D.new()
var daylight := Node3D.new()
var opening: float = 0.
var end_time: float = 0.
var unlocked: bool = false
var clock: float = 0.
var scene: Node3D
var mat: Callable

func _init(parent: Node3D, vault: RefCounted) -> void:
	super(parent)
	scene = parent
	mat = vault._material
	_gate()
	_walk(vault)
	_belfry(vault)
	_city(vault)
	_sun()
	reset(false)

func _gate() -> void:
	scene.add_child(obstacle)
	obstacle.position = GATE
	var block := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(5.2,6.6,.6)
	block.shape = shape
	block.position.y = 3.2
	obstacle.add_child(block)
	scene.add_child(stand)
	stand.position = GATE+Vector3(0,.64,2.)
	var base := CollisionShape3D.new()
	var stone := BoxShape3D.new()
	stone.size = Vector3(1.7,1.28,1.7)
	base.shape = stone
	stand.add_child(base)
	for s: int in [-1,1]:
		var leaf := Node3D.new()
		doors.append(leaf)
		scene.add_child(leaf)
		place(Vector3.ZERO)
		var center := Vector3(s*1.29,3.22,0)
		box(center,Vector3(2.58,6.49,.4),"timber",Color("78575e"))
		for i: int in 6:
			var p := Vector3(s*(.19+i*.435),3.22,.21)
			box(p,Vector3(.374,6.3,.07),"flat",WINE if s<0 else BLUE)
			for k: int in [-1,1]:
				box(p+Vector3(0,k*(1.9+i*.2),.061),Vector3(.168,.168,.07),"flat",GILT,Basis(Vector3.BACK,PI/4))
		for y: float in [.22,.46,5.99,6.22]:
			box(Vector3(center.x,y,.23),Vector3(2.58,.126,.18),"flat",BRASS)
		for x: float in [.062,2.44]:
			box(Vector3(s*x,3.22,.3),Vector3(.111,6.42,.09),"flat",GILT)
		finish(leaf,mat)
	scene.add_child(dial)
	place(Vector3.ZERO)
	turn(Vector3.ZERO,[0,1.8,.22,1.8,.27,1.44,.45,1.44,.52,.78,1.1,.55,1.2,.88,1.28,.001],"dressed",Color.WHITE,10)
	for i: int in 24:
		var t: float = TAU*i/24.
		var v := Vector3(sin(t),cos(t),0)
		var p := Vector3(0,3.12,-.91)
		beam(p+v*2.35,p+Vector3(sin(t+TAU/24.),cos(t+TAU/24.),0)*2.35,.125,"flat",GILT)
		beam(p+v*2.14,p+v*(2.85 if i%3==0 else 2.56),.067,"emit",BRASS)
	finish(dial,mat)

func _walk(vault: RefCounted) -> void:
	place(GATE)
	box(Vector3(0,-.59,-5.58),Vector3(5.24,1.18,11.38),"dressed",STONE)
	wall(Vector3(0,-.5,-5.58),Vector3(5.24,1.,11.38))
	for s: int in [-1,1]:
		var rail := Vector3(s*2.44,.48,-5.5)
		wall(rail,Vector3(.25,1.43,11.))
		box(rail+Vector3.UP*.43,Vector3(.19,.13,11.1),"flat",GILT)
		box(rail+Vector3.DOWN*.27,Vector3(.28,.41,11.1),"dressed",STONE)
		for i: int in 23:
			var p := Vector3(rail.x,0,-.25-i*.48)
			turn(p,[0,.126,.4,.109,.68,.052,.96,.092],"flat",BRASS,6)
			if i%5==1:
				turn(p,[.89,.16,1.26,.174,1.48,.01],"emit",SUN,8)
				vault._light(GATE+p+Vector3.UP*1.22,5.)
			box(Vector3(s*1.45,.014,p.z),Vector3(.085,.028,.44),"emit",GLASS if s>0 else GILT)
		for i: int in 10:
			var p := Vector3(0,.015,-.56-i*1.04)
			beam(p,p+Vector3(1.3*s,0,.49),.042,"flat",GILT)
	place(CENTER)
	turn(Vector3.ZERO,[-15.,2.8,-3.,5.2,-1.,7.14,-.38,8.,0,8.,0,.001],"dressed",STONE,32)
	var disk := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 8.
	cylinder.height = 1.
	disk.shape = cylinder
	disk.position = CENTER+Vector3.DOWN*.5
	body.add_child(disk)
	for r: float in [1.71,1.91,3.4,6.3,6.48,7.26]:
		turn(Vector3.ZERO,[.012,r,.012,r-.068],"flat",GILT,48)
	for i: int in 32:
		var angle := TAU*i/32.
		var axis := Vector3(sin(angle),0,cos(angle))
		var p := axis*4.86+Vector3.UP*.023
		var d := axis.cross(Vector3.UP)*.378
		quad(p-axis*1.37,p-d,p+axis*1.37,p+d,"flat",WINE if i%2 else BLUE)
		box(axis*2.68+Vector3.UP*.024,Vector3(.33,.03,.33),"flat",BRASS,Basis(Vector3.UP,angle+PI/4))
	# A broad break in the balustrade lets the road meet the disk.
	for i: int in range(2,30):
		place(CENTER,(i+.5)*TAU/32.)
		wall(Vector3(0,.77,7.61),Vector3(1.59,1.7,.29))
		box(Vector3(0,.19,7.61),Vector3(1.56,.41,.29),"dressed",STONE)
		box(Vector3(0,.98,7.61),Vector3(1.56,.11,.21),"flat",GILT)
		for j: int in [-1,0,1]:
			var p := Vector3(j*.5,0,7.61)
			turn(p,[.38,.093,.65,.048,1.,.092],"flat",BRASS,6)
		if i%3==2:
			turn(Vector3.BACK*7.61,[.98,.2,1.32,.19,1.56,.01],"emit",SUN,8)
			vault._light(frame*Vector3(0,1.56,7.43),11.)
	finish(scene,mat)

func _belfry(vault: RefCounted) -> void:
	place(CENTER)
	turn(Vector3.ZERO,[0,1.49,.14,1.49,.28,1.22,.49,.93,.56,.05],"dressed",STONE,16)
	wall(Vector3.UP*.31,Vector3(1.98,.62,1.98))
	for i: int in 8:
		var v := Vector3(sin(i*PI/4.),0,cos(i*PI/4.))
		turn(v, [0,.16,.51,.143,.86,.012],"emit",GLASS,6)
	for s: int in [-1,1]:
		var p := Vector3(s*3.94,0,0)
		wall(p+Vector3.UP*4.,Vector3(.86,8.,.86))
		turn(p,[-1.,.77,.59,.78,1.,.51,6.36,.32,6.82,.73,7.48,.72,8.11,.26,9.5,.008],"dressed",STONE,8)
		for y: float in [1.,1.24,6.32,6.6,7.54]:
			var r := .56 if y<6.45 else .76
			turn(p,[y,r,y+.13,r],"flat",GILT,8)
		beam(p+Vector3.UP*5.7,Vector3(1.78*s,7.38,0),.24,"flat",GILT)
		beam(p+Vector3.UP*7.58,Vector3(0,9.,0),.25,"flat",GILT)
		vault._light(CENTER+p+Vector3(0,3.,1.2),16.)
	box(Vector3.UP*7.22,Vector3(9.46,.38,.55),"timber",STONE)
	turn(Vector3.ZERO,[7.1,.24,10.,.21,10.36,.58,10.8,.01],"flat",GILT,10)
	vault._light(CENTER+Vector3(0,4.,3.),27.)
	vault._light(CENTER+Vector3(0,4.,-3.),42.)
	finish(scene,mat)
	scene.add_child(pendulum)
	pendulum.position = CENTER+Vector3.UP*7.
	place(Vector3.ZERO)
	# Bell mouth, yoke, chased bands and glass drops.
	turn(Vector3.ZERO,[-4.5,2.42,-4.24,2.39,-3.96,2.01,-3.51,1.74,-2.16,1.52,-1.47,1.47,-1.04,1.28,-.75,.71,-.66,.25,-.2,.23],"flat",GILT,32)
	turn(Vector3.ZERO,[-4.5,2.43,-4.5,2.17,-3.7,1.56,-1.66,1.21,-.89,.015],"flat",BRASS,32)
	for band: Vector2 in [Vector2(-4.37,2.44),Vector2(-4.2,2.38),Vector2(-3.87,1.99),Vector2(-1.64,1.54),Vector2(-1.42,1.53)]:
		turn(Vector3.ZERO,[band.x,band.y,band.x+.071,band.y],"emit",SUN,32)
	turn(Vector3.ZERO,[-5.64,.01,-5.23,.39,-4.93,.36,-4.61,.11,-1.,.09],"emit",SUN,10)
	box(Vector3.ZERO,Vector3(3.1,.56,.76),"timber")
	for i: int in 16:
		var a := i*TAU/16.
		var v := Vector3(sin(a),0,cos(a))
		var p := v*1.68-Vector3.UP*2.78
		var side := v.cross(Vector3.UP)*.296
		var tip := Vector3.UP*.91-v*.17
		quad(p+tip,p+side,p-tip,p-side,"flat",INK)
		quad(p+tip*.69+v*.025,p+side*.54+v*.025,p-tip*.69+v*.025,p-side*.54+v*.025,"emit",GLASS if i%2 else SUN)
	finish(pendulum,mat)

func _city(vault: RefCounted) -> void:
	scene.add_child(town)
	scene.add_child(daylight)
	place(CENTER)
	# Pools of midnight and pin lights deep below the hanging road.
	# Flatten the south wall against the threshold so the shell cannot
	# cut through the Cistern or its side courts.
	var lower := Vector3.DOWN*15.
	var upper := Vector3.UP*26.
	for i: int in 48:
		var a := TAU*i/48.
		var b := TAU*(i+1)/48.
		var v := Vector3(sin(a)*36.,0,minf(18.5,cos(a)*36.))
		var w := Vector3(sin(b)*36.,0,minf(18.5,cos(b)*36.))
		if v.z<18.5 or w.z<18.5:
			quad(v+lower,v+upper,w+upper,w+lower,"flat",INK)
		quad(lower,v+lower,w+lower,lower,"flat",INK)
		quad(upper,w+upper,v+upper,upper,"flat",INK)
	for s: int in [-1,1]:
		box(Vector3(s*20,5,18.3),Vector3(34,44,.35),"flat",INK)
	box(Vector3(0,16.75,18.3),Vector3(6,20,.35),"flat",INK)
	box(Vector3(0,-8,18.3),Vector3(6,16,.35),"flat",INK)
	for i: int in 480:
		var v := Vector3(rng.randf_range(-22.,22.),rng.randf_range(-12.,19.),rng.randf_range(-22.,22.))
		if Vector2(v.x,v.z).length()<8.5 or v.z>16.: continue
		var r := rng.randf_range(.017,.072)
		box(v,Vector3(r,r*2.,r),"emit",SUN if i%2 else GLASS,Basis(Vector3.BACK,PI/4))
	for i: int in 16:
		var a := TAU*(i+.5)/16.
		var v := Vector3(sin(a),0,cos(a))
		var p := v*13.9
		turn(p,[-15.,.76,3.,.46,7.2,.41,8.,1.,8.42,1.,9.,.38,20.,.11],"dressed",STONE,8)
		for y: float in [-3.,3.,7.53,8.28]:
			var r := .68 if y<7. else 1.073
			turn(p,[y,r,y+.125,r],"flat",GILT,8)
		beam(p+Vector3.UP*8.15,Vector3.UP*19.,.22,"flat",BRASS)
		if i in [7,8,15,0]: continue
		box(p-v*.62+Vector3.UP*4.8,Vector3(1.95,6.1,.073),"cloth",WINE if i%2 else BLUE,Basis(Vector3.UP,a))
		box(p-v*.73+Vector3.UP*4.8,Vector3(1.16,1.16,.11),"emit",GILT if i%2 else GLASS,Basis(Vector3.UP,a)*Basis(Vector3.BACK,PI/4))
		if i%2: vault._light(CENTER+p-v*2.+Vector3.UP*3.5,26.)
	finish(town,mat)
	# Small, steep roofs repeat the town above. As the bell rings the
	# second tier of windows lights up in answer.
	var windows: Array[Transform3D] = []
	for row: int in 3:
		for i: int in 42:
			var a := TAU*(i+row*.43)/42.
			var v := Vector3(sin(a),0,cos(a))
			if v.z>.74 or (v.z<-.83 and row>0): continue
			var h := rng.randf_range(-3.2,2.1)+row*4.24
			place(CENTER+v*(17.+row*4.3)+Vector3.UP*h,a)
			var r := rng.randf_range(1.03,1.57)
			box(Vector3.DOWN*8.,Vector3(2*r,16.,2.52),"rubble_kept",STONE)
			turn(Vector3.ZERO,[-.26,r*1.52,0,r*1.52,r*1.8,.15,r*2.39,.01],"roof_slab",WINE if i%3 else BLUE,6)
			for k: int in 4:
				box(Vector3(0,-k*2.4,-1.29),Vector3(r*2.,.13,.14),"timber")
				for s: int in [-1,1]:
					var at := Vector3(s*r*.45,-1.27-k*2.4,-1.28)
					if (i+k+s)%3==0:
						box(at,Vector3(.32,.83,.08),"emit",GILT)
					else:
						windows.append(frame*Transform3D(Basis.IDENTITY,at))
	finish(town,mat)
	for pane: Transform3D in windows:
		frame = pane
		box(Vector3.ZERO,Vector3(.32,.83,.08),"emit",SUN)
	finish(daylight,mat)

func _sun() -> void:
	# Two independent tracery wheels in front of the rose window.
	for layer: int in 2:
		var wheel := Node3D.new()
		wheels.append(wheel)
		scene.add_child(wheel)
		wheel.position = CENTER+Vector3(0,5.,-12.+layer*.23)
		place(Vector3.ZERO)
		var count := 24 if layer==0 else 12
		var radius := 10.2 if layer==0 else 7.8
		for i: int in count:
			var a := TAU*i/count
			var dir := Vector3(sin(a),cos(a),0)
			var next := dir.rotated(Vector3.FORWARD,TAU/count)
			var mid := (dir+next).normalized()
			var p := mid*radius
			var left := dir*radius*.63
			var right := next*radius*.63
			var start := mid*radius*.36
			var tint := BLUE if layer==0 else WINE
			quad(start,left,p,right,"emit",tint*(.67 if i%2 else .96))
			var c := mid*radius*.64+Vector3.BACK*.06
			var side := Vector3(mid.y,-mid.x,0)*(.41+layer*.34)
			quad(c+mid*1.77,c-side,c-mid*1.33,c+side,"emit",GLASS if layer==0 else GILT)
			beam(start,left,.12,"flat",BRASS)
			beam(left,p,.124,"emit",SUN)
			beam(p,right,.124,"emit",SUN)
			beam(right,start,.12,"flat",BRASS)
			for r: float in [radius*.92,radius*1.036,radius*.34]:
				beam(dir*r,next*r,.089,"emit",GILT)
		finish(wheel,mat)

func reset(open: bool) -> void:
	unlocked = open
	opening = TIME_TO_OPEN if open else 0.
	end_time = 0.
	daylight.visible = false
	_move_gate()
	pendulum.rotation.z = 0.

func _move_gate() -> void:
	var t := smoothstep(.5,TIME_TO_OPEN,opening)
	for i: int in 2:
		doors[i].position = GATE+Vector3.RIGHT*(i*2-1)*2.71*t
	dial.position = GATE+Vector3.BACK*2.-Vector3.UP*smoothstep(0.,1.41,opening)*6.32
	dial.visible = opening<1.41
	stand.collision_layer = 0 if opening>.58 else 1
	obstacle.collision_layer = 0 if opening>1.92 else 1

func release(game: Node) -> void:
	if unlocked: return
	unlocked = true
	game._sound("chain",-12.).pitch_scale = 1.24
	game._sound("canticle",-11.).pitch_scale = .81

func tick(dt: float, crystal: Node3D, finale: bool = false) -> void:
	clock += dt
	if unlocked and opening<TIME_TO_OPEN:
		opening = minf(TIME_TO_OPEN,opening+dt)
		_move_gate()
	crystal.rotation.y += dt*(.68+opening*2.)
	crystal.position = GATE+Vector3(0,3.+.17*sin(clock*1.7)+smoothstep(0.,1.82,opening)*4.12,2.)
	if finale:
		end_time += dt
		daylight.visible = end_time>.62
		pendulum.rotation.z = sin(end_time*4.6)*.46*exp(-end_time*.49)
	for i: int in wheels.size():
		wheels[i].rotation.z += (1-2*i)*dt*(.036+(.47*exp(-end_time*.68) if finale else 0.))

func near_bell(foot: Vector3) -> bool:
	return unlocked and CENTER.distance_to(foot)<4.4
