## The Veilwing's wings open before she sends out a volley of scales. The
## danger is where the shadows land, even if the party moves during the flight.
class_name LanternVeilwing
extends LanternKeeper

const DATA := {"name":"The Veilwing","health":278,"hit":43,"wind":1.55,"rest":1.47,"reach":2.12,"speed":2.8,"tint":"ab8cff"}
const INK := Color("201b3f")
const LILAC := Color("999be5")
const GOLD := Color("f6ae57")
const MILK := Color("ffedc4")
const AQUA := Color("6cfafa")
var wings: Array[Node3D] = []
var shadows: Array[MeshInstance3D] = []
var scales: Array[Node3D] = []
var phase: int = 0
var beat: float = 0.
var together: bool = false
var wide: bool = false
var origin: Vector3

func _model(material: Callable) -> void:
	weapon = Node3D.new()
	root.add_child(weapon)
	weapon.position.y = 1.53
	# Thorax, downy collar and tapered abdomen, with an articulated pair
	# of forewings and smaller swallow-tailed hindwings on each side.
	frame = Transform3D(Basis(Vector3.RIGHT,1.08),Vector3.ZERO)
	turn(Vector3.ZERO,[-1.28,.008,-1.03,.22,-.58,.29,-.29,.21,0,.4,.32,.38,.54,.24],"flat",INK,10)
	for j: int in 4:
		var y: float = -1.+j*.18
		var r: float = .253+sin(j*PI/3.)*.063
		turn(Vector3.ZERO,[y,r,y+.045,r],"emit",LILAC,10)
	turn(Vector3.ZERO,[.19,.41,.38,.43,.62,.22],"flat",MILK,10)
	place(Vector3.ZERO)
	var brow := Vector3(0,.35,.55)
	turn(brow,[-.3,.04,-.18,.27,.11,.31,.26,.23,.34,.01],"flat",INK,8)
	for s: int in [-1,1]:
		var eye := brow+Vector3(.191*s,0,.18)
		turn(eye,[-.146,.01,-.062,.137,.09,.121,.156,.01],"emit",AQUA,8)
		turn(eye+Vector3.BACK*.104,[-.086,.01,0,.062,.105,.01],"flat",INK,6)
		var prev := brow+Vector3(.105*s,.21,0)
		for j: int in 7:
			var tip := prev+Vector3(.096*s,.18-.034*j,-.038)
			beam(prev,tip,.037,"flat",GOLD)
			beam(tip,tip+Vector3(-.06*s,.122,0),.014,"flat",MILK)
			prev = tip
		for j: int in 3:
			var p := Vector3(.21*s,.03,.35-j*.29)
			var k := p+Vector3(s*(.29+j*.064),-.23,.22)
			beam(p,k,.063,"flat",GOLD)
			beam(k,k+Vector3(-.199*s,-.41,.2),.04,"flat",INK)
	finish(weapon,material)
	for s: int in [-1,1]:
		for rear: bool in [false,true]:
			var hinge := Node3D.new()
			weapon.add_child(hinge)
			hinge.position = Vector3(s*.23,-.09 if rear else .11,-.22 if rear else .06)
			wings.append(hinge)
			_wing(s,rear)
			finish(hinge,material)
	# Three falling scales have separate shadows and share one release time.
	for i: int in 3:
		var shadow := MeshInstance3D.new()
		var disc := PlaneMesh.new()
		disc.size = Vector2.ONE*DATA.reach*2.
		shadow.mesh = disc
		var warning := ShaderMaterial.new()
		warning.shader = preload("res://src/market/pollen.gdshader")
		shadow.material_override = warning
		root.get_parent().add_child(shadow)
		shadows.append(shadow)
		var flake := Node3D.new()
		root.get_parent().add_child(flake)
		scales.append(flake)
		place(Vector3.ZERO)
		turn(Vector3.ZERO,[-.45,.001,0,.209,.45,.001],"emit",GOLD,6)
		for j: int in 5:
			var a: float = j*TAU/5.
			var tip := Vector3(sin(a)*.37,.64,cos(a)*.37)
			beam(Vector3.DOWN*.18,tip,.056,"emit",LILAC)
		finish(flake,material)

func _wing(s: int, rear: bool) -> void:
	var shape: Array[Vector2] = [Vector2(.16,.53),Vector2(.61,1.12),Vector2(1.38,1.65),
			Vector2(2.12,1.88),Vector2(2.32,1.57),Vector2(2.29,1.11),Vector2(2.05,.72),
			Vector2(1.63,.32),Vector2(.84,-.015),Vector2(.22,-.08)]
	if rear:
		shape = [Vector2(.55,.24),Vector2(1.56,.31),Vector2(1.93,-.28),Vector2(1.82,-.67),
			Vector2(1.44,-.89),Vector2(1.48,-1.74),Vector2(1.25,-1.59),Vector2(1.05,-.91),
			Vector2(.68,-.84),Vector2(.29,-.53)]
	var prev := Vector3.ZERO
	for i: int in shape.size():
		var v := Vector3(shape[i].x*s,shape[i].y,-shape[i].x*.19)
		if i>0:
			var dye := Color("317882") if rear else Color("66499f")
			quad(prev*.09,v*.09,v*.73,prev*.73,"flat",dye.lightened(.11*(i%3)))
			quad(prev*.73,v*.73,v*.9,prev*.9,"flat",INK)
			quad(prev*.9,v*.9,v,prev,"emit",Color("448e92") if rear else Color("767598"))
			beam(prev,v,.04,"flat",INK)
			beam(Vector3.ZERO,v*.91,.022,"flat",INK)
			var dust := (v+prev)*.41
			box(dust+Vector3.BACK*.03,Vector3(.092,.092,.052),"emit",Color("b8ad89"),Basis(Vector3.BACK,PI/4))
		prev = v
	var center := Vector3(s*(.94 if rear else 1.32),-.32 if rear else .84,-.07 if rear else -.16)
	for layer: int in 4:
		var radius: float = [.348,.272,.18,.09][layer]*(.73 if rear else 1.)
		var dye: Color = [INK,Color("be8542"),INK,AQUA][layer]
		frame = Transform3D(Basis(Vector3.RIGHT,PI/2),center+Vector3.BACK*layer*.027)
		turn(Vector3.ZERO,[0,radius,.022,.001],"emit" if layer in [1,3] else "flat",dye,10,1.18)
	place(Vector3.ZERO)

func reset(defeated: bool) -> void:
	super(defeated)
	root.rotation = Vector3(0,PI/2,0)
	phase = 0
	together = false
	wide = false
	_clear()
	_pose(0.)

func _clear() -> void:
	for shadow: MeshInstance3D in shadows: shadow.visible = false
	for flake: Node3D in scales: flake.visible = false
	winding = 0.

func hurt(amount: int) -> void:
	super(amount)
	if hp==0: _clear()

func spare() -> void:
	reset(false)
	together = true
	root.position = home+Vector3(-3.,.43,0)
	hp = 0

func _pose(dt: float) -> void:
	beat += dt*(4.4 if together else (12. if winding>0. else 7.3))
	weapon.position.y = 1.58+.135*sin(beat*.5)+.37*(winding/DATA.wind)
	weapon.rotation.x = .112*sin(beat*.5)
	for i: int in wings.size():
		var s: int = -1 if i<2 else 1
		var wave: float = sin(beat-(i%2)*.71)
		wings[i].rotation.y = s*(wave*.61+.11)
		wings[i].rotation.z = s*(wave*.17+.06)
		wings[i].rotation.x = .12*(i%2)

func _warn(foot: Vector3) -> void:
	phase += 1
	wide = phase%2==0
	origin = root.position+Vector3.UP*2.33
	winding = DATA.wind
	mark = Vector3(foot.x,home.y+.063,foot.z)
	for i: int in 3:
		var offset: Vector3 = (Vector3.BACK if wide else Vector3.RIGHT)*(i-1)*3.94
		var p := mark+offset
		shadows[i].position = p
		shadows[i].visible = absf(p.z-home.z)<7.8 and absf(p.x-home.x)<11.2
		scales[i].visible = shadows[i].visible
		scales[i].position = origin

func threatened(foot: Vector3) -> bool:
	for disk: MeshInstance3D in shadows:
		if disk.visible and Vector2(disk.position.x-foot.x,disk.position.z-foot.z).length()<=DATA.reach: return true
	return false

func tick(dt: float, foot: Vector3, _time: float) -> int:
	_pose(dt)
	if together: return 0
	flash = maxf(0.,flash-dt)
	root.rotation.z = flash*.84
	var delta: Vector3 = foot-root.position
	delta.y = 0.
	if winding>0.:
		winding = maxf(0.,winding-dt)
		var t: float = 1.-winding/DATA.wind
		for i: int in 3:
			var dest := shadows[i].position
			scales[i].position = origin.lerp(dest,t)+Vector3.UP*(10.*t*(1.-t))
			scales[i].rotate_y(dt*8.)
			shadows[i].material_override.set_shader_parameter("flight",t)
		if winding>0.: return 0
		var hit: bool = threatened(foot)
		_clear()
		wait = DATA.rest
		return DATA.hit if hit else 0
	wait = maxf(0.,wait-dt)
	root.rotation.y = lerp_angle(root.rotation.y,atan2(delta.x,delta.z),minf(1.,dt*5.))
	if delta.length()>3.1:
		var step: Vector3 = delta.normalized()*dt*DATA.speed
		root.position = (root.position+step).clamp(home-Vector3(8,0,5),home+Vector3(8,0,5))
	if wait<=0.: _warn(foot)
	return 0
