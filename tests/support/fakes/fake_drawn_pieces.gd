## Test double for `DrawnPieces` (ADR-0020 Decision 3): pieces given as boxes, a drawn flag a piece,
## and a serial the test raises through `set_drawn`. Counts the box tests the pool asks for.
class_name FakeDrawnPieces
extends DrawnPieces

## Piece boxes, checked in order; `pieces[i]` is the piece of `boxes[i]`.
var boxes: Array[AABB] = []
var pieces: Array[int] = []
## Drawn flag by piece number.
var drawn: Dictionary = {}
## What `far_picture_wanted()` answers.
var wanted: bool = true
## How many times the pool read a drawn box.
var box_reads: int = 0
var _serial: int = 0


## Adds a piece box, drawn or not.
func add_piece(piece: int, box: AABB, is_drawn_now: bool) -> void:
	boxes.append(box)
	pieces.append(piece)
	drawn[piece] = is_drawn_now
	_serial += 1


## Draws or hides a piece, as a new eye piece would; raises the serial.
func set_drawn(piece: int, on: bool) -> void:
	drawn[piece] = on
	_serial += 1


## The set answer.
func far_picture_wanted() -> bool:
	return wanted


## The first box's piece holding `point`, or -1.
func piece_at(point: Vector3) -> int:
	for i: int in boxes.size():
		if boxes[i].has_point(point):
			return pieces[i]
	return -1


## The drawn flag of `piece`; false for a piece never added.
func is_drawn(piece: int) -> bool:
	return drawn.get(piece, false)


## Rises on every change.
func row_serial() -> int:
	return _serial


## The boxes of drawn pieces.
func drawn_box_count() -> int:
	var count: int = 0
	for i: int in boxes.size():
		if drawn.get(pieces[i], false):
			count += 1
	return count


## Drawn box `index`, in the order added.
func drawn_box(index: int) -> AABB:
	box_reads += 1
	var seen: int = 0
	for i: int in boxes.size():
		if drawn.get(pieces[i], false):
			if seen == index:
				return boxes[i]
			seen += 1
	return AABB()
