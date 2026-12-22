extends "res://src/market/encounter.gd"

const Grotto = preload("res://src/market/grotto.gd")
const Veilwing = preload("res://src/market/veilwing.gd")
var cave: Grotto
var moth: Veilwing
var music: AudioStreamPlayer
var cue: AudioStreamPlayer

func prepare(game: Node) -> void:
	cave = Grotto.new(game,game.ward)
	moth = Veilwing.new(game,Grotto.HOME,Veilwing.DATA,game.ward._material)
	keepers.append(moth)
	leave(game)

func on_walk(game: Node) -> bool:
	var local: Vector3 = game.player.position-Grotto.HOME
	return local.x>10. and local.x<27. and absf(local.z)<2. and absf(local.y)<3.

func inside(game: Node) -> bool:
	var local: Vector3 = game.player.position-Grotto.HOME
	return absf(local.x)<10.95 and absf(local.z)<8. and absf(local.y)<3.

func pause_cue(paused: bool) -> void:
	if is_instance_valid(cue): cue.stream_paused = paused
	if is_instance_valid(music): music.stream_paused = paused

func silence() -> void:
	if is_instance_valid(cue):
		cue.stop()
		cue.queue_free()
		cue = null
	if music!=null:
		music.stop()
		music.queue_free()
		music = null

func leave(game: Node) -> void:
	silence()
	clear_effects()
	entered = false
	rival = -1
	duration = 0.
	sunder = 0.
	company = game.rite.company
	var slain: bool = "veilwing" in company.bag.claimed
	moth.reset(slain)
	if game.rite.nets==3: moth.spare()
	cave.update(game.rite.nets,slain,game.time,0.,true)
	company.wind.fill(0.)
	company.delay.fill(0.)
	company.guard = 0.

func tick(game: Node, dt: float) -> void:
	if not entered:
		entered = true
		company = game.rite.company
		if moth.hp>0:
			rival = 0
			music = game._sound("veil",-14.,true)
			moth.wait = 1.3
		elif moth.together:
			say("Her young are safe. The silk holds.",2.4)
	var phase := moth.phase
	combat(game,dt)
	if not entered: return
	if moth.together: moth.tick(dt,game.player.position,game.time)
	cave.update(game.rite.nets,"veilwing" in company.bag.claimed,game.time,dt)
	if phase!=moth.phase and moth.winding>0.:
		cue = game._sound("scales",-11.)
		cue.pitch_scale = .8 if moth.wide else 1.2

func nearby(game: Node) -> int:
	if rival<0: return -1
	for i: int in 2:
		if game.rite.nets & (1<<i): continue
		var ray: Vector3 = cave.young[i].global_position-game.eye.global_position
		if ray.length()<2.85 and ray.normalized().dot(-game.eye.global_basis.z)>.57:
			return i
	return -1

func cut(game: Node) -> bool:
	var i := nearby(game)
	if i<0: return false
	game.rite.nets |= 1<<i
	cave.nets[i].visible = false
	if game.rite.nets==3:
		silence()
		rival = -1
		moth.spare()
		company.bag.grant("silk")
		company.rest()
		say("Silkward   ·   Survive one fatal blow each rest",5.)
		game._sound("matins",-11.)
	else:
		say("One net left   ·   "+("South" if i==0 else "North"),1.6)
		game._sound("chime",-11.)
	game._save()
	return true

func victory(_game: Node, _foe: Keeper) -> void:
	silence()
	company.bag.grant("veilwing")
	say("The Veilwing falls   ·   Temple amber and 36 coins",5.)

func defeat(game: Node) -> void:
	leave(game)
	company.rest()
	game._recover()
	game._save()
