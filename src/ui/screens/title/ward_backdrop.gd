## The stairs at moonrise. Keep the crest and title aligned to the kit's sheet
## even when the picture bleeds beyond it on a wide or tall display.
@tool
extends KitPlate

const STREET: Texture2D = preload("res://src/ui/screens/title/ward.jpg")
const LETTERS: Font = preload("res://src/market/art/EagleLake.ttf")
const GOLD: Color = Color("852319")
const OAK := preload("res://src/market/art/oak.png")
const VELLUM := preload("res://src/market/art/vellum.png")
const MOUNT := preload("res://src/market/art/mount.png")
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
	var board := Rect2(center+Vector2(-137,13)*unit,Vector2(274,334)*unit)
	draw_rect(Rect2(board.position+Vector2(4,5)*unit,board.size).grow(2*unit),Color(0,0,0,.5))
	draw_texture_rect(OAK,board,false)
	draw_texture_rect(VELLUM,board.grow(-10*unit),false)
	for i: int in 4:
		var x := board.position.x if i%2==0 else board.end.x
		var y := board.position.y if i<2 else board.end.y
		var flip := Vector2(1 if i%2==0 else -1,1 if i<2 else -1)
		draw_set_transform(Vector2(x,y),0.,flip*unit)
		draw_texture_rect(MOUNT,Rect2(0,0,24,24),false)
	draw_set_transform(center, 0, Vector2.ONE * unit)
	# Pendant, roof and three panes of the party's lantern.
	draw_line(Vector2(0, 13), Vector2(0, 29), GOLD, 0.7)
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
	var title: String = _text_of(&"title.name")
	var split: int = title.rfind(" ")
	_label(center + Vector2(0, 95) * unit, title.left(split) if split > 0 else title, 23, Color("2b1d13"))
	if split > 0:
		_label(center + Vector2(0, 130) * unit, title.substr(split + 1), 30, Color("2b1d13"))
	_label(center + Vector2(0, 156) * unit, _text_of(&"title.chapter"), 11, GOLD)

func _label(at: Vector2, words: String, em: int, ink: Color) -> void:
	var unit: float = _parts.units.ui_scale()
	var px: int = roundi(unit * em)
	var width: float = LETTERS.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if width > 224 * unit:
		px = floori(px * 224 * unit / width)
	at.x -= 140 * unit
	draw_string(LETTERS, at, words, HORIZONTAL_ALIGNMENT_CENTER, 280 * unit, px, ink)
