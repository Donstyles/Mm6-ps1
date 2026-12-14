## The read-only base of the held place's pieces (ADR-0020 Key Interfaces; ADR-0008 amendment
## 2026-12-14; place pipeline story 076): what the render bridge and Creature behaviour may ask of
## `PieceTable`, with no way to refill it. `LoadedPlace.piece_view()` hands the ledger's one table
## out typed as this. Every method allocates nothing. Main thread only.
##
## Example:
## [codeblock]
## var pieces: PieceView = ledger.piece_view()   # Boot stage 7, kept
## var piece: int = pieces.piece_at(feet)        # -1: keep the last piece
## if pieces.sees(eye_piece, piece):
##     pass
## [/codeblock]
@abstract class_name PieceView
extends RefCounted


## The piece at `point`; -1 in no room box, outside every cell, or with no place held.
@abstract func piece_at(point: Vector3) -> int


## How many pieces the held place has; 0 with none held.
@abstract func piece_count() -> int


## How many far forms the held place has; 0 until the manifest carries them (story 070).
@abstract func far_form_count() -> int


## The cell index of `piece`, or -1 when there is no such piece.
@abstract func cell_of_piece(piece: int) -> int


## The room number of `piece`, or -1 when there is no such piece.
@abstract func room_of_piece(piece: int) -> int


## True when `piece` is a piece of the held place.
@abstract func has_piece(piece: int) -> bool


## The bytes of one row of the visibility table; 0 with no place held.
@abstract func row_byte_count() -> int


## True when piece `b` may be seen from anywhere in piece `a` (ADR-0020 Decision 2).
@abstract func sees(a: int, b: int) -> bool


## True when far form `i` may be seen from anywhere in piece `a`.
@abstract func sees_far(a: int, i: int) -> bool


## Copies piece `a`'s row into `into` (`row_byte_count()` bytes); false, `into` untouched, when `a`
## is not a piece or `into` is not one row long.
@abstract func row_of(a: int, into: PackedByteArray) -> bool


## A count that rises each time the table is refilled (a place held or freed), so a holder that
## keeps state about one fill (`PieceCuller`, story 022) knows it is out of date. Allocates nothing.
@abstract func fill_serial() -> int
