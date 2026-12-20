extends "res://src/market/encounter.gd"

const Hart = preload("res://src/market/hart.gd")
var stag: Hart
var border: float
var drums: AudioStreamPlayer

func prepare(game: Node) -> void:
	var home: Vector3 = game.glen.plan.get_node("Hart").position
	border = home.z+15.
	stag = Hart.new(game,home,Hart.DATA,game.ward._material,false)
	keepers.append(stag)
	leave(game)

func silence() -> void:
	if drums!=null:
		drums.stop()
		drums.queue_free()
		drums = null

func leave(game: Node) -> void:
	silence()
	clear_effects()
	entered = false
	rival = -1
	sunder = 0.
	duration = 0.
	company = game.rite.company
	stag.reset("hart" in company.bag.claimed)
	company.wind.fill(0.)
	company.delay.fill(0.)
	company.guard = 0.

func tick(game: Node, dt: float) -> void:
	if not entered:
		entered = true
		company = game.rite.company
		rival = 0 if stag.hp>0 else -1
		if rival<0:
			say("The clearing is quiet.",2.)
		else:
			drums = game._sound("hunt",-15.,true)
	var phase: int = stag.phase
	combat(game,dt)
	if phase!=stag.phase and stag.winding>0.:
		game._sound("wail",-12.).pitch_scale = .63

func victory(_game: Node, _foe: Keeper) -> void:
	silence()
	company.bag.grant("hart")
	say("The Cinder Hart falls   ·   Archer’s bracer and 30 coins",5.)

func defeat(game: Node) -> void:
	leave(game)
	company.rest()
	game._recover()
	game._save()
