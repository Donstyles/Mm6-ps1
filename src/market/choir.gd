## Orra, the glass cantor. Her pipes unfold as she fixes the next note in space.
class_name LanternChoir
extends LanternKeeper

const GOLD: Color = Color("e1ac55")
const PEARL: Color = Color("e9eddf")
const BLUE: Color = Color("376880")
const NAVY: Color = Color("1d223d")
const LIGHT: Color = Color("7ffff5")
var fans: Array[Node3D] = []
var sleeves: Array[Node3D] = []
var halo := Node3D.new()
var phase: int = 0
var note: bool = false
var echo := Node3D.new()

func _model(material: Callable) -> void:
	# Three overlapping folds flare into an eight-pointed hem.
	turn(Vector3.ZERO,[.23,.69,.78,.45,1.39,.242,1.77,.421,1.92,.31,2.01,.115],"flat",NAVY,16,.82)
	turn(Vector3.ZERO,[.44,.634,.98,.438,1.39,.26,1.66,.416,1.77,.454],"flat",BLUE,16,.82)
	for i: int in 16:
		var theta: float = i*TAU/16.
		var arm := Vector3(sin(theta),0,.81*cos(theta))
		var left := Vector3(sin(theta-.19),0,.81*cos(theta-.19))
		var right := Vector3(sin(theta+.19),0,.81*cos(theta+.19))
		var top := arm*.27+Vector3.UP*1.38
		var point := arm*.76+Vector3.UP*(.14 if i%2==0 else .34)
		var a := left*.621+Vector3.UP*.56
		var b := right*.621+Vector3.UP*.56
		quad(top,a,point,b,"flat",PEARL if i%2==0 else BLUE)
		beam(top,a,.017,"flat",GOLD)
		beam(a,point,.027,"flat",GOLD)
		beam(b,point,.027,"flat",GOLD)
		turn(point,[-.096,.008,-.03,.047,.03,.013],"emit",LIGHT,6)
	turn(Vector3.ZERO,[1.27,.33,1.34,.3,1.47,.322],"flat",GOLD,12,.84)
	turn(Vector3.ZERO,[1.83,.493,1.92,.41,2.,.18],"flat",PEARL,12,.82)
	turn(Vector3.ZERO,[1.94,.121,2.18,.104],"flat",GOLD,10)
	# Porcelain mask, hood, crest and a pair of articulated chimes.
	turn(Vector3.ZERO,[2.02,.16,2.28,.306,2.54,.244,2.81,.02],"flat",NAVY,12)
	turn(Vector3(0,2.31,.181),[-.227,.02,-.113,.159,.057,.207,.19,.16,.28,.012],"flat",PEARL,10,.75)
	beam(Vector3(0,2.4,.336),Vector3(0,2.23,.35),.028,"flat",GOLD)
	for s: int in [-1,1]:
		var inner := Vector3(s*.039,2.3,.332)
		var outer := Vector3(s*.17,2.365,.279)
		beam(inner,outer,.051,"flat",NAVY)
		beam(inner+Vector3.BACK*.024,outer+Vector3.BACK*.019,.018,"emit",LIGHT)
		beam(Vector3(0,2.45,.34),Vector3(s*.28,2.6,.208),.05,"flat",GOLD)
		beam(Vector3(s*.24,2.54,.21),Vector3(s*.405,2.96,.14),.036,"flat",GOLD)
		var temple := Vector3(s*.278,2.34,.08)
		turn(temple,[-.37,.032,-.28,.098,-.2,.03,.12,.099,.23,.015],"flat",GOLD,8)
		turn(temple,[-.3,.107,-.27,.107],"emit",LIGHT,8)
		for j: int in 3:
			beam(Vector3(s*.394,1.85,.18),Vector3(0,1.38+.12*j,.34),.023,"flat",GOLD)
		box(Vector3(s*.41,1.831,.17),Vector3(.158,.158,.092),"flat",GOLD,Basis(Vector3.BACK,PI/4))
		_arm(s,material)
		_fan(s,material)
	box(Vector3(0,1.61,.39),Vector3(.216,.216,.063),"flat",GOLD,Basis(Vector3.BACK,PI/4))
	box(Vector3(0,1.61,.439),Vector3(.148,.148,.055),"emit",LIGHT,Basis(Vector3.BACK,PI/4))
	finish(root,material)
	root.add_child(halo)
	halo.position = Vector3(0,2.34,-.48)
	for i: int in 32:
		var a := Vector3(sin(i*TAU/32.),cos(i*TAU/32.),0)
		var b := Vector3(sin((i+1)*TAU/32.),cos((i+1)*TAU/32.),0)
		beam(a*.785,b*.785,.038,"flat",GOLD)
		beam(a*.715,b*.715,.015,"emit",tint)
		beam(a*.79,a*(1.025 if i%4==0 else .85),.022,"flat",GOLD)
		if i%4==0:
			box(a*.954,Vector3(.11,.11,.08),"emit",LIGHT,Basis(Vector3.BACK,PI/4))
	finish(halo,material)
	root.get_parent().add_child(echo)
	for i: int in 12:
		var a := Vector3(sin(i*TAU/12.),0,cos(i*TAU/12.))
		turn(a*stats.note_radius,[.02,.036,.16,.094,.66,.015],"emit",Color("ffa54c"),5)
	finish(echo,material)

func _arm(s: int, material: Callable) -> void:
	# Flush the torso batch before building the moving limbs.
	finish(root,material)
	var limb := Node3D.new()
	sleeves.append(limb)
	root.add_child(limb)
	limb.position = Vector3(s*.41,1.81,0)
	var elbow := Vector3(s*.23,-.387,.12)
	var palm := Vector3(s*.391,-.278,.439)
	turn(Vector3.ZERO,[-.24,.245,-.105,.279,.066,.213,.171,.025],"flat",BLUE,8)
	turn(Vector3.ZERO,[-.207,.265,-.157,.279],"flat",GOLD,8)
	beam(Vector3.ZERO,elbow,.187,"flat",PEARL)
	beam(elbow,palm,.14,"flat",GOLD)
	beam(elbow,elbow.lerp(palm,.7),.174,"flat",BLUE)
	turn(palm,[-.092,.074,.08,.063,.099,.012],"flat",PEARL,6)
	if s<0:
		for i: int in 4:
			var start := palm+Vector3((i-1.5)*.032,0,.03)
			beam(start,start+Vector3((i-1.5)*.028,.105,.112),.031,"flat",PEARL)
		box(palm+Vector3.UP*.262,Vector3(.183,.183,.183),"emit",tint,Basis(Vector3.BACK,PI/4))
	finish(limb,material)
	if s<0: return
	weapon = Node3D.new()
	limb.add_child(weapon)
	weapon.position = palm
	beam(Vector3.DOWN*1.15,Vector3.UP*.79,.058,"flat",GOLD)
	for side: int in [-1,1]:
		var prong := Vector3(side*.214,.96,0)
		beam(Vector3.UP*.713,prong,.066,"flat",GOLD)
		beam(prong,prong+Vector3(0,.667,0),.059,"flat",PEARL)
		beam(prong+Vector3.UP*.626,prong+Vector3.UP*.764,.046,"emit",LIGHT)
	turn(Vector3.ZERO,[.83,.017,1.203,.107,1.525,.007],"emit",LIGHT,6)
	finish(weapon,material)

func _fan(s: int, material: Callable) -> void:
	var fan := Node3D.new()
	root.add_child(fan)
	fans.append(fan)
	fan.position = Vector3(.28*s,1.59,-.34)
	# Twin ranks of tuned pipes, swept out from the shoulder blades.
	for i: int in 7:
		var axis := Vector3(s*sin(.58+i*.219),cos(.58+i*.219),-.13).normalized()
		var base := axis*.39
		var tip := axis*(1.774-.12*i)
		beam(base,tip,.126,"flat",BLUE)
		beam(base.lerp(tip,.72),tip,.103,"flat",PEARL)
		beam(tip,tip+axis*.066,.153,"flat",GOLD)
		beam(tip+axis*.066,tip+axis*.19,.073,"emit",tint)
		beam(base.lerp(tip,.42),base.lerp(tip,.49),.143,"flat",GOLD)
		if i>0:
			beam(base,base+Vector3(s*.02,-.28,0),.019,"flat",GOLD)
	finish(fan,material)

func reset(defeated: bool) -> void:
	super(defeated)
	phase = 0
	note = false
	echo.visible = false
	root.rotation = Vector3(0,-PI*.5,0)
	_pose(0.,0.)

func hurt(amount: int) -> void:
	super(amount)
	if hp==0: echo.visible = false

func _pose(time: float, intensity: float) -> void:
	var breath := sin(time*2.7)
	root.rotation.z = flash*.76
	root.position.y = home.y+.095+breath*.076+intensity*.15
	halo.rotation.z = time*.17+intensity*.54
	for i: int in 2:
		var s: float = -1. if i==0 else 1.
		fans[i].rotation.z = s*(-.27+intensity*.54+breath*.049)
		fans[i].rotation.y = s*(.27-.18*intensity)
		sleeves[i].rotation.z = s*(.07+intensity*.72+breath*.043)
		sleeves[i].rotation.x = -.35*intensity
	weapon.rotation.z = -sleeves[1].rotation.z+.21*sin(time*1.52)
	weapon.rotation.x = intensity*.62

func threatened(foot: Vector3) -> bool:
	var radius: float = stats.note_radius if note else stats.reach
	return Vector2(foot.x-mark.x,foot.z-mark.z).length()<radius

func tick(dt: float, foot: Vector3, time: float) -> int:
	if hp<=0: return 0
	flash = maxf(0.,flash-dt)
	var delta := foot-root.position
	delta.y = 0.
	if winding>0.:
		winding = maxf(0.,winding-dt)
		var wind: float = stats.note_wind if note else stats.wind
		_pose(time,1.-winding/wind)
		echo.rotation.y = time*1.58
		echo.scale.y = 1.+(1.-winding/wind)*1.8
		if winding>0.: return 0
		ring.visible = false
		echo.visible = false
		wait = stats.rest
		return int(stats.note_hit if note else stats.hit) if threatened(foot) else 0
	wait = maxf(0.,wait-dt)
	_pose(time,smoothstep(stats.rest-.43,stats.rest,wait))
	root.rotation.y = atan2(delta.x,delta.z)
	var next_note: bool = phase%2==0
	var reach: float = stats.note_range if next_note else stats.reach*.62
	if delta.length()>reach:
		root.position += delta.normalized()*stats.speed*dt
	elif wait<=0.:
		note = next_note
		phase += 1
		mark = foot if note else root.position
		mark.y = home.y
		var radius: float = stats.note_radius if note else stats.reach
		winding = stats.note_wind if note else stats.wind
		ring.position = mark+Vector3.UP*.075
		ring.scale = Vector3(radius,.08,radius)
		ring.visible = true
		echo.position = mark
		echo.visible = note
	return 0
