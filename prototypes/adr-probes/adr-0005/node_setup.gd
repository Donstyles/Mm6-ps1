# PROTOTYPE - NOT FOR PRODUCTION
## A Node that takes its dependencies through setup().
class_name NodeSetup extends Node
static var log_lines: Array[String] = []
var _dep: String = ""
var _set_up: bool = false
@onready var _child: Node = get_node_or_null("Child")
func _init() -> void:
	log_lines.append("_init")
func setup(dep: String) -> void:
	log_lines.append("setup(inside_tree=%s, child=%s)" % [is_inside_tree(), _child])
	_dep = dep
	_set_up = true
func _enter_tree() -> void:
	log_lines.append("_enter_tree(set_up=%s)" % _set_up)
func _ready() -> void:
	log_lines.append("_ready(set_up=%s, child=%s)" % [_set_up, _child != null])
	if not _set_up:
		push_error("NodeSetup: _ready before setup")
