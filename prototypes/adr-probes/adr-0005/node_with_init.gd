# PROTOTYPE - NOT FOR PRODUCTION
class_name NodeWithInit extends Node
var dep: String
func _init(p_dep: String) -> void:
	dep = p_dep
	print("  NodeWithInit._init dep=", dep)
