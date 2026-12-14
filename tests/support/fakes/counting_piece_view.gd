## Place pipeline story 022: a `PieceView` over a real one that counts `piece_at` calls, so a test
## can hold `PieceCuller` to one `piece_at` a frame. Counting allocates nothing.
class_name CountingPieceView
extends PieceView

## `piece_at` calls so far.
var piece_at_calls: int = 0
var _inner: PieceView


func _init(inner: PieceView) -> void:
	_inner = inner


func piece_at(point: Vector3) -> int:
	piece_at_calls += 1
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
	return _inner.sees(a, b)


func sees_far(a: int, i: int) -> bool:
	return _inner.sees_far(a, i)


func row_of(a: int, into: PackedByteArray) -> bool:
	return _inner.row_of(a, into)


func fill_serial() -> int:
	return _inner.fill_serial()
