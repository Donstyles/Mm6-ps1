# PROTOTYPE - NOT FOR PRODUCTION
@tool
class_name ProbeScreen extends Control
var _set_up := false
func setup(ui_scale: float) -> void:
	_set_up = true
	(%First as ProbePiece).setup(ui_scale)
	(get_node("Plate/Second") as ProbePiece).setup(ui_scale)
func _ready() -> void:
	print("READY screen set_up=", _set_up, " editor=", Engine.is_editor_hint())
