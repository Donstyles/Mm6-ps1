## The working mark (GDD rule 6's table, Visual/Audio Marks): a brass wheel with a cut spoke that
## turns one of its 8 positions at a time while the game is busy. The kit turns it in `present`
## from the interface clock (`UiFormulas.working_position`, one tick every `working_step`), so it
## turns while the world is stopped or slowed (rule 43) and with interface motion off (lead ruling
## 2026-12-13: steady work, not a flash). It keeps its brightness: a turn is not a flash (rule 42).
## Drawn from the `working_mark` look row: its ground, its cut edge and spoke (`ink` at `stroke_u`).
## The screen that owns it says whether it shows (`visible`); the kit only turns it. Takes no focus.
##
## Example:
## [codeblock]
## var mark: KitWorkingMark = KitWorkingMark.new()
## mark.place_u = Rect2(600, 330, 12, 12)
## table.add_child(mark)   # under a screen's root: the kit turns it while the screen is shown
## [/codeblock]
@tool
class_name KitWorkingMark
extends KitPiece

## The positions it turns through (GDD Visual/Audio, Marks: "the working mark in 8 positions").
const POSITIONS: int = 8
# Points on the wheel's rim: enough that the stand-in reads as round at 4K.
const _RIM_POINTS: int = 24

var _position: int = 0


## The kind's name (`KitLookSchema.KINDS`).
func piece_kind() -> StringName:
	return &"working_mark"


## Sets the position, 0 to 7 (held into range); redraws only on a change.
func turn_to(at: int) -> void:
	var held: int = posmod(at, POSITIONS)
	if held == _position:
		return
	_position = held
	queue_redraw()


## The position now, 0 to 7; 0 is the spoke straight up, each tick an eighth of a turn clockwise.
func position() -> int:
	return _position


func _draw() -> void:
	var row: KitLookEntry = entry_now()
	if row == null or size.x <= 0.0 or size.y <= 0.0 or _parts == null or _parts.look == null:
		return
	var centre: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.5
	var rim: PackedVector2Array = PackedVector2Array()
	for i: int in _RIM_POINTS:
		rim.append(centre + Vector2.from_angle(TAU * float(i) / float(_RIM_POINTS)) * radius)
	draw_colored_polygon(rim, _parts.look.ground(row.ground))
	if row.ink == &"" or _parts.units == null:
		return
	var ink: Color = _parts.look.ink(row.ink)
	var width: float = float(_parts.units.line_px(maxf(row.stroke_u, 0.0)))
	var edge: PackedVector2Array = rim.duplicate()
	edge.append(rim[0])
	draw_polyline(edge, ink, width, true)
	var angle: float = -PI * 0.5 + TAU * float(_position) / float(POSITIONS)
	draw_line(centre, centre + Vector2.from_angle(angle) * (radius - width), ink, width * 2.0, true)
