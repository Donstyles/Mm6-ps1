# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree

class Rec extends RefCounted:
	pass

class Base extends RefCounted:
	signal hit(who: Rec, n: int, list: Array[Rec], w: StringName)

class Impl extends Base:
	pass

class L extends RefCounted:
	func _on_hit(who: Rec, n: int, list: Array[Rec], w: StringName) -> void:
		pass

func _init() -> void:
	var o := Impl.new()
	var l := L.new()
	o.hit.connect(l._on_hit)
	for s in o.get_signal_list():
		if s["name"] == "hit":
			print("SIG ", s["args"])
	print("SCRIPT_SIGS ", o.get_script().get_script_signal_list().map(func(x): return x["name"]))
	for m in l.get_script().get_script_method_list():
		if m["name"] == "_on_hit":
			print("METH ", m["args"])
	for c in o.hit.get_connections():
		print("CONN argc=", (c["callable"] as Callable).get_argument_count(), " flags=", c["flags"])
	quit()
