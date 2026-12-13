## Every piece of the kit (ADR-0011 Decision 3): a `Control` that takes no engine input, whose
## place is in units. In the game `place_u` against `anchor_to` is the source and `position` and
## `size` are outputs of `lay_out()`, the only place they are written (Guideline 2). Subclasses
## are rule 6's kinds; they draw in `_draw()` from their look entry.
##
## Example:
## [codeblock]
## var plate: KitPiece = KitPiece.new()
## plate.place_u = Rect2(20, 20, 100, 30)
## plate.anchor_to = KitPiece.AnchorTo.SHEET
## plate.setup_piece(parts)   # before add_child
## parent.add_child(plate)
## plate.lay_out(Vector2.ZERO)
## [/codeblock]
@tool
class_name KitPiece
extends Control

## What `place_u` is measured from (rule 4); the same numbers as `UiFormulas.ANCHOR_*`.
## Named `AnchorTo`, not the ADR's `Anchor`, which
## shadows `Control.Anchor` (a parse error on 4.7.2).
enum AnchorTo { PARENT = 0, SHEET = 1, EDGE_TOP_LEFT = 2, EDGE_TOP = 3, EDGE_TOP_RIGHT = 4,
	EDGE_LEFT = 5, EDGE_RIGHT = 6, EDGE_BOTTOM_LEFT = 7, EDGE_BOTTOM = 8, EDGE_BOTTOM_RIGHT = 9 }
## Rule 7's five states.
enum Look { REST = 0, FOCUSED = 1, PRESSED = 2, UNAVAILABLE = 3, UNAVAILABLE_FOCUSED = 4 }

## The piece's id, unique in its screen.
@export var piece_id: StringName = &""
## Its place in units against `anchor_to`.
@export var place_u: Rect2 = Rect2()
## What `place_u` is measured from.
@export var anchor_to: AnchorTo = AnchorTo.PARENT
## Its words' key in `Text`.
@export var text_key: StringName = &""
## The act a HUD piece carries out (Decision 5).
@export var act_id: StringName = &""
## Rule 12's named neighbour up: the `piece_id` `navigate` up goes to before formula 4; empty for none.
@export var neighbour_up: StringName = &""
## The named neighbour down, as `neighbour_up`.
@export var neighbour_down: StringName = &""
## The named neighbour to the left, as `neighbour_up`.
@export var neighbour_left: StringName = &""
## The named neighbour to the right, as `neighbour_up`.
@export var neighbour_right: StringName = &""

var _parts: KitParts = null
var _look: Look = Look.REST
var _unavailable: bool = false
var _reason_key: StringName = &""
var _abs_u: Rect2 = Rect2()
var _laid_px: Rect2i = Rect2i()
var _laid_revision: int = -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ACCESSIBILITY if takes_focus() else Control.FOCUS_NONE
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


func _get_minimum_size() -> Vector2:
	return Vector2.ZERO


## Before `add_child`: stores the parts only. Not `setup`, which a root's own `setup(...)` could not
## override (P6).
func setup_piece(parts: KitParts) -> void:
	_parts = parts


## Places itself in pixels from `place_u` against `anchor_to` (the parent's box starting at
## `parent_origin_u`, absolute units), resets its lettering, then lays out its child pieces.
func lay_out(parent_origin_u: Vector2) -> void:
	if _parts == null or _parts.units == null:
		return
	var units: UiUnits = _parts.units
	_abs_u = units.anchor_rect(place_u, anchor_to, parent_origin_u)
	var px: Rect2i = units.rect_px(_abs_u)
	var origin: Vector2i = units.origin_px(parent_origin_u)
	position = Vector2(px.position - origin)
	size = Vector2(px.size)
	_reset_lettering()
	if px != _laid_px or units.revision() != _laid_revision:
		_laid_px = px
		_laid_revision = units.revision()
		queue_redraw()
	for child: Node in get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null:
			piece.lay_out(_abs_u.position)


## The absolute unit rect of the last `lay_out`.
func rect_u() -> Rect2:
	return _abs_u


## True for the kinds that take focus (rule 6). The base takes none.
func takes_focus() -> bool:
	return false


## The kind's name, a row of rule 6's table.
func piece_kind() -> StringName:
	return &"piece"


## True when `confirm` and a click act on it (rule 16). False only for a piece that just shows words
## and takes focus, as a list's "nothing here" row (`KitEmptyRow`): the kit then does nothing.
func can_act() -> bool:
	return true


## The named neighbour's `piece_id` for `dir`, or empty (rule 12).
func neighbour(dir: ActionEvent.Dir) -> StringName:
	match dir:
		ActionEvent.Dir.UP:
			return neighbour_up
		ActionEvent.Dir.DOWN:
			return neighbour_down
		ActionEvent.Dir.LEFT:
			return neighbour_left
		ActionEvent.Dir.RIGHT:
			return neighbour_right
	return &""


## Left and right on a stepper or a slider (rule 12): `delta` is -1 or 1. True when the piece took
## the step itself, so focus does not move. The base takes none.
func side_step(_delta: int) -> bool:
	return false


## Where `navigate` goes when nothing lies beyond `from`, one of this piece's own, on a fresh press
## (rule 12): a list or a grid wraps. Null for the base, which does not wrap.
func wrap_from(_from: KitPiece, _dir: ActionEvent.Dir) -> KitPiece:
	return null


## The look it is drawn in now.
func look() -> Look:
	return _look


## Sets the look; redraws only on a change.
func set_look(new_look: Look) -> void:
	if new_look == _look:
		return
	_look = new_look
	_reset_lettering()
	queue_redraw()


## Unavailable keeps place and focus (rule 8); `reason_key` is shown on the reason line.
func set_unavailable(on: bool, reason_key: StringName = &"") -> void:
	if on == _unavailable and reason_key == _reason_key:
		return
	_unavailable = on
	_reason_key = reason_key
	_reset_lettering()
	queue_redraw()


## The state it is drawn in: the look set, or while unavailable (rule 8) Unavailable, or
## Unavailable with focus when the look set has focus (an unavailable piece is never drawn Pressed).
func drawn_look() -> Look:
	if not _unavailable:
		return _look
	if _look == Look.REST or _look == Look.UNAVAILABLE:
		return Look.UNAVAILABLE
	return Look.UNAVAILABLE_FOCUSED


## Its look row in the drawn state, else its Rest row, else null (no look handed, or no row).
func entry_now() -> KitLookEntry:
	if _parts == null or _parts.look == null:
		return null
	var row: KitLookEntry = _parts.look.entry(_look_kind(), drawn_look())
	return row if row != null else _parts.look.entry(_look_kind(), Look.REST)


## True while unavailable.
func is_unavailable() -> bool:
	return _unavailable


## The key of the reason set with `set_unavailable`; the reason line shows it while unavailable.
func reason_key() -> StringName:
	return _reason_key


## Appends itself, then its shown child pieces, in tree order.
func describe(out: Array[PieceState]) -> void:
	var state: PieceState = PieceState.new()
	access_fill(state)
	out.append(state)
	for child: Node in get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece.visible:
			piece.describe(out)


## What the accessibility update sends; tests call it headless.
func access_fill(state: PieceState) -> void:
	state.piece_id = piece_id
	state.kind = piece_kind()
	state.look = _look
	state.words = _words()
	state.rect_u = _abs_u
	state.shown = visible
	state.focusable = takes_focus()
	state.reason = _text_of(_reason_key) if _unavailable else ""


## The kind whose look rows it draws from; its own kind unless a subclass draws another's.
func _look_kind() -> StringName:
	return piece_kind()


## Subclasses with lettering reset their text lines here (called by `lay_out`).
func _reset_lettering() -> void:
	pass


## The piece's words, through `Text`.
func _words() -> String:
	return _text_of(text_key)


func _text_of(key: StringName) -> String:
	if key == &"" or _parts == null or _parts.text == null:
		return ""
	return _parts.text.line(key)
