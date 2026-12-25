## Lantern Ward. Dress the baked hill town, using the same market frame as Story 058.
class_name LanternWard
extends LanternCraft

var moths: Array[LanternWatchMoths] = []
var smith: LanternSmith
var sable: LanternClothier
const NIGHT: Shader = preload("res://src/market/night.gdshader")
const SMOKE: Shader = preload("res://src/market/smoke.gdshader")
const FIRE: Shader = preload("res://src/market/fire.gdshader")
const SKY: Shader = preload("res://src/market/sky.gdshader")
const IRON: Color = Color(.28,.29,.34)
const BRASS: Color = Color(.83,.58,.24)
const GOLD: Color = Color(1.,.72,.29)
const RED: Color = Color(.64,.095,.044)
const TEAL: Color = Color(.078,.39,.39)
const CREAM: Color = Color(.93,.78,.53)
const BLACK: Color = Color(.08,.063,.071)
const PIVOT: Vector3 = Vector3(94.52949,39.30,110.01752)
const ANGLE: float = -.10417
const TEX: Dictionary = {
	"wall_rubble":"rubble_kept", "ground_stone":"dressed", "weathered_timber":"timber",
	"plaster_dun":"rubble_kept", "plaster_lime":"dressed", "plaster_ochre":"dressed",
	"oak_bark":"bark", "leafcard":"leafcard2", "grass_blades":"grass",
	"bush_leaves":"leafmass","bush_mound":"grassground", "iron":"rock"
}
var scene: Node3D
var mats: Dictionary = {}
# One list per place. The surface and the vault share no material state.
var animated: Array[ShaderMaterial] = []

func animate(now: float) -> void:
	for material: ShaderMaterial in animated:
		material.set_shader_parameter(&"watch_time",now)

var lights: PackedVector4Array = PackedVector4Array()
var sky_mat: ShaderMaterial = ShaderMaterial.new()
var goals: Array[Vector3] = []
var goals_fx: Array[Node3D] = []
var torch_slots: Array[int] = []
var light_count: int = 0
var light_origin: Vector3 = Vector3.INF
var active_lights: PackedVector4Array = PackedVector4Array()
var merchant: Vector3
var bell: Vector3
var well: Vector3
var jewel: Node3D
var chests: Array[LanternCoffer] = []

var stone: Texture2D = preload("res://src/market/art/paving.png")

func _init(parent: Node3D) -> void:
	super(parent)
	scene = parent
	lights.resize(20)

func _material(key: String) -> ShaderMaterial:
	if mats.has(key):
		return mats[key]
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = NIGHT
	animated.append(m)
	var parts: PackedStringArray = key.split("__")
	var tex: String = parts[0]
	var terrain: bool = key.contains("spatial_env_blend")
	if parts.size() > 1:
		tex = str(TEX.get(parts[1],parts[1]))
	if terrain:
		tex = "rock" if parts[1] == "rock" else "grassground"
		m.set_shader_parameter("path",parts[1] in ["flagstone_path","dirt_road"])
		m.set_shader_parameter("ground",true)
		m.set_shader_parameter("scale",3.)
	elif key.contains("cutout") or tex in ["leafmass","grass","fern","ivyfree","leafcard2"]:
		m.set_shader_parameter("cutout",true)
	elif tex in ["rubble_kept","dressed"]:
		m.set_shader_parameter("scale",2.5)
	if key.contains("plaster"):
		m.set_shader_parameter("tint",Vector3(.88,.77,.71))
	if key.contains("cloth_"):
		m.set_shader_parameter("tint",Vector3(1.13,.97,.86))
	m.set_shader_parameter("painted",parts.size()==1)
	if tex in ["emit","glass"]:
		m.set_shader_parameter("glass",tex=="glass")
		m.set_shader_parameter("glow",1.)
	if tex in ["emit","flat","glass"]:
		m.set_shader_parameter("diffuse",null)
		m.set_shader_parameter("weathered",tex=="flat")
	else:
		var file: String = "res://src/market/art/%s.png" % tex
		m.set_shader_parameter("diffuse",load(file) if ResourceLoader.exists(file) else stone)
	m.set_shader_parameter("stone",stone)
	mats[key] = m
	return m

func build(town: Node3D, camera: WardView) -> void:
	for mi: MeshInstance3D in town.find_children("*","MeshInstance3D",true,false):
		mi.material_override = _material(String(mi.name))
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	sky_mat.shader = SKY
	animated.append(sky_mat)
	sky_mat.set_shader_parameter("clouds",load("res://src/market/art/earth.png"))
	environment.sky.sky_material = sky_mat
	camera.environment = environment
	_market()
	_shrine()
	_yard()
	_street()
	_stairs()
	_well()
	_windows()
	_coffer(Vector3(97.17,39.,113.5),-1.08,"loom")
	_coffer(Vector3(97.48,42.,89.84),-.81,"font")
	finish(scene,_material)
	for i: int in goals.size():
		moths.append(LanternWatchMoths.new(self,goals[i],i))
	set_beacons(0)

func update(eye: Vector3, carried: bool, day: float, spirit: Vector4 = Vector4.ZERO) -> void:
	if light_count>20 and light_origin.distance_squared_to(eye)>.01:
		_choose_lights(eye)
	for m: ShaderMaterial in mats.values():
		m.set_shader_parameter("player",eye)
		m.set_shader_parameter("spirit",spirit)
		m.set_shader_parameter("carried",3.2 if carried else 0.)
		m.set_shader_parameter("dawn",day)
	sky_mat.set_shader_parameter("dawn",day)

func _light(p: Vector3, power: float) -> int:
	if light_count==lights.size():
		lights.append(Vector4.ZERO)
	lights[light_count] = Vector4(p.x,p.y,p.z,power)
	light_count += 1
	return light_count-1

func set_beacons(mask: int) -> void:
	for i: int in goals.size():
		var on: bool = (mask & (1<<i)) != 0
		goals_fx[i].visible = on
		moths[i].sync(on)
		# A negative lamp is the cold light above an unlit bowl.
		lights[torch_slots[i]].w = 16. if on else -6.5
	light_origin = Vector3.INF
	if light_count<=20:
		for m: ShaderMaterial in mats.values():
			m.set_shader_parameter("lamps",lights)

# Keep the closest lamps within the fixed shader budget as roads are added.
func _choose_lights(eye: Vector3) -> void:
	light_origin = eye
	# Rank once per short step. Fade the last two metres before a lamp
	# leaves the budget, keeping a signed intensity for unlit bowls.
	var nearby: Array[Vector2] = []
	for i: int in light_count:
		var lamp := lights[i]
		if lamp.w!=0.:
			nearby.append(Vector2(Vector3(lamp.x,lamp.y,lamp.z).distance_to(eye),i))
	nearby.sort()
	active_lights.resize(20)
	active_lights.fill(Vector4.ZERO)
	for i: int in mini(20,nearby.size()):
		var lamp := lights[int(nearby[i].y)]
		if nearby.size()>20:
			lamp.w *= smoothstep(0.,2.,nearby[20].x-nearby[i].x)
		active_lights[i] = lamp
	for m: ShaderMaterial in mats.values():
		m.set_shader_parameter("lamps",active_lights)

func _effect(p: Vector3, size: float, fire: bool = true) -> Node3D:
	var pivot: Node3D = Node3D.new()
	scene.add_child(pivot)
	pivot.position = p
	for halo: bool in [true,false]:
		if not halo and not fire:
			continue
		var mi: MeshInstance3D = MeshInstance3D.new()
		var plane: QuadMesh = QuadMesh.new()
		plane.size = Vector2.ONE * size * 3.2 if halo else Vector2(.79,1.14)*size
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = FIRE
		animated.append(m)
		m.set_shader_parameter("halo",halo)
		m.set_shader_parameter("phase",rng.randf_range(0.,6.))
		plane.material = m
		mi.mesh = plane
		mi.extra_cull_margin = size*2.
		pivot.add_child(mi)
	return pivot

func _smoke(pivot: Node3D) -> void:
	var plume := MeshInstance3D.new()
	var sheet := QuadMesh.new()
	sheet.size = Vector2(1.7,2.65)
	var material := ShaderMaterial.new()
	material.shader = SMOKE
	material.set_shader_parameter("soot",preload("res://src/market/art/earth.png"))
	material.set_shader_parameter("phase",pivot.position.x*.37)
	animated.append(material)
	sheet.material = material
	plume.mesh = sheet
	plume.position.y = sheet.size.y*.5
	plume.extra_cull_margin = 1.
	pivot.add_child(plume)

func _lamp(p: Vector3, powered: bool = true) -> void:
	turn(p,[-.29,.04,-.22,.14,-.16,.16,.17,.16,.29,.035,.32,.01],"flat",IRON,6)
	turn(p,[-.17,.165,.15,.165],"glass",Color(.93,.61,.29),6)
	for i: int in 6:
		var a: float = i*TAU/6.
		box(p+Vector3(sin(a)*.166,0,cos(a)*.166),Vector3(.022,.38,.022),"flat",IRON)
	_effect(frame*p,.69,false)
	if powered:
		_light(frame*p,3.8)

func _brazier(p: Vector3, beacon: bool) -> void:
	place(p)
	turn(Vector3.ZERO,[-.6,.47,.12,.47,.21,.38,.25,.32,.86,.27,.94,.41,1.07,.41,1.08,.005],"dressed",Color.WHITE,8)
	turn(Vector3.ZERO,[1.08,.24,1.25,.44,1.32,.45,1.33,.36,1.17,.002],"rock",IRON)
	turn(Vector3.ZERO,[1.23,.43,1.275,.46,1.3,.44],"flat",BRASS)
	turn(Vector3.ZERO,[1.296,.36,1.35,.17,1.35,.001],"rock",BLACK)
	for i: int in 8:
		var a: float = i*PI*.25
		var v: Vector3 = Vector3(sin(a),0,cos(a))
		beam(v*.16+Vector3.UP*1.1,v*.46+Vector3.UP*1.59,.05,"flat",IRON)
		turn(v*.46+Vector3.UP*1.59,[-.032,.04,.026,.057,.123,.002],"flat",IRON,5)
		beam(v*.31+Vector3.UP*.34,v*.29+Vector3.UP*.83,.055,"flat",BRASS)
	turn(Vector3.ZERO,[.3,.33,.36,.33],"flat",BRASS,8)
	wall(Vector3.UP*.57,Vector3(.74,1.48,.74))
	var flame: Vector3 = p+Vector3.UP*1.79
	var fx: Node3D = _effect(flame,1.18)
	_smoke(fx)
	var slot: int = _light(flame,16.)
	if beacon:
		goals.append(p+Vector3.UP*1.25)
		torch_slots.append(slot)
		goals_fx.append(fx)
		turn(Vector3.ZERO,[.69,.303,.77,.304],"emit",Color(.18,.67,.87),8)

func _market() -> void:
	var square: Transform3D = Transform3D(Basis(Vector3.UP,ANGLE),PIVOT)
	for spot: Vector2 in [Vector2(-5.2,2.2),Vector2(5.2,2.2),Vector2(-5.2,-2.2)]:
		place(square*Vector3(spot.x,0,spot.y),ANGLE-signf(spot.x)*PI*.5)
		var first: bool = spot.x<0 and spot.y>0
		_stall(first,spot.y>0.)
		if spot.x>0:
			smith = LanternSmith.new(scene,frame,_material)
			_light(frame*Vector3(-.92,1.71,.42),4.8)
		if first:
			merchant = frame*Vector3(0,1.62,-.49)
			_light(frame*Vector3(-.32,1.96,.49),7.2)
			sable = LanternClothier.new(scene,frame.translated_local(Vector3(0,0,-.49)),_material)
	for side: int in [-1,1]:
		var at: Vector3 = square*Vector3(side*3.13,-.31,5.85)
		_brazier(at,false)
	_brazier(Vector3(98.8,39.74,106.4),true)

func _stall(first: bool, downhill: bool) -> void:
	for side: int in [-1,1]:
		var x: float = side*1.51
		beam(Vector3(x,1.8,1.07),Vector3(x-side*.64,2.47,1.07),.085)
		beam(Vector3(x,1.78,-1.07),Vector3(x-side*.64,2.94,-1.07),.095)
		box(Vector3(x,1.21,.93),Vector3(.19,.125,.33),"flat",IRON)
		beam(Vector3(x,1.1,-1.07),Vector3(x,1.1,1.07),.09)
	beam(Vector3(-1.74,2.46,1.07),Vector3(1.74,2.46,1.07),.13)
	beam(Vector3(-1.75,2.94,-1.07),Vector3(1.75,2.94,-1.07),.12)
	# Shelves, a boarded counter front, brass nail heads, scallops and tie ropes.
	for y: float in [.76,1.33,1.89]:
		if downhill and not first and y>.8: continue
		box(Vector3(0,y,-1.065),Vector3(3.2,.09,.39),"timber")
		for i: int in 9:
			_pot(Vector3(-1.27+i*.32,y+.045,-1.06),rng.randf_range(.65,1.3))
	for i: int in 14:
		var x: float = (i-6.5)*.216
		box(Vector3(x,.52,.814),Vector3(.201,1.04,.04),"timber",Color.WHITE*rng.randf_range(.58,1.))
		for y: float in [.18,.95]:
			box(Vector3(x,y,.86),Vector3(.037,.037,.045),"flat",BRASS)
	for y: float in [.18,.95]:
		box(Vector3(0,y,.845),Vector3(3.03,.095,.04),"timber")
	for i: int in 7:
		var x: float = -.5*3 + .5*i
		beam(Vector3(x-.24,2.245,1.31),Vector3(x,2.15,1.31),.033,"flat",BRASS)
		beam(Vector3(x,2.15,1.31),Vector3(x+.24,2.245,1.31),.033,"flat",BRASS)
		turn(Vector3(x,2.15,1.31),[-.12,.01,-.105,.032,-.03,.017,0,.023],"flat",GOLD,5)
	for side: int in [-1,1]:
		var pos: Vector3 = Vector3(side*1.19,1.93,1.19)
		beam(pos+Vector3.UP*.22,pos+Vector3.UP*.53,.018,"flat",IRON)
		_lamp(pos,side>0 or first)
	for i: int in 5:
		if downhill and not first: continue
		_pot(Vector3(-.25+i*.12,1.16,.46),.42)
	for side: int in [-1,1]:
		if downhill and not first: continue
		_pot(Vector3(1.24*side,1.16,.47),1.25)
	_barrel(Vector3(-1.96 if downhill else 1.96,0,.02))
	_barrel(Vector3(1.08,0,-.49))

func _pot(p: Vector3, s: float) -> void:
	var color: Color = [Color(.73,.25,.1),Color(.14,.41,.42),BRASS,Color(.42,.18,.1)][rng.randi()%4]
	turn(p,[0,.08*s,.14*s,.117*s,.225*s,.057*s,.28*s,.045*s,.29*s,.06*s,.32*s,.061*s,.323*s,.003],"flat",color,8)
	turn(p,[.11*s,.115*s,.15*s,.12*s],"flat",GOLD,8)

func _barrel(p: Vector3) -> void:
	turn(p,[-.29,.31,.05,.33,.43,.38,.86,.325,.87,.001],"timber",Color.WHITE,12)
	for h: float in [.06,.26,.68,.82]:
		var r: float = .39-absf(h-.43)*.117
		turn(p,[h,r,h+.05,r],"flat",IRON,12)
	wall(p+Vector3.UP*.36,Vector3(.59,1.,.59))

func _shrine() -> void:
	place(Vector3(92.22,42.01,86.13))
	var origin: Vector3 = frame.origin
	# Octagonal belfry above a ribbed open court.
	for i: int in 8:
		var theta: float = i*TAU/8.+PI/8.
		var r: Vector3 = Vector3(sin(theta),0,cos(theta))*4.26
		var b: Vector3 = Vector3(sin(theta+PI*.25),0,cos(theta+PI*.25))*4.26
		var mid: Vector3 = (r+b)*.5
		turn(r,[-1.,.61,.39,.61,.52,.45,.91,.43,1.08,.31,4.59,.31,4.71,.43,4.95,.49,5.08,.6],"dressed",Color.WHITE,8)
		wall(r+Vector3.UP*2.,Vector3(.8,6.,.8))
		for y: float in [1.13,4.41,4.7]:
			turn(r,[y,.37,y+.088,.37],"flat",BRASS,8)
		beam(r+Vector3.UP*3.13,mid+Vector3.UP*4.97,.35,"dressed")
		beam(b+Vector3.UP*3.13,mid+Vector3.UP*4.97,.35,"dressed")
		beam(r+Vector3.UP*5.15,b+Vector3.UP*5.15,.62,"dressed")
		beam(r+Vector3.UP*5.48,b+Vector3.UP*5.48,.12,"flat",BRASS)
		var spire: Vector3 = r*.57
		turn(spire,[7.,.245,11.86,.235,12.,.31,13.4,.001],"dressed",Color.WHITE,7)
		beam(spire+Vector3.UP*9.67,mid*.57+Vector3.UP*11.41,.23,"dressed")
		beam(b*.57+Vector3.UP*9.67,mid*.57+Vector3.UP*11.41,.23,"dressed")
		beam(spire+Vector3.UP*11.71,b*.57+Vector3.UP*11.71,.5,"dressed")
		turn(r,[5.55,.48,6.1,.47,8.5,.008],"roof_slab",Color.WHITE,6)
		_lamp(r*.92+Vector3.UP*2.9,false)
	for tier: int in 2:
		var top: Vector3 = Vector3.UP*(5.6+tier*6.4)
		var radius: float = 5.-tier*2.15
		turn(top,[0,radius,.16,radius,2.1 if tier==0 else 6.8,2.4 if tier==0 else .015],"roof_slab",Color.WHITE,8)
		turn(top,[-.11,radius,.036,radius],"flat",BRASS,8)
	turn(Vector3.ZERO,[18.1,.08,19.5,.08,19.87,.01],"flat",GOLD)
	turn(Vector3.ZERO,[7.8,2.61,8.32,2.61],"dressed",Color.WHITE,8)
	turn(Vector3.ZERO,[8.32,1.08,8.82,.81,10.38,.67,10.57,.14],"emit",Color(.94,.47,.12),10)
	turn(Vector3.ZERO,[.01,.42,.3,.44,.49,.23,1.3,.19,1.41,.34,1.42,.005],"dressed",Color.WHITE,8)
	wall(Vector3.UP*.58,Vector3(.64,1.57,.64))
	bell = origin + Vector3.UP*1.72
	turn(Vector3.ZERO,[1.48,.42,1.55,.43,1.68,.287,2.08,.227,2.21,.04,5.41,.033],"flat",BRASS,12)
	_light(origin+Vector3(0,3.8,1.4),32.)
	_light(origin+Vector3(0,9.3,.16),29.)
	_effect(origin+Vector3(0,9.1,1.),2.3,false)
	_brazier(origin+Vector3(2.42,-.07,5.16),true)
	for side: int in [-1,1]:
		place(origin+Vector3(side*3.15,-.28,5.46))
		_banner(4.1,TEAL)
	place(origin)
	for i: int in 4:
		_tree(origin+Vector3(-8.-i*4.,-.43,-rng.randf_range(1.,9.)),rng.randf_range(9.,14.))

func _banner(height: float, color: Color) -> void:
	beam(Vector3.DOWN*.43,Vector3.UP*(height+.55),.11)
	beam(Vector3(-.72,height,0),Vector3(.72,height,0),.076)
	turn(Vector3.UP*height,[.11,.105,.36,.17,.81,.01],"flat",BRASS,6)
	var at: Vector3 = Vector3.UP*(height-1.15)
	box(at,Vector3(1.09,2.23,.044),"flat",color)
	for side: int in [-1,1]:
		box(at+Vector3(.474*side,0,0),Vector3(.036,2.17,.056),"flat",BRASS)
		for y: float in [-1.,1.]:
			beam(at+Vector3(.33*side,0,.045),at+Vector3(0,.52*y,.045),.065,"flat",GOLD)
	box(at+Vector3(0,0,.04),Vector3(.24,.24,.055),"flat",GOLD,Basis(Vector3.BACK,PI/4.))

func _tree(p: Vector3, height: float) -> void:
	place(p)
	turn(Vector3.ZERO,[-1.3,.35,height*.66,.14,height,.003],"bark",Color.WHITE,7)
	wall(Vector3.UP*1.6,Vector3(.42,5.,.42))
	for i: int in 43:
		var y: float = rng.randf_range(.28,.99)
		var angle: float = rng.randf_range(0.,TAU)
		var v: Vector3 = Vector3(cos(angle),0,sin(angle))
		var reach: float = (1.-y)*height*.32+.25
		var side: Vector3 = v.cross(Vector3.UP)*reach*.8
		var mid: Vector3 = Vector3.UP*height*y + v*reach*.52
		var fall: Vector3 = Vector3.UP*reach*.64-v*reach*.32
		quad(mid-side+fall,mid+side+fall,mid+side-fall,mid-side-fall,"leafmass",Color(.49,.69,.66))

func _yard() -> void:
	# Short rows follow the slope west of the market, with a split fence to the north.
	var origin: Vector3 = Vector3(75.8,38.2,109.)
	for i: int in 24:
		var x: float = (i%6-2.5)*2.
		var z: float = (int(i/6.)-1.5)*3.
		if i in [3,8,14,15,20]:
			continue
		var foot: Vector3 = origin+Vector3(x,0,z)
		foot.y = _ground(foot)
		place(foot,rng.randf_range(-.26,.26))
		var h: float = rng.randf_range(.65,1.17)
		var lean: Basis = Basis(Vector3.BACK,rng.randf_range(-.14,.14))
		if i%3==0:
			box(Vector3.UP*h*.41,Vector3(.18,h*1.4,.19),"dressed",Color.WHITE,lean)
			box(Vector3.UP*h*.77,Vector3(.77,.15,.16),"dressed",Color.WHITE,lean)
		else:
			box(Vector3.UP*h*.37,Vector3(.57,h*1.17,.18),"dressed",Color.WHITE,lean)
			box(Vector3.UP*h*.92,Vector3(.45,.23,.166),"dressed",Color.WHITE,lean)
			for k: int in 3:
				box(Vector3(0,h*.74-k*.07,.094),Vector3(.28-k*.04,.025,.02),"flat",BLACK)
		wall(Vector3.UP*.41,Vector3(.4,h,.19))
		_grass(Vector3.ZERO,7)
	for z: float in [102.,116.]:
		var prev: Vector3
		place(Vector3.ZERO)
		for i: int in 9:
			var p: Vector3 = Vector3(68.+i*1.96,0,z)
			p.y = _ground(p)
			beam(p-Vector3.UP*.34,p+Vector3.UP*1.24,.14)
			if i>0 and i not in [3,6]:
				for y: float in [.41,.94]:
					beam(prev+Vector3.UP*y,p+Vector3.UP*y,.097)
			prev = p
	var flame: Vector3 = Vector3(77.8,0,109.)
	flame.y = _ground(flame)
	_brazier(flame,true)
	for i: int in 10:
		var p: Vector3 = Vector3(67.+rng.randf_range(-2.,2.),0,99.+i*2.18)
		p.y = _ground(p)
		_tree(p,rng.randf_range(7.,13.))

func _ground(p: Vector3) -> float:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(Vector3(p.x,56,p.z),Vector3(p.x,-2,p.z))
	query.exclude = [body.get_rid()]
	var hit: Dictionary = WardRays.cast(scene,query)
	return hit.position.y if not hit.is_empty() else p.y

func _grass(p: Vector3, count: int) -> void:
	for i: int in count:
		var angle: float = rng.randf_range(0.,TAU)
		var v: Vector3 = Vector3(cos(angle),0,sin(angle))
		var mid: Vector3 = p + v*rng.randf_range(.18,.75)
		var h: Vector3 = Vector3.UP*rng.randf_range(.25,.68)
		var w: Vector3 = v.cross(Vector3.UP)*h.y*.88
		quad(mid-w+h,mid+w+h,mid+w-h*.25,mid-w-h*.25,"fern" if i%4==0 else "grass",Color.WHITE)

func _street() -> void:
	for side: int in [-1,1]:
		for i: int in 4:
			var p: Vector3 = Vector3(94.5+side*(8.+rng.randf_range(0.,2.)),0,105.+i*4.3)
			if side<0 and i in [1,3]:
				continue
			p.y = _ground(p)
			_tree(p,rng.randf_range(7.,12.))
			_grass(Vector3.ZERO,15)
	for i: int in 70:
		var p: Vector3 = Vector3(rng.randf_range(69.,107.),0,rng.randf_range(101.,121.))
		if absf(p.x-94.)<6.9 or p.x>101. or (p.z>118. and p.x>83.):
			continue
		p.y = _ground(p)
		place(p)
		_grass(Vector3.ZERO,8)
	# Draped lines lead the eye up the street. Each line is a chain of short lengths.
	for line: int in 3:
		place(Vector3(94.45,39.28,115.5-line*5.2),ANGLE)
		for side: int in [-1,1]:
			var x: float = side*3.62
			beam(Vector3(x,-.75,0),Vector3(x,4.52,0),.13)
			turn(Vector3(x,4.5,0),[-.1,.14,.12,.14,.47,.007],"flat",BRASS)
			wall(Vector3(x,1.37,0),Vector3(.16,4.14,.16))
		var last: Vector3
		for i: int in 17:
			var x: float = (i-8)*.453
			var p: Vector3 = Vector3(x,3.48+.071*x*x,0)
			if i>0:
				beam(last,p,.027,"flat",BLACK)
				if i == (11 if line == 1 else 5):
					var drop: float = .52 + .16 * line
					beam(p,p-Vector3.UP*drop,.025,"flat",IRON)
					_lamp(p-Vector3.UP*(drop+.29))
			last = p

func _stairs() -> void:
	# Leave the smooth collision ramp under the treads for uninterrupted movement.
	place(Vector3(93.7,0,106.24))
	for i: int in 14:
		var z: float = -.32*i
		var h: float = _ground(frame*Vector3(0,0,z-.13))+.056
		for j: int in 4:
			var x: float = (j-1.5)*.88
			var stone_tint: Color = Color.WHITE*rng.randf_range(.74,1.)
			box(Vector3(x,h-.178,z),Vector3(.874,.355,.32),"dressed",stone_tint)
			box(Vector3(x,h-.03,z+.144),Vector3(.874,.063,.071),"dressed")
		for side: int in [-1,1]:
			var edge: Vector3 = Vector3(side*1.95,h,z)
			box(edge-Vector3.UP*.13,Vector3(.39,.73,.318),"rubble_kept")
			box(edge+Vector3.UP*.27,Vector3(.44,.082,.318),"dressed")
			if i in [0,13]:
				turn(edge,[.1,.25,.68,.235,.77,.32,.88,.32,.89,.002],"dressed",Color.WHITE,8)
				wall(edge+Vector3.UP*.34,Vector3(.51,1.18,.5))
				_lamp(edge+Vector3.UP*1.13,i==0)
				if i==0:
					_grass(edge+Vector3.BACK*.3,8)

# Fix panes to the actual fronts of the houses, including those rotated on a lane.
func _windows() -> void:
	for z: float in [96.,98.4,121.,123.,137.,139.]:
		for side: int in [-1,1]:
			var y: float = 43.45 if z<115 else (39.51 if z<130 else 34.97)
			var start: Vector3 = Vector3(94.,y,z)
			var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(start,start+Vector3.RIGHT*side*9.)
			ray.exclude = [body.get_rid()]
			var hit: Dictionary = WardRays.cast(scene,ray)
			if hit.is_empty() or absf(hit.normal.x)<.72:
				continue
			place(hit.position,atan2(hit.normal.x,hit.normal.z))
			box(Vector3(0,0,.066),Vector3(1.08,1.57,.14),"timber")
			box(Vector3(0,0,.15),Vector3(.82,1.25,.04),"emit",Color(.91,.42,.12))
			for x: float in [-.27,0.,.27]:
				box(Vector3(x,0,.194),Vector3(.033,1.35,.052),"timber")
			for h: float in [-.3,.28]:
				box(Vector3(0,h,.185),Vector3(.92,.053,.055),"timber")
			box(Vector3(0,-.8,.15),Vector3(1.36,.16,.37),"dressed")
			_effect(frame*Vector3(0,0,.25),1.,false)
			if z<98 and light_count<lights.size():
				_light(frame*Vector3(0,.15,.54),5.)
			for x: float in [-.6,.64]:
				quad(Vector3(x-.36,1.41,.2), Vector3(x+.36,1.41,.2),
						Vector3(x+.36,.18,.2),Vector3(x-.36,.18,.2),"ivyfree",Color.WHITE)

## Roadside well, a roofed windlass set downhill from the crossing.
func _well() -> void:
	place(Vector3(94.5,35.45,130.56))
	turn(Vector3.ZERO,[-.62,1.08,-.05,1.1,.09,1.12,.14,.94,.78,.94,.8,.82],"rubble_kept",Color.WHITE,16)
	turn(Vector3.ZERO,[.48,.01,.48,.86],"flat",Color(.05,.17,.22),16)
	wall(Vector3.UP*.15,Vector3(1.69,1.39,1.69))
	for i: int in 16:
		var theta: float = TAU*i/16.
		var dir: Vector3 = Vector3(sin(theta),0,cos(theta))
		box(dir*.89+Vector3.UP*.86,Vector3(.34,.18,.32),"dressed",CREAM,Basis(Vector3.UP,theta))
	for side: int in [-1,1]:
		var x: float = 1.07*side
		beam(Vector3(x,-.34,0),Vector3(x,3.54,0),.2)
		wall(Vector3(x,1.4,0),Vector3(.24,3.6,.24))
		beam(Vector3(x,2.52,0),Vector3(x*.34,3.34,0),.135)
		for y: float in [1.01,2.16,3.17]:
			box(Vector3(x,y,0),Vector3(.236,.089,.236),"flat",BRASS)
		var roof: Basis = Basis(Vector3.RIGHT,side*.67)
		box(Vector3(0,3.11,.57*side),Vector3(3.21,.17,1.52),"roof_slab",Color(.54,.91,.89),roof)
		beam(Vector3(-1.63,2.62,side*1.16),Vector3(1.63,2.62,side*1.16),.14)
		beam(Vector3(x,2.66,-1.13),Vector3(x,2.66,1.13),.14)
		_lamp(Vector3(x,2.29,-.92))
		_grass(Vector3(x,0,0),15)
	beam(Vector3(-1.64,3.6,0),Vector3(1.64,3.6,0),.135,"flat",BRASS)
	beam(Vector3(-1.43,2,0),Vector3(1.43,2,0),.143)
	beam(Vector3(1.43,2,0),Vector3(1.43,1.58,-.3),.08,"flat",IRON)
	beam(Vector3(1.43,1.58,-.3),Vector3(1.82,1.58,-.3),.08)
	for i: int in 12:
		box(Vector3((i-6)*.045,2,0),Vector3(.04,.21,.21),"flat",CREAM,Basis(Vector3.RIGHT,i*.3))
	beam(Vector3(0,2,0),Vector3(0,1.45,-.66),.039,"flat",CREAM)
	turn(Vector3(0,.96,-.66),[0,.21,.37,.26,.38,.229,.08,.19],"timber",Color.WHITE,10)
	for side: int in [-1,1]:
		beam(Vector3(.24*side,1.26,-.66),Vector3(0,1.45,-.66),.023,"flat",IRON)
	turn(Vector3(0,1.25,-.66),[0,.26,.06,.265],"flat",BRASS,10)
	well = frame*Vector3(0,1.17,-.94)
	jewel = _effect(well,.53,false)
	(jewel.get_child(0).mesh.material as ShaderMaterial).set_shader_parameter("hue",Vector3(.27,.96,1.))
	var ring: RefCounted = LanternCraft.new(jewel)
	for i: int in 12:
		var t: float = TAU*i/12.
		ring.beam(Vector3(sin(t),cos(t),0)*.087,Vector3(sin(t+TAU/12.),cos(t+TAU/12.),0)*.087,.014,"emit",Color(.66,.93,1.))
	ring.finish(jewel,_material)

func _coffer(at: Vector3, yaw: float, key: String) -> void:
	at.y = _ground(at)
	var coffer: LanternCoffer = LanternCoffer.new(scene,at,yaw,key,_material)
	coffer.glint = _effect(coffer.latch,.79,false)
	chests.append(coffer)

func sync_chests(claimed: Array[String], instant: bool = false) -> void:
	for chest: LanternCoffer in chests:
		chest.show_claimed(chest.source in claimed,instant)
