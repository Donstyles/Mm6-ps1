## A burial-ground warden. It drifts through grave markers, but never leaves the yard.
class_name LanternShade
extends LanternCraft

var auras: Array[ShaderMaterial] = []
var puppet: Node3D
var home: Vector3
var stagger: float = 0.
var respite: float = 0.
var winding: float = 0.
var awake: bool = false

func _init(parent: Node3D, at: Vector3, finish_for: Callable) -> void:
	puppet = Node3D.new()
	parent.add_child(puppet)
	super(puppet)
	home = at + Vector3(1.,-.27,2.)
	puppet.position = home
	var soot: Color = Color(.085,.096,.16)
	var eyes: Color = Color(.18,.93,1.)
	turn(Vector3.ZERO,[-.67,.42,-.22,.25,.32,.38,.55,.18,.75,.22,.94,.13,1.05,.001],"flat",soot,10,.78)
	turn(Vector3.ZERO,[.3,.46,.39,.45,.54,.22],"flat",Color(.17,.28,.35),10,.83)
	box(Vector3(0,.68,.144),Vector3(.228,.251,.09),"flat",Color.BLACK)
	for side: int in [-1,1]:
		var arm: Vector3 = Vector3(side*.39,.34,0)
		var hand: Vector3 = Vector3(side*.51,.08,.54)
		beam(arm,hand,.17,"flat",soot)
		beam(hand,hand+Vector3.UP*.17,.08,"emit",eyes)
		box(Vector3(side*.055,.72,.197),Vector3(.047,.022,.03),"emit",eyes)
		beam(Vector3(side*.08,.84,0),Vector3(side*.24,1.3,-.13),.048,"flat",Color(.42,.46,.48))
		var sleeve: Vector3 = arm.lerp(hand,.76)
		beam(sleeve,hand,.187,"flat",Color(.17,.28,.35))
		for j: int in 4:
			var start: Vector3 = hand+Vector3(side*(j-1.5)*.032,.137,.03)
			var knuckle: Vector3 = start+Vector3(side*(j-1.5)*.016,.088,.046)
			beam(start,knuckle,.024,"emit",eyes*.68)
			beam(knuckle,knuckle+Vector3(0,-.021,.067),.018,"emit",eyes)
		for j: int in 3:
			var a: Vector3 = Vector3(side*(.15+.03*j),.94+j*.081,-.04)
			beam(a,a+Vector3(side*.14,.12,.038),.024,"flat",Color(.65,.78,.85))
		beam(Vector3(side*.23,.47,.19),Vector3(0,.27,.325),.023,"emit",eyes*.55)
		beam(Vector3(side*.18,.49,.19),Vector3(0,.33,.32),.012,"emit",eyes*.55)
	box(Vector3(0,.243,.32),Vector3(.072,.072,.036),"emit",eyes,Basis(Vector3.BACK,PI/4.))
	for i: int in 10:
		var v: Vector3 = Vector3(cos(i*TAU/10.),0,sin(i*TAU/10.))
		beam(v*.28,v*.43-Vector3.UP*rng.randf_range(.68,1.17),.106,"flat",soot)
		var tip: Vector3 = v*.44-Vector3.UP*rng.randf_range(.66,1.05)
		beam(v*.28,tip,.014,"emit",eyes*.35)
	finish(puppet,finish_for)
	for spot: Vector3 in [Vector3(0,.69,.24),Vector3(.51,.17,.59),Vector3(-.51,.17,.59)]:
		var glow: MeshInstance3D = MeshInstance3D.new()
		var plane: QuadMesh = QuadMesh.new()
		plane.size = Vector2.ONE*.85
		var aura: ShaderMaterial = ShaderMaterial.new()
		aura.shader = preload("res://src/market/fire.gdshader")
		aura.set_shader_parameter("halo",true)
		aura.set_shader_parameter("hue",Vector3(.07,.62,1.))
		auras.append(aura)
		plane.material = aura
		glow.mesh = plane
		puppet.add_child(glow)
		glow.position = spot

func reset() -> void:
	puppet.position = home
	puppet.rotation = Vector3.ZERO
	stagger = 0.
	respite = 0.
	winding = 0.
	awake = false

func repel(eye: Vector3) -> bool:
	if not awake or not puppet.visible or puppet.position.distance_to(eye)>6.5:
		return false
	var away: Vector3 = puppet.position-eye
	away.y = 0.
	puppet.position += away.normalized()*2.9
	stagger = 3.8
	winding = 0.
	return true

func tick(delta: float, eye: Vector3, banished: bool, time: float, peaceful: bool) -> bool:
	for glow: ShaderMaterial in auras: glow.set_shader_parameter(&"watch_time",time)
	puppet.visible = not banished
	awake = not peaceful and not banished and eye.distance_to(home)<10.
	if banished:
		return false
	respite = maxf(0.,respite-delta)
	stagger = maxf(0.,stagger-delta)
	var target: Vector3 = eye if awake else home+Vector3(sin(time)*1.8,0,cos(time*.72))
	var offset: Vector3 = target-puppet.position
	offset.y = 0.
	puppet.rotation.y = atan2(offset.x,offset.z)
	puppet.position.y = lerpf(puppet.position.y,target.y-.37+.12*sin(time*3.),minf(1.,delta*5.))
	puppet.rotation.z = .28*sin(time*11.) if stagger>0 else 0.
	if stagger>0.:
		return false
	if not awake or offset.length()>1.32 or respite>0:
		winding = 0.
		if offset.length()>.98:
			puppet.position += offset.normalized()*minf(offset.length(),delta*(2.5 if awake else .85))
		return false
	winding += delta
	if winding < .68:
		return false
	winding = 0.
	respite = 1.6
	return true
