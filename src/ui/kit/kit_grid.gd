## Rule 6's grid: cells in rows of `columns`, its child pieces in reading order (left to right,
## then top to bottom). Here only as far as navigation needs (story 008): a fresh `navigate` with
## nothing beyond wraps to the far end of the same column (up and down) or row (left and right),
## rule 12 and ruling R63. Cells that are hidden or take no focus are skipped.
@tool
class_name KitGrid
extends KitPiece

## Cells in a row.
@export var columns: int = 1


## The kind's name, a row of rule 6's table.
func piece_kind() -> StringName:
	return &"grid"


## Its cells in reading order, shown or not; their index gives row and column.
func cells() -> Array[KitPiece]:
	var out: Array[KitPiece] = []
	for child: Node in get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null:
			out.append(piece)
	return out


## The far end of `from`'s column or row, opposite `dir`: down goes to the column's top cell, up to
## its bottom, right to the row's first, left to its last. Null when `from` is not a cell.
func wrap_from(from: KitPiece, dir: ActionEvent.Dir) -> KitPiece:
	var all: Array[KitPiece] = cells()
	var index: int = all.find(from)
	var width: int = maxi(1, columns)
	if index < 0:
		return null
	var row: int = index / width
	var column: int = index % width
	var line: Array[KitPiece] = []
	if dir == ActionEvent.Dir.UP or dir == ActionEvent.Dir.DOWN:
		var at: int = column
		while at < all.size():
			line.append(all[at])
			at += width
	else:
		for at: int in range(row * width, mini(all.size(), (row + 1) * width)):
			line.append(all[at])
	if dir == ActionEvent.Dir.UP or dir == ActionEvent.Dir.LEFT:
		line.reverse()
	for cell: KitPiece in line:
		if cell.visible and cell.takes_focus():
			return cell
	return null
