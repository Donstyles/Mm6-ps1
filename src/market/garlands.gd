## Sable's cloth crosses the square after the last bell. A second handbell
## hangs from each cord when the watch ended with Iven's ring.
class_name LanternGarlands
extends LanternCraft

const BRASS := Color("ef9a37")
const LINEN := Color("ffe6a3")
const BLUE := Color("5adddf")
const DYES := [Color("c12c30"),Color("dc7627"),Color("216991"),Color("14847a")]
var cords := Node3D.new()
var echoes := Node3D.new()
var flags: Array[Node3D] = []

func _init(parent: Node3D, ward: RefCounted) -> void:
	super(parent)
	parent.add_child(cords)
	cords.add_child(echoes)
	cords.transform = Transform3D(Basis(Vector3.UP,ward.ANGLE),ward.PIVOT)
	cords.visible = false
	for j: int in 3:
		var z := 4.5-4.45*j
		for s: int in [-1,1]:
			var foot := Vector3(s*5.2,0,z)
			turn(foot,[-1.,.092,4.96,.073,5.25,.04],"timber",Color.WHITE,7)
			turn(foot,[4.7,.143,4.84,.147,4.98,.081],"flat",BRASS,8)
			turn(foot,[5.,.04,5.14,.137,5.41,.006],"emit",LINEN,8)
			if j>0:
				beam(foot+Vector3.UP*4.74,foot+Vector3(0,4.74,4.45),.039,"flat",BRASS)
		for i: int in 16:
			var a := _knot(i,z)
			var b := _knot(i+1,z)
			beam(a,b,.055,"flat",LINEN)
			if i in [3,7,11,15]:
				var top := a.lerp(b,.5)
				var p := top-Vector3.UP*.44
				beam(top,p,.025,"flat",BRASS)
				_chime(p,LINEN)
	finish(cords,ward._material)
	for j: int in 3:
		var z := 4.5-j*4.45
		for i: int in [3,7,11,15]:
			var top := _knot(i,z).lerp(_knot(i+1,z),.5)
			var p := top+Vector3(.158,-.74,0)
			beam(top,p,.02,"flat",LINEN)
			_chime(p,BLUE)
	finish(echoes,ward._material)
	# Hinge each pennant along its own short segment of the sagging cord.
	for j: int in 3:
		for i: int in 16:
			if i%4==3: continue
			var flag := Node3D.new()
			cords.add_child(flag)
			flags.append(flag)
			var a := _knot(i,4.5-j*4.45)
			var b := _knot(i+1,4.5-j*4.45)
			flag.position = (a+b)*.5
			flag.rotation.z = atan2(b.y-a.y,b.x-a.x)
			var p := Vector3.ZERO
			a = Vector3.LEFT*a.distance_to(b)*.5
			b = -a
			var tip := p+Vector3(.02,-.88,.085)
			var left := a.lerp(b,.06)
			var right := a.lerp(b,.94)
			var middle := p+Vector3(0,-.46,.026)
			quad(left,right,right+Vector3.DOWN*.43+Vector3.BACK*.034,left+Vector3.DOWN*.43+Vector3.BACK*.034,"cloth",DYES[(i+j)%4])
			quad(left+Vector3.DOWN*.43+Vector3.BACK*.034,right+Vector3.DOWN*.43+Vector3.BACK*.034,tip+Vector3.RIGHT*.013,tip,"cloth",DYES[(i+j)%4])
			beam(left+Vector3.DOWN*.43+Vector3.BACK*.034,tip,.027,"flat",LINEN)
			beam(right+Vector3.DOWN*.43+Vector3.BACK*.034,tip,.027,"flat",LINEN)
			box(middle+Vector3.UP*.17,Vector3(.158,.158,.057),"flat",LINEN,Basis(Vector3.BACK,PI/4))
			finish(flag,ward._material)

func _knot(i: int, z: float) -> Vector3:
	var t := i/16.
	return Vector3(10.4*t-5.2,4.8-1.11*sin(t*PI),z)

func _chime(p: Vector3, color: Color) -> void:
	turn(p,[-.3,.141,-.24,.102,-.08,.089,0,.03],"flat",BRASS,8)
	turn(p,[-.32,.154,-.28,.154],"emit",color,8)
	turn(p,[-.43,.01,-.39,.047,-.3,.035],"flat",LINEN,6)

func sync(rite: RefCounted) -> void:
	cords.visible = rite.completed
	echoes.visible = rite.reconciled()

func tick(time: float) -> void:
	if not cords.visible: return
	for i: int in flags.size():
		flags[i].rotation.x = .18*sin(time*1.94+i*.42)+.07*sin(time*4.+i*.71)
