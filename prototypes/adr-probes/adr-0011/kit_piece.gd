# PROTOTYPE - NOT FOR PRODUCTION
@tool
class_name ProbePiece extends Control
## Probe stand-in for a kit piece.
@export var size_u: Vector2 = Vector2(40, 16)
var _set_up := false
var _scale := 3.0
var log_lines: Array[String] = []
var draws := 0

func setup(ui_scale: float) -> void:
	_scale = ui_scale
	_set_up = true

func _get_minimum_size() -> Vector2:
	return Vector2.ZERO

func _ready() -> void:
	if Engine.is_editor_hint():
		print("EDITOR_READY ", name, " scale ", _scale)
		_layout()
		return
	print("READY ", name, " set_up=", _set_up, " scale=", _scale)
	_layout()

func _layout() -> void:
	size = Vector2(roundi(size_u.x * _scale), roundi(size_u.y * _scale))

func _draw() -> void:
	draws += 1
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.6, 0.4, 0.2))
