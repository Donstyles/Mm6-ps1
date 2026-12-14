## A screen's status line (interface kit story 044, lead ruling 2026-12-14; rule 6's Status line,
## amended 2026-12-14): one line of words that says what the game is doing, as the Loading sheet's
## "Loading". It takes focus, so a screen whose only content is a status has the one piece rule 11
## asks for, and a screen reader says its words. Nothing acts on it (`can_act()` false: `confirm`
## and a click do nothing, not even the refusal cue; rules 41 and 44), and it is never Unavailable:
## `set_unavailable` is refused, so a reader never says "unavailable". Rule 7 (story 046): a piece
## that cannot act has no Focused or Pressed look, so it is always drawn as at Rest (`drawn_look()`),
## from its own `status_line` rows, whose focused row equals its Rest row: ink, no stroke, and no
## brass hand (`hand_side()` is `none`, so `Focus` hides the hand). `look()` still says Focused,
## so the reader knows where focus is. Its words are set in the middle of the piece. Read lettering
## sits on vellum: on a bare table it lies on a vellum slip (a `KitPlate`, look kind `plate`).
##
## Example:
## [codeblock]
## var line: KitStatusLine = KitStatusLine.new()
## line.piece_id = &"working_line"
## line.text_key = &"loading.working"
## line.anchor_to = KitPiece.AnchorTo.SHEET
## line.place_u = Rect2(260, 170, 120, 20)
## slip.add_child(line)   # slip: a KitPlate, look kind `plate` (vellum)
## [/codeblock]
@tool
class_name KitStatusLine
extends KitChoice

## The kind's name, a row of the kit's look table (`KitLookSchema.KINDS`).
const KIND: StringName = &"status_line"

# Units the words are moved right from the left margin to sit in the middle, at the last lay out.
var _centre_u: float = 0.0


## The kind's name: `KIND`.
func piece_kind() -> StringName:
	return KIND


## False: nothing acts on a line that only says what the game is doing.
func can_act() -> bool:
	return false


## Rest, whatever look focus set: a piece that cannot act has no Focused and no Pressed look
## (rule 7, amended 2026-12-14). `look()` keeps the look set, so focus is still known.
func drawn_look() -> Look:
	return Look.REST


## Refused: a status line is never Unavailable (a reader would say "unavailable"). Does nothing.
func set_unavailable(_on: bool, _reason_key: StringName = &"") -> void:
	pass


## Where the words start, in absolute units: the left margin, then half the room the words leave.
func words_left_u() -> float:
	return super.words_left_u() + _centre_u


func _reset_lettering() -> void:
	_centre_u = 0.0
	super._reset_lettering()
	if _font_px <= 0 or _parts == null or _parts.units == null or _parts.units.ui_scale() <= 0.0:
		return
	var spare_px: float = maxf(0.0, _room_px - _full_px)
	_centre_u = floorf(spare_px * 0.5) / _parts.units.ui_scale()
