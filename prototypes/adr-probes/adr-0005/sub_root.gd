# PROTOTYPE - NOT FOR PRODUCTION
## Root of a sub-scene; its own setup hands on to its own descendants.
class_name SubRoot extends Node
var _set_up: bool = false
func setup(dep: String) -> void:
	_set_up = true
	NestedPiece.log_lines.append("SubRoot.setup: own child by path=%s, by %%=%s" % [get_node_or_null("Inner") != null, get_node_or_null("%Inner") != null])
	(get_node("Inner") as NestedPiece).setup(dep + "+sub")
func _ready() -> void:
	NestedPiece.log_lines.append("SubRoot._ready(set_up=%s)" % _set_up)
