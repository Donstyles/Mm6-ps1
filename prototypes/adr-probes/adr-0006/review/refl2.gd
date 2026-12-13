# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
class B extends RefCounted:
	signal hit(who: TdRec, list: Array[TdRec])
class L extends RefCounted:
	func _on_hit(who: TdRec2, list: Array[TdRec2]) -> void:
		pass
func _init() -> void:
	var o := B.new()
	for s in o.get_signal_list():
		if s["name"] == "hit": print("SIG ", s["args"])
	for m in L.new().get_script().get_script_method_list():
		if m["name"] == "_on_hit": print("METH ", m["args"])
	quit()
