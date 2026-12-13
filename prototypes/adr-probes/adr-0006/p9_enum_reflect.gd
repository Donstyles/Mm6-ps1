# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 9: how an enum-typed signal argument and handler parameter reflect.

func _initialize() -> void:
	var s: Script = load("res://fx/fx_enum_probe.gd")
	for sig: Dictionary in s.get_script_signal_list():
		if sig["name"] == "kinded":
			print("P9.signal arg ", sig["args"][0])
	for m: Dictionary in s.get_script_method_list():
		if m["name"].begins_with("_on_kinded"):
			print("P9.", m["name"], " arg ", m["args"][0])
	quit()
