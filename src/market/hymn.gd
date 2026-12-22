## The Drowned Choir runs east from the spring, on the same floor as the glen.
extends "res://src/market/craft.gd"

const Craft = preload("res://src/market/craft.gd")
const ROOT: Vector3 = Vector3(112,22.95,-44)
const GOLD: Color = Color("efb467")
const JADE: Color = Color("4a8581")
const PALE: Color = Color("c3e3da")
const NOTE: Array[String] = ["Rain","River","Reed"]
const PITCH: Array[float] = [1.5,1.,1.25]
const COLOR: Array[Color] = [Color("8dcfff"),Color("53f7cd"),Color("ffb454")]
const TUNE: Array[int] = [0,1,2,1]
const STONE: int = 3
const FONT: int = 4
const SITES: Array[Vector3] = [
	Vector3(22,1.58,-9),Vector3(30,1.58,3.8),Vector3(22,1.58,9),
	Vector3(10,1.23,-1.2),Vector3(42,1.35,0)
]
var gate: Node3D = Node3D.new()
var chimes: Array[Node3D] = []
var pendulums: Array[float] = [0.,0.,0.]
var inlays: Array[Node3D] = []
var crown: Node3D = Node3D.new()
var ward: RefCounted
var tune_time: float = 0.
var playing: int = -1
var entered: bool = false

func _init(parent: Node3D, town: RefCounted, water: ShaderMaterial) -> void:
	super(parent)
	ward = town
	place(ROOT)
	# A raised aqueduct from the treeline, a cruciform nave and the last font.
	_corridor(0,13,3.)
	_corridor(13,32,11.)
	_corridor(32,47,5.)
	for s: int in [-1,1]:
		_barrier(Vector3(13,4,7*s),Vector3(.8,8,8))
		_barrier(Vector3(32,4,6.8*s),Vector3(.8,8,9.))
		_barrier(Vector3(.5,3.5,5*s),Vector3(2.,7.,4.))
		for x: int in [12,16,27,32,36,45]:
			var z: float = 2.45 if x==12 or x==32 else (4.3 if x>32 else 6.7)
			_column(Vector3(x,0,z*s))
		for x: int in [16,27]:
			for z: float in [3.3,8.7]:
				_pool(parent,water,Vector3(26. if x==27 else x,0,z*s))
		for x: int in [18,25]:
			_column(Vector3(x,0,10.4*s))
		for i: int in 10:
			var p := Vector3(-1.-i*1.12,.01,s*.96)
			box(p,Vector3(.99,.035,.83),"dressed",PALE)
			if i%3==0:
				turn(p+Vector3.BACK*s*.64,[0,.15,.23,.15,.43,.01],"emit",COLOR[1],6)
	_barrier(Vector3(47,4,0),Vector3(1,8,10))
	for x: int in [0,6,12,32,36,45]:
		_arch(x,4.7 if x>32 else 2.7)
	for z: int in [-8,-4,0,4,8]:
		# Dark oak trusses taper up to a gilded keel.
		for s: int in [-1,1]:
			beam(Vector3(22,7.8,z),Vector3(22+9*s,5.6,z),.42)
		box(Vector3(22,7.55,z),Vector3(2,.52,.9),"dressed")
		beam(Vector3(22,7.55,z),Vector3(22,5.7,z),.07,"flat",GOLD)
		_lamp(Vector3(22,5.55,z))
	# A luminous wheel above the bars and a larger one behind the font.
	for x: float in [31.45,46.36]:
		var radius: float = 1.26 if x<32 else 2.96
		var hub := Vector3(x,5.8 if x<32 else 4.,0)
		for i: int in 16:
			var a := Vector3(0,cos(i*PI/8),sin(i*PI/8))
			var b := Vector3(0,cos((i+1)*PI/8),sin((i+1)*PI/8))
			beam(hub+a*radius,hub+b*radius,.14,"flat",GOLD)
			beam(hub+a*radius*.82,hub+b*radius*.82,.074,"emit",PALE)
			beam(hub+a*radius*.18,hub+b*radius*.82,.092,"flat",GOLD)
		ward._light(ROOT+hub+Vector3.LEFT,11.)
	# Score tablet, west of the three instruments.
	var p: Vector3 = SITES[STONE]-Vector3.UP*1.23
	turn(p,[0,.72,.24,.72,.36,.33,1.08,.29,1.15,.68],"dressed",PALE,8)
	box(p+Vector3.UP*1.2,Vector3(1.05,.14,1.5),"flat",GOLD)
	box(p+Vector3.UP*1.28,Vector3(1.,.04,1.43),"flat",JADE)
	for i: int in TUNE.size():
		box(p+Vector3(0,1.31,(i-1.5)*.3),Vector3(.23+.12*TUNE[i],.036,.1),"emit",COLOR[TUNE[i]])
	wall(p+Vector3.UP*.65,Vector3(1.05,1.3,1.5))
	for i: int in 3:
		_instrument(parent,i)
	_stonework(parent,water)
	_portcullis(parent)
	_font(parent)
	finish(parent,ward._material)
	ward.finish(parent,ward._material)

func _barrier(p: Vector3, size: Vector3) -> void:
	box(p,size,"rubble_kept",PALE)
	wall(p,size)

func _corridor(start: float, end: float, width: float) -> void:
	var x: float = (start+end)*.5
	var dims := Vector3(end-start,1.,width*2.)
	box(Vector3(x,-.5,0),dims,"paving",PALE)
	wall(Vector3(x,-.5,0),dims)
	box(Vector3(x,8.42,0),dims,"rock",JADE)
	for s: int in [-1,1]:
		_barrier(Vector3(x,4,(width+.4)*s),Vector3(end-start,8,.8))
		for h: float in [.34,3.6,6.8]:
			box(Vector3(x,h,width*s),Vector3(end-start,.42,.33),"dressed")
			box(Vector3(x,h+.23,width*s),Vector3(end-start,.05,.38),"flat",GOLD)
		box(Vector3(x,.008,s*1.38),Vector3(end-start,.018,.13),"flat",GOLD)

func _column(at: Vector3) -> void:
	turn(at,[0,.75,.32,.75,.47,.54,.69,.43,5.4,.32,5.81,.61,6.06,.7,8,.47],"dressed",PALE,8)
	wall(at+Vector3.UP*2.,Vector3(1.,4.,1.))
	for h: float in [.42,.84,4.99,5.56,6.]:
		var radius: float = .69 if h<.6 or h>5.5 else .46
		turn(at,[h,radius,h+.1,radius],"flat",GOLD,8)

func _arch(x: int, radius: float) -> void:
	for s: int in [-1,1]:
		var foot := Vector3(x,0,s*radius)
		if x in [0,6]: _column(foot)
		_lamp(foot+Vector3(-.44,2.4,-s*.44))
		for i: int in 6:
			var a: float = PI*i/12.
			var b: float = PI*(i+1)/12.
			beam(Vector3(x,3.42+sin(a)*2.11,s*radius*cos(a)),
				Vector3(x,3.42+sin(b)*2.11,s*radius*cos(b)),.65,"dressed",PALE)
	box(Vector3(x,6.94,0),Vector3(.64,2.4,radius*2),"rubble_kept")
	box(Vector3(x,5.5,0),Vector3(.93,1.,.73),"flat",GOLD)

func _lamp(at: Vector3) -> void:
	ward.place(ROOT)
	ward._lamp(at)
	ward._light(ROOT+at,5.)

func _pool(parent: Node3D, water: ShaderMaterial, at: Vector3) -> void:
	var sheet := MeshInstance3D.new()
	var surface := QuadMesh.new()
	surface.size = Vector2(4.6,3.42)
	sheet.mesh = surface
	sheet.material_override = water
	sheet.transform = Transform3D(Basis(Vector3.RIGHT,-PI/2),ROOT+at+Vector3.UP*.22)
	parent.add_child(sheet)
	for s: int in [-1,1]:
		box(at+Vector3(2.32*s,.14,0),Vector3(.25,.36,3.74),"dressed")
		box(at+Vector3(0,.14,1.78*s),Vector3(4.58,.36,.25),"dressed")
	wall(at+Vector3.UP*.36,Vector3(4.8,.72,3.64))

func _instrument(parent: Node3D, i: int) -> void:
	var pivot := Node3D.new()
	pivot.position = ROOT+SITES[i]+Vector3.UP*1.35
	parent.add_child(pivot)
	chimes.append(pivot)
	var maker := Craft.new(pivot)
	var brass: Color = [Color("cddeec"),Color("50a097"),Color("e59958")][i]
	maker.turn(Vector3.ZERO,[-1.88,.97,-1.68,.97,-1.58,.81,-1.37,.68,-.52,.52,-.32,.38,-.29,.15,0,.1],"flat",brass,16)
	maker.turn(Vector3.ZERO,[-2.15,.01,-2.,.18,-1.87,.17,-1.74,.07,-.32,.045],"flat",GOLD)
	for h: float in [-1.76,-1.59,-.76,-.54]:
		var r: float = .99 if h< -1.65 else (.83 if h< -1.5 else .6)
		maker.turn(Vector3.ZERO,[h,r,h+.059,r],"emit",COLOR[i],16)
	for j: int in 12:
		var a: float = j*PI/6.
		var stud := Vector3(sin(a)*.64,-1.18,cos(a)*.64)
		maker.box(stud,Vector3(.19,.19,.09),"flat",GOLD,Basis(Vector3.UP,a)*Basis(Vector3.BACK,PI/4))
	# One, two or three roundels distinguish the bells without relying on hue.
	for j: int in i+1:
		var tip := Vector3(0,.37+.45*j,0)
		maker.turn(tip,[-.2,.055,0,.24,.2,.055],"emit",COLOR[i],8)
	maker.finish(pivot,ward._material)
	var p: Vector3 = pivot.position-ROOT
	beam(p,p+Vector3.UP*5.,.11,"flat",GOLD)
	wall(p-Vector3.UP*1.6,Vector3(1.6,3.,1.6))
	turn(p-Vector3.UP*2.93,[0,1.3,.16,1.3,.23,1.1,.24,.01],"dressed",PALE,12)
	ward._light(pivot.position+Vector3.LEFT*1.4,15.)

func _portcullis(parent: Node3D) -> void:
	parent.add_child(gate)
	gate.position = ROOT+Vector3.RIGHT*32.
	var maker := Craft.new(gate)
	maker.wall(Vector3.UP*2.,Vector3(.6,4.,5.))
	for i: int in range(-5,6):
		var p := Vector3.BACK*i*.42
		maker.turn(p,[0,.01,.28,.11,.4,.065,5.58,.065],"flat",GOLD,6)
	for h: float in [.48,2.6,3.4]:
		maker.box(Vector3.UP*h,Vector3(.27,.21,4.8),"flat",JADE)
	maker.finish(gate,ward._material)
	for i: int in TUNE.size():
		var lamp := Node3D.new()
		parent.add_child(lamp)
		inlays.append(lamp)
		lamp.position = ROOT+Vector3(31.62,3.98,(i-1.5)*.7)
		var tile := Craft.new(lamp)
		tile.box(Vector3.ZERO,Vector3(.1,.42,.42),"emit",COLOR[TUNE[i]],Basis(Vector3.RIGHT,PI/4))
		tile.finish(lamp,ward._material)
		box(lamp.position-ROOT+Vector3.RIGHT*.11,Vector3(.11,.56,.56),"flat",GOLD,Basis(Vector3.RIGHT,PI/4))

func _stonework(parent: Node3D, water: ShaderMaterial) -> void:
	# Three stepped courses follow the pitched roof above the forest door.
	for i: int in 8:
		var w: float = 14.-i*1.6
		box(Vector3(.5,7.1+i*.36,0),Vector3(3.2,.39,w),"dressed",PALE)
		box(Vector3(.5,7.28+i*.36,0),Vector3(3.38,.086,w+.3),"roof_slab")
	for s: int in [-1,1]:
		beam(Vector3(-1.32,7.,s*7.32),Vector3(-1.32,10.3,0),.32,"flat",GOLD)
		var post := Vector3(-.72,0,s*5.19)
		_column(post)
		turn(post,[7.8,.85,8.2,.91,8.6,.47,9.85,.01],"roof_slab",PALE,8)
		for j: int in 7:
			var start := Vector3(-1.3,7.3,s*(3.46+.47*j))
			var tip := start+Vector3(-.41,-rng.randf_range(.8,3.8),.18)
			var side := Vector3.BACK*rng.randf_range(.31,.6)
			quad(start-side,start+side,tip+side,tip-side,"ivyfree",Color("748a65"),Vector2(1.,2.))
		# Falling water at the two northern and southern cistern mouths.
		for x: int in [16,26]:
			var p := Vector3(x,4.52,s*10.48)
			box(p,Vector3(1.46,1.05,1.48),"dressed",PALE)
			box(p+Vector3(0,0,-s*.76),Vector3(.91,.67,.07),"flat",Color("102836"))
			var sheet := MeshInstance3D.new()
			var stream := QuadMesh.new()
			stream.size = Vector2(.71,4.32)
			sheet.mesh = stream
			sheet.material_override = water
			sheet.position = ROOT+Vector3(x,2.35,s*9.63)
			parent.add_child(sheet)
			ward._light(ROOT+Vector3(x,1.84,s*9.12),8.)
		# The hanging galleries flank the eastern rose window.
		for x: float in [13.52,31.43]:
			for z: float in [4.1,6.6,9.1]:
				var at := Vector3(x,1.05,s*z)
				var axis: float = -1. if x>20 else 1.
				box(at+Vector3.UP*2.08,Vector3(.32,4.58,1.82),"dressed",PALE)
				box(at+Vector3(.19*axis,2.1,0),Vector3(.14,4.1,1.58),"flat",Color("0d2332"))
				for k: int in 3:
					var v := at+Vector3(.3*axis,.2,(k-1)*.47)
					var top: float = 4.52 if k==1 else 3.74
					turn(v,[0,.15,top-.24,.15,top,.01],"flat",GOLD,6)
					for i: int in 4:
						var y: float = i*.81+.31
						var jewel: Color = COLOR[(i+k)%3]*.63
						box(v+Vector3(.15*axis,y,0),Vector3(.08,.31,.31),"emit",jewel,Basis(Vector3.RIGHT,PI/4))
				for side: int in [-1,1]:
					beam(at+Vector3(0,4.18,side*.95),at+Vector3(0,5.41,0),.26,"dressed")
		# Tall vertical accents at the two side bells.
		for j: int in 3:
			var p := Vector3(22+(j-1)*1.3,6.92,s*10.67)
			var length: float = 3.3 if j==1 else 4.9
			box(p+Vector3.DOWN*length*.5,Vector3(1.13,length,.06),"cloth_woad")
			for k: int in [-1,1]:
				beam(p+Vector3.RIGHT*k*.5,p+Vector3(k*.5,-length,0),.065,"flat",GOLD)
				beam(p+Vector3(k*.5,-length,0),p+Vector3.DOWN*(length+.43),.065,"flat",GOLD)
			var seal := p+Vector3(0,-length*.5,-s*.12)
			box(seal,Vector3(.56,.56,.05),"flat",GOLD,Basis(Vector3.BACK,PI/4))
			box(seal+Vector3.FORWARD*s*.06,Vector3(.32,.32,.05),"emit",COLOR[0 if s<0 else 2],Basis(Vector3.BACK,PI/4))
	for j: int in 3:
		box(Vector3(-1.26,8.09,(j-1)*.88),Vector3(.16,.51,.51),"emit",COLOR[j],Basis(Vector3.RIGHT,PI/4))
	# Trim the edge of the vault around the crown with a fan of organ pipes.
	for s: int in [-1,1]:
		for i: int in 6:
			var p := Vector3(44.98,0,s*(2.85+.36*i))
			var h: float = 3.1+i*.67
			turn(p,[0,.16,h-.25,.16,h,.21],"flat",GOLD,8)
			turn(p,[h-.54,.167,h-.35,.17],"emit",COLOR[i%3],8)

func _font(parent: Node3D) -> void:
	var p: Vector3 = SITES[FONT]-Vector3.UP*1.35
	turn(p,[0,1.35,.2,1.35,.3,.81,.43,.5,1.,.42,1.24,1.14,1.42,1.18,1.47,.96,1.32,.01],"dressed",PALE,16)
	turn(p,[1.34,1.2,1.42,1.2],"flat",GOLD,16)
	turn(p,[1.47,.93,1.48,.01],"emit",COLOR[1],16)
	wall(p+Vector3.UP*.7,Vector3(1.9,1.4,1.9))
	parent.add_child(crown)
	crown.position = ROOT+p+Vector3.UP*2.2
	var maker := Craft.new(crown)
	for i: int in 8:
		var spoke := Vector3(sin(i*PI/4),0,cos(i*PI/4))*.45
		maker.turn(spoke,[0,.15,.45,.12,.66,.01],"flat",GOLD,5)
		maker.turn(spoke,[.55,.01,.69,.082,.81,.01],"emit",PALE,5)
	maker.turn(Vector3.ZERO,[0,.56,.22,.59],"flat",GOLD,16)
	maker.finish(crown,ward._material)
	ward._light(ROOT+p+Vector3.UP*2.9,22.)

func inside(game: Node) -> bool:
	var p: Vector3 = game.player.position-ROOT
	return p.x>0. and p.x<48. and absf(p.z)<12.

func sync(rite: RefCounted, instant: bool = false) -> void:
	for i: int in inlays.size():
		inlays[i].visible = i<rite.song
	crown.visible = not rite.company.chorus
	if instant:
		gate.position.y = ROOT.y+(4. if rite.song==TUNE.size() else 0.)
		entered = false
		playing = -1
		for i: int in chimes.size():
			pendulums[i] = 0.
			chimes[i].rotation = Vector3.ZERO

func tick(game: Node, dt: float) -> void:
	if not inside(game):
		if entered:
			playing = -1
			game._save()
			entered = false
		return
	if not entered:
		entered = true
		if game.rite.song<0: game.rite.song = 0
		game._tell("The Drowned Choir   ·   A hymn carved in green stone")
		game._save()
	if game.rite.song==TUNE.size():
		gate.position.y = move_toward(gate.position.y,ROOT.y+4.,dt*1.52)
	crown.rotation.y += dt*.6
	crown.position.y = ROOT.y+2.2+.102*sin(game.time*2.)
	if playing>=0:
		tune_time -= dt
		if tune_time<=0.:
			if playing==TUNE.size():
				playing = -1
			else:
				_strike(game,TUNE[playing])
				playing += 1
				tune_time = 1.8 if playing==TUNE.size() else .82
	for i: int in chimes.size():
		pendulums[i] = maxf(0.,pendulums[i]-dt)
		var t: float = 2.-pendulums[i]
		chimes[i].rotation.z = .29*sin(t*9.5)*pow(pendulums[i]*.5,2.)

func _strike(game: Node, i: int) -> void:
	game._sound("peal",-9.).pitch_scale = PITCH[i]
	pendulums[i] = 2.

func target(game: Node) -> int:
	if not inside(game): return -1
	for i: int in SITES.size():
		var dir: Vector3 = ROOT+SITES[i]-game.eye.global_position
		if dir.length()<2.65 and dir.normalized().dot(-game.eye.global_basis.z)>.44:
			return i
	return -1

func action(i: int, rite: RefCounted) -> String:
	if i==STONE: return "Hear the hymn"
	if i==FONT: return "Return to spring" if rite.company.chorus else "Take the crown"
	return "Ring "+NOTE[i]

func goal(rite: RefCounted) -> String:
	if rite.company.chorus: return "Use the font to reach the spring"
	if rite.song==TUNE.size(): return "Seek the crown beyond the gate"
	return "Answer the hymn    %d / 4" % maxi(0,rite.song)

func use(game: Node, i: int) -> void:
	var r: RefCounted = game.rite
	playing = -1
	if i==STONE:
		playing = 0
		tune_time = 0.
		game._tell("Rain falls into River. Reed bends back to River.",6.)
		if not r.heard:
			r.heard = true
			game._save()
	elif i==FONT:
		if r.song!=TUNE.size(): return
		if r.company.chorus:
			game._land(Transform3D(Basis(Vector3.UP,-PI/2),game.glen.shrine+Vector3(2.,.25,0)))
			game._tell("The water carries you back to Amber Glen.")
			game._sound("matins",-11.)
			game._save()
			entered = false
		else:
			r.company.chorus = true
			r.company.rebuild()
			sync(r)
			game._tell("Choir crown   ·   All heroes gain 12 maximum health",5.)
			game._sound("canticle",-8.)
			game._save()
	else:
		_strike(game,i)
		if r.song>=TUNE.size(): return
		if i==TUNE[maxi(0,r.song)]:
			r.song = maxi(0,r.song)+1
			if r.song==TUNE.size():
				game._sound("chain",-12.)
				game._tell("The water falls silent. The eastern gate rises.",4.)
			else:
				game._tell(NOTE[i]+"   ·   The hall answers.")
		else:
			r.song = 1 if i==TUNE[0] else 0
			game._tell("A new verse begins with Rain." if r.song==1 else "The hymn breaks. Listen to the green stone.")
		sync(r)
		game._save()
