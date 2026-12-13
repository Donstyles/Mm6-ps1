# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var s := ShadowProbe.new()
	print("load=%d clamp=%s" % [s.load("abc"), s.clamp(2.0)])
	quit()
