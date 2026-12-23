## The hart sets its course once, then commits even if the party moves.
class_name LanternHart
extends LanternKeeper

const DATA = {"name":"The Cinder Hart","health":315,"hit":53,"wind":1.36,"speed":3.8,"reach":1.36,"rest":1.85,"tint":"ff793e"}
const HIDE: Color = Color("97402b")
const BONE: Color = Color("ffe6af")
const COAL: Color = Color("382733")
var legs: Array[Node3D] = []
var running: bool = false
var struck: bool = false
var stride: float = 0.
var lane: MeshInstance3D
var phase: int = 0
var paint: ShaderMaterial = ShaderMaterial.new()

func _model(material: Callable) -> void:
	frame = Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3.UP*1.48)
	turn(Vector3.ZERO,[-1.31,.09,-1.05,.48,-.64,.52,-.04,.4,.62,.56,.95,.49,1.1,.19],"flat",HIDE,10,1.14)
	place(Vector3.ZERO)
	beam(Vector3(0,1.74,-1.07),Vector3(0,1.31,-1.45),.23,"flat",BONE)
	for s: int in [-1,1]:
		for i: int in 6:
			var z: float = -.94+i*.197
			var x: float = s*(.48-i*.018)
			var p: Vector3 = Vector3(x,1.56+.085*sin(i*2.),z)
			box(p,Vector3(.055,.108,.094),"flat",BONE,Basis(Vector3.RIGHT,PI*.25))
		var shoulder: Vector3 = Vector3(s*.32,1.38,.69)
		turn(shoulder,[-.39,.14,.12,.27,.39,.18,.43,.01],"flat",HIDE,7,1.4)
		turn(Vector3(s*.31,1.32,-.8),[-.36,.135,.06,.27,.51,.17,.57,.01],"flat",HIDE,8,1.36)
	finish(root,material)
	for z: float in [-.74,.74]:
		for s: int in [-1,1]:
			var joint: Node3D = Node3D.new()
			joint.position = Vector3(s*.32,1.42,z)
			root.add_child(joint)
			legs.append(joint)
			var knee: Vector3 = Vector3(0,-.7,.095 if z>0 else -.24)
			var ankle: Vector3 = Vector3(0,-1.27,.04)
			beam(Vector3.ZERO,knee,.245,"flat",HIDE)
			beam(knee,ankle,.126,"flat",COAL)
			turn(ankle,[-.14,.136,-.036,.123,.14,.061],"flat",COAL,6,1.33)
			turn(ankle,[.068,.102,.127,.106],"emit",tint,6)
			finish(joint,material)
	weapon = Node3D.new()
	root.add_child(weapon)
	weapon.position = Vector3(0,1.59,.68)
	frame = Transform3D(Basis(Vector3.RIGHT,.42),Vector3.ZERO)
	turn(Vector3.ZERO,[-.2,.51,.23,.54,.88,.36,1.39,.24],"flat",HIDE,9)
	turn(Vector3.ZERO,[.48,.503,.58,.49],"flat",BONE,9)
	place(Vector3.ZERO)
	var brow: Vector3 = Vector3(0,1.32,.68)
	turn(brow,[-.34,.12,-.16,.33,.15,.354,.31,.16,.34,.01],"flat",BONE,8,1.28)
	beam(brow+Vector3.BACK*.14,brow+Vector3(0,-.31,.74),.325,"flat",BONE)
	box(brow+Vector3(0,-.29,.75),Vector3(.34,.21,.18),"flat",COAL)
	for s: int in [-1,1]:
		beam(brow+Vector3(.24*s,.12,0),brow+Vector3(.74*s,.32,-.21),.123,"flat",HIDE)
		box(brow+Vector3(.244*s,.046,.255),Vector3(.134,.105,.15),"emit",tint)
		var prev: Vector3 = brow+Vector3(.18*s,.21,0)
		for j: int in 5:
			var end: Vector3 = prev+Vector3(s*(.19+.13*sin(j)),.18+.035*j,-.18)
			beam(prev,end,.15-.017*j,"flat",BONE)
			var tine: Vector3 = end+Vector3(.16*s,.39+.26*sin(j),.25)
			beam(end,tine,.085,"flat",BONE)
			beam(tine,tine+Vector3(.06*s,.195,.02),.057,"emit",tint)
			prev = end
		for i: int in 5:
			beam(Vector3(.29*s,.7-i*.125,.54),Vector3(.24*s,.14-i*.16,.67),.097,"flat",COAL)
	turn(Vector3(0,.37,.756),[-.21,.01,0,.15,.21,.01],"emit",tint,6)
	finish(weapon,material)
	lane = MeshInstance3D.new()
	var strip: PlaneMesh = PlaneMesh.new()
	strip.size = Vector2.ONE
	lane.mesh = strip
	paint.shader = preload("res://src/market/rush.gdshader")
	lane.material_override = paint
	root.get_parent().add_child(lane)

func reset(defeated: bool) -> void:
	super(defeated)
	root.rotation = Vector3.ZERO
	for leg: Node3D in legs:
		leg.rotation.x = 0.
	weapon.rotation.x = 0.
	running = false
	lane.visible = false
	phase = 0

func hurt(amount: int) -> void:
	super(amount)
	if hp==0:
		lane.visible = false

func _warn(foot: Vector3, dir: Vector3) -> void:
	var start: Vector3 = root.position
	mark = (foot+dir*1.85).clamp(home-Vector3(12,0,13),home+Vector3(12,0,13))
	var span: Vector3 = mark-start
	if span.length()<.05:
		mark = start.move_toward(home,.5)
		span = mark-start
	root.rotation.y = atan2(span.x,span.z)
	winding = DATA.wind
	lane.position = (start+mark)*.5+Vector3.UP*.052
	lane.rotation.y = root.rotation.y
	lane.scale = Vector3(DATA.reach*2.,1.,span.length())
	paint.set_shader_parameter("span",span.length())
	lane.visible = true
	ring.position = mark+Vector3.UP*.06
	ring.scale = Vector3(DATA.reach,.08,DATA.reach)
	ring.visible = true
	struck = false
	phase += 1

func tick(dt: float, foot: Vector3, time: float) -> int:
	paint.set_shader_parameter(&"watch_time",time)
	flash = maxf(0.,flash-dt)
	root.rotation.z = flash*.73
	var delta: Vector3 = foot-root.position
	delta.y = 0.
	var before: Vector3 = root.position
	var hit: int = 0
	if running:
		root.position = before.move_toward(mark,dt*17.)
		var nearest: Vector3 = Geometry3D.get_closest_point_to_segment(foot,before,root.position)
		if not struck and nearest.distance_to(foot)<DATA.reach:
			struck = true
			hit = DATA.hit
		if root.position.is_equal_approx(mark):
			running = false
			lane.visible = false
			ring.visible = false
			wait = DATA.rest
	elif winding>0.:
		winding = maxf(0.,winding-dt)
		weapon.rotation.x = lerpf(.08,1.03,1.-winding/DATA.wind)
		running = winding<=0.
	else:
		wait = maxf(0.,wait-dt)
		weapon.rotation.x = lerpf(weapon.rotation.x,.065*sin(time*2.7),minf(1.,dt*5.))
		root.rotation.y = lerp_angle(root.rotation.y,atan2(delta.x,delta.z),minf(1.,dt*4.))
		if wait<=0.:
			if delta.length()>13.:
				root.position += delta.normalized()*DATA.speed*dt
			else:
				_warn(foot,delta.normalized())
	stride += root.position.distance_to(before)*2.1
	for i: int in 4:
		var step: float = (.52 if i in [0,3] else -.52)*sin(stride)
		legs[i].rotation.x = step if root.position!=before else lerpf(legs[i].rotation.x,0.,minf(1.,dt*10.))
	return hit
