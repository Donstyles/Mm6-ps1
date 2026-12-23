## Rigid pieces share an animated spine. Positive Z is the direction of attack.
class_name LanternQuarryBody
extends LanternCraft

const LEAF := Color("78a439")
const MOSS := Color("536835")
const BONE := Color("ffe6ac")
const INK := Color("211326")
const LEATHER := Color("925134")
const FLAME := Color("ff832b")
const EYE := Color("eede40")
const VENOM := Color("bbfd38")
const SKY := Color("70dcff")
var spine := Node3D.new()
var head := Node3D.new()
var jaw := Node3D.new()
var legs: Array[Node3D] = []
var kind: String
var rhythm := 0.
var level: float

func _init(parent: Node3D, id: String, mat: Callable) -> void:
	super(parent)
	parent.add_child(spine)
	spine.add_child(head)
	head.add_child(jaw)
	kind = id
	match kind:
		"darter": _darter(mat)
		"slinger": _slinger(mat)
		"plodder": _plodder(mat)
	var radius: float = .44 if kind!="plodder" else .91
	turn(Vector3.ZERO,[.054,radius,.056,.001],"flat",Color("261c24"),12,1.4)
	finish(parent,mat)
	place(Vector3.ZERO)

func _eyes(p: Vector3, r: float, color: Color) -> void:
	for s: int in [-1,1]:
		var v := Vector3(s*p.x,p.y,p.z)
		turn(v,[-r,.005,-r*.63,r,r*.49,r,r,.005],"emit",color,8,.64)
		box(v+Vector3.BACK*r*.57,Vector3(.51,1.31,.2)*r,"flat",INK)
		beam(v+Vector3(-s*r*.77,r*.47,0),v+Vector3(s*r*1.52,r*1.33,-r*.55),r*.68,"flat",INK)

func _feet(mat: Callable, at: Vector3, length: float, scale: float, hue: Color) -> void:
	for s: int in [-1,1]:
		var leg := Node3D.new()
		spine.add_child(leg)
		legs.append(leg)
		leg.position = Vector3(s*at.x,at.y,at.z)
		var knee := Vector3(s*.105*scale,-length*.48,.18*scale)
		var toe := Vector3(s*.091*scale,-length+.068*scale,.04)
		beam(Vector3.ZERO,knee,.22*scale,"flat",hue)
		beam(knee,toe,.143*scale,"flat",hue)
		box(toe,Vector3(.23,.129,.34)*scale,"flat",INK)
		for j: int in [-1,0,1]:
			var claw := toe+Vector3(.071*j,.036,.145)*scale
			beam(claw,claw+Vector3(j*.023,-.067,.088)*scale,.049*scale,"flat",BONE)
		finish(leg,mat)

func _darter(mat: Callable) -> void:
	level = .37
	turn(Vector3.ZERO,[-.17,.071,-.1,.24,.048,.29,.21,.17,.24,.01],"flat",MOSS,8,1.96)
	for i: int in 6:
		var p := Vector3(0,.121,-.41+i*.14)
		turn(p,[-.07,.116,.15,.059,.22+sin(i*.67)*.091,.002],"flat",LEAF,5)
	var tip := Vector3(0,0,-.32)
	for i: int in 8:
		var end := tip+Vector3(-.084*sin(i*.77),.022*i-.052,-.121)
		beam(tip,end,.163-i*.016,"flat",LEAF if i%2 else MOSS)
		tip = end
	turn(tip,[-.07,.057,.006,.09,.19,.01],"emit",VENOM,5)
	finish(spine,mat)
	head.position = Vector3(0,.15,.38)
	turn(Vector3.ZERO,[-.06,.25,.123,.23,.23,.144,.24,.01],"flat",LEAF,7,1.22)
	box(Vector3(0,-.038,.246),Vector3(.39,.101,.39),"flat",MOSS)
	_eyes(Vector3(.151,.128,.179),.085,VENOM)
	for s: int in [-1,1]:
		# The paired fans open the silhouette around the fangs.
		for k: int in 5:
			var start := Vector3(s*.189,.043,-.043)
			var end := Vector3(s*(.55-.029*k*k*.47),-.19+k*.136,-.26)
			beam(start,end,.075,"flat",LEAF if k%2 else MOSS)
			beam(end,end+Vector3(s*.043,.033,-.027),.05,"emit",VENOM)
		var p := Vector3(s*.147,-.055,.387)
		turn(p,[-.258,.003,-.054,.05,0,.048],"emit",VENOM,6)
		beam(Vector3(s*.172,.093,-.061),Vector3(s*.38,.314,-.18),.061,"flat",EYE)
		for i: int in 4:
			turn(Vector3(s*.163,-.071,.069*i),[-.092,.002,0,.036],"flat",BONE,5)
	finish(head,mat)
	jaw.position.y = -.079
	box(Vector3(0,-.058,.173),Vector3(.35,.082,.48),"flat",LEATHER)
	box(Vector3(0,-.011,.189),Vector3(.136,.04,.48),"flat",Color("d03852"))
	finish(jaw,mat)
	for z: float in [-.25,.25]: _feet(mat,Vector3(.19,0,z),level,.61,MOSS)

func _slinger(mat: Callable) -> void:
	level = .72
	var cloak := Color("254963")
	turn(Vector3.ZERO,[-.21,.318,.106,.21,.43,.294,.544,.146],"cloth",cloak,9,.73)
	turn(Vector3.ZERO,[.012,.269,.123,.257],"flat",LEATHER,10,.79)
	for i: int in 4:
		var p := Vector3(-.26+.047*i,.05,.101+i*.033)
		turn(p,[-.08,.04,.01,.088,.089,.035],"rock",BONE,6)
	beam(Vector3(-.23,.443,.166),Vector3(.18,.06,.154),.071,"flat",LEATHER)
	box(Vector3(.041,.096,.219),Vector3(.132,.126,.063),"flat",BONE)
	box(Vector3(.041,.096,.259),Vector3(.083,.081,.013),"emit",SKY,Basis(Vector3.BACK,PI/4))
	for s: int in [-1,1]:
		var v := Vector3(s*.23,.368,.014)
		turn(v,[-.052,.172,.07,.155,.184,.023],"flat",LEATHER,7)
		turn(v,[-.056,.174,-.017,.166],"flat",BONE,7)
	var elbow := Vector3(.38,.183,.105)
	beam(Vector3(.186,.414,0),elbow,.139,"cloth",cloak)
	beam(elbow,Vector3(.27,.247,.39),.104,"flat",LEATHER)
	finish(spine,mat)
	head.position.y = .581
	turn(Vector3.ZERO,[-.181,.218,.14,.254,.26,.145,.34,.005],"cloth",cloak,9)
	box(Vector3(0,0,.18),Vector3(.33,.241,.15),"flat",INK)
	_eyes(Vector3(.077,.059,.266),.049,SKY)
	for i: int in 4:
		var dye := Color("327f9b") if i!=2 else SKY
		beam(Vector3(-.191,-.038-i*.042,.256),Vector3(.18,-.091-i*.042,.251),.051,"flat",dye)
	for s: int in [-1,1]:
		beam(Vector3(s*.19,.103,.096),Vector3(0,.245,.146),.054,"flat",LEATHER)
		box(Vector3(0,.204,.18),Vector3(.071,.071,.04),"flat",BONE,Basis(Vector3.BACK,PI/4))
	for s: int in [-1,1]:
		var p := Vector3(s*.128,.119,0)
		beam(p,p+Vector3(s*.28,.23,-.111),.065,"flat",LEATHER)
		beam(p+Vector3(s*.21,.19,-.06),p+Vector3(s*.196,.327,-.121),.033,"flat",BONE)
	finish(head,mat)
	jaw.position = Vector3(-.198,-.166,0)
	var fist := Vector3(-.237,.274,.142)
	beam(Vector3.ZERO,Vector3(-.24,.021,0),.147,"flat",LEATHER)
	beam(Vector3(-.24,.021,0),fist,.112,"cloth",cloak)
	beam(fist-Vector3.UP*.15,fist+Vector3.UP*.322,.054,"timber")
	for s: int in [-1,1]:
		beam(fist+Vector3.UP*.32,fist+Vector3(.144*s,.62,.03),.029,"flat",BONE)
		beam(fist+Vector3(.144*s,.62,.03),fist+Vector3.UP*.71,.033,"flat",BONE)
	turn(fist,[.54,.02,.66,.121,.77,.02],"emit",SKY,7)
	finish(jaw,mat)
	_feet(mat,Vector3(.14,0,0),level,.85,LEATHER)

func _plodder(mat: Callable) -> void:
	level = .94
	turn(Vector3.ZERO,[-.53,.17,-.27,.62,.34,.78,.57,.53,.73,.01],"rock",LEATHER,10,1.48)
	turn(Vector3.ZERO,[.14,.827,.38,.798,.71,.546,.82,.001],"rock",MOSS,12,1.43)
	for i: int in 36:
		var a := i*2.39
		var r := sqrt((i+.5)/36.)
		var p := Vector3(sin(a)*.67*r,.78-.28*r*r,cos(a)*r*.91)
		turn(p,[-.096,.18,.129,.15,.17+.145*sin(i),.01],"flat",MOSS.lerp(LEAF,.52+.39*cos(i)),5)
		if i%6==0:
			turn(p,[0,.027,.29,.033,.31,.16,.43,.098,.47,.02],"flat",FLAME,7)
	finish(spine,mat)
	head.position = Vector3(0,.12,.87)
	turn(Vector3.ZERO,[-.31,.141,-.15,.42,.25,.452,.44,.199,.45,.01],"rock",LEATHER,9)
	turn(Vector3(0,-.111,.362),[-.16,.11,-.086,.31,.141,.32,.18,.001],"flat",INK,8,.86)
	_eyes(Vector3(.226,.167,.356),.093,FLAME)
	for s: int in [-1,1]:
		for k: int in 6:
			var cheek := Vector3(s*(.31+k*.036),.034,.254-k*.087)
			var tip := cheek+Vector3(s*.179,-.23+.082*sin(k),-.11)
			beam(cheek,tip,.16,"flat",MOSS if k%2 else LEATHER)
		var p := Vector3(s*.285,.264,.141)
		for j: int in 6:
			var end := p+Vector3(s*(.19-j*.039),.022+j*.035,.066)
			beam(p,end,.209-j*.037,"flat",BONE if j!=1 else FLAME)
			p = end
		turn(Vector3(s*.13,-.069,.606),[-.064,.024,.021,.057,.071,.003],"emit",FLAME,6)
		turn(Vector3(s*.284,-.206,.519),[0,.076,.24,.018],"flat",BONE,7)
	finish(head,mat)
	for z: float in [-.58,.53]: _feet(mat,Vector3(.44,-.086,z),level-.086,1.64,LEATHER)

func pose(dt: float, moving: bool, load: float, release: float) -> void:
	rhythm += dt*(12. if moving else 3.)
	spine.position.y = level+sin(rhythm*2.)*(.055 if moving else .017)-load*.12
	spine.rotation.z = .029*sin(rhythm)
	for i: int in legs.size():
		var pair := 1. if i in [0,3] else -1.
		legs[i].rotation.x = pair*(.48 if moving else .026)*sin(rhythm)
	if kind=="slinger":
		jaw.rotation.x = .33+load*TAU*1.54+release*1.73
	elif kind=="darter":
		jaw.rotation.x = .13+.62*load
		head.rotation.x = -.3*load+.22*release
	else:
		head.rotation.x = load*.79-release*.48
