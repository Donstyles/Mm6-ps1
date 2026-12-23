## Stoneleaf Quarry. A double track runs out beneath the abandoned crane.
class_name LanternQuarry
extends LanternCraft

const BASE := Vector3(400,10,36)
const ALTAR := BASE+Vector3.BACK*14.1
const BRONZE := Color("bd7339")
const GILT := Color("f6ae45")
const ROCK := Color("857e88")
const IRON := Color("3c3540")
const LIGHT := Color("85ebac")
const GREEN := Color("3d755f")
var leaf := Node3D.new()
var wheel := Node3D.new()
var visited := false

func _init(parent: Node3D, vault: RefCounted) -> void:
	super(parent)
	place(BASE)
	# Nine metres of timbered drift, clear of the lift's ropes.
	for s: int in [-1,1]:
		var p := Vector3(s*2.7,3,-19.5)
		wall(p,Vector3(.4,6,9.3))
		box(p,Vector3(.46,6,9.3),"rubble_kept")
		wall(Vector3(s*7.7,3,-15.1),Vector3(10.,6,.46))
		wall(Vector3(-12.41,3,s*8.),Vector3(.6,6,16.))
		wall(Vector3(12.41,3,s*8.92),Vector3(.6,6,14.16))
		for z: float in [-23.55,-19.5,-15.6]:
			var foot := Vector3(s*2.36,0,z)
			beam(foot,foot+Vector3.UP*5.7,.32)
			beam(foot+Vector3.UP*3.1,Vector3(s*.6,5.1,z),.23)
			beam(Vector3(0,5.1,z),foot+Vector3.UP*5.1,.4)
			var lamp := foot+Vector3(-s*.22,2.4,0)
			turn(lamp,[-.39,.06,-.21,.19,.28,.14,.42,.001],"emit",LIGHT,6)
			vault._light(BASE+lamp,10.)
			for y: float in [1.,2.8,4.6]:
				box(foot+Vector3.UP*y,Vector3(.36,.097,.36),"flat",BRONZE)
	box(Vector3(0,5.6,-19.5),Vector3(5.5,.57,9.1),"rubble_kept")
	wall(Vector3(0,2,15.77),Vector3(25,6,.47))
	box(Vector3(0,-.52,-4),Vector3(25,1.04,40),"earth",Color("ac9f85"))
	wall(Vector3(0,-.52,0),Vector3(25,1.04,32))
	wall(Vector3(0,-.52,-20),Vector3(5.42,1.04,8))
	for i: int in 43:
		var p := Vector3(0,.002,-23.7+i*.84)
		box(p,Vector3(2.78,.036,.24),"timber",Color("ac9884"),Basis(Vector3.UP,rng.randf_range(-.053,.053)))
		for s: int in [-1,1]:
			box(p+Vector3(1.19*s,.021,0),Vector3(.088,.037,.106),"flat",GILT)
	for s: int in [-1,1]:
		box(Vector3(s*.91,.032,-6.),Vector3(.11,.026,35.9),"flat",BRONZE)
	for i: int in 130:
		var pos := Vector3(rng.randf_range(-11.,11.),.011,rng.randf_range(-14.,14.))
		if absf(pos.x)<1.64: continue
		var radius := rng.randf_range(.23,1.25)
		turn(pos,[0,radius,.003,.001],"rock",ROCK,6,.69)
	for i: int in range(-5,6):
		for s: int in [-1,1]:
			if s<0 or absi(i)>1:
				_wall_rock(Vector3(s*15.3,0,i*3.13))
			if absi(i)<=4 and (s>0 or absi(i)>1):
				_wall_rock(Vector3(i*3.15,0,s*18.6))
	# Lanterns catch the green seams in the two cut faces.
	for s: int in [-1,1]:
		for i: int in 7:
			if s==1 and i==3: continue
			var p := Vector3(s*12.03,0,i*4.28-12.6)
			for k: int in 12:
				var pos := p+Vector3(-s*rng.randf_range(.08,.71),0,rng.randf_range(-1.,1.))
				var h := rng.randf_range(.17,1.58)
				turn(pos,[-.19,.224,h*.71,.16,h,.001],"emit" if k%4==0 else "flat",LIGHT,5)
			vault._light(BASE+p+Vector3(-2*s,1.65,0),14.)
			if i%2==1:
				box(p+Vector3(0,4.2,0),Vector3(.48,9.9,.55),"timber")
				beam(p+Vector3.UP*4.,Vector3(s*6.,8.44,p.z),.43)
				beam(p+Vector3.UP*8.46,Vector3(0,8.46,p.z),.51)
				var lamp := Vector3(s*5.54,4.24,p.z)
				beam(lamp,Vector3(lamp.x,8.48,p.z),.066,"flat",IRON)
				turn(lamp,[-.52,.23,-.33,.4,.32,.4,.6,.04],"emit",GILT,8)
				for y: float in [-.36,.29]:
					turn(lamp,[y,.428,y+.11,.428],"flat",IRON,8)
				vault._light(BASE+lamp,26.)
	for i: int in 65:
		var p := Vector3(rng.randf_range(-13.,13.),10.,rng.randf_range(-15.,16.))
		turn(p,[-rng.randf_range(.83,3.8),.07,0.,1.25,4.,2.2],"rock",ROCK,6)
	box(Vector3.UP*13.,Vector3(32,2,36),"rock",ROCK)
	vault._light(BASE+Vector3(0,3,-10),16.)
	vault._light(BASE+Vector3(0,4,0),19.)
	_rigging()
	_crane(vault)
	finish(parent,vault._material)
	parent.add_child(wheel)
	wheel.position = BASE+Vector3(0,5.86,14.6)
	place(Vector3.ZERO)
	for i: int in 24:
		var a := i*TAU/24.
		var r := Vector3(cos(a),sin(a),0)
		var b := Vector3(cos(a+TAU/24.),sin(a+TAU/24.),0)
		beam(r*3.2,b*3.2,.36,"timber")
		beam(r*2.91,b*2.91,.094,"flat",GILT)
		box(r*3.47,Vector3(.39,.36,.45),"flat",BRONZE,Basis(Vector3.BACK,a))
		if i%3==0:
			beam(r*.48,r*3.04,.18,"flat",BRONZE)
			box(r*2.56,Vector3(.36,.36,.29),"emit",LIGHT,Basis(Vector3.BACK,a+PI/4))
	box(Vector3.ZERO,Vector3(1.26,1.26,.71),"flat",BRONZE,Basis(Vector3.BACK,PI/4))
	finish(wheel,vault._material)
	parent.add_child(leaf)
	leaf.position = ALTAR+Vector3.UP*1.65
	for s: int in [-1,1]:
		for i: int in 4:
			var p := Vector3.UP*(.24*i-.39)
			var tip := p+Vector3(s*(.55-i*.113),.4,.04)
			quad(p,p+Vector3(s*.07,.246,0),tip,p+Vector3(s*.23,.017,0),"emit",LIGHT)
			beam(p,tip,.027,"flat",GILT)
	beam(Vector3.DOWN*.64,Vector3.UP*.79,.058,"flat",GILT)
	finish(leaf,vault._material)

# Suspend the ore tubs above the combat lanes. Bundled timbers and the low
# scaffold frame the crossing without breaking a charge or blocking a stone.
func _rigging() -> void:
	for s: int in [-1,1]:
		var last := Vector3(s*7.,7.93,-15.)
		for j: int in 38:
			var z := -14.2+j*.79
			var knot := Vector3(s*(7.-.064*(z+15.)),7.93-2.03*cos(z*.104),z)
			beam(last,knot,.066,"flat",IRON)
			last = knot
			if j%4==0 and (s<0 or absf(z)>2.7):
				var p := Vector3(s*11.74,4.24,z)
				for k: int in 6:
					var v := p+Vector3(-s*rng.randf_range(.1,.45),.5,rng.randf_range(-.52,.52))
					var end := v+Vector3(0,-rng.randf_range(.6,3.98),0)
					beam(v,end,.032,"flat",GREEN)
					for i: int in 5:
						var at := end.lerp(v,i*.189)
						box(at,Vector3(.1,.39,.188),"flat",GREEN*rng.randf_range(.8,1.6),Basis(Vector3.RIGHT,.63 if i%2 else -.63))
			if j!=(11 if s==-1 else 23): continue
			var tub := knot-Vector3.UP*2.7
			for i: int in [-1,1]:
				var side := tub+Vector3(i*.78,0,0)
				for m: int in [-1,1]:
					var corner := side+Vector3(0,0,m*.83)
					beam(knot,corner+Vector3.UP*.89,.052,"flat",IRON)
					beam(corner,corner+Vector3.UP, .124,"flat",BRONZE)
					box(corner+Vector3.UP*.84,Vector3(.18,.15,.18),"flat",GILT)
				for k: int in 4:
					box(side+Vector3.UP*(.12+k*.24),Vector3(.11,.216,1.76),"timber")
					box(tub+Vector3(0,.12+k*.24,.83*i),Vector3(1.63,.213,.1),"timber")
			box(tub,Vector3(1.68,.17,1.82),"flat",IRON)
			for k: int in 18:
				var piece := tub+Vector3(rng.randf_range(-.61,.61),.74,rng.randf_range(-.67,.67))
				turn(piece,[-.6,.24,.31,.16,rng.randf_range(.42,.91),.02],"emit" if k%4==0 else "flat",LIGHT,5)
		for j: int in 4:
			var line := Vector3(s*11.92,1.43+j*.55,-13.)
			for k: int in 16:
				var next := line+Vector3(0,rng.randf_range(-.58,.63),1.75)
				if s<0 or absf(line.z+.875)>3.: beam(line,next,.048 if k%3 else .086,"emit" if k%6==0 else "flat",LIGHT)
				line = next

func _wall_rock(p: Vector3) -> void:
	var h := rng.randf_range(3.,7.)
	turn(p,[-4.,3.77,0.,3.41,h,2.64,h+1.4,3.06,13.,4.88],"rock",ROCK*rng.randf_range(.73,1.23),7)
	for i: int in 3:
		var v := p-p.normalized()*2.57+Vector3.UP*(h+i*.38)
		turn(v,[0,.36,.13,1.21,.29,.001],"rock",ROCK,7)

func _crane(vault: RefCounted) -> void:
	for s: int in [-1,1]:
		var p := Vector3(s*4.6,0,15.54)
		beam(p,p+Vector3.UP*10.,.79)
		beam(p,Vector3(s*.63,8.,15.52),.53)
		beam(p+Vector3.UP*8.6,Vector3(0,8.6,15.5),.67)
		for y: float in [1.,2.,6.,8.]:
			box(p+Vector3.UP*y,Vector3(.9,.22,.91),"flat",BRONZE)
		vault._light(BASE+p+Vector3(0,3.,-1.6),22.)
	var at := ALTAR-BASE
	turn(at,[0,1.32,.21,1.24,.39,.69,.78,.61,1.,.959,1.04,.01],"dressed",ROCK,12)
	turn(at,[.83,.77,.94,.96],"flat",GILT,12)
	wall(at+Vector3.UP*.53,Vector3(1.66,1.06,1.66))
	vault._light(ALTAR+Vector3(0,2.1,-.77),25.)

func tick(time: float) -> void:
	leaf.position.y = ALTAR.y+1.67+.12*sin(2.72*time)
	leaf.rotation.y = time*1.23
	wheel.rotation.z = .079*time
