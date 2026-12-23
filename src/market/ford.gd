## Water beneath the eastern road of the mine. The west end shares its
## foundation with the quarry. The far bank is the only way to the shell.
class_name LanternFord
extends LanternCraft

const ENTRY := 412.
const BASE := Vector3(426,10,36)
const ALTAR := BASE+Vector3.RIGHT*10.
const FOG := Color("78d1d6")
const GREEN := Color("1d5759")
const GOLD := Color("f5b04a")
const PALE := Color("ffedbe")
const DEEP := Color("22384e")
var shell := Node3D.new()
var water := Node3D.new()
var sheen := Node3D.new()

func _init(parent: Node3D, vault: RefCounted) -> void:
	super(parent)
	place(BASE)
	# Dry deck on a submerged arcade. A pair of low parapets keeps the
	# warden's only path to the shrine narrow enough for a single beast.
	wall(Vector3(-1,-.4,0),Vector3(26.4,.8,4.4))
	for x: int in range(-14,12):
		for z: int in range(-2,2):
			var p := Vector3(x+.5,-.156,z+.5)
			box(p,Vector3(.992,.321,.996),"dressed",Color("899693")*rng.randf_range(.85,1.12))
		if x%3==0:
			box(Vector3(x,-1.34,0),Vector3(1.,2.,3.84),"rubble_kept")
		for s: int in [-1,1]:
			box(Vector3(x+.5,.043,s*1.86),Vector3(.989,.24,.31),"dressed")
			box(Vector3(x+.5,.013,s*1.32),Vector3(1.,.017,.053),"flat",GOLD)
			if x%4==0:
				var p := Vector3(x,0,s*1.93)
				turn(p,[-1.2,.26,.88,.21,1.,.29,1.06,.22,1.14,.005],"dressed",PALE,8)
				turn(p,[.75,.243,.811,.25],"emit",FOG,8)
				turn(p,[1.09,.01,1.266,.128,1.61,.01],"emit",FOG,6)
				vault._light(BASE+p+Vector3.UP*1.26,6.)
			if x%2==0:
				box(Vector3(x,.018,s*1.32),Vector3(.239,.02,.239),"emit",FOG,Basis(Vector3.UP,PI/4))
	for s: int in [-1,1]:
		wall(Vector3(-1,2,s*2.08),Vector3(26.52,5,.64))
		box(Vector3(-13,3.8,s*4.29),Vector3(2.06,9.3,4.61),"rubble_kept")
		for i: int in range(-3,4):
			var p := Vector3(i*4.2,-2.14,s*7.9)
			box(p+Vector3.UP*6.,Vector3(4.32,14.,1.61),"rubble_kept",Color("819eb4"))
			# Cut channels and wet ledges catch the light beside the deck.
			for j: int in 7:
				var v := p+Vector3(rng.randf_range(-1.9,1.91),0,-s*rng.randf_range(.61,1.62))
				var h := rng.randf_range(1.46,3.8)
				turn(v,[0,.95,h-.56,.78,h,.51,h+.21,.006],"rock",GREEN,7)
			for j: int in 9:
				var spout := p+Vector3(.052*(j-4),2.71,-s*2.35)
				var drop := spout+Vector3(.06*(j-4),-1.11,-s*.573)
				beam(spout-Vector3(0,0,-s*1.1),spout,.072,"emit",FOG*.59)
				beam(spout,drop,.051,"emit",FOG*rng.randf_range(.36,.84))
				box(drop+Vector3.DOWN*.051,Vector3(.27,.083,.32),"emit",FOG*.63)
			var vent := p+Vector3(0,5.,-s*.95)
			box(vent,Vector3(1.,6.,.12),"emit",Color("36918c"))
			for y: float in [-3.,-.36,2.97]:
				box(vent+Vector3(0,y,-.21*s),Vector3(1.34,.16,.28),"flat",GOLD)
			for k: int in [-1,0,1]:
				box(vent+Vector3(k*.34,0,-s*.13),Vector3(.075,6.,.09),"flat",DEEP)
		for x: float in [-13.,0.,8.]:
			var foot := Vector3(x,0,s*2.47)
			turn(foot,[-2.,.73,.46,.74,.62,.498,5.2,.487,5.62,.769,10.,.79],"dressed",PALE,9)
			for y: float in [.68,1.,4.94,5.184]:
				turn(foot,[y,.53,y+.09,.547],"flat",GOLD,9)
			var last := foot+Vector3.UP*4.22
			for i: int in 10:
				var a := PI*.05*(i+1)
				var end := Vector3(x,4.22+2.55*sin(a),s*2.47*cos(a))
				beam(last,end,.59,"dressed")
				beam(last-Vector3.RIGHT*.31,end-Vector3.RIGHT*.31,.094,"flat",GOLD)
				last = end
			var drape := foot+Vector3(-.57,3.89,s*.18)
			box(drape,Vector3(.064,2.58,.87),"cloth",Color("22607a"))
			for y: float in [-.91,.73]:
				box(drape+Vector3(-.06,y,0),Vector3(.05,.06,.87),"flat",GOLD)
			box(drape-Vector3.RIGHT*.056,Vector3(.08,.51,.51),"emit",FOG,Basis(Vector3.RIGHT,PI/4))
	box(Vector3(0,10,0),Vector3(31,1,18),"rubble_kept")
	box(Vector3(12.29,3.7,0),Vector3(1.,13.,18.),"rubble_kept")
	wall(Vector3(11.9,2,0),Vector3(.62,6,5))
	var shrine := ALTAR-BASE
	turn(shrine,[0,1.21,.18,1.,.47,.53,.88,.47,1.14,.94,1.18,.01],"dressed",PALE,10)
	turn(shrine,[.63,.55,.72,.56],"emit",FOG,10)
	wall(shrine+Vector3.UP*.56,Vector3(1.43,1.12,1.44))
	for i: int in 23:
		var y := 2.45+1.24*sin(i*1.57)+.96*cos(i*.314)
		turn(Vector3(11.56,0,(i-11)*.34),[0,.168,y,.16,y+.052,.004],"flat",GOLD,7)
	vault._light(ALTAR+Vector3(-.82,2.64,0),23.)
	vault._light(BASE+Vector3(-2,3.56,0),25.)
	box(Vector3(0,-.741,0),Vector3(30,.21,17),"emit",Color("154957"))
	finish(parent,vault._material)
	place(Vector3.ZERO)
	parent.add_child(shell)
	# A fluted river shell with a warm pearl inside.
	for i: int in range(-5,6):
		var a := i*.219
		var tip := Vector3(0,cos(a),sin(a))*(.93-absf(i)*.041)
		beam(Vector3.ZERO,tip,.141,"flat",PALE if i%2 else GOLD)
		turn(tip,[-.11,.07,.07,.11,.14,.01],"emit",PALE,7)
	turn(Vector3(-.113,.28,0),[-.241,.04,-.11,.21,.08,.23,.219,.013],"emit",FOG,10)
	finish(shell,vault._material)
	parent.add_child(water)
	parent.add_child(sheen)
	for layer: Node3D in [water,sheen]:
		for i: int in 148:
			var p := Vector3(rng.randf_range(-13.,11.),0,rng.randf_range(-8.,8.))
			box(p,Vector3(.024,.012,rng.randf_range(.18,1.36)),"emit",FOG*rng.randf_range(.34,.8))
		finish(layer,vault._material)
	tick(0.)

func tick(time: float) -> void:
	shell.position = ALTAR+Vector3.UP*(1.56+.109*sin(2.*time))
	shell.rotation.y = .52*sin(time)
	water.position = BASE+Vector3(.16*sin(time),-.58,.86*sin(time*.8))
	sheen.position = BASE+Vector3(.35*cos(time*.46),-.54,1.3*sin(time*.62))
