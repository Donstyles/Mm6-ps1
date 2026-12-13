## The base of the kit's pieces that letter one line of words (rule 6: labels, choices): the words
## come through `Text` by `text_key`, set as their own `TextLine` (ADR-0011 Decision 3, P2) in the
## voice and ink of the piece's look row in its drawn state, at rule 35's body for that voice.
@tool
class_name KitLettered
extends KitPiece

var _line: TextLine = TextLine.new()
var _font_px: int = 0
var _font: Font = null
var _line_px: int = 0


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


## Rule 35's lines apart in whole pixels at the last lay out: the voice's fixed spacing, the face
## giving the body and the kit the leading (lead ruling 2026-12-13). 0 before the first lay out.
func line_px() -> int:
	return _line_px


## The voice whose face the words are set in: the look row's, the hand swapped for the reading face
## under plain lettering (rule 35). `&""` when the row letters nothing.
func lettering_voice() -> StringName:
	var row: KitLookEntry = entry_now()
	if row == null or row.voice == &"" or _parts == null or _parts.units == null:
		return &""
	return UiFormulas.lettering_voice(row.voice, _parts.units.plain_lettering())


## The face the words are set in at the last lay out; the engine's fallback face before it.
func lettering_font() -> Font:
	return _font if _font != null else ThemeDB.fallback_font


func _reset_lettering() -> void:
	_line.clear()
	if _measure_lettering():
		_line.add_string(_words(), _font, _font_px)


# Works out the face, the pixel size and the lines apart from the look row's voice, the text size
# and plain lettering (Decision 2 rules 3 and 4). False when the piece letters nothing.
func _measure_lettering() -> bool:
	_font_px = 0
	_line_px = 0
	_font = null
	var row: KitLookEntry = entry_now()
	if row == null or row.voice == &"" or _parts.units == null or _parts.units.ui_scale() <= 0.0:
		return false
	var units: UiUnits = _parts.units
	var voice: StringName = lettering_voice()
	_font = _parts.look.face(voice)
	_font_px = units.font_px(UiFormulas.voice_body(row.voice, units.text_size(), units.plain_lettering()),
			_parts.look.body_per_em(voice))
	_line_px = roundi(UiFormulas.voice_lines(row.voice, units.text_size(), units.plain_lettering()) * units.ui_scale())
	return _font_px > 0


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
