## A screen's status line (interface kit story 044, lead ruling 2026-12-14): one line of words that
## says what the game is doing, as the Loading sheet's "Loading". It takes focus, so a screen whose
## only content is a status has the one piece rule 11 asks for, and a screen reader says its words.
## Nothing acts on it (`can_act()` false: `confirm` and a click do nothing, not even the refusal cue),
## and it is never Unavailable: `set_unavailable` is refused, so a reader never says "unavailable".
## Its kind is `status_line`, drawn from its own look rows (a copy of the choice's Rest and Focused
## rows), so the one brass hand sits beside its words while it has focus. Its words are set in the
## middle of the piece, and the hand follows them.
##
## Example:
## [codeblock]
## var line: KitStatusLine = KitStatusLine.new()
## line.piece_id = &"working_line"
## line.text_key = &"loading.working"
## line.anchor_to = KitPiece.AnchorTo.SHEET
## line.place_u = Rect2(180, 170, 280, 20)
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
