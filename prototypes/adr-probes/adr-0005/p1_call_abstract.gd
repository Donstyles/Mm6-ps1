# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	_go()
	print("after call")
	quit()
func _go() -> void:
	var o = load("res://base_sink.gd").new()
	var r = o.strike(1)
	print("strike on abstract instance returned ", r)
