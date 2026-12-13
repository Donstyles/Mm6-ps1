# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var r := ProbeRec.new(&"a", 0.5, 2, PackedFloat32Array([1, 2, 3]))
	r.tell = 9.0
	print("after direct assign: tell=%s" % r.tell)
	quit()
