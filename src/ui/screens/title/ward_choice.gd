## A focusable kit choice. Dark ink with a brass pointer beside the current entry.
@tool
extends KitChoice

const LETTERS: Font = preload("res://src/market/art/Quintessential.ttf")
var decorated: bool = false

func hand_rect_u() -> Rect2:
	return Rect2() if decorated else super()

func _draw() -> void:
	if not decorated:
		super()
		return
	var state: Look = drawn_look()
	var focused: bool = state in [Look.FOCUSED, Look.PRESSED, Look.UNAVAILABLE_FOCUSED]
	var lit: bool = focused and not is_unavailable()
	var unit: float = size.y / 33.0
	var ink := Color("882019") if lit else Color("2b1d13")
	if is_unavailable(): ink = Color("624831")
	if focused:
		var tip := Vector2(18,16.5)*unit
		var shape := PackedVector2Array([tip+Vector2(-11,-5)*unit,tip,tip+Vector2(-11,5)*unit])
		draw_colored_polygon(shape,Color("d69433"))
		shape.append(shape[0])
		draw_polyline(shape,Color("502b16"),maxf(1.,.55*unit),true)
		draw_line(Vector2(28,30)*unit,Vector2(172,29)*unit,ink,unit if state==Look.PRESSED else .55*unit,true)
	var words: String = _text_of(_reason_key) if state == Look.UNAVAILABLE_FOCUSED else _words()
	var px: int = roundi(16 * unit)
	while px>9 and LETTERS.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>154*unit: px -= 1
	var baseline: float = (size.y + LETTERS.get_ascent(px) - LETTERS.get_descent(px)) * 0.5
	draw_string(LETTERS, Vector2(0, baseline), words, HORIZONTAL_ALIGNMENT_CENTER, size.x, px, ink)
