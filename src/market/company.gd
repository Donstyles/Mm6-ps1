## Runtime clocks for the four committed actions in the Inner Fold.
extends RefCounted

var names: Array[String] = []
var maximum: Array[int] = []
var health: Array[int] = []
var actions: Array[Dictionary] = []
var wind: Array[float] = [0.,0.,0.,0.]
var delay: Array[float] = [0.,0.,0.,0.]
var guard: float = 0.
var next: int = 0

func _init() -> void:
	var roster: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/party/party_first_party.json"))
	var classes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/party/party_callings.json"))
	var acts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://src/market/acts.json"))
	for row: Dictionary in roster.rows:
		for job: Dictionary in classes.rows:
			if job.id==row.calling:
				names.append(row.name_text)
				maximum.append(int(job.base_health+job.health_per_grit*job.spread.grit))
				actions.append(acts[job.id])
	rest()

## Rest at the lift restores the entire party, including fallen companions.
func rest() -> void:
	health.assign(maximum)
	wind.fill(0.)
	delay.fill(0.)
	guard = 0.
	next = 0

## An explicit pick never falls through to a different hero.
func begin(slot: int = -1) -> bool:
	for i: int in (4 if slot<0 else 1):
		var who: int = (next+i)%4 if slot<0 else slot
		if who>=4 or health[who]<=0 or delay[who]>0.:
			continue
		wind[who] = actions[who].wind
		delay[who] = wind[who]+actions[who].recover
		next = (who+1)%4
		return true
	return false

## Return each release exactly once, including when a long frame spans a wind-up.
func advance(delta: float) -> Array[int]:
	var released: Array[int] = []
	guard = maxf(0.,guard-delta)
	for i: int in 4:
		delay[i] = maxf(0.,delay[i]-delta)
		if wind[i]<=0.:
			continue
		wind[i] = maxf(0.,wind[i]-delta)
		if wind[i]==0. and health[i]>0:
			released.append(i)
	return released

## Blows hit the first living companion and interrupt a fallen hero's action.
func strike(damage: int) -> void:
	if guard>0.:
		return
	for i: int in 4:
		if health[i]>0:
			health[i] = maxi(0,health[i]-damage)
			if health[i]==0:
				wind[i] = 0.
			return

## Mend the living hero missing the most health.
func mend(amount: int) -> int:
	var target: int = -1
	var lost: int = 0
	for i: int in 4:
		if health[i]>0 and maximum[i]-health[i]>lost:
			target = i
			lost = maximum[i]-health[i]
	if target>=0:
		health[target] += mini(lost,amount)
	return target
