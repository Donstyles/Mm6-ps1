## Quarry pack. A tell tracks the party briefly, then fixes a line in space.
class_name LanternBeast
extends LanternKeeper

const LOW := Vector3(389,10,22.)
const HIGH := Vector3(411,10,50.)
var actor: LanternQuarryBody
var trail := Node3D.new()
var pebble := Node3D.new()
var shadow := Node3D.new()
var awake: bool
var move := ""
var act: Dictionary = {}
var direction := Vector3.FORWARD
var origin: Vector3
var travelled := 0.
var flying := false
var leaping := false
var recovery := 0.
var recharge := 0.
var phase := 0
var effect := ""
var last: Vector3
var velocity: Vector3


func _model(material: Callable) -> void:
	actor = LanternQuarryBody.new(root,stats.id,material)
	root.get_parent().add_child(trail)
	box(Vector3(0,0,.5),Vector3(.059,.021,1.),"emit",tint)
	for s: int in [-1,1]:
		beam(Vector3(s*.039,0,.99),Vector3(s*.43,0,.82),.052,"emit",tint)
		box(Vector3(s*.42,0,.48),Vector3(.033,.023,.95),"emit",tint)
	finish(trail,material)
	root.get_parent().add_child(pebble)
	root.get_parent().add_child(shadow)
	if stats.id=="slinger":
		turn(Vector3.ZERO,[-.14,.02,-.07,.148,.068,.142,.159,.01],"emit",LanternQuarryBody.SKY,7)
		finish(pebble,material)
		turn(Vector3.ZERO,[0,.24,.005,.01],"flat",LanternQuarryBody.INK,8)
		finish(shadow,material)

func reset(defeated: bool) -> void:
	super(defeated)
	cancel()
	awake = false
	phase = 0
	wait = .31
	recharge = 0.
	recovery = 0.
	last = Vector3.INF
	root.rotation = Vector3(0,PI,0)
	move = ""
	actor.pose(0.,false,0.,0.)

func cancel() -> void:
	leaping = false
	flying = false
	winding = 0.
	trail.visible = false
	ring.visible = false
	shadow.visible = false
	pebble.visible = false

func condition() -> String:
	return effect

func hurt(amount: int) -> void:
	super(amount)
	awake = true
	if hp<=0: cancel()

func _begin(which: String, foot: Vector3) -> void:
	move = which
	act = stats[move]
	effect = act.carry
	winding = act.wind
	origin = root.position
	travelled = 0.
	phase += 1
	if move=="charge": recharge = 10.
	_aim(foot)

func _aim(foot: Vector3, dt: float = 0.) -> void:
	var target := foot
	if move=="shot":
		target += velocity.limit_length(6.)*(winding+origin.distance_to(foot)/22.)
	var ray := target-origin
	if not ray.is_zero_approx():
		var heading := atan2(ray.x,ray.z)
		root.rotation.y = rotate_toward(root.rotation.y,heading,deg_to_rad(act.turn)*dt) if dt>0. else heading
	direction = root.basis.z.normalized()
	var distance: float = maxf(.1,origin.distance_to(target)) if move=="shot" else act.lunge+act.reach
	mark = origin+direction*distance
	trail.position = origin+Vector3.UP*.074
	trail.rotation.y = root.rotation.y
	trail.scale.z = distance
	trail.visible = true
	ring.position = mark+Vector3.UP*.076
	ring.scale = Vector3.ONE*(.67 if move=="shot" else .85)
	ring.visible = true

func threatened(foot: Vector3) -> bool:
	var v := foot-origin
	v.y = 0.
	var along := direction.dot(v)
	if move=="shot":
		return along>=travelled and along<=30. and (v-direction*along).length()<.51
	if act.lunge>0.:
		return along>=travelled and along<=act.lunge+act.reach and (v-direction*along).length()<=.84
	return v.length()<=act.reach+.36 and (v.length()<.48 or direction.dot(v.normalized())>.63)

func _finish(hit: bool) -> int:
	cancel()
	wait = act.rest*(1. if hit or move=="shot" else 1.5)
	recovery = .32
	return rng.randi_range(int(act.low),int(act.high)) if hit else 0

func _hit(foot: Vector3) -> int:
	return _finish(threatened(foot))

func _release(foot: Vector3) -> int:
	if move=="shot":
		flying = true
		pebble.visible = true
		shadow.visible = true
		pebble.position = origin+Vector3.UP*1.28
		shadow.position = origin+Vector3.UP*.036
	elif act.lunge>0.:
		leaping = true
	else:
		return _hit(foot)
	return 0

func _shot(foot: Vector3, dt: float) -> int:
	var previous := origin+direction*travelled
	travelled += dt*22.
	var p := origin+direction*travelled
	pebble.position = p+Vector3.UP*1.28
	shadow.position = p+Vector3.UP*.036
	var closest := Geometry3D.get_closest_point_to_segment(foot,previous,p)
	if foot.distance_to(closest)<.51: return _finish(true)
	if travelled>=30. or p.z<20. or p.z>52. or absf(p.x-400.)>12.: return _finish(false)
	return 0

func tick(dt: float, foot: Vector3, _time: float) -> int:
	foot.y = home.y
	velocity = (foot-last)/dt if last.is_finite() and dt>0. else Vector3.ZERO
	last = foot
	var ray := foot-root.position
	var gap := ray.length()
	if gap<=stats.sight: awake = true
	flash = maxf(0.,flash-dt)
	root.rotation.z = flash*.91
	recovery = maxf(0.,recovery-dt)
	recharge = maxf(0.,recharge-dt)
	var loading: float = 1.-winding/act.wind if winding>0. else 0.
	var stride := awake and wait<=0. and not flying and winding<=0.
	actor.pose(dt,stride,loading,.9 if leaping else recovery*2.7)
	if not awake: return 0
	if flying: return _shot(foot,dt)
	if leaping:
		# Stop at contact even on a long frame. If the party steps aside
		# the attacker commits to the whole distance along its original line.
		var step := minf(act.lunge,travelled+act.lunge*dt/act.travel)
		var contact := (foot-origin).dot(direction)-float(act.reach)
		var hit := threatened(foot) and step>=contact
		travelled = maxf(travelled,contact) if hit else step
		root.position = (origin+direction*travelled).clamp(LOW,HIGH)
		if hit or travelled>=act.lunge: return _finish(hit)
		return 0
	if winding>0.:
		winding = maxf(0.,winding-dt)
		if winding>act.lock: _aim(foot,dt)
		if winding<=0.: return _release(foot)
		return 0
	wait = maxf(0.,wait-dt)
	if wait>0.:
		# Spring back to biting range after contact, keeping the small
		# creature visible over the party cards during its recovery.
		if move=="bite" and gap<2.65 and recovery>0.:
			var hop := minf(2.65-gap,dt*stats.speed)
			root.position = (root.position-ray.normalized()*hop).clamp(LOW,HIGH)
		return 0
	root.rotation.y = atan2(ray.x,ray.z)
	var walk := ray.normalized()
	match stats.id:
		"darter":
			if gap<3.12:
				_begin("bite",foot)
				return 0
		"slinger":
			if gap>=7. and gap<=18.:
				_begin("shot",foot)
				return 0
			if gap<1.34:
				_begin("club",foot)
				return 0
			if gap<7.:
				walk = -walk
				if (root.position+walk).clamp(LOW,HIGH).distance_to(root.position)<.31:
					walk = walk.cross(Vector3.UP)
		"plodder":
			if gap<1.88:
				_begin("smash",foot)
				return 0
			if gap>=5. and gap<=7. and recharge<=0.:
				_begin("charge",foot)
				return 0
	root.position = (root.position+walk*stats.speed*dt).clamp(LOW,HIGH)
	return 0
