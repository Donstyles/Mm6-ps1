## A banded oak coffer. The hinge carries the lid and the hasp together.
class_name LanternCoffer
extends LanternCraft

var hinge: Node3D
var latch: Vector3
var opened: bool = false
var glint: Node3D
var source: String

func _init(parent: Node3D, at: Vector3, yaw: float, key: String, finish_for: Callable) -> void:
	super(parent)
	source = key
	var gold: Color = Color("e9ab4c")
	var dark: Color = Color("393344")
	var base: Node3D = Node3D.new()
	parent.add_child(base)
	base.position = at
	base.rotation.y = yaw
	for side: int in [-1,1]:
		for i: int in 4:
			box(Vector3(0,.085+.133*i,side*.33),Vector3(1.09,.129,.054),"timber")
			box(Vector3(side*.53,.085+.133*i,0),Vector3(.054,.129,.66),"timber")
		for x: float in [-.42,.42]:
			box(Vector3(x,.3,side*.365),Vector3(.102,.58,.044),"flat",dark)
			for y: float in [.09,.27,.46]:
				box(Vector3(x,y,side*.396),Vector3(.037,.037,.03),"flat",gold)
		for y: float in [.04,.54]:
			box(Vector3(0,y,side*.361),Vector3(1.16,.057,.05),"flat",gold)
			box(Vector3(side*.554,y,0),Vector3(.052,.057,.7),"flat",gold)
	box(Vector3(0,.08,0),Vector3(1.09,.2,.64),"timber")
	box(Vector3(0,.23,0),Vector3(1.03,.12,.58),"cloth",Color("88172c"))
	finish(base,finish_for)
	place(at,yaw)
	wall(Vector3.UP*.3,Vector3(1.12,.66,.72))
	place(Vector3.ZERO)
	hinge = Node3D.new()
	base.add_child(hinge)
	hinge.position = Vector3(0,.57,-.33)
	for i: int in 9:
		var theta: float = (i-4)*PI/11.
		var rot: Basis = Basis(Vector3.RIGHT,theta)
		var center: Vector3 = Vector3(0,-.076,.33)+rot*Vector3.UP*.37
		box(center,Vector3(1.12,.12,.117),"timber",Color.WHITE,rot)
		for x: float in [-.42,.42]:
			box(center+Vector3.RIGHT*x,Vector3(.106,.151,.117),"flat",dark,rot)
			box(center+Vector3.RIGHT*x+rot*Vector3.UP*.08,Vector3(.035,.02,.035),"flat",gold,rot)
		for x: float in [-.525,.525]:
			beam(Vector3(x,0,.33),center+Vector3.RIGHT*x,.117,"timber")
	box(Vector3(0,-.014,.73),Vector3(.18,.26,.055),"flat",gold)
	box(Vector3(0,-.039,.773),Vector3(.083,.083,.045),"emit",Color("ffcd64"),Basis(Vector3.BACK,PI/4))
	finish(hinge,finish_for)
	latch = at+Basis(Vector3.UP,yaw)*Vector3(0,.54,.39)

func show_claimed(taken: bool, instant: bool = false) -> void:
	opened = taken
	glint.visible = not taken
	if instant:
		hinge.rotation.x = -1.84 if opened else 0.

func tick(dt: float) -> void:
	hinge.rotation.x = move_toward(hinge.rotation.x,-1.84 if opened else 0.,dt*4.6)
