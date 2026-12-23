## Passing conditions run on the world clock. Reapplication extends a dose
## without doubling its harm or pushing the next tick further away.
class_name LanternConditions
extends RefCounted

const TABLE := "res://src/market/conditions.json"
var kinds: Dictionary
var active: Dictionary = {}
var next_tick := 0.
var steady := 0.
const EPS := .00001

func _init() -> void:
	kinds = JSON.parse_string(FileAccess.get_file_as_string(TABLE))

func clear() -> void:
	active.clear()
	next_tick = 0.
	steady = 0.

func lay(key: String) -> bool:
	if not kinds.has(key): return false
	if key=="dazed" and (steady>0. or active.has(key)): return false
	if key=="poisoned" and not active.has(key): next_tick = kinds[key].interval
	active[key] = kinds[key].duration
	return true

func cure(key: String) -> bool:
	if not active.erase(key): return false
	if key=="dazed": steady = kinds[key].immunity
	return true

func advance(dt: float) -> int:
	steady = maxf(0.,steady-dt)
	if active.is_empty(): return 0
	var damage := 0
	if active.has("poisoned"):
		next_tick -= minf(dt,active.poisoned)
		while next_tick<=EPS:
			damage += int(kinds.poisoned.damage)
			next_tick += kinds.poisoned.interval
	for key: String in active.keys():
		active[key] -= dt
		if active[key]<=EPS:
			var overrun: float = minf(active[key],0.)
			cure(key)
			if key=="dazed": steady = maxf(0.,steady+overrun)
	return damage
