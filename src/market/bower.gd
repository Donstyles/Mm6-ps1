## A counterweighted lift between the glass court and the birches.
class_name LanternBower
extends LanternCraft

const GOLD: Color = LanternWard.GOLD
const TEAL: Color = Color("1b565a")
const GLASS: Color = Color("78ffe2")
const COURT := Vector3(428,10,0)
const LENGTH: float = 2.4
var spindle := Node3D.new()
var petals := Node3D.new()
var landing: Transform3D
var handle: Vector3
var locked := Node3D.new()
var elapsed: float = 0.
var changed: bool = false
var rising: bool = false

func _init(parent: Node3D, lights: LanternWard, at: Transform3D, surface: bool) -> void:
	var root := Node3D.new()
	parent.add_child(root)
	super(root)
	landing = at
	root.transform = at
	handle = at*Vector3(0,1.42,-.8)
	for part: Node3D in [spindle,petals,locked]: root.add_child(part)
	turn(Vector3.ZERO,[-.14,1.87,.01,1.87,.05,1.68,.05,.01],"timber",Color.WHITE,16)
	wall(Vector3(0,1.3,-1.23),Vector3(3.4,2.6,.24))
	for s: int in [-1,1]:
		var post := Vector3(1.48*s,0,-.52)
		wall(post+Vector3.UP*2.,Vector3(.34,4.,1.4))
		turn(post,[-.42,.4,.32,.4,.45,.26,3.8,.22,4.,.344,4.2,.36,4.3,.01],"dressed",Color.WHITE,8)
		for y: float in [.39,2.78,3.6]:
			turn(post+Vector3.UP*y,[0,.286,.12,.286,.15,.22],"flat",GOLD,8)
		for y: float in [.54,1.2]:
			beam(post+Vector3.UP*y,post+Vector3(0,y,1.63),.092,"timber")
		beam(post+Vector3(0,0,1.61),post+Vector3(0,1.36,1.61),.138,"timber")
		turn(post+Vector3(0,1.34,1.61),[-.1,.135,.16,.135,.38,0.],"emit",GLASS,6)
		for j: int in 10:
			var link := post+Vector3(-s*.36,2.+j*.22,.44)
			for k: int in [-1,1]:
				var side := Vector3(1,0,0) if j%2==0 else Vector3(0,0,1)
				beam(link+side*.063*k,link+side*.063*k+Vector3.UP*.246,.038,"flat",LanternWard.BRASS)
				beam(link+Vector3.UP*.132+Vector3.UP*.115*k-side*.063,link+Vector3.UP*.132+Vector3.UP*.115*k+side*.063,.04,"flat",GOLD)
		beam(post+Vector3.UP*2.7,Vector3(0,4.05,-.52),.18)
		beam(post+Vector3.UP*3.93,post+Vector3(0,4.05,1.54),.18)
	box(Vector3(0,3.98,0),Vector3(3.91,.27,2.84),"timber")
	box(Vector3(0,1.88,-1.19),Vector3(2.94,3.78,.09),"cloth_woad")
	if surface:
		for i: int in 5:
			var extent: float = 2.85-.5*i
			turn(Vector3(0,4.13+i*.36,0),[0,extent,.09,extent,.47,extent-.54],"flat",TEAL.lightened(.025*i),8,.8)
			turn(Vector3(0,4.13+i*.36,0),[0,extent+.02,.05,extent+.02],"flat",GOLD,8,.8)
		turn(Vector3(0,5.92,0),[0,.422,.42,.26,.54,.39,1.5,.008],"flat",GOLD,8)
	else:
		for s: int in [-1,1]:
			beam(Vector3(s*1.35,4.,0),Vector3(s*1.35,8.,0),.24)
	# Dial carved into the back wall. A blade of light runs up each open leaf.
	for i: int in 24:
		var arm := Vector3(sin(TAU*i/24.),cos(TAU*i/24.),0)
		var p := Vector3(0,1.62,-1.04)
		var next := Vector3(sin(TAU*(i+1)/24.),cos(TAU*(i+1)/24.),0)
		beam(p+arm*.91,p+next*.91,.06,"flat",GOLD)
		beam(p+arm*.92,p+arm*(1.07 if i%3==0 else .98),.04,"flat",LanternWard.BRASS)
	box(Vector3(0,1.62,-.93),Vector3(.48,.48,.21),"flat",GOLD,Basis(Vector3.BACK,PI/4))
	box(Vector3(0,1.62,-.81),Vector3(.32,.32,.09),"flat",TEAL,Basis(Vector3.BACK,PI/4))
	lights._light(at*Vector3(0,2.7,1.25),8.)
	finish(root,lights._material)
	for i: int in 8:
		var arm := Vector3(sin(TAU*i/8.),cos(TAU*i/8.),0)
		var tangent := Vector3(-arm.y,arm.x,0)
		for s: int in [-1,1]:
			var p := Vector3(0,1.62,-1.)
			beam(p+arm*.36,p+arm*.55+tangent*.117*s,.029,"emit",GLASS)
			beam(p+arm*.55+tangent*.117*s,p+arm*.84,.034,"emit",GLASS)
	box(Vector3(0,1.62,-.75),Vector3(.22,.22,.07),"emit",GLASS,Basis(Vector3.BACK,PI/4))
	finish(petals,lights._material)
	if surface: _latch()
	finish(locked,lights._material)
	spindle.position = Vector3(0,3.4,.16)
	for i: int in 12:
		var axis := Vector3(0,sin(TAU*i/12.),cos(TAU*i/12.))
		beam(axis*.33-Vector3.RIGHT*1.25,axis*.33+Vector3.RIGHT*1.25,.17,"timber")
		for s: int in [-1,1]:
			var hub := Vector3.RIGHT*s*1.09
			beam(hub,hub+axis*.47,.081,"flat",GOLD)
	finish(spindle,lights._material)
	unlock(not surface)

func _latch() -> void:
	for s: int in [-1,1]:
		var a := Vector3(s*1.35,.76,-.68)
		var b := Vector3(-s*1.35,2.48,-.68)
		var along := a.direction_to(b)
		var across := Vector3(-along.y,along.x,0)
		for j: int in 15:
			var p := a.lerp(b,j/14.)+Vector3.BACK*s*.043
			var axis := across if j%2==0 else Vector3.BACK
			for i: int in 10:
				var u: float = i*TAU/10.
				var v: float = (i+1)*TAU/10.
				var start := p+along*cos(u)*.158+axis*sin(u)*.086
				var stop := p+along*cos(v)*.158+axis*sin(v)*.086
				beam(start,stop,.042,"flat",LanternWard.IRON.lightened(.11) if i<5 else LanternWard.IRON)
	var lock := Vector3(0,1.58,-.463)
	for i: int in 10:
		var u: float = i*PI/10.
		var v: float = (i+1)*PI/10.
		beam(lock+Vector3(cos(u)*.164,.14+sin(u)*.2,0),lock+Vector3(cos(v)*.164,.14+sin(v)*.2,0),.059,"flat",LanternWard.BRASS)
	box(lock,Vector3(.51,.43,.134),"flat",LanternWard.BRASS)
	box(lock+Vector3.BACK*.077,Vector3(.413,.35,.049),"flat",LanternWard.RED)
	box(lock+Vector3(0,.034,.115),Vector3(.104,.104,.026),"flat",LanternWard.BLACK,Basis(Vector3.BACK,PI/4))
	box(lock+Vector3(0,-.038,.115),Vector3(.047,.132,.026),"flat",LanternWard.BLACK)
	for s: int in [-1,1]:
		for t: int in [-1,1]:
			box(lock+Vector3(s*.163,t*.13,.103),Vector3(.033,.033,.026),"flat",GOLD)

func unlock(open: bool) -> void:
	locked.visible = not open
	petals.visible = open

func nearby(game: Node) -> bool:
	var local: Vector3 = landing.affine_inverse()*game.player.position
	if local.z< -.62 or absf(local.x)>1.38: return false
	var ray: Vector3 = handle-game.eye.global_position
	return ray.length()<3.35 and ray.normalized().dot(-game.eye.global_basis.z)>.65

func start(game: Node) -> void:
	rising = game.below()
	changed = false
	elapsed = 0.
	game.held.fill(false)
	game._show(game.Mode.RIDE)
	game._sound("chain",-7.)

func tick(game: Node, dt: float) -> void:
	elapsed = minf(LENGTH,elapsed+dt)
	var offset: float = elapsed-LENGTH*.5
	var direction: float = 1. if rising else -1.
	if not changed and offset>=0.:
		changed = true
		game._cross_bower(rising)
	var here: RefCounted = game.vault.bower if game.below() else self
	here.spindle.rotation.x = elapsed*direction*4.
	var travel: float = smoothstep(0.,LENGTH*.5,elapsed) if not changed else smoothstep(0.,LENGTH*.5,elapsed-LENGTH*.5)-1.
	game.eye.position.y = 1.61+direction*travel*1.24
	if elapsed>=LENGTH:
		game.eye.position.y = 1.61
		game._show(game.Mode.PLAY)
	game.hud.queue_redraw()

func draw(h: Control) -> void:
	var opacity: float = 1.-smoothstep(.32,1.13,absf(elapsed-LENGTH*.5))
	h.draw_rect(Rect2(0,0,h.width,h.height),Color(.023,.018,.032,opacity))
	if opacity>.72:
		var ink: Color = h.GOLD
		ink.a = (opacity-.72)/.28
		h._ink(h.centre+Vector2(0,7),"Amber Glen" if rising else "The Glass Court",30,ink)
