## Rule 8's reason line (Interface foundation rule 8 and its UI table; ADR-0011 Decision 3): one
## line of words, in the `reason_line` look row's voice and ink, that says why the piece with focus
## cannot be used. A screen places one in its scene, in one fixed place; it takes no focus. The kit
## is its only writer: `Kit.present` shows the focused piece's reason key while that piece is
## Unavailable, and nothing otherwise. Story 014 adds the full words of a shortened piece.
##
## Example:
## [codeblock]
## var line: KitReasonLine = KitReasonLine.new()
## line.place_u = Rect2(20, 204, 280, 20)
## sheet.add_child(line)                 # in the screen's scene, before setup_pieces
## line.show_reason(&"title.load.unavailable")   # the kit's present step only
## [/codeblock]
@tool
class_name KitReasonLine
extends KitLettered

var _shown_key: StringName = &""


## The kind's name, a row of rule 6's table and of the look rows.
func piece_kind() -> StringName:
	return &"reason_line"


## Called by the kit's present step: shows the words of `reason_key`, or nothing for `&""`.
## Resets the lettering and redraws only on a change.
func show_reason(reason_key: StringName) -> void:
	if reason_key == _shown_key:
		return
	_shown_key = reason_key
	_reset_lettering()
	queue_redraw()


## The key shown now; `&""` when the line is empty.
func shown_key() -> StringName:
	return _shown_key


## The words shown now, through `Text`; empty when the line is empty.
func shown_words() -> String:
	return _words()


# The line's words are the reason shown, never a key of its own.
func _words() -> String:
	return _text_of(_shown_key)
