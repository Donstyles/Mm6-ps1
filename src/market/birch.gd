## Amber Glen. The south approach meets Hill Town at the mill's lower road.
class_name LanternBirch
extends LanternCraft

const GOLD: Color = LanternWard.GOLD
const BARK: Color = Color("efe6ce")
const EMBER: Color = Color("ffb657")
const LAYOUT = preload("res://src/market/birch.tscn")
var plan: Node3D
var ward: LanternWard
var shrine: Vector3
var focus: Vector3
var rowan: LanternRowan
var bower: LanternBower
var teacher: Vector3:
	get: return rowan.actor.position+Vector3.UP*1.52
var flowers: Array[Node3D] = []
var flame: Node3D
var stream: ShaderMaterial = ShaderMaterial.new()

func _init(parent: Node3D, town: LanternWard) -> void:
	super(parent)
	ward = town
	plan = LAYOUT.instantiate()
	parent.add_child(plan)
	shrine = plan.get_node("Shrine").position
	focus = shrine+Vector3.UP*1.52
	var south: Vector3 = plan.get_node("Bridge").position
	var north: Vector3 = plan.get_node("Landing").position
	_ravine(south,north)
	_crossing(south,north)
	_grove(north)
	_sanctum()
	_undergrowth(north)
	_clearing(plan.get_node("Hart").position)
	_teacher(plan.get_node("Rowan").transform)
	bower = LanternBower.new(plan,ward,plan.get_node("Bower").transform,true)
	place(plan.get_node("Bower").position)
	for i: int in 10:
		var step := Vector3(1.95+i,.012,sin(i*.94)*.21)
		box(step,Vector3(.88,.02,1.08),"dressed",BARK,Basis(Vector3.UP,.14*sin(i*.7)))
		if i%2==0:
			turn(step+Vector3.BACK*.9,[0,.149,.27,.15,.41,.01],"emit",LanternBower.GLASS,6)
	finish(plan,ward._material)
	ward.finish(plan,ward._material)
	_herbs()

func _sheet(at: Vector3, size: Vector2, axis: Basis) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var sheet: QuadMesh = QuadMesh.new()
	sheet.size = size
	mi.mesh = sheet
	mi.material_override = stream
	mi.transform = Transform3D(axis,at)
	plan.add_child(mi)

func _ravine(south: Vector3, north: Vector3) -> void:
	ward.animated.append(stream)
	stream.shader = preload("res://src/market/current.gdshader")
	stream.set_shader_parameter("pattern",preload("res://src/market/art/earth.png"))
	stream.set_shader_parameter("running",.68)
	var falls: Vector3 = plan.get_node("Falls").position
	var river: Vector3 = (south+north)*.5
	river.y -= 12.
	_sheet(river,Vector2(29,132),Basis(Vector3.UP,-PI/2)*Basis(Vector3.RIGHT,-PI/2))
	for s: int in [-1,1]:
		for i: int in range(-8,9):
			var p: Vector3 = river+Vector3(i*5.,-12.,s*15.3)
			place(p,rng.randf_range(-.3,.3))
			var h: float = rng.randf_range(20.,22.) if absi(i)<2 else rng.randf_range(22.,32.)
			turn(Vector3.ZERO,[0,6.,h*.7,4.7,h,3.8,h+.1,.01],"rock",Color("807b73"),7)
			if absi(i)>=2:
				ward._tree(p+Vector3.UP*h,rng.randf_range(6.,12.))
	var height: float = falls.y-river.y
	for i: int in range(-3,4):
		place(Vector3(falls.x-4.,0,falls.z+i*3.2))
		var h: float = falls.y+(rng.randf_range(1.,8.) if absi(i)>1 else -.4)
		if absi(i)<=1:
			turn(Vector3.ZERO,[27.,.01,28.,4.7,h,3.6,h+.1,.01],"rock",Color("898381"),7)
		else:
			turn(Vector3.ZERO,[0,6.,h*.7,4.,h,3.6,h+.1,.01],"rock",Color("898381"),7)
	for i: int in 5:
		var p: Vector3 = falls+Vector3(.95+sin(i*1.7)*.22,-height*.5,(i-2)*1.21)
		if i==2:
			_sheet(Vector3(p.x,31.,p.z),Vector2(1.34,10.),Basis(Vector3.UP,PI/2))
			_sheet(Vector3(p.x,16.9,p.z),Vector2(1.34,12.),Basis(Vector3.UP,PI/2))
		else:
			_sheet(p,Vector2(1.34,height),Basis(Vector3.UP,PI/2))

	var state: int = rng.state
	# Exposed rock covers the cut ends of the old hill boundary.
	for side: int in [-1,1]:
		for i: int in 8:
			var p: Vector3 = Vector3(south.x+side*(5.6+i*3.1),0,.76)
			if p.x<74.: p.z += 3.
			place(p)
			var h: float = rng.randf_range(26.9,30.2)
			turn(Vector3.ZERO,[0.,4.,h-6.,3.2,h,2.,h+.18,.01],"rock",Color("8c7c75"),7)
	rng.state = state

func _lantern(p: Vector3) -> void:
	ward.place(p)
	ward._lamp(Vector3.ZERO)

func _crossing(a: Vector3,b: Vector3) -> void:
	var length: float = a.distance_to(b)
	place((a+b)*.5)
	box(Vector3.DOWN*.71,Vector3(4.6,1.36,length),"rubble_kept")
	box(Vector3.DOWN*.08,Vector3(4.24,.16,length),"paving")
	wall(Vector3.DOWN*.5,Vector3(4.6,1.,length))
	for s: int in [-1,1]:
		var edge: Vector3 = Vector3.RIGHT*s*2.08
		var span := length if s>0 else length*.5-1.8
		for side: int in ([0] if s>0 else [-1,1]):
			var rail := edge+Vector3.BACK*side*(span*.5+1.8)
			wall(rail+Vector3.UP*.49,Vector3(.51,1.14,span))
			box(rail+Vector3.UP*.32,Vector3(.46,.79,span),"rubble_kept")
			box(rail+Vector3.UP*.76,Vector3(.54,.13,span),"dressed")
		for i: int in 7:
			if s<0 and i==3: continue
			var p: Vector3 = edge+Vector3.BACK*(i/6.-.5)*length
			box(p+Vector3.UP*.4,Vector3(.73,1.6,.72),"dressed")
			box(p+Vector3.UP*1.19,Vector3(.81,.14,.81),"timber")
			_lantern(frame*(p+Vector3.UP*1.55))
			if i%2==1:
				box(p+Vector3.DOWN*7.,Vector3(1.42,14.,1.56),"rubble_kept")
				for k: int in [-1,1]:
					beam(p-Vector3.UP*4.,p+Vector3(0,-1.,k*3.),.88,"dressed")
	for z: float in [-length*.5,length*.5]:
		for s: int in [-1,1]:
			var p: Vector3 = Vector3(s*2.06,0,z)
			turn(p,[1.2,.37,4.65,.23,4.9,.45,5.08,.45,5.09,.01],"dressed",BARK,8)
			for h: float in [1.4,4.44,4.78]:
				turn(p,[h,.39,h+.1,.39],"flat",GOLD,8)
			beam(p+Vector3.UP*4.32,Vector3(s*.86,5.,z),.19)
		box(Vector3(0,5.21,z),Vector3(5.95,.36,.63),"timber")
		for i: int in range(-3,4):
			var p: Vector3 = Vector3(i*.43,5.,z)
			var tip: Vector3 = p-Vector3.UP*(.88-absf(i)*.15)
			beam(p,tip,.027,"flat",GOLD)
			turn(tip,[-.14,.11,.08,.063,.12,.02],"flat",GOLD,8)
			turn(tip,[-.18,.041,-.12,.041],"emit",EMBER,6)

func _birch(p: Vector3,h: float) -> void:
	place(p,rng.randf_range(0.,TAU))
	var pale: Color = BARK*rng.randf_range(.85,1.12)
	turn(Vector3.ZERO,[-.8,.4,.32,.27,h*.67,.15,h,.045],"flat",pale,7)
	wall(Vector3.UP*1.5,Vector3(.39,4.,.39))
	for i: int in 14:
		var y: float = rng.randf_range(.4,h*.73)
		var r: float = .29-y/h*.19
		var point: Vector3 = Vector3(sin(i)*r,y,cos(i)*r)
		box(point,Vector3(r*.94,.063,.045),"bark",Color("5b493d"),Basis(Vector3.UP,i))
	for i: int in 11:
		var angle: float = i*2.4
		var arm: Vector3 = Vector3(sin(angle),0,cos(angle))
		var root: Vector3 = Vector3.UP*h*(.3+i*.052)
		var tip: Vector3 = root+arm*(2.5-i*.17)+Vector3.UP*1.96
		beam(root,tip,.105,"flat",pale)
		var dye: Color = Color(4.,rng.randf_range(.54,1.55),.18)
		for j: int in 4:
			var axis: Vector3 = Vector3(sin(angle+j),0,cos(angle+j))*1.41
			var edge: Vector3 = axis.cross(Vector3.UP)*.96+Vector3.UP*(.35+j*.21)
			quad(tip-axis-edge,tip+axis-edge,tip+axis+edge,tip-axis+edge,"leafmass",dye)

func _grove(north: Vector3) -> void:
	place(north)
	box(Vector3(0,-2.,-22),Vector3(48,4,44),"grassground")
	wall(Vector3(0,-2.,-22),Vector3(48,4,44))
	for i: int in 17:
		place(north+Vector3(.36*sin(i*.36),.008,-.53-i*1.01),.1*sin(i))
		box(Vector3.ZERO,Vector3(rng.randf_range(2.4,3.1),.024,.94),"paving",Color("aa9583"))
	for i: int in 42:
		var s: int = -1 if i%2==0 else 1
		var p: Vector3 = north+Vector3(s*rng.randf_range(4.5,21.),0,-1.7-i*.94)
		if p.x>96. and absf(p.z+44.)<3.2: p.z += 6.5
		if p.distance_to(plan.get_node("Rowan").position)<3.: p.z -= 4.
		if p.x<93. and p.x>77. and absf(p.z-plan.get_node("Bower").position.z)<2.9:
			p.z -= 6.
		_birch(p,rng.randf_range(7.,13.))
		ward.place(Vector3.ZERO)
		ward._grass(p,14)
		if i%4<2:
			_lantern(p+Vector3(-s*.5,1.9,0))
	for i: int in 35:
		var angle: float = TAU*i/35.
		var dir: Vector3 = Vector3(sin(angle),0,cos(angle))
		if dir.z>.74 or (dir.z<0. and absf(dir.x)<.22): continue
		var p: Vector3 = north+Vector3(0,-6.,-22)+dir*24.
		if p.x>109. and absf(p.z+44.)<8.:
			p.z = -44.+(8. if p.z> -44. else -8.)
		place(p)
		var h: float = rng.randf_range(9.,17.)
		turn(Vector3.ZERO,[-5.,7.,6.,5.,h,3.,h+.1,.01],"rock",Color("79716c"),7)
		wall(Vector3.UP*5.,Vector3(7.5,12.,7.5))
		_birch(p+Vector3.UP*h,rng.randf_range(8.,13.))

func _sanctum() -> void:
	place(shrine)
	turn(Vector3.ZERO,[-.5,4.,.08,4.,.12,3.72,.13,.01],"dressed",BARK,16)
	wall(Vector3.DOWN*.04,Vector3(5.6,.31,5.6))
	for i: int in 8:
		var angle: float = TAU*(i+.5)/8.
		var p: Vector3 = Vector3(sin(angle),0,cos(angle))*3.22
		turn(p,[0.,.42,.51,.42,.71,.24,4.25,.18,4.66,.47,4.8,.47],"timber",Color("bf6446"),8)
		wall(p+Vector3.UP*2.,Vector3(.5,4.,.5))
		for y: float in [.62,3.86,4.25]:
			turn(p,[y,.295,y+.1,.295],"flat",GOLD,8)
		beam(p+Vector3.UP*4.13,p*.33+Vector3.UP*5.6,.22)
		_lantern(p*.81+Vector3.UP*3.84)
	turn(Vector3.ZERO,[4.6,.01,4.74,4.61,4.92,4.61,5.52,2.38,7.23,.48],"roof_slab",BARK,8)
	turn(Vector3.ZERO,[4.72,4.68,4.82,4.68],"flat",GOLD,8)
	turn(Vector3.ZERO,[7.,.45,7.5,.62,8.,.23,9.,.01],"flat",GOLD,8)
	turn(Vector3.ZERO,[.1,1.,.34,1.,.48,.61,1.,.41,1.2,.91,1.42,.96,1.43,.01],"dressed",BARK,12)
	turn(Vector3.ZERO,[1.32,.975,1.39,.975],"flat",GOLD,12)
	turn(Vector3.ZERO,[1.43,.84,1.46,.84,1.47,.01],"emit",Color("58d4c9"),12)
	wall(Vector3.UP*.82,Vector3(1.66,1.5,1.66))
	ward._light(shrine+Vector3.UP*2.5,19.)
	flame = ward._effect(focus,.92,true)
	flame.visible = false

func _undergrowth(north: Vector3) -> void:
	ward.place(Vector3.ZERO)
	for i: int in 110:
		var s: int = -1 if i%2==0 else 1
		var p: Vector3 = north+Vector3(s*rng.randf_range(2.,11.),0,-rng.randf_range(1.,33.))
		if p.distance_to(shrine)<4.3: continue
		if p.x>96. and absf(p.z+44.)<2.: p.z += 4.
		if p.x<93. and absf(p.z-plan.get_node("Bower").position.z)<1.9: p.z += 4.
		ward._grass(p,9)
		place(p,rng.randf_range(0.,TAU))
		if i%3==0:
			var r: float = rng.randf_range(.27,.75)
			turn(Vector3.ZERO,[-.3,r,.26*r,r,.74*r,.59*r,.85*r,.01],"rock",Color("ac987b"),7)
		for j: int in 11:
			var at: Vector3 = Vector3(rng.randf_range(-1.,1.),.026,rng.randf_range(-1.,1.))
			var v: Vector3 = Vector3(sin(j),0,cos(j))*.116
			var w: Vector3 = v.cross(Vector3.UP)*.53
			quad(at-v,at-w,at+v,at+w,"flat",Color(.94,rng.randf_range(.14,.55),.042))
	var drift: MultiMeshInstance3D = MultiMeshInstance3D.new()
	var leaves: MultiMesh = MultiMesh.new()
	var leaf: QuadMesh = QuadMesh.new()
	leaf.size = Vector2(.135,.21)
	leaves.mesh = leaf
	leaves.transform_format = MultiMesh.TRANSFORM_3D
	leaves.use_custom_data = true
	leaves.instance_count = 310
	for i: int in leaves.instance_count:
		var p: Vector3 = north+Vector3(rng.randf_range(-15.,15.),0,-rng.randf_range(.5,37.))
		leaves.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
		leaves.set_instance_custom_data(i,Color(rng.randf(),0,0))
	drift.multimesh = leaves
	drift.extra_cull_margin = 9.
	var shader: ShaderMaterial = ShaderMaterial.new()
	ward.animated.append(shader)
	shader.shader = preload("res://src/market/leaves.gdshader")
	drift.material_override = shader
	plan.add_child(drift)

func _clearing(at: Vector3) -> void:
	place(at)
	box(Vector3.DOWN*2.,Vector3(36.,4.,34.),"earth")
	wall(Vector3.DOWN*2.,Vector3(36.,4.,34.))
	wall(Vector3(0,1.5,-15.),Vector3(37.,5.,1.))
	for s: int in [-1,1]:
		wall(Vector3(14.5*s,1.5,0),Vector3(1.,5.,35.))
		wall(Vector3(10*s,1.5,16.9),Vector3(13.,5.,1.))
		for z: float in [13.,18.,24.,30.,35.]:
			var p: Vector3 = Vector3(s*3.23,0,z)
			turn(p,[-.3,.52,.33,.52,1.3,.28,1.45,.42,1.58,.42,1.6,.01],"dressed",BARK,6)
			wall(p+Vector3.UP*.75,Vector3(.65,1.65,.65))
			_lantern(at+p+Vector3.UP*1.93)
	for i: int in 36:
		var dir: Vector3 = Vector3(sin(i*TAU/36.),0,cos(i*TAU/36.))
		var p: Vector3 = dir*11.
		box(p,Vector3(1.65,.05,.29),"dressed",BARK,Basis(Vector3.UP,i*TAU/36.))
		if i%6==0:
			ward._light(at+p+Vector3.UP*3.6,18.)
			turn(p,[0.,.39,.24,.31,.32,.49,.39,.48,.42,.001],"dressed",BARK,8)
			ward._effect(at+p+Vector3.UP*.49,.78,true)
			ward._light(at+p+Vector3.UP*.79,6.)
		if dir.z>.94: continue
		var b: Vector3 = dir*(18./maxf(absf(dir.x),absf(dir.z)))
		var h: float = rng.randf_range(3.,9.)
		turn(b,[-4.,4.,.2,3.8,h,2.,h+.2,.01],"rock",Color("826c66"),7)
		ward._tree(at+b+Vector3.UP*h,rng.randf_range(7.,14.))
	ward._light(at+Vector3.UP*4.,40.)
	# Paired votive stones mark the old hunters’ seats. Keep the centre open.
	for s: int in [-1,1]:
		for i: int in range(-2,3):
			var p: Vector3 = at+Vector3(s*14.64,0,i*5.8)
			place(p,-s*PI*.5)
			_stone(4.2+.63*cos(i*2.))
		for i: int in 2:
			var p: Vector3 = at+Vector3(s*(4.4+i*6.),0,-14.85)
			place(p)
			_stone(6.7-i*1.72)
	ward.place(Vector3.ZERO)
	for i: int in 84:
		var theta: float = i*TAU/84.
		var p: Vector3 = Vector3(sin(theta),0,cos(theta))*rng.randf_range(12.6,14.)
		if p.z<12.:
			ward._grass(p+at,9)

func _stone(h: float) -> void:
	var stone: Color = Color("ac9b85")
	box(Vector3.UP*h*.46,Vector3(1.34,h,.88),"rubble_kept",stone)
	for y: float in [.42,h-.52]:
		box(Vector3.UP*y,Vector3(1.65,.32,1.24),"dressed",stone)
		box(Vector3.UP*(y+.17),Vector3(1.68,.046,1.26),"flat",GOLD)
	turn(Vector3.UP*h,[-.4,.74,.58,.02],"dressed",BARK,4)
	var center: Vector3 = Vector3(0,h*.56,.46)
	for s: int in [-1,1]:
		for k: int in [-1,1]:
			beam(center+Vector3.UP*s*.85,center+Vector3.RIGHT*k*.36,.052,"emit",EMBER)
	box(center,Vector3(.16,.16,.041),"emit",EMBER,Basis(Vector3.BACK,PI/4))
	ward._light(frame*(center+Vector3.BACK*.9),8.)

func _teacher(at: Transform3D) -> void:
	frame = at
	rowan = LanternRowan.new(plan,ward,at,plan.get_node("School").transform)
	for s: int in [-1,1]:
		var post: Vector3 = Vector3(1.42*s,0,-.48)
		beam(post,post+Vector3.UP*3.1,.16)
		wall(post+Vector3.UP*1.52,Vector3(.16,3.1,.16))
		_lantern(frame*(post+Vector3(0,2.2,.26)))
		box(post+Vector3(0,1.8,-.08),Vector3(.81,2.24,.05),"cloth_woad")
		for height: float in [1.32,2.69]:
			box(post+Vector3(0,height,-.04),Vector3(.81,.057,.044),"flat",GOLD)
	beam(Vector3(-2,3,-.48),Vector3(2,3,-.48),.17)
	ward._light(frame*Vector3(0,1.98,1.25),8.)
	for i: int in 6:
		var step: Vector3 = Vector3(.28*sin(i),.013,1.6+i*1.52)
		box(step,Vector3(1.1,.02,.56),"dressed",Color("b19c77"))
		if i%2==0:
			turn(step+Vector3.RIGHT*.8,[0,.15,.41,.098,.5,.01],"emit",EMBER,6)

# Leave the basal rosette in place when the party harvests the flowers.
func _herbs() -> void:
	var dyes := [Color("59ffe1"),Color("ff8187"),Color("bf9aff")]
	for i: int in LanternGoods.HERBS.size():
		var at: Vector3 = plan.get_node(LanternGoods.HERBS[i]).position
		var bud := Node3D.new()
		plan.add_child(bud)
		bud.position = at
		flowers.append(bud)
		place(at)
		for j: int in 18:
			var v := Vector3(sin(j*2.4),0,cos(j*2.4))
			var tip := v*(.36+.19*sin(j*1.6))+Vector3.UP*(.33+.18*cos(j*1.3))
			var edge := v.cross(Vector3.UP)*(.067 if i==0 else .109)
			var mid := tip*.6+Vector3.UP*.13
			quad(Vector3.ZERO,mid-edge,tip,mid+edge,"flat",Color("30835c") if j%2 else Color("75af60"))
			beam(Vector3.ZERO,mid,.014,"flat",Color("c0da76"))
		finish(plan,ward._material)
		place(Vector3.ZERO)
		var dye: Color = dyes[i]
		for j: int in 7:
			var v := Vector3(sin(j*2.4),0,cos(j*2.4))
			var foot := v*(j*.041)
			var top := foot*1.33+Vector3.UP*(1.23-.084*j+.09*sin(j*4.))
			var knee := foot*.92+Vector3.UP*.55
			beam(foot*.41,knee,.031,"flat",Color("488a50"))
			beam(knee,top,.025,"flat",Color("96cc72"))
			if i==0:
				turn(top,[-.14,.015,-.07,.064,.11,.056,.21,.002],"emit",dye,6)
				turn(top,[.014,.06,.044,.061],"emit",Color.WHITE,6)
			elif i==1:
				for k: int in 8:
					var petal := Vector3(sin(k*PI/4.),0,cos(k*PI/4.))
					var edge := petal.cross(Vector3.UP)*.055
					var mid := top+petal*.11+Vector3.UP*.068
					quad(top,mid-edge,top+petal*.181+Vector3.UP*.045,mid+edge,"emit",dye)
				turn(top,[0,.06,.07,.047,.09,.005],"emit",GOLD,8)
			else:
				var end := top+v*.154
				beam(top,end,.024,"flat",Color("96cc72"))
				turn(end,[-.162,.124,-.089,.061,-.026,.061,0,.012],"emit",dye,8)
				turn(end,[-.196,.01,-.166,.037,-.109,.012],"emit",Color.WHITE,6)
		finish(bud,ward._material)
		var halo := ward._effect(at+Vector3.UP,.97,false)
		halo.reparent(bud)
		halo.get_child(0).mesh.material.set_shader_parameter("hue",Vector3(dye.r,dye.g,dye.b))

func sync_flowers(bag: LanternGoods) -> void:
	for i: int in flowers.size():
		flowers[i].visible = not LanternGoods.HERBS[i] in bag.claimed
