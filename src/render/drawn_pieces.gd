## What `LightPool` asks each frame about the pieces drawn (ADR-0020 Decision 3, the play-light row:
## "its piece is not in the row and no piece in the row has a box within the light's `omni_range`").
## The real answer is `PieceCuller`'s (place pipeline stories 022 and 076), from the eye piece's row
## of the visibility table; a test hands a `FakeDrawnPieces`. It extends `FarRowSource` so the one
## `PieceCuller` answers both the far picture's switch and the pool. Read-only: it never changes what
## is drawn. Every method allocates nothing.
##
## Example:
## [codeblock]
## bridge.light_pool().hand_drawn_pieces(culler)   # a DrawnPieces
## [/codeblock]
@abstract class_name DrawnPieces
extends FarRowSource


## The piece at `point` (`PieceTable.piece_at`): -1 in no box, outside every cell, or with no place
## held. The pool keeps a light's last piece when this gives -1.
@abstract func piece_at(point: Vector3) -> int


## True when `piece` is in the eye piece's row this frame (`PieceCuller.is_drawn`).
@abstract func is_drawn(piece: int) -> bool


## A count that rises whenever the drawn row changes (a new eye piece, a new place). The pool tests
## its lights again only in a frame this or the light itself changed.
@abstract func row_serial() -> int


## How many boxes the drawn pieces have: each drawn piece's room boxes clipped to its cell
## (ADR-0020 Decision 2, step 3).
@abstract func drawn_box_count() -> int


## Drawn box `index`, 0 to `drawn_box_count()` - 1.
@abstract func drawn_box(index: int) -> AABB
