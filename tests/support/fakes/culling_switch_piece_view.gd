## Place pipeline story 077: a `PieceView` over the held place's real one (`LoadedPlace.piece_view()`)
## that lets the culling picture check draw the same eye with culling on and off through ONE real
## `PieceCuller`, so every show and hide still goes through the culler's own door.
##
## In table mode every query is the real table's. `force_row(row)` makes the next `piece_at` answer
## a stand-in piece number past the place's pieces (two of them, taken in turn, so the culler always
## sees a new eye piece), and `row_of` of that stand-in copies `row`: the culler applies it as the
## eye's row. A row with every bit set is culling off; the eye's own row plus one bit names which
## hidden piece a differing picture was missing. `use_table()` returns to table mode: the next
## `piece_at` is the real piece again, and the culler applies its real row.
##
## `plant_miss(row_piece, piece)` clears one bit in one row (piece `piece` in piece `row_piece`'s
## row) of every row the table hands out: the planted sampling miss of story 077's criterion 2.
##
## Hand it to the culler only after the culler has taken the place in table mode (the culler asks
## `piece_at` of each part's centre when it takes a place). Main thread only. Allocates nothing
## after `force_row` and `plant_miss` are given their rows.
##
## Example:
## [codeblock]
## var view: CullingSwitchPieceView = CullingSwitchPieceView.new(ledger.piece_view())
## var culler: PieceCuller = PieceCuller.new(view, ledger.render_view())
## culler.cull_step(eye)                       # takes the place, applies the eye's real row
## view.force_row(view.full_row())            # culling off
## culler.cull_step(eye)
## view.use_table()                            # culling on
## culler.cull_step(eye)
## [/codeblock]
class_name CullingSwitchPieceView
extends PieceView

var _inner: PieceView
var _forced: bool = false
var _forced_row: PackedByteArray = PackedByteArray()
# Which of the two stand-in pieces the next forced `piece_at` answers (0 or 1).
var _flip: int = 0
var _plant_row: int = -1
var _plant_piece: int = -1


## A view over `inner`, in table mode with nothing planted.
func _init(inner: PieceView) -> void:
	_inner = inner


## A row with every piece's and far form's bit set and none past them: culling off. Allocates.
func full_row() -> PackedByteArray:
	var row: PackedByteArray = PackedByteArray()
	row.resize(_inner.row_byte_count())
	row.fill(0)
	for i: int in _inner.piece_count() + _inner.far_form_count():
		row[i >> 3] |= 1 << (i & 7)
	return row


## Piece `a`'s row as the table hands it out (with any planted miss). Allocates.
func table_row(a: int) -> PackedByteArray:
	var row: PackedByteArray = PackedByteArray()
	row.resize(_inner.row_byte_count())
	row_of(a, row)
	return row


## The next `cull_step` applies `row` (`row_byte_count()` bytes) as the eye's row.
func force_row(row: PackedByteArray) -> void:
	_forced_row = row
	_forced = true
	_flip = 1 - _flip


## The next `cull_step` applies the real eye piece's row.
func use_table() -> void:
	_forced = false


## Clears piece `piece`'s bit in piece `row_piece`'s row; -1 for either plants nothing.
func plant_miss(row_piece: int, piece: int) -> void:
	_plant_row = row_piece
	_plant_piece = piece


## The stand-in piece a forced row is applied under: past every piece of the place.
func stand_in_piece() -> int:
	return _inner.piece_count() + _flip


func piece_at(point: Vector3) -> int:
	if _forced:
		return stand_in_piece()
	return _inner.piece_at(point)


func piece_count() -> int:
	return _inner.piece_count()


func far_form_count() -> int:
	return _inner.far_form_count()


func cell_of_piece(piece: int) -> int:
	return _inner.cell_of_piece(piece)


func room_of_piece(piece: int) -> int:
	return _inner.room_of_piece(piece)


func has_piece(piece: int) -> bool:
	return _inner.has_piece(piece)


func row_byte_count() -> int:
	return _inner.row_byte_count()


func sees(a: int, b: int) -> bool:
	if a == _plant_row and b == _plant_piece:
		return false
	return _inner.sees(a, b)


func sees_far(a: int, i: int) -> bool:
	return _inner.sees_far(a, i)


func row_of(a: int, into: PackedByteArray) -> bool:
	if _forced and a >= _inner.piece_count():
		if into.size() != _forced_row.size():
			return false
		for b: int in into.size():
			into[b] = _forced_row[b]
		return true
	if not _inner.row_of(a, into):
		return false
	if a == _plant_row and _plant_piece >= 0 and (_plant_piece >> 3) < into.size():
		into[_plant_piece >> 3] &= ~(1 << (_plant_piece & 7)) & 0xFF
	return true


func fill_serial() -> int:
	return _inner.fill_serial()
