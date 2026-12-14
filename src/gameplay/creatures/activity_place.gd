## The held place as the activity step reads it (ADR-0020 Decisions 1, 2, 6 and 7): the piece at
## a point, the party's visibility row, the route graph of a size class with its edges reversed,
## whether a gated edge is open and the gates' serial. A narrow base (ADR-0005 Decision 3; ADR-0018): its answers
## are `PieceTable`'s and `RouteGates`' (ADR-0020 Key Interfaces), which place pipeline stories
## 068, 021 and 069 build; until then `FakeActivityPlace` (tests/support/fakes/) is its only
## implementer. Play reads the table here, never `PieceCuller` (ADR-0020 Guidelines).
## Design: design/gdd/creature-behaviour.md rule 3; ADR-0020 Decision 6.
##
## Example (the activity step):
## [codeblock]
## var piece: int = place.piece_at(party_feet)
## var count: int = place.edges_into(nav_class, piece, from_out, cost_out, gate_out)
## [/codeblock]
@abstract class_name ActivityPlace
extends RefCounted

## No gate on an edge (`edges_into`'s `gate_out`).
const NO_GATE: int = -1


## The piece at `point`; -1 in no room box, outside every cell, or with no place held
## (ADR-0020 Decision 1). Allocates nothing.
@abstract func piece_at(point: Vector3) -> int


## How many pieces the held place has; 0 with none held.
@abstract func piece_count() -> int


## The visibility row of `from_piece` copied into `out`, resized only when its size differs: piece
## `p` is seen when bit `p & 7` of byte `p >> 3` is set (ADR-0020 Decision 2).
@abstract func row_of(from_piece: int, out: PackedByteArray) -> void


## The route edges of size class `nav_class` that arrive at `piece` (the graph reversed, creature
## to party): fills the first `count` entries of `from_out` (the piece each edge leaves),
## `cost_out` (its metres of path) and `gate_out` (its gate, or `NO_GATE`), growing the arrays only
## when they are too short, and returns `count`. Allocates nothing once the arrays have held the
## most edges a piece has.
@abstract func edges_into(nav_class: int, piece: int, from_out: PackedInt32Array,
		cost_out: PackedFloat32Array, gate_out: PackedInt32Array) -> int


## True while gate `gate`'s part says its way is open (ADR-0020 Decision 6, gated edges).
@abstract func gate_open(gate: int) -> bool


## `RouteGates.serial()`: a count that rises whenever any gate's way opens or closes, and never
## otherwise (ADR-0020 Decision 7). The activity step reads it once a step and recomputes when it
## differs from the last read. Allocates nothing.
@abstract func gate_serial() -> int
