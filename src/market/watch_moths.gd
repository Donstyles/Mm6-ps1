## Pale wings gather above a cold bowl. The first spark scatters the whole flight.
class_name LanternWatchMoths
extends LanternCraft

const COUNT := 5
const AZURE := Color("58cef5")
const MILK := Color("d7ffec")
const INK := Color("226695")
const RELEASE := 1.65
var group := Node3D.new()
var glow: Node3D
var bodies: Array[Node3D] = []
var wings: Array[Node3D] = []
var offset: float
var released := -1.

func _init(ward: RefCounted, point: Vector3, index: int) -> void:
	super(group)
	ward.scene.add_child(group)
	group.position = point
	offset = index*2.35
	glow = ward._effect(point+Vector3.UP*.71,1.3,false)
	glow.get_child(0).mesh.material.set_shader_parameter("hue",Vector3(.05,.73,1.))
	var moth := Node3D.new()
	group.add_child(moth)
	beam(Vector3(0,0,-.061),Vector3(0,0,.048),.018,"emit",MILK)
	for side: int in [-1,1]:
		beam(Vector3(0,0,-.05),Vector3(side*.037,.026,-.086),.006,"emit",MILK)
	finish(moth,ward._material)
	for side: int in [-1,1]:
		var wing := Node3D.new()
		moth.add_child(wing)
		var a := Vector3(0,0,-.044)
		var b := Vector3(.162*side,0,-.113)
		var c := Vector3(.129*side,0,-.018)
		var d := Vector3(.008*side,0,.019)
		var tail := Vector3(.106*side,0,.146)
		quad(a,b,c,d,"emit",AZURE)
		quad(d,c,tail,Vector3(.023*side,0,.048),"emit",MILK)
		beam(a,b,.009,"emit",MILK)
		beam(c,tail,.009,"emit",AZURE)
		var mark := Vector3(.106*side,0,-.044)
		box(mark,Vector3(.032,.009,.031),"emit",INK)
		box(mark,Vector3(.015,.011,.015),"emit",MILK)
		finish(wing,ward._material)
	for i: int in COUNT:
		var insect: Node3D = moth if i==0 else moth.duplicate()
		if i>0: group.add_child(insect)
		bodies.append(insect)
		wings.append(insect.get_child(1))
		wings.append(insect.get_child(2))
	sync(false)
	fly(0.,point)

func sync(lit: bool) -> void:
	glow.visible = not lit
	if not lit: released = -1.
	group.visible = not lit or released>=0.

func scatter(now: float) -> void:
	released = now

func fly(now: float, eye: Vector3) -> void:
	if not group.visible: return
	var t := now-released if released>=0. else 0.
	if t>=RELEASE:
		released = -1.
		group.hide()
		return
	if group.position.distance_squared_to(eye)>3600.: return
	for i: int in COUNT:
		var insect := bodies[i]
		var phase := i*TAU/COUNT+offset
		var clock := now*(1.15+.09*i)+phase
		var a := clock+.21*sin(2.4*clock)
		var radius := .39+.12*sin(phase+now*2.6)+t*(.68+.21*i)
		var y := .76+.19*sin(phase+clock*2.)+.23*cos(clock*.73)+t*(1.4+.22*i)
		insect.position = Vector3(sin(a)*radius,y,cos(a)*radius)
		insect.rotation = Vector3(.38+.36*cos(clock*2.),a-PI*.5,.34*sin(clock*1.6))
		insect.scale = Vector3.ONE*(.67+.13*i)*(1.-smoothstep(.65,RELEASE,t))
		var flap := .41+.86*sin(now*(26.+i)+phase)
		wings[i*2].rotation.z = -flap
		wings[i*2+1].rotation.z = flap
