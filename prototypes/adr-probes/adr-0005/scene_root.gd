# PROTOTYPE - NOT FOR PRODUCTION
## Root of the outer scene.
class_name SceneRootProbe extends Node
var _set_up: bool = false
func setup(dep: String) -> void:
	_set_up = true
	var by_path := get_node_or_null("Panel/Piece")
	var by_unique := get_node_or_null("%Piece")
	var by_type := find_children("*", "NestedPiece", true, false)
	var by_type_unowned := find_children("*", "NestedPiece", true, true)
	var sub_inner_by_unique := get_node_or_null("%Inner")
	NestedPiece.log_lines.append("Root.setup: path=%s unique=%s find_children(owned)=%s find_children(all)=%s outer %%Inner=%s" % [by_path != null, by_unique != null, by_type.map(func(n): return String(n.name)), by_type_unowned.map(func(n): return String(n.name)), sub_inner_by_unique != null])
	(by_path as NestedPiece).setup(dep)
	(get_node("Sub") as SubRoot).setup(dep)
func _ready() -> void:
	NestedPiece.log_lines.append("Root._ready(set_up=%s)" % _set_up)
