## Rule 6's text block: wrapped words in the reading face (ADR-0011 Decision 9: a `TextParagraph`
## with `BREAK_ADAPTIVE`, so a word wider than the block is broken at its edge and no other is),
## lines rule 35's spacing apart (12 units at Standard, by the text size's factor): the face gives
## the body and the block adds the leading (lead ruling 2026-12-13). It draws only the lines its box
## holds, from `first_line()` down, inside its row's left and right margins. Story 014 (rule 37 and
## the Edge Cases): the block remembers the first character of the line scrolled to its top, and
## each lay out (a text size change, a resize) sets the words again and puts the line holding that
## character at the top, held by formula 7's last clamp, so the reader keeps their place. Scrolling
## by focus and wheel is formula 7's (story 032). It takes no focus until it scrolls.
##
## Example:
## [codeblock]
## var block: KitTextBlock = KitTextBlock.new()
## block.place_u = Rect2(20, 232, 240, 80)
## block.text_key = &"ui.kit_sheet.text_block"
## sheet.add_child(block)    # in the screen's scene, before setup_pieces
## block.scroll_to_line(39)  # after a lay out: the fortieth line at the top
## [/codeblock]
@tool
class_name KitTextBlock
extends KitLettered

const _BREAKS: int = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE

var _paragraph: TextParagraph = TextParagraph.new()
var _visible: int = 0
var _first: int = 0
var _anchor_char: int = 0


## The kind's name, a row of rule 6's table and of the look rows.
func piece_kind() -> StringName:
	return &"text_block"


## How many lines the words break into at the last lay out.
func line_count() -> int:
	return _paragraph.get_line_count()


## How many of them the box holds and the block draws, from `first_line()` down.
func lines_shown() -> int:
	return mini(_visible, maxi(0, line_count() - _first))


## The top of the row `index` lines below the first line shown, inside the piece, in pixels.
func line_top_px(index: int) -> float:
	return float(index * line_px())


## The line drawn at the top of the box.
func first_line() -> int:
	return _first


## Scrolls so that line `index` is at the top, held to formula 7's last clamp (no further than the
## last box of lines), and remembers its first character for the next lay out.
func scroll_to_line(index: int) -> void:
	var count: int = line_count()
	_first = clampi(index, 0, maxi(0, count - _visible))
	_anchor_char = line_start_char(_first) if count > 0 else 0
	queue_redraw()


## The index in the words of line `index`'s first character; 0 when there is no such line.
func line_start_char(index: int) -> int:
	if index < 0 or index >= line_count():
		return 0
	return _paragraph.get_line_range(index).x


## The line holding the character at `char_index` in the words: the last line past their end.
func line_of_char(char_index: int) -> int:
	var count: int = line_count()
	for index: int in count:
		if char_index < _paragraph.get_line_range(index).y:
			return index
	return maxi(0, count - 1)


## True when the character at `char_index` is on a line the block draws now.
func char_in_view(char_index: int) -> bool:
	var line: int = line_of_char(char_index)
	return line_count() > 0 and line >= _first and line < _first + lines_shown()


## The width of line `index` as set, in pixels.
func line_width_px(index: int) -> float:
	return _paragraph.get_line_width(index)


## The width the lines are broken to, in pixels: the piece's width less its row's margins.
func words_width_px() -> float:
	return _paragraph.width if _font_px > 0 else 0.0


## A block is never shortened: its words break and scroll (rule 37).
func is_shortened() -> bool:
	return false


func _reset_lettering() -> void:
	_paragraph.clear()
	_visible = 0
	if not _measure_lettering():
		return
	_paragraph.break_flags = _BREAKS
	_paragraph.width = maxf(1.0, _words_room_px())
	_paragraph.add_string(_words(), _font, _font_px)
	var face_px: float = _font.get_height(_font_px)
	var count: int = _paragraph.get_line_count()
	while _visible < count and line_top_px(_visible) + face_px <= size.y:
		_visible += 1
	_first = clampi(line_of_char(_anchor_char), 0, maxi(0, count - _visible))


func _draw() -> void:
	if _font_px <= 0:
		return
	var canvas: RID = get_canvas_item()
	var left: float = _words_x_px()
	var ink: Color = ink_color()
	for index: int in lines_shown():
		_paragraph.draw_line(canvas, Vector2(left, line_top_px(index)), _first + index, ink)
