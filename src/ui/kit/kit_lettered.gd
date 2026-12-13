## The base of the kit's pieces that letter one line of words (rule 6: labels, choices): the words
## come through `Text` by `text_key`, set as their own `TextLine` (ADR-0011 Decision 3, P2) in the
## voice and ink of the piece's look row in its drawn state, at rule 35's body for that voice.
@tool
class_name KitLettered
extends KitPiece

# The size a face is measured at to find its body per em (story 013 measures the real faces).
const _PROBE_PX: int = 64

var _line: TextLine = TextLine.new()
var _font_px: int = 0


## The colour of the words in the drawn state: rule 7's ink of the look row.
func ink_color() -> Color:
	var row: KitLookEntry = entry_now()
	if row == null or row.ink == &"":
		return Color.MAGENTA
	return _parts.look.ink(row.ink)


## Where the words start, in absolute units: the piece's left edge plus its row's left margin.
func words_left_u() -> float:
	var row: KitLookEntry = entry_now()
	return rect_u().position.x + (row.margins_u.x if row != null else 0.0)


## The pixel size the words are set at (0 before the first lay out).
func font_px() -> int:
	return _font_px


func _reset_lettering() -> void:
	_line.clear()
	_font_px = 0
	var row: KitLookEntry = entry_now()
	if row == null or row.voice == &"" or _parts.units == null or _parts.units.ui_scale() <= 0.0:
		return
	var font: Font = _parts.look.face(row.voice)
	var per_em: float = font.get_height(_PROBE_PX) / float(_PROBE_PX)
	_font_px = _parts.units.font_px(UiFormulas.voice_body(row.voice, _parts.units.text_size()), per_em)
	if _font_px > 0:
		_line.add_string(_words(), font, _font_px)


func _draw() -> void:
	_draw_words()


# The words' left edge in pixels, inside the piece.
func _words_x_px() -> float:
	if _parts == null or _parts.units == null:
		return 0.0
	var units: UiUnits = _parts.units
	return float(units.origin_px(Vector2(words_left_u(), rect_u().position.y)).x - units.origin_px(rect_u().position).x)


# The line box's top in pixels, the words set level in the middle of the piece.
func _line_top_px() -> float:
	return floorf((size.y - _line.get_size().y) * 0.5)


func _draw_words() -> void:
	if _font_px <= 0:
		return
	_line.draw(get_canvas_item(), Vector2(_words_x_px(), _line_top_px()), ink_color())
