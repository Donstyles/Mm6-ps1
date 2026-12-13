## Rule 6's choice: a line of words that can be chosen; takes focus. Each of rule 7's five states
## is drawn by shape from its look row: `stroke` (none, under, through) at `stroke_u`, and where
## the brass hand lies (`hand`, `hand_gap_u`), so the states survive greyscale. The hand itself is
## one `KitHand`, placed at `hand_rect_u()` by whoever draws focus (`Focus`, story 008; the kit
## sheet here).
@tool
class_name KitChoice
extends KitLettered

## The look rows' word for no stroke and no hand.
const NONE: StringName = &"none"
## The hand's own look row.
const HAND_KIND: StringName = &"brass_hand"


## True: a choice takes focus (rule 6).
func takes_focus() -> bool:
	return true


## The kind's name, a row of rule 6's table.
func piece_kind() -> StringName:
	return &"choice"


## The stroke of the drawn state: `none`, `under` or `through`.
func stroke_kind() -> StringName:
	var row: KitLookEntry = entry_now()
	return row.stroke if row != null else NONE


## The stroke's width in pixels; 0 when the drawn state has none.
func stroke_px() -> int:
	var row: KitLookEntry = entry_now()
	if row == null or row.stroke == NONE or _parts.units == null:
		return 0
	return _parts.units.line_px(row.stroke_u)


## Where the brass hand lies in the drawn state: `none`, `left` or `above`.
func hand_side() -> StringName:
	var row: KitLookEntry = entry_now()
	return row.hand if row != null else NONE


## The brass hand's absolute unit rect in the drawn state: at the words' left, its point
## `hand_gap_u` short of them and level with the piece's middle; an empty rect when no hand.
func hand_rect_u() -> Rect2:
	var row: KitLookEntry = entry_now()
	if row == null or row.hand == NONE:
		return Rect2()
	var hand_row: KitLookEntry = _parts.look.entry(HAND_KIND, Look.REST)
	if hand_row == null:
		return Rect2()
	var hand_size: Vector2 = hand_row.size_u
	var middle: Vector2 = rect_u().get_center()
	if row.hand == &"above":
		return Rect2(Vector2(middle.x - hand_size.x * 0.5, rect_u().position.y - row.hand_gap_u - hand_size.y), hand_size)
	var end_x: float = words_left_u() - row.hand_gap_u
	return Rect2(Vector2(end_x - hand_size.x, middle.y - hand_size.y * 0.5), hand_size)


func _draw() -> void:
	_draw_words()
	var width_px: int = stroke_px()
	if width_px <= 0 or _font_px <= 0:
		return
	var top: float = _line_top_px()
	var box_h: float = _line.get_line_ascent() + _line.get_line_descent()
	var y: float = top + box_h - float(width_px)
	if stroke_kind() == &"through":
		y = top + floorf((box_h - float(width_px)) * 0.5)
	draw_rect(Rect2(_words_x_px(), y, _line.get_line_width(), float(width_px)), ink_color())
