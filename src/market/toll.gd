## Merren rides a wheeled brass toll chest. A second toll follows at half health.
class_name LanternToll
extends LanternKeeper

const BRONZE := Color("a75f36")
const BRASS := Color("e6ad57")
const IRON := Color("38303b")
const ENAMEL := Color("772321")
const COAL := Color("ff9c36")
var wheels: Array[Node3D] = []
var arm := Node3D.new()
var phase: int = 0
var aftershock: bool = false

func _model(material: Callable) -> void:
	# Two iron wheels carry the domed safe. Their spokes advance with distance.
	for s: int in [-1,1]:
		var wheel := Node3D.new()
		wheels.append(wheel)
		root.add_child(wheel)
		wheel.position = Vector3(s*.547,.468,0)
		frame = Transform3D(Basis(Vector3.BACK,PI/2),Vector3.ZERO)
		turn(Vector3.ZERO,[-.175,.32,-.175,.436,-.139,.472,.139,.472,.175,.436,.175,.32,.175,.01],"flat",IRON,16)
		turn(Vector3.ZERO,[-.22,.001,-.22,.122,.22,.122,.22,.001],"flat",BRASS,8)
		for j: int in 12:
			var dir := Vector3(sin(j*TAU/12.),0,cos(j*TAU/12.))
			var hub := Vector3.UP*(-s*.184)
			beam(hub,hub+dir*.413,.046,"flat",BRONZE)
			beam(dir*.468-Vector3.UP*.135,dir*.468+Vector3.UP*.135,.031,"flat",BRASS)
		finish(wheel,material)
	place(Vector3.ZERO)
	turn(Vector3.ZERO,[.3,.416,.6,.54,.91,.59,1.22,.728,1.61,.812,1.96,.731,2.1,.42],"flat",BRONZE,16,.91)
	for level: float in [.75,.88,1.75,1.91]:
		var width: float = .613 if level<1. else .798
		turn(Vector3.ZERO,[level,width,level+.066,width],"flat",BRASS,16,.95)
	for i: int in 16:
		var theta := TAU*i/16.
		var axis := Vector3(sin(theta),0,cos(theta)*.945)
		box(axis*.792+Vector3.UP*1.795,Vector3(.067,.064,.071),"flat",IRON,Basis(Vector3.UP,theta))
	# Shielded coin slot, ratcheted lock and brass index marks.
	frame = Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(0,1.381,.694))
	turn(Vector3.ZERO,[-.1,.499,.02,.499,.081,.43,.098,.41,.098,.004],"flat",BRASS,12)
	turn(Vector3.ZERO,[.097,.368,.123,.368,.123,.001],"flat",ENAMEL,12)
	for i: int in 12:
		var axis := Vector3(sin(i*TAU/12.),0,cos(i*TAU/12.))
		beam(axis*.279+Vector3.UP*.132,axis*.368+Vector3.UP*.132,.028,"flat",BRASS)
	box(Vector3.UP*.14,Vector3(.345,.061,.345),"flat",IRON,Basis(Vector3.UP,PI/4))
	box(Vector3.UP*.188,Vector3(.215,.045,.215),"emit",tint,Basis(Vector3.UP,PI/4))
	place(Vector3.ZERO)
	# Barbute helmet. A band of vents lights up from the furnace inside.
	turn(Vector3.UP*2.,[-.18,.342,.12,.43,.47,.402,.7,.268,.77,.002],"flat",IRON,12,.96)
	turn(Vector3.UP*2.,[.31,.419,.415,.418],"emit",COAL,12)
	turn(Vector3.UP*2.,[.414,.455,.493,.438,.68,.279],"flat",BRONZE,12)
	turn(Vector3.UP*2.,[.466,.47,.514,.45],"flat",BRASS,12)
	for i: int in range(-4,5):
		var angle := i*.22
		var forward := Vector3(sin(angle),0,cos(angle))
		beam(forward*.392+Vector3.UP*2.087,forward*.426+Vector3.UP*2.328,.041,"flat",BRASS)
		if i%2==0:
			beam(forward*.398+Vector3.UP*2.133,forward*.438+Vector3.UP*2.248,.021,"emit",COAL)
	beam(Vector3(0,2.182,.452),Vector3(0,2.56,.459),.072,"flat",BRASS)
	for s: int in [-1,1]:
		var cheek := Vector3(.35*s,2.29,.17)
		beam(cheek,cheek+Vector3(.175*s,.445,-.097),.135,"flat",BRASS)
		beam(cheek+Vector3(.175*s,.445,-.097),cheek+Vector3(.16*s,.731,-.11),.067,"flat",BRONZE)
		var stack := Vector3(s*.56,1.6,-.479)
		turn(stack,[0,.15,.65,.131,.67,.176,.78,.176,.79,.147,1.07,.15,1.13,.185,1.22,.185],"flat",IRON,8)
		turn(stack,[.84,.151,.97,.151,1.218,.18,1.246,.18,1.246,.001],"emit",tint,8)
		var shoulder := Vector3(s*.785,1.834,0)
		turn(shoulder,[-.272,.438,-.12,.484,.057,.414,.213,.282,.299,.001],"flat",ENAMEL,10)
		turn(shoulder,[-.239,.469,-.185,.481],"flat",BRASS,10)
		for i: int in 5:
			var tip := Vector3(cos(i*.76)*.439,.002,sin(i*.76)*.439)
			box(shoulder+tip,Vector3(.08,.08,.08),"flat",BRASS)
	var fist := Vector3(-1.,1.16,.52)
	beam(Vector3(-.84,1.72,0),Vector3(-1.,1.095,0),.339,"flat",IRON)
	beam(Vector3(-1.,1.095,0),fist,.353,"flat",BRONZE)
	for i: int in 4:
		var finger := fist+Vector3(.076*(i-1.5),-.14,0)
		beam(finger,finger+Vector3(0,.27,.11),.067,"flat",BRASS)
	finish(root,material)
	root.add_child(arm)
	arm.position = Vector3(.906,1.694,.01)
	beam(Vector3.ZERO,Vector3(.162,-.477,.1),.29,"flat",IRON)
	beam(Vector3(.162,-.477,.1),Vector3(.174,-.381,.647),.305,"flat",BRONZE)
	finish(arm,material)
	weapon = Node3D.new()
	arm.add_child(weapon)
	weapon.position = Vector3(.174,-.381,.647)
	beam(Vector3.DOWN*.683,Vector3.UP*1.48,.119,"flat",BRASS)
	turn(Vector3.ZERO,[-.19,.137,.139,.137,.18,.012],"flat",IRON,8)
	for i: int in 4:
		turn(Vector3.ZERO,[-.152+.075*i,.14,-.095+.075*i,.14],"flat",BRASS,8)
	var head := Vector3.UP*1.276
	box(head,Vector3(.588,.586,.99),"flat",IRON)
	for s: int in [-1,1]:
		box(head+Vector3.BACK*s*.453,Vector3(.665,.653,.181),"flat",BRONZE)
		box(head+Vector3.BACK*s*.555,Vector3(.53,.526,.049),"emit",tint)
		box(head+Vector3.BACK*s*.594,Vector3(.32,.32,.058),"flat",IRON,Basis(Vector3.BACK,PI/4))
		box(head+Vector3.BACK*s*.621,Vector3(.157,.157,.038),"flat",BRASS,Basis(Vector3.BACK,PI/4))
		box(head+Vector3.BACK*s*.279,Vector3(.619,.623,.063),"flat",BRASS)
	finish(weapon,material)

func reset(defeated: bool) -> void:
	super(defeated)
	root.rotation = Vector3(0,PI*.5,0)
	phase = 0
	aftershock = false
	_swing(0.)

func _swing(lift: float) -> void:
	arm.rotation.x = -.99*lift
	weapon.rotation.x = .18*lift
	weapon.rotation.z = -.183-.23*lift

func _warn(echo: bool) -> void:
	phase += 1
	aftershock = echo
	winding = stats.echo_wind if echo else stats.wind
	var radius: float = stats.echo_radius if echo else stats.reach
	mark = root.position
	ring.position = mark+Vector3.UP*.075
	ring.scale = Vector3(radius,.08,radius)
	ring.visible = true

func threatened(foot: Vector3) -> bool:
	return Vector2(foot.x-mark.x,foot.z-mark.z).length()<(stats.echo_radius if aftershock else stats.reach)

func tick(dt: float, foot: Vector3, _time: float) -> int:
	if hp<=0: return 0
	flash = maxf(0.,flash-dt)
	root.rotation.z = flash*.47
	if winding>0.:
		winding = maxf(0.,winding-dt)
		if not aftershock:
			_swing(1.-smoothstep(0.,stats.wind,winding))
			if winding<.19:
				var fall: float = 1.-winding/.19
				arm.rotation.x = lerpf(-.99,.89,fall)
				weapon.rotation.x = lerpf(.18,1.19,fall)
		if winding>0.: return 0
		var hit: int = int(stats.echo_hit if aftershock else stats.hit) if threatened(foot) else 0
		if not aftershock and hp*2<=stats.health:
			_warn(true)
		else:
			ring.visible = false
			wait = stats.rest
		return hit
	arm.rotation.x = lerpf(arm.rotation.x,0.,minf(1.,dt*5.))
	weapon.rotation.x = lerpf(weapon.rotation.x,0.,minf(1.,dt*5.))
	weapon.rotation.z = lerpf(weapon.rotation.z,-.183,minf(1.,dt*5.))
	wait = maxf(0.,wait-dt)
	var delta := foot-root.position
	delta.y = 0.
	root.rotation.y = atan2(delta.x,delta.z)
	if delta.length()>stats.reach*.67:
		var step: float = stats.speed*dt
		root.position += delta.normalized()*step
		for wheel: Node3D in wheels: wheel.rotation.x += step/.468
	elif wait<=0.:
		_warn(false)
	return 0
