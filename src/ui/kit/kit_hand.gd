## Rule 7's brass hand, the kit's one sign of focus: a small brass drop with a point, pointing
## right at a line of words or down at a tile. Drawn from the `brass_hand` look row: its size
## (`size_u`), its ground's tone and its cut edge (`ink` at `stroke_u`). Takes no focus.
@tool
class_name KitHand
extends KitPiece

## The word for a hand pointing right, at words to its right.
const RIGHT: StringName = &"right"
## The word for a hand pointing down, at a piece below it.
const DOWN: StringName = &"down"
# Points on the drop's round end: enough that the stand-in reads as round at 4K.
const _ARC_POINTS: int = 16

var _pointing: StringName = RIGHT


## The kind's name: the kit's own part with a look of its own.
func piece_kind() -> StringName:
	return &"brass_hand"


## Points at the piece it lies beside: `left` of words points right, `above` a piece points down.
func point_from(side: StringName) -> void:
	var way: StringName = DOWN if side == &"above" else RIGHT
	if way == _pointing:
		return
	_pointing = way
	queue_redraw()


## `right` or `down`.
func pointing() -> StringName:
	return _pointing


func _draw() -> void:
	var row: KitLookEntry = entry_now()
	if row == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var right: bool = _pointing == RIGHT
	var radius: float = (size.y if right else size.x) * 0.5
	var centre: Vector2 = Vector2(radius, size.y * 0.5) if right else Vector2(size.x * 0.5, radius)
	var tip: Vector2 = Vector2(size.x, size.y * 0.5) if right else Vector2(size.x * 0.5, size.y)
	var toward: float = (tip - centre).angle()
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in _ARC_POINTS + 1:
		var angle: float = toward + PI * 0.25 + PI * 1.5 * float(i) / float(_ARC_POINTS)
		points.append(centre + Vector2.from_angle(angle) * radius)
	points.append(tip)
	draw_colored_polygon(points, _parts.look.ground(row.ground))
	if row.stroke_u > 0.0 and row.ink != &"" and _parts.units != null:
		var edge: PackedVector2Array = points.duplicate()
		edge.append(points[0])
		draw_polyline(edge, _parts.look.ink(row.ink), float(_parts.units.line_px(row.stroke_u)), true)
