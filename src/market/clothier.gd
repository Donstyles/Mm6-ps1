## Sable's body and head are separate rigid meshes. The head looks up from
## the workbench, then follows a visitor through a limited, human turn.
class_name LanternClothier
extends LanternCraft

const SKIN: Color = Color(.72,.413,.255)
const SHADE: Color = Color(.44,.185,.092)
const LIPS: Color = Color(.42,.082,.054)
const HAIR: Color = Color(.105,.047,.027)
const WINE: Color = Color(.39,.038,.045)
const OCHRE: Color = Color(.82,.48,.13)
const WOOL: Color = Color(.81,.645,.433)

var torso: Node3D
var head: Node3D
var origin: Vector3
var pointing: Basis

func _init(parent: Node3D, at: Transform3D, finish_for: Callable) -> void:
	torso = Node3D.new()
	parent.add_child(torso)
	torso.transform = at
	super(torso)
	origin = at.origin
	pointing = at.basis
	turn(Vector3.ZERO,[0,.36,.91,.232,1.14,.28,1.3,.305,1.385,.24,1.44,.085],"flat",WINE,14,.74)
	turn(Vector3.ZERO,[1.34,.097,1.535,.072],"flat",SHADE,12)
	turn(Vector3.ZERO,[1.01,.248,1.09,.254],"flat",HAIR,16,.764)
	turn(Vector3.ZERO,[1.366,.197,1.425,.149,1.46,.089],"flat",WOOL,16,.78)
	for s: int in [-1,1]:
		var shoulder: Vector3 = Vector3(s*.236,1.307,.01)
		var elbow: Vector3 = Vector3(s*.294,1.101,.206)
		var wrist: Vector3 = Vector3(s*.187,1.246,.528)
		beam(shoulder,elbow,.145,"flat",WINE)
		turn(shoulder,[-.091,.084,.013,.105,.072,.054,.084,.01],"flat",WINE)
		beam(elbow,wrist,.117,"flat",WINE)
		beam(elbow.lerp(wrist,.69),elbow.lerp(wrist,.79),.13,"flat",OCHRE)
		beam(elbow.lerp(wrist,.8),wrist,.121,"flat",WOOL)
		box(wrist+Vector3(-s*.024,0,.043),Vector3(.09,.065,.09),"flat",SKIN)
		for j: int in 4:
			var base: Vector3 = wrist+Vector3(s*(.012-j*.021),0,.072)
			beam(base,base+Vector3(-s*.019,-.034,.063-.007*absf(j-1.)),.018,"flat",SKIN)
		# Fur mantle, pin and two fine chains.
		beam(Vector3(s*.195,1.387,.105),Vector3(0,1.263,.243),.058,"flat",WOOL)
		beam(Vector3(s*.2,1.365,.143),Vector3(0,1.237,.246),.009,"flat",OCHRE)
		beam(Vector3(s*.232,1.338,.171),Vector3(0,1.19,.25),.008,"flat",OCHRE)
		for i: int in 14:
			var f: float = i/13.
			var p: Vector3 = Vector3(s*.277*f,1.334+sin(f*3.1)*.059,.222-.138*f)
			beam(p,p+Vector3(.01,-.064-rng.randf()*.035,.017),.033,"flat",WOOL*rng.randf_range(.56,1.))
	box(Vector3(0,1.254,.258),Vector3(.067,.067,.021),"flat",OCHRE,Basis(Vector3.BACK,PI/4))
	box(Vector3(0,1.254,.274),Vector3(.04,.04,.021),"flat",Color(.08,.31,.29),Basis(Vector3.BACK,PI/4))
	finish(torso,finish_for)
	head = Node3D.new()
	torso.add_child(head)
	head.position.y = 1.458
	_face()
	finish(head,finish_for)

func _face() -> void:
	# Jaw, cheekbone, brow and temples. The mouth projects slightly beyond the chin.
	turn(Vector3(0,0,.029),[.014,.038,.05,.077,.102,.107,.166,.126,.22,.123,.281,.107,.32,.052,.33,.001],"flat",SKIN,16,1.045)
	turn(Vector3(0,.111,.145),[-.011,.012,.003,.022,.028,.015,.072,.003],"flat",SKIN,7,1.52)
	beam(Vector3(-.031,.076,.126),Vector3(0,.079,.131),.009,"flat",LIPS)
	beam(Vector3(0,.079,.131),Vector3(.031,.076,.126),.009,"flat",LIPS)
	box(Vector3(0,.069,.129),Vector3(.038,.008,.01),"flat",LIPS*1.35)
	for s: int in [-1,1]:
		var tilt: Basis = Basis(Vector3.UP,s*.31)
		var e: Vector3 = Vector3(s*.051,.166,.146)
		box(e,Vector3(.052,.026,.008),"flat",SHADE,tilt)
		box(e+Vector3(0,0,.005),Vector3(.043,.013,.008),"flat",WOOL,tilt)
		box(e+Vector3(0,0,.01),Vector3(.015,.016,.009),"flat",HAIR,tilt)
		box(e+Vector3(.003,.003,.015),Vector3(.004,.004,.002),"flat",Color.WHITE)
		beam(e+Vector3(-s*.021,.009,.014),e+Vector3(s*.026,.009,-.002),.006,"flat",HAIR)
		beam(e+Vector3(-s*.026,.024,.011),e+Vector3(s*.012,.034,-.002),.012,"flat",HAIR)
		beam(e+Vector3(s*.012,.034,-.002),e+Vector3(s*.036,.026,-.012),.008,"flat",HAIR)
		for i: int in 3:
			var p: Vector3 = Vector3(s*(.107+.014*i),.231,.089-.053*i)
			beam(p,p+Vector3(s*.023,-.239,.012),.048,"flat",HAIR*(1.+.27*i))
		for i: int in 9:
			var p: Vector3 = Vector3(s*(.135+.01*cos(i*2.7)),.077-.032*i,.096+i*.013)
			turn(p,[-.023,.022,0,.036,.023,.022],"flat",HAIR*(1.+.2*(i%2)),7)
		turn(Vector3(s*.132,-.203,.201),[-.04,.014,.02,.034,.05,.022],"flat",OCHRE,8)
		turn(Vector3(s*.128,.091,.146),[-.05,.001,-.017,.017,.007,.004,.035,.003],"flat",OCHRE,7)
	# Folded hood with a braided headband.
	turn(Vector3(0,0,-.025),[.207,.178,.277,.187,.342,.143,.378,.087,.399,.002],"flat",WINE,14,1.22)
	turn(Vector3(0,0,-.014),[.215,.185,.243,.189],"flat",OCHRE,16,1.16)
	for i: int in 13:
		var theta: float = (i-6)*.193
		box(Vector3(sin(theta)*.19,.23,cos(theta)*.221-.014),Vector3(.017,.017,.012),"flat",WINE,Basis(Vector3.UP,theta)*Basis(Vector3.BACK,.78))
	turn(Vector3(0,.309,.187),[-.058,.012,-.02,.024,.025,.014,.047,.002],"flat",OCHRE,8,.35)

func follow(eye: Vector3, time: float) -> void:
	var local: Vector3 = pointing.inverse()*(eye-origin)
	var near: bool = local.z>0 and local.length()<5.5
	head.rotation.y = clampf(atan2(local.x,local.z),-.72,.72) if near else .12*sin(time*.78)
	head.rotation.x = .024*sin(time*1.7)+(.04 if near else .31)
	torso.position.y = origin.y+.009*sin(time*2.1)
