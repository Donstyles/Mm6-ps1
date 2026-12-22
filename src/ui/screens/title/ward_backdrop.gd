## The stairs at moonrise. Keep the crest and title aligned to the kit's sheet
## even when the picture bleeds beyond it on a wide or tall display.
@tool
extends KitPlate

const STREET: Texture2D = preload("res://src/ui/screens/title/ward.jpg")
const LETTERS: Font = preload("res://src/market/art/cinzel.ttf")
const GOLD: Color = Color("e4b975")
var decorated: bool = false

func _draw() -> void:
	if not decorated:
		super()
		return
	var photo: Vector2 = STREET.get_size()
	photo *= maxf(size.x / photo.x, size.y / photo.y)
	draw_texture_rect(STREET, Rect2((size - photo) * 0.5, photo), false)
	var unit: float = _parts.units.ui_scale()
	var center: Vector2 = Vector2(_parts.units.origin_px(_parts.units.sheet_frame().position)) + Vector2(156, 0) * unit
	var column: float = size.x / 160.0
	for i: int in 160:
		var x: float = column * i
		var fade: float = smoothstep(-90.0, 245.0, (x - center.x) / unit)
		draw_rect(Rect2(floorf(x), 0, floorf(x + column) - floorf(x), size.y),
				Color(0.026, 0.042, 0.085, lerpf(0.94, 0.07, fade)))
	draw_rect(Rect2(Vector2.ZERO, size).grow(-9 * unit), Color("e3b36280"), false, maxf(1, unit * 0.6))
	draw_set_transform(center, 0, Vector2.ONE * unit)
	# Pendant, roof and three panes of the party's lantern.
	draw_line(Vector2(0, 9), Vector2(0, 29), GOLD, 0.7)
	draw_polyline(PackedVector2Array([Vector2(0, 25), Vector2(14, 43), Vector2(0, 61),
			Vector2(-14, 43), Vector2(0, 25)]), GOLD, 0.6, true)
	draw_colored_polygon(PackedVector2Array([Vector2(-8, 39), Vector2(0, 33), Vector2(8, 39)]), GOLD)
	for x: int in [-5, 0, 5]:
		draw_rect(Rect2(x - 1.6, 40.5, 3.2, 8), Color("ffedba"))
	draw_colored_polygon(PackedVector2Array([Vector2(-7, 50), Vector2(0, 55), Vector2(7, 50)]), GOLD)
	for side: int in [-1, 1]:
		draw_line(Vector2(66 * side, 151), Vector2(106 * side, 151), GOLD, 0.6)
		draw_circle(Vector2(109 * side, 151), 1.5, GOLD)
	draw_set_transform(Vector2.ZERO, 0)
	var title: String = _text_of(&"title.name").to_upper()
	var split: int = title.rfind(" ")
	_label(center + Vector2(0, 95) * unit, title.left(split) if split > 0 else title, 26, Color("f6e5c4"))
	if split > 0:
		_label(center + Vector2(0, 130) * unit, title.substr(split + 1), 36, Color("ffe6af"))
	_label(center + Vector2(0, 156) * unit, _text_of(&"title.chapter").to_upper(), 13, GOLD)

func _label(at: Vector2, words: String, em: int, ink: Color) -> void:
	var unit: float = _parts.units.ui_scale()
	var px: int = roundi(unit * em)
	var width: float = LETTERS.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if width > 275 * unit:
		px = floori(px * 275 * unit / width)
	at.x -= 140 * unit
	draw_string(LETTERS, at + Vector2(0, 1.5 * unit), words, HORIZONTAL_ALIGNMENT_CENTER, 280 * unit, px, Color.BLACK)
	draw_string(LETTERS, at, words, HORIZONTAL_ALIGNMENT_CENTER, 280 * unit, px, ink)
