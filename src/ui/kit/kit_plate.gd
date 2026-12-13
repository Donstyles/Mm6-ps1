## Rule 6's plate: an opaque ground that is a made thing, holding other pieces; takes no focus.
## Drawn as its ground's flat tone while the look names no material (lead ruling 2026-12-13);
## the nine-slice and its shadow (ADR-0011 Decision 3) draw once a material ships.
@tool
class_name KitPlate
extends KitPiece

## The look rows it draws from: `plate`, or `table_top` for the table a sheet lies on (rule 10).
@export var look_kind: StringName = &"plate"


## The kind's name, a row of rule 6's table.
func piece_kind() -> StringName:
	return &"plate"


func _look_kind() -> StringName:
	return look_kind


func _draw() -> void:
	var row: KitLookEntry = entry_now()
	if row == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), _parts.look.ground(row.ground))
