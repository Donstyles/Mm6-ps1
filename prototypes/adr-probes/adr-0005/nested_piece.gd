# PROTOTYPE - NOT FOR PRODUCTION
## A nested node that needs a service: setup by its scene root before add_child.
class_name NestedPiece extends Node
static var log_lines: Array[String] = []
var _dep: String = ""
var _set_up: bool = false
func setup(dep: String) -> void:
	_dep = dep
	_set_up = true
	log_lines.append("%s.setup(in_tree=%s)" % [name, is_inside_tree()])
func _ready() -> void:
	log_lines.append("%s._ready(set_up=%s, dep=%s)" % [name, _set_up, _dep])
