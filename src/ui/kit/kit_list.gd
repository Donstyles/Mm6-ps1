## Rule 6's list: a column of rows, each a child piece that takes focus, top first. Here only as
## far as navigation needs (story 008): a fresh `navigate` up or down with nothing beyond wraps to
## the other end (rule 12, ruling R63). Scrolling comes with story 032; the empty list's
## "nothing here" row with story 020.
@tool
class_name KitList
extends KitPiece


## The kind's name, a row of rule 6's table.
func piece_kind() -> StringName:
	return &"list"


## Its rows that take focus and are shown, top first.
func rows() -> Array[KitPiece]:
	var out: Array[KitPiece] = []
	for child: Node in get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece.visible and piece.takes_focus():
			out.append(piece)
	return out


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
