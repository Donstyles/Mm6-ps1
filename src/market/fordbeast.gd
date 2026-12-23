## Immovable keeper of the drowned ford. Faces local +Z, west from the gate.
class_name LanternFordbeast
extends LanternKeeper

const DATA := {"name":"Fordbeast","health":900,"armor":30,"height":1.66,"tint":"fdab54",
	"sweep":{"wind":1.6,"reach":4.5,"low":48,"high":64,"rest":2.6,"open":1.2},
	"stamp":{"wind":2.,"reach":10.,"low":20,"high":28,"rest":3.,"open":1.5}}
const CLAY := Color("75442c")
const DARK := Color("261c32")
const BRASS := Color("cf8034")
const BONE := Color("ffdda5")
const REED := Color("355e52")
const MOSS := Color("629258")
const AMBER := Color("ff9632")
const MINT := Color("4ccad1")
const RAD := 70.*PI/180.
var chest := Node3D.new()
var mask := Node3D.new()
var throat := Node3D.new()
var feet: Array[Node3D] = []
var sector := Node3D.new()
var wave := Node3D.new()
var stamp := false
var phase := 0
var rest_stamp := 0.
var open := 0.
var impact := 0.
var act: Dictionary = {}
var yaw := -PI*.5

func _model(mat: Callable) -> void:
	root.add_child(chest)
	chest.add_child(mask)
	mask.add_child(throat)
	wall(Vector3.UP*1.52,Vector3(3.36,3.04,3.31))
	turn(Vector3.ZERO,[.039,1.52,.044,.002],"flat",DARK,16,1.18)
	finish(root,mat)
	# Massive mud shell with overlapping shingles and three reed beds.
	turn(Vector3.ZERO,[-.94,.27,-.63,1.09,.09,1.34,.72,1.09,1.14,.28],"rock",CLAY,12,1.09)
	turn(Vector3.ZERO,[.19,1.41,.4,1.43,.93,1.21,1.36,.74,1.49,.01],"flat",REED,12,1.04)
	for i: int in 60:
		var r := sqrt((i+.5)/60.)
		var p := Vector3(sin(i*2.39)*r*1.28,1.35-.76*r*r,cos(i*2.39)*r*1.33)
		turn(p,[-.25,.25,.079,.32,.271,.067,.29,.01],"rock",MOSS.lerp(REED,rng.randf()),6)
		if i%6==0:
			for j: int in [-1,0,1]:
				var tip := p+Vector3(j*.082,.28+rng.randf_range(.15,.55),-.097)
				beam(p,tip,.023,"flat",MOSS)
				turn(tip,[-.11,.037,.089,.048,.12,.005],"flat",BRASS,6)
	for s: int in [-1,1]:
		for i: int in 5:
			var p := Vector3(s*1.11,.53,.74-i*.36)
			var tip := p+Vector3(.34*s,-.62-.32*sin(i*.91),-.21)
			beam(p,tip,.29,"flat",BRASS if i%2 else CLAY)
			beam(tip,tip+Vector3(0,-.157,0),.21,"flat",BONE)
	finish(chest,mat)
	# Hinged jaw and two broad sweeping tusks.
	turn(Vector3.ZERO,[-.48,.41,-.16,.94,.33,1.01,.67,.67,.81,.005],"flat",CLAY,10,.89)
	turn(Vector3(0,-.131,.54),[-.23,.47,.12,.739,.41,.33,.46,.005],"flat",DARK,10,.64)
	turn(Vector3(0,-.437,.42),[-.131,.32,-.047,.72,.07,.61,.09,.005],"flat",DARK,10,.69)
	for s: int in [-1,1]:
		var eye := Vector3(s*.514,.301,.695)
		turn(eye,[-.113,.036,-.018,.162,.133,.19,.16,.03],"emit",AMBER,8,.61)
		box(eye+Vector3(0,.026,.098),Vector3(.046,.186,.033),"flat",DARK)
		beam(eye+Vector3(-s*.236,.076,.01),eye+Vector3(s*.419,.301,-.18),.164,"flat",BRASS)
		turn(Vector3(s*.232,.021,.976),[-.061,.012,.05,.106,.114,.023],"emit",AMBER,8)
		for j: int in 4:
			var p := Vector3(s*(.161+.129*j),-.281,1.-j*.037)
			turn(p,[-.167,.007,.02,.062],"flat",BONE,6)
		var base := Vector3(s*.63,-.134,.363)
		for j: int in 8:
			var end := base+Vector3(s*(.225-j*.026),-.108+j*.061,.209-j*.039)
			beam(base,end,.335-j*.041,"flat",BONE if j>1 else BRASS)
			base = end
		for j: int in 3:
			var tip := Vector3(s*(.78+j*.16),.968-j*.148,.29)
			beam(Vector3(s*.417,.24,.14),tip,.107,"flat",REED)
			turn(tip,[-.069,.08,.019,.106,.26,.004],"emit",MINT,6)
	box(Vector3(0,.532,.716),Vector3(.35,.35,.17),"flat",BRASS,Basis(Vector3.BACK,PI/4))
	box(Vector3(0,.532,.826),Vector3(.183,.183,.092),"emit",MINT,Basis(Vector3.BACK,PI/4))
	finish(mask,mat)
	turn(Vector3.ZERO,[-.294,.075,-.152,.49,.079,.729,.19,.42,.196,.01],"flat",CLAY,10,.67)
	turn(Vector3.ZERO,[.09,.487,.18,.52,.201,.01],"emit",AMBER,9,.72)
	for i: int in 5:
		box(Vector3(0,-.29-i*.1,.16),Vector3(.536-i*.081,.068,.14),"emit",AMBER)
	finish(throat,mat)
	for z: int in [-1,1]:
		for s: int in [-1,1]:
			var foot := Node3D.new()
			root.add_child(foot)
			feet.append(foot)
			foot.position = Vector3(s*.84,0,z*.85)
			var knee := Vector3(s*.378,.729,.107)
			beam(Vector3(0,1.52,0),knee,.637,"rock",CLAY)
			beam(knee,Vector3(0,.18,.18),.54,"flat",CLAY)
			turn(knee,[-.14,.398,-.05,.389,.038,.34],"flat",BRASS,8)
			turn(Vector3(0,0,.259),[0,.411,.22,.461,.36,.25,.45,.001],"rock",DARK,9)
			for j: int in [-1,0,1]:
				beam(Vector3(j*.174,.171,.57),Vector3(j*.253,.066,.829),.138,"flat",BONE)
			finish(foot,mat)
	root.add_child(sector)
	root.add_child(wave)
	for i: int in 52:
		var a := lerpf(-RAD,RAD,float(i)/52.)
		var b := lerpf(-RAD,RAD,float(i+1)/52.)
		var axis := Vector3(sin(a),0,cos(a))
		var next := Vector3(sin(b),0,cos(b))
		beam(axis*4.5,next*4.5,.109,"emit",AMBER)
		if i%4==0: beam(axis*2.1,axis*4.5,.046,"emit",AMBER)
	finish(sector,mat)
	for i: int in 80:
		var a := TAU*i/80.
		var b := TAU*(i+1)/80.
		beam(Vector3(sin(a),0,cos(a)),Vector3(sin(b),0,cos(b)),.024,"emit",MINT)
	finish(wave,mat)

func cancel() -> void:
	winding = 0.
	impact = 0.
	open = 0.
	wait = 0.
	sector.visible = false
	ring.visible = false
	wave.visible = false
	_pose(0.)

func reset(defeated: bool) -> void:
	super(defeated)
	body.collision_layer = 0 if defeated else 1
	phase = 0
	rest_stamp = 0.
	stamp = false
	root.rotation.y = -PI*.5
	yaw = root.rotation.y
	cancel()

func hurt(amount: int) -> void:
	super(amount)
	if hp==0:
		body.collision_layer = 0
		cancel()

func absorb(amount: int) -> int:
	if open>0.: return amount
	return maxi(roundi(amount*.125),amount-int(DATA.armor))

func hits_all() -> bool:
	return stamp

func threatened(foot: Vector3) -> bool:
	var ray := foot-home
	ray.y = 0.
	if stamp: return ray.length()<=DATA.stamp.reach
	return ray.length()<=DATA.sweep.reach and ray.normalized().dot(Vector3(sin(yaw),0,cos(yaw)))>=cos(RAD)

func _pose(time: float) -> void:
	var load: float = smoothstep(0.,1.,1.-winding/act.wind) if winding>0. else 0.
	var swing := sin(PI*smoothstep(0.,.48,impact))
	var breath := .05*sin(2.6*time)
	var hurt_pose := .186 if hp*4<=DATA.health else .099 if hp*10<=DATA.health*6 else 0.
	chest.position.y = 1.418+breath-hurt_pose
	chest.rotation.x = (-load*.48 if stamp else 0.)+swing*.139
	mask.position = Vector3(0,.116,1.04)
	mask.rotation.y = load*1.23-swing*1.19 if not stamp else 0.
	mask.rotation.x = .169-load*.47-open*.29+flash
	throat.position = Vector3(0,-.53-.36*minf(1.,open*3.),.46)
	throat.visible = true
	for i: int in 4:
		feet[i].position.y = load*.959 if i>1 and stamp else 0.
	sector.rotation.y = yaw-root.rotation.y
	sector.position.y = .088
	wave.visible = stamp and (winding>0. or impact>0.)
	if wave.visible:
		var r := 1.4+8.6*(load if winding>0. else 1.-impact/.48)
		wave.scale = Vector3(r,2.,r)
		wave.position.y = .126

func tick(dt: float, foot: Vector3, time: float) -> int:
	rest_stamp = maxf(0.,rest_stamp-dt)
	flash = maxf(0.,flash-dt)
	wait = maxf(0.,wait-dt)
	impact = maxf(0.,impact-dt)
	open = maxf(0.,open-dt)
	var ray := foot-home
	ray.y = 0.
	var gap := ray.length()
	if wait<=0. and winding<=0. and gap<=8.9 and (gap<=4.2 or rest_stamp<=0.):
		stamp = gap>4.2
		act = DATA.stamp if stamp else DATA.sweep
		phase += 1
		winding = act.wind
		yaw = atan2(ray.x,ray.z)
		sector.visible = not stamp
		ring.visible = stamp
		ring.position = home+Vector3.UP*.096
		ring.scale = Vector3(10.,1.,10.)
		if stamp: rest_stamp = 6.
	if winding>.5 and not stamp:
		yaw = rotate_toward(yaw,atan2(ray.x,ray.z),deg_to_rad(40.)*dt)
	if winding>0.:
		winding = maxf(0.,winding-dt)
		if winding<=0.:
			sector.visible = false
			ring.visible = false
			impact = .48
			open = act.open
			var hit := threatened(foot)
			wait = act.rest*(1. if hit else 1.5)
			_pose(time)
			return rng.randi_range(int(act.low),int(act.high)) if hit else 0
	_pose(time)
	return 0
