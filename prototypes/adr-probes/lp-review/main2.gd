# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init():
	for p in ["d","t","s","h","r"]:
		var s = load("res://%s.gd" % p)
		print(p, " can_instantiate=", s.can_instantiate())
	var a = load("res://a.gd")
	print("abstract new ok? ", a.can_instantiate())
	var t = load("res://t.gd").new()
	print("text.get -> ", t.get("k", {}))
	quit(0)
