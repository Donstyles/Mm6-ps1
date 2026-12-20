## The cistern under the bell. One continuous crossing with two side courts.
extends "res://src/market/ward.gd"

const Impact = preload("res://src/market/impact.gd")
var traces: Array[Impact] = []
var healing: Array[float] = [0.,0.,0.,0.]
const Keeper = preload("res://src/market/keeper.gd")
const Company = preload("res://src/market/company.gd")
const BASE: Vector3 = Vector3(400,10,0)
const LIFT: Vector3 = BASE+Vector3(0,0,9)
const HEART: Vector3 = BASE+Vector3(0,0,-12)
var company: Company
var sunder: float = 0.
var bonus: int = 0
var keepers: Array[Keeper] = []
var rival: int = -1
var entered: bool = false
var seals: int = 0
var finished: bool = false
var crystal: Node3D
var message: String = ""
var duration: float = 0.

func assemble() -> void:
	place(BASE)
	var defs: Array = JSON.parse_string(FileAccess.get_file_as_string("res://src/market/keepers.json"))
	# Load-bearing stone shell with an east-west crossing.
	_slab(Vector3(0,-.34,0),Vector3(62,.68,16))
	_slab(Vector3(0,-.34,10),Vector3(12,.68,4))
	_slab(Vector3(0,-.34,-11),Vector3(12,.68,6))
	_slab(Vector3(0,8.2,-1),Vector3(62,.5,26))
	for z: float in [-14.,12.]:
		_slab(Vector3(0,4,z),Vector3(12,8,.52))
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
		keepers.append(Keeper.new(scene,at,defs[keepers.size()],_material,side>0))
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
	place(HEART)
	turn(Vector3.ZERO,[0,1.8,.22,1.8,.27,1.44,.45,1.44,.52,.78,1.1,.55,1.2,.88,1.28,.001],"dressed",Color.WHITE,10)
	wall(Vector3.UP*.58,Vector3(1.7,1.28,1.7))
	for i: int in 24:
		var t: float = TAU*i/24.
		var v: Vector3 = Vector3(sin(t),cos(t),0)
		var p: Vector3 = Vector3(0,3.12,-.91)
		beam(p+v*2.35,p+Vector3(sin(t+TAU/24.),cos(t+TAU/24.),0)*2.35,.125,"flat",GOLD)
		beam(p+v*2.14,p+v*(2.85 if i%3==0 else 2.56),.067,"emit",BRASS)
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
	set_beacons(0)

func _slab(p: Vector3, size: Vector3) -> void:
	box(p,size,"dressed" if size.y<1. else "rubble_kept")
	wall(p,size)

func _column(p: Vector3) -> void:
	turn(p,[0,.77,.41,.77,.59,.55,.91,.51,1.02,.37,5.86,.37,6.2,.58,6.53,.81,8,.81],"dressed",Color.WHITE,8)
	for h: float in [1.1,5.74]:
		turn(p,[h,.426,h+.114,.426],"flat",BRASS,8)
	wall(p+Vector3.UP*3.7,Vector3(1.,7.4,1.))

func clear_effects() -> void:
	for trace: Impact in traces:
		trace.node.queue_free()
	traces.clear()
	healing.fill(0.)

func arrive(game: Node) -> void:
	clear_effects()
	entered = true
	rival = -1
	company = game.rite.company
	company.rest()
	sunder = 0.
	game.player.position = LIFT
	game.player.rotation = Vector3.ZERO
	game.eye.rotation = Vector3.ZERO
	game.player.velocity = Vector3.ZERO
	for i: int in 2:
		keepers[i].reset((seals & (1<<i))!=0)
	say("The Cistern   ·   Copper lies west. Glass lies east.",4.)

func say(words: String, seconds: float = 1.65) -> void:
	message = words
	duration = seconds

func release(game: Node, slot: int) -> void:
	var act: Dictionary = company.actions[slot]
	if act.effect=="guard":
		company.guard = act.power
		game._sound("ward",-14.)
	elif act.effect=="heal":
		var target: int = company.mend(int(act.power))
		if target>=0:
			healing[target] = .86
			say(company.names[target]+"   ·   Mended")
			game._sound("chime",-15.)
	elif rival>=0:
		var foe: Keeper = keepers[rival]
		var ray: Vector3 = foe.root.position+Vector3.UP*1.4-game.eye.global_position
		if ray.length()>act.reach or ray.normalized().dot(-game.eye.global_basis.z)<.83:
			say("Out of reach" if ray.length()>act.reach else "Missed",.6)
			return
		var amount: int = int(act.power)+company.bag.bonus(slot,"attack")+(4 if game.rite.reconciled() else 0)
		if sunder>0.:
			amount += bonus
		if act.effect=="sunder":
			sunder = act.duration
			bonus = int(act.bonus)
		elif act.effect=="drain":
			healing[slot] = .72
			company.health[slot] = mini(company.maximum[slot],company.health[slot]+mini(foe.hp,amount))
		var dye: Color = Color(company.catalogue[company.callings[slot]].color)
		traces.append(Impact.new(scene,game.eye,game.eye.global_position+ray,dye,act.reach<=5.4))
		foe.hurt(amount)
		game._sound("strike" if act.reach<=5.4 else "bolt",-11.)
		say(act.act+"   ·   %d" % amount,.62)
		if foe.hp==0:
			seals |= 1<<rival
			company.bag.grant(Company.Goods.KEEPERS[rival])
			rival = -1
			say(foe.stats.reward+" and amber. "+("The Heart is unbound." if seals==3 else "Rest at the south lift."),4.)
			game._sound("matins",-13.)
			game._save()

func tick(game: Node, dt: float) -> void:
	for i: int in 4:
		healing[i] = maxf(0.,healing[i]-dt)
	for i: int in range(traces.size()-1,-1,-1):
		if not traces[i].tick(dt):
			traces.remove_at(i)
	duration = maxf(0.,duration-dt)
	sunder = maxf(0.,sunder-dt)
	var pos: Vector3 = game.player.position
	var local: Vector3 = pos-BASE
	var court: int = (0 if local.x<0 else 1) if absf(local.x)>12. else -1
	if court!=rival:
		sunder = 0.
		if rival>=0:
			keepers[rival].reset(false)
		rival = court if court>=0 and keepers[court].hp>0 else -1
	if pos.distance_to(LIFT)<2.5 and (company.health!=company.maximum or company.mana!=company.max_mana):
		company.rest()
		say("The party rests at the lift.")
	for slot: int in company.advance(dt):
		release(game,slot)
	if rival>=0:
		var damage: int = keepers[rival].tick(dt,pos,game.time)
		if damage>0:
			if company.guard>0.:
				say("Blocked")
				game._sound("ward",-10.)
			else:
				company.strike(damage)
				game.hit = .58
				game._sound("wail",-10.)
				if company.health.max()==0:
					arrive(game)
					say("The lift bears you back. Your seals are safe.",4.)
	crystal.rotation.y += dt*.68
	crystal.position.y = 3.+HEART.y+.17*sin(game.time*1.7)
	update(game.eye.global_position,true,0.,Vector4(HEART.x,HEART.y+2.,HEART.z,7.))
