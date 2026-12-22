## Shared party combat. Each encounter owns its boundaries, rewards and recovery.
extends "res://src/market/ward.gd"

const Impact = preload("res://src/market/impact.gd")
var traces: Array[Impact] = []
var healing: Array[float] = [0.,0.,0.,0.]
const Keeper = preload("res://src/market/keeper.gd")
const Company = preload("res://src/market/company.gd")
var company: Company
var sunder: float = 0.
var bonus: int = 0
var broken: int = -1
var keepers: Array[Keeper] = []
var rival: int = -1
var viewed := -1
var candidate := -1
var looking := 0.
var linger := 0.
var entered: bool = false
var message: String = ""
var duration: float = 0.

func forget() -> void:
	viewed = -1
	candidate = -1
	looking = 0.
	linger = 0.

func clear_effects() -> void:
	forget()
	for trace: Impact in traces:
		trace.node.queue_free()
	traces.clear()
	healing.fill(0.)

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
		var ray: Vector3 = foe.root.position+Vector3.UP*float(foe.stats.get("height",1.4))-game.eye.global_position
		if ray.length()>act.reach or ray.normalized().dot(-game.eye.global_basis.z)<.83:
			say("Out of reach" if ray.length()>act.reach else "Missed",.6)
			return
		var amount: int = int(act.power)+company.strength(slot)+(4 if game.rite.reconciled() else 0)
		if sunder>0. and broken==rival:
			amount += bonus
		if act.effect=="sunder":
			broken = rival
			sunder = act.duration
			bonus = int(act.bonus)
		amount = foe.absorb(amount)
		if act.effect=="drain":
			healing[slot] = .72
			company.health[slot] = mini(company.maximum[slot],company.health[slot]+mini(foe.hp,amount))
		var dye: Color = Color(company.catalogue[company.callings[slot]].color)
		traces.append(Impact.new(scene,game.eye,game.eye.global_position+ray,dye,act.reach<=5.4))
		foe.hurt(amount)
		game._sound("strike" if act.reach<=5.4 else "bolt",-11.)
		say(act.act+"   ·   %d" % amount,.62)
		if foe.hp==0:
			if viewed==rival: forget()
			victory(game,foe)
			rival = -1
			focus(game)
			if rival>=0: return
			game._sound("matins",-13.)
			game._save()

func victory(_game: Node, _foe: Keeper) -> void:
	pass

func defeat(_game: Node) -> void:
	pass

func opponents() -> Array[int]:
	var ids: Array[int] = []
	if rival>=0: ids.append(rival)
	return ids

func focus(_game: Node) -> void:
	pass

func _read(game: Node, dt: float) -> void:
	var target := -1
	if rival>=0:
		var foe := keepers[rival]
		var point := foe.root.position+Vector3.UP*float(foe.stats.get("height",1.4))
		var ray: Vector3 = point-game.eye.global_position
		if ray.normalized().dot(-game.eye.global_basis.z)>.898: target = rival
	if candidate!=target:
		candidate = target
		looking = 0.
	looking += dt
	if target>=0 and looking>=.29999: viewed = target
	if viewed<0: return
	if viewed==target:
		linger = 1.5
	else:
		linger -= dt
		if linger<=0. or keepers[viewed].hp==0: viewed = -1

func combat(game: Node, dt: float) -> void:
	for i: int in 4:
		healing[i] = maxf(0.,healing[i]-dt)
	for i: int in range(traces.size()-1,-1,-1):
		if not traces[i].tick(dt):
			traces.remove_at(i)
	duration = maxf(0.,duration-dt)
	sunder = maxf(0.,sunder-dt)
	focus(game)
	_read(game,dt)
	var thread := company.silk_spent
	var ready := company.advance(dt)
	if company.health.max()==0:
		defeat(game)
		return
	if company.silk_spent!=thread:
		say("Silkward   ·   Survived the venom",1.6)
		game._sound("chime",-10.)
	for slot: int in ready:
		release(game,slot)
	for id: int in opponents():
		var foe := keepers[id]
		var damage: int = foe.tick(dt,game.player.position,game.time)
		if damage>0:
			if company.guard>0.:
				say("Blocked")
				game._sound("ward",-10.)
			else:
				if company.strike(damage,foe.condition(),foe.hits_all()):
					say("Silkward   ·   Survived with 1 health",1.6)
					game._sound("chime",-10.)
				else:
					game._sound("wail",-10.)
				game.hit = .58
				if company.health.max()==0:
					defeat(game)
					return
