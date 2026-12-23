## The silk fishers' abandoned weir beneath the lip of the falls.
class_name LanternGrotto
extends LanternCraft

const HOME := Vector3(60,22.95,-9)
const ROCK := Color("7787ab")
const SILK := Color("d3c4ff")
const BLUE := Color("40babc")
const SNARES := [Vector3(0,0,-5.5),Vector3(0,0,5.5)]
var nets: Array[Node3D] = []
var young: Array[Node3D] = []
var wings: Array[Node3D] = []
var flight: Array[float] = [0.,0.]

func _init(parent: Node3D, ward: RefCounted) -> void:
	super(parent)
	place(HOME)
	_crossing(ward)
	_cave(ward)
	finish(parent,ward._material)
	for offset: Vector3 in SNARES:
		_trap(parent,ward,HOME+offset)

func _crossing(ward: RefCounted) -> void:
	wall(Vector3(21,-.37,0),Vector3(20,.74,3.54))
	for i: int in 44:
		var p := Vector3(11.25+i*.45,-.08,0)
		box(p,Vector3(.43,.16,rng.randf_range(3.43,3.82)),"timber",Color.WHITE*rng.randf_range(.72,1.14))
	for s: int in [-1,1]:
		var start := Vector3(11,0,s*1.72)
		wall(start+Vector3(10,.62,0),Vector3(20,1.24,.26))
		box(start+Vector3(10,-.31,0),Vector3(20,.42,.3),"timber")
		for i: int in 6:
			var p := start+Vector3.RIGHT*i*4.
			turn(p,[-1.,.144,1.46,.133,1.59,.01],"timber",Color.WHITE,7)
			for k: int in 4:
				turn(p,[1.+.067*k,.156,1.05+.067*k,.156],"flat",LanternVeilwing.GOLD,7)
			if i in [0,3,5]:
				ward.place(HOME+p+Vector3.UP*1.73)
				ward._lamp(Vector3.ZERO)
			if i==5: break
			for y: float in [.68,1.17]:
				for j: int in 4:
					var a := p+Vector3(j,y-.29*sin(PI*j/4.),0)
					var b := p+Vector3(j+1,y-.29*sin(PI*(j+1)/4.),0)
					beam(a,b,.071,"flat",Color("d4a467"))
	ward.finish(body,ward._material)

func _cave(ward: RefCounted) -> void:
	var size := Vector3(24,1,16)
	wall(Vector3.DOWN*.5,size)
	box(Vector3.DOWN*.5,size,"rock",ROCK)
	box(Vector3.UP*9.,size+Vector3(3,3,3),"rock",ROCK)
	# Cut the arches back from the walkable boundary. The south and north
	# walls bow outward above the nets so the wings can clear the lip.
	for s: int in [-1,1]:
		wall(Vector3(0,2,s*8),Vector3(24,5,1))
		wall(Vector3(11.6,2,s*5.),Vector3(1.,5,6.6))
		for i: int in range(-5,6):
			_basalt(Vector3(i*2.35,0,s*9.5))
		for i: int in range(-3,4):
			if s>0 and absi(i)<2: continue
			_basalt(Vector3(s*13.4,0,i*2.38))
		for i: int in 8:
			var p := Vector3(i*2.8-9.86,0,s*7.14)
			_crystals(p)
			if i%2==1: ward._light(HOME+p+Vector3.UP*1.1,10.)
	wall(Vector3(-11.6,2,0),Vector3(1,5,16))
	# A shallow pool inlaid with brass threads, like the eye on each wing.
	turn(Vector3.ZERO,[0,7.3,.012,7.3,.013,.01],"dressed",ROCK,32,.92)
	for r: float in [1.32,1.5,4.2,6.03,6.28,7.1]:
		turn(Vector3.ZERO,[.02,r,.02,r-.045],"flat",LanternVeilwing.GOLD,32,.92)
	for i: int in 24:
		var edge := Vector3(sin(i*TAU/24.),0,cos(i*TAU/24.)*.92)
		var left := Vector3(edge.z,0,-edge.x)*.34
		var p := edge*5.14+Vector3.UP*.026
		quad(p-edge*.74,p-left,p+edge*.74,p+left,"flat",BLUE)
		beam(edge*1.51,edge*4.18,.042,"flat",LanternVeilwing.GOLD)
	for i: int in 55:
		var p := Vector3(rng.randf_range(-11,11),7.3,rng.randf_range(-7,7))
		var low: float = rng.randf_range(-3.3,-1.)
		turn(p,[low,.016,-.68,.53,.9,1.39],"rock",ROCK,6)
		if i%3==0:
			var cocoon := p+Vector3.UP*(low-.79)
			beam(p,cocoon,.022,"flat",SILK)
			turn(cocoon,[-.62,.02,-.26,.19,.18,.213,.4,.06],"emit",BLUE,6)
			for j: int in 4:
				turn(cocoon,[j*.11-.24,.22,j*.11-.19,.22],"flat",LanternVeilwing.GOLD,6)
	ward._light(HOME+Vector3.UP*3.,27.)
	for s: int in [-1,1]:
		ward._light(HOME+Vector3(s*6.,1.66,0),12.)

func _basalt(p: Vector3) -> void:
	var h: float = rng.randf_range(2.,5.)
	turn(p,[-6.,2.55,0.,2.28,h,1.96,7.,3.,11.,2.66,12.,.01],"rock",ROCK*rng.randf_range(.72,1.08),7)
	for i: int in 3:
		var offset := p-p.normalized()*1.97+Vector3.UP*(h+i*.38)
		turn(offset,[0,.06,.22,.93,.35,.01],"rock",ROCK,7)

func _crystals(p: Vector3) -> void:
	for i: int in 8:
		var at := p+Vector3(rng.randf_range(-.85,.85),0,rng.randf_range(-.24,.24))
		var h: float = rng.randf_range(.26,1.06)
		turn(at,[-.1,.139,h*.67,.123,h,.001],"emit",BLUE.lerp(LanternVeilwing.LILAC,rng.randf()),5)

func _trap(parent: Node3D, ward: RefCounted, p: Vector3) -> void:
	place(p)
	wall(Vector3.UP*.42,Vector3(1.48,.84,1.48))
	turn(Vector3.ZERO,[0,1.04,.2,1.04,.24,.82,.59,.65,.76,.93,.81,.01],"dressed",ROCK,8)
	turn(Vector3.ZERO,[.62,.84,.73,.96],"flat",LanternVeilwing.GOLD,8)
	finish(parent,ward._material)
	ward._light(p+Vector3.UP*1.86,12.)
	var net := Node3D.new()
	nets.append(net)
	parent.add_child(net)
	net.position = p
	place(Vector3.ZERO)
	for i: int in 12:
		var edge := Vector3(sin(i*TAU/12),0,cos(i*TAU/12))
		var knot := edge*.94+Vector3.UP*1.46
		beam(edge*.73+Vector3.UP*.8,knot,.031,"flat",SILK)
		beam(knot,Vector3.UP*2.63,.036,"flat",SILK)
		beam(knot,edge.rotated(Vector3.UP,PI/6)*.94+Vector3.UP*1.46,.023,"flat",SILK)
	beam(Vector3.UP*2.6,Vector3.UP*7.4,.046,"flat",SILK)
	turn(Vector3.ZERO,[2.45,.07,2.64,.188,2.87,.083],"emit",LanternVeilwing.GOLD,6)
	finish(net,ward._material)
	var baby := Node3D.new()
	young.append(baby)
	parent.add_child(baby)
	turn(Vector3.ZERO,[-.31,.01,-.014,.115,.18,.115,.27,.01],"flat",LanternVeilwing.MILK,7)
	for s: int in [-1,1]:
		var brow := Vector3(s*.056,.18,.096)
		turn(brow,[-.066,.001,-.034,.049,.025,.052,.067,.002],"flat",LanternVeilwing.INK,7)
		turn(brow+Vector3.BACK*.041,[-.022,.025,.018,.026],"emit",LanternVeilwing.AQUA,6)
		beam(brow,brow+Vector3(.09*s,.21,-.04),.019,"flat",LanternVeilwing.GOLD)
	finish(baby,ward._material)
	for s: int in [-1,1]:
		var pivot := Node3D.new()
		baby.add_child(pivot)
		wings.append(pivot)
		for j: int in [-1,1]:
			var tip := Vector3(s*(.55+j*.06),j*.39,0)
			quad(Vector3.ZERO,Vector3(s*.23,j*.37,0),tip,Vector3(s*.46,0,0),"emit",LanternVeilwing.LILAC if j==1 else BLUE)
			beam(tip,Vector3(s*.46,0,0),.026,"flat",LanternVeilwing.INK)
			beam(tip,Vector3(s*.23,j*.37,0),.026,"flat",LanternVeilwing.INK)
			box(tip*.7,Vector3(.143,.143,.04),"flat",LanternVeilwing.INK,Basis(Vector3.BACK,PI/4))
			box(tip*.7,Vector3(.086,.086,.055),"emit",LanternVeilwing.GOLD,Basis(Vector3.BACK,PI/4))
		finish(pivot,ward._material)

func update(n: int, slain: bool, time: float, dt: float, reset: bool = false) -> void:
	for i: int in 2:
		var freed: bool = n & (1<<i) != 0
		nets[i].visible = not freed and not slain
		young[i].visible = not slain
		var target := 1. if freed else 0.
		flight[i] = target if reset else move_toward(flight[i],target,dt*.63)
		var t := smoothstep(0.,1.,flight[i])
		var start: Vector3 = SNARES[i]+Vector3.UP*1.54
		var end := Vector3(-3.+sin(time+i)*1.25,2.8+cos(time*2.+i)*.47,(i*2-1)*2.8)
		young[i].position = HOME+start.lerp(end,t)+Vector3.UP*(sin(t*PI)*2.1+.08*sin(time*6.))
		young[i].rotation.y = PI*.5-(1.-t)*(1.-2*i)*.86
		for j: int in 2:
			wings[i*2+j].rotation.y = (1-2*j)*sin(15.*time+i)*.93
