## A focusable kit choice. The two diamond studs replace the brass hand.
@tool
extends KitChoice

const LETTERS: Font = preload("res://src/market/art/cinzel.ttf")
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
	var ground: Color = Color("ddb16e") if lit else Color("0d1222d9")
	var rim: Color = Color("ffe4a6") if focused else Color("aa8355b0")
	var ink: Color = Color("25160f") if lit else Color("f4e3ba")
	if is_unavailable():
		ink = Color("c2b9ae")
	if state == Look.PRESSED:
		ground = Color("bc8b50")
	draw_rect(Rect2(Vector2.ZERO, size), ground)
	draw_rect(Rect2(Vector2.ZERO, size), rim, false, maxf(1, unit * 0.65))
	if focused:
		for x: float in [14.0 * unit, size.x - 14.0 * unit]:
			draw_set_transform(Vector2(x, size.y * 0.5), PI / 4)
			draw_rect(Rect2(-2.2 * unit, -2.2 * unit, 4.4 * unit, 4.4 * unit), ink)
		draw_set_transform(Vector2.ZERO, 0)
	var words: String = _text_of(_reason_key) if state == Look.UNAVAILABLE_FOCUSED else _words()
	var px: int = roundi(13 * unit)
	var baseline: float = (size.y + LETTERS.get_ascent(px) - LETTERS.get_descent(px)) * 0.5
	draw_string(LETTERS, Vector2(0, baseline), words, HORIZONTAL_ALIGNMENT_CENTER, size.x, px, ink)
