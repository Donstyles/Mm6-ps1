# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 8: a bound lambda's method name (is it refused?); the view base parses and its signals list.

func _initialize() -> void:
	var lam: Callable = func(x: int) -> void: pass
	var bound: Callable = lam.bind(3)
	print("P8.bound lambda get_method='", bound.get_method(), "' is_custom=", bound.is_custom())
	var d := ProbeDeferrer.new(10)
	d.defer(bound)
	print("P8.bound lambda deferred: pending ", d.pending(), " faults ", d.faults)
	var names: Array = []
	for s: Dictionary in (load("res://hero_hands_view.gd") as Script).get_script_signal_list():
		names.append(s["name"])
	print("P8.HeroHandsView parsed, signals ", names)
	quit()
