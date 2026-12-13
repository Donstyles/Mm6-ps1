# PROTOTYPE - NOT FOR PRODUCTION
@tool
class_name DragPiece extends Control
## P8 stand-in: in the editor path, position/size are the source and place_u is derived.
@export var place_u := Rect2(10, 10, 40, 16)
@export var origin_u := Vector2(8.0, 7.25)   # the anchor frame's origin in units (fractional on purpose)
var preview_scale := 3.0
var force_editor_path := false
var _laying_out := false
var derived := 0
var saves := 0
const STEP := 0.25                            # place_u is kept to a quarter unit

func _enter_tree() -> void:
	set_notify_local_transform(true)

func _get_minimum_size() -> Vector2:
	return Vector2.ZERO

func _ready() -> void:
	lay_out()
	if Engine.is_editor_hint():
		print("P8e EDITOR path ready, place_u ", place_u, " pos ", position)

func _editor_path() -> bool:
	return Engine.is_editor_hint() or force_editor_path

func lay_out() -> void:
	_laying_out = true
	var s := preview_scale
	var x0 := roundi((origin_u.x + place_u.position.x) * s)
	var y0 := roundi((origin_u.y + place_u.position.y) * s)
	var x1 := roundi((origin_u.x + place_u.end.x) * s)
	var y1 := roundi((origin_u.y + place_u.end.y) * s)
	var o := Vector2(roundi(origin_u.x * s), roundi(origin_u.y * s))   # parent's pixel origin
	position = Vector2(x0, y0) - o
	size = Vector2(x1 - x0, y1 - y0)
	_laying_out = false

static func q(v: float) -> float:
	return snappedf(v, STEP)

func derive() -> void:
	var s := preview_scale
	var o := Vector2(roundi(origin_u.x * s), roundi(origin_u.y * s))
	var a := (position + o) / s - origin_u
	var b := (position + size + o) / s - origin_u
	place_u = Rect2(Vector2(q(a.x), q(a.y)), Vector2(q(b.x) - q(a.x), q(b.y) - q(a.y)))
	derived += 1

func _notification(what: int) -> void:
	if not _editor_path() or _laying_out:
		if what == NOTIFICATION_EDITOR_PRE_SAVE: saves += 1
		return
	match what:
		NOTIFICATION_LOCAL_TRANSFORM_CHANGED, NOTIFICATION_RESIZED:
			derive()
		NOTIFICATION_EDITOR_PRE_SAVE:
			saves += 1
			derive()
