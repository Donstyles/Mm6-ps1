## The cistern under the bell. One continuous crossing with two side courts.
extends "res://src/market/encounter.gd"

const BASE: Vector3 = Vector3(400,10,0)
const LIFT: Vector3 = BASE+Vector3(0,0,9)
const HEART: Vector3 = BASE+Vector3(0,0,-12)
var seals: int = 0
var finished: bool = false
const Hall = preload("res://src/market/hearthall.gd")
var hall: Hall
const Quarry = preload("res://src/market/quarry.gd")
const Beast = preload("res://src/market/beast.gd")
var quarry: Quarry
var pack: Array[Beast] = []
var digging := false
const Ford = preload("res://src/market/ford.gd")
const Fordbeast = preload("res://src/market/fordbeast.gd")
var ford: Ford
var sentinel: Fordbeast
var crossing := false
var beat: AudioStreamPlayer
var crystal: Node3D
var cue: AudioStreamPlayer

const Toll = preload("res://src/market/toll.gd")
const Choir = preload("res://src/market/choir.gd")
const Bower = preload("res://src/market/bower.gd")
var bower: Bower

func _silence() -> void:
	if is_instance_valid(cue):
		cue.stop()
		cue.queue_free()
	cue = null

func clear_effects() -> void:
	_stop_beat()
	_silence()
	super()

func pause_cue(paused: bool) -> void:
	if is_instance_valid(cue): cue.stream_paused = paused
	if is_instance_valid(beat): beat.stream_paused = paused

func _sing(game: Node, sound: String, pitch: float) -> void:
	_silence()
	cue = game._sound(sound,-10.)
	cue.pitch_scale = pitch

func assemble() -> void:
	bower = Bower.new(scene,self,Transform3D(Basis(Vector3.UP,-PI*.5),Bower.COURT),false)
	place(BASE)
	var defs: Array = JSON.parse_string(FileAccess.get_file_as_string("res://src/market/keepers.json"))
	# Load-bearing stone shell with an east-west crossing.
	_slab(Vector3(0,-.34,0),Vector3(62,.68,16))
	_slab(Vector3(0,-.34,10),Vector3(12,.68,4))
	_slab(Vector3(0,-.34,-11),Vector3(12,.68,6))
	_slab(Vector3(0,8.2,-1),Vector3(62,.5,26))
	_slab(Vector3(0,6.6,12.),Vector3(12,2.8,.52))
	for s: int in [-1,1]:
		_slab(Vector3(s*4.25,2.6,12.),Vector3(3.5,5.2,.52))
	_slab(Vector3(0,7.23,-14.),Vector3(12,1.56,.52))
	for s: int in [-1,1]:
		_slab(Vector3(s*4.29,3.24,-14.),Vector3(3.42,6.48,.52))
	for side: int in [-1,1]:
		var color: Color = RED if side<0 else TEAL
		_slab(Vector3(side*31,4,0),Vector3(.58,8,16))
		for s: int in [-1,1]:
			_slab(Vector3(side*18.5,4,s*8),Vector3(25,8,.58))
			_slab(Vector3(side*6,4,s*10.88),Vector3(.48,8,6))
			_slab(Vector3(side*11,4,s*5.2),Vector3(1.,8,5.75))
			for x: float in [5.,11.,17.,23.,29.]:
				var p: Vector3 = Vector3(x*side,0,s*(2.68 if x==11 else 6.43))
				_column(p)
				_lamp(p+Vector3(0,2.52,-s*.75),x in [5.,23.])
				beam(p+Vector3.UP*5.08,Vector3(p.x,7.88,0),.61,"dressed")
			for x: float in [8.,14.,20.,26.]:
				var pos: Vector3 = Vector3(x*side,3.8,s*7.58)
				box(pos,Vector3(2.42,5.6,.09),"cloth",color*1.6)
				for k: int in [-1,1]:
					beam(pos+Vector3(k,0,-s*.1),pos+Vector3(0,1.42,-s*.1),.072,"flat",BRASS)
					beam(pos+Vector3(k,0,-s*.1),pos+Vector3(0,-1.42,-s*.1),.072,"flat",BRASS)
				box(pos+Vector3(0,0,-s*.09),Vector3(.56,.56,.14),"emit",color,Basis(Vector3.BACK,PI/4))
		for x: float in [7.,18.,26.]:
			_light(BASE+Vector3(side*x,3.1,0),17.)
		for z: float in [-11.4,9.]:
			_column(Vector3(side*3.67,0,z))
			_lamp(Vector3(side*3.67,2.66,z+.64),false)
		# Twin brass lines set into the floor.
		for s: int in [-1,1]:
			box(Vector3(side*16,.009,s*1.64),Vector3(28,.015,.07),"flat",BRASS)
			box(Vector3(side*1.64,.009,s*6),Vector3(.07,.015,8.45),"flat",BRASS)
		var at: Vector3 = BASE+Vector3(side*23,0,0)
		if side>0:
			keepers.append(Choir.new(scene,at,defs[1],_material))
		else:
			keepers.append(Toll.new(scene,at,defs[0],_material))
	# Inlaid dials distinguish the central crossing and the two courts.
	for dial: int in [-1,0,1]:
		var origin: Vector3 = Vector3(dial*22,.019,0)
		var dye: Color = [GOLD,TEAL,RED][dial]
		for i: int in 32:
			var t: float = i*TAU/32.
			var axis: Vector3 = Vector3(sin(t),0,cos(t))
			var to: Vector3 = Vector3(sin(t+TAU/32.),0,cos(t+TAU/32.))
			for radius: float in [1.22,3.8,4.11]:
				beam(origin+axis*radius,origin+to*radius,.045,"flat",BRASS)
			beam(origin+axis*3.77,origin+axis*(3.28 if i%4==0 else 3.59),.047,"flat",BRASS)
			if i%4==0:
				box(origin+axis*2.35,Vector3(.51,.028,.51),"flat",dye,Basis(Vector3.UP,t+PI/4))
	# Copper pipework on the toll side, organ pipes behind the choir.
	for side: int in [-1,1]:
		for i: int in 17:
			var z: float = (i-8)*.72
			var base: Vector3 = Vector3(side*30.18,0,z)
			var h: float = 6.7-absf(z)*.64 if side>0 else 7.9
			turn(base,[0,.26,h-.37,.26,h-.32,.32,h,.32],"flat",BRASS if side<0 else IRON,8)
			for y: float in [.68,1.15,h-.44]:
				turn(base,[y,.3,y+.1,.30],"flat",GOLD,8)
			if side>0:
				box(base+Vector3(-.26,1.8,0),Vector3(.055,.48,.21),"emit",TEAL)
		for s: int in [-1,1]:
			for i: int in 8:
				var pos: Vector3 = Vector3(side*(4+i*3.4),7.07,s*5.8)
				beam(pos,pos+Vector3(side*3.4,0,0),.38,"timber")
				beam(pos,pos+Vector3(0,.71,-s*4.),.22,"timber")
	_light(LIFT+Vector3.UP*3,22.)
	_light(HEART+Vector3(0,3,1),30.)
	_light(BASE+Vector3.UP*4,32.)
	place(LIFT)
	turn(Vector3.ZERO,[.012,2.5,.04,2.5,.04,.01],"timber",Color.WHITE,16)
	for side: int in [-1,1]:
		beam(Vector3(side*2,0,1),Vector3(side*2,8,1),.19)
		_lamp(Vector3(side*2,1.96,.79),false)
	finish(scene,_material)
	crystal = Node3D.new()
	scene.add_child(crystal)
	place(Vector3.ZERO)
	turn(Vector3.ZERO,[-1.24,.006,-.19,.7,.33,.62,1.3,.005],"emit",Color(.17,.79,.84),6)
	for i: int in 6:
		var v: Vector3 = Vector3(sin(i*PI/3),0,cos(i*PI/3))
		beam(v*.78-Vector3.UP*.2,Vector3.UP*1.45,.055,"flat",GOLD)
		beam(v*.78-Vector3.UP*.2,Vector3.DOWN*1.36,.055,"flat",GOLD)
	finish(crystal,_material)
	crystal.position = HEART+Vector3.UP*3.
	hall = Hall.new(scene,self)
	quarry = Quarry.new(scene,self)
	var roster: Array = JSON.parse_string(FileAccess.get_file_as_string("res://src/market/quarry.json"))
	for entry: Dictionary in roster:
		var mob := Beast.new(scene,BASE+Vector3(entry.x,0,entry.z),entry,_material)
		pack.append(mob)
		keepers.append(mob)
	ford = Ford.new(scene,self)
	sentinel = Fordbeast.new(scene,Ford.BASE,Fordbeast.DATA,_material)
	keepers.append(sentinel)
	set_beacons(0)

func _slab(p: Vector3, size: Vector3) -> void:
	box(p,size,"dressed" if size.y<1. else "rubble_kept")
	wall(p,size)

func _column(p: Vector3) -> void:
	turn(p,[0,.77,.41,.77,.59,.55,.91,.51,1.02,.37,5.86,.37,6.2,.58,6.53,.81,8,.81],"dressed",Color.WHITE,8)
	for h: float in [1.1,5.74]:
		turn(p,[h,.426,h+.114,.426],"flat",BRASS,8)
	wall(p+Vector3.UP*3.7,Vector3(1.,7.4,1.))

func arrive(game: Node) -> void:
	clear_effects()
	entered = true
	rival = -1
	hall.reset(game.rite.unsealed)
	hall.daylight.visible = finished
	quarry.leaf.visible = not "stoneleaf" in game.rite.company.bag.claimed
	_reset_pack()
	crossing = false
	sentinel.reset("ford" in game.rite.company.bag.claimed)
	ford.shell.visible = not "shell" in game.rite.company.bag.claimed
	hall.tick(0.,crystal)
	company = game.rite.company
	company.rest()
	sunder = 0.
	game.player.position = LIFT
	game.player.rotation = Vector3.ZERO
	game.eye.rotation = Vector3.ZERO
	game.player.velocity = Vector3.ZERO
	for i: int in 2:
		keepers[i].reset((seals & (1<<i))!=0)
	say("North   ·   The Heart stands open." if hall.unlocked else "The Cistern   ·   Copper lies west. Glass lies east.",4.)

func victory(_game: Node, foe: Keeper) -> void:
	if foe==sentinel:
		_silence()
		company.bag.grant("ford")
		say("The ford is clear. A shell gleams on the far bank.",4.)
		return
	if digging:
		if opponents().is_empty():
			_stop_beat()
			if company.bag.grant("pit"):
				say("Quarry clear   ·   Temple amber and 18 coins",4.)
			else:
				say("The quarry is quiet.",2.)
		else:
			say(foe.stats.name+" falls",1.)
		return
	_silence()
	seals |= 1<<rival
	company.bag.grant(Company.Goods.KEEPERS[rival])
	say(foe.stats.reward+" and amber. "+("The Heart is unbound." if seals==3 else "Rest at the south lift."),4.)

func defeat(game: Node) -> void:
	arrive(game)
	say("The lift bears you back. Your seals are safe.",4.)

func opponents() -> Array[int]:
	if not digging: return super()
	var ids: Array[int] = []
	for i: int in pack.size():
		if pack[i].hp>0: ids.append(i+2)
	return ids

func focus(game: Node) -> void:
	if not digging: return
	var best := .825
	rival = -1
	for id: int in opponents():
		var foe := keepers[id]
		var ray: Vector3 = foe.root.position+Vector3.UP*float(foe.stats.height)-game.eye.global_position
		var score := ray.normalized().dot(-game.eye.global_basis.z)-ray.length()*.00036
		if score>best:
			best = score
			rival = id

func _stop_beat() -> void:
	if is_instance_valid(beat):
		beat.stop()
		beat.queue_free()
	beat = null

func _reset_pack() -> void:
	_stop_beat()
	for foe: Beast in pack: foe.reset(false)
	digging = false
	quarry.visited = false

func _quarry(game: Node, dt: float) -> void:
	if not digging:
		digging = true
		quarry.visited = true
		sunder = 0.
		if not opponents().is_empty(): beat = game._sound("quarry",-17.,true)
	var phases: Array[int] = []
	for foe: Beast in pack: phases.append(foe.phase)
	combat(game,dt)
	if not digging: return
	for i: int in pack.size():
		var foe := pack[i]
		if foe.phase!=phases[i]:
			var pitch: float = [1.73,1.08,.61][i]
			game._sound("rattle",-11.).pitch_scale = pitch
		if foe.hp==0 or foe.leaping: continue
		# Separate bodies without bending an already marked lunge.
		for peer: Beast in pack:
			if peer==foe or peer.hp==0 or foe.winding>0.: continue
			var diff := foe.root.position-peer.root.position
			if diff.length()<1.38:
				foe.root.position = (foe.root.position+diff.normalized()*dt*2.).clamp(Beast.LOW,Beast.HIGH)

func _leave_quarry() -> void:
	forget()
	_stop_beat()
	for foe: Beast in pack:
		foe.cancel()
		foe.wait = .62
		foe.last = Vector3.INF
	digging = false
	rival = -1
	sunder = 0.

func _ford(game: Node, dt: float) -> void:
	if not crossing:
		crossing = true
		rival = keepers.find(sentinel) if sentinel.hp>0 else -1
		if rival>=0: say("The Fordbeast holds its ground. Watch the jaw.",3.)
		elif ford.shell.visible: say("The river shell waits across the ford.",3.)
	var before := sentinel.phase
	var loading := sentinel.winding>0.
	combat(game,dt)
	if not crossing or sentinel.hp==0: return
	if before!=sentinel.phase:
		_sing(game,"bellow",.83 if sentinel.stamp else 1.12)
	elif loading and sentinel.winding<=0.:
		_sing(game,"deluge",.86 if sentinel.stamp else 1.17)

func near_shell(p: Vector3) -> bool:
	return sentinel.hp==0 and ford.shell.visible and p.distance_to(Ford.ALTAR)<2.78

func take_shell(game: Node) -> void:
	if not near_shell(game.player.position) or not company.bag.grant("shell"): return
	ford.shell.visible = false
	game._sound("peal",-11.)
	say("River shell   ·   Each hero gains 3 attack",4.)
	game._save()

func take_leaf(game: Node) -> void:
	if company.bag.grant("stoneleaf"):
		quarry.leaf.visible = false
		game._sound("matins",-10.)
		say("Stoneleaf   ·   Each hero gains 2 armor",4.)
		game._save()

func tick(game: Node, dt: float) -> void:
	var pos: Vector3 = game.player.position
	quarry.tick(game.time)
	ford.tick(game.time)
	if pos.z>=21. and pos.x>=Ford.ENTRY:
		if digging: _leave_quarry()
		_ford(game,dt)
		update(game.eye.global_position,true,0.,Vector4(436,12,36,5.))
		return
	if crossing:
		_silence()
		sentinel.cancel()
		forget()
		crossing = false
		rival = -1
		sunder = 0.
	if pos.z>=21.:
		_quarry(game,dt)
		update(game.eye.global_position,true,0.,Vector4(400,12,50,5.))
		return
	if digging: _leave_quarry()
	var local: Vector3 = pos-BASE
	var court: int = (0 if local.x<0 else 1) if absf(local.x)>12. else -1
	if court!=rival:
		_silence()
		forget()
		sunder = 0.
		if rival>=0:
			keepers[rival].reset(false)
		rival = court if court>=0 and keepers[court].hp>0 else -1
	if pos.distance_to(LIFT)<2.5 and (company.health!=company.maximum or company.mana!=company.max_mana or company.silk_spent or company.afflicted() or quarry.visited):
		_reset_pack()
		sentinel.reset("ford" in company.bag.claimed)
		company.rest()
		say("The party rests at the lift.")
	var toll: Toll = keepers[0]
	var hammer: int = toll.phase
	var singer: Choir = keepers[1]
	var previous: int = singer.phase
	combat(game,dt)
	if toll.phase!=hammer and toll.winding>0.:
		_sing(game,"anvil",1.16 if toll.aftershock else 1.)
	if singer.phase!=previous and singer.winding>0.:
		_sing(game,"canticle",1. if singer.note else 1.29)
	hall.tick(dt,crystal)
	_illuminate(game)

func _illuminate(game: Node) -> void:
	var p: Vector3 = crystal.position if game.eye.global_position.z> -20. else Hall.CENTER+Vector3.UP*2.
	update(game.eye.global_position,true,0.,Vector4(p.x,p.y,p.z,9.))

func reveal(game: Node, dt: float) -> void:
	hall.tick(dt,crystal,true)
	var t: float = smoothstep(0.,7.4,hall.end_time) if game.options.value.sway else .64
	var angle: float = lerpf(-.62,.39,t)
	var view := Vector3(sin(angle),0,cos(angle))*(8.+t*4.)+Vector3.UP*(2.5+4.*t)
	game.eye.global_position = Hall.CENTER+view
	game.eye.look_at(Hall.CENTER+Vector3.UP*(4.4-t*.8),Vector3.UP)
	_illuminate(game)
	game.hud.queue_redraw()
