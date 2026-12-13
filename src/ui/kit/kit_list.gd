## Rule 6's list: a column of rows, each a child piece that takes focus, top first. A fresh
## `navigate` up or down with nothing beyond wraps to the other end (rule 12, ruling R63; story
## 008). An empty list shows one Unavailable row with its "nothing here" words, and that row takes
## focus (rule 15; story 020): `fill_empty` makes it (a `KitEmptyRow`) once, shows it while no other
## row is shown and hides it when one is back. It is not a choice: nothing acts on it. `lay_out` and `Focus.repair` call it. Scrolling comes with story
## 032.
##
## Example:
## [codeblock]
## var list: KitList = KitList.new()
## list.empty_key = &"ui.inventory.nothing_here"   # the list's "nothing here" words
## list.setup_piece(parts)
## screen.add_child(list)
## [/codeblock]
@tool
class_name KitList
extends KitPiece

## The node name and piece id of the "nothing here" row.
const EMPTY_ROW_ID: StringName = &"nothing_here"
## The "nothing here" row's kind, whose look rows letter it in the Unavailable ink with no stroke.
const EMPTY_ROW_KIND: StringName = &"empty_row"

## The `Text` key of the list's "nothing here" words, shown on its one row while it is empty.
@export var empty_key: StringName = &""

var _empty_row: KitEmptyRow = null
# Where the empty row stands: the first row's place and size when the list last had one.
var _first_row_u: Rect2 = Rect2()
var _first_row_seen: bool = false
var _no_words_told: bool = false


## The kind's name, a row of rule 6's table.
func piece_kind() -> StringName:
	return &"list"


## Its rows that take focus and are shown, top first; the "nothing here" row while it is shown.
func rows() -> Array[KitPiece]:
	var out: Array[KitPiece] = []
	for child: Node in get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece.visible and piece.takes_focus():
			out.append(piece)
	return out


## The "nothing here" row, or null before the list was first empty.
func empty_row() -> KitPiece:
	return _empty_row


## Rule 15: with no other row shown, shows the "nothing here" row (a `KitEmptyRow`, made once,
## Unavailable, the list's `empty_key` words, where the first row stood) and returns it; with a row shown, hides
## it and returns null. A list with no `empty_key` still shows the row, without words, and logs
## one fault. Does nothing in the editor.
func fill_empty() -> KitPiece:
	if Engine.is_editor_hint():
		return null
	var first: KitPiece = _first_row()
	if first != null:
		_first_row_u = first.place_u
		_first_row_seen = true
		if _empty_row != null and _empty_row.visible:
			_empty_row.visible = false
		return null
	if _empty_row == null:
		_make_empty_row()
	elif not _empty_row.visible:
		_empty_row.visible = true
	_empty_row.place_u = _empty_place_u()
	_empty_row.lay_out(rect_u().position)
	return _empty_row


## Shows or hides the "nothing here" row first, then places itself and its rows.
func lay_out(parent_origin_u: Vector2) -> void:
	fill_empty()
	super.lay_out(parent_origin_u)


## Down from anywhere goes to the first row, up to the last; left and right do not wrap a list.
func wrap_from(from: KitPiece, dir: ActionEvent.Dir) -> KitPiece:
	var shown: Array[KitPiece] = rows()
	if shown.is_empty() or not shown.has(from):
		return null
	match dir:
		ActionEvent.Dir.DOWN:
			return shown[0]
		ActionEvent.Dir.UP:
			return shown[shown.size() - 1]
	return null


# The first shown row that takes focus, the "nothing here" row aside; no array is made.
func _first_row() -> KitPiece:
	for child: Node in get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece != _empty_row and piece.visible and piece.takes_focus():
			return piece
	return null


# The first row's place when the list had one, else the list's top at its own width and
# `min_target` high (rule 9's smallest target).
func _empty_place_u() -> Rect2:
	if _first_row_seen:
		return _first_row_u
	var high: float = 0.0
	if _parts != null and _parts.units != null and _parts.units.knobs() != null:
		high = _parts.units.knobs().min_target
	return Rect2(0.0, 0.0, place_u.size.x, high)


func _make_empty_row() -> void:
	_empty_row = KitEmptyRow.new()
	_empty_row.name = EMPTY_ROW_ID
	_empty_row.piece_id = EMPTY_ROW_ID
	_empty_row.text_key = empty_key
	_empty_row.anchor_to = AnchorTo.PARENT
	_empty_row.set_unavailable(true)
	_empty_row.setup_piece(_parts)
	add_child(_empty_row)
	if empty_key == &"" and not _no_words_told:
		_no_words_told = true
		if _parts != null and _parts.logger != null:
			_parts.logger.fault(&"kit", "list '%s' is empty and has no \"nothing here\" words (empty_key)"
					% piece_id)
