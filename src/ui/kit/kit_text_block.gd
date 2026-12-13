## Rule 6's text block: wrapped words in the reading face (ADR-0011 Decision 9: a `TextParagraph`
## with `BREAK_ADAPTIVE`), lines rule 35's spacing apart (12 units at Standard, by the text size's
## factor): the face gives the body and the block adds the leading (lead ruling 2026-12-13). It
## draws only the lines its box holds; scrolling a longer text is formula 7's (story 032). It takes
## no focus until it scrolls.
##
## Example:
## [codeblock]
## var block: KitTextBlock = KitTextBlock.new()
## block.place_u = Rect2(20, 232, 520, 80)
## block.text_key = &"ui.kit_sheet.text_block"
## sheet.add_child(block)    # in the screen's scene, before setup_pieces
## [/codeblock]
@tool
class_name KitTextBlock
extends KitLettered

const _BREAKS: int = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE

var _paragraph: TextParagraph = TextParagraph.new()
var _shown: int = 0


## The kind's name, a row of rule 6's table and of the look rows.
func piece_kind() -> StringName:
	return &"text_block"


## How many lines the words break into at the last lay out.
func line_count() -> int:
	return _paragraph.get_line_count()


## How many of them the box holds and the block draws.
func lines_shown() -> int:
	return _shown


## The top of line `index` inside the piece, in pixels: `index` lines apart from the top.
func line_top_px(index: int) -> float:
	return float(index * line_px())


func _reset_lettering() -> void:
	_paragraph.clear()
	_shown = 0
	if not _measure_lettering():
		return
	var row: KitLookEntry = entry_now()
	var margins_px: float = (row.margins_u.x + row.margins_u.z) * _parts.units.ui_scale() if row != null else 0.0
	_paragraph.break_flags = _BREAKS
	_paragraph.width = maxf(1.0, size.x - margins_px)
	_paragraph.add_string(_words(), _font, _font_px)
	var face_px: float = _font.get_height(_font_px)
	var count: int = _paragraph.get_line_count()
	while _shown < count and line_top_px(_shown) + face_px <= size.y:
		_shown += 1


func _draw() -> void:
	if _font_px <= 0:
		return
	var canvas: RID = get_canvas_item()
	var left: float = _words_x_px()
	var ink: Color = ink_color()
	for index: int in _shown:
		_paragraph.draw_line(canvas, Vector2(left, line_top_px(index)), index, ink)
